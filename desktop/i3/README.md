# MineOS i3-Rice

Vollständiger MineOS-Desktop-Rice für **i3 (X11)** mit Rofi, Polybar, Picom und i3status-Fallback.

- Design: Darkmode-first, MineOS-Palette (Grün/Anthrazit)
- Mod-Taste: `Mod4` (Super)
- Terminal: `xfce4-terminal` (Fallback: `alacritty`/`xterm`)
- Launcher: `rofi -show drun` mit `~/.config/rofi/mineos.rasi`
- Tagline: **"Baue dein Desktop. Block für Block."**

## Wichtiger Hinweis zu Waybar/Sway

`i3/waybar/config` und `i3/waybar/style.css` sind **Wayland-/Sway-kompatible** Waybar-Dateien.

- **Unter reinem X11-i3 wird Waybar nicht als primäre Bar verwendet.**
- Die i3-Config startet standardmäßig **Polybar** (`bar/mineos`).
- Nutze Waybar unter **Sway** (siehe `../sway/config` und `../sway/README.md`).
- Die Waybar-Dateien liegen hier als gemeinsamer Zwilling, damit i3/Sway denselben Stil teilen.

## Verzeichnisinhalt

- `config` – i3-Hauptkonfiguration
- `rofi/mineos.rasi` – Rofi-Theme (MineOS)
- `polybar/config.ini` – Polybar-Konfiguration
- `polybar/README.md` – Polybar-Hinweise
- `waybar/config` – Waybar-Config (für Sway/Wayland)
- `waybar/style.css` – Waybar-Style (für Sway/Wayland)
- `i3status/config` – Fallback-Statusbar
- `scripts/` – Volume/Brightness/Power/Screenshot/Autostart

## Installation

Voraussetzung: Dateien aus diesem Repo/Ordner nach `~/.config/` kopieren.

```bash
mkdir -p ~/.config/i3 ~/.config/rofi ~/.config/polybar ~/.config/waybar ~/.config/i3status
mkdir -p ~/.config/i3/scripts

cp desktop/i3/config ~/.config/i3/config
cp desktop/i3/rofi/mineos.rasi ~/.config/rofi/mineos.rasi
cp desktop/i3/polybar/config.ini ~/.config/polybar/config.ini
cp desktop/i3/waybar/config ~/.config/waybar/config
cp desktop/i3/waybar/style.css ~/.config/waybar/style.css
cp desktop/i3/i3status/config ~/.config/i3/i3status/config
cp -r desktop/i3/scripts/* ~/.config/i3/scripts/

chmod +x ~/.config/i3/scripts/*.sh
```

Optional (falls Sway genutzt wird): dieselben Waybar-Dateien liegen auch unter `desktop/sway/`.

## Abhängigkeiten

### Pflicht / empfohlen (i3-Setup)
- `i3` (oder `i3-wm`)
- `rofi`
- `polybar` (primäre Bar)
- `feh` (Wallpaper)
- `picom` (Compositor, optional aber empfohlen)
- `xfce4-terminal` oder `xterm` oder `alacritty`
- `pactl` (PulseAudio/PipeWire) oder `amixer` (Fallback)
- `brightnessctl` (Fallback: `xrandr`)
- `scrot` oder `imagemagick` (`import`) für Screenshots
- `jq` (optional, nützlich für eigene Erweiterungen/Skripte)

### Optional
- `thunar` / `nautilus` / `pcmanfm` (Dateimanager)
- `firefox` / `chromium` (Browser)
- `nm-applet` (Netzwerk)
- `pavucontrol` (Audio-GUI)
- `dunst` (Benachrichtigungen)
- `playerctl` (Medientasten)
- `xdotool`, `xclip` (Screenshot/Window-Hilfen)

## Keybindings (wichtigste)

| Tastenkürzel | Aktion |
|---|---|
| `Mod+Enter` | Terminal öffnen (xfce4-terminal/alacritty/xterm) |
| `Mod+Shift+Enter` | `xterm` öffnen |
| `Mod+d` | App-Launcher (Rofi drun) |
| `Mod+Shift+d` | Run-Menü (Rofi run) |
| `Mod+b` | Browser öffnen |
| `Mod+e` | Dateimanager öffnen |
| `Mod+q` / `Mod+Shift+q` | Fenster schließen |
| `Mod+h/j/k/l` | Fokus links/runter/hoch/rechts |
| `Mod+Pfeile` | Fokus bewegen |
| `Mod+Shift+h/j/k/l` | Fenster verschieben |
| `Mod+Shift+Pfeile` | Fenster verschieben |
| `Mod+v` | Split vertikal |
| `Mod+Shift+v` | Split horizontal |
| `Mod+f` | Fullscreen umschalten |
| `Mod+s` | Layout stacking |
| `Mod+w` | Layout tabbed |
| `Mod+t` | Layout split umschalten |
| `Mod+Shift+Space` | Floating umschalten |
| `Mod+Space` | Fokus tiling/floating |
| `Mod+r` | Resize-Modus |
| `Mod+1..0` | Workspace 1..10 |
| `Mod+Shift+1..0` | Fenster auf Workspace verschieben |
| `Mod+Ctrl+1..0` | Fenster verschieben und folgen |
| `Mod+Tab` | Letzter Workspace |
| `Mod+Shift+Minus` | Scratchpad verschieben |
| `Mod+Minus` | Scratchpad anzeigen |
| `Print` | Screenshot (voll) |
| `Mod+Print` | Screenshot (aktives Fenster) |
| `Shift+Print` | Screenshot (Auswahl) |
| `XF86AudioRaise/Lower/Mute` | Lautstärke |
| `XF86MonBrightnessUp/Down` | Helligkeit |
| `Mod+Shift+c` | i3 Config neu laden |
| `Mod+Shift+r` | i3 neu starten |
| `Mod+Shift+e` | i3 beenden (mit Bestätigung) |
| `Mod+Shift+p` / `Mod+Pause` | Power-Menü |

## Skripte

Alle Skripte liegen in `~/.config/i3/scripts/`:

- `volume.sh` – Lautstärke/Mute über `pactl` (Fallback `amixer`)
- `brightness.sh` – Helligkeit über `brightnessctl` (Fallback `xrandr`)
- `powermenu.sh` – Rofi-Power-Menü (Lock/Logout/Suspend/Reboot/Shutdown)
- `screenshot.sh` – Screenshots nach `~/Pictures/Screenshots`
- `autostart.sh` – startet nur vorhandene Programme (idempotent)

## Design-Tokens (MineOS)

- Hintergrund: `#0E1210`
- Panel: `#161B18`
- Surface: `#1D2420`
- Text: `#E8F0E6`
- Akzent: `#7CB342` / `#A5D66A`
- Warn: `#F2B94B`
- Dirt: `#8D6E63`
- Sky: `#6AB7FF`

Wallpaper: `/usr/share/mineos/branding/wallpapers/block-grid.png` (Fallback `.svg`)  
Logo: `/usr/share/mineos/branding/logo/mineos-icon.svg`

## Troubleshooting

- **Polybar startet nicht:** `polybar -q mineos -c ~/.config/polybar/config.ini` im Terminal testen; Modulabhängigkeiten prüfen.
- **Keine Icons/komische Zeichen:** Font-Pakete installieren (JetBrains Mono / DejaVu / Noto Symbols2).
- **Rofi sieht falsch aus:** Pfad prüfen: `~/.config/rofi/mineos.rasi`.
- **Lautstärke-Tasten reagieren nicht:** `pactl info` oder `amixer` testen; PipeWire/PulseAudio-Session prüfen.
- **Helligkeit funktioniert nicht:** `brightnessctl` installieren; bei externen Monitoren ist `xrandr` nur ein Software-Fallback.
- **Netzwerkmodul in Polybar leer:** Interface in `polybar/config.ini` anpassen (`ip link`).
- **Waybar unter i3 startet nicht wie erwartet:** Das ist normal. Waybar ist für Wayland/Sway gedacht; unter i3 Polybar verwenden.
- **Autostart doppelt:** `autostart.sh` ist idempotent ausgelegt, aber lokale Duplikate in anderen Autostart-Systemen prüfen.