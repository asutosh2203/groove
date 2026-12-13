pragma ComponentBehavior: Bound

import QtQuick
import "../../controlcenter/Tokens.js" as T
import "../pomodoro" as Pomodoro

// The two buttons of a started timer: stop (back to the presets) and pause or resume; once finished, dismiss and restart.
Row {
    id: buttons

    required property var base

    // Dismiss keeps the painted cross; the stop square is the Pomodoro reset's.
    Pomodoro.GlyphButton {
        objectName: "clear"
        iconName: buttons.base.ended ? "window-close" : "media-playback-stop"
        themeNames: buttons.base.ended ? [] : T.timerStopIcons
        tooltipText: !buttons.base.s ? "" : buttons.base.ended ? buttons.base.s.quickDismiss : buttons.base.s.pomodoroReset
        onClicked: buttons.base.hub.reset(buttons.base.pid)
    }

    Pomodoro.GlyphButton {
        objectName: "play"
        iconName: buttons.base.ended ? "view-refresh" : buttons.base.running ? "media-playback-pause" : "media-playback-start"
        themeNames: buttons.base.ended ? T.timerRestartIcons : []
        tooltipText: !buttons.base.s ? "" : buttons.base.ended ? buttons.base.s.quickRestart : buttons.base.running ? buttons.base.s.pomodoroPause : buttons.base.s.pomodoroPlay
        onClicked: buttons.base.hub.toggle(buttons.base.pid)
    }
}
