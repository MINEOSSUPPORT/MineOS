#!/usr/bin/env bash
# MineOS Screenshot-Skript
# Nutzung: screenshot.sh full|window|select
# Speichert nach ~/Pictures/Screenshots (oder XDG_PICTURES_DIR).

set -euo pipefail

MODE="${1:-full}"
PICTURES_DIR="${XDG_PICTURES_DIR:-$HOME/Pictures}"
SAVE_DIR="$PICTURES_DIR/Screenshots"
TS="$(date +'%Y-%m-%d_%H-%M-%S')"
FILE="$SAVE_DIR/mineos-screenshot-$TS.png"

have_cmd() {
  command -v "$1" >/dev/null 2>&1
}

notify_user() {
  local msg="$1"
  if have_cmd notify-send; then
    notify-send -a "MineOS" -i camera-photo "Screenshot" "$msg" >/dev/null 2>&1 || true
  fi
  printf '%s\n' "$msg"
}

mkdir -p "$SAVE_DIR"

copy_to_clipboard() {
  local file="$1"
  if have_cmd xclip; then
    xclip -selection clipboard -t image/png -i "$file" >/dev/null 2>&1 || true
  elif have_cmd wl-copy; then
    wl-copy < "$file" >/dev/null 2>&1 || true
  fi
}

take_full_scrot() {
  scrot "$FILE"
}

take_window_scrot() {
  # -u: fokussiertes Fenster; -b: Rahmen einbeziehen
  scrot -u -b "$FILE"
}

take_select_scrot() {
  # -s: Auswahl; -f: einfrieren
  scrot -s -f "$FILE"
}

take_full_import() {
  import -window root "$FILE"
}

take_window_import() {
  local win_id
  if have_cmd xdotool; then
    win_id="$(xdotool getactivewindow)"
    import -window "$win_id" "$FILE"
  else
    # Fallback: interaktive Fensterauswahl
    import "$FILE"
  fi
}

take_select_import() {
  import "$FILE"
}

case "$MODE" in
  full)
    if have_cmd scrot; then
      take_full_scrot
    elif have_cmd import; then
      take_full_import
    elif have_cmd maim; then
      maim "$FILE"
    else
      printf 'Fehler: Kein Screenshot-Tool gefunden (scrot/import/maim).\n' >&2
      exit 1
    fi
    ;;
  window)
    if have_cmd scrot; then
      take_window_scrot
    elif have_cmd import; then
      take_window_import
    elif have_cmd maim; then
      if have_cmd xdotool; then
        maim -i "$(xdotool getactivewindow)" "$FILE"
      else
        maim -s "$FILE"
      fi
    else
      printf 'Fehler: Kein Screenshot-Tool gefunden (scrot/import/maim).\n' >&2
      exit 1
    fi
    ;;
  select)
    if have_cmd scrot; then
      take_select_scrot
    elif have_cmd maim; then
      maim -s "$FILE"
    elif have_cmd import; then
      take_select_import
    else
      printf 'Fehler: Kein Screenshot-Tool gefunden (scrot/import/maim).\n' >&2
      exit 1
    fi
    ;;
  *)
    printf 'Nutzung: %s {full|window|select}\n' "$0" >&2
    exit 2
    ;;
esac

copy_to_clipboard "$FILE"
notify_user "Gespeichert: $FILE"
