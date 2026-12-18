# MineOS Plymouth Boot Theme

Dark splash with a floating Grass Block and the MineOS wordmark.

## Files

- `mineos.plymouth` – theme descriptor
- `mineos.script` – Plymouth script module
- `mineos-background.png`, `mineos-logo.png`, `mineos-block.png` – rendered via `../render-assets.sh`

Source SVGs: `../grub/background.svg`, `../logo/mineos-wordmark.svg`, `../logo/mineos-icon.svg`.

## Install

```bash
cd /path/to/MineOS/branding
./render-assets.sh                 # generates the PNGs in plymouth/

sudo mkdir -p /usr/share/plymouth/themes/mineos
sudo cp plymouth/mineos.plymouth plymouth/mineos.script \
        plymouth/*.png /usr/share/plymouth/themes/mineos/

# Select theme
sudo plymouth-set-default-theme -R mineos
# or edit /usr/share/plymouth/themes/default.plymouth manually
```

To see it at next boot, ensure the initramfs includes Plymouth and the kernel cmdline has `splash` (no `quiet` needed for messages). Rebuild initramfs after install:

```bash
sudo update-initramfs -u
```

## Notes

- Script mode was chosen for portability; no external image libraries required beyond Plymouth itself.
- Theme follows MineOS tokens: background `#0E1210` / `#1D2420`, grass `#7CB342`, accent `#A5D66A`.
- `RefreshCallback` animates a subtle float; `ProgressCallback` shifts the block gently with boot progress.
