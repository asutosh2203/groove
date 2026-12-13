import QtQuick
import QtTest
import "../contents/ui/services" as Services
import "../contents/ui/widgets/quick-timer" as QuickTimer

// D-80: a preset tap starts a one-phase timer without Do Not Disturb, per placement; the buttons act on it in place.
Item {
    id: testRoot

    width: 700
    height: 240

    QtObject {
        id: fakeDnd

        property var untilMs: null
        property int sets: 0

        function setUntil(ms) { sets++; }
        function clear() {}
    }

    QtObject {
        id: fakeNotifier

        property var posted: []

        function post(summary, body, icon, onId) { posted.push(summary); }
    }

    QtObject {
        id: fakeStrings

        function pomodoroPhase(kind, plain) { return plain ? "Timer" : kind; }
        readonly property string pomodoroReady: "Pomodoro"
        readonly property string pomodoroTimerReady: "Timer"
        readonly property string pomodoroPlay: "Start"
        readonly property string pomodoroPause: "Pause"
        readonly property string pomodoroReset: "Reset"
        readonly property string pomodoroDoneCycle: "Done"
        function pomodoroPlainOf(m) { return "of " + m + " min"; }
        function pomodoroReadyDetail(r, f, b) { return ""; }
        function pomodoroNext(p) { return ""; }
        function pomodoroDone(n) { return n + " done"; }
        function pomodoroDuration(m) { return m + " min"; }
        function pomodoroAlertTitle(a) { return a.kind; }
        readonly property string quickTimesUp: "Time's up"
        readonly property string quickTap: "Tap to start"
        readonly property string quickMinutes: "Minutes"
        readonly property string quickDismiss: "Dismiss"
        readonly property string quickRestart: "Restart"
        readonly property string quickPaused: "Paused"
        function quickStart(l) { return "Start " + l; }
        function quickEnds(t) { return "ends " + t; }
        function quickLeft(t) { return t + " left"; }
        function quickOfEnds(m, t) { return "of " + m + " min · ends " + t; }
    }

    Services.TimerService {
        id: timerHub

        dnd: fakeDnd
        notifier: fakeNotifier
        strings: fakeStrings
    }

    Component {
        id: view1

        QuickTimer.View1x1 {
            width: 154
            height: 104
            pid: "q"
            services: ({ "timer": timerHub })
            strings: fakeStrings
            settings: ({ "preset1": 5, "preset2": 10, "preset3": 25 })
        }
    }

    Component {
        id: view2

        QuickTimer.View2x1 {
            span: "2x1"
            width: 320
            height: 104
            pid: "q"
            services: ({ "timer": timerHub })
            strings: fakeStrings
            settings: ({ "preset1": 5, "preset2": 10, "preset3": 25 })
        }
    }

    QtObject {
        id: fakeClock

        property double nowMs: new Date(2026, 0, 1, 14, 32).getTime()
    }

    Component {
        id: view4

        QuickTimer.View4x1 {
            span: "4x1"
            width: 640
            height: 104
            pid: "q"
            services: ({ "timer": timerHub, "clock": fakeClock })
            use24Hour: true
            strings: fakeStrings
            settings: ({ "preset1": 5, "preset2": 10, "preset3": 25 })
        }
    }

    TestCase {
        name: "QuickTimerWidget"
        when: windowShown

        function named(item, name) {
            if (item.objectName === name && item.visible)
                return item;
            for (let i = 0; i < item.children.length; ++i) {
                const found = named(item.children[i], name);
                if (found)
                    return found;
            }
            return null;
        }

        function init() {
            for (const pid of Object.keys(timerHub.timers))
                delete timerHub.timers[pid];
            timerHub.revision++;
            fakeNotifier.posted = [];
        }

        function finish(pid) {
            timerHub.timers[pid].state.endsAt = Date.now() - 1;
            timerHub.finishDue();
        }

        function test_a_preset_tap_starts_pause_resume_and_reset_return_to_the_presets() {
            const v = createTemporaryObject(view1, testRoot);
            waitForRendering(v);
            compare(v.widgetState, "ready");
            mouseClick(named(v, "preset2"));
            compare(timerHub.info("q").status, "running");
            compare(timerHub.info("q").focusMinutes, 10);
            compare(fakeDnd.sets, 0);
            compare(named(v, "preset2"), null);
            mouseClick(named(v, "play"));
            compare(timerHub.info("q").status, "paused");
            mouseClick(named(v, "play"));
            compare(timerHub.info("q").status, "running");
            mouseClick(named(v, "clear"));
            compare(timerHub.info("q").status, "ready");
            verify(named(v, "preset2") !== null);
        }

        function test_ended_says_times_up_restarts_the_same_length_or_dismisses() {
            const v = createTemporaryObject(view1, testRoot);
            timerHub.start("q", 5);
            finish("q");
            compare(v.heading, "Time's up");
            compare(fakeNotifier.posted.join(), "timerDone");
            compare(timerHub.capsule.kind, "ended");
            mouseClick(named(v, "play"));
            compare(timerHub.info("q").status, "running");
            compare(timerHub.info("q").focusMinutes, 5);
            finish("q");
            mouseClick(named(v, "clear"));
            compare(timerHub.info("q").status, "ready");
            compare(timerHub.capsule, null);
        }

        function test_settings_never_move_a_running_timer_and_a_wide_tap_replaces_it() {
            const v = createTemporaryObject(view2, testRoot);
            waitForRendering(v);
            mouseClick(named(v, "preset1"));
            const endsAt = timerHub.timers["q"].state.endsAt;
            v.settings = { "preset1": 90, "preset2": 10, "preset3": 25 };
            wait(50);
            compare(timerHub.timers["q"].state.endsAt, endsAt);
            compare(timerHub.info("q").focusMinutes, 5);
            mouseClick(named(v, "preset3"));
            compare(timerHub.info("q").focusMinutes, 25);
            compare(timerHub.info("q").status, "running");
        }

        function texts(item, out) {
            if (item.text !== undefined && item.visible && item.text !== "")
                out.push(String(item.text));
            for (let i = 0; i < item.children.length; ++i)
                texts(item.children[i], out);
            return out.join("|");
        }

        function test_the_4x1_tiles_say_when_each_would_end_and_a_paused_one_promises_nothing() {
            const v = createTemporaryObject(view4, testRoot);
            waitForRendering(v);
            const idle = texts(v, []);
            for (const tile of ["5 min|ends 14:37", "10 min|ends 14:42", "25 min|ends 14:57"])
                verify(idle.indexOf(tile) >= 0, idle);
            fakeClock.nowMs += 60000;
            verify(texts(v, []).indexOf("ends 14:38") >= 0);
            mouseClick(named(v, "preset3"));
            compare(v.footer.indexOf("of 25 min · ends "), 0);
            compare(v.timeLeft, "25:00 left");
            timerHub.toggle("q");
            compare(v.footer, "of 25 min");
            compare(v.heading4, "Paused");
            timerHub.play("q");
            finish("q");
            compare(v.heading4, "Time's up");
            compare(v.timeLeft, "");
        }

        function test_a_chip_lights_on_hover_only_and_still_taps() {
            const v = createTemporaryObject(view1, testRoot);
            waitForRendering(v);
            const chip = named(v, "preset1");
            const idle = String(chip.color);
            mouseMove(testRoot, 600, 200);
            mouseMove(chip, chip.width / 2, chip.height / 2);
            mouseMove(chip, chip.width / 2 + 1, chip.height / 2);
            tryVerify(() => String(chip.color) !== idle);
            mouseMove(testRoot, 400, 200);
            tryVerify(() => String(chip.color) === idle);
            mouseClick(chip);
            compare(timerHub.info("q").focusMinutes, 5);
        }

        function test_two_placements_are_two_timers_and_a_running_one_leads_a_finished_one() {
            timerHub.start("a", 5);
            timerHub.start("b", 10);
            finish("a");
            compare(timerHub.lead.pid, "b");
            compare(timerHub.capsule.tier, "focus");
            compare(timerHub.capsule.dot, true);
            compare(timerHub.info("b").status, "running");
        }
    }
}
