.pragma library

// D-78: closed-island scroll turns wheel deltas into whole volume steps (120 units = one mouse notch).
var NOTCH = 120;
var IDLE_MS = 400;

function fresh() {
    return { rest: 0, at: 0 };
}

// Returns { state, steps }; steps is a signed whole number (0 while the delta is still building up).
function feed(state, dy, now) {
    if (!dy)
        return { state: state, steps: 0 };
    var rest = state.rest;
    // A pause or a reversal drops the leftover so a stale half-notch never fires the wrong way.
    if (now - state.at > IDLE_MS || (rest !== 0 && (rest > 0) !== (dy > 0)))
        rest = 0;
    rest += dy;
    var steps = Math.trunc(rest / NOTCH) + 0; // + 0 turns -0 into 0
    return { state: { rest: rest - steps * NOTCH, at: now }, steps: steps };
}
