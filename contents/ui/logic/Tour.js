.pragma library

// The welcome tour (D-69): which version of it is current, when it shows and how its stepper moves. Pure functions.
// The page's words live in Strings.qml; the ids here are only their keys.

// Bump when the tour gains something a returning user should see; Done and Skip store this number.
const VERSION = 2;
// Each step with the version that introduced it (D-76): a user who finished version N sees only the steps with since > N.
const STEPS = ["island", "live", "notifications", "deck", "customize", "gestures"];
const SINCE = { "island": 1, "live": 1, "notifications": 2, "deck": 1, "customize": 1, "gestures": 1 };
// Theme symbolic names to try per step, in order (D-26); the last one is a Breeze name, so nothing renders blank.
const ICONS = {
    "island": ["weather-few-clouds-symbolic", "clock-symbolic", "window-symbolic"],
    "live": ["notifications-symbolic", "media-playback-start-symbolic"],
    "notifications": ["notification-active-symbolic", "dialog-information-symbolic"],
    "deck": ["view-grid-symbolic", "window-symbolic"],
    "customize": ["document-edit-symbolic", "edit-symbolic"],
    "gestures": ["input-mouse-symbolic", "configure-symbolic"]
};

function version() {
    return VERSION;
}

// Every step, in order.
function steps() {
    return STEPS.slice();
}

function count() {
    return STEPS.length;
}

// A missing or odd stored value counts as 0.
function storedOf(input) {
    return Number.isInteger(input) && input > 0 ? input : 0;
}

// The steps a user whose stored version is `stored` still has to see.
function visibleSteps(stored) {
    const from = storedOf(stored);
    return STEPS.filter(id => SINCE[id] > from);
}

// The tour shows while the stored number is below the current version.
function shouldShow(input) {
    const current = Number.isInteger(input.version) ? input.version : VERSION;
    return storedOf(input.tourVersion) < current;
}

// The step functions work on the visible list; with `stored` left out that is the whole tour.
function clamp(step, stored) {
    const last = Math.max(0, visibleSteps(stored).length - 1);
    return Math.max(0, Math.min(last, Number.isInteger(step) ? step : 0));
}

function next(step, stored) {
    return clamp(clamp(step, stored) + 1, stored);
}

function back(step, stored) {
    return clamp(clamp(step, stored) - 1, stored);
}

// What the footer shows for a step: the counter's two numbers, which buttons exist and what the primary one does. A list with
// nothing left (a stored version at or above the current one, when the tour is not shown) falls back to the last step alone.
function view(step, stored) {
    const list = visibleSteps(stored);
    const ids = list.length > 0 ? list : [STEPS[STEPS.length - 1]];
    const s = Math.max(0, Math.min(ids.length - 1, Number.isInteger(step) ? step : 0));
    return {
        "id": ids[s],
        "icons": ICONS[ids[s]].slice(),
        "n": s + 1,
        "total": ids.length,
        "canBack": s > 0,
        "primary": s === ids.length - 1 ? "done" : "next"
    };
}
