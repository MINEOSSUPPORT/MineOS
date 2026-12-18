# MineOS GRUB2 Theme

Dark, Grass-Block-themed GRUB2 boot menu for MineOS 0.1 "Grass Block".

## Files

- `theme.txt` – GRUB2 theme definition
- `background.svg` – source background (1920x1080)
- `background.png` – rendered background used by GRUB (generate via `../render-assets.sh`)
- `selected.svg` / `entry.svg` – optional indicator graphics (can be used for custom pixmaps)

## Install

```bash
# 1. Render PNG assets (on a system with rsvg-convert or inkscape)
cd /path/to/MineOS/branding
./render-assets.sh

# 2. Install theme
sudo mkdir -p /usr/share/grub/themes/mineos
sudo cp grub/theme.txt grub/background.png /usr/share/grub/themes/mineos/
# Optional: copy icons/indicators if you extend the theme
sudo cp grub/selected.svg grub/entry.svg /usr/share/grub/themes/mineos/

# 3. Enable theme in /etc/default/grub
# Add or replace:
#   GRUB_THEME="/usr/share/grub/themes/mineos/theme.txt"
#   GRUB_GFXMODE=1920x1080,auto
#   GRUB_GFXPAYLOAD_LINUX=keep

sudoedit /etc/default/grub

# 4. Regenerate GRUB config
# Debian/Ubuntu:
sudo update-grub
# Or manually:
# sudo grub-mkconfig -o /boot/grub/grub.cfg
```

## Notes

- The theme references `background.png` (not the SVG) because GRUB does not render SVG.
- Fonts use DejaVu Sans which is present on most Debian installs (`fonts-dejavu-core`).
- For a fully pixmap-styled menu (selected item box, scrollbar thumb images), add `select_*.png` and `slider_*.png` slices and point the theme to them. The shipped `theme.txt` uses color-based selection for portability.
- Colors follow the MineOS palette: grass `#7CB342`, dark bg `#0E1210`, text `#E8F0E6`.
