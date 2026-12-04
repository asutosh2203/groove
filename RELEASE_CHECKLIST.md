# Release Checklist

Use this before publishing a new GitHub release or KDE Store update.

The first public release (0.4.0-alpha) is out and the feature freeze (D-70) was lifted on 1 Dec 2026. For that release, the items under "Before the first public release" in [docs/ROADMAP.md](docs/ROADMAP.md) were finished; the list below is kept as the first-release record and as a starting point:

- Tag `v0.4.0-alpha` (the version `0.4.0` and the app icon are done).
- English only for this release; the README and ROADMAP mark more languages as upcoming. The manifest i18n pipeline is for translations, not for this release.
- Hybrid-laptop GPU power check: deferred. The README and the release notes say "not tested on hybrid laptops; hotfixes if needed".
- Store screenshots: varied, in both Notch and Pill (idle face, media, a notification, deck pages, Control Center, the tour), taken on a clean desktop with a neutral hostname (the Control Center's user card shows the real one).
- A clean-profile first-run test of the packaged `.plasmoid` (not the dev install): the welcome tour, Weather's empty state, and adding Kove from the widget picker.
- The About-page icon check (needs Plasma 6.7 or newer; the Widget Explorer shows it on 6.8.3).
- State in the release notes anything in the "Not measured" list of `docs/PERFORMANCE.md` that is still unmeasured.

1. Bump `KPlugin.Version` in `metadata.json`, and the version placeholder in `.github/ISSUE_TEMPLATE/bug_report.yml`.
2. Move the `CHANGELOG.md` "Unreleased" entries into a section for that version.
3. Run the automated checks (the same ones CI runs, see `docs/CI.md`; the pull request must pass **Checks (pinned Arch
   container)** before it can merge into `main`):

   ```bash
   node --test tests/*.test.cjs
   python3 -m unittest discover -s integrations/claude-code -q
   scripts/check-qml.sh
   QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software qmltestrunner -input tests
   scripts/package.sh
   unzip -t kove-*.plasmoid
   ```

   `qmllint` and `qmltestrunner` live in `/usr/lib/qt6/bin` on Arch. A local `scripts/check-qml.sh` may count more warnings
   than CI's container does; CI is the reference.

4. Validate appstream metadata:

   ```bash
   kpackagetool6 --type Plasma/Applet --appstream-metainfo .
   ```

5. Reinstall locally from the built package (`--upgrade .` would copy the whole repository into the plasmoids folder).
   Back up the installed widget first:

   ```bash
   cp -a ~/.local/share/plasma/plasmoids/io.github.asutosh2203.kove ~/kove-backup-$(date +%Y%m%d-%H%M%S)
   kpackagetool6 --type Plasma/Applet --upgrade kove-*.plasmoid
   ```

6. Clear the QML cache and restart Plasma:

   ```bash
   rm -rf ~/.cache/plasmashell/qmlcache
   systemctl --user restart plasma-plasmashell.service
   ```

7. Test, in both Notch and Pill mode (Notch and Pill share all logic, so the Pill pass can be limited to what is shape-specific: clipping, anchors, hit-testing at the capsule's ends, morphs and the media repros; the 0.4.0-alpha pass was done that way on 30 Nov 2026):

   - compact idle face (time and weather) and the time and weather clicks
   - media playback start, pause, previous, next, and the elapsed time
   - notification popup, rounded notification image, click-through and the inline reply
   - a download or file copy as a job
   - deck pages and the page-control capsule (click and drag); Esc and outside click close it
   - Control Center open and close, click-to-focus, outside-click dismissal
   - Control Center power menu opens without closing it
   - Control Center edit mode: drag, drop-to-hide, palette add, resize, save and cancel
   - preset editor: add, remove and reorder widgets, settings forms, the enum picker page, Done and Cancel
   - Clock, World Clock, Weather, Pomodoro, System Monitor and Claude Code widgets on their spans
   - brightness and volume sliders, including a missing audio sink or a display with no brightness control (brightness goes through Plasma's ScreenBrightness, so an external monitor works without `/sys/class/backlight`)
   - network tile: connected and disconnected Ethernet and Wi-Fi, networking disabled, multiple adapters, IPv6, refresh and settings buttons, compact sizes
   - Bluetooth and KDE Connect lists with more than three devices
   - Claude Code sessions (if the integration is installed): a working tile, "Needs your OK", "Done", click to raise the window

8. Create a tag matching the metadata version, optionally with the `-alpha` suffix (the only suffix the release workflow's
   version check accepts):

   ```bash
   git tag v0.4.0-alpha
   git push origin v0.4.0-alpha
   ```

   CI builds the `.plasmoid` (the asset is `kove-0.4.0-alpha.plasmoid`), validates the version, and publishes the GitHub release.
   A tag with a suffix is marked as a prerelease. GitHub's generated release body is replaced by hand with the prepared release text
   (a local draft, `docs/RELEASE-0.4.0-alpha.md`, kept out of git until the numbers are final; have it ready before you tag).

9. **KDE Store listing.** Create or update the Kove entry (a new entry with its own plugin ID, D-66, not the upstream
   "Dynamic Island" listing). Check and fill in:
   - the description,
   - the screenshots,
   - the categories,
   - the release notes (copy them from the GitHub release and `CHANGELOG.md`),
   - the uploaded `.plasmoid` (the KDE Store gets the plasmoid only, not the optional panel preset or the Claude Code integration).
