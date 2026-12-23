# Streken

De letters als pennenstreken, voor het schrijven met je vinger. `streken.py` haalt ze uit het lettertype en maakt `spel/kern/letters.json`; verander dat bestand nooit met de hand.

```
python3 streken.py                    maakt letters.json
python3 streken.py --vel vel.png      en tekent een vel om te bekijken: grijs = de letter, goud = de streek, groen = welke kant je op gaat
```
Nodig: fontTools, numpy, scipy en Pillow, en het volledige lettertype (`--lettertype <pad>`; gewoonlijk `spel/letters/ScheherazadeNew-Regular.ttf`): een ingekorte versie mist de rompen zonder puntjes. Bekijk het vel altijd. `gereedschap/spel/test.sh schrijver` controleert daarna of de streken over de letter liggen en of het oordeel ze nog uit elkaar houdt.

## Hoe het werkt
1. De romp van een letter is een vlek. `middellijn()` zoekt daarin de weg van begin naar eind die het verst van de randen blijft. Waar je begint en ophoudt staat in de tabel `ROMPEN` ("hoog rechts" = het hoogste punt van de rechterhelft; alleen "links" of "rechts" = midden op de rand waar de buur vastzit).
2. Aan een spits eind gaat er een stukje af (`SPITS`), en de lijn wordt gladgestreken (`ROND`): een vinger neemt een hoek ruimer dan een pen.
3. `punten()` zoekt de paar punten waarmee `Schrijver.lees()` weer dezelfde bocht maakt. Bij elke romp staat hoe ver de streek van de echte middellijn ligt: gemiddeld 0,6 tot 0,8 en hoogstens 2,3 letterhonderdsten, bij een letter die zelf 9 tot 18 dik is. Alleen de losse Alif wijkt meer af (hoogstens 3,8): die is met opzet recht.
4. De puntjes staan in het lettertype los. Van een paar gaan ze iets uit elkaar (`RUIM`), want daar raken ze elkaar.

## Maten
Letterhonderdsten: Alif is 150 hoog. `x = 0` is het beginpunt van de letter in het lettertype en `y = 0` de regel, dus op lettermaat 214 ligt een streek precies over `draw_string`.

In `letters.json` staat `x,y x,y | x,y / x,y`, met y omhoog: een spatie is een bocht, een `|` een hoek, een `/` een nieuwe streek. Een streek van een punt is een puntje.

## Een letter erbij
Een regel in `ROMPEN` (een nieuwe romp) of in `PUNTJES` en `OP` (dezelfde romp, andere puntjes). Dat gaat goed bij een letter die je in een streek van eind tot eind schrijft. Een letter met een lus of met twee streken (ه م ص ك) heeft punten onderweg nodig; dat kan het script nog niet.

**Nog niet nagekeken door iemand die Arabisch schrijft:** waar elke streek begint, en dat Alif achteraan van onder naar boven gaat.
