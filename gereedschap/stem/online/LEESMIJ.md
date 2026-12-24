# Stemmen van internet

Twee dingen: opnames van echte sprekers die vrij genoeg zijn voor **in het spel**, en **oefenstemmen** waar het oor mee gemeten wordt. Het tweede komt nooit in git.

**Sinds 23 december zit er geen opname van een mens meer in het spel.** Eerst zei Stip het Arabisch zelf (`../mond.py`), en sinds 24 december zegt een Arabische stem het, ook uit de computer (`../arabisch/`, `spel/stem/ar/HERKOMST.md`). De opnames van mensen zijn nog wel de maat waar die uitspraak naast gelegd wordt, en de weg terug: `knip.py` hieronder maakt er weer de opnames van het spel van.

Nodig: `ffmpeg`, en een Python-omgeving met `numpy scipy soundfile pyloudnorm praat-parselmouth pyarrow`. De luisteraars vragen ook `torch transformers` of `faster-whisper`.

## Voor in het spel

| script | wat |
|---|---|
| `recept.json` | elke opname: welke bron, welk stukje, wat eraan veranderd is. Verander iets hier, en draai de volgende twee |
| `bronnen.py` | haalt de bronnen uit het recept op |
| `knip.py` | maakt er de opnames van, en de tabel voor `HERKOMST.md`. Met `--bron` maakt het wav met stilte eromheen: de bron waar Stip het van nadoet |
| `../keurder.py` | **is het klassiek?** Vijf luisteraars schrijven de klanken op, en er wordt gemeten: is de aa lang en licht, gaat de keel dicht, heeft de laatste b stem. Draai dit over elke nieuwe opname |
| `naluisteren.py` | **is het echt die letter?** Drie andere luisteraars, die bij het kiezen niet meededen, op de eigen toon van de stem en lager. Met `--kies` zetten ze een map vol pogingen op volgorde. Draai dit over elke nieuwe letter: zo kwam uit dat Stip bij ث een s zei en bij ذ een z. Bij de keuze van *baa* (24 december) luisterden er nog twee mee: `rabah2026/wav2vec2-large-xlsr-53-arabic-quran-v_final` en `ctaguchi/wav2vec2-large-xlsr-japlmthufielta-ipa1000-ns` |
| `keur.py` | kijkt of alles in orde is: vorm, volume, randen, en of elke opname in `HERKOMST.md` staat |
| `luister.py` | zet opnames achter elkaar in een mp3, om in een halve minuut te horen of ze kloppen |
| `commons.py` | zoekt en haalt opnames op Wikimedia Commons, zo rustig als Wikimedia het van een script vraagt |
| `verstaan.py` | Whisper schrijft op welk woord het hoort |
| `klanken.py` | schrijft op welke **klanken** erin zitten: `b aa <` is "baa" met een hikje, `b aa` zonder. Alleen zo zie je of een letternaam klopt |

Een nieuwe opname gaat zo: lees de licentie bij de bron zelf (CC0, publiek domein, CC BY of CC BY-SA; niet NC, niet ND), zet hem in `recept.json`, knip, en laat `../keurder.py` er blind naar luisteren. Vergelijk met een andere spreker. Twijfel je, laat hem weg: dan blijft het in het spel stil, en dat is beter dan verkeerd.

In het recept staan drie lijstjes: `klanken` (de eerste keus), `tweede` (een ander die het ook goed zegt, met `-2` achter de naam) en `later` (letters die nog niet aan de beurt zijn).

### Wat is klassiek
De uitspraak van een goede leraar in fuṣḥā. Waar we op letten, en wat er gemeten is bij juffen en meesters die "baa" voorzeggen (71 opnames):

| | zo | niet zo |
|---|---|---|
| de aa van een letternaam | lang, 0,3 tot 0,6 s, en dan gaat de keel dicht: baa' | kort, of open eindigen |
| kleur van een lichte aa | F2/F1 tussen 1,9 en 2,7 | erboven gaat het naar è, eronder naar de donkere aa |
| na ر خ غ ق ص ض ط ظ | donker, F2/F1 1,3 tot 1,8 | een lichte aa |
| ج | dj, met een plofje | zj (zo zeggen ze het in Libanon en Syrië) |
| أَلِف | drie korte klanken en een f | aalif, allief |
| een b aan het eind | stem tot het eind, en een klein nastootje | p |

### Waar het vandaan komt
- **Rima Bitar** (CC0): haar lange "baa" en haar andere letters. Ze zegt ze open; de hamza aan het eind komt uit haar eigen "jaa'", waar ze hem wel zegt.
- **AlNatiq** (CC0, Lingua Libre): bijna het hele alfabet, heel netjes, met een echte hamza. Een lage stem, en vlug: de klinker is uitgerekt tot twee tellen.
- **Omnia Ali** (CC0): een lerares tajwied die elke letter voorzegt, "ab ib oeb, baa bie boe", en ook laat horen wat fout is. Vandaar komen de losse b met zijn nastootje, de lange aa, en de naa. Haar opnames zijn soms dof (niets boven 4,5 kHz): voor een klinker genoeg, voor een s of sj niet. In haar voorbeelden zitten stukjes uit de Koran; die gebruiken we niet, ook geen los woord eruit (een eerste versie van *baab* had er per ongeluk een aa van).
- Gezocht en niet gebruikt: LibriVox (29 uur klassiek proza, publiek domein), Common Voice (de tekst van 28.500 zinnen, CC0) en het Arabic Speech Corpus (CC BY 4.0). Daar zit "baa'" en "baab" wel in, maar in lopende zinnen is de aa kort (midden 0,17 s; zelden boven de 0,3). Alleen `woord_ranaa-2` komt uit LibriVox.

### Wie van de luisteraars kun je waarvoor geloven
`../keurder.py` is geijkt op 57 opnames waarvan vaststond wat er gezegd werd: 26 woorden en letternamen van Arabisch sprekers, en 31 goede en foute versies van alif, baa, baab en het stukje baa (zeven Nederlandse woorden op -aap, een uitgerekte a of i, een open eind, een andere letter, de Nederlandse stem van Stip).

| vraag | wie hoort het | |
|---|---|---|
| b of p aan het eind | `ipa` | schreef 7 van de 7 keer p bij -aap, en nooit bij een Arabische b |
| | `mu32` `mu31` `ua` | bij -aap 7 van 7 onder 0 |
| | gemeten `stem_dB` | p: -20 tot -25 dB, b: -7 tot +1 dB |
| | `mm` | **niet**: hoort in 4 van de 7 gewoon een b |
| gaat de keel dicht (hamza) | `mm`, als de aa kort is | 12 van 12, en geen enkele keer bij 6 open woorden |
| | `keel` bij `mu32` `mu31` `mm` | echt: boven 0. Open: eronder |
| kort of lang | `mu32` `mu31` `ua` | onder 0,25 s schrijven ze a, vanaf 0,3 s aa2 |
| "aalif" | `mm` en `ua` | 3 van 3; `mu32` en `mu31` missen er 2 |
| "alief" | `mm` | 3 van 3; de andere maar half |
| een losse n of r | niemand | luister dan naar "an" of "ar" en knip de n eruit |

Bij een goede alif schrijft `mm` toch `' a l f`, zonder i: dat is een gewoonte van hem. Een machine is geen moedertaalspreker: dit haalt fouten eruit, en zegt niet dat iets mooi klinkt.

Let op bij de luisteraars: een zachte sis (th, f) schrijven ze graag op als s. Meet dan zelf hoe hard de ruis is naast een echte s van dezelfde spreker.

**Nagekeurd.** Een tweede keurder luisterde op 23 december alles na, met luisteraars die niet hadden meegekozen. Elf klanken zijn daarna anders geknipt: in de eerste versie zei *ranaa* "ramaa" en *daal* "djaal", de b van *baa* leek op een d, en achter *ra* zat alleen ruis. Twee lessen: zet in `../keurder.py` altijd ook de buurletters naast wat het moet zijn (`BUUR`), en laat Praat nooit het plofje van een letter namaken (`knip.py` laat dat nu zoals het was). De nieuwe versies zijn door die tweede keurder beluisterd, *baabaa* nog niet.

## Oefenstemmen

`kinderen.py` haalt een deel van Abjad-Kids op (kinderen die losse letters en woorden zeggen, MIT), en `oefenset.py` maakt er een verzameling van: stilte eraf, dubbele eruit, nagekeken of er echt gezegd wordt wat erbij staat, en verdeeld in *afstellen* en *keuring* zonder dat iemand in allebei zit.

**Kinderstemmen blijven op de computer waar je meet**, in een map buiten git. Er komt geen naam van een kind in git; getallen mogen wel.
