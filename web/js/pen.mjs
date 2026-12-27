// Tekenhulp met dezelfde werkwoorden als Render/Pen.swift: stripvormen met een dikke lijn.
export const V = {
  inkt: '#14202B', rood: '#D9301F', geel: '#FFC928', wit: '#FFF8E8', huid: '#FFC9A0', blauw: '#2A6FB0', papier: '#C92A1C', raam: '#23404E', licht: '#FFD978',
  vonk: ['#FFE08A', '#7CF08A', '#FF5A4A', '#FFE93B', '#7FD0FF'],   // goud, groen, rood, geel, blauw
};
export const kop = s => `900 ${s}px "Futura-CondensedExtraBold", "Futura Condensed ExtraBold", Impact, "Roboto Condensed", sans-serif-condensed, sans-serif`;
const { cos, sin, PI } = Math;

export class Pen {
  constructor(g, m = [1, 0, 0, 1, 0, 0]) { this.g = g; this.m = m; }
  zet() { this.g.setTransform(...this.m); return this.g; }
  op(x, y, draai = 0, sx = 1, sy = sx) {
    const [a, b, c, d, e, f] = this.m, C = cos(draai), S = sin(draai);
    return new Pen(this.g, [(a * C + c * S) * sx, (b * C + d * S) * sx, (c * C - a * S) * sy, (d * C - b * S) * sy, a * x + c * y + e, b * x + d * y + f]);
  }
  vorm(bouw, kleur, lijn = 2.5, alfa = 1) {
    const g = this.zet();
    g.beginPath(); bouw(g);
    g.globalAlpha = alfa; g.fillStyle = kleur; g.fill(); g.globalAlpha = 1;
    if (lijn > 0) { g.strokeStyle = V.inkt; g.lineWidth = lijn; g.lineCap = g.lineJoin = 'round'; g.stroke(); }
  }
  rond(x, y, rx, ry, kleur, lijn = 2.5, alfa = 1) { this.vorm(g => g.ellipse(x, y, Math.abs(rx), Math.abs(ry), 0, 0, 2 * PI), kleur, lijn, alfa); }
  blok(x, y, w, h, kleur, r = 0, lijn = 2.5, alfa = 1) {
    r = Math.min(r, w / 2, h / 2);
    this.vorm(g => {
      if (!r) return g.rect(x, y, w, h);
      g.moveTo(x + r, y); g.arcTo(x + w, y, x + w, y + h, r); g.arcTo(x + w, y + h, x, y + h, r); g.arcTo(x, y + h, x, y, r); g.arcTo(x, y, x + w, y, r); g.closePath();
    }, kleur, lijn, alfa);
  }
  /** Drie punten worden een boog, anders een gebroken lijn. */
  streep(p, kleur, dik, alfa = 1) {
    const g = this.zet();
    g.beginPath(); g.moveTo(...p[0]);
    if (p.length === 3) g.quadraticCurveTo(...p[1], ...p[2]); else for (const q of p.slice(1)) g.lineTo(...q);
    g.globalAlpha = alfa; g.strokeStyle = kleur; g.lineWidth = dik; g.lineCap = g.lineJoin = 'round'; g.stroke(); g.globalAlpha = 1;
  }
  tekst(s, x, y, maat, kleur) { const g = this.zet(); g.font = kop(maat); g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillStyle = kleur; g.fillText(s, x, y); }
}
export const veelhoek = (...p) => g => { p.forEach((q, i) => i ? g.lineTo(...q) : g.moveTo(...q)); g.closePath(); };
