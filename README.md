# MineOS

> **Baue dein Desktop. Block für Block.**

MineOS ist ein Debian-basiertes Linux-Distro-Konzept mit fertigem Grass-Block-Branding, einem dunklen KDE-Rice, einem i3-/Sway-Rice, einem eigenen Willkommens-Fenster und durchgestyltem Bootloader (GRUB **und** Limine). Dieses Repository ist die **einzige Quelle** für alle Rices – Build-Skripte stagen die Dateien automatisch in das ISO.

**Version:** 0.1.0 „Grass Block" (siehe `VERSION`)  
**Basis:** Debian 13 „trixie", amd64  
**Status:** Erster fertiger Entwurf – bereit zum Testen und Feedback.

---

## Was drin ist

| Bereich | Inhalt |
|---|---|
| **Branding** | Isometrischer Minecraft-Grass-Block als Logo/Icon, Wordmark, 3 Wallpapers, Farbschema |
| **KDE-Rice** | Darkmode by default, eigene Color-Schemes, SDDM-Theme, automatisches Apply-Skript |
| **i3-Rice** | i3 + Rofi + Polybar (X11), Waybar-Config für den Sway-Zwilling, Skripte für Volume/Helligkeit/Power |
| **Welcome** | `mineos-welcome` – eigenes GTK3-Fenster mit Einrichtung, Desktop-Wechsel, Theme-Umschalter |
| **Boot** | GRUB2-Theme, Limine-Config mit identischem Look, Plymouth-Boot-Splash |
| **Gaming** | **OneClient** (Polyfrost) und **Prism Launcher** inklusive Java-Laufzeitumgebungen |
| **Installer** | Debian-Installer-Preseed + Calamares-fähige Struktur |
| **Build** | `live-build`-basiertes ISO-Build-System, optional mit lokalem Debian-ISO als Paketquelle |

---

## Schnellstart

```bash
# 1. Im Projektroot (Linux/WSL mit live-build):
cd build
./build.sh                       # online bauen (deb.debian.org)

# 2. Alternative: lokales Debian-ISO als Quelle nutzen
./build.sh --local-iso /path/to/debian-13.iso

# 3. Danach: ISO in build/mineos-*.iso
# 4. Validierung vor dem Build:
./scripts/validate.sh
```

Ohne Linux: `preview/index.html` im Browser öffnen zeigt das komplette Look-and-Feel (KDE, i3, GRUB) als interaktive Vorschau – kein Boot nötig.

---

## Struktur

```
MineOS/
├── branding/        Logos, Wallpapers, GRUB-/Limine-/Plymouth-/SDDM-Theme
├── desktop/
│   ├── kde/         Plasma-Colors, Autostart, Apply-Skript
│   ├── i3/          i3, Rofi, Polybar, Waybar, Skripte
│   └── sway/        Sway-Config (i3-kompatibel, Waybar)
├── apps/            mineos-welcome, mineos-switch, mineos-firstboot, mineos-theme
├── build/           live-build-Konfiguration + Build-Orchestrierung
├── installer/       Preseed für debian-installer
├── docs/            Architektur, Build, Test, Feedback
├── preview/         Browser-Vorschau des Rices
└── scripts/         Validierung + Preview-Helfer
```

---

## Feedback

Das ist bewusst **einmal komplett angefertigt** – du testest und gibst Feedback. Siehe `docs/FEEDBACK.md` für eine strukturierte Vorlage. Die Dateien sind so organisiert, dass Änderungen an einer Stelle (z. B. eine Farbe) über das Build-System überall ankommen.

> **Hinweis zu GitHub:** Das Repo wird erst nach Bekanntgabe des neuen GitHub-Accounts erstellt. Die lokale Git-Historie wird vorbereitet.

---

## Lizenz

Scripts und Konfigurationen: MIT (siehe `LICENSE`).  
Branding-Assets: von Grund neu erstellt, frei nutzbar. Eingebundene upstream-Projekte (Debian, Plasma, i3, OneClient, Prism Launcher) behalten ihre jeweiligen Lizenzen.
