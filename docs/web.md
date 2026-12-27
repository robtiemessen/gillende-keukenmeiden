# De webversie

Staat in `web/`: gewone HTML, CSS en JavaScript, zonder bouwstap, pakketten of verzoeken aan andere sites. De teller en de geluidskeuze blijven in de browser van de speler.

| Bestand | Tegenhanger in de app |
|---|---|
| `js/show.mjs` | `Sim/Show.swift` |
| `js/synth.mjs` | `Audio/Synth.swift` |
| `js/geluid.mjs`, `js/synth-worker.mjs` | `Audio/Sound.swift` |
| `js/vuurwerk.mjs`, `js/straat.mjs`, `js/toneel.mjs`, `js/pen.mjs` | `Render/` |
| `js/main.mjs`, `index.html`, `stijl.css` | `UI/` en `App/` |

De code is met de hand overgezet. Verander je gedrag, geluid of tekeningen in de ene versie, doe het dan ook in de andere.

Browsers geven pas geluid na de eerste tik. Trillen werkt alleen waar de browser dat kan, dus niet op iPhone.

## Lokaal draaien en testen

```bash
python3 -m http.server 8791 --directory web
```

```bash
npm test --prefix web-tests
```

De deelafbeelding `web/beeld/delen.png` komt uit `Tools/preview.sh`.

## Publiceren

Elke push naar `main` die `web/` verandert, wordt getest en gepubliceerd naar Cloudflare Pages door [`deploy.yml`](../.github/workflows/deploy.yml). De eerste keer maakt de workflow het project `gillende-keukenmeiden` zelf aan.

Daarvoor zijn twee secrets nodig, onder **Settings → Secrets and variables → Actions**:

| Secret | Waarde |
|---|---|
| `CLOUDFLARE_API_TOKEN` | Een token met alleen het recht **Cloudflare Pages: Edit** |
| `CLOUDFLARE_ACCOUNT_ID` | Je Cloudflare-account-ID |

Zet ze nooit in de code. Zonder de secrets draaien alleen de tests. In een fork pas je ook de projectnaam in `deploy.yml` en de adressen in `web/index.html` aan.
