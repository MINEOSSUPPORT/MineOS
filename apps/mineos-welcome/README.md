# mineos-welcome

Die Begrüßungs-App von MineOS. Sie erscheint beim ersten Login (in KDE via
`desktop/kde/autostart/mineos-welcome.desktop`) und bietet eine deutsche
Oberfläche mit sechs Aktionen:

| Aktion | Befehl |
| --- | --- |
| Einrichtung starten | `mineos-firstboot` |
| Desktop wechseln | `mineos-switch --menu` |
| Hell/Dunkel | `mineos-theme toggle` |
| System aktualisieren | Terminal mit `sudo apt update && sudo apt upgrade -y` |
| Hilfe & Dokumentation | `/usr/share/doc/mineos/README.md` oder Projekt-URL |
| Schließen | setzt Marker `~/.config/mineos/welcome-seen` |

## Optionen

```
mineos-welcome [--force] [--kde | --i3 | --sway] [--version]
```

- `--force`: Dialog auch dann zeigen, wenn `welcome-seen` schon existiert
- `--kde` / `--i3` / `--sway`: Hinweis auf den aktiven Desktop im Dialog
- `--version`: Version ausgeben

## UI-Fallback-Kette

1. **GTK 3** via `python3-gi` (`gi.require_version("Gtk", "3.0")`)
2. **yad** (oder **zenity** als Liste), falls `gi` fehlt
3. **CLI-Menü** per `input()`/`read`, falls kein Display oder kein Dialogtool
   verfügbar ist

Es werden keine externen Downloads durchgeführt. Das Logo wird von
`/usr/share/mineos/branding/logo/mineos-logo.svg` gelesen; fehlt es, erscheint
der Text `MINEOS` als Ersatz.

## Installation

```bash
install -Dm755 mineos-welcome.py /usr/bin/mineos-welcome
install -Dm644 mineos-welcome.desktop /usr/share/applications/mineos-welcome.desktop
```

## Abhängigkeiten

Empfohlen: `python3`, `python3-gi`, `gir1.2-gtk-3.0`, `python3-gdkpixbuf2`,
`libgtk-3-0`. Optional: `yad` oder `zenity` für den Fallback,
`xdg-utils` für Hilfe, ein Terminal (`x-terminal-emulator`, `konsole`, …).

Der Marker liegt unter `~/.config/mineos/welcome-seen` und wird beim
Schließen – auch beim Fenster-Schließen per X – gesetzt.
