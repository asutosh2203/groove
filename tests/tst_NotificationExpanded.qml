import QtQuick
import QtTest
import "../contents/ui/activities" as Activities

// D-77: the pop-in's dismiss cross (the Control Center's action, shown on hover) and the "+N" count of passed-over notices.
Item {
    id: testRoot

    width: 294
    height: 104

    property var dismissed: []

    QtObject {
        id: fakeNotifications

        property int moreCount: 0
        property bool closable: true

        function latestRow() { return 0; }
        function mainImage(row) { return null; }
        function mainIcon(row) { return "notifications"; }
        function body(row) { return "body"; }
        function createdMs(row) { return Date.now(); }
        function isTimerAlert(row) { return false; }
        function clickable(row) { return true; }
        function appName(row) { return "App"; }
        function title(row) { return "Title"; }
        function urgencyColor(row) { return "#ffffff"; }
        function rowValue(row, role, fallbackValue) { return closable; }
        function dismissRow(row) { testRoot.dismissed.push(row); }
    }

    QtObject {
        id: fakeApp

        property bool popupHovered: false
        property bool noticeHovered: false
        property bool notificationImagesEnabled: false
        property string timeFormat: "system"
        readonly property var notifications: fakeNotifications
        readonly property var strings: QtObject {
            function noticeMore(n) { return "+" + n; }
            function noticeMoreName(n) { return n + " more"; }
        }
    }

    Activities.NotificationExpanded {
        id: page

        width: 294
        height: 104
        app: fakeApp
    }

    TestCase {
        name: "NotificationExpanded"
        when: windowShown

        function init() {
            fakeApp.popupHovered = false;
            fakeNotifications.moreCount = 0;
            fakeNotifications.closable = true;
            testRoot.dismissed = [];
        }

        function all(item, out) {
            out = out || [];
            for (const child of item.children) {
                out.push(child);
                all(child, out);
            }
            return out;
        }

        function dismissItem() {
            // Found by role: the name comes from i18n, which the offscreen runner does not provide.
            return all(page).find(item => item.Accessible && item.Accessible.role === Accessible.Button) || null;
        }

        function moreLabel() {
            return all(page).find(item => item.Accessible && item.Accessible.name.indexOf(" more") > 0 && item.visible) || null;
        }

        function test_theCrossDismissesTheShownNotification() {
            fakeApp.popupHovered = true;
            const cross = dismissItem();
            verify(cross);
            verify(cross.visible);
            const area = all(cross).find(item => item.hoverEnabled !== undefined);
            verify(area);
            mouseMove(area, area.width / 2, area.height / 2);
            mouseClick(area, area.width / 2, area.height / 2);
            compare(testRoot.dismissed.length, 1);
            compare(testRoot.dismissed[0], 0);
        }

        function test_theCrossIsHiddenAtRestAndIgnoresClicks() {
            const cross = dismissItem();
            verify(cross);
            const area = all(cross).find(item => item.hoverEnabled !== undefined);
            compare(area.enabled, false);
        }

        function test_aNotificationThatCannotBeClosedHasNoCross() {
            fakeNotifications.closable = false;
            fakeApp.popupHovered = true;
            compare(dismissItem().visible, false);
        }

        function test_theCountShowsOnlyWithPassedOverNotices() {
            compare(moreLabel(), null);
            fakeNotifications.moreCount = 2;
            const label = moreLabel();
            verify(label);
            compare(label.text, "+2");
            compare(label.Accessible.name, "2 more");
        }
    }
}
