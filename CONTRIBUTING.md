# Contributing to wifi-checkup

Thanks for helping! Issues and pull requests are welcome from everyone, whether it's a typo fix or support for a new router brand.

## Good ways to help

- **Test the Windows script** on a real PC and report what it prints. It hasn't been tested on real hardware yet.
- **Add notes for a router or fiber box** you own: where its device list, QoS, log and firmware pages are, and what the values look like.
- **Report a problem**: the skill misread something, gave wrong advice, or a script failed.
- **Improve the wording** of reports, explanations or the Arabic/English ISP messages.

Not sure where to start? Look for issues labeled **good first issue** or **help wanted**.

## Privacy first

Network output contains private details. **Before you paste anything into an issue or pull request, remove:**

- MAC addresses (like `a1:b2:c3:d4:e5:f6`)
- your public IP address
- device names, Wi-Fi network names, and serial numbers
- **any password, ever**

Local addresses like `192.168.1.1` are fine to keep.

## Project layout

```
.claude-plugin/marketplace.json          ← makes this repo installable in Claude Code
plugins/wifi-checkup/.claude-plugin/plugin.json
plugins/wifi-checkup/skills/wifi-checkup/
├── SKILL.md                             ← the steps Claude follows
├── scripts/
│   ├── wifi_check_mac.sh                ← computer tests (macOS)
│   └── wifi_check_windows.ps1           ← computer tests (Windows)
└── references/
    ├── good-vs-bad.md                   ← what numbers mean
    ├── router-asus.md                   ← ASUS details
    ├── router-other.md                  ← other brands
    ├── fiber-onu.md                     ← fiber boxes / modems
    └── isp-message.md                   ← messages for the internet provider
```

## Making a change

1. Fork the repo and create a branch.
2. Make your change.
3. Test what you touched:
   - Mac script: `bash -n scripts/wifi_check_mac.sh`, then run it.
   - Windows script: run it in Windows PowerShell 5.1, and PowerShell 7 if you have it.
   - Plugin files: `claude plugin validate .` from the repo root, if you have Claude Code.
4. Open a pull request and fill in the template, including what you tested on (OS, router model, firmware).

### Adding a router or fiber-box brand

- Create `references/router-<brand>.md` (or add to `fiber-onu.md`), and link it from Step 2 or 3 in `SKILL.md`.
- Say which model and firmware you tested on. Mark anything you're unsure about as "usually" or "may vary".
- Include the pitfalls: pop-ups on Apply buttons, pages that reload, settings that restart Wi-Fi.

## Rules every change must keep

These protect people's home networks and accounts:

- **The user signs in.** The skill never types passwords.
- **Read-only by default.** Every settings change is explained, with its side effects, and needs the user's yes.
- **Firmware updates and reboots are always asked about separately.**
- **Never auto-accept** browser pop-ups or certificate warnings for the user.
- **No personal data leaves the network.** The only outside traffic is the speed test.

Pull requests that weaken these won't be merged.

## Writing style

- Plain words for non-technical people. Explain *why*, not only *what*.
- Translate numbers into good / OK / bad (see `good-vs-bad.md`).
- Keep `SKILL.md` short; put details in `references/`.

## Releases

For user-facing changes, bump `version` in both `plugin.json` and `marketplace.json`. The maintainer publishes releases with an updated `wifi-checkup.zip`.

## Code of conduct

By taking part you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

---

### بالعربي

نرحب بأي مساعدة: تجربة سكربت الويندوز، إضافة معلومات عن راوترات أو أجهزة فايبر ثانية، الإبلاغ عن مشكلة، أو تحسين الترجمة.

**مهم:** قبل ما تنشر أي نتيجة، امسح عناوين الـMAC، والـIP العام، وأسماء الأجهزة والشبكة، ولا تنشر أي كلمة سر أبداً.
