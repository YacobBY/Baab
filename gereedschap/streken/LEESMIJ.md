# Streken

De letters als pennenstreken, voor het schrijven met je vinger. `streken.py` haalt ze uit het lettertype en maakt `spel/kern/letters.json`; verander dat bestand nooit met de hand.

```
python3 streken.py                    maakt letters.json
python3 streken.py --vel vel.png      en tekent een vel om te bekijken: grijs = de letter, goud = de streek, groen = welke kant je op gaat; een minuut, alle letters naast elkaar
python3 streken.py --alleen-vel vel.png       alleen dat vel, van de streken die er al zijn
```
Nodig: fontTools, numpy, scipy en Pillow. Het lettertype is `spel/letters/Bordletter-Bold.ttf`, dat van de borden (`LETTERTYPE` in `streken.py`): wat het kind schrijft is de letter die het leest. Een heel bord onder de hand (`spel/kern/streken.gd`) is ook van deze streken gemaakt. Waar de puntjes horen staat in `spel/letters/lichtjes.json`. Allebei komen ze uit `gereedschap/letters/letters.py`; maak je die opnieuw, draai dan ook `streken.py`.

Bekijk het vel altijd. `gereedschap/spel/test.sh schrijver` controleert daarna of de streken over de letter liggen en of het oordeel ze nog uit elkaar houdt.

## Hoe het werkt
1. De romp van een letter is een vlek. `middellijn()` zoekt daarin de weg van begin naar eind die het verst van de randen blijft. Waar je begint en ophoudt staat in de tabel `ROMPEN` ("hoog rechts" = het hoogste punt van de rechterhelft; alleen "links" of "rechts" = midden op de rand waar de buur vastzit).
   Soms vindt hij de weg niet zelf. Moet hij onderweg ergens langs, zoals bij het tandje in het midden (omhoog, en langs dezelfde weg terug), dan staan die punten in `LANGS`. Een letter met een lus (Waaw, de oe-krul) zou hij onder het gat door afsnijden: die ligt in `MET_DE_HAND`, en van het laatste punt daar af is het weer de middellijn. Het gat zelf vindt `_gaten()`.
2. Aan een spits eind gaat er een stukje af (`SPITS`), en de lijn wordt gladgestreken (`ROND`): een vinger neemt een hoek ruimer dan een pen. Langs punten strijkt hij minder glad (`KRAP`), en een lus nog minder (`LUS`): anders verdwijnt het tandje, en loopt de lus dicht.
3. `punten()` zoekt de paar punten waarmee `Schrijver.lees()` weer dezelfde bocht maakt. Bij elke romp staat hoe ver de streek van de echte middellijn ligt: gemiddeld 0,5 tot 1,0 en hoogstens 3,3 letterhonderdsten, bij een letter die zelf 15 tot 23 dik is. Alleen de losse Alif wijkt meer af (hoogstens 4,9): die is met opzet recht, net als het a-streepje (hoogstens 2,2).
4. De puntjes staan in het lettertype los. Van een paar gaan ze iets uit elkaar (`RUIM`), want daar raken ze elkaar.

## Maten
Letterhonderdsten: Alif is 150 hoog. `x = 0` is het beginpunt van de letter in het lettertype en `y = 0` de regel, dus op lettermaat 218 ligt een streek precies over `draw_string`.

In `letters.json` staat `x,y x,y | x,y / x,y`, met y omhoog: een spatie is een bocht, een `|` een hoek, een `/` een nieuwe streek. Een streek van een punt is een puntje.

## Een letter erbij
Een regel in `ROMPEN` (een nieuwe romp) of in `PUNTJES` en `OP` (dezelfde romp, andere puntjes). Bekijk het vel: gaat de streek ergens niet goed langs, geef hem dan punten in `LANGS`, of bij een lus in `MET_DE_HAND`. Een letter met twee streken (Kaaf met zijn krul of zijn arm, Laam met Alif samen) heeft de eerste in `ROMPEN` en de tweede in `TWEEDE`, met zijn punten in `LANGS_2`; het spel laat het kind ze na elkaar schrijven. Heeft een teken geen eigen letter in het lettertype, zet dan zijn naam daar in de tabel (`uni0654`, het vogeltje). Komt een lange streek er met elf punten niet (het vel wijkt dan ergens veel af), zet hem dan in `LANGE`. Zit een romp zonder puntjes nog niet in het lettertype, zet hem dan eerst bij `TEKENS` in `gereedschap/letters/letters.py`.

## Nagekeken
- **Alif achteraan gaat van onder naar boven**, en Alif los van boven naar beneden. Dat klopt met twee bronnen; een ervan is het *Bite-Size Arabic Writing Workbook*, blz. 9 (https://bitesizearabic.com/downloads/BSA-writing-workbook.pdf).
- **Waaw en Daal:** waar ze beginnen en welke kant ze op gaan staat met twee bronnen in `docs/VERHAAL-2.md` ("Waar elke streek begint"). Voor de oe-krul is er geen bron: die gaat als een kleine Waaw.
- **Kaaf, Laam, Miem, Sien, en Alif in de armen van Laam:** waar ze beginnen en welke kant ze op gaan staat met een bron in `docs/VERHAAL-3.md` ("Waar elke streek begint"). Drie dingen kozen we zelf, omdat er geen bron voor is: de arm van Kaaf gaat van rechtsboven naar zijn rug toe, het rondje gaat zoals onze o, en het vogeltje is eerst een haakje en dan het streepje eronder. Alleen in de gleuf merkt een kind daar iets van: met de pijlen en uit het hoofd telt de richting niet.
- **Nog niet nagekeken door iemand die Arabisch schrijft:** waar elke streek begint, en vooral Waaw, Daal, Jaa, de oe-krul, en alles van verhaal 3.
