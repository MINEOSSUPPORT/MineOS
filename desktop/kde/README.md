# MineOS KDE-Rice

Der MineOS-Rice verleiht KDE Plasma (5 und 6 auf Debian trixie) ein eigenes,
erdiges Aussehen: dunkles Grunddesign mit grünem Akzent, Inter als Schrift,
Papirus-/Breeze-Dark-Icons, Breeze-Cursor, unten liegendes Panel und dezente
KWin-Effekte. Dazu kommen konsistente Darkmode-Einstellungen für Qt, GTK und
GLib/gsettings sowie ein Marker für die MineOS-Eigenentwicklungen.

## Was der Rice macht

- Farbschema `MineOS` (oder `MineOS-Light` per `--light`) via `plasma-apply-colorscheme`
  bzw. Fallback in `kdeglobals`
- Wallpaper `/usr/share/mineos/branding/wallpapers/grass-fields.png`
  (Fallback: gleichnamiges `.svg`)
- Icons: Papirus, sonst Breeze-Dark (bzw. Breeze im hellen Modus)
- Cursor: Breeze
- Schrift: Inter, Fallback Noto Sans (kwriteconfig5 **und** kwriteconfig6)
- Panel unten, 40 px Höhe
- KWin: Compositing an, Blur/Glide an, Magic Lamp/Wobbly Windows aus
- SDDM-Hinweis auf das MineOS-Theme / die Plasma-Session (ohne Root-Eingriff)
- Qt5/Qt6-, GTK3/GTK4- und gsettings-Darkmode
- Marker `~/.config/mineos/theme` (`dark` oder `light`)
- Ausführliches Log: `~/.cache/mineos/apply-kde-rice.log`

## Usage

```bash
# Dunkel (Standard)
/usr/share/mineos/desktop/kde/scripts/apply-kde-rice.sh

# Hell
MINEOS_THEME=light /usr/share/mineos/desktop/kde/scripts/apply-kde-rice.sh
# oder
/usr/share/mineos/desktop/kde/scripts/apply-kde-rice.sh --light
```

Das Skript ist idempotent und toleriert fehlende Plasma-Tools (`|| true`).
Für die Installation nach Debian wird es üblicherweise nach
`/usr/share/mineos/desktop/kde/scripts/apply-kde-rice.sh` kopiert und von
`mineos-firstboot` bzw. `mineos-theme` aufgerufen.

## Screenshots-Hinweise

- Screenshot nach dem Anwenden mit `spectacle` oder `scrot ~/mineos-desktop.png`.
- Für konsistente Bilder zuerst `mineos-theme dark` setzen und kurz warten,
  bis Plasma die Farben übernommen hat.
- Screenshots bitte unter `docs/screenshots/` ablegen (nicht Teil dieses Rice-Pakets).
- Das Logo liegt unter `/usr/share/mineos/branding/logo/mineos-logo.svg`
  (wird vom Branding-Team geliefert, hier nur referenziert).

## Dateiliste

```
desktop/kde/
├── colors/MineOS.colors          # Dunkles KDE-Farbschema
├── colors/MineOS-Light.colors    # Helle Variante für den Umschalter
├── scripts/apply-kde-rice.sh     # Idempotenter Anwender des Rice
├── autostart/mineos-welcome.desktop  # Welcome-App nur in KDE
└── README.md                     # Diese Datei
```
