# Wat er technisch vaststaat

Per onderwerp staat eerst wat er **nu in het spel** zit. Daaronder staat kort wat de **proef** uitwees: die proefjes zijn van 23 december 2026, van voor er iets gebouwd was, en staan in `klad/`. Wat gemeten is staat er met een getal bij; de rest is een advies. Hoe de stukken op elkaar passen staat in `BOUW.md`.

**In welke browsers:** het hele hoofdstukje is op 23 december 2026 gespeeld in Chromium 148, Firefox 150 en WebKit 27 (waar Safari op draait; op een Mac, met een echte grafische kaart), met een nagedaan kind dat tikt, schrijft en roept, en met het echte oor (`gereedschap/spel/andere-browser.mjs`). **Nog niet nagekeken:** een echte telefoon of tablet. Er heeft ook nog geen kind mee gespeeld.

**Safari** vroeg twee dingen. De koppen COOP en COEP, die Leesspel voor zijn oor nodig heeft, zitten er niet meer in: Safari weigerde er een werker om, en dan was het oor er pas bij een tweede poging. En een iPhone laat een pagina zwijgen als het schuifje op stil staat, tenzij ze zegt dat het om het geluid gaat (`navigator.audioSession`): `toestel.js` zegt dat, en `oor/microfoon.js` zegt het anders zodra de microfoon opengaat, want anders geeft Safari hem niet. Op een echte iPhone is dat nog niet geprobeerd.

## Motor
**In het spel.** Godot 4.7.2 in de browser, met de eigen kleine bouw van Leesspel (`gereedschap/godot/`): 18 MB, 4,8 MB over de lijn. Die houdt de uitgebreide tekstserver aan boord, en die is hier onmisbaar: letters aan elkaar, de vier vormen, lam-alif (لا), klinkertekens op hun plek, van rechts naar links.
- **Elke letter licht los op terwijl het woord aan elkaar blijft.** `spel/kern/schrift.gd` vormt het hele woord een keer, en tekent daarna elke letter apart in kunstpixels, met zijn eigen kleur en zijn eigen stand. Klinkertekens horen bij de letter ervoor (Unicode 064B tot en met 0652).
- لا is een teken voor twee letters: die lichten samen op.
- Een gewone knop of ballon kan ook Arabisch laten zien (`hoofd.gd` zet de letter van de borden achter de drie andere). Waar je dan op let staat in `LENEN.md`, hoofdstuk 2.
- **Lees een plaatje nooit terug uit de grafische kaart** (`ImageTexture.get_image()`) terwijl er gespeeld wordt. Op een computer kost dat niets, in de browser 0,3 tot 1 ms per keer, en voor een gouden letter gebeurde het honderden keren: 163 ms voor een letter, en 349 ms voor de twee bootjes. Er wordt nu gerekend met een `Image` in het geheugen (8 ms, en niet meer te meten).
- **Wat er achter de deur ligt wordt al klaargezet terwijl het spel nog laadt** (`Hoofd._laad_vooruit`, en `vooruit()` van het hoofdstukje): de wereld, de bootjes, de film, het tekenvlak en het bord. Vroeger bleef het beeld na de tik op de deur 0,9 s stilstaan, en in een browser die vier keer zo traag is gezet 2,6 s; nu nergens meer langer dan 0,25 s. Het laden duurt er zelf iets langer door.
- **Het eerste bezoek begint meteen met de twee grote bestanden** (`shell.html`, en `waker.js` neemt ze over), nog voor de rest van de pagina er is. Op een lijn met een tiende tel vertraging en 1,5 MB per tel scheelt dat een halve tel: de titel staat er na 7,1 s. Wie er al eens was heeft ze op zijn toestel.
- **Het spel start in stukken** (`spel/start.gd`). Eerst deed de motor alles in een keer: op een browser die vier keer zo traag is stond de pagina 7,8 s stil, en kon een kind op het wachtvel niets. Nu staat ze hoogstens 0,5 s stil, op een keer na: de motor zelf (1,8 s). `hoofd.gd` noemt de regie daarom niet bij naam, want dan komt bijna elk script in een keer mee.

**De proef** (`klad/woord.gd`) tekende een woord rechtstreeks uit het lettertype, elke letter in zijn eigen kleur. Zo bleek dat het kan.

## Letters op het scherm
**In het spel** is het Arabisch `spel/letters/Bordletter-Bold.ttf`. Dat is Scheherazade New (SIL, OFL), vet en ingekort door `gereedschap/letters/letters.py`; "Scheherazade" en "SIL" zijn voorbehouden namen, dus die versie heet anders. Vet, omdat dun op een donker bord wegvalt. De Latijnse regel is Andika, de leesletter van Leesspel, van dezelfde makers.
- Van de vijf letters die naast elkaar lagen was dit de duidelijkste, met ruim plaats voor klinkertekens. Playpen Sans Arabic lijkt op handschrift, maar schrijft twee puntjes als een streepje, zoals volwassenen dat doen: verwarrend voor wie de puntjes net leert.
- Klinkertekens zijn klein: onder de 40 eenheden zijn ze op een telefoon slecht te zien. Leeswoorden dus groot; op het bord zijn ze minstens 72.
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

De streken komen uit het lettertype zelf (`gereedschap/streken/streken.py`), dus de gleuf ligt precies over de letter van het bord. Er zijn er veertien: de acht van verhaal 1, en de letters die om de hoek komen kijken.

Gemeten met de nagemaakte kinderhand (`gereedschap/spel/test.sh schrijver`):

| | |
|---|---|
| goede letter goedgekeurd | 97,8 % van 462 |
| een broertje met andere puntjes goedgekeurd | 0,4 % van 252; 98 % wordt herkend als wie het wel is |
| een heel andere letter goedgekeurd | 3 van 456, en bij Baa en Alif los geen enkele |

**Nog te doen.** Iemand die Arabisch schrijft kijkt naar volgorde en richting. De andere letters en hun vormen in een woord: 22 letters hebben er vier, zes letters (ا د ذ ر ز و) twee. Begin en midden verschillen vaak alleen door het lijntje rechts, dus het zijn ongeveer 80 echt verschillende tekeningen, en veel daarvan zijn dezelfde romp met andere puntjes. En een heel woord schrijven, letter voor letter in de vorm van die plek: nu schrijft het kind de losse letter, en die springt in het bord.

**De proef** deed hetzelfde met het tekenvlak van Leesspel en 28 ruwe letters uit het hoofd (`klad/letters-klad.json`): 97 % van de goede letters goedgekeurd en geen heel andere, maar ook 22 % van de broertjes met andere puntjes. Daarom tellen de puntjes nu apart.

## Luisteren
**In het spel** (de map `oor/`, gemeten op 23 december met `oor/proef/meet.mjs`) vergelijkt het oor op klank en niet op letters, met een eigen toevoeging aan tinyasr (GPL-3.0-or-later) en zijn Arabische model (31 MB; `oor/haal-modellen.sh` haalt het op, op een vaste versie). Bij elk woord staat hoe goed het minstens moet passen, en een paar klanken die erop lijken en waar het van moet winnen. Op kinderen waar niet op is afgesteld, met ook de zachte en onduidelijke opnames: Alif 89 %, Baa 89 %, *baab* 95 % de eerste keer goed; juffen en meesters die het klassiek uitspreken 97 tot 100 %. De rest is meestal "een stem", en dat is in het spel ook genoeg. Zegt een kind iets anders, dan telt dat bij Alif in 2 %, bij Baa in 9 % en bij *baab* in 11 % van de gevallen toch als goed; met alleen een grens was dat 10, 21 en 17 %. Het is een oor om te antwoorden, geen toets. De kinderen in die opnames spreken thuis Arabisch; een kind dat thuis Nederlands spreekt is niet gemeten, en een echte telefoon ook niet. De hele tabel staat in `oor/LEESMIJ.md`.
- **Het oor is dicht zolang het spel zelf iets zegt**, en nog een halve tel erna. Anders hoort het zichzelf.
- Er mag nooit iets van het oor afhangen, en het spel zegt nooit dat een klank fout was (`ONTWERP.md`, hoofdstuk 8).
- De kinderopnames zijn Abjad-Kids (Hugging Face, `Aziz-snoubra/Abjad-Kids`, MIT). Alleen het oor is ermee afgesteld en gemeten: ze zitten niet in het spel en niet in git, en de namen uit de bestandsnamen nemen we nergens over (`gereedschap/stem/online/LEESMIJ.md`).

**De proef** gebruikte hetzelfde model met het oor van Leesspel, dat op letters vergelijkt. Steeds drie kaartjes die op elkaar lijken, een poging:

| | goede | verkeerde | niets of onduidelijk |
|---|---|---|---|
| losse letternaam, echte kinderen (224 opnames, 75 kinderen) | 69 % | 5 % | 26 % |
| kort woord, echte kinderen (488 opnames, 79 kinderen) | 79 % | 3 % | 18 % |

Zonder de kaartjes als verwachting was het maar 36 en 39 %: geef dus altijd mee wat er kan komen. Harder maken van zachte opnames hielp bijna niets. Verwisseld werd vooral ش met س, خ met ح, en ت met ط.

## Stemmen
**In het spel** zit een stem: die van Stip, in het Nederlands en in het Arabisch. De eigenaar vroeg daarom (23 december 2026), en koos na het beluisteren voor deze stem.
- **Stip** is een computerstem: VoxCPM2 (Apache-2.0), hetzelfde programma als bij Leesspel, op een eigen computer. De stem is ontworpen uit een omschrijving, dus van niemand. Hoe een zin gemaakt en nageluisterd wordt staat in `spel/stem/LEESMIJ.md`.
- **Het Arabisch** zegt ze ook zelf: de letters, de stukjes, de woorden, en de namen midden in haar zinnen. Het programma krijgt dan Arabisch met klinkertekens te lezen (`gereedschap/stem/arabisch.json`), en drie luisteraars die klanken opschrijven keuren precies dat stukje geluid. Hoe zeker het is staat in `spel/stem/ar/HERKOMST.md`. Is er van een klank geen opname, dan blijft het daar stil en gaat het verhaal door.

**De proef** liet dat programma ook Arabisch spreken. Whisper verstond 25 tot 28 van de 30 losse woorden letterlijk, en alle zinnetjes, maar van de 28 letternamen kwamen er maar 20 terug. Voor een spel dat letters leert moet dat kloppen. Daarom zeiden mensen eerst de letters.

**Twee wegen om Stip Arabisch te laten zeggen** (23 december, `gereedschap/stem/mond.py` en `oren.py`). De eigenaar wilde klassieke uitspraak, en toch bijna dezelfde stem. Op dezelfde klanken van hoofdstukje 1, met dezelfde luisteraars:

| | een mens, omgezet naar Stips stem (Seed-VC, OpenVoice) | Stip zelf, met klinkertekens (VoxCPM2) |
|---|---|---|
| lijkt op haar Nederlandse zinnen (stemafdruk, 1 = dezelfde stem; de mensen zelf 0,38) | 0,62 tot 0,76 | 0,79 |
| hoe natuurlijk (UTMOS, losse klanken achter elkaar, 1 tot 5) | 1,5 tot 1,8 | 2,7 |
| pogingen waarbij elke luisteraar het goede hoort | 15 van de 100 | 27 van de 44 |
| wat er misgaat | een b wordt een d, en de laatste b van *baab* bij alle 20 pogingen een n of een d | een hamza en een l aan het eind; te verhelpen, zie hieronder |

Het werd dus de tweede. Wat daarbij bleek:
- **Los zegt het een woord slordig, in een zinnetje niet.** *Baab* alleen: hooguit 1 van de 18 goed. In "schrijf: baab. goed zo!": 11 van de 24.
- **Een hamza aan het eind laat het altijd weg** (0 van 16), maar *baa'an* zegt het bijna elke keer goed. Dus: *baa'an* laten zeggen en knippen waar de keel dicht zit. Alleen knippen is niet genoeg: dan horen de meeste luisteraars de hamza niet. Met een tiende tel later het zachte tikje waarmee de keel loslaat wel, bijna zo goed als bij een mens. Zo ook de l van *Nabil*: die wordt dik (0 van 8 goed), en met een staartje erachter licht (5 van 8). En de laatste b van *baab*, die anders halverwege zijn stem verliest. De f van *Alif* zegt het zo zacht dat hij harder gemaakt moest worden.
- **De luisteraars moeten het geluid krijgen zoals ze het gewend zijn:** een hoge stem een vijfde lager en trager, met een vloertje ruis. Anders horen ze in "baa" van Stip een d; zo horen ze een b, en "baap" en "taa" van een Nederlandse stem nog steeds als fout.
- **Wie kiest, moet niet ook keuren.** De drie luisteraars die de pogingen kozen vonden ook "saa" voor ث, "zaal" voor ذ en "kaaf" voor ق goed. Negen andere hoorden dat wel. Die twee eerste letters zitten nu niet in het spel, en van ق staat er een eerdere poging. Bij Baa kozen vijf andere luisteraars uit 96 pogingen: in de gekozen horen ze lager afgespeeld allemaal een b, en op haar eigen toon vier van de vijf; de vijfde hoort daar vaker een d. Twee van de vijf schrijven ook elke keer de hamza op; de andere drie doen dat ook bij een mens niet. Zo goed was geen enkele poging waar alleen de eerste drie over gingen. (Drie van die vijf zitten in `gereedschap/stem/online/naluisteren.py`.)
- **De moeilijke letters van later:** ajn, ghajn en chaa zegt ze goed, qaaf, de dikke t en h na veel proberen. ذ lukte half: bij de beste 6 van de 72 pogingen hoorden twee of drie van de vijf een dh. ث niet (0 van de 72), en de dikke s, d en z (ص ض ظ) ook niet. Een mens met een open licentie zegt die wel goed; hoger en kleiner gemaakt, tot het bij Stip past, horen alle vijf de luisteraars zijn ذ nog als een dh (25 van de 25; nog lager afgespeeld 10 van de 25).

**Nog te doen.** Laat iemand die van huis uit Arabisch spreekt alles naluisteren, en inspreken wat er mist. Liefst in één keer de 28 letters, de klanken met a, ie en oe, en de woorden van het eerste verhaal: ongeveer 150 korte opnames, een half uur, op een simpele opnamepagina die op het toestel blijft. Tot dan is het een probeerversie, en dat staat er overal bij.

## Ondertitels
Maak ze nooit met de hand. `gereedschap/woorden/arabisch.py` haalt uit een woord met klinkertekens de letters, de vorm van elke letter, de Nederlandse schrijfwijze (heel, of per hokje) en wat er aan tekens mist. `spel.py` ernaast maakt er de borden van het spel mee, en stopt bij een letter of een teken dat nog niet aan de beurt is geweest.
