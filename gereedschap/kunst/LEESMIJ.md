# Beeld maken

Al het beeld van het spel is pixelwerk dat uit code komt. `bak.sh` tekent het, met Godot en zonder scherm, en zet het in `spel/`. `keur.sh` doet dat ook, kijkt het na, en maakt een vel om te
bekijken. Nodig: Godot 4.7.2 en Node. Het gereedschap komt uit Leesspel; hier staat alleen wat Baab ervan gebruikt.

## Wat er is, en waar het vandaan komt

| in `spel/` | wat | maken, vanuit `gereedschap/kunst` |
|---|---|---|
| `plekken/kade/` | de kade, overdag en 's nachts | `./keur.sh kade`; de bron is `gereedschap/kunst/plekken/kade/` |
| `beeld/titel.*` | het beginscherm: de deur dicht, op een kier en open, en de raampjes | `./bak.sh titel` (`beeld1/voordeur.gd` en `raampje.gd`) |
| `beeld/kijkje.*` | het plein zoals je het door de poort ziet | `./bak.sh kijkje` (`beeld1/plein.gd`) |
| `beeld/licht.*` | de plaatjes van licht: een deur, een slagtand, een vlam | `./bak.sh licht` |
| `beeld/bootjes.*` | de zeilbootjes met hun lading, en een voor de nacht | `./bak.sh bootjes` |
| `beeld/spul.*` | de tas en wat erin zit, de knopjes, en het plaatje bij de vraag om de microfoon | `./bak.sh spul` (`beeld1/spullen.gd` en `samen.gd`) |
| `web/icoon-*.png`, `web/wacht.png` | het icoon, en de deur die op de pagina staat terwijl het spel laadt | `beeld1/web.sh` |
| `web/wachtletters.js` | de letters en lichtjes van het spelletje op het wachtvel, met waar elk lichtje hoort; getekend door `kern/schrift.gd` van het spel zelf | `beeld1/wachtletters.sh` |
| `beeld/dieren/olifant.*` | de olifant | `./bak.sh dier olifant` |
| `beeld/dieren/konijn.*` en `muis.*`, `beeld/portretten/muis.*` | jij en Stip | komen uit Leesspel: zie "Een van de zes verbeteren" |
| `beeld/gemeen.*` | sterretjes, blaadjes, druppels, en de schaduw onder iets dat ligt | komt uit Leesspel. Opnieuw bakken lukt hier niet: `onderdelen/gemeen.gd` wil de map `kleren/`, en die is daar gebleven |

- **Twee keer bakken geeft precies dezelfde bestanden.** Zegt git daarna dat er iets veranderd is dat jij niet veranderde, zoek dan eerst uit waarom.
- **Nog een vel** is een bestand `onderdelen/<naam>.gd` met `static func bak(uit: String)`; `./bak.sh <naam>` zet wat het in `uit` schrijft in `spel/beeld/`. `Teken.atlas` en `Teken.bewaar` maken het
  vel, en het spel haalt er iets uit met `Platen.plaat("<naam>", "<plaat>")` (`spel/kern/platen.gd`). Schrijf in geen enkel script naar `res://`: dan storen processen elkaar.
- **`tas/penseel.gd`** is het penseel voor alles wat plat is: wat er in de tas zit, knopjes, bootjes, een pet. Uit `tas/knoppen.gd` komen een paar knopjes. De rest van `tas/`
  hoort bij `gemeen` en bij de voorwerpen van Leesspel (`voorwerpen/vondst.gd`).
- **Draai hier geen `bak.sh alles`:** dat zet ook alle dieren van Leesspel in het spel. De jaargetijden (`jaar`) in `bak.sh` en `keur.sh` zijn ook van Leesspel; Baab gebruikt ze niet.

## Een plek maken

Jouw plek is een map: `plekken/<id>/`. Raak alleen die map aan. `kern/`, `texturen/` en `voorwerpen/` zijn van iedereen: alleen
lezen. Mis je iets, maak het in je eigen `modellen.gd` of `texturen.gd`.

```bash
cd gereedschap/kunst
./bak.sh lijst                   # een keer: de plaatjes bij LIJST.md, in lijst/ (niet in git); twintig tellen
cp -r sjabloon plekken/<id>      # een kale kamer die al goedgekeurd wordt; voor buiten: kijk in plekken/kade/
./keur.sh <id>                   # bakt, keurt, en maakt tmp/keur/<id>.png en <id>-telefoon.png; een paar tellen
```

**Bekijk beide plaatjes echt**, verbeter, en herhaal tot `keur.sh` GOED zegt en je er zelf in zou willen rondlopen. Op het vel staan een vos, nog een dier en een muis in plaats van wie er straks
loopt. Alles mag tegelijk met anderen draaien; `./keur.sh alles` doet alle plekken. Wat gedeeld is staat in **`LIJST.md`**: kijk daar eerst, met `texturen.png`, `voorwerpen-erf.png`,
`voorwerpen-hout.png`, `voorwerpen-bomen.png` en `voorwerpen-natuur.png` ernaast.

**Het plein is er al half.** `beeld1/plein.gd` tekent het zoals je het door de poort ziet, en het echte plein moet hetzelfde plein zijn. `beeld1/modellen.gd` (het huis van de bordenschilder,
de bakker, de fontein, het nest, de was) en `beeld1/texturen.gd` (de stenen) zijn net zo gemaakt als die van een plek:

```gdscript
# plekken/plein/modellen.gd: alles van daar, en wat er bij komt
const Plein := preload("res://beeld1/modellen.gd")
static func tabel() -> Dictionary: return Plein.tabel().merged({"bankje_plein": bankje_plein})

# plekken/plein/texturen.gd: "eigen/plein" doet het dan ook hier
extends "res://beeld1/texturen.gd"
```

Op de borden zijn daar doffe vlekjes en lichtjes getekend. In een plek moet een bord leeg zijn: het spel tekent er de letters op.

## Maten

- Het beeld is 270 x 360 kunstpixels (breder mag: 405 of 540, dan schuift het beeld mee). Op een telefoon is een kunstpixel 4/3 eenheid: ongeveer 4 x 4 echte pixels.
- Voxel (x, y, z): x gaat naar rechtsonder, z naar linksonder, y omhoog. Pixel = `o + ((x - z) * 2, x + z - 2y)`.
- Terug: voor een pixel (px, py) op de grond is `s = py - o.y`, `d = (px - o.x) / 2`, en dan `x = (s + d) / 2`, `z = (s - d) / 2`. In `plek.gd` doen `pixel()` en `voxel()` dat voor je.
- Het konijn is in rust 49 x 58 kunstpixels, Stip 39 x 41, en de olifant 76 x 67: die is ruim de helft breder. Een deur is 14 tot 20 voxels breed en ongeveer 28 hoog, een boom 45 tot 60 hoog.
- **Waar je op tikt is minstens 36 x 36 kunstpixels** (48 x 48 eenheden). Is het ding kleiner, geef het grapje dan een eigen `vlak`. `keur.sh` is daar minder streng in; een proef meet het (`spel/tests/test_kade.gd`).
- **Op een staande tablet** ligt de balk met Stip en de tas over ruim een kwart van de plek, onderaan. Zet dus niemand lager dan rij 262.
- Hoogten van de grond zijn in pixels (2 px = 1 voxel). **De loopvloer blijft op hoogte 0.**

## plek.gd

`gegevens()` geeft wat in `plek.json` komt. Kijk in het sjabloon en in de kade hoe het eruitziet:

| sleutel | wat |
|---|---|
| `naam`, `gebied`, `binnen` | hoe de plek heet, een woord voor de buurt (het spel doet er nog niets mee), en of er een dak op zit |
| `geluid` | wat er doorklinkt. Er is nu alleen `zee`; iets anders (ook de `binnen` van het sjabloon) maak je eerst, in `gereedschap/geluid/sfeer.py` |
| `vloer` | de veelhoek waar je kunt lopen |
| `staan` | staplekken `[x, z, kijkt]`, met kijkt 0 rechtsonder, 1 rechtsboven, 2 linksboven, 3 linksonder. `speler`, `maatje` en minstens nog een. `stip_<ding>` is waar Stip gaat staan om dat ding aan te wijzen |
| `eigen_zit` | staplekken die dicht bij een andere mogen liggen, omdat daar nooit twee dieren tegelijk staan, of omdat alleen Stip er komt |
| `uitgangen` | minstens een: `vlak` waar je op tikt, `loop` waar je heen loopt, `richting` (links rechts achter voor deur), `naar` = de andere plek |
| `grapjes` | 5 tot 10. `ding`, `vlak`, `geluid`, en in `doet` de stappen: `beeld` (met `ms`), `hop`, `schud`, `schuif`, `deeltjes` (ster blad druppel stof hart noot kruimel sneeuw), `geluid`, `wacht`, `weg`, `terug` |
| `verstop` | minstens vier plekjes waar het spel iets kan neerleggen. Hoofdstukje 1 gebruikt ze niet, `keur.sh` wil ze wel |

- **`plek.json` is gebakken: verander hem nooit met de hand.** De volgende keer bakken is het weer weg.
- **Wat het verhaal verder nodig heeft schrijf je wel zelf**, in `spel/plekken/<id>/<id>.json`: onder `borden` waar op een leeg bord de letters komen, onder `zoom` waar het beeld op inzoomt, en onder de
  naam van een ding waar zijn letter zweeft. Zonder dat bestand kan een verhaal daar niet beginnen. Doe het als `kade.json`, met een proef als `test_kade.gd`, die elk punt met het beeld vergelijkt.
- **Geen `zin` in een grapje.** Wat Stip bij een tik zegt hoort bij het verhaal (`spel/verhaal/`), want elke zin wordt ingesproken.
- **Bestaat elk geluid?** Dat zeggen `python3 gereedschap/spel/namen.py` en `gereedschap/spel/test.sh geluid`. (De `wind` van het sjabloon is er hier niet.)

`bouw()` tekent, van ver naar dichtbij:

```gdscript
maat(270, 360, Vector2i(135, 96))                       # altijd eerst; het punt is de pixel van voxel (0, 0, 0)

lucht("dag", 112, {"zon": Vector2i(86, 34), "wolken": 3})   # dag ochtend avond nacht mist winter, tot rij 112
verte("bergen", 100, 44, {"nevel": 0.4})                # (textuur, voet op rij 100, 44 hoog); ver weg = meer nevel
verte("bos", 114, 15)

grond("gras", 106, {"golf": 3})                         # vanaf rij 106 tot alle randen; begin hoger dan de voet van de verte
verhoog(ovaal(4, -34, 60, 40), 22, 34)                  # heuvel van 22 px met 34 voxels glooiing
verhoog(vak(90, 0, 140, 40), 30, 0, {"zij": "rots"})    # steile rand: een klif
water(ovaal(34, 55, 40, 40).ruw(4), {"diep": 6})        # soort: "water/zee" "water/beek" ...; oever: "zand", "" = geen
pad([[40, 142], [72, 118], [170, 52]], 13)              # punten en breedte
vlak(vak(90, 100, 130, 140), "aarde/akker", {"rand": "gras/kort", "rafel": 0.3})
strooi(["madelief", "klaproos"], overal(), 30, {"op": ["gras"], "groep": 4})

zet("loofboom", 66, -4, {"p": {"zaad": 3, "maat": 0.9}})    # vast
ding("riet", "riet", 4, 30, 4, {"ms": 260})             # los: 4 beeldjes achter elkaar
ding("kist", "schatkist", 60, 70, 3, {"lus": false})    # los: 3 beeldjes, alleen het eerste staat er; de rest is voor een grapje
ding("bootje", "roeiboot", 40, 58, 1, {"y": -5, "deint": 1})    # los: dobbert
vooraan("gras_voor", -14, 366, {"breed": 24})           # over de dieren heen, in pixels
lichtje(97, 62, 33, 70)                                 # gloed in de avondversie: x, z, y, straal
```

Gebieden: `ovaal(x, z, rx, rz)`, `vak(x0, z0, x1, z1)`, `veelhoek([[x, z], ...])`, `strook(punten, breed)`, `overal()`,
`samen(a, b)`, `zonder(a, b)`; `.ruw(4)` geeft een grillige rand. Elke textuur neemt `{"kleur": Color}` aan.

Binnen:

```gdscript
maat(270, 360, Vector2i(128, 150))                      # het punt is de hoek van de kamer
lucht("dag", 150); verte("heuvels", 150, 40); verte("veld", 200, 50)     # wat je door de gaten ziet
kamer("pleister", "planken", {"kleur": Palet.MINT[1], "lambri": "planken/wit", "plint": Palet.HOUT[3]})
gat("x", 23, 0, 16, 30, {"vorm": "boog"})               # deur links (muur "x" loopt langs z): plek, onderkant, breed, hoog
gat("z", 13, 20, 24, 20, {"ruit": [2, 2]})              # raam rechts; vorm: recht boog rond grillig; achter: Color = dichte nis
```

Aan de muur: `zet("schilderij", 40, 1, {"y": 24, "ver": true})`. Wat aan de muur hoort of ertegen staat kijkt van de rechter achterwand weg; voor de linker muur geef je `"p": {"draai": 1}`.
Een kleed: `zet("kleed", x, z, {"ver": true})`, dan staat alles erop. Op een tafel: `{"y": 12, "d": 20}` (d telt op bij de diepte x + z).

**Beeldjes van een grapje.** Je model krijgt `p["beeld"]` = 0, 1, 2 ...; de platen heten dan `naam#0`, `naam#1` (met `"als"` kies je zelf de naam). `beeldje("luik#1", "luik", {"open": true})`
maakt een los beeldje erbij. Heeft een ding er veel, met eigen namen (`poort#kier`, `meeuw#glijdt`), doe het dan als `_los()` en `_lus()` in `plekken/kade/plek.gd`. Dit is er al met beeldjes:

- twee: `waterpomp staande_klok vogelverschrikker`; drie: `schatkist hekpoort vogelhuisje bijenkast kachel kaars_aan ballon`
- vier: `fontein waslijn vlaggenmast kampvuur wereldbol riet lisdodde wilg`; zes: `molenwiek`
- met `"open": true`, dus voor `beeldje()`: `luik gordijn voordeur brievenbus tent meelzak`

**Een model** geeft voxels terug, of een tekening. Bouwstenen voor voxels staan in `kern/vorm.gd` (`bx` blok, `ell` bol, `cil` zuil, `tak` staaf, `loof` bladerbol, `oog` oogje, `verf`). Een klein
plaatje: `Teken.vel([".ww.", "wyyw"])` (letters in `kern/palet.gd`). Iets groots dat je plat van opzij ziet teken je met het penseel: zo zijn de sloep en de paal (`plekken/kade/plat.gd`) en
de toren (`toren.gd` daar) gemaakt. Alle uitleg staat boven de functies in `kern/plekbouw.gd`.

**Kleine bewoners** (kikker, krab, slak, eekhoorn, vlinder ...) staan klaar in `kern/gasten_beestjes.gd`; bovenin staat hoe je er een neerzet. De krab en de meeuw van de kade laten zien hoe
je er een kleiner maakt of zelf een bouwt (`plekken/kade/modellen.gd` en `meeuw.gd`).

**Eigen textuur.** `texturen.gd`: `SOORTEN` en `static func kleur(p, px, zaad, soort) -> Color`; gebruik haar als `"eigen/<soort>"`.
p = de voxel, px = de pixel. Zelfde invoer, zelfde kleur: neem `Ruis.punt`, `Ruis.vlek` of `Ruis.wolk`, nooit `randf()`.

**Avond.** Zet `"avond": true` in `gegevens()`. `bouw()` draait dan twee keer; `avond` is de tweede keer waar. De lucht kleurt zelf om. Wat licht geeft maak je met `Palet.LICHT`, `LICHT_D` of
`VUUR` (die blijven helder), plus een `lichtje()`. De kade maakt er met `tint` en een eigen lucht een nacht van.

## Stijl

- **Palet:** alleen kleuren uit `kern/palet.gd`, of een tint ertussen; zachte pasteltinten. Geen zwart, geen felle kleur; donker is een donkerder tint uit dezelfde rij.
- **Licht van rechtsboven**, net als op de dieren: de +x-kant is licht, de +z-kant lila schaduw, slagschaduw valt naar links. Dat gaat vanzelf.
- **Drie dieptes:** ver (licht, nevelig, klein), midden (hier gebeurt het) en vooraan (een tak, hoog gras; alleen langs de rand).
  Buiten altijd lucht en iets in de verte. Laat een pad, een muur of een rij bomen het oog naar achteren leiden.
- **Een blikvanger** (de toren, de poort, de fontein), de rest is kleiner en rustiger. Zet hem uit het midden.
- **Laat ruimte:** midden vooraan een open stuk van ongeveer 40 x 40 voxels, want daar staan jij, Stip en hoogstens twee anderen te praten. Zet kleine spullen aan de randen, niet in het midden.
- **Rond en rommelig is mooier dan recht:** `.ruw()`, verschillende `zaad` en `maat`, spullen in groepjes van drie, half over elkaar.
- **Beweging:** drie tot acht dingen die zachtjes bewegen (water, blad, rook, een vlinder), 200 tot 500 ms per beeldje.
- **Grapjes:** een kleine verrassing met 3 tot 7 beeldjes: iets gaat open, iemand kijkt eruit, iets springt weg. Lief, nooit eng.
- **Een verrassing:** zet in een grapje ook `"derde": [stappen]`. Die spelen bij elke derde tik in plaats van `doet`; na de tweede tik wiebelt het ding vanzelf.
  Het kijkvel toont ze op een eigen rij en `keur.sh` keurt ze net zo streng.
- **Er staat nooit tekst in het beeld.** Een bord is leeg, donker hout in een kleur: het spel tekent er de letters op (`opschrift()` in `spel/kern/regie.gd`).
- **Letters liggen nooit op de grond**, er lopen geen varkens rond, en niets heet toveren (`AGENTS.md`).
- **Oogjes** van een of twee pixels.
- Eigen werk: geen figuren, plekken of grappen uit een bestaand spel, boek of film.

## Veelgemaakte fouten

- **Een kamer op een leeg vlak.** Lucht, grond of muren lopen tot elke rand; `keur.sh` meldt onbeschilderde pixels.
- **Te vol.** Kijk in het vel naar "met dieren": zie je de vloer nog, en valt je oog op de dieren? Maak spullen kleiner of haal ze weg.
- **Drijft, zakt of zweeft.** In water geef je zelf `y` (`diep` 6 is y -3). Op een heuvel gaat het vanzelf, als de grond eerst gemaakt is.
- **Een dier zakt achter de vloer van een brug of steiger.** Geef zo'n ding `"blok": false, "los": false`; de voorste leuning is een
  apart `ding()` met `d`. Loopt de vloer over water, zet dan `"vloer_op_water": true` in `gegevens()`.
- **Verkeerde diepte.** Gesorteerd wordt op x + z van het voetpunt. Bij lange dingen helpt `d`. Spullen waar een dier achterlangs kan
  worden vanzelf ook los meegegeven (`vast_<nr>` in `plek.json`), ook als je `zet()` gebruikt.
- **Staplekken te dicht op elkaar**: minstens 27 voxels (anderhalf dier), en 20 van en naar `maatje`; `keur.sh` keurt het anders af. Reken voor de olifant de helft ruimer.
- **Een dier achter een paal, leuning of boom**: er mag hoogstens 15 % van een dier bedekt zijn op een staplek. `keur.sh` noemt het ding
  dat ervoor staat. Zet de staplek ernaast, of schuif het ding op.
- **Een staplek tegen een voorwerp** (paars op het vel). `"blok": false` maakt iets beloopbaar.
- **`class_name` in een plek**, of een sleutel in `p` die het model niet kent (die wordt stil genegeerd: kijk boven de functie).
- **Bakken geeft FOUT**: de eerste regels van de melding noemen bestand en regel. Er is dan niets overschreven.
- `maat` onder 0,5 of boven 1,3 maakt een model korrelig of traag. Een plek mag samen hoogstens 150 kB zijn.

## Een dier maken

Een nieuw dier is twee bestanden, en verder raak je niets aan: er is geen lijst.

```bash
cd gereedschap/kunst/kern/dieren
cp _sjabloon.gd <id>.gd; cp _sjabloon_portret.gd <id>_portret.gd
../../keur.sh dier <id>        # bakt dier en portret, naar het spel, en maakt tmp/keur/dier-<id>.png: bekijk dat vel echt
```

Dat duurt een tel of tien, en voor een rond dier als de olifant ruim een halve minuut. `bak.sh dier <id>` en `bak.sh portret <id>` bakken een van de twee, naar `spel/beeld/dieren/<id>.png + .json` en
`spel/beeld/portretten/<id>.png + .json`. Wie er praat staat in `figuren` in `spel/ui/portret.gd`: `"nabil": {"naam": "Nabil", "portret": "<id>", "plaat": "<id>"}`. Het spel laadt een vel pas als het dier in beeld komt.

**Nabil** bouwt voort op de olifant: `kern/dieren/olifant.gd` is die van Leesspel, met een hoge hoed en een strik. `beeld1/nabil.gd` laat zien hoe je van
hem erft, zijn hoed weglaat en hem een andere houding geeft; de strik zit in `_gezicht()`.

- **Het lijf** (`<id>.gd`): `gegevens()` = kleuren, looptempo, ogen, kleding, eigen grapje; `model()` bouwt het lijf op het raster van de hond: x van staart naar
  neus (0 tot 29), y omhoog, z opzij (hart 7,5), voetpunt (13, 0, 7,5). Bouwstenen: `ell` (bol), `bx` (blok), `staaf`, `blad` (oor, vleugel), `hals`, `poten`,
  `verf`. Alles staat uitgelegd boven in `kern/dier.gd`. Tel `hx` en `hy` op bij alles van de kop, dan kijkt, hapt en praat hij vanzelf.
- **Houdingen** (23, plus je grapje): `rust knipper kijk zit slaaptA/B blijA/B sip schrikA/B juichA/B praatA/B wijs wuifA/B loopA/M/B hap1/2`. Wat ze doen staat in
  `p`: `oor staart mond oog stap zweef poot steiger hop zit lig adem` (zie `POSE` in `kern/gasten.gd`). Een viervoeter hoeft alleen naar `oor` en `staart` te kijken; `poten()`,
  zitten, liggen en steigeren gaan vanzelf. Staat hij rechtop, zet dan `"staat": "twee"` en teken `zit`, `lig`, `adem`, `stap`, `zweef`, `poot` en `steiger` zelf:
  kijk hoe `kern/gasten_kangoeroe.gd` dat doet (`bot()` rekent uit waar heup, borst en kop zitten).
- **Rond dier**: wordt je dier in voxels een doos met treden, laat het dan erven van `kern/dier_rond.gd` in plaats van `kern/dier.gd`. Je bouwt het lijf uit gladde
  vormen (`_bol _staf _blad _bus`, kleurvlekken met `_kleur`) die per pixel getekend worden, met hetzelfde licht en dezelfde rand. Draai de kop een beetje naar de kijker
  (`_stelsel(..., draai)` rond 0,35), dan zie je beide ogen. Voorbeelden: `dieren/olifant.gd`, `dieren/beer.gd`, `dieren/wasbeer.gd`. `groot` zet de maat; ogen blijven even groot.
- **Een eigen grapje**: twee houdingen `<naam>A` en `<naam>B` in `"eigen"`. Het spel speelt ze met `doe("<naam>")`.
- **Kleding**: stukken uit `kern/gasten_kostuum.gd` in `"kleding"` (hoeden, sjaals, brillen, jasjes; komen ook op het portret), geplaatst met `ankers()`. Iets heel
  eigens (een pet, een schort met verf) teken je in `model()` of `erbij()`, en nog eens in het portret.
- **Kleine dingen** (neus, bril, knoop) worden in voxels een vlek. Zet in `model()` een `merk("naam", z, y)` en teken ze in `pixels()`: ze gaan mee met elke
  houding. Ze komen boven op alles, dus kies een plek waar niets voor zit. `merk("bek", ...)` en `merk("rug", ...)` komen als `anker` in de `.json`: daar kan het spel iets in de bek of op de rug tekenen.
- **Portret** (`<id>_portret.gd`): 88 x 97, van voren. `maten()` = waar ogen, mond, hoed en hals zitten, `kop(m)` tekent oren, kop, `_ogen(m)`, snuit, neus,
  `_mond(m)`; `voor(m)` wat over de hoed hangt. De zeven gevoelens, praten en knipperen komen vanzelf; laat de oren meedoen met `oor`. Voor een slurf: kijk
  in `dieren/olifant_portret.gd`; voor een snavel naar `_snavel` en `_vogel` in `kern/portret.gd`. Maak dan zelf `_mond` en `_poot`.
- **Maat**: een dier is ongeveer 50 x 47 px in rust, rechtop hoogstens 70 hoog. Groot of klein maak je door het model groter of kleiner te bouwen, niet met een schaal.
- **Kijk op het vel**: is hij in een oogopslag een ander dier dan zijn buren; zie je de ogen in elke houding; komen de voeten op dezelfde hoogte als die van de vos;
  is hij van achteren ook herkenbaar; past het portret bij het lijf? `LET OP` in de uitvoer noemt gelijke beeldjes en voeten naast het voetpunt.
- `"plek"` in `gegevens()` kiest de plek op het vel; bestaat die hier niet, dan wordt het de kade. Namen met een `_` ervoor (het sjabloon) komen niet in het spel maar in `tmp/kunst/beeld/`.

## Een van de zes verbeteren (hond, poes, konijn, gans, vos, muis)

Jij bent het konijn, Stip is de muis, en Baba en Rana worden een poes. Deze zes zijn ronde dieren (`kern/dier_rond.gd`), elk met een eigen bestand in `kern/gast/`: `konijn_rond.gd`, `muis_rond.gd`,
`poes_rond.gd`, `hond_rond.gd`, `vos_glad.gd` en `gans.gd`. Raak alleen dat ene aan: `kern/gasten.gd` is van allemaal. In `konijn.gd`, `muis.gd`, `poes.gd` ... staan alleen hun kleuren, en hoe `gasten.gd` bij het lijf komt.

```bash
cd gereedschap/kunst
./keur.sh dier muis                          # een tel of tien, het spel blijft zoals het is. Bekijk in tmp/keur/:
                                             #   dier-muis.png         zijn portretten als die er zijn, en alle houdingen op telefoonmaat en op 1x
                                             #   dier-muis-3x-1.png    alle houdingen in vier richtingen op 3x (en -2, -3)
                                             #   dier-muis-rollen.png  twaalf platen van elke rol, in kostuum
./keur.sh dier muis schrikA sip              # alleen deze houdingen
./keur.sh dier muis@komma                    # een rol, alle houdingen
```

**In het spel zetten kan hier nog niet.** Wil je er een zoals hij is, neem dan zijn vel over uit Leesspel (`docs/LENEN.md`). Verander je er iets aan, dan moet je hem zelf bakken. Dat doen
`onderdelen/dieren.gd` en `onderdelen/portretten.gd` van Leesspel (dezelfde map daar), voor alle dieren samen: zet die twee hier neer, en haal in `kern/gasten_rollen.gd` (`HOOFD`, `MAATJE` en `ROLLEN`)
weg wie hier niet woont. Dan doen `./bak.sh dieren` en `./bak.sh portretten` het. Geprobeerd op 23 december 2026: elk plaatje van het konijn en de muis kwam er precies zo uit als het nu in het spel zit.

- **Het portret is het voorbeeld** (`_konijn()`, `_muis()` en `_poes()` in `kern/portret.gd`): zelfde oren, snuit, tekening en kleuren, en hetzelfde licht.
- **Een houding** is waar heup, kop, armen en voeten zijn. Bij de muis staat dat in `DOE`, bij de poes in `_stand()`, bij het konijn in `skelet()`; de rest komt uit `POSE` in `kern/gasten.gd`. Van achteren draait de kop een beetje van je weg
  (`achter`): zo zie je allebei de oren.
- **Neus, ogen en snorharen** zijn losse pixels over het lijf heen: `_gezicht()`.
- **Stip wordt een springmuis**: haar achterpoten zitten in `_benen()`, haar staart in `_staart()`, haar oren in `_oren()`. Nu draagt ze nog de sjaal en de knapzak van Komma (`_sjaal()` en `_knapzak()`).
- **Een figuur in een pak**, zoals Baba, is een regel in `PAK` (`kern/gasten_kostuum.gd`: wat hij draagt) en een regel in `ROLLEN` (`kern/gasten_rollen.gd`: `"poes@baba": {"vacht": "poes_rood"}`). Bekijk
  hem met `./keur.sh dier poes@baba`. De vachten staan in `kern/personeel.gd`. Een nieuw stuk teken je twee keer: om het lijf (`_kleed()` en `_hoed()` van de poes, `_kleren()` van het konijn) en op het
  portret (`kern/portret_kleren.gd`). Een schort is er al op het portret, en nog niet om het lijf.

## Wat er uit een plek komt (voor wie het spel bouwt)

`spel/plekken/<id>/`: `achter.png`, soms `voor.png` en `avond.png`, `dingen.png` + `.json`, `plek.json`; `spel/plekken/index.json`
somt de plekken op. Laden gaat met `spel/kern/platen.gd`. Naast wat jij in `gegevens()` zette staat er in `plek.json`:

- `blok`: `[x0, z0, x1, z1]` van wat op de loopvloer staat; daar lopen dieren omheen.
- `avond`: `tint` en `lichtjes` `[px, py, straal]`, met een kleur `"#rrggbb"` erachter als het licht niet gewoon geel is. Het spel kleurt alles wat los
  staat met dezelfde som als hier (`spel/schermen/wereld/avond.gdshader` = `_avondkleur` in `kern/plekbouw.gd`; verander ze samen).
- een ding met `avond`: die plaat is al avondkleurig; teken haar 's avonds zonder tint in plaats van `beeld[0]`. Is `avond` gelijk aan `beeld[0]`, dan geeft
  het ding zelf licht en blijven alle beeldjes helder.
- een grapje met `ding` en `vlak`: `vlak` is het tikvlak, `ding` wat er beweegt. `{"terug": true}` zet alles terug na `schuif` of `weg`.

Alle dieren staan op dezelfde maat (`MAAT` in `kern/gasten_maat.gd`: 0,75 van het raster waarop ze getekend zijn), dus een pixel van een dier is even groot als een van het decor.
Voetpunt, `anker` en `loop` in de `.json` van het dier rekenen mee; portretten niet.
