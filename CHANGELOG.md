# Changelog

All notable user-facing changes should be documented here.

## Unreleased

- **Quick Timer widget** (D-80): three preset lengths (5, 10 and 25 minutes, editable from 1 to 180), one tap starts one. The 4x1 shows when each would end. When it ends the island pops in a notification with a Start button and the timer says "Time's up" until you dismiss or restart it. As with Pomodoro, a plasmashell restart loses running timers, and Do Not Disturb (yours or Pomodoro's) hides the end notification.
- **Pomodoro reset is a stop square** (D-80), as in the Quick Timer.
- **The closed island follows a running timer** (D-80): with several timers, the running one that ends soonest is shown, and a dot says another has finished. Before, a finished timer took the place of a running one.
- **Claude Code sessions no longer stick on "working" or "Needs your OK"** (D-79): pressing Esc or Ctrl-C, closing the session's window or a late event after a turn ended now clears the tile within about 25 seconds; a permission request no longer turns back into "working" after a few seconds; and the tile stays working while a background subagent runs. To notice an interrupt, the helper reads the last entry of the session's transcript (nothing is kept). **To get it:** the helper is not part of the widget package, so from an up-to-date clone run `./integrations/claude-code/install.sh` (your hooks in `~/.claude/settings.json` do not change), then end the running helper with `pkill -f kove_daemon.py`; your next prompt starts the new one.

## 0.4.1-alpha

Fixes and the notifications card since 0.4.0-alpha.

- **Notifications card in the welcome tour:** a new third card says Kove shows notifications and that Plasma can still show its own popup, with a button that opens System Settings (popups are switched off per app there). People who already finished the tour see only this card, once; the widget settings page has the same note and button. Kove never changes your Plasma settings (D-76).
- **Notices no longer erase each other:** when two notifications arrive almost together (for example a Normal one and a Critical one), the one displaced before you could see it now shows again after the first; a small "+N" says how many more were passed over (they stay in the Control Center), and the pop-in has a dismiss cross on hover (D-77).
- **Closed-island scroll:** a sideways scroll no longer lowers the volume, and a touchpad changes it one step per notch of travel instead of one step per tiny event (D-78).
- **Deck over a pop-in:** double-clicking the island while a notification pop-in shows no longer cuts off the bottom of the deck and its page dots (D-78).
- **Place search:** a search that never gets an answer now ends with "failed" after 15 seconds instead of waiting forever (D-78).
- **Edge, Opera, Zen and Brave** are recognised as browsers for the media view (D-78).

## 0.4.0-alpha

Work since 0.3.2 (the last upstream release) on the Kove fork. The first Kove release, an alpha.

- **Renamed to Kove:** the package is now **Kove** with its own plugin ID, `io.github.asutosh2203.kove` (D-66), so it installs next to the upstream Dynamic Island instead of replacing it. Plasma keeps settings per plugin ID, so a fresh install starts with default settings, presets and Control Center layout. The optional panel preset is now **Kove Panel**, and the release file is `kove-<version>.plasmoid`.
- **Welcome tour:** the first time you open the island after an update, the deck opens on a short, skippable tour (five cards: the island, live activities, the deck, making it yours, gestures and setup). Skip or Done ends it for this version; a small button beside the pencil in the Control Center (and "Show the welcome tour again" in the widget settings) brings it back. The fourth card offers an optional "Essentials" example page (Clock, Weather, Pomodoro and System Monitor); nothing is added unless you ask (D-69).
- **Spinning disc (Pill):** the compact album art turns slowly like a record while music plays, with a small hub, holds its angle when paused and starts at the beginning for a new track. It uses the shared 8 fps clock and costs nothing while paused (D-68).
- **Two looks:** Dynamic Notch (flush with the top edge) and Dynamic Pill (floating), chosen in the settings.
- **Idle face:** time and weather (Open-Meteo, manual city, Celsius or Fahrenheit); the time opens a calendar and the weather the forecast. The idle face returns 30 seconds after playback stops.
- **Deck:** the island expands into pages: Live, up to three presets and the Control Center, with a page-control capsule that also scrubs by dragging.
- **Live page:** media, jobs and downloads as tiles or a compact list.
- **Preset editor and widgets:** arrange widgets per page in an edit mode. New built-in widgets: Clock, World Clock, Weather, Pomodoro, System Monitor and Claude Code.
- **Claude Code integration (optional):** sessions as live tiles with "Needs your OK" and "Done" states, notifications, click-through to the session's window and an opt-in status-line helper for plan usage.
- **Notifications:** click-through (live action, URL, then app), inline reply from the expanded popup, a priority order by urgency, and Do Not Disturb respected by Kove's own pop-ins.
- **Media:** elapsed time (also when a browser gives no track length), better player choice, remote cover art cached on disk, and YouTube hover previews no longer pop up.
- **Control Center:** a cursor glow on expanded surfaces (switchable), edge fades on scrolling content, and the Light/Dark tile replaced by "Theme settings", which only opens Global Theme settings.
- **Performance:** decorative animation runs on one shared 8 fps clock and pauses under a fullscreen window. The idle face with its animated weather icon costs about 0.5 to 0.8% of one core (a 6-hour soak: median 0.53%; a 2-hour run: 0.83%); with nothing animating it is about 0.1 to 0.2%. Measurements are in `docs/PERFORMANCE.md`.
- **Kove's own banner:** the README banner is drawn for Kove, not inherited from upstream.
- **Security and robustness:** text that comes from outside (notifications, track and artist names, job and Claude Code fields) is shown as plain text, never rich text; a weather request that never answers is ended after 15 seconds and retried; the Claude Code socket and state live in the per-user runtime directory only; a launcher id must start with a letter or digit; widget, page and span ids in saved presets that match object member names are ignored.
- **Media, behaviour of the island:** the island opens for something that happens in a player (play, pause, a new track), never because a player app was opened or closed; the first Play after a player reopens expands it and shows the progress bar and times; and the media views no longer log errors when a player closes while they are showing. A browser with no artwork shows the video glyph instead of the music note; the Pill disc still follows what is playing, so browser music with real art keeps turning.
- **Time format:** a new setting (System default, 12-hour, 24-hour) applies to the idle face, notification times and the Clock, World Clock, Weather, Pomodoro and Claude Code widgets; a widget with its own explicit format keeps it.
- **Idle face:** the time (15 px) and temperature (14 px) are a little smaller, with the weather icon at 26 px, so the face changes less when media or a notification takes over.
- **Compact views:** the text and progress bar of a job, agent or timer are centred in the capsule, so the bar no longer sits against the bottom edge (most visible in the Pill).
- **Notifications and jobs:** text made of a very long run of unterminated markup (bodies, titles, app names, job fields) no longer stalls the island's text cleaning; it is bounded to 4000 characters before it is cleaned. A very long notification body can still freeze Plasma's own notification popup; that is a Plasma issue.
- **Known limits of this alpha:** English only (more languages are upcoming); not tested on hybrid-GPU laptops (hotfixes if needed); developed on Plasma 6.8 under Wayland. **Known issue:** on NVIDIA with Wayland, plasmashell's memory can grow about 7 to 9 MB an hour while the idle weather icon or the music bars repaint. It is an NVIDIA driver issue reproduced without Kove; restarting plasmashell resets it (see the README's Known issues).

## 0.3.2

- Added Node regression tests for notification text parsing, entity decoding, and emoji-safe truncation, and included the existing network/QML tests in the repository.
- Added push and pull-request CI for tests, QML/JS linting, package validation, and release metadata checks.
- Reduced background connectivity polling so `bluetoothctl`, `nmcli`, and `kdeconnect-cli` only run while the control center is open.
- Stopped the popup from stealing keyboard focus when the pointer passes over it, while keeping click-to-focus and outside-click dismissal.
- Bounded persisted control-center layout rows and aligned palette module sizes with the default layout.
- Made volume handling consistent up to 150% and kept tile settings actions usable when a slider's device is unavailable.
- Fixed suspended job artwork still animating, notification ordering not reflecting the newest item, HTML entity decoding in notification titles, and device lists dropping entries after the first three.
- Added accessible names, roles, keyboard activation, and focus indicators to core controls, plus i18n coverage for remaining UI strings.
- Rounded notification images with the same corner treatment as artwork thumbnails, and fixed a fallback-icon margin binding loop.

## 0.3.1

- Added concrete first-fit placement when adding control center modules by clicking them in the edit palette.
- Improved edit-mode drag placement so tiles reserve the hovered row-major position and displaced tiles move to the next available spot instead of jumping around the grid.
- Fixed wide dragged tiles missing their target when partially overlapping a taller tile.
- Simplified the network list tile into a cleaner connection summary and removed the Wi-Fi signal background fill.
- Fixed network connection indicators and Wi-Fi signal values using active interfaces instead of enabled radios or nearby access points.
- Matched network addresses to their connection, excluded loopback addresses, and added IPv6 address fallback.
- Made network parsing independent of the system language and preserved escaped connection names as plain text.
- Improved narrow network tile headers and disabled their action buttons while editing the layout.
- Hardened progress rendering and activity provider selection against transient invalid runtime data.
- Prevented missing artwork from producing null image URL warnings at startup.
- Made notification dismiss actions respect Plasma's closable state before closing rows.

## 0.3.0

### Activity pills

- Added dedicated compact and expanded layouts for music, notifications, and downloads/jobs, with automatic priority-based switching between active providers.
- Expanded the MPRIS presentation with album artwork, animated audio bars, playback progress and elapsed time, plus previous, play/pause, and next controls.
- Added per-job progress, status details, and pause, resume, and cancel controls when supported by the source application.
- Added expanded keyboard-layout announcements with the full layout name, display name, and short layout code.

### Notifications

- Fixed notification images and thumbnails by supporting Plasma image data and image URLs while keeping the application icon separate.
- Added an expanded multi-line notification preview and a compact pill with an animated unread indicator.
- Added configurable notification body length, preview line count, image visibility, and popup duration.
- Kept timed-out and system-popup-dismissed notifications in Dynamic Island's history until they are closed or cleared from the applet.
- Prevented expired notifications from invoking actions that Plasma has already invalidated.

### Configuration and polish

- Added a General configuration page with independent toggles for music, notification, job, and keyboard-layout activity providers.
- Added configurable durations for notification popups and other ongoing announcements.
- Kept floating popups within the nearest screen's bounds, including when the widget is placed near an edge, without changing the morph animation's origin.
- Made applet-owned labels, menus, checkboxes, and spin boxes follow KDE Plasma's configured font family across regular, demi-bold, and bold text.
- Removed the unsupported `shadowEnabled` property for Plasma 6 compatibility.

## 0.2.2

- Test release to validate the CI packaging workflow.

## 0.2.1

- Improved compatibility for newer Plasma versions

## 0.2.0

- Split the control center editor into its own QML component while keeping the tile renderer in the main island file.
- Moved control center tile bodies into dedicated QML components under `contents/ui/controlcenter/`.
- Extracted control center module metadata, default layout, icons, and size limits into a shared registry.
- Improved control center tile states, compact behavior, notification row sizing, slider feedback, and network/Bluetooth/power summaries.
- Added richer control center connectivity data for wired/Wi-Fi details, IP addresses, Bluetooth adapter/devices, and KDE Connect devices. Improved Notifications and KDE Connect tiles with richer rows, app/device details, quick actions, safer empty states, clearer live state, overflow hints, and compact-friendly quick actions.
- Fixed activity popup routing so new notifications and jobs are not masked by an active media player.
- Fixed the KDE Connect tile trying to open the KCM instead of the app.
- Added an optional Plasma Layout Template panel preset for manual/GitHub installs, including a 50 px centered top panel and Panel Colorizer setup when available.
- Removed unintended accent glow from icon-only and launcher-style control center tiles.
- Fixed the Wi-Fi networks tile showing a tiny signal fill bar when no signal value is available.
- Hardened control-center drag handling, notification row closing, and media button actions against stale runtime objects.
- Hardened control-center grid geometry against invalid host items, tiny popup widths, and non-finite placement values.
- Hardened brightness, volume, progress, Wi-Fi parsing, and layout math against malformed or delayed runtime data.
- Improved edit-mode mouse handling to reduce scroll/drag conflicts.
- Updated the fallback control center layout to match the polished release layout.

## 0.1.2

- Control center edit mode now keeps layout changes in a draft until Save is pressed.
- Added Cancel and Reset-to-default-draft actions for safer layout editing.
- Added a reserved-space preview while dragging tiles in the editable grid.

## 0.1.1

- Improved Dynamic Island sizing, popup positioning, media controls, and morph animation behavior.
- Added modular JSON-backed control center editing with draggable and resizable tiles.
- Added control center modules for user/power, media, notifications, volume, brightness, Wi-Fi, Bluetooth, battery, power mode, appearance, Theme, KDE Connect, and Settings.

## 0.1.0

- Initial public KDE Plasma 6 Dynamic Island widget release.
