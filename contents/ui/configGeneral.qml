import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import "logic/Geocoding.js" as Geocoding
import "services"

KCM.SimpleKCM {
    id: configPage

    property string cfg_shellShape
    property string cfg_weatherLocationName
    property real cfg_weatherLatitude
    property real cfg_weatherLongitude
    property string cfg_weatherUnit
    property string cfg_timeFormat
    property string cfg_calendarApp
    property int cfg_tourVersion
    property var locationResults: []
    property string locationStatus: ""

    // Open-Meteo geocoding: the user searches and explicitly picks a result (no GPS/IP guessing).
    function searchLocation(query) {
        locationWatchdog.release(true);
        if (!Geocoding.validQuery(query)) {
            locationStatus = i18n("Type at least two characters.");
            return ;
        }
        locationStatus = i18n("Searching…");
        locationResults = [];
        const request = new XMLHttpRequest();
        request.onreadystatechange = () => {
            // Only the watched request may answer: an aborted one also reaches DONE (D-78).
            if (request.readyState !== XMLHttpRequest.DONE || locationWatchdog.request !== request)
                return ;
            locationWatchdog.release(false);
            const rows = request.status === 200 ? Geocoding.parse(request.responseText) : null;
            if (rows === null) {
                locationStatus = i18n("Search failed. Check your connection and try again.");
                return ;
            }
            locationResults = rows;
            locationStatus = rows.length === 0 ? i18n("No matching places found.") : i18np("%1 match. Choose one below.", "%1 matches. Choose one below.", rows.length);
        };
        request.open("GET", Geocoding.url(query, Qt.locale().name));
        locationWatchdog.watch(request);
        request.send();
    }

    RequestWatchdog {
        id: locationWatchdog

        onTimedOut: configPage.locationStatus = i18n("Search timed out.")
    }
    property alias cfg_mediaActivityEnabled: mediaActivityEnabled.checked
    property alias cfg_notificationActivityEnabled: notificationActivityEnabled.checked
    property alias cfg_jobActivityEnabled: jobActivityEnabled.checked
    property alias cfg_keyboardLayoutActivityEnabled: keyboardLayoutActivityEnabled.checked
    property alias cfg_glowExpandedEnabled: glowExpandedEnabled.checked
    property alias cfg_glowControlCenterEnabled: glowControlCenterEnabled.checked
    property alias cfg_notificationShowImages: notificationShowImages.checked
    property alias cfg_notificationBodyCharacterLimit: notificationBodyCharacterLimit.value
    property alias cfg_notificationBodyLineLimit: notificationBodyLineLimit.value
    property alias cfg_notificationPopupDurationSeconds: notificationPopupDurationSeconds.value
    property alias cfg_ongoingPopupDurationSeconds: ongoingPopupDurationSeconds.value

    Kirigami.FormLayout {
        ConfigCombo {
            id: shellShape

            Kirigami.FormData.label: i18n("Appearance:")
            rows: [
                { "text": i18n("Dynamic Pill"), "value": "pill" },
                { "text": i18n("Dynamic Notch"), "value": "notch" }
            ]
            selected: configPage.cfg_shellShape
            onActivated: configPage.cfg_shellShape = currentValue
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Idle display")
        }

        QQC2.Label {
            Kirigami.FormData.label: i18n("Weather location:")
            text: configPage.cfg_weatherLocationName.length > 0 ? configPage.cfg_weatherLocationName + "  (" + configPage.cfg_weatherLatitude.toFixed(2) + ", " + configPage.cfg_weatherLongitude.toFixed(2) + ")" : i18n("Not set")
            textFormat: Text.PlainText
            opacity: configPage.cfg_weatherLocationName.length > 0 ? 1 : 0.6
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Search city:")

            QQC2.TextField {
                id: locationQuery

                Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                placeholderText: i18n("City name")
                onAccepted: configPage.searchLocation(text)
            }

            QQC2.Button {
                text: i18n("Search")
                icon.name: "edit-find"
                onClicked: configPage.searchLocation(locationQuery.text)
            }
        }

        QQC2.ComboBox {
            id: locationPicker

            Kirigami.FormData.label: i18n("Matches:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 20
            enabled: configPage.locationResults.length > 0
            model: configPage.locationResults
            textRole: "text"
            currentIndex: -1
            displayText: currentIndex < 0 ? i18n("Choose a match…") : currentText
            // A fresh result list must not pre-select its first row: the user picks explicitly.
            onCountChanged: Qt.callLater(() => { currentIndex = -1; })
            onActivated: index => {
                const r = configPage.locationResults[index];
                configPage.cfg_weatherLocationName = r.text;
                configPage.cfg_weatherLatitude = r.lat;
                configPage.cfg_weatherLongitude = r.lon;
            }
        }

        QQC2.Label {
            visible: configPage.locationStatus.length > 0
            text: configPage.locationStatus
            textFormat: Text.PlainText
            opacity: 0.7
        }

        ConfigCombo {
            id: timeFormat

            Kirigami.FormData.label: i18n("Time format:")
            rows: [
                { "text": i18n("System default"), "value": "system" },
                { "text": i18n("12-hour"), "value": "12h" },
                { "text": i18n("24-hour"), "value": "24h" }
            ]
            selected: configPage.cfg_timeFormat
            onActivated: configPage.cfg_timeFormat = currentValue
        }

        ConfigCombo {
            id: weatherUnit

            Kirigami.FormData.label: i18n("Temperature:")
            rows: [
                { "text": i18n("Celsius (°C)"), "value": "celsius" },
                { "text": i18n("Fahrenheit (°F)"), "value": "fahrenheit" }
            ]
            selected: configPage.cfg_weatherUnit
            onActivated: configPage.cfg_weatherUnit = currentValue
        }

        QQC2.TextField {
            Kirigami.FormData.label: i18n("Calendar application:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 20
            placeholderText: i18n("Desktop file ID, e.g. org.kde.korganizer (empty: system default)")
            text: configPage.cfg_calendarApp
            onTextEdited: configPage.cfg_calendarApp = text
        }

        QQC2.Label {
            Kirigami.FormData.label: i18n("Weather data:")
            text: i18n("<a href=\"https://open-meteo.com/\">Weather data by Open-Meteo.com</a> (CC BY 4.0)")
            textFormat: Text.StyledText
            onLinkActivated: link => Qt.openUrlExternally(link)
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
        }

        PlasmaCheckBox {
            id: mediaActivityEnabled

            Kirigami.FormData.label: i18n("Activity providers:")
            text: i18n("Music playback")
        }

        PlasmaCheckBox {
            id: notificationActivityEnabled

            text: i18n("Notifications")
        }

        PlasmaCheckBox {
            id: jobActivityEnabled

            text: i18n("Downloads and jobs")
        }

        PlasmaCheckBox {
            id: keyboardLayoutActivityEnabled

            text: i18n("Keyboard layout announcements")
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
        }

        PlasmaCheckBox {
            id: glowExpandedEnabled

            Kirigami.FormData.label: i18n("Cursor glow:")
            text: i18n("On expanded popups")
        }

        PlasmaCheckBox {
            id: glowControlCenterEnabled

            text: i18n("In the Control Center")
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
        }

        PlasmaCheckBox {
            id: notificationShowImages

            Kirigami.FormData.label: i18n("Notifications:")
            text: i18n("Show images and thumbnails")
        }

        PlasmaSpinBox {
            id: notificationBodyCharacterLimit

            Kirigami.FormData.label: i18n("Body length:")
            from: 40
            to: 1000
            stepSize: 20
            editable: true
            textFromValue: (value, locale) => i18np("%1 character", "%1 characters", value)
            valueFromText: (text, locale) => {
                const parsed = parseInt(text);
                return isFinite(parsed) ? Math.max(from, Math.min(to, parsed)) : from;
            }
        }

        PlasmaSpinBox {
            id: notificationBodyLineLimit

            Kirigami.FormData.label: i18n("Preview lines:")
            from: 1
            to: 6
            editable: true
        }

        PlasmaSpinBox {
            id: notificationPopupDurationSeconds

            Kirigami.FormData.label: i18n("Popup duration:")
            from: 2
            to: 15
            textFromValue: (value, locale) => i18np("%1 second", "%1 seconds", value)
            valueFromText: (text, locale) => {
                const parsed = parseInt(text);
                return isFinite(parsed) ? Math.max(from, Math.min(to, parsed)) : from;
            }
        }

        PlasmaSpinBox {
            id: ongoingPopupDurationSeconds

            Kirigami.FormData.label: i18n("Other announcements:")
            from: 2
            to: 15
            textFromValue: (value, locale) => i18np("%1 second", "%1 seconds", value)
            valueFromText: (text, locale) => {
                const parsed = parseInt(text);
                return isFinite(parsed) ? Math.max(from, Math.min(to, parsed)) : from;
            }
        }

        QQC2.Label {
            Kirigami.FormData.label: i18n("Plasma's popups:")
            text: i18n("Plasma can show its own popup for each notification too. Kove never changes your Plasma settings; popups are switched off per app in System Settings.")
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 20
            color: Kirigami.Theme.disabledTextColor
        }

        QQC2.Button {
            text: i18n("Open notification settings")
            icon.name: "preferences-desktop-notification"
            onClicked: KCM.KCMLauncher.openSystemSettings("kcm_notifications")
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Welcome tour")
        }

        QQC2.Button {
            Kirigami.FormData.label: i18n("Welcome tour:")
            text: i18n("Show the welcome tour again")
            icon.name: "view-refresh"
            enabled: configPage.cfg_tourVersion !== 0
            onClicked: configPage.cfg_tourVersion = 0
        }

        QQC2.Label {
            visible: configPage.cfg_tourVersion === 0
            text: i18n("The tour opens the next time you click the island.")
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 20
            color: Kirigami.Theme.disabledTextColor
        }
    }
}
