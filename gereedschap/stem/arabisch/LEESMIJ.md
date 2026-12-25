# De Arabische stem

Hier komen de geluiden in `spel/stem/ar/` vandaan: de letters, de stukjes, de woorden en de groeten. Wat er per geluid gedaan is en hoe zeker het is staat in `spel/stem/ar/HERKOMST.md`.

| | |
|---|---|
| `voorbeeld/` | zeven tot negen tellen Arabisch van Stip (drie keer), Baba, Nabil en Rana, uit de computer. Daar doet de stem het van na. `tekst.txt` = wat ze zeggen |
| `spreek.py` | laat SILMA TTS een klank of een groet een aantal keer zeggen: ruwe pogingen |
| `bron/` | per geluid de gekozen poging, uit zijn zinnetje geknipt. Verder is er niets aan gedaan |
| `keus.json` | per geluid hoe het einde gemaakt wordt, wat er verder nodig was, en wat ze zei |
| `vorm.py` | maakt van `bron/` en `keus.json` de geluiden van het spel. Zonder modellen, in een paar tellen, en steeds dezelfde bytes |
| `leef.py` | schuift of rekt een klank zonder dat hij gaat klinken als een robot. Alleen voor pogingen die het nodig hebben |

```
python gereedschap/stem/arabisch/vorm.py --gelijk          # zit dit precies zo in het spel?
python gereedschap/stem/arabisch/vorm.py tmp/luister       # wav's om te beluisteren
python gereedschap/stem/arabisch/vorm.py --spel naam_baa   # dit ene geluid opnieuw in het spel
```
Nodig: numpy, scipy, soundfile, praat-parselmouth, pyloudnorm en ffmpeg. Zegt een letter op het wachtvel zijn naam, draai dan daarna `gereedschap/kunst/beeld1/wachtletters.sh`.

## Een nieuw woord of een nieuwe letter
1. Zet het in `../arabisch.json` bij `los`, met alle klinkertekens. Het staat al in de woordenbank (`gereedschap/woorden/`).
2. Laat het vaak zeggen: `spreek.py tmp/nieuw 8 woord_dar`. Dat zijn 56 zinnetjes met ruim 80 pogingen erin. Voor de letters en woorden van verhaal 1 waren het er bijna tachtig per klank. Hoe meer keus, hoe minder je er daarna aan hoeft te doen.
3. Zegt een zinnetje de klank twee of drie keer, knip het dan eerst op de stiltes. Knip en keur elke poging met `mond.knip_los` en `mond.na_los` (`../mond.py`): minstens twee van de drie luisteraars horen de goede klanken, liever dan een bekende fout.
4. Laat wat overblijft naluisteren door programma's die niet meekozen (`../online/naluisteren.py`), en **lees wat ze opschrijven**. Staat er een klank te veel ("djijiem", "saadoe"), dan valt die poging af, ook als alle letters goed zijn. Het preciest bij losse letters is Cohere Transcribe 2.0 (Apache-2.0): dat hoorde als enige dat een oude "daal" "daaloe" zei.
   Luister een losse n extra na: er zit vlug een stukje klinker voor, en dan is het "in". En kijk naar een plaatje van het geluid: een lettergreep te veel zie je daar sneller dan in een cijfer.
5. Kies uit de goede de levendste, niet de zekerste: op zekerheid wint een vlakke poging. Waar je op let:
   - het midden van de toon tussen 235 en 285 Hz, zodat de letters bij elkaar passen; aan het eind hoogstens ongeveer vijf halve tonen lager dan het midden (anders klinkt het somber), en niet omhoog (dan is het een vraag);
   - voor een hamza is een klinker van 0,2 tot 0,35 s gewoon. Een stukje met een lange aa duurt minstens 0,3 s: naast "ba" (0,15 s) moet een kind horen dat "baa" lang is.
6. Zet het geknipte stukje in `bron/`, en in `keus.json` hoe het eindigt. Begin zonder `leef`. Zit de poging net te hoog of te laag, of zakt hij te diep, dan helpt `leef`; meer dan anderhalve halve toon schuiven kost natuurlijkheid, kies dan liever een andere.
7. Laat het de eigenaar horen, met "Hij heet" van Stip ervoor, oud naast nieuw.

## Wat een stem een robot maakt
De eigenaar vond de vorige versie goed, maar "nog een klein beetje robotisch". Dat zat niet in het programma, maar in wat wij er daarna mee deden (24 december 2026, gemeten aan hoe de toon, de sterkte en de klank bewegen; mensen die letters voorzeggen halen 90):

| | cijfer |
|---|---|
| SILMA zelf, alleen geknipt | 75 |
| daarna de klinkers gerekt, tot twee keer zo lang | 53 |
| daarna de toon rechtgetrokken, zodat elke letter even hoog klonk | 48 |
| een andere poging gekozen, en er bijna niets aan gedaan | 88 |
| **nu: nog meer pogingen, en aan 36 van de 43 niets gerekt of verschoven** | **86** |

De laatste twee schelen op dit cijfer niets, maar twee andere meters (UTMOS, en een die "mens of computer" raadt) vinden de laatste duidelijk beter, en ze wordt beter verstaan. De eigenaar hoorde hem op 25 december 2026 en koos hem.

- **Rekken met Praat herhaalt trillingen.** Dan wordt de adem een zoemtoon en staat de klank stil. `leef.py` doet het anders, maar ook dat kost iets. Beter is een poging die vanzelf lang genoeg is.
- **Alles op een toon** klinkt als een robot. De letters mogen een paar halve tonen verschillen: nu liggen de meeste tussen 236 en 278 Hz.
- **Een lange aa met meer letters schrijven** (baa, baaa) helpt: dan houdt ze hem zelf aan. Bij een ie zegt ze dan "djijiem".
- **Een mens als voorbeeld helpt niet.** Half Stip en half een echte voorlezeres: voor de meters net zo weinig menselijk, en ze lijkt minder op Stip. Het robotachtige zat in wat wij er daarna mee deden.
- **De letter als laatste woord** van een rustige zin zakt vaak negen halve tonen. In een rijtje, als vraag of als uitroep blijft hij hoger.
- **Een cijfer alleen is niet genoeg.** Een verzonnen golfje over de toon krijgt een mooi cijfer zonder dat het beter klinkt. Kijk dus ook naar wat luisterprogramma's ervan vinden, en laat een mens luisteren.

- **Laat ook luisteraars oordelen die niet meekozen.** Wie meekiest geeft altijd een te mooi cijfer. Zo kwam boven wat eerst gemist was: een raa die op taa leek, een naab die op naar leek, en een losse n die "in" zei.
- **Vergelijk blind.** Zet de oude en de nieuwe versie door elkaar, zonder naam, in omstandigheden die je bij het kiezen niet gebruikte (hoger, lager, ruis, een kamer, een klein luidsprekertje). Is een nieuwe klank zwakker dan de oude, dan houd je de oude.
- **Kijk ook naar hoe ver hij zakt van zijn hoogste toon**, niet alleen vanaf het midden. De "daal" die de eigenaar te laag vond zakte 9,5 halve tonen van hoog naar laag en bleef 170 ms onder de 215 Hz.

## Wat we probeerden
- **Vijf stemmakers** met een vrije licentie, op dezelfde meetlat (elke klank een keer gezegd, en dan hoe vaak de luisteraars de goede medeklinkers horen, van de 18): SILMA TTS 9,4 en Chatterbox 8,5, die allebei op Stip lijken; Supertonic-3 en tiny-voca-arabic 11 tot 12, maar die lijken niet op haar; MOSS-TTS zei meestal iets anders. Bij SILMA helpt het om vaak te proberen en te kiezen: dan wordt het 15.
- **Een voorbeeld in het Arabisch** werkt iets beter dan een voorbeeld in het Nederlands (9,4 tegen 8,6).
- **Meer rekenstappen** (32 of 64 in plaats van 16), nog rustiger spreken, of losser naar de tekst luisteren (cfg 1 tot 1,5): geen verschil, of minder levend.
- **Een voorbeeld dat eerst hoger gezet is** lijkt iets meer op Stip, maar klinkt minder natuurlijk.
- **thaa** zegt ze los altijd als "saa'". Alleen midden in "ath-thaa'oe" komt er een echte th.
