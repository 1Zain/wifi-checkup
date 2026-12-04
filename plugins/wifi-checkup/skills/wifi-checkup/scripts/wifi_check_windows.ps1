# wifi-checkup: read-only home network measurements for Windows 10/11.
# Changes nothing. Output stays on this computer (the speed test downloads/uploads test data to speed.cloudflare.com).
# Usage: powershell -ExecutionPolicy Bypass -File wifi_check_windows.ps1 [-NoSpeed] [-NoDevices]
param([switch]$NoSpeed, [switch]$NoDevices)

$ErrorActionPreference = 'SilentlyContinue'
$Flags = New-Object System.Collections.Generic.List[string]
function Hdr($t)  { Write-Output ''; Write-Output "== $t ==" }
function Flag($t) { $script:Flags.Add($t) }

# Ping summary: Loss (%), Avg/Max/Jitter (ms); Avg = $null when nothing came back
function PingStat($target, [int]$count, [int]$gapMs = 200) {
  $p = New-Object System.Net.NetworkInformation.Ping
  $t = New-Object System.Collections.Generic.List[double]; $lost = 0
  for ($i = 0; $i -lt $count; $i++) {
    $r = $null
    try { $r = $p.Send($target, 1000) } catch { }
    if ($r -and $r.Status -eq 'Success') { $t.Add([double]$r.RoundtripTime) } else { $lost++ }
    Start-Sleep -Milliseconds $gapMs
  }
  $o = [ordered]@{ Loss = [math]::Round(100 * $lost / $count, 1); Avg = $null; Max = $null; Jitter = $null }
  if ($t.Count -gt 0) {
    $avg = ($t | Measure-Object -Average).Average
    $o.Avg = [math]::Round($avg, 1)
    $o.Max = ($t | Measure-Object -Maximum).Maximum
    $o.Jitter = [math]::Round([math]::Sqrt((($t | ForEach-Object { ($_ - $avg) * ($_ - $avg) }) | Measure-Object -Sum).Sum / $t.Count), 1)
  }
  [pscustomobject]$o
}
function Show($label, $s) { "  {0,-14} loss {1,5}%  avg {2} ms  max {3} ms  jitter {4} ms" -f $label, $s.Loss, $s.Avg, $s.Max, $s.Jitter }
# Reads "Label : value" from netsh output (English labels only; localized Windows falls back to raw output)
function NetshVal($lines, $label) {
  $m = $lines | Where-Object { $_ -match "^\s*$label\s*:\s*(.+)$" } | Select-Object -First 1
  if ($m -and ($m -match ':\s*(.+)$')) { $Matches[1].Trim() } else { $null }
}

# ---------------------------------------------------------------- connection
$route = Get-NetRoute -DestinationPrefix '0.0.0.0/0' | Sort-Object { $_.RouteMetric + $_.InterfaceMetric } | Select-Object -First 1
Hdr 'Connection'
if (-not $route) { Write-Output 'No default route: this computer is not connected to a network.'; exit 1 }
$gw = $route.NextHop; $idx = $route.ifIndex
$myip = (Get-NetIPAddress -InterfaceIndex $idx -AddressFamily IPv4 | Select-Object -First 1).IPAddress
$dns = (Get-DnsClientServerAddress -InterfaceIndex $idx -AddressFamily IPv4).ServerAddresses -join ' '
Write-Output "Router (gateway): $gw"
Write-Output "This computer:    $myip on $($route.InterfaceAlias)"
Write-Output "DNS servers:      $dns"
$adapter = Get-NetAdapter -InterfaceIndex $idx
if ($adapter -and $adapter.PhysicalMediaType -notmatch '802\.11|Wireless') { Write-Output "Note: internet goes through '$($adapter.Name)', not Wi-Fi (wired, VPN or tethered)." }

# ---------------------------------------------------------------- Wi-Fi link
Hdr 'Wi-Fi link (this computer)'
$wl = netsh wlan show interfaces 2>$null
if (-not $wl -or ($wl -join ' ') -match 'not running|There is no wireless') {
  Write-Output 'No Wi-Fi adapter in use.'
} else {
  # print everything except names/addresses
  $wl | Where-Object { $_ -match ':' -and $_ -notmatch '^\s*(Name|Description|GUID|Physical address|SSID|AP BSSID|BSSID|Profile)\s*:' } | ForEach-Object { '  ' + $_.Trim() }
  $sig = NetshVal $wl 'Signal'; $rssi = NetshVal $wl 'Rssi'; $rx = NetshVal $wl 'Receive rate \(Mbps\)'; $ch = NetshVal $wl 'Channel'
  if (-not $rssi -and $sig -match '(\d+)%') { $rssi = [int]([int]$Matches[1] / 2 - 100); Write-Output "  (approx. signal: $rssi dBm, estimated from $sig)" }
  if ($rssi) { $rssi = [int]($rssi -replace '[^-\d]', '') }
  if ($rssi -and $rssi -lt -70) { Flag "Weak Wi-Fi signal on this computer ($rssi dBm). Move closer or add a mesh node." }
  if ($rx -and [double]$rx -lt 100) { Flag "Slow Wi-Fi link rate on this computer ($rx Mbps)." }
  if (-not $sig) { Write-Output '  (Windows is not in English: read the values above directly.)' }

  $nb = netsh wlan show networks mode=bssid 2>$null
  if (($nb -join ' ') -match 'location|Location') {
    Write-Output ''; Write-Output '  Nearby-network scan blocked: Windows needs Location turned on (Settings > Privacy > Location) to list Wi-Fi networks.'
  } elseif ($nb) {
    $list = @(); $cur = @{}
    foreach ($line in $nb) {
      if ($line -match '^\s*Signal\s*:\s*(\d+)%') { $cur = @{ Sig = [int]$Matches[1] } }
      elseif ($line -match '^\s*Band\s*:\s*(.+)$') { $cur.Band = $Matches[1].Trim() }
      elseif ($line -match '^\s*Channel\s*:\s*(\d+)') { $cur.Ch = [int]$Matches[1]; $list += [pscustomobject]$cur }
    }
    if ($list.Count -gt 0) {
      Write-Output ''; Write-Output 'Nearby access points by channel (count, strongest signal %):'
      $list | Group-Object Ch | Sort-Object { [int]$_.Name } | ForEach-Object {
        '  ch {0,-4} {1,2} access point(s), strongest {2}%' -f $_.Name, $_.Count, ($_.Group | Measure-Object Sig -Maximum).Maximum }
      $n24 = @($list | Where-Object { $_.Ch -le 14 }).Count
      Write-Output "  2.4 GHz: $n24 access points heard (includes your own)."
      if ($n24 -ge 6) { Flag "Crowded 2.4 GHz band ($n24 access points). Keep phones/laptops on 5 GHz; consider 20 MHz width for 2.4 GHz." }
    }
  }
}

# ---------------------------------------------------------------- delay & loss
Hdr 'Delay and packet loss'
$r = PingStat $gw 30; $c = PingStat '1.1.1.1' 20; $g = PingStat '8.8.8.8' 20
Show 'to router' $r; Show 'to 1.1.1.1' $c; Show 'to 8.8.8.8' $g
if ($r.Loss -gt 0) { Flag "Packet loss to the router ($($r.Loss)%): a Wi-Fi problem." }
if ($r.Avg -gt 20) { Flag "High delay to the router ($($r.Avg) ms avg): Wi-Fi congestion or interference." }
if ($r.Jitter -gt 10) { Flag "Jumpy delay to the router (jitter $($r.Jitter) ms): Wi-Fi interference." }
if ($g.Loss -gt 1) { Flag "Packet loss to the internet ($($g.Loss)%): internet line or provider." }

Write-Output ''; Write-Output 'DNS lookup times:'
foreach ($h in 'wikipedia.org', 'apple.com', 'cloudflare.com') {
  $ms = (Measure-Command { Resolve-DnsName $h -Type A -DnsOnly -ErrorAction Stop | Out-Null }).TotalMilliseconds
  "  {0}: {1:N0} ms" -f $h, $ms
  if ($ms -gt 200) { Flag ("Slow DNS lookups ({0:N0} ms for $h)." -f $ms) }
}

# ---------------------------------------------------------------- speed & lag under load
if (-not $NoSpeed) {
  Hdr 'Speed and lag under load'
  if (-not (Get-Command curl.exe)) {
    Write-Output '  curl.exe not found (needs Windows 10 1803 or newer); speed test skipped.'
  } else {
    Write-Output '  (running ~30 s: full-speed downloads from speed.cloudflare.com while pinging 8.8.8.8, then an upload test)'
    $url = 'https://speed.cloudflare.com/__down?bytes=1000000000'
    $jobs = 1..4 | ForEach-Object { Start-Job -ArgumentList $url { param($u) curl.exe -s -o NUL --max-time 15 -w '%{size_download} %{time_total}' $u } }
    Start-Sleep -Seconds 2
    $l = PingStat '8.8.8.8' 40 250
    $res = $jobs | Wait-Job | Receive-Job; $jobs | Remove-Job
    $bytes = 0; $secs = 0
    foreach ($x in $res) { $p = "$x".Trim() -split '\s+'; if ($p.Count -ge 2) { $bytes += [double]$p[0]; $secs = [math]::Max($secs, [double]$p[1]) } }
    $dl = if ($secs -gt 0) { [math]::Round($bytes * 8 / $secs / 1e6, 1) } else { $null }

    $tmp = [IO.Path]::GetTempFileName()
    [IO.File]::WriteAllBytes($tmp, (New-Object byte[] (50MB)))
    $u = (curl.exe -s -o NUL --max-time 12 -w '%{size_upload} %{time_total}' --data-binary "@$tmp" 'https://speed.cloudflare.com/__up') -split '\s+'
    Remove-Item $tmp
    $ul = if ($u.Count -ge 2 -and [double]$u[1] -gt 0) { [math]::Round([double]$u[0] * 8 / [double]$u[1] / 1e6, 1) } else { $null }

    Write-Output "  Download: $dl Mbps   Upload: $ul Mbps"
    Write-Output "  Ping 8.8.8.8 idle: $($g.Avg) ms   while line is busy: avg $($l.Avg) ms, max $($l.Max) ms, loss $($l.Loss)%"
    if ($l.Avg -and $g.Avg) {
      $inc = [math]::Round($l.Avg - $g.Avg)
      Write-Output "  Extra delay when busy: $inc ms  (under 30 good, 30-100 noticeable, over 100 = calls/games lag)"
      if ($inc -gt 100) { Flag "Bufferbloat: delay rises $inc ms when the line is busy. Turn on smart QoS on the router." }
      elseif ($inc -gt 30) { Flag "Some lag under load (+$inc ms). Smart QoS on the router would help." }
    }
    if ($dl -gt 85 -and $dl -lt 99) { Flag "Download tops out near 100 Mbps ($dl): a 100 Mbps plan, or something linked at 100 Mbps (check the router's internet port speed)." }
  }
}

# ---------------------------------------------------------------- devices
if (-not $NoDevices -and $myip) {
  Hdr 'Devices on the network'
  $net = ($myip -split '\.')[0..2] -join '.'
  $tasks = 1..254 | ForEach-Object { (New-Object System.Net.NetworkInformation.Ping).SendPingAsync("$net.$_", 500) }
  try { [Threading.Tasks.Task]::WaitAll([Threading.Tasks.Task[]]$tasks) } catch { }
  $nbrs = Get-NetNeighbor -AddressFamily IPv4 -InterfaceIndex $idx | Where-Object {
    $_.IPAddress -like "$net.*" -and $_.State -ne 'Unreachable' -and $_.LinkLayerAddress -and
    $_.LinkLayerAddress -notmatch '^(FF-FF-FF|01-00-5E|00-00-00-00-00-00)' }
  foreach ($n in ($nbrs | Sort-Object { [int](($_.IPAddress -split '\.')[3]) })) {
    $name = (Resolve-DnsName $n.IPAddress -Type PTR -DnsOnly -QuickTimeout -ErrorAction SilentlyContinue | Select-Object -First 1).NameHost
    if (-not $name) { $name = '?' }
    $rnd = if ($n.LinkLayerAddress.Substring(1, 1) -match '[26AEae]') { '  (private/random MAC: usually a phone or tablet)' } else { '' }
    '  {0,-16} {1,-34} {2}{3}' -f $n.IPAddress, $name, $n.LinkLayerAddress, $rnd
  }
  Write-Output "  ($(@($nbrs).Count) answered. Devices that sleep or block ping may be missing; the router's client list is complete.)"
}

# ---------------------------------------------------------------- summary
Hdr 'Quick flags'
if ($Flags.Count -eq 0) { Write-Output '  Nothing obvious from this computer. Check the router next (client signals, QoS, logs).' }
else { $Flags | ForEach-Object { "  - $_" } }
