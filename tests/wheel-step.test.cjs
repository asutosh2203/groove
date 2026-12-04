const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load, j } = require('./logic-loader.cjs');
const W = load('WheelStep.js');

function run(events) {
    let s = W.fresh();
    return events.map(([dy, t]) => {
        const r = W.feed(s, dy, t);
        s = r.state;
        return r.steps;
    });
}

test('a mouse notch is one step, either way', () => {
    assert.deepEqual(run([[120, 0], [-120, 1000]]), [1, -1]);
});

test('a horizontal-only event does nothing and keeps the state', () => {
    const s = j(W.feed(W.fresh(), 0, 5));
    assert.equal(s.steps, 0);
    assert.deepEqual(j(s.state), j(W.fresh()));
});

test('a touchpad trickle steps once per notch of total travel', () => {
    const ev = Array.from({ length: 24 }, (_, i) => [10, i * 10]);
    const steps = run(ev);
    assert.equal(steps.reduce((a, b) => a + b, 0), 2);
    assert.equal(steps.filter((n) => n).length, 2);
});

test('the remainder carries to the next event', () => {
    assert.deepEqual(run([[100, 0], [100, 10]]), [0, 1]);
    assert.equal(W.feed(W.feed(W.fresh(), 100, 0).state, 100, 10).state.rest, 80);
});

test('a reversal drops the leftover', () => {
    assert.deepEqual(run([[100, 0], [-30, 10], [-100, 20]]), [0, 0, -1]);
});

test('a pause drops the leftover', () => {
    assert.deepEqual(run([[100, 0], [100, 2000]]), [0, 0]);
});

test('a big fast flick gives several steps', () => {
    assert.deepEqual(run([[360, 0]]), [3]);
});

test('run calls step once per whole step, in its direction', () => {
    const calls = [];
    const s = W.run(W.fresh(), -250, 0, (up) => calls.push(up));
    assert.deepEqual(calls, [false, false]);
    assert.equal(s.rest, -10);
});
