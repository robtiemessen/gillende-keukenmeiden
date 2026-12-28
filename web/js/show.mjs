// De hele straat, zonder scherm of geluid. Overgezet uit Sim/Show.swift; houd beide gelijk.
// Eenheden: de straat is altijd 640 hoog, de breedte volgt het scherm.

export const HOOGTE = 640, STOEP = 505, MAX_STUKS = 16, MAX_ROMMEL = 380;

export const SOORTEN = [
  { id: 'meid', naam: 'Keukenmeid' }, { id: 'bep', naam: 'Dikke Bep' }, { id: 'koor', naam: 'Meidenkoor' },
  { id: 'klapper', naam: 'Klapperrol' }, { id: 'pijl', naam: 'Vuurpijl' }, { id: 'bloem', naam: 'Grondbloem' },
];

/** Voorspelbaar toeval (mulberry32), zodat tests herhaalbaar zijn. */
export function toeval(seed) {
  let s = seed >>> 0;
  return () => {
    s = (s + 0x6D2B79F5) >>> 0;
    let t = Math.imul(s ^ (s >>> 15), 1 | s);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
const klem = (v, a, b) => Math.min(Math.max(v, a), b);
const { sin, cos, atan2, PI, min, max } = Math;

/** Eerstvolgende jaarwisseling in Nederland; rond die datum geldt altijd wintertijd (UTC+1). */
export function volgendNieuwjaar(ms) {
  const uur = 3600e3;
  return Date.UTC(new Date(ms + uur).getUTCFullYear() + 1, 0, 1) - uur;
}

export class Show {
  constructor(seed = Math.random() * 2 ** 32) {
    this.rng = toeval(seed);
    this.onEvent = () => {};
    this.width = 393;
    Object.assign(this, { pieces: [], bits: [], litter: [], caps: [], bubble: null, press: null, time: 0, noise: 0, fired: 0,
      boa: null, sweeper: null, countdown: null, party: 0,
      nextID: 0, boaIn: 16, chatIn: 2, partyIn: 0, bells: 0, bellIn: 0, lastTick: 0 });
  }
  rnd(a, b) { return a + (b - a) * this.rng(); }
  kies(a) { return a[Math.floor(this.rng() * a.length)]; }

  // --- Aansteken
  pressDown(x, y) { if (this.press) { this.press.x = x; this.press.y = y; } else this.press = { x, y, held: 0 }; }
  pressCancel() { this.press = null; }
  pressUp(kind) {
    const p = this.press;
    if (!p) return;
    this.press = null;
    this.light(kind, p.x, p.y, p.held);
  }

  /** Hoe langer vastgehouden, hoe langer de gil. */
  light(kind, x, y, hold = 0) {
    const w = this.width, sky = y < STOEP;
    const gx = klem(x, 30, w - 30), gy = sky ? this.rnd(550, 600) : klem(y, 535, 612);
    const extra = klem(hold, 0, 2.5), n = kind === 'koor' ? 5 : 1;
    for (let i = 0; i < n && this.pieces.length < MAX_STUKS; i++) {
      const px = klem(gx + (i - (n - 1) / 2) * 26, 20, w - 20);
      const p = { id: this.nextID++, kind, x: px, y: gy, start: { x: px, y: gy }, heading: 0, t: 0, fuse: 0.75, burn: 2,
        burning: false, dud: false, scale: 1, pitch: 1, phase: this.rnd(0, 6.28), target: null };
      if (kind === 'meid') { p.burn = this.rnd(1.2, 1.5) + extra * 1.3; p.pitch = this.rnd(0.94, 1.06); p.dud = this.rng() < 0.08; }
      if (kind === 'bep') { p.burn = 2.6 + extra * 1.3; p.pitch = this.rnd(0.5, 0.58); p.scale = 1.45; p.fuse = 1; }
      if (kind === 'koor') { p.scale = 0.66; p.burn = 1.2 + extra + i * 0.12; p.fuse = 0.7 + i * 0.16; p.pitch = [0.8, 1, 1.2, 1.5, 1.6][i]; }
      if (kind === 'klapper') p.burn = 2.8 + extra * 1.6;
      if (kind === 'pijl') p.burn = 0.95 + extra * 0.25;
      if (kind === 'bloem') p.burn = 2.6 + extra * 1.4;
      if (sky || kind === 'pijl') p.target = { x: gx, y: sky ? klem(y, 85, 400) : this.rnd(100, 210) };
      this.pieces.push(p);
      this.onEvent({ type: 'fuse', id: p.id, kind, seconds: p.burn, pitch: p.pitch });
    }
    this.fired++;
  }

  // --- Oud en nieuw
  get feest() { return this.countdown !== null || this.party > 0; }
  toggleMidnight() {
    if (this.feest) { this.countdown = null; this.party = 0; this.bells = 0; } else this.startCountdown(10);
  }
  startCountdown(s) { if (!this.feest) { this.countdown = s; this.lastTick = 0; } }
  sweep() { if (this.sweeper === null) { this.sweeper = -40; this.onEvent({ type: 'sweep' }); } }

  // --- Tijdstap
  step(raw) {
    const dt = klem(raw, 0, 0.05);
    this.time += dt;
    if (this.press) this.press.held += dt;
    this.stepClock(dt);
    for (const p of this.pieces) this.advance(p, dt);
    for (const p of this.pieces) if (p.burning && p.t >= p.burn) this.finish(p);
    this.pieces = this.pieces.filter(p => !(p.burning && p.t >= p.burn));
    this.stepBits(dt);
    const loud = min(1, this.pieces.filter(p => p.burning).length / 3);
    this.noise += (loud - this.noise) * min(1, dt * (loud > this.noise ? 9 : 2));
    this.stepPeople(dt);
  }

  stepClock(dt) {
    if (this.countdown !== null) {
      const left = this.countdown - dt, n = Math.ceil(left);
      if (n !== this.lastTick && n > 0) { this.lastTick = n; this.onEvent({ type: 'tick' }); }
      this.countdown = left;
      if (left <= 0) {
        this.countdown = null; this.party = 14; this.partyIn = 0; this.bells = 12; this.bellIn = 0;
        this.say('Gelukkig nieuwjaar!', 'straat', 5);
      }
    }
    if (this.party > 0) {
      this.party -= dt; this.partyIn -= dt;
      if (this.partyIn <= 0) {
        this.partyIn = this.rnd(0.35, 0.75);
        const k = this.kies(['pijl', 'pijl', 'meid', 'meid', 'bep', 'bloem', 'klapper', 'koor']);
        const laag = k === 'bloem' || k === 'klapper';
        this.light(k, this.rnd(30, this.width - 30), laag ? this.rnd(540, 610) : this.rnd(90, 330), this.rnd(0, 0.8));
      }
    }
    if (this.bells > 0) {
      this.bellIn -= dt;
      if (this.bellIn <= 0) { this.bells--; this.bellIn = 1.15; this.onEvent({ type: 'bell' }); }
    }
  }

  advance(p, dt) {
    const r = (a, b) => this.rnd(a, b), w = this.width;
    p.t += dt;
    if (!p.burning) {
      if (this.rng() < dt * 45) this.spark(p.x + r(-2, 2), p.y + 2, r(-50, 50), r(-70, 10), 0.25, 1.8, 0);
      if (p.t < p.fuse) return;
      if (p.dud) {   // blindganger: even niks, en dan toch
        p.dud = false; p.t = 0; p.fuse = 1.5;
        this.onEvent({ type: 'fizzle', x: p.x / w }); this.say('Hè? Blindganger!', 'straat', 1.4);
        for (let i = 0; i < 6; i++) this.smoke(p.x, p.y - 10, 9);
      } else {
        p.burning = true; p.t = 0;
        this.onEvent({ type: 'ignite', id: p.id, x: p.x / w });
        for (let i = 0; i < 8; i++) this.smoke(p.x + r(-14, 14), p.y, 9);
      }
      return;
    }
    if (p.kind === 'pijl') {
      const e = 1 - (1 - min(1, p.t / p.burn)) ** 1.7, t = p.target;
      p.heading = atan2(t.x - p.start.x, p.start.y - t.y) + sin(p.t * 30) * 0.05;
      p.x = p.start.x + (t.x - p.start.x) * e; p.y = p.start.y + (t.y - p.start.y) * e;
      for (let i = 0; i < 2; i++) this.spark(p.x, p.y + 18, r(-18, 18), r(50, 150), r(0.2, 0.5), r(1.4, 2.8), 0);
    } else if (p.kind === 'klapper') {
      if (this.rng() < dt * 17) {
        const bx = p.x + r(-36, 36), by = p.y + r(-16, 6);
        for (let i = 0; i < 7; i++) this.spark(bx, by, r(-150, 150), r(-190, 30), r(0.12, 0.3), r(1.5, 3.4), 0);
        this.paper(bx, by); this.paper(bx, by); this.smoke(bx, by, 10);
      }
    } else if (p.kind === 'bloem') {
      p.heading += dt * 17;
      p.x = klem(p.start.x + (sin(p.t * 2.3 + p.phase) - sin(p.phase)) * 26, 20, w - 20);
      p.y = klem(p.start.y + cos(p.t * 3.1) * 8 - 8, 530, 615);
      const color = 1 + Math.floor(min(1, p.t / p.burn) * 2.99);
      for (let k = 0; k < 4; k++) {
        const a = p.heading + k * PI / 2, v = r(110, 190);
        this.spark(p.x, p.y, cos(a) * v, sin(a) * v * 0.5 - 12, r(0.25, 0.5), r(1.6, 3), color);
      }
    } else {
      let turn = sin(p.t * 5 + p.phase) * 4.5 + sin(p.t * 11.3 + p.phase * 2) * 5.5;
      if (p.t < 0.45 && p.target) turn = this.steer(p, p.target) * 9;
      else if (p.x < 34 || p.x > w - 34 || p.y < 105 || p.y > 455) turn = this.steer(p, { x: w / 2, y: 270 }) * 8;
      else if (p.t < 0.3) turn *= 0.3;
      p.heading += turn * dt;
      const h = p.heading, s = p.scale, v = (p.kind === 'bep' ? 250 : 350) * min(1, 0.35 + p.t * 3);
      p.x = klem(p.x + sin(h) * v * dt, 16, w - 16);
      p.y = klem(p.y - cos(h) * v * dt, 80, 600);
      const tx = p.x - sin(h) * 30 * s, ty = p.y + cos(h) * 30 * s;
      for (let i = 0; i < 2; i++) this.spark(tx, ty, -sin(h) * 130 + r(-45, 45), cos(h) * 130 + r(-45, 45), r(0.25, 0.6), r(1.4, 3.2) * s, 0);
      if (this.rng() < dt * 22) this.smoke(tx, ty, 6 * s);
    }
  }

  steer(p, t) {
    const d = atan2(t.x - p.x, p.y - t.y) - p.heading;
    return klem(atan2(sin(d), cos(d)), -1.2, 1.2);
  }

  finish(p) {
    const r = (a, b) => this.rnd(a, b), x = p.x / this.width;
    if (p.kind === 'pijl') {
      const c = 1 + Math.floor(r(0, 3.99));
      for (let i = 0; i < 64; i++) {
        const a = i / 64 * 2 * PI, ring = i % 2 === 0, v = (ring ? 165 : 95) * r(0.88, 1.1);
        this.spark(p.x, p.y, cos(a) * v, sin(a) * v, r(0.9, 1.5), r(2, 3.6), ring ? c : 0);
      }
      for (let i = 0; i < 5; i++) this.paper(p.x, p.y);
      this.onEvent({ type: 'pop', big: true, x });
    } else if (p.kind === 'klapper') {
      for (let i = 0; i < 16; i++) this.paper(p.x + r(-20, 20), p.y);
      this.onEvent({ type: 'pop', big: true, x });
    } else if (p.kind === 'bloem') {
      for (let i = 0; i < 6; i++) this.smoke(p.x, p.y, 10);
    } else {
      const klein = p.kind === 'koor';
      for (let i = 0; i < (klein ? 14 : 26); i++) {
        const a = r(0, 6.28), v = r(40, 230) * p.scale;
        this.spark(p.x, p.y, cos(a) * v, sin(a) * v, r(0.25, 0.7), r(1.6, 3.6), 0);
      }
      for (let i = 0; i < (klein ? 5 : 12); i++) this.paper(p.x, p.y);
      for (let i = 0; i < 5; i++) this.smoke(p.x + r(-8, 8), p.y + r(-8, 8), 12 * p.scale);
      this.caps.push({ x: p.x, y: p.y, t: p.phase, floor: r(535, 615), scale: p.scale });
      if (this.caps.length > 24) this.caps.shift();
      this.onEvent({ type: 'pop', big: p.kind === 'bep', x });
    }
  }

  spark(x, y, vx, vy, s, size, color) { if (this.bits.length < 900) this.bits.push({ m: 'vonk', x, y, vx, vy, life: s, span: s, size, color }); }
  smoke(x, y, size) {
    const s = this.rnd(1.1, 2.4);
    if (this.bits.length < 700) this.bits.push({ m: 'rook', x, y, vx: this.rnd(-10, 18), vy: this.rnd(-28, -6), life: s, span: s, size, color: 0 });
  }
  paper(x, y) {   // bij papier is `span` de hoogte waarop het op straat landt
    this.bits.push({ m: 'papier', x, y, vx: this.rnd(-90, 90), vy: this.rnd(-150, 20), life: 9, span: this.rnd(525, 632), size: this.rnd(3, 6), color: this.rng() < 0.8 ? 0 : 1 });
  }

  stepBits(dt) {
    for (const b of this.bits) {
      b.life -= dt; b.x += b.vx * dt; b.y += b.vy * dt;
      if (b.m === 'vonk') { b.vy += 130 * dt; b.vx *= 1 - 1.4 * dt; b.vy *= 1 - 1.4 * dt; }
      else if (b.m === 'rook') b.size += 9 * dt;
      else {
        b.vx = b.vx * (1 - 1.8 * dt) + sin(this.time * 5 + b.span) * 50 * dt;
        b.vy += (75 - b.vy) * 2.2 * dt;
        if (b.y >= b.span) { this.litter.push({ x: b.x, y: b.span, angle: this.rnd(0, 3.14), color: b.color }); b.life = 0; }
      }
    }
    this.bits = this.bits.filter(b => b.life > 0);
    if (this.litter.length > MAX_ROMMEL) this.litter.splice(0, this.litter.length - MAX_ROMMEL);
    for (const m of this.caps) if (m.y < m.floor) { m.t += dt; m.y += 62 * dt; m.x += cos(m.t * 2.6) * 42 * dt; }
  }

  // --- Buurtbewoners
  say(text, who, left = 2.6) { this.bubble = { text, who, left }; }

  stepPeople(dt) {
    if (this.bubble && (this.bubble.left -= dt) <= 0) this.bubble = null;
    this.chatIn -= dt;
    if (this.chatIn <= 0 && this.noise > 0.25 && !this.bubble && this.countdown === null) {
      this.chatIn = this.rnd(4, 8);
      if (this.rng() < 0.5) this.say(this.kies(['Kan dat gegil wat zachter?!', 'Ik heb nét de oliebollen in het vet!', "Denk om m'n vitrage!", 'Dat is zeker die van Tiemessen weer.']), 'buurvrouw');
      else this.say(this.kies(['Vroeger gilden ze harder.', 'Nog ééntje dan!', "Niet in m'n brievenbus, hè!", 'Dat was pas vuurwerk.']), 'buurman');
    }
    if (this.boa !== null) {
      const b = this.boa, n = b + dt;
      if (b < 3.5 && n >= 3.5) this.say('Ho! Vuurwerk is verboden!', 'boa', 2.3);
      if (b < 6 && n >= 6) this.say('O, het is een app. Gaat u door.', 'boa', 2.6);
      this.boa = n > 12.5 ? null : n;
    } else if (!this.feest && (this.boaIn -= dt) <= 0) { this.boaIn = 55; this.boa = 0; }
    if (this.sweeper !== null) {
      const n = this.sweeper + dt * max(150, this.width / 2.8);
      this.litter = this.litter.filter(l => l.x >= n + 26);
      this.caps = this.caps.filter(m => m.x >= n + 26 || m.y < m.floor);
      this.sweeper = n > this.width + 50 ? null : n;
    }
  }

  /** De boa wandelt binnen, blijft midden op de stoep staan en wandelt weer weg. */
  get boaX() {
    const b = this.boa, w = this.width, mid = w * 0.6;
    if (b === null) return null;
    if (b < 3.5) return w + 40 - (w + 40 - mid) * b / 3.5;
    if (b < 8.8) return mid;
    return mid - (mid + 50) * (b - 8.8) / 3.7;
  }
}
