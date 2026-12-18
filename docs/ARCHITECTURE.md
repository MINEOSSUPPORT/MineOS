# Architektur

## Leitidee: eine Quelle, viele Ziele

Alle sichtbaren Dinge (Logo, Farben, Rices, Welcome-App) liegen **einmal** im Repo. Das Build-System kopiert sie an die Orte, an denen das Betriebssystem sie erwartet. Es gibt keine zweiten, veralteten Kopien.

```
branding/ ─┐
desktop/  ─┼──> build/stage-includes.sh ──> build/config/includes.chroot/ ──> live ISO
apps/     ─┘                                        │
                                                    └──> /usr/share/mineos, /usr/bin, /etc/skel
```

## Schichten

1. **Debian-Basis (trixie)** – `live-build` erzeugt ein hybrid ISO (BIOS + UEFI).
2. **Paketschicht** – `build/config/package-lists/*.list.chroot`: KDE, i3/sway, Gaming, Tools. Prism Launcher kommt aus `trixie-backports` (contrib), OneClient als `.deb` aus den GitHub-Releases.
3. **Branding-Schicht** – GRUB/Plymouth/SDDM greifen auf die Assets unter `/usr/share/mineos/branding` zu.
4. **Desktop-Schicht** – KDE ist Default-Session; i3 und Sway werden parallel installiert. `mineos-switch` schreibt `~/.xinitrc` und `~/.config/mineos/session`.
5. **First-Boot-Schicht** – `/etc/skel/.config/autostart` startet `mineos-welcome` genau einmal (Marker `~/.config/mineos/welcome-seen`). Danach übernimmt `mineos-firstboot` Locale/User/Hostname.

## Dateiziele im Live-System

| Quelle | Ziel im ISO |
|---|---|
| `branding/**` | `/usr/share/mineos/branding/**` |
| `branding/grub/` | `/usr/share/grub/themes/mineos/` |
| `branding/plymouth/` | `/usr/share/plymouth/themes/mineos/` |
| `branding/sddm/MineOS/` | `/usr/share/sddm/themes/MineOS/` |
| `desktop/kde/scripts/apply-kde-rice.sh` | `/usr/bin/mineos-apply-kde` |
| `desktop/kde/colors/*.colors` | `/usr/share/mineos/kde/colors/` |
| `apps/mineos-welcome/mineos-welcome.py` | `/usr/bin/mineos-welcome` |
| `apps/mineos-*/…` | `/usr/bin/mineos-*` + `/usr/share/applications/*.desktop` |
| `desktop/i3/` | `/usr/share/mineos/desktops/i3/` |
| `desktop/sway/` | `/usr/share/mineos/desktops/sway/` |
| `installer/preseed.cfg` | `/usr/share/mineos/installer/preseed.cfg` |

## Darkmode

Standardmäßig dunkel – auf drei Ebenen konsistent:

- Plasma: `MineOS.colors` via `plasma-apply-colorscheme`
- GTK/Qt: `settings.ini`, `~/.config/qt5ct`/`qt6ct`, `gsettings color-scheme=prefer-dark`
- Boot: GRUB/Plymouth/SDDM mit `#0E1210`-Hintergrund

`mineos-theme toggle` schaltet zwischen `MineOS.colors` und `MineOS-Light.colors`.

## Bootloader

GRUB ist der Default (BIOS + UEFI, `grub-efi-amd64`). Die Limine-Konfiguration liegt unter `/usr/share/mineos/boot/limine/limine.conf` und wird mit `build/install-limine.sh` aktiviert. Beide nutzen dasselbe Grass-Block-Motiv. Ein Wechsel lässt sich jederzeit rückgängig machen (`grub-install`/`update-grub`).

## Minecraft

- **Prism Launcher**: Paket `prismlauncher` aus `trixie-backports` (contrib).
- **OneClient**: `.deb` von `https://github.com/Polyfrost/OneLauncher/releases/latest` → `build/config/packages.chroot/` → live-build installiert es automatisch.
- **Java**: `openjdk-21-jre-headless` + `openjdk-17-jre-headless` (1.21.x bzw. 1.8.9/ohne Mods).
- Desktop-Dateien liegen in `/usr/share/applications`, damit beide Launcher in KDE und Rofi erscheinen.
