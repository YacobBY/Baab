# Hoe het spel in elkaar zit

Voor wie eraan bouwt. Wat het spel doet staat in `VERHAAL.md` en `ONTWERP.md`; hier staat welk stuk code wat doet, en wat stukken van elkaar mogen verwachten. Bovenaan elk bestand staat hoe je het gebruikt, met een voorbeeld; hier staat alleen wat een ander stuk ervan moet weten. Verandert een afspraak, verander dan eerst dit bestand.

## Regels voor de code
- Godot 4.7.2, GDScript, in de browser. Nederlandse namen, korte bestanden, bovenaan `SPDX-License-Identifier: GPL-3.0-or-later` en een paar regels uitleg met een voorbeeld. Geen paden, namen van mensen of machines.
- Alleen klassen die in de kleine Godot zitten: `gereedschap/godot/weg.txt` zegt wat er **niet** is (onder andere RegEx, AnimationPlayer, deeltjes, RichTextLabel, mp3). `bouw.sh` controleert het. Het maakt een debug-bouw als je niets zegt; speel die, want een gewone bouw zwijgt over fouten.
- Maten in eenheden: een telefoon is 360 breed en minstens 640 hoog, een staande tablet 480 tot 600 breed. Op een computer en een liggende tablet is het spel een staande kolom met diezelfde maten. Reken met `size` en `veilig()`, nooit met een vaste breedte. Alles waar je op tikt is minstens 48 bij 48.
- Het beeld van een plek is 270 bij 360 kunstpixels; 1 kunstpixel is 4/3 eenheid op een telefoon (`PixelVak.PX`).
- `Hoofd.rust` = zonder bewegen en wachten (proeven). Alles moet dan ook werken, en meteen klaar zijn.
- Geen Arabische tekens in namen van bestanden, sleutels of zinnen: `baa`, `alif`, `baab`. De namen komen uit `arabisch.py`.
- Nooit een kruis, nooit rood, nooit "fout", geen klok, geen punten. Geen stem of tekst zegt ooit links of rechts.

## Wie doet wat

| stuk | bestanden | wat |
|---|---|---|
| hoofd | `start.gd`, `hoofd.gd`, `kern/scherm.gd`, `kern/staat.gd`, `kern/regie.gd`, `verhaal/`, `schermen/titel`, `ouder` en `kijkje`, `ui/paneel.gd`, `ballon.gd`, `portret.gd`, `stipje.gd`, `plank.gd` | schermen wisselen, bewaren, het verhaal spelen, wat er onderin staat, wie er praat, en Stip van dichtbij op haar plank onder een bord |
| wereld | `schermen/wereld/`, `kern/platen.gd`, `los/` | rondlopen en dingen aantikken; geleend van Leesspel, zo weinig mogelijk veranderen. `los/` zijn kleine plaatsvervangers voor wat Leesspel daar verder nog heeft |
| schrift | `kern/schrift.gd`, `kern/woorden.gd`, `kern/woorden.json`, `ui/bord.gd`, `ui/letterfiguur.gd`, `letters/`, `gereedschap/woorden/`, `gereedschap/letters/` | Arabische woorden tekenen, letter voor letter oplichten, lichtjes los, hokjes; letters met ogen |
| schrijven | `kern/schrijver.gd`, `kern/letters.json`, `ui/tekenvlak.*`, `ui/tekenlicht.gd`, `gereedschap/streken/` | een letter schrijven met je vinger, en het oordeel |
| kade | `plekken/kade/`, `beeld/bootjes.*`, `ui/bootje.gd`, `ui/opschrift.gd`, `gereedschap/kunst/plekken/kade/` | de plek van hoofdstukje 1, de bootjes, en de letters op borden die in de plek hangen |
| beeld | `beeld/`, `web/icoon*`, `gereedschap/kunst/` | het beginscherm, wat je door de poort ziet, het plaatje van licht, spullen en knopjes, en de dieren van Leesspel |
| geluid | `kern/geluid.gd`, `geluid/`, `gereedschap/geluid/` | geluidjes, de zee, en stemmen afspelen |
| stemmen | `stem/nl/`, `stem/ar/`, `gereedschap/stem/` | de opnames |
| oor | `kern/oor.gd`, `../oor/` | luisteren (`oor/LEESMIJ.md`) |
| pagina | `web/`, `kern/brug.gd`, `gereedschap/spel/` | de webpagina eromheen (terugknop, volledig scherm, spelen zonder internet, en het spelletje op het wachtvel: `web/wachtspel.js`), bouwen, de proefspeler, en `zet-online.sh`: een nieuwe uitgave op de site. Wanneer dat mag staat in `AGENTS.md`, "Veilig" |

## Afspraken

### Een hoofdstukje, en de regie (`verhaal/hoofdstuk<nr>.gd`, `kern/regie.gd`)
Een hoofdstukje is een script met `func speel(r: Regie)`: wat er na elkaar gebeurt. De regie weet hoe elk ding gaat.
```
await r.begin("kade", {...}, klaarzet)     naar de plek. klaarzet() zet neer wat er al moet staan, terwijl het doek nog dicht is. De punten van een plek staan in plekken/<plek>/<plek>.json
r.stap("paal")                             waar het verhaal nu is; de proefspeler leest dit
await r.zeg(["id", "id"])                  een of meer zinnen; verder als de stem klaar is.  zeg_nu = over de vorige zin heen   tussendoor = zodra er plaats is, bij een tik op iets leuks
await r.tik("paal", [hint, hint], vraag)   wacht op een tik op dit ding, of op een van een lijst (het eerste gloeit). Blijft het stil, dan komen de hints vanzelf.
                                           vraag = de zin die Stip nog eens zegt als ze het aanwijst
await r.verschijn("baa", "sloep")          het ding wordt de letter met ogen (r.figuur)   await naar_het_vlak()   weg_met_figuur()
await r.nazeggen("baa")   meeroepen("baa") het kind hoorde hem net, of schreef hem net: elke stem telt, en er komt nooit een tekenvlak
await r.klank("naam_baa") -> bool          een letter zegt iets, en het staat zolang in de ballon; false = er kwam iets tussen   naam_en_klank("baa") = "baa. b."
await r.schrijf("baa", "los", "gleuf", [zinnen])      het tekenvlak, tot de letter er staat. Daarna thuis("baa") (een speldje op de tas) of spring_in_het_bord(i)
await r.lees("baab", voorgedaan) -> String "goed" (het oor hoorde het woord), "stem" (het hoorde iets) of "hand". Het bord komt met toon_bord(woord, standen), en gaat met sluit_bord()
r.les() -> bool                            er staat een letter met ogen, een tekenvlak of een bord in beeld: Stip zegt dan niets bij een tik ergens anders
r.grapjes = {"kruk": [zinnen]}             en dit zegt ze anders bij een tik (of een Callable)
r.af("baa")   r.gebleven() -> String       dit stuk is af: wie nu weggaat gaat straks hier verder. "" = van voren af aan
r.hoor("plons")                            een geluidje bij het verhaal; is het gestopt, dan niets meer
r.klaar()                                  het hoofdstukje is uit, en bewaard. Daarna r.stop(), en ga("kijkje", {"zin": "<wat Stip aan het eind zegt>"})
```
Daarnaast heeft het `static func vooruit() -> Array[Callable]`: wat er straks in beeld komt, in stukjes van een beeld. `Hoofd` zet die klaar terwijl het spel nog laadt, onder de titel, zodat het beeld er later niet op blijft hangen. Een stuk krijgt de `Control` waar het zolang in hangt, en verandert niets aan wat het spel onthoudt.

Gaat het kind weg, dan is `r.gestopt` waar en houdt elke `await r. ...` meteen op. Raak je daarna zelf nog iets aan (een bootje, het bord), kijk er dan eerst naar.

- **Een nieuw hoofdstukje** vraagt: het script (dan gaat zijn raampje op het beginscherm vanzelf open), zijn borden in de tabel bovenin `gereedschap/woorden/spel.py`, zijn zinnen, wie er praat in `figuren` in `ui/portret.gd`, de proeven onderaan, en een plek met `<plek>.json`. Zet in `gereedschap/kunst/plekken/<plek>/plek.gd` bij `staan` voor elk ding dat Stip aanwijst een plekje `stip_<ding>`, waar ze niets bedekt, en bak de plek opnieuw; `plek.json` zelf verander je nooit met de hand.
- **Vast op hoofdstukje 1 staan nog:** `kijkje.gd` (altijd het plein, en "nog eens" speelt altijd hoofdstukje 1). Elke letter die op een bord gevraagd wordt heeft een zin nodig: `hoi_<letter>_kijken` en `bord_wacht_op_<letter>`.
- **Nog niet in de regie:** zelf een letter herkennen (`[roepen]` in `VERHAAL.md`), kiezen tussen bootjes, een dier dat in het Arabisch groet, en een gleuf zonder gaatje voor het lichtje (de deur van Baba).

### Schermen (`hoofd.gd`, `kern/scherm.gd`)
```
await Hoofd.nu.ga("kijkje", {...}, klaarzet) -> Scherm      een ander scherm: schermen/<naam>/<naam>.tscn. klaarzet(scherm) loopt terwijl het doek nog dicht is: zo zie je nooit een half beeld
await Hoofd.nu.vraag("ouder") -> Dictionary                 een blad eroverheen, tot het klaar is
Hoofd.nu.speel(1)   Hoofd.nu.stop_verhaal()
Scherm.is_tik(e) -> bool                                    een echte tik: de muis, of welke vinger dan ook. Een vinger maakt ook een namaakmuis; die telt niet
wereld.eerst = f(px, op_een_ding) -> bool                   wie eerst mag kijken of een tik voor hem is; de regie doet dat voor letters met ogen en zeilbootjes. px = kunstpixels
```

### Bewaren (`kern/staat.gd`, autoload)
`Staat` onthoudt de tas, de speldjes (`thuis`), hoe vaak elke letter geschreven is en met welke hulp (`trede("baa")`: 0 nieuw, 1 met pijlen, 2 uit het hoofd), vlaggen, instellingen, en wat er geteld wordt voor "Voor grote mensen". `gegevens["gebleven"]` is waar het kind midden in een hoofdstukje was: `{"hoofdstuk": 1, "tot": "baa"}`, of leeg. Bewaren gaat vanzelf, in `user://baab.json`. Een getal komt uit dat bestand terug als `1.0`: zet er `int()` omheen.

### Woorden (`kern/woorden.json`, gemaakt door `gereedschap/woorden/spel.py`)
```
letters.<id>:  ar, naam (uit arabisch.py), hokje (de klank in gewone letters), puntjes (0 tot 3), waar ("onder", "boven", "")
woorden.<id>:  ar, teken (met het verbindingsstreepje ertussen; zo wordt het getekend), latijn, nl, leesbaar (mag een kind het lezen; false = alleen doffe letters)
               letters: [{wie, vorm (los begin midden eind), van, tot, zegt}]      van en tot = welke tekens van `teken` bij deze letter horen, met zijn klinkerteken en streepje
               hokjes:  [{tekst, letters: [nummers], klank (naam van de opname), dik}]
               plaatje  het plaatje van licht, in beeld/licht      letters.zegt = de opname van wat hij hier zegt, met zijn teken (stuk_ba)
               zegt, hokjes en plaatje alleen bij een leesbaar woord; het hele woord klinkt met woord_<id>
```
Een woord-id is zijn latijn (`baab`). Alles komt uit `arabisch.py` en de woordenbank; het script stopt bij een letter, teken of woord dat er nog niet mag zijn.

### Geluid (autoload)
```
Geluid.speel("plons", db)   Geluid.toon("tinkel", halve_tonen, db)   Geluid.stap()   Geluid.sfeer("zee")   Geluid.bestaat(naam)
Geluid.stem(id) -> bool     speelt res://stem/<id>.ogg; id = "nl/<zin-id>" of "ar/<klank>". Er klinkt er hoogstens een. Is de opname er niet: false,
                            en `stem_klaar` komt toch, na ongeveer zo lang als het zou duren
signal stem_klaar(id)       Geluid.stem_duur()   Geluid.praat()   Geluid.zwijg()   Geluid.stop_geluidjes()
Geluid.demp(ja)             het oor luistert: alles wordt stil, en komt daarna terug. Een stem gaat voor: die is dan toch te horen, en het oor gaat zolang dicht
```
Breekt een stem een andere af, dan komt `stem_klaar` ook van die eerste: vergelijk het id. Een geluid dat er niet is blijft stil; `gereedschap/spel/namen.py` vindt ze.
Namen van Arabische opnames: `naam_<letter>` (met een hikje aan het eind), `klank_<letter>` (b, aa), `stuk_<latijn>` (open en lang: baa), `woord_<latijn>`.

### Zinnen (`verhaal/zinnen.json`)
```
<id>: {"wie": "stip", "tekst": "Kijk. De poort is dicht.", "gevoel": "blij"}     wat er in de ballon staat en wat de stem zegt (stem/nl/<id>.ogg)
      "tekst": "Hij heet {Baa}."   "{Baab|woord_baab}. Dat is een deur."      tussen accolades zegt de Arabische stem het: de naam van die letter (naam_baa), of de opname achter het streepje
      "vanaf": 2                                                 pas nodig vanaf dit hoofdstukje
```
In de ballon staat zo'n zin zonder accolades (`Zinnen.tekst`). Zijn Nederlandse stukjes heten `<id>-1`, `<id>-2`; `Zinnen.delen` zegt wat er na elkaar klinkt. Zijn die stukjes er nog niet, dan klinkt `<id>.ogg`, de hele zin door een Nederlandse stem. Zo is de Arabische stem later in een keer te verwisselen: alleen `stem/ar/` verandert.

`gereedschap/verhaal/zinnen.py` kijkt of elke zin hoogstens negen woorden heeft en letterlijk in `VERHAAL.md` staat, en meldt wie er nog geen opname heeft. `gereedschap/spel/namen.py` kijkt of elke zin die de code noemt bestaat, en andersom. Een zin inspreken: `spel/stem/LEESMIJ.md`.

### Bord (`ui/bord.gd`, Control)
```
zet("baab", ["dof", "dof", "dof"])     standen per letter: dof (zonder lichtje) · goud (met lichtje) · gat (leeg, hier komt een letter) · weg (niets)
zet_letter(i, stand, meteen)           wisselt met een klein sprongetje; `meteen` zonder
vak(i) -> Rect2                        waar letter i staat, op het scherm: daar springt een geschreven letter heen
lichtje_plek(i) -> Array[Vector2]      waar zijn lichtjes horen, op het scherm
wijs_letter(i)  wijs_stuk(k)  wijs_niets()     laat een letter of een stukje oplichten, met zijn hokje
await wijs_rij(s)   wijs_hokjes(s)     zonder geluid een voor een: de letters (tijd om zelf te lezen), of de hokjes ("Hieronder staat ..."). Klinkt er iets, dan houdt het op
await lees_voor(["namen", "stukjes", "woord"]) -> bool     leest voor met geluid en licht; false = afgebroken met stop_voorlezen()
stap_uit(i)   stap_in()                letter i staat zolang los en groot op het bord, in de vorm die hij alleen heeft: zo moet het kind hem schrijven
zet_hokje(k, sterkte)                  1 = vol · 0,5 = licht en klein · 0 = klein en leeg (een tik en het is er weer even). Het hangt er pas als zijn letters goud zijn
geef_thee(i)                           een glas naast een letter die de volgende niet vasthoudt
ondertitel = "hokjes" | "regel" | "geen"      tikbaar = true      toon_plaatje("deur")
signal wijst(x)                        hier hoort Stip onder te staan (x op het scherm)
signal zegt(latijn)                    wat er nu klinkt: een naam, een stukje of het hele woord. Het staat zolang in de ballon van Stip. "" = het is uit
signal praat(ja)                       het bord zegt iets: dan is het oor dicht
signal getikt(soort, nr)
```
Een tik op het woord of een letter handelt het bord zelf af, zoals `ONTWERP.md` hoofdstuk 7 het zegt. Letters worden minstens 72 groot getekend.

### Letterfiguur (`ui/letterfiguur.gd`, Node2D)
De gouden letter met ogen. `LetterFiguur.maak("baa", hoog)`; het midden van de letter ligt op (0, 0). `doe("stuiter" | "rek" | "wiebel" | "zwaai")`, `kijk_naar(p)`, `praat`, `lichtjes` (heeft hij zijn lichtje al), `goud` (of nog bleek), `vlak()`, `ruimte(zwaait)` (hoeveel plaats hij nodig heeft met zijn ogen en als hij beweegt: zo blijft hij helemaal in beeld), `await vlieg(naar, s)`.

### Tekenvlak (`ui/tekenvlak.gd`, Control)
```
vraag("baa", "los", "gleuf")           letter, vorm (los begin midden eind), hulp (gleuf pijlen hoofd)
vandaan = <punt op het scherm>         hier komen de lichtjes vandaan: de top van de toren
kent = ["alif"]                        letters die het kind al kent
signal romp_af()                       de romp staat er en er hoort nog een lichtje bij (Stip: "En zijn lichtje?")
signal lichtje_geland(nr)              er landde een lichtje; ook op een verkeerde plek, en nog eens als het zelf naar de goede hupt
klopt() -> bool                        ligt wat er ligt aan de goede kant, en is het niet te veel? Pas dan zegt Stip haar naam, een keer
signal niets()                         in de gleuf liep er geen licht mee: het kind tikte, of begon niet bij de pijl. Het vuurvliegje doet het dan voor
doe_voor()                             er is op Stip getikt: de hulp die anders vanzelf komt, komt nu
signal andere(soort, letter)           soort: bekend (een letter die het kind kent) · later (taa, thaa ...) · zoekt (zo'n letter bestaat niet)
signal raak()                          hij is het; nu wordt hij goud
signal klaar(uit)                      {letter, vorm, hulp (waar het mee lukte), keer (hoeveel pogingen), lijnen (wat het kind tekende)}
await spring(vak)                      de letter springt met een boog naar een vak op het scherm
letter_vak()   verberg_letter()        waar hij nu staat, en weg ermee: er vliegt een kleine vandoor, naar de tas
dekking                                1 tot 0: zo verdwijnt zijn licht rustig. Zet modulate.a er even hoog bij
TekenVlak.plaat("baa_los", hoog, lichtjes) -> ImageTexture     de gouden letter als plaatje
stand()  zet()  vlakken()              voor de proefspeler: hoe het staat, en de volgende haal
```
In de gleuf loopt het licht alleen van de pijl af: tikken is geen schrijven, en wie aan de andere kant begint krijgt geen licht mee. Met de pijlen of uit het hoofd telt de richting niet; daar loopt het goud na afloop van de pijl af door de letter.

`letters.json` heeft als sleutel `<letter>_<vorm>`; `gereedschap/streken/streken.py` maakt hem uit het lettertype van de borden (`letters/Bordletter-Bold.ttf`), dus de gleuf en het bord zijn dezelfde letter.

### Oor (autoload)
```
Oor.laad()                             begint met ophalen, op de achtergrond; het verhaal wacht er nooit op
await Oor.vraag_microfoon() -> bool    vanuit een tik
Oor.kan() -> bool                      is er een microfoon die mag
await Oor.beurt(["naam_baa"], 6.0) -> {"soort", "wie"}
     goed  = een stem die dit zei, of iets wat erop lijkt (wie = welke van de lijst)      stem = wel een stem, niet herkend
     stil  = zoveel tellen niets      geen = er is geen microfoon      weg = afgebroken met Oor.stop()
Oor.nu, signal toestand(naam)          uit laadt klaar luistert geen; het signaal komt ook als kan() verandert      Oor.sterkte   0 tot 1
```
Is het model nog niet geladen, dan telt elke stem als `goed`.

### Brug (autoload) en de pagina
Een kanaal per richting, met een JSON-tekst per bericht: `{"soort": "...", "gegevens": {...}}`. `Brug.stuur("soort", {...})` naar de pagina, `signal Brug.bericht(soort, gegevens)` terug. In de pagina heet het `window.BaabBrug`.
- Alles wat met `oor.` begint is van het oor: `brug.js` geeft het door aan `oor/oor.js`, dat pas geladen wordt als het nodig is: `ontvang(bericht, meld)`, en `meld("oor.uitslag", {...})` gaat terug naar het spel.
- `Brug.uit_adres("oor")` leest `?oor=` uit het adres. `?oor=geen` = er is geen oor. `?oor=nep` = een nagedaan oor: `window.BaabNepOor.zeg("goed" | "stem" | "stil")` beantwoordt de beurt die nu loopt. Verder kent het adres `?film=nee` en `?rust=1`.
- De opslag heeft eigen namen (`baab-...`), want op een GitHub-adres delen spellen hun opslag.

**Terwijl er geladen wordt** staat het wachtvel van `shell.html` ervoor. `web/wachtspel.js` hangt daar letters en lichtjes op om aan te tikken; het wordt los van de rest opgehaald en weet niets van het spel. Is het spel er (`Brug.stuur("staat")`), dan roept de pagina `baabSchil.wachtspelKlaar()` en gaat het vel weg. Zolang de motor rekent kan de pagina niets, ook niet op een tik reageren. Daarom haalt `start.gd` het spel in stukken binnen, met steeds een beeld ertussen: op een toestel dat vier keer zo traag is wacht een tik dan hoogstens een halve tel, behalve als de motor zelf start (1,8 s).

### Stand, voor de proefspeler
`Hoofd.stand()` geeft wat er in beeld is, met `knoppen`: naam -> [x, y, breed, hoog] in pixels van het canvas. Loopt er een verhaal, dan staat er ook `verhaal`: `{"hoofdstuk": 1, "stap": "<naam>", "wacht": {"soort": "tik" | "schrijf" | "roep" | "zelf" | "", "wat": "<ding, letter of woord>"}, "zin": "<de zin die nu klinkt>"}`. De laatste stap heet `klaar`. Bij `tik` staat het ding onder `knoppen` (als `ding:<naam>`); bij `schrijf` staan daar `pen_van` en `pen_naar`: de volgende haal; bij `roep` zegt het nep-oor iets; bij `zelf` is er geen microfoon en krijgt het kind even tijd om het zelf te zeggen: dat gaat vanzelf voorbij.

### Kade (`plekken/kade/`)
`plek.json` zoals elke plek, met de dingen `zwerm torenlamp schildpad sloep paal meeuw poort (poort#dicht, poort#kier, poort#open) poortbord stadsbord kruk pet kist krab`. In `kade.json` staan de punten die het verhaal nodig heeft, in kunstpixels: `toren` (de top en het raam), `borden` (waar de letters horen), `boot` (waar bootjes wachten, varen en liggen) en `zoom` (waar de camera op inzoomt). Bij `sloep` en `paal` is `vak` waar de letter precies over het ding past, en `letter` waar hij daarna zweeft. Bootjes komen uit `beeld/bootjes` (`boot/<lading>#n`, voetpunt op de waterlijn).

De letters op een bord in de plek: `Opschrift.maak(woord, {...})`, met `brom()`, `wakker()`, `dof()` en `lichtjes()` (waar zijn puntjes horen: daar vliegen ze in de film weg). Zo klein valt een woord uit het lettertype soms uit elkaar; teken het dan met de hand in `KLEIN`, zoals `baab`.

### Beeld
`beeld/titel` (`dicht`, `open`: 270 breed, 600 hoog, het belangrijkste tussen rij 120 en 480; `kier#n`, `gloed`, `raam#dicht|nu|open`) · `beeld/kijkje` (`plein`: wat je door de poort ziet) · `beeld/licht` (`deur slagtand vlam`: plaatjes van licht) · `beeld/spul` (`tas/pet tas/verf tas/thee`, `knop/<naam>`, `mic`) · `beeld/dieren` (`konijn muis olifant`) en `beeld/portretten` (`muis`).

## Proeven
`gereedschap/spel/test.sh` draait alles in `spel/tests/`, zonder scherm. `test.sh h1` draait alleen wat h1 in zijn naam heeft.
- `test_h1_stil.gd`, `test_h1_met_stem.gd` en hun broertjes spelen het hele hoofdstukje in de rust-stand: met een stem, stil, zonder microfoon. Dat gaat snel, maar daar valt niet op wat er tussen twee stappen misgaat.
- `test_h1_echt.gd`, `_vinger`, `_bord`, `_slot` en `_draai` spelen in echte tijd, tien keer zo snel, met de stemmen, de film en het wachten, en met een echte vinger op het glas (`echtproef.gd`): van begin tot eind, overal op tikken terwijl Stip praat, twee letters vlak na elkaar, weggaan en terugkomen, en draaien terwijl er iets schuift. Een nieuw hoofdstukje krijgt allebei.
- `python3 gereedschap/spel/stukmaken.py` kijkt of de proeven nog bijten: het maakt in een kopie steeds een ding stuk, en dan hoort er een proef rood te worden. Doe dat als je aan de regie of aan de proeven zat, en zet elke fout die je herstelt erbij.
- `node gereedschap/spel/speel.mjs` speelt een bouw, of de echte site, in een browser zonder scherm, met een vinger. `--oor geen`, `--zwijg` en `--mis` zijn andere kinderen; `--foto <map>` maakt van elke stap een foto. Bekijk die ook echt. Met `--oor echt` roept het kind hoorbaar (`mond.mjs`) en luistert het echte oor. Met `--wachtspel` speelt het eerst het spelletje op het wachtvel; zet er `--net 1` (MB per tel) en `--traag 4` bij, dan duurt het laden zoals op een gewone telefoon.
- `andere-browser.mjs --in firefox` of `--in webkit` speelt hetzelfde in een andere browser. WebKit is de motor van Safari, dus van elke iPhone en iPad: doe dat voor elke uitgave, met `--oor echt`.
- `maten.mjs` zet een scherm op alle maten naast elkaar, en `bezoek.mjs` kijkt of het spel terugkomt zonder internet.
