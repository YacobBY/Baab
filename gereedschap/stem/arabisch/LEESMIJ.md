# De Arabische stem

Hier komen de geluiden in `spel/stem/ar/` vandaan: de letters, de stukjes, de woorden en de groeten. Wat er per geluid gedaan is en hoe zeker het is staat in `spel/stem/ar/HERKOMST.md`.

| | |
|---|---|
| `voorbeeld/` | negen tellen Arabisch van Stip, Baba, Nabil en Rana, uit de computer. Daar doet de stem het van na. `tekst.txt` = wat ze zeggen |
| `spreek.py` | laat SILMA TTS een klank of een groet een aantal keer zeggen: ruwe pogingen |
| `bron/` | per geluid de gekozen poging, uit zijn zinnetje geknipt |
| `keus.json` | per geluid hoe het einde gemaakt wordt, welke toon het krijgt, en welke poging het was |
| `vorm.py` | maakt van `bron/` en `keus.json` de geluiden van het spel. Zonder modellen, in een halve minuut, en steeds dezelfde bytes |

```
python gereedschap/stem/arabisch/vorm.py --gelijk          # zit dit precies zo in het spel?
python gereedschap/stem/arabisch/vorm.py tmp/luister       # wav's om te beluisteren
python gereedschap/stem/arabisch/vorm.py --spel naam_baa   # dit ene geluid opnieuw in het spel
```
Nodig: numpy, scipy, soundfile, praat-parselmouth, pyloudnorm en ffmpeg.

## Een nieuw woord of een nieuwe letter
1. Zet het in `../arabisch.json` bij `los`, met alle klinkertekens. Het staat al in de woordenbank (`gereedschap/woorden/`).
2. Laat het tien tot twaalf keer zeggen: `spreek.py tmp/nieuw 12 woord_dar`. Dat zijn 48 pogingen: elk in vier zinnetjes. Eindigt het op een hamza, d, b of l, dan zegt het er een staartje achter (*baa'an*, *daaloen*).
3. Knip en keur met `mond.knip_los` en `mond.na_los` (`../mond.py`): minstens twee van de drie luisteraars horen de goede klanken, liever dan een bekende fout. Ongeveer zes van de tien pogingen halen dat.
4. Laat de beste negen naluisteren door programma's die niet meekozen (`../online/naluisteren.py`), en kijk naar de toon: het midden ligt rond 258 Hz, en aan het eind zakt hij hoogstens een halve toon of vijf.
5. Zet het geknipte stukje in `bron/`, en in `keus.json` hoe het eindigt. `vorm.py` doet de rest. Laat het de eigenaar horen, met "Hij heet" van Stip ervoor, oud naast nieuw.

## Wat we probeerden
- **Vijf stemmakers** met een vrije licentie, op dezelfde meetlat (elke klank een keer gezegd, en dan hoe vaak de luisteraars de goede medeklinkers horen, van de 18): SILMA TTS 9,4 en Chatterbox 8,5, die allebei op Stip lijken; Supertonic-3 en tiny-voca-arabic 11 tot 12, maar die lijken niet op haar; MOSS-TTS zei meestal iets anders. Bij SILMA helpt het om vaak te proberen en te kiezen: dan wordt het 14.
- **Een voorbeeld in het Arabisch** werkt iets beter dan een voorbeeld in het Nederlands (9,4 tegen 8,6).
- **De letter als laatste woord** van een zinnetje klinkt vanzelf mooi uit, maar dan laat het programma de hamza weg. Daarom geldt dat alleen voor ajn, daad en waaw.
- **Alles op een toon** klinkt als een robot. De val aan het eind blijft, maar is met `SPAN` kleiner gemaakt.
