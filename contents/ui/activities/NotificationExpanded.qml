import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.notificationmanager as NotificationManager
import ".."
import "../controlcenter"
import "../controlcenter/Tokens.js" as T
import "../logic/ClockFormat.js" as ClockFormat

// Expanded notification in the fixed media-popup footprint. One content row fills the inner area;
// the icon and the text stack are both centred in it, so they share one centre line.
Item {
    id: notificationPage

    property var app: null
    readonly property int notificationRow: app ? app.notifications.latestRow() : -1
    readonly property bool hasNotification: notificationRow >= 0
    readonly property var mainImage: hasNotification && app.notificationImagesEnabled ? app.notifications.mainImage(notificationRow) : null
    readonly property bool hasImage: mainImage !== null && mainImage !== undefined && String(mainImage).length > 0
    readonly property var iconName: hasNotification ? app.notifications.mainIcon(notificationRow) : "notifications"
    // No real application icon: show the generic notification glyph, muted.
    readonly property bool genericIcon: !hasImage && (typeof iconName !== "string" || iconName.length === 0 || iconName === "notifications")
    readonly property string bodyText: hasNotification ? app.notifications.body(notificationRow) : ""
    readonly property real artSize: 44
    readonly property real createdMs: hasNotification ? app.notifications.createdMs(notificationRow) : 0
    property real nowMs: Date.now()
    // "now", then "Nm ago" up to 59 minutes, then the clock time the notification arrived.
    readonly property string ageText: {
        if (createdMs <= 0)
            return "";
        const minutes = Math.floor(Math.max(0, nowMs - createdMs) / 60000);
        if (minutes < 1)
            return i18n("now");
        if (minutes < 60)
            return i18n("%1m ago", minutes);
        return ClockFormat.localTime(createdMs, app ? app.timeFormat : "system", Qt.formatTime(new Date(createdMs), Qt.locale(), Locale.ShortFormat), Qt.locale().amText, Qt.locale().pmText);
    }
    onCreatedMsChanged: nowMs = Date.now()

    // Clickable (D-31) is decided and handled for the whole island in main.qml; the glyph follows its hover state.
    readonly property bool timerAlert: hasNotification && app.notifications.isTimerAlert(notificationRow)
    readonly property bool clickable: hasNotification && app.notifications.clickable(notificationRow)
    // The cross is the Control Center's, so it shows for the same rows (D-31, D-77).
    readonly property bool dismissible: hasNotification && app.notifications.rowValue(notificationRow, NotificationManager.Notifications.ClosableRole, true) === true
    readonly property int moreCount: app ? app.notifications.moreCount : 0

    Timer {
        interval: 30000
        repeat: true
        running: notificationPage.visible && notificationPage.createdMs > 0
        onTriggered: notificationPage.nowMs = Date.now()
    }
    readonly property real textWidth: Math.max(0, width - artSize - 12)
    readonly property string titleText: hasNotification ? app.notifications.title(notificationRow) : i18n("Notification")
    // Density is chosen from the content measured at the roomy (short) sizes, so it depends only on the
    // text and cannot flip while the notification is shown: one-line title and at most a one-line body.
    readonly property bool shortLayout: titleMetrics.advanceWidth(titleText) <= textWidth && (bodyText.length === 0 || bodyText.indexOf("\n") < 0 && bodyMetrics.advanceWidth(bodyText) <= textWidth)

    FontMetrics {
        id: titleMetrics

        font.pixelSize: 16
        font.weight: Font.DemiBold
    }

    FontMetrics {
        id: bodyMetrics

        font.pixelSize: 12
    }

    RowLayout {
        id: contentRow

        anchors.fill: parent
        spacing: 12

        // Icon cell: spans the row and centres the artwork against the whole text stack.
        Item {
            id: iconCell

            Layout.fillHeight: true
            Layout.preferredWidth: notificationPage.artSize

            // Rounded frame for the sender photo. Web/Telegram avatars arrive as in-memory image data, which only
            // Kirigami.Icon can draw; file or http URLs still use Image so they keep their crop.
            Item {
                id: photo

                anchors.centerIn: parent
                width: notificationPage.artSize
                height: notificationPage.artSize
                visible: notificationPage.hasImage
                layer.enabled: visible
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSpreadAtMax: 1
                    maskSpreadAtMin: 1
                    maskThresholdMin: 0.5

                    maskSource: ShaderEffectSource {
                        sourceItem: Rectangle {
                            width: photo.width
                            height: photo.height
                            radius: Math.round(photo.width * 0.24)
                            color: "#ffffff"
                        }
                    }
                }

                Image {
                    anchors.fill: parent
                    visible: typeof notificationPage.mainImage === "string"
                    source: visible ? notificationPage.mainImage : ""
                    sourceSize: Qt.size(128, 128)
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                }

                Kirigami.Icon {
                    anchors.fill: parent
                    visible: notificationPage.hasImage && typeof notificationPage.mainImage !== "string"
                    source: visible ? notificationPage.mainImage : ""
                    roundToIconSize: false
                }
            }

            // Application icons keep their own transparent artwork; no tile behind them.
            Kirigami.Icon {
                anchors.centerIn: parent
                width: notificationPage.artSize
                height: notificationPage.artSize
                visible: !notificationPage.hasImage
                source: notificationPage.genericIcon ? "notifications" : notificationPage.iconName
                fallback: "notifications"
                isMask: notificationPage.genericIcon
                color: notificationPage.genericIcon ? "#8d8f99" : "transparent"
                roundToIconSize: false
            }
        }

        // Text stack: centred in the row as one group (spacers above and below).
        ColumnLayout {
            id: info

            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            spacing: notificationPage.shortLayout ? 7 : 2

            Item {
                Layout.fillHeight: true
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                PlasmaLabel {
                    Layout.fillWidth: true
                    text: notificationPage.hasNotification ? notificationPage.app.notifications.appName(notificationPage.notificationRow) : i18n("Notification")
                    color: "#8d8f99"
                    font.pixelSize: 10
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                // The phase-end alert's own Start button (D-64); a native popup has none, so it is drawn here. The click is its own.
                Rectangle {
                    visible: notificationPage.timerAlert
                    Layout.preferredWidth: startLabel.implicitWidth + 2 * T.gap
                    Layout.preferredHeight: T.widgetButton
                    radius: height / 2
                    color: startArea.containsMouse ? T.rowHover : T.chip

                    PlasmaLabel {
                        id: startLabel

                        anchors.centerIn: parent
                        text: notificationPage.app ? notificationPage.app.strings.pomodoroPlay : ""
                        color: "#ffffff"
                        font.pixelSize: T.fontBody
                        font.weight: Font.DemiBold
                    }

                    MouseArea {
                        id: startArea

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: notificationPage.app.notifications.startTimerAlert(notificationPage.notificationRow)
                    }
                }

                // How many more notifications this one displaced without their being shown (D-77); the list keeps them all.
                PlasmaLabel {
                    visible: notificationPage.moreCount > 0
                    text: notificationPage.app ? notificationPage.app.strings.noticeMore(notificationPage.moreCount) : ""
                    color: T.textTertiary
                    font.pixelSize: T.fontCaption
                    font.features: { "tnum": 1 }
                    Accessible.role: Accessible.StaticText
                    Accessible.name: notificationPage.app ? notificationPage.app.strings.noticeMoreName(notificationPage.moreCount) : ""
                }

                // Same slot rule as the Control Center rows: the age at rest, the open glyph and the cross on hover, no layout shift.
                NotificationRowSlot {
                    visible: notificationPage.ageText.length > 0 || notificationPage.clickable || notificationPage.dismissible
                    timeText: notificationPage.ageText
                    revealed: notificationPage.app && notificationPage.app.popupHovered
                    clickable: notificationPage.clickable
                    dismissible: notificationPage.dismissible
                    onDismissRequested: notificationPage.app.notifications.dismissRow(notificationPage.notificationRow)
                    timeColor: "#6e707a"
                    iconColor: "#9a9ca6"
                }

                Rectangle {
                    Layout.preferredWidth: 5
                    Layout.preferredHeight: 5
                    radius: T.radiusSmall
                    color: notificationPage.hasNotification ? notificationPage.app.notifications.urgencyColor(notificationPage.notificationRow) : "#D1D3D8"
                }
            }

            PlasmaLabel {
                Layout.fillWidth: true
                text: notificationPage.titleText
                color: "#ffffff"
                font.pixelSize: notificationPage.shortLayout ? 16 : 14
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                elide: Text.ElideRight
                maximumLineCount: 2
            }

            PlasmaLabel {
                Layout.fillWidth: true
                visible: text.length > 0
                text: notificationPage.bodyText
                textFormat: Text.PlainText
                color: "#9a9ca6"
                font.pixelSize: notificationPage.shortLayout ? 12 : 11
                lineHeight: 1.0
                wrapMode: Text.Wrap
                elide: Text.ElideRight
                maximumLineCount: 2
            }

            Item {
                Layout.fillHeight: true
            }
        }
    }
}
