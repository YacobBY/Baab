# Het geluid van Baab

Hier wordt alles gemaakt wat klinkt, behalve de stemmen (`gereedschap/stem/`). Alles is uitgerekend: geen opnames, geen samples, geen muziek van anderen. Nodig: Python 3
met numpy, scipy en matplotlib, en ffmpeg met libvorbis.

    gereedschap/geluid/maak.py               # alles opnieuw -> spel/geluid/ en lijst.json; een paar tellen. Twee keer maken geeft dezelfde bestanden
    gereedschap/geluid/maak.py plop brom     # alleen deze
    gereedschap/geluid/keur.py               # meet de bestanden na, tekent ze, en maakt tmp/geluid/luister.html: een vel om te luisteren

| bestand | wat |
|---|---|
| `klank.py` | de bouwstenen: toon, geruis, stem, snaar, galm, luidheid, wegschrijven. Van Leesspel |
| `effecten.py` | de korte geluidjes die Baab van Leesspel leent, met dezelfde recepten |
| `stad.py` | wat Baab zelf heeft: de tonen van de letters, het brommen, de meeuw, de lichtjes, de poort, de bootjes, de film, het slot |
| `sfeer.py` | de laag die rondloopt: de zee |

**Een geluid erbij:** een recept in `stad.py`, `maak.py <naam>`, `keur.py`. Meer hoeft niet; `lijst.json` volgt vanzelf. Een geluid dat er niet is blijft in het spel stil.

## De tonen van de letters

Alif b4, Baa d5, Noen e5, Raa g5: `Geluid.speel("letter_baa")`. Zo na elkaar (lang, kort, kort, lang) zijn ze het begin van het liedje van de stad. Dat liedje zit ook in de
titeldeur, de film en het slot van een hoofdstukje. Elk woord krijgt vanzelf zijn eigen wijsje; baabaa is de roep waarmee elk kind zijn papa roept. Alles staat in dezelfde
gewone ladder (g a b d e), dus een letter past ook over een lichtje of het akkoord van de poort heen.

## De film van het begin

Vier stukken die over elkaar heen beginnen. In het stuk zelf telt de tijd vanaf het begin van het bestand.

| wanneer | geluid | duurt | wat er wanneer klinkt |
|---|---|---|---|
| 0,0 s | `film_nacht` | 9,8 s | de zee; vanaf 0,6 s het liedje als speeldoos, de laatste noot op 8,0 s |
| 9,2 s | `film_uit` | 4,2 s | de lamp flakkert op 0,35, 0,75, 1,0 en 1,45 s; vanaf 1,75 s loopt het liedje leeg; uit op 3,0 s |
| 12,8 s | `film_vlucht` | 6,7 s | schrik op 0; de zwerm stijgt tot 3,7 s en blijft dan hangen |
| 19,0 s | `film_ochtend` | 9,6 s | het wordt licht; meeuw op 2,4 s; het liedje van 4,0 tot 7,5 s; de sloep tegen de kade op 8,1 s |

Slaat een kind de film over: `Geluid.demp(true)`, een kwart tel wachten, `Geluid.demp(false)`. Dan is alles wat nog klonk zacht weg.

## De regels (keur.py meet ze)

- **Elke soort zijn eigen luidheid**, en altijd zachter dan een stem (`LUIDHEID` in `effecten.py`). Klinkt er een stem, dan zakt al het andere nog eens 8 dB.
- **Niets is schel:** `tem` haalt van elk geluidje het deel tussen 2,5 en 6 kHz terug.
- **Ook op een telefoon te horen:** een kleine luidspreker geeft onder 400 Hz bijna niets.
- **Geen klik** aan het begin of het eind, en elke noot klopt op een paar honderdste na.
- **Zonder de zee samen onder 400 kB.** Elk Ogg-bestand heeft een kop van 3,5 kB; een kort geluidje is dus nooit kleiner.
- **Een ander aantal puntjes klinkt nooit als iets dat mis is:** `lichtje_op` gaat omhoog en blijft hangen, als een vraag.

## Waarom het zo gemaakt is

Er kon bij het maken niemand luisteren. Daarom luisterden er twee modellen mee die geluid herkennen (AST en CLAP). Of het MOOI is moet een mens nog zeggen. Wat ze leerden:

| geluid | klonk eerst als | nu |
|---|---|---|
| slapende letters | een mug: gelijkmatig, met geruis erdoor | neurien: losse hm's, elk met een zuchtje, en een toon die nooit helemaal stilstaat |
| een plank, de poort | een trommel: zuivere tonen die naklinken | kloppen op hout: tonen die niet bij elkaar passen, kort, en veel doffe klap |
| water | geruis: ruis met een golf erin | stromend water: honderden kleine belletjes per tel, elk met een eigen toon |
| een lichtje dat vliegt | een kat: een toon die op en neer glijdt | glinsteren: een rijtje kleine klokjes |
| de meeuw | gekrijs, en van ver een kraai | een meeuw die "aaa!" roept, vlakbij (`krijs`) en ver weg (`meeuw`) dezelfde |
