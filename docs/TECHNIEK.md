# Wat er technisch vaststaat

Per onderwerp staat eerst wat er **nu in het spel** zit. Daaronder staat kort wat de **proef** uitwees: die proefjes zijn van 23 december 2026, van voor er iets gebouwd was, en staan in `klad/`. Wat gemeten is staat er met een getal bij; de rest is een advies. Hoe de stukken op elkaar passen staat in `BOUW.md`.

**In welke browsers:** alle vijf de hoofdstukjes van verhaal 1 zijn van begin tot eind gespeeld in Chromium 148, Firefox 150 en WebKit 27 (waar Safari op draait; op een Mac, met een echte grafische kaart), met een nagedaan kind dat tikt, schrijft en roept: hoofdstukje 1 op 23 december 2026, de andere vier op 24 december (`gereedschap/spel/speel.mjs` en `andere-browser.mjs`). Met het echte oor erbij is dat in Chromium voor alle vijf gedaan, en in Firefox en WebKit alleen voor hoofdstukje 1. Alle 35 hoofdstukjes speelden op 27 december in één keer achter elkaar uit in Chromium (390 bij 844), in 2 uur en 5 minuten; die van verhaal 7 ook elk in Firefox en WebKit. Dat was nog zonder de ronde letterbroden in hoofdstukje 24: die is daarna apart gespeeld. **Nog niet nagekeken:** een echte telefoon of tablet. Er heeft ook nog geen kind mee gespeeld.

**Safari** vroeg twee dingen. De koppen COOP en COEP, die Leesspel voor zijn oor nodig heeft, zitten er niet meer in: Safari weigerde er een werker om, en dan was het oor er pas bij een tweede poging. En een iPhone laat een pagina zwijgen als het schuifje op stil staat, tenzij ze zegt dat het om het geluid gaat (`navigator.audioSession`): `toestel.js` zegt dat, en `oor/microfoon.js` zegt het anders zodra de microfoon opengaat, want anders geeft Safari hem niet. Op een echte iPhone is dat nog niet geprobeerd.

## Motor
**In het spel.** Godot 4.7.2 in de browser, met de eigen kleine bouw van Leesspel (`gereedschap/godot/`): 18 MB, 4,8 MB over de lijn. Die houdt de uitgebreide tekstserver aan boord, en die is hier onmisbaar: letters aan elkaar, de vier vormen, lam-alif (لا), klinkertekens op hun plek, van rechts naar links.
- **Elke letter licht los op terwijl het woord aan elkaar blijft.** `spel/kern/schrift.gd` vormt het hele woord een keer, en tekent daarna elke letter apart in kunstpixels, met zijn eigen kleur en zijn eigen stand. Klinkertekens horen bij de letter ervoor (Unicode 064B tot en met 0652).
- لا is een teken voor twee letters: die lichten samen op.
- Een gewone knop of ballon kan ook Arabisch laten zien (`hoofd.gd` zet de letter van de borden achter de drie andere). Waar je dan op let staat in `LENEN.md`, hoofdstuk 2.
- **Lees een plaatje nooit terug uit de grafische kaart** (`ImageTexture.get_image()`) terwijl er gespeeld wordt. Op een computer kost dat niets, in de browser 0,3 tot 1 ms per keer, en voor een gouden letter gebeurde het honderden keren: 163 ms voor een letter, en 349 ms voor de twee bootjes. Er wordt nu gerekend met een `Image` in het geheugen (8 ms, en niet meer te meten).
- **Wat er achter de deur ligt wordt al klaargezet terwijl het spel nog laadt** (`Hoofd.laad_vooruit`, en `vooruit()` van het hoofdstukje): de wereld, de bootjes, de film, het tekenvlak en het bord. Vroeger bleef het beeld na de tik op de deur 0,9 s stilstaan, en in een browser die vier keer zo traag is gezet 2,6 s; nu nergens meer langer dan 0,3 s. Het laden duurt er zelf iets langer door. De letters en het bord van hoofdstukje 1 komen daarom pas als het beginscherm er al staat (`EERST_KLAAR`): dat scheelt een derde tel wachten op een browser die vier keer zo traag is.
- **Van plek naar plek lopen hapert niet.** Een nieuwe plek opbouwen kost 5 tot 35 ms, en op een vier keer zo trage browser 20 tot 70. Van de tik op een uitgang tot je er bent duurt het anderhalve tel (dat is het lopen zelf), en geen beeld duurt langer dan 0,09 s. De plekken en dieren van een hoofdstukje blijven daarom in het geheugen (`Platen.houd_vast`). Ze worden klaargezet tijdens het laden of het slot ervoor (`Reis.vooruit`). Waar een plaatje niet doorzichtig is, voor de tikken, leest het spel uit het bestand zelf (`wereld._uit_bestand`): 3 tot 30 ms per vel. Eerst kwam dat uit de grafische kaart; dat kostte daar 0,06 tot 0,24 s per vel, en op een drukke computer zonder grafische kaart 0,8 s, midden in het slot.
- **Het spel komt in pakketten binnen.** Het eerste is wat het beginscherm en hoofdstukje 1 nodig hebben; de rest van verhaal 1 komt vanzelf zodra het beginscherm er staat, en verhaal 2 daarna. Zo wordt het begin niet trager van een hoofdstukje erbij. Hoe het gaat staat in `BOUW.md` ("Een uitgave heeft drie pakketten"), wat het scheelt hieronder bij "Vlug en licht". Alleen het hoofdstukje waar het kind is wordt vooruit klaargezet.
- **Het eerste bezoek begint meteen met de twee grote bestanden** (`shell.html`, en `waker.js` neemt ze over), nog voor de rest van de pagina er is. Op een lijn met een tiende tel vertraging en 1,5 MB per tel scheelt dat een halve tel. Wie er al eens was heeft ze op zijn toestel.
- **Het spel start in stukken** (`spel/start.gd`). Eerst deed de motor alles in een keer: op een browser die vier keer zo traag is stond de pagina 7,8 s stil, en kon een kind op het wachtvel niets. Nu staat ze hoogstens 0,5 s stil, op een keer na: de motor zelf (1,8 s). `hoofd.gd` noemt de regie daarom niet bij naam, want dan komt bijna elk script in een keer mee.

**De proef** (`klad/woord.gd`) tekende een woord rechtstreeks uit het lettertype, elke letter in zijn eigen kleur. Zo bleek dat het kan.

## Vlug en licht
Gemeten op 24 december 2026 met `gereedschap/spel/meet.mjs`, in Chromium op een computer, met een lijn en een processor die trager gezet zijn. Vier keer zo traag is ongeveer een goedkope telefoon. Op een echte telefoon is nog niets gemeten.

**Het eerste bezoek.** Zoveel tellen duurt het tot het beginscherm er staat en het kind op de deur kan tikken; het midden van vijf keer, om de beurt gemeten:

| lijn | alleen hoofdstukje 1, de uitgave van 24 december (6,9 MB) | alle vijf in een pakket (10,0 MB) | in twee pakketten (7,0 MB, en 3,2 erna) |
|---|---|---|---|
| 1,5 MB per tel | 6,7 | 8,8 | 6,8 |
| 3 MB per tel | 4,4 | 5,6 | 4,4 |
| 10 MB per tel | 2,9 | 3,3 | 2,8 |
| 1,5 MB, en vier keer zo traag | 10,6 | 13,2 | 11,2 |
| 3 MB, en vier keer zo traag | 8,4 | 9,9 | 8,7 |
| 10 MB, en vier keer zo traag | 7,1 | 7,6 | 6,9 |

Van de tik op de deur tot het kind binnen is duurt het in alle drie even lang: 3,8 tellen, en dat is Stip die hallo zegt en de deur die opengaat. Het tweede pakket is er een paar tellen na het beginscherm; een kind heeft het pas nodig als hoofdstukje 1 uit is. Zonder grafische kaart (`BAAB_KAART=nee`) duurt alles een halve tot anderhalve tel langer, met dezelfde verschillen. Met een processor die vier keer zo traag is gaat meer dan de helft van de tijd naar de motor en het inlezen van de scripts, en die worden er met elk hoofdstukje wat meer. Wat hoofdstukje 1 niet nodig heeft laadt daarom pas daarna (`DAARNA` in `hoofd.gd`). En sinds deze meting komen ook de letters en het bord van hoofdstukje 1 pas als het beginscherm er al staat (`EERST_KLAAR`).

**Met verhaal 2 erbij** (24 december 's avonds, met een nagemaakt hoofdstukje 6): het eerste bezoek gaat van 6,95 naar 7,03 MB. Wat erbij komt zijn vooral de scripts die een ander script bij naam noemt, de zinnen en de streken van de nieuwe letters; die zitten in het eerste pakket. Het tweede pakket blijft 3,2 MB. `verhaal2.pck` is met al het beeld en geluid, maar zonder de stemmen, 1,0 MB over de lijn. Een zin is ongeveer 14 kB: met alle 229 zinnen erbij wordt het ruim 4 MB.

**Met verhaal 3 erbij** (25 december 's nachts): zolang er geen hoofdstukje 11 is zit er niets van verhaal 3 in het spel, en is het eerste bezoek 7,11 MB; dat was 7,08. Wat erbij komt zijn de woorden, de streken van vier letters, en wat het bord, het tekenvlak en de balk erbij kunnen; de zinnen van een verhaal dat er nog niet is laat `splits.py` weg. Met een nagemaakt hoofdstukje 11 en 12 wordt het 7,12 MB. `verhaal3.pck` is met de drie plekken, de leeuw, de haan, het boek en de eerste stemmen 1,7 MB over de lijn. Er missen dan nog ongeveer 180 zinnen: dat wordt ruim 4 MB.

**Met verhaal 4 erbij** (27 december 's nachts, met een nagemaakt hoofdstukje 16): zolang er geen hoofdstukje 16 is, is het eerste bezoek 7,24 MB, net als ervoor; de tonen van de vier letters blijven er dan ook uit. Met een nagemaakt hoofdstukje 16, de strandpoort en de eerste stemmen wordt het 7,27 MB, en is `verhaal4.pck` 0,45 MB over de lijn. Verhaal 3 begint ook als dat pakket nooit komt (`verhaal4=nee`).

**Met verhaal 5 erbij** (27 december 's nachts, met een nagemaakt hoofdstukje 21): zolang er geen hoofdstukje 21 is, is het eerste bezoek 7,29 MB, en dat blijft het ook als het er is. Bij de eerste meting van verhaal 4 was dat 7,27; wat erbij kwam zijn de woorden, de streken en wat er aan het begin van elk hoofdstukje is. `verhaal5.pck` is met alleen het nagemaakte hoofdstukje en de vier tonen 0,03 MB. Verhaal 4 begint ook als dat pakket nooit komt (`verhaal5=nee`, gespeeld met hoofdstukje 16).

**Met verhaal 6 erbij** (27 december 's ochtends, met een nagemaakt hoofdstukje 21 en 26): het eerste bezoek is 7,30 MB, en `verhaal6.pck` is met alleen het nagemaakte hoofdstukje, de vier tonen en wat er al aan Arabisch is 0,09 MB. (Verhaal 5 was daar nog zonder zijn plekken en dieren.)

**Verhaal 5 en 6 bij elkaar** (27 december, 06:40, met de nagemaakte hoofdstukjes van tests/nep): de plekken, dieren en spelletjes van verhaal 6 zitten allemaal in `verhaal6.pck`, 1,60 MB door gzip, nog zonder de meeste stemmen. Het zwemvest en de meelvlekken van jij en Stip zaten eerst in het eerste pakket, omdat jij en Stip daar horen: 0,2 MB die niemand daar nodig heeft (7,50 MB in plaats van 7,31 voor het eerste bezoek). `splits.py` kijkt nu eerst of een houding met een eigen vel (`stip@zwemvest`) van een later verhaal is.

**Met verhaal 7 erbij** (27 december, half acht 's ochtends, met de nagemaakte hoofdstukjes 21, 26 en 31, het lampje, het trapgat en de druppels, en nog zonder plekken en dieren): het eerste bezoek is 7,34 MB (het was 7,31), en `verhaal7.pck` is 0,20 MB. Er zijn nu acht pakketten.

**Alles van verhaal 4 tot en met 7 bij elkaar** (27 december, kwart over negen 's ochtends; de echte hoofdstukjes tot en met 30, en nagemaakte van 31 tot en met 35): het eerste bezoek is 7,36 MB, en `verhaal7.pck` 4,54 MB met alle plekken, dieren, geluiden en stemmen. Acht nieuwe platen (`baba@deur`, `stip@leuning`...), de geluidslaag van het feest en de namen van Sabir en Zafir kwamen eerst in een eerder pakket terecht: `splits.py` moet elke nieuwe houding bij naam kennen, en kijkt nu bij een naam op een bord naar zijn laatste letter.

**Heel verhaal 4, 5 en 6 erin** (27 december, 09:20, met alle hoofdstukjes en stemmen): het eerste bezoek is 7,33 MB, en daarna 3,80 MB voor verhaal 4, 4,52 voor verhaal 5 en 4,52 voor verhaal 6. Hoofdstukje 26 tot en met 30 speelt achter elkaar uit in Chromium: gewoon, stil, zonder microfoon, met fouten, door elkaar (twee keer) en met het echte oor, op telefoon en tablet, in ongeveer achttien minuten. In Firefox en WebKit elk hoofdstukje apart. En 21 tot en met 30 een keer achter elkaar met het echte oor, op een tablet.

**De zee in de browser** (27 december, Chromium 148, Firefox 150 en WebKit 26.4, zonder grafische kaart, nagemaakt hoofdstukje 28 en 29): de wolken (`mist.gdshader`), het schuivende water (`stroom.gdshader`) en de wolken van de sleep zien er overal hetzelfde uit, zonder meldingen. Vier keer zo traag duurt een beeld op zee 17 ms, en 1 op de 100 langer dan 47. De wolken rekenden eerst voor elk beeldpunt acht keer een sinus uit, in drie lagen over elkaar; nu kijken ze twee keer in een plaatje van 64 bij 64. Op deze computers maakte dat niets uit, want ze hielden het al bij: het is voor een telefoon met een zwakke grafische kaart, en die is niet gemeten. Het langste haperen zit bij het begin van de sleep (0,35 tot 0,47 s, vier keer zo traag).

Hoeveel de pagina zelf rekent tot het beginscherm er staat hangt niet af van de lijn, en ook niet van wat de computer verder doet (`meet.mjs laden`, bij "rekent"): 1,88 tel voor de uitgave van 24 december, 2,11 met alles in een pakket, 2,06 in twee pakketten, en nu 1,92. Reken voor een trage telefoon vier keer zoveel.

**Haperen.** Het hele verhaal achter elkaar gespeeld, veertien minuten, vier keer zo traag: een beeld duurt gewoonlijk 17 ms, en 1 op de 100 langer dan 29. Negentien beelden duurden langer dan 80 ms. Vier daarvan zie je niet, want dan is het doek dicht. Vijf zijn er aan het eind van een hoofdstukje, als het volgende wordt klaargezet: hoogstens 0,28 tel, een halve tel nadat de knoppen er staan. Tikt een kind al op verder voor dat klaar is, dan duurt het inlezen een halve tel aan een stuk; daar gaat sindsdien eerst het doek voor dicht (`_doek_voor` in `hoofd.gd`). De andere tien zijn het moment dat er een tekenvlak opengaat of een letter wakker wordt: hoogstens 0,13 tel. De nacht op het dak hapert niet, en de toeter ook niet meer. Wat er te herstellen was:
- **Elk beeld wachtte op de grafische kaart.** Zet de motor een beeld op het scherm, dan vraagt hij eerst of de schaar aanstaat (`getParameter(SCISSOR_TEST)`, in het stuk van Emscripten dat het beeld overzet). Chrome houdt dat niet zelf bij, en wacht dan tot de grafische kaart met alles klaar is. De pagina onthoudt het nu zelf (`web/toestel.js`). Om en om gemeten, vier keer zo traag, op de heuvel van hoofdstukje 6: de pagina is per beeld 4,2 en 5,7 ms bezig, en dat was 10,0 en 8,2. Dat geldt voor elk beeld van het hele spel. Kijk bij zoiets eerst met de profiler van de browser: `getParameter` stond er bovenaan. Of het op een echte telefoon net zoveel scheelt weten we nog niet; Firefox en Safari houden zo'n vraag misschien al zelf bij.
- **Een letter met ogen werd elke keer opnieuw uitgerekend,** ook als hij al was klaargezet: 13 ms op een computer, en ruim een tiende tel op een trage telefoon. Dat gaf een hik bij het wekken van de letters, en als ze aan het eind zwaaien. Nu gebeurt het een keer per letter en maat (`letterfiguur.gd`).
- **Een zin die begint** kost 3 tot 4 ms, en 10 tot 14 ms op een toestel dat vier keer zo traag is.
- **Van het ene hoofdstukje naar het volgende**, in verhaal 2. Twee dingen hielden daar alles op: het inlezen van grote scripts, en een kind dat meteen op verder tikt, want dan stond er niets klaar. Oud en nieuw tegelijk gespeeld op een computer waar ook ander werk liep, vier keer zo traag, met een grafische kaart (25 december):

| beelden langer dan 80 ms | eerst | nu |
|---|---|---|
| van 5 naar 6, het kind wacht bij de knoppen: als de knoppen er staan | 663, 198, 185, 165 en 96 ms | 120, 90 en 82 ms |
| daarvoor, terwijl Stip haar laatste zin zegt | een van 127 ms | vijf, van 110 tot 223 ms: hier wordt nu ingelezen |
| hoe lang na de knoppen alles klaarstaat | ruim 12 tellen | 4,4 tellen |
| van 5 naar 6, het kind tikt meteen: zo lang blijft het doek langer dicht | driekwart tel | niet meer |
| van 6 naar 7, het kind tikt meteen: in hoofdstukje 7, tot de plons | 314 (het doek is dicht) en 147 ms (het bord met de twee lichtjes) | geen |

- **Een script inlezen kan de motor alleen in een keer,** en dan staat alles stil. `tuinwerk.gd` was 57 kB, en dat duurde 0,55 tot 0,8 tel, vier keer zo traag. Het zijn nu zeven bestanden, elk 0,04 tot 0,12 tel, met beelden ertussen, en een hoofdstukje leest alleen wat het nodig heeft (`VERHAAL_2` in `hoofd.gd`). Reken op een halve tot een hele milliseconde per kB op een gewone computer, en zes keer zoveel op een trage telefoon. Twee dingen maken het duurder dan het lijkt. Bouwt een script voort op een ander (`extends`), dan rekent de motor dat andere nog eens helemaal uit, de eerste keer: met de stukken op elkaar gebouwd duurde `tuin_ruilen.gd` 25 ms op een gewone computer, en naast elkaar 13. Daarom is er ook `ui/tekenvlak_kind.gd`. En wie een groot script bij naam noemt (`Bordwerk`) laat het dan ook nog eens uitrekenen: 20 ms. De hoofdstukjes zelf (36 tot 58 kB) gaan nog wel in een keer: 0,12 tot 0,2 tel, terwijl Stip haar laatste zin zegt.
- **Wat er in verhaal 2 nog hapert,** vier keer zo traag, op een computer waar het zo druk was dat alles anderhalf tot twee keer zo lang duurde: het inlezen van hoofdstukje 8, 9 en 10 zelf (0,35 tot 0,4 tel, in het slot ervoor, terwijl Stip praat); het geschilderde bord van hoofdstukje 10, na elke letter 0,1 tot 0,15 tel (`Streken._vergeet` rekent dan alle letters van het bord opnieuw uit, groot en klein); het woord baried in hoofdstukje 9 (0,17 tel, een keer); en het eerste beeld na een nieuwe plek (0,08 tot 0,12 tel).
- **Zo meet je dat:** `meet.mjs haperen <debug-bouw> --vanaf <bestand>:<stap> --slot 0 --tot <stap>`: het kind speelt het eind van een hoofdstukje, wacht zoveel tellen bij de knoppen, en speelt het volgende. Bij elk stuk dat klaargezet wordt staat zijn nummer in `vooruit()`. Meet oud en nieuw tegelijk, op dezelfde computer: is het er druk, dan duurt alles anderhalf keer zo lang.
- **Wie meteen op verder tikt,** of een raampje kiest, krijgt de rest van het klaarzetten tijdens het verhaal (`_zet_de_rest_klaar` in `hoofd.gd`): stuk voor stuk, met een kwart tel ertussen, en alleen als er even niets van het kind gevraagd wordt. In het begin van 6 geeft dat hier en daar een beeld van 80 tot 130 ms, terwijl Stip praat.
- **Meten kost zelf ook tijd.** De proefspeler vraagt steeds hoe het ervoor staat. Vier keer vertraagd duurt dat elke keer 10 ms, op een drukke computer 35 tot 65, en bij Waaw een kwart tel. `meet.mjs haperen` telt dat sinds de avond van 24 december niet meer mee: een kind vraagt nooit iets. Een debug-bouw is zelf ook trager: meet met een gewone. En kijk of de computer niet te druk is, want dan lijkt alles te haperen.
- **De spelstukken van verhaal 2** (vegen, groeien, lichtjes ruilen, het gat en instappen achter elkaar, `tests/nep/tuinstukje.gd`), vier keer zo traag en zonder grafische kaart: een beeld duurt 14 ms, en 1 op de 100 langer dan 25. In twee van de drie keer duurde geen enkel beeld langer dan 66 ms, en in de derde een langer dan 80: 95, toen het raam openging. Een uur eerder waren het er vijf, met 162 als hoogste. Het zat in letters die pas werden uitgerekend als ze in beeld kwamen: een letter met ogen 10 tot 14 ms op een gewone computer, een letter op het bord onder de hand 2 tot 4, en daar komen er vier of vijf tegelijk op. `Tuinwerk.vooruit()` doet dat nu vast, letter voor letter, terwijl het slot van het vorige hoofdstukje nog te zien is; voor het ruilen in 29 stukjes en voor het gat in 22, samen 0,15 tot 0,2 tel op een gewone computer en nooit meer dan 10 ms per stukje. `test_wat_klaarstaat_is_genoeg` kijkt of er niets vergeten is. Een plant uitrekenen kost 0,3 tot 0,8 ms: dat merkt niemand.
- **Het grote boek en je boekje van verhaal 3** (`tests/nep/hoofdstuk11.gd`), ook vier keer zo traag en zonder grafische kaart: een beeld duurt 16 ms, 1 op de 100 langer dan 32, en geen enkel langer dan 100. Eerst waren het er drie, tot 141 ms, bij het opengaan. Wat hielp: het papier en de kaft zijn elk een plaatje dat een keer wordt uitgerekend (een halve milliseconde op een gewone computer) in plaats van honderden vakjes per beeld; de kaft en de bladzijde komen niet in hetzelfde beeld; de volgende bladzijde ligt twee beelden lang onder de vorige, en is dan al uitgerekend als het kind omslaat; en `Boek.vooruit()` zet de letters klaar. Het zit in het pakket van verhaal 3, en het eerste bezoek wordt er niet groter van.

**Drie keer ander licht met één plaat** (de leeszaal, 25 december 2026). Andere plekken hebben voor de nacht een tweede achtergrond. De leeszaal heeft er een, met de lampen aan, en `zaallicht.gdshader` legt er een laag overheen die vermenigvuldigt. Zo kan er ook één lamp branden, loopt het licht mee met wie er loopt, en blijven de letters op de borden goud, want die liggen erboven. De plek is samen 72 kB. Met de lampen aan is de laag er niet, en kost hij niets; in het donker telt hij per beeldpunt hoogstens veertien lichtjes. Op een trage telefoon is dat nog niet gemeten.

**Geheugen.** Chromium gebruikt 240 MB bij het beginscherm, en 320 na alle vijf de hoofdstukjes achter elkaar. Het spel zelf gaat daarin van 38 naar 59, en zijn beeld van 38 naar 77. Luistert het oor mee, dan komt er 130 tot 240 MB bij. Een telefoon met 3 GB zou dat moeten kunnen hebben, maar op een echte is het niet geprobeerd. Het groeit niet door: een kind dat 160 keer een plek op liep gebruikte daarna precies evenveel, en wie na het eind hoofdstukje 3 nog eens speelt ook.
- **Elke maat letters kost vier MB.** Voor elke maat van een lettertype maakt de motor een eigen vel (op een telefoon 1024 x 1024, in het gewone geheugen en nog eens in de grafische kaart), en dat gaat nooit meer weg. Een hokje dat oplicht en de klank uit de toeter groeiden, en kwamen zo door tien tot vijftien maten heen: samen 30 MB in het gewone geheugen en 27 MB aan beeld, en elk nieuw vel gaf een hik. Laat een lettermaat dus nooit meelopen met een beweging: teken op een vaste maat, en laat het vlak groeien (`draw_set_transform`; `MATEN` in `bord.gd`).

## Hoe het scherm verdeeld is
Een telefoon van nu is ruim twee keer zo lang als breed. De plek vult de breedte, en eerst kreeg de balk onderin alles wat er dan nog over was: veel leeg papier, om een kleine ballon. Op 24 december 2026 zijn er drie verdelingen in het spel zelf getekend en naast elkaar gelegd: alles in de balk groter, alleen meer plek, en van allebei wat. Dat laatste is het geworden. Is alleen de balk groter, dan blijft er toch papier over, en het tekenvlak net zo klein; is er alleen meer plek, dan blijven de letters in de ballon zo klein als ze waren.

| op 390 x 844, in eenheden (het scherm is dan 360 x 779) | eerst | nu |
|---|---|---|
| de balk | 299 hoog, 38 % van het scherm | 216 hoog, 28 % |
| de plek | 480 hoog | 563 hoog: 62 kunstpixels lucht of muur erbij |
| het tekenvlak | 344 x 352 | 344 x 398 |
| de letters in de ballon | 22, en 38 als er staat hoe je iets zegt | 30, en 46 |
| de ballon | 254 x 94 | 344 x 93 |
| het hoofd van wie praat | 88 x 88 | 117 x 117: een beeldpunt is nu net zo groot als een van de plek |
| de twee knoppen | 48 x 48 | 54 x 54 |

- **Met de adresbalk van de browser erbij** is zo'n telefoon korter (412 x 784 is 360 x 685). Dan krijgt de balk alles wat er over is, en blijft de plek zoals ze was. Vanaf 698 hoog komt er lucht bij. Met een cameragat en een veegbalk is dat op 390 x 844 nog 39 kunstpixels.
- **Een korte telefoon en een tablet** houden de verdeling die ze hadden. Op 360 x 640 zijn alleen de letters groter: 26 in plaats van 22, als de zin zo past. Op een tablet 30 in plaats van 25, en daar is ook het hoofd 117.
- **De Arabische letter achter Andika** (voor een woord in een ballon) maakt elke regel van een Label 2,07 keer zo hoog als de letter in plaats van 1,44, ook als er geen Arabisch in staat. Daardoor pasten er geen twee regels van 26 in de ballon. Een `FontVariation` met een negatieve `SPACING_TOP` en `SPACING_BOTTOM` haalt dat er weer af (`Paneel._zet_letters`).
- **De lucht erboven** is een eigen plaat van 270 x 120 per plek, 0,5 tot 1,3 kB. Aan de platen die er al waren veranderde niets.

## Letters op het scherm
**In het spel** is het Arabisch `spel/letters/Bordletter-Bold.ttf`. Dat is Scheherazade New (SIL, OFL), vet en ingekort door `gereedschap/letters/letters.py`; "Scheherazade" en "SIL" zijn voorbehouden namen, dus die versie heet anders. Vet, omdat dun op een donker bord wegvalt. De Latijnse regel is Andika, de leesletter van Leesspel, van dezelfde makers.
- Van de vijf letters die naast elkaar lagen was dit de duidelijkste, met ruim plaats voor klinkertekens. Playpen Sans Arabic lijkt op handschrift, maar schrijft twee puntjes als een streepje, zoals volwassenen dat doen: verwarrend voor wie de puntjes net leert.
- Klinkertekens zijn klein: onder de 40 eenheden zijn ze op een telefoon slecht te zien. Leeswoorden dus groot; op het bord zijn ze minstens 72.
- **Een woord op een bord in een plek** (24 december, op het oog vergeleken: de acht woorden van de wand in de werkplaats, op zes maten naast elkaar): recht van voren is het vanaf lettermaat 14 te lezen, op een bord van 25 tot 45 kunstpixels breed. Schuin mee met een muur (`helling` 0,5) vallen dezelfde woorden tot maat 16 uit elkaar, en worden ze pas vanaf 18 goed. Daarom heeft de werkplaats een platte achterwand, en staan de woorden daar op 16 of meer.
- **Op een bord in de plek** is er maar ongeveer 40 bij 17 kunstpixels, en dan kosten de klinkertekens te veel: خُبْز past er mét zijn tekens op in lettermaat 12, en zonder in 18. Onder de 18 zijn de lijnen een beeldpunt dik en vallen ze weg. `spel/ui/opschrift.gd` laat de tekens daar weg bij woorden waar het kind alleen letters op wekt. De vijf leeswoorden hebben ze wel: die zijn voor zo'n klein bord met de hand getekend. Een letter die wakker wordt kost 0,2 ms rekenen, een heel bord de eerste keer 1 tot 3 ms (op een gewone computer).
- In een woord schuiven de puntjes van buren naar elkaar toe: in بيت lijken er drie op een rij te staan. De woorden zijn daarom uitgerekt met een verbindingsstreepje (tatweel, `ـ`): بَـيْـت. Dat laat ook goed zien dat de letters elkaar vasthouden. `gereedschap/woorden/spel.py` zet het erin.

### Een letter zonder zijn puntje
Het hele verhaal hangt eraan: **letters zonder hun puntjes, en de puntjes los als lichtjes.**

![rechts het gewone woord, in het midden zonder puntjes, links met losse lichtjes](beeld/lichtjes.png)

De foto is van de proef (`klad/lichtjes.gd`); in het spel gaat het net zo. In Scheherazade New is elke letter met puntjes gebouwd uit een romp en losse puntjes. Dus:
1. Vorm het gewone woord, met puntjes en klinkertekens.
2. Teken van elke letter met puntjes alleen de romp: hetzelfde teken met een ander nummer. Zo blijft alles staan waar het stond als er een lichtje bij komt, ook het streepje erboven.
3. Teken de lichtjes zelf, op de plek uit de tabel.

De tabel is `spel/letters/lichtjes.json`: het nummer van de romp en de plek van elk lichtje, per letter en vorm. Let op:
- De nummers horen bij precies dat bestand van het lettertype. `letters.py` maakt ze daarom samen: het ingekorte lettertype, en de tabel erbij.
- Twee puntjes van een letter zitten in het lettertype tegen elkaar aan. Het spel zet de lichtjes iets verder uit elkaar (`RUIM` in `schrift.gd`).

## Schrijven
**In het spel** (`spel/kern/schrijver.gd`, `spel/ui/tekenvlak.gd`) worden de romp en de puntjes apart beoordeeld:
1. Eerst gaan de kleine losse streken eruit: dat zijn de puntjes. De rest is de romp. Die wordt over de letter gelegd, en telt ook als hij groot, klein of scheef is.
2. Dan worden de puntjes geteld, en gekeken of ze boven of onder zitten. Een ander aantal is geen fout maar een andere letter, en dat is precies de grap van het spel. De tabel staat in `VERHAAL.md`, "Zo gaat een andere letter".
3. Twee puntjes die een kind als een streepje schrijft tellen als twee, maar pas als dat streepje minstens drie keer zo lang is als dik. Korter is het één uitgesmeerd puntje.
4. Welke kant een streek op gaat telt niet mee. Alleen in de gleuf doet dat ertoe: daar loopt het licht van de groene pijl af, en tikken is geen schrijven.
5. In een woord zit een letter vast. Zijn arm mag dan elke lengte hebben, en de losse vorm, zoals het kind hem leerde, is op een smalle plek ook goed: hij wordt daar smal.
6. Zijn er meer letters goed (in de lucht), dan wint wie het best past. Kan het ook nog een halve van de gevraagde letter zijn, dan gloeit eerst de rest, en is het pas na vijf tellen die andere: een halve Baa lijkt op Raa.
7. Een a-streepje is goed als het een streepje is, en boven de letter staat: schuin, plat, dun of wat krom maakt niet uit. Eronder is het een i-streepje. En alles met een lus is de oe-krul: ook een negen, een zes, een rondje of een kleine Waaw, want de lijn komt weer bij zichzelf uit en draait meer dan een halve slag rond.
8. Een letter in het midden van een woord is maar een bobbel op een lijn. Over elkaar leggen zegt daar weinig (slordig 65 van de 100 goed). Daarom kijkt het oordeel daar ook of er een lijn staat met aan twee kanten een arm, een top ertussen, en verder niets (slordig 88 tot 90).
9. Raa en Daal zijn met de hand bijna hetzelfde. Sinds Daal plat op zijn voet ligt (25 december 2026) heeft hij geen scherpe hoek meer, en zegt die niets. Wat ze uit elkaar houdt is waar begin, midden en eind liggen: bij Daal ligt het eind bijna onder het begin, Raa gaat ver naar links weg. Dat is gewogen met 7500 nagemaakte letters, ook van Daal zoals hij eerst was. Een goede Daal wordt 97 van de 100 keer goedgekeurd (met de oude voet 95), een goede Raa 95; een Raa bij Daal 11, en een Daal bij Raa 10. Met de oude Daal was dat 3 en 5. Beter gaat het niet: ook met alle punten van de streek erbij gaat het in 6 van de 100 mis. Strenger kan wel, maar dan krijgt een kind dat het goed doet een andere letter terug.
10. Mist er een stuk, dan gloeit het, en trekt het kind dat na. Dat gebeurt per poging hoogstens drie keer. Blijft het dan nog missen, dan waait alles weg en mag het opnieuw, en na twee keer komt er meer hulp: anders tekent een kind door tot het vlak vol is.

De streken komen uit het lettertype zelf (`gereedschap/streken/streken.py`), dus de gleuf ligt precies over de letter van het bord. Er zijn er 113: de acht van verhaal 1, de elf van verhaal 2, de tweeëntwintig van verhaal 3, de acht die er voor verhaal 4 bijkwamen (Sjien in vier vormen, Haa in drie, en het dubbel-teken), de twintig van verhaal 5 (Chaa, Djiem en Faa in vier vormen, Dhaal en Zaaj achteraan, Haa achteraan, de opgerolde Taa, het kleine Alifje, en Qaaf vooraan en in het midden), de zestien van verhaal 6 (de diepe Haa, Ajn en Ghajn in vier vormen, Qaaf los en achteraan, het vogeltje alleen, en de twee an-streepjes), de achttien van verhaal 7 (Saad, Daad, de dikke Taa en Zaa in vier vormen, en Jaa zonder lichtjes los en achteraan), en de letters die om de hoek komen kijken.

Gemeten met de nagemaakte kinderhand (`gereedschap/spel/test.sh schrijver`):

| | |
|---|---|
| goede letter goedgekeurd | 98,4 % van 957 |
| per vorm, elk 200 keer | los 98 tot 100 %; vooraan 98, in het midden 96,5 tot 98, achteraan 97 tot 99 %; het a-streepje en het i-streepje 100 %, de oe-krul 98,5 % |
| hetzelfde bij een kind dat anderhalf keer zo slordig is | los 84,5 tot 94,5 %, alleen Jaa 79; in een woord 86,5 tot 93 %; de drie klinkertekens 97 % |
| een tandje in het midden met armen tot drie keer zo lang als het zelf is | 92 % van 432 |
| Raa als er Daal gevraagd is, en andersom | 3 en 4,5 % goedgekeurd |
| met een veel te lange of te korte arm | 97 % van 360 |
| een van de vier, zonder te weten welke | 97,5 % van 240 goed herkend |
| op een heel bord, met de pijlen, de eerste keer | 71 van de 72; bij anderhalf keer zo slordig 67 van de 72 |
| een broertje met andere puntjes goedgekeurd | geen van de 450; 97 % wordt herkend als wie het wel is |
| een heel andere letter goedgekeurd | 3 van 1196, en bij Baa en Alif los geen enkele |
| de zeventien vormen van verhaal 3 (Kaaf, Laam, Miem, Sien, لا, en Baa, Taa en Noen achteraan) | 97,6 % van 1020; het minst Sien en Miem in het midden (85 en 92 %). Anderhalf keer zo slordig 87,3 % van 510 |
| een heel andere letter, met die van verhaal 3 erbij | 5 van 4968 |
| de acht vormen die het kind in verhaal 4 schrijft (Sjien, Thaa, Zaaj, Haa) | 98,5 % van 480. Anderhalf keer zo slordig 87,1 % van 240. Sjien in het midden, die op geen bord staat: 82 % |
| een heel andere letter, met die van verhaal 4 erbij | 2 van 688 |
| de elf vormen die het kind in verhaal 5 schrijft (Chaa, Djiem, Dhaal, Faa, Zaaj achteraan, de opgerolde Taa) | 97,9 % van 660. Anderhalf keer zo slordig 87,6 % van 330 |
| Chaa waar Djiem gevraagd is, en andersom, los en vooraan | 237 van de 240 herkend als de ander. Mogen ze allebei (in de lucht): 239 van de 240, en nooit door elkaar gehaald. Anderhalf keer zo slordig 210 en 217, en een keer door elkaar |
| een heel andere letter, met die van verhaal 5 (en 6) erbij | 1 van 1332 |
| de twaalf vormen die het kind in verhaal 6 schrijft (de diepe Haa, Qaaf, Ajn, Ghajn, het vogeltje alleen) | 99,3 % van 720. Anderhalf keer zo slordig 90,0 % van 360. De diepe Haa in het midden ging van 87 naar 98 %: het oordeel zocht zijn hoogste punt, en dat ligt op zijn platte kop bij elk kind ergens anders. Nu neemt het het midden van de kop |
| een heel andere letter, met die van verhaal 6 erbij | 0 van 908. (Eerst werd een Ghajn waar Chaa gevraagd was 13 van de 40 keer goedgekeurd: allebei een kop met een grote buik. Een letter zonder lichtje kreeg waar een lichtje hoort altijd een nadeel, en dat telde ook voor Ajn als zijn lichtje er al stond.) |
| de elf vormen die het kind in verhaal 7 schrijft (Saad, Daad, de dikke Taa, Zaa, Jaa zonder lichtjes) | 98,2 % van 440. Anderhalf keer zo slordig 82,7 % van 330; het minst Zaa in het midden (20 van de 30). Saad in het midden ging daar van 16 naar 26 van de 30: het oordeel zocht zijn armen naast het hoogste punt van zijn lus, en sneed zo zijn tandje eraf. Nu begint het links en rechts van de hele lus |
| een heel andere letter, met die van verhaal 7 erbij | 0 van 1336 |
| de dikke Taa en Zaa zonder stok | 232 van de 240 keer vraagt Stip naar de stok (eerst werd de trommel in een woord vaak een Saad). Eerst de stok, een korte, een die er net boven zweeft of erdoorheen gaat: in elke vorm minstens 26 van de 30 keer goed |
| de dunne broer waar de dikke gevraagd is, en andersom (Sien en Saad, Taa, Dhaal en Zaa, Daal en Daad) | 148 van de 160 herkend als wie hij is, en een keer voor de ander aangezien |
| de diepe Haa, Chaa en Djiem in het midden, in twee halen (tot de punt, en verderop verder) | mag er tot een achtste van de lijn tussen ontbreken, dan is hij af. Eerst telde de tweede haal als een lichtje zodra hij korter was dan 62 letterhonderdsten: dan gloeide er drie keer een stuk dat er al stond, en woei alles weg. Is er een groter stuk open, dan gloeit nu precies dat |
| de twee an-streepjes | 60 van 60 herkend; een streepje telt 60 van de 60 keer als een |
| drie lichtjes als een klein dakje, door de nagemaakte hand, elk 40 keer | 68 tot 100 %, het minst als het klein of scheef is; plat of heel klein telt het voor een of twee, en dan wacht het vlak op de rest |
| het dubbel-teken | 95 van 100 als erom gevraagd is (slordig 94), 92 als het kind zelf kiest; een ander teken wordt er 0 tot 3 van de 100 keer voor aangezien, gekrabbel 6 |
| Kaaf zonder krul | 20 van de 20 keer wacht het vlak op zijn krul; met een c, een z of een s in zijn buik is hij goed, met een stip niet |

**Kaaf** heeft als enige een losse streek die geen lichtje is. Bij hem zegt de plek wie het is: wat midden in de kar ligt is zijn krul, en vooraan is wat erboven hangt zijn arm (`KRUL_VAN` in `schrijver.gd`). De kar en de krul worden los van elkaar bekeken: de kar op de letter gelegd, en van de krul telt alleen dat hij krom is en groot genoeg. Een brede letter (Sien, Baa achteraan) is zelf al breder dan hoog: daar begint de arm naar zijn buur pas verderop (`BREDE_ARM`); zonder dat werd van Sien vooraan 13 van de 100 goedgekeurd, en nu 98. En de vier nieuwe letters hebben nooit een lichtje: staat er een, of hoort er bij wat gevraagd is een dat er nog niet is, dan gaat de letter met lichtjes voor. Anders werd een Noen zonder lichtje soms een korte Laam. Kent het kind de nieuwe letters nog niet, dan geeft het oordeel precies hetzelfde als ervoor: nagekeken met 5280 tekeningen. Met die letters erbij duurt een oordeel op deze computer 5 tot 10 ms (was 2 tot 5), en hoogstens 40.

**Een heel woord onder de hand** (`spel/ui/tekenbord.gd`, `spel/kern/streken.gd`) is hetzelfde bord als erboven, maar zo dichtbij dat er een vinger in past. De letters liggen op precies dezelfde plek als die van het lettertype en zijn van dezelfde streken als de gleuf, dus wat het kind schreef is meteen de letter. Een letter van dichtbij uitrekenen kost ongeveer 3 ms, het oordeel 8 tot 9 ms, en een van de vier herkennen 12 ms. Met de letters van verhaal 2 erbij is dat ongeveer hetzelfde gebleven (15 ms op zijn hoogst): de puntjes gaan voor, en letters met een romp die het kind nog niet kent worden overgeslagen.

**Een raam vol damp** (`spel/ui/damp.gd`, 24 december). Waar het glas open is staat in een masker: een beeld van een punt per kunstpixel dat tussendoor niet wordt schoongemaakt. Een vinger tekent er rood in, en tien keer per tel gaat er overal wat rood af, dus na vier tellen is het glas daar weer dicht. De letter komt er in het groen in en het spoor van de druppel in het blauw, en daar gaat nooit iets af. Het spel leest dat beeld nooit terug: dat zou elke keer op de grafische kaart wachten, en of een punt van de letter open is weet het tekenvlak zelf al. De wolken in de damp hebben zeven treden die met stippen in elkaar overlopen, net als de lucht van een plek. Per beeld kost het raam 9 ms, en het gewone tekenvlak ernaast 9 tot 11 (een draad, zonder grafische kaart, 720 bij 1280). Twee dingen om te onthouden: `SubViewport.disable_3d` bestaat niet in de kleine Godot, en dan blijft het beeld in de browser staan; en `CLEAR_MODE_ONCE` maakte het masker elke keer schoon in plaats van een keer.

**De oe-krul van dichtbij.** Boven een letter is hij 25 tot 50 eenheden hoog, kleiner dan een vingertop. Het bord onder de hand komt daarom zoveel dichterbij dat hij 105 tot 230 eenheden hoog is, op elke maat die we proberen. De letters worden daarvoor niet opnieuw uitgerekend maar vergroot getekend, zoals de plek bij inzoomen. Zijn streek is dunner dan die van een letter (7 in plaats van 10,5 letterhonderdsten): anders loopt de lus dicht. Klein op een bord in de plek is hij vijf bij zeven kunstpixels, met de hand getekend; uit het lettertype wordt het onder lettermaat 28 een veegje.

**De lichtjes blijven bij het streepje.** Kijkt het bord omhoog voor het a-streepje, dan vielen de twee lichtjes van Jaa er op 480 x 640 helemaal onder af, en op 360 x 640 en 540 x 720 half. Nu gaat het bord zoveel naar achteren als nodig is: daar wordt alles 0,78, 0,96 en 0,95 keer zo groot, op een gewone lange telefoon en een grote tablet blijft het zoals het was. Het streepje is dan nog minstens 50 eenheden lang, en dat is genoeg voor een vinger.

**Hoe zwaar het is.** Gemeten op een draad van een processor, zonder grafische kaart, op 720 bij 1280, met het vorige tekenvlak ernaast. Zoveel ms komt er per beeld bovenop de plek zelf:

| | niets doen | schrijven |
|---|---|---|
| het tekenvlak zoals het in hoofdstukje 1 online ging, in de gleuf | 27 | 28 |
| het tekenvlak nu, in de gleuf | 17 | 16 |
| een heel bord, in de gleuf | 27 | 25 |
| in de lucht, uit het hoofd: bij nacht · overdag | 1 · 7 | 8 · 12 |
| met de kwast | | 21 |
| het leitje van de toeter | | 17 |

Het licht wordt nog steeds een beeldpunt per kunstpixel gemengd, maar nu alleen waar er iets te zien is (`TekenLicht.Stuk`). Daardoor is schrijven over het hele beeld goedkoper dan het oude vlak.

**Nog te doen.** Iemand die Arabisch schrijft kijkt naar volgorde en richting. De andere letters en hun vormen in een woord: 22 letters hebben er vier, zes letters (ا د ذ ر ز و) twee. Begin en midden verschillen vaak alleen door het lijntje rechts, dus het zijn ongeveer 80 echt verschillende tekeningen, en veel daarvan zijn dezelfde romp met andere puntjes.

**De proef** deed hetzelfde met het tekenvlak van Leesspel en 28 ruwe letters uit het hoofd (`klad/letters-klad.json`): 97 % van de goede letters goedgekeurd en geen heel andere, maar ook 22 % van de broertjes met andere puntjes. Daarom tellen de puntjes nu apart.

## Luisteren
**In het spel** (de map `oor/`, gemeten op 23 december met `oor/proef/meet.mjs`) vergelijkt het oor op klank en niet op letters, met een eigen toevoeging aan tinyasr (GPL-3.0-or-later) en zijn Arabische model (31 MB; `oor/haal-modellen.sh` haalt het op, op een vaste versie). Bij elk woord staat hoe goed het minstens moet passen, en een paar klanken die erop lijken en waar het van moet winnen. Op kinderen waar niet op is afgesteld, met ook de zachte en onduidelijke opnames: Alif 89 %, Baa 89 %, *baab* 95 % de eerste keer goed; juffen en meesters die het klassiek uitspreken 97 tot 100 %. De rest is meestal "een stem", en dat is in het spel ook genoeg. Zegt een kind iets anders, dan telt dat bij Alif in 2 %, bij Baa in 9 % en bij *baab* in 11 % van de gevallen toch als goed; met alleen een grens was dat 10, 21 en 17 %. Het is een oor om te antwoorden, geen toets. Kiezen tussen twee bootjes is op 24 december ook in het spel zelf gespeeld, in Chromium, met het echte oor en de opnames van Stip: vraagt het verhaal om Alif en roept het kind "raa", dan komt het bootje van Raa. Sinds de letters een Arabische stem hebben is het nog eens gedaan: het nagedane kind roept met die opnames, en alle 33 keer dat het in het verhaal iets hardop zegt was het meteen goed. De kinderen in de opnames waar het oor op gemeten is spreken thuis Arabisch; een kind dat thuis Nederlands spreekt is niet gemeten, en een echte telefoon ook niet. De hele tabel staat in `oor/LEESMIJ.md`.
- **Het oor is dicht zolang het spel zelf iets zegt**, en nog een halve tel erna. Anders hoort het zichzelf.
- Er mag nooit iets van het oor afhangen, en het spel zegt nooit dat een klank fout was (`ONTWERP.md`, hoofdstuk 8).
- De kinderopnames zijn Abjad-Kids (Hugging Face, `Aziz-snoubra/Abjad-Kids`, MIT). Alleen het oor is ermee afgesteld en gemeten: ze zitten niet in het spel en niet in git, en de namen uit de bestandsnamen nemen we nergens over (`gereedschap/stem/online/LEESMIJ.md`).

**De proef** gebruikte hetzelfde model met het oor van Leesspel, dat op letters vergelijkt. Steeds drie kaartjes die op elkaar lijken, een poging:

| | goede | verkeerde | niets of onduidelijk |
|---|---|---|---|
| losse letternaam, echte kinderen (224 opnames, 75 kinderen) | 69 % | 5 % | 26 % |
| kort woord, echte kinderen (488 opnames, 79 kinderen) | 79 % | 3 % | 18 % |

Zonder de kaartjes als verwachting was het maar 36 en 39 %: geef dus altijd mee wat er kan komen. Harder maken van zachte opnames hielp bijna niets. Verwisseld werd vooral ش met س, خ met ح, en ت met ط.

## Baba, Rana en Nabil
**In het spel** zijn het ronde dieren, net als het konijn en Stip: gladde vormen die per beeldpunt getekend worden (`gereedschap/kunst/kern/dier_rond.gd`). Baba en Rana hebben de kop van de poes van Leesspel, Nabil is een slankere versie van de olifant. Gemeten op 24 december 2026:

| | in rust, in kunstpixels | houdingen | vel (png) | zoals het in het spel gaat |
|---|---|---|---|---|
| Baba | 46 x 64 | 35 | 84 kB | 75 kB |
| Rana | 42 x 43 | 29 | 47 kB | 45 kB |
| Nabil | 74 x 61 | 37 | 121 kB | 106 kB |
| Nabil zonder pet | 74 x 59 | 30 | 102 kB | 90 kB |
| vier portretten | 88 x 97 | 7 gevoelens | 44 kB | 38 kB |
| de losse platen | | 24 | 14 kB | 12 kB |

Ter vergelijking: het konijn is 49 x 58, en Stip 47 x 46 met haar oren en haar staart. Samen, met hun `.json`, is het 489 kB in git. Ze zitten in het tweede pakket: het eerste bezoek wordt er niet groter van. In het geheugen komt een vel pas als die figuur in beeld komt.
**Erbij voor verhaal 2** (in het derde pakket, dus niet in het eerste bezoek): Noera 41 x 37 en Yara 36 x 39 (40 en 44 kB), de tuinman 39 x 56 (70 kB, met zijn thee en zijn gieter nog 33 en 53), Rana met handdoeken 18, Nabil met het bankje 74 en met het pakje 57, Baba met de verf 15 en zijn sprong 4, drie portretten 27, en de losse stukjes 20 kB. Samen met de `.json` 0,55 MB. De drie zusjes blijven ook uit elkaar te houden voor een kind dat rood en groen niet goed ziet, en zelfs in grijs: nagerekend met een plaatje, want haar strik alleen was dan te weinig. Aan de vellen van verhaal 1 veranderde geen beeldpunt: na elke verandering aan het gereedschap zijn Baba, Rana en Nabil opnieuw gebakken en vergeleken. Dezelfde plaat bakken op een andere computer geeft precies hetzelfde bestand.
**De leeuw van verhaal 3** (in het vierde pakket) is de grootste: 88 x 113 achter zijn balie, en 104 hoog in de deur. Het vel achter zijn balie is 190 kB, dat in de deur 28, zijn ogen minder dan 1, en zijn twee portretten 22; met de `.json` erbij 0,29 MB. In het geheugen is het grote vel 5,7 MB, bijna twee keer dat van Nabil. Hij staat er alleen van voren op, en wat links en rechts gelijk is maar een keer: anders was het drie keer zo groot. Bakken duurt anderhalve minuut, op een drukke computer het dubbele: hij heeft bijna zeventig vormen, en 121 platen.
- **Een vel met hoogstens 256 kleuren** wordt als png met een vast palet bewaard. Dat verandert geen beeldpunt, en scheelt ruim een kwart (de olifant: van 136 naar 100 kB).
- **Een dier van Leesspel in dit spel zetten** kan nu met een klein bestand dat ervan erft. Nagekeken op het konijn: 120 platen kwamen er zo precies uit als ze al in het spel zaten.
- **Bakken** duurt 25 tot 45 tellen per figuur, alles naast elkaar een halve minuut. Een paar houdingen bekijken zonder te bakken duurt er twee (`keur.sh dier rana gaapt zit`).

## Stip
**In het spel** is ze een eigen springmuis: pruim met perzik, met een gouden stip aan haar staart (`gereedschap/kunst/kern/dieren/stip.gd` en `stip_portret.gd`). De eigenaar koos op 24 december 2026 voor een springmuis, en liet de rest aan ons. Gemeten op die dag:
- **Waarom pruim en goud:** niemand anders in het spel is paars, en haar stip heeft de kleur van de lichtjes van de letters. Er waren vier voorstellen; ze staan nog in de tabel `UITERLIJKEN`, en een andere letter in `UITERLIJK` maakt haar overal anders.
- **Haar gezicht** leek met een donker masker van voren op een aapje. Vier dingen maakten er een muis van: de lichte wangen lopen tot naast haar neus, haar snuit en kin zijn bijna wit, boven haar ogen staan twee lichte wenkbrauwstipjes, en de band ertussen is smal.
- **Maat:** 47 bij 46 kunstpixels met haar oren en haar staart, dus een kop kleiner dan het konijn. Midden in een sprong is ze 61 breed.
- **Lange poten op zo'n klein plaatje** zie je pas als de voeten zelf lang zijn, en licht. Dunne stokjes met een klein voetje eraan leken op een uitvalspas, en van achteren stond ze op een been. Nu heeft ze een dikke bil en een lange voet, zoals de kangoeroe van Leesspel, en staat ze van elke kant op twee voeten boven haar schaduw (`test_ze_staat`).
- **Haar stip** valt in elke houding midden op een beeldpunt (`_op_een_beeldpunt()`): anders is een bolletje de ene keer rond en de andere keer een blokje. Hij is elf beeldpunten breed, en alleen groter als ze schrikt, met een donkere rand: zo zie je hem ook op een witte muur en in de nacht.
- **Klein:** 48 houdingen van vier kanten, en 22 platen zonder staart (198 verschillende platen) in 79 kB, en acht gevoelens op haar portret in 14 kB. Bakken duurt 20 tellen.
- **Een sprong** is 15 voxels lang en 9 kunstpixels hoog, en duurt ongeveer een derde tel. Hoeveel het er worden rekent het spel vooraf uit: zo landt ze altijd precies waar ze heen moest.
- **Haar stip en de letters.** Elke gouden stip is hier het puntje van een letter. Een proef speelt elk hoofdstukje in echte tijd op drie schermen, en kijkt elk beeld waar die van haar hangt (`tests/stipproef.gd`). De eerste keer stond er 81 keer iets langer dan 0,7 tel niet goed: de stip vlak onder een letter of op een bord, haar staart voor de ogen van het konijn, of zij half buiten beeld. Nu 0 keer, ook op vier andere schermen. Een kind dat op alle hints wacht ziet nog een kort moment waarop ze voor het konijn langs wuift. Het meeste lost het spel zelf op, door haar staart naar de andere kant te laten hangen; op zestien plekken staan jullie een paar stapjes anders.
- **In de sloep** legt de film eerst 20 kunstpixels verder langs de kade aan, en drijft de sloep naar zijn plek zodra ze eruit springen: anders viel zij rechts buiten beeld. Ze zit voor de staart van het konijn: dan kan ze dieper in de sloep zitten, en is haar hoofd toch helemaal vrij.
- **In het donker** viel haar vacht weg tegen het muurtje op het dak. Zij krijgt daar meer licht dan de anderen (0,8 in plaats van 0,5 in `wereld.gd`). Dat werkt beter dan een licht randje om haar heen: dan bleef ze van binnen even donker.

## Stemmen
**In het spel** zitten veertien Nederlandse stemmen: Stip, Baba, Rana, Nabil, sinds verhaal 2 de tuinman en de zusjes (Noera en Yara samen een), sinds verhaal 3 de leeuw en de haan, sinds verhaal 4 de beer en de wasbeer, sinds verhaal 5 de bakker en de goudsmid, sinds verhaal 6 de ooievaar, en in verhaal 7 de wachter. Het zijn computerstemmen: VoxCPM2 (Apache-2.0), hetzelfde programma als bij Leesspel, op een eigen computer. Elke stem is ontworpen uit een omschrijving, dus van niemand. De eigenaar koos op 23 december 2026 die van Stip, en op 25 december die van de leeuw en de haan. De stemmen van de beer, de wasbeer, de bakker, de goudsmid, de ooievaar en de wachter kozen de bouwers; van elk liggen er drie klaar (`KEUZES.md`). Hoe een zin gemaakt en nageluisterd wordt staat in `spel/stem/LEESMIJ.md`.
- **Een letter of een Arabisch woord midden in een zin** zegt de Arabische stem, ook als de rest Nederlands is (zijn wens, 24 december). De Nederlandse stem zegt alleen wat eromheen staat.
- **Die Arabische stem** komt uit andere programma's: in verhaal 1 tot en met 3 grotendeels ElevenLabs en voor de rest SILMA TTS, en in verhaal 4 tot en met 7 Fish Audio Drama 3. Alleen SILMA TTS heeft een vrije licentie (Apache-2.0). Hoe dat gaat staat in `gereedschap/stem/arabisch/LEESMIJ.md`, en hoe zeker het is in `spel/stem/ar/HERKOMST.md`. Is er van een klank geen opname, dan blijft het daar stil en gaat het verhaal door.
- **Baba, Nabil, Rana, Noera en Yara** midden in een zin zegt het dier zelf, op zijn Arabisch. Het programma krijgt die naam met klinkertekens te lezen (`gereedschap/stem/arabisch.json`), en drie luisteraars die klanken opschrijven keuren precies dat stukje geluid.
- **Groot:** de 264 Nederlandse zinnen van verhaal 1 zijn samen 3,3 MB in 277 bestanden, 12,7 kB per zin. Per hoofdstukje is dat 0,8 MB voor het eerste, en 0,76, 0,72, 0,59 en 0,47 MB voor de volgende. De 243 van verhaal 2 zijn 3,5 MB, in 259 bestanden (bijna acht minuten geluid; de tuinman praat traag): 0,83 MB voor hoofdstukje 6, en 0,73, 0,68, 0,69 en 0,55 MB voor 7 tot en met 10. De 203 van verhaal 3 zijn 3,0 MB, in 223 bestanden (bijna zeven minuten): 0,6 MB per hoofdstukje. Alle zeven verhalen samen (27 december): ruim vijftienhonderd zinnen in 1694 bestanden, 22,8 MB. Het Arabisch is 3,3 MB: 416 geluiden, van alle 28 letters de naam, en de klanken, stukjes, woorden en groeten.

**Een zin met een gat erin** (24 december, `gereedschap/stem/stukken.py`). Los ingesproken klinkt "Hij heet" alsof de zin uit is. Daarom zegt de stem de hele zin, met de naam erin, en knippen we die eruit. Twaalf zinnen van Stip, elk twaalf keer:

| zo stond de naam in de tekst | de naam zat vast aan het Nederlands | schone pogingen |
|---|---|---|
| "Hij heet Baa." | 38 van de 48 | 9 van de 48 |
| "Hij heet... Baa." | 6 van de 48 | 28 van de 48 |
| "Hij heet, Baa." | 1 van de 48 | 33 van de 48 |

Het gaat mis bij een t, een p of een n vlak voor de naam: wie doorpraat maakt die niet af. Met een rust erbij hoor je hem wel, en het stukje houdt zijn wachttoon.

**Drie stemmen erbij zoeken** (24 december, `gereedschap/stem/ontwerp.py`). Baba 84 stemmen uit 7 omschrijvingen, Nabil 120 uit 10, Rana 288 uit 20. Van elk dier zeiden de beste 18 tot 26 negen zinnen uit het verhaal, en vier rijtjes met lastige klanken (ij, ui, eu, g, sch).
- **Een kinderstem scoort slecht bij de meter die zegt hoe natuurlijk iets klinkt** (UTMOS): 1,4 tot 3, ook als hij schoon is. Kies daar dus niet alleen op. Twee andere maten hielpen wel: een die ruis en vervorming hoort (DNSMOS), en een die leeftijd schat. Die laatste hoorde in de eerste ronde bij 74 van de 96 stemmen een kind, maar 60 van de 96 zaten boven de 400 Hz: dat piept. Een rustiger voorbeeldzin hielp (nog 23 boven de 400), en "a little girl with a small warm voice playing a cheeky kitten" gaf de stem die het werd: 295 Hz, en volgens die meter acht jaar.
- **Een heel lage stem** krijg je niet door er vaak om te vragen: van de 120 "very deep bass" kwamen er zes onder de 100 Hz.
- **Een programma dat vragen over een stem kan beantwoorden** (Qwen2-Audio) hielp niets: het noemde Baba een kind, en bijna iedereen "geen moedertaalspreker".
- **Uit elkaar te houden:** hoe erg twee stemmen op elkaar lijken, volgens een stemafdruk die niet meekoos (WavLM; dezelfde stem in een andere zin: rond de 0,9). Tussen haakjes hoeveel halve tonen ze schelen.

| | Baba | Rana | Nabil |
|---|---|---|---|
| Stip | 0,41 (13) | 0,89 (1) | 0,49 (19) |
| Baba | | 0,42 (13) | 0,58 (6) |
| Rana | | | 0,32 (20) |

Stip en Rana praten bijna even hoog, en dan hoort dat programma weinig verschil. Een andere stemafdruk (CAM++) wel: 0,39, waar Stip met zichzelf 0,75 haalt. En de meter die leeftijd schat hoort bij Stip een vrouw van 23, bij Rana een kind van acht.

Nog vier dingen die bleken:
- **Het voorbeeld bepaalt het tempo.** Baba moest traag praten, maar ging op 4,7 lettergrepen per tel: zo vlot als een gewone voorlezer. Met een voorbeeld dat een kwart trager is afgespeeld (de toon blijft gelijk; het werd uiteindelijk 0,78 keer het tempo) werd het 4,0, met minder verkeerd verstane woorden (0 in plaats van 2, op 24 zinnen) en bijna even natuurlijk (3,66 in plaats van 3,75).
- **Een lage stem valt weg uit een klein speakertje.** Laat je onder de 400 Hz niets door, zoals een telefoon, dan verliest Nabil 4,5 dB en de anderen 0,8 tot 1,5. Daarom krijgt hij 3 dB meer boven de 600 Hz, en klinkt hij in het geheel 1 dB harder (`helder` en `harder` in `stemmen.json`). Nu schelen ze door zo'n speakertje nog hoogstens anderhalve dB.
- **Een voorbeeld waarin de stem schrikt** (om "Rana! Niet van de leuning!" echt geschrokken te laten klinken) werd schreeuwen: hoe natuurlijk het klinkt zakte van 3,3 naar 1,9. Het gevoel komt nu uit het kiezen: uit de goede pogingen wint voor "schrik" een hoge en levendige, voor "sip" een lage en rustige.
- **Een woord dat hij niet kent:** "roetsj" werd "roetsje". Met "roetch" zegt hij het goed; gevonden met een luisteraar die klanken opschrijft in plaats van woorden.

**Twee stemmen erbij voor verhaal 2** (24 december). Voor de zusjes en voor de tuinman elk 120 stemmen, uit 10 omschrijvingen. Van elk zeiden de beste twaalf negen zinnen uit het verhaal, en de vier rijtjes. In geen van die 216 zinnen verstond Whisper een woord verkeerd.
- **De zusjes** moesten hoger klinken dan Rana en Stip. Van de 120 zaten er 54 boven de 400 Hz, en dat piept. De beste lagen tussen 340 en 380 Hz. Het werd 350: drie halve tonen boven Rana.
- **Hoe oud klinken ze?** De meter die leeftijd schat hoort in de zusjes een meisje van 14 tot 17, en in Rana een kind van 10. Hij wisselt wel: over vier zinnen vond hij de gekozen stem voor 0,38 een kind, over acht 0,84, en bij een andere ging het juist van 0,88 naar 0,46. Kies er dus niet op met minder dan acht zinnen. Twee stemmen die jonger klonken (9 en 12) waren minder duidelijk of leken meer op Stip.
- **De tuinman** moest oud klinken, en daar let geen van de cijfers op waar het gereedschap mee kiest. Volgens de meter die leeftijd schat klonk zijn eerste keus als een man van 46, en Baba is 55. De stem die het werd klinkt als 65. Hij is ook echt schorder: de sterkte van zijn stem trilt per slag 11 procent, bij acht andere 8 tot 10.
- **Zijn tempo.** Hetzelfde voorbeeld 0,84, 0,77 en 0,70 keer zo vlot afgespeeld gaf zinnen van 4,0, 3,7 en 3,4 lettergrepen per tel. Even natuurlijk (3,4, 3,3 en 3,4), en even goed te verstaan (0, 1 en 0 fout in 24 zinnen). Het werd 0,70: trager dan Baba (4,0).
- **Door een klein speakertje** zakt hij 3,6 dB; Baba 1,1. Daarom krijgt hij 2 dB meer boven de 600 Hz, en klinkt hij 1 dB harder, zoals Nabil.
- **Zo ver liggen de zes uit elkaar**, gemeten aan hun zinnen in het spel: hoe erg ze op elkaar lijken (CAM++; twee helften van dezelfde stem: 0,97), en tussen haakjes hoeveel halve tonen ze schelen.

| | Baba | Nabil | Rana | de zusjes | de tuinman |
|---|---|---|---|---|---|
| Stip | 0,33 (12) | 0,39 (17) | 0,49 (2) | 0,47 (5) | 0,21 (15) |
| Baba | | 0,42 (5) | 0,21 (14) | 0,25 (17) | 0,47 (3) |
| Nabil | | | 0,25 (20) | 0,36 (22) | 0,39 (3) |
| Rana | | | | 0,48 (3) | 0,26 (17) |
| de zusjes | | | | | 0,34 (20) |

WavLM, de stemafdruk die niet meekoos, hoort tussen de drie hoge stemmen weinig verschil (0,91 tot 0,96), en tussen Baba en de tuinman ook (0,90, en bij vijf andere kandidaten was dat 0,90 tot 0,94). Een kind hoort dat verschil vooral aan de toon en het tempo.

**Twee stemmen erbij voor verhaal 3** (25 december). Voor de leeuw en voor de haan elk 60 stemmen, uit 10 omschrijvingen. Van de leeuw zeiden er zeven negen zinnen uit het verhaal en de vier rijtjes, van de haan acht.
- **Fluisteren kan het programma.** Twaalf van de zestig leeuwen kwamen er helemaal gefluisterd uit, zonder toon. In 57 van de zestig verstond Whisper toch elk woord, ook in alle twaalf die alleen uit lucht bestaan.
- **Hoeveel lucht zit erin?** Dat zegt geen van de cijfers waar het gereedschap mee kiest: het zette de helderste bovenaan, en die klonk als Baba (0,75) en had niet meer lucht dan Nabil. Twee maten uit Praat zeggen het wel: hoe duidelijk de toon boven de rest uitsteekt (CPPS), en in welk deel van de spraak toon zit.

| | CPPS | deel met toon | woorden die het kleine oor (tinyasr) miste, in negen zinnen |
|---|---|---|---|
| Nabil, in het spel | 8,0 tot 9,3 | 0,63 tot 0,73 | |
| de tuinman, in het spel | 6,8 en 7,6 | 0,56 en 0,68 | |
| **leeuw-2** | 6,6 | 0,66 | 2 |
| leeuw-1 | 4,5 | 0,56 | 2 |
| leeuw-3, helemaal gefluisterd | 4,4 | 0,39 | 16 |

  Eerst zat leeuw-1 in het spel: hij fluistert, en er zit nog net genoeg stem onder om hem goed te verstaan. De eigenaar hoorde ze alle drie en koos op 25 december leeuw-2: lager, en met de meeste stem. Die is het nu.
- **Door een klein speakertje** verliest hij 4,9 dB, bijna zoveel als Nabil (5,4). Hij krijgt daarom hetzelfde: 3 dB meer boven de 600 Hz, en 1 dB harder. Dat was leeuw-1. Leeuw-2 krijgt het ook, en verliest, met dezelfde acht zinnen door een nagedaan speakertje, ruim 1 dB minder dan leeuw-1.
- **Hoog en schor.** Vraag je om een hoge, schorre man die omroept, dan komt er vaak geschreeuw uit: 19 van de zestig hanen zaten boven de 340 Hz. Van de gekozen haan (241 Hz) steekt de toon 11 dB boven het geruis uit, bij Stip is dat 20. Lager is schorder.
- **"Sst" zegt het programma als drie letters**, es-es-tee, en de luisteraars schrijven dan ook gewoon *SST* op. Van twintig pogingen was er een deel wel een echte. Je ziet het verschil aan waar het geluid zit: in een echte *sst* is geen enkel stukje laag genoeg voor een klinker, in es-es-tee een derde. `sis` in `gereedschap/stem/stem.py` meet dat, en `maak.py` keurt de letters nu af.
- **Uit elkaar te houden.** De leeuw lijkt het meest op Nabil, en die staan in hoofdstukje 14 samen voor de balie. Leeuw-2 lijkt minder op hem dan leeuw-1 (0,42 tegen 0,53, voorbeeld naast voorbeeld). Ze schelen maar een halve toon, dus het verschil zit in de lucht. Op de anderen lijkt hij 0,15 tot 0,34, en de haan op iedereen 0,21 tot 0,42.
- **De kaart hoeft niet op het oor te wachten.** Het tweede oor (tinyasr) doet vier tellen over een poging, op de processor. `maak.py` wachtte daarop; nu spreekt het intussen de volgende zin al in.

**Een Arabische stem die op Stip lijkt** (24 december, `gereedschap/stem/arabisch/`). Vijf stemmakers met een vrije licentie zeiden elke klank een keer, en drie luisteraars die niet meekozen telden hoe vaak ze de goede medeklinkers hoorden, van de 18 keer. SILMA TTS haalde 9,4 en lijkt op haar; twee andere haalden 11 tot 12, maar lijken niet. Vaak laten zeggen en dan kiezen maakt er 14,2 van. Mensen met een nette uitspraak halen op die meetlat 9,1: zo'n programma houdt van duidelijk, en zegt niet dat iets mooi klinkt. Hoeveel de stem op Stip lijkt: 0,69, waar Stip zelf 0,90 haalt en een vreemde 0,38.
- **Een letter moet uitklinken.** Bij een mens is "baa'" na de hamza 20 dB zachter in 50 ms, en 35 dB in 125 ms, en dan hoor je de kamer nog. De eerste versie was in 40 ms helemaal stil, en dat hoorde de eigenaar meteen: afgeknipt. Nu zakt de stem weg zoals bij mensen, met een heel lichte kamer erachter.
- **Een letter die laag zakt klinkt somber.** "Daal" zakte negen halve tonen. Eerst trokken we de toon daarom recht, en rekten we korte klinkers op. Dat maakte er een robot van, en dat hoorde hij ook. Nu wordt er alleen nog gekozen: uit bijna 3400 pogingen de klanken die vanzelf goed liggen. Aan 36 van de 43 is niets gerekt of verschoven. Die versie koos de eigenaar op 25 december uit drie.
- **Een woord moet het laatste zijn wat ze zegt.** De eigenaar hoorde de woorden "nog een beetje afgekapt op het einde". Ze kwamen uit een rijtje, of er was een staartje afgeknipt (*baaboen* werd *baab*): dan houdt de stem op volle sterkte op. Bij mensen is het einde van een los woord in 283 ms 40 dB zachter, bij ons in 180. Met het woord als laatste, en pas knippen waar het helemaal stil is, werd het 272. De laatste b laat dan zo zacht los dat een klein speakertje hem niet laat horen: alleen dat plofje is harder gemaakt. Drie luisteraars die nooit meekozen herkennen de vijf woorden nu iets beter dan eerst (een Koranluisteraar 78 in plaats van 68 %, Whisper 99, Qwen 100). Hoe het moet staat in `gereedschap/stem/arabisch/LEESMIJ.md`; `uitklink.py` daar knipt en meet.
- **Maar het was vooral te vlug.** Ook de woorden die uitklonken vond de eigenaar "nog niet goed". Ze duurden 0,44 tot 0,74 s; mensen die ze voorzeggen doen er 0,63 tot 1,06 s over. Langzamer vragen maakt alleen de pauzes langer. Wat wel werkt: haar eigen langste woorden als voorbeeld geven (`voorbeeld/rustig.flac`), dan neemt ze dat tempo over. Uit vier versies koos hij op 25 december de rustige met een zacht einde (0,78 tot 1,11 s). Een hard nastootje achter de b (qalqala) vond hij niet nodig. Hoe lang zo'n nastootje mag duren voor het een lettergreep wordt is ook gemeten: 45 ms wel, 80 ms niet.
- **Luisterprogramma's missen dingen die een kind hoort.** Bij het kiezen voor verhaal 2 schreven ze (bijna) alles goed op bij een *waa* en een *nabaat* waarvan de toon omhoogging (een vraag), bij een *toet* die *toot* was (in Arabisch schrift hetzelfde), en bij een *banaat* zonder hoorbare t. Toonverloop, eerste formant en het plofje boven 3 kHz meet je er dus zelf bij.
- **Een voorbeeld werkt ook per klank.** Met een rustig voorbeeld zonder t of oe werd *toet* in ruim zeshonderd bruikbare pogingen telkens *toed* of *toot*. Met een voorbeeld waar beide in zitten (`rustig-3`) was het na 336 pogingen goed.
- **Een mens als voorbeeld maakte het niet menselijker.** Half Stip, half een echte voorlezeres met een vrije licentie: voor de meters even weinig menselijk, en minder Stip.
- Hoe zeker elke klank is staat in `spel/stem/ar/HERKOMST.md`; de zwakste zijn ث, ظ en ض.
- **Verhaal 2** (25 december) is op dezelfde manier gemaakt: ruim vijfduizend zinnetjes voor tien woorden, vier klanken en de stukjes, en dertienhonderd voor de groeten. Een oe midden in een woord mag niet met twee letters geschreven staan, dan zegt ze "toewaat" in plaats van *toet*; een rustig tempo maakt hem ook lang. Of een oe of ie zuiver is zie je aan de klank zelf: bijna alles zit in de grondtoon (F1 rond 330 Hz; bij een o ligt die boven de 450). Bij alle stukjes met een oe is F1 310 tot 380 Hz, bij alle stukjes met een ie is F2 boven de 2700.
- **Ook in verhaal 2 klinkt alles uit.** Elk woord is in 230 tot 340 ms 40 dB zachter, zonder een val van meer dan 23 dB in 50 ms. De tien woorden zijn 's avonds nog eens gemaakt, rustig (0,82 in plaats van 0,61 s). De korte stukjes en de losse *t*, *w*, *d* en *j* waren eerst afgeknipt voor een dichte keel; nu zijn ze het begin van een lange lettergreep, en lopen ze open weg. Twee luisteraars die daar niet bij kozen verstaan ze sindsdien beter (NVIDIA 66 in plaats van 59, jonatasgrosman 79 in plaats van 73 van de 100, met dezelfde proef).
- **De zusjes en de tuinman** hebben ook een Arabische stem: hun Nederlandse stem zei eerst de tekst van het voorbeeld in het Arabisch, en daar doet het Arabische programma hen van na. *Wij zijn hier!* roepen ze met zijn drieën, en dat zijn echt drie stemmen.
- **Verhaal 3** (25 december): 26 woorden, vier losse klanken, 27 stukjes en tien groeten, uit ruim drieduizend pogingen (met de tweede stem van de leeuw werden het er elf). Dat ging in een uur, en dus met minder keus. Wat er nieuw was: twee medeklinkers aan het eind (*tamr*, *ism*), een korte klinker aan het eind (*anta*, *anti*), en een letter met een rondje, die je alleen zelf hoort. Hoe dat moet staat in `gereedschap/stem/arabisch/LEESMIJ.md`. Een woord is in het midden van de groep in 245 ms 40 dB zachter. **Een fluisterstem nadoen gaat vaker mis:** bij de leeuw zei het programma in de helft van de pogingen iets uit zijn voorbeeld erbij. Laat dus altijd opschrijven wat er gezegd wordt.
- **De spatie van het oor is een ▁** (U+2581). Een kaartje met twee woorden en een gewone spatie (`من أنت`) past nooit; met `من▁أنت` schrijft het model het precies zo op, en is de gewone grens (-13) goed.

**De proef** liet het Nederlandse stemprogramma ook Arabisch spreken. Whisper verstond 25 tot 28 van de 30 losse woorden letterlijk, en alle zinnetjes, maar van de 28 letternamen kwamen er maar 20 terug. Voor een spel dat letters leert moet dat kloppen. Daarom zeiden mensen eerst de letters.

**Twee wegen om Stip zelf Arabisch te laten zeggen** (23 december, `gereedschap/stem/mond.py` en `oren.py`; zo klonk het een dag lang). De eigenaar wilde klassieke uitspraak, en toch bijna dezelfde stem. Op dezelfde klanken van hoofdstukje 1, met dezelfde luisteraars:

| | een mens, omgezet naar Stips stem (Seed-VC, OpenVoice) | Stip zelf, met klinkertekens (VoxCPM2) |
|---|---|---|
| lijkt op haar Nederlandse zinnen (stemafdruk, 1 = dezelfde stem; de mensen zelf 0,38) | 0,62 tot 0,76 | 0,79 |
| hoe natuurlijk (UTMOS, losse klanken achter elkaar, 1 tot 5) | 1,5 tot 1,8 | 2,7 |
| pogingen waarbij elke luisteraar het goede hoort | 15 van de 100 | 27 van de 44 |
| wat er misgaat | een b wordt een d, en de laatste b van *baab* bij alle 20 pogingen een n of een d | een hamza en een l aan het eind; te verhelpen, zie hieronder |

Het werd dus de tweede, voor een dag: op 24 december koos de eigenaar voor de letters een Arabische stem. De namen in een Nederlandse zin gaan nog zo. Wat daarbij bleek:
- **Los zegt het een woord slordig, in een zinnetje niet.** *Baab* alleen: hooguit 1 van de 18 goed. In "schrijf: baab. goed zo!": 11 van de 24.
- **Een hamza aan het eind laat het altijd weg** (0 van 16), maar *baa'an* zegt het bijna elke keer goed. Dus: *baa'an* laten zeggen en knippen waar de keel dicht zit. Alleen knippen is niet genoeg: dan horen de meeste luisteraars de hamza niet. Met een tiende tel later het zachte tikje waarmee de keel loslaat wel, bijna zo goed als bij een mens. Zo ook de l van *Nabil*: die wordt dik (0 van 8 goed), en met een staartje erachter licht (5 van 8). En de laatste b van *baab*, die anders halverwege zijn stem verliest. De f van *Alif* zegt het zo zacht dat hij harder gemaakt moest worden.
- **De luisteraars moeten het geluid krijgen zoals ze het gewend zijn:** een hoge stem een vijfde lager en trager, met een vloertje ruis. Anders horen ze in "baa" van Stip een d; zo horen ze een b, en "baap" en "taa" van een Nederlandse stem nog steeds als fout.
- **Wie kiest, moet niet ook keuren.** De drie luisteraars die de pogingen kozen vonden ook "saa" voor ث, "zaal" voor ذ en "kaaf" voor ق goed. Negen andere hoorden dat wel. Die twee eerste letters kwamen toen niet in het spel. Bij Baa kozen vijf andere luisteraars uit 96 pogingen: in de gekozen horen ze lager afgespeeld allemaal een b, en op haar eigen toon vier van de vijf; de vijfde hoort daar vaker een d. Twee van de vijf schrijven ook elke keer de hamza op; de andere drie doen dat ook bij een mens niet. Zo goed was geen enkele poging waar alleen de eerste drie over gingen. (Drie van die vijf zitten in `gereedschap/stem/online/naluisteren.py`.)
- **De moeilijke letters van later:** ajn, ghajn en chaa zegt ze goed, qaaf, de dikke t en h na veel proberen. ذ lukte half: bij de beste 6 van de 72 pogingen hoorden twee of drie van de vijf een dh. ث niet (0 van de 72), en de dikke s, d en z (ص ض ظ) ook niet. Een mens met een open licentie zegt die wel goed; hoger en kleiner gemaakt, tot het bij Stip past, horen alle vijf de luisteraars zijn ذ nog als een dh (25 van de 25; nog lager afgespeeld 10 van de 25).

**Nog te doen.** Laat iemand die van huis uit Arabisch spreekt alles naluisteren. Klinkt een deel niet goed, laat die dan alles inspreken. Liefst in één keer de 28 letters, de klanken met a, ie en oe, en de woorden van het eerste verhaal: ongeveer 150 korte opnames, een half uur, op een simpele opnamepagina die op het toestel blijft. Tot dan is het een probeerversie, en dat staat er overal bij.

## Geluid
**In het spel** is alles wat geen stem is uitgerekend (`gereedschap/geluid/`), en er luisterde nog geen mens naar wat er op 24 december bij kwam. Gemeten op de gemaakte bestanden, met `keur.py`:

| | hoofdstukje 1 | alle vijf |
|---|---|---|
| geluidjes | 54 bestanden, 390 kB | 82 bestanden, 614 kB |
| lagen die rondlopen | 1 (de zee), 61 kB | 5, 294 kB |

- Het eerste bezoek wordt daar 0,46 MB groter van. Een laag op 8 kHz in plaats van 12 zou 18 kB per stuk schelen; dat is niet gedaan.
- Elk nieuw geluidje is op zijn luidste moment -22,6 tot -26,4 LUFS, een Nederlandse zin -14 en een Arabisch stukje -17. De lagen klinken in het spel op -37 tot -41. Waar een laag over zichzelf heen loopt verschilt de sterkte minder dan 2 dB (bij de zee, met haar golven, 4). Niets springt in een vijftigste tel meer dan 15 dB omhoog; in hoofdstukje 1 was dat hoogstens 24.
- **Twee modellen die geluid herkennen luisterden mee** (AST en CLAP, open modellen, alleen op de eigen computer). Ze horen in de ketel een stoomfluit en iets dat volloopt, in de thee "gieten", in de lucifer en het vuur geknetter, een snurker, een poes, een schuifdeur in de poort, en kloppen op hout in de luiken.
  Een schot of een alarm staat nergens meer tussen de eerste zes dingen die ze noemen. Wat ze niet herkennen: het laken, de slurf, de lantaarn en het smakken.
- **Zoeken met zo'n model werkt, maar kijk waarheen.** De eerste ketel klonk als een telefoon en het schenken als een kikker; na een paar honderd pogingen niet meer. Bij het laken koos het zoeken eerst iets dat op schoten leek: zet daarom ook in de opdracht wat het niet mag zijn.
- **Erbij voor verhaal 2** zijn 20 geluidjes (143 kB) en drie lagen: de heuvel, de tuin en het vuurtje (169 kB). Samen is dat 313 kB van de 400 die mogen; `keur.py` houdt het per verhaal bij. De geluidjes zijn op hun luidste moment -22,7 tot -26,0 LUFS, en de koe, die ver weg staat, -29,0. Waar een laag over zichzelf heen loopt verschilt de sterkte hoogstens 3,4 dB. De tonen van Taa, Jaa, Waaw en Daal zijn het tweede stukje van het wijsje, en zijn zuiver (hoogstens 1 cent ernaast).
  De modellen horen een kikker (0,90), een koe (0,74) en in de tuin insecten (0,85, bijen 0,55). Eerst klonk de kikker als een kraai, de koe als een koor en de bijen als een mug. De tik van de glazen, de druppel, de klep van de brievenbus en het vegen passen goed bij hun omschrijving (0,42 tot 0,46). Wat ze niet herkennen: het groeien, de klimop die valt, de jojo, de plons, en het vuurtje dat uitgaat. Een mens luisterde er nog niet naar.

### Alles door elkaar
Elk bestand los meten is niet genoeg: in het spel klinkt het samen. Op 24 december 2026 speelde de proefspeler alle vijf de hoofdstukjes terwijl er werd opgenomen wat er uit de luidsprekers komt (`speel.mjs --geluid`), en `meng.py` mat het na. Wat er aan het spel lag is hersteld:

| | eerst | nu |
|---|---|---|
| twee stemmen door elkaar | 0 keer | 0 keer |
| een stem die wordt afgekapt | 14 van de 367 | 4 van de 367: het kind schreef, tikte of gaf de microfoon al |
| een Arabische letter of een woord waarvan het begin onder iets anders verdwijnt (de eerste tiende tel geen 6 dB erboven: "aa" in plaats van "raa") | 22 van de 131, tot 3 dB eronder | 0 van de 131 |
| rust tussen de naam van een letter en zijn klank | 0,09 tot 0,20 s: "noen-n" | 0,24 tot 0,35 s |
| een stem boven al het andere | meestal 25 dB, minstens 6 | meestal 26 dB, minstens 7 (de toeter en het roepbord klinken met opzet mee) |
| hoogste piek; boven 1 kraakt het | 0,88 | 0,89 |

- **De Arabische stem van 25 december begint anders:** bij Baa bromt eerst zacht de b, 0,17 s lang. Het wijsje dat erbij klinkt begon tegelijk of na 0,1 s, en ging op twee plekken over dat begin heen. Nu begint het na 0,15 s (`KLINKER_S`), en `meng.py` vindt niets meer.
  Drie luisterprogramma's schreven de namen van de vier letters 127 van de 144 keer goed op zonder wijsje, 88 keer als het tegelijk begint (een van de drie hoort er dan een letter voor), 110 keer na 0,1 s en 115 keer na 0,15 s.
- **Iedereen is even hard.** Stip, Baba, Nabil, Rana en de Arabische stem zitten in het spel tussen -18,5 en -20,3 LUFS. Het spel als geheel is -21 tot -22 LUFS, wat zachter dan de meeste apps. Harder kan niet zomaar: de pieken zitten er al.
- **Een model dat letters hoort luisterde mee** (wav2vec2 voor het Nederlands, op de eigen computer) naar 203 Nederlandse zinnen zoals ze in het spel klinken. Van de letters verstond het er 3,2 van de 100 verkeerd als alleen de stem klonk, 3,6 met al het andere erbij, en 5,4 als alles ook nog door een nagedaan telefoonspeakertje ging, waar onder de 700 Hz niets uit komt. Nabil, met zijn lage stem, was daar juist het best te verstaan (2,7).
- **Wat op een telefoon wel bijna wegvalt:** `ar/klank_noen`, de "n" van "Hij zegt: n." Die opname is haast alleen een bromtoon van 250 Hz, en klinkt daar 18 tot 22 dB zachter dan de andere klanken. Minder erg: `naam_noen` (11 tot 13) en `stuk_na` (6). Dat kan het spel niet goedmaken.
- **Een telefoontje, een wekker, een ander tabblad:** `onderbroken.mjs` pakt midden in een zin het geluid af. In Chromium en WebKit wacht het spel dan, en gaat er geen woord verloren. Eerst liep het verhaal stil door, en klonk daarna alles tegelijk wat er intussen gezegd was.
- Meet je op een computer zonder luidsprekers, dan speelt de browser op 44,1 kHz; `meng.py` rekent dat om. Kan de computer het spel niet bijhouden, dan zegt `speel.mjs` aan het eind hoeveel de band achterliep: gooi zo'n opname weg.

### Een bel en een stem tegelijk (27 december 2026)
- **De bel zet na de stem in.** De bel, de duif en het luik begonnen eerst samen met "dja". De eerste letter lag er in de opname uit de browser 1 dB onder: juist de *dj* was weg. Nu begint de bel op de klinker (0,15 s later) en 9 dB zachter, en komen de duif en het luik pas na het woordje. `meng.py` vindt niets meer. Zegt niemand iets, dan luidt de bel meteen, en vol.
- **Kort en lang duren niet bij elke letter anders.** Van deze opnames is de lange minder dan een vijfde langer dan de korte, stilte aan het eind meegeteld: Taa 1,04 keer, Kaaf 1,08, Waaw en Sjien 1,10, Haa 1,11, Daal 1,13, Chaa 1,15. Djiem (1,76), Noen (1,78) en Dhaal (1,71) zijn goed uit elkaar te houden. Op de bel mag alleen een letter met minstens 1,2; Chaa hangt er bij de goudsmid toch, en verdient een langere opname.

## Hoe lang een hoofdstukje duurt
Gespeeld op 24 december 2026 met een nagedaan kind (`gereedschap/spel/speel.mjs`), in Chromium op 60 beelden per tel. In minuten en tellen, van het begin tot het slot:

| het nagedane kind | 1 | 2 | 3 | 4 | 5 | samen |
|---|---|---|---|---|---|---|
| alles lukt meteen | 2:20 | 2:50 | 3:04 | 3:02 | 2:41 | 13:58 |
| het zegt niets | 2:28 | 3:17 | 3:34 | 3:34 | 3:09 | 16:02 |
| er is geen microfoon | 2:35 | 3:26 | 3:42 | 3:46 | 3:18 | 16:46 |
| het doet steeds eerst iets anders | 2:50 | 3:46 | 3:59 | 3:47 | 3:13 | 17:36 |
| zo lang kijkt het hoogstens achter elkaar toe, zonder zelf iets te doen | 0:37 | 0:18 | 0:20 | 0:19 | 0:18 | |

Alle vijf achter elkaar (`--verder`), met de slotvellen ertussen, duurt 14:15 als alles lukt. Bij hoofdstukje 1 zit de film erin, 25 tellen: daar is ook het langste stuk alleen kijken. (Voor er in 2 tot en met 5 kleine tikken bij kwamen was dat in 4 nog 42 tellen, en in 5 28.) Als alles lukt is het spel zelf per hoofdstukje 1:56 tot 2:33 bezig (praten, lopen, iets laten zien), en het kind maar 0:22 tot 0:50. Een echt kind kijkt eerst, en schrijft rustiger. Doet het vier keer zo lang over zijn deel, dan duurt een hoofdstukje 3:25 tot 5:32. Het langst is dan 4: daar schrijft het het meest. Vandaar de "vier tot vijf minuten" in de andere documenten: dat is een schatting, tot er een kind mee speelt. De latere hoofdstukjes zijn geschat in hun eigen verhaal. Het langst is 24, met *strooien* en een korte ronde letterbroden: 6,5 minuut.

## Een plek met lucht om in te schrijven
Op het dak schrijft het kind in de lucht van de plek zelf. Op een tablet ligt de balk met de tas over de onderkant, en dan schuift het toneel een stukje omhoog: er valt dus lucht weg. Op een lange telefoon staat het juist lager, met meer lucht erboven. Zoveel is er (gemeten op 24 december 2026, met `lucht` uit `spel/plekken/dak/dak.json`; `test_dak.gd` en `test_balk.gd` bewaken het):

| scherm, in eenheden | het toneel schuift | lucht zonder iets erin |
|---|---|---|
| telefoon 360 x 640 | niet | 256 x 240 |
| telefoon 360 x 779 (dat is 390 x 844) | 62 kunstpixels omlaag | 256 x 323 |
| tablet 480 x 640 | 52 omhoog | 341 x 227 |
| tablet 540 x 720 | 41 omhoog | 384 x 278 |
| tablet 600 x 800 | 32 omhoog | 427 x 329 |

Naast deze lucht is er nog wat lucht boven de toren en de heuvel; het vlak om op te schrijven mag dus breder zijn dan de letter. Een cameragat gaat er nog af. Het hele dak, met twee lichten en de lucht erboven, is 67 kB.

**Bij het tuinhuis** staat er veel meer onder de lucht: de haven, de stad, het huis met zijn borden, en wie ervoor staat. Daar blijven op een telefoon 112 rijen lege lucht over (149 eenheden), en op een tablet van 480 x 640, met twee rijen in de tas, maar 18. Daarom kijkt het beeld daar omhoog zolang het kind in de lucht schrijft (`kijk_omhoog`): dan is het 112 rijen, en 199 eenheden. `test_tuinhuis.gd` bewaakt het. De hele plek is 106 kB, met twee keer licht: de klimop met zijn val is daar 25 kB van, het huis droog en nat 6, de stad bij dag en bij nacht 7. Alle losse dingen samen hadden zeshonderd kleuren. Tinten die hoogstens acht stappen schelen zijn er een geworden: dat zie je niet, en dan past het in een vast palet.

**Vanaf verhaal 2 heeft de tas twee rijen,** en dan is er minder van een plek te zien. Gemeten in de tuin op 24 december 2026, met iedereen vooraan op rij 314 (rij 0 is de bovenkant van het beeld; `test_tuin.gd` kijkt of alles waar het om gaat ertussen staat):

| scherm, in eenheden | te zien | samen |
|---|---|---|
| telefoon 360 x 640 | rij 0 tot 325 | 326 rijen |
| telefoon 360 x 779 (390 x 844) | 27 rijen lucht erboven, en alles tot rij 360 | 387 |
| tablet 480 x 640 | rij 90 tot 322 | 232 |
| tablet 540 x 720 | rij 76 tot 322 | 246 |
| tablet 600 x 800 | rij 65 tot 322 | 257 |

Zo werd de tuin een plek in lagen: planten, hekje, bord, bed, en dan pas de rij waar iedereen staat. De hele tuin, met een boom in vijf standen, is 66 kB.

**'s Nachts kost elk ding meer.** Overdag tekent het dak net zo vlot als de kade. 's Nachts gaat elke pixel van een los ding door `avond.gdshader`, en die vergelijkt hem met veertien lampkleuren. In een browser zonder grafische kaart (390 x 844, op een computer die ook ander werk deed) kostte een beeld 35 ms met dat lusje, en 21 ms zonder. De meeste pixels kun je er vooraf uithalen: elke lampkleur heeft meer dan 0.80 rood, en minstens 0.14 meer rood dan blauw. Dan is het 24 ms, en er verandert geen beeldpunt. Ook een plaat over de hele lucht kost tijd en ruimte, al staat er bijna niets op. Daarom is elke ster die twinkelt een eigen ding van drie bij drie.

**In het donker zie je maal 1,3 niet.** Waar het verhaal op wacht krijgt een kleur boven wit, en dat ging overal goed tot het nacht werd: een blauw luik ging van 82 naar 93 (helderheid, van de 255), en geen kind ziet dat. `avond.gdshader` telt er nu ook licht bij op: van 83 naar 142.

## Ondertitels
Maak ze nooit met de hand. `gereedschap/woorden/arabisch.py` haalt uit een woord met klinkertekens de letters, de vorm van elke letter, de Nederlandse schrijfwijze (heel, of per hokje) en wat er aan tekens mist. `spel.py` ernaast maakt er de borden van het spel mee, en stopt bij een letter of een teken dat nog niet aan de beurt is geweest.

## Geprobeerd het stuk te krijgen
Op 24 december 2026 hebben nagedane kinderen, broertjes en telefoons geprobeerd het hele eerste verhaal stuk te krijgen. Wat er stukging is hersteld, en heeft een proef of een regel in `stukmaken.py`. Zo is het nu, in Chromium en in de proeven:

| wat | hoe vaak | hoe het afloopt |
|---|---|---|
| een bewaard spel van een van de drie vorige uitgaven | 112 bestanden, van elk bewaarpunt | alles is er nog, en het kind kan door naar hoofdstukje 2 |
| een half, leeg of vreemd bestand | 244 | het spel begint altijd; alleen het stuk dat niet klopt is weg |
| weggaan, vanaf elk bewaarpunt op elk beeld | ruim 8000 keer | het verhaal gaat verder waar het was |
| de bladzijde opnieuw, op willekeurige momenten | 370 keer | er is niets kwijt |
| een kind dat alles door elkaar doet | 400 in de proeven, ruim 100 in de browser | het komt altijd aan het eind |
| een haastig kind: tikken voor het beginscherm er goed staat, en binnen een tel van raampje naar raampje | 140 keer | de goede plek, met het geluid dat daarbij hoort |
| draaien, een telefoontje, een kwartier weg, geen geluid of microfoon meer, twee vingers, een afgebroken veeg, de terugknop, toetsen, de grafische kaart die wegvalt | elk bij 27 soorten beurten | het kind maakt de beurt gewoon af |
| een scherm van 280 x 653, van 320 x 1024 of van 2560 x 1440, en duizend beelden per tel | elk hoofdstukje | alles is te zien en aan te tikken |
| twaalf minuten op tafel | op drie plekken | er groeit niets in het geheugen, en Stip blijft helpen |

- **De opslag kan wegvallen.** Een browser mag de verbinding met zijn database dichtdoen. Van Safari op een iPad is bekend dat het gebeurt als een pagina lang uit beeld was. Eerst bewaarde het spel dan tot het herladen niets meer, en niemand merkte het. Nu opent `web/opslag.js` een nieuwe. In WebKit is dat nagedaan door het proces te stoppen waar de opslag in zit: zonder die regels was daarna niets bewaard, met die regels alles. Op een echte iPad is het nog niet gezien.
- **Een browser die niets mag bewaren.** Zet een groot mens alle cookies dicht, dan zeggen Chrome 148 en Firefox 150 nee tegen de opslag, de kas, de service worker en (Firefox) tegen praten met een ander raam. Eerst begon het spel daar niet: in Firefox bleef het wachtvel hangen, en in Chrome lag er "Het spel komt niet binnen" overheen. Nu speelt het gewoon, maar het weet de volgende keer niets meer. Dat zegt het nog tegen niemand. `bezoek.mjs` kijkt het na.
- **Niet geprobeerd:** een echte telefoon of tablet, een echt telefoontje, en een echt kind.
