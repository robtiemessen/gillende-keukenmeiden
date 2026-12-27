import { Show, SOORTEN, HOOGTE, volgendNieuwjaar } from './show.mjs';
import { Pen } from './pen.mjs';
import { straat } from './straat.mjs';
import { toneel } from './toneel.mjs';
import { etalage } from './vuurwerk.mjs';
import { Geluid } from './geluid.mjs';

const $ = id => document.getElementById(id), doek = $('straat'), g = doek.getContext('2d', { alpha: false }), decor = document.createElement('canvas');
const bewaar = { lees(k, d) { try { return localStorage.getItem(k) ?? d; } catch { return d; } }, zet(k, v) { try { localStorage.setItem(k, v); } catch { /* privémodus */ } } };
const show = new Show(), geluid = new Geluid(bewaar.lees('geluid', '1') === '1');
let soort = 'meid', totaal = Number(bewaar.lees('afgestoken', 0)) || 0, gezien = 0, schaal = 1, laatst = 0, feest = false, klokAt = 0;

show.onEvent = e => {
  geluid.handle(e);
  if (e.type === 'pop') navigator.vibrate?.(e.big ? 60 : 25);
};

// --- Schap
$('schap').innerHTML = SOORTEN.map(k => `<button type="button" id="k-${k.id}" aria-pressed="false"><canvas aria-hidden="true"></canvas><span>${k.naam}</span></button>`).join('');
function kaart(k, t) {
  const c = $('k-' + k.id).firstChild, d = Math.min(devicePixelRatio || 1, 3), w = c.clientWidth, h = c.clientHeight;
  if (!w) return;
  if (c.width !== Math.round(w * d) || c.height !== Math.round(h * d)) { c.width = Math.round(w * d); c.height = Math.round(h * d); }
  const x = c.getContext('2d'); x.setTransform(1, 0, 0, 1, 0, 0); x.clearRect(0, 0, c.width, c.height);
  etalage(new Pen(x, [d, 0, 0, d, 0, 0]).op(w / 2, h / 2 + 3, 0, Math.min(w / 72, h / 90)), k.id, t, k.id === soort);
}
function kies(id) { soort = id; for (const k of SOORTEN) { $('k-' + k.id).setAttribute('aria-pressed', k.id === id); kaart(k, 0); } }
for (const k of SOORTEN) $('k-' + k.id).onclick = () => kies(k.id);

// --- Knoppen
$('vegen').onclick = () => show.sweep();
$('twaalf').onclick = () => show.toggleMidnight();
function toonGeluid() { $('geluid').setAttribute('aria-pressed', geluid.aan); $('geluid').setAttribute('aria-label', geluid.aan ? 'Geluid uitzetten' : 'Geluid aanzetten'); }
$('geluid').onclick = () => { geluid.zet(!geluid.aan); bewaar.zet('geluid', geluid.aan ? '1' : '0'); toonGeluid(); };
for (const e of ['pointerdown', 'pointerup', 'touchend', 'keydown', 'click']) addEventListener(e, () => geluid.ontgrendel(), { capture: true, passive: true });

// --- Aansteken
let vinger = null;
const plek = e => { const r = doek.getBoundingClientRect(); return [(e.clientX - r.left) / schaal, (e.clientY - r.top) / schaal]; };
doek.onpointerdown = e => { if (vinger !== null || e.button) return; vinger = e.pointerId; try { doek.setPointerCapture(vinger); } catch { /* al weg */ } show.pressDown(...plek(e)); };
doek.onpointermove = e => { if (e.pointerId === vinger) show.pressDown(...plek(e)); };
doek.onpointerup = e => { if (e.pointerId === vinger) { vinger = null; show.pressUp(soort); } };
doek.onpointercancel = doek.onlostpointercapture = e => { if (e.pointerId === vinger) { vinger = null; show.pressCancel(); } };
doek.oncontextmenu = e => e.preventDefault();
doek.onkeydown = e => { if ((e.key === ' ' || e.key === 'Enter') && !e.repeat) { e.preventDefault(); show.light(soort, 40 + Math.random() * (show.width - 80), 120 + Math.random() * 200); } };

// --- Beeld
function maat() {
  const d = Math.min(devicePixelRatio || 1, 2), w = doek.clientWidth, h = doek.clientHeight;
  if (!w || !h) return;
  schaal = h / HOOGTE; show.width = w / schaal;
  for (const c of [doek, decor]) { c.width = Math.round(w * d); c.height = Math.round(h * d); }
  straat(new Pen(decor.getContext('2d'), [schaal * d, 0, 0, schaal * d, 0, 0]), show.width);
  SOORTEN.forEach(k => kaart(k, 0));
  // Alle namen even smal, zodat de langste op zijn kaartje past.
  const namen = [...document.querySelectorAll('#schap span')];
  $('schap').style.setProperty('--smal', Math.min(1, ...namen.map(n => (n.parentNode.clientWidth - 6) / n.offsetWidth)));
}
const ro = new ResizeObserver(maat); ro.observe(doek);

const twee = n => String(n).padStart(2, '0');
function wachttekst(ms) {
  const s = Math.floor(ms / 1000), d = Math.floor(s / 86400), k = `${Math.floor(s % 86400 / 3600)}:${twee(Math.floor(s % 3600 / 60))}:${twee(s % 60)}`;
  return d > 0 ? `Nog ${d} ${d === 1 ? 'dag' : 'dagen'} en ${k}` : `Nog ${k} tot middernacht`;
}
function beeld(ms) {
  requestAnimationFrame(beeld);
  const dt = (ms - laatst) / 1000; laatst = ms;
  show.step(dt);
  g.setTransform(1, 0, 0, 1, 0, 0); g.drawImage(decor, 0, 0);
  const k = doek.height / HOOGTE;
  toneel(new Pen(g, [k, 0, 0, k, 0, 0]), show);
  kaart(SOORTEN.find(s => s.id === soort), ms / 1000);
  if (show.fired !== gezien) { totaal += show.fired - gezien; gezien = show.fired; bewaar.zet('afgestoken', totaal); $('hint').hidden = true; toonTeller(); }
  if (show.feest !== feest) { feest = show.feest; $('twaalf').textContent = feest ? 'Stop' : '12 uur!'; }
  if (ms - klokAt > 200) {
    klokAt = ms;
    const nu = Date.now(), over = volgendNieuwjaar(nu) - nu;
    $('klok').textContent = wachttekst(over);
    if (over <= 10e3 && over > 1e3) show.startCountdown(over / 1000);   // de echte jaarwisseling
  }
}
function toonTeller() { $('teller').textContent = totaal.toLocaleString('nl-NL'); }
document.addEventListener('visibilitychange', () => { if (document.hidden) { show.pressCancel(); vinger = null; geluid.pauze(); } else if (geluid.ctx) geluid.ontgrendel(); });

toonTeller(); toonGeluid(); kies('meid'); maat(); requestAnimationFrame(beeld);
