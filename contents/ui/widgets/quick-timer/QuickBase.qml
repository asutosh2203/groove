pragma ComponentBehavior: Bound

import "../pomodoro" as Pomodoro
import "../../logic/ClockFormat.js" as ClockFormat

// What every Quick Timer view shares (D-80). The timer is the Pomodoro stack's (service, clocks, seconds hold) with a
// one-phase config set by the tapped preset; settings edits therefore never move a running timer.
Pomodoro.PomodoroBase {
    id: quick

    readonly property bool idle: !quick.snap || quick.ready
    readonly property var presets: [quick.settings.preset1, quick.settings.preset2, quick.settings.preset3].filter(m => m !== undefined)
    readonly property string heading: !quick.s ? "" : quick.ended ? quick.s.quickTimesUp : quick.s.pomodoroTimerReady

    widgetState: quick.hub ? "ready" : "loading"

    // A wall-clock time in the user's format (D-73).
    function atText(ms) {
        return ClockFormat.timeText(ms, -new Date(ms).getTimezoneOffset() * 60, "locale", quick.use24Hour, quick.locale.amText, quick.locale.pmText);
    }

    function start(minutes) {
        quick.hub.start(quick.pid, minutes);
    }
}
