# MineOS SDDM Theme

A minimal, dark SDDM QML theme for MineOS 0.1 "Grass Block".

## Files

- `MineOS/theme.conf` – theme configuration (colors, user filtering)
- `MineOS/Main.qml` – QML UI (user list, password field, session chooser, clock, power buttons)
- `MineOS/metadata.desktop` – SDDM theme metadata

No external images/fonts required: the Grass-Block identity is expressed via the MineOS palette and subtle pixel grid drawn in QML. To use the full SVG logo instead, install it under `/usr/share/mineos/branding/logo/mineos-logo.svg` and add an `Image { source: "file:///usr/share/mineos/branding/logo/mineos-logo.svg" }` item above the title.

## Install

```bash
sudo mkdir -p /usr/share/sddm/themes/MineOS
sudo cp -r MineOS/* /usr/share/sddm/themes/MineOS/

# Select theme
sudoedit /etc/sddm.conf.d/10-theme.conf
# [General]
# Theme=MineOS

# Or with sddm-tools if available:
# sddm-greeter --test-mode --theme /usr/share/sddm/themes/MineOS
```

Dependencies: QtQuick 2.x, QtQuick.Controls 2.x, QtQuick.Layouts 1.x, SddmComponents 2.0 (all shipped by SDDM/Qt on Debian). No custom QML modules.

## Notes

- Darkmode-first: background `#0E1210`, panel `#161B18`, surface `#1D2420`.
- Accent `#A5D66A`, grass `#7CB342`, text `#E8F0E6`.
- Users are populated via SDDM's `userModel`, sessions via `sessionModel`.
- Password field receives focus on load; Enter triggers login.
