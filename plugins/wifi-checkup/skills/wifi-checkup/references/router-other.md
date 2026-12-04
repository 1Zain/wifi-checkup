# Other router brands

Menu names vary by model and firmware version. Treat these as places to look, not exact paths. Explore the admin menu and read what is there before concluding something is missing.

## Finding the router

- Address: the gateway from the Step 1 script. Common defaults:

  | Address | Usually |
  |---|---|
  | `192.168.0.1`, `192.168.1.1` | Most brands |
  | `192.168.100.1` | ISP fiber boxes |
  | `10.0.0.1` | Some ISP routers |
  | `tplinkwifi.net` | TP-Link |
  | `routerlogin.net` | Netgear |

- The login page usually shows the brand and model. The hostname in the device list (for example `zenwifi_xt8-xxxx`) and the MAC vendor are other clues.
- The user signs in. The password is often on a sticker on the router if never changed.

## What to find, whatever the brand

| Need | Typical menu names |
|---|---|
| Connected devices with band and signal | Wireless → Status / Station List / Client List; Network Map; Devices |
| Per-device speed limits | QoS; Bandwidth Control; Speed Limit; Parental Controls → Time/Speed |
| Smart QoS / lag control | QoS / Smart QoS / SQM / Bandwidth Management / Game Accelerator |
| Channels and width | Wireless → Basic / Advanced / 2.4 GHz / 5 GHz settings |
| Band steering / roaming | Smart Connect; Band Steering; Fast Roaming; Mesh |
| Internet drops | System Tools → System Log; Status → Logs; Maintenance → Log |
| Internet port speed | Status → Internet/WAN; Ports; Network → Interfaces |
| Firmware | System Tools / Administration / Maintenance → Firmware Upgrade |

## Brand notes

- **TP-Link (Archer / Deco)**
  - Web UI has Basic and Advanced tabs. Most of the above is under Advanced.
  - Deco mesh is mostly app-only. The web page shows little, so ask the user to read values from the Deco app.
  - Device-priority QoS needs the total bandwidth set to work.
- **Huawei / ZTE ISP routers** (often combined with the fiber box)
  - Status menus show WLAN clients and PON optical info.
  - The ISP may lock some settings ("telecomadmin" style accounts). Don't try other accounts; ask the user.
- **Netgear (Nighthawk / Orbi)**
  - Attached Devices page; QoS under Advanced → Setup.
  - Orbi satellites show backhaul status on the Orbi page.
- **Mikrotik / OpenWrt**
  - Powerful but technical. Read-only checks are fine. Propose changes as exact steps and let a technical user apply them, unless they clearly want you to.
- **ISP-provided "all-in-one" boxes**
  - Fewer settings.
  - If lag under load is bad and there's no smart QoS, suggest a router with SQM/Adaptive QoS behind the ISP box in bridge mode.

## Same rules everywhere

- Read before changing.
- Ask before each change, with its side effects.
- Check Apply buttons for native pop-ups, and re-screenshot before clicking.
- Verify by reading the saved value back.
