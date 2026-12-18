#!/usr/bin/env bash
# apply-kde-rice.sh – wendet den MineOS-KDE-Rice idempotent an.
# Funktioniert auf Debian trixie mit Plasma 5 und Plasma 6.
set -u

SCRIPT_NAME="$(basename "$0")"
LOG_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/mineos"
LOG_FILE="$LOG_DIR/apply-kde-rice.log"
mkdir -p "$LOG_DIR" || true
: > "$LOG_FILE" 2>/dev/null || true

log() {
    local msg="[$(date '+%Y-%m-%d %H:%M:%S')] $*"
    printf '%s\n' "$msg"
    printf '%s\n' "$msg" >> "$LOG_FILE" 2>/dev/null || true
}

run() {
    log "RUN: $*"
    "$@" >> "$LOG_FILE" 2>&1 || log "WARN: '$*' fehlgeschlagen (ignoriert)"
}

have() { command -v "$1" >/dev/null 2>&1; }

MODE="dark"
if [ "${1:-}" = "--light" ] || [ "${MINEOS_THEME:-dark}" = "light" ]; then
    MODE="light"
fi
SCHEME="MineOS"
[ "$MODE" = "light" ] && SCHEME="MineOS-Light"
log "Starte $SCRIPT_NAME – Modus: $MODE, Schema: $SCHEME"

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
mkdir -p "$CONFIG_DIR" \
         "$CONFIG_DIR/mineos" \
         "$CONFIG_DIR/gtk-3.0" \
         "$CONFIG_DIR/gtk-4.0" \
         "$CONFIG_DIR/qt5ct" \
         "$CONFIG_DIR/qt6ct" \
         "$CONFIG_DIR/autostart" 2>/dev/null || true

# Farbschema über offizielles Plasma-Tool, Fallback: kdeglobals direkt schreiben.
if have plasma-apply-colorscheme; then
    run plasma-apply-colorscheme "$SCHEME"
else
    log "plasma-apply-colorscheme nicht gefunden – Fallback kdeglobals"
    KDEGLOBALS="$CONFIG_DIR/kdeglobals"
    {
        printf '[General]\n'
        printf 'ColorScheme=%s\n' "$SCHEME"
        printf '\n[Colors:View]\n'
        if [ "$MODE" = "dark" ]; then
            printf 'BackgroundNormal=14,18,16\nForegroundNormal=232,240,230\n'
        else
            printf 'BackgroundNormal=248,250,247\nForegroundNormal=28,38,30\n'
        fi
        printf '\n[Colors:Selection]\n'
        printf 'BackgroundNormal=124,179,66\nForegroundNormal=%s\n' \
            "$([ "$MODE" = "dark" ] && printf '14,18,16' || printf '255,255,255')"
    } > "$KDEGLOBALS" 2>/dev/null || true
fi

# Wallpaper (PNG bevorzugt, SVG als Fallback).
WALLPAPER="/usr/share/mineos/branding/wallpapers/grass-fields.png"
[ -f "$WALLPAPER" ] || WALLPAPER="/usr/share/mineos/branding/wallpapers/grass-fields.svg"
if have plasma-apply-wallpaperimage; then
    if [ -f "$WALLPAPER" ]; then
        run plasma-apply-wallpaperimage "$WALLPAPER"
    else
        log "WARN: Kein Wallpaper unter /usr/share/mineos/branding/wallpapers gefunden"
    fi
else
    log "plasma-apply-wallpaperimage nicht gefunden – Wallpaper wird übersprungen"
fi

# Icons: Papirus bevorzugt, sonst Breeze-Dark (dunkel) / Breeze (hell).
ICON_THEME="breeze"
if [ -d /usr/share/icons/Papirus ] || [ -d "$HOME/.local/share/icons/Papirus" ]; then
    ICON_THEME="Papirus"
elif [ -d /usr/share/icons/Breeze-Dark ] || [ -d "$HOME/.local/share/icons/Breeze-Dark" ]; then
    ICON_THEME="Breeze-Dark"
fi
if have kwriteconfig5; then run kwriteconfig5 --file kdeglobals --group Icons --key Theme "$ICON_THEME"; fi
if have kwriteconfig6; then run kwriteconfig6 --file kdeglobals --group Icons --key Theme "$ICON_THEME"; fi

# Cursor: Breeze – für beide Plasma-Generationen setzen.
if have kwriteconfig5; then run kwriteconfig5 --file kdeglobals --group General --key cursorTheme Breeze; fi
if have kwriteconfig6; then run kwriteconfig6 --file kdeglobals --group General --key cursorTheme Breeze; fi
printf '[General]\ncursorTheme=Breeze\nsize=24\n' > "$CONFIG_DIR/.icons/default/index.theme" 2>/dev/null || true
mkdir -p "$CONFIG_DIR/.icons/default" 2>/dev/null || true
printf '[Icon Theme]\nName=Default\nInherits=Breeze\n' > "$CONFIG_DIR/.icons/default/index.theme" 2>/dev/null || true

# Schrift: Inter mit Noto Sans als Fallback.
FONT_ENTRY="Inter,10,-1,5,50,0,0,0,0,0"
FONT_FALLBACK="Noto Sans,10,-1,5,50,0,0,0,0,0"
for KC in kwriteconfig5 kwriteconfig6; do
    if have "$KC"; then
        run "$KC" --file kdeglobals --group General --key font "$FONT_ENTRY"
        run "$KC" --file kdeglobals --group General --key menuFont "$FONT_FALLBACK"
        run "$KC" --file kdeglobals --group General --key toolBarFont "$FONT_FALLBACK"
        run "$KC" --file kdeglobals --group WM --key activeFont "$FONT_ENTRY"
    fi
done

# Panel unten und kompakt – idempotent via kwriteconfig.
if have kwriteconfig5; then
    run kwriteconfig5 --file plasmapanelrc --group General --key panelPosition bottom
    run kwriteconfig5 --file plasmapanelrc --group General --key height 40
fi
if have kwriteconfig6; then
    run kwriteconfig6 --file plasmapanelrc --group General --key panelPosition bottom
    run kwriteconfig6 --file plasmapanelrc --group General --key height 40
fi
if have kwriteconfig5; then run kwriteconfig5 --file plasma-org.kde.plasma.desktop-appletsrc --group General --key panelPosition bottom; fi
if have kwriteconfig6; then run kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group General --key panelPosition bottom; fi

# KWin-Effekte: dezente Transparenz + smoother Animation, keine Overdraw-Effekte.
for KC in kwriteconfig5 kwriteconfig6; do
    if have "$KC"; then
        run "$KC" --file kwinrc --group Compositing --key Enabled true
        run "$KC" --file kwinrc --group Compositing --key OpenGLBackend OpenGL2
        run "$KC" --file kwinrc --group Plugins --key blurEnabled true
        run "$KC" --file kwinrc --group Plugins --key glideEnabled true
        run "$KC" --file kwinrc --group Plugins --key magicLampEnabled false
        run "$KC" --file kwinrc --group Plugins --key wobblyWindowsEnabled false
        run "$KC" --file kwinrc --group Effect-Blur --key BlurStrength 8
    fi
done

# SDDM: MineOS-Session als Standard vorschlagen (nur Hinweis, keine Root-Änderung).
SDDM_DIR="/usr/share/sddm/themes/MineOS"
if [ -d "$SDDM_DIR" ]; then
    log "SDDM-MineOS-Theme gefunden: $SDDM_DIR"
else
    log "Hinweis: SDDM-Theme MineOS ist nicht installiert – Standard-SDDM wird verwendet"
fi
printf '[Session]\nDisplay=plasma\n' > "$CONFIG_DIR/mineos/session-hint" 2>/dev/null || true

# Qt5/Qt6 Darkmode (qt5ct / qt6ct).
for TOOL in qt5ct qt6ct; do
    CONF="$CONFIG_DIR/${TOOL}.conf"
    if have "$TOOL" || [ -f "$CONF" ]; then
        {
            printf '[Appearance]\n'
            printf 'style=%s\n' "$([ "$MODE" = "dark" ] && printf 'Fusion' || printf 'Fusion')"
            printf 'palette=%s\n' "$([ "$MODE" = "dark" ] && printf 'MineOS-Dark' || printf 'MineOS-Light')"
            printf 'use_custom_palette=true\n'
        } > "$CONF" 2>/dev/null || true
    fi
done

# GTK 3/4 Darkmode.
GTK_THEME="Adwaita-dark"
[ "$MODE" = "light" ] && GTK_THEME="Adwaita"
printf '[Settings]\ngtk-theme-name=%s\ngtk-application-prefer-dark-theme=%s\ngtk-font-name=Inter 10\ngtk-icon-theme-name=%s\n' \
    "$GTK_THEME" "$([ "$MODE" = "dark" ] && printf 'true' || printf 'false')" "$ICON_THEME" \
    > "$CONFIG_DIR/gtk-3.0/settings.ini" 2>/dev/null || true
printf '[Settings]\ngtk-theme-name=%s\ngtk-application-prefer-dark-theme=%s\ngtk-font-name=Inter 10\ngtk-icon-theme-name=%s\n' \
    "$GTK_THEME" "$([ "$MODE" = "dark" ] && printf 'true' || printf 'false')" "$ICON_THEME" \
    > "$CONFIG_DIR/gtk-4.0/settings.ini" 2>/dev/null || true

# gsettings / GLib color-scheme (mit Fallback, falls dconf fehlt).
if have gsettings; then
    run gsettings set org.gnome.desktop.interface color-scheme "$([ "$MODE" = "dark" ] && printf 'prefer-dark' || printf 'prefer-light')"
    run gsettings set org.gnome.desktop.interface gtk-theme "$GTK_THEME"
    run gsettings set org.gnome.desktop.interface icon-theme "$ICON_THEME"
    run gsettings set org.gnome.desktop.interface cursor-theme Breeze
    if [ "$MODE" = "dark" ]; then
        run gsettings set org.gnome.desktop.interface document-font-name 'Noto Sans 10'
    else
        run gsettings set org.gnome.desktop.interface document-font-name 'Noto Sans 10'
    fi
fi

# Marker für其余 Anwendungen.
printf '%s\n' "$MODE" > "$CONFIG_DIR/mineos/theme" 2>/dev/null || true
log "Fertig. Marker theme=$MODE gesetzt. Log: $LOG_FILE"
exit 0
