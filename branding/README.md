# MineOS Branding Assets

All branding for **MineOS 0.1 "Grass Block"** — a Debian-based Linux distro.
Tagline: *Baue dein Desktop. Block für Block.*

> Recycled/composed from scratch — keine fremden Assets. All SVGs, QML, theme files
> and text below were written from scratch for this project. No external downloads,
> no placeholder content, no third-party artwork.

## Directory layout

```
branding/
├── README.md                  # this overview
├── render-assets.sh           # SVG -> PNG renderer (rsvg/inkscape/cairosvg)
├── logo/
│   ├── mineos-logo.svg        # 600x180 full logo: block + wordmark + tagline
│   ├── mineos-icon.svg        # 256x256 app/profile icon, grass block only
│   └── mineos-wordmark.svg    # transparent "MineOS" wordmark
├── wallpapers/
│   ├── grass-fields.svg       # 1920x1080 hero wallpaper
│   ├── block-grid.svg         # 1920x1080 desktop grid wallpaper
│   └── night-blocks.svg       # 1920x1080 night variant
├── grub/
│   ├── theme.txt              # valid GRUB2 theme
│   ├── background.svg         # 1920x1080 source for background.png
│   ├── selected.svg           # optional selection indicator
│   ├── entry.svg              # optional entry indicator
│   └── README.md              # install instructions
├── limine/
│   ├── limine.conf            # Limine menu config (KDE/i3/Sway/Advanced/Reboot)
│   └── README.md              # GRUB -> Limine replacement, EFI, boot entries
├── plymouth/
│   ├── mineos.plymouth        # Plymouth theme descriptor
│   ├── mineos.script          # Plymouth script theme
│   └── README.md              # install instructions
├── sddm/
│   ├── MineOS/
│   │   ├── theme.conf         # SDDM theme config
│   │   ├── Main.qml           # SDDM login UI
│   │   └── metadata.desktop   # theme metadata
│   └── README.md              # install instructions
└── icons/
    └── mineos.svg             # .desktop icon source (16..256 PNG via script)
```

## Generated PNGs (via `./render-assets.sh`)

- `grub/background.png` – 1920x1080 (required by `grub/theme.txt`)
- `limine/background.png` – 1920x1080 (referenced by `limine.conf`)
- `plymouth/mineos-background.png`, `mineos-logo.png`, `mineos-block.png`
- `icons/mineos-16.png`, `mineos-32.png`, `mineos-48.png`, `mineos-64.png`, `mineos-128.png`, `mineos-256.png`
- `wallpapers/grass-fields.png`, `block-grid.png`, `night-blocks.png` – 1920x1080

The script exits 0 with a clear message if no renderer is installed.

## Install targets

| Component | Destination |
|---|---|
| GRUB2 theme | `/usr/share/grub/themes/mineos` + `GRUB_THEME` in `/etc/default/grub` |
| Limine | `/boot/limine.conf` and wallpaper on ESP (`/boot/efi/limine/background.png`) |
| Plymouth | `/usr/share/plymouth/themes/mineos` |
| SDDM | `/usr/share/sddm/themes/MineOS` + `Theme=MineOS` in `/etc/sddm.conf.d/` |
| Desktop icon | `/usr/share/icons/hicolor/{16,32,48,64,128,256}x{16,32,48,64,128,256}/apps/mineos.png` |
| Wallpapers | `/usr/share/backgrounds/mineos/` |

## Color tokens

| Token | Hex | Usage |
|---|---|---|
| grass | `#7CB342` | Logo, block top, primary accents |
| grass-light | `#9CCC65` | Highlights, gradients |
| grass-dark | `#558B2F` | Edges, shadows, outlines |
| dirt | `#8D6E63` | Block sides (light) |
| dirt-dark | `#5D4037` | Block sides (dark), texture |
| bg-deep | `#0E1210` | Main dark background |
| panel | `#161B18` | Panels, GRUB/SDDM boxes |
| surface | `#1D2420` | Elevated surfaces, inputs |
| text | `#E8F0E6` | Primary text |
| accent | `#A5D66A` | Accent text, active states |
| warn | `#F2B94B` | Terminal/palette warning tone |
| sky | `#6AB7FF` | Terminal/palette info tone |

Darkmode-first across all assets.

## Design notes

- Logo: isometric grass block (pixel-art grass top, dirt sides) beside a bold sans-serif wordmark; text uses `font-family` fallbacks and SVG `tspan` accents — no external fonts/URLs.
- All three wallpapers share the same block geometry and palette; the night variant desaturates the grass and adds stars.
- GRUB and Limine are both riced with identical tokens, so switching bootloader preserves the MineOS look.
- Plymouth uses script mode with a floating-block animation; SDDM uses only QtQuick/QtQuick.Controls/SddmComponents.
