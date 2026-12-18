#!/usr/bin/env bash
# MineOS ISO-Build (live-build). Siehe docs/BUILD.md.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

LOCAL_ISO=""
CLEAN_ONLY=0
OFFLINE=0
WORK_DIR=""

usage() {
    cat <<'EOF'
MineOS Build-Script

Usage: ./build.sh [Optionen]

  --local-iso DATEI   lokales Debian-ISO als Apt-Quelle mounten
  --work-dir ORDNER   live-build im nativen Verzeichnis ausführen (WSL: /root/mineos-build)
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
        --work-dir)
            [ "$#" -ge 2 ] || { echo "--work-dir braucht einen Pfad" >&2; exit 1; }
            WORK_DIR="$2"; shift 2 ;;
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

# Unter WSL liegt das Projekt auf /mnt/c (drvfs). Dort funktioniert chroot nicht
# zuverlässig. Mit --work-dir wird stattdessen im nativen WSL-FS gebaut.
BUILD_DIR="$SCRIPT_DIR"
if [ -n "$WORK_DIR" ]; then
    BUILD_DIR="$WORK_DIR"
    mkdir -p "$BUILD_DIR/config/includes.chroot" "$BUILD_DIR/config/packages.chroot"
    cp -a "$SCRIPT_DIR/auto" "$BUILD_DIR/" 2>/dev/null || true
    cp -a "$SCRIPT_DIR/includes" "$BUILD_DIR/" 2>/dev/null || true
    for d in "$SCRIPT_DIR"/config/*; do
        [ -e "$d" ] || continue
        # Generierte live-build-Dateien NICHT übernehmen – sie enthalten ggf. alte
        # Mirror-Werte (z. B. file:///mnt/mineos-debian) und werden von auto/config neu erzeugt.
        case "$(basename "$d")" in
            includes.chroot|packages.chroot|binary|chroot|common|source|bootstrap|cache|staged-manifest.txt|mineos-local.list.chroot) continue ;;
            binary_*|chroot_apt|includes|includes.binary*|packages|packages.binary) continue ;;
        esac
        cp -a "$d" "$BUILD_DIR/config/" 2>/dev/null || true
    done
    echo "[mineos] Arbeitsverzeichnis: $BUILD_DIR"
fi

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
    if ! mountpoint -q /mnt/mineos-debian; then
        mount -o loop,ro "$LOCAL_ISO" /mnt/mineos-debian
        MOUNTED=1
    fi
    export MINEOS_LOCAL_MIRROR="file:///mnt/mineos-debian"
    cat > "$BUILD_DIR/config/archives/mineos-local.list.chroot" <<'EOF'
deb [trusted=yes] file:///mnt/mineos-debian trixie main contrib
EOF
    echo "[mineos] Lokales Debian-ISO gemountet: $LOCAL_ISO"
else
    rm -f "$BUILD_DIR/config/archives/mineos-local.list.chroot"
fi

cleanup() {
    if [ "$MOUNTED" -eq 1 ]; then
        umount /mnt/mineos-debian 2>/dev/null || true
    fi
}
trap cleanup EXIT

MINEOS_ROOT="$ROOT" MINEOS_BUILD_DIR="$BUILD_DIR" "$SCRIPT_DIR/stage-includes.sh"

# Vorhandenes OneClient-.deb übernehmen, damit der Offline-Modus im Arbeitsverzeichnis funktioniert.
mkdir -p "$BUILD_DIR/config/packages.chroot"
cp -a "$SCRIPT_DIR"/config/packages.chroot/*.deb "$BUILD_DIR/config/packages.chroot/" 2>/dev/null || true
MINEOS_OFFLINE="$OFFLINE" "$SCRIPT_DIR/fetch-oneclient.sh" "$BUILD_DIR/config/packages.chroot"

cd "$BUILD_DIR"
lb clean
./auto/config
lb build

shopt -s nullglob
ISOS=(./*.iso)
[ "${#ISOS[@]}" -gt 0 ] || { echo "[mineos] Kein ISO erzeugt!" >&2; exit 1; }
for iso in "${ISOS[@]}"; do
    sha256sum "$iso" > "$iso.sha256"
    if [ "$BUILD_DIR" != "$SCRIPT_DIR" ]; then
        install -m0644 "$iso" "$SCRIPT_DIR/$(basename "$iso")"
        install -m0644 "$iso.sha256" "$SCRIPT_DIR/$(basename "$iso.sha256")"
    fi
done
echo "=== Fertig ==="
printf '%s\n' "${ISOS[@]}"
