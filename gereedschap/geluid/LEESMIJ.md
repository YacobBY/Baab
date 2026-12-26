# Het geluid van Baab

Hier wordt alles gemaakt wat klinkt, behalve de stemmen (`gereedschap/stem/`). Alles is uitgerekend: geen opnames, geen samples, geen muziek van anderen. Nodig: Python 3
met numpy, scipy en matplotlib, en ffmpeg met libvorbis.

    gereedschap/geluid/maak.py               # alles opnieuw -> spel/geluid/ en lijst.json; een paar tellen. Twee keer maken geeft dezelfde bestanden
    gereedschap/geluid/maak.py plop brom     # alleen deze
    gereedschap/geluid/keur.py               # meet de bestanden na, tekent ze, en maakt tmp/geluid/luister.html: een vel om te luisteren
    gereedschap/geluid/oren.py plop          # twee modellen luisteren mee: waar lijkt dit op? (eerst een keer: oren.py haal; wat het nodig heeft staat bovenin)
    gereedschap/geluid/meng.py <map>         # hoe het klinkt als er gespeeld wordt, alles door elkaar: op een opname van gereedschap/spel/speel.mjs --geluid <map>

| bestand | wat |
|---|---|
| `klank.py` | de bouwstenen: toon, geruis, stem, snaar, galm, luidheid, wegschrijven. Van Leesspel |
| `effecten.py` | de korte geluidjes die Baab van Leesspel leent, met dezelfde recepten |
| `stad.py` | wat Baab zelf heeft: de tonen van de letters, het brommen, de meeuw, de lichtjes, de poort, de bootjes, de film, het slot |
| `huis.py` | wat er klinkt op het plein, in de werkplaats en op het dak: de toeter, de ketel, vuur en thee, de fontein, deuren en luiken, de slurf, lichtjes boven de daken |
| `tuin.py` | verhaal 2, op de heuvel, in de tuin en bij het tuinhuis: de tonen van de vier nieuwe letters, vegen over nat glas, groeien en gieten, de klimop, de jojo, de brievenbus, de glazen, een kikker, een koe en een eend, Dana de dolfijn (`dolfijn_kek`, `plons_groot`), het kleintje dat naar beneden glijdt en verder kruipt, en Stip die niest |
| `boek.py` | verhaal 3, het grote boek en je boekje: een bladzijde die omslaat, en een schrift dat open en dicht klapt |
| `trap.py` | verhaal 3, bij de grote trap: het luikje, boeken die achter de deur omvallen, de wijzer die piept, een lantaarn per tree, de deur, en de leeuw die snurkt (van dichtbij en van ver). Met zijn eigen laag: `trap`, de stad ver weg |
| `leeszaal.py` | verhaal 3, in de leeszaal: het elastiek en het dikke boek, boeken die omvallen, vier lampen, het gordijn, het bord dat draait, de koektrommel, de pen, de sok; en de laag `leeszaal` |
| `sfeer.py` | de lagen die rondlopen: `zee` (de kade), `plein`, `binnen` (de werkplaats), `dak`, `nacht` (als het donker is), `heuvel` (ook bij het tuinhuis) en `tuin`. En `vuurtje`: dat is geen plek, maar klinkt over een laag heen (`Geluid.lus`) |

**Een geluid erbij:** een recept in `stad.py`, `huis.py` of `tuin.py`, `maak.py <naam>`, `keur.py`. Meer hoeft niet; `lijst.json` volgt vanzelf. Een geluid dat er niet is blijft in het spel stil.
**Luisteren** doe je op het vel dat `keur.py` maakt: elk geluid los, en bovenaan knoppen voor de toeter en het roepbord met de stem erbij, en elke laag zo zacht als in het spel.
**Een laag erbij:** hetzelfde in `sfeer.py`. Het spel zet de laag van een plek zelf aan (`geluid` in `plek.json`); wordt het daar nacht, dan zegt het verhaal `Geluid.sfeer("nacht")`.

## De tonen van de letters

Alif b4, Baa d5, Noen e5, Raa g5: `Geluid.speel("letter_baa")`. Zo na elkaar (lang, kort, kort, lang) zijn ze het begin van het liedje van de stad. Dat liedje zit ook in de
titeldeur, de film en het slot van een hoofdstukje. Elk woord krijgt vanzelf zijn eigen wijsje; baabaa is de roep waarmee elk kind zijn papa roept. Alles staat in dezelfde
gewone ladder (g a b d e), dus een letter past ook over een lichtje of het akkoord van de poort heen.

De letters van verhaal 2: Taa a5, Jaa b5, Waaw a4, Daal g4. In die volgorde, weer lang, kort, kort, lang, zijn ze het tweede stukje van het liedje. Het eerste klimt en blijft open, dit komt thuis op de g. Zo is
*daar* (huis: daal alif raa) g b g, het akkoord van thuis, en klinkt *toet* (taa waaw taa) als een hoorn: hoog, laag, hoog. Elke letter doet er iets bij dat bij hem past: bij Taa tikken twee glazen, Waaw zingt
*oe*, Daal komt in twee treden omlaag, en Jaa wipt op en neer als een jojo.

## De toeter en het roepbord

`toeter_kort` en `toeter_lang` zijn dezelfde hoorn op dezelfde toon (d4 met g3 eronder), en altijd even hoog: alleen de lengte verschilt, want dat is wat het a-streepje en Alif leren. Ze zijn gemaakt om
onder een stem te klinken, samen met `stuk_ra` of `stuk_naa`; hoe hard, en dat ze op de klinker beginnen, staat in `docs/BOUW.md`, bij Geluid. Is die opname er niet, dan klinkt alleen de hoorn. Zonder streepje: `toeter_pfff`.
`roepbord_dreun` heeft twee stoten, 0,45 s na elkaar, zoals *baa-baa*, en daarna drie keer de echo van het plein. Hij gaat nergens omlaag: een koperen toon die zakt klinkt als "mis".

## De film van het begin

Vier stukken die over elkaar heen beginnen. In het stuk zelf telt de tijd vanaf het begin van het bestand.

| wanneer | geluid | duurt | wat er wanneer klinkt |
|---|---|---|---|
| 0,0 s | `film_nacht` | 6,2 s | de zee; vanaf 0,6 s het liedje als speeldoos, de laatste noot op 4,3 s |
| 5,6 s | `film_uit` | 4,2 s | de lamp flakkert op 0,35, 0,75, 1,0 en 1,45 s; vanaf 1,75 s loopt het liedje leeg; uit op 3,0 s |
| 9,2 s | `film_vlucht` | 6,7 s | schrik op 0; de zwerm stijgt tot 3,7 s en blijft dan hangen |
| 15,4 s | `film_ochtend` | 9,6 s | het wordt licht; meeuw op 2,4 s; het liedje van 4,0 tot 7,5 s; de sloep tegen de kade op 8,1 s |

Slaat een kind de film over: `Geluid.demp(true)`, een kwart tel wachten, `Geluid.demp(false)`. Dan is alles wat nog klonk zacht weg.

## De regels (keur.py meet ze)

- **Elke soort zijn eigen luidheid**, en altijd zachter dan een stem (`LUIDHEID` in `effecten.py`). Klinkt er een stem, dan zakt al het andere nog eens 8 dB.
- **Niets is schel:** `tem` haalt van elk geluidje het deel tussen 2,5 en 6 kHz terug.
- **Ook op een telefoon te horen:** een kleine luidspreker geeft onder 400 Hz bijna niets.
- **Geen klik** aan het begin of het eind, en elke noot klopt op een paar honderdste na.
- **Niemand schrikt.** Niets springt in een vijftigste tel meer dan 24 dB omhoog. Zo hoog kwam alleen `klik` uit hoofdstukje 1; wat er daarna bij kwam blijft onder de 15. Wat met een bons eindigt (een luik, de kast, de poort) hoor je
  aankomen: eerst het scharnier of de zwiep, dan pas de bons.
- **Een grens per verhaal,** want elk verhaal is een eigen pakket. Verhaal 1 blijft zonder de lagen onder 650 kB: hoofdstukje 1 had 390, alle vijf samen 614. Verhaal 2 blijft mét zijn lagen onder 400: het is er ruim 300. Verhaal 3 mag er 650 hebben: het heeft vier lagen in plaats van drie, en drie plekken waar bijna alles een eigen geluid heeft. Elk Ogg-bestand heeft een kop van 3,5 kB; een kort geluidje is dus nooit kleiner. Een laag is 55 tot 60 kB.
- **Een ander aantal puntjes klinkt nooit als iets dat mis is:** `lichtje_op` gaat omhoog en blijft hangen, als een vraag.

## Waarom het zo gemaakt is

Er kon bij het maken niemand luisteren. Daarom luisterden er twee modellen mee die geluid herkennen (AST en CLAP; `oren.py`). Of het MOOI is moet een mens nog zeggen. Wat ze leerden:

| geluid | klonk eerst als | nu |
|---|---|---|
| slapende letters | een mug: gelijkmatig, met geruis erdoor | neurien: losse hm's, elk met een zuchtje, en een toon die nooit helemaal stilstaat |
| een plank, de poort | een trommel: zuivere tonen die naklinken | kloppen op hout: tonen die niet bij elkaar passen, kort, en veel doffe klap |
| water | geruis: ruis met een golf erin | stromend water: honderden kleine belletjes per tel, elk met een eigen toon |
| een lichtje dat vliegt | een kat: een toon die op en neer glijdt | glinsteren: een rijtje kleine klokjes |
| de meeuw | gekrijs, en van ver een kraai | een meeuw die "aaa!" roept, vlakbij (`krijs`) en ver weg (`meeuw`) dezelfde |
| water dat in de ketel of een glas loopt | een kikker: een smalle toon die klimt | gieten: 200 losse bellen per tel, met de klimmende toon er heel zacht onder |
| de ketel die fluit | een spook: een toon die langzaam omhoog glijdt en trilt | een stoomfluitje: een kort fuut, en dan een vaste toon |
| de ketel die rammelt | een telefoon: veertien tikken in een vaste maat | blik: acht tikken, geen twee even ver uit elkaar |
| een laken in de wind | schoten: losse klappen | wup, wup: de wind die harder en zachter blaast, zonder een klap |
| een lucifer | een zweep: een korte zwiep | eerst een derde tel krassen, dan pas het vlammetje |
| een briefje dat openvouwt | een fototoestel: een paar losse klikken | gekraak: negentig kleine knakjes in drie golven |
| iemand die snurkt | een rits of een windvlaag | een keel die zo'n zeventig keer per tel klappert, nooit gelijk, en een fluitje eruit |
| het roepbord | "fout": twee koperen tonen die zakken | een open akkoord op hout |
| een koe, ver weg | monniken die zingen: een stem met de mond van een mens | een koe: haar keel is zo lang dat er elke 450 Hz een klank bij komt, negen in totaal |
| een kikker | een kraai: te hoog | kwaak: een lage keel die vijftig keer per tel klappert |
| bijen in de tuin | een mug bij je oor, en een auto die langsrijdt | bijen: laag en rond, elk apart, en blaadjes die los van elkaar ritselen |
| twee glazen | een belletje: het klonk te lang na | tik: na een zesde tel is het weg |
| Stip die niest | een zucht, of een zwiep: eerst lang ademhalen, en dan een ts die overliep in een lange "joe" | ha, tsjie: kort en hees, dan even niets, een ts van een zesde tel, en maar een tiende tel stem. Het eerste model noemt nu zelf *Sneeze* als eerste (0,15; het was 0,03, met een zucht op 0,18), ook door een kleine luidspreker en iets hoger of lager |
| een vuurtje | wind en regen: te veel geruis | geknetter met bijna niets eronder, en af en toe een blokje dat knapt met vonkjes erna |

Van de ketel tot en met het roepbord is van 24 december 2026, en wat eronder staat van die avond; Stip die niest is van de nacht erna. De getallen in die recepten zijn gezocht: tientallen tot honderden pogingen per geluid, en de twee modellen kozen. Van het laken, de slurf, de lantaarn en het smakken weten
ze nog steeds niet wat het is: luister die het eerst na.
