# Wat Baab van Leesspel leent

Op 23 december 2026 groeide het spel uit een proefje met 36 bestanden van Leesspel en 9 kleine plaatsvervangers. Hoe het nu in elkaar zit staat in `BOUW.md`. Dit document is er voor de volgende verhalen: wat er al van Leesspel in zit, wat er daar nog te halen valt, en waar je op let.

Leesspel is openbaar: https://github.com/YacobBY/Leesspel (ook Godot 4.7.2 in de browser, met GDScript). Paden onder "in Leesspel" tellen vanaf de wortel daarvan, stand 23 december 2026 (commit `e42052db`). Er wordt daar doorgewerkt: neem een kopie van wat je nodig hebt.

**Licentie.** Leesspel is GPL-3.0-or-later. Wie er code of beeld uit overneemt maakt een spel onder dezelfde licentie, met openbare broncode. Laat de regel `SPDX-License-Identifier` boven elk bestand staan en noem Leesspel als bron. Staat er hieronder geen licentie bij, dan is het eigen werk van Leesspel. Wat van anderen komt staat er apart bij.

## 1. Per onderdeel

### Al overgenomen

| onderdeel | in Baab | wat ermee gedaan is |
|---|---|---|
| De kleine Godot, en hoe je hem bouwt | `gereedschap/godot/` | zo overgenomen. De licentie van Godot (MIT) gaat mee in elke bouw. Zelf bouwen hoeft alleen als je een klasse mist: `weg.txt` zegt wat eruit is |
| Rondlopen | `spel/schermen/wereld/`, `spel/kern/platen.gd` | bijna zo. Alleen in `wereld.gd` kwamen er ruim tweehonderd regels bij: voor de regie, voor tikken die goed vallen, voor de grote letter die voor niemand mag staan, en voor de lucht boven de plek op een lange telefoon. Houd dat klein: dan kun je een nieuwere versie van Leesspel nog overnemen |
| Stijl, knoppen, ballon, letters | `spel/ui/stijl.gd`, `pixelvak.gd`, `ballon.gd`, `spel/letters/` | bijna zo. De letters (OFL 1.1) hebben geen ā ī ḥ ṣ ʿ: dat worden blokjes. Wil je die laten zien, maak de letter dan opnieuw met `gereedschap/spel/letters.py` van Leesspel |
| Plekken, dieren en spullen tekenen | `gereedschap/kunst/` | zo, met eigen plekken en onderdelen. Zie hieronder |
| Twee dieren: konijn en olifant | `spel/beeld/dieren/` | zo. De olifant is er alleen nog voor een dier dat geen eigen vel heeft (`INVAL` in `ui/portret.gd`) |
| Hoe je een rond dier tekent, en hoe ogen, mond en snorharen werken | `gereedschap/kunst/kern/` | daar is Stip mee gemaakt: hoe zij eruitziet, haar lijf, haar oren, haar staart en alles wat ze doet zijn eigen werk (`kern/dieren/stip.gd`) |
| De poes, en het portret van poes en olifant | `gereedschap/kunst/kern/dieren/` (`baba.gd`, `rana.gd`, `nabil.gd`) | daar bouwen Baba, Rana en Nabil op voort: hun kleuren, hun kleren en Baba's lijf zijn eigen werk. De vellen zelf zijn hier gebakken |
| Schrijven | `spel/ui/tekenvlak.gd`, `spel/kern/schrijver.gd`, `spel/tests/kinderhand.gd` | het idee en de afspraken; de code is grotendeels nieuw (`TECHNIEK.md`) |
| Hoofdscherm, bewaren, geluid, brug, onderpaneel, portret | `spel/hoofd.gd`, `spel/kern/`, `spel/ui/` | naar Leesspel, en veel kleiner |
| Het oor | `oor/` | de microfoon, het omrekenen en het ophalen. Het vergelijken is nieuw: op klank, en niet op letters (`oor/tinyasr/LEESMIJ.md`) |
| De pagina, spelen zonder internet, online zetten | `spel/web/`, `gereedschap/spel/` | aangepast, met eigen namen voor de opslag (hoofdstuk 3) |
| Geluidjes | `spel/geluid/`, `gereedschap/geluid/` | dezelfde recepten, en eigen geluid erbij |
| Een stem maken | `gereedschap/stem/` | aangepast (`spel/stem/LEESMIJ.md`) |
| De proefspeler en de proeven | `gereedschap/spel/`, `spel/tests/` | naar Leesspel, en veel kleiner |

In `spel/los/` staan nog zes **plaatsvervangers** voor stukken die `wereld.gd` kent en Baab niet heeft: kleren, klein leven, sterrenbeeld, spelletjes, het verhaal van Leesspel, en wat over verhalen heen blijft. Wil je zo'n stuk echt hebben, vervang dan de plaatsvervanger. De namen en de functies zijn gelijk.

### Nog te halen

| onderdeel | in Leesspel | grootte | wanneer, en hoe |
|---|---|---|---|
| Dierentaal: korte geluidjes van echte dieren | `spel/geluid/taal.*`, `gereedschap/geluid/taal.py`, `knip.py` en `opname/` | 1,3 MB, bron 6 MB | als een dier iets zegt wat het kind leest. Echte opnames: CC0, publiek domein en CC BY 3.0; `opname/HERKOMST.md` moet mee, en de makers in de aftiteling |
| Een bord waar een letter mist | `spel/schermen/letterbord/` | 46 kB | alleen het idee, voor de puntjesborden: een andere letter geeft een ander woord, en dat gebeurt dan. De code zet losse letters naast elkaar, en dan valt Arabisch uit elkaar |
| Letterproef: een scherm om letters te voelen | `spel/schermen/letterproef/` | 5 kB | handig bij nieuwe letters; aanpassen |
| Klein leven en weer | `spel/schermen/wereld/leven.gd`, `weer.gd`, `hemel.gd`, `spel/leven/`, `spel/beeld/leven*` | 300 kB | later, zo. Mooi, maar niet nodig |
| Muziek | `gereedschap/geluid/muziek.py` | | later: eigen wijsjes, met hetzelfde gereedschap |
| Spelletjes in een vaste vorm | `spel/kern/speelvorm.gd`, `spel/ui/spelstrook.gd`, `spel/schermen/proefspel/` | 38 kB | pas als er een spelletje bij komt. Houd de afspraak dat elk spel zelf zijn volgende goede zet kan geven: daarmee toets je alles vanzelf |
| Kaart | `spel/schermen/kaart/`, `gereedschap/kunst/onderdelen/kaart.gd` en `kaarten.gd` | 47 kB | later: vanaf verhaal 2 zijn er genoeg plekken |
| Meer kinderen op een toestel, en bewaren in een bestand | `spel/kern/spellen.gd`, `spel/web/bewaar.js`, `spel/schermen/spellen/` en `bestand/` | 56 kB | later, met eigen namen (hoofdstuk 3) |
| Pakketten: veel losse pakketten, elk pas als iemand het nodig heeft | `spel/pakketten.json`, `spel/kern/pakket.gd`, `gereedschap/spel/pakket.gd` en `toets_pakketten.mjs` | 28 kB | bij verhaal 2 en verder. Voor verhaal 1 zijn er twee pakketten, en dat is hier zelf gemaakt en veel kleiner (`BOUW.md`, "Een uitgave heeft twee pakketten") |
| Toetsen op het verhaal | `gereedschap/spel/toets_puzzels.js`, `toets_inhoud.mjs` | 70 kB | als voorbeeld: loopt er niemand vast, en staan er geen verboden woorden in (`VERBODEN`)? Die tweede toets heeft Baab nog niet |
| Een hele zin die meekleurt | `spel/ui/leeszin.gd` | 9 kB | pas bij zinnen, in een tweede seizoen. Zoals hij is staan Arabische woorden in de verkeerde volgorde; met `layout_direction = Control.LAYOUT_DIRECTION_RTL` klopt het ([foto van voor en na](beeld/start-rechts-naar-links.png)) |
| Jaargetijden, kleren | `spel/jaargetijden/`, `spel/kern/kleren.gd`, `spel/beeld/kleren/` | 6 MB elk | later. Kleren kunnen een beloning zijn |

**Niet:** de verhalen, de meeste spelletjes en het grote gesprek (Nederlands leesniveau, en in Baab blijft een gesprek op de plek zelf), de meelezer, `ver.sh` en alles over andere machines.

**Dieren die er al zijn** (20): hond, poes, konijn, gans, vos, kangoeroe, muis, egel, uil, vogel, beer, leeuw, olifant, schaap, schildpad, pinguin, wasbeer, das, draak, mol. Er is geen kameel, geit, ezel of kip. Elk dier staat in vier richtingen. Bijna allemaal kunnen ze: rust, kijken, knipperen, lopen, praten, wijzen, zwaaien, juichen, schrikken, sip, zitten, liggen, slapen. Portretten hebben zeven gevoelens met bewegende mond.
Voor de verhalen in `SEIZOEN.md` zijn er dus al een das, een leeuw, een beer, een wasbeer, een gans, een mol en een schildpad. De haan, de ooievaar en de walvis zijn er niet.

### Een nieuwe plek, een nieuw dier
Het gereedschap zit in Baab zelf, in `gereedschap/kunst/`. Lees daar eerst `LEESMIJ.md`, en kijk in `LIJST.md` wat er al is.
- **Een plek:** `cp -r sjabloon plekken/<naam>`, verander `plek.gd`, dan `./keur.sh <naam>`. Er komt een kijkvel in `tmp/keur/`, en de plek ligt in `spel/plekken/`. Bekijk het vel echt. Tekst komt nooit in het beeld: het Arabisch op een bord tekent het spel zelf (`spel/ui/opschrift.gd`), dus laat het hout daar leeg en van één kleur.
- **Een dier:** kopieer `kern/dieren/_sjabloon.gd` en `kern/dieren/_sjabloon_portret.gd`, dan `./keur.sh dier <naam>`. Bij `"plek"` zet je waar hij op het kijkvel staat.

[Zo zien het sjabloon van een kamer en dat van een dier eruit](beeld/start-nieuw.png), voor er iets aan veranderd is.

## 2. Waar je op let

Tegengekomen bij het uitproberen:
- **De eerste import van Godot valt soms om.** Zonder de map `.godot` stopte hij in 13 van de 128 keer met een geheugenfout, bij het inlezen van de lettertypes. Nog eens draaien hielp altijd. Met `import/use_multiple_threads=false` in `project.godot` ging het 160 van de 160 keer goed; die regel staat erin, en `bouw.sh` probeert het ook drie keer.
- **RTL: eerst in de boom, dan pas plaats en maat.** Een vak met `LAYOUT_DIRECTION_RTL` dat zijn `position` en `size` krijgt voor `add_child`, komt rechts buiten beeld terecht. Doe het erna, of leg het in een gewone container.
- **Zet RTL alleen op de Arabische regel**, niet op het hele scherm: anders klappen ook de knoppen en de Nederlandse tekst om.
- **Een losse Arabische regel blijft links staan.** Een ballon met alleen een Label lijnt links uit, ook als er Arabisch in staat. Zet twee schriften dus in twee Labels onder elkaar, elk met zijn eigen uitlijning. Midden in een Nederlandse zin gaat een Arabisch woord vanzelf goed.
- **Klinkertekens zijn klein** op de maat van een knop of ballon (18 tot 22): bijna niet te zien. Een leeswoord hoort dus op een bord.
- **Typ de klankregel nooit met de hand.** Op [die foto](beeld/start-rechts-naar-links.png) staat *beet* onder بَيْت, en dat is fout: het is *bajt*. Hij komt altijd uit `arabisch.py`.
- **Een lettertype dat je alleen binnen `_draw()` laadt** is weg voor er getekend wordt: dan zie je dichte blokjes. Bewaar het in een variabele, of gebruik `Hoofd.ARABISCH`.
- **`FontFile.fallbacks` geldt voor het hele spel**, want `Stijl` deelt de letters. Het staat een keer in `hoofd.gd`.
- **`.json` gaat alleen mee in de bouw** met `include_filter="*.json"` in `export_presets.cfg`. Dat staat er; een andere soort bestand moet erbij.

## 3. Wat niet mee mag

- **Opnames van kinderen uit Leesspel.** Ook niet in een map buiten git, niet in een proef en niet in een bestandsnaam. In Leesspel zelf staan er geen. Metingen mogen mee als getal, zonder namen.
  Dat is iets anders dan **Abjad-Kids**: een verzameling die de makers zelf openbaar zetten, met een open licentie (MIT). Daar is het oor mee afgesteld en gemeten, en meer niet. Die opnames blijven op de computer waar gemeten wordt, buiten git. Er zit niets van in het spel, en er komt geen naam uit in een tekst (`gereedschap/stem/online/LEESMIJ.md`).
- **Paden, machinenamen, adressen, mailadressen.** Zoek voor elke uitgave door alles heen op `/home/`, `@` en `192.168`, ook in de gemaakte bestanden. `zet-online.sh` kijkt zelf ook naar paden en netwerkadressen. In git staan een neutrale naam en een `noreply`-adres: houd dat zo.
- **Verwijzingen naar plannen die niemand heeft.** In het commentaar van Leesspel staat hier en daar `tmp/plan/...`. Die map zit niet in git. Haal de verwijzing weg als je zo'n bestand overneemt.
- **Varkens**: niet in beeld, geluid, tekst of eten. Er zit er ook geen in Leesspel.
- **Figuren, plekken en zinnen van Leesspel als het nieuwe verhaal**: Klaverdal, Komma, Bakker Bol en de anderen. Baab heeft een eigen wereld. Eén knipoog mag: Stip noemt Komma haar neef. Als tijdelijk beeld is het prima, tot er eigen beeld is.

**Zelfde adres, andere opslag.** Komt Baab op hetzelfde webadres als Leesspel (zoals twee projecten op een GitHub-pagina), dan delen ze de opslag van de browser. Daarom heet alles wat Baab bewaart `baab-...`: de bestanden voor zonder internet (`spel/web/sw.js` en `waker.js`), het model van het oor (`oor/haal.js`), de database en het tweede raam (`spel/web/opslag.js`). Komt er iets bij dat bewaart, geef het dan ook zo'n naam. Neem je `spellen.gd` over, geef dan `soort` in het bewaarbestand een eigen naam, zodat een bestand van het ene spel niet in het andere geladen wordt.
