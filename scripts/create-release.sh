#!/usr/bin/env bash
# Erstellt ein öffentliches GitHub-Release und lädt das ISO (ggf. geteilt) hoch.
#
# Usage:
#   GITHUB_TOKEN=ghp_xxx ./scripts/create-release.sh 1.0.0 ./build/MineOS-1.0.0-grassblock-amd64.iso
#
# Der Token wird ausschließlich aus der Umgebung gelesen und nie gespeichert.
set -euo pipefail

VERSION="${1:-}"
ISO="${2:-}"
REPO="${GITHUB_REPOSITORY:-MINEOSSUPPORT/MineOS}"

if [ -z "$VERSION" ] || [ -z "$ISO" ]; then
    echo "Usage: GITHUB_TOKEN=... $0 <version> <iso>" >&2
    exit 1
fi
[ -n "${GITHUB_TOKEN:-}" ] || { echo "GITHUB_TOKEN fehlt" >&2; exit 1; }
[ -f "$ISO" ] || { echo "ISO fehlt: $ISO" >&2; exit 1; }

ISO_ABS="$(cd "$(dirname "$ISO")" && pwd)/$(basename "$ISO")"
NAME="$(basename "$ISO_ABS")"
SIZE="$(stat -c %s "$ISO_ABS")"
echo "[release] $NAME ($(( SIZE / 1024 / 1024 )) MiB) -> $REPO v$VERSION"

sha256sum "$ISO_ABS" > "${ISO_ABS}.sha256"

ASSETS=("$ISO_ABS" "${ISO_ABS}.sha256")

# GitHub erlaubt maximal 2 GiB pro Asset. Größere Images werden geteilt.
if [ "$SIZE" -gt 1900000000 ]; then
    echo "[release] ISO > 1,9 GB – teile in 1900-MiB-Teile"
    PARTS_DIR="$(dirname "$ISO_ABS")/release-parts"
    rm -rf "$PARTS_DIR"
    mkdir -p "$PARTS_DIR"
    split -b 1900m --numeric-suffixes=1 --suffix-length=2 "$ISO_ABS" "$PARTS_DIR/${NAME}.part"
    cp "${ISO_ABS}.sha256" "$PARTS_DIR/"
    cat > "$PARTS_DIR/README.txt" <<EOF
MineOS v$VERSION – Release-Assets
=================================

Das ISO wurde wegen GitHubs 2-GiB-Grenze pro Datei aufgeteilt.

Linux/macOS:
    cat ${NAME}.part* > ${NAME}
    sha256sum -c ${NAME}.sha256

Windows (CMD):
    copy /b ${NAME}.part* ${NAME}
    certutil -hashfile ${NAME} SHA256
EOF
    for f in "$PARTS_DIR"/*; do ASSETS+=("$f"); done
fi

NOTES="$(dirname "$ISO_ABS")/RELEASE_NOTES_generated.md"
cat > "$NOTES" <<EOF
# MineOS v$VERSION „Grass Block"

Debian 13 (trixie) basiertes Live-/Install-Image mit KDE-, i3- und Sway-Rice,
Grass-Block-Branding, GRUB-/Limine-Themes, Welcome-App sowie OneClient und
Prism Launcher.

## Dateien
- \`$NAME\` – bootfähiges Hybrid-ISO
- \`${NAME}.sha256\` – Prüfsumme (\`sha256sum -c\`)

## Schnellstart
\`\`\`sh
sha256sum -c ${NAME}.sha256
# USB:
sudo dd if=${NAME} of=/dev/sdX bs=4M status=progress conv=fsync
\`\`\`

Details: [RELEASE.md](https://github.com/$REPO/blob/main/RELEASE.md)

> Demo-Passwort im Preseed: \`mineos\` – vor produktivem Einsatz ändern!
EOF

API="https://api.github.com/repos/$REPO/releases"
RESP="$(mktemp)"
HTTP="$(curl -sS -o "$RESP" -w '%{http_code}' \
    -H "Authorization: Bearer $GITHUB_TOKEN" \
    -H 'Accept: application/vnd.github+json' \
    "$API" \
    -d "{\"tag_name\":\"v$VERSION\",\"name\":\"MineOS v$VERSION \\\"Grass Block\\\"\",\"body\":$(python3 -c 'import json,sys;print(json.dumps(open(sys.argv[1],encoding="utf-8").read()))' "$NOTES"),\"draft\":false,\"prerelease\":false}")"

if [ "$HTTP" != "201" ]; then
    echo "[release] Fehler beim Anlegen (HTTP $HTTP):" >&2
    cat "$RESP" >&2
    exit 1
fi

UPLOAD_URL="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["upload_url"].split("{")[0])' "$RESP")"
HTML_URL="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["html_url"])' "$RESP")"
echo "[release] Erstellt: $HTML_URL"

for asset in "${ASSETS[@]}"; do
    base="$(basename "$asset")"
    case "$base" in
        *.sha256) mime='text/plain' ;;
        *.txt)    mime='text/plain' ;;
        *.part*)  mime='application/octet-stream' ;;
        *)        mime='application/octet-stream' ;;
    esac
    echo "[release] Upload: $base"
    curl -fsS --retry 3 -H "Authorization: Bearer $GITHUB_TOKEN" \
        -H "Content-Type: $mime" \
        --data-binary "@$asset" \
        "${UPLOAD_URL}?name=$(python3 -c 'import urllib.parse,sys;print(urllib.parse.quote(sys.argv[1]))' "$base")" \
        >/dev/null
done

echo "[release] Fertig: $HTML_URL"
