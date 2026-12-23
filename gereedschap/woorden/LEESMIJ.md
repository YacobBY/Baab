# Woordenbank

404 Standaardarabische woorden van 2 tot 5 letters, met klinkertekens, en het rekenwerk erbij. Alles draait met gewone Python 3; alleen `zoekop.py` heeft `requests` nodig.

| bestand | wat |
|---|---|
| `woorden.tsv` | de lijst; wordt gemaakt, dus niet met de hand veranderen |
| `kandidaten.tsv` | hier voeg je woorden toe of haal je ze weg (het derde vak: Engelse woorden die in het woordenboek moeten staan) |
| `puntjes.tsv` | groepjes die op elkaar lijken: door puntjes, door klank, of alleen door klinkertekens |
| `arabisch.py` | letters, vormen, ondertitel (heel, of in hokjes per letter), ontbrekende tekens; **de tabel met de Nederlandse schrijfwijze staat bovenin** |
| `spel.py` | maakt `spel/kern/woorden.json`: welke letters en borden er in welk hoofdstukje komen. **De tabel staat bovenin**; het stopt bij een woord dat daar nog niet kan |
| `volgorde.py` | welke woorden kan een kind lezen bij welke volgorde van letters |
| `WEGGELATEN.md`, `grof.txt` | wat eruit ging en waarom; woorden die niet mogen ontstaan |
| `zoekop.py`, `kijkna.py`, `maak.py` | ophalen, nakijken, lijst maken |
| `GROETEN.md` | groeten en uitroepen om te laten horen (niet om te lezen), en wat namen in andere talen betekenen |
| `namen.tsv` | de namen die op een bord komen, met hun ondertitel; `puntjes.py --gevaar` leest ze mee |
| `NAGEKEKEN.md`, `blind.tsv` | tweede controle: wat er veranderde, en de blinde lijst van de nakijker (van de lijst zoals die toen was) |
| `gevonden/` | de volgordes die `--zoek` vond, met alle woorden |

## Gebruik
```
python3 arabisch.py بَيْت الشَّمْس
python3 spel.py                                          (na elke verandering in de tabel van spel.py of in arabisch.py)
python3 volgorde.py "ا ب د ر | و ن ي ت | م س ك ل"       (--kort: alleen de tekenbare woorden)
python3 volgorde.py --zoek                               (een minuut)
python3 volgorde.py --zoek --klank 6                     (moeilijke klanken liever later)
python3 volgorde.py --zoek --begin "ا ب د ر"
python3 puntjes.py --romp نَوْم بُوم                       (dezelfde romp?)
python3 puntjes.py --gevaar                              (wat wordt met andere puntjes een naar woord?)
python3 puntjes.py --uit بَيْت --ken "ا ب ن ر ت ي د و"     (alles wat op die romp kan ontstaan, met de letters die het kind kent)
```
Een woord erbij: regel in `kandidaten.tsv`, dan `zoekop.py kandidaten.tsv`, `maak.py`, `puntjes.py`. `maak.py` stopt als er een klinkerteken mist, een woord te lang is of dubbel staat.
`maak.py` kijkt elk woord na in de bladzijden die `zoekop.py` ophaalde (`cache_wiktionary/`, niet in git). Heb je die niet, draai dan altijd eerst `zoekop.py kandidaten.tsv` (een paar minuten): anders staat straks achter alle woorden *twijfel*.
Een klank anders schrijven: de tabel in `arabisch.py`, dan `maak.py`, `puntjes.py` en `spel.py`. Tests: `arabisch_proef.py`; die zegt het ook als `woorden.json` niet meer klopt.

## Afspraken
- **Zonder naamvalsuitgang**, zoals je een los woord zegt: بَيْت, niet بَيْتٌ. Woorden van "doen" staan in de vorm "hij deed" en houden hun laatste a (كَتَبَ, kataba); die hoort bij het woord. Dat geldt ook voor kleine woordjes als هُوَ en تَحْتَ.
- **letters** staan zoals je ze ziet, dus أ, ة en ى apart. Voor een volgorde telt أ als ا, en gaan de andere mee met een gewone letter (tabel `GAAT_MEE` in `volgorde.py`: ة met ت, ى en ئ met ي, ؤ met و, آ en ء met ا). Woorden met zo'n extra teken krijgen een sterretje. Je mag ze ook zelf in de volgorde zetten.
- **Ondertitel:** ح en ه zijn allebei h, ص en س allebei s, ض d, ط t, ظ z (net als ز). ع en de hamza zijn een '. Een kind van zes kan daar niets anders mee. De tweede tabel (`arabisch.py --precies`) houdt ze uit elkaar. Lange en korte oe zien er hetzelfde uit; "lange oe" staat apart in de tabel.
- **zeker** betekent: op de genoemde bladzijde van en.wiktionary.org staan precies deze klinkers, en de betekenis staat bij diezelfde vorm. Een woord is **twijfel**: بُذُور (zaadjes); de klinkers kloppen, maar de betekenis staat op de bladzijde van het enkelvoud. Daarnaast staan 337 van de eerste 349 woorden met dezelfde klinkers in het woordenboek van Buckwalter, en 54 van de 55 die er later bij kwamen. Dat zijn twee bronnen, geen moedertaalspreker.
- **tekenbaar** is mijn oordeel: ja = een plaatje van een ding, bijna = kan met een truc (kleurvlek, pijl, iemand die iets doet), nee = niet.
- Veel woorden zijn een soort en geen enkel ding: تُفَّاح is "appels", نَحْل "bijen". Teken er dus liever een paar.
