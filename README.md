<img src="docs/beeld/icoon.png" width="112" alt="App-icoon: een gillende keukenmeid met muts en pollepel">

# Gillende Keukenmeiden

Oudejaarsavond in een Nederlandse straat, waar de gillende keukenmeid nog wél mag. Een app vol nostalgie voor iPhone en iPad, met een webversie voor Android en alle andere apparaten. Gemaakt voor de eerste jaarwisseling met een landelijk vuurwerkverbod.

<p>
<img src="docs/beeld/gillen.png" width="250" alt="Keukenmeiden vliegen gillend door de straat">
<img src="docs/beeld/boa.png" width="250" alt="Een boa roept dat vuurwerk verboden is">
<img src="docs/beeld/feest.png" width="250" alt="Feest om middernacht">
</p>

## Webversie

Speel in de browser: **<https://gillende-keukenmeiden.pages.dev>**. Meer over bouwen en publiceren staat in [docs/web.md](docs/web.md).

## De iOS-app starten

Nodig: een Mac met Xcode, en iOS 17 of nieuwer op het toestel of de simulator. Er zijn geen externe pakketten.

1. Open `GillendeKeukenmeiden.xcodeproj`.
2. Kies een simulator of toestel en druk op Run.

Voor een eigen iPhone maak je naast het project een bestand `Lokaal.xcconfig` met `DEVELOPMENT_TEAM = jouw team-ID`, en kies je in Xcode een eigen bundle identifier. Git negeert dat bestand.

## Bediening

- Kies vuurwerk op het schap en tik op straat of in de lucht.
- Houd vast voor een langere gil: de lucifervlam groeit mee.
- **Vegen** ruimt de rode papiertjes en mutsjes op.
- **12 uur!** telt af van tien naar een feest met twaalf klokslagen. Tijdens de echte jaarwisseling (Nederlandse tijd) begint het aftellen vanzelf als de app openstaat.
- De luidspreker rechtsboven zet het geluid uit. De stilteschakelaar van de iPhone doet dat niet.

## Op het schap

| Vuurwerk | Wat het doet |
|---|---|
| Keukenmeid | Vliegt gillend rond en laat alleen haar mutsje achter. Soms eerst een blindganger. |
| Dikke Bep | Groter, langzamer en hees, met een flinke knal. |
| Meidenkoor | Vijf kleine meiden met elk een eigen toonhoogte. |
| Klapperrol | Ratelt over straat en maakt de meeste rommel. |
| Vuurpijl | Vertrekt uit een melkfles. |
| Grondbloem | Tolt rond en verkleurt van groen naar rood naar geel. |

## Documentatie

- [Opbouw van de code](docs/opbouw.md): hoe alles samenhangt, en hoe je vuurwerk of teksten toevoegt.
- [De webversie](docs/web.md): lokaal draaien, testen en publiceren naar Cloudflare Pages.
- [Het geluid](docs/geluid.md): hoe de gil is nagemeten en wordt berekend.

## Tests

Druk in Xcode op ⌘U, of kies zelf een simulator op de opdrachtregel:

```bash
xcodebuild test -project GillendeKeukenmeiden.xcodeproj -scheme GillendeKeukenmeiden -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

Dit is een spelletje. Het echte vuurwerk laat je liggen, dan blijft de teller op "Vingers: nog 10".

## Licentie

[MIT](LICENSE)
