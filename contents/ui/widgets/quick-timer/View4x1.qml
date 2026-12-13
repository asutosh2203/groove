pragma ComponentBehavior: Bound

import QtQuick
import "../.." as Island
import "../../controlcenter/Tokens.js" as T

// Quick Timer 4x1 (D-80), Wide page only. Idle: three tiles over the whole box, each with when it would end. Started: the
// state and time left with the buttons, one wide bar, then the length (and end time) with small presets that replace it.
QuickBase {
    id: view

    readonly property var clock: view.services.clock ?? null
    readonly property string heading4: !view.s ? "" : view.paused ? view.s.quickPaused : view.heading
    readonly property string timeLeft: view.idle || view.ended || !view.s ? "" : view.s.quickLeft(view.hero)
    // A paused timer has no end time to promise.
    readonly property string footer: view.idle || !view.s ? "" : view.running ? view.s.quickOfEnds(view.snap.focusMinutes, view.atText(view.hub.nowMs + view.snap.remainingMs)) : view.s.pomodoroPlainOf(view.snap.focusMinutes)

    Item {
        anchors.fill: parent
        anchors.margins: T.widgetPadding

        Chips {
            anchors.left: parent.left
            anchors.right: parent.right
            visible: view.idle
            base: view
            long: true
            chipHeight: parent.height
            endsFrom: view.clock ? view.clock.nowMs : 0
        }

        Item {
            anchors.fill: parent
            visible: !view.idle

            Row {
                anchors.left: parent.left
                anchors.verticalCenter: buttons.verticalCenter
                spacing: T.gap

                Island.PlasmaLabel {
                    anchors.baseline: time.baseline
                    text: view.heading4
                    color: T.textSecondary
                    font.pixelSize: T.fontBody
                }

                Island.PlasmaLabel {
                    id: time

                    text: view.timeLeft
                    color: T.textPrimary
                    font.pixelSize: T.widgetHeroSizeSmall
                    font.weight: T.widgetHeroWeight
                    font.features: ({ "tnum": 1 })
                }
            }

            QuickButtons {
                id: buttons

                anchors.top: parent.top
                anchors.right: parent.right
                base: view
            }

            Rectangle {
                id: bar

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                height: T.pomodoroBar
                radius: T.radiusSmall
                color: T.track

                Rectangle {
                    width: bar.width * (view.ended ? 1 : view.snap?.progress ?? 0)
                    height: parent.height
                    radius: parent.radius
                    color: T.textPrimary
                }
            }

            Island.PlasmaLabel {
                anchors.left: parent.left
                anchors.right: small.left
                anchors.rightMargin: T.gap
                anchors.verticalCenter: small.verticalCenter
                text: view.footer
                color: T.textSecondary
                font.pixelSize: T.fontCaption
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            Chips {
                id: small

                anchors.right: parent.right
                anchors.bottom: parent.bottom
                width: 3 * T.quickSmallChipWidth + 2 * spacing
                base: view
                chipHeight: T.widgetButton
            }
        }
    }
}
