#!/usr/bin/env bash
# Optionaler Wechsel von GRUB auf Limine (im Live-System oder nach Installation).
# Usage: sudo ./install-limine.sh /dev/sdX
set -euo pipefail

TARGET="${1:-}"
SRC="/usr/share/mineos/boot/limine"

if [ "$(id -u)" -ne 0 ]; then
    echo "Bitte mit sudo starten." >&2
    exit 1
fi

if [ -z "$TARGET" ]; then
    echo "Zielgerät fehlt. Beispiel: sudo $0 /dev/sda" >&2
    lsblk -o NAME,SIZE,TYPE,MOUNTPOINT 2>/dev/null || true
    exit 1
fi

case "$TARGET" in
    /dev/sd[a-z]|/dev/nvme[0-9]n[0-9]|/dev/vd[a-z]) ;;
    *) echo "Refuse: $TARGET sieht nicht wie eine ganze Platte aus." >&2; exit 1 ;;
esac

command -v limine >/dev/null 2>&1 || {
    echo "limine ist nicht installiert."
    echo "  Debian: sudo apt install limine  (Trixie: ggf. aus backports/sid)"
    echo "  Sonst:  https://github.com/limine-bootloader/limine/releases"
    exit 1
}

[ -f "$SRC/limine.conf" ] || { echo "$SRC/limine.conf fehlt" >&2; exit 1; }

mkdir -p /boot/limine
cp -a "$SRC/." /boot/limine/

# Platzhalter im Kernel-Cmdline durch die echte Root-UUID ersetzen.
ROOT_UUID="$(findmnt -no UUID -T / 2>/dev/null || true)"
if [ -n "$ROOT_UUID" ]; then
    sed "s|REPLACE-ME-ROOT|$ROOT_UUID|g" "$SRC/limine.conf" > /boot/limine/limine.conf
    echo "Root-UUID eingesetzt: $ROOT_UUID"
else
    echo "WARNUNG: Root-UUID nicht ermittelt – bitte limine.conf manuell anpassen."
fi

echo "Limine wird auf $TARGET installiert – EFI + BIOS."
read -r -p "Wirklich fortfahren? [y/N] " answer
case "$answer" in
    y|Y|yes|YES) ;;
    *) echo "Abgebrochen."; exit 0 ;;
esac

limine-install "$TARGET"

cat <<'EOF'

Fertig. Limine nutzt /boot/limine/limine.conf im MineOS-Look.

Zurück zu GRUB:
  sudo grub-install /dev/sdX
  sudo update-grub

Hinweis: Bei Secure Boot muss Limine ggf. eingetragen oder Secure Boot
deaktiviert werden. Vorher UEFI-Bootreihenfolge prüfen: efibootmgr -v
EOF
