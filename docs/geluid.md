# Het geluid

Alle klanken worden berekend in `Audio/Synth.swift`. Er zit geen opname in de app.

## De meting

De gil is afgestemd op twee gillen in [deze video van een echte keukenmeid](https://www.youtube.com/watch?v=Aj1c9aLwv-U), vanaf 0:07. Er zijn alleen meetwaarden overgenomen, geen geluid.

| Eigenschap | Gemeten |
|---|---|
| Begin | binnen ongeveer 20 ms op volle sterkte, rond 4000 Hz |
| Duik | na ongeveer 0,1 s naar 3500 à 3550 Hz |
| Verloop | daarna gelijkmatig zakkend naar ongeveer 3100 Hz |
| Duur | ongeveer 1,2 s |
| Boventonen | zwak, grofweg 25 dB onder de fluittoon |
| Onrust | luidheid wisselt zo'n 12 à 13%, toonhoogte ongeveer 0,5% |
| Ruis | ongeveer 29 dB onder de toon |
| Einde | sterft weg, zonder knal |

De test `testGilVolgtDeEchteKeukenmeid` vergelijkt de berekende gil op vijf momenten met deze meting, met 2,5% speling.

## Eigen keuzes

- Een meid eindigt met een zacht plofje, zodat het mutsje ergens vandaan komt.
- Vasthouden rekt de gil uit; de echte duurt nooit zo lang.
- Elke meid krijgt een iets andere toonhoogte. Het koor zingt vijfstemmig.
- Dikke Bep zingt bijna een octaaf lager, met een berekende hese stem erdoor (`stem`).

## Afspelen

Er zijn 24 stemmen. Die lopen door een beetje galm en een begrenzer, zodat een koor niet overstuurt. De positie op straat bepaalt links of rechts. De geluidssessie is `.playback`, dus de stilteschakelaar dempt de app niet; dat is een bewuste keuze.
