# Het Arabisch: wie zegt het, en hoe is het gemaakt

**Dit is geen mens.** Een computer zegt het, met een Arabische stem die op die van Stip lijkt. De groeten zeggen Nabil, Baba en Rana elk met hun eigen stem. Er zit geen geluid van een mens in.

- **Het programma** is **SILMA TTS** (code en model Apache-2.0), dat alleen Arabisch en Engels kent. Het draait op een eigen computer: er gaat niets naar buiten.
- **De stem** doet het na van een voorbeeld van negen tellen: Stip (of Nabil, Baba, Rana) die Arabisch praat, ook uit de computer (`gereedschap/stem/arabisch/voorbeeld/`). Het lijkt goed, maar het is niet dezelfde: op een maat waar Stip zelf 0,90 haalt en een vreemde 0,38, haalt deze stem 0,69.
- **De eigenaar luisterde mee**, op 24 december 2026, naar deze stem, naar een andere en naar Stip zelf, en koos deze. Twee dingen zijn daarna op zijn gehoor veranderd: de toon van elke letter is nu ongeveer gelijk ("daal" zakte te diep), en een letter klinkt uit in plaats van dat hij ophoudt.
- **Gekeurd** is elke klank twee keer: eerst door de drie strenge luisterprogramma's van het gereedschap (`gereedschap/stem/oren.py`), en daarna door drie andere die niet meekozen. Die luisteren elk zes keer, op haar eigen toon en lager. Gemiddeld horen ze 14,2 van de 18 keer precies de goede medeklinkers; bij opnames van mensen met een nette uitspraak was dat 9,1.
- **Nog door geen moedertaalspreker nageluisterd.** Luisterprogramma's en metingen zijn niet hetzelfde als een mens. Daarom blijft er overal bij staan dat het een probeerversie is.

In de aftiteling hoort: "De Arabische stem: SILMA TTS (Apache-2.0), door een computer." De geluiden zelf vallen onder de licentie van het spel (GPL-3.0-or-later).

## Per klank

Ogg Vorbis, 24 kHz, mono, -20 LUFS. "Oren": hoe vaak de luisteraars die niet meekozen precies de goede medeklinkers horen, en hoe vaak ze de hamza opschrijven. Bij de groeten: hoeveel van de drie strenge luisteraars het goed vinden.

| bestand | zegt | hoe gemaakt | oren |
|---|---|---|---|
| `klank_alif.ogg` | آ | uit een zinnetje geknipt | 18 van 18 |
| `klank_baa.ogg` | بْ, heel kort | het begin van een lange lettergreep, die zacht uitsterft | 16 van 18, hamza 3 |
| `klank_noen.ogg` | نْ, aangehouden | de laatste n van نُونْ, langer gemaakt | 5 van 18 |
| `klank_raa.ogg` | رْ, heel kort | het begin van een lange lettergreep, die zacht uitsterft | 16 van 18 |
| `naam_ajn.ogg` | عَيْنْ | als laatste woord van een zinnetje gezegd | 12 van 18 |
| `naam_alif.ogg` | أَلِفْ | uit een zinnetje geknipt | 15 van 18 |
| `naam_baa.ogg` | بَاءْ | gezegd met -an erachter. De stem zakt weg, de keel gaat dicht, en laat heel zacht los | 18 van 18, hamza 9 |
| `naam_chaa.ogg` | خَاءْ | gezegd met -an erachter. De stem zakt weg, de keel gaat dicht, en laat heel zacht los | 16 van 18, hamza 5 |
| `naam_daad.ogg` | ضَادْ | als laatste woord van een zinnetje gezegd | 9 van 18 |
| `naam_daal.ogg` | دَالْ | gezegd met -oen erachter; daarvan blijft het nastootje, en dat sterft uit | 14 van 18 |
| `naam_dhaal.ogg` | ذَالْ | uit een zinnetje geknipt | 12 van 18 |
| `naam_djiem.ogg` | جِيمْ | uit een zinnetje geknipt | 14 van 18 |
| `naam_faa.ogg` | فَاءْ | gezegd met -an erachter. De stem zakt weg, de keel gaat dicht, en laat heel zacht los | 18 van 18, hamza 6 |
| `naam_ghajn.ogg` | غَيْنْ | uit een zinnetje geknipt | 10 van 18 |
| `naam_haa.ogg` | هَاءْ | gezegd met -an erachter. De stem zakt weg, de keel gaat dicht, en laat heel zacht los | 14 van 18 |
| `naam_haa_dik.ogg` | حَاءْ | gezegd met -an erachter. De stem zakt weg, de keel gaat dicht, en laat heel zacht los | 12 van 18, hamza 9 |
| `naam_jaa.ogg` | يَاءْ | gezegd met -an erachter. De stem zakt weg, de keel gaat dicht, en laat heel zacht los | 18 van 18 |
| `naam_kaaf.ogg` | كَافْ | uit een zinnetje geknipt | 13 van 18 |
| `naam_laam.ogg` | لَامْ | uit een zinnetje geknipt | 17 van 18 |
| `naam_miem.ogg` | مِيمْ | uit een zinnetje geknipt | 17 van 18 |
| `naam_noen.ogg` | نُونْ | uit een zinnetje geknipt | 16 van 18 |
| `naam_qaaf.ogg` | قَافْ | uit een zinnetje geknipt | 10 van 18 |
| `naam_raa.ogg` | رَاءْ | gezegd met -an erachter. De stem zakt weg, de keel gaat dicht, en laat heel zacht los | 15 van 18, hamza 5 |
| `naam_saad.ogg` | صَادْ | gezegd met -oen erachter; daarvan blijft het nastootje, en dat sterft uit | 11 van 18 |
| `naam_sien.ogg` | سِينْ | uit een zinnetje geknipt | 15 van 18 |
| `naam_sjien.ogg` | شِينْ | uit een zinnetje geknipt | 17 van 18 |
| `naam_taa.ogg` | تَاءْ | gezegd met -an erachter. De stem zakt weg, de keel gaat dicht, en laat heel zacht los | 16 van 18, hamza 5 |
| `naam_taa_dik.ogg` | طَاءْ | gezegd met -an erachter. De stem zakt weg, de keel gaat dicht, en laat heel zacht los | 6 van 18, hamza 4 |
| `naam_thaa.ogg` | ثَاءْ | uit een zinnetje over deze letter geknipt; het einde zakt langzamer weg | 3 van 18, hamza 5 |
| `naam_waaw.ogg` | وَاوْ | als laatste woord van een zinnetje gezegd | 18 van 18 |
| `naam_zaa_dik.ogg` | ظَاءْ | gezegd met -an erachter. De stem zakt weg, de keel gaat dicht, en laat heel zacht los | 2 van 18, hamza 7 |
| `naam_zaaj.ogg` | زَايْ | uit een zinnetje geknipt | 17 van 18 |
| `stuk_ba.ogg` | بَ | het begin van een lange lettergreep, die zacht uitsterft | 18 van 18 |
| `stuk_baa.ogg` | بَا | uit een zinnetje geknipt | 18 van 18 |
| `stuk_na.ogg` | نَ | het begin van een lange lettergreep, die zacht uitsterft | 10 van 18 |
| `stuk_naa.ogg` | نَا | uit een zinnetje geknipt | 15 van 18 |
| `stuk_ra.ogg` | رَ | het begin van een lange lettergreep, die zacht uitsterft | 14 van 18 |
| `stuk_raa.ogg` | رَا | uit een zinnetje geknipt | 18 van 18 |
| `woord_baab.ogg` | بَابْ | gezegd met -oen erachter; daarvan blijft het nastootje, en dat sterft uit | 18 van 18 |
| `woord_baabaa.ogg` | بَابَا | uit een zinnetje geknipt | 16 van 18 |
| `woord_naab.ogg` | نَابْ | gezegd met -oen erachter; daarvan blijft het nastootje, en dat sterft uit | 16 van 18 |
| `woord_naar.ogg` | نَارْ | uit een zinnetje geknipt | 18 van 18 |
| `woord_ranaa.ogg` | رَنَا | uit een zinnetje geknipt | 18 van 18 |
| `groet_marhaban_nabil.ogg` | مَرْحَبًا | Nabil, met zijn eigen stem | 2 van 3 |
| `groet_aasif_nabil.ogg` | آسِف | Nabil, met zijn eigen stem | 3 van 3 |
| `groet_sjoekran_nabil.ogg` | شُكْرًا | Nabil, met zijn eigen stem | 2 van 3 |
| `groet_marhaban_baba.ogg` | مَرْحَبًا | Baba, met zijn eigen stem | 2 van 3 |
| `groet_jaa_salaam_baba.ogg` | يَا سَلَام | Baba, met zijn eigen stem | 3 van 3 |
| `groet_anaa_hoenaa_rana.ogg` | أَنَا هُنَا | Rana, met haar eigen stem | 3 van 3 |
| `groet_hajjaa_rana.ogg` | هَيَّا | Rana, met haar eigen stem | 1 van 3 |
| `groet_jaa_baabaa_rana.ogg` | يَا بَابَا | Rana, met haar eigen stem | 3 van 3 |
| `groet_laa_rana.ogg` | لَا | Rana, met haar eigen stem | 3 van 3 |
| `groet_anaa_ranaa_rana.ogg` | أَنَا رَنَا | Rana, met haar eigen stem | 3 van 3 |

## Wat je moet weten

- **Hoe een letter eindigt.** Bij mensen is "baa'" na de hamza 20 dB zachter in ongeveer 50 ms en 35 dB in 125 ms, en hoor je de kamer nog even. Het programma laat een hamza aan het eind liefst weg; daarom zegt het *baa'an*, en gaat het staartje eraf. In de eerste versie was het daarna binnen 40 ms helemaal stil, en dat klonk afgeknipt. Nu zakt de stem even rustig weg als bij mensen, en klinkt er heel zacht een kamer na (`gereedschap/stem/arabisch/vorm.py`).
- **Het zwakst zijn ث, ظ en ض** (thaa, zaa, daad). De luisteraars schrijven ze zelden goed op, ook bij mensen niet. Bij thaa en dhaal is gemeten dat er echt een zachte th en dh klinkt, en geen s of z. In verhaal 1 komt alleen thaa even langs. Laat wie Arabisch spreekt hier als eerste naar luisteren.
- **De h van هَيَّا** (hajjaa, Rana): een van de drie luisteraars hoort een ح.
- **Heel korte stukjes** (`klank_baa`, `klank_raa`, `stuk_ba`, `stuk_na`, `stuk_ra`) komen uit een lange lettergreep, en niet uit een woord waar meteen een andere letter op volgt: anders klinkt "ba" als "bat".
- **marhaban en sjoekran** klinken met de n, zoals ze in de ballon staan. Wie heel netjes voorleest zegt aan het eind van een zin "marhabaa".

## 23 en 24 december: Stip zegt het zelf

Een dag lang zei Stip ook al het Arabisch, met dezelfde computerstem als haar Nederlandse zinnen (VoxCPM2, OpenBMB, Apache-2.0). Dat was klassiek uitgesproken, maar thaa en dhaal lukten niet. Die geluiden staan nog in git (tot en met uitgave f10b4e7), en hoe je ze maakt staat in `../LEESMIJ.md`.

## Tot 23 december: opnames van mensen

Daarvoor zeiden mensen de letters en woorden: Rima Bitar (CC0), Nhaily Mustapha en Vion Nicolas van het Shtooka Project (CC BY 3.0 US), en Raghda, opgenomen door Akbarali, Lingua Libre (CC BY-SA 4.0). De eigenaar wilde liever dat het klinkt alsof Stip het zegt. Omzetten van hun opnames naar Stips stem is geprobeerd, met Seed-VC en OpenVoice: dan lijkt het minder op Stip, en een b wordt vaak een d (`docs/TECHNIEK.md`).

Wil je de mensen terug, dan staat alles er nog: `gereedschap/stem/online/recept.json` zegt welke opname, en `LEESMIJ.md` daar hoe je ze maakt. Zet hun namen en licenties dan ook terug bij "Voor grote mensen".
