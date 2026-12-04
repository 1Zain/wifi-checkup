# wifi-checkup brand

The mark is Wi-Fi waves over a heartbeat line: a **checkup** for your home network.

| File | Use it for |
|---|---|
| `wifi-checkup-icon.svg` / `wifi-checkup-icon-512.png` | App-style icon on light backgrounds, avatars, posts |
| `wifi-checkup-mark-on-dark.svg` | The mark alone on dark backgrounds |
| `wifi-checkup-mark-on-light.svg` | The mark alone on light backgrounds |
| `banner-light.png` / `banner-dark.png` | README header (GitHub picks one to match the reader's theme) |
| `social-preview.png` | GitHub social preview (1280 × 640) |
| `source/*.html` | Editable sources of the banners and social preview |

## Colours

| Name | Hex | Where |
|---|---|---|
| Night navy | `#10294A` → `#0A1A2E` | Icon background (gradient) |
| Ink | `#0B1F33` | Text on light backgrounds |
| Signal mint | `#3DDC97` | Heartbeat line and accent on dark backgrounds |
| Signal green | `#0A7F55` | Accent text on light backgrounds |
| White | `#FFFFFF` | Waves on dark backgrounds |

Contrast (WCAG): mint on navy 9.9:1, green on the light banner 4.7:1, all body text 6.8:1 or more.

## Rules

- On dark backgrounds use the mark alone, not the navy icon: the icon's edge disappears there.
- Keep clear space around the mark of at least the height of the top wave.
- Don't recolour, stretch, rotate or add effects. Don't add faces or hearts to the heartbeat line.

## Type

[Readex Pro](https://fonts.google.com/specimen/Readex+Pro) (SIL Open Font License 1.1) for both Latin and Arabic. The logo SVGs are drawn shapes with no fonts. The banners are rendered from `source/*.html` with headless Chrome at 2×.
