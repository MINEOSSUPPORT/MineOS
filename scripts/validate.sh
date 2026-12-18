#!/usr/bin/env bash
# MineOS Validierung: Struktur, Syntax, Querverweise.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ERRORS=0
WARNINGS=0

ok()   { printf '  [OK]   %s\n' "$*"; }
warn() { printf '  [WARN] %s\n' "$*"; WARNINGS=$((WARNINGS+1)); }
err()  { printf '  [FAIL] %s\n' "$*"; ERRORS=$((ERRORS+1)); }

PY=""
for candidate in python3 python; do
    if command -v "$candidate" >/dev/null 2>&1; then PY="$candidate"; break; fi
done

echo "=== MineOS Validierung ==="
echo "Root: $ROOT"

echo ""
echo "--- 1. Struktur ---"
for d in branding branding/logo branding/wallpapers branding/grub branding/limine \
         branding/plymouth branding/sddm/MineOS desktop/kde desktop/i3 desktop/sway \
         apps build installer docs preview scripts; do
    [ -d "$ROOT/$d" ] && ok "$d/" || err "$d/ fehlt"
done
for f in README.md VERSION LICENSE build/build.sh build/stage-includes.sh \
         build/auto/config build/config/auto/config; do
    # config/auto ist absichtlich nicht mehr erforderlich
    case "$f" in build/config/auto/config) continue ;; esac
    [ -f "$ROOT/$f" ] && ok "$f" || err "$f fehlt"
done

echo ""
echo "--- 2. Shell-Syntax ---"
# Nur echte Shell-Dateien prüfen (i3/sway 'config' sind keine Shell-Skripte).
while IFS= read -r -d '' f; do
    if bash -n "$f" 2>/dev/null; then ok "${f#$ROOT/}"; else err "Bash-Syntax: ${f#$ROOT/}"; fi
done < <(
    find "$ROOT/scripts" "$ROOT/build" "$ROOT/apps" "$ROOT/branding" "$ROOT/desktop" \
        -type f \( -name '*.sh' -o -name '*.hook.chroot' \) \
        -not -path '*/config/includes.chroot/*' -print0 2>/dev/null
)
for s in "$ROOT/build/auto/build" "$ROOT/build/auto/clean" "$ROOT/build/auto/config" \
         "$ROOT/build/config/hooks/normal/0100-mineos-finalize.hook.chroot"; do
    [ -f "$s" ] || continue
    if sh -n "$s" 2>/dev/null; then ok "${s#$ROOT/} (sh)"; else err "sh-Syntax: ${s#$ROOT/}"; fi
done

echo ""
echo "--- 3. Python-Syntax ---"
if [ -n "$PY" ]; then
    while IFS= read -r -d '' f; do
        if "$PY" -m py_compile "$f" 2>/dev/null; then
            ok "${f#$ROOT/}"
            rm -rf "$(dirname "$f")/__pycache__" 2>/dev/null || true
        else
            err "Python-Syntax: ${f#$ROOT/}"
        fi
    done < <(find "$ROOT/apps" -type f -name '*.py' -print0 2>/dev/null)
else
    warn "kein Python gefunden – Python-Syntax nicht geprüft"
fi

echo ""
echo "--- 4. XML / SVG ---"
if [ -n "$PY" ]; then
    "$PY" - "$ROOT" <<'PY'
import sys, os, xml.etree.ElementTree as ET
root = sys.argv[1]
bad = 0
for dirpath, _, files in os.walk(os.path.join(root, "branding")):
    for name in files:
        # .plymouth ist ein INI-Format, .qml ist QML – keine XML-Dateien.
        if name.lower().endswith(".svg"):
            p = os.path.join(dirpath, name)
            try:
                ET.parse(p)
            except Exception as exc:
                print("  [FAIL] XML: %s (%s)" % (os.path.relpath(p, root), exc))
                bad += 1
if bad == 0:
    print("  [OK]   alle SVG/QML-Dateien parsen")
sys.exit(1 if bad else 0)
PY
    [ $? -eq 0 ] || ERRORS=$((ERRORS+1))
fi

echo ""
echo "--- 5. JSON (Waybar) ---"
if [ -n "$PY" ]; then
    for f in "$ROOT/desktop/i3/waybar/config" "$ROOT/desktop/sway/waybar/config"; do
        [ -f "$f" ] || continue
        if "$PY" -c 'import json,sys; json.load(open(sys.argv[1],encoding="utf-8"))' "$f" 2>/dev/null; then
            ok "${f#$ROOT/}"
        else
            err "Ungültiges JSON: ${f#$ROOT/}"
        fi
    done
fi

echo ""
echo "--- 6. Inhalte / Querverweise ---"
EXCLUDES=(--exclude-dir=.git --exclude-dir=chroot --exclude-dir=binary
          --exclude-dir=cache --exclude-dir=includes.chroot --exclude-dir=packages.chroot
          --exclude-dir=release-parts --exclude='*.iso' --exclude='*.deb')

if grep -RIl "${EXCLUDES[@]}" -E 'TODO|PLACEHOLDER|coming soon|Lorem ipsum' \
        "$ROOT/branding" "$ROOT/desktop" "$ROOT/apps" "$ROOT/build" "$ROOT/docs" >/dev/null 2>&1; then
    grep -RIn "${EXCLUDES[@]}" -E 'TODO|PLACEHOLDER|coming soon|Lorem ipsum' \
        "$ROOT/branding" "$ROOT/desktop" "$ROOT/apps" "$ROOT/build" "$ROOT/docs" | head -10
    err "Platzhalter gefunden"
else
    ok "keine Platzhalter"
fi

if find "$ROOT/branding" -type f \( -iname '*.iso' -o -iname '*.crdownload' \) | grep -q .; then
    warn "ISO/crdownload im Branding-Ordner – stage-includes.sh entfernt es automatisch; bitte nach ~/Desktop/MineOS/iso/ verschieben"
else
    ok "keine ISOs im Branding-Ordner"
fi

for link in \
    "branding/logo/mineos-logo.svg" \
    "branding/logo/mineos-icon.svg" \
    "branding/grub/theme.txt" \
    "branding/limine/limine.conf" \
    "branding/plymouth/mineos.plymouth" \
    "branding/sddm/MineOS/Main.qml" \
    "desktop/i3/config" \
    "desktop/i3/rofi/mineos.rasi" \
    "desktop/sway/config" \
    "apps/mineos-welcome/mineos-welcome.py" \
    "apps/mineos-switch/mineos-switch" \
    "apps/mineos-firstboot/mineos-firstboot.sh" \
    "apps/mineos-theme/mineos-theme" \
    "installer/preseed.cfg" \
    "preview/index.html"; do
    [ -f "$ROOT/$link" ] && ok "$link" || err "$link fehlt"
done

echo ""
echo "--- Ergebnis ---"
printf 'Fehler: %d  Warnungen: %d\n' "$ERRORS" "$WARNINGS"
[ "$ERRORS" -eq 0 ] || exit 1
exit 0
