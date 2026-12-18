#!/usr/bin/env bash
# Teilt ein großes ISO in <2-GiB-Teile für GitHub-Releases.
# Usage: ./scripts/split-for-release.sh build/MineOS-1.0.0-grassblock-amd64.iso
set -euo pipefail

ISO="${1:-}"
[ -n "$ISO" ] || { echo "Usage: $0 <iso>" >&2; exit 1; }
[ -f "$ISO" ] || { echo "ISO fehlt: $ISO" >&2; exit 1; }

OUT="$(dirname "$ISO")/release-parts"
mkdir -p "$OUT"
rm -f "$OUT"/*.part* "$OUT"/*.sha256 "$OUT"/README.txt

# 1,9 GiB pro Teil – sicher unter GitHubs 2-GiB-Grenze.
split -b 1900m --numeric-suffixes=1 --suffix-length=2 "$ISO" "$OUT/$(basename "$ISO").part"

sha256sum "$ISO" | tee "$OUT/$(basename "$ISO").sha256"

cat > "$OUT/README.txt" <<EOF
MineOS – Release-Assets
=======================

Das Image wurde wegen GitHubs 2-GiB-Asset-Grenze aufgeteilt.

Linux / macOS:
    cat $(basename "$ISO").part* > $(basename "$ISO")
    sha256sum -c $(basename "$ISO").sha256

Windows (CMD):
    copy /b $(basename "$ISO").part* $(basename "$ISO")
    certutil -hashfile $(basename "$ISO") SHA256

Danach wie gewohnt auf USB schreiben bzw. in QEMU booten.
EOF

echo "Teile liegen in $OUT"
ls -lh "$OUT"
