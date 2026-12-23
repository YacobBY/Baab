# Het oor

Luistert of het kind iets zegt: de naam van een letter, een kort woord, of bij bootjes een van een paar letters. Alles gebeurt in de browser, op het toestel. Het verhaal hangt er nooit van af (`docs/ONTWERP.md`, hoofdstuk 8). De kant van het spel staat in `spel/kern/oor.gd`; hier staat hoe het luisteren zelf werkt.

    spel/kern/oor.gd  <->  spel/web/brug.js  <->  oor.js  ->  luister.js (de regels van een beurt)
                                                  |  werker "stem": klinkt er een stem?          0,5 MB, komt eerst binnen
                                                  |  werker "taal": wat werd er gezegd?          31 MB, op de achtergrond

De berichten staan bovenaan `oor.js`.

## Wat er gebeurt als een kind roept

1. De microfoon geeft blokken van 32 ms. `stem.js` zegt bij elk blok hoe zeker er een stem klinkt.
2. Is een stem 0,06 s weg, dan gaat hij alvast naar de herkenner, met 0,2 s van ervoor. Past het, dan is het antwoord er meteen. Zo niet, dan gaat hij na 0,26 s stilte nog eens, nu met de laatste b erbij.
3. De herkenner geeft per kaartje hoe goed de klank past (`kaart.js`), en hoe groot de kans is dat er niets gezegd werd.

| het oor hoort | uitslag |
|---|---|
| iets dat genoeg op het kaartje lijkt, en niet nog meer op iets anders | `goed` |
| zeker een stem, of zeker woorden, maar niet dit | `stem`, 1,5 s na de stem: het kind mag "eh... baa" zeggen, en wie na een ouder zegt ook |
| alleen het begin van een woord ("baa...") | hetzelfde, en komt er nog een stukje stem achter (de b), dan is het `goed` |
| iets waar niemand zeker van is, korter dan 0,1 s, een tik, muziek | niets: het blijft luisteren |
| zoveel tellen niets | `stil` |
| de herkenner is er nog niet, viel om, of doet er langer dan 1,4 s over | elke stem is `goed` |
| een kind dat blijft roepen | na 1,5 s alvast een antwoord |
| een tv die maar doorpraat | na 8 s `stem`, wat er ook klinkt |

**Het spel hoort zichzelf niet.** Zegt het spel iets, dan is het oor dicht tot 0,5 s erna, en het stil zijn begint dan opnieuw te tellen. Een stem die in die halve tel al begon telt mee als het daarvoor minstens 0,2 s stil was: dat is een kind dat vlug antwoordt. Een nagalm, of een luidspreker die achterloopt, begon eerder en telt dus niet. Twee dingen gingen daar nog mis:
- Is het laatste geluid heel kort (Baa die "b" zegt), dan komt het uit een trage luidspreker pas als het oor al open is. Een stem telt daarom pas 0,65 s nadat dat geluid begon.
- Roept een kind dwars door de nagalm heen, dan hoorde het oor een lange stem die bij het spel begon. Springt het geluid ineens vijf keer zo hard boven het zachtste van net uit, dan begint er nu een nieuwe stem.

**Een schreeuw vlak bij de microfoon** is zo vervormd dat de stemdetectie er soms geen stem meer in hoort. Heel hard geluid gaat daarom ook naar de herkenner.

## De kaartjes (`kaartjes.json`)

Bij elk id staat hoe de herkenner het zelf opschrijft (`zo`), hoe goed dat minstens moet passen (`grens`), en een paar andere woorden (`naast`), met hoeveel beter het kaartje moet passen dan dat. Onder nul mag het zoveel slechter.

**Waarom dat laatste.** Bij iets anders gaat elk kaartje een beetje mee omhoog: wie "taa" zegt komt ook bij Baa boven de grens. Met alleen een grens telde dat dus als goed. Maar طا past dan nog beter, en daaraan is het te horen. Sinds dat meetelt komt er half zoveel onterecht door, terwijl er evenveel goede roepen tellen (hieronder, "Gemeten"). Is het niet goed, dan is het `stem`: de letter zegt zijn klank nog eens, en de tweede stem telt altijd.

Wat ernaast staat is gekozen op getallen: de paar woorden die samen het best scheiden, voor de herkenner. Dat zijn soms andere dan je zou verwachten (كاف bij Baa).

**De schrijfwijzen.** Gemeten op het afsteldeel: 89 kinderopnames van "alif" en 41 van "baa", 98 en 172 van juffen en meesters die de naam netjes en klassiek zeggen, en dezelfde roepen kunstmatig langer gemaakt of met geroezemoes eronder.

| | |
|---|---|
| أليف bij Alif | blijft. Het lijkt slordig, maar bij drie van de tien juffen en meesters past dit het best. Het laat niets extra's door |
| آلاف bij Alif | blijft. Bij vier van de tien kinderen past dit het best. Zonder tellen er iets minder lange en rumoerige roepen |
| الف, zonder hamza | is weg. Alleen bij een heel lang aangehouden a won het iets, en het was goed voor twee derde van wat er bij Alif onterecht telde (14 % werd 5 %) |
| ن bij Noen, ر bij Raa, ب bij Baa, en zo bij 15 andere: de losse letter | is weg. Die past overal een beetje bij: bij Noen was hij de reden van bijna alles wat onterecht telde (18 % werd 0,4 %). Er viel wel iets goeds mee weg; dat komt terug met een lagere grens |
| باه bij Baa | is nieuw: een lange aa die uitademt. Bij een op de vier juffen en meesters past dit het best |
| به bij Baa | is weg: het deed niets |

Een hikje (hamza) aan het eind maakt niets uit: "baa'" met een hoorbaar hikje telde 23 van de 23 keer, zonder 189 van de 190.

Letters met een puntje of een dikke broer krijgen ook de Nederlandse klank erbij: een kind hoort het verschil tussen ح en ه nog niet.

**`begin`** staat alleen bij een woord, en wijst naar het kaartje van zijn eerste stuk (*baab* begint als Baa). Klinkt alleen dat, dan krijgt het kind nog even om de rest te zeggen.

**Een nieuw kaartje:** zet het erin met `"grens": -10` (een woord: `-13`) en `"naast": {}`, en laat `node oor/proef/meet.mjs lijst.tsv --kies <id>` op opnames zeggen wat ernaast moet. Neem de getallen dan ruim: heb je van een klank minder dan honderd opnames, zet ze dan 2 tot 3 lager dan het voorstel. Met krappe getallen gingen er op de keuring van andere letters toch goede roepen verloren.

## Gebruiken en toetsen

    oor/haal-modellen.sh            # het model en de stemdetectie, vaste versie, met controle (niet in git)
    oor/zet-klaar.sh <map>          # zet in <map> wat de browser nodig heeft; gereedschap/spel/pagina.sh gebruikt dit
    node oor/proef/los.mjs          # de regels van een beurt, en echte beurten in node; een halve minuut
    node oor/proef/proef.mjs        # in Chromium met een nagedane microfoon; twee minuten. Nodig: Playwright
    node oor/proef/proef.mjs --open # zelf roepen, op http://localhost:8793/proef/proef.html?laad: je ziet er ook alle getallen
    gereedschap/spel/test.sh oor    # de kant van het spel

`?oor=nep` geeft een nagedaan oor voor de proefspeler (`nep.js`), `?oor=geen` geen oor.

| bestand | wat |
|---|---|
| `oor.js` | de aansluiting: berichten, de twee werkers, de microfoon in de gaten houden |
| `luister.js` | klinkt er een stem, is hij klaar, en wat was het. Zonder browser |
| `kaart.js`, `kaartjes.json` | wanneer lijkt iets erop. Zonder browser |
| `herkenner.js`, `lib/` | de rekenkern. Zonder browser |
| `stem.js` | de stemdetectie, in gewoon JavaScript: werkt ook waar de rekenkern niet kan |
| `microfoon.js`, `opname-worklet.js`, `omreken.js` | geluid, 16 kHz |
| `werker.js`, `haal.js`, `bestanden.js` | rekenen naast de pagina; ophalen, controleren en bewaren (opslag `baab-oor`) |
| `maak-stem.mjs`, `tinyasr/` | hoe `stem.bin` en de rekenkern gemaakt zijn |

## Wat er mis kan gaan

| wat | wat het oor doet |
|---|---|
| de browser geeft geen 16 kHz (Firefox, sommige telefoons) | neemt zijn eigen tempo en rekent zelf om |
| de app gaat naar de achtergrond | de beurt is `weg`, de microfoon gaat los |
| er wordt twee minuten niet geluisterd | de microfoon gaat los |
| de AudioContext is opgeschort, of er komt geen geluid | na 2 s wekken, na 4 s de microfoon opnieuw openen, na 8 s `geen` |
| niemand geeft antwoord op de vraag om de microfoon | na 8 s `geen`; komt er later toch een ja, dan hoort het spel dat |
| de lijn valt weg tijdens het ophalen | probeert het nog drie keer en gaat verder waar hij was; daarna bij een volgende beurt |
| een bestand komt beschadigd of oud binnen | controleert sha256, haalt het nog een keer op |
| een oude browser zonder WebAssembly SIMD | geen herkenner: elke stem telt |

## Gemeten (23 december 2026)

Hele beurten, met dezelfde code en kaartjes als in het spel. De kaartjes zijn bepaald op andere sprekers dan waar hier mee gemeten is. "Alles" = elke opname van een kind, ook de zachte, afgeknipte en onduidelijke (alleen de helemaal stille zijn er niet meer). "Nagekeken" = alleen waar een ander luisterprogramma het woord ook in hoorde. De kinderen spreken thuis Arabisch; de juffen en meesters zeggen de naam netjes, lang en open. **Oud > nieuw**: met alleen een grens, en met wat ernaast staat erbij, op dezelfde opnames.

| de eerste keer goed, in % | kinderen, alles | kinderen, nagekeken | juffen en meesters | Nederlandse computerstem |
|---|---|---|---|---|
| Alif | 91 > 89 (66) | 98 > 98 (54) | 100 > 100 (50) | 100 > 100 (18) |
| Baa | 89 > 89 (44) | 100 > 97 (30) | 100 > 100 (82) | 100 > 94 (18) |
| Noen | 86 > 86 (50) | 100 > 100 (37) | 95 > 97 (39) | 100 > 100 (18) |
| Raa | 95 > 93 (55) | 100 > 100 (33) | 100 > 100 (51) | 100 > 100 (18) |
| baab | 95 > 95 (66) | 100 > 100 (61) | een opname | 100 > 100 (18) |
| naab, naar, ranaa, baabaa | geen opnames | geen opnames | geen opnames | 99 > 100 (72); hierop zijn ze ook afgesteld |
| **alle 28 letters** | **92,8 > 92,5** (1354) | 99,6 > 99,3 (1033) | 98,9 > 99,4 (522) | |

| iets anders gezegd, en toch goed, in % | kinderen en leerlingen | juffen en meesters |
|---|---|---|
| Alif gevraagd | 10 > 2 (250) | 20 > 7 (60) |
| Baa gevraagd | 21 > 9 (250) | 22 > 13 (60) |
| Noen gevraagd | 14 > 6 (250) | 23 > 0 (60) |
| Raa gevraagd | 33 > 15 (250) | 43 > 13 (60) |
| baab gevraagd | 17 > 11 (250) | 30 > 12 (60) |
| de andere 23 letters | 21 > 13 (470) | 31 > 12 (180) |

"Taa" telde bij Baa 8 van de 9 keer, en nu 1 van de 9. "Baab" bij Baa: 7 van de 7, nu geen. "Baa" bij baab: 17 van de 17, nu 9; de laatste b van een kind is vaak bijna niet te horen, dus strenger kan niet. Wat bij Baa overblijft is vooral faa, daad en zaa.

**Hoe eerlijk is dit?** De keuring is vier keer gedraaid, niet een keer. De eerste keer stonden de getallen in `naast` te krap: bij de andere 23 letters gingen er goede roepen verloren. Daarna is alles ruimer gezet (op het afsteldeel), is een fout in de meting hersteld (een van de woorden ernaast was bij veel opnames niet meegemeten), en gaan kuchen en lachen minder vlug voor Alif door. De cijfers zijn van de laatste keer. Van de vijf uit verhaal 1 telden er bij de kinderen 3 roepen meer en 5 minder, van de 281.

**Klassiek uitgesproken.** Alle namen en woorden in `spel/stem/ar/` tellen bij hun eigen kaartje. Heel lang aangehouden (kunstmatig uitgerekt, 1 tot 4,5 s) telt "baaaa'" 120 van de 120 keer en "raaaa" 110 van de 110. Bij Alif gaat het bij kinderen tot ruim twee tellen goed (35 van de 36), en daarna in 19 van de 24. Juffen en meesters: 30 van de 36, en 11 van de 24; dat was 33 en 14.

| verder, oud > nieuw | |
|---|---|
| bootjes, uit twee, drie of vier: het goede bootje | 99 > 98, 99 > 98 en 99 > 98 %; een ander bootje hoogstens 1 % |
| met zes stemmen door elkaar op de achtergrond, 20 of 10 dB zachter | 100 > 99,5 en 94 > 95 % goed, de rest is `stem` |
| een hele Nederlandse zin (154, computerstemmen) | goed: Baa 9 > 8, Alif 11 > 8, baab 11 > 5 %; de rest is `stem` |
| een kuch of een nies (22 opnames van 5 s, vaak meer kuchen) | goed: Baa 27 > 14, Alif 5 > 9, baab 9 > 9 %; de rest is meestal `stem` |
| lachen (10) | goed: Baa 20 > 10, Alif 30 > 50, baab 10 > 0 %; de rest is de helft `stem`, de helft stil |
| "eh... baa", met tot anderhalve tel ertussen | goed; na een langere stilte telt de "eh" al als `stem` |
| het spel praat zelf, uit de luidspreker met galm, 0 tot 0,3 s vertraagd (80 zinnen, 4 keer) | 0 van 320: het blijft stil. Eerder gemeten; hier doen de kaartjes niet mee |
| kloppen op een deur, klappen (10) | negen van de tien keer stil |
| tikken op tafel, toetsen, voetstappen, glas, wind, stofzuiger, wekker, kerkklok; harde muziek (16) | altijd stil; muziek de helft stil, de helft `stem`. Gemeten met de oude kaartjes |

Hoe kort "baa" van een kind is: midden 0,35 s stem, een op de twintig korter dan 0,14 s, de kortste 0,1 s.

**Snelheid**, in Chromium, vanaf het echte eind van het woord tot de uitslag op de pagina: 0,2 tot 0,4 s op een snelle bureaucomputer; op een vier keer zo traag toestel 0,5 tot 0,7 s; acht keer zo traag ongeveer 1 s. Rekenen kost 0,1 s per vraag, met een draad. Voor de vijf kaartjes van verhaal 1 gaan er nu gemiddeld zes woorden mee in plaats van vijf; dat kost 3 tot 16 duizendsten meer. 95 van de 100 keer is de eerste vraag (0,06 s na de stem) al genoeg. Het laden duurt 0,4 s uit de opslag; de herkenner neemt 112 MB geheugen.

Hoofdstukje 1 is een keer helemaal gespeeld met dit oor (nog met de oude kaartjes), in Chromium, met een computerstem die om de twee tellen "baa", "alif" of "baab" roept: het liep door tot het eind.

**Niet gemeten:** een echte telefoon, een kind dat thuis Nederlands spreekt, en Firefox en Safari.

Ter vergelijking: met de vergelijking op letters (`docs/TECHNIEK.md`) was het 69 % van de letternamen en 79 % van de woorden, uit drie kaartjes die op elkaar lijken.

### Een ander model?

Er zijn kleine modellen die op voordracht van de Koran geleerd zijn en klanken opschrijven in plaats van woorden. Drie ervan zijn op dezelfde opnames gelegd (het afsteldeel, hoe goed klinkt elke letternaam):

| model | licentie | grootte | de beste van 28 letters is de goede: kinderen / juffen | iets anders telt mee, als er 5 % van de goede mag wegvallen |
|---|---|---|---|---|
| tinyasr, zoals hier | GPL-3.0-or-later | 31 MB | 89 / 85 % | 2 % |
| `Hisnlabs/tajweed-v2` | Apache-2.0 | 23 MB | 51 / 57 % | 28 % |
| `ridloabelian/quran-recitation-align` | Apache-2.0 | 26 MB | 49 / 58 % | 35 % |
| `sysofwan/hifzguide-muaalem-mini` (int4) | AGPL-3.0, geleerd op geluid dat niet-commercieel moet blijven | 133 MB | 34 / 41 % | 48 % |

Overstappen heeft dus geen zin. Ze zijn geleerd op volwassen mannen die hele verzen zeggen, en een losse letter van een kind kennen ze niet. (`fryad-yaseen/quran-phoneme-ctc-tiny-v2` heeft geen licentie en is niet geprobeerd.) Wel schrijven ze op of een aa kort of lang is, en dat kan tinyasr niet.

## Licentie

GPL-3.0-or-later, net als tinyasr. Bronvermelding: `tinyasr/BRON.txt`. De proefopnames: `proef/wav/BRONNEN.md`.
