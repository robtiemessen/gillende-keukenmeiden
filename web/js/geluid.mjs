import { RATE } from './synth.mjs';

export class Geluid {
  constructor(aan) {
    this.aan = aan; this.ctx = null; this.vast = {}; this.klaar = new Map(); this.wacht = new Map();
    this.worker = new Worker(new URL('./synth-worker.mjs', import.meta.url), { type: 'module' });
    this.worker.onmessage = ({ data: d }) => {
      if (d.vast) this.ruw = d.vast;
      else if (d.id !== undefined) {
        const w = this.wacht.get(d.id);
        this.wacht.delete(d.id);
        if (w === undefined) this.klaar.set(d.id, d.s);
        else if (performance.now() - w.sinds < 250) this.speel(this.buffer(d.s), w.x * 2 - 1, 0.6);   // net te laat berekend
      }
      this.maakVast();
    };
    this.worker.postMessage({ vast: true });
  }

  /** Browsers geven pas geluid na een tik; roep dit dus bij elke aanraking aan. */
  ontgrendel() {
    if (!this.ctx) {
      const AC = window.AudioContext || window.webkitAudioContext;
      if (!AC) return;
      // Op iPhone ook hoorbaar met de stilteschakelaar om, net als in de app.
      try { if (navigator.audioSession) navigator.audioSession.type = 'playback'; } catch { /* niet ondersteund */ }
      const c = this.ctx = new AC();
      this.bus = c.createGain(); this.bus.gain.value = this.aan ? 1 : 0;
      const nat = c.createGain(), galm = c.createConvolver(), rem = c.createDynamicsCompressor();
      nat.gain.value = 0.16; galm.buffer = this.straatgalm();
      rem.threshold.value = -8; rem.knee.value = 4; rem.ratio.value = 20; rem.attack.value = 0.002; rem.release.value = 0.12;
      this.bus.connect(rem); this.bus.connect(galm).connect(nat).connect(rem); rem.connect(c.destination);
      this.maakVast();
    }
    if (this.ctx.state !== 'running') this.ctx.resume().catch(() => {});
  }
  pauze() { this.ctx?.suspend().catch(() => {}); }
  zet(aan) { this.aan = aan; if (this.bus) this.bus.gain.value = aan ? 1 : 0; }

  straatgalm() {
    const r = this.ctx.sampleRate, b = this.ctx.createBuffer(2, r * 1.3, r);
    for (let k = 0; k < 2; k++) { const d = b.getChannelData(k); for (let i = 0; i < d.length; i++) d[i] = (Math.random() * 2 - 1) * Math.exp(-i / r * 5); }
    return b;
  }
  buffer(s) { const b = this.ctx.createBuffer(1, s.length, RATE); b.copyToChannel(s, 0); return b; }
  maakVast() {
    if (!this.ctx || !this.ruw) return;
    for (const [k, s] of Object.entries(this.ruw)) this.vast[k] = this.buffer(s);
    this.ruw = null;
  }

  handle(e) {
    const pan = (e.x ?? 0.5) * 2 - 1;
    switch (e.type) {
      case 'fuse': this.speel(this.vast.lont, 0, 0.35); this.worker.postMessage(e); break;
      case 'ignite': {
        const s = this.klaar.get(e.id);
        this.klaar.delete(e.id);
        if (!s) this.wacht.set(e.id, { x: e.x, sinds: performance.now() });
        else if (this.ctx) this.speel(this.buffer(s), pan, 0.6);
        break;
      }
      case 'pop': this.speel(e.big ? this.vast.boem : this.vast.plof, pan, e.big ? 0.8 : 0.25); break;
      case 'fizzle': this.speel(this.vast.sisser, pan, 0.7); break;
      case 'tick': this.speel(this.vast.tik, 0, 0.7); break;
      case 'bell': this.speel(this.vast.klok, 0.2, 0.6); break;
      case 'sweep': this.speel(this.vast.bezem, 0, 0.6); break;
    }
  }
  speel(b, pan, volume) {
    if (!b || !this.aan || this.ctx?.state !== 'running') return;
    const s = this.ctx.createBufferSource(), g = this.ctx.createGain();
    s.buffer = b; g.gain.value = volume; s.connect(g);
    if (this.ctx.createStereoPanner) { const p = this.ctx.createStereoPanner(); p.pan.value = Math.max(-0.8, Math.min(0.8, pan)); g.connect(p).connect(this.bus); } else g.connect(this.bus);
    s.start();
  }
}
