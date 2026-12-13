<p align="center">
  <img src="assets/readme-banner.svg" alt="Kove, a Dynamic Island for KDE Plasma 6">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/KDE%20Plasma-6-1d99f3?style=for-the-badge&logo=kde&logoColor=white" alt="KDE Plasma 6">
  <img src="https://img.shields.io/badge/Status-Alpha-f59e0b?style=for-the-badge" alt="Alpha status">
  <img src="https://img.shields.io/badge/License-GPL--3.0--or--later-22c55e?style=for-the-badge" alt="GPL-3.0-or-later license">
</p>

<p align="center">
  <a href="https://github.com/asutosh2203/groove/releases"><img src="https://img.shields.io/github/v/release/asutosh2203/groove?include_prereleases&sort=semver&style=flat-square&label=release" alt="Latest release"></a>
  <a href="https://github.com/asutosh2203/groove/releases"><img src="https://img.shields.io/github/downloads/asutosh2203/groove/total?style=flat-square" alt="Release downloads"></a>
  <a href="https://github.com/asutosh2203/groove/stargazers"><img src="https://img.shields.io/github/stars/asutosh2203/groove?style=flat-square" alt="GitHub stars"></a>
  <a href="https://github.com/asutosh2203/groove/issues"><img src="https://img.shields.io/github/issues/asutosh2203/groove?style=flat-square" alt="Open issues"></a>
  <a href="https://github.com/asutosh2203/groove/commits/main"><img src="https://img.shields.io/github/last-commit/asutosh2203/groove?style=flat-square" alt="Last commit"></a>
  <a href="https://github.com/asutosh2203/groove/actions/workflows/ci.yml"><img src="https://github.com/asutosh2203/groove/actions/workflows/ci.yml/badge.svg" alt="CI status"></a>
  <a href="https://doc.qt.io/qt-6/qmlapplications.html"><img src="https://img.shields.io/badge/built%20with-QML-41cd52?style=flat-square&logo=qt&logoColor=white" alt="Built with QML"></a>
</p>

**Kove** is a KDE Plasma 6 widget inspired by the iOS/macOS Dynamic Island: a compact black island in your panel that shows what is happening now (media, notifications, downloads, Claude Code sessions) and expands into a deck of pages: Live activity, your own widget presets, and a Control Center.

Kove is a fork of [Manu028's kde-plasma-dynamic-island](https://github.com/manu028-727/kde-plasma-dynamic-island) and keeps its GPL-3.0-or-later licence and credit. It is also inspired by [TaqsBlaze/notched](https://github.com/TaqsBlaze/notched), DynamicNotch and NexNotch.

https://github.com/user-attachments/assets/c6314ba3-6ebb-4e56-8728-354f9b848a01

## First run

The first time you open the island, the deck opens on a short welcome tour: six cards on the island, live activities, notifications, the deck, customizing it and the gestures. The notifications card has a button that opens System Settings. Skip it or finish it and it does not come back; the small help button beside the pencil in the Control Center (or "Show the welcome tour again" in the widget settings) replays it. The tour's fifth card has an optional "Add an example page" button that creates one page named Essentials (Clock, Weather, Pomodoro, System Monitor). Nothing is created unless you press it. Weather shows "Set a location" until you choose a city under **Idle display** in the widget settings.

## Instability warning

This package is in alpha state. It is usable, but bugs, visual glitches, missing edge cases, or Plasma-version-specific issues may happen while the widget is still evolving.

Kove is developed and tested on a desktop (Plasma 6.8, Wayland, one NVIDIA GPU driving the display). **It has not been tested on hybrid laptops** (integrated plus discrete GPU); the System Monitor's GPU readings in particular may keep a discrete GPU awake there. Hotfixes will follow if that turns out to be a problem.

## Known issues

- **Memory growth on NVIDIA with Wayland.** With NVIDIA's driver (open kernel modules, proprietary userspace) under Wayland, plasmashell's memory can grow slowly (about 7 to 9 MB an hour on the development machine, driver 620.73.04) while anything on the panel repaints continuously: the idle face's weather icon, the music bars. It is an NVIDIA driver issue that we reproduced without Kove, in a plain Qt Quick window, and it does not appear with Mesa's software OpenGL, Qt's software renderer or Vulkan. Restarting plasmashell (`systemctl --user restart plasma-plasmashell.service`) resets it. A workaround that stopped the growth in our test window is the environment variable `__NV_DISABLE_EXPLICIT_SYNC=1` (for example in a script under `~/.config/plasma-workspace/env/`); it roughly doubled CPU in that test, **we tested it outside plasmashell only**, and it affects every program in the session. AMD and Intel GPUs are not affected to our knowledge, but they are not fully tested. Details and numbers: [docs/PERFORMANCE.md](docs/PERFORMANCE.md), reproduction: [docs/nvidia-repaint-repro/](docs/nvidia-repaint-repro/).

- **Notifications can appear twice.** Kove shows notifications in the island, but Plasma can still draw its own popup, so each one may show twice. Kove never changes your Plasma settings. To keep only Kove's, open System Settings > Apps & Windows > Notifications > Configure for Applications…, choose an app and untick "Show popups". Plasma has no single switch for all apps, so repeat it per app; a newly installed app starts with popups on again. Moving the popups with Popup position under Configure for System… is a lighter alternative.

## Feedback

Found a bug or have an idea? Open a [GitHub issue](https://github.com/asutosh2203/groove/issues/new/choose), or leave a comment on the [KDE Store page](https://store.kde.org/p/2383196/). Kove is a one-person project, so there is no promise on response time. Please check the Known issues above first.

## Privacy and network use

Kove collects nothing. It has no telemetry and no analytics, and it makes no network request of its own beyond the ones below (this describes Kove's code, not Plasma's or Qt's own components):

- **Open-Meteo (weather).** Only after you set a city, `api.open-meteo.com` is asked for the forecast at that city's coordinates, and Open-Meteo sees your IP address as any web server does. The city search sends what you type to `geocoding-api.open-meteo.com`. With no city set, Kove makes no weather request.
- **Cover art.** If a media player publishes a web cover-art address, Kove downloads that image into `~/.cache/kove/art` (at most 50 MB in all, oldest removed first), and the player's host sees the request.
- **Links you click.** Clicking the weather opens a `yr.no` forecast page in your browser, built from the city you set; clicking the time opens your calendar app. Kove does not fetch those pages itself.
- **Claude Code helper (optional).** It stays on your machine: local sockets in your per-user runtime directory and the session D-Bus, with no internet code. Details: [integrations/claude-code/README.md](integrations/claude-code/README.md#privacy).

Weather data is by Open-Meteo.com, see [Credits](#credits).

## Languages

Kove is English only for now. More languages are upcoming; the widget manifests' text needs an export step for the translation catalogue first (see [docs/ROADMAP.md](docs/ROADMAP.md)).

## Features

**The island**
- Two looks sharing one engine, chosen under **Appearance** in the widget settings: **Dynamic Notch** (flush with the top edge; Kove makes the panel non-floating) and **Dynamic Pill** (a floating capsule). Switching restores the panel's original floating and thickness settings. For Pill, set the panel's **Floating** option to **Panel and applets** in Plasma's panel edit mode, otherwise a fresh install can sit flush against the top edge.
- **Time format** (widget settings): System default, 12-hour or 24-hour, applied to the idle face, notification times and the Clock, World Clock, Weather, Pomodoro and Claude Code widgets (a widget's own explicit time format still wins).
- Idle shows the time and weather (Open-Meteo, a city you search for yourself, Celsius or Fahrenheit). Clicking the time opens your calendar app (configurable), clicking the weather opens the forecast.
- Activities replace the idle face by priority: critical notifications, keyboard-layout announcements, normal notifications, jobs, then media. Each provider can be switched off in the settings. Low-urgency notifications are not treated as activities and only appear in the Control Center list.
- Decorative animation pauses while a fullscreen window covers the island's screen.

**Media, notifications, jobs**
- MPRIS media controls: previous, play/pause, next, album art, animated audio bars, track and artist, a progress bar with elapsed time (elapsed time alone when a browser publishes no track length), and player volume when exposed. The mute button mutes the default audio output, because MPRIS has no mute.
- Plasma notifications with app icons, images and thumbnails, multi-line previews, an unread indicator and retained history. Clicking one opens the live action, else its URL, else the app. A notification that offers a reply action shows an inline reply field when you hover it. When notifications arrive almost together, one that was replaced before you could see it shows again afterwards, and a normal one does not cut a critical one short; a small "+N" counts others that were passed over (they stay in the Control Center), and a pop-in you can close shows a dismiss cross on hover.
- Jobs and downloads from Plasma's job tracker, with progress and pause, resume and cancel when the source supports it. Firefox downloads show up only with the Plasma Integration browser extension and the `plasma-browser-integration` package installed.
- Kove's own pop-ins respect Plasma's Do Not Disturb (critical ones still show).

**Controls**
- Left click on the idle face's time or weather opens the calendar or forecast; anywhere else on an idle island it opens the deck. With something running it opens the Live page (or the activity popup for a notification or keyboard-layout announcement). Double click opens the Control Center. Middle click plays or pauses media. Scroll changes the active player's volume, or the system volume when no player exists, one step per mouse-wheel notch; sideways scrolling does nothing.
- The deck is a row of pages: Live (only while something runs), up to three presets, and the Control Center. A small capsule under the island moves between pages; you can also press and drag across it. Esc or a click outside closes the deck.
- Popups stay within the nearest display.

**Presets and widgets**
- Presets are pages of widgets you arrange in an edit mode (entered from the Control Center's pencil): add, remove and reorder widgets, pick a page size (Small, Wide or Tall) and edit each widget's settings in a form generated from its manifest.
- Built-in widgets: Clock, World Clock, Weather, Pomodoro (focus and break timer, optional Do Not Disturb during focus), Quick Timer (three editable preset lengths, one tap starts; while Do Not Disturb is on, Pomodoro's focus included, its end notification stays hidden and the island still shows the finished timer), System Monitor (CPU, GPU, RAM, temperatures, network and disk with a two-minute sparkline and optional hot alerts, read through KDE's sensor framework) and Claude Code (plan usage or spend, and recent sessions). More widgets are planned. If there's one you'd like to see, open a GitHub issue or leave a comment on the store page.
- A fresh install has no presets; the deck is Live plus the Control Center. The first-run tour can add one optional example page, "Essentials".

**Control Center**
- A modular grid with a persistent JSON layout, graphical edit mode, drag-to-swap, resizing and a module palette.
- Modules: user and power options, media, notifications, volume, brightness, Wi-Fi, a Network list, Bluetooth and Bluetooth devices, battery status and percentage, power mode, Theme settings (opens Global Theme settings; Kove never applies a theme), KDE Connect and Settings.
- The Network module shows an active connection and its address, with signal strength for connected Wi-Fi. Its indicator describes a network connection; it does not check Internet reachability.

## Claude Code integration

Kove can show your [Claude Code](https://claude.com/claude-code) sessions in the island, so you can leave the editor and still see what Claude is doing:

- **Live tile per session:** the project, what Claude is doing right now ("Editing main.qml", "Running: npm test…"), elapsed minutes, and progress ("3 of 7") when it keeps a task list.
- **Needs your OK:** when Claude waits for permission, the island says so in an accent colour with the command it wants to run, and sends a notification.
- **Done:** a short summary of Claude's last message, then it fades.
- **Click to jump back:** clicking a tile or notification raises the window the session runs in. If that window can't be identified (for example inside tmux), nothing is clickable rather than guessed.
- **Claude Code widget (opt-in):** plan usage (or an estimated spend on an API key) and recent sessions, fed by an optional status-line helper that chains your own status line.
- **Privacy:** commands, file names, task lists and messages are held in memory only, never stored or logged. Logs carry error types only. To notice that you interrupted Claude, the helper reads the last entry of the session's transcript while it is quiet; nothing from it is kept. If you enable the status-line helper, the widget keeps the last plan-usage percentages and reset times in the widget settings. Nothing runs while no session is active. Details: [integrations/claude-code/README.md](integrations/claude-code/README.md).

It is optional and lives in the repository, not in the widget package. **Setup in 4 steps:**

1. Install the dependencies: `python-dbus` and PyGObject (Arch: `python-dbus python-gobject`; Debian/Ubuntu: `python3-dbus python3-gi`; Fedora: `python3-dbus python3-gobject`).
2. From a clone of this repository, run `./integrations/claude-code/install.sh --merge`. It copies a few scripts to `~/.local/share/kove/claude-code/` and adds hooks to `~/.claude/settings.json` after backing it up. Leave out `--merge` to print the hooks instead.
3. Start a new Claude Code session (running sessions do not pick up new hooks).
4. Optional, for the plan-usage widget: run `./integrations/claude-code/install.sh --statusline`. It keeps your own status line and runs it unchanged.

Details, limits (tmux, Flatpak) and uninstall: [integrations/claude-code/README.md](integrations/claude-code/README.md).

## Install

**Requirements:** KDE Plasma 6 (developed and tested on 6.8 under Wayland; X11 and other Plasma versions are untested) and Qt 6. No other widgets are needed.

For the best visual result, install **Panel Colorizer** (`luisbocanegra.panel.colorizer`) first.

Kove can run without Panel Colorizer in a normal Plasma panel, but Panel Colorizer is required for the included **Kove Panel** preset because the preset uses it to make the panel background fully transparent.

### KDE Store

Kove is on the KDE Store: https://store.kde.org/p/2383196/ (Plasma 6 Applets). The older "Dynamic Island" listing there is the upstream project, not this fork.

**Get it:** in Plasma, right-click the desktop or panel, choose *Add Widgets*, then *Get New Widgets*, and search for "Kove". Or download `kove-<version>.plasmoid` from the store page or the [releases page](https://github.com/asutosh2203/groove/releases) and install it with the commands in the next section.

If Kove works for you, a rating on the store page helps others find it.

### From a release

Download `kove-<version>.plasmoid` from the [releases page](https://github.com/asutosh2203/groove/releases) and install it:

```bash
kpackagetool6 --type Plasma/Applet --install kove-<version>.plasmoid
```

Use `--upgrade` instead of `--install` to update, then add **Kove** from Plasma's widget picker.

### Manual Install (from a clone)

Clone the repository and build the package from the project folder (`kpackagetool6 --install .` would copy the whole repository, including `.git`, the docs and the tests, into your plasmoids folder, so install the built archive instead):

```bash
git clone https://github.com/asutosh2203/groove.git
cd groove
scripts/package.sh
kpackagetool6 --type Plasma/Applet --install kove-*.plasmoid
```

The package ID is `io.github.asutosh2203.kove`, separate from the upstream widget, so both can be installed side by side. The widget appears in the picker as **Kove**.

If you reinstall after edits, build again and upgrade:

```bash
scripts/package.sh
kpackagetool6 --type Plasma/Applet --upgrade kove-*.plasmoid
```

Then add the widget from Plasma's widget picker.

### Panel setup

For the best result, put it alone in a small centered top panel:

1. Add a new empty panel.
2. Move it to the top edge.
3. Set the panel length to fit content.
4. Set alignment to center.
5. Set height to about `50 px` (the widget adjusts itself, but this looked best).
6. Add only the widget to that panel.
7. Set the panel opacity to translucent, or use Panel Colorizer for a fully invisible panel background.

It still works in a normal panel; the dedicated transparent panel is only the intended visual setup. In Notch mode Kove sets the panel to non-floating at a fixed thickness and restores your original values when you switch back to Pill.

#### Optional Panel Preset

This repository includes an optional Plasma panel preset in `extras/` for users installing from a clone. It is not shipped in the `.plasmoid` release because it requires Panel Colorizer (`luisbocanegra.panel.colorizer`) for the intended transparent panel setup. To install it, from the root of the project folder:

```bash
kpackagetool6 --type Plasma/LayoutTemplate --install extras/layout-template/io.github.asutosh2203.kove.panel
```

You can either install it this way or follow the panel setup steps above.

After installing it, use Plasma's **Add Panel** menu and choose **Kove Panel**. The preset creates a small centered top panel, adds this widget, adds Panel Colorizer, hides Panel Colorizer's own widget during normal use, and disables the native panel background for a transparent island panel.

If you edit the preset, upgrade it with:

```bash
kpackagetool6 --type Plasma/LayoutTemplate --upgrade extras/layout-template/io.github.asutosh2203.kove.panel
```

## Uninstall

Remove Kove from the panel first (Plasma deletes the widget's settings with it), then remove the package and the cover-art cache:

```bash
kpackagetool6 --type Plasma/Applet --remove io.github.asutosh2203.kove
rm -r ~/.cache/kove
```

`~/.cache/kove/art/` holds downloaded album art (at most 50 MB). If you installed the optional panel preset, remove it with `kpackagetool6 --type Plasma/LayoutTemplate --remove io.github.asutosh2203.kove.panel`.

If you used the Claude Code integration, also:

- Run `./integrations/claude-code/install.sh --statusline-remove` if you enabled the status line (it restores your own).
- Delete the hook entries that point at `kove_hook.py` from `~/.claude/settings.json`. There is no removal flag for the hooks; each `--merge` left a backup next to the file (`settings.json.bak-kove-<time>`), but restoring one also undoes any later change you made. Delete the backups (`settings.json.bak-*`) when you no longer need them.
- `rm -r ~/.local/share/kove ~/.local/state/kove` (the helper scripts, the saved status line, the error log).
- `$XDG_RUNTIME_DIR/kove/` (the socket and per-session state) is cleared when you log out.

## Development and testing

CI (see [docs/CI.md](docs/CI.md)) runs these checks, and so can you. The Qt tools live in `/usr/lib/qt6/bin` on Arch; on Ubuntu add that directory to `PATH` first.

```bash
node --test tests/*.test.cjs                                   # logic, registry, manifests, tokens
python3 -m unittest discover -s integrations/claude-code -q    # Claude Code integration
scripts/check-qml.sh                                           # qmllint over all QML and JS, with a per-file warning ratchet
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software qmltestrunner -input tests   # Qt Quick tests
scripts/package.sh                                             # build the installable archive
```

Releases are built from `v*` tags; the numeric part of the tag must match `KPlugin.Version` in `metadata.json`, and `-alpha` is the only suffix the version check accepts (for example `v0.4.1-alpha` matches `0.4.1`). Tags with a suffix are published as prereleases. Design decisions are in [docs/DECISIONS.md](docs/DECISIONS.md); the widget system is described in [docs/WIDGET-ARCHITECTURE.md](docs/WIDGET-ARCHITECTURE.md).

## Releases

See [CHANGELOG.md](CHANGELOG.md) for release notes.

## Notes

This targets Plasma 6 and was developed and tested on Plasma 6.8 under Wayland; other versions and X11 are untested, and it has not been tried on hybrid-GPU laptops. The interface is English only for now. Besides Qt and Kirigami it uses these Plasma and KDE modules (several are private and may change between Plasma versions):

- `org.kde.plasma.plasmoid`, `org.kde.plasma.core`, `org.kde.plasma.workspace.dbus`, `org.kde.plasma.workspace.keyboardlayout`, `org.kde.plasma.clock`
- `org.kde.notificationmanager`, `org.kde.taskmanager`, `org.kde.ksysguard.sensors`
- `org.kde.plasma.networkmanagement`
- `org.kde.plasma.private.mpris`, `.volume`, `.battery`, `.batterymonitor`, `.brightnesscontrolplugin`, `.digitalclock`

Downloads appear when the app reports them as Plasma jobs, such as file copies or browser/download integrations that use KDE notifications.

The control center layout is stored in Plasma configuration as JSON and is reset automatically to a default layout when no saved layout exists. In edit mode, drag tiles onto each other to swap placement, use the corner handle to resize, drag items from the side palette to add them, or drop existing tiles onto the palette to hide them.

## Roadmap

See [docs/ROADMAP.md](docs/ROADMAP.md).

## Credits

The weather icons are based on [Meteocons](https://github.com/basmilius/weather-icons) by Bas Milius (MIT, see `contents/ui/weather/icons/LICENSE-Meteocons.txt`). Weather data is by [Open-Meteo.com](https://open-meteo.com/) (CC BY 4.0).

## License

This project is licensed under the **GNU General Public License v3.0 or later** (GPL-3.0-or-later). The complete license text is available in [LICENSE](LICENSE) and on the [GNU website](https://www.gnu.org/licenses/gpl-3.0.html).

In practical terms, the GPL allows you to:

- Use the widget for any purpose, including personal or commercial use.
- Study how it works and modify the QML or other project files.
- Make and share copies of the original project.
- Share modified versions, including as part of another project.

If you distribute the original or a modified version, you must keep the GPL license and copyright notices, provide recipients with the corresponding source code (or a valid written offer for it), and license the distributed work under the GPL. You should also state clearly what you changed. The license does not require you to publish private modifications that you never distribute.

The software is provided **without warranty**, as described in the GPL. The license covers this project; KDE Plasma and any other software, services, media, or artwork that you use with the widget may have their own licenses and terms.
