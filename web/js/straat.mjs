// Alles wat stilstaat. Overgezet uit Render/StreetArt.swift.
import { V, veelhoek } from './pen.mjs';
import { HOOGTE as H, STOEP, toeval } from './show.mjs';
const LOOKS = [['#9C3B2C', '#1F5B4A'], ['#35606B', '#B3392B'], ['#C98A3C', '#22455C'], ['#74302B', '#D8A02E'], ['#4B6B4A', '#7A2A24']];
const BREED = [94, 88, 100, 90, 96], HOOG = [196, 238, 182, 224, 206];

export function huizen(w) {
  const uit = [];
  for (let x = -26, i = 0; x < w + 10 || i < 4; x += BREED[i % 5], i++) uit.push({ x, w: BREED[i % 5], h: HOOG[i % 5], gevel: i % 4, look: i % 5 });
  return uit;
}
export function ramen(h) {
  const top = STOEP - h.h, uit = [];
  for (let f = 0; f < Math.floor((h.h - 88) / 50); f++) for (const q of [0.16, 0.57]) uit.push({ x: h.x + h.w * q, y: top + 14 + f * 50, w: h.w * 0.27, h: 35 });
  return uit;
}

export function straat(c, w) {
  const g = c.zet(), lucht = g.createLinearGradient(0, 0, 0, STOEP - 60);
  lucht.addColorStop(0, '#0B2438'); lucht.addColorStop(0.5, '#17506A'); lucht.addColorStop(1, '#D98B55');
  g.fillStyle = lucht; g.fillRect(0, 0, w, H);
  const r = toeval(31), tussen = (a, b) => a + (b - a) * r();
  for (let i = 0; i < w / 7; i++) { const s = tussen(0.7, 1.6); c.rond(tussen(0, w), tussen(0, 250), s, s, '#fff', 0, 0.7); }
  skyline(c, w);
  huizen(w).forEach(h => huis(c, h));
  c.blok(0, STOEP, w, H - STOEP, '#53423F', 0, 0); c.blok(0, STOEP, w, 14, '#9FA3A0', 0, 0); c.blok(0, STOEP + 14, w, 5, '#5E6463', 0, 0);
  for (let y = STOEP + 26, rij = 0; y < H; y += 12, rij++) for (let x = rij % 2 ? 6 : -8; x < w; x += 29) c.blok(x, y, 26, 9, ['#614D48', '#5A4642', '#6B544C'][Math.floor(r() * 3)], 2, 0);
}
function skyline(c, w) {
  const k = '#28596B', tx = w * 0.405, mx = w * 0.66;
  c.blok(tx, 215, 30, STOEP - 215, k, 0, 0); c.vorm(veelhoek([tx - 4, 215], [tx + 15, 138], [tx + 34, 215]), k, 0);
  c.rond(tx + 15, 232, 9, 9, V.licht, 0, 0.8);
  c.vorm(veelhoek([mx - 15, 222], [mx + 15, 222], [mx + 26, STOEP], [mx - 26, STOEP]), k, 0); c.rond(mx, 221, 15, 13, k, 0);
  for (let i = 0; i < 4; i++) { const b = c.op(mx, 222, i * Math.PI / 2 + 0.5); b.streep([[0, 0], [0, -62]], k, 3); b.blok(0, -60, 11, 46, k, 0, 0, 0.75); }
}
function huis(c, h) {
  const base = STOEP, top = base - h.h, [muur, deur] = LOOKS[h.look], cx = h.x + h.w / 2, R = h.x + h.w;
  const gevel = g => {
    if (h.gevel === 0) for (let i = 0; i < 4; i++) { const d = i * h.w * 0.12; g.rect(h.x + d, top - 13 * (i + 1), h.w - d * 2, 14); }
    if (h.gevel === 1) {
      g.rect(cx - 19, top - 40, 38, 42);
      g.moveTo(h.x, top); g.quadraticCurveTo(cx - 20, top - 2, cx - 19, top - 34); g.lineTo(cx - 19, top); g.closePath();
      g.moveTo(R, top); g.quadraticCurveTo(cx + 20, top - 2, cx + 19, top - 34); g.lineTo(cx + 19, top); g.closePath();
    }
    if (h.gevel === 2) { g.moveTo(h.x, top + 1); g.bezierCurveTo(h.x + 26, top - 4, cx - 34, top - 46, cx, top - 46); g.bezierCurveTo(cx + 34, top - 46, R - 26, top - 4, R, top + 1); g.closePath(); }
    if (h.gevel === 3) { g.moveTo(h.x, top + 1); g.lineTo(cx, top - 50); g.lineTo(R, top + 1); g.closePath(); }
  };
  c.vorm(gevel, muur, 5); c.vorm(gevel, muur, 0);
  c.blok(h.x, top, h.w, h.h, muur); c.blok(h.x + 1.5, top - 3, h.w - 3, 6, V.wit, 2, 1.6); c.rond(cx, top - 18, 7, 7, V.raam, 1.8);
  const r = toeval(h.look + 7);
  for (let i = 0; i < 16; i++) c.blok(h.x + 5 + r() * (h.w - 21), top + 8 + r() * (h.h - 16), 9, 3, '#000', 1, 0, 0.14);
  for (const q of ramen(h)) { c.blok(q.x - 3, q.y - 3, q.w + 6, q.h + 6, V.wit, 2, 1.6); c.blok(q.x, q.y, q.w, q.h, V.raam, 0, 0); c.blok(q.x - 5, q.y + q.h + 2, q.w + 10, 5, V.wit, 1, 1.4); }
  c.blok(h.x + 12, base - 62, 29, 62, V.wit, 3, 2); c.blok(h.x + 16, base - 48, 21, 48, deur, 1, 1.6);
  c.blok(h.x + 16, base - 58, 21, 8, V.licht, 1, 1.4); c.blok(h.x + 21, base - 27, 11, 4, V.geel, 1, 1);
  c.blok(h.x + 50, base - 54, h.w - 60, 36, V.wit, 2, 2); c.blok(h.x + 54, base - 50, h.w - 68, 28, V.licht, 0, 0);
  c.streep([[h.x + 54, base - 49], [h.x + 20 + h.w / 2, base - 38], [R - 14, base - 49]], '#fff', 3);
}
export function kraam(c) {
  c.blok(-48, -96, 5, 96, V.wit, 0, 2); c.blok(43, -96, 5, 96, V.wit, 0, 2); c.blok(-43, -84, 86, 50, '#FFE3A0', 0, 0);
  c.rond(4, -52, 11, 12, V.huid, 2); c.blok(-9, -42, 27, 14, V.wit, 4, 2); c.blok(-6, -76, 20, 15, V.wit, 6, 2);
  c.rond(0, -54, 1.4, 1.8, V.inkt, 0); c.rond(8, -54, 1.4, 1.8, V.inkt, 0); c.streep([[-3, -47], [4, -51], [11, -47]], '#7A4A22', 3.4);
  c.blok(-52, -36, 104, 38, V.rood, 3);
  for (let i = 0; i < 5; i++) { c.rond(-36 + i * 11, -39, 6.4, 5.6, '#B06A2C', 1.8); c.rond(-38 + i * 11, -41, 1.8, 1.2, '#fff', 0); }
  for (let i = 0; i < 6; i++) { const x = -54 + i * 18; c.vorm(g => { g.moveTo(x + 4, -104); g.lineTo(x + 18, -104); g.lineTo(x + 18, -86); g.quadraticCurveTo(x + 9, -76, x, -86); g.closePath(); }, i % 2 ? V.wit : V.rood, 2); }
  c.tekst('OLIEBOLLEN', 0, -16, 17, V.wit);
}
