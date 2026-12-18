#!/usr/bin/env bash
# MineOS Helligkeits-Skript
# Nutzung: brightness.sh up|down|get
# Bevorzugt brightnessctl, Fallback xrandr (Software-Helligkeit).

set -euo pipefail

ACTION="${1:-get}"
STEP="${MINEOS_BRIGHTNESS_STEP:-5%}"

have_cmd() {
  command -v "$1" >/dev/null 2>&1
}

notify_user() {
  local msg="$1"
  if have_cmd notify-send; then
    notify-send -a "MineOS" -i display-brightness "Helligkeit" "$msg" >/dev/null 2>&1 || true
  fi
  printf '%s\n' "$msg"
}

get_brightnessctl() {
  # Gibt z.B. "35%" aus
  brightnessctl -m 2>/dev/null | awk -F, '{print $4}'
}

get_xrandr_output() {
  xrandr --verbose 2>/dev/null | awk '/ connected/{print $1; exit}'
}

get_xrandr_brightness() {
  local output
  output="$(get_xrandr_output)"
  [ -n "$output" ] || return 1
  xrandr --verbose --current 2>/dev/null | awk -v out="$output" '
    $1 == out {found=1}
    found && /Brightness:/ {print $2; exit}
  '
}

set_xrandr_brightness() {
  local delta="$1" # +0.05 oder -0.05
  local output current new
  output="$(get_xrandr_output)"
  if [ -z "$output" ]; then
    printf 'Fehler: Kein aktiver xrandr-Ausgang gefunden.\n' >&2
    return 1
  fi
  current="$(get_xrandr_brightness || echo 1.0)"
  new="$(awk -v c="$current" -v d="$delta" 'BEGIN {v=c+d; if (v<0.1) v=0.1; if (v>1.0) v=1.0; printf "%.2f", v}')"
  xrandr --output "$output" --brightness "$new"
  awk -v v="$new" 'BEGIN {printf "%d%%", (v*100)}'
}

case "$ACTION" in
  up)
    if have_cmd brightnessctl; then
      brightnessctl set "+${STEP}" >/dev/null
      cur="$(get_brightnessctl || echo "?")"
      notify_user "Helligkeit erhöht: ${cur}"
    elif have_cmd xrandr; then
      cur="$(set_xrandr_brightness 0.05)"
      notify_user "Helligkeit erhöht (xrandr): ${cur}"
    else
      printf 'Fehler: Weder brightnessctl noch xrandr gefunden.\n' >&2
      exit 1
    fi
    ;;
  down)
    if have_cmd brightnessctl; then
      brightnessctl set "${STEP}-" >/dev/null
      cur="$(get_brightnessctl || echo "?")"
      notify_user "Helligkeit verringert: ${cur}"
    elif have_cmd xrandr; then
      cur="$(set_xrandr_brightness -0.05)"
      notify_user "Helligkeit verringert (xrandr): ${cur}"
    else
      printf 'Fehler: Weder brightnessctl noch xrandr gefunden.\n' >&2
      exit 1
    fi
    ;;
  get)
    if have_cmd brightnessctl; then
      cur="$(get_brightnessctl || true)"
      if [ -n "$cur" ]; then
        printf 'Helligkeit: %s\n' "$cur"
      else
        brightnessctl -m
      fi
    elif have_cmd xrandr; then
      cur="$(get_xrandr_brightness || true)"
      if [ -n "$cur" ]; then
        awk -v v="$cur" 'BEGIN {printf "Helligkeit: %d%% (xrandr)\n", (v*100)}'
      else
        printf 'Helligkeit: unbekannt\n'
      fi
    else
      printf 'Fehler: Weder brightnessctl noch xrandr gefunden.\n' >&2
      exit 1
    fi
    ;;
  *)
    printf 'Nutzung: %s {up|down|get}\n' "$0" >&2
    exit 2
    ;;
esac
