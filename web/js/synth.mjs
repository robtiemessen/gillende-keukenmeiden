// Alle klanken worden berekend; er zijn geen geluidsbestanden. Overgezet uit Audio/Synth.swift; houd beide gelijk.
// Zie docs/geluid.md voor de meting aan een echte keukenmeid.
import { toeval } from './show.mjs';

export const RATE = 44100;
const { sin, exp, min, max, tanh, PI } = Math, TAU = 2 * PI;

function maak(d, g) {
  const out = new Float32Array(Math.floor(d * RATE));
  for (let i = 0; i < out.length; i++) out[i] = max(-1, min(1, g(i / RATE)));
  return out;
}
/** Witte ruis plus het verschil met het vorige monster (hoog gesis). */
function ruis(seed) {
  const r = toeval(seed); let last = 0;
  return { r, wit: () => r() * 2 - 1, sis() { const n = r() * 2 - 1, h = n - last; last = n; return h; } };
}

export function toonhoogte(t, seconds, pitch) {
  const duik = min(1, max(0, (t - 0.09) / 0.11)), zacht = duik * duik * (3 - 2 * duik);
  const daling = max(0, t - 0.2) / max(0.1, seconds - 0.2);
  return pitch * (4000 - 470 * zacht - 440 * min(1, daling)) * (0.94 + 0.06 * min(1, t / 0.015));
}

export function gil(seconds, pitch, seed, stem = 0) {
  const n = ruis(seed), f = [0, 0, 0, 0].map(() => n.r() * 6.28);
  let fase = 0;
  return maak(seconds, t => {
    const tril = 1 + 0.005 * sin(TAU * 8 * t + f[0]) + 0.002 * sin(TAU * 38 * t + f[1]);
    fase = (fase + TAU * toonhoogte(t, seconds, pitch) * tril / 3 / RATE) % TAU;
    let s = sin(fase * 3) + 0.06 * sin(fase * 6) + 0.05 * sin(fase * 9);
    if (stem > 0) {
      const keel = 0.5 * sin(fase) + 0.35 * sin(fase * 2) + 0.3 * sin(fase * 4) + 0.35 * sin(fase * 5);
      s = tanh(s + keel * stem) * (1 - 0.25 * stem * (1 + sin(TAU * 65 * t)));
    }
    const onrust = 1 + 0.1 * sin(TAU * 10.3 * t + f[1]) + 0.07 * sin(TAU * 19 * t + f[2]) + 0.05 * sin(TAU * 29 * t + f[3]);
    const env = min(1, t / 0.02) * max(0, 1 - t / seconds) ** 0.85 * min(1, (seconds - t) / 0.03);
    return (s * onrust * 0.72 + n.sis() * 0.03) * env;
  });
}

function knal(groot) {
  const n = ruis(3); let laag = 0;
  return maak(groot ? 1.1 : 0.45, t => {
    const w = n.wit(), k = groot ? 6 : 15;
    laag += (w - laag) * (groot ? 0.09 : 0.3);
    return w * exp(-t * 60) * 0.7 + laag * exp(-t * k) * 1.8 + sin(TAU * (45 * t + 6 * (1 - exp(-t * 14)))) * exp(-t * k) * (groot ? 0.8 : 0.3);
  });
}

function geratel(seconds, seed) {
  const { r } = ruis(seed), out = new Float32Array(Math.floor(seconds * RATE));
  for (let at = 0; at < seconds - 0.05; at += 0.018 + r() * 0.067) {
    const hard = 0.35 + r() * 0.55, weg = 70 + r() * 80, van = Math.floor(at * RATE);
    for (let i = 0; i < 0.05 * RATE && van + i < out.length; i++) out[van + i] += (r() * 2 - 1) * hard * exp(-i / RATE * weg);
  }
  return out.map(v => max(-1, min(1, v)));
}

function gesnor(seconds, seed) {
  const n = ruis(seed); let fase = 0, tol = 0;
  return maak(seconds, t => {
    const p = t / seconds;
    tol += TAU * (13 + 17 * p) / RATE;
    fase += TAU * (620 + 520 * p) * (1 + 0.12 * sin(tol)) / RATE;
    return (sin(fase) * 0.22 + sin(fase * 2.01) * 0.1 + n.sis() * 0.18) * (0.55 + 0.45 * sin(tol)) * min(1, t / 0.05) * min(1, (seconds - t) / 0.2);
  });
}

function raket(seconds, seed) {
  const n = ruis(seed); let fase = 0;
  return maak(seconds, t => {
    const p = t / seconds;
    fase += TAU * (1300 + 1500 * p) * (1 + 0.02 * sin(TAU * 14 * t)) / RATE;
    return (sin(fase) * 0.3 * p + n.sis() * 0.34 * (1 - 0.6 * p)) * min(1, t / 0.02) * min(1, (seconds - t) / 0.03);
  });
}

export function vuurwerk(kind, seconds, pitch, seed) {
  if (kind === 'klapper') return geratel(seconds, seed);
  if (kind === 'pijl') return raket(seconds, seed);
  if (kind === 'bloem') return gesnor(seconds, seed);
  return gil(seconds, pitch, seed, kind === 'bep' ? 1 : 0);
}

export function vast() {
  const a = ruis(5), b = ruis(6), c = ruis(8); let laag = 0;
  return {
    lont: maak(0.8, t => a.sis() * (a.r() < 0.03 ? 0.5 : 0.09) * min(1, t / 0.05) * min(1, (0.8 - t) / 0.1)),
    sisser: maak(0.7, t => b.wit() * 0.35 * exp(-t * 7) + (sin(TAU * (420 * t - 250 * t * t)) > 0 ? 0.13 : -0.13) * exp(-t * 4)),
    tik: maak(0.12, t => sin(TAU * 980 * t) * exp(-t * 42) * 0.6),
    klok: maak(2.8, t => [[1, 1, 1.4], [2, 0.5, 2], [2.4, 0.45, 2.4], [3, 0.25, 3.2], [4.5, 0.15, 5]].reduce((s, [h, g, k]) => s + sin(TAU * 233 * h * t) * g * exp(-t * k), 0) * 0.34),
    bezem: maak(2.8, t => { const n = c.wit(); laag += (n - laag) * 0.5; return (n - laag) * 0.4 * max(0, sin(TAU * 1.8 * t)) ** 2 * min(1, (2.8 - t) / 0.2); }),
    plof: knal(false), boem: knal(true),
  };
}
