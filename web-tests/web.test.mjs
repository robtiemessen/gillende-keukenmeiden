// Dezelfde afspraken als in GillendeKeukenmeidenTests.swift, voor de webversie. Draaien: npm test
import test from 'node:test';
import assert from 'node:assert/strict';
import { Show, SOORTEN, HOOGTE, MAX_STUKS, volgendNieuwjaar } from '../web/js/show.mjs';
import { gil, vuurwerk, vast, RATE } from '../web/js/synth.mjs';

const loop = (s, sec, f = () => {}) => { for (let i = 0; i < sec * 60; i++) { s.step(1 / 60); f(); } };

test('een meid gilt één keer, blijft in beeld en laat rommel achter', () => {
  for (let seed = 1; seed <= 30; seed++) {
    const s = new Show(seed), ev = [];
    s.onEvent = e => ev.push(e.type);
    s.light('meid', 200, 200);
    loop(s, 14, () => s.pieces.forEach(p => assert.ok(p.x >= 0 && p.x <= s.width && p.y >= 0 && p.y <= HOOGTE)));
    assert.equal(s.pieces.length, 0);
    assert.equal(ev.filter(e => e === 'ignite').length, 1);
    assert.equal(ev.filter(e => e === 'pop').length, 1);
    assert.ok(s.litter.length > 0); assert.equal(s.caps.length, 1);
  }
});
test('vasthouden gilt langer', () => {
  const s = new Show(1); s.light('meid', 100, 580); s.light('meid', 100, 580, 2);
  assert.ok(s.pieces[1].burn > s.pieces[0].burn + 2);
});
test('koor heeft vijf stemmen en het maximum geldt', () => {
  const s = new Show(1); s.light('koor', 200, 580);
  assert.equal(new Set(s.pieces.map(p => p.pitch)).size, 5);
  for (let i = 0; i < 20; i++) s.light('koor', 200, 580);
  assert.equal(s.pieces.length, MAX_STUKS);
});
test('vegen maakt de straat schoon', () => {
  const s = new Show(2); SOORTEN.forEach(k => s.light(k.id, 200, 580));
  loop(s, 15); assert.ok(s.litter.length > 0);
  s.sweep(); loop(s, 5); assert.equal(s.litter.length + s.caps.length, 0);
});
test('aftellen geeft feest met twaalf slagen', () => {
  const s = new Show(3), n = {}; s.onEvent = e => { n[e.type] = (n[e.type] ?? 0) + 1; };
  s.toggleMidnight(); loop(s, 40);
  assert.equal(n.tick, 10); assert.equal(n.bell, 12); assert.ok(s.fired > 15); assert.equal(s.pieces.length, 0);
});
test('jaarwisseling in Nederlandse tijd', () => {
  assert.equal(volgendNieuwjaar(Date.parse('2026-12-26T12:00:00Z')), Date.parse('2026-12-31T23:00:00Z'));
  assert.equal(volgendNieuwjaar(Date.parse('2026-12-31T23:00:01Z')), Date.parse('2027-12-31T23:00:00Z'));
});
test('de gil volgt de meting aan een echte keukenmeid', () => {
  const s = gil(1.2, 1, 1);
  for (const [t, hz] of [[0.05, 4000], [0.29, 3492], [0.53, 3398], [0.85, 3258], [1.09, 3164]]) {
    const n = 1764, a = Math.floor(t * RATE) - n / 2; let c = 0;
    for (let i = a; i < a + n; i++) if (s[i] < 0 && s[i + 1] >= 0) c++;
    assert.ok(Math.abs(c / (n / RATE) - hz) <= hz * 0.025, `op ${t} s`);
  }
});
test('alle klanken zijn hoorbaar en oversturen niet', () => {
  for (const s of [...SOORTEN.map(k => vuurwerk(k.id, 2, 1, 1)), ...Object.values(vast())]) {
    assert.ok(s.every(v => Number.isFinite(v) && Math.abs(v) <= 1));
    assert.ok(s.some(v => Math.abs(v) > 0.1));
  }
});
