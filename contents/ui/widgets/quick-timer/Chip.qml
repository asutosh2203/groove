pragma ComponentBehavior: Bound

import QtQuick
import "../.." as Island
import "../../controlcenter/Tokens.js" as T

// One preset of the Quick Timer (D-80): a tap starts it. The Pomodoro buttons' tones.
Rectangle {
    id: chip

    required property string text
    required property string hint
    // A second line makes it a tile (the idle 4x1).
    property string sub: ""
    property bool reduceMotion: false

    signal clicked()

    implicitHeight: T.quickChipHeight
    radius: chip.sub.length > 0 ? T.radiusInner : height / 2
    color: hover.hovered ? T.borderStrong : T.chip
    border.width: 1
    border.color: chip.activeFocus ? T.focusRing : T.border
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: chip.hint
    Accessible.onPressAction: chip.clicked()
    Keys.onSpacePressed: chip.clicked()
    Keys.onReturnPressed: chip.clicked()
    Keys.onEnterPressed: chip.clicked()

    Behavior on color {
        enabled: !chip.reduceMotion

        ColorAnimation {
            duration: T.motionHover
            easing.type: T.easingStandard
        }
    }

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: T.deckSpacing
        anchors.verticalCenter: parent.verticalCenter
        spacing: T.deckSpacing

        Island.PlasmaLabel {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: chip.text
            color: T.textPrimary
            font.pixelSize: chip.sub.length > 0 ? T.widgetHeroSizeSmall : T.fontBody
            font.features: ({ "tnum": 1 })
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: T.fontCaption
            maximumLineCount: 1
        }

        Island.PlasmaLabel {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            visible: chip.sub.length > 0
            text: chip.sub
            color: T.textSecondary
            font.pixelSize: T.fontCaption
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    HoverHandler {
        id: hover

        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: chip.clicked()
    }
}
