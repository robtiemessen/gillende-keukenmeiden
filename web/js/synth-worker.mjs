import { vast, vuurwerk } from './synth.mjs';
// Rekent buiten het scherm om, zodat het beeld niet hapert.
self.onmessage = ({ data: d }) => {
  if (d.vast) return self.postMessage({ vast: vast() });
  const s = vuurwerk(d.kind, d.seconds, d.pitch, d.id + 1);
  self.postMessage({ id: d.id, s }, [s.buffer]);
};
self.postMessage({ klaar: true });
