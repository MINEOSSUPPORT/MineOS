# Test-Anleitung (Feedback-Runde 1)

## 0. Vor dem Booten

- [ ] `scripts/validate.sh` läuft ohne Fehler
- [ ] `preview/index.html` im Browser ansehen → sieht das Design „cool" aus?
- [ ] SHA256 der ISO stimmt (`sha256sum -c mineos-*.sha256`)

## 1. Boot

- [ ] GRUB-Menü erscheint im MineOS-Look (Grass-Block, dunkel)
- [ ] UEFI **und** BIOS booten
- [ ] Plymouth-Splash statt Text-Spinner
- [ ] Limine-Variante bootet (`build/install-limine.sh` im Live-System)
- [ ] Marken/Einträge: MineOS (KDE), MineOS (i3), MineOS (Sway), Advanced

## 2. Erster Start

- [ ] Welcome-Fenster erscheint automatisch (KDE)
- [ ] Welcome-Buttons funktionieren (Einrichtung, Desktop wechseln, Theme, Update, Hilfe)
- [ ] Welcome erscheint nach Neustart **nicht** erneut (Marker gesetzt)
- [ ] Darkmode ist sofort aktiv (Plasma, GTK, Terminal)
- [ ] SDDM-Theme mit Logo und Uhrzeit
- [ ] Wallpaper = Grass-Fields

## 3. KDE-Rice

- [ ] Panel unten, Farben grün/dunkel, Schrift sauber
- [ ] `mineos-theme toggle` schaltet hell/dunkel und zurück
- [ ] Alle Icons/Launcher vorhanden (kein fehlendes Logo)

## 4. i3 / Sway

- [ ] `mineos-switch i3` → i3 startet mit Rofi, Polybar, Wallpaper
- [ ] `Mod+Enter` Terminal, `Mod+D` Rofi, `Mod+Q` Exit-Menü
- [ ] Lautstärke/Helligkeit per Keys funktionieren
- [ ] `mineos-switch sway` → Sway mit Waybar startet
- [ ] Waybar-Dateien gültig (CSS/JSON), Rofi-Theme greift

## 5. Minecraft

- [ ] OneClient startet und zeigt sein Onboarding
- [ ] Prism Launcher startet mit Java 21/17
- [ ] Beide Launcher in KDE-Menü und Rofi sichtbar
- [ ] 1.8.9-Instanz startet (Java-Fallback)

## 6. Installer

- [ ] Preseed Installation ohne Rückfragen (User/Hostname/Locale)
- [ ] Nach Installation: Welcome-Fenster genau einmal
- [ ] GRUB-Theme auch auf installiertem System aktiv

---

Feedback bitte mit `FEEDBACK.md` geben. Screenshots sind sehr hilfreich.
