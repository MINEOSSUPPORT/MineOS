#!/usr/bin/env bash
# Fügt Release-Teile wieder zusammen und prüft die Checksumme.
# Usage: ./scripts/join-release.sh ./release-parts
set -euo pipefail

DIR="${1:-.}"
cd "$DIR"

PARTS=(*.part*)
[ "${#PARTS[@]}" -gt 0 ] || { echo "Keine .part*-Dateien gefunden" >&2; exit 1; }

ISO_NAME="$(printf '%s\n' "${PARTS[0]}" | sed 's/\.part[0-9][0-9]$//')"
echo "Füge ${#PARTS[@]} Teile zu $ISO_NAME zusammen ..."
cat "${PARTS[@]}" > "$ISO_NAME"

if [ -f "$ISO_NAME.sha256" ]; then
    sha256sum -c "$ISO_NAME.sha256"
else
    sha256sum "$ISO_NAME"
fi
echo "Fertig: $ISO_NAME"
