# MineOS Polybar

Diese Polybar-Konfiguration ist die primäre Statusleiste für den MineOS-i3-Rice.

## Dateien

- `config.ini` – Hauptkonfiguration (`[bar/mineos]`)
- `../scripts/powermenu.sh` – Power-Menü (wird vom Power-Button genutzt)

## Installation

```bash
mkdir -p ~/.config/polybar
cp desktop/i3/polybar/config.ini ~/.config/polybar/config.ini
```

Die i3-Config startet Polybar automatisch:

```bash
polybar -q mineos -c ~/.config/polybar/config.ini
```

## Abhängigkeiten

- `polybar` (mit i3/pulseaudio/network/battery/tray-Modulen, je nach Build)
- `JetBrains Mono` oder `DejaVu Sans Mono`
- Optional: `Noto Sans Symbols2`, `Noto Color Emoji`
- Optional: `pavucontrol` (Rechtsklick auf Volume)

## Hinweise

- **Monitor:** Standard ist `${env:MONITOR:}`. Für festen Monitor z. B. `monitor = HDMI-1` setzen oder beim Start `MONITOR=HDMI-1 polybar ...`.
- **Netzwerk:** Die Module `network` (wired) und `wlan` (wireless) nutzen `interface-type`. Falls die Erkennung nicht passt, `interface = ...` manuell setzen (`ip link` prüfen).
- **Battery:** Standard `BAT0` / `AC`. Prüfe Namen unter `/sys/class/power_supply/`.
- **Tray:** Benötigt Polybar mit Tray-Unterstützung. Bei alten Builds ggf. `tray`-Modul entfernen.
- **Fonts:** Keine Nerd-Font-Pflicht; es werden einfache Unicode-Zeichen verwendet.
- **Wayland:** Polybar ist primär für X11/i3 gedacht. Für Sway bitte Waybar nutzen (`../waybar/`).
