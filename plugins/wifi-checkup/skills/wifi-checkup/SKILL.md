---
name: wifi-checkup
description: Find and fix what is slowing down home Wi-Fi and internet. Tests this computer's Wi-Fi link, delay, packet loss, speed and lag under load; reads the router's admin pages (each device's band and signal, hidden speed caps, QoS, roaming and band-steering kicks, internet drops in the log, port speeds, firmware) and the fiber box / ONU (optical signal power, link, errors); explains every problem in plain words and applies fixes only after the user says yes. Use this whenever someone says their Wi-Fi or internet is slow, laggy, buffering, freezing on calls or games, cutting out or disconnecting, asks you to check or connect to their router, modem, mesh or fiber box, asks whether a signal or speed reading is good, or wants a message for their internet provider, even if they never say "diagnose" or "checkup". Works with any router brand (detailed notes for ASUS), on Mac and Windows, in English or Arabic.
---

# Wi-Fi checkup

Find everything that is slowing a home network down, explain it so a non-technical person understands, and fix what can be fixed, with the person's permission at each step.

Most people asking for this are not network engineers. They want to know **what is wrong, why, and what to do**, in plain words. Keep reports short, rank problems biggest first, and translate every number into "good / OK / bad" using `references/good-vs-bad.md`. Reply in the user's language. If they write in Arabic, answer in Arabic.

## Ground rules

These exist because you are working inside someone's home network with their accounts:

- **The user signs in, not you.** Router and fiber-box passwords are the user's. Open the login page and ask them to sign in; never type a password, even if they paste it in chat.
- **Don't click past certificate warnings for them.** Home routers use self-signed certificates, so browsers warn. That warning is the user's to accept in their own browser ("Advanced → Proceed").
- **Read-only until a clear yes.** Before any change, say exactly what will change and its side effects (Wi-Fi restart ≈ 30 s, internet blip, reboot). A yes covers only the changes you named.
- **Firmware updates and reboots are separate decisions.** They knock every device offline for minutes; always ask for them on their own.
- **Keep their details private.** Device names, MAC addresses, the public IP, serial numbers and Wi-Fi names stay in the conversation. Never put them in URLs, searches or outside services.

## Step 1: Test from this computer

Run the bundled script for the platform (it only reads and measures; it changes nothing):

- macOS: `bash <skill-dir>/scripts/wifi_check_mac.sh`
- Windows: `powershell -ExecutionPolicy Bypass -File "<skill-dir>\scripts\wifi_check_windows.ps1"`

The speed part sends test traffic to Apple's servers (Mac) or speed.cloudflare.com (Windows). No personal data goes with it. Add `--no-speed` / `-NoSpeed` to skip it, or `--no-devices` / `-NoDevices` to skip the device scan.

It takes about a minute and prints: the router address, this computer's Wi-Fi link (signal, noise, channel, width, link rate), nearby networks per channel, delay and loss to the router and to the internet, DNS, speed, **delay while the line is fully busy**, the devices on the network, and a list of quick flags.

How to read it (thresholds in `references/good-vs-bad.md`):

- **Strong link + low, steady delay to the router** → this computer's Wi-Fi is fine; look elsewhere (router settings, other devices, the internet line).
- **Delay to the router is high or jumpy** → Wi-Fi problem (distance, interference, crowded channel).
- **Delay jumps a lot when the line is busy** → "bufferbloat": downloads make calls and games lag. Fixed by smart QoS on the router. Judge this with the script's *ping-while-busy* figure. Apple's networkQuality "Responsiveness" also counts delay inside the test's own download, so it can stay "Medium" even when QoS is working.
- **Speed tops out near 94 Mbps** → either a 100 Mbps plan or something linked at 100 Mbps. Check the router's internet-port speed before blaming a cable.
- A Mac's "Country Code" is the Mac's own setting, not the router's. Check the router's region in its settings before reporting it.
- MAC addresses whose second character is 2, 6, A or E are phones using private (random) addresses. That's normal.

## Step 2: Read the router

1. Use the gateway address from Step 1. Open it in the browser and ask the user to sign in.
   - If the built-in browser refuses the router's HTTPS page (self-signed certificate) and offers no way past, offer the user's own Chrome (Claude in Chrome) instead, where they can accept the warning themselves.
2. Identify the brand from the login page or hostname, then read the matching notes:
   - ASUS (RT-, ZenWiFi, TUF, ROG): `references/router-asus.md`
   - Anything else: `references/router-other.md`
3. Collect, for any brand:
   - **Every connected device**: which unit it's on (main or mesh node), band, signal, link rate. Flag devices below −75 dBm or under ~10 Mbps. A slow device holds the air much longer per byte, which slows everyone on that band.
   - **Mesh backhaul**: signal and rate between units.
   - **QoS mode and any per-device speed limits.** Forgotten caps are common and easy to miss.
   - **Internet (WAN) port link speed**: 1 Gbps vs 100 Mbps.
   - **The system log**:
     - internet drops, with timestamps
     - reboots
     - radar/DFS channel events
     - how often devices are kicked (roaming) or moved between bands (band steering)
   - **Channels**: per-band channel, width and busy-ness. In crowded areas, 2.4 GHz at 40 MHz overlaps neighbors.
   - **Firmware version** and whether an update exists.
4. Prefer page text and DOM values over screenshots. Many admin pages show the *selected* option of a dropdown or radio button only in the DOM, not in the visible page text.

## Step 3: Read the fiber box / modem (if there is one)

If the router gets internet from a separate box (fiber ONU/ONT, DSL or cable modem), ask the user whether one exists. Common addresses are 192.168.100.1 and 192.168.1.1; check it answers with a ping. The user signs in. Read its optical/line status, link to the router and log. Details and thresholds are in `references/fiber-onu.md`. Weak fiber signal is a classic cause of short internet drops that look like router problems.

## Step 4: Report

Use this shape, short and plain:

```
One-line verdict (e.g. "Your Wi-Fi signal is fine. The slowdowns come from router settings and your internet line.")

Problems, biggest first. For each one:
  - what it is (plain words; an analogy is fine)
  - the evidence (one number, translated: "−80 dBm = very weak")
  - the fix, and who does it (I can, with your OK / you / your ISP)

Checked and fine: short list
Couldn't check: what and why
```

If the user asks for "simple and short", give problems and fixes as two short numbered lists. If they ask what something means, explain with an everyday analogy before the numbers.

## Step 5: Fix, only after a yes

Common fixes and their side effects:

| Fix | Why | Side effect |
|---|---|---|
| Remove a per-device speed cap | Device can use the full line | QoS restart, seconds |
| Smart QoS (ASUS: Adaptive QoS) with **manual** bandwidth at ~90% of measured down/up | Stops lag when someone downloads | Top speed drops ~10%; needs a priority mode (ask; "Work-From-Home" = calls first is a good default) |
| Roaming threshold less aggressive (e.g. −70 → −75 dBm) on the bands phones use (not the mesh backhaul band) | Fewer forced disconnects | Wi-Fi restart ~30 s per band |
| 2.4 GHz width 20 MHz in crowded areas | Less overlap with neighbors | Wi-Fi restart |
| Turn on the fiber box's log | Next drop gets recorded as ISP evidence | None |
| Firmware update | Fixes and security | Reboot, everyone offline minutes. Ask separately. |

How to apply safely:

1. Say what will change and the side effect; wait for yes.
2. **Before clicking Apply/Save, check for native pop-ups.** A JavaScript `alert`/`confirm` freezes browser automation until a human clicks it. Inspect the button's handler for `alert(`/`confirm(` first. If a pop-up is likely, warn the user they may need to click it. For check-only buttons (like "check for updates") you can stub `window.confirm` to return false and capture its text. Never stub it to auto-accept.
3. **Take a fresh screenshot before every coordinate click.** Admin pages shift after reloads, and a stale coordinate can hit a different control, such as an on/off switch.
4. After Apply, wait. A Wi-Fi restart can drop the browser connection. Ping the router until it answers, then **verify by reading the saved value back** from the router, not from the form.
5. Retest with the Step 1 script and report before/after honestly, including trade-offs (for example, slightly lower top speed).
6. Close any browser tabs you opened.

## Step 6: Message for the internet provider

If there are internet drops, a weak fiber signal, or a speed below the plan, give the user a ready-to-send message using `references/isp-message.md`. Fill in:
- the drop times from the router log
- the fiber Rx power
- the measured speed

Give it in the user's language, plus Arabic and English when the provider speaks Arabic.

## Things that need time

Which device uses the most data can't be seen instantly unless the router already tracks it. Offer to turn on its traffic statistics (ASUS: Traffic Analyzer); results appear over the next days.
