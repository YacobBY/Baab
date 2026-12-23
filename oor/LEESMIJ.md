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

Een nieuw kaartje: zet het erin met `"grens": -12`, en meet. De twee vaste woorden (sjams, qamar) gaan altijd mee; past een daarvan beter, dan was het dat.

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

GEMETEN

## Licentie

GPL-3.0-or-later, net als tinyasr. Bronvermelding: `tinyasr/BRON.txt`. De proefopnames: `proef/wav/BRONNEN.md`.
