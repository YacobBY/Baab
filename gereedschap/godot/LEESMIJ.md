# De eigen, kleine Godot voor het web

Het spel draait in de browser op een zelfgebouwde Godot 4.7.2: dezelfde bron als de gewone, maar zonder wat het spel niet gebruikt, en met een
kleine reparatie in het geluid. Dat scheelt de helft van het bestand en veel geheugen. Hij is gebouwd voor Leesspel, en Baab gebruikt precies dezelfde.
In de editor en bij `gereedschap/spel/test.sh` draait gewoon Godot.

`sjabloon/` bevat het resultaat (twee keer 4,8 MB, hoort in git). `gereedschap/spel/bouw.sh` neemt altijd deze, en stopt als de Godot op je computer
een andere versie heeft dan `sjabloon/versie.txt`.

    python3 gereedschap/godot/klassen.py        # profiel.json: welke losse klassen eruit blijven (stopt als het spel er een gebruikt)
    WERK=<map> gereedschap/godot/bouw.sh        # haalt Godot en emscripten op en bouwt release en debug; 6 GB, 32 draden: 6 minuten
    node gereedschap/godot/vergelijk.js         # wat mist deze Godot, en noemt het spel daar iets van? Schrijft weg.txt; een kwart minuut

De laatste heeft ook de gewone sjablonen van Godot 4.7.2 nodig (die haalt de editor op), en Playwright met Chromium, net als `gereedschap/spel/speel.mjs`.

## Zegt `gereedschap/spel/bouw.sh`: "dit zit niet in de kleine Godot"?

Dan gebruikt het spel iets nieuws; erboven staat waar. Kan het ook zonder, dan is dat het beste. Anders: haal de klasse uit `WEG` in `klassen.py`, of zet
het onderdeel (`MODULES`, `WEG`) in `bouw.sh` weer aan, draai de drie regels hierboven, en speel het hele hoofdstukje op een **debug**-bouw. Alleen die meldt fouten in GDScript:

    gereedschap/spel/bouw.sh                    # debug, als je niets zegt
    node gereedschap/spel/speel.mjs             # en nog eens met --oor geen, met --zwijg en met --mis

Een functie of eigenschap die weg is ziet `bouw.sh` niet; daarvoor is `vergelijk.js`. Zegt die `LET OP`, kijk dan van wie het woord in het spel is.
`RenderingServer.has_feature` is weg, maar het spel vraagt het aan `OS`, en daar is het er nog. Is het wel de klasse die erbij staat, gebruik dan `x.set("naam", ..)`.

## Wat eruit is

- 3D, physics en navigatie (2D en 3D), XR, de grote bedieningselementen (Tree, TextEdit, RichTextLabel, menu's), verouderde functies, minizip, Graphite.
- Alle modules behalve `freetype gdscript ogg text_server_adv vorbis webp`. Dus ook geen RegEx, svg, jpg, mp3, video, websocket, multiplayer, mbedtls (https
  doet de browser zelf), ruis, basis_universal.
- Losse klassen: animatiespelers, deeltjes, tegelkaarten, visual shader, skeletten, licht, geluidseffecten ... (`profiel.json`).
- De uitgebreide tekstserver BLIJFT: alleen die zet Arabische letters aan elkaar, van rechts naar links, met de klinkertekens op hun plek (`docs/TECHNIEK.md`).
  En de gewone letters hebben hun spatiering alleen in GPOS; ook dat kan de eenvoudige tekstserver niet. Ook OpenSans (de noodletter van Godot) blijft.

## `patches/geluid.patch`

Godot zet in de browser elk geluid uitgepakt klaar. Dat ging zuiniger, met bit voor bit hetzelfde geluid:
1. 375 keer per seconde ging er een stukje geluid naar de geluidsdraad als *uitzicht* op een grote buffer, en dan verstuurt de browser de hele buffer:
   megabytes afval per seconde, tot er opgeruimd werd. Nu gaat alleen het stukje (`slice`). Dit was de grootste.
2. Een geluid in mono stond er als twee gelijke kanalen; nu als een, en een knooppunt maakt er bij het afspelen weer twee van.
3. Elke keer afspelen maakte een kopie van het hele geluid; een buffer mag gewoon door meer spelers gebruikt worden.
4. Het uitpakken gaat in stukjes, zodat het geheugen van Godot (dat nooit krimpt) minder ver groeit.

## Hoeveel het scheelt

| | gewone Godot | eigen Godot |
|---|---|---|
| `index.wasm` (release), en ingepakt | 39,5 en 10,1 MB | 18,2 en 4,8 MB |
| geheugen van Leesspel op een pc, Chromium | 774 MB | 626 MB |
| geheugen van Leesspel op een MacBook, Chromium | 644 MB | 559 MB |
| geheugen van Leesspel op een MacBook, WebKit | 777 MB | 475 MB |

Het geheugen is op 22 december 2026 in Leesspel gemeten, zonder het oor, op zijn hoogst, en met de hele browser erbij (op die pc 210 MB voor er iets open is).
Van Baab is het nog niet gemeten, en op een echte telefoon ook niet.

## Licentie en herkomst

Godot 4.7.2-stable, commit `ed1daf0bf001b61586d9930840f2f1394092c079`, MIT (`LICENTIE-Godot.txt`). Wat Godot zelf meebrengt (FreeType, HarfBuzz, ICU,
libvorbis ...) staat met licenties in `LICENTIES-in-Godot.txt`, uit de motor zelf gehaald. Allebei gaan ze mee in elke bouw, in de map `licenties/`
(`gereedschap/spel/pagina.sh`). Gebouwd met emscripten 4.0.20, dezelfde als de officiele sjablonen (Godot meldt hem in de console), zonder draden,
`optimize=size`, volledige lto. De patch en de scripts hier zijn GPL-3.0-or-later. In de console heet deze Godot `4.7.2.stable.leesspel`.
