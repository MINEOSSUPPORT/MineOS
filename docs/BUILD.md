# Build-Anleitung

## Voraussetzungen

Empfohlen: Debian 12/13 oder Ubuntu 24.04 (WSL2 funktioniert für das Staging und die Validierung; für ein sauberes ISO eine echte Debian-Umgebung nutzen).

```bash
sudo apt update
sudo apt install live-build xorriso librsvg2-bin debootstrap \
                 curl wget ca-certificates git python3 gettext-base
```

## Standard-Build (online)

```bash
cd build
./build.sh
```

Das Skript:
1. ruft `scripts/validate.sh`,
2. staged alle Dateien nach `config/includes.chroot`,
3. lädt OneClient `.deb` nach `config/packages.chroot`,
4. ruft `lb clean && lb config && lb build`,
5. schreibt `build/mineos-1.0.0-grassblock-amd64.iso` plus `.sha256`.

## Build mit lokalem Debian-ISO

```bash
cd build
./build.sh --local-iso /mnt/c/Users/julia/Desktop/LINUXISO/Debian-DVD.iso
```

Das ISO wird read-only unter `/mnt/mineos-debian` gemountet und als `file://`-Apt-Quelle eingetragen. Prism Launcher und OneClient kommen weiterhin aus dem Netz (Backports/Releases). `--offline` bricht ab, wenn das Netz für diese beiden fehlt.

## Nur Stagen (ohne ISO-Bau)

```bash
cd build
./stage-includes.sh
ls -R config/includes.chroot | head -50
```

## Nur PNGs rendern

```bash
cd branding
./render-assets.sh          # benötigt rsvg-convert (librsvg2-bin)
```

## Bereinigung

```bash
cd build
./build.sh --clean          # löscht live-build-Arbeitsverzeichnisse (nicht die Quellen)
```

## Häufige Probleme

| Problem | Lösung |
|---|---|
| `lb: command not found` | `sudo apt install live-build` |
| `E: Package 'prismlauncher' has no installation candidate` | Backports-Datei in `config/archives/` prüfen; `lb clean` und neu bauen |
| OneClient-Download fehlschlägt | `ONECLIENT_VERSION` setzen oder `.deb` manuell nach `config/packages.chroot/` legen |
| `rsvg-convert: not found` | `sudo apt install librsvg2-bin`; SVG-Fallbacks funktionieren auch ohne PNG |
| WSL: Mount scheitert | `sudo mount -o loop,ro …` benötigt Loop-Support; alternativ `--local-iso` weglassen |

## ISO testen

Siehe `TESTING.md`. Empfohlen: QEMU mit 4 GB RAM, 40 GB Disk, OVMF für UEFI.
