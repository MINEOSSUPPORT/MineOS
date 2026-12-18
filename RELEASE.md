# Release Notes – MineOS 1.0.0 „Grass Block"

**Datum:** 18.12.2026  
**Basis:** Debian 13.8.0 (trixie), amd64  
**Image:** `MineOS-1.0.0-grassblock-amd64.iso` (+ `.sha256`)

## Highlights

- **Grass-Block-Branding** überall: Logo, Icon, Wordmark, drei Wallpapers, GRUB-, Limine-, Plymouth- und SDDM-Theme.
- **KDE-Rice:** Darkmode by default, eigene Plasma-Color-Schemes, automatisches Apply-Skript, `mineos-theme {dark|light|toggle}`.
- **i3-/Sway-Rice:** i3 mit Rofi + Polybar (X11), Sway mit Waybar (Wayland), gemeinsame Skripte für Volume, Helligkeit, Powermenu und Screenshots.
- **Welcome-Window:** `mineos-welcome` (GTK3, Fallback yad/zenity/CLI) startet genau einmal, mit Einrichtung, Desktop-Wechsel, Theme-Umschalter, Update und Hilfe.
- **Bootloader GRUB & Limine:** beide im MineOS-Look; Limine optional via `build/install-limine.sh`.
- **Minecraft:** OneClient (offizielles `.deb`, Polyfrost) und Prism Launcher (trixie-backports) mit OpenJDK 21 + 17.
- **Installer:** Debian-Installer-Preseed für de_DE, de-Tastatur, Europe/Berlin, User `mineos`.
- **Build-System:** reproduzierbar mit `live-build`; lokales Debian-ISO als Paketquelle möglich.

## Bekannte Punkte

- Der Preseed nutzt das Demo-Passwort `mineos` – **vor produktivem Einsatz ändern**.
- Waybar ist Wayland-only; unter X11-i3 wird Polybar verwendet (so vorgesehen).
- OneClient-Updates laufen über das `.deb`/GitHub-Release, nicht über den AppImage-Autoupdater.
- Limine muss nach der Installation manuell aktiviert werden (`install-limine.sh`); GRUB bleibt Default.

## Installation / Test

1. ISO in QEMU/VirtualBox oder auf USB (`dd if=MineOS-1.0.0-grassblock-amd64.iso of=/dev/sdX bs=4M status=progress`).
2. Boot-Menü: MineOS (KDE) / (i3) / (Sway).
3. Erster Login öffnet das Welcome-Fenster.
4. Desktop-Wechsel jederzeit mit `mineos-switch {kde|i3|sway}`.

## Feedback

Bitte `docs/FEEDBACK.md` nutzen. Änderungen fließen in v1.1 ein.
