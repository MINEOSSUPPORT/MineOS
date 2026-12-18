# Minecraft in MineOS

MineOS ist ein „Minecraft-flavoured" Debian – deshalb gehören beide Launcher direkt ins Image.

## OneClient (Polyfrost)

- Upstream: https://github.com/Polyfrost/OneLauncher
- Installationsart: offizielles `.deb` aus dem letzten Release (`OneClient_*_linux_x86_64.deb`)
- Wird beim Build nach `build/config/packages.chroot/` geladen und automatisch installiert.
- Version override: `ONECLIENT_VERSION=2.15.0 ./build.sh`
- Manuell: `.deb` in `build/config/packages.chroot/` legen, `./build.sh` erneut aufrufen.

## Prism Launcher

- Upstream: https://prismlauncher.org
- Debian-Paket: `prismlauncher` aus `trixie-backports` (contrib), konfiguriert in `build/config/archives/mineos-backports.list.chroot`.
- Alternative (falls Backports nicht erreichbar): Repository von https://github.com/Prism-Launcher-for-Debian/repo nutzen.

## Java

| Version | Zweck |
|---|---|
| `openjdk-21-jre-headless` | Minecraft 1.21.x, aktuelle Mods |
| `openjdk-17-jre-headless` | 1.8.9-legacy und Kompatibilität |

Prism kann zusätzlich eigene JREs herunterladen; das ist im Image bereits vorbereitet (`~/.local/share/PrismLauncher/java`).

## Desktop-Integration

- `.desktop`-Dateien in `/usr/share/applications` → erscheinen im KDE-Menü und in Rofi (`Mod+D`).
- Standard-Browser für Links: Firefox ESR.
- `~/.local/share/applications/mineos-gaming.desktop` (optional) gruppiert beide Launcher in der Kategorie `Game`.

## Bekannte Punkte für Feedback

- OneClient-AppImage-Autoupdate funktioniert im `.deb`-Modus nicht – Aktualisierungen laufen über apt/Release-`.deb`.
- Prism Launcher braucht beim ersten Start ggf. einen Mausklick für die Java-Auswahl.
- Wayland (Sway): beide Launcher laufen via XWayland; ggf. `XDG_CURRENT_DESKTOP` prüfen.
