const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const { test } = require('node:test');

// Run the same Qt JavaScript helper without requiring a Plasma session.
const source = fs.readFileSync(path.join(__dirname, '../contents/ui/logic/TextUtils.js'), 'utf8');
const text = vm.createContext({});
vm.runInContext(source.replace(/^\.pragma library\s*/, ''), text);

test('cleanText strips markup and decodes entities', () => {
    assert.equal(text.cleanText('<b>Tom &amp; Jerry</b>'), 'Tom & Jerry');
    assert.equal(text.cleanText('&lt;hello&gt;'), '<hello>');
    assert.equal(text.cleanText('&#39;quoted&#39;'), "'quoted'");
    assert.equal(text.cleanText('&#x27;quoted&#x27;'), "'quoted'");
    assert.equal(text.cleanText('a&nbsp;&nbsp;b'), 'a b');
});

test('plainText preserves paragraphs and list items', () => {
    assert.equal(text.plainText('One<br>Two'), 'One\nTwo');
    assert.equal(text.plainText('<p>One</p><p>Two</p>'), 'One\nTwo');
    assert.equal(text.plainText('<ul><li>One</li><li>Two</li></ul>'), '• One\n• Two');
    assert.equal(text.plainText('Line 1\n\n\n\nLine 2'), 'Line 1\n\nLine 2');
});

test('cleanText collapses whitespace and malformed entities stay readable', () => {
    assert.equal(text.cleanText('  a \n\t b  '), 'a b');
    assert.equal(text.cleanText('a &#x110000; b'), 'a \uFFFD b');
    assert.equal(text.cleanText('&amp;lt;'), '&lt;');
});

test('truncate is safe for emoji and accented text', () => {
    assert.equal(text.truncate('😀😀😀😀😀😀', 5), '😀😀😀😀…');
    assert.equal(text.truncate('😀😀', 10), '😀😀');
    assert.equal(text.truncate('hello world', 8), 'hello w…');
    assert.equal(text.truncate('hello', 1), '…');
    assert.equal(text.truncate('hello', 0), '…');
});

test('clip bounds the input and never splits a surrogate pair', () => {
    assert.equal(text.clip('hello', 10), 'hello');
    assert.equal(text.clip('hello', 3), 'hel');
    assert.equal(text.clip('a😀b', 2), 'a');
    assert.equal(text.clip('a😀b', 3), 'a😀');
});

// Each of these made one of plainText's tag regexes quadratic when there is no closing ">" (D-71).
const adversarial = {
    '<': n => '<'.repeat(n),
    '<li ': n => '<li '.repeat(n / 4),
    '<br ': n => '<br '.repeat(n / 4),
    '</p ': n => '</p '.repeat(n / 4),
    '<div ': n => '<div '.repeat(n / 5),
    '&#x': n => '&#x'.repeat(n / 3),
};

test('plainText and cleanText stay fast on 100k of unterminated markup', () => {
    for (const [name, make] of Object.entries(adversarial)) {
        const input = make(100000);
        for (const fn of [text.plainText, text.cleanText]) {
            const started = Date.now();
            const out = fn(input);
            assert.ok(Date.now() - started < 500, `${name} took ${Date.now() - started} ms`);
            assert.ok(out.length <= vm.runInContext('MAX_INPUT', text), name);
        }
    }
});

test('plainText caps its input and keeps the text before the cap', () => {
    const max = vm.runInContext('MAX_INPUT', text);
    assert.equal(text.plainText('a'.repeat(max + 500)).length, max);
    assert.equal(text.plainText('<b>hi</b> there'), 'hi there');
    assert.equal(text.plainText('x<y and z>w'), 'xw');
});
