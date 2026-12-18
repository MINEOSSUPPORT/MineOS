#!/usr/bin/env bash
# MineOS Volume-Skript (PulseAudio/PipeWire via pactl, Fallback amixer)
# Nutzung: volume.sh up|down|mute|mic-mute|get

set -euo pipefail

ACTION="${1:-get}"
STEP="${MINEOS_VOLUME_STEP:-5%}"
LIMIT="${MINEOS_VOLUME_LIMIT:-150}"
SINK="${MINEOS_SINK:-@DEFAULT_SINK@}"
SOURCE="${MINEOS_SOURCE:-@DEFAULT_SOURCE@}"

have_cmd() {
  command -v "$1" >/dev/null 2>&1
}

notify_user() {
  local msg="$1"
  if have_cmd notify-send; then
    notify-send -a "MineOS" -i audio-volume-medium "Lautstärke" "$msg" >/dev/null 2>&1 || true
  fi
  printf '%s\n' "$msg"
}

get_volume_pactl() {
  pactl get-sink-volume "$SINK" | grep -Po '[0-9]+(?=%)' | head -n 1
}

is_muted_pactl() {
  pactl get-sink-mute "$SINK" | grep -q 'yes'
}

clamp_volume() {
  local vol="$1"
  if [ "$vol" -gt "$LIMIT" ]; then
    pactl set-sink-volume "$SINK" "${LIMIT}%"
  fi
}

use_pactl() {
  have_cmd pactl
}

use_amixer() {
  have_cmd amixer
}

case "$ACTION" in
  up)
    if use_pactl; then
      pactl set-sink-mute "$SINK" 0
      pactl set-sink-volume "$SINK" "+${STEP}"
      cur="$(get_volume_pactl || echo 0)"
      clamp_volume "$cur"
      cur="$(get_volume_pactl || echo 0)"
      notify_user "Lautstärke erhöht: ${cur}%"
    elif use_amixer; then
      amixer -q sset Master "${STEP}+"
      amixer -q sset Master unmute
      notify_user "Lautstärke erhöht (amixer)."
    else
      printf 'Fehler: Weder pactl noch amixer gefunden.\n' >&2
      exit 1
    fi
    ;;
  down)
    if use_pactl; then
      pactl set-sink-volume "$SINK" "-${STEP}"
      cur="$(get_volume_pactl || echo 0)"
      notify_user "Lautstärke verringert: ${cur}%"
    elif use_amixer; then
      amixer -q sset Master "${STEP}-"
      notify_user "Lautstärke verringert (amixer)."
    else
      printf 'Fehler: Weder pactl noch amixer gefunden.\n' >&2
      exit 1
    fi
    ;;
  mute)
    if use_pactl; then
      pactl set-sink-mute "$SINK" toggle
      if is_muted_pactl; then
        notify_user "Audio stummgeschaltet."
      else
        cur="$(get_volume_pactl || echo 0)"
        notify_user "Audio aktiviert: ${cur}%"
      fi
    elif use_amixer; then
      amixer -q sset Master toggle
      notify_user "Audio stumm/aktiv umgeschaltet (amixer)."
    else
      printf 'Fehler: Weder pactl noch amixer gefunden.\n' >&2
      exit 1
    fi
    ;;
  mic-mute)
    if use_pactl; then
      pactl set-source-mute "$SOURCE" toggle
      if pactl get-source-mute "$SOURCE" | grep -q 'yes'; then
        notify_user "Mikrofon stummgeschaltet."
      else
        notify_user "Mikrofon aktiviert."
      fi
    elif use_amixer; then
      amixer -q sset Capture toggle
      notify_user "Mikrofon stumm/aktiv umgeschaltet (amixer)."
    else
      printf 'Fehler: Weder pactl noch amixer gefunden.\n' >&2
      exit 1
    fi
    ;;
  get)
    if use_pactl; then
      cur="$(get_volume_pactl || echo 0)"
      if is_muted_pactl; then
        printf 'Lautstärke: %s%% (stumm)\n' "$cur"
      else
        printf 'Lautstärke: %s%%\n' "$cur"
      fi
    elif use_amixer; then
      amixer get Master | sed -n 's/.*\[\([0-9]\+%\)\].*/Lautstärke: \1/p' | head -n 1
    else
      printf 'Fehler: Weder pactl noch amixer gefunden.\n' >&2
      exit 1
    fi
    ;;
  *)
    printf 'Nutzung: %s {up|down|mute|mic-mute|get}\n' "$0" >&2
    exit 2
    ;;
esac
