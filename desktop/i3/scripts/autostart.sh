#!/usr/bin/env bash
# MineOS i3-Autostart-Helfer
# Startet nur Programme, die installiert sind.
# Wird von i3 via exec_always aufgerufen.

set -u

have_cmd() {
  command -v "$1" >/dev/null 2>&1
}

run_once() {
  local cmd="$1"
  shift || true
  if have_cmd "$cmd"; then
    # Verhindert doppelte Instanzen bei i3 reload/restart
    if have_cmd pgrep; then
      pgrep -u "$USER" -x "$cmd" >/dev/null 2>&1 && return 0
    fi
    "$cmd" "$@" >/dev/null 2>&1 &
  fi
}

# XDG-Benutzerverzeichnisse/Umgebung (falls vorhanden)
if have_cmd dex; then
  dex --autostart --environment i3 >/dev/null 2>&1 &
fi

# Bildschirmwand (PNG bevorzugt, SVG-Fallback)
if have_cmd feh; then
  if [ -f "/usr/share/mineos/branding/wallpapers/block-grid.png" ]; then
    feh --bg-fill "/usr/share/mineos/branding/wallpapers/block-grid.png" >/dev/null 2>&1 &
  elif [ -f "/usr/share/mineos/branding/wallpapers/block-grid.svg" ]; then
    feh --bg-fill "/usr/share/mineos/branding/wallpapers/block-grid.svg" >/dev/null 2>&1 &
  fi
fi

# Compositor (nur X11/i3)
run_once picom --daemon

# Netzwerk/Audio/Bluetooth-Applets
run_once nm-applet
run_once blueman-applet

# Benachrichtigungen
if ! have_cmd dunst && have_cmd xfce4-notifyd; then
  run_once xfce4-notifyd
else
  run_once dunst
fi

# PolicyKit-Agent (verschiedene Distro-Pfade)
if [ -x /usr/lib/policykit-1-gnome/polkit-gnome-authentication-agent-1 ]; then
  pgrep -u "$USER" -f polkit-gnome-authentication-agent-1 >/dev/null 2>&1 || \
    /usr/lib/policykit-1-gnome/polkit-gnome-authentication-agent-1 >/dev/null 2>&1 &
elif [ -x /usr/libexec/polkit-gnome-authentication-agent-1 ]; then
  pgrep -u "$USER" -f polkit-gnome-authentication-agent-1 >/dev/null 2>&1 || \
    /usr/libexec/polkit-gnome-authentication-agent-1 >/dev/null 2>&1 &
elif [ -x /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 ]; then
  pgrep -u "$USER" -f polkit-gnome-authentication-agent-1 >/dev/null 2>&1 || \
    /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 >/dev/null 2>&1 &
fi

# Bildschirmsperre/Power-Management (optional)
run_once xss-lock --transfer-sleep-lock -- i3lock -c 0E1210
run_once xfce4-power-manager

# MineOS Welcome (nur wenn vorhanden)
run_once mineos-welcome

exit 0
