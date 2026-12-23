# Het Arabisch: wie zegt het, en hoe is het gemaakt

**Dit is geen mens.** Stip zegt al het Arabisch zelf: de letters, de klanken, de stukjes en de woorden, met dezelfde computerstem als haar Nederlandse zinnen (`../nl/HERKOMST.md`). Er zit geen geluid van een mens in.

- **De stem** is VoxCPM2 van OpenBMB (code en gewichten Apache-2.0), op een eigen computer. Ze is ontworpen uit een omschrijving; niemand is nagedaan.
- **De uitspraak** komt ook uit dat programma. Het krijgt het woord met alle klinkertekens te lezen (`gereedschap/stem/arabisch.json`) en zegt het in het Arabisch van school: een lange, lichte aa, een korte a in Alif, een hamza die echt dichtgaat, en een b die tot het eind stem houdt.
- **Gekeurd** is elke klank door drie luisterprogramma's die klanken opschrijven, twee ervan geleerd op klassieke voordracht (`gereedschap/stem/oren.py`), en er is gemeten: hoe lang een klinker is, hoe licht, en hoe vlug de keel dichtgaat. Er zit niets uit een voordracht in het spel; die programma's luisterden alleen.
- **Ernaast gelegd** zijn vrije opnames van mensen: Rima Bitar, Omnia Ali en AlNatiq (CC0), en Nhaily Mustapha (Shtooka Project, CC BY 3.0 US). Zij waren de maat. Hun stem zit niet in het spel.
- **Nog door geen moedertaalspreker nageluisterd.** Luisterprogramma's en metingen zijn niet hetzelfde als een mens. Daarom blijft er overal bij staan dat het een probeerversie is.

In de aftiteling hoort: "De stem van Stip, ook als ze Arabisch zegt: VoxCPM2 (OpenBMB, Apache-2.0), door een computer." De opnames zelf vallen onder de licentie van het spel (GPL-3.0-or-later).

## Per klank

Ogg Vorbis, 24 kHz, mono, -20 LUFS. "Oren": hoeveel van de drie luisteraars in het bestand zoals het in het spel zit de goede klanken horen, en niet een bekende fout (`maak.py keur`).

| bestand | zegt | hoe gemaakt | oren | gemeten |
|---|---|---|---|---|
| `naam_alif.ogg` | أَلِفْ | uit een zinnetje geknipt | 3 van 3 |  |
| `naam_baa.ogg` | بَاءْ | gezegd met -an erachter; daarvan blijft alleen het tikje waarmee de keel loslaat | 3 van 3 | lange klinker 0,38 s, F2/F1 1,96, hamza gehoord door 3 van 3 |
| `naam_taa.ogg` | تَاءْ | gezegd met -an erachter; daarvan blijft alleen het tikje waarmee de keel loslaat | 3 van 3 | lange klinker 0,35 s, F2/F1 1,97, hamza gehoord door 2 van 3 |
| `naam_thaa.ogg` | ثَاءْ | gezegd met -an erachter; daarvan blijft alleen het tikje waarmee de keel loslaat | 2 van 3 | lange klinker 0,38 s, F2/F1 2,01, hamza gehoord door 3 van 3 |
| `naam_djiem.ogg` | جِيمْ | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,38 s |
| `naam_chaa.ogg` | خَاءْ | gezegd met -an erachter; daarvan blijft alleen het tikje waarmee de keel loslaat | 3 van 3 | lange klinker 0,37 s, hamza gehoord door 3 van 3 |
| `naam_daal.ogg` | دَالْ | gezegd met -un erachter; het staartje is eraf | 3 van 3 | lange klinker 0,38 s |
| `naam_dhaal.ogg` | ذَالْ | gezegd met -un erachter; het staartje is eraf | 3 van 3 | lange klinker 0,38 s |
| `naam_raa.ogg` | رَاءْ | gezegd met -an erachter; daarvan blijft alleen het tikje waarmee de keel loslaat | 3 van 3 | lange klinker 0,38 s, hamza gehoord door 3 van 3 |
| `naam_sien.ogg` | سِينْ | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,38 s |
| `naam_sjien.ogg` | شِينْ | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,31 s |
| `naam_ghajn.ogg` | غَيْنْ | uit een zinnetje geknipt | 3 van 3 |  |
| `naam_qaaf.ogg` | قَافْ | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,38 s |
| `naam_kaaf.ogg` | كَافْ | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,38 s |
| `naam_laam.ogg` | لَامْ | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,38 s |
| `naam_miem.ogg` | مِيمْ | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,38 s |
| `naam_noen.ogg` | نُونْ | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,38 s |
| `naam_waaw.ogg` | وَاوْ | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,38 s |
| `naam_jaa.ogg` | يَاءْ | gezegd met -an erachter; daarvan blijft alleen het tikje waarmee de keel loslaat | 3 van 3 | lange klinker 0,38 s, F2/F1 1,91, hamza gehoord door 2 van 3 |
| `naam_zaaj.ogg` | زَايْ | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,38 s |
| `klank_alif.ogg` | آ | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,47 s, F2/F1 1,87 |
| `klank_baa.ogg` | بْ, heel kort | het begin van bada'a (hij begon) | los niet te keuren | korte klinker 0,06 s |
| `klank_noen.ogg` | نْ, aangehouden | de laatste n van نُونْ, langer gemaakt | los niet te keuren |  |
| `klank_raa.ogg` | رْ, heel kort | het begin van rabata (hij bond vast) | los niet te keuren | korte klinker 0,06 s |
| `stuk_ba.ogg` | بَ | het begin van bada'a (hij begon) | los niet te keuren | korte klinker 0,12 s |
| `stuk_baa.ogg` | بَا | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,48 s, F2/F1 1,86 |
| `stuk_na.ogg` | نَ | het begin van nadaa (dauw) | los niet te keuren | korte klinker 0,12 s |
| `stuk_naa.ogg` | نَا | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,48 s, F2/F1 1,88 |
| `stuk_ra.ogg` | رَ | het begin van rabata (hij bond vast) | los niet te keuren | korte klinker 0,12 s |
| `stuk_raa.ogg` | رَا | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,48 s |
| `woord_baab.ogg` | بَابْ | gezegd met -un erachter; het staartje is eraf, op het nastootje na | 3 van 3 | lange klinker 0,38 s, F2/F1 1,91 |
| `woord_naar.ogg` | نَارْ | uit een zinnetje geknipt | 3 van 3 |  |
| `woord_ranaa.ogg` | رَنَا | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,33 s |
| `woord_naab.ogg` | نَابْ | gezegd met -un erachter; het staartje is eraf, op het nastootje na | 3 van 3 | lange klinker 0,38 s, F2/F1 1,92 |
| `woord_baabaa.ogg` | بَابَا | uit een zinnetje geknipt | 3 van 3 | lange klinker 0,38 s, F2/F1 1,81 |

## Wat je moet weten

- **De hamza aan het eind** (baa') laat het programma weg als het woord alleen staat. Daarom zegt het *baa'an*: daar horen de luisteraars de hamza. Het geluid stopt waar de keel dicht zit, en na een tiende tel komt heel zacht het tikje waarmee hij weer loslaat. Zo is het ook te zien in een opname van een mens. Zonder dat tikje hoorden de meeste luisteraars de hamza niet; nu bijna zo goed als bij een mens. Of het natuurlijk klinkt moet iemand horen.
- **Hoe licht de aa is.** Bij vrouwen met een nette uitspraak ligt F2 van "baa" 1,9 tot 2,7 keer zo hoog als F1 (midden 2,1). Bij Stip is dat 1,8 tot 2,0: lichter dan haar Nederlandse aa (1,6 tot 1,8), maar aan de donkere kant van wat een lerares doet.
- **`naam_thaa` is het minst zeker.** Los horen de luisteraars er een s of een f in; dat doen ze ook bij mensen. Gemeten is hij zacht en breed, zoals een th hoort, 15 dB zachter dan haar s, en Whisper kiest uit 28 letters de goede. Luister hier als eerste naar.
- **Heel korte stukjes** (`stuk_ba`, `stuk_na`, `stuk_ra`, `klank_baa`, `klank_raa`) en een losse n kan geen luisteraar keuren, ook niet van een mens. Ze zijn gekeurd in het hele woord waar ze uit komen, en daarna alleen gemeten.

## Tot 23 december: opnames van mensen

Daarvoor zeiden mensen de letters en woorden: Rima Bitar (CC0), Nhaily Mustapha en Vion Nicolas van het Shtooka Project (CC BY 3.0 US), en Raghda, opgenomen door Akbarali, Lingua Libre (CC BY-SA 4.0). De eigenaar wilde liever dat het klinkt alsof Stip het zegt. Omzetten van hun opnames naar Stips stem is geprobeerd, met Seed-VC en OpenVoice: dan lijkt het minder op Stip, en een b wordt vaak een d (`docs/TECHNIEK.md`).

Wil je de mensen terug, dan staat alles er nog: `gereedschap/stem/online/recept.json` zegt welke opname, en `LEESMIJ.md` daar hoe je ze maakt. Zet hun namen en licenties dan ook terug bij "Voor grote mensen".
