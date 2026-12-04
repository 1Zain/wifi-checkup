# ASUS routers (RT-, ZenWiFi, TUF, ROG; stock firmware 3.0.0.4.388.x)

Tested on a ZenWiFi XT8 three-unit AiMesh with firmware 3.0.0.4.388_24911. Page names are the same across most stock ASUS firmware.

## Getting in

- Default address `192.168.50.1` (also `router.asus.com`). The ASUS MAC prefix 3C:7C:3F is common.
- Plain HTTP shows a "Welcome / HTTPS" page. "Click here to continue" → "Yes" sends you to `https://<router>:8443` with a **self-signed certificate**.
  - The built-in browser may refuse it with no override. Use the user's Chrome; the user accepts the warning themselves.
- The user signs in. Sessions time out after a while; if a page shows the Sign In box again, ask them to sign in again.

## Reading data (read-only)

Run JavaScript in the router page's context; it reuses the user's session. These calls only read.

| What | Where |
|---|---|
| Any setting | `fetch('/appGet.cgi?hook=nvram_get(KEY1)%3Bnvram_get(KEY2)')` → JSON |
| Port link speeds | `fetch('/appGet.cgi?hook=get_wan_lan_status()')`: `portSpeed` G = 1 Gbps, M = 100 Mbps, X = unplugged |
| System log | `fetch('/syslog.txt')` |
| Client list | On `index.asp`, wait ~4 s, then read `window.clientList` (details below) |
| Wireless log | `Main_WStatus_Content.asp`: wait ~4 s, read the `<textarea>`. Per band: chanspec, "QBSS Channel Utilization", station list (MAC, RSSI, PHY, NSS, BW, Tx/Rx rate, connect time) |

`window.clientList[mac]` fields: `name`, `ip`, `isOnline`, `isWL` (0 = wired, 1 = 2.4 GHz, 2 = 5 GHz, 3 = 5 GHz-2), `rssi`, `curTx`/`curRx` (link rate, not traffic), `amesh_papMac` (which unit it's on), `vendor`.

Mesh nodes show up in the station list of the backhaul band (often 5 GHz-2 on tri-band). They may also appear on 2.4 GHz as a fallback link.

**Useful keys:**

| Key | Values |
|---|---|
| `qos_enable` | |
| `qos_type` | 0 = Traditional, 1 = Adaptive, 2 = Bandwidth Limiter |
| `qos_ibw` / `qos_obw` | Adaptive/Traditional download/upload in kbps (0 = automatic) |
| `qos_bw_rulelist` | Limiter rules: `<enable>MAC>download_kbps>upload_kbps>…`. A rule here is a hidden speed cap |
| `bwdpi_app_rulelist` | Adaptive QoS priority order/mode |
| `TM_EULA` | 1 = Trend Micro terms accepted (needed for Adaptive QoS / Traffic Analyzer) |
| `bwdpi_db_enable` | Traffic Analyzer on/off |
| `smart_connect_x` | Smart Connect (band steering) |
| `wl0_*` / `wl1_*` / `wl2_*` | Per-band settings: 2.4 GHz / 5 GHz-1 / 5 GHz-2 |
| `wlX_user_rssi` | Roaming assistant threshold (default −70) |
| `wlX_country_code`, `location_code` | Region (E0 = Europe) |
| `firmver`, `buildno`, `extendno` | Firmware version |
| `webs_state_flag` | 0 = no update found at last check |
| `webs_state_info` | Latest version known |
| `wan0_proto` | pppoe / dhcp / static |

## Reading the system log

| Pattern | Meaning |
|---|---|
| `pppd… Modem hangup` / `Connection terminated` | The internet (PPPoE) session dropped. Note the timestamps for the ISP |
| Lines dated `Jan  1 03:00` | Boot before the clock synced = a reboot happened there. The line just before shows why (e.g. `AUTO_UPGRADE`) |
| `roamast: … disconnect weak signal` | Roaming assistant kicked a device below the threshold |
| `bsd:` | Smart Connect moving a device between bands; hundreds per device = ping-pong |
| `wlceventd … Deauth/Disassoc … reason 8` | The device left by itself (sleep/roam). Normal in moderation |
| `acsd: … selected channel` | Automatic channel choice |
| `radar` | DFS radar event forced a channel change. Only then is a DFS channel worth changing |

Count events per MAC to find the device having trouble. Some ASUS function sources mention cookies, and the browser tool may block outputs that contain them. Return counts or matched keywords instead of raw source.

## Pages for settings

### Wireless → General (`Advanced_Wireless_Content.asp`)
- Smart Connect, channel and width per band.
- Visible text doesn't show selected values. Read the `<select>`/radio DOM values instead.

### Wireless → Professional (`Advanced_WAdvanced_Content.asp`)
- Roaming assistant threshold: field `wl_user_rssi`.
- The band dropdown `wl_unit` reloads the page for that band. Confirm the fields reloaded before editing, for example by checking the threshold shows that band's value. Otherwise you could save one band's settings onto another.
- Change only the bands phones use, not a dedicated backhaul band.
- Apply runs `restart_wireless`: Wi-Fi drops ~30 s and the browser connection may break. Wait, ping the router, then re-read `wlX_user_rssi`.

### Adaptive QoS → QoS (`QoS_EZQoS.asp`)
To remove a limiter cap:
1. In Bandwidth Limiter mode, click the trash icon on the rule.
2. Click Apply (`restart_qos;restart_firewall`, a few seconds).

To switch to Adaptive QoS:
1. Select the "Adaptive QoS" radio.
2. Choose Bandwidth Setting → **Manual** and enter upload/download in Mb/s (~90% of the measured speed).
3. **Click a priority mode** (Games, Media Streaming, Web Surfing, Learn-From-Home, Work-From-Home, Customize). Without one, Apply shows a native alert, "You have not selected QoS priority mode.", which freezes browser automation until the user clicks OK. Ask the user which mode; Work-From-Home (calls first) is a good default.
4. Click Apply.

Pop-ups to know about:
- `submitQoS()` shows `confirm(hwnatPrompt)` only on Lantiq models (`lantiq_support` = 1).
- A reboot confirm appears only if `determineActionScript()` yields `reboot`. Check both before clicking.
- If `TM_EULA` ≠ 1, a Trend Micro terms modal appears. That's the user's to accept.

Switching QoS type replaces the old mode. Turning on Adaptive QoS ends any Bandwidth Limiter caps.

Layout warning: the page re-renders after saves. A coordinate from an old screenshot hit the QoS on/off switch once. Take a fresh screenshot before each click.

### Administration → Firmware Upgrade (`Advanced_FirmwareUpgrade_Content.asp`)
- Lists the router's and each AiMesh node's current version.
- "Check" calls `show_offline_msg(true)` → `detect_update()` → `detect_firmware()`. That can open a native `confirm()` offering to **upgrade now**.
- To only check: stub `window.confirm = m => { log(m); return false; }`, then call `show_offline_msg(true)`. Wait ~20 s and read the "The latest version" text or `webs_state_flag`/`webs_state_info`.
- Never install without the user's separate yes; it reboots everything.
- The Auto Firmware Upgrade setting can be off and ASUS may still auto-install critical updates (visible in the log as `AUTO_UPGRADE` before a reboot).

### Traffic Analyzer
Per-device data usage. Off by default (`bwdpi_db_enable` = 0). Turning it on needs `TM_EULA` = 1, and history builds up over days.
