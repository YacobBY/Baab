# Het Arabisch: wie zegt het, en hoe is het gemaakt

**Dit is geen mens.** Een computer zegt het, met een Arabische stem die op die van Stip lijkt. De groeten zeggen Nabil, Baba en Rana elk met hun eigen stem. Er zit geen geluid van een mens in.

- **Het programma** is **SILMA TTS** (code en model Apache-2.0), dat alleen Arabisch en Engels kent. Het draait op een eigen computer: er gaat niets naar buiten.
- **De stem** doet het na van een voorbeeld van zeven tot negen tellen: Stip (of Nabil, Baba, Rana) die Arabisch praat, ook uit de computer (`gereedschap/stem/arabisch/voorbeeld/`). Het lijkt goed, maar het is niet dezelfde: leg je rijtjes van zes letters naast Stip, dan haalt deze stem 0,67 op een maat waar opnames van andere mensen 0,50 halen. De eerste versie haalde daar ook 0,67.
- **De eigenaar koos deze stem op 25 december 2026.** Hij hoorde er drie: de versie van toen, dezelfde stem opnieuw gezegd en gekozen, en een die half Stip en half een echte voorlezeres nadeed. Het werd de tweede. Eerder veranderde er op zijn gehoor al drie dingen: "daal" zakte te diep, een letter hield te plotseling op, en ze klonk nog "een klein beetje robotisch". Over deze versie zei hij dat de losse letters goed klinken, en dat de woorden op het einde nog een beetje afgekapt zijn. De groeten bleven zoals ze waren.
- **Gekeurd** is elke klank eerst door de drie strenge luisterprogramma's van het gereedschap (`gereedschap/stem/oren.py`) en door drie andere, die elk zes keer luisteren, op haar eigen toon en lager. Die drie horen gemiddeld 14,7 van de 18 keer precies de goede medeklinkers (de eerste versie 13,8); bij opnames van mensen met een nette uitspraak was dat 9,1. Zij kozen ook mee uit de pogingen, dus dat cijfer is geflatteerd.
- **Daarna is het blind nagekeken**, met vier versies door elkaar en in omstandigheden die bij het kiezen niet voorkwamen (hoger, lager, met ruis, in een kamer, uit een klein luidsprekertje). Drie programma's schreven op wat ze hoorden. Precies goed was:

| | de eerste versie | deze | mensen |
|---|---|---|---|
| Cohere Transcribe 2.0 | 77 % | 87 % | 65 % |
| NVIDIA FastConformer Arabisch | 66 % | 74 % | 63 % |
| jonatasgrosman/wav2vec2 Arabisch | 76 % | 86 % | 63 % |

  Ook dit is een beetje te mooi: na elke blinde meting zijn de zwakste klanken vervangen, en daarbij telden deze drie mee. Lees het zo: **ze wordt minstens zo goed verstaan als de eerste versie.** Dat mensen lager uitkomen komt door hun opnames, en doordat zulke programma's van duidelijk houden.
- **Nog door geen moedertaalspreker nageluisterd.** Luisterprogramma's en metingen zijn niet hetzelfde als een mens. Daarom blijft er overal bij staan dat het een probeerversie is.

In de aftiteling hoort: "De Arabische stem: SILMA TTS (Apache-2.0), door een computer." De geluiden zelf vallen onder de licentie van het spel (GPL-3.0-or-later).

## Per klank

Ogg Vorbis, 24 kHz, mono, -20 LUFS. "Hoe gemaakt": in wat voor zinnetje ze het zei, en wat er daarna nog aan gedaan is. Staat er niets achter, dan klinkt de klank precies zoals ze hem zei; alleen de kamer is erbij.
*Met -an* en *met -oen*: ze zei "baa'an" of "saadoen". Dat staartje is er weer af; wat blijft is hoe de keel dichtgaat en loslaat, of het nastootje van de d of b. *Het begin*: van een lange lettergreep, die zacht uitsterft. Een sterretje: deze poging is van een ronde eerder.
"Oren": hoe vaak de drie andere luisteraars precies de goede medeklinkers horen, en hoe vaak ze de hamza opschrijven. Bij de groeten: hoeveel van de drie strenge luisteraars het goed vinden. "Opgeschreven": hoe vaak de drie programma's uit de tabel hierboven precies deze letter of dit woord opschrijven.

| bestand | zegt | hoe gemaakt | oren | opgeschreven |
|---|---|---|---|---|
| `klank_alif.ogg` | آ | als uitroep gezegd | 18 van 18 | 35 van 36 |
| `klank_baa.ogg` | بْ, heel kort | als uitroep gezegd, het begin * | 16 van 18 | 31 van 36 |
| `klank_noen.ogg` | نْ, aangehouden | de laatste n van نُونْ, 1,6 keer zo lang aangehouden | 6 van 18 | 0 van 36 |
| `klank_raa.ogg` | رْ, heel kort | uit een rijtje, het begin * | 17 van 18 | 24 van 36 |
| `naam_ajn.ogg` | عَيْنْ | uit een rijtje | 9 van 18 | 36 van 36 |
| `naam_alif.ogg` | أَلِفْ | als uitroep gezegd | 18 van 18 | 27 van 36 |
| `naam_baa.ogg` | بَاءْ | als uitroep gezegd, met -an | 18 van 18, hamza 11 | 35 van 36 |
| `naam_chaa.ogg` | خَاءْ | uit een rijtje, met -an | 18 van 18, hamza 11 | 36 van 36 |
| `naam_daad.ogg` | ضَادْ | uit een rijtje, met -oen | 7 van 18 | 15 van 36 |
| `naam_daal.ogg` | دَالْ | als vraag gezegd, met -oen * | 15 van 18 | 35 van 36 |
| `naam_dhaal.ogg` | ذَالْ | na "dit is", met -oen; de klinker 1,75 keer zo lang * | 15 van 18 | 18 van 36 |
| `naam_djiem.ogg` | جِيمْ | uit een rijtje | 12 van 18 | 36 van 36 |
| `naam_faa.ogg` | فَاءْ | als uitroep gezegd, met -an | 18 van 18, hamza 4 | 22 van 36 |
| `naam_ghajn.ogg` | غَيْنْ | als vraag gezegd; het zakken begrensd * | 10 van 18 | 36 van 36 |
| `naam_haa.ogg` | هَاءْ | uit een rijtje, met -an | 17 van 18, hamza 6 | 32 van 36 |
| `naam_haa_dik.ogg` | حَاءْ | als uitroep gezegd, met -an | 18 van 18, hamza 11 | 36 van 36 |
| `naam_jaa.ogg` | يَاءْ | uit een rijtje, met -an | 14 van 18, hamza 8 | 36 van 36 |
| `naam_kaaf.ogg` | كَافْ | als uitroep gezegd | 17 van 18 | 36 van 36 |
| `naam_laam.ogg` | لَامْ | uit een rijtje | 17 van 18 | 20 van 36 |
| `naam_miem.ogg` | مِيمْ | als laatste woord van een zinnetje * | 17 van 18 | 35 van 36 |
| `naam_noen.ogg` | نُونْ | als vraag gezegd | 18 van 18 | 36 van 36 |
| `naam_qaaf.ogg` | قَافْ | uit een rijtje; het zakken begrensd * | 13 van 18 | 32 van 36 |
| `naam_raa.ogg` | رَاءْ | als uitroep gezegd, met -an | 18 van 18, hamza 10 | 36 van 36 |
| `naam_saad.ogg` | صَادْ | uit een rijtje, met -oen | 12 van 18 | 32 van 36 |
| `naam_sien.ogg` | سِينْ | uit een rijtje | 15 van 18 | 35 van 36 |
| `naam_sjien.ogg` | شِينْ | als vraag gezegd | 15 van 18 | 35 van 36 |
| `naam_taa.ogg` | تَاءْ | uit een rijtje, met -an | 18 van 18, hamza 9 | 32 van 36 |
| `naam_taa_dik.ogg` | طَاءْ | als uitroep gezegd, met -an | 6 van 18, hamza 8 | 25 van 36 |
| `naam_thaa.ogg` | ثَاءْ | na "dit is", met -an; het zakken begrensd | 1 van 18, hamza 2 | 2 van 36 |
| `naam_waaw.ogg` | وَاوْ | uit een rijtje | 14 van 18 | 34 van 36 |
| `naam_zaa_dik.ogg` | ظَاءْ | uit een rijtje, met -an; het zakken begrensd | 8 van 18, hamza 6 | 0 van 36 |
| `naam_zaaj.ogg` | زَايْ | als vraag gezegd | 17 van 18 | 32 van 36 |
| `stuk_ba.ogg` | بَ | als uitroep gezegd, het begin | 18 van 18 | 35 van 36 |
| `stuk_baa.ogg` | بَا | als uitroep gezegd | 18 van 18 | 35 van 36 |
| `stuk_na.ogg` | نَ | uit een rijtje, het begin | 12 van 18 | 26 van 36 |
| `stuk_naa.ogg` | نَا | uit een rijtje | 15 van 18 | 21 van 36 |
| `stuk_ra.ogg` | رَ | uit een rijtje, het begin | 17 van 18 | 27 van 36 |
| `stuk_raa.ogg` | رَا | als vraag gezegd; 1,6 halve toon hoger * | 18 van 18 | 25 van 36 |
| `woord_baab.ogg` | بَابْ | als uitroep gezegd, met -oen | 18 van 18 | 35 van 36 |
| `woord_baabaa.ogg` | بَابَا | uit een rijtje | 18 van 18 | 36 van 36 |
| `woord_naab.ogg` | نَابْ | als uitroep gezegd, met -oen | 18 van 18 | 33 van 36 |
| `woord_naar.ogg` | نَارْ | uit een rijtje | 17 van 18 | 33 van 36 |
| `woord_ranaa.ogg` | رَنَا | als vraag gezegd | 12 van 18 | 28 van 36 |
| `groet_marhaban_nabil.ogg` | مَرْحَبًا | Nabil, met zijn eigen stem | 2 van 3 | |
| `groet_aasif_nabil.ogg` | آسِف | Nabil, met zijn eigen stem | 3 van 3 | |
| `groet_sjoekran_nabil.ogg` | شُكْرًا | Nabil, met zijn eigen stem | 2 van 3 | |
| `groet_marhaban_baba.ogg` | مَرْحَبًا | Baba, met zijn eigen stem | 2 van 3 | |
| `groet_jaa_salaam_baba.ogg` | يَا سَلَام | Baba, met zijn eigen stem | 3 van 3 | |
| `groet_anaa_hoenaa_rana.ogg` | أَنَا هُنَا | Rana, met haar eigen stem | 3 van 3 | |
| `groet_hajjaa_rana.ogg` | هَيَّا | Rana, met haar eigen stem | 1 van 3 | |
| `groet_jaa_baabaa_rana.ogg` | يَا بَابَا | Rana, met haar eigen stem | 3 van 3 | |
| `groet_laa_rana.ogg` | لَا | Rana, met haar eigen stem | 3 van 3 | |
| `groet_anaa_ranaa_rana.ogg` | أَنَا رَنَا | Rana, met haar eigen stem | 3 van 3 | |

## Wat je moet weten

- **Waarom ze levender klinkt.** In de eerste versie waren de klinkers tot twee keer zo lang gerekt, en stond elke letter op dezelfde toon. Dat hoor je als een robot. Nu zijn het allemaal andere pogingen, gekozen uit bijna 3400: aan 36 van de 43 is niets gerekt of verschoven, bij vier is alleen een te diepe val begrensd, en drie zijn een beetje bijgewerkt (`klank_noen`, `naam_dhaal` en `stuk_raa`), met een manier die de stem heel laat (`gereedschap/stem/arabisch/leef.py`). De letters liggen daardoor niet meer allemaal precies even hoog: de meeste tussen 236 en 278 Hz.

| | mensen die letters voorzeggen | de eerste versie | nu |
|---|---|---|---|
| hoeveel de stem beweegt (toon, sterkte en klank samen, van 0 tot 100) | 86 | 48 | 86 |
| UTMOS, hoe natuurlijk (1 tot 5) | 2,0 | 2,4 | 2,8 |
| Distill-MOS, hoe natuurlijk (1 tot 5) | 3,0 | 3,1 | 3,3 |
| "mens of computer", AASIST (hoger is meer mens) | 3,5 | -3,4 | 0,2 |

  De meters zijn het niet altijd eens; UTMOS geeft echte mensen zelfs het laagste cijfer. Daarom besliste het oor van de eigenaar.
- **Zit er een mens in?** Nee. Een voorbeeld van een echte voorlezeres is geprobeerd, en maakte de stem voor de meters niet menselijker. Het robotachtige kwam van het rekken en rechttrekken achteraf.
- **De klinkers zijn korter dan in de eerste versie**: voor een hamza meestal 0,2 tot 0,3 s. Zo lang doen mensen er ook over (taa 0,18 s, baa 0,22, raa 0,37). "Baa" duurt twee keer zo lang als "ba".
- **Hoe een letter eindigt.** Bij mensen is "baa'" na de hamza 20 dB zachter in ongeveer 50 ms en 35 dB in 125 ms, en hoor je de kamer nog even. Het programma laat een hamza aan het eind liefst weg; daarom zegt het *baa'an*, en gaat het staartje eraf. De stem zakt dan even rustig weg als bij mensen, en er klinkt heel zacht een kamer na (`gereedschap/stem/arabisch/vorm.py`). De losse luisteraars horen de hamza 7,8 van de 18 keer, eerst 5,3; bij mensen 4,7.
- **Het zwakst zijn ث, ظ, ض en ط** (thaa, de dikke zaa, daad en de dikke taa). De luisteraars schrijven thaa bijna nooit goed op (ze horen "saa" of "faa"), en de dikke zaa nooit (meestal "daa" met een dikke d). Bij mensen gaat dat ook vaak mis. In verhaal 1 komt alleen thaa even langs. Laat wie Arabisch spreekt hier als eerste naar luisteren.
- **De losse n** (`klank_noen`) is de laatste n van noen, 1,6 keer zo lang aangehouden. In de versies hiervoor zat er vooraan een stukje klinker aan: dan klinkt het als "in". Er is nog geen programma dat een losse n herkent; ze schrijven niets op, of een m. **De losse b** is iets korter dan "ba", maar niet veel: 0,10 tegen 0,15 s.
- **ranaa, naa en na:** een van de programma's hoort bij "naa" een l, en bij "ranaa" een t aan het eind die je niet uitspreekt. De andere twee horen het goed.
- **De h van هَيَّا** (hajjaa, Rana): een van de drie luisteraars hoort een ح.
- **Heel korte stukjes** (`klank_baa`, `klank_raa`, `stuk_ba`, `stuk_na`, `stuk_ra`) komen uit een lange lettergreep, en niet uit een woord waar meteen een andere letter op volgt: anders klinkt "ba" als "bat".
- **marhaban en sjoekran** klinken met de n, zoals ze in de ballon staan. Wie heel netjes voorleest zegt aan het eind van een zin "marhabaa".

## 23 en 24 december: Stip zegt het zelf

Een dag lang zei Stip ook al het Arabisch, met dezelfde computerstem als haar Nederlandse zinnen (VoxCPM2, OpenBMB, Apache-2.0). Dat was klassiek uitgesproken, maar thaa en dhaal lukten niet. Die geluiden staan nog in git (tot en met uitgave f10b4e7), en hoe je ze maakt staat in `../LEESMIJ.md`.

## Tot 23 december: opnames van mensen

Daarvoor zeiden mensen de letters en woorden: Rima Bitar (CC0), Nhaily Mustapha en Vion Nicolas van het Shtooka Project (CC BY 3.0 US), en Raghda, opgenomen door Akbarali, Lingua Libre (CC BY-SA 4.0). De eigenaar wilde liever dat het klinkt alsof Stip het zegt. Omzetten van hun opnames naar Stips stem is geprobeerd, met Seed-VC en OpenVoice: dan lijkt het minder op Stip, en een b wordt vaak een d (`docs/TECHNIEK.md`).

Wil je de mensen terug, dan staat alles er nog: `gereedschap/stem/online/recept.json` zegt welke opname, en `LEESMIJ.md` daar hoe je ze maakt. Zet hun namen en licenties dan ook terug bij "Voor grote mensen".
