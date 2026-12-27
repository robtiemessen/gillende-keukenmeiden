// Tekeningen van het vuurwerk, rond (0,0), punt omhoog. Overgezet uit Render/FireworkArt.swift.
import { V, veelhoek } from './pen.mjs';
const { sin, cos, PI } = Math, HOUT = '#C98B4B', LONT = '#7B6A55', HAAR = '#E59A2C';

export function meid(c0, stemming, t, bep = false) {
  const w = bep ? 21 : 15, gilt = stemming === 'gillend', bang = stemming === 'zenuwachtig';
  const c = c0.op(gilt ? sin(t * 60) * 1.2 : bang ? sin(t * 45) * 0.7 : 0, 0);
  c.streep([[0, 28], [7, 34], [2, 40]], LONT, 2.5);
  const zwaai = gilt ? sin(t * 34) * 13 : bang ? sin(t * 20) * 3 : 0;
  for (const s of [-1, 1]) {   // armen
    const hx = s * (w + 15), hy = !gilt && !bang ? 18 : -10 + s * zwaai;
    for (const [k, b] of [[V.inkt, 9], [V.blauw, 5]]) c.streep([[s * (w - 2), 7], [s * (w + 11), 9], [hx, hy]], k, b);
    if (s > 0) {   // pollepel
      c.streep([[hx, hy + 7], [hx + 5, hy - 16]], V.inkt, 6); c.streep([[hx, hy + 7], [hx + 5, hy - 16]], HOUT, 3);
      c.rond(hx + 6, hy - 19, 5, 6, HOUT, 2);
    }
    c.rond(hx, hy, 4.5, 4.5, V.huid, 2);
  }
  // huls: jurk met schort
  c.blok(-w, -26, w * 2, 54, V.blauw, 6);
  c.blok(w - 6, 2, 4.5, 23, V.inkt, 0, 0, 0.22);
  c.vorm(g => { g.moveTo(4 - w, 5); g.lineTo(w - 4, 5); g.lineTo(w - 3, 23); g.quadraticCurveTo(0, 30, 3 - w, 23); g.closePath(); }, V.wit, 1.8);
  c.blok(-5, 12, 10, 7, V.wit, 2, 1.5);
  // gezicht
  c.blok(-w, -26, w * 2, 31, V.huid, 7);
  const rood = '#F2704F', ex = bep ? 8 : 6;
  c.rond(5 - w, -7, 3.6, 2.8, rood, 0); c.rond(w - 5, -7, 3.6, 2.8, rood, 0);
  if (gilt) {
    for (const s of [-1, 1]) { c.rond(s * ex, -18, 4.8, 5.4, '#fff', 1.6); c.rond(s * ex + sin(t * 23), -18 + cos(t * 23), 1.4, 1.4, V.inkt, 0); }
    const o = 8 + sin(t * 41) * 1.4;
    c.rond(0, -2, w * 0.52, o, '#6E1020', 2); c.rond(0, -2 + o * 0.5, w * 0.3, o * 0.36, rood, 0); c.rond(0, -2 - o * 0.62, 1.4, 2.4, rood, 0);
  } else if (bang) {
    for (const s of [-1, 1]) { c.rond(s * ex, -14, 4.6, 5, '#fff', 1.6); c.rond(s * ex, -11, 1.7, 1.9, V.inkt, 0); }
    c.streep([[-6, -3], [-3, -5], [0, -3], [3, -5], [6, -3]], V.inkt, 2);
    c.rond(w + 3, -20 + (t * 22) % 12, 2, 3, '#9FE0FF', 1);
  } else {
    c.rond(-ex, -14, 1.8, 2.4, V.inkt, 0); c.rond(ex, -14, 1.8, 2.4, V.inkt, 0);
    c.streep([[-5, -5], [0, 0], [5, -5]], V.inkt, 2);
  }
  for (const s of [-1, 1]) { c.rond(s * (w + 2), -13, 4, 5, HAAR, 2); c.rond(s * (w + 4), -5, 3, 4, HAAR, 2); }
  muts(c.op(0, -27), w);
}
export function muts(c, w = 15) {
  c.rond(0, -7, w * 0.92, 11, V.wit);
  for (let i = 0; i < 5; i++) c.rond(-w + i * w / 2, 0, 5.4, 5, V.wit, 2);
  c.blok(-w, -5, w * 2, 6, V.wit, 3, 0);
  c.streep([[1 - w, -5], [0, -8], [w - 1, -5]], V.rood, 2.6);
}
export function klapper(c0, t, brandt) {
  const c = c0.op(0, brandt ? sin(t * 70) * 2.5 : 0);
  c.streep([[26, 6], [36, 12], [42, 4]], LONT, 2.5);
  for (let i = 0; i < 7; i++) c.blok(-32 + i * 9, -10 + (brandt ? sin(t * 50 + i * 2) * 3 : 0), 8, 22, V.rood, 2, 2);
  c.blok(-34, -4, 66, 9, V.geel, 2, 2);
}
export function pijl(c, fles) {
  c.streep([[0, 0], [0, 42]], V.inkt, 5); c.streep([[0, 0], [0, 42]], '#D6A566', 2.4);
  c.blok(-7, -20, 14, 32, '#1F8A5B', 2); c.blok(-7, -8, 14, 7, V.geel, 0, 1.6);
  c.vorm(veelhoek([-10, -19], [0, -37], [10, -19]), V.rood);
  if (fles) melkfles(c.op(0, 32));
}
export function melkfles(c) {
  c.vorm(g => { g.moveTo(-6, -16); g.lineTo(6, -16); g.lineTo(6, -8); g.quadraticCurveTo(11, -4, 11, 3); g.lineTo(11, 22); g.lineTo(-11, 22); g.lineTo(-11, 3); g.quadraticCurveTo(-11, -4, -6, -8); g.closePath(); }, '#CFEFF2', 2.2, 0.55);
  c.streep([[-6, 4], [-6, 16]], '#fff', 2, 0.9);
}
export function bloem(c0, spin) {
  const c = c0.op(0, 0, 0, 1, 0.62).op(0, 0, spin);
  for (let i = 0; i < 6; i++) c.rond(cos(i * PI / 3) * 12, sin(i * PI / 3) * 12, 8, 8, i % 2 ? V.geel : V.rood, 2);
  c.rond(0, 0, 8, 8, '#2E9E5B', 2);
}
/** Plaatje voor op het schap. */
export function etalage(c, k, t, gekozen) {
  const m = gekozen ? 'zenuwachtig' : 'rustig';
  if (k === 'meid') meid(c, m, t);
  if (k === 'bep') meid(c.op(0, 0, 0, 0.88), m, t, true);
  if (k === 'koor') for (let i = 0; i < 3; i++) meid(c.op((i - 1) * 21, i === 1 ? 5 : -3, 0, 0.62), m, t + i);
  if (k === 'klapper') klapper(c.op(-3, 0, 0, 0.86), t, false);
  if (k === 'pijl') pijl(c.op(0, -4, 0, 0.9), true);
  if (k === 'bloem') bloem(c.op(0, 2, 0, 1.3), gekozen ? t * 3 : 0);
}
