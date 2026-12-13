pragma ComponentBehavior: Bound

import QtQuick
import "../.." as Island
import "../../controlcenter/Tokens.js" as T

// Quick Timer 2x1 (D-80): the timer, a hairline, then the presets, which stay: a tap replaces a running timer.
QuickBase {
    id: view

    readonly property real dividerX: view.cellWidth + T.gap / 2

    QuickFace {
        width: view.cellWidth
        height: view.height
        base: view
    }

    Rectangle {
        x: view.dividerX
        y: T.widgetPadding
        width: 1
        height: view.height - 2 * T.widgetPadding
        color: Qt.alpha(T.borderStrong, T.liveHairlineAlpha)
    }

    Item {
        x: view.dividerX + T.widgetPadding
        y: T.widgetPadding
        width: view.width - x - T.widgetPadding
        height: view.height - 2 * T.widgetPadding

        Island.PlasmaLabel {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            text: view.s ? view.s.quickMinutes : ""
            color: T.textSecondary
            font.pixelSize: T.fontCaption
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        Chips {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            base: view
        }
    }
}
