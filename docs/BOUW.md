# Hoe het spel in elkaar zit

Voor wie eraan bouwt. Wat het spel doet staat in `VERHAAL.md` en `ONTWERP.md`; hier staat welk stuk code wat doet, en wat stukken van elkaar mogen verwachten. Verandert een afspraak, verander dan eerst dit bestand.

## Regels voor de code
- Godot 4.7.2, GDScript, in de browser. Nederlandse namen, korte bestanden, bovenaan `SPDX-License-Identifier: GPL-3.0-or-later` en een paar regels uitleg met een voorbeeld. Geen paden, namen van mensen of machines.
- Alleen klassen die in de kleine Godot zitten: `gereedschap/godot/weg.txt` zegt wat er **niet** is (onder andere RegEx, AnimationPlayer, deeltjes, RichTextLabel, mp3). `bouw.sh` controleert het.
- Maten in eenheden: een telefoon is 360 breed en minstens 640 hoog, een staande tablet 480 tot 600 breed. Reken met `size` en `veilig()`, nooit met een vaste breedte. Alles waar je op tikt is minstens 48 bij 48.
- Het beeld van een plek is 270 bij 360 kunstpixels; 1 kunstpixel is 4/3 eenheid op een telefoon (`PixelVak.PX`).
- `Hoofd.rust` = zonder bewegen en wachten (proeven). Alles moet dan ook werken, en meteen klaar zijn.
- Geen Arabische tekens in namen van bestanden, sleutels of zinnen: `baa`, `alif`, `baab`. De namen komen uit `arabisch.py`.
- Nooit een kruis, nooit rood, nooit "fout", geen klok, geen punten. Geen stem of tekst zegt ooit links of rechts.

## Wie doet wat

| stuk | bestanden | wat |
|---|---|---|
| hoofd | `hoofd.gd`, `kern/staat.gd`, `kern/regie.gd`, `verhaal/`, `schermen/`, `ui/paneel.gd` | schermen wisselen, bewaren, het verhaal spelen, wat er onderin staat |
| wereld | `schermen/wereld/`, `kern/platen.gd`, `los/` | rondlopen en dingen aantikken; geleend van Leesspel, zo weinig mogelijk veranderen. `los/` zijn kleine plaatsvervangers voor wat Leesspel daar verder nog heeft |
| schrift | `kern/schrift.gd`, `kern/woorden.gd`, `kern/woorden.json`, `ui/bord.gd`, `ui/letterfiguur.gd`, `letters/`, `gereedschap/woorden/`, `gereedschap/letters/` | Arabische woorden tekenen, letter voor letter oplichten, lichtjes los, hokjes; letters met ogen |
| schrijven | `kern/schrijver.gd`, `kern/letters.json`, `ui/tekenvlak.gd`, `ui/tekenlicht.gd`, `gereedschap/streken/` | een letter schrijven met je vinger, en het oordeel |
| kade | `plekken/kade/`, `beeld/bootjes.*`, `ui/bootje.gd`, `ui/opschrift.gd`, `gereedschap/kunst/plekken/kade/` | de plek van hoofdstukje 1, de bootjes, en de letters op borden die in de plek hangen |
| beeld | `beeld/titel.*`, `beeld/kijkje.*`, `beeld/licht.*`, `beeld/spul.*`, `web/icoon*` | het beginscherm, wat je door de poort ziet, het plaatje van licht, spullen en knopjes |
| geluid | `kern/geluid.gd`, `geluid/` | geluidjes, de zee, en stemmen afspelen |
| stemmen | `stem/nl/`, `stem/ar/`, `gereedschap/stem/` | de opnames |
| oor | `kern/oor.gd`, `../oor/` | luisteren |
| pagina | `web/`, `kern/brug.gd`, `gereedschap/spel/` | de webpagina eromheen, bouwen, en de proefspeler |

Proeven staan in `spel/tests/test_<stuk>.gd` en draaien met `gereedschap/spel/test.sh [stuk]`.

## Afspraken

### Woorden (`kern/woorden.json`, gemaakt door `gereedschap/woorden/spel.py`)
```
letters.<id>:  ar, naam (uit arabisch.py), hokje (de klank in gewone letters), puntjes (0 tot 3), waar ("onder", "boven", "")
woorden.<id>:  ar, teken (met het verbindingsstreepje ertussen; zo wordt het getekend), latijn, nl, leesbaar (mag een kind het lezen; false = alleen doffe letters),
               zegt (naam van de opname van het hele woord), plaatje (naam van het plaatje van licht in beeld/licht)
               letters: [{wie, vorm (los begin midden eind), van, tot}]      van en tot = welke tekens van `teken` bij deze letter horen, met zijn klinkerteken en streepje
               hokjes:  [{tekst, letters: [nummers], klank (naam van de opname), dik}]
```
Een woord-id is zijn latijn (`baab`). Alles komt uit `arabisch.py` en de woordenbank; het script stopt bij een letter, teken of woord dat er nog niet mag zijn.

### Geluid (autoload)
```
Geluid.speel("plons", db)   Geluid.toon("tinkel", halve_tonen, db)   Geluid.stap()   Geluid.sfeer("zee")   Geluid.bestaat(naam)
Geluid.stem(id) -> bool     speelt res://stem/<id>.ogg; id = "nl/<zin-id>" of "ar/<klank>". Er klinkt er hoogstens een. Is de opname er niet: false,
                            en `stem_klaar` komt toch, na ongeveer zo lang als het zou duren
signal stem_klaar(id)       Geluid.stem_duur()   Geluid.praat()   Geluid.zwijg()
Geluid.demp(ja)             het oor luistert: alles wordt stil, en komt daarna terug. Een stem gaat voor: die is dan toch te horen, en het oor gaat zolang dicht
```
Breekt een stem een andere af, dan komt `stem_klaar` ook van die eerste: vergelijk het id. Een geluid dat er niet is blijft stil; `gereedschap/spel/namen.py` vindt ze.
Namen van Arabische opnames: `naam_<letter>` (kort, met een hikje), `klank_<letter>` (b, aa), `stuk_<latijn>` (open en lang: baa), `woord_<latijn>`.

### Zinnen (`verhaal/zinnen.json`)
```
<id>: {"wie": "stip", "tekst": "Hij zegt: b.", "gevoel": "blij"}     wat er in de ballon staat; ook wat de stem zegt (nl/<id>), tenzij:
      "zeg": "Hij zegt..."                                       de stem zegt iets anders dan de ballon
      "voor": "woord_baab"   "na": "klank_baa"                   een Arabische opname ervoor of erna. Een Nederlandse stem zegt nooit een Arabische klank
      "vanaf": 2                                                 pas nodig vanaf dit hoofdstukje
```
`gereedschap/verhaal/zinnen.py` toetst lengte, verboden woorden, en of elke zin ook in `VERHAAL.md` staat.

### Bord (`ui/bord.gd`, Control)
```
zet("baab", ["dof", "dof", "dof"])     standen per letter: dof (zonder lichtje) · goud (met lichtje) · gat (leeg, hier komt een letter) · weg (niets)
zet_letter(i, stand, meteen)           wisselt met een klein sprongetje; `meteen` zonder
vak(i) -> Rect2                        waar letter i staat, op het scherm: daar springt een geschreven letter heen
lichtje_plek(i) -> Array[Vector2]      waar zijn lichtjes horen, op het scherm
wijs_letter(i)  wijs_stuk(k)  wijs_niets()     laat een letter of een stukje oplichten, met zijn hokje
await lees_voor(["namen", "stukjes", "woord"]) -> bool     leest voor met geluid en licht; false = afgebroken met stop_voorlezen()
zet_hokje(k, sterkte)                  1 = vol · 0,5 = licht en klein · 0 = een klein rondje (een tik en het is er weer even)
ondertitel = "hokjes" | "regel" | "geen"      tikbaar = true      toon_plaatje("deur")
signal wijst(x)                        hier hoort Stip onder te staan (x op het scherm)
signal zegt(latijn)                    nu klinkt het hele woord: het staat zolang in de ballon van Stip. "" = klaar
signal praat(ja)                       het bord zegt iets: dan is het oor dicht
signal getikt(soort, nr)
```
Een tik op het woord of een letter handelt het bord zelf af, zoals `ONTWERP.md` hoofdstuk 7 het zegt. Letters worden minstens 72 groot getekend.

### Letterfiguur (`ui/letterfiguur.gd`, Node2D)
De gouden letter met ogen. `LetterFiguur.maak("baa", hoog)`; het midden van de letter ligt op (0, 0). `doe("stuiter" | "rek" | "wiebel" | "zwaai")`, `kijk_naar(p)`, `praat`, `lichtjes` (heeft hij zijn lichtje al), `goud` (of nog bleek), `vlak()`, `await vlieg(naar, s)`.

### Tekenvlak (`ui/tekenvlak.gd`, Control)
```
vraag("baa", "los", "gleuf")           letter, vorm (los begin midden eind), hulp (gleuf pijlen hoofd)
vandaan = <punt op het scherm>         hier komen de lichtjes vandaan: de top van de toren
kent = ["alif"]                        letters die het kind al kent
signal romp_af()                       de romp staat er en er hoort nog een lichtje bij (Stip: "En zijn lichtje?")
signal lichtje_geland(nr)              er landde een lichtje; ook op een verkeerde plek, en nog eens als het zelf naar de goede hupt
klopt() -> bool                        ligt wat er ligt aan de goede kant, en is het niet te veel? Pas dan zegt Stip haar naam, een keer
doe_voor()                             er is op Stip getikt: de hulp die anders vanzelf komt, komt nu
signal andere(soort, letter)           soort: bekend (een letter die het kind kent) · later (taa, thaa ...) · zoekt (zo'n letter bestaat niet)
signal raak()                          hij is het; nu wordt hij goud
signal klaar(uit)                      {letter, vorm, hulp (waar het mee lukte), keer (hoeveel pogingen), lijnen (wat het kind tekende)}
await spring(vak)                      de letter springt met een boog naar een vak op het scherm
TekenVlak.plaat("baa_los", hoog, lichtjes) -> ImageTexture     de gouden letter als plaatje
stand()  zet()  vlakken()              voor de proefspeler: hoe het staat, en de volgende haal
```
`letters.json` heeft als sleutel `<letter>_<vorm>`; `gereedschap/streken/streken.py` maakt hem uit het lettertype van de borden (`letters/Bordletter-Bold.ttf`), dus de gleuf en het bord zijn dezelfde letter.

### Oor (autoload)
```
Oor.laad()                             begint met ophalen, op de achtergrond; het verhaal wacht er nooit op
await Oor.vraag_microfoon() -> bool    vanuit een tik
Oor.kan() -> bool                      is er een microfoon die mag
await Oor.beurt(["naam_baa"], 6.0) -> {"soort", "wie"}
     goed  = een stem die dit zei, of iets wat erop lijkt (wie = welke van de lijst)      stem = wel een stem, niet herkend
     stil  = zoveel tellen niets      geen = er is geen microfoon      weg = afgebroken met Oor.stop()
Oor.nu, signal toestand(naam)          uit laadt klaar luistert geen      Oor.sterkte   0 tot 1
```
Is het model nog niet geladen, dan telt elke stem als `goed`. In een proef: `?oor=nep` (de proefspeler zegt wat er klonk) en `?oor=geen`.

### Brug (autoload) en de pagina
Een kanaal per richting, met een JSON-tekst per bericht: `{"soort": "...", "gegevens": {...}}`. `Brug.stuur("soort", {...})` naar de pagina, `signal Brug.bericht(soort, gegevens)` terug. In de pagina heet het `window.BaabBrug`.
- Alles wat met `oor.` begint is van het oor: `brug.js` geeft het door aan `oor/oor.js`, dat pas geladen wordt als het nodig is: `ontvang(bericht, meld)`, en `meld("oor.uitslag", {...})` gaat terug naar het spel.
- `Brug.uit_adres("oor")` leest `?oor=` uit het adres. Bij `?oor=nep` zet het oor `window.BaabNepOor` neer: `zeg("goed" | "stem" | "stil")` beantwoordt de beurt die nu loopt.
- De opslag heeft eigen namen (`baab-...`), want op een GitHub-adres delen spellen hun opslag.

### Stand, voor de proefspeler
`Hoofd.stand()` geeft wat er in beeld is, met `knoppen`: naam -> [x, y, breed, hoog] in pixels van het canvas. Loopt er een verhaal, dan staat er ook `verhaal`: `{"hoofdstuk": 1, "stap": "<naam>", "wacht": {"soort": "tik" | "schrijf" | "roep" | "", "wat": "<ding, letter of woord>"}, "zin": "<de zin die nu klinkt>"}`. De laatste stap heet `klaar`. Bij `tik` staat het ding onder `knoppen`; bij `schrijf` staan daar `pen_van` en `pen_naar`: de volgende haal; bij `roep` zegt het nep-oor iets.

### Kade (`plekken/kade/`)
`plek.json` zoals elke plek, met de dingen `zwerm torenlamp schildpad sloep paal meeuw poort (poort#dicht, poort#open) poortbord stadsbord kruk pet kist krab`, en `kade.json` met de punten die het verhaal nodig heeft (kunstpixels): de top en het raam van de toren, waar de letters op de borden horen, waar bootjes wachten en liggen, waar de letter boven de sloep en de paal zweeft, en waar de camera op inzoomt. Bootjes komen uit `beeld/bootjes` (`boot/<lading>#n`, voetpunt op de waterlijn).

### Beeld
`beeld/titel` (`dicht`, `open`: 270 breed, 600 hoog, het belangrijkste tussen rij 120 en 480) · `beeld/kijkje` (`plein`: wat je door de poort ziet) · `beeld/licht` (`deur`: een plaatje van licht) · `beeld/spul` (`tas/pet tas/verf tas/thee`, `knop/<naam>`).
