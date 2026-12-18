#!/usr/bin/env bash
# MineOS Power-Menü (rofi)
# Aktionen: Sperren, Abmelden, Neustart, Herunterfahren, Bereitschaft

set -euo pipefail

have_cmd() {
  command -v "$1" >/dev/null 2>&1
}

confirm_action() {
  local prompt="$1"
  local choice
  if have_cmd rofi; then
    choice=$(printf "Nein\nJa" | rofi -dmenu -i -p "$prompt" -theme ~/.config/rofi/mineos.rasi)
  else
    printf 'Fehler: rofi ist nicht installiert.\n' >&2
    return 1
  fi
  [ "$choice" = "Ja" ]
}

lock_screen() {
  if have_cmd loginctl; then
    # Versucht zuerst die aktuelle Sitzung zu sperren (funktioniert mit vielen Lockern)
    loginctl lock-session >/dev/null 2>&1 && return 0
  fi
  if have_cmd i3lock; then
    i3lock -c 0E1210
  elif have_cmd swaylock; then
    swaylock -f -c 0E1210
  elif have_cmd xdg-screensaver; then
    xdg-screensaver lock
  else
    printf 'Fehler: Kein Sperrprogramm gefunden (i3lock/swaylock/xdg-screensaver).\n' >&2
    exit 1
  fi
}

logout_session() {
  # i3
  if [ -n "${I3SOCK:-}" ] && have_cmd i3-msg; then
    i3-msg exit >/dev/null
    return 0
  fi
  # sway
  if [ -n "${SWAYSOCK:-}" ] && have_cmd swaymsg; then
    swaymsg exit >/dev/null
    return 0
  fi
  # Fallback: nur eigene Sitzung beenden (kein root nötig)
  if have_cmd loginctl; then
    local session
    session="${XDG_SESSION_ID:-}"
    if [ -n "$session" ]; then
      loginctl terminate-session "$session"
      return 0
    fi
  fi
  printf 'Fehler: Konnte Sitzung nicht sicher beenden.\n' >&2
  exit 1
}

do_reboot() {
  if have_cmd systemctl; then
    systemctl reboot
  elif have_cmd loginctl; then
    loginctl reboot
  else
    printf 'Fehler: Kein systemctl/loginctl gefunden.\n' >&2
    exit 1
  fi
}

do_poweroff() {
  if have_cmd systemctl; then
    systemctl poweroff
  elif have_cmd loginctl; then
    loginctl poweroff
  else
    printf 'Fehler: Kein systemctl/loginctl gefunden.\n' >&2
    exit 1
  fi
}

do_suspend() {
  if have_cmd systemctl; then
    systemctl suspend
  elif have_cmd loginctl; then
    loginctl suspend
  else
    printf 'Fehler: Kein systemctl/loginctl gefunden.\n' >&2
    exit 1
  fi
}

if ! have_cmd rofi; then
  printf 'Fehler: rofi ist für das Power-Menü erforderlich.\n' >&2
  exit 1
fi

CHOICE=$(printf "🔒 Sperren\n🚪 Abmelden\n⏾ Bereitschaft\n🔁 Neustart\n⏻ Herunterfahren\nAbbrechen" | \
  rofi -dmenu -i -p "MineOS Power" -mesg "Wähle eine Aktion" -theme ~/.config/rofi/mineos.rasi)

case "$CHOICE" in
  "🔒 Sperren")
    lock_screen
    ;;
  "🚪 Abmelden")
    if confirm_action "Wirklich abmelden?"; then
      logout_session
    fi
    ;;
  "⏾ Bereitschaft")
    do_suspend
    ;;
  "🔁 Neustart")
    if confirm_action "System neu starten?"; then
      do_reboot
    fi
    ;;
  "⏻ Herunterfahren")
    if confirm_action "System herunterfahren?"; then
      do_poweroff
    fi
    ;;
  "Abbrechen"|"")
    exit 0
    ;;
  *)
    printf 'Unbekannte Auswahl: %s\n' "$CHOICE" >&2
    exit 1
    ;;
esac
