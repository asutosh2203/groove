pragma ComponentBehavior: Bound

import QtQuick
import "../controlcenter/Tokens.js" as T
import "../widgets/pomodoro" as Pomodoro
import "../widgets/quick-timer" as QuickTimer

// A timer as a Live tile: the widget's own 1x1 face, a Pomodoro's (D-64) with a skip button beside it, or the Quick
// Timer's (D-80). The timer lives in the service, so the tile and the widget always agree. Nothing here ticks by itself.
Rectangle {
    id: tile

    required property var app
    required property string pid
    readonly property bool quick: tile.app.timers.info(tile.pid)?.quick ?? false

    radius: T.radiusInner
    color: T.row

    Loader {
        anchors.fill: parent
        sourceComponent: tile.quick ? quickFace : pomodoroFace
    }

    Component {
        id: quickFace

        QuickTimer.View1x1 {
            services: ({ "timer": tile.app.timers })
            pid: tile.pid
            strings: tile.app.strings
            reduceMotion: tile.app.reduceMotion
        }
    }

    Component {
        id: pomodoroFace

        Pomodoro.View1x1 {
            id: face

            services: ({ "timer": tile.app.timers })
            pid: tile.pid
            strings: tile.app.strings
            reduceMotion: tile.app.reduceMotion

            Pomodoro.GlyphButton {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.topMargin: T.widgetPadding - 6
                anchors.rightMargin: T.widgetPadding - 6 + T.widgetButton * (face.paused ? 2 : 1)
                iconName: "media-skip-forward"
                tooltipText: tile.app.strings.pomodoroSkip
                onClicked: tile.app.timers.skip(tile.pid)
            }
        }
    }
}
