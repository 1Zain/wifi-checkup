#!/bin/bash
# wifi-checkup: read-only home network measurements for macOS.
# Changes nothing. Output stays on this computer.
# Usage: bash wifi_check_mac.sh [--no-speed] [--no-devices]
#   --no-speed    skip the speed / lag-under-load test (it uses Apple's test servers and ~20 s of full bandwidth)
#   --no-devices  skip the scan for devices on the local network

NOSPEED=0; NODEVICES=0
for a in "$@"; do
  case "$a" in
    --no-speed) NOSPEED=1 ;;
    --no-devices) NODEVICES=1 ;;
  esac
done

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
FLAGS=()
hdr()  { printf '\n== %s ==\n' "$1"; }
flag() { FLAGS+=("$1"); }
gt()   { awk -v a="$1" -v b="$2" 'BEGIN{exit !(a+0>b+0)}'; }

# ping summary -> "loss avg max stddev" (avg/max/stddev = NA when nothing came back)
pingstat() {
  local out loss rt
  out=$(ping -c "$2" -i "$3" -q "$1" 2>/dev/null)
  loss=$(echo "$out" | awk '/packet loss/{for(i=1;i<=NF;i++) if($i ~ /%$/){sub("%","",$i); print $i}}')
  rt=$(echo "$out" | awk -F' = ' '/round-trip/{split($2,a,"/"); printf "%s %s %s", a[2], a[3], a[4]+0}')
  echo "${loss:-100} ${rt:-NA NA NA}"
}

# ---------------------------------------------------------------- connection
GW=$(route -n get default 2>/dev/null | awk '/gateway:/{print $2}')
IF=$(route -n get default 2>/dev/null | awk '/interface:/{print $2}')
WIFI_IF=$(networksetup -listallhardwareports 2>/dev/null | awk '/Hardware Port: (Wi-Fi|AirPort)/{getline; print $2; exit}')
MYIP=$(ipconfig getifaddr "${IF:-en0}" 2>/dev/null)

hdr "Connection"
if [ -z "$GW" ]; then
  echo "No default route: this computer is not connected to a network."
  exit 1
fi
echo "Router (gateway): $GW"
echo "This computer:    ${MYIP:-unknown} on $IF"
[ -n "$WIFI_IF" ] && [ "$IF" != "$WIFI_IF" ] && echo "Note: internet goes through $IF, not Wi-Fi ($WIFI_IF): wired, VPN or tethered."
echo "DNS servers:      $(scutil --dns 2>/dev/null | awk '/nameserver\[/{print $3}' | sort -u | tr '\n' ' ')"

# ---------------------------------------------------------------- Wi-Fi link
hdr "Wi-Fi link (this computer)"
system_profiler SPAirPortDataType 2>/dev/null > "$TMP/sp.txt"
awk -v wif="$WIFI_IF" -v out="$TMP/near.txt" '
  /^        [a-z]+[0-9]+:$/ { iface=$1; sub(":","",iface); cur=0; oth=0; next }
  iface!=wif { next }
  /Current Network Information:/ { cur=1; oth=0; next }
  /Other Local Wi-Fi Networks:/  { cur=0; oth=1; next }
  cur && /(PHY Mode|Channel|Security|Signal \/ Noise|Transmit Rate|MCS Index):/ { sub(/^ +/,""); print }
  oth && /Channel:/ { ch=$2; band=$3; gsub(/[(,]/,"",band); w=$4; gsub(/[)]/,"",w) }
  oth && /Signal \/ Noise:/ { print ch, band, w, $4 > out }
' "$TMP/sp.txt" | tee "$TMP/link.txt"

RSSI=$(awk -F'[: ]+' '/Signal \/ Noise/{print $4}' "$TMP/link.txt")
NOISE=$(awk -F'[: ]+' '/Signal \/ Noise/{print $7}' "$TMP/link.txt")
TXRATE=$(awk -F': ' '/Transmit Rate/{print $2+0}' "$TMP/link.txt")
MYCH=$(awk '/Channel:/{print $2}' "$TMP/link.txt")
if [ -n "$RSSI" ]; then
  SNR=$((RSSI - NOISE))
  echo "Signal-to-noise:  ${SNR} dB"
  gt -70 "$RSSI" && flag "Weak Wi-Fi signal on this computer ($RSSI dBm). Move closer or add a mesh node."
  gt 25 "$SNR"   && flag "Low signal-to-noise ($SNR dB): interference or distance."
  [ -n "$TXRATE" ] && gt 100 "$TXRATE" && flag "Slow Wi-Fi link rate on this computer ($TXRATE Mbps)."
else
  echo "Not connected over Wi-Fi (or Wi-Fi details unavailable)."
fi

if [ -s "$TMP/near.txt" ]; then
  echo
  echo "Nearby networks by channel (count, strongest signal):"
  awk '{k=$1" ("$2", "$3")"; n[k]++; if(!(k in best) || $4>best[k]) best[k]=$4}
       END{for(k in n) printf "  ch %-22s %2d network(s), strongest %s dBm\n", k, n[k], best[k]}' "$TMP/near.txt" | sort -k2n
  N24=$(awk '$2=="2GHz"' "$TMP/near.txt" | wc -l | tr -d ' ')
  N24W=$(awk '$2=="2GHz" && $3=="40MHz"' "$TMP/near.txt" | wc -l | tr -d ' ')
  echo "  2.4 GHz: $N24 networks nearby, $N24W of them using wide 40 MHz channels."
  [ "$N24" -ge 5 ] && flag "Crowded 2.4 GHz band ($N24 neighbors). Keep phones/laptops on 5 GHz; consider 20 MHz width for 2.4 GHz."
  if [ -n "$MYCH" ]; then
    SAME=$(awk -v c="$MYCH" '$1==c && $4>-75' "$TMP/near.txt" | wc -l | tr -d ' ')
    [ "$SAME" -gt 0 ] && echo "  Your channel $MYCH: $SAME other network(s) heard above -75 dBm (may include your own mesh/guest networks)."
  fi
fi

# ---------------------------------------------------------------- delay & loss
hdr "Delay and packet loss"
read RL RA RM RS <<< "$(pingstat "$GW" 30 0.2)"
read CL CA CM CS <<< "$(pingstat 1.1.1.1 20 0.2)"
read GL GA GM GS <<< "$(pingstat 8.8.8.8 20 0.2)"
printf "  to router      %-7s loss %5s%%  avg %s ms  max %s ms  jitter %s ms\n" "$GW" "$RL" "$RA" "$RM" "$RS"
printf "  to 1.1.1.1     %-7s loss %5s%%  avg %s ms  max %s ms  jitter %s ms\n" "" "$CL" "$CA" "$CM" "$CS"
printf "  to 8.8.8.8     %-7s loss %5s%%  avg %s ms  max %s ms  jitter %s ms\n" "" "$GL" "$GA" "$GM" "$GS"
gt "$RL" 0 && flag "Packet loss to the router (${RL}%): a Wi-Fi problem."
[ "$RA" != "NA" ] && gt "$RA" 20 && flag "High delay to the router (${RA} ms avg): Wi-Fi congestion or interference."
[ "$RS" != "NA" ] && gt "$RS" 10 && flag "Jumpy delay to the router (jitter ${RS} ms): Wi-Fi interference."
gt "$GL" 1 && flag "Packet loss to the internet (${GL}%): internet line or provider."

echo
echo "DNS lookup times:"
for h in wikipedia.org apple.com cloudflare.com; do
  t=$(dig +tries=1 +time=3 "$h" 2>/dev/null | awk '/Query time/{print $4}')
  echo "  $h: ${t:-failed} ms"
  [ -n "$t" ] && gt "$t" 200 && flag "Slow DNS lookups (${t} ms for $h)."
done

# ---------------------------------------------------------------- speed & lag under load
if [ "$NOSPEED" -eq 0 ]; then
  hdr "Speed and lag under load"
  if command -v networkQuality >/dev/null 2>&1; then
    echo "(running ~20 s: full-speed test while pinging 8.8.8.8 to see how much other traffic slows down)"
    networkQuality -c > "$TMP/nq.json" 2>/dev/null &
    NQ=$!
    read LL LA LM LS <<< "$(pingstat 8.8.8.8 60 0.25)"
    wait $NQ
    DL=$(awk -F' : ' '/"dl_throughput"/{gsub(/[ ,]/,"",$2); printf "%.1f", $2/1e6}' "$TMP/nq.json")
    UL=$(awk -F' : ' '/"ul_throughput"/{gsub(/[ ,]/,"",$2); printf "%.1f", $2/1e6}' "$TMP/nq.json")
    RPM=$(awk -F' : ' '/"responsiveness"/{gsub(/[ ,]/,"",$2); printf "%.0f", $2}' "$TMP/nq.json")
    echo "  Download: ${DL:-?} Mbps   Upload: ${UL:-?} Mbps"
    [ -n "$RPM" ] && [ "$RPM" -gt 0 ] && echo "  Apple responsiveness: $RPM RPM (~$((60000 / RPM)) ms; includes delay inside the test's own download)"
    echo "  Ping 8.8.8.8 idle: ${GA} ms   while line is busy: avg ${LA} ms, max ${LM} ms, loss ${LL}%"
    if [ "$LA" != "NA" ] && [ "$GA" != "NA" ]; then
      INC=$(awk -v a="$LA" -v b="$GA" 'BEGIN{printf "%.0f", a-b}')
      echo "  Extra delay when busy: ${INC} ms  (under 30 good, 30-100 noticeable, over 100 = calls/games lag)"
      gt "$INC" 100 && flag "Bufferbloat: delay rises ${INC} ms when the line is busy. Turn on smart QoS on the router."
      gt "$INC" 30 && ! gt "$INC" 100 && flag "Some lag under load (+${INC} ms). Smart QoS on the router would help."
    fi
    if [ -n "$DL" ] && gt "$DL" 85 && ! gt "$DL" 99; then
      flag "Download tops out near 100 Mbps (${DL}): a 100 Mbps plan, or something linked at 100 Mbps (check the router's internet port speed)."
    fi
  else
    echo "  networkQuality needs macOS 12 or newer; speed test skipped."
  fi
fi

# ---------------------------------------------------------------- devices
if [ "$NODEVICES" -eq 0 ] && [ -n "$MYIP" ]; then
  hdr "Devices on the network"
  NET=${MYIP%.*}
  for i in $(seq 1 254); do ping -c1 -W 500 "$NET.$i" >/dev/null 2>&1 & done
  wait
  arp -a 2>/dev/null | grep -v incomplete | grep -v 'ff:ff:ff:ff' | grep -vE '\(22[4-9]\.|\(23[0-9]\.' \
    | awk -v net="$NET." -v me="$MYIP" '{ip=$2; gsub(/[()]/,"",ip); if(index(ip,net)!=1) next;
        mac=$4; split(mac,p,":"); c=substr(p[1], length(p[1]), 1);
        rnd=(tolower(c) ~ /^[26ae]$/) ? "  (private/random MAC: usually a phone or tablet)" : "";
        if(ip==me) rnd="  (this computer)";
        printf "  %-16s %-34s %s%s\n", ip, $1, mac, rnd}' | sort -t. -k4n
  echo "  ($(arp -an | grep -v incomplete | grep -c "($NET\.") answered. Devices that sleep or block ping may be missing; the router's client list is complete.)"
fi

# ---------------------------------------------------------------- summary
hdr "Quick flags"
if [ ${#FLAGS[@]} -eq 0 ]; then
  echo "  Nothing obvious from this computer. Check the router next (client signals, QoS, logs)."
else
  for f in "${FLAGS[@]}"; do echo "  - $f"; done
fi
