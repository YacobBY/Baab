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
| iets dat boven de grens van het kaartje uitkomt | `goed` |
| zeker een stem, of zeker woorden, maar niet dit | `stem`, 0,6 s na de stem: het kind mag "eh... baa" zeggen |
| iets waar niemand zeker van is, korter dan 0,1 s, een tik, muziek | niets: het blijft luisteren |
| zoveel tellen niets | `stil` |
| de herkenner is er nog niet, viel om, of doet er langer dan 1,4 s over | elke stem is `goed` |
| een kind dat blijft roepen | na 1,5 s alvast een antwoord |

**Het spel hoort zichzelf niet.** Zegt het spel iets, dan is het oor dicht tot 0,5 s erna, en het stil zijn begint dan opnieuw te tellen. Een stem die in die halve tel al begon telt mee als het daarvoor minstens 0,2 s stil was: dat is een kind dat vlug antwoordt. Een nagalm, of een luidspreker die achterloopt, begon eerder en telt dus niet.

**Een schreeuw vlak bij de microfoon** is zo vervormd dat de stemdetectie er soms geen stem meer in hoort. Heel hard geluid gaat daarom ook naar de herkenner.

## De kaartjes (`kaartjes.json`)

Bij elk id staat hoe de herkenner het zelf opschrijft, en een grens. Die grens is gemeten: bij iets heel anders (een andere klinker) komt een op de zeven keer toch zo hoog. Lager zetten helpt een kind nauwelijks en laat meer door; hoger zetten laat vooral "baa" vallen. Letters met een puntje of een dikke broer krijgen ook de Nederlandse klank erbij: een kind hoort het verschil tussen ح en ه nog niet.

Een nieuw kaartje: zet het erin met `"grens": -12` (voor een kort woord een goed begin), en laat `node oor/proef/meet.mjs lijst.tsv --grens` op opnames zeggen welke grens erbij hoort. De twee vaste woorden (sjams, qamar) gaan altijd mee; past een daarvan beter, dan was het dat.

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
| er wordt een halve minuut niet geluisterd | de microfoon gaat los |
| de AudioContext is opgeschort, of er komt geen geluid | na 2 s wekken, na 4 s de microfoon opnieuw openen, na 8 s `geen` |
| niemand geeft antwoord op de vraag om de microfoon | na 8 s `geen`; komt er later toch een ja, dan hoort het spel dat |
| de lijn valt weg tijdens het ophalen | probeert het nog drie keer en gaat verder waar hij was; daarna bij een volgende beurt |
| een bestand komt beschadigd of oud binnen | controleert sha256, haalt het nog een keer op |
| een oude browser zonder WebAssembly SIMD | geen herkenner: elke stem telt |

## Gemeten (23 december 2026)

Hele beurten, met dezelfde code en kaartjes als in het spel. De grenzen zijn bepaald op andere kinderen dan waar hier mee gemeten is. "Alles" = elke ruwe opname, ook de stille, afgeknipte en verkeerde: zo slecht is het op zijn ergst. "Nagekeken" = alleen opnames waar een ander luisterprogramma het woord ook in hoorde. De kinderen spreken thuis Arabisch.

| de eerste keer | kinderen, alles: goed / stem / stil | kinderen, nagekeken: goed | Nederlandse computerstem | Arabische opname van het spel |
|---|---|---|---|---|
| Alif | 91 / 4 / 5 % (114) | 98 % (54) | 94 % (16) | goed |
| Baa | 87 / 4 / 9 % (92) | 100 % (30) | 100 % (16) | goed |
| Noen | 93 / 0 / 7 % (60) | 100 % (37) | 100 % (16) | goed |
| Raa | 97 / 2 / 2 % (60) | 100 % (34) | 94 % (16) | goed |
| baab | 94 / 0 / 6 % (114) | 100 % (61) | 100 % (16) | goed |
| naab, naar, ranaa, baabaa | geen opnames | geen opnames | 100 % (4 x 16) | goed |
| alle 28 letters | 91 / 3 / 6 % (500) | 99,6 % (1033) | 96 % (240) | 35 van 35 |

| verder | |
|---|---|
| een andere letter of een ander woord telt toch als goed (250 per kaartje) | Alif 12, Baa 23, Noen 14, Raa 30, baab 18, naab 18, naar 18, ranaa 16, baabaa 30 %. Vaak met dezelfde klinker: taa voor baa |
| bootjes, uit twee, drie of vier: het goede bootje / een ander | 98 / 1, 98 / 2, 97 / 3 % |
| met zes stemmen door elkaar op de achtergrond, 20 of 10 dB zachter | 98 of 78 % goed, de rest is `stem` |
| het spel praat zelf, uit de luidspreker met galm, 0 tot 0,3 s vertraagd (80 zinnen, 4 keer) | 0 van 320: het blijft stil. Zou het oor open staan: 91 % stem, 8 % goed |
| tikken op tafel, kloppen op een deur, toetsen, klappen, voetstappen, glas, wind, stofzuiger, wekker, kerkklok | altijd stil |
| hoesten, niezen (22 opnames van 5 s, vaak meer kuchen) | twee op de drie keer stem, een op de vijf stil; goed: bij Alif en baab een op de zeven, bij Baa een op de drie |
| lachen (10) | de helft stil, de rest meestal stem |
| muziek, hard (16) | de helft stil, de helft stem |

Hoe kort "baa" van een kind is: midden 0,35 s stem, een op de twintig korter dan 0,14 s, de kortste 0,1 s.

**Snelheid**, in Chromium, vanaf het echte eind van het woord tot de uitslag op de pagina: 0,2 tot 0,4 s op een snelle bureaucomputer; op een vier keer zo traag toestel 0,5 tot 0,7 s; acht keer zo traag ongeveer 1 s. Rekenen kost 0,1 s per vraag, met een draad. 95 van de 100 keer is de eerste vraag (0,06 s na de stem) al genoeg. Het laden duurt 0,4 s uit de opslag; de herkenner neemt 112 MB geheugen.

Hoofdstukje 1 is een keer helemaal gespeeld met dit oor, in Chromium, met een computerstem die om de twee tellen "baa", "alif" of "baab" roept: het liep door tot het eind.

**Niet gemeten:** een echte telefoon, een kind dat thuis Nederlands spreekt, en Firefox en Safari.

Ter vergelijking: met de vergelijking op letters (`docs/TECHNIEK.md`) was het 69 % van de letternamen en 79 % van de woorden, uit drie kaartjes die op elkaar lijken.

## Licentie

GPL-3.0-or-later, net als tinyasr. Bronvermelding: `tinyasr/BRON.txt`. De proefopnames: `proef/wav/BRONNEN.md`.
