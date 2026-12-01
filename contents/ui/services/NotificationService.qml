pragma ComponentBehavior: Bound

import QtQuick
import QtQml.Models
import org.kde.notificationmanager as NotificationManager
import ".."
import "../logic/NoticeDuration.js" as NoticeDuration
import "../logic/NoticeQueue.js" as NoticeQueue
import "../logic/NotificationOpen.js" as NotificationOpen
import "../logic/Notifications.js" as Notif
import "../logic/TextUtils.js" as TextUtils
import "../logic/Utils.js" as Utils

// The notification backend: Plasma's notification model, how each row reads, which notification the island is
// presenting and for how long (D-33), click-through (D-31) and Clear All. The decisions are pure (Notifications.js,
// NotificationOpen.js, NoticeDuration.js); this object reads the live model and runs the timers. What belongs to the
// popup (closing it, bumping the activity) is reported through signals, never done from here.
Item {
    id: service

    // Opens the app behind a notification (AppLauncher).
    required property var launcher
    property bool activityEnabled: true
    property int bodyCharacters: 240
    // The user's popup duration setting, in ms (D-33 shortens it per notification).
    property int popupDurationMs: 4000
    property string fallbackAppName: "Notification"
    // The popup is hovered or focused: the presentation timer holds.
    property bool holdLifetime: false
    // The activity popup is still up, so letting the presentation end should close it too.
    property bool popupTimerRunning: false
    // The Pomodoro timers (D-64), for the phase-end alert: its pop-in gets a Start button and a click opens the deck.
    property var timers: null
    // The island is showing a pop-in (not the deck or the Control Center): only then is a displaced notice shown again (D-77).
    property bool popupShowing: false

    // A newer notification is now the one being presented.
    signal noticeShown()
    // A job row appeared (jobs share the model).
    signal jobArrived()
    // The presented notification was dropped; wasShowing says whether there was one, closePopup whether the popup
    // should close with it.
    signal dismissed(bool closePopup, bool wasShowing)
    // A click opened the notification's target; any popup should close.
    signal opened()
    // A click on a timer alert: the deck should open on the timer.
    signal timerAlertOpened()

    readonly property alias model: notifications
    // Bumped on any model change so bindings that read rows re-evaluate.
    property int revision: 0
    // Identity of the notification the island is presenting as a temporary activity. History alone must not keep it alive.
    property var activeNoticeId: null
    property bool clearing: false
    // D-77: the presented notice, the one displaced before it was seen (shown after it) and how many more were passed over.
    property var queue: NoticeQueue.initial()
    readonly property int moreCount: queue.more
    // A Low notification is never presented, so it is never an activity (D-38).
    readonly property bool activityActive: activityEnabled && noticeRowFor(activeNoticeId) >= 0 && Notif.kindShowsActivity(urgencyKind(noticeRowFor(activeNoticeId)))
    readonly property bool hasNotifications: count() > 0
    readonly property int unreadCount: notifications.unreadNotificationsCount
    // How long the presented notification stays up (D-33): the user's setting, shortened by the app's own timeout
    // (2 s floor) and at least 6 s when critical. One value drives both the popup timer and the lifetime timer.
    readonly property int durationMs: {
        const row = noticeRowFor(activeNoticeId);
        return NoticeDuration.effectiveDurationMs(
            rowValue(row, NotificationManager.Notifications.TimeoutRole, -1), popupDurationMs,
            rowValue(row, NotificationManager.Notifications.UrgencyRole, NotificationManager.Notifications.NormalUrgency));
    }

    function rowValue(row, role, fallbackValue) {
        if (revision < 0) // never true: reading it re-evaluates callers whenever the model changes
            return fallbackValue;

        if (row < 0 || notifications.count <= row)
            return fallbackValue;

        if (role === NotificationManager.Notifications.JobDetailsRole)
            return jobDetailsHolder.objectAt(row)?.jobDetails ?? fallbackValue;

        const value = notifications.data(notifications.index(row, 0), role);
        return value === undefined || value === null ? fallbackValue : value;
    }

    // The model read into plain arrays, for the pure row decisions in Notifications.js.
    function types() {
        const out = [];
        for (let i = 0; i < notifications.count; ++i)
            out.push(rowValue(i, NotificationManager.Notifications.TypeRole, NotificationManager.Notifications.NoType));

        return out;
    }

    function items() {
        const out = [];
        for (let i = 0; i < notifications.count; ++i) {
            out.push({
                "type": rowValue(i, NotificationManager.Notifications.TypeRole, NotificationManager.Notifications.NoType),
                "id": rowValue(i, NotificationManager.Notifications.IdRole, ""),
                "closable": rowValue(i, NotificationManager.Notifications.ClosableRole, true) ? true : false
            });
        }
        return out;
    }

    function firstRowOfType(type) {
        return Notif.firstRowOfType(types(), type);
    }

    // Row indexes of the notifications (not jobs), newest first; limit 0 means all.
    function rows(limit) {
        return Notif.rowsOfType(types(), NotificationManager.Notifications.NotificationType, limit);
    }

    function count() {
        return rows(0).length;
    }

    function appName(row) {
        return Notif.appName(rowValue(row, NotificationManager.Notifications.ApplicationNameRole, ""), rowValue(row, NotificationManager.Notifications.DesktopEntryRole, ""), fallbackAppName);
    }

    function title(row) {
        return Notif.title(rowValue(row, NotificationManager.Notifications.SummaryRole, ""), appName(row));
    }

    function body(row) {
        return TextUtils.truncate(TextUtils.plainText(rowValue(row, NotificationManager.Notifications.BodyRole, "")), bodyCharacters);
    }

    function appIcon(row) {
        return Notif.appIcon(rowValue(row, NotificationManager.Notifications.ApplicationIconNameRole, ""), rowValue(row, NotificationManager.Notifications.DesktopEntryRole, ""));
    }

    function mainIcon(row) {
        return Notif.mainIcon(rowValue(row, NotificationManager.Notifications.IconNameRole, ""), appIcon(row));
    }

    function mainImage(row) {
        return Notif.mainImage(rowValue(row, NotificationManager.Notifications.ImageRole, null), rowValue(row, NotificationManager.Notifications.UrlsRole, []));
    }

    function hasMainImage(row) {
        return Utils.hasVisualValue(mainImage(row));
    }

    // "low" | "normal" | "critical" (D-38), KDE's enum mapped explicitly.
    function urgencyKind(row) {
        return Notif.urgencyKind(rowValue(row, NotificationManager.Notifications.UrgencyRole, NotificationManager.Notifications.NormalUrgency), {
            "low": NotificationManager.Notifications.LowUrgency,
            "critical": NotificationManager.Notifications.CriticalUrgency
        });
    }

    function accent(row) {
        return Notif.accent(urgencyKind(row));
    }

    // Colour of the small urgency dot in the expanded notification. Visual only: priority uses urgency().
    function urgencyColor(row) {
        return Notif.urgencyColor(rowValue(row, NotificationManager.Notifications.UrgencyRole, NotificationManager.Notifications.NormalUrgency), {
            "low": NotificationManager.Notifications.LowUrgency,
            "critical": NotificationManager.Notifications.CriticalUrgency
        });
    }

    // Creation time (ms since epoch) of a notification row, 0 when unknown. Display only.
    function createdMs(row) {
        return Notif.createdMs(rowValue(row, NotificationManager.Notifications.CreatedRole, null));
    }

    function overflowCount(limit) {
        return Notif.overflow(count(), limit);
    }

    function noticeRowFor(id) {
        return Notif.rowOfId(items(), id, NotificationManager.Notifications.NotificationType);
    }

    // The row being presented, else the newest notification, else -1.
    function latestRow() {
        return Notif.latestRow(noticeRowFor(activeNoticeId), rows(1));
    }

    function isFresh(row) {
        return Notif.isFresh(rowValue(row, NotificationManager.Notifications.CreatedRole, null), Date.now(), clearing);
    }

    // A newer notification arrived: it is presented unless a Critical one is still showing (D-77), and the one it displaces
    // waits for a second showing if it was not seen yet.
    function noticeArrived(row) {
        if (row === undefined || row < 0)
            return ;
        // A Low notification lands in the list only: it neither shows a popup nor replaces the one being presented.
        const kind = urgencyKind(row);
        if (!Notif.kindShowsActivity(kind))
            return ;
        const id = rowValue(row, NotificationManager.Notifications.IdRole, null);
        if (id === null)
            return ;
        const result = NoticeQueue.arrive(queue, { "id": id, "critical": kind === "critical", "nowMs": Date.now() });
        queue = result.state;
        if (result.present)
            present(id);
    }

    function present(id) {
        activeNoticeId = id;
        lifetimeTimer.restart();
        noticeShown();
    }

    // Whether the notice parked in the slot can still be shown: still in the list, not dismissed in Plasma, still an
    // activity, not held back by Do Not Disturb now, and the island still shows a pop-in (not the deck).
    function slotShowable() {
        const row = queue.slotId === null ? -1 : noticeRowFor(queue.slotId);
        if (row < 0 || !popupShowing || rowValue(row, NotificationManager.Notifications.DismissedRole, false) === true)
            return false;
        const kind = urgencyKind(row);
        return Notif.kindShowsActivity(kind) && (kind === "critical" || !NotificationManager.Server.inhibited);
    }

    // The presented notice ended: show the displaced one if it is still worth it, else drop the activity.
    function advance(closePopup) {
        const result = NoticeQueue.advance(queue, { "slotValid": slotShowable(), "nowMs": Date.now() });
        queue = result.state;
        if (result.present)
            present(queue.presentedId);
        else
            dismissNotice(closePopup);
    }

    // The pop-in's cross: the same action as the Control Center's, then the next one shows (or the island closes).
    function dismissRow(row) {
        if (row < 0 || !rowValue(row, NotificationManager.Notifications.ClosableRole, true))
            return ;
        notifications.close(notifications.index(row, 0));
    }

    // Drop the notification activity without touching media, jobs or history.
    function dismissNotice(closePopup) {
        queue = NoticeQueue.reset();
        lifetimeTimer.stop();
        const wasShowing = activeNoticeId !== null;
        activeNoticeId = null;
        dismissed(closePopup, wasShowing);
    }

    // Called after the model changes: if the presented notification was removed (single dismissal, Clear All, expiry),
    // dismiss its activity.
    function syncNotice() {
        if (activeNoticeId !== null && noticeRowFor(activeNoticeId) < 0)
            advance(true);
    }

    // Asked when rows arrive, never from openTarget: that runs inside bindings, and the answer writes desktopEntryInfo.
    function lookUpEntries(first, last) {
        const entries = [];
        for (let row = first; row <= last; ++row)
            entries.push(TextUtils.cleanText(rowValue(row, NotificationManager.Notifications.DesktopEntryRole, "")));
        Notif.entriesToLookUp(entries, launcher.desktopEntryInfo).forEach(entry => launcher.lookupDesktopEntry(entry));
    }

    // What a click on this notification would do (D-31). "none" rows are not clickable.
    function openTarget(row) {
        const entry = TextUtils.cleanText(rowValue(row, NotificationManager.Notifications.DesktopEntryRole, ""));
        const info = entry.length > 0 ? launcher.desktopEntryInfo[entry] : undefined;
        return NotificationOpen.resolve(Notif.openInput(entry, rowValue(row, NotificationManager.Notifications.ExpiredRole, false), rowValue(row, NotificationManager.Notifications.HasDefaultActionRole, false), rowValue(row, NotificationManager.Notifications.UrlsRole, []), info));
    }

    function clickable(row) {
        return isTimerAlert(row) || openTarget(row).kind !== "none";
    }

    function isTimerAlert(row) {
        return timers !== null && timers.isAlert(rowValue(row, NotificationManager.Notifications.IdRole, null));
    }

    // The alert's Start button: starts the next phase and clears the alert.
    function startTimerAlert(row) {
        const id = rowValue(row, NotificationManager.Notifications.IdRole, null);
        if (timers === null || !timers.isAlert(id))
            return ;
        timers.startFromAlert(id);
        notifications.close(notifications.index(row, 0));
    }

    // Plasma has already held this notification back (Do Not Disturb, D-64): no pop-in, except a Critical one.
    function popInAllowed(row) {
        return Notif.popInAllowed(urgencyKind(row), rowValue(row, NotificationManager.Notifications.WasAddedDuringInhibitionRole, false) === true);
    }

    // Click handlers pass a row index; resolve it to the notification id right away.
    function open(row) {
        return openById(rowValue(row, NotificationManager.Notifications.IdRole, null));
    }

    // The row is looked up by id at click time, so a model change since render can't retarget the click.
    function openById(id) {
        const row = noticeRowFor(id);
        if (row < 0)
            return false;

        if (isTimerAlert(row)) {
            queue = NoticeQueue.reset();
            notifications.close(notifications.index(row, 0));
            timerAlertOpened();
            opened();
            return true;
        }

        const target = openTarget(row);
        if (target.kind === "none")
            return false;

        queue = NoticeQueue.reset();
        const idx = notifications.index(row, 0);
        const plan = Notif.openPlan(target.kind, rowValue(row, NotificationManager.Notifications.ClosableRole, true) ? true : false);
        if (plan.invokeAction)
            notifications.invokeDefaultAction(idx, NotificationManager.Notifications.Close);
        if (plan.openUrl)
            Qt.openUrlExternally(target.target);
        if (plan.launchApp)
            launcher.launch(target.target);
        if (plan.close)
            notifications.close(idx);
        // The model change also dismisses the activity; this covers the Control Center.
        opened();
        return true;
    }

    // D-43: inline reply.
    function replyInfo(row) {
        const R = NotificationManager.Notifications;
        return {
            "has": rowValue(row, R.HasReplyActionRole, false) === true,
            "placeholder": rowValue(row, R.ReplyPlaceholderTextRole, ""),
            "submitIcon": rowValue(row, R.ReplySubmitButtonIconNameRole, "")
        };
    }

    function canReply(id) {
        const row = noticeRowFor(id);
        return row >= 0 && replyInfo(row).has;
    }

    // Looked up by id at send time, so a model change since render can't retarget the reply.
    function replyById(id, text) {
        const row = noticeRowFor(id);
        if (row < 0 || !replyInfo(row).has)
            return false;

        notifications.reply(notifications.index(row, 0), text, NotificationManager.Notifications.Close);
        return true;
    }

    // Close every closable notification currently in the model window. Returns how many were closed.
    function closeRows() {
        const rowsToClose = Notif.closableRows(items(), NotificationManager.Notifications.NotificationType);
        for (let i = 0; i < rowsToClose.length; ++i)
            notifications.close(notifications.index(rowsToClose[i], 0));

        if (rowsToClose.length === 0)
            clearing = false;
        return rowsToClose.length;
    }

    // Clear All: the model exposes a limited window of history, so keep closing until nothing closable is left, then
    // drop the island activity.
    function clearAll() {
        clearing = true;
        guardTimer.restart();
        closeRows();
        dismissNotice(true);
    }

    // The Job object must reach QML through a model role: returned from data() it gets JavaScript ownership and the
    // garbage collector deletes it while Plasma still uses it (plasmashell crash, D-50).
    Instantiator {
        id: jobDetailsHolder

        model: notifications

        // Delegates are created after rowsInserted, so readers must re-evaluate once they exist.
        onObjectAdded: service.revision++
        onObjectRemoved: service.revision++

        delegate: QtObject {
            required property var jobDetails
        }
    }

    NotificationManager.Notifications {
        id: notifications

        limit: 8
        showNotifications: true
        showJobs: true
        // Keep Plasma popup history visible in Kove after the system popup times out or is hidden. Closing it
        // here still calls close().
        showExpired: true
        showDismissed: true
        sortMode: NotificationManager.Notifications.SortByDate
        sortOrder: Qt.DescendingOrder
        groupMode: NotificationManager.Notifications.GroupDisabled
    }

    Connections {
        function onRowsInserted(parent, first, last) {
            service.revision++;
            service.lookUpEntries(first, last);
            let freshNoticeRow = -1;
            let hasInsertedJob = false;
            for (let row = first; row <= last; ++row) {
                const type = service.rowValue(row, NotificationManager.Notifications.TypeRole, NotificationManager.Notifications.NoType);
                if (type === NotificationManager.Notifications.JobType)
                    hasInsertedJob = true;
                else if (type === NotificationManager.Notifications.NotificationType && freshNoticeRow < 0 && service.isFresh(row) && Notif.kindShowsActivity(service.urgencyKind(row)) && service.popInAllowed(row))
                    freshNoticeRow = row;
            }
            if (hasInsertedJob)
                service.jobArrived();
            else if (freshNoticeRow >= 0)
                service.noticeArrived(freshNoticeRow);
        }

        function onRowsRemoved(parent, first, last) {
            service.revision++;
            service.syncNotice();
            if (service.clearing)
                Qt.callLater(service.closeRows);
        }

        function onDataChanged(topLeft, bottomRight, roles) {
            service.revision++;
            service.syncNotice();
        }

        function onModelReset() {
            service.revision++;
            service.lookUpEntries(0, service.count() - 1);
            service.syncNotice();
        }

        // Unread-count growth is deliberately not an arrival: Plasma marks a notification unread when its own popup
        // expires, which would re-show an already presented notification. Arrivals come from onRowsInserted.
        target: notifications
    }

    // Safety net so a Clear All can never leave arrivals suppressed.
    Timer {
        id: guardTimer

        interval: 700
        repeat: false
        onTriggered: service.clearing = false
    }

    PausableTimer {
        id: lifetimeTimer

        duration: service.durationMs
        hold: service.holdLifetime
        onTriggered: service.advance(service.popupTimerRunning)
    }

    // Rows already in the history when the widget starts.
    Component.onCompleted: Qt.callLater(() => service.lookUpEntries(0, service.count() - 1))
}
