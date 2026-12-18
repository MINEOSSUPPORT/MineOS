# Installer

MineOS nutzt primär den **Debian-Installer** (im Live-ISO enthalten) mit `preseed.cfg` für eine weitgehend automatische Installation.

## Dateien

- `preseed.cfg` – Locale de_DE, Tastatur de, Zeitzone Europe/Berlin, User `mineos`, Pakete inkl. i3/Sway/Minecraft.

## Nutzung

Im Boot-Menü „Advanced" → „Install" → beim Kernel-Start `preseed/file=/cdrom/preseed.cfg` übergeben (beim Boot prompt `Esc`, dann `auto preseed/file=/cdrom/preseed.cfg`).

Alternativ liegt die Datei im Live-System unter `/usr/share/mineos/installer/preseed.cfg`.

## Wichtig

Das Demo-Passwort `mineos` **vor dem produktiven Einsatz ändern** (`passwd/user-password` und `passwd/user-password-again`) oder einen SSH-Key/verschlüsseltes Passwort verwenden.

## Calamares (geplant, v0.2)

Für v0.2 ist ein Calamares-Installer mit MineOS-Branding geplant. Die Struktur dafür ist in `docs/ROADMAP.md` (bzw. `ROADMAP.md`) vorbereitet. Bis dahin ist der Preseed der unterstützte Weg.
