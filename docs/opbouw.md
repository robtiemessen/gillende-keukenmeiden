# Opbouw van de code

| Map | Inhoud |
|---|---|
| `Sim/` | De straat zonder UI: vuurwerk, vonken, papier, buren, boa en aftellen. |
| `Audio/` | `Synth` berekent de klanken, `Sound` speelt ze af. Er zijn geen geluidsbestanden. |
| `Render/` | Tekenwerk met SwiftUI `Canvas`. Alleen het app-icoon is een plaatje, en ook dat komt uit deze code. |
| `UI/` | Straat, schap en knoppen. |
| `App/` | `ShowRunner` koppelt simulatie, geluid, trillingen en scherm. |
| `Tools/` | `preview.sh` tekent op de Mac het icoon, voorbeeldbeelden, de deelafbeelding en een geluidsfragment. |
| `web/` | De webversie, zie [web.md](web.md). |

## Van tik tot gil

1. `StageView` rekent de aanraking om naar straatmaten en geeft die aan `Show`. De straat is altijd 640 hoog; de breedte volgt het scherm.
2. Bij loslaten roept `Show.light` het gekozen vuurwerk aan en stuurt een `fuse`-gebeurtenis.
3. `Sound` berekent de gil op de achtergrond terwijl het lontje brandt.
4. Is het lontje op, dan volgt `ignite` en klinkt de gil. Aan het eind volgt `pop`.

`ShowRunner` roept bij elk beeld `Show.step` aan. `Show` kent geen SwiftUI en geen geluid, en is met een vaste `seed` herhaalbaar. Daarom zijn de tests snel.

Het stilstaande decor (`StreetArt`) wordt alleen opnieuw getekend als het formaat verandert. `SceneArt` tekent elk beeld alles wat beweegt. Er zijn grenzen aan het aantal stukken vuurwerk, vonken en papiertjes, zodat het tekenwerk beperkt blijft.

## Vuurwerk toevoegen

1. Voeg een geval en een naam toe in `Sim/Kind.swift`.
2. Geef het in `Show` een brandduur (`light`), beweging (`advance`) en einde (`finish`).
3. Teken het in `FireworkArt` en koppel het in `etalage` en in `SceneArt.piece`.
4. Kies een klank in `Sound.handle`.

De compiler wijst de meeste plekken aan die je nog mist.

## Teksten van de buren en de boa

Die staan bij elkaar in `Show.stepPeople`.

## Voorbeeldbeelden

`Tools/preview.sh` werkt zonder simulator en schrijft naar `build/preview`. Het script maakt ook het app-icoon opnieuw. Geef een andere map mee als je de uitvoer ergens anders wilt.
