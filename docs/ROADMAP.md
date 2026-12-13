# Roadmap

Last updated: 4 December 2026 (v0.4.0-alpha was released and listed on the KDE Store on 1 Dec, when the feature freeze, D-70, was lifted; v0.4.1-alpha, with D-76 to D-78, was released on GitHub and the KDE Store on 4 Dec). Decisions referenced as D-xx live in [DECISIONS.md](DECISIONS.md).

## Done
| Milestone | Scope | Commit |
|---|---|---|
| M1.1 | Fixed shell, Notch/Pill modes, 180×40 allocation | `ec4aae6` |
| M1.2 | Plasma panel integration, live floating/thickness switching | `e2e7243` |
| M1.2.1 | Notch-aware expanded geometry, rounded shoulders | `0741a75` |
| M1.2.2 | Expanded media polish, system-wide mute | `daed657` |
| M1.3 | Idle time and weather (Open-Meteo, manual location) | `ec378bd` |
| M1.3.1 | Meteocons assets, QML animation, idle polish | `0dcb095` |
| M1.4.1–M1.4.3 | Expanded notification rebuild, fixed geometry, adaptive density, urgency | `d7f8127`, `5f1e49b`, `fcc8007` |
| CC1–CC3 | Control Center media card, list clipping, relative timestamps | `a287728`, `17e6590` |
| CC4 | Control Center token consistency pass | `22d5d03` |
| — | Pill-mode Control Center side padding fix | `b1f6338` |
| CC5 | KDE Connect card: D-Bus state, empty/connected/not-nearby states, theme phone glyph, notification card action icons | `cac7071` |
| — | CI on Node 26, all Node tests auto-run | `2c58eb0`, `a9fc274` |
| Q3 | CI hardening: one job in a pinned Arch container (image tag + Archive snapshot), real qmllint over all QML and JS with a warning ratchet, Qt Quick tests in CI, Dependabot for actions (D-36, `docs/CI.md`) | `2157738`, `d9e206f`, `8dc04c6`, `d577e87` |
| Q1 | Performance: baseline script, finite unread pulse, gated position poll, one shared 8 fps clock, fullscreen pause, covered-pill fix (D-34); measurements in `docs/PERFORMANCE.md` | `f756d35`, `61f123a`, `e8dc61b`, `eecbf18`, `e4866a9`, `298c3a8`, `6fef95d`, `8802d5d` |
| — | Idle face after 30 s without playback (D-35) | `68605e5` |
| CC7 | Notification click-through: open the live action, URL or app (D-31), TasksModel window activation (D-32), whole-island hover target, single right-hand slot, popup timers hold on hover | `fd8d57b` |
| D-33 | Notification popup duration: app timeout shortens the setting (2 s floor), critical at least 6 s | `63eb31f` |
| Q2 | `main.qml` breakup (D-37): services, tested logic, `Strings.qml`, `shell/` components; per-file qmllint ratchet and probe | `17a85d1` ... `7571027` |
| G1 | Cursor glow on expanded surfaces and the Control Center (D-41, D-42): shader pipeline with a CI check, settings toggles, Control Center stays put on media changes; measured in `docs/PERFORMANCE.md` ("After G1") | `0184e1d`, `b59a6bd`, `cc482ff`, `4990889` |
| B1 | Bug batch (see below) | one commit per item, see below |
| D1 | Deck shell: deck, page-control capsule, Live page with job tiles, list and accordion, content-aware Live glyph (D-51 to D-53); closed-deck check in `docs/PERFORMANCE.md` ("After D1") | `cdde11c`, `83c4c12`, `1612008`, `c316c16` |
| D2 | Widget host, manifest registry, versioned presets, minute-tick clock service, Clock, World Clock, Weather; contract v1 (D-54, D-55). Presets came from the hidden `devPresets` key; `deckDummyPages` is retired | `d1ad2cb`, `08a8f96` |
| D3 | Preset editor: one edit mode from the Control Center's pencil, grid, catalogue sidebar, manifest-generated settings form, chips bar, transactional session (D-56). A first pass to live with | `4c23e62`, `75d3086` |
| D4 | Capsule scrub: press and drag across the page-control capsule; `scrubDwell` is 120 ms because pure live (0) lurched through every page (D-62) | `ea47584`, `6049485` |
| W2, W2.1 | Agents as a native Live activity, then command timer, exact-sleep countdown and subagents (D-57, D-58) | `9102387`, `338f7c5`, `5134add`; `50d82ab`, `5f07753` |
| N1 | Inline notification reply shelf (D-43, D-44). Live-checked in Notch and Pill with a D-Bus test sender (`tests/tools/`); a real Telegram or KDE Connect check needs a test conversation | `08e7a36` |
| L1 | Claude Code widget: budget and outcomes, 1x1 and 2x1, opt-in status-line helper (D-60, D-61) | `5ccbd7a` |
| T1 | Token pass on the top findings of `docs/TOKEN-AUDIT.md`, plus a token ratchet (D-47) | `ca53642`, `38738f3` |
| L2 | Pomodoro widget: `timer` service, 1x1, 2x1 and 4x1 views, Live tile, closed-capsule rank, phase-end pop-in, Do Not Disturb during focus, Kove pop-ins respect DND, form rework and enum labels (D-64). Timers are in memory only (persisting them is in Ideas). Merged as PR #7 | `4bdf9f6` |
| Media | Elapsed time, seeks, live streams and the polling gate (D-63). Merged as PR #8 | `86039a4` |
| L3 | System Monitor widget: `sysmon` hub on KDE's sensor framework, two-minute history, 1 s visible and 5 s hidden cadence, off while locked, 1x1, 2x1 and 4x1, hot level with hysteresis, tinted smoothed sparkline, enum picker page for every enum, optional hot alerts, contract's `spans` field key and option availability (D-65). Merged as PR #9 | `ccb4480` |
| Tour | First-run welcome tour: a Wide Welcome page with a five-card stepper (Skip, Back, Next, Done), shown once per tour version (`tourVersion`), replayable from the widget settings; opt-in "Essentials" example page built from the editor's own steps (D-69) | `359e4f6` |
| Disc | Pill disc spin: the compact artwork turns while music plays (10 deg/s on the shared 8 fps clock), held angle in a media-service state object, ring hub; variants A to F10 measured, D and E rejected on cost (D-68) | `cd720e6` |

CC6 (notification list density/scrolling) was dropped.

## Now
- **Feature freeze (D-70): lifted on 1 Dec 2026.** It held until v0.4.0-alpha was released and listed; new features now go in as stories from the Ideas and Backlog below.
- Release prep: see "Before the first public release" below.
- Follow-ups of the finished deck and widget work (the milestones themselves are in the Done table):
  - D3 is a first pass to live with: use the editor for a few days, then refine. The one starter page is the tour's opt-in "Essentials" (D-69).
  - Possible later for the editor: right-click a preset page to edit that preset (a shortcut; the capsule stays symmetric,
    D-51); a catalogue search; keyboard reordering; an `app` field type when a widget needs it.
  - Tour (D-69), checked live by Asutosh: Notch, the example page, Done and Skip, the retake button, and (since 27 Nov) the Control Center retake button's look,
    Weather's empty state (two dashes), the fourth card's copy, the reply shelf's hover behavior and the tooltips after the plain-text change. Nothing on this list is left unchecked.
  - L3 not verified live: the middle of the 300 ms tint fade, the sustain reset on dropping below the exit threshold, a lock of over
    a minute while hot, and the picker with a real pointer beyond what was tried. L2's "not verified live" list was never closed out;
    the night run of 28 to 29 Nov measured the Pomodoro's CPU with windows maximized over the panel (`docs/PERFORMANCE.md`), which is not the visible-capsule cost.
  - 2 to 4 option enums (weather units and detail, clock time format) now use the picker too; the one-line switch back to
    segmented is `FormModel.controlFor`.

## B1: bug batch (done)
Found while moving code in Q2; behaviour was kept during the moves, then fixed one commit per item.
1. **Light/Dark tile applied stock Breeze and wiped custom setups.** *Done as D-40* (`b0ad920`): the tile is now "Theme
   settings" and only opens Global Theme settings; the widget never applies a theme, and a test scans for any code that could.
2. **Quote the KDE Connect device id** in "browse". *Done* (`f64e3aa`): both commands built by `KdeConnectState.deviceCommand`,
   tested through a real shell with 14 hostile ids.
3. **Mute with no default sink.** *Done* (`c6aa870`): calls `globalMuteSinks` (outputs only), tested with stubs.
4. **Volume display above 100 %.** *Done* (`54ac49f`): the reading runs to 150, checked on the real tile at 100-125-150.
5. **Notification priority (D-38).** *Done* (`34b653a`): explicit urgency mapping, new order, Low is not an activity.
6. **Media player selection (D-39).** *Done* (`55b6732`): explicit filter and sort keys, most recently started wins, all
   players seen. Follow-up (`3e178d4`): a ghost browser tab that claims to play no longer blocks the idle face (D-35).
7. **Notice accent colour.** *Done* (`04c9a78`): mapped from the urgency kind (Critical red, Normal orange, Low grey); the
   Control Center's critical marker no longer compares urgency numbers either, and a test guards against any such comparison.
   Confirmed by Asutosh in daily use on 26 Nov 2026.

## Next: 0.5.0
Theme (chosen 1 Dec 2026): polish and first impression, plus look and feel. 0.5.0 is P2, P3, the two widgets and the reply
confirmation, with L1 research alongside. Each item is its own story.
- **P1, bug batch 2: done**, shipped in 0.4.1-alpha (D-78).
- **P2, Claude Code sessions stuck on "working": done** (D-79, PR #42; the [P2 backlog bullet](#backlog)).
- **P3, first-run check:** a fresh Kove instance on a temporary throwaway panel, with a backup and Asutosh present; includes
  what a new Pill user sees.
- **Devices widget:** battery of the phone (KDE Connect), Bluetooth devices, mouse and keyboard, and this computer (no laptop
  to test: ships marked untested); a click opens the matching settings; low battery is colour only, with an optional
  per-widget pop-in below 20 % (off by default); the 1x1 shows the lowest battery. Testable here: a KDE Connect phone,
  Bluetooth headphones, a wireless mouse and keyboard.
- **Quick timer widget (built, live check pending, D-80):** three editable presets (default 5, 10, 25 min), one tap starts; at the end it behaves like Pomodoro
  (pop-in, ended state, no extra sound); while running it ranks on the closed island like a Pomodoro focus.
- **Reply confirmation:** the Send icon becomes a green tick (handed to the app, never "delivered"), or a red cross only if a
  real failure signal exists (investigate first, otherwise tick only); the card stays open about a second to show it.
- **L1, frosted-glass spike** (D-23): research first, time-boxed. First question: is there any QML-only way to get blur, since
  a store widget cannot ship a compiled helper (likely, unverified).
- Waiting, not scheduled: more third-party apps in the Live page (first store feedback; the generic activity protocol idea).

## Next
1. **Frosted-glass spike** (D-23, now L1 above): time-boxed prototype of real KWin blur with a shape-matched region.
   - A store widget cannot ship a compiled helper (likely, unverified). Outside the store, a small native C++ helper could provide both blur-behind (`KWindowEffects`) and input-region trimming (`QWindow::setMask`, which would remove the click-swallowing reply strip, D-43).
2. **What is left of the quality work:** (the widget contract is built, D-54, and the token pass is done, T1 in the Done table)
   - Lint warnings: the per-file baseline (`.github/qmllint-baseline.txt`) sums to 454, almost all in the Control Center
     tiles and a few views (a local qmllint currently counts 478, see `docs/CI.md`); move their translated text into
     `Strings.qml` the way `main.qml` did and give the views required properties, then lower the baselines.
   - Performance follow-ups (see `docs/PERFORMANCE.md`): the Control Center while open is measured (0.97%, see the Q2 section); the expanded media popup is re-measured (G1); still to re-measure: a steady-state notification popup; the "idle for 5 minutes"
     pause once an event-driven idle source exists for QML; `IslandButton` Canvas glyph repaints.
   - Not covered by tests yet: the click versus double-click discrimination (it lives in `IslandCompact` and `main.qml`'s
     click timer) and weather caching.

## Before the first public release (done: v0.4.0-alpha released and listed, 1 Dec 2026)
The decisions were in D-70 (feature freeze, now lifted); the steps are also in `RELEASE_CHECKLIST.md`.
- **Naming (D-66, D-67): renamed to Kove** (plugin ID `io.github.asutosh2203.kove`, name, URLs, authors, panel preset, release file name).
- **Version:** `0.4.0` is in `metadata.json`; the tag is `v0.4.0-alpha` (alpha stays; it is the only suffix the release workflow accepts).
- **Icon: done.** `contents/icon.svg`, referenced as `"Icon": "/icon.svg"` in `metadata.json` (a path inside `contents/`; seen working in the Widget Explorer on Plasma 6.8.3, and the About page needs Plasma 6.7 or newer).
- **Languages:** English first. The README and this roadmap mark more languages as upcoming; the manifest i18n pipeline (Backlog) is what unblocks them.
- **KDE Store listing: done (live 1 Dec 2026).** https://store.kde.org/p/2383196/ , a new entry (D-66) in Plasma 6 Applets with the description, release notes, a gallery of five pictures and the logo. Plasma's Get New Widgets lists it (checked 1 Dec 2026) and the README points to it.
- **Manifest i18n pipeline** (see Backlog): export the widget manifests' translatable text to the catalogue and back. Needed before translations, not before an English-only 0.4.0.
- **Hybrid-laptop check: deferred.** With the GPU sensors subscribed, confirm the discrete GPU still runtime-suspends in offload mode.
  Not applicable on the development desktop, where the RTX 4060 drives the display (D-65 measured it `active` either way).
  The README and the release notes say "not tested on hybrid laptops; hotfixes if needed".
- **Release checks: done for 0.4.0-alpha (30 Nov 2026).** The automated checks and the packaged `.plasmoid` (contents inspected, `unzip -t`, appstream) passed; the first run of the packaged build (the widget picker, the welcome tour, Weather's empty state, the Widget Explorer icon and the settings About page) was checked on the real shell; the full `RELEASE_CHECKLIST.md` ran in Notch and its shape-specific lines in Pill. It found and fixed two media bugs (D-75 and the media-event ordering fix) and a job-bar margin. The "Not measured" list in `docs/PERFORMANCE.md` stays stated as not measured in the release notes.
- **Store screenshots: done.** Fourteen shots in both Notch and Pill are ready for the listing (`~/os_setup/screenshots/store/publish/`, local only).

## Widget library

### Design notes
Full design in [`WIDGET-ARCHITECTURE.md`](WIDGET-ARCHITECTURE.md): the deck ([Live] -> presets -> [Control Center]), the
cell-span grid (D-48), the preset editor, ref-counted services, the widget contract and persistence. Still open there:
context-aware presets and how third-party widgets would be isolated.

### W1 / W2: Claude Code integration
- **W1 (superseded):** hooks, a per-session daemon and notifications, with the work shown as a disguised KDE job (D-49). The
  job path is retired (D-57).
- **W2 (done): agents as a native Live activity (D-57).** One per-user aggregator on the session bus
  (`io.github.asutosh2203.Kove.Agents`); Kove subscribes from QML with no polling. Tiles for working, working with tasks,
  waiting and done; compact rows above the transfers in a busy list; the closed capsule and the Live glyph (media > agent >
  jobs); click-through by process chain and scope app id, never a guess; Kove's own icon set (`contents/ui/icons`).
  Checked live in Notch and Pill, with fake sessions and with a real Claude Code session.
- **W2.1 (done): richer agent tiles (D-58).** Command timer, exact-sleep countdown that takes the bar, subagents named on the
  tile, the closed capsule's "N min left"; timestamp-driven with a deadline-based aggregator and a Kove clock that only ticks
  per second while the deck shows a moving clock. Soak result: docs/PERFORMANCE.md "After W2.1".
  Follow-ups: accordion overlap and scroll-into-view fixes (D-53), working agents rank below media on the closed capsule (D-58),
  cover art cache (D-59).
- Deliberately deferred: approve/reject buttons on the waiting tile (they need a second channel into Claude Code).
- **Agents: tmux click-through.** A session running inside tmux has no window in its process chain, so its tile is not
  clickable. Add a tmux lookup (find the client's terminal window through tmux) so the click can raise it; keep the rule
  that nothing is guessed. The current limit is in `integrations/claude-code/README.md`.
- **Agents: raise the exact session, not only its window (post-launch).** Click-to-raise brings the right window forward, but with several sessions in one terminal window (Konsole tabs, a VS Code terminal panel, tmux panes) it does not select the exact one. Raise and select the session, tab or pane (Konsole's own D-Bus session API, the tmux client and pane lookup, VS Code terminal focus), keeping the rule that a session that cannot be identified is not clickable rather than guessed.
- **L1 (done, merged): the Claude Code widget (D-60).** Budget and outcomes, 1x1 and 2x1, fed by an opt-in
  status-line helper that chains the user's original status line. Usage ring, spend mode for API keys, recent sessions in
  memory, hover peek, row and tile clicks. Soak: docs/PERFORMANCE.md "After L1".
- Future note only: other agents (Codex, Aider, Gemini CLI, ...) via small adapters. The island side is agent-agnostic; the
  aggregator would need an agent-neutral event next to Claude Code's, then one adapter script per tool. See the generic Live Activity D-Bus API idea under Ideas, not committed (it also holds the store feedback and the open questions).

## Backlog
- **Contract v2: interactive 2×2 widgets (Tall page only).** Actions go through services (a widget never runs commands),
  scrolling and text input are allowed inside a 2×2, and risky actions ask for confirmation. Not started; logged so it is not
  forgotten (v1 widgets are plain clicks only). **First widget on v2: a Claude Code 2×2.** It would be the first widget that
  needs v2's interactivity; a v2 decision entry comes when it is designed, not before.
- **System Monitor sparkline: try `ShapePath.strokeGradient`.** A gradient stroke could replace the single tint colour. Measure
  its render cost against the current line (`CurveRenderer`, `Sparkline.qml`) before adopting it; keep the current look if it
  costs more than a measurable amount of CPU.
- **Map the gateway `spend_limit` onto the ring.** Behind a Claude gateway the status line carries
  `rate_limits.spend_limit` with real `used_usd`, `limit_usd` and `period`. L1 treats that setup as spend mode; the ring could
  show the real percentage and the detail "$12 of $50 · resets Mon" instead of the estimated cost.
- **Known limitation: usage outside terminal sessions.** Plan usage reaches the widget only through the terminal status line, so
  VS Code-only (or other front-end) users see no ring; the widget keeps and ages the last value and says where usage comes from.
  There is no supported source today (D-60 research); revisit when Claude Code exposes `rate_limits` to hooks or the extension
  (the aggregator already accepts it from any hook payload). Do not read the OAuth token.
- **Settings form scrolling: not needed (D-56).** The form fits its rows and the registry caps a manifest at eight fields, so
  it never scrolls. Revisit only if a widget needs more.
- **Align the idle face's weather icons with the widgets.** The panel's idle face still draws the bundled, colour, animated
  Meteocons; the Weather widgets draw monochrome white glyphs (theme `weather-*-symbolic` first, D-55). Decide whether the idle
  face should use the same glyphs (and drop its animation) so the two agree.
- **Pre-release: manifest i18n pipeline.** KDE's tooling will not extract translatable text from our custom widget JSON
  manifests (`name`, `description`, setting labels are locale-keyed objects with `en` only). Needs a step that exports them
  to the translation catalogue and back, before the first public release.
- **Pill on a fresh install can sit flush against the top edge (design question, touches D-05).** Pill only acts on the panel when the original settings are stored (`panelOrigPanelId`, `panelOrigFloating`); a clean config has none, so `PanelPlan.decide` leaves an attached panel as it is and the pill is glued to the bezel. Switching to Notch stores the originals, and Pill then floats the panel. Open: should Pill float the panel by itself when nothing is recorded, for a new user with an ordinary attached top panel? Not decided, not urgent. The README now tells Pill users to set the panel's Floating option to "Panel and applets" (D-78; confirmed by the user as the setting that fixed it, "Applets only" untested); the design question stays open.
- **Closed-island scroll with a touchpad is untested** (D-78): only a real mouse wheel was checked live (2 Dec 2026); many small deltas are covered by `tests/wheel-step.test.cjs` only.
- **Two QML warnings in the journal (not diagnosed; a small bug batch after release prep).** (a) `shell/editor/SettingsForm.qml`: "Cannot read property 'control' of undefined" in the FormRow delegate's `form.model.fields[fieldRow.modelData]` bindings; likely a delegate reading the fields array before it updates when the form's model switches. (b) `shell/PopupContent.qml` "Binding loop detected for property noticeClickable" on the notice row's `MouseArea` (it reads `app.notifications` and `popupMode`). Batch 2 (2 Dec 2026): neither line reproduced by driving the editor (all three starter presets, every widget form, discard) and fake Normal and Critical pop-ins; (a) already has the `noField` guard from 4e61ef7. The same editor run printed unrelated TypeErrors from widget previews being torn down (`widgets/clock/View1x1.qml:28`, `widgets/weather/LeftBlock.qml:18`), logged here, not fixed.
- **RSS creep: resolved as an NVIDIA driver issue (D-74, 30 Nov).** plasmashell grows about 7 to 9 MB/h on NVIDIA/Wayland while anything repaints continuously (the idle weather icon, the audio bars). Reproduced without Kove: Mesa llvmpipe, the Qt software renderer and Vulkan are flat, `__NV_DISABLE_EXPLICIT_SYNC=1` stops it in a standalone window, a window that repaints identical pixels grows like animated content, and the frame rate does not help (1 fps +37 MB/h, 8 fps +7.4, 60 fps +55). Shipped as a documented known issue; no animation or frame-rate change. Detail: `docs/PERFORMANCE.md` ("After Story B"), repro in `docs/nvidia-repaint-repro/`.
- **Post-release, from the NVIDIA finding (D-74):** (1) a hover-only idle icon (animate the weather icon only while the pointer is over it), to be validated by a 2 to 4 h soak inside plasmashell: the harness data does not predict it (1 fps grew faster than 8 fps), so it must be measured in place; (2) a soak inside plasmashell with `__NV_DISABLE_EXPLICIT_SYNC=1` (only the standalone window was tested), and the clean `nosync` pair at 1 fps and 60 fps; (3) an upstream report with the repro, from Asutosh's account and his decision, not filed (related: NVIDIA forum 371770, KDE 506197/480693, QTBUG-140503); (4) a plasmashell-only baseline without Kove (never measured); (5) the `layer.enabled` finding (about 2x the slope; Kove uses layers and `MultiEffect` on visible expanded surfaces) and the Text step (a first-block jump, probably the glyph cache).
- **Long notification body freezes plasmashell (Plasma's, D-71; upstream report not filed yet).** An unbroken body freezes the shell for about 10 s at 20k characters, 59 s at 50k and 4 min at 100k, with Kove unloaded as well. Reproduce with `perf/results/overnight-20261128-024317/tools/longprobe.py nbody 20000`; Kove's own text cleaning is bounded (D-71). Next: find the Plasma component (the notification popup or history) and file the report on KDE's bug tracker.
- **The Pill deck can open about 8 s after a plasmashell restart (unverified).** Seen once; not reproduced.
- **The 4 probe-exempt entries may now be probeable.** Re-check `.github/qmllint-probe-exempt.txt` and shrink it.
- **Audit leftovers (28 Nov night run):** L2 notification URL schemes (a `file:` URL opens the "Choose Application" dialog, nothing runs; other schemes unchecked); L3 `CommandRunner` has no command timeout (a hung command is never killed); L5 `install.sh` quoting, no `--remove`, in-place settings write; L6 the agent aggregator has no session cap and waiting tiles never expire (202 sessions held after a flood); L9 journal lines carry image paths with the username.
- **M3 (CI hardening):** pin `softprops/action-gh-release` by SHA and set `persist-credentials: false` in the release workflow (needs the `workflow` scope on the `gh` token).
- **Social preview image** 1280x640, based on the README banner.
- **The deck capsule's live glyph still follows `kind`, not `placeholderKind` (D-46).**
- **A player-published `artUrl` of `file:///etc/passwd` is opened by the QML `Image`** (it fails to decode and shows nothing; a real image path would be drawn). Low risk, but a `file:` art URL could be restricted to the player's own cache or refused.
- Glow 60 fps cap ready on `perf/glow-60fps`; needs a real-pointer before/after measurement.
- Reply shelf: multi-line input (v1 is a single line); host the notification's other actions (Mark as read, Mute) in the shelf.
- **Notices must not erase each other (done, D-77).** A one-slot displaced queue with a "+N" count and a dismiss cross on the pop-in (see D-77); reproduced on 1 Dec 2026 with the Claude desktop app's Normal notification and the helper's Critical 86 ms later.
- **The Claude Code helper posts a twin notification for the same event as the Claude desktop app** (duplicates in Plasma and in Kove; the Claude app's own notification arrives first). Not fixed by D-77, which only keeps both visible in turn.
- **Single-Notify miss on a lone Normal Claude-app row (1 Dec 2026, prompt 4), unexplained.** One Notify only (Claude app, Normal, `replaces_id` 0), Plasma popped it, Kove did not; the logging build was armed afterwards and has not caught it again. Not the displacement above.
- **Native popup coexistence (raised priority; investigated 1 Dec 2026, story B done).** A new user who installs Kove from the store can see a notification twice, once in Plasma's own popup and once in the island (Kove cannot tell whether Plasma's popups are on). Findings (Plasma 6.8.3, read-only, from the installed kcfg/qmltypes and the v6.8.3 source): Plasma has **no global switch** to turn popups off while keeping the notification server; the only supported control is per app, System Settings > Apps & Windows > Notifications > Configure for Applications… > app > "Show popups" (`ShowPopups=false` in `plasmanotifyrc`), and a newly installed app starts with popups on again. It does not affect Kove's feed (Kove's model sets no blacklist). The popup state lives inside the Notifications widget's QML, so Kove **cannot reliably detect** it. Disabling the tray's Notifications entry is not recommended (the KCM then shows an error bar, history and the DND tile go, server behaviour unverified). Do Not Disturb silences both, but Kove always pops critical during DND and ignores Plasma's `CriticalInDndMode` and the per-app `ShowPopupsInDndMode` whitelist (a possible later story). If another service owns `org.freedesktop.Notifications`, Kove receives nothing (`NotificationManager.Server.valid` / `currentOwner` can tell). Open: a second monitor with two islands was not checked. **Story B (done, D-76):** a sixth welcome-tour card, shown once unconditionally (existing users see only it), a permanent note and "Open notification settings" button in the widget settings, the README sentence and a store-description line; Kove never changes the user's Plasma settings (D-05). **Still open:** the note for another service owning `org.freedesktop.Notifications`, the Do Not Disturb divergence above, and the parked inhibition below. **Dev baseline:** the maintainer keeps Plasma's popups on next to Kove's to compare them; double popups on his machine are intended, not a bug. The island respects Do Not Disturb since D-64 (no pop-ins while DND is on, critical still pops).
- **Claude Code helper: give its notifications a real desktop entry.** The helper posts with an empty desktop entry (`integrations/claude-code/kove_daemon.py`), so it has no row of its own in Plasma's per-app list and falls under "Other Applications", the last row (verified by source, 1 Dec 2026). A real desktop entry would give it its own row and "Show popups" switch. Small, later.
- **Enhancement (low priority, revisit before a public release): icon fallback chains for the Control Center tiles (D-26).** Tiles tint glyphs as flat masks, so a theme that lacks a `-symbolic` name (or draws it in colour) shows a blob or nothing. Give each tile an ordered list of names (symbolic, then an alternative symbolic, then a plain icon drawn unmasked) and test with Breeze and Adwaita. Today only the Theme settings tile has a fallback, and `Tokens.js` `symbolic()` maps names to Breeze-style symbolics.
- The old "Theme" tile is retired from the editor palette (it opened the same page as "Theme settings"); the id stays known so saved layouts keep it.
- Firefox's MPRIS support is still maturing (D-63). On YouTube it drops `mpris:length` and reports `Position` 0 a few seconds into a video until a pause, a seek or a speed change. Handled in the island: the last length is held per track (`MediaLength.js`), the position is estimated from the last known one at the player's `Rate` (`MediaPosition.js`), and with no length at all the expanded view shows the elapsed time alone. Hover previews on the YouTube home page are hidden by reading `xesam:url` over D-Bus. Seeks while playing are re-anchored from the `Seeked` signal. A live stream has no length and is not detectable over MPRIS, so it shows the elapsed-only view (no Live badge). Open: the no-length, non-live elapsed view has not been seen live. Related Firefox bugs: 1949425 (signals on position state changes), 1950461 (position advancing while paused), 1896774 (`mpris:length` only recently exposed). Seen on Firefox ESR, so the fixes may not have shipped there yet.
- **Intermittent bug: expanded media view loses its progress bar and time labels (probably fixed 2026-11-30).** Seen 2026-11-17 with Spotify playing (Comfortably Numb): the bar and both time labels were gone, so `media.length` read 0 in `MusicExpanded` (`hasLength`). Spotify reported `mpris:length` correctly over D-Bus, and after a plasmashell restart the dev copy read it correctly (`MediaService` log: role, held length and `length` all 382280000), so it is not a startup or role problem. Suspect a state change after startup (track change or seek: a metadata update without length, then `MediaLength.hold` keeping 0 or a refresh that never re-runs). To catch it: add a `console.warn` in `MediaService.refreshLength()` that logs `player.length`, `heldLength` and `length`, wait for it to happen, read the journal. Not reproduced yet. Update 2026-11-30: reproduced on real Spotify (quit, reopen, first Play) with logging: `refreshLength()` ran from the revision handler before `player` had re-evaluated, read no player and left `length` at 0, and nothing ran it again. `onPlayerChanged` now refreshes length and position and announces the player one step later (`MediaService.announcePlayer`). Reopen this entry if the bar goes missing again with a player present.
- **Minor: the elapsed time can differ from Spotify's own by about 1 second (seen 2026-11-30, flaky).** Spotify does not signal its position, so `MediaPosition` extrapolates between polls and the two clocks can disagree by a second. Not noticeable in use; left as is. If it matters: compare `player.position` with the extrapolated value in `MediaService.refreshPosition()` and snap on each poll.
- **Won't do: Spotify shows only the first artist (2026-11-17).** For "Fire on the Water" Spotify's window lists "Bonobo, Arooj Aftab", but its MPRIS `xesam:artist` array has one entry (`Bonobo`), so the island and Plasma's MPRIS model show exactly what Spotify publishes. Spotify drops featured artists from MPRIS for some tracks. The only workaround is a lookup in Spotify's own API, which needs a network dependency and a sign-in, so it is deliberately not done. Checked for this one track only; how other players that send several artists are joined by Plasma's model was not checked.
- README: Firefox downloads appear in the island only with the Plasma Integration browser extension and the `plasma-browser-integration` package installed; without them Firefox reports no job to KDE.
- Show a live notification's own actions (Reply, Mark as read, Mute) in the expanded popup; this is what will make mirrored KDE Connect notifications useful, since they have no default action
- Expired notifications can only open the app, not the exact chat: the chat target exists only as the live default action, which dies on expiry (Telegram, WhatsApp Web). Inherent to the notification protocol; revisit only if a sender exposes a URL
- Smart reply suggestions (parked: privacy and resource cost; candidate for a future opt-in AI widget)
- Notification queueing with "more waiting" indicator
- **C8: Wi-Fi and Bluetooth panels** (replaces Q4). Clicking the Wi-Fi or Bluetooth tile opens an in-island list instead of
  KDE settings: available networks or devices, connect and disconnect, signal strength, paired and connected state. Built on
  the native models (plasma-nm for Wi-Fi and networks, BluezQt for Bluetooth) in place of `nmcli` and `bluetoothctl` text
  parsing (D-27). The parsing and the "which line" decisions are already pure and tested (`Bluetooth.js`, `NetworkState.js`),
  so mostly the sources change. It absorbs two open items: the Bluetooth tile's "Discover" title (the tile is
  `bluetoothDiscovery`; it reads "Connected" or "Discover" by device count) and the Wi-Fi tile's empty gap between the header
  and the network name (`docs/TOKEN-AUDIT.md`). KDE Connect on its native QML module stays its own item below.
- Found during Q2 (behaviour kept): `PlasmaNM.WirelessStatus` is instantiated in `ConnectivityService` but never read;
  the inline `StatusChip` component was dead code and was deleted; `kdeconnect-cli`/qdbus ids are only quoted in the
  "ring" command (B1 item 2).
- Project-wide icon migration to theme symbolic names (D-26), incl. `IslandButton` Canvas glyphs
- KDE Connect via its native QML module
- File shelf, system HUD, Bluetooth/USB events

- **P2 (done, D-79, PR #42): Claude Code sessions stuck on "working".** Confirmed causes: a late event after Stop recreating the session; no hook on Esc or Ctrl-C; the `permission_prompt` notification flipping a waiting session to working. Fixed in the helper; checked live with the installed helper on 5 Dec (Esc while thinking and on a permission dialog both cleared).

### Ideas, not committed
- **Themes / follow system colours: later, maybe in beta, not for 0.5.0.** Prompted by a r/kde comment that the island looks alien next to KDE's style; the public reply said different themes are planned. Smallest first version to consider: one "follow system colours" option beside the current black look; check tinted icons, text contrast and the Notch against a light panel.
- **A generic Live Activity D-Bus API for any script or app (generalising the agents protocol). Maybe, undecided: we decide whether and how when it comes up; wait for the commenter's reply on which apps.** First store feedback (an 8/10 rating, 2026-12-01) asked for more third-party app support in the Live page, which reads as "integrations like Claude Code, but not only agentic apps". Idea: generalise the Agents1 protocol (D-57; `io.github.asutosh2203.Kove.Agents`, versioned JSON, kind "agent") into a generic activity (title, subtitle, progress, state, icon, click target) that any app or script can post, instead of one helper per app. Today another agent CLI can already use Agents1 with no Kove change (`integrations/claude-code/README.md`); non-agent activities need a new shape. Open questions: audience (ours only, or a documented stable contract for other developers), trust and bounds (any local app can post: D-71 text bounding, tile cap, rate limit, owner check), where it sits in the priority ladder (D-38, D-64), click behaviour, and overlap with third-party widget isolation (D-25, `docs/WIDGET-ARCHITECTURE.md`). Cheap first step, docs only: document that other agent CLIs can use Agents1.
- **Maybe, undecided (we decide whether and how when it comes up): per-app jump from a notification.** On a notification Kove shows, an action that opens Plasma's notification settings straight on that app's page (`kcm_notifications --desktop-entry <id>`, found in the deep-link check), so the user can untick "Show popups" for that app the moment it first notifies; this also covers apps installed later. The user flips the switch (D-05 intact). The KCM arguments are semi-stable, not documented API, so it needs a fallback to the top-level page. Related: Native popup coexistence.
- **Parked (viable with caveats, opt-in, off by default): "Show notifications only in the island" through a Kove-held notification inhibition** (investigated 1 Dec 2026, no prototype yet). Kove calls `org.freedesktop.Notifications.Inhibit("Kove", reason, {})` from QML (`DBus.SessionBus.asyncCall`, the `KoveNotifier` pattern) and releases it with `UnInhibit`, so Plasma's popups stop for all apps, new ones included, with nothing persisted by Kove. Caveats: Plasma shows the Do Not Disturb bell and tile; the user turning DND off revokes it silently (Kove must watch `notificationInhibitionApplicationsChanged` and untick its setting, not retake); critical (and per-app DND-whitelisted) popups still show in Plasma, so they double; notification sounds are muted for the duration (Plasma writes `NotificationSoundsMuted` and mutes the `event` stream, possibly stuck after a crash, as with the D-64 Pomodoro DND); ending it posts a "received while Do Not Disturb was active" summary popup that also appears in the island; apps that read the `Inhibited` property may behave differently (unverified). Prototype sketch: `services/NotificationInhibitor.qml` (one per island), `logic/OwnInhibition.js` (decides own-only inhibition from `notificationsInhibitedUntil`, fullscreen/mirrored/sharing and `notificationInhibitionApplications`, with tests; `Notifications.popInAllowed` then lets Kove's pop-ins through while only Kove's inhibition is active), `UnInhibit` on disable and in `Component.onDestruction`, a settings checkbox (`main.xml`, default false) whose copy states the side effects. Live test (needs his OK, about 2 minutes of DND and muted notification sounds): debug Timer in the deployed copy only; back up `plasmanotifyrc`, record `NotificationSoundsMuted` and the event stream mute first; send a Normal and a Critical test notification from a keep-alive sender; capture the tray tooltip, the status line and the summary popup; diff the config and restore, report before and after.
- A zsh hook that shows long-running shell commands (over 30 s) as live tiles with done pings.
- A GitHub Actions CI watcher tile.
- A Spectacle screenshot thumbnail in the island (drag, copy, annotate).
- Earbuds connecting, with battery (BlueZ).
- A charger plugged-in moment.
- KDE Connect incoming calls with mute-ringer.
- An Open-Meteo short-term rain alert.
- A next-meeting tile.
- Mic, camera and screen-share privacy dots (PipeWire).
- A global shortcut to open the deck, plus keyboard navigation.
- Preset export and import (later "preset packs").
- Multi-monitor islands.
- A small drawing per welcome-tour card (QML shapes plus theme or Kove icons, no live widgets), after the text-only tour (D-69).
- Pomodoro: keep timers across a plasmashell restart (persist deadlines).
- **Claude Code one-click setup (post-release, 0.5.0 candidate).** Setting the integration up takes a terminal today (clone, `install.sh --merge`). Offer it from the Claude Code widget instead: a button that checks the dependencies, runs the install with a preview of the `settings.json` change, and a matching remove, so a Store user never needs the repository. Needs the hook files shipped inside the plasmoid or fetched, a removal path for the hooks (none exists, L5), and care that the widget package stays free of scripts that run outside the shell.
- System Monitor: a per-disk and per-interface picker (dynamic enum options), a top-processes widget, a hover peek with the two-minute peak and average, fan and NVMe temperatures, and multi-GPU with a stable GPU choice (by name, not index: `gpu0` is the first the daemon lists).
- Agents: background tasks are mostly invisible. The Claude Code integration is hook-driven only (`install.sh` events; nothing in `kove_logic.py` or `kove_hook.py` mentions `run_in_background`). Foreground exact `sleep N` becomes a countdown (D-58). A background Bash command is tracked only from PreToolUse to PostToolUse, which for a background run ends when the tool call returns (inferred, not tested). Subagents come from SubagentStart/SubagentStop, so background ones probably show until they stop (not verified: D-58 only checked foreground ones, on Claude Code 2.1.325). A session shows done after Stop even if a background task still runs, and Monitor and scheduled wakeups show only for the instant of the call. Next step if wanted: a read-only investigation of what Claude Code emits for background shells and tasks (there may be no event for it) before any design.
- A Notch artwork spin, or another record idea for the Notch (not decided, D-68 keeps the Notch still).
- **Reply feedback on the notification card.** Replying from the card (WhatsApp through KDE Connect, Telegram and so on) sends the text and closes the card at once, with no sign of whether it worked. Show a short "Sent" state (about a second) before closing, and an error state if the reply fails. A reply goes through the notification server's inline-reply action, so what we can know is "handed to the app", not "delivered" (KDE Connect gives no receipt). First find out whether any failure signal exists (a reply-action error, the app dismissing it, the notification vanishing). Respect reduced motion, keep the card open no longer than the existing close timing, and give it a D-xx and pure-JS state-machine tests.
- **Volume/brightness OSD.** The island shows the change after a hardware key or scroll as a short transient activity (icon + bar), like the keyboard-layout announcement. Open question: Plasma's own OSD would still appear, and hiding it is a system setting we would not change ourselves (D-05). Likely sources: the default sink (already read for mute) and powerdevil's brightness D-Bus signal. Maybe, undecided: we decide whether and how when it comes up.
- **Calendar heads-up.** A pop-in shortly before a meeting, with a Join button when the event has a link. Maybe, undecided: we decide whether and how when it comes up.
- **Answer Claude Code permission prompts (Allow/Deny) from the island.** Open question: what the hooks can legitimately do from our side; related to the reply-feedback idea. Maybe, undecided: we decide whether and how when it comes up.
- **Idle face hover peek (optional).** Hovering the clock swaps the time for the next sun event (sunset by day, sunrise at night), like the Weather widget's hover peek (D-55: 150 ms dwell, 300 ms cross-fade, instant with reduced motion). Decide whether it replaces or sits beside the clock tooltip; the 180x40 island is fixed width, so the text must fit ("sunset 5:58 pm"); the data is already in the weather forecast fetch (no new request); it follows the Time format setting (D-73); with no weather location it does nothing; any repaint cost only while hovered.
- **Esc returns the island to the compact view from anywhere it is expanded.** Esc already works while the popup has keyboard focus (deck, Control Center, edit mode steps back, the reply shelf closes first, otherwise `closeIsland()`), but the popup takes focus only after a click, so a hover-opened media, notification or job popup never receives Esc. On Wayland an app only gets keys while it has focus and a global Esc grab would steal Esc from every other app, so this needs a design: for example focus on open for click-opened surfaces only (already so for the deck), or a short-lived key capture only while the island is open and the pointer is over it. Decide what Esc does in edit mode and with the reply shelf. Needs a D-xx, a Qt Quick test with key events and an on-screen check in both modes.
- **Control Center edit mode: polish.** Neighbouring tiles should cover empty slots, like iOS, and tiles already placed should not stay in the palette while only one instance is allowed. More Control Center UX notes to come.
- **KDE Connect tile: see the rest.** With more devices than fit, the tile shows only "+N more" (the full list lives in the KDE Connect app). Offer a way to see the rest on the island.
- **Media pop-ins during Do Not Disturb.** Today only notification pop-ins respect Do Not Disturb (D-64). Consider quieting automatic media events (track change) during DND, keeping user-initiated ones (play, pause), maybe as a setting.
- **Show the session name in the Live agent tiles.** Two Claude sessions in the same folder both read "Kove" (the project is the folder name), so the tiles cannot be told apart. Show a session name beside or under the project (ellipsis, a muted second line or suffix), later maybe in the Claude Code widget if it stays tidy. Sources to investigate, all unverified: a session title Claude Code writes into the transcript (`transcript_path` in the hook payload), the tmux session or window name when a pane is identified, the terminal tab title (Konsole's D-Bus session API), and a short session-id suffix as the fallback so two tiles are always distinguishable. Needs a D-xx, pure-JS naming rules with tests and an on-screen check in both modes.
- **Claude Code 2x1 widget: more of the message.** With only one session in the list, show several lines of its message instead of one.
