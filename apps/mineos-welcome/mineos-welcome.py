#!/usr/bin/env python3
"""mineos-welcome.py – MineOS-Begrüßungs-App (Python 3, GTK 3).

Zeigt die MineOS-Tagline, das Logo und sechs Aktionen. Falls python3-gi /
Gtk 3 nicht verfügbar ist, wird automatisch auf yad/zenity und danach auf ein
CLI-Menü zurückgefallen. Es werden keine externen Ressourcen heruntergeladen.

Optionen:
  --force   Welcome auch dann zeigen, wenn der Marker bereits gesetzt ist
  --kde     Desktop-Hinweis: KDE Plasma (Standard)
  --i3      Desktop-Hinweis: i3
  --sway    Desktop-Hinweis: sway
  --version Version ausgeben und beenden
"""

import os
import shutil
import subprocess
import sys

VERSION = "1.0.0"
APP_NAME = "MineOS Willkommen"
TAGLINE = "Baue dein Desktop. Block für Block."
LOGO_PATH = "/usr/share/mineos/branding/logo/mineos-logo.svg"
DOC_PATH = "/usr/share/doc/mineos/README.md"
DOC_URL = "https://github.com/mineos-linux/mineos/blob/main/README.md"
CONFIG_DIR = os.path.join(os.path.expanduser("~"), ".config", "mineos")
MARKER_PATH = os.path.join(CONFIG_DIR, "welcome-seen")

DESKTOP_NAMES = {
    "kde": "KDE Plasma",
    "i3": "i3",
    "sway": "sway",
}


def log(message):
    print("[mineos-welcome] " + str(message), file=sys.stderr)


def parse_args(argv):
    """Einfache Flag-Parsing-Funktion ohne externe Abhängigkeiten."""
    opts = {"force": False, "desktop": "kde", "version": False}
    for arg in argv:
        if arg == "--force":
            opts["force"] = True
        elif arg == "--kde":
            opts["desktop"] = "kde"
        elif arg == "--i3":
            opts["desktop"] = "i3"
        elif arg == "--sway":
            opts["desktop"] = "sway"
        elif arg in ("--version", "-V", "-v"):
            opts["version"] = True
        elif arg in ("--help", "-h"):
            print(__doc__)
            sys.exit(0)
        else:
            log("Unbekannte Option wird ignoriert: " + arg)
    return opts


def marker_seen():
    return os.path.exists(MARKER_PATH)


def set_marker():
    try:
        os.makedirs(CONFIG_DIR, exist_ok=True)
        with open(MARKER_PATH, "w", encoding="utf-8") as handle:
            handle.write("seen\n")
        log("Marker gesetzt: " + MARKER_PATH)
    except OSError as exc:
        log("Marker konnte nicht gesetzt werden: " + exc)


def launch(detached, command):
    """Befehl starten; detached=True für GUI-Apps, sonst synchron."""
    log("Starte: " + " ".join(command))
    try:
        if detached:
            subprocess.Popen(command, stdout=subprocess.DEVNULL,
                             stderr=subprocess.DEVNULL)
        else:
            subprocess.call(command)
    except (OSError, subprocess.SubprocessError) as exc:
        log("Befehl fehlgeschlagen: " + exc)


def action_setup():
    launch(True, ["mineos-firstboot"])


def action_switch():
    launch(True, ["mineos-switch", "--menu"])


def action_theme():
    launch(False, ["mineos-theme", "toggle"])


def action_update():
    command = ("sudo apt update && sudo apt upgrade -y; "
               "echo '--- Abschluss: Enter zum Schließen ---'; read _")
    for terminal in ("x-terminal-emulator", "konsole", "xfce4-terminal",
                     "gnome-terminal", "xterm"):
        if shutil.which(terminal):
            launch(True, [terminal, "-e", "bash", "-lc", command])
            return
    # Letzter Fallback: ohne Terminal-Fenster im Hintergrund aktualisieren.
    launch(True, ["bash", "-lc", "sudo apt update && sudo apt upgrade -y"])


def action_help():
    if os.path.exists(DOC_PATH):
        for viewer in ("xdg-open", "gio"):
            if shutil.which(viewer):
                if viewer == "gio":
                    launch(True, ["gio", "open", DOC_PATH])
                else:
                    launch(True, ["xdg-open", DOC_PATH])
                return
        launch(True, ["less", DOC_PATH])
    else:
        for browser in ("xdg-open", "firefox", "chromium"):
            if shutil.which(browser):
                launch(True, [browser, DOC_URL])
                return
        log("Dokumentation: " + DOC_URL)


def actions():
    """Liste der Aktionen: (Label, Funktion)."""
    return [
        ("Einrichtung starten", action_setup),
        ("Desktop wechseln", action_switch),
        ("Hell/Dunkel", action_theme),
        ("System aktualisieren", action_update),
        ("Hilfe & Dokumentation", action_help),
        ("Schließen", None),
    ]


def run_cli(desktop):
    print("=" * 52)
    print("  " + APP_NAME)
    print("  " + TAGLINE)
    print("  Desktop: " + DESKTOP_NAMES.get(desktop, desktop))
    print("=" * 52)
    while True:
        for index, (label, _) in enumerate(actions(), start=1):
            print("  {0}) {1}".format(index, label))
        try:
            raw = input("Auswahl [1-6]: ").strip()
        except (EOFError, KeyboardInterrupt):
            print()
            break
        if raw in ("", "6", "q", "Q", "exit"):
            break
        try:
            choice = int(raw)
        except ValueError:
            print("Bitte eine Zahl zwischen 1 und 6 eingeben.")
            continue
        items = actions()
        if 1 <= choice <= len(items):
            callback = items[choice - 1][1]
            if callback is None:
                break
            callback()
        else:
            print("Ungültige Auswahl.")


def run_yad(desktop):
    """GTK-Dialog via yad oder zenity (mit --html, sofern möglich)."""
    yad = shutil.which("yad")
    zenity = shutil.which("zenity")
    text = ("<b>Willkommen bei MineOS!</b>\n\n"
            + TAGLINE + "\n\n"
            "Desktop: " + DESKTOP_NAMES.get(desktop, desktop)
            + "\n\nWähle eine Aktion:")
    if yad:
        args = [yad, "--title=" + APP_NAME, "--width=460",
                "--text=" + text, "--text-align=left", "--center",
                "--window-icon=mineos"]
        if os.path.exists(LOGO_PATH):
            args.append("--image=" + LOGO_PATH)
        labels = [label for label, _ in actions()]
        args.append("--button=" + labels[0] + ":0")
        args.append("--button=" + labels[1] + ":1")
        args.append("--button=" + labels[2] + ":2")
        args.append("--button=" + labels[3] + ":3")
        args.append("--button=" + labels[4] + ":4")
        args.append("--button=" + labels[5] + ":5")
    elif zenity:
        plain = (text.replace("<b>", "").replace("</b>", "")
                 .replace("\n\n", "\n"))
        args = [zenity, "--title=" + APP_NAME, "--width=460",
                "--height=420", "--list", "--radiolist", "--column=Aktivierung",
                "--column=Aktion", "--text=" + plain]
        for index, (label, _callback) in enumerate(actions()):
            state = "TRUE" if index == 0 else "FALSE"
            args.append(state)
            args.append(label)
    else:
        return False
    try:
        proc = subprocess.run(args, stdout=subprocess.PIPE,
                              stderr=subprocess.DEVNULL, check=False)
        answer = proc.stdout.decode("utf-8", "replace").strip()
        if not answer:
            return True
        if yad:
            index = int(answer) + 1  # yad liefert die Button-ID (0-basiert)
        else:
            label, _sep, _rest = answer.partition("|")
            matches = [i for i, (name, _cb) in enumerate(actions(), start=1)
                       if name == label.strip()]
            if not matches:
                return True
            index = matches[0]
        items = actions()
        if 1 <= index <= len(items):
            callback = items[index - 1][1]
            if callback is not None:
                callback()
    except (OSError, ValueError, subprocess.SubprocessError) as exc:
        log("yad/zenity-Dialog fehlgeschlagen: " + exc)
    return True


def run_gtk(desktop):
    """GTK-3-Oberfläche via python3-gi. Gibt False bei fehlendem gi zurück."""
    try:
        import gi
        gi.require_version("Gtk", "3.0")
        from gi.repository import Gtk, GdkPixbuf, Gdk
    except (ImportError, ValueError) as exc:
        log("GTK nicht verfügbar (" + exc + ") – Fallback wird verwendet")
        return False

    window = Gtk.Window(title=APP_NAME)
    window.set_border_width(18)
    window.set_default_size(480, 620)
    window.set_position(Gtk.WindowPosition.CENTER)
    window.set_resizable(True)

    icon = GdkPixbuf.Pixbuf.new_from_file(LOGO_PATH) if os.path.exists(LOGO_PATH) else None
    if icon is not None:
        scaled = icon.scale_simple(128, 128, GdkPixbuf.InterpType.BILINEAR)
        image = Gtk.Image.new_from_pixbuf(scaled)
        window.set_icon(icon)
    else:
        image = Gtk.Label(label="MINEOS")
        image.get_style_context().add_class("mineos-fallback-logo")

    box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
    box.set_homogeneous(False)
    box.pack_start(image, False, False, 6)

    heading = Gtk.Label()
    heading.set_markup("<span size='x-large' weight='bold'>Willkommen bei MineOS!</span>")
    box.pack_start(heading, False, False, 0)

    tagline = Gtk.Label(label=TAGLINE)
    tagline.get_style_context().add_class("mineos-tagline")
    box.pack_start(tagline, False, False, 0)

    hint = Gtk.Label(label="Aktiver Desktop: " + DESKTOP_NAMES.get(desktop, desktop))
    hint.set_line_wrap(True)
    box.pack_start(hint, False, False, 8)

    separator = Gtk.Separator(orientation=Gtk.Orientation.HORIZONTAL)
    box.pack_start(separator, False, False, 4)

    scroll = Gtk.ScrolledWindow()
    scroll.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
    button_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
    button_box.set_border_width(4)
    scroll.add(button_box)
    box.pack_start(scroll, True, True, 0)

    def on_clicked(_widget, callback):
        if callback is not None:
            callback()

    for label, callback in actions():
        button = Gtk.Button(label=label)
        button.set_hexpand(True)
        button.connect("clicked", on_clicked, callback)
        button_box.pack_start(button, False, False, 0)

    def on_delete(_window, _event):
        set_marker()
        Gtk.main_quit()
        return False

    window.connect("delete-event", on_delete)
    window.add(box)
    window.show_all()

    try:
        Gtk.main()
    except KeyboardInterrupt:
        set_marker()
    return True


def main(argv=None):
    opts = parse_args(sys.argv[1:] if argv is None else argv)
    if opts["version"]:
        print(APP_NAME + " " + VERSION)
        return 0

    if marker_seen() and not opts["force"]:
        log("Welcome bereits gesehen – Marker vorhanden. Mit --force erneut zeigen.")
        return 0

    desktop = opts["desktop"]
    log("Zeige Welcome für " + DESKTOP_NAMES.get(desktop, desktop))
    shown = False
    if os.environ.get("DISPLAY") or os.environ.get("WAYLAND_DISPLAY"):
        shown = run_gtk(desktop)
        if not shown:
            shown = run_yad(desktop)
    if not shown:
        run_cli(desktop)

    set_marker()
    return 0


if __name__ == "__main__":
    sys.exit(main())
