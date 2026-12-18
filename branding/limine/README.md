# MineOS Limine Bootloader Config

`limine.conf` is the Limine counterpart to the GRUB2 theme. Both are riced with the same MineOS palette and Grass-Block wallpaper, so replacing GRUB with Limine keeps the same look and feel.

## Files

- `limine.conf` – Limine menu (KDE, i3, Sway, Advanced, Reboot)
- `../wallpapers/grass-fields.svg` – source wallpaper
- Need a PNG for `wallpaper:` → copy/render `../wallpapers/grass-fields.png` to `/limine/background.png` on the boot partition (see `../render-assets.sh`).

## Replacing GRUB with Limine (Debian)

> Work on a live USB first. Back up EFI files (`cp -a /boot/efi /boot/efi.bak`) and keep GRUB until reboot is verified.

### 1. Install Limine

```bash
sudo apt update
sudo apt install limine        # package name may be "limine" or "limine-bin" depending on release
```

If not in repos, build/install from upstream release tarball and copy `limine.sys` / `limine EFI` binaries into `/boot` or the EFI partition.

### 2. Prepare config on the ESP

Typical Debian EFI layout:

```
/boot/efi/EFI/debian/          # existing GRUB
/boot/efi/EFI/limine/          # new Limine
/boot/limine.conf              # or /boot/efi/EFI/limine/limine.conf
/boot/limine/background.png    # rendered MineOS wallpaper
```

Copy config and wallpaper to the ESP (adjust mount point `/boot/efi`):

```bash
sudo mkdir -p /boot/efi/EFI/limine /boot/efi/limine
sudo cp limine.conf /boot/efi/EFI/limine/limine.conf
sudo cp ../wallpapers/grass-fields.png /boot/efi/limine/background.png
```

Find your root UUID (`blkid /dev/nvme0n1pX` or `lsblk -f`) and replace `REPLACE-ME-ROOT` in `limine.conf` with `UUID=<uuid>`.

### 3. Install Limine to disk / firmware

Legacy BIOS (whole disk):

```bash
sudo limine-install /dev/sda
```

UEFI: copy the Limine EFI binary to the ESP and register a boot entry:

```bash
sudo cp /usr/lib/limine/limine_x64.efi /boot/efi/EFI/limine/limine.efi

# One-time UEFI boot entry via efibootmgr (replace /dev/sda with your disk)
sudo efibootmgr -c -d /dev/sda -p 1 -L "MineOS - Limine" \
  -l '\EFI\limine\limine.efi'
```

Some distro packages also ship `limine-install` that can update firmware entries automatically; check `limine-install --help`.

### 4. Select boot order

```bash
sudo efibootmgr                 # list entries, note Boot#### for Limine and GRUB
sudo efibootmgr -o 000A,0001    # example: Limine first, GRUB second
```

### 5. Reboot, then clean up

If Limine boots and all entries work, disable/remove GRUB boot entry only after successful verification:

```bash
sudo efibootmgr -b 0001 -A     # deactivate GRUB entry (example)
```

## Important: both are riced

The GRUB2 theme (`../grub/`) and this Limine config use the same MineOS tokens (grass `#7CB342`, deep bg `#0E1210`, accent `#A5D66A`) and Grass-Block wallpaper. You can switch between them without changing the visual identity. Only the bootloader-specific config syntax differs.

## Config keys used

- `timeout: 5`, `default_entry: 1`
- `interface_branding`, `interface_branding_colour`
- `wallpaper: boot():/limine/background.png`, `wallpaper_style: stretched`
- `interface_width: 1920`, `interface_height: 1080`
- Menu entries for MineOS (KDE/i3/Sway), Advanced, Reboot

Verify with `limine --help` / upstream docs for your installed Limine version; unknown keys are ignored by older versions.
