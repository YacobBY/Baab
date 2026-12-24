# Streken

De letters als pennenstreken, voor het schrijven met je vinger. `streken.py` haalt ze uit het lettertype en maakt `spel/kern/letters.json`; verander dat bestand nooit met de hand.

```
python3 streken.py                    maakt letters.json
python3 streken.py --vel vel.png      en tekent een vel om te bekijken: grijs = de letter, goud = de streek, groen = welke kant je op gaat; tien tellen
```
Nodig: fontTools, numpy, scipy en Pillow. Het lettertype is `spel/letters/Bordletter-Bold.ttf`, dat van de borden (`LETTERTYPE` in `streken.py`): wat het kind schrijft is de letter die het leest. Een heel bord onder de hand (`spel/kern/streken.gd`) is ook van deze streken gemaakt. Waar de puntjes horen staat in `spel/letters/lichtjes.json`. Allebei komen ze uit `gereedschap/letters/letters.py`; maak je die opnieuw, draai dan ook `streken.py`.

Bekijk het vel altijd. `gereedschap/spel/test.sh schrijver` controleert daarna of de streken over de letter liggen en of het oordeel ze nog uit elkaar houdt.

## Hoe het werkt
1. De romp van een letter is een vlek. `middellijn()` zoekt daarin de weg van begin naar eind die het verst van de randen blijft. Waar je begint en ophoudt staat in de tabel `ROMPEN` ("hoog rechts" = het hoogste punt van de rechterhelft; alleen "links" of "rechts" = midden op de rand waar de buur vastzit).
2. Aan een spits eind gaat er een stukje af (`SPITS`), en de lijn wordt gladgestreken (`ROND`): een vinger neemt een hoek ruimer dan een pen.
3. `punten()` zoekt de paar punten waarmee `Schrijver.lees()` weer dezelfde bocht maakt. Bij elke romp staat hoe ver de streek van de echte middellijn ligt: gemiddeld 0,4 tot 0,8 en hoogstens 2,6 letterhonderdsten, bij een letter die zelf 15 tot 23 dik is. Alleen de losse Alif wijkt meer af (hoogstens 4,9): die is met opzet recht, net als het a-streepje (hoogstens 2,2).
4. De puntjes staan in het lettertype los. Van een paar gaan ze iets uit elkaar (`RUIM`), want daar raken ze elkaar.

## Maten
Letterhonderdsten: Alif is 150 hoog. `x = 0` is het beginpunt van de letter in het lettertype en `y = 0` de regel, dus op lettermaat 218 ligt een streek precies over `draw_string`.

In `letters.json` staat `x,y x,y | x,y / x,y`, met y omhoog: een spatie is een bocht, een `|` een hoek, een `/` een nieuwe streek. Een streek van een punt is een puntje.

## Een letter erbij
Een regel in `ROMPEN` (een nieuwe romp) of in `PUNTJES` en `OP` (dezelfde romp, andere puntjes). Dat gaat goed bij een letter die je in een streek van eind tot eind schrijft. Een letter met een lus of met twee streken (ه م ص ك) heeft punten onderweg nodig; dat kan het script nog niet. Zit een romp zonder puntjes nog niet in het lettertype, zet hem dan eerst bij `TEKENS` in `gereedschap/letters/letters.py`.

## Nagekeken
- **Alif achteraan gaat van onder naar boven**, en Alif los van boven naar beneden. Dat klopt met twee bronnen; een ervan is het *Bite-Size Arabic Writing Workbook*, blz. 9 (https://bitesizearabic.com/downloads/BSA-writing-workbook.pdf).
- **Nog niet nagekeken door iemand die Arabisch schrijft:** waar elke streek begint.
