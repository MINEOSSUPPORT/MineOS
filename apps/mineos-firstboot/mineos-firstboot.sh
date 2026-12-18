#!/usr/bin/env bash
# mineos-firstboot – Ersteinrichtung von MineOS (nur mit Root-Rechten).
# Fragen werden via yad/zenity oder read gestellt; Defaults erlauben --yes.
set -u

VERSION="1.0.0"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
MINEOS_DIR="$CONFIG_DIR/mineos"
MARKER="$MINEOS_DIR/firstboot-done"
RICE="/usr/share/mineos/kde/scripts/apply-kde-rice.sh"
LOGO="/usr/share/mineos/branding/logo/mineos-logo.svg"

USER_NAME=""
HOST_NAME=""
LOCALE_VALUE="de_DE.UTF-8"
KEYMAP="de"
ASSUME_YES=false

log() { printf '[mineos-firstboot] %s\n' "$*"; }
err() { printf '[mineos-firstboot] FEHLER: %s\n' "$*" >&2; }
have() { command -v "$1" >/dev/null 2>&1; }

ask() {
    # ask <Titel> <Prompt> <Default> -> Antwort auf stdout
    local title="$1" prompt="$2" default="$3" answer=""
    if have yad && [ -n "${DISPLAY:-}" ]; then
        answer="$(yad --title="$title" --width=420 --form \
            --field="$prompt" "$default" \
            --button='OK:0' --button='Abbrechen:1' 2>/dev/null || true)"
    elif have zenity && [ -n "${DISPLAY:-}" ]; then
        answer="$(zenity --title="$title" --width=420 \
            --entry --text="$prompt" --entry-text="$default" 2>/dev/null || true)"
    else
        printf '%s [%s]: ' "$prompt" "$default"
        read -r answer || true
    fi
    [ -n "$answer" ] && printf '%s\n' "$answer" || printf '%s\n' "$default"
}

confirm() {
    # confirm "<Frage>" -> 0 ja, 1 nein
    local question="$1"
    $ASSUME_YES && return 0
    if have yad && [ -n "${DISPLAY:-}" ]; then
        yad --question --title='MineOS Ersteinrichtung' --text="$question" \
            --button='Ja:0' --button='Nein:1' >/dev/null 2>&1
        return $?
    elif have zenity && [ -n "${DISPLAY:-}" ]; then
        zenity --question --title='MineOS Ersteinrichtung' --text="$question" \
            >/dev/null 2>&1
        return $?
    fi
    printf '%s [J/n]: ' "$question"
    local answer="j"
    read -r answer || true
    case "$answer" in
        n|N|nein|Nein|NEIN) return 1 ;;
        *) return 0 ;;
    esac
}

while [ $# -gt 0 ]; do
    case "$1" in
        --user)  USER_NAME="${2:-}"; shift 2 ;;
        --host)  HOST_NAME="${2:-}"; shift 2 ;;
        --locale) LOCALE_VALUE="${2:-}"; shift 2 ;;
        --keymap) KEYMAP="${2:-}"; shift 2 ;;
        --yes|-y) ASSUME_YES=true; shift ;;
        --force) shift ;; # Marker ignorieren (Kompatibilität mit Welcome)
        --version|-V|-v) printf 'mineos-firstboot %s\n' "$VERSION"; exit 0 ;;
        --help|-h)
            printf 'Usage: mineos-firstboot [--user NAME] [--host NAME] [--locale LOCALE] [--keymap LAYOUT] [--yes]\n'
            exit 0 ;;
        *) err "Unbekannte Option: $1"; exit 2 ;;
    esac
done

if [ "$(id -u)" -ne 0 ]; then
    err "Bitte als root ausführen (sudo mineos-firstboot)."
    exit 1
fi

if [ -f "$MARKER" ] && ! $ASSUME_YES; then
    log "Ersteinrichtung bereits abgeschlossen (Marker: $MARKER)."
    confirm "Ersteinrichtung wurde bereits abgeschlossen. Erneut ausführen?" || exit 0
fi
mkdir -p "$MINEOS_DIR" 2>/dev/null || true

log "Willkommen bei MineOS – Ersteinrichtung"
if [ -f "$LOGO" ]; then log "Logo: $LOGO"; fi

DEFAULT_USER="$(getent passwd 1000 | cut -d: -f1)"
[ -n "$DEFAULT_USER" ] || DEFAULT_USER="mineos"
DEFAULT_HOST="$(cat /etc/hostname 2>/dev/null || printf 'mineos')"

if [ -z "$USER_NAME" ]; then
    if $ASSUME_YES; then USER_NAME="$DEFAULT_USER"; else
        USER_NAME="$(ask 'Benutzerkonto' 'Benutzername' "$DEFAULT_USER")"
    fi
fi
if [ -z "$HOST_NAME" ]; then
    if $ASSUME_YES; then HOST_NAME="$DEFAULT_HOST"; else
        HOST_NAME="$(ask 'Hostname' 'Hostname' "$DEFAULT_HOST")"
    fi
fi
if $ASSUME_YES; then
    LOCALE_VALUE="${LOCALE_VALUE:-de_DE.UTF-8}"
    KEYMAP="${KEYMAP:-de}"
else
    LOCALE_VALUE="$(ask 'Sprache' 'Locale (z. B. de_DE.UTF-8)' "$LOCALE_VALUE")"
    KEYMAP="$(ask 'Tastatur' 'Tastaturlayout' "$KEYMAP")"
fi

log "Zusammenfassung: Benutzer=$USER_NAME Host=$HOST_NAME Locale=$LOCALE_VALUE Tastatur=$KEYMAP"
confirm "Diese Einstellungen übernehmen? (Hostname, Locale und Benutzer werden angepasst)" || {
    log "Abgebrochen – es wurde nichts geändert."
    exit 0
}

# Hostname und /etc/hosts setzen (nur nach Bestätigung).
printf '%s\n' "$HOST_NAME" > /etc/hostname 2>/dev/null || err "/etc/hostname nicht beschreibbar"
if [ -f /etc/hosts ]; then
    cp /etc/hosts /etc/hosts.mineos.bak 2>/dev/null || true
    sed -i -E "s/(127\.0\.1\.1[[:space:]]+).*/\1${HOST_NAME}/" /etc/hosts 2>/dev/null || true
    if ! grep -qE "[[:space:]]${HOST_NAME}([[:space:]]|$)" /etc/hosts 2>/dev/null; then
        printf '127.0.1.1\t%s\n' "$HOST_NAME" >> /etc/hosts 2>/dev/null || true
    fi
fi
have hostnamectl && hostnamectl set-hostname "$HOST_NAME" >/dev/null 2>&1 || true
log "Hostname gesetzt: $HOST_NAME"

# Locale erzeugen.
if grep -qE "^[[:space:]]*#?[[:space:]]*${LOCALE_VALUE}" /etc/locale.gen 2>/dev/null; then
    sed -i -E "s/^[[:space:]]*#[[:space:]]*${LOCALE_VALUE}/${LOCALE_VALUE}/" /etc/locale.gen 2>/dev/null || true
else
    printf '%s UTF-8\n' "${LOCALE_VALUE%.UTF-8}" >> /etc/locale.gen 2>/dev/null || true
fi
have locale-gen && locale-gen "$LOCALE_VALUE" >/dev/null 2>&1 || locale-gen >/dev/null 2>&1 || true
{
    printf 'LANG=%s\n' "$LOCALE_VALUE"
    printf 'LC_ALL=%s\n' "$LOCALE_VALUE"
} > /etc/default/locale 2>/dev/null || true
log "Locale gesetzt: $LOCALE_VALUE"

# Tastaturlayout für Konsole und X11.
if [ -f /etc/default/keyboard ]; then
    sed -i -E "s/^XKBLAYOUT=.*/XKBLAYOUT=\"${KEYMAP}\"/" /etc/default/keyboard 2>/dev/null || true
fi
have setupcon && setupcon --save-only >/dev/null 2>&1 || true
log "Tastaturlayout: $KEYMAP"

# Benutzer anlegen (nur falls nicht vorhanden) und Gruppen zuweisen.
if ! id "$USER_NAME" >/dev/null 2>&1; then
    have useradd && useradd -m -s /bin/bash -G sudo "$USER_NAME" >/dev/null 2>&1 || \
        err "Benutzer $USER_NAME konnte nicht angelegt werden"
    printf '%s ALL=(ALL:ALL) ALL\n' "$USER_NAME" > "/etc/sudoers.d/mineos-$USER_NAME" 2>/dev/null || true
    chmod 440 "/etc/sudoers.d/mineos-$USER_NAME" 2>/dev/null || true
    log "Benutzer $USER_NAME angelegt"
else
    log "Benutzer $USER_NAME existiert bereits"
fi
for group in sudo cdrom dialout audio video plugdev users netdev bluetooth; do
    if getent group "$group" >/dev/null 2>&1; then
        usermod -aG "$group" "$USER_NAME" >/dev/null 2>&1 || true
    else
        log "Gruppe $group nicht vorhanden – übersprungen"
    fi
done

# KDE-Rice anwenden (im Benutzerkontext, falls möglich).
if [ -x "$RICE" ]; then
    if id "$USER_NAME" >/dev/null 2>&1; then
        su - "$USER_NAME" -c "$RICE" >/dev/null 2>&1 || "$RICE" >/dev/null 2>&1 || true
    else
        "$RICE" >/dev/null 2>&1 || true
    fi
    log "KDE-Rice angewendet"
else
    log "Hinweis: $RICE nicht gefunden – Rice wurde nicht angewendet"
fi

printf '%s\n' "$(date -Is 2>/dev/null || date)" > "$MARKER" 2>/dev/null || true
log "Marker gesetzt: $MARKER"

# Welcome erneut öffnen (mit --force), im Benutzerkontext.
if id "$USER_NAME" >/dev/null 2>&1 && have mineos-welcome; then
    DISPLAY_VALUE="${DISPLAY:-:0}"
    su - "$USER_NAME" -c "DISPLAY='$DISPLAY_VALUE' mineos-welcome --force" >/dev/null 2>&1 || true
    log "Welcome mit --force gestartet"
fi

log "Ersteinrichtung abgeschlossen."
exit 0
