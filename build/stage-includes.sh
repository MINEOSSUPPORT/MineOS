#!/usr/bin/env bash
# Staging: eine Quelle -> live-build includes.chroot
# Kopiert branding/, desktop/, apps/, installer/ und build/includes/ an ihre Zielpfade.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# MINEOS_ROOT zeigt auf die Quelle, MINEOS_BUILD_DIR auf das live-build-Verzeichnis.
# So kann unter WSL in ein natives Verzeichnis (außerhalb /mnt/c) gestaget werden.
ROOT="${MINEOS_ROOT:-$(cd "$SCRIPT_DIR/.." && pwd)}"
BUILD_DIR="${MINEOS_BUILD_DIR:-$SCRIPT_DIR}"
DEST="$BUILD_DIR/config/includes.chroot"
MANIFEST="$BUILD_DIR/staged-manifest.txt"

echo "[mineos] Staging nach $DEST"

if [ -d "$DEST" ]; then
    rm -rf "$DEST"
fi
mkdir -p \
    "$DEST/usr/share/mineos/branding" \
    "$DEST/usr/share/mineos/kde" \
    "$DEST/usr/share/mineos/desktops/i3" \
    "$DEST/usr/share/mineos/desktops/sway" \
    "$DEST/usr/share/mineos/apps" \
    "$DEST/usr/share/mineos/installer" \
    "$DEST/usr/share/mineos/boot/limine" \
    "$DEST/usr/share/grub/themes/mineos" \
    "$DEST/usr/share/plymouth/themes/mineos" \
    "$DEST/usr/share/sddm/themes/MineOS" \
    "$DEST/usr/share/applications" \
    "$DEST/etc/skel/.config/autostart" \
    "$DEST/etc/skel/.config/mineos" \
    "$DEST/usr/bin"

copy_dir() {
    src="$1"; dst="$2"
    if [ -d "$src" ]; then
        cp -a "$src/." "$dst/"
    else
        echo "[mineos] WARNUNG: $src fehlt – übersprungen" >&2
    fi
}

copy_dir "$ROOT/branding"                 "$DEST/usr/share/mineos/branding"
copy_dir "$ROOT/desktop/kde"              "$DEST/usr/share/mineos/kde"
copy_dir "$ROOT/desktop/i3"               "$DEST/usr/share/mineos/desktops/i3"
copy_dir "$ROOT/desktop/sway"             "$DEST/usr/share/mineos/desktops/sway"
copy_dir "$ROOT/apps"                     "$DEST/usr/share/mineos/apps"
copy_dir "$ROOT/installer"                "$DEST/usr/share/mineos/installer"
copy_dir "$ROOT/branding/grub"            "$DEST/usr/share/grub/themes/mineos"
copy_dir "$ROOT/branding/plymouth"        "$DEST/usr/share/plymouth/themes/mineos"
copy_dir "$ROOT/branding/sddm/MineOS"     "$DEST/usr/share/sddm/themes/MineOS"
copy_dir "$ROOT/branding/limine"          "$DEST/usr/share/mineos/boot/limine"

# Sicherheitsnetz: heruntergeladene ISOs gehören nicht ins Image
find "$DEST" -type f \( -iname '*.iso' -o -iname '*.crdownload' \) -delete 2>/dev/null || true

# Eigene ausführbare Tools nach /usr/bin
install_tool() {
    src="$1"; name="$2"; shebang="$3"
    if [ -f "$src" ]; then
        install -Dm0755 "$src" "$DEST/usr/bin/$name"
        if ! head -n 1 "$DEST/usr/bin/$name" | grep -q '^#!'; then
            tmp="$(mktemp)"
            printf '%s\n' "$shebang" > "$tmp"
            cat "$DEST/usr/bin/$name" >> "$tmp"
            mv "$tmp" "$DEST/usr/bin/$name"
            chmod 0755 "$DEST/usr/bin/$name"
        fi
    else
        echo "[mineos] WARNUNG: $src fehlt – $name wird nicht installiert" >&2
    fi
}

install_tool "$ROOT/apps/mineos-welcome/mineos-welcome.py"   "mineos-welcome"     '#!/usr/bin/env python3'
install_tool "$ROOT/apps/mineos-switch/mineos-switch"        "mineos-switch"      '#!/usr/bin/env bash'
install_tool "$ROOT/apps/mineos-firstboot/mineos-firstboot.sh" "mineos-firstboot"  '#!/usr/bin/env bash'
if [ -f "$ROOT/apps/mineos-theme/mineos-theme" ]; then
    install_tool "$ROOT/apps/mineos-theme/mineos-theme" "mineos-theme" '#!/usr/bin/env bash'
fi
install_tool "$ROOT/desktop/kde/scripts/apply-kde-rice.sh" "mineos-apply-kde" '#!/usr/bin/env bash'

# Desktop-Dateien: alle in /usr/share/applications, Welcome zusätzlich im Autostart
while IFS= read -r -d '' f; do
    install -Dm0644 "$f" "$DEST/usr/share/applications/$(basename "$f")"
done < <(find "$ROOT/apps" "$ROOT/desktop/kde/autostart" -type f -name '*.desktop' -print0 2>/dev/null || true)

if [ -f "$ROOT/desktop/kde/autostart/mineos-welcome.desktop" ]; then
    install -Dm0644 "$ROOT/desktop/kde/autostart/mineos-welcome.desktop" \
        "$DEST/etc/skel/.config/autostart/mineos-welcome.desktop"
fi

# Preseed für den Debian-Installer
if [ -f "$ROOT/installer/preseed.cfg" ]; then
    install -Dm0644 "$ROOT/installer/preseed.cfg" "$DEST/usr/share/mineos/installer/preseed.cfg"
fi

# Direkt gestagtMaintenance-Dateien (GRUB/SDDM/os-release/GTK) alsoverlay
if [ -d "$SCRIPT_DIR/includes" ]; then
    cp -a "$SCRIPT_DIR/includes/." "$DEST/"
fi

# Windows-Zeilenenden entschärfen – Bash/Python im Live-System sonst fehlerhaft.
find "$DEST" -type f \( \
    -name '*.sh' -o -name '*.py' -o -name '*.desktop' -o -name 'config' \
    -o -name '*.rasi' -o -name '*.css' -o -name '*.conf' -o -name '*.cfg' \
    -o -name 'theme.txt' -o -name '*.colors' -o -name '*.qml' -o -name '*.script' \
    -o -name '*.plymouth' -o -name '*.list.chroot' -o -name '*.ini' \
    \) -exec sed -i 's/\r$//' {} + 2>/dev/null || true

find "$DEST" -type f -name 'mineos-*' -exec chmod 0755 {} + 2>/dev/null || true

find "$DEST" -type f | sed "s|^$DEST/||" | sort > "$MANIFEST"
echo "[mineos] Staging fertig: $(wc -l < "$MANIFEST") Dateien."
