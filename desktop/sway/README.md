# MineOS Sway-Rice

Sway-Variante des MineOS-Rice (Wayland), stilistisch konsistent mit der i3-Konfiguration.

- Mod-Taste: `Mod4` (Super)
- Bar: **Waybar** (`bar { swaybar_command waybar }`)
- Launcher: `rofi` (Wayland/XWayland je nach Build)
- Wallpaper: `/usr/share/mineos/branding/wallpapers/block-grid.png` (Fallback `.svg`)
- Farben: MineOS Darkmode-Palette (grüner Akzent `#7CB342`)

## Dateien

- `config` – Sway-Hauptkonfiguration

Die Waybar-Dateien werden aus dem i3-Verzeichnis mitverwendet:
- `../i3/waybar/config`
- `../i3/waybar/style.css`

## Installation

```bash
mkdir -p ~/.config/sway ~/.config/waybar ~/.config/rofi ~/.config/i3/scripts

cp desktop/sway/config ~/.config/sway/config
cp desktop/i3/waybar/config ~/.config/waybar/config
cp desktop/i3/waybar/style.css ~/.config/waybar/style.css
cp desktop/i3/rofi/mineos.rasi ~/.config/rofi/mineos.rasi
cp -r desktop/i3/scripts/* ~/.config/i3/scripts/
chmod +x ~/.config/i3/scripts/*.sh
```

## Abhängigkeiten

### Empfohlen
- `sway`
- `waybar`
- `rofi` (oder alternativ `wmenu`/`bemenu`; Config nutzt standardmäßig rofi)
- `swaybg` (Wallpaper-Fallback)
- `swaylock` + `swayidle` (Sperre/Idle)
- `mako` (Benachrichtigungen)
- `grim` + `slurp` + `jq` (Screenshots unter Wayland)
- `wl-copy` (Clipboard für Screenshots, optional)
- `pactl` (PipeWire/PulseAudio) für Lautstärke
- `brightnessctl` für Helligkeit
- `foot` oder `xfce4-terminal` oder `alacritty`

### Optional
- `nm-applet` (Tray, je nach Waybar/XWayland-Setup)
- `playerctl`
- `mineos-welcome`

## Unterschiede zu i3 (X11)

- **Bar:** Sway nutzt Waybar. i3 nutzt Polybar primär.
- **Screenshots:** Sway-Config bevorzugt `grim`/`slurp` (Wayland-nativ); i3 nutzt `scrot`/`import`.
- **Wallpaper:** Sway setzt Wallpaper über `output ... bg` und hat `swaybg`-Fallback.
- **Lock/Idle:** Sway nutzt `swaylock`/`swayidle`; i3 nutzt typischerweise `i3lock`/`xss-lock`.
- **Input-Konfiguration:** Sway kann Tastatur/Touchpad direkt in der Config definieren (`input type:*`).
- **Fensterregeln:** Sway kennt `app_id` (Wayland) zusätzlich zu `class` (XWayland).
- **Waybar:** Waybar ist Wayland-only und nicht für reines X11-i3 gedacht.

## SwayFX-Hinweis

Die Konfiguration ist absichtlich **standard-sway-kompatibel** gehalten. Wenn SwayFX installiert ist, können lokal optionale Effekte (Blur, Corner Radius, Shadows) ergänzt werden, ohne die Basis-Kompatibilität zu verlieren.

## Troubleshooting

- **Waybar erscheint nicht:** `waybar` manuell starten und Ausgabe prüfen; danach `swaymsg reload`.
- **Rofi funktioniert nicht unter purem Wayland:** Rofi-Build/Backend prüfen oder auf `wmenu`/`bemenu` umstellen.
- **Screenshot-Tasten ohne Funktion:** `grim`, `slurp`, `jq` installieren.
- **Wallpaper fehlt:** Prüfe, ob `/usr/share/mineos/branding/wallpapers/block-grid.png` oder `.svg` vorhanden ist.
- **Lautstärke/Helligkeit reagiert nicht:** `pactl`/`brightnessctl` und User-Rechte (video/input) prüfen.