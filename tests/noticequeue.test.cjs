const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load, j } = require('./logic-loader.cjs');
const Q = load('NoticeQueue.js');

const arrive = (state, id, critical, nowMs) => Q.arrive(state, { id, critical, nowMs });

test('a first arrival is presented', () => {
    const r = arrive(Q.initial(), 1, false, 1000);
    assert.equal(r.present, true);
    assert.equal(r.state.presentedId, 1);
    assert.equal(r.state.slotId, null);
    assert.equal(r.state.more, 0);
});

test('Normal then Critical 86 ms apart: the Critical shows, the Normal waits in the slot', () => {
    let s = arrive(Q.initial(), 15, false, 1000).state;
    const r = arrive(s, 16, true, 1086);
    assert.equal(r.present, true);
    assert.equal(r.state.presentedId, 16);
    assert.equal(r.state.slotId, 15);
    assert.equal(r.state.more, 0);
    const end = Q.advance(r.state, { slotValid: true, nowMs: 7000 });
    assert.equal(end.present, true);
    assert.equal(end.state.presentedId, 15);
    assert.equal(end.state.slotId, null);
});

test('Critical then Normal: the Normal never cuts the Critical short and shows after it', () => {
    let s = arrive(Q.initial(), 1, true, 1000).state;
    const r = arrive(s, 2, false, 1100);
    assert.equal(r.present, false);
    assert.equal(r.state.presentedId, 1);
    assert.equal(r.state.slotId, 2);
    const late = arrive(s, 2, false, 9000);
    assert.equal(late.present, false, 'even a seen Critical is not cut short by a Normal');
    const end = Q.advance(r.state, { slotValid: true, nowMs: 7000 });
    assert.equal(end.state.presentedId, 2);
});

test('a burst of four within a second: newest presented, most recent displaced in the slot, +2', () => {
    let s = Q.initial();
    for (const [id, t] of [[1, 0], [2, 200], [3, 400], [4, 600]])
        s = arrive(s, id, false, t).state;
    assert.equal(s.presentedId, 4);
    assert.equal(s.slotId, 3);
    assert.equal(s.more, 2);
    const end = Q.advance(s, { slotValid: true, nowMs: 5000 });
    assert.equal(end.state.presentedId, 3);
    assert.equal(end.state.more, 2);
    const done = Q.advance(end.state, { slotValid: true, nowMs: 9000 });
    assert.equal(done.present, false);
    assert.deepEqual(j(done.state), j(Q.initial()));
});

test('the seen threshold: just under it the displaced notice is kept, at it it is not', () => {
    assert.equal(Q.seenMs(), 1500);
    const under = arrive(arrive(Q.initial(), 1, false, 0).state, 2, false, 1499).state;
    assert.equal(under.slotId, 1);
    const at = arrive(arrive(Q.initial(), 1, false, 0).state, 2, false, 1500).state;
    assert.equal(at.slotId, null);
    assert.equal(at.presentedId, 2);
    assert.equal(at.more, 0);
});

test('a seen notice that is displaced is not re-shown', () => {
    const s = arrive(arrive(Q.initial(), 1, false, 0).state, 2, true, 4000).state;
    assert.equal(s.presentedId, 2);
    assert.equal(s.slotId, null);
});

test('with an empty slot or an invalid slot the queue resets and nothing is presented', () => {
    const s = arrive(arrive(Q.initial(), 1, false, 0).state, 2, false, 100).state;
    const invalid = Q.advance(s, { slotValid: false, nowMs: 5000 });
    assert.equal(invalid.present, false);
    assert.deepEqual(j(invalid.state), j(Q.initial()));
    const empty = Q.advance(arrive(Q.initial(), 1, false, 0).state, { slotValid: true, nowMs: 5000 });
    assert.equal(empty.present, false);
    assert.deepEqual(j(empty.state), j(Q.initial()));
});

test('arrivals are idempotent: the same id twice changes nothing', () => {
    const a = arrive(Q.initial(), 1, false, 0).state;
    const again = arrive(a, 1, false, 50);
    assert.equal(again.present, false);
    assert.deepEqual(j(again.state), j(a));
    const b = arrive(a, 2, false, 100).state;
    const parkedAgain = arrive(b, 1, false, 150);
    assert.equal(parkedAgain.present, false);
    assert.deepEqual(j(parkedAgain.state), j(b));
});

test('junk ids are ignored and the input state is never mutated', () => {
    const a = arrive(Q.initial(), 1, false, 0).state;
    const snapshot = JSON.stringify(a);
    for (const bad of [null, undefined])
        assert.equal(arrive(a, bad, false, 10).present, false);
    arrive(a, 2, true, 20);
    Q.advance(a, { slotValid: true, nowMs: 30 });
    assert.equal(JSON.stringify(a), snapshot);
});

test('reset drops everything', () => {
    assert.deepEqual(j(Q.reset()), j(Q.initial()));
});

test('Critical after a slot Normal: the newest Critical presents and the older unseen one is counted', () => {
    let s = arrive(Q.initial(), 1, true, 0).state;
    s = arrive(s, 2, false, 100).state;
    s = arrive(s, 3, true, 200).state;
    assert.equal(s.presentedId, 3);
    assert.equal(s.slotId, 1);
    assert.equal(s.more, 1);
});
