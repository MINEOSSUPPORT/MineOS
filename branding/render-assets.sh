#!/usr/bin/env bash
# MineOS branding asset renderer
# Renders every SVG in this tree to the PNG sizes needed by GRUB, Limine,
# Plymouth, wallpapers and .desktop icons.
# Tolerant: if no renderer is available it prints a clear message and exits 0.

set -u
cd "$(dirname "$0")" || exit 0

render() {
    # render <input.svg> <output.png> <width> <height>
    local src="$1" out="$2" w="$3" h="$4"
    if [ ! -f "$src" ]; then
        echo "  ! missing source: $src"
        return 1
    fi

    if command -v rsvg-convert >/dev/null 2>&1; then
        rsvg-convert -w "$w" -h "$h" -o "$out" "$src" >/dev/null 2>&1 && return 0
    fi
    if command -v inkscape >/dev/null 2>&1; then
        inkscape --export-type=png --export-filename="$out" \
            --export-width="$w" --export-height="$h" "$src" >/dev/null 2>&1 && return 0
    fi
    if command -v python3 >/dev/null 2>&1; then
        python3 - "$src" "$out" "$w" "$h" <<'PY' >/dev/null 2>&1
import sys
try:
    import cairosvg
except Exception:
    sys.exit(1)
src, out, w, h = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
cairosvg.svg2png(url=src, write_to=out, output_width=w, output_height=h)
PY
        return $?
    fi

    return 1
}

# Detect at least one renderer up front
HAVE_RENDERER=0
command -v rsvg-convert >/dev/null 2>&1 && HAVE_RENDERER=1
command -v inkscape >/dev/null 2>&1 && HAVE_RENDERER=1
if [ "$HAVE_RENDERER" -eq 0 ] && command -v python3 >/dev/null 2>&1; then
    if python3 -c "import cairosvg" >/dev/null 2>&1; then
        HAVE_RENDERER=1
    fi
fi

if [ "$HAVE_RENDERER" -eq 0 ]; then
    echo "MineOS render-assets.sh: no SVG renderer found."
    echo "Install one of: librsvg2-bin (rsvg-convert), inkscape, or python3-cairosvg."
    echo "Skipping PNG generation. Existing PNGs are left untouched. Exiting 0."
    exit 0
fi

echo "MineOS render-assets.sh: rendering PNG assets..."

# GRUB background (must be named background.png for theme.txt)
mkdir -p grub
render grub/background.svg grub/background.png 1920 1080 && echo "  ok grub/background.png" || echo "  failed grub/background.png"

# Plymouth splash assets
mkdir -p plymouth
render grub/background.svg plymouth/mineos-background.png 1920 1080 && echo "  ok plymouth/mineos-background.png" || echo "  failed plymouth/mineos-background.png"
render logo/mineos-wordmark.svg plymouth/mineos-logo.png 600 180 && echo "  ok plymouth/mineos-logo.png" || echo "  failed plymouth/mineos-logo.png"
render logo/mineos-icon.svg plymouth/mineos-block.png 256 256 && echo "  ok plymouth/mineos-block.png" || echo "  failed plymouth/mineos-block.png"

# Limine wallpaper (copy of hero wallpaper PNG)
mkdir -p limine
render wallpapers/grass-fields.svg limine/background.png 1920 1080 && echo "  ok limine/background.png" || echo "  failed limine/background.png"

# Desktop icons
mkdir -p icons
for size in 16 32 48 64 128 256; do
    render icons/mineos.svg "icons/mineos-${size}.png" "$size" "$size" \
        && echo "  ok icons/mineos-${size}.png" \
        || echo "  failed icons/mineos-${size}.png"
done

# Wallpapers
for name in grass-fields block-grid night-blocks; do
    render "wallpapers/${name}.svg" "wallpapers/${name}.png" 1920 1080 \
        && echo "  ok wallpapers/${name}.png" \
        || echo "  failed wallpapers/${name}.png"
done

echo "MineOS render-assets.sh: done."
exit 0
