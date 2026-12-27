// Alles wat beweegt. Overgezet uit Render/SceneArt.swift.
import { V, kop, veelhoek } from './pen.mjs';
import { STOEP } from './show.mjs';
import { huizen, ramen, kraam } from './straat.mjs';
import { meid, muts, klapper, pijl, melkfles, bloem } from './vuurwerk.mjs';
const { sin, abs, min, max, ceil } = Math;

export function toneel(c, s) {
  const w = s.width, t = s.time;
  maan(c, w, s); buren(c, w, s); kraam(c.op(66, STOEP + 8));
  for (let i = 0; i < 4; i++) { const q = (t * 0.35 + i / 4) % 1; c.rond(48 + sin(q * 7 + i) * 5, STOEP - 34 - q * 38, 3 + q * 5, 3 + q * 5, '#fff', 0, 0.4 * (1 - q)); }
  for (const l of s.litter) c.op(l.x, l.y, l.angle).blok(-3, -1.8, 6, 3.6, l.color ? V.wit : V.papier, 0, 0);
  for (const m of s.caps) if (m.y >= m.floor) muts(c.op(m.x, m.y, 0, 0.8 * m.scale));
  hond(c.op(w - 46, STOEP + 26), t, s.noise);
  if (s.boa !== null) boa(c.op(s.boaX, STOEP + 32), t, s.boa < 3.5 || s.boa >= 8.8);
  for (const b of s.bits) if (b.m === 'rook') c.rond(b.x, b.y, b.size, b.size, '#DCE3E4', 0, 0.2 * b.life / b.span);
  for (const p of s.pieces) stuk(c, p, t);
  for (const b of s.bits) {
    if (b.m === 'vonk') c.streep([[b.x, b.y], [b.x - b.vx * 0.045, b.y - b.vy * 0.045]], V.vonk[b.color], b.size, min(1, b.life / b.span * 1.6));
    if (b.m === 'papier') c.op(b.x, b.y, b.life * 6).blok(-b.size / 2, -1.8, b.size, 3.6, b.color ? V.wit : V.papier, 0, 0);
  }
  for (const m of s.caps) if (m.y < m.floor) muts(c.op(m.x, m.y, sin(m.t * 2.6) * 0.45, 0.8 * m.scale));
  if (s.sweeper !== null) veger(c.op(s.sweeper, 590), t);
  if (s.press) lucifer(c.op(s.press.x, s.press.y), min(1, s.press.held / 2.5), t);
  if (s.bubble) ballon(c, w, s, s.bubble);
  if (s.countdown !== null) {
    const k = ceil(s.countdown), d = c.op(w / 2, 285, 0, 1 + 0.22 * (s.countdown - k + 1));
    d.tekst(max(k, 1), 5, 6, 190, V.inkt); d.tekst(max(k, 1), 0, 0, 190, V.geel);
  }
}
function stuk(c, p, t) {
  if (p.kind === 'klapper') klapper(c.op(p.x, p.y - 8), t, p.burning);
  else if (p.kind === 'bloem') bloem(c.op(p.x, p.y - 6), p.heading);
  else if (p.kind === 'pijl') {
    if (p.burning) { melkfles(c.op(p.start.x, p.start.y - 20)); pijl(c.op(p.x, p.y, p.heading), false); } else pijl(c.op(p.x, p.y - 52), true);
  } else meid(c.op(p.x, p.y + (p.burning ? 0 : -30 * p.scale), p.heading, p.scale * (p.kind === 'bep' ? 0.85 : 1)), p.burning ? 'gillend' : 'zenuwachtig', t + p.phase, p.kind === 'bep');
}
function maan(c, w, s) {
  const n = s.noise, m = c.op(w - 62 + sin(s.time * 50) * n * 1.3, 168), i = V.inkt;
  m.rond(0, 0, 33, 33, '#FFE9A8', 0); m.rond(-14, -15, 5, 5, '#EBCB78', 0); m.rond(17, 18, 4, 4, '#EBCB78', 0);
  if (n > 0.3) {
    for (const q of [-1, 1]) m.streep([[q * 14, -9], [q * 7, -5], [q * 14, -1], [q * 14, -1]], i, 2.6);
    m.streep([[-9, 13], [-4, 9], [0, 13], [4, 9], [9, 13]], i, 2.6);
  } else { m.streep([[-15, -5], [-10, -1], [-5, -5]], i, 2.4); m.streep([[5, -5], [10, -1], [15, -5]], i, 2.4); m.streep([[-6, 9], [0, 14], [6, 9]], i, 2.4); }
}
function plekken(w) { const h = huizen(w); return [ramen(h[1])[1], ramen(h[3])[0]]; }
function lamp(c, q, spijlen) {
  c.blok(q.x, q.y, q.w, q.h, V.licht, 0, 0);
  if (spijlen) { c.streep([[q.x + q.w / 2, q.y], [q.x + q.w / 2, q.y + q.h]], V.wit, 2.4); c.streep([[q.x, q.y + 12], [q.x + q.w, q.y + 12]], V.wit, 2.4); }
}
function buren(c, w, s) {
  huizen(w).forEach((h, i) => ramen(h).forEach((q, j) => {
    if ((i === 1 && j === 1) || (i === 3 && j === 0)) return;
    if ((i + j * 2) % 5 === 0 || s.noise > 0.25 + (i * 7 + j * 5) % 11 / 11 * 0.7 || s.party > 0) lamp(c, q, true);
  }));
  plekken(w).forEach((q, wie) => {
    const vrouw = wie === 0, g = c.g;
    lamp(c, q, false);
    g.save(); c.zet(); g.beginPath(); g.rect(q.x - 14, q.y - 20, q.w + 28, q.h + 20); g.clip();
    const f = c.op(q.x + q.w / 2 + sin(s.time * 40) * s.noise, q.y + q.h - 6 - s.noise * 8);
    f.blok(-13, 8, 26, 20, vrouw ? '#E77E9B' : '#6FA7C9', 6, 2); f.rond(0, 0, 10.5, 11.5, V.huid, 2);
    if (vrouw) for (const [x, y] of [[-9, -7], [-3, -12], [4, -12], [10, -7]]) f.rond(x, y, 4.6, 3.8, '#58B7B0', 1.6);
    else {
      f.vorm(p => { p.moveTo(-11, -5); p.quadraticCurveTo(0, -31, 17, -8); p.lineTo(11, -5); p.closePath(); }, V.wit, 1.8);
      f.rond(17, -7, 3.4, 3.4, V.rood, 1.5); f.streep([[-6, 4], [0, 1], [6, 4]], '#8C8C88', 3.4);
    }
    if (s.noise > 0.3) {
      f.streep([[-6, -3], [-2, -1]], V.inkt, 2); f.streep([[6, -3], [2, -1]], V.inkt, 2);
      if (vrouw) f.rond(0, 6, 3, 3.4, '#6E1020', 1.4);
      for (const x of [-11, 11]) f.rond(x, 2, 4, 5, V.huid, 1.8);   // handen op de oren
    } else { f.rond(-4, -1, 1.4, 1.8, V.inkt, 0); f.rond(4, -1, 1.4, 1.8, V.inkt, 0); if (vrouw) f.streep([[-3, 6], [3, 6]], V.inkt, 1.6); }
    g.restore();
  });
}
function hond(c, t, lawaai) {
  const b = '#C58A4E', staart = [[17, -6], [26, -10], [25 + sin(t * 9) * 4, -20]];
  c.streep(staart, V.inkt, 7); c.streep(staart, b, 3.4);
  c.blok(-8, -22, 27, 22, b, 10); c.blok(-7, -7, 7, 9, b, 3, 2); c.blok(11, -7, 7, 9, b, 3, 2);
  const h = c.op(-8, -30 + sin(t * 5) * (0.8 + lawaai * 1.5));
  h.blok(-15, -12, 27, 23, b, 10); h.rond(-13, 3, 7, 5.6, V.wit, 2); h.rond(-18, 1, 2.8, 2.2, V.inkt, 0); h.rond(-8, -5, 1.7, 2, V.inkt, 0);
  h.streep([[4, 0], [0, -31], [-4, -12]], V.inkt, 6); h.streep([[4, 0], [0, -31], [-4, -12]], V.geel, 3); h.rond(5, 0, 6.4, 7.6, V.rood, 2.2);   // gehoorbescherming
}
function benen(c, t, loopt, k) {
  for (const s of [-1, 1]) {
    const q = loopt ? sin(t * 9) * 8 * s : 0;
    c.streep([[s * 5, -26], [s * 6 + q, -3]], V.inkt, 11); c.streep([[s * 5, -26], [s * 6 + q, -4]], k, 6.5); c.blok(s * 6 + q - 8, -5, 13, 6, V.inkt, 3, 0);
  }
}
function boa(c0, t, loopt) {
  const c = c0.op(0, loopt ? -abs(sin(t * 9)) * 2.5 : 0), d = '#1F3A5A', arm = [[12, -52], [20, -40], [-2, -38]];
  benen(c, t, loopt, d);
  c.blok(-15, -62, 30, 38, d, 9); c.blok(-14, -44, 28, 6, '#DDF24A', 0, 0); c.tekst('BOA', 0, -51, 10, '#fff');
  c.rond(0, -73, 12, 13, V.huid); c.rond(-5, -74, 1.6, 2, V.inkt, 0); c.rond(3, -74, 1.6, 2, V.inkt, 0); c.streep([[-8, -67], [-1, -71], [6, -67]], '#7A4A22', 4);
  c.blok(-14, -91, 27, 12, d, 5); c.streep([[-19, -79], [10, -79]], V.inkt, 4);
  c.streep(arm, V.inkt, 9); c.streep(arm, d, 5); c.op(-6, -33, -0.2).blok(-7, -9, 14, 17, V.wit, 1, 2);
}
function veger(c, t) {
  const o = '#F07B22', arm = [[6, -50], [16, -48], [20, -38]];
  benen(c, t, true, '#6A7F45');
  c.blok(-14, -60, 28, 36, o, 9); c.rond(0, -72, 11, 12, V.huid); c.rond(5, -73, 1.6, 2, V.inkt, 0); c.streep([[-1, -66], [4, -63], [8, -67]], V.inkt, 2);
  c.blok(-12, -89, 24, 13, V.rood, 6); c.rond(0, -90, 4, 4, V.wit, 2);
  const b = c.op(20, -34, -0.45 + sin(t * 11) * 0.22);
  b.streep([[0, -26], [0, 28]], V.inkt, 6); b.streep([[0, -26], [0, 28]], '#D6A566', 3); b.blok(-12, 27, 25, 12, '#E0B04A', 3, 2);
  c.streep(arm, V.inkt, 9); c.streep(arm, o, 5);
}
/** Lucifer onder de vinger; de vlam groeit mee met het vasthouden. */
function lucifer(c, q, t) {
  c.streep([[4, 8], [26, 44]], V.inkt, 7); c.streep([[4, 8], [26, 44]], '#E7C48D', 4);
  const h = 16 + q * 46 + sin(t * 30) * 2, b = 7 + q * 13, x = sin(t * 17) * 3;
  for (const [k, kleur] of [[1, '#F26A1E'], [0.6, V.geel]]) c.vorm(g => { g.moveTo(x, -h * k); g.quadraticCurveTo(b * 2 * k, 5, 0, 11); g.quadraticCurveTo(-b * 2 * k, 5, x, -h * k); }, kleur, k === 1 ? 2.5 : 0);
}
function ballon(c, w, s, b) {
  const [vr, man] = plekken(w), groot = b.who === 'straat', maat = groot ? 27 : 17, g = c.zet();
  const [ax, ay] = { buurvrouw: [vr.x + vr.w / 2, vr.y - 12], buurman: [man.x + man.w / 2, man.y - 16], boa: [s.boaX ?? w / 2, STOEP - 68], straat: [w / 2, 190] }[b.who];
  g.font = kop(maat);
  const regels = [''], ruim = min(w - 60, 210);
  for (const woord of b.text.split(' ')) { const l = regels.at(-1), n = l ? l + ' ' + woord : woord; if (l && g.measureText(n).width > ruim) regels.push(woord); else regels[regels.length - 1] = n; }
  const bw = max(...regels.map(r => g.measureText(r).width)) + 24, rh = maat * 1.25, bh = regels.length * rh + 14;
  const x = min(max(ax - bw / 2, 10), w - bw - 10), y = ay - bh - 12;
  c.blok(x, y, bw, bh, groot ? V.geel : V.wit, 13);
  if (!groot) {
    const tx = min(max(ax, x + 18), x + bw - 18), o = y + bh;
    c.vorm(veelhoek([tx - 8, o], [ax, o + 13], [tx + 8, o]), V.wit); c.blok(x + 2, y + 2, bw - 4, bh - 4, V.wit, 11, 0);
  }
  regels.forEach((r, i) => c.tekst(r, x + bw / 2, y + 7 + rh * (i + 0.5), maat, V.inkt));
}
