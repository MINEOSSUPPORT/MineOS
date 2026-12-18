#!/usr/bin/env bash
# Lädt das offizielle OneClient-.deb (Polyfrost) aus dem letzten GitHub-Release.
# Ergebnis liegt in build/config/packages.chroot/ und wird von live-build installiert.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${1:-$SCRIPT_DIR/config/packages.chroot}"
mkdir -p "$DEST"

if [ "${MINEOS_OFFLINE:-0}" = "1" ]; then
    echo "[mineos] Offline-Modus: OneClient wird übersprungen."
    if ls "$DEST"/OneClient*.deb >/dev/null 2>&1; then
        echo "[mineos] Vorhandenes .deb wird verwendet."
    fi
    exit 0
fi

if ls "$DEST"/OneClient*.deb >/dev/null 2>&1 && [ -z "${ONECLIENT_VERSION:-}" ]; then
    echo "[mineos] OneClient-.deb bereits vorhanden – Download übersprungen."
    exit 0
fi

command -v curl >/dev/null || { echo "curl fehlt" >&2; exit 1; }
command -v python3 >/dev/null || { echo "python3 fehlt" >&2; exit 1; }

VERSION="${ONECLIENT_VERSION:-}"
if [ -n "$VERSION" ]; then
    URL="https://github.com/Polyfrost/OneLauncher/releases/download/oneclient-${VERSION}/OneClient_${VERSION}_linux_x86_64.deb"
    CHECKSUM=""
else
    echo "[mineos] Frage GitHub nach dem neuesten OneClient-Release ..."
    META="$(mktemp)"
    curl -fsSL --retry 3 "https://api.github.com/repos/Polyfrost/OneLauncher/releases/latest" -o "$META"
    read -r URL CHECKSUM <<EOF
$(python3 - "$META" <<'PY'
import json, sys
data = json.load(open(sys.argv[1], encoding="utf-8"))
asset = next((a for a in data.get("assets", [])
              if a["name"].endswith("_linux_x86_64.deb")), None)
if not asset:
    sys.exit("Kein passendes OneClient-.deb im Release gefunden")
print(asset["browser_download_url"], asset.get("digest") or "")
PY
)
EOF
    rm -f "$META"
fi

echo "[mineos] Lade $URL"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
curl -fL --retry 3 -o "$TMP/oneclient.deb" "$URL"

if [ -n "$CHECKSUM" ]; then
    EXPECT="${CHECKSUM#sha256:}"
    ACTUAL="$(sha256sum "$TMP/oneclient.deb" | awk '{print $1}')"
    if [ "$EXPECT" != "$ACTUAL" ]; then
        echo "[mineos] FEHLER: SHA256 stimmt nicht ($ACTUAL != $EXPECT)" >&2
        exit 1
    fi
    echo "[mineos] SHA256 geprüft: $ACTUAL"
else
    sha256sum "$TMP/oneclient.deb" | awk '{print "[mineos] SHA256: " $1}'
fi

install -m0644 "$TMP/oneclient.deb" "$DEST/OneClient_linux_x86_64.deb"
echo "[mineos] OneClient bereit in $DEST"
