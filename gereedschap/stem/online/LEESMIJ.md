# Stemmen van internet

Twee dingen: opnames van echte sprekers die vrij genoeg zijn voor **in het spel**, en **oefenstemmen** waar het oor mee gemeten wordt. Het eerste staat in `spel/stem/ar/` (wie er spreekt staat in `HERKOMST.md` daar), het tweede komt nooit in git.

Nodig: `ffmpeg`, `yt-dlp` (alleen voor filmpjes), en een Python-omgeving met `numpy scipy soundfile pyloudnorm praat-parselmouth pyarrow`. De luisteraars vragen ook `torch transformers` of `faster-whisper`.

## Voor in het spel

| script | wat |
|---|---|
| `recept.json` | elke opname: welke bron, welk stukje, wat eraan veranderd is. Verander iets hier, en draai de volgende twee |
| `bronnen.py` | haalt de bronnen uit het recept op |
| `knip.py` | maakt er de opnames van, en de tabel voor `HERKOMST.md` |
| `keur.py` | kijkt of alles in orde is: vorm, volume, randen, en of elke opname in `HERKOMST.md` staat |
| `luister.py` | zet opnames achter elkaar in een mp3, om in een halve minuut te horen of ze kloppen |
| `commons.py` | zoekt en haalt opnames op Wikimedia Commons, zo rustig als Wikimedia het van een script vraagt |
| `verstaan.py` | Whisper schrijft op welk woord het hoort |
| `klanken.py` | schrijft op welke **klanken** erin zitten: `b aa <` is "baa" met een hikje, `b aa` zonder. Alleen zo zie je of een letternaam klopt |

Een nieuwe opname gaat zo: lees de licentie bij de bron zelf (CC0, publiek domein, CC BY of CC BY-SA; niet NC, niet ND), zet hem in `recept.json`, knip, laat `klanken.py` en `verstaan.py` er blind naar luisteren, en kijk naar de duur: een letternaam is kort (de aa ongeveer 0,2 s), een stukje lang (0,5 s). Vergelijk met een andere spreker. Twijfel je, laat hem weg: dan neemt de computerstem het over.

Let op bij de luisteraars: een zachte sis (th, f) schrijven ze graag op als s. Meet dan zelf hoe hard de ruis is naast een echte s van dezelfde spreker.

## Oefenstemmen

`kinderen.py` haalt een deel van Abjad-Kids op (kinderen die losse letters en woorden zeggen, MIT), `filmpjes.sh` haalt filmpjes van YouTube (zonder in te loggen; wil YouTube dat toch, dan stopt hij), en `oefenset.py` maakt er een verzameling van: stilte eraf, dubbele eruit, nagekeken of er echt gezegd wordt wat erbij staat, en verdeeld in *afstellen* en *keuring* zonder dat iemand in allebei zit.

**Kinderstemmen en filmpjes blijven op deze computer**, in een map buiten git. Er komt geen naam van een kind, een kanaal of een filmpje in git; getallen mogen wel.
