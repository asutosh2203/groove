# Performance

How the island's cost is measured, the budget it has to meet (D-34), and what was measured before and after the
Q1 work. All numbers are plasmashell CPU as a percentage of one core (all threads), unless noted.

## Method

`scripts/perf-baseline.sh <label> [duration=60] [runs=3]` samples plasmashell from `/proc` (process CPU time, busiest
threads, RSS) and, when present, `nvidia-smi`. It is read-only towards the system. Results go to the gitignored
`perf/results/`, so the raw files cited below exist only on the machine that measured them (they are not in the repository).

- **Frames per second:** `scripts/perf-baseline.sh frames-on` sets `QSG_RENDER_TIMING=1` in the systemd user
  environment and restarts plasmashell; Qt then logs one `syncAndRender: frame rendered` line per frame with the
  window it belongs to, and the script counts them from the journal. `frames-off` reverts it. Frame logging adds
  roughly 0.3-1.5% CPU, so CPU figures are quoted without it unless noted.
- **Machine:** CachyOS, Plasma 6.8.2 on Wayland, 1920x1080 at 165 Hz. plasmashell renders on the NVIDIA RTX 4060 (not
  the AMD iGPU). Every continuously animating item redraws at the display rate, so one animating item costs about
  0.06% CPU per frame per second, roughly 5% at 100 fps.
- **Conditions:** wait about two minutes after a plasmashell restart before measuring (start-up churn inflated
  early numbers). Hold a screen-saver inhibit for long unattended runs, or the idle lock blanks the screen and
  every state reads zero. Do not restart plasmashell more than a few times in ten seconds (systemd refuses).
- **Debug tooling** (a command poller and state overrides in the deployed dev copy) was throwaway and is not in the
  repository.

## Budget (D-34)

| State | Budget (CPU added to plasmashell) |
|---|---|
| Idle, nothing animating | about 0%; only the clock tick repaints |
| Idle, weather icon animating | at most 0.5% |
| Media playing (AudioBars) | at most 1% |
| Control Center open | may spike; must return to idle levels after closing |

## Baseline (before Q1)

| State | CPU | Frames/s |
|---|---|---|
| Idle, nothing animating (paused media pill, or idle face with a static icon) | 0.13-0.23% | 0 |
| Idle weather icon animating | about 5-6% (6.1-6.9% with frame logging) | 92-100 |
| Media playing, compact AudioBars | 5.42% | about 100 |
| Expanded media popup | 10.0% | about 100 in each of two windows |
| Notification popup held, unread notification | 4.57% | about 100 |
| Control Center open | 7.25% | n/a |
| Control Center closed again | 0.19% | 0 |
| Fullscreen window on top (media playing) | unchanged from playing | n/a |

Findings: any infinite animation redraws the whole panel at the display rate; the unread pulse, the AudioBars, the
weather icon and the progress bar's per-tick width animation all did it; and nothing paused under a fullscreen
window.

## After

| State | Before | After |
|---|---|---|
| Notification popup held, unread (finite pulse) | 4.57% | 0.17%, no frames |
| Media playing, position poll gated and per-tick animation removed (bars frozen to isolate it) | 1.33% | 0.27% |
| Media playing, compact, bars on the 8 fps clock | 5.42% | 0.67% (9 fps); 0.87-0.90% with real Spotify |
| Idle weather icon animating on the 8 fps clock | about 5-6% | 0.60-0.62% (8.0 fps), 0.45% above idle |
| Expanded media popup | 10.0% | 1.20% (10 fps: popup 9, panel 1; frame logging on) |
| Media playing under a fullscreen window | 0.87% | 0.22%, no frames |
| Cost of keeping the fullscreen task model alive (static idle) | 0.30% | 0.33% (noise); RSS +14 MB |
| Screen locked | n/a | 0.0-0.2 fps, no rule needed |
| Screen off (DPMS) | n/a | 0 fps, no rule needed |

## After Q2 (2026-11-14, after the main.qml split into services and logic, D-37)

Same method, median of 3 runs of 60 s, Spotify at 8% volume for the media states, a browser playing YouTube in the
background (the Q1 numbers were taken without it).

| State | Runs | Median | Budget (D-34) |
|---|---|---|---|
| Idle face, weather icon animating | 0.50-0.64% | 0.52% | at most 0.5% added over idle: met (about 0.3-0.4% added) |
| Media playing, compact | 0.92-1.42% | 1.23% | at most 1% added: met (about 0.7% added) |
| Control Center open, media playing | 0.80-1.00% | 0.97% (7.25% before Q1) | may spike: it does not |
| Control Center closed again, media still playing | 0.88-1.20% | 0.88% | returns to the playing level: met |

- Q2 added no idle cost: idle matches the Q1 figure (0.60%).
- The Control Center check Q1 skipped is now done. Its bars ride the shared 8 fps clock, so opening it costs about the
  same as plain media playback.
- Media playing read about 0.3 points above the Q1 real-Spotify figure (0.87-0.90%). The runs spread 0.92-1.42% and
  the background video was not present in Q1, so this is most likely noise or load; it was not isolated.
- Caveats: whole plasmashell on one machine, differences under about 0.3 points are not meaningful, frames per second
  were not measured, and the closed-again state was measured with media still playing (not against the idle 0.52%).
- Still not re-measured: the expanded media popup, the notification popup, Pill mode, the fullscreen-cover state.

## After G1 (2026-11-15, cursor glow, D-41)

Main at `4990889`, frame logging on (`frames-on`), Spotify playing at 8% sink volume, nothing else playing. Medians of
2 runs of 40 s (idle and moving: 1 run of 40 s and 28 s). The expanded media popup was held open with a temporary
debug hook (not in the repository), because any media event restarts its auto-close timer.

| State | CPU | Frames/s | Budget (D-34) |
|---|---|---|---|
| Idle face, weather icon animating | 0.50% | 8.0 | at most 0.5% added over idle: met |
| Compact, media playing | 0.64% (0.63, 0.65) | 9.0 | at most 1% added: met (about 0.14 added) |
| Expanded media popup, no hover | 0.74% (0.72, 0.75, 0.75, 0.73) | 10.0 (popup 9.0, panel 1.0) | Q1 figure 1.20% at 10 fps: no regression |
| Popup, pointer resting (emulated) | 0.75% (0.72, 0.78) | 10.15 (popup 9.0-9.1, panel 1.0-1.1) | **zero extra frames** vs no hover |
| Popup, pointer moving (emulated) | 7.26% | 101.8 (popup 101.1) | within the D-41 carve-out; only while moving |

- **Resting pointer costs nothing:** the glow settles and its frame animation stops, so the popup window stays at the
  media popup's own 9 fps. A control run of the no-hover state after the resting one read the same (0.74%, 10.0 fps).
- **Moving pointer:** about 6.5 CPU points above the popup at rest, and about 100 frames per second in the popup window,
  for as long as the pointer moves; it returns to the resting figures once the glow has caught up (about 0.4 s).
- **Emulation caveat:** the pointer states are emulated. A debug override feeds the glow component a constant point
  (resting) or a point on an ellipse updated every 16 ms (moving); no real pointer was used, so the `HoverHandler` and
  `PointHandler` plumbing was not exercised, and neither was Pill mode. The glow's own frame behaviour (fade, follow,
  settle, stop) is what the numbers describe.
- **Invalid earlier runs, not used:** a first run found the popup closed in the pointer states (a media event had
  restarted its auto-close timer); a second showed an extra 5.3 fps window and 1.78% in the resting state while the
  sink volume was being changed by hand (most likely the volume OSD; it did not recur with a constant volume); a
  third had no media playing. Their raw files are in `perf/results/` (`g1-*`, `g1b-*`, `g1c-*`; the valid ones are `g1d-*`).
- Still not measured: Pill mode, the notification popup, the Control Center with the glow (it shares the component),
  and a real pointer.

## After D1 (2026-11-17, the deck and the capsule, D-51 to D-53)

Dev copy on Plasma 6.8.2 / NVIDIA RTX 4060, Spotify playing the whole time (checked before and after), nothing else
active, machine untouched. Each state is 3 runs of 30 s, settled 120 s after a plasmashell restart, no frame logging.
The pre-D1 build is `5e0aaa4`; the others are HEAD. Raw files are in `perf/results/` (`*d1c-*`).

| State | CPU per run | Median | GPU util per run |
|---|---|---|---|
| Before D1, compact media pill | 0.73, 2.00, 1.48% | 1.48% | 11, 16, 27% |
| After D1, deck closed, compact media pill | 1.19, 1.30, 2.23% | 1.30% | 33, 30, 18% |
| After D1, deck open on Live (media card) | 0.97, 0.93, 0.94% | 0.94% | 40, 35, 32% |

- **No closed-deck regression:** the two closed-deck medians (1.48% before, 1.30% after) sit inside the run-to-run spread
  (0.7 to 2.2%), so the deck costs nothing measurable while closed (principle 9). An earlier pair of single 30 s runs
  (0.67% before, 1.60% after) was noise. One later change helps: the Live page's job details are only built while the
  deck shows.
- **Deck open:** about 0.94% with the media card visible, below the closed figure because the compact pill and its audio
  bars are hidden while the island is open. Frames per second were not measured, and a page morph, the capsule fade and
  a running job list were not measured.
- **Against the baselines above:** these totals (0.9 to 1.5%) are higher than the G1 compact-media figure (0.64%, taken with
  frame logging on and a different desktop load), for the old build as well as the new one, so the difference is the
  machine's current load and not D1. The media-playing budget (D-34, at most 1% added over idle) cannot be judged from a
  total without an idle run; none was taken here.
- **GPU:** utilisation readings (11 to 40%) vary by run with the card's clock state (P5 to P8) and show no trend.

## After D2 (2026-11-17, the widget host and the first widgets, D-54 and D-55)

Dev copy, Plasma 6.8.2 / NVIDIA RTX 4060. **Spotify and Firefox were paused for every run** (checked), so these are not
comparable with the "After D1" table, where Spotify was playing. Each state is 3 runs of 30 s, settled 120 s after a
plasmashell restart, no frame logging. The D1 build (`c316c16`) was re-measured the same way for a fair A/B. Raw files:
`perf/results/*d2-*`.

| State | CPU per run | Median | RSS |
|---|---|---|---|
| D1 build, deck closed (media paused) | 0.50, 0.50, 0.50% | 0.50% | 627 MB |
| D2 build, deck closed (media paused) | 0.50, 0.45, 0.50% | 0.50% | 631 MB |
| D2 build, Small preset open (Clock + Weather 1x1) | 0.07, 0.07, 0.06% | 0.07% | 644 MB |

- **No closed-deck regression:** identical CPU, +4 MB RSS. Nothing from D2 runs while the deck is closed: no minute timer, no
  Clocks, no weather polling beyond the idle face's own.
- **Preset page open:** about 0.07%, because the compact pill is hidden and a static page repaints only when the minute turns.
  The deck was held open by a temporary reopen timer in the deployed copy (removed afterwards); it was confirmed open on
  screen. The hover peek, the other spans, a page morph and frames per second were not measured.
- **Clock timers:** each Plasma `Clock` holds its own minute-aligned timerfd. Small preset: 1 (local). Tall sample: 3 (local,
  New York, Tokyo). Closed deck: 0 (the Clocks exist only while subscribed plus the 30 s grace).

## After D3 (2026-11-18, the preset editor, D-56)

Closed-deck A/B on the dev copy, 3 runs of 30 s each, settled 125 s after a plasmashell restart, no frame logging, D2 build
(`08a8f96`) and D3 build measured back to back. **Spotify was playing for both** (not paused: it is the user's music), so
these numbers are higher and noisier than "After D2" (media paused) and must only be compared with each other. Raw files:
`perf/results/*d3-ab-*`.

| State | CPU per run | Median | RSS |
|---|---|---|---|
| D2 build, deck closed (Spotify playing) | 0.65, 0.70, 1.07% | 0.70% | 662 MB |
| D3 build, deck closed (Spotify playing) | 0.53, 1.58, 0.63% | 0.63% | 698 MB |

- **No closed-deck CPU regression** within the noise (one run in each build spiked; the medians are 0.70 and 0.63%). Edit mode
  creates nothing while closed: its UI, the time zone model and the geocoding request exist only while it is open.
- **RSS: the +36 MB was noise (investigated 2026-11-18).** Six plasmashell restarts, each settled 100 s, deck never opened,
  Spotify playing, alternating the builds (D2, D3 as committed, D3 with the lazy-loading fix), two rounds:

  | Build | Round 1 | Round 2 | Anonymous (range) | File-backed |
  |---|---|---|---|---|
  | D2 | 665 MB | 666 MB | 215 to 221 MB | about 398 MB |
  | D3 as committed | 610 MB | 652 MB | 160 to 205 MB | about 398 MB |
  | D3 with the fix | 658 MB | 661 MB | 210 to 211 MB | about 398 MB |

  Restart to restart, anonymous memory swings by up to 55 MB for the same build (D3 as committed was the lowest and the
  highest D3 value in turn), and file-backed memory is the same everywhere, so no build is consistently larger.
- **Something eager did exist, and is fixed:** `PopupContent` named `EditPage` as a type, so all 14 editor QML files and the
  editor's pure modules loaded at startup (checked with `qt.qml.diskcache.debug`: 140 project files loaded, now 119). The editor
  UI is now loaded by URL through a Loader inside the edit-mode component, so it exists only while edit mode runs. Still always
  present: `PresetEditor.qml` and the pure modules `PresetEdit`, `PageFit`, `Catalogue` (the session state, which must outlive the
  deck to keep a draft). The private time zone module was already lazy (it loads with the first time zone field).
- **Through an edit session** (D3 build with the fix, one run, deck opened by a debug hook): closed 677 MB, deck open on the
  Control Center 684 (+7 to +12), edit mode on a Clock form, a World Clock form and the tile editor 683, 681, 681 (no
  measurable cost beyond opening the deck), closed again 682 after 5 s, 681 after 30 s, 692 after 60 s. **Memory is not given
  back after closing**: it stays about +5 to +15 MB over the first closed reading (malloc and the QML engine keep pages), and
  it does not grow with the number of pages visited. Not a leak by this measure (three forms and the tile editor in a row
  added nothing), but not released either.
- Not measured: CPU while edit mode is open (no media paused, and a held-open deck needs a debug timer).

## What changed (commits)

| Change | Commit |
|---|---|
| Baseline script | `f756d35`, `6fef95d` |
| Finite unread pulse | `61f123a` |
| Position polled only while visible, no per-tick animation | `e8dc61b` |
| Removed the unused inline `IslandBars` | `eecbf18` |
| One shared 8 fps clock for all decorative loops | `e4866a9` |
| Pause under a fullscreen window | `298c3a8` |
| Covered compact pill no longer repaints the panel | `8802d5d` |
| Idle face after 30 s without playback (D-35) | `68605e5` |
| Cursor glow (D-41): shader pipeline, expanded surfaces, settings toggles, Control Center stays put | `0184e1d`, `b59a6bd`, `cc482ff`, `4990889` |

## Lessons

- Even an invisible item schedules a repaint when one of its properties changes, so decorative bindings must stop
  evaluating while hidden, not merely fade out.
- Plasma keeps the compact representation's wrapper `visible` at opacity 0 while a popup covers it and overrides a
  `visible` binding set on it, so visibility cannot tell the pill it is covered; gate on `panelHidden` instead.
- Shape layers (`layer.enabled`, 4x MSAA) cost memory, not CPU. Switching the shapes to the Qt Quick Shapes
  CurveRenderer was measured and used more memory (Notch 645 to 716 MB, Pill 649 to 669 MB), so it was not shipped for the
  shell shapes. (The System Monitor sparkline, D-65, does use `CurveRenderer`; that is a separate, small `Shape`, measured
  under "After L3".)
- Rendering stops by itself when the screen is locked or off (the compositor stops frame callbacks), so those
  states need no rule.

## Not done

- The "user idle for 5 minutes" pause: no event-driven idle source is available to QML here, and polling is not
  allowed. It is skipped until one exists.

## After W2.1 (2026-11-18, agent timer, countdown and subagents, D-58)

**Soak (60 min, `scripts/agent-soak.py`, raw: `perf/results/w21-soak.csv`).** A scripted fake session sent real hook events
through the installed `kove_hook.py`: a tool call every 2 to 5 s, an exact `sleep 60` every 10 min, a subagent started and
stopped every 3 min, the task list advancing every 2 min, a Stop and new prompt every 15 min. No real Claude. The deck was
closed except for one minute at minutes 5, 15, 25 and so on (a debug timer on the deployed copy, since removed). Spotify
was **paused** and nobody used the machine; the screen was asleep or locked for at least part of it, so the deck-open
minutes may cost slightly more on a lit screen. CPU is the average over the 5-minute window before the row.

| Minute | plasmashell CPU | plasmashell RSS | Aggregator CPU | Aggregator RSS | Log bytes |
|---|---|---|---|---|---|
| 0 | n/a | 619.1 MB | n/a | 33.6 MB | 336 |
| 5 | 0.20% | 634.9 MB | 0.02% | 33.8 MB | 336 |
| 10 | 0.07% | 639.7 MB | 0.01% | 33.8 MB | 336 |
| 15 | 0.17% | 639.0 MB | 0.01% | 33.8 MB | 336 |
| 20 | 0.08% | 639.3 MB | 0.01% | 33.8 MB | 336 |
| 25 | 0.14% | 648.2 MB | 0.01% | 33.8 MB | 336 |
| 30 | 0.11% | 648.4 MB | 0.01% | 33.8 MB | 336 |
| 35 | 0.15% | 649.5 MB | 0.01% | 33.8 MB | 336 |
| 40 | 0.08% | 649.5 MB | 0.01% | 33.8 MB | 336 |
| 45 | 0.13% | 649.1 MB | 0.01% | 33.8 MB | 336 |
| 50 | 0.08% | 649.1 MB | 0.01% | 33.9 MB | 336 |
| 55 | 0.11% | 649.5 MB | 0.01% | 33.9 MB | 336 |
| 60 | 0.09% | 648.6 MB | 0.01% | 33.9 MB | 336 |

- **Flat.** CPU has no trend (plasmashell 0.07 to 0.20%, median 0.11%; the aggregator 0.01 to 0.02%). The aggregator's RSS
  moved 0.3 MB in an hour and its log did not grow (the 336 bytes predate the soak). plasmashell's RSS stepped up about
  30 MB during the first 25 minutes, when the deck was opened for the first three times (QML components and the Live page
  load on first use), then held at 648 to 650 MB for the last 35 minutes, including three more deck opens.
- **Closed-deck idle A/B** (3 runs of 30 s, settled 125 s after a restart, media paused, no agent session): before W2.1
  (`c0c7b63`) 0.20, 0.16, 0.17%, median **0.17%**, 571 MB; after, 0.17, 0.16, 0.13%, median **0.16%**, 572 MB. No change.
  Raw: `perf/results/*w21-ab-*`. This also answers the open D1 question (0.67% to 1.60%): nothing runs while the deck is
  closed.
- **Found on the way:** an aggregator that outlives a plasmashell restart kept a proxy to the old Notifications owner and
  logged `notify: DBusException` for every later notification; it now creates the proxy per call.

## After L1 (Claude Code widget and status-line helper)

**Soak, 30 minutes** (`scripts/agent-soak.py 30`, raw `perf/results/l1-soak.csv`). One fake working session, with the installed
status-line helper called once a second for it (a real status line renders far less often, so this is the worst case for the
aggregator). Samples every 5 minutes; the first row has no CPU figure.

| | plasmashell | aggregator |
|---|---|---|
| CPU | 0.13 to 0.25%, mean 0.16% | 0.02 to 0.03%, mean 0.03% |
| RSS | 673 to 699 MB | 31.8 to 32.3 MB |

- **Flat.** The aggregator's RSS moved 0.5 MB in 30 minutes and its log did not grow. plasmashell's RSS rose about 26 MB, the
  same first-use step as in the W2.1 soak (QML loaded when a page is first shown), not a steady climb. Its CPU is in the
  range of the W2.1 soak (0.07 to 0.20%) with an agent session working the whole time. I did not run a closed-deck
  A/B for L1 (no timer or animation was added while the deck is closed: the widget's minute timer exists only while its page
  shows, and the sticky slot state is recomputed only on a snapshot).
- **The status-line helper** (`kove_statusline.py`, run by Claude Code on every render): 15.5 ms median, 16.4 ms p95, 17.3 ms
  max over 100 runs, against 5.9 ms for a bare `python3 -S`. About the same with or without an aggregator listening.
  It sends only when the numbers change, at most once per 2 s per session.

## After D4 (capsule scrub, D-62)
- **Closed-deck idle A/B** (3 runs of 30 s, 125 s after a restart, YouTube video PLAYING in the user's browser, so higher than
  the 0.16% media-paused figure of W2.1): before (HEAD) 0.43, 0.47, 0.50%, median **0.47%**, 653 MB; after 0.53, 0.45, 0.50%,
  median **0.50%**, 634 MB. Within noise. The scrub adds no timer or animation outside a scrub (the dwell `Timer` and the
  detent animation only start during one). Raw: `perf/results/*d4-ab-*`.

## After L3 (System Monitor widget, D-65)

All in one plasmashell process, 4 windows of 30 s per scenario (`utime + stime` from `/proc`, percent of one core, all threads), the user's
browser playing video the whole time (so kwin is high and every figure is higher than a quiet idle). The dev build carried a throwaway
debug poller (a `Timer` that reads a command file); its cost is measured below and is part of the (c) figure only because the deck had to be
held open. `ksystemstats` is shared with other subscribers.

| Scenario | plasmashell | ksystemstats |
|---|---|---|
| (a) no System Monitor placed, deck closed (0 `Sensor` objects, clock stopped) | **0.76%** (0.70 to 0.93) | 0.24% |
| (b) 4x1 placed (12 sensors), deck closed, 5 s tick, run 1 | 1.28% (0.70 to 1.83) | 0.25% |
| (b) same, run 2 | **0.77%** (0.67 to 1.03) | 0.24% |
| (b) same with the debug poller at 1 s (control for (c)) | 0.99% (0.70 to 1.53) | 0.24% |
| (c) deck open on the 4x1 page, 1 s tick | **1.72%** (0.97 to 2.70) | 0.25% |

- **Closed deck costs nothing measurable.** (b) run 2 equals (a); run 1 started right after the presets changed and is the sensors being
  created plus the first samples. The hidden 5 s tick reads 12 values and pushes a few arrays, and adds no animation.
- **Open deck: about +0.7% over the same state closed** (c against its control), for four graphs and four heroes updating once a second.
  The windows swing between 1.0 and 2.7% because the deck opening and closing is part of them (the auto-close brought it down once).
- **ksystemstats does not move** (0.24 to 0.25%) whether 0 or 12 sensors are subscribed from here: the other subscribers dominate.
  `updateRateLimit` thins QML events (240, 117 and 43 per 20 s at the default, 1 s and 5 s for 8 sensors) but not the daemon's D-Bus signals
  (84 each); only `enabled: false` removed our share.
- **GPU power state:** the NVIDIA card (`0000:01:00.0`) was `active` for 120 of 120 samples with no `Sensor` object and 120 of 120 with
  `gpu/gpu0/{usage,temperature,name}` subscribed, `runtime_suspended_time` unchanged (0 ms) in both. plasmashell and KWin render on it, so
  the sensors cannot be what keeps it awake and disabling them while the deck is closed would save nothing.
- Raw numbers: `~/os_setup/perf-l3/` (not in the repository).

**After the whole-graph tint and the enum picker page** (same method, 4 x 30 s): scenario (c), deck open on the 4x1 page, 1 s tick, with the debug
poller running at 1 s: plasmashell **1.68%** (1.00, 0.97, 1.23, 3.53; the last window includes a deck re-open), ksystemstats 0.28%. Before the change
the same scenario read 1.72%. The smoothed path and the fill gradient change the two path strings per sample and add no timer or animation outside
the 300 ms tint; the picker page exists only while the form is open.

## After disc spin (2026-11-26, Pill artwork turning while music plays, D-68)

Method as above: Pill mode, Spotify playing a track with real artwork and left untouched, `frames-on`, `scripts/perf-baseline.sh <label> 60 3`, medians,
plasmashell restarted and about 2 minutes of settling before each variant, a screen-saver and an idle inhibit held. The display ran 1920x1080 at
164.92 Hz. Each variant changed only `degPerSecond` and `fps` (`logic/DiscSpin.js`), except D, which used a render-thread `RotationAnimator`.
One deg is about 0.24 px at the rim of the 28 px disc.

| Variant | Setting | Step | Runs (CPU %) | Median CPU | Median fps | Verdict |
|---|---|---|---|---|---|---|
| A | no spin (origin/main) | | 0.65, 0.66, 2.12* | 0.66% | 8.0 | the baseline |
| B | 8 fps, 40 deg/s | 5.0 deg | 0.70, 1.43*, 0.68 | 0.70% | 8.0 | choppy |
| C | 15 fps, 40 deg/s | 2.7 deg | 1.02, 1.47*, 1.78* | 1.47% (clean run 1.02% at 15.9 fps) | 21.5 | choppy |
| D | `RotationAnimator`, 40 deg/s | continuous | 5.87, 5.83, 5.77 | 5.83% | 161.4 | rejected on cost |
| E | 30 fps, 40 deg/s | 1.3 deg | 1.87, 1.85, 2.43* | 1.87% | 31.3 | over the budget |
| F20 | 8 fps, 20 deg/s | 2.5 deg | 0.60, 1.03*, 0.60 | 0.60% | 8.0 | |
| F15 | 8 fps, 15 deg/s | 1.9 deg | 0.62, 1.00*, 1.40* | 1.00% (clean run 0.62% at 8.0 fps) | 10.1 | |
| **F10** | 8 fps, 10 deg/s | 1.25 deg | 0.69, 1.42*, 0.67 | **0.69%** | 8.0 | **chosen** |

\* a run in which a second window was also drawing (2 to 6 fps, a popup or another surface), which raises both the CPU and the frame count; the median
drops one such run in A, B, E and F10 but C's and F15's medians contain two, so their clean runs are the fairer figure. Raw files are in the
gitignored `perf/results/` (`disc-A`, `disc-B`, `disc-C`, `disc-D`, `disc-E`, `disc-F20`, `disc-F15`, `disc-F10`).

- **Budget (D-34, media playing at most 1% added):** A, B, F20, F15 and F10 are inside it, and B, F20, F15 and F10 draw no frame the audio bars do
  not already draw: the bars hold the clock at 8 fps while media plays. C is at the budget by its median. E is about 1.2% over A, and it
  runs the bars at 30 fps too (the clock follows the highest lease). D is about 5.2% over A.
- **D scales with the refresh rate.** The animator removes the GUI-thread work but not the render cost, and it redraws at the display rate: 161.4
  fps here, QSGRenderThread 3.3% of the 5.8%. At 60 Hz it would cost less, at 240 Hz more (about 0.03 percentage points per fps).
- **Paused and idle, old build against F10 (paired, same method):** paused pill (one 20 s window, since the idle face takes over after the 30 s
  grace, D-35) origin/main 0.45% at 3.2 fps, F10 0.45% at 3.1 fps. Idle face, 3 x 60 s: origin/main 0.55% (0.53, 0.57, 0.55) at 8.5 fps; F10
  0.69% (0.55, 0.69, 1.15*) at 8.8 fps. F10's cleanest run equals the old build; the median is lifted by a run with a second window, so
  the difference is within the noise. The disc holds no clock lease while paused or idle: a temporary log in `DecorClockLease` showed
  acquires only for the idle weather icon and, once playing, the bars and the disc. The idle face is not 0% because the weather icon holds one 8 fps lease.
- **An earlier single paused run** with the spin code (25 s, 1.72% at 15.4 fps, other windows drawing) was not reproduced by the paired runs and is
  unexplained; it is recorded here and not relied on.
- Frame logging adds roughly 0.3 to 1.5% CPU, so every figure includes it; compare like with like.

## After the welcome tour (2026-11-27, overnight run on `main` 359e4f6, D-69, D-70)

One unattended run (`perf/results/overnight-20261127-032925/`: `summary.txt`, `run.log`, the two soak CSVs; the raw per-run files are `20261127-*-tour-*.txt`
and `*-notif-*.txt`). Pill mode, idle face, deck closed, a screen-saver and power inhibit held, **frame logging off** (so these figures are not directly
comparable with the earlier frames-on ones). Whether a second window was drawing during a run could not be detected without frame logging; the soak shows
no outliers (maximum 0.58%).

**Paired idle CPU, before the tour (`cd720e6`) against `main` (`359e4f6`), 3 x 60 s each, nothing playing:**

| Build | Runs (CPU %) | Median | RSS | Busiest threads |
|---|---|---|---|---|
| `cd720e6` (before the tour) | 0.55, 0.52, 0.55 | 0.55% | 632 MB | QSGRenderThread 0.27%, plasmashell 0.18% |
| `main` 359e4f6 (with the tour) | 0.55, 0.53, 0.57 | 0.55% | 630 MB | QSGRenderThread 0.27%, plasmashell 0.17-0.18% |

The tour adds nothing measurable to the idle face. The earlier "0.08% after" in the tour check was not like for like and is not relied on. The idle face is
not 0% because the weather icon holds one 8 fps lease.

**Idle soak, `main`, 6 h, one sample a minute (360 samples):** median 0.53%, p95 0.55%, mean 0.53%, maximum 0.58%. Never locked, nothing playing. The busiest
thread was QSGRenderThread in every sample. No QML errors or warnings in the journal over the window.
- **RSS grew**: first hour median 672.7 MB, last hour 713.8 MB, +41.1 MB over the run (linear slope +8.7 MB/h; the hourly rate was steady at 6 to 7 MB, with
  about 15 MB in hour 4). The **cause is not identified**. The soak followed the notification runs (below), which raised RSS from 630 to about 700 MB, so
  part of the early climb may be the heap settling; a soak started straight after a restart would separate the two. Not a blocker at this rate, logged in
  the ROADMAP Backlog. **Explained on 30 Nov (see "After Story B")**: the growth is NVIDIA's EGL/GL present path under continuous repaint, not Kove.

**Notification popups, Pill mode, a popup every 15 s with a 4 s timeout, 3 x 60 s (duty-cycled, not a steady state):**

| Run | Runs (CPU %) | Median | RSS after |
|---|---|---|---|
| Idle reference | 0.53, 0.55, 0.55 | 0.55% | 630 MB |
| Plain notification | 3.83, 3.87, 3.59 | 3.83% | 652-671 MB |
| Notification with a reply action | 4.12, 4.02, 3.64 | 4.02% | 686-702 MB |

Busiest threads during the popup runs: the main plasmashell thread about 1.4-1.7%, QSGRenderThread about 0.9-1.0%. The reply action adds about 0.2 points over a plain
popup; the reply shelf itself needs a hover, so it is **not** covered. Each popup left roughly 2 MB of RSS behind, which fell back only partly afterwards.

**Media soak, `main`, 60 min, Spotify playing, the default sink muted at 3% (the output level does not change the island's work):** median 0.62%, p95 0.95%,
mean 0.68%, maximum 0.97%; QSGRenderThread the busiest thread in 38 samples, plasmashell in 22. RSS 751.7 MB over the first ten samples, 757.7 MB over the last ten
(+6.0 MB). This is inside the 1% media budget (D-34) at every sample. It is the cost of playing with the D-63 polling gate and elapsed time in place, but not an
A/B of the gate itself.

## After the pre-release night run (2026-11-28 to 29, `main` 8e0411c, Notch, D-70)

Raw files: `perf/results/night2-20261128-2320/` (CSVs, `notes.txt`, the loopback servers and patches in `tools/`; local only, gitignored).
**Read this first (corrected 30 Nov):** an earlier version of this section said three maximized windows covered the panel. That is **retracted**: maximized windows pause
nothing in Kove (only a fullscreen window or an open island does), and the logs showed `hasActivity` true. The island was in its **activity state** because a Claude Code
session was working (and, in some runs, media was present), so the idle face was not drawn and the weather icon never animated. Every figure below is therefore
"Notch, island in the activity state, panel visible and not covered", **not** the visible idle face; Soak A in particular measured a state where nothing animated. The
visible idle face was measured on 30 Nov (A2, below). CPU was sampled once a second from `/proc` (1% steps of 10 ms ticks, so means, not medians, are quoted),
plasmashell restarted before each variant, a screen-saver and power inhibit held, and a fake MPRIS player used (no real player was touched).

| Question | Result | Raw file |
|---|---|---|
| L2 Pomodoro running (25/5, 4 rounds, DND on, island and deck closed) against an idle reference in the same session, 3 x 60 s | idle 0.10, 0.08, 0.08% (mean 0.09); Pomodoro 0.10, 0.08, 0.12% (mean 0.10). No measurable cost covered. DND engaged for the focus phase and was cleared by the reset; the config diff shows it back to its original state. The visible capsule's per-second redraw is **not** covered | `pom-cpu.csv` |
| D-63 polling gate on (`main`), fake player Playing, 3 x 60 s | 0.75, 0.75, 0.75% (mean 0.75) | `gateon-playing.csv` |
| D-63 gate off (deployed-copy patch `running: positionPolling \|\| hasPlayer`), Playing | 0.72, 0.77, 1.45% (mean 0.98; the third minute holds one 20% sample) | `gateoff-playing.csv` |
| Gate on and off, Paused | 0.10% and 0.11% | `gateon-paused.csv`, `gateoff-paused.csv` |
| Reply shelf (a debug timer called `open()` while a reply notification was shown; `isOpen` read true), 3 x 60 s | 0.87, 0.77, 0.75% (mean 0.79). The service was open, but a drawn, hovered shelf is not proven. The popup of 27 Nov was 3.8 to 4.0% (visible, duty-cycled) | `shelf-cpu.csv`, `replysender.log` |

Against the media budget (D-34, at most 1% added): the gate-on figure adds 0.66 points over idle and the gate-off figure 0.89; both are inside it, and the gate shows **no clear effect** with a fake player
that reports a constant position. The first two gate-off minutes match the
gate-on run, the third does not, and one sample cannot carry a conclusion. A real player's position traffic is not covered.

**RSS soaks from a fresh restart, nothing posted (`soak-A.csv`, `soak-C.csv`, `soak-C2.csv`, `soak-C3.csv`):**

| Soak | State | CPU median / p95 | RSS first to last | Slope |
|---|---|---|---|---|
| A, 2 h | island in the activity state (a working Claude session), icon not animating: **not the idle face** | 0.08% / 0.12% | 632.4 to 632.4 MB | +0.29 MB/h |
| C, 90 min | fake player Playing, constant track, no artwork | 0.73% / 0.77% | 653.2 to 662.4 MB | +7.3 MB/h (steady, last hour +6.8) |
| C2, 60 min | as C, the position timer disabled (patch) | 0.72% / 0.75% | 653.2 to 659.8 MB | +8.2 MB/h |
| C3, 60 min | as C, the AudioBars clock lease disabled (patch) | 0.12% / 0.13% | 644.1 to 643.3 MB | -2.3 MB/h (flat) |

What this shows: the 27 Nov creep (+8.7 MB/h) reproduces with nothing but a fake player Playing; it is not the media data (a constant track, no artwork, no
polling: C2 grows as fast as C). It stops, and so does most of the CPU, when the AudioBars' 8 fps clock lease is removed, so **it follows continuous repainting**.
Soak A did not show the weather icon leaking only because the icon was not drawing in that state; Story B (below) shows it creeps the same way. What it did not
show: which object retains the memory (answered on 30 Nov: the NVIDIA driver, see below). A real player and real artwork were not used. 200 notifications in 20 s also
left 70 MB (about 0.35 MB each), a separate retention.

## After Story B (2026-11-30, `main` c86bc25, Notch and standalone harness): the memory growth is NVIDIA's present path

Raw files: `perf/results/storyB-20261129/` (CSVs, `.evidence` files with the backend proof, `storyB-report.md`, the harness in `harness/` and `batch2/`; local only,
gitignored). Machine: CachyOS, Plasma 6.8.3 on Wayland, Qt 6.12.1, NVIDIA driver 620.73.04 (RTX 4060, open kernel modules, proprietary userspace) plus an AMD iGPU,
Mesa 26.3.1. The default idle face animates the weather icon on the shared 8 fps clock, so plasmashell creeps in the default state.

**Soak A2, plasmashell, 2 h, the idle face forced on (a deployed-copy patch, `hasActivity` false) and the weather icon animating, no player:** 120 samples, CPU median
0.83% (p95 0.87%, maximum 0.88%). RSS: first 20 samples median 621.6 MB, last 20 median 635.6 MB, linear slope **+8.81 MB/h**; 15-minute block medians 621.9, 621.4,
623.0, 624.4, 627.2, 632.3, 634.3, 636.1 (flat for about 45 minutes, then rising). This is the real visible-idle figure; Soak A (0.08%, +0.29 MB/h) measured a
non-animating state, and the 27 Nov idle soak (0.53% median, +41 MB over 6 h, Pill) fits A2. Music playing grows too (soak C, +7.3 MB/h).

**The standalone harness:** a small Qt Quick window (140x50) with the island's own `DecorClock` (8 fps) and `AudioBars`, copied from `contents/`, outside plasmashell;
RSS and CPU read from `/proc` once a minute for 30 minutes (20 in wave 4); every run has backend proof (render node, loaded libraries, environment) in its `.evidence` file.
Slope is a least-squares fit from minute 3 (each OpenGL run has a one-time warm-up step of about 16 MB in the first 3 minutes). Waves with several windows at once are
only comparable within the wave.

| Run (30 min) | RSS start to end | Slope MB/h | CPU |
|---|---|---|---|
| OpenGL, NVIDIA (default) | 267.9 to 287.8 | +7.42 | 0.65% |
| Vulkan, NVIDIA | 351.8 to 352.2 | +0.38 | 0.88% |
| Vulkan, AMD iGPU (OpenGL on the AMD GPU is not selectable here) | 113.6 to 114.0 | +0.38 | 0.49% |
| Qt software renderer (`QT_QUICK_BACKEND=software`; no GPU node, no GL libraries) | 69.7 to 70.1 | +0.38 | 0.37% |
| OpenGL through Mesa llvmpipe (no `libEGL_nvidia`, no render node) | 237.2 to 237.7 | +0.47 | 0.42% |
| OpenGL, `MALLOC_ARENA_MAX=1` / `=2` | 268.6 to 288.3 / 268.9 to 288.6 | +7.14 / +7.29 | 0.64% |
| OpenGL, no-op lease (clock ticks, nothing redrawn) | 326.2 to 326.5 | +0.10 | 0.06% |
| OpenGL, `QSG_RENDER_LOOP=threaded` (the default) / `basic` (6-window wave) | 267.7 to 287.6 / 247.3 to 249.8 | +7.80 / +4.56 | 0.58% / 0.33% |
| OpenGL, `__NV_DISABLE_EXPLICIT_SYNC=1` | 259.6 to 260.6 | **+1.62** | 1.08% |
| OpenGL, `__GL_4718a5=0` (a community tip) | 264.5 to 284.0 | +6.75 | 0.51% |

Element bisect (OpenGL/NVIDIA, 6 windows, each driven at 8 fps): Rectangle colour +7.04, Rectangle opacity +6.40, rotating Image +6.48, an item with `layer.enabled`
+13.54, Text with a changing string +45.62 (almost all one step in the first 15 minutes), and **a window that only repaints identical pixels (`window.update()` each
tick) +6.39**. Frame rate (OpenGL/NVIDIA): 1 fps alone **+37.34**, 8 fps alone +7.41, 1 fps beside a separate 60 fps window **+37.32**, the 60 fps window itself +54.71;
in the 6-window wave 1 the rates were 1 fps +36.8, 2 fps +35.5, 4 fps +16.2, 60 fps +33.2. The minimal repro (`docs/nvidia-repaint-repro/`, an unchanging window repainted
by a timer, 20 min): default +6.36, llvmpipe +0.13, `__NV_DISABLE_EXPLICIT_SYNC=1` +1.12.

**Conclusion (confirmed unless marked).** The growth under continuous repaint is in NVIDIA's EGL/GL explicit-sync present path under Wayland: the same Qt OpenGL code
through llvmpipe is flat, the Qt software renderer and Vulkan on both GPUs are flat, and disabling explicit sync makes the NVIDIA run nearly flat (at about twice the CPU).
It is not Kove logic, not the clock lease alone (the no-op window is flat), not glibc arenas, not the render loop, and no element type avoids it: even a window that repaints
identical pixels grows like animated content. Frame rate does **not** help: growth is not monotonic in fps, not per present (about 10 KB per frame at 1 fps against
about 260 B at 8 fps) and there is no coupling between windows, so slowing Kove's idle icon is **not supported by the data**. The same symptom is reported upstream: NVIDIA
developer forum 371770 (host-memory growth per `eglSwapBuffers` with explicit sync, driver 610.43.02, workaround `__NV_DISABLE_EXPLICIT_SYNC=1`), KDE bug 506197 (a duplicate of
480693, closed upstream as an NVIDIA driver issue), KDE bug 497424 (sync_file fd leak with explicit sync) and QTBUG-140503 (OpenGL RHI only, NVIDIA, Windows).

**Corrections kept honest:** the earlier "windows covered the panel" explanation is retracted (see the 28 to 29 Nov section); the first "software" run used `QSG_RHI_BACKEND=software`,
which is not a Qt 6 value (it ran on NVIDIA OpenGL), and was re-run with `QT_QUICK_BACKEND=software`.

**Not measured or not verified:** the `__NV_DISABLE_EXPLICIT_SYNC=1` workaround inside plasmashell itself (only the harness was tested; plasmashell's environment was never
touched); runs longer than 2 h; OpenGL on the AMD GPU (not selectable here); whether an unmodified plasmashell without Kove also grows (never measured; KDE bug 506197 suggests
it does); the `layer.enabled` slope (about 2x, relevant because Kove uses layers on visible expanded surfaces) and the Text step; the mechanism behind the fps results; the
workaround against the 1 fps and 60 fps growth (tested at 8 fps only); other Qt, driver or Mesa versions.

## Not measured

No figures exist for these; none are claimed.
- **L2, the Pomodoro widget (D-64), with the panel visible:** the logic was measured on 28 Nov (above, covered); the cost of the visible capsule's per-second redraw is not.
- **N1, the inline reply shelf (D-43), drawn:** opened by a debug timer on 28 Nov (the service reported open); a drawn, hovered shelf is not measured.
- **The media polling gate (D-63) with a real player and a visible panel:** the fake-player A/B above shows no clear effect; the real Spotify case is not measured.
- **A steady-state notification popup:** needs the panel visible; the weather icon's animation against an RSS soak was measured on 30 Nov (A2, below).
