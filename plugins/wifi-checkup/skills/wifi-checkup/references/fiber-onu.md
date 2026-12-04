# Fiber box (ONU / ONT) and modems

An ONU is the box where the fiber cable (thin, usually yellow or white) plugs in. In a typical home setup, the ONU is in **bridge** mode and the user's own router does the internet login (PPPoE). That setup is correct, and the ONU is still reachable for status pages.

## Reaching it

- Common addresses: `192.168.100.1` (Huawei/ZTE-style boxes, many rebranded), `192.168.1.1`.
- Check it answers first: `ping -c 3 192.168.100.1` (Windows: `ping -n 3`). Many routers pass traffic to it even in bridge mode.
- The user signs in. The login is usually on a sticker on the box; the ISP can also provide it.
- Many ONU pages are built from **frames**, so page-text tools return nothing. Read each frame's `document.body.innerText` by walking `window.frames` (same origin).

## What to read

**Optical / PON status.** Usually Status → Network Interface → *PON connection information* (or "Optical Info", "PON Inform", "WAN → PON"):

| Field | Normal |
|---|---|
| PON state | Operational (O5) / "Up". Anything else = not registered |
| Rx (input) power | See `good-vs-bad.md`. −8 to −25 dBm normal; under −25 weak; under −27 failing |
| Tx (output) power | +0.5 to +5 dBm |
| Temperature | under ~70 °C |
| Voltage, bias current | Informational |

**LAN port to the router.** Usually Status → User Interface / LAN:
- Should be **1000M, full duplex, 0 error frames**.
- 100M here caps the internet at ~94 Mbps.
- Errors point to a bad cable.

**Mode / connection.** "Bridge" with a VLAN number is normal when the router does PPPoE.

**Log.** Usually Manage → Log Management, and **often turned off**:
- With the user's OK, enable it (tick "Log enable", level **Notice**, Submit), then confirm in "Log view".
- Many boxes have no clock set. Timestamps like `0000-00-05 07:43` mean *day 5 since power-on, 07:43*. Convert with the power-on date.
- Logs help prove fiber drops (LOS / link down) to the ISP.

## Careful

- Some ONUs open **Manage** on a *password change* form (User Management). Navigate away from it; never submit it.
- Don't change PON, VLAN, LOID/password or WAN settings. They come from the ISP, and changing them can cut the internet.
- Don't unplug or touch the fiber connector tip. Bending the cable sharply raises loss.

## Interpreting with the router log

Router log shows PPPoE "Modem hangup" at certain times. Compare with the ONU:
- **Weak Rx power or ONU log shows LOS at those times** → fiber line problem. Call the ISP (`isp-message.md`).
- **ONU fine and still drops** → ISP side (session server) or the router. Still report the times to the ISP.
- If the ONU's fiber-side byte counters (GEM ports) are smaller than its LAN counters, the fiber side may have re-registered since boot. That's a hint, not proof.
