# Wat het nieuwe spel van Leesspel kan lenen

Leesspel is openbaar: https://github.com/YacobBY/Leesspel (Godot 4.7.2 in de browser, GDScript). Alle paden hieronder tellen vanaf de wortel daarvan, stand 23 december 2026 (commit `e42052db`). "Geprobeerd" = het draaide in een los project; de rest komt uit het lezen van de code. Wat er voor het Arabisch gemeten is staat in `TECHNIEK.md` hiernaast.

**Kort.** Het schrijven, het rondlopen, de kleine Godot en de tekenhulp voor plekken en dieren gaan zo mee: met 36 bestanden uit Leesspel en 9 kleine plaatsvervangers staat er een eerste bladzijde (deel 2). Het lezen, het oor, het geluid en de regie moeten aangepast worden. De verhalen en de meeste spelletjes van Leesspel zijn Nederlands en maak je opnieuw.

**Licentie.** Leesspel is GPL-3.0-or-later (`LICENSE`). Wie er code of beeld uit overneemt maakt een spel onder dezelfde licentie, met openbare broncode. Laat de regel `SPDX-License-Identifier` boven elk bestand staan en noem Leesspel als bron. Wat van anderen komt staat hieronder apart.

## 1. Per onderdeel

Advies: **zo** = overnemen, **aanpassen**, **opnieuw** = eigen versie maken, **niet**. "RTL" = van rechts naar links. Staat er geen licentie bij, dan is het eigen werk van Leesspel, GPL-3.0-or-later.

### Bouwen en online zetten

| onderdeel | bestanden | grootte | hangt af van | herkomst en licentie | advies |
|---|---|---|---|---|---|
| Eigen kleine Godot, gebouwd | `gereedschap/godot/sjabloon/` | 2 zips van 4,8 MB | precies Godot 4.7.2.stable (`gereedschap/godot/sjabloon/versie.txt`) | Godot, MIT: `gereedschap/godot/LICENTIE-Godot.txt` moet mee | **zo**. Geprobeerd: Arabisch werkt erin |
| Het bouwen ervan | `gereedschap/godot/bouw.sh`, `gereedschap/godot/klassen.py`, `gereedschap/godot/profiel.json`, `gereedschap/godot/patches/geluid.patch`, `gereedschap/godot/vergelijk.js` | 28 kB | emscripten 4.0.20, 6 GB schijf, 6 minuten | de patch is GPL | **zo**, en alleen draaien als je een klasse mist. `gereedschap/godot/weg.txt` zegt wat eruit is: geen RegEx, AnimationPlayer, deeltjes, RichTextLabel, TextEdit, video, mp3 |
| Export | `gereedschap/spel/export.sh`, `gereedschap/spel/orden.py`, `spel/export_presets.cfg` | 17 kB | verhaal, pakketten, oor, pagina en letters van Leesspel | | **aanpassen**. Begin met `bouw.sh` uit deel 2 en zet er stap voor stap bij: eigen pagina, pakketten, oor. De lange `exclude_filter` hoort bij Leesspel: leeg beginnen |
| Pagina eromheen | `spel/web/shell.html`, `spel/web/toestel.js`, `spel/web/brug.js`, `spel/kern/brug.gd`, `spel/web/manifest.json` | 48 kB | elkaar, `spel/web/bewaar.js`, `spel/web/waker.js` | | **aanpassen**: naam, icoon, wachtplaatje, de tekst op de draaikaart. De regels voor staand beeld, tablet, terugknop en cameragat zijn veel waard |
| Zonder internet, en nieuwe versies | `spel/web/sw.js`, `spel/web/waker.js` | 11 kB | `export.sh` vult de lijsten in | | **aanpassen**: andere namen voor de opslag, zie "Zelfde adres" in deel 3 |
| Pakketten (later laden) | `spel/pakketten.json`, `spel/kern/pakket.gd`, `gereedschap/spel/pakket.gd`, `gereedschap/spel/toets_pakketten.mjs` | 28 kB | brug, waker, geluid, platen | | **aanpassen**, pas als het eerste bezoek boven de 11 MB komt. Hoofdstukje 1 blijft daaronder, heel verhaal 1 net niet (`ONTWERP.md`, hoofdstuk 12). Leeg beginnen |
| Online zetten | `gereedschap/spel/zet-online.sh`, `gereedschap/spel/online.js`, `gereedschap/spel/voorpagina.mjs` | 14 kB | GitHub Pages, Playwright | | **aanpassen**: het adres staat erin, en het neemt de map `proef` van de oude site mee. Het zet ook de naam en het mailadres uit git in de uitgave: geef het project een neutrale git-naam |
| Rekenen op een andere machine | `gereedschap/spel/ver.sh`, `gereedschap/kunst/ver.sh`, `gereedschap/instellingen.sh`, `gereedschap/instellingen.js` | 12 kB | een lijst machines buiten git | | **niet**. Zet `SPEL_HIER=ja` en `KUNST_HIER=ja`, of haal de regel met `ver.sh` weg. Van `instellingen.js` is alleen de plek van Playwright nodig |

### Spelen

| onderdeel | bestanden | grootte | hangt af van | advies |
|---|---|---|---|---|
| Hoofdscene en basis van een scherm | `spel/hoofd.gd`, `spel/hoofd.tscn`, `spel/kern/scherm.gd` | 21 kB | `hoofd.gd` kent bijna alles; `scherm.gd` alleen de randen | `scherm.gd` **zo**. `hoofd.gd` **aanpassen**: begin met de kleine uit deel 2 en neem daarna `ga`, `vraag`, `leg_op`, `terug` en `stand` over; laat de verhalen, het dal en de pakketten weg |
| Stijl, knoppen, ballon | `spel/ui/stijl.gd`, `spel/ui/pixelvak.gd`, `spel/ui/ballon.gd`, `spel/ui/pixelicoon.gd` | 10 kB | een instelling uit Staat | **zo**. Geprobeerd: geef de drie letters een Arabisch lettertype als `fallbacks` en elke knop en ballon kan beide schriften |
| Letters | `spel/letters/Leesletter-Regular.ttf`, `spel/letters/Leesletter-Bold.ttf`, `spel/letters/Nunito-Bold.ttf`, `gereedschap/spel/letters.py` | 106 kB | | **aanpassen**. OFL 1.1 (`spel/letters/OFL-Leesletter.txt`, `spel/letters/OFL-Nunito.txt`). Geprobeerd: ā ī ḥ ṣ ʿ staan er niet in en worden blokjes. Wil je die, zet ze dan bij `TEKENS` en maak de letter opnieuw. Scheherazade New is ingepakt in het spel groot: ook inkorten |
| Rondlopen | `spel/schermen/wereld/wereld.gd`, `spel/schermen/wereld/dier.gd`, `spel/schermen/wereld/vloer.gd`, `spel/schermen/wereld/deeltjes.gd`, `spel/schermen/wereld/avondlicht.gd`, `spel/kern/platen.gd` | 170 kB | plaatsvervangers uit deel 2 | **zo**, geprobeerd zonder een regel te veranderen. Er zit geen leesrichting in. De naam boven een plek komt uit `plek.json` |
| Klein leven en weer | `spel/schermen/wereld/leven.gd`, `spel/schermen/wereld/weer.gd`, `spel/schermen/wereld/hemel.gd`, `spel/leven/leven.json`, `spel/beeld/leven.png`, `spel/beeld/leven.json`, `spel/beeld/leven_grond.json` | 300 kB | wereld, verhaal, `spel/ui/paneel.gd` | **later, zo**: mooi, maar niet nodig om te beginnen |
| Jaargetijden | `spel/jaargetijden/` | 6,3 MB | per plek gebakken | **later**. Alleen voor plekken die je overneemt; voor nieuwe bak je ze zelf |
| Gesprekken | `spel/schermen/gesprek/gesprek.gd`, `spel/schermen/gesprek/spreekballon.gd`, `spel/ui/portret.gd` | 39 kB | leeszin, ronde, geluid, verhaal | **aanpassen**: het vaste stramien (dier groot, ballon, drie kaartjes) is goed. Een regel is nu `[id, wie, gevoel, tekst]`; maak er een zin van met `ar`, `latijn` en `nl`, en teken die onder elkaar |
| Een zin die meekleurt | `spel/ui/leeszin.gd` | 9 kB | stijl, platen | **aanpassen**, geprobeerd: zoals hij is staan Arabische woorden in de verkeerde volgorde. Met `layout_direction = Control.LAYOUT_DIRECTION_RTL` klopt het, ook over twee regels, en `kleur()` en `woord_op()` blijven werken. Zie de valkuil in deel 2. Letters los laten oplichten: de functie in `TECHNIEK.md` |
| Kaartjes en voorleesronde | `spel/schermen/lezen/ronde.gd`, `spel/schermen/lezen/leeskaart.gd`, `spel/schermen/lezen/lezen.gd`, `spel/kern/leesregels.gd`, `spel/schermen/lezen/feest.gd` | 58 kB | oor, geluid, verhaal, voorzeg, meelezer | **aanpassen**. Neem de regels over (vergeven, twee keer en door, nooit "fout"). `leesregels.gd` rekent in woorden en kent Nederlandse lidwoorden (`LID`); een letter of een los woord heeft een eigen, soepeler regel nodig |
| Meelezer | `spel/schermen/lezen/meelezer.gd` | 7 kB | ronde | **niet** in het begin: hij is er voor kinderen die hele ballonnen voorlezen |
| Voorzeg (hulp bij een woord) | `spel/schermen/lezen/voorzeg.gd` | 4 kB | geluid, stem van het toestel | **opnieuw**. Knipt Nederlandse lettergrepen en vraagt om een Nederlandse stem. Het idee past goed: het woord groot, letter voor letter oplichtend van rechts |
| Schrijven: vlak en oordeel | `spel/ui/tekenvlak.gd`, `spel/kern/schrijver.gd` | 71 kB | stijl, pixelvak, geluid | **zo** om te beginnen, geprobeerd. Daarna **aanpassen**: puntjes apart tellen (`TECHNIEK.md`). `vraag_getal` leest alleen 0 tot 9; ٠ tot ٩ zijn nieuw werk |
| Schrijven: de streken | `spel/kern/letters.json` | 7 kB | | **opnieuw**, zelfde vorm: 28 letters en hun vormen in een woord, met namen als `baa_begin` als sleutel. Geprobeerd: een sleutel mag langer zijn dan een teken |
| Letterproef | `spel/schermen/letterproef/letterproef.gd`, `spel/schermen/letterproef/letterproef.tscn` | 5 kB | tekenvlak | **aanpassen**: handig om te voelen. Het woord op het bord plakt losse letters van links naar rechts; dat kan met Arabisch niet |
| Letterbord (een letter mist) | `spel/schermen/letterbord/letterbord.gd`, `spel/schermen/letterbord/bord.gd`, `spel/schermen/letterbord/regels.gd`, `spel/schermen/letterbord/toneel.gd` | 46 kB | speelvorm, strook, tekenvlak | **opnieuw**, naar dit idee. `bord.gd` meet stukjes tekst en zet ze naast elkaar: Arabische letters vallen dan los van elkaar. De grap (een andere letter geeft een ander woord, en dat gebeurt dan) past precies bij puntjes |
| Speelvorm en strook | `spel/kern/speelvorm.gd`, `spel/ui/spelstrook.gd`, `spel/kern/oefening.gd`, `spel/schermen/proefspel/proefspel.gd` | 38 kB | gesprek, ronde, portret, paneel | **aanpassen**, zodra het gesprek er is. De afspraak dat elk spel zelf zijn volgende goede zet kan geven (`zet()`) moet je houden: daarmee toets je alles vanzelf. In `oefening.gd` staat het kleren-cadeau van Leesspel vast |
| De spelletjes zelf | `spel/schermen/wolken/`, `spel/schermen/mutsen/`, `spel/schermen/stokken/`, `spel/schermen/treinen/`, `spel/schermen/race/`, `spel/schermen/koor/`, `spel/schermen/stenen/`, `spel/schermen/slapers/`, `spel/schermen/slee/`, `spel/schermen/praatlijn/` | 46 tot 124 kB per stuk | speelvorm, eigen beeld, eigen zinnen | **niet**: Nederlandse zinnen, tafels en klokkijken voor groep 4. `wolken` (schrijf wat je ziet) is een goed voorbeeld om na te maken |
| Tas en onderpaneel | `spel/ui/paneel.gd` | 37 kB | staat, aflevering, kleren, oor, geluid | **aanpassen** of eerst klein zelf: een rij vakjes. In deel 2 is de onderste helft van het scherm nog leeg; daar hoort dit |
| Kaart | `spel/schermen/kaart/kaart.gd`, `gereedschap/kunst/onderdelen/kaart.gd`, `gereedschap/kunst/onderdelen/kaarten.gd` | 47 kB, met gereedschap | aflevering | **later, aanpassen**: de plekken komen uit gegevens; het blad bak je zelf |
| Bewaren | `spel/kern/staat.gd` | 14 kB | dal, spellen | **aanpassen**: houd vlaggen, tas, boek en instellingen; de rest is van het seizoen van Leesspel. `boek` houdt nu al per letter bij hoeveel hulp er nodig was |
| Meer spellen op een toestel, naar een bestand | `spel/kern/spellen.gd`, `spel/web/bewaar.js`, `spel/schermen/spellen/spellen.gd`, `spel/schermen/bestand/bestand.gd` | 56 kB | staat, pagina | **later, aanpassen**: namen, zie deel 3. Goed beproefd (vol toestel, twee ramen) |
| Regie en verhaalgegevens | `spel/kern/verhaal.gd`, `spel/kern/aflevering.gd`, `spel/kern/dal.gd` | 117 kB | alles | **opnieuw en kleiner**, met deze als voorbeeld: een verhaal is gegevens, geen code. Voor een eerste verhaal zijn vlaggen, een gesprek en een schrijfles genoeg |
| Verhaaltaal en toetsen op tekst | `gereedschap/spel/schrijf.mjs`, `gereedschap/spel/SCHRIJVEN.md`, `gereedschap/spel/toets_inhoud.mjs`, `gereedschap/spel/toets_puzzels.js`, `gereedschap/spel/toets_e4.mjs` | 167 kB | formaat van Leesspel | **later**. `toets_puzzels.js` (loopt niemand vast?) is de moeite als je formaat er op lijkt. `toets_e4.mjs` keurt Nederlands leesniveau: **niet**; `arabisch.py` neemt die plaats in (elk leeswoord alleen letters die al geweest zijn) |
| Verhalen van Leesspel | `spel/verhaal/` | 47 MB, bijna alles opnames | | **niet**: eigen verhaal, eigen figuren |
| Kleren | `spel/kern/kleren.gd`, `spel/schermen/kleerkast/`, `spel/beeld/kleren/`, `gereedschap/kunst/kleren/` | 5,7 MB | alleen hond, poes, konijn, vos en muis | **later**: 71 stukken, leuk als beloning |

### Horen en gehoord worden

| onderdeel | bestanden | grootte | hangt af van | herkomst en licentie | advies |
|---|---|---|---|---|---|
| Afspelen | `spel/kern/geluid.gd` | 32 kB | staat, dal, verhaal, stemmen, paneel | | **aanpassen**: begin met de plaatsvervanger en neem dan `speel`, `toon`, `sfeer`, `demp` en de klasse `Band` over. Die lossen echte gebreken van de browser op (lus zonder gat, geheugen dat volloopt) |
| Geluidjes, sfeer, muziek | `spel/geluid/`, `gereedschap/geluid/effecten.py`, `gereedschap/geluid/sfeer.py`, `gereedschap/geluid/muziek.py`, `gereedschap/geluid/klank.py`, `gereedschap/geluid/maak.py` | 5,6 MB alles | numpy, scipy, ffmpeg | uitgerekend, geen samples van anderen | **zo** voor de geluidjes: kopieer alleen wat je gebruikt, met `spel/geluid/lijst.json`. Muziek: eigen wijsjes maken met hetzelfde gereedschap |
| Dierentaal | `spel/geluid/taal.bin`, `spel/geluid/taal.json`, `gereedschap/geluid/taal.py`, `gereedschap/geluid/knip.py`, `gereedschap/geluid/opname/` | 1,3 MB, bron 6 MB | geluid | echte dieropnames: CC0, publiek domein, CC BY 3.0. `gereedschap/geluid/opname/HERKOMST.md` moet mee en de makers in de aftiteling | **zo**, voor dieren die iets zeggen wat het kind leest. De zinnetjes staan op naam van de figuren van Leesspel; geef in `FIGUUR` je eigen namen op |
| Het oor: rekenkern | `oor/lib/`, `oor/tinyasr/verwacht.patch`, `oor/tinyasr/bouw.sh` | 3,7 MB | | tinyasr, GPL-3.0-or-later, met onze wijziging; `oor/tinyasr/BRON.txt` moet mee | **zo**. Alles rekent op het toestel |
| Het oor: eromheen | `oor/oor.js`, `oor/beurt.js`, `oor/volg.js`, `oor/microfoon.js`, `oor/opname-worklet.js`, `oor/omreken.js`, `oor/tinyasr-werker.js`, `oor/bestanden.js`, `oor/haal-modellen.sh`, `oor/zet-klaar.sh`, `spel/kern/oor.gd` | 68 kB | brug, geluid | model van tinyasr; Silero VAD is MIT | **aanpassen**, zie "Het oor voor Arabisch" hieronder |
| Stemmen maken | `gereedschap/stemmen/` | 12 MB | grafische kaart met 12 GB, 18 GB modellen | VoxCPM2, Apache-2.0; stemmen ontworpen uit een omschrijving | **aanpassen**: voor Nederlandse uitleg goed. De controle luistert in het Nederlands en meet Nederlands ritme. Voor Arabische letters: mensen laten inspreken (`TECHNIEK.md`) |
| Opnames afspelen | `spel/kern/stemmen.gd` | 2 kB | pakket | | **later**: in het nieuwe spel is de stem geen keuze maar de les zelf, dus zonder schakelaar |

**Het oor voor Arabisch**, precies:
1. `woorden()` in `oor/volg.js` gooit nu alle Arabische letters weg. Geprobeerd: "هذا بيت" geeft nul woorden, dus er kleurt nooit iets. Met deze drie regels erbij klopte het op zeven Arabische voorbeelden, en het Nederlandse bleef goed:

```js
    .replace(/[\u064B-\u065F\u0670\u0640]/g, '')                                  // klinkertekens en verbindingsstreepje: het oor schrijft ze niet
    .replace(/[أإآٱ]/g, 'ا').replace(/ى/g, 'ي').replace(/ة/g, 'ه')
    .replace(/[^a-zà-ÿ0-9' \u0621-\u064A]+/g, ' ')                                // in plaats van de regel met alleen a-z
```
2. Dezelfde klinkertekens moeten er ook af **voor** de zinnen naar de rekenkern gaan (`tinyasr_session_set_expected` in `oor/tinyasr-werker.js`): die telt ze anders als letters.
3. De taal staat vast als `nl` in `oor/tinyasr-werker.js`; dat wordt `ar`. Het model staat met naam, grootte en sha256 in `oor/bestanden.js`, `oor/haal-modellen.sh`, `oor/zet-klaar.sh` en `oor/tinyasr/lijst.mjs`.
4. `lijkt()` vindt vanaf vier letters een letter verschil goed. In het Arabisch, zonder klinkers, is dat veel: كتاب en كتب tellen dan als hetzelfde. Goed voor vergeven, slecht als die twee samen op kaartjes liggen. Kies kaartjes die twee letters schelen.
5. Kiezen uit kaartjes van een los woord kan (`kies()` in `oor/volg.js`), en met de regels van punt 1 deed het dat goed. Maar een woord telt helemaal of helemaal niet: "شي" voor شين geeft geen keuze. De getallen in `TECHNIEK.md` (69 % van de letternamen, 79 % van de woorden) zijn gemeten met een soepeler vergelijking, die kijkt hoeveel letters er overeenkomen en het best passende kaartje neemt vanaf de helft. Die staat nog niet in Leesspel: bouw hem erbij, anders haal je die getallen niet.

### Tekenen en toetsen

| onderdeel | bestanden | grootte | hangt af van | advies |
|---|---|---|---|---|
| Plekken en dieren bakken | `gereedschap/kunst/bak.sh`, `gereedschap/kunst/keur.sh`, `gereedschap/kunst/project.godot`, `gereedschap/kunst/kern/`, `gereedschap/kunst/texturen/`, `gereedschap/kunst/voorwerpen/`, `gereedschap/kunst/tas/`, `gereedschap/kunst/onderdelen/`, `gereedschap/kunst/sjabloon/`, `gereedschap/kunst/lijst/` | 2,3 MB | Godot en Node | **zo**, geprobeerd in een los project. Een deel komt uit een ouder spel van dezelfde maker (staat boven die bestanden), hier ook GPL. Lees `gereedschap/kunst/LEESMIJ.md` en `gereedschap/kunst/LIJST.md` |
| Plekken die er zijn | `spel/plekken/`, bron in `gereedschap/kunst/plekken/` | 38 stuks, 3,9 MB; ongeveer 100 kB per plek | | **zo** om te proberen (vijver, haven, strand, markt, moestuin). Voor het echte spel eigen plekken: anders lijkt het Leesspel |
| Dieren die er zijn | `spel/beeld/dieren/`, `spel/beeld/portretten/`, bron in `gereedschap/kunst/kern/dieren/` en `gereedschap/kunst/kern/gast/` | 4,6 MB beeld; 30 tot 145 kB per dier | | **zo**, liefst de dieren zonder pak; de pakken zijn figuren van Leesspel. Lijst hieronder |
| Automatische speler | `gereedschap/spel/speler.js`, `gereedschap/spel/besturing.js`, `gereedschap/spel/speel.js`, `gereedschap/spel/serveer.js`, `gereedschap/spel/droogspel.js`, `spel/web/nep-oor.js` | 139 kB | Playwright, `LeesBrug.stand()` | `serveer.js` **zo**. `besturing.js` en `speel.js` **aanpassen**: heel handig, en ze vragen alleen dat Hoofd een `stand()` geeft met de knoppen erin. Nieuw nodig: een stap "schrijf letter". `speler.js` kent het verhaalformaat van Leesspel: **opnieuw**, klein |
| Elk scherm op elke maat, snelheid | `gereedschap/spel/maten.js`, `gereedschap/spel/meet.js`, `gereedschap/spel/versie.js`, `gereedschap/spel/bewaarproef.js` | 61 kB | besturing | **later, aanpassen** |
| Proeven | `gereedschap/spel/test.sh`, `spel/tests/run_tests.gd`, `spel/tests/proef.gd` | 9 kB | Godot | **zo** (haal in `test.sh` het keuren van verhalen eruit, en in `proef.gd` de opbouw van het hele spel). `run_tests.gd` rekent ook elke fout van de motor als fout |
| Nagemaakte kinderhand | `spel/tests/kinderhand.gd`, `spel/tests/test_schrijver.gd` | 21 kB | schrijver | **zo** en **aanpassen**: `kinderhand.gd` werkt met Arabische streken (`TECHNIEK.md`); de getallen in de proef worden de jouwe |
| Proefpagina voor het oor | `proef/` | 78 kB | | **niet** |

**Dieren die er al zijn** (20): hond, poes, konijn, gans, vos, kangoeroe, muis, egel, uil, vogel, beer, leeuw, olifant, schaap, schildpad, pinguin, wasbeer, das, draak, mol. En een blad met kleine beestjes (`spel/beeld/dieren.png`). Er is geen kameel, geit, ezel of kip; een paard is er alleen als plaatje in het racespel. Elk dier staat in vier richtingen. Bijna allemaal kunnen ze: rust, kijken, knipperen, lopen, praten, wijzen, zwaaien, juichen, schrikken, sip, zitten, liggen, slapen. Hond, poes, konijn, gans, vos en kangoeroe hebben er 48 tot 51 (ook kwispelen, sluipen, sjouwen, happen). Portretten hebben zeven gevoelens met bewegende mond.

**Een nieuwe plek** (geprobeerd, 4 seconden): `cp -r sjabloon plekken/<naam>` in `gereedschap/kunst/`, verander `plek.gd`, dan `KUNST_HIER=ja ./keur.sh <naam>`. Er komt een kijkvel, en de plek ligt in `spel/plekken/`. Tekst komt nooit in het beeld: borden krijgen streepjes. Voor Arabische opschriften teken je dus zelf iets erbij, of het spel legt de letters eroverheen.

**Een nieuw dier** (geprobeerd met het sjabloon, 5 seconden bakken; het tekenen zelf is het werk): kopieer `gereedschap/kunst/kern/dieren/_sjabloon.gd` en `gereedschap/kunst/kern/dieren/_sjabloon_portret.gd`, dan `KUNST_HIER=ja ./keur.sh dier <naam>`. Zet bij `"plek"` een plek die je echt hebt; het sjabloon zegt `markt`, en zonder die plek valt het kijkvel om.

Beide samen, het sjabloon van een kamer en het sjabloon van een dier, in het startproject: `beeld/start-nieuw.png`.

## 2. Klein beginnen

Uitgeprobeerd op 23 december 2026 met Godot 4.7.2 en Chromium zonder scherm (360 x 740, met een nagedane vinger). Niet geprobeerd: Firefox, Safari, een echte telefoon.

| | |
|---|---|
| ![schrijven](beeld/start-schrijf-bezig.png) | ![rondlopen](beeld/start-wereld-loopt.png) |

De andere foto's: `beeld/start-titel.png`, `beeld/start-schrijf-leeg.png`, `beeld/start-schrijf-klaar.png`, `beeld/start-wereld.png`, `beeld/start-wereld-daar.png`.

**Hoe groot:** de export is 18,2 MB motor en 0,8 MB spel; door gzip samen 5,6 MB. Dit hele hoofdstuk is nagelopen door een script dat alleen dit document, Leesspel en het Arabische lettertype kreeg: het project bouwde, en de foto's hierboven komen daaruit.

**Waarom plaatsvervangers.** In Leesspel kent bijna elk script elk ander: wie `spel/ui/stijl.gd` pakt trekt er via Staat, Spellen en Hoofd 38 andere mee, en rondlopen en schrijven samen 55 (18.000 regels). Die 55 compileren samen los van de rest, dus dat kan ook. Maar met negen kleine plaatsvervangers heb je er 17 nodig. Vervang ze later een voor een door de echte; de namen en de functies zijn gelijk.

### Stappen

1. **Haal uit Leesspel** deze 36 bestanden, uit de map `spel/`, met dezelfde mappen:

```lijst
# schrijven
kern/schrijver.gd
ui/tekenvlak.gd
ui/pixelvak.gd
ui/stijl.gd
letters/Leesletter-Regular.ttf
letters/Leesletter-Bold.ttf
letters/Nunito-Bold.ttf
letters/OFL-Leesletter.txt
letters/OFL-Nunito.txt
# rondlopen
kern/platen.gd
kern/scherm.gd
ui/ballon.gd
schermen/wereld/wereld.gd
schermen/wereld/wereld.tscn
schermen/wereld/dier.gd
schermen/wereld/dracht.gd
schermen/wereld/vloer.gd
schermen/wereld/deeltjes.gd
schermen/wereld/avondlicht.gd
schermen/wereld/avond.gdshader
schermen/wereld/poollicht.gd
schermen/wereld/poollicht.gdshader
schermen/wereld/praatwolk.gd
schermen/slapers/spul.gd
schermen/slapers/droom.gd
plekken/vijver/plek.json
plekken/vijver/dingen.json
plekken/vijver/achter.png
plekken/vijver/voor.png
plekken/vijver/dingen.png
beeld/dieren/hond.json
beeld/dieren/hond.png
beeld/dieren/muis.json
beeld/dieren/muis.png
beeld/gemeen.json
beeld/gemeen.png
```

Vanuit de map `spel/` van Leesspel: `grep '^[a-z]' lijst.txt | xargs cp --parents -t <nieuw project>`. De `.import`- en `.uid`-bestanden hoeven niet mee: Godot maakt ze en komt op dezelfde instellingen uit.

2. **Zet erbij** (dit is gedaan; het spel gebruikt nu de ingekorte `letters/Bordletter-Bold.ttf`): `letters/ScheherazadeNew-Regular.ttf` met haar OFL-tekst (SIL, https://software.sil.org/scheherazade/), en `kern/letters.json` met Arabische streken. Genoeg om te beginnen:

`kern/letters.json`
```json
{"letters": {
 "ب": "100,60 96,25 60,8 20,12 4,45 / 52,-30",
 "ت": "100,60 96,25 60,8 20,12 4,45 / 40,75 / 64,75",
 "ن": "90,70 92,10 50,-30 8,0 10,45 / 50,70"
}, "anders": {}, "zelfde": []}
```

3. **Plaatsvervangers**, in de map `los/`:

`los/dal.gd`
```gdscript
# SPDX-License-Identifier: GPL-3.0-or-later
class_name Dal
extends RefCounted
## Plaatsvervanger: wat over verhalen heen blijft. Nog niets.
static func nummer() -> int: return 1
static func vul(tekst: String) -> String: return tekst
static func vul_alles(w: Variant) -> Variant: return w
```

`los/geluid.gd`
```gdscript
# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Plaatsvervanger: nog geen geluid. Later komt hier kern/geluid.gd van Leesspel, met dezelfde namen.
func speel(_naam: String, _db := 0.0) -> void: pass
func toon(_naam: String, _hoog := 0, _db := 0.0) -> void: pass
func stap() -> void: pass
func sfeer(_naam: String) -> void: pass
func stem(_id: String) -> bool: return false
func bestaat(_naam: String) -> bool: return false
```

`los/kleren.gd`
```gdscript
# SPDX-License-Identifier: GPL-3.0-or-later
class_name Kleren
extends Node
## Plaatsvervanger: niemand kleedt zich om; een dier komt gewoon uit beeld/dieren.
signal veranderd(wie: String)
static var nu: Kleren
static func drager_van(_plaat: String) -> String: return ""
static func plaat(_drager: String, _soort: String, _houding: String, _kijkt: int) -> Platen.Plaat: return null
```

`los/leven.gd`
```gdscript
# SPDX-License-Identifier: GPL-3.0-or-later
class_name Leven
extends Node2D
## Plaatsvervanger: geen kleine beestjes en geen weer.
var weer: Node
static func leg(_wereld: Control) -> Leven: return null
static func bek(n: Node2D) -> Vector2: return Vector2(8 if n.kijkt in [0, 1] else -8, -14)
func tik(_px: Vector2, _doel: Variant) -> bool: return false
func belletje(_n: Variant) -> void: pass
func zet_weer(_soort: String, _in_s: float) -> void: pass
func stand() -> Dictionary: return {}
```

`los/portret.gd`
```gdscript
# SPDX-License-Identifier: GPL-3.0-or-later
class_name PratendPortret
extends Control
static var figuren := {}
```

`los/speelvorm.gd`
```gdscript
# SPDX-License-Identifier: GPL-3.0-or-later
class_name Speelvorm
extends Scherm
## Plaatsvervanger: geen spelletjes in de wereld.
func til() -> float: return 0.0
```

`los/staat.gd`
```gdscript
# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Plaatsvervanger: onthoudt alleen zolang het spel open is. Later kern/staat.gd.
var plek := ""
var tas: Array[String] = []
var instellingen := {}
func pak(ding: String) -> void: if not ding in tas: tas.append(ding)
func instelling(naam: String, anders: Variant = null) -> Variant: return instellingen.get(naam, anders)
```

`los/sterrenbeeld.gd`
```gdscript
# SPDX-License-Identifier: GPL-3.0-or-later
class_name Sterrenbeeld
extends Node2D
static func leg(_wereld: Control) -> Sterrenbeeld: return null
```

`los/verhaal.gd`
```gdscript
# SPDX-License-Identifier: GPL-3.0-or-later
class_name Verhaal
extends Node
## Plaatsvervanger: er loopt nog geen verhaal.
static var nu: Verhaal
var afl: RefCounted
func bezig() -> bool: return false
```


4. **De hoofdscene en twee schermen:**

`hoofd.gd`
```gdscript
# SPDX-License-Identifier: GPL-3.0-or-later
class_name Hoofd
extends Control
## De kleine hoofdscene: een scherm tegelijk, uit schermen/<naam>/<naam>.tscn. Later hoofd.gd van Leesspel (overgangen, bladen, terugknop).
static var nu: Hoofd
static var randen: Array[float] = [0.0, 0.0, 0.0, 0.0]
static var rust := false
const ARABISCH := preload("res://letters/ScheherazadeNew-Regular.ttf")
var scherm: Scherm

func _ready() -> void:
	nu = self
	for f: FontFile in [Stijl.LEES, Stijl.LEES_VET, Stijl.KNOP]: f.fallbacks = [ARABISCH]      # zo kan elk Label en elke Button ook Arabisch
	theme = Stijl.thema()
	ga("titel")

func ga(naam: String, gegevens := {}) -> Scherm:
	var s := (load("res://schermen/%s/%s.tscn" % [naam, naam]) as PackedScene).instantiate() as Scherm
	if scherm != null: scherm.queue_free()
	scherm = s
	add_child(s)
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.begin(gegevens)
	print("[start] scherm ", naam)
	return s

func blad() -> Scherm: return null
```

`hoofd.tscn`
```ini
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://hoofd.gd" id="1"]

[node name="Hoofd" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
mouse_filter = 2
script = ExtResource("1")
```

`schermen/titel/titel.gd`
```gdscript
# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
func begin(_g: Dictionary) -> void:
	var rij := VBoxContainer.new()
	add_child(rij)
	rij.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	rij.grow_horizontal = Control.GROW_DIRECTION_BOTH
	rij.grow_vertical = Control.GROW_DIRECTION_BOTH
	rij.add_theme_constant_override("separation", 16)
	for q: Array in [["schrijf", "باء\nSchrijf de baa"], ["wereld", "بَيْت\nLoop rond"]]:
		var b := Button.new()
		b.name = q[0]
		b.text = q[1]
		b.pressed.connect(func() -> void: Hoofd.nu.ga(q[0], {"plek": "vijver", "speler": "hond", "maatje": "muis"} if q[0] == "wereld" else {}))
		rij.add_child(b)
```

`schermen/titel/titel.tscn`
```ini
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://schermen/titel/titel.gd" id="1"]

[node name="Titel" type="Control"]
script = ExtResource("1")
```

`schermen/schrijf/schrijf.gd`
```gdscript
# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## De eerste bladzijde: een letter overtrekken met je vinger. Bovenaan de letter en eronder hoe je hem zegt.
const RIJ := [["ب", "baa"], ["ت", "taa"], ["ن", "noen"]]
var nr := 0
var _vlak := TekenVlak.new()
var _kop := Label.new()
var _onder := Label.new()

func begin(_g: Dictionary) -> void:
	for l: Label in [_kop, _onder]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(l)
	_kop.add_theme_font_override("font", Hoofd.ARABISCH)
	_kop.add_theme_font_size_override("font_size", 72)
	_onder.theme_type_variation = "Kop"
	add_child(_vlak)
	resized.connect(_leg)
	_leg()
	while is_inside_tree():
		_kop.text = RIJ[nr][0]
		_onder.text = RIJ[nr][1]
		_vlak.vraag(RIJ[nr][0], "over")
		if OS.is_debug_build(): _zeg_punten.call_deferred()
		await _vlak.klaar
		print("[start] geschreven ", RIJ[nr][1])
		if not is_inside_tree(): return
		await get_tree().create_timer(0.9).timeout
		nr = (nr + 1) % RIJ.size()

func _leg() -> void:
	var v := veilig()
	_kop.position = Vector2(v.position.x, v.position.y + 6.0)
	_kop.size = Vector2(v.size.x, 120.0)
	_onder.position = Vector2(v.position.x, v.position.y + 122.0)
	_onder.size = Vector2(v.size.x, 36.0)
	_vlak.size = Vector2(minf(v.size.x - 20.0, 440.0), minf(v.size.y - 190.0, 440.0))
	_vlak.position = Vector2(v.get_center().x - _vlak.size.x * 0.5, v.position.y + 176.0)

func _draw() -> void: draw_rect(Rect2(Vector2.ZERO, size), Stijl.LUCHT)

## Alleen voor de proef: waar de streken op het scherm liggen, zodat een script er een vinger langs kan halen.
func _zeg_punten() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var uit := []
	for i in _vlak._punt.size():
		if i == 0 or _vlak._streek[i] != _vlak._streek[i - 1]: uit.append([])
		var p := _vlak.position + _vlak._punt[i]
		uit[-1].append([roundi(p.x), roundi(p.y)])
	print("[punten] ", JSON.stringify(uit))
```

`schermen/schrijf/schrijf.tscn`
```ini
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://schermen/schrijf/schrijf.gd" id="1"]

[node name="Schrijf" type="Control"]
script = ExtResource("1")
```


5. **Projectinstellingen:**

`project.godot`

```ini
; Maat: 1 eenheid = 1 css-pixel op een telefoon van 360 breed. Het venster is 360 x 780; een browser met adresbalk is
; lager, daarom is 360 x 640 de kleinste maat waarop alles moet passen.
config_version=5

[application]

config/name="Start"
config/version="0.1"

run/main_scene="res://hoofd.tscn"
config/features=PackedStringArray("4.7", "GL Compatibility")
boot_splash/bg_color=Color(1, 0.968627, 0.92549, 1)
boot_splash/show_image=false

[autoload]

Staat="*res://los/staat.gd"
Geluid="*res://los/geluid.gd"

[debug]

gdscript/warnings/integer_division=0

[display]

window/size/viewport_width=360
window/size/viewport_height=640
window/size/window_width_override=360
window/size/window_height_override=780
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"
window/handheld/orientation=1
window/energy_saving/keep_screen_on=false

[importer_defaults]

texture={
"process/fix_alpha_border": false
}

[input_devices]

pointing/emulate_touch_from_mouse=true
pointing/android/enable_long_press_as_right_click=false

[rendering]

renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
textures/canvas_textures/default_texture_filter=0
textures/vram_compression/import_etc2_astc=true
environment/defaults/default_clear_color=Color(1, 0.968627, 0.92549, 1)
anti_aliasing/quality/msaa_2d=0

[editor]

import/use_multiple_threads=false
```

`export_presets.cfg`

```ini
[preset.0]

name="Web"
platform="Web"
runnable=true
advanced_options=false
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter="*.json"
exclude_filter=""
export_path=""
patches=PackedStringArray()
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false
script_export_mode=2

[preset.0.options]

custom_template/debug=""
custom_template/release=""
variant/extensions_support=false
variant/thread_support=false
texture_format/s3tc_bptc=false
texture_format/etc2_astc=true
html/export_icon=false
html/custom_html_shell=""
html/head_include=""
html/canvas_resize_policy=2
html/focus_canvas_on_start=true
html/experimental_virtual_keyboard=false
progressive_web_app/enabled=false
progressive_web_app/ensure_cross_origin_isolation_headers=false
progressive_web_app/offline_page=""
progressive_web_app/display=1
progressive_web_app/orientation=2
progressive_web_app/icon_144x144=""
progressive_web_app/icon_180x180=""
progressive_web_app/icon_512x512=""
progressive_web_app/background_color=Color(1, 0.968627, 0.92549, 1)
```

6. **Bouwen.** Godot zoekt de sjablonen in `XDG_DATA_HOME`; door dat naar een tijdelijke map te wijzen gebruik je de kleine Godot zonder iets op je eigen machine te veranderen. `bouw.sh <project> <map van Leesspel> <uitvoer> [debug|release]`:

`gereedschap/bouw.sh`
```bash
#!/usr/bin/env bash
# De kleinste webexport, met de eigen kleine Godot van Leesspel.    bouw.sh <project> <map van Leesspel> <uitvoer> [debug|release]
set -euo pipefail
PROJ="$(cd "$1" && pwd)"; LEES="$(cd "$2" && pwd)"; mkdir -p "$3"; UIT="$(cd "$3" && pwd)"; SOORT="${4:-debug}"
WERK="$(mktemp -d)"; trap 'rm -rf "$WERK"' EXIT
V="$(godot --version | grep -oE '^[0-9.]+\.[a-z]+[0-9]*')"
[ "$(cat "$LEES/gereedschap/godot/sjabloon/versie.txt")" = "$V" ] || { echo "Godot is $V, het sjabloon niet"; exit 1; }
mkdir -p "$WERK/data/godot/export_templates/$V"; cp "$LEES"/gereedschap/godot/sjabloon/web_nothreads_*.zip "$WERK/data/godot/export_templates/$V/"
export XDG_CONFIG_HOME="$WERK/config" XDG_DATA_HOME="$WERK/data"
stap() { timeout 300 godot --headless --path "$PROJ" "$@" > "$WERK/log" 2>&1 || { tail -20 "$WERK/log"; return 1; }
  if grep -qE '^(USER )?(SCRIPT )?ERROR:' "$WERK/log"; then grep -E -A4 '^(USER )?(SCRIPT )?ERROR:' "$WERK/log" | head -40; echo "BOUW FOUT"; exit 1; fi; }
stap --import >/dev/null || stap --import >/dev/null || stap --import      # de allereerste import valt soms om (zie LENEN.md); nog eens is genoeg
if grep -rnwFf "$LEES/gereedschap/godot/weg.txt" "$PROJ" --include=*.gd --include=*.tscn --exclude-dir=.godot | grep -vE '^[^:]+:[0-9]+:[[:space:]]*#' | sed 's/#.*//' | grep -wFf "$LEES/gereedschap/godot/weg.txt"; then echo "BOUW FOUT: dit zit niet in de kleine Godot"; exit 1; fi
stap "--export-$SOORT" Web "$UIT/index.html"
echo "BOUW GOED"; ls -l "$UIT" | awk '{print $5, $9}'
```

7. **Bekijken:** `node gereedschap/spel/serveer.js <uitvoer>` in Leesspel, en open http://localhost:8655/ .

### Valkuilen

Tegengekomen bij het uitproberen:

- **De eerste import valt soms om.** Zonder de map `.godot` stopte Godot in 13 van de 128 keer met een geheugenfout, bij het inlezen van de lettertypes; ook met alleen de drie letters van Leesspel. Nog eens draaien hielp altijd. Met `import/use_multiple_threads=false` in `project.godot` ging het 160 van de 160 keer goed. Die regel staat hierboven, en `bouw.sh` probeert het ook drie keer.
- **RTL: eerst in de boom, dan pas plaats en maat.** Een vak met `LAYOUT_DIRECTION_RTL` dat zijn `position` en `size` krijgt voor `add_child`, komt rechts buiten beeld terecht. Doe het erna, of leg het in een gewone container. In Leesspel gebeurt het vaak ervoor.
  Foto van voor en na: `beeld/start-rechts-naar-links.png`. (De klankregel op die foto was met de hand getypt en is fout: بَيْت is *bajt*. Precies daarom komt hij altijd uit het script.)
- **Zet RTL alleen op de Arabische regel**, niet op het hele scherm: anders klappen ook de knoppen en de Nederlandse tekst om.
- **Een losse Arabische regel blijft links staan.** Een ballon met alleen een Label lijnt links uit, ook als er Arabisch in staat. Zet twee schriften dus in twee Labels onder elkaar, elk met zijn eigen uitlijning. Midden in een Nederlandse zin gaat een Arabisch woord vanzelf goed.
- **Klinkertekens zijn klein** op de maat van een knop of ballon (18 tot 22): bijna niet te zien. Een leeswoord heeft een eigen, grotere maat nodig, en meer ruimte tussen de regels.
- **Een tik op het dier is geen stap.** Een foto waarop het dier niet beweegt zegt niets. Mijn eerste tik raakte het dier zelf (dan doet het een kunstje). Tik op een leeg stuk pad.
- **`FontFile.fallbacks` geldt voor het hele spel**, want `Stijl` deelt de letters. Een keer zetten in `hoofd.gd`, voor `Stijl.thema()`.

Uit de code, goed om te weten:

- `.json` gaat alleen mee in de export met `include_filter="*.json"`.
- De kleine Godot mist klassen die de editor wel heeft. Alleen de browser merkt dat. `bouw.sh` zoekt daarom op de namen in `gereedschap/godot/weg.txt`, en speel altijd een **debug**-export: de gewone zwijgt over fouten.
- Het beeld van een plek is 270 bij 360 kunstpixels, 1 kunstpixel is 4/3 eenheid. Een telefoon is 360 eenheden breed, een tablet meer: gebruik `veilig()` en `size`, nooit een vaste breedte.
- `Input.use_accumulated_input` gaat uit zolang het tekenvlak in beeld is; dat doet het zelf.
- De kist, het riet en andere losse dingen op een plek vragen geluidjes bij naam (`Geluid.speel("plons")`). Een geluid dat er niet is moet stil blijven, geen fout geven.

### Daarna, in deze volgorde

1. Echt geluid: `speel` en `toon` in de plaatsvervanger, met een paar bestanden uit `spel/geluid/`.
2. Onthouden: `Staat` die naar `user://` schrijft.
3. Het gesprek met een zin in twee schriften, en de RTL-leeszin.
4. De puntjes in `Schrijver`, met de nagemaakte kinderhand ernaast.
5. `Hoofd.stand()` en `spel/kern/brug.gd` met `spel/web/brug.js`: dan kan een script het spel spelen.
6. Pas dan het oor.

## 3. Wat niet mee mag

- **Opnames van kinderen.** Ook niet in een map buiten git, niet in een proef en niet in een bestandsnaam. In Leesspel zelf staan er geen; wat er als proef in `oor/proef/wav/` ligt zijn computerstemmen en een volwassen voorlezer (`oor/proef/wav/BRONNEN.md`). Metingen mogen mee als getal, zonder namen.
- **Paden, machinenamen, adressen, mailadressen.** Neem `ver.sh` en de instellingen eromheen niet over. Let ook op `gereedschap/stemmen/ver.sh`. Zet in git een neutrale naam en een `noreply`-adres voor de eerste commit. Zoek voor elke uitgave door alles heen op `/home/`, `@` en `192.168`, ook in de gemaakte bestanden.
- **Verwijzingen naar plannen die niemand heeft.** In het commentaar van Leesspel staat hier en daar `tmp/plan/...`. Die map zit niet in git. Haal de verwijzing weg als je zo'n bestand overneemt.
- **Varkens**: niet in beeld, geluid, tekst of eten. Er zit er ook geen in Leesspel. Neem de toets over die daarop let (`VERBODEN` in `gereedschap/spel/toets_inhoud.mjs`), en zet er de Arabische en verklankte woorden bij.
- **Figuren, plekken en zinnen van Leesspel als het nieuwe verhaal**: Klaverdal, Komma, Bakker Bol en de anderen. Het nieuwe spel heeft een eigen wereld. Eén knipoog mag: Stip noemt Komma haar neef. Als tijdelijk beeld in een proef is het prima.

**Zelfde adres, andere opslag.** Komt het nieuwe spel op hetzelfde webadres als Leesspel (zoals twee projecten op een GitHub-pagina), dan delen ze de opslag van de browser. Geef daarom eigen namen aan:
- `KAS` in `spel/web/sw.js` en `spel/web/waker.js`, en de twee plekken in `spel/web/brug.js` (nu `leesspel-bestanden`): de service worker gooit uit die kas weg wat hij niet kent, dus ook de bestanden van het andere spel;
- `KAS` en het pad in `oor/tinyasr-werker.js` (nu `leesspel-oor`);
- `EIGEN`, `ONS`, `leesspel-opslag`, `leesspel-oud` en `leesspel-raam` in `spel/web/bewaar.js`. Zonder `bewaar.js` bewaart elk Godot-spel in dezelfde database, en kan het ene raam wegschrijven wat het andere net bewaarde;
- `config/name` in `project.godot`: daar komt de map van `user://` vandaan;
- `soort` in het bewaarbestand (`spel/kern/spellen.gd`), zodat een bestand van het ene spel niet in het andere geladen wordt.
