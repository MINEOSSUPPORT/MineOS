#!/usr/bin/env bash
# MineOS ISO-Build (live-build). Siehe docs/BUILD.md.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

LOCAL_ISO=""
CLEAN_ONLY=0
OFFLINE=0

usage() {
    cat <<'EOF'
MineOS Build-Script

Usage: ./build.sh [Optionen]

  --local-iso DATEI   lokales Debian-ISO als Apt-Quelle mounten
  --offline           keine Downloads (OneClient muss schon in config/packages.chroot liegen)
  --clean             nur live-build-Arbeitsverzeichnisse aufräumen
  -h, --help          Hilfe
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --local-iso)
            [ "$#" -ge 2 ] || { echo "--local-iso braucht einen Pfad" >&2; exit 1; }
            LOCAL_ISO="$2"; shift 2 ;;
        --offline) OFFLINE=1; shift ;;
        --clean) CLEAN_ONLY=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unbekannte Option: $1" >&2; usage >&2; exit 1 ;;
    esac
done

if [ "$(id -u)" -ne 0 ]; then
    echo "[mineos] Starte mit sudo neu ..."
    exec sudo -E "$0" "$@"
fi

if [ "$CLEAN_ONLY" -eq 1 ]; then
    cd "$SCRIPT_DIR"
    lb clean --purge 2>/dev/null || lb clean || true
    rm -rf "$SCRIPT_DIR/config/includes.chroot" "$SCRIPT_DIR/staged-manifest.txt"
    echo "[mineos] Aufgeräumt."
    exit 0
fi

command -v lb >/dev/null || { echo "live-build fehlt: sudo apt install live-build" >&2; exit 1; }

echo "=== MineOS Build ==="
"$ROOT/scripts/validate.sh"

if command -v rsvg-convert >/dev/null 2>&1; then
    "$ROOT/branding/render-assets.sh"
else
    echo "[mineos] WARNUNG: rsvg-convert fehlt – SVG-Dateien werden direkt verwendet."
    echo "[mineos]         Für GRUB-Hintergrund empfohlen: sudo apt install librsvg2-bin"
fi

MOUNTED=0
if [ -n "$LOCAL_ISO" ]; then
    [ -f "$LOCAL_ISO" ] || { echo "ISO nicht gefunden: $LOCAL_ISO" >&2; exit 1; }
    mkdir -p /mnt/mineos-debian
    mount -o loop,ro "$LOCAL_ISO" /mnt/mineos-debian
    MOUNTED=1
    export MINEOS_LOCAL_MIRROR="file:///mnt/mineos-debian"
    cat > "$SCRIPT_DIR/config/archives/mineos-local.list.chroot" <<'EOF'
deb [trusted=yes] file:///mnt/mineos-debian trixie main contrib non-free non-free-firmware
EOF
    echo "[mineos] Lokales Debian-ISO gemountet: $LOCAL_ISO"
else
    rm -f "$SCRIPT_DIR/config/archives/mineos-local.list.chroot"
fi

cleanup() {
    if [ "$MOUNTED" -eq 1 ]; then
        umount /mnt/mineos-debian 2>/dev/null || true
    fi
}
trap cleanup EXIT

"$SCRIPT_DIR/stage-includes.sh"
MINEOS_OFFLINE="$OFFLINE" "$SCRIPT_DIR/fetch-oneclient.sh"

cd "$SCRIPT_DIR"
lb clean
./auto/config
lb build

shopt -s nullglob
ISOS=(./*.iso)
[ "${#ISOS[@]}" -gt 0 ] || { echo "[mineos] Kein ISO erzeugt!" >&2; exit 1; }
for iso in "${ISOS[@]}"; do
    sha256sum "$iso" > "$iso.sha256"
done
echo "=== Fertig ==="
printf '%s\n' "${ISOS[@]}"
