const assert = require('node:assert/strict');
const { test } = require('node:test');
const { load, j } = require('./logic-loader.cjs');
const T = load('Tour.js');

test('the tour shows while the stored version is below the current one', () => {
    assert.equal(T.shouldShow({ tourVersion: 0 }), true);
    assert.equal(T.shouldShow({ tourVersion: T.version() }), false);
    assert.equal(T.shouldShow({ tourVersion: T.version() + 3 }), false);
});

test('a later release shows the tour again only to users below it', () => {
    assert.equal(T.shouldShow({ tourVersion: 1, version: 3 }), true);
    assert.equal(T.shouldShow({ tourVersion: 3, version: 3 }), false);
});

test('version 2: a user who finished version 1 sees the tour again, one who finished 2 does not', () => {
    assert.equal(T.version(), 2);
    assert.equal(T.shouldShow({ tourVersion: 1 }), true);
    assert.equal(T.shouldShow({ tourVersion: 2 }), false);
});

test('a missing or odd stored value counts as never shown', () => {
    for (const bad of [undefined, null, 'x', 1.5, NaN, -1])
        assert.equal(T.shouldShow({ tourVersion: bad }), true, String(bad));
});

test('six steps in the agreed order, notifications third', () => {
    assert.deepEqual(j(T.steps()), ['island', 'live', 'notifications', 'deck', 'customize', 'gestures']);
    assert.equal(T.count(), 6);
});

test('a user sees the steps added after the version they finished', () => {
    assert.deepEqual(j(T.visibleSteps(0)), j(T.steps()));
    assert.deepEqual(j(T.visibleSteps(1)), ['notifications']);
    assert.deepEqual(j(T.visibleSteps(2)), []);
    assert.deepEqual(j(T.visibleSteps(9)), []);
    for (const bad of [undefined, null, 'x', 1.5, NaN, -1])
        assert.deepEqual(j(T.visibleSteps(bad)), j(T.steps()), String(bad));
});

test('navigation stops at both ends and ignores junk', () => {
    assert.equal(T.back(0), 0);
    assert.equal(T.next(5), 5);
    assert.equal(T.next(0), 1);
    assert.equal(T.back(3), 2);
    assert.equal(T.next(undefined), 1);
    assert.equal(T.clamp(99), 5);
    assert.equal(T.clamp(-5), 0);
});

test('navigation works on the visible list: a user at version 1 has one step', () => {
    assert.equal(T.next(0, 1), 0);
    assert.equal(T.back(0, 1), 0);
    assert.equal(T.clamp(4, 1), 0);
    assert.equal(T.next(0, 0), 1);
    assert.equal(T.next(5, 0), 5);
});

test('the footer view: counter, Back only after the first step, Done on the last', () => {
    assert.deepEqual(j(T.view(0)), { id: 'island', icons: ['weather-few-clouds-symbolic', 'clock-symbolic', 'window-symbolic'], n: 1, total: 6, canBack: false, primary: 'next' });
    assert.deepEqual(j(T.view(1)), { id: 'live', icons: ['notifications-symbolic', 'media-playback-start-symbolic'], n: 2, total: 6, canBack: true, primary: 'next' });
    assert.deepEqual(j(T.view(2)), { id: 'notifications', icons: ['notification-active-symbolic', 'dialog-information-symbolic'], n: 3, total: 6, canBack: true, primary: 'next' });
    assert.deepEqual(j(T.view(5)), { id: 'gestures', icons: ['input-mouse-symbolic', 'configure-symbolic'], n: 6, total: 6, canBack: true, primary: 'done' });
});

test('the footer view for a user who only has the new step: 1 of 1, no Back, Done', () => {
    const v = j(T.view(0, 1));
    assert.equal(v.id, 'notifications');
    assert.equal(v.n, 1);
    assert.equal(v.total, 1);
    assert.equal(v.canBack, false);
    assert.equal(v.primary, 'done');
    assert.equal(j(T.view(7, 1)).n, 1);
});

test('a stored version with nothing left still yields a safe single-step view', () => {
    const v = j(T.view(0, 2));
    assert.equal(v.total, 1);
    assert.equal(v.primary, 'done');
    assert.ok(v.icons.length >= 2);
});

test('the notifications card does not reuse the live card icons', () => {
    const live = j(T.view(1).icons);
    const notes = j(T.view(2).icons);
    assert.ok(notes.every(n => !live.includes(n)));
});

test('every step has an icon chain that ends on a Breeze name', () => {
    const breezeLast = ['window-symbolic', 'media-playback-start-symbolic', 'dialog-information-symbolic', 'edit-symbolic', 'configure-symbolic'];
    for (const id of T.steps()) {
        const icons = j(T.view(T.steps().indexOf(id)).icons);
        assert.ok(icons.length >= 2, id);
        assert.ok(breezeLast.includes(icons.at(-1)), id);
        assert.ok(icons.every(n => n.endsWith('-symbolic')), id);
    }
});
