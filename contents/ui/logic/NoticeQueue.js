.pragma library

// Which notice the island presents when several arrive close together (D-77, amending D-38 and D-33). Pure functions on a
// plain state object: the newest notice still wins and a Critical one pre-empts, but a notice displaced before it was
// seen gets one re-show afterwards; older unseen ones only count. The service reads the model and runs the timers.

// A presented notice counts as seen once it has been on screen this long (ms).
const SEEN_MS = 1500;

function initial() {
    return { "presentedId": null, "presentedCritical": false, "shownAt": 0, "slotId": null, "slotCritical": false, "more": 0 };
}

function copy(state) {
    return { "presentedId": state.presentedId, "presentedCritical": state.presentedCritical, "shownAt": state.shownAt, "slotId": state.slotId, "slotCritical": state.slotCritical, "more": state.more };
}

function seenMs() {
    return SEEN_MS;
}

// The one slot keeps the most recently parked notice; the one it replaces is only counted.
function park(state, id, critical) {
    if (state.slotId !== null && state.slotId !== id)
        state.more += 1;
    state.slotId = id;
    state.slotCritical = critical;
}

function present(state, id, critical, nowMs) {
    state.presentedId = id;
    state.presentedCritical = critical;
    state.shownAt = nowMs;
}

// A notice that shows an activity arrived. ev: { id, critical, nowMs }. Returns { state, present }: present is true when the
// arrival is now the presented notice, false when it waits behind a Critical that is still showing.
function arrive(state, ev) {
    const next = copy(state);
    if (ev.id === null || ev.id === undefined || ev.id === next.presentedId || ev.id === next.slotId)
        return { "state": next, "present": false };

    if (next.presentedId === null) {
        present(next, ev.id, ev.critical, ev.nowMs);
        return { "state": next, "present": true };
    }
    // A Normal never cuts a showing Critical short.
    if (next.presentedCritical && !ev.critical) {
        park(next, ev.id, ev.critical);
        return { "state": next, "present": false };
    }
    if (ev.nowMs - next.shownAt < SEEN_MS)
        park(next, next.presentedId, next.presentedCritical);

    present(next, ev.id, ev.critical, ev.nowMs);
    return { "state": next, "present": true };
}

// The presented notice ended (its time ran out, it was dismissed or it left the model). ev: { slotValid, nowMs }, where
// slotValid is the service's check that the parked notice can still be shown. Returns { state, present }.
function advance(state, ev) {
    if (state.slotId !== null && ev.slotValid === true) {
        const next = copy(state);
        const id = next.slotId;
        const critical = next.slotCritical;
        next.slotId = null;
        next.slotCritical = false;
        present(next, id, critical, ev.nowMs);
        return { "state": next, "present": true };
    }
    return { "state": initial(), "present": false };
}

function reset() {
    return initial();
}
