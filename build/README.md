# Build-Verzeichnis

Hier liegt das `live-build`-Projekt. Die eigentlichen Inhalte liegen **eine Ebene höher** in `branding/`, `desktop/`, `apps/` und `installer/`; `stage-includes.sh` kopiert sie hierher.

## Wichtige Dateien

| Datei | Zweck |
|---|---|
| `build.sh` | Haupt-Einstieg: Validierung → Staging → OneClient-Download → `lb build` |
| `stage-includes.sh` | Quelldateien → `config/includes.chroot/` (mit CRLF-Bereinigung) |
| `fetch-oneclient.sh` | Lädt das OneClient-`.deb` von GitHub Releases |
| `install-limine.sh` | Optional GRUB → Limine wechseln |
| `auto/config` | `lb config noauto …` mit allen MineOS-Optionen |
| `config/package-lists/` | Pakete: common, kde, i3, gaming |
| `config/archives/` | `trixie-backports` für Prism Launcher; optional lokales ISO |
| `config/hooks/normal/` | Finalisierung (GRUB/SDDM/Plymouth, Marker, Skel-Configs) |
| `config/includes.chroot/` | **generiert** – nicht manuell bearbeiten |
| `includes/` | direkt gestagte Systemdateien (GRUB/SDDM/os-release/GTK) |

## Schnell

```bash
./build.sh
./build.sh --local-iso ../Debian-DVD.iso
./build.sh --offline          # OneClient aus config/packages.chroot/
./build.sh --clean
```

Das Ergebnis liegt als `mineos-*.iso` in diesem Verzeichnis.
