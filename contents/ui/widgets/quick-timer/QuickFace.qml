pragma ComponentBehavior: Bound

import QtQuick
import "../.." as Island
import "../../controlcenter/Tokens.js" as T
import ".." as Widgets
import "../claude-code" as Claude

// The 1x1 face of the Quick Timer, also the left block of the 2x1 and 4x1 (D-80). Idle: the preset chips (1x1) or a
// resting hero (wider spans, which keep their chips beside it). Started: ring, time, and reset and pause or resume;
// finished: dismiss and restart.
Item {
    id: block

    required property var base
    // The 1x1 alone has no other place for the presets.
    property bool withChips: false
    readonly property bool choosing: block.base.idle && block.withChips

    Widgets.TileFace {
        anchors.fill: parent
        anchors.margins: T.widgetPadding
        label: block.base.heading
        labelInset: block.base.idle ? 0 : T.widgetButton * 2
        hero: block.choosing ? "" : block.base.idle ? "0:00" : block.base.hero
        heroInset: block.base.idle ? 0 : T.widgetRing + T.gap
        heroSize: T.widgetHeroSizeSmall + 4
        heroOpacity: block.base.idle ? T.disabledOpacity : 1
        detail: !block.base.s ? "" : block.base.idle ? block.base.s.quickTap : block.base.s.pomodoroPlainOf(block.base.snap.focusMinutes)

        Claude.Ring {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            visible: !block.base.idle
            width: T.widgetRing
            height: T.widgetRing
            pct: block.base.ended ? 100 : (block.base.snap?.progress ?? 0) * 100
            color: T.textPrimary
        }

        Chips {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: block.choosing
            base: block.base
        }
    }

    QuickButtons {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: T.widgetPadding - 6
        anchors.rightMargin: T.widgetPadding - 6
        visible: !block.base.idle
        base: block.base
    }
}
