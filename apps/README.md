# MineOS-Eigenentwicklungen (`apps/`)

Vier kleine, dependency-arme Werkzeuge für MineOS. Alle sprechen Deutsch,
sind idempotent und funktionieren auf Debian trixie (Plasma 5 und 6).

| App | Quelle | Installation nach | Zweck |
| --- | --- | --- | --- |
| Welcome | `mineos-welcome/mineos-welcome.py` | `/usr/bin/mineos-welcome` | Begrüßung, Schnellaktionen, Dokumentation |
| Switch | `mineos-switch/mineos-switch` | `/usr/bin/mineos-switch` | Desktop-Session wählen (KDE/i3/sway) |
| Firstboot | `mineos-firstboot/mineos-firstboot.sh` | `/usr/bin/mineos-firstboot` | Ersteinrichtung (root) |
| Theme | `mineos-theme/mineos-theme` | `/usr/bin/mineos-theme` | Hell/Dunkel für KDE, GTK, Qt, GLib |

Die zugehörigen `.desktop`-Dateien gehören nach
`/usr/share/applications/`; die Welcome-Autostart-Datei für KDE liegt unter
`desktop/kde/autostart/mineos-welcome.desktop` und nach
`~/.config/autostart/` (bzw. `/etc/xdg/autostart/`).

## Installationsziele

```bash
# Binaries
install -Dm755 mineos-welcome/mineos-welcome.py  /usr/bin/mineos-welcome
install -Dm755 mineos-switch/mineos-switch        /usr/bin/mineos-switch
install -Dm755 mineos-firstboot/mineos-firstboot.sh /usr/bin/mineos-firstboot
install -Dm755 mineos-theme/mineos-theme          /usr/bin/mineos-theme

# Desktop-Dateien
install -Dm644 mineos-welcome/mineos-welcome.desktop /usr/share/applications/mineos-welcome.desktop
install -Dm644 mineos-switch/mineos-switch.desktop   /usr/share/applications/mineos-switch.desktop
```

Firstboot und Theme benötigen keine `.desktop`-Datei, sind aber via
`Exec=` in der Welcome-App erreichbar. Der KDE-Rice wird nach
`/usr/share/mineos/desktop/kde/` installiert; `mineos-firstboot` und
`mineos-theme` rufen dort `scripts/apply-kde-rice.sh` auf.

## Markerverzeichnis `~/.config/mineos/`

| Datei | Bedeutung |
| --- | --- |
| `welcome-seen` | Welcome wurde geschlossen (mit `--force` ignorierbar) |
| `firstboot-done` | Ersteinrichtung abgeschlossen |
| `session` | Gewählte Session: `kde`, `i3` oder `sway` |
| `theme` | Aktives Theme: `dark` oder `light` |
| `session-hint` | SDDM-Hinweis des Rice-Skripts |

## Abhängigkeiten

- **Welcome (bevorzugt):** `python3`, `python3-gi`, `gir1.2-gtk-3.0`
- **Welcome (Fallback):** `yad` oder `zenity`; ohne GUI ein CLI-Menü per `read`
- **Switch/Firstboot (GUI-Fragen):** `yad` oder `zenity`, sonst Terminal-`read`
- **KDE-Rice:** `plasma-apply-colorscheme`, `plasma-apply-wallpaperimage`,
  `kwriteconfig5` / `kwriteconfig6`, `gsettings`, optional `qt5ct`/`qt6ct`
- **Update-Aktion:** `sudo`, `apt`, ein Terminal (`x-terminal-emulator`,
  `konsole`, `xfce4-terminal`, `gnome-terminal`, `xterm`)
- **Dokumentation:** `/usr/share/doc/mineos/README.md` oder Browser/`xdg-open`

Alle Skripte arbeiten ohne Netzwerkzugriff; die einzige externe Adresse ist
der Hilfetext als Fallback, falls die lokale Dokumentation fehlt.

## Schnellstart

```bash
mineos-firstboot --yes                 # unbeaufsichtigt mit Defaults
mineos-theme status                    # dark/light anzeigen
mineos-theme toggle                    # umschalten
mineos-switch sway                     # sway als Session setzen
mineos-welcome --force --kde           # Welcome erneut anzeigen
```
