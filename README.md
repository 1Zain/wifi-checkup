<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/banner-dark.png">
    <img src="assets/banner-light.png" alt="wifi-checkup: find and fix what's slowing your home Wi-Fi" width="100%">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/1Zain/wifi-checkup/releases/latest"><img src="https://img.shields.io/github/v/release/1Zain/wifi-checkup?color=0A7F55&label=release" alt="Latest release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/1Zain/wifi-checkup?color=0A7F55" alt="MIT license"></a>
  <a href="https://agentskills.io"><img src="https://img.shields.io/badge/format-Agent%20Skills-0B1F33" alt="Agent Skills format"></a>
</p>

A skill for Claude that finds and fixes what is slowing down home Wi-Fi and internet.

Ask Claude something like *"my Wi-Fi is slow, check my router"* and it will:

1. **Test your computer's connection:** Wi-Fi signal, delay, packet loss, speed, lag while the line is busy, crowded channels, and the devices on your network. It does this with a built-in script for Mac or Windows.
2. **Read your router** (you sign in yourself):
   - each device's band, signal and speed
   - hidden speed caps and the QoS setup
   - devices being kicked off or moved between bands
   - internet drops in the log
   - port speeds and firmware updates
3. **Read your fiber box (ONU)** if you have one: fiber signal strength, link to the router, errors.
4. **Explain it simply:** problems ranked biggest first, what each means, and what fixes it.
5. **Fix things only after you say yes**, then retest to prove the fix worked.
6. **Write a message for your internet provider** in Arabic and English, with your drop times and signal readings.

It works with any router brand, with detailed notes for ASUS (including ZenWiFi / AiMesh). It runs on Mac and Windows and answers in English or Arabic.

## Safety

- **You sign in, not Claude.** It never types your router or fiber-box password.
- **Read-only until you approve.** Every change is explained first, including side effects like a Wi-Fi restart, and needs your yes.
- **Firmware updates and reboots are always asked about separately.**
- **Your device names, addresses and Wi-Fi name stay private.** They're never sent to outside services.
- **The speed test is the only outside traffic.** It uses Apple's servers on Mac and Cloudflare's on Windows.

## Install

### Claude Code (terminal, desktop app or IDE)

```
/plugin marketplace add 1Zain/wifi-checkup
/plugin install wifi-checkup@wifi-checkup
```

### Claude app (claude.ai, desktop, mobile)

1. Download **wifi-checkup.zip** from the [latest release](https://github.com/1Zain/wifi-checkup/releases/latest).
2. In Claude, open **Settings → Capabilities → Skills** and upload the zip.

Reading the router needs a browser tool, such as Claude in Chrome or Claude Code's built-in browser. The computer tests need a shell (Claude Code).

### Manual

Copy `plugins/wifi-checkup/skills/wifi-checkup` to `~/.claude/skills/wifi-checkup`.

## Use with other AI tools

wifi-checkup uses the open [Agent Skills](https://agentskills.io) format, so it isn't limited to Claude. Other AI agents that support skills, such as OpenAI Codex, GitHub Copilot, Cursor and Gemini CLI, can load it too.

1. Copy the `plugins/wifi-checkup/skills/wifi-checkup` folder to wherever your tool loads skills from (see its docs).
2. Ask something like *"my Wi-Fi is slow, check my router"*.

For the full checkup, the AI needs to be able to:

- **run commands** on your computer, for the Mac or Windows test script, and
- **control a browser**, to read your router and fiber-box pages.

Without a browser, it can still test your computer and explain the results. Chat-only AI websites can't run the scripts or open your router.

So far it has only been tested with Claude. If you try it with another tool, please [open an issue](https://github.com/1Zain/wifi-checkup/issues/new/choose) and tell us how it went.

## Example requests

- "my internet keeps cutting out, can you check the router?"
- "games lag whenever someone downloads something"
- "is −23.8 dBm on my fiber box good?"
- "write a message for my ISP about the drops"

## Run the tests yourself (no Claude needed)

```
bash plugins/wifi-checkup/skills/wifi-checkup/scripts/wifi_check_mac.sh
```

```
powershell -ExecutionPolicy Bypass -File plugins\wifi-checkup\skills\wifi-checkup\scripts\wifi_check_windows.ps1
```

Add `--no-speed` / `-NoSpeed` to skip the speed test.

## Status

- Mac script and ASUS steps: tested on a real ZenWiFi AiMesh network with a fiber ONU.
- Windows script: written for Windows 10/11 but **not yet tested on a real PC**. Reports and fixes are welcome.

## Contributing

This is an open-source project, and issues and pull requests are welcome. Ways to help:

- **Test the Windows script** on a real PC and report what it prints.
- **Add notes for your router or fiber box** using the "Add or improve a router / fiber box" issue form, or send a pull request.
- **Report problems** with the "Problem report" form.

**Send pull requests to the `dev` branch.** `main` holds the released version that people install, and it's updated only when a new version is released.

Read [CONTRIBUTING.md](CONTRIBUTING.md) first. In particular, **remove MAC addresses, public IPs, device and Wi-Fi names, and never post passwords** in issues. Report security or privacy problems privately; see [SECURITY.md](SECURITY.md).

---

## بالعربي

مهارة (Skill) لـ Claude تفحص الواي فاي والانترنت بالبيت، وتلگى شنو دا يبطّئه، وتصلّحه بعد موافقتك.

**شنو تسوي:**
- تفحص إشارة الواي فاي، والتأخير (ping)، والسرعة، واللاگ من يكون الخط مشغول، والأجهزة الموجودة بالشبكة.
- تقرأ إعدادات الراوتر (إنت تسجل الدخول بنفسك): إشارة كل جهاز، حدود السرعة المخفية، الـQoS، الانقطاعات بالسجل، والتحديثات.
- تقرأ جهاز الفايبر (ONU): قوة إشارة الفايبر والربط ويا الراوتر.
- تشرح المشاكل بكلام بسيط، من الأكبر للأصغر، ويا الحل.
- ما تغيّر أي إعداد إلا بعد ما توافق، وبعدها تعيد الفحص حتى تتأكد.
- تكتبلك رسالة جاهزة لشركة الانترنت بالعربي والإنكليزي.

**الأمان:** ما تكتب كلمة السر مالتك أبد، وما تغيّر شي بدون موافقتك، ومعلومات أجهزتك تبقى خاصة.

**التنصيب بـ Claude Code:**

```
/plugin marketplace add 1Zain/wifi-checkup
/plugin install wifi-checkup@wifi-checkup
```

**التنصيب بتطبيق Claude:**
1. نزّل **wifi-checkup.zip** من صفحة [Releases](https://github.com/1Zain/wifi-checkup/releases/latest).
2. افتح **Settings → Capabilities → Skills** وارفع الملف.

**ويا أدوات ذكاء اصطناعي ثانية:** المهارة مكتوبة بصيغة [Agent Skills](https://agentskills.io) المفتوحة، فتشتغل ويا أي أداة تدعم الـSkills، مثل OpenAI Codex وGitHub Copilot وCursor وGemini CLI. انسخ مجلد `plugins/wifi-checkup/skills/wifi-checkup` للمكان اللي الأداة تقرأ منه الـSkills. حتى تسوي الفحص الكامل، لازم الأداة تگدر تشغّل أوامر على جهازك وتتحكم بمتصفح. لحد الآن جربناها ويا Claude بس.

**المساهمة:** المشروع مفتوح المصدر، ونرحب بأي Issue أو Pull Request، خصوصاً تجربة سكربت الويندوز أو إضافة معلومات عن راوترات ثانية. ابعث الـPull Request على فرع `dev`. اقرأ [CONTRIBUTING.md](CONTRIBUTING.md) أول.

## License

MIT
