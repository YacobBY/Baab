# Hoe het spel in elkaar zit

Voor wie eraan bouwt. Wat het spel doet staat in `VERHAAL.md` en `ONTWERP.md`; hier staat welk stuk code wat doet, en wat stukken van elkaar mogen verwachten. Bovenaan elk bestand staat hoe je het gebruikt, met een voorbeeld; hier staat alleen wat een ander stuk ervan moet weten. Verandert een afspraak, verander dan eerst dit bestand.

## Regels voor de code
- Godot 4.7.2, GDScript, in de browser. Nederlandse namen, korte bestanden, bovenaan `SPDX-License-Identifier: GPL-3.0-or-later` en een paar regels uitleg met een voorbeeld. Geen paden, namen van mensen of machines.
- Alleen klassen die in de kleine Godot zitten: `gereedschap/godot/weg.txt` zegt wat er **niet** is (onder andere RegEx, AnimationPlayer, deeltjes, RichTextLabel, mp3). `bouw.sh` controleert het. Het maakt een debug-bouw als je niets zegt; speel die, want een gewone bouw zwijgt over fouten.
- Maten in eenheden: een telefoon is 360 breed en minstens 640 hoog, een staande tablet 480 tot 600 breed. Op een computer en een liggende tablet is het spel een staande kolom met diezelfde maten. Reken met `size` en `veilig()`, nooit met een vaste breedte. Alles waar je op tikt is minstens 48 bij 48.
- Het beeld van een plek is 270 bij 360 kunstpixels; 1 kunstpixel is 4/3 eenheid op een telefoon (`PixelVak.PX`). Op een lange telefoon komt er lucht boven, hoogstens 120 kunstpixels: reken dus nooit met 480 eenheden voor de plek, maar met `r.wereld.op_scherm(punt)` en `r.paneel.position.y` ("De ruimte op het scherm").
- `Hoofd.rust` = zonder bewegen en wachten (proeven). Alles moet dan ook werken, en meteen klaar zijn.
- Geen Arabische tekens in namen van bestanden, sleutels of zinnen: `baa`, `alif`, `baab`. De namen komen uit `arabisch.py`.
- Nooit een kruis, nooit rood, nooit "fout", geen klok, geen punten. Geen stem of tekst zegt ooit links of rechts.

## Wie doet wat

| stuk | bestanden | wat |
|---|---|---|
| hoofd | `start.gd`, `hoofd.gd`, `kern/scherm.gd`, `kern/staat.gd`, `schermen/titel/`, `schermen/ouder/`, `schermen/kijkje/`, `ui/stijl.gd`, `ui/pixelvak.gd` | schermen wisselen en bewaren; het beginscherm, "Voor grote mensen" en het slot van hoofdstukje 1; hoe knoppen, vakken en letters eruitzien |
| verhaal | `verhaal/`, `kern/zinnen.gd`, `gereedschap/verhaal/` | per hoofdstukje een script met wat er na elkaar gebeurt, de film, en alle zinnen met wie ze zegt |
| regie | `kern/regie.gd`, en in `kern/regie/`: `reis.gd` rondlopen en onthouden, `wachten.gd` waar het verhaal op wacht, `haven.gd` de bootjes, `slot.gd` het einde, `praten.gd`, `roepen.gd`, `bordwerk.gd` alles wat het kind schrijft | hoe elk ding gaat; een hoofdstukje gebruikt alles via `r` |
| onderin | `ui/paneel.gd`, `ui/ballon.gd`, `ui/portret.gd`, `ui/stipje.gd`, `ui/glinster.gd`, `ui/plank.gd` | de balk met de tas en de ballon, ingedeeld naar hoeveel plaats er is; wie er praat; en Stip van dichtbij op haar plank onder een bord |
| wereld | `schermen/wereld/`, `schermen/slapers/`, `kern/platen.gd`, `kern/hup.gd`, `los/` | rondlopen en dingen aantikken; geleend van Leesspel, zo weinig mogelijk veranderen. `slapers/` is wat een slapend dier op en boven zijn kop heeft, en `los/` zijn kleine plaatsvervangers voor wat Leesspel daar verder nog heeft |
| schrift | `kern/schrift.gd`, `kern/woorden.gd`, `kern/woorden.json`, `ui/bord.gd`, `ui/letterfiguur.gd`, `ui/opschrift.gd`, `letters/`, `gereedschap/woorden/`, `gereedschap/letters/` | Arabische woorden tekenen, letter voor letter oplichten, lichtjes los, hokjes; letters met ogen; en de letters op een bord dat in een plek hangt |
| schrijven | `kern/schrijver.gd`, `kern/letters.json`, `kern/streken.gd`, `ui/tekenvlak.gd` met zijn shaders `ui/tekenvlak*.gdshader`, `ui/tekenlicht.gd`, `ui/tekengrond.gd`, `ui/tekenbord.gd`, `ui/toeter.gd`, `ui/eigenbord.gd`, `gereedschap/streken/` | een letter schrijven met je vinger en het oordeel; een heel bord onder de hand, de toeter, en je eigen bord met de kwast |
| plekken | `plekken/`: `kade`, `plein`, `werkplaats` en `dak`, elk met zijn bron in `gereedschap/kunst/plekken/`; `ui/bootje.gd` | waar het verhaal speelt, en de zeilbootjes. In `dak/` staan ook `stadslichtjes.gd` (de lichtjes in de stad), `lantaarn.gd` (bootjes heel ver weg in de nacht) en `kijkgat.gd` (wie achter een rand vandaan komt) |
| beeld | `beeld/`, `web/icoon-192.png`, `web/icoon-512.png`, `web/wacht.png`, `gereedschap/kunst/` | het beginscherm, wat je door de poort ziet, de plaatjes van licht, spullen, knopjes, bootjes, en de dieren |
| geluid | `kern/geluid.gd`, `geluid/`, `gereedschap/geluid/` | geluidjes, de lagen die rondlopen (de zee, de nacht), en stemmen afspelen |
| stemmen | `stem/nl/`, `stem/ar/`, `gereedschap/stem/` | de opnames: het Nederlands van de dieren, en het Arabisch (`gereedschap/stem/arabisch/`) |
| oor | `kern/oor.gd`, `../oor/` | luisteren (`oor/LEESMIJ.md`) |
| pagina | `web/`, `kern/brug.gd`, `kern/straks.gd` | de webpagina eromheen: `shell.html` laadt het spel, `brug.js` praat ermee, `straks.js` haalt het tweede pakket op (hoofdstukje 2 en verder), `toestel.js` (geluid op een iPhone, terugknop, volledig scherm), `opslag.js`, `waker.js` en `sw.js` (bewaren, spelen zonder internet, een nieuwe versie), en `wachtspel.js` met `wachtletters.js` en `wachtnamen.js` (het spelletje terwijl er geladen wordt) |
| bouwen en proeven | `gereedschap/godot/`, `gereedschap/spel/`, `tests/` | de kleine Godot, de webversie maken en in twee pakketten splitsen (`splits.py`), de proeven en de proefspeler, en `zet-online.sh`: een nieuwe uitgave op de site. Wanneer dat mag staat in `AGENTS.md`, "Veilig" |

## Afspraken

### Een hoofdstukje, en de regie (`verhaal/hoofdstuk<nr>.gd`, `kern/regie.gd`)
Een hoofdstukje is een script met `func speel(r: Regie)`: wat er na elkaar gebeurt. De regie weet hoe elk ding gaat.
```
await r.begin("kade", {...}, klaarzet)     naar de plek. klaarzet() zet neer wat er al moet staan, terwijl het doek nog dicht is. De punten van een plek staan in plekken/<plek>/<plek>.json
r.stap("paal")                             waar het verhaal nu is; de proefspeler leest dit
await r.zeg(["id", "id"])                  een of meer zinnen; verder als de stem klaar is.  zeg_nu = over de vorige zin heen   tussendoor = zodra er plaats is, bij een tik op iets leuks
                                           Na elke zin, en na elke letter die iets zegt, zit een adem. zeg_nu laat een letter altijd uitpraten, en van een zin het laatste woord
await r.tik("paal", [hint, hint], vraag)   wacht op een tik op dit ding, of op een van een lijst (het eerste gloeit). Blijft het stil, dan komen de hints vanzelf.
                                           vraag = de zin die Stip nog eens zegt als ze het aanwijst
await r.verschijn("baa", "sloep")          het ding wordt de letter met ogen (r.figuur)   await naar_het_vlak()   weg_met_figuur()
await r.nazeggen("baa")   meeroepen("baa") het kind hoorde hem net, of schreef hem net: elke stem telt, en er komt nooit een tekenvlak
await r.klank("naam_baa") -> bool          een letter zegt iets, en het staat zolang in de ballon; false = er kwam iets tussen   naam_en_klank("baa") = "baa. b."
await r.schrijf("baa", "los", "gleuf", [zinnen])      het tekenvlak, tot de letter er staat. Daarna thuis("baa") (een speldje op de tas) of spring_in_het_bord(i)
await r.lees("baab", voorgedaan) -> String "goed" (het oor hoorde het woord), "stem" (het hoorde iets) of "hand". Het bord komt met toon_bord(woord, standen), en gaat met sluit_bord()
r.lees_bord("ranaa")                       voor r.grapjes: een bord in de plek dat licht geeft komt bij een tik naar je toe en leest zichzelf voor. Het verhaal blijft gewoon wachten
r.les() -> bool                            er staat een letter met ogen, een tekenvlak of een bord in beeld: Stip zegt dan niets bij een tik ergens anders
r.grapjes = {"kruk": [zinnen]}             en dit zegt ze anders bij een tik (of een Callable)
r.af("baa")   r.gebleven() -> String       dit stuk is af: wie nu weggaat gaat straks hier verder. "" = van voren af aan; r.is_af("baa") en r.van_voren() vragen het
r.hoor("plons")                            een geluidje bij het verhaal; is het gestopt, dan niets meer
r.klaar()                                  het hoofdstukje is uit, en bewaard. Alleen hoofdstukje 1 doet dat zelf, met de blik door de poort erna; de andere eindigen met r.slot()
```
En de kleine dingen, voor hoe het eruitziet:
```
await r.pauze(0.4)   await r.tot(func() -> bool: return ..., 8.0) -> bool      even wachten, of tot iets waar is; false = het duurde te lang, of het verhaal stopte
r.op_plek()   r.bezig()                    is de plek er nog (na elke await); en gebeurt er net iets waar je niet doorheen moet
r.zoom("nest")   r.zoom("")                van dichtbij, en weer gewoon. In <plek>.json staat `zoom`: [x, keer, zoveel kunstpixels boven uit beeld op een tablet, en op een telefoon]
r.kijk_naar("poort")   r.kijk_naar_ons()   jij en Stip kijken ernaar en Stip wijst; en dan weer naar het kind
await r.loop("maatje", "stip_nest")        jij of Stip loopt naar een staplek
r.grapje("ketel")   r.geen_grapje("raam")  het grapje van een ding, nu; en dit ding doet er geen meer (zet dat in de functie van de plek)
await r.toon("krab", [{"beeld": "krab#loopt0", "schuif": [-13, 1], "ms": 85}, {"geluid": "plop"}])      een ding speelt een filmpje, beeldje voor beeldje
r.brom()   r.wakker("fornuis")             de slapende letters op de borden van deze plek brommen; en alle letters op dit bord zijn wakker
```
Haal een dier na `r.zet(...)` opnieuw op met `r.wereld.dier("rana")`: er staat dan een nieuw beeld.

Daarnaast heeft het `static func vooruit() -> Array[Callable]`: wat er straks in beeld komt, in stukjes van een beeld. `Hoofd.laad_vooruit` zet die klaar, achter wat er te zien is: terwijl het spel nog laadt, en tijdens het slot van het vorige hoofdstukje. Zo blijft het beeld er later niet op hangen. Zet iets klaar in de maat die het straks krijgt (`Regie.maten`), anders helpt het niet. Hoofdstukje 1 zegt met `EERST_KLAAR` hoeveel stukken er voor het beginscherm klaar moeten staan (wat er meteen achter de deur ligt); de andere komen als het kind al naar de deur kijkt. Een stuk krijgt de `Control` waar het zolang in hangt, en verandert niets aan wat het spel onthoudt. Voor plekken en dieren is er `Reis.vooruit(["werkplaats", "plein"], ["baba", "rana"])`.

Gaat het kind weg, dan is `r.gestopt` waar en houdt elke `await r. ...` meteen op. Raak je daarna zelf nog iets aan (een bootje, het bord), kijk er dan eerst naar.

### Een hoofdstukje met meer plekken (`kern/regie/reis.gd`, `wachten.gd`, `haven.gd`, `slot.gd`)
Het kind loopt zelf heen en weer zolang het verhaal ergens op wacht; terwijl er iets gebeurt blijft het beeld waar het is. Bij een uitgang die open is hangt een pijl. Een klein hoofdstukje dat dit allemaal gebruikt staat in `spel/tests/nep/hoofdstuk2.gd`: lees dat eerst, en dan `verhaal/hoofdstuk3.gd`, waar het in het echt gebeurt.
```
r.plekken = {"plein": _plein, "kade": _kade}      per plek een functie die klaarlegt wat het script daar nodig heeft (r.grapjes, r.opschrift, r.zet_bootje), elke keer als het kind er
                                                  binnenkomt, terwijl het doek nog dicht is. Een uitgang naar een van deze plekken is open
r.sluit("werkplaats", "dicht...")   r.open(...)   ... behalve als je hem sluit. Een tik erop geeft die zin
if r.van_voren(): r.zet("nabil", "plein/nabil_deur", {"houding": "achter_om"})      zet hoe het begint een keer neer, voor r.begin
await r.begin("plein")                            hier begint het; wie halverwege wegging komt terug waar hij was

await r.taken([                                   het verhaal wacht tot dit allemaal af is, in welke volgorde en op welke plek dan ook. Elk stuk is daarna r.af, en bewaard
    r.taak("ketel", "werkplaats", "tik:ketel", _ketel, ["hint_bij_het_fornuis", "hint_iets_dat_rammelt"]),
    r.taak("water", "plein", "tik:fontein", _water, ["hint_bij_de_fontein"]).na("ketel"),
    r.taak("lucifers", "kade", "vanzelf", _lucifers, ["hint_bootjes_op_zee"]),
    r.taak("thee", "werkplaats", "dier:baba", _thee, ["hint_bij_baba"]).na(["water", "lucifers"])])
          hoe hij begint: tik:<ding> · dier:<wie> · geef:<ding>><wie> (dan zit dat in de tas) · bootje:<letter> · vanzelf (zodra het kind er is). Alles over .na .zegt .gloeit
          .hoeft_niet .tenzij .brengt .los en .anders_vanzelf staat bovenin wachten.gd
await r.naar("kade")                              het verhaal brengt jou en Stip er zelf heen

r.zet("nabil", "nabil_opzij")   r.zet("nabil", "kade/nabil_kruk", {"plaat": "nabil@kruk"})      een dier hier, of op een andere plek. r.zet("nabil", "", {"plaat": "nabil"}) = alleen een ander vel
await r.loopt("nabil", "kade")                    naar een staplek; heet een uitgang zo, dan het beeld uit      r.weg("nabil")      r.houding("rana", "zit")
r.beeld("plein/deur", "deur#open")   r.toon_ding("ketel", false)      een ding, hier of ergens anders
await r.krijg("kwast", "baba")   await r.geef("pet", "nabil")   r.ruil("ketel", "ketel_vol")      in de tas, eruit, en iets wat in de tas verandert. Van en naar: een dier, een ding of een punt
r.zet_bootje("noen", "lucifers", 0, false)   await r.uitladen(await r.vaart_binnen("noen", 0))      een bootje op zee, of aan de kade als het al binnen was; false = zonder doek. En zijn lading in de tas
r.avond = true                                    het is nacht, op elke plek
await r.slot()                                    het einde, op de plek zelf: het wordt rustig, de letters zwaaien boven de dieren, en dan "verder" en "nog eens"
```
- **Wat de reis onthoudt:** alles wat je met `r.zet`, `r.weg`, `r.loopt`, `r.houding`, `r.beeld`, `r.gewoon`, `r.toon_ding`, `r.sluit`, `r.open` en `r.vaart_binnen` deed. Komt het kind terug, dan staat het weer zo; ook volgende week. Wat je rechtstreeks met `r.wereld` of met `r.toon` doet niet.
- **Tussen twee taken is er niets groot in beeld.** Laat een taak een bord, een tekenvlak of een letter met ogen staan, dan is dat weg voor de volgende begint. Moet het bord nog ergens heen (het bord van Nabil, in hoofdstukje 5), doe dat dan nog in dezelfde taak, na `r.af(<naam>)`.
- **Een taak is alles of niets.** Gaat het kind er middenin uit het spel, dan begint hij opnieuw, met de tas en de plek van toen. Maak een lange taak dus liever twee: na elke taak kan een kind stoppen. Wil je eerder bewaren, zeg dan zelf `r.af(<naam van de taak>)`.
- **Weglopen.** In een taak kan het kind alleen weg als die op een `r.tik` wacht. Tikt het op een uitgang terwijl er iets gebeurt, dan loopt je dier er vast heen, en gaat het erdoor zodra het verhaal weer wacht (hoogstens vijf tellen later). Uit een losse taak (`.los()`) mag het altijd weg: dan is `r.gestopt` heel even waar.
- **Hints** weten waar het kind is: eerst op welke plek het moet zijn (`waar_zin` in `reis.gd`; zet die zin er niet zelf bij), dan die van de taak, en dan wijst Stip het ding aan, of de uitgang erheen, en zegt ze haar vraag (`.zegt`) nog eens, of anders haar laatste hint. Ze gaan over wat er op deze plek te doen is, en anders over de eerste taak van de lijst.
- **Zeg meteen waar het verder kan** als er iets af is, of als iemand zegt wat er nog mist: `r.af("ketel")`, en dan `await r.zeg(r.wachten.wijs_verder())`. Dat is de eerste hint van wat er nu te doen is, dus het klopt in elke volgorde. Blijft het kind daarna stil, dan komt de volgende trede.
- **Een lang stuk praten breek je** met iets kleins dat bij het verhaal past: het raam waar iemand op klopt, de kwast die Baba je voorhoudt. Dat is een gewone tik, met `.anders_vanzelf()`: doet het kind niets, ook niet na alle hints, dan gebeurt het vanzelf, en mist het niets. De proeven `_echt` tellen hoe lang een kind alleen maar kijkt.
- **Klopt het script niet** (een taak wacht op iets dat nooit komt, een staplek bestaat niet, het kind kan ergens niet komen, een stuk blijft steken), dan staat er een fout in de console, en komt een kind er toch uit.
- **`r.grapjes`** werkt ook voor een dier, en is per plek: zet het in de functie van die plek.
- **Een plek om heen te lopen** heeft in `uitgangen` bij elke uitgang `naar` staan, en op die andere plek een uitgang terug: bij de `loop` daarvan kom je binnen. Een ding dat midden in het vlak van een uitgang staat (een deur) hoort bij die uitgang. Geef Stip een plekje `stip_<uitgang>`, waar ze wijst zonder iets te bedekken; anders gaat ze ernaast staan. `test_reis_kaart.gd` en `test_reis_slot.gd` lopen vanzelf langs elke plek die er is.
- **`r.kade`** zijn de punten van de plek waar het kind nu is; `r.punten` is hetzelfde.

**Voor elk hoofdstukje, met een of met meer plekken:**
- **Een nieuw hoofdstukje** vraagt: het script (dan gaat zijn raampje op het beginscherm vanzelf open), zijn borden in de tabel bovenin `gereedschap/woorden/spel.py`, zijn zinnen, wie er praat in `figuren` in `ui/portret.gd`, de proeven onderaan, en een plek met `<plek>.json` en met wat er op een lange telefoon boven te zien is (`bouw_boven()` in `plek.gd`). Zet in `gereedschap/kunst/plekken/<plek>/plek.gd` bij `staan` voor elk ding dat Stip aanwijst een plekje `stip_<ding>`, waar ze niets bedekt (daar blijft ze staan, ook als er vlakbij iemand staat; ergens anders doet ze dan een stap opzij), en bak de plek opnieuw; `plek.json` zelf verander je nooit met de hand.
- **Vast op verhaal 1 staan nog:** de vijf raampjes (`HOOFDSTUKKEN` in `titel.gd`), wat er aan het begin van elk hoofdstukje al is (`BEGIN` in `staat.gd`), en `kijkje.gd`: dat is alleen het slot van hoofdstukje 1.
- Elke letter die op een bord gevraagd wordt heeft een zin nodig: `hoi_<letter>_kijken` en `bord_wacht_op_<letter>`.

### Praten en roepen (`kern/regie/praten.gd`, `kern/regie/roepen.gd`)
Een hoofdstukje gebruikt alles hiervan via `r`; bovenaan die twee bestanden staat hoe het precies gaat.
```
await r.zeg("nabil_kan_niet_weg")            wie er praat staat in zinnen.json. Baba, Rana en Nabil: het dier op de plek kijkt naar jou en zijn mond gaat, met zijn portret naast de
                                             ballon. Staat het met zijn rug naar ons (`achter_om`, `leest`), dan kijkt het om zolang het praat of groet. Doet het iets anders (het zit, het
                                             wijst), dan blijft het dat doen, en wipt het een beetje
r.laat_praten("baba", f)                     hij staat niet op de plek maar is wel te zien (in zijn raam): f(ja) beweegt daar zijn mond. Zonder f houdt dat op
await r.groet("nabil", "marhaban")           hij zwaait, buigt of springt, en in de ballon staat hoe je het zegt. Opname: ar/groet_<id>_<wie>, anders ar/groet_<id>; is er geen, dan is het 1,5 s stil.
                                             "rana@weg" = je hoort haar, maar er staat nog niemand naast de ballon
await r.fluister("naar", "fornuis")          een ding of een dier zegt een leeswoord zacht in stukjes: "naa… r". Vanaf dan doet het dat bij elke tik, ook tijdens het schrijven
await r.roepen("raa", bij) -> String         zelf een letter herkennen, met de hele ladder: "goed", "stem" of "hand". Daarna roept de letter zichzelf. `bij` = een Control of Rect2 waar hij te zien
                                             is: dat blijft vrij als het tekenvlak komt, en de geschreven letter springt erheen. Zonder `bij` wordt zijn speldje op de tas groot, zoals bij wek()
await r.wek(["baa", "alif"])                 een rijtje: het speldje wordt groot, het kind roept, en die letters op alle opschriften van deze plek worden goud, met een lichtje van `toren.top` in de
                                             json van de plek (binnen: uit het ding `raam`). wek(["noen"], true) = het kind schreef hem net; het tekenvlak mag nog openstaan
await r.maak_wakker("raa")                   hetzelfde zonder roepen
await r.roep_bootjes(["alif", "raa"]) -> String      welk bootje er komt. De eerste is die het verhaal nodig heeft. Zoomt zelf in op `zoom.zee`. Vraag daarna de rest: dat hoort bij hetzelfde rijtje.
                                             Neerzetten en binnen laten varen doet de haven (`kern/regie/haven.gd`)
```
- Een groet en een fluistering zijn ook gewoon zinnen: `r.zeg(["groet:nabil:marhaban", "hallo_nabil"])`, `r.tussendoor(["fluister:naar:fornuis"])`.
- **Wat er van het kind gevraagd wordt** (`r.gevraagd`, de laatste zin van het verhaal) blijft in de ballon staan zolang het oor open is, ook als een ander dan Stip het vroeg en ook als er daarna nog iemand iets zei. Laat dus altijd iemand het vragen voor je `roepen`, `wek` of `roep_bootjes` aanroept: «Roep zijn naam!» is er altijd goed voor. `r.lees` vraagt het zelf als nog niemand dat deed: «Nu jij.» `test_vraag_in_de_ballon.gd` kijkt het na in elk hoofdstukje.
- **De grote letter van je tas staat voor niemand.** Op een tablet schuift het toneel er zover voor omhoog als kan zonder dat er een bord of een dier uit beeld gaat, en wie er dan nog half achter staat, of er met een tik achter loopt, doet een stap opzij (`maak_plaats()` in `wereld.gd`). Wat telt is de echte vorm van de letter (`LetterFiguur.bedekt(p)`). Zet jullie in het script toch vast zo neer dat er plaats voor hem is.
- **Een tik op een dier:** het zegt zijn laatste zin (of groet) nog eens; niet in de les, niet als het kind mag roepen, en niet als `_wacht` zelf op die tik wacht.
- **Een tik op Stip terwijl het kind mag roepen** haalt de volgende hulp naar voren: eerst de naam, dan het tekenvlak. Dat werkt ook als de grote letter half voor haar staat.
- `r.opschrift(waar, woord, goud)` hangt letters op een bord van de plek. `goud` = wie er al wakker is: `"alles"`, of een lijst letters. `"zelf"` = het kind schrijft dit bord straks zelf (het fornuis): dan slaapt het door als er letters gewekt worden. Wat het kind er zelf wakker riep staat in `Staat.gegevens["wakker"]` (`{"plein": {"baa": 2}}`, met het hoofdstukje) en komt vanzelf terug, ook na het weggaan. Speelt het dat hoofdstukje van voren af aan, dan slapen ze weer.
- **Wie is wie** staat in `PratendPortret.figuren` (`baba rana nabil nabil@kaal`). Neem voor een dier op de plek altijd `PratendPortret.plaat("nabil")`: is er nog geen plaat, dan is dat de olifant. Hoe hij er op de plek bij staat (met of zonder pet) neemt zijn portret vanzelf over.
- **Een ver bootje** is klein: `boot.maat` in de json van de plek, of een derde getal bij een punt van `vaart`: `[x, y, 1.0]`. Zolang het kind mag roepen bollen de zeilen op: 70 eenheden breed, of zo ver als er plaats is (de vier op het dak: 50), want er steekt er geen uit beeld en er valt er geen over zijn buurman. Wachten er meer naast elkaar, lees de zeilen dan van rechts naar links: samen mogen ze geen woord zijn dat je niet bedoelt, en nooit Raa met Baa erachter. Het tekenvlak eronder is minstens 200 eenheden hoog: laat bootjes dus in de bovenste helft van het beeld wachten.
- **Legt een ander het beeld** terwijl er geroepen wordt (`r.leg_anders`: de toeter van dichtbij), dan roept `roepen()` die functie aan als er een tekenvlak komt en als het weer weg is. `r.roep.in_de_lucht()` zegt of het er is en `r.roep.lucht_vak()` waar: blijf daarboven, anders ligt het over de letter die het kind moet lezen.
- `Roepen.vooruit(["baa", "alif"], punten, [["fontein", "maa'"]])` geeft stukken voor `vooruit()` van een hoofdstukje.

### Schermen (`hoofd.gd`, `kern/scherm.gd`)
```
await Hoofd.nu.ga("kijkje", {...}, klaarzet) -> Scherm      een ander scherm: schermen/<naam>/<naam>.tscn. klaarzet(scherm) loopt terwijl het doek nog dicht is: zo zie je nooit een half beeld
await Hoofd.nu.vraag("ouder") -> Dictionary                 een blad eroverheen, tot het klaar is
Hoofd.nu.speel(1)   Hoofd.nu.stop_verhaal()                 verder waar het kind in dit hoofdstukje was, en anders van voren af aan      Hoofd.is_er(2)   zit dat hoofdstukje in deze uitgave?
await Hoofd.nu.laad_vooruit(2, 0.15)                        zet alvast klaar wat daar in beeld komt (`vooruit()`), met zoveel tellen ertussen; je ziet er niets van
Scherm.is_tik(e) -> bool                                    een echte tik: de muis, of welke vinger dan ook. Een vinger maakt ook een namaakmuis; die telt niet
wereld.eerst = f(px, op_een_ding) -> bool                   wie eerst mag kijken of een tik voor hem is; de regie doet dat voor letters met ogen en zeilbootjes. px = kunstpixels
wereld.mag_weg = f(uitgang) -> bool                         mag het kind nu door deze uitgang; de regie zegt nee als er iets gebeurt
```

### De ruimte op het scherm (`ui/paneel.gd`, `schermen/wereld/wereld.gd`, `kern/regie.gd`)
Boven staat de plek, zo breed als het scherm; daaronder de balk met de ballon en de tas. Hoe hoog een scherm is verschilt veel, en de balk is op drie manieren ingedeeld:
- **kort** (een telefoon van 360 bij 640) en **ruim** (een tablet): de ballon naast het hoofd, en de tas eronder.
- **lang** (er is onder de plek minstens 204 vrij): de ballon over de hele breedte, met grotere letters, en eronder een groter hoofd met twee rijen ernaast: de speldjes met het oortje, en de spullen met het pijltje terug. Meer dan 216 krijgt de balk niet. Wat er dan nog over is gaat naar de plek: die loopt naar boven door, met lucht, muur of zolder uit `plekken/<plek>/boven.png` (en `boven_avond.png`).
```
var meer := paneel.leg_onder(scherm, wereld.lucht_erbij())     de balk onderin; geeft hoeveel kunstpixels de plek naar boven door mag lopen (0 tot 120)
wereld.zet_meer(meer)                  de plek komt zoveel lager, met zoveel lucht erboven. Van dichtbij blijft onderin hetzelfde te zien. Tijdens de film is het zoveel als er past: er ligt dan geen balk
wereld.lucht_erbij() -> float          hoeveel lucht deze plek heeft; is er geen boven.png, dan 0
Regie.maten(scherm) -> {"vlak": Rect2, "bord": Vector2}      zo groot worden het tekenvlak en het bord straks: voor vooruit(), waar er nog geen regie is
Paneel.breek(zin, breed, maat)         waar de tweede regel begint: na een punt, en anders worden het er twee die even lang zijn
```
De balk legt alleen de regie neer (`_leg`), en het slot van hoofdstukje 1 (`kijkje.gd`). `test_balk.gd` kijkt op tien schermen of elke zin past, of alles op zijn plaats staat, en of het tekenvlak nergens kleiner wordt.

### Bewaren (`kern/staat.gd`, autoload)
`Staat` onthoudt de tas, de speldjes (`thuis`), hoe vaak elke letter geschreven is en met welke hulp (`trede("baa")`: 0 nieuw, 1 met pijlen, 2 uit het hoofd), vlaggen, instellingen, en wat er geteld wordt voor "Voor grote mensen". `gegevens["eigen_borden"]` zijn de streken van het bord dat het kind zelf schilderde, met de kleur (`ui/eigenbord.gd`). Bewaren gaat vanzelf, in `user://baab.json`. Een getal komt uit dat bestand terug als `1.0`: zet er `int()` omheen. Komt er iets nieuws bij, zet dan in `Staat.HOORT` hoe het eruit hoort te zien: past iets in het bestand daar niet bij (half geschreven, of van een andere uitgave), dan is alleen dat stuk er niet, en loopt het spel er niet op vast. Echte bestanden van eerdere uitgaven staan in `spel/tests/oud/`; `test_oude_spellen.gd` en `test_oude_spellen_dak.gd` spelen ermee verder. Leg er bij een uitgave een paar bij. **Komt er een stuk tussen in een hoofdstukje dat al online staat,** laat dan de namen van de stukken zoals ze zijn, want zo is bewaard wat af is, en geef het nieuwe `.tenzij(r.is_af.bind("baba"))`, met de naam van het stuk dat erna komt: wie daar al voorbij was slaat het over. In de browser staat het bestand in de database `baab-opslag`. Valt de verbinding daarmee weg, dan opent `web/opslag.js` een nieuwe en zegt het `bewaar`: het spel schrijft dan meteen alles nog eens.
```
Staat.begin_van(3)                  hoofdstukje 3 van voren af aan: de letters thuis en de tas zoals ze daar beginnen (de tabel BEGIN), ook voor wie er een oversloeg. De regie doet dit
gegevens["gebleven"]                waar het kind midden in een hoofdstukje is: {"hoofdstuk": 3, "tot": "ketel", "af": [...], "plek", "tas", "thuis", "dieren", "beelden", "dicht", "boten"}, of leeg.
                                    r.af() maakt het, r.begin() leest het. Hoofdstukje 1 heeft alleen "hoofdstuk", "tot", "s", "tas" en "thuis"
gegevens["bewaard"]                 hetzelfde van andere hoofdstukjes waar het ook midden in zit: {"1": {...}}
Staat.waar_verder() -> int          daar gaat de deur op het beginscherm heen
```

### Woorden (`kern/woorden.json`, gemaakt door `gereedschap/woorden/spel.py`)
```
letters.<id>:  ar, naam (uit arabisch.py), hokje (de klank in gewone letters), puntjes (0 tot 3), waar ("onder", "boven", "")
groeten.<id>:  ar, latijn, nl      wat een dier in het Arabisch zegt; uit de tabel "In het spel" van gereedschap/woorden/GROETEN.md, met bron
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
Geluid.stem(id, db) -> bool speelt res://stem/<id>.ogg; id = "nl/<zin-id>" of "ar/<klank>". Er klinkt er hoogstens een. Is de opname er niet: false,
                            en `stem_klaar` komt toch, na ongeveer zo lang als het zou duren. db onder nul = zacht (voorzeggen, fluisteren)
signal stem_klaar(id)       Geluid.stem_duur()   Geluid.praat()   Geluid.zwijg()   Geluid.stop_geluidjes()      wat nog klinkt sterft uit
signal begint(naam, db)     er begint iets te klinken: "plop", "stem/nl/stip", "sfeer/zee". Voor een proef die op de volgorde let, en voor wie het spel opneemt
Geluid.demp(ja)             het oor luistert: alles wordt stil, en komt daarna terug. Een stem gaat voor: die is dan toch te horen, en het oor gaat zolang dicht
```
Een plek zet haar eigen laag aan (`geluid` in `plek.json`): `zee` kade, `plein`, `binnen` werkplaats, `dak`. Wordt het er nacht, dan zegt het verhaal `Geluid.sfeer("nacht")`.
- **Een geluidje dat bij een zin hoort komt eerst.** Onder een stem zakt al het andere 8 dB, in 0,06 s: wie er tegelijk mee begint is niet te horen. Laat dus even los (`await r.pauze(0.4)`) wat het kind moet horen: het doek van een bootje, iemand die klopt, iets dat in de tas valt. Dan pas de zin. Zo ook als het kind goed riep: eerst het sterretje, en 0,3 tel later de naam van de letter (`STER_S`). Een letter die zijn naam gaat zeggen krijgt zijn eigen geluid met `r.eigen_geluid("raa")` en niet met `r.hoor("letter_raa")`: dan begint het op de klinker.
- **De toeter** klinkt samen met de stem, en begint op de klinker (`Geluid.KLINKER_S` later): beginnen ze tegelijk, dan is de r van "ra!" niet te horen, en om die letter gaat het. Hij staat dan 6 dB harder, zodat je hem net onder de stem hoort. Is er geen opname, dan klinkt hij alleen, meteen, en op gewone sterkte. Met Alif erachter `toeter_lang` en `stuk_naa`, zonder streepje alleen `toeter_pfff`. Kort en lang hebben dezelfde toon. Zo ook het roepbord: `roepbord_dreun` met `ar/woord_baabaa`.
- **Verder:** `ketel_rammel` (leeg), `ketel_vol` (hij loopt vol), `ketel_fluit`, `lucifer`, `vuur_aan`, `thee_schenk`, `fontein_spuit`, `wapper` (was of laken), `blub`, `kwast_streek` (twee, om de beurt), `papier`, `kast_open`, `luik_open` en `luik_dicht` (het luik, een raam, luiken op het plein), `deur_schuur` (de deur van Baba), `poort_toe` (de poort gaat zacht dicht), `roets` (van de leuning), `slurf`, `hap` (de tros bananen), `slok` (een slokje thee), `gaap` en `snurk`, `lantaarn` (een lichtje gaat aan), `lichtjes_sliert` (uit de toren, over de daken).

Breekt een stem een andere af, dan komt `stem_klaar` ook van die eerste: vergelijk het id. Een geluid dat er niet is blijft stil; `gereedschap/spel/namen.py` vindt ze, en ook een geluid dat gemaakt is en nergens klinkt.
Namen van Arabische opnames: `naam_<letter>` (met een hikje aan het eind), `klank_<letter>` (b, aa), `stuk_<latijn>` (open en lang: baa), `woord_<latijn>`, `groet_<id>` (of `groet_<id>_<wie>`). De dikke Taa, Haa en Zaa hebben `_dik` achter hun naam (`naam_taa_dik`), en zo heten ze overal (`letters.<id>`, `letters.json`, `oor/kaartjes.json`); Saad, Daad en Ajn niet. Knip zo'n naam dus nooit zelf in stukken: `Woorden.wie("naam_taa_dik")` geeft de letter, en `Woorden.zo_zeg_je("naam_taa_dik")` wat er in de ballon staat.

### Zinnen (`verhaal/zinnen.json`)
```
<id>: {"wie": "stip", "tekst": "Kijk. De poort is dicht.", "gevoel": "blij"}     wat er in de ballon staat en wat de stem zegt (stem/nl/<id>.ogg)
      "tekst": "Hij heet {Baa}."   "{Baab|woord_baab}. Dat is een deur."      tussen accolades zegt de Arabische stem het: de naam van die letter (naam_baa), of de opname achter het streepje
      "vanaf": 2                                                 pas nodig vanaf dit hoofdstukje
```
In de ballon staat zo'n zin zonder accolades (`Zinnen.tekst`). Zijn Nederlandse stukjes heten `<id>-1`, `<id>-2`; `Zinnen.delen` zegt wat er na elkaar klinkt. De rust na een punt of een dubbele punt zit in die stukjes: speel ze zo achter elkaar, zonder pauze ertussen. Alleen tussen twee Arabische opnames ("{Ra}! {Naa}!") zit er geen: daar wacht de regie een kwart tel. Zijn die stukjes er nog niet, dan klinkt `<id>.ogg`, de hele zin door een Nederlandse stem. Zo is de Arabische stem later in een keer te verwisselen: alleen `stem/ar/` verandert.

`gereedschap/verhaal/zinnen.py` kijkt of elke zin hoogstens negen woorden heeft en letterlijk in `VERHAAL.md` staat, en meldt wie er nog geen opname heeft. `gereedschap/spel/namen.py` kijkt of elke zin die de code noemt bestaat, en andersom. Een zin inspreken: `spel/stem/LEESMIJ.md`.

### Bord (`ui/bord.gd`, Control)
```
zet("baab", ["dof", "dof", "dof"])     standen per letter: dof (zonder lichtje) · goud (met lichtje) · kaal (goud, maar het a-streepje mist nog) · gat (leeg, hier komt een letter) · weg (niets)
zet_los(w, letters, standen)           hetzelfde met andere letters: w uit Woorden.woord() of Schrift.klank("raa"), en letters = een Schrift, of de Streken van het kind zelf
licht_vak(i)                           het vak dat aan de beurt is licht zacht op; -1 = geen
zet_letter(i, stand, meteen)           wisselt met een klein sprongetje; `meteen` zonder
vak(i) -> Rect2                        waar letter i staat, op het scherm: daar springt een geschreven letter heen
lichtje_plek(i) -> Array[Vector2]      waar zijn lichtjes horen, op het scherm
wijs_letter(i)  wijs_stuk(k)  wijs_niets()     laat een letter of een stukje oplichten, met zijn hokje
await wijs_rij(s)   wijs_hokjes(s)     zonder geluid een voor een: de letters (tijd om zelf te lezen), of de hokjes ("Hieronder staat ..."). Klinkt er iets, dan houdt het op
await lees_voor(["namen", "stukjes", "woord"]) -> bool     leest voor met geluid en licht; false = afgebroken met stop_voorlezen()
stap_uit(i)   stap_in()                letter i staat zolang los en groot op het bord, in de vorm die hij alleen heeft: zo moet het kind hem schrijven
zet_hokje(k, sterkte)                  1 = vol · 0,5 = licht en klein · 0 = klein en leeg (een tik en het is er weer even). Het hangt er pas als zijn letters goud zijn
hokje_vlak(k, sterkte, aan) -> Rect2   waar het hangt, in kunstpixels. Licht het op, dan groeit het, maar nooit tot tegen zijn buur: het blijven losse stukjes, ook als het hele woord klinkt
geef_thee(i)                           een glas naast een letter die de volgende niet vasthoudt
ondertitel = "hokjes" | "regel" | "geen"      tikbaar = true      toon_plaatje("deur")
signal wijst(x)                        hier hoort Stip onder te staan (x op het scherm)
signal zegt(latijn)                    wat er nu klinkt: een naam, een stukje of het hele woord. Het staat zolang in de ballon van Stip. "" = het is uit
signal praat(ja)                       het bord zegt iets: dan is het oor dicht
signal getikt(soort, nr)
```
Een tik op het woord of een letter handelt het bord zelf af, zoals `ONTWERP.md` hoofdstuk 7 het zegt. Letters worden minstens 72 groot getekend.

### Letterfiguur (`ui/letterfiguur.gd`, Node2D)
De gouden letter met ogen. `LetterFiguur.maak("baa", hoog)`; het midden van de letter ligt op (0, 0). `doe("stuiter" | "rek" | "wiebel" | "zwaai")`, `kijk_naar(p)`, `praat`, `lichtjes` (heeft hij zijn lichtje al), `goud` (of nog bleek), `vlak()`, `ruimte(zwaait)` (hoeveel plaats hij nodig heeft met zijn ogen en als hij beweegt: zo blijft hij helemaal in beeld), `bedekt(p)` (zit er op dit punt iets van hem), `await vlieg(naar, s)`.

### Schrijven in het verhaal (`kern/regie/bordwerk.gd`)
Een losse letter is `r.schrijf()` van de regie. Al het andere wat een kind schrijft gaat zo:
```
await r.schrijf_bord("naar", {...}) -> bool          een heel bord, letter voor letter, in de vorm van die plek. false = gestopt. Daarna staat het bord er groot, klaar voor lees()
      "hulp": "gleuf"                                of een rij, per letter: ["gleuf", "gleuf", "pijlen"]
      "zinnen": [["noen_smal"], [...], [...]]        per letter wat Stip zegt terwijl het kind al mag beginnen
      "streepje": "pijlen"                           het kind schrijft het a-streepje zelf, na de letter, met deze hulp. Laat je het weg, dan springt het vanzelf op zijn plek
      "al": 2    "na": func(i)                       zoveel letters staan er al; en letter i staat erop, met alles erbij (om te bewaren)
      "kwast": "blauw", "eigen": "nabil"             schilderen op leeg hout; bewaard als eigen bord "nabil"      "plaatje": "slagtand" = dit licht zolang op naast het kleine bord
await r.kies_puntje("baab", 0, {...}) -> int         de deur van Baba: een gleuf voor het tandje, en waar zijn lichtje hoort kiest het kind. Geeft hoe vaak het eerst een ander werd
      "anders": {"noen": "naab"}                     wie het ook mag worden, en wat het bord dan voorleest. Daarna komt "zeg": func(wie, keer), en dan hupt die ander er weer af
      "zinnen": [...]
await r.schrijf_een_van(["baa", "noen"], "hoofd", "lucht", [zinnen]) -> String      groot over de hele plek. Stip vraagt de eerste, en de andere zijn ook goed; je krijgt wie het werd ("" = gestopt).
                                                     In plaats van "lucht": "muur" of "hout", het gewone tekenvlak. Nog een lijst erachter = wat Stip zegt als de romp er staat (["en_zijn_ei"]),
                                                     en nog een = wat er klinkt als het kind in de lucht te klein schreef (["baba_schrijf_groot"]); zonder vraagt Stip het nog eens
await r.strooi(punten, toren, func(nr))              de letter in de lucht valt uiteen, en er landt een lichtje op elk punt (dak.json, "stad"). toren = ja: ze komen in een sliert van de toren
r.toeter("raa")   r.toeter("noen", true)             de toeter komt, met deze letter op zijn leitje, nog zonder streepje; true = met Alif erachter
r.toeter_in_beeld() -> Control                       om naar te wijzen, zoals bij r.roepen("raa", r.toeter_in_beeld()): "Wie staat erop?"
await r.toeter_pfff()   await r.toeter_streepje("gleuf", [zinnen]) -> bool      lucht; en het kind zet het streepje, en hij zegt wat er staat: "ra!", "naaa!"   r.toeter_weg()
await r.toeter_vrij()                                vrij spelen, zo lang het kind wil: r.grapjes["toeter"] = r.toeter_vrij. Een verhaal dat op een tik wacht blijft gewoon wachten
r.toon_eigen_bord("nabil")                           het bord dat het kind schilderde komt groot naar je toe, om te lezen; als het er al is
r.eigen_bord("nabil", "kruk")                        en klein op het lege hout van een bord in de plek (<plek>.json, "borden")
```
De deur van Baba helemaal, met wat iedereen zegt: `_deur` in `verhaal/hoofdstuk2.gd`. Het tandje schrijft het kind maar een keer. Na de tweede keer Noen springt Baa uit de tas en gaat naast het bord staan, na de derde gloeit er een zacht plekje.

Dag of nacht maakt niet uit: overdag wordt de lucht zolang een beetje donker, anders zie je het licht niet. Waar de lucht is zegt `lucht` in `<plek>.json`: [x, y, breed, hoog] in kunstpixels; staat dat er niet, dan is het de bovenste helft.

**Als het stil blijft** zegt het vak na zes tellen de naam van zijn letter, en later zegt Stip haar zin nog eens. Een tik op het speldje van de letter die gevraagd wordt laat hem even groot zien, en een tik op het kleine bord fluistert het woord nog eens, in stukjes: dat zijn de hints van hoofdstukje 5.

Voor `vooruit()` geeft `Bordwerk.vooruit(["naar", "kwast", "toeter"])` de stukjes: de woorden die het kind schrijft, en de kwast of de toeter als die voorkomt.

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
signal te_klein()                      alleen in de lucht: wat er stond is van ver niet te zien. Er kwam een lichtje kijken, dat halverwege niets zag; het gaat terug, en het kind mag opnieuw
signal raak()                          hij is het; nu wordt hij goud
signal klaar(uit)                      {letter, vorm, hulp (waar het mee lukte), keer (hoeveel pogingen), lijnen (wat het kind tekende)}
await spring(vak)                      de letter springt met een boog naar een vak op het scherm
letter_vak()   verberg_letter()        waar hij nu staat, en weg ermee: er vliegt een kleine vandoor, naar de tas
stijl = "hout"                         waarop: hout nacht lei muur kaal (ui/tekengrond.gd); lucht = geen ondergrond, met vlak = false, binnen = <waar de letter komt> en sluier = <hoe donker>
kwast = EigenBord.KLEUR["blauw"]       met verf in plaats van licht, en wat het kind tekende blijft staan zoals het het zette
ook = ["noen_los"]                     wat er ook goed is, als sleutels uit letters.json; na elke vraag opnieuw. klaar() zegt in `teken` wat het werd
gaatje = false   wenk = true           in de gleuf: er is niet te zien waar het lichtje hoort; en dan toch een zacht plekje
laat_zweven(p)                         hier hangt al een lichtje (de deur van Baba): dat vliegt straks naar waar het kind tikt. Of het kind pakt het op en brengt het erheen
licht_op()                             de letter laat zich even groot zien
dekking                                1 tot 0: zo verdwijnt zijn licht rustig. Zet modulate.a er even hoog bij
TekenVlak.plaat("baa_los", hoog, lichtjes) -> ImageTexture     de gouden letter als plaatje
stand()  zet()  vlakken()              voor de proefspeler: hoe het staat, en de volgende haal
```
Een heel woord onder de hand, waar het kind letter voor letter in schrijft:
```
leg_bord("naar", ["dof", "dof", "dof"], {...})      de letters van dichtbij, op dezelfde plek als op het gewone bord. "schrijft": [0] = welke het kind schrijft: die passen er helemaal op
vraag_letter(1, "gleuf")               die letter, in zijn vorm op die plek. Past het woord er niet op, dan schuift het bord erheen; begint het kind al, dan ligt het er meteen
vraag_streepje(1, "pijlen")            het a-streepje boven die letter          await streepje_erbij(1)     het springt er vanzelf op
bord                                   het TekenBord (ui/tekenbord.gd): een Bord, maar groot. bord.letter_stand(i)      haal_bord_weg()
```
Zijn vingerstreken worden daar meteen de letter van het bord, en hij pakt zijn buur een hand. Schrijft het kind de losse vorm op een smalle plek, dan is dat goed: hij wordt smal.

In de gleuf loopt het licht alleen van de pijl af: tikken is geen schrijven, en wie aan de andere kant begint krijgt geen licht mee. Met de pijlen of uit het hoofd telt de richting niet; daar loopt het goud na afloop van de pijl af door de letter.

`letters.json` heeft als sleutel `<letter>_<vorm>`; `gereedschap/streken/streken.py` maakt hem uit het lettertype van de borden (`letters/Bordletter-Bold.ttf`), dus de gleuf en het bord zijn dezelfde letter. `Streken` (`kern/streken.gd`) is een `Schrift` van diezelfde streken in plaats van het lettertype: zo ziet een bord er van dichtbij uit, en zo zijn de letters die het kind zelf zette (`zet(i, lijnen, puntjes)`).

Het oordeel is `Schrijver.oordeel(teken, lijnen, plek, ook)`: `soort` (goed, ander, stuk, anders, leeg), en `teken` = welke van de goede het is. Een letter die vastzit mag een arm van elke lengte hebben. Schreef het kind iets dat ook goed is, maar dat nog een halve van de gevraagde letter kan zijn (een halve Baa lijkt op Raa), dan gloeit eerst de rest en wacht het tekenvlak vijf tellen.

### Toeter (`ui/toeter.gd`) en eigen bord (`ui/eigenbord.gd`)
```
var t := Toeter.new()    t.zet("raa")    t.zet("noen", true)    t.maak_leeg()      de hoorn met zijn blauwe bal, en `t.vlak`: het leitje is een gewoon tekenvlak
t.stoot("ra", false)     t.pfff()        alleen het beeld en het geluid van de hoorn; de stem doet de regie      signal getikt(), klaar()
t.zacht = true                           's nachts (r.avond): dan toetert hij zacht, want er slaapt iemand. De regie zet dit zelf
EigenBord.pot(1)                         "rood", "geel" of "blauw": de kleur van verfpot_1, _2 en _3 op het dak
EigenBord.is_er("nabil")   woord("nabil")   letters("nabil") -> Streken
EigenBord.maak("nabil", {"midden": [x, y], "breed": 42, "hoog": 18, "helling": -0.5}) -> Node2D      klein, in kunstpixels; hang hem in r.wereld.toneel()
```
Wat het kind schilderde staat in `Staat.gegevens["eigen_borden"]`: zijn streken en de kleur, een kilobyte of twee.

De geluidjes `kwast_streek`, `toeter_pfff`, `toeter_kort`, `toeter_lang` en `lichtjes_sliert` klinken vanzelf zodra ze er zijn (`TekenVlak.klink`).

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
Een kanaal per richting, met een JSON-tekst per bericht: `{"soort": "...", "gegevens": {...}}`. `Brug.stuur("soort", {...})` naar de pagina, `signal Brug.bericht(soort, gegevens)` terug. In de pagina heet het `window.BaabBrug`. Wat de pagina zegt voor het hoofd er is (`start.gd` is dan nog bezig) wacht in de rij.
- Alles wat met `oor.` begint is van het oor: `brug.js` geeft het door aan `oor/oor.js`, dat pas geladen wordt als het nodig is: `ontvang(bericht, meld)`, en `meld("oor.uitslag", {...})` gaat terug naar het spel.
- `Brug.uit_adres("oor")` leest `?oor=` uit het adres. `?oor=geen` = er is geen oor. `?oor=nep` = een nagedaan oor: `window.BaabNepOor.zeg("goed" | "stem" | "stil")` beantwoordt de beurt die nu loopt. Verder kent het adres `?film=nee`, `?rust=1` en `?proef=1` (dan mag de proefspeler ook bij een gewone bouw meekijken).
- De opslag heeft eigen namen (`baab-...`), want op een GitHub-adres delen spellen hun opslag.

**Een uitgave heeft twee pakketten.** `index.pck` heeft wat het beginscherm en hoofdstukje 1 nodig hebben, en alle scripts die een ander script kan noemen. `straks.pck` heeft de rest: de scripts, zinnen, plekken, dieren en geluiden van hoofdstukje 2 en verder. `gereedschap/spel/splits.py` verdeelt ze (bovenaan staat hoe hij kiest); bij een nieuw hoofdstukje hoef je niets te doen.
- `web/straks.js` haalt het tweede pakket op zodra het beginscherm er staat, kijkt of de inhoud klopt, en bewaart het voor spelen zonder internet. Lukt het niet, dan probeert het dat steeds opnieuw. Bij een nieuwe uitgave haalt `sw.js` alles op voor die ingaat, dus dan zijn ze er allebei.
- `Hoofd.is_er(2)` is ook waar als hoofdstukje 2 nog onderweg is. `Hoofd.speel(2)` wacht er dan op: het doek gaat dicht, en de pagina hangt haar wachtvel met het spelletje ervoor. Komt er twintig tellen niets bij, of lukt het drie keer niet, dan staat het kind weer voor de deur en zegt Stip "Die komt later."
- In de editor en in de proeven is er maar een pakket. Of hoofdstukje 1 echt zonder het tweede kan zie je met `speel.mjs --adres "straks=nee" --verder`.
- Iets wat pas met het tweede pakket komt mag je niet eerder noemen dan in `vooruit()` of `speel()` van hoofdstukje 2 en verder. Heeft hoofdstukje 1 iets nieuws nodig (een dier, een letter), zet het dan in `EERST` in `splits.py`. Alleen de laag geluid van een plek mag altijd (`Geluid.sfeer`): die blijft stil tot hij er is. `bezoek.mjs` speelt hoofdstukje 1 helemaal zonder het tweede pakket, en vindt zo'n fout.

**Is de pagina weg, ligt het toestel, of pakt iets anders het geluid af** (een telefoontje, een wekker), dan slaapt alles: het geluid en het beeld, tot allebei weer lopen (`baabSchil.slaap` in `shell.html`). Komt het geluid niet vanzelf terug, dan bij de eerste tik; komt het daarna nog niet, dan gaat het verhaal zonder verder.

**Terwijl er geladen wordt** staat het wachtvel van `shell.html` ervoor. `web/wachtspel.js` hangt daar letters en lichtjes op om aan te tikken; het wordt los van de rest opgehaald en weet niets van het spel. Is het spel er (`Brug.stuur("staat")`), dan roept de pagina `baabSchil.wachtspelKlaar()` en gaat het vel weg. Met `baabSchil.wachtvel(true)` komt het terug, met een nieuw spelletje. Zolang de motor rekent kan de pagina niets, ook niet op een tik reageren. Daarom haalt `start.gd` het spel in stukken binnen, met steeds een beeld ertussen: op een toestel dat vier keer zo traag is wacht een tik dan hoogstens een halve tel, behalve als de motor zelf start (1,8 s).

### Stand, voor de proefspeler
`Hoofd.stand()` geeft wat er in beeld is, met `knoppen`: naam -> [x, y, breed, hoog] in pixels van het canvas. Loopt er een verhaal, dan staat er ook `verhaal`: `{"hoofdstuk": 1, "stap": "<naam>", "wacht": {"soort": "tik" | "schrijf" | "roep" | "zelf" | "", "wat": "<ding, letter of woord>", "keus": [letters]}, "zin": "<de zin die nu klinkt>"}`. `keus` staat er alleen bij bootjes: het kind mag er een van roepen of schrijven, en `wat` is die het verhaal nodig heeft. Die zeilen staan dan onder `knoppen` als `zeil:<letter>`. De laatste stap heet `klaar`. Bij `tik` staat het ding onder `knoppen` (als `ding:<naam>`); bij `schrijf` staan daar `pen_van` en `pen_naar`: de volgende haal; bij `roep` zegt het nep-oor iets; bij `zelf` is er geen microfoon en krijgt het kind even tijd om het zelf te zeggen: dat gaat vanzelf voorbij.

In een hoofdstukje met meer plekken staan een dier, een bootje en een uitgang helemaal in `wat`, zoals onder `knoppen`: `dier:nabil`, `uitgang:kade` (dan moet het kind eerst naar een andere plek). In `verhaal` staat dan ook `kan`: alles waar het verhaal nu iets mee kan. En `plek` zegt waar het kind is.

### Kade (`plekken/kade/`)
`plek.json` zoals elke plek, met de dingen `zwerm torenlamp schildpad sloep paal meeuw poort (poort#dicht, poort#kier, poort#open) poortbord stadsbord kruk pet kist krab`. In `kade.json` staan de punten die het verhaal nodig heeft, in kunstpixels: `toren` (de top en het raam), `borden` (waar de letters horen), `boot` (waar bootjes wachten, varen en liggen), `zoom` (waar de camera op inzoomt) en `zwaai` (eindigt een hoofdstukje hier, dan zwaaien de letters zo hoog, in de lucht; elke plek mag dat hebben, en anders staan ze vlak boven de dieren). Bij `sloep` en `paal` is `vak` waar de letter precies over het ding past, en `letter` waar hij daarna zweeft. Bootjes komen uit `beeld/bootjes` (`boot/<lading>#n`, voetpunt op de waterlijn): leeg verf thee bananen kist lucifers laarzen knijpers kussens, en `krab` = de lege kist met de krab erin.
**In het donker:** `lading = "nacht"` en `doek = false`. Daar zit de nacht al in, met een brandende lantaarn; geef dat bootje dus geen tint (`modulate` blijft wit). Het zeil staat in het licht, en een letter erop is te lezen, ook als hij nog slaapt.
**Heel ver weg:** `boot/ver` en `boot/nacht_ver` zijn eigen, kleine tekeningen, met hun maten onder `ver` in `beeld/bootjes.json`. Een letter op dat zeil is bijna niet te lezen; het verhaal gebruikt ze als lantaarns in de nacht. Moet het kind de letter lezen, neem dan een gewoon bootje met `maat`, zoals op het dak.

Wat er pas later is, is er tot dan niet te zien: `r.beeld("krukbord", "krukbord")` hangt het bord van Nabil boven zijn kruk (`krukbord#licht` in de nacht; zijn letters komen in `borden.kruk`, en `zoom.kruk` kijkt ernaar), en `r.beeld("heuveldeur", "heuveldeur", true)` laat in de laatste nacht ver weg een tweede deur glimmen. Nabil zit op zijn kruk op `nabil_kruk`: zijn voetpunt is dat van de kruk. De poort is de uitgang `plein`; in hoofdstukje 1 blijft die dicht, zonder pijl.

De letters op een bord in de plek: `Opschrift.maak(woord, {...})`, ook een losse letter (`"raa"`), met `brom()`, `wakker()`, `dof()`, `wek(i)` (alleen letter i), `waar("baa")` (welke dat zijn), `midden(i)` en `lichtjes(i)` (waar zijn puntjes horen: daar vliegen ze in de film weg, en daar komen ze terug). Een leeg stuk hout van 40 bij 17 kunstpixels is genoeg voor elk woord. Op een bord om letters op te wekken staan geen klinkertekens als de letters er kleiner van worden. Zo klein valt een woord uit het lettertype soms uit elkaar; de leeswoorden zijn daarom met de hand getekend, uit de stukken in `STUK` en `KLEIN`, en van een ander woord schuift een letter die in stukken ligt of een tand kwijt is een achtste kunstpixel op (`_heel`): een los stipje lijkt hier een lichtje, en zonder zijn tandje is een Taa die slaapt er niet.

### Werkplaats (`plekken/werkplaats/`)
De plek van hoofdstukje 3. Een kamer met een platte achterwand, zodat de letters op de borden recht staan. Uitgangen: `plein` (de deur) en `dak` (de trap; het verhaal houdt hem dicht tot het eind). In `werkplaats.json`:
- `borden.wand_1` tot en met `wand_8`, en `borden.fornuis`. Elk bord zegt zelf in `woord` wat erop hoort, want zijn lijst is ernaar gemaakt: een boek, de zee, een boot, een kopje, een lamp, een bed, een rivier, een winkel.
- `leuning`: `vak` (daar ligt de letter precies over de leuning) en `letter` (daar zweeft hij, voor het bord op de ezel). `glijbaan` = Rana's voetpunt van boven aan de leuning tot op de vloer; `klim` = haar voeten op de treden, van beneden naar boven. `zoom.wand|fornuis|trap`.
```
for k: String in r.kade["borden"]: r.opschrift(k, r.kade["borden"][k]["woord"])      alle negen, dof
r.beeld("fornuis", "fornuis#aan", true)      het vuur brandt      r.beeld("fornuisbord", "fornuisbord#licht")      het bordje geeft licht
r.beeld("ketel", "")   "ketel#0"             mee in de tas, en terug      r.beeld("ketel", "ketel#fluit", true)      er komt stoom uit
r.beeld("verfkast", "verfkast#open")         Rana springt eruit      daarna "verfkast#leeg", met pootafdrukken
r.beeld("mand", "mand#0")                    zodra Rana te zien is: tot dan kijkt er af en toe iemand uit de kast en steekt er een puntje van een staart uit de mand
r.geen_grapje("verfkast")   ("mand")         en dan ook geen gegiechel en geen staart meer bij een tik; dit elke keer bij het binnenkomen
r.beeld("trap", "trap#open")                 het luik is open: je ziet de lucht, en het daglicht valt op de treden
```
`baba_fornuis` is met zijn rug naar ons: hij kijkt naar het bordje. `rana_trap` is boven aan de leuning, achter de stang. Hoe ze de treden op rent (`klim`) en van de leuning glijdt (`glijbaan`) staat in `verhaal/hoofdstuk3.gd`, bij `_naar_boven` en `_roetsj`.

Het vlak van `wand` ligt om alle acht de borden heen, en begint boven het beeld (net als bij de toren van de kade): zo blijven ze op een tablet in beeld. Tikvlakken liggen hier over elkaar waar dat in beeld ook zo is; wat je ziet wint, en `test_werkplaats.gd` wijst elk stukje aan om dat na te gaan.

### Dak (`plekken/dak/`)
Een plek met twee lichten: gewoon = laat in de middag, `"avond": true` = de nacht. Het dak is recht van voren getekend. De bovenste helft is lucht; daar schrijft het kind in (`lucht` in `dak.json`: snij hem af op wat er in beeld is, want op een tablet schuift het toneel een stukje omhoog). Alles wat vaste letters heeft staat eronder: `borden.hut`, `borden.roepbord`, `borden.leitje`, alle drie recht (helling 0).

| ding | hoe het erbij kan staan |
|---|---|
| `hut` | `hut#los` met lus (zo begint het: het laken waait los) · `hut#vast` (de hut staat) · `hut#dicht` · `hut#slaapt` met lus (dicht, en het laken gaat zacht op en neer) |
| `hutbord`, `roepbord` | gewoon, of `hutbord#licht` en `roepbord#licht`. 's Nachts hoort dat zo: hun schijnsel op de vloer zit in de nachtplaat |
| `toeter` | `#0` · `#stoot0` (hij wordt ingeknepen) · `#stoot1` (hij toetert) |
| `luik` | `#dicht` · `#open`; het trapgat is `luik.gat` |
| `toren` | `#schildpad` (lus, met knipperen) · `#duikt` · `#0` (niemand voor het raam) |
| `kussens`, `theeblad`, `verfpot_1` (rood), `verfpot_2` (geel), `verfpot_3` (blauw) | er is eerst niets te zien, en ook niets om aan te tikken. `r.beeld("theeblad", "theeblad")` zet het neer. De potten zijn voor de nacht getekend: zo zie je welke kleur erin zit |
| `tuindeur` | er is eerst niets te zien. `r.beeld("tuindeur", "tuindeur", true)`: ver weg op de heuvel glimt een tweede deur |

- **Wie waar staat.** Rana bij de hut (`rana`), Stip en jij in het midden, Baba bij het luik (`baba`). Wie in de hut zit staat op `rana_hut`: achter het laken en voor de deken. `hut.oren` = daar steken haar oren boven het losse laken uit.
- **De bootjes** (`boot`, met `maat`: ze zijn ver weg) varen achter de stad langs, en liggen daarna achter de huizen; dan zie je nog hun zeil. Overdag de eerste twee van `wacht`, 's nachts alle vier, met lading `nacht`. `wacht`, `vaart` en `lig` zijn voetpunten op de waterlijn, zoals op de kade. Van rechts naar links zijn het de plekken 0, 2, 3 en 1: kies welke letter waar wacht zo dat de zeilen samen geen woord zijn dat je niet bedoelt (nooit Raa met Baa erachter).
- **Een los stukje van iemand** (`beeld/figuren`) hangt met `Kijkgat` op een punt uit `dak.json`: `rand.hoofd` en `rand.slurf` voor Nabil, `hut.oren` en `hut.kussens` voor Rana. Hoe staat bij "Baba, Rana en Nabil".
- **Heel ver weg in de nacht** is een bootje alleen nog een lantaarn: `Lantaarn.maak(r.wereld, r.kade, "baa")`, op zijn plek in `boot.ver`, en `Lantaarn.andere(r.wereld)` voor de vierentwintig puntjes tegen de einder. Zo eindigt hoofdstukje 4 en zo begint 5: verander je er iets aan, dan verandert het bij allebei. Vaart een bootje weg, dan krimpt het tot `Lantaarn.VER`, en dan neemt de lantaarn het over; in hoofdstukje 5 gaat dat andersom.
- **De stad gaat aan:** `var s := Stadslichtjes.maak(r.wereld, r.kade)`, en dan `await s.gaat_aan("baa")`: uit de toren komt een sliert lichtjes, en bij zes huizen gaat die letter aan. Alif en Raa hebben geen lichtje; die worden een voor een goud. `s.zijn_aan(["baa"])` = meteen. De huizen staan in `stad`, zo ver uit elkaar en in zo'n volgorde dat er nergens per ongeluk een woord staat: verander je er een, lees ze dan van rechts naar links na.
- **Inzoomen** moet hier ook op een telefoon omlaag, want alles staat onder het midden: daarom heeft `zoom.<wat>` hier ook zijn vierde getal.

### Plein (`plekken/plein/`)
```
fontein      #0..3 stroomt vanzelf      #spuit0 #spuit #spuit1 een straal omhoog
deur         #dicht #kier #open         ze gaat naar buiten open; waar ze draait loopt nooit iemand
raam         #dicht #open               en #staart0 #staart1: achter het glas zwiept een rosse staart (het grapje, zolang het raam dicht is)
nest         #0 #wiebel0 #wiebel1       de letter Noen: het ei is zijn lichtje
was          #0..3 vanzelf              #waai0 #waai1 een windvlaag
bakkerluik   #0 #adem #open             en r.beeld("bakkerluik", "bakkerluik#zwaai", true): het is open, en er zwaait iemand
deurbord raambord bakkerbord fonteinbord     leeg hout, elk ook met #licht. Alleen het deurbord geeft uit zichzelf al licht, zwak (#zwak0..2)
bankje toren zwerm                      de toren staat ver weg; hij en zijn lichtjes geven zelf antwoord op een tik
```
- `plein.json` werkt als `kade.json`: `toren.top`, `borden.deur|raam|bakker|fontein`, `nest` (`vak`, `letter`, `hoog`), `zoom.deur|nest|plein`. Op `raam.wie` komt het voetpunt van `baba/raam`: hij hangt over de bloembak, en zijn oren blijven onder de letters.
- **Wie waar staat:** jij op `speler kade deur nest fontein`; Nabil op `nabil_deur` (met zijn rug naar ons, zijn slurf tot net onder de laatste letter) en `nabil_opzij`, voor de steeg; Baba op `baba_deur`, vlak voor zijn stoep. Tikt het kind op Nabil opzij, dan staat het meteen goed voor Baba (`bij` in `plek.json`). Stip op `maatje` en op `stip_<ding>`, ook `stip_kade` en `stip_werkplaats` voor de uitgangen. Op geen van die plekken valt iemand voor een bord. Het nest en de deur wijst ze aan vanuit de steeg, waar later Nabil gaat staan: haal haar eerst terug met `r.loop("maatje", "maatje")`. Komt er een grote letter van de tas in beeld (`r.wek`), zet jullie dan bij de steeg (`BIJ_DE_STEEG` in `hoofdstuk2.gd`): dan staat hij ook op een tablet voor niemands gezicht.
- **Het bord van de fontein** staat voor alles: zo blijft het vrij van wie er stilstaat. Wie er voorlangs loopt gaat er toch voor: `"langs": "fonteinbord"` bij `borden.fontein` in `plein.json` zet het bord en zijn letters zolang naar achteren. Zo kan het bij elk ding met een eigen `d` waar letters op hangen.
- **Baba komt naar buiten:** `r.beeld("deur", "deur#open")`, `r.zet("baba", "plein/baba_binnen")` en `await r.loopt("baba", "baba_deur")`. Terug: `await r.loopt("baba", "baba_binnen")` en `r.weg("baba")`. Zet de werkplaats daarna pas open: de pijl hangt midden in de deuropening, en zou anders over hem heen vallen.
- Staat het raam of het luik open, zet dan zijn grapje uit: `r.geen_grapje("raam")`. Anders is het tijdens het grapje even dicht.
- Het bankje: `await r.loop("maatje", "stip_bankje")` en Stip zit erop; loopt ze weg, dan springt ze eraf.

### Beeld
`beeld/titel` (`dicht`, `open`: 270 breed, 600 hoog, het belangrijkste tussen rij 120 en 480; `kier#n`, `gloed`, `raam#dicht|nu|open`) · `beeld/kijkje` (`plein`: wat je door de poort ziet, en `boven`: de muur daarboven, voor een lange telefoon) · `beeld/licht` (`deur slagtand vlam rana baba`: plaatjes van licht) · `beeld/spul` (`tas/<naam>` met pet verf thee bananen kwast ketel ketel_vol lucifers briefje, `knop/<naam>`, `mic`; `briefje` van dichtbij, 92 bij 68; `papiertje#0..3` zoals het uit de toren dwarrelt; `theeblad`) · `beeld/dieren` (`konijn stip`, en van Leesspel nog `olifant`) en `beeld/portretten` (`stip`).

### Stip (`beeld/dieren/stip`, `beeld/portretten/stip`, `kern/hup.gd`, `ui/stipje.gd`, `ui/glinster.gd`)
```
Stipje.PLAAT                          haar vel, op een plek: het maatje (Reis.SPELERS), haar portret, onder een bord, op het beginscherm en in de film (noem je het anders, zet dan ook start.gd om)
Stipje.OP_DE_PLANK                    zo staat ze onder een bord: zonder staart, want die tekent haar plank erachter (Plank.stip)
dier.doe("telt", 3000)                ze telt, op haar tenen, met een pootje dat meegaat. Op je eigen maat, zoals `_tel()` in hoofdstuk5.gd: dier.houding = "teltA" bij elke tel, "teltB" ertussen, en "" als ze klaar is
dier.doe("wip", 450)                  een wipje op haar plaats; dat doet ze ook uit zichzelf
s.luister(true)   s.luister(false)    Stip van dichtbij (Stipje): haar oren rechtop en een poot erachter, zolang het oor open is
dier.stip()   s.stip()   hoofd.stip() waar haar gouden stip nu is (op de plek, op haar plank, in de balk); INF = hij is er niet. Uit `anker` in haar .json
wereld.letters = f                    f() -> [Rect2]: waar er nu letters los in beeld staan. De regie zet dit (_losse_letters)
r.naar_ons("maatje")                  ze kijkt naar het kind, met haar staart aan de buitenkant. r.kijk_naar_ons() = jullie allebei
```
- **Haar gouden stip is nooit het puntje van een letter.** Staat ze stil, dan zoekt de wereld uit hoe hij hangt (`_staart_vrij()` in `wereld.gd`). Zit er een letter vlak onder of boven (dichterbij dan die hoog is), een bord achter, een ding of een ander half voor, of hangt haar staart voor iemands ogen, dan zie je haar in spiegelbeeld (`dier.om`). Kan hij aan geen van beide kanten hangen, dan houdt ze haar staart achter haar rug (`dier.staart_weg`): dat zijn de platen `stip@plank/...`. Zit zij zelf voor de ogen van het konijn, dan kijkt dat de andere kant op. Wijst ze iets aan, dan blijft ze zo staan. Loopt er iemand langs of vliegt er een letter voorbij, dan wacht ze tot alles om haar heen stilstaat: anders draait ze steeds om en om.
- **Zet je haar in een verhaal ergens neer**, laat dan `test_stip_h<nr>_echt.gd` meelopen: die speelt het hoofdstukje op drie schermen, en noemt elk moment dat haar stip bij een letter hangt, half buiten beeld is, dat er iemand voor een gezicht staat, of dat ze steeds om en om draait. Stuurt het verhaal haar ergens heen (`r.wereld.loop("maatje", ...)`), dan gaat dat voor op het achter jou aan lopen.
- **Op haar plank** hangt haar staart achter het hout omlaag, en zwaait na als ze landt. Hangt daar net een bord van de plek achter (`wereld.stip_mag`), dan houdt ze hem zolang bij zich. Zit het hout voor iemands ogen, dan hangt de plank iets lager (`_ogen_vrij()` in `regie.gd`), en staat zij ervoor, dan gaat ze een stukje opzij staan (`_op_de_plank()`). Een tik op haar of op haar stip geeft een hint, zoals overal.
- **In de balk** zit hij links, aan de rand van het scherm, en de rij speldjes begint er net naast (`NAAST_DE_STIP` in `paneel.gd`).
- **Zegt ze «Stip!», dan licht hij mee op**, bij elke keer dat ze het in die zin zegt (`regie._glinster_mee`, `ui/glinster.gd`): in de balk, op haar plank en op de plek. Dat gaat vanzelf, ook bij een nieuwe zin met «Stip!» erin.
- **In de avond en de nacht** krijgt zij meer licht dan de anderen (`_licht_dier()` in `wereld.gd`): haar vacht is donker.
- **Ze springt in plaats van te lopen**, ook met `r.loop` en `dier.ga()`: vier beeldjes per sprong (`Hup.beeld`, `Hup.boog`), en precies zoveel sprongen dat ze landt waar ze heen moet. Elk dier met een `hupA` in zijn vel doet dat.
- **Luisteren gaat vanzelf.** Is het oor open, dan luistert ze op de plek, op haar plank en op haar portret (het gevoel `luistert`; `paneel.luistert`). Zit ze of doet ze iets anders, dan blijft ze dat doen.
- Verder kan ze alles wat elk dier kan, en `kwispel` en `hap`; dragen, sjouwen en aan de vloer ruiken niet. Haar staart is altijd aan de kant waar ze niet heen kijkt: kijkt ze naar rechts, laat links van haar dan 27 kunstpixels vrij. Luistert ze dan zijn het er 32, is ze blij 35, en als ze schrikt 39.
- **In de sloep** (`film.gd`): `ZIT` zegt waar ze zitten, en `AAN` hoe ver langs de kade de sloep eerst aanlegt. Zo is ze daar helemaal in beeld, ook haar staart. `test_stip.gd` kijkt dat na.

### Baba, Rana en Nabil (`beeld/dieren/`, `beeld/portretten/`, `beeld/figuren`)
In `beeld/dieren` en `beeld/portretten` staan ze als `baba rana nabil nabil@kaal`; losse stukjes van ze in `beeld/figuren`.
```
wereld.zet_dier({"id": "nabil", "plaat": "nabil@kaal", "staplek": "nabil_deur", "kijkt": 2, "houding": "leest"})      nabil@kaal = zonder pet, tot hij hem terug heeft
dier.houding = "schildert"         blijft zo staan        dier.doe("lucifer", 1600)     even, en dan weer gewoon        dier.houding = ""     weer gewoon
```
Alle vier kunnen wat elk dier kan, van vier kanten: `rust knipper kijk zit slaapt blij sip schrik juich praat wijs wuif loop hap`. Hun portretten hebben `neutraal blij sip schrik denkt boos lacht`; Baba heeft er `slaap` bij: dan praat hij met zijn ogen dicht. Erbij:

| wie | houding | wat je ziet |
|---|---|---|
| `baba` | `staartwijs` | hij wijst met zijn staart, schuin achter zich omhoog. Met `kijkt` 3 is dat in de werkplaats de wand met borden |
| | `schildert` | zijn kwast in zijn staart |
| | `lucifer` | alleen met `doe`: hij strijkt er een af, een vonk, en dan brandt hij |
| | `hap` | hij drinkt een glas thee |
| `rana` | `springt` `glijdt` `duikt` | een grote sprong; zittend van een leuning (zie de werkplaats); met haar kop vooruit de kussens in |
| | `gaapt` `kwispel` | een grote gaap; haar staart heen en weer (dat doet ze ook uit zichzelf) |
| `nabil` en `nabil@kaal` | `leest` | zijn slurf omhoog, bijna tegen een bord: zo zie je hem ook door de poort |
| | `achter_om` | met zijn rug naar ons (`kijkt` 1 of 2) en zijn hoofd om. Ook bij `praat` kijkt hij van die kant zo om |
| | `verlegen` | sorry: hij verstopt zich achter zijn oren |
| | `pakt` | hij pakt iets aan. Waar het puntje van zijn slurf is staat in `nabil.json`: `anker["nabil/pakt"]["bek"][kijkt]`, in kunstpixels vanaf zijn voet (zonder pet: `nabil@kaal.json` en `nabil@kaal/pakt`) |
| | `hap` | een hap, en kauwen met bolle wangen |
| | `sip` | loopt hij zo, dan sjokt hij |

**Een figuur met iets erbij is een eigen plaat.** Zet hem zo neer, en hij staat, praat en knippert vanzelf op die manier; met `"plaat": "baba"` en `"nabil"` is hij weer gewoon.
- `baba@theepot`: zijn ogen dicht en de theepot tegen zijn buik. Zo loopt en praat hij ook. Bij `kijk` doet hij een oog open, en dat doet hij af en toe uit zichzelf.
- `nabil@kruk`: hij zit op de kruk van de kade, en kan praten, zwaaien, iets pakken en rondkijken. Zet hem op staplek `nabil_kruk`: zijn voetpunt is dat van de kruk zelf, en de hoogte zit al in het plaatje.

**Een stukje van iemand** (zijn kop in een raam, zijn slurf over een muur) is een losse plaat in `beeld/figuren`. Hang hem met `Kijkgat` (`plekken/dak/kijkgat.gd`) op het punt dat daarvoor in de `.json` van de plek staat; daar staat ook bij hoe diep hij hangt, en of hij gespiegeld is. Hij krijgt het licht van daar, en knippert vanzelf.
```
var b := Kijkgat.los(r.wereld, "baba/raam#0", r.kade["raam"]["wie"])      hij is er meteen: Baba in zijn raam. Verder: "baba/raam#schrik"
r.laat_praten("baba", func(ja: bool) -> void: b.wissel("baba/raam_praat" if ja else "baba/raam#0"))
var g := Kijkgat.maak(r.wereld, 246.0)                              of hij komt achter een rand vandaan: wat onder deze hoogte hangt zie je niet. 246 = rand.hoofd[1]; voor het trapgat luik.gat, y + hoog
var n := g.hang("nabil/rand#0", r.kade["rand"]["hoofd"])            nog achter het muurtje
await g.omhoog(n)      n.wissel("nabil/rand_pakt#blij")      await g.omlaag(n)
await g.omhoog(r.wereld.dier("baba"), 0.0, 2.6)      g.laat_los(r.wereld.dier("baba"))      ook voor een heel dier: Baba komt de trap op, en dan loopt hij weer gewoon
```
Nabil met het bord dat het kind schilderde: `nabil/bord` is het lege hout, en `EigenBord.maak("nabil", ...)` de letters erop. Zie `_neemt_het_aan` in `verhaal/hoofdstuk5.gd`; waar het puntje van zijn slurf is staat bij `anker["nabil/rand_pakt"]` in `figuren.json`.

| plaat | wat je ziet |
|---|---|
| `nabil/rand#0`, `#blij` | zijn hoofd boven een muurtje, tot aan zijn ogen. Zijn mond zie je niet: bij `nabil/rand_praat` en `nabil/rand_blij_praat` flapperen zijn oren |
| `nabil/rand_pakt#0`, `#blij` | hetzelfde, met zijn slurf omhoog; `nabil/rand_pakt_praat` en `nabil/rand_pakt_blij_praat` |
| `nabil/bord` | het lege bord dat hij krijgt. Van binnen net zo groot als dat boven zijn kruk |
| `nabil/slurf`, `nabil/slurf_mand`, `nabil/slurf_kussens` | alleen zijn slurf: leeg, met een mand knijpers, met drie kussens. Er steekt niets onder de rand uit |
| `rana/oren` `rana/kussens` | haar oren en haar strik boven een laken; haar kop en twee poten uit de kussens |
| `rana/staart` `rana/slaapt` | haar staart uit een mand, en hij wiebelt; opgerold op een kussen, en haar adem |

`test_figuren.gd` kijkt op het echte plein en het echte dak of er niets voor staat.

## Proeven
`gereedschap/spel/test.sh` draait alles in `spel/tests/`, zonder scherm: ruim zevenhonderd proeven in honderdvijftig bestanden. `test.sh h3` draait alleen wat h3 in zijn naam heeft. Bovenaan elk bestand staat wat het nakijkt. Vraagt het spel iets aan een plek of een figuur die al weg is, dan zegt de motor in een proef waar dat gebeurt, en is de proef rood. In de browser valt het spel daar om: het beeld staat stil.
- **Per hoofdstukje** (`test_h1_*` tot en met `test_h5_*`). Van begin tot eind in de rust-stand: `_met_stem`, `_stem_onbekend`, `_stil` en `_zonder_microfoon`. Dat gaat snel, maar daar valt niet op wat er tussen twee stappen misgaat. Daarom ook in echte tijd, tien keer zo snel, met de stemmen, het wachten en een echte vinger op het glas (`echtproef.gd`): `_echt`, `_tikken`, `_weg_en_terug` en `_draai`. `_echt` kan ook meten hoe lang het kind achter elkaar alleen maar kijkt (`Kijkt` in `echtproef.gd`): in hoofdstukje 2 tot en met 5 is dat hoogstens 20 tellen, en langer dan 25 mag het daar niet worden. `_vooruit` kijkt naar wat er vast klaargezet wordt. Een nieuw hoofdstukje krijgt ze allemaal. (Soms staan er een paar samen: bij 5 zitten de laatste drie van de rust-stand in `_stil`, bij 3 zit het tikken in `_anders`, en bij 5 in `_hints` en `_spelen`.)
- **De tabellen uit `VERHAAL.md`** ("Waar je op kunt tikken", "Als het anders loopt", "Hints") staan in `test_h2_anders.gd` en `_hints`, `test_h3_anders.gd`, `test_h4_tikken.gd`, en `test_h5_hints.gd` met `_spelen`.
- **Een kind dat alles door elkaar doet** (`zwerfproef.gd`), voor elk hoofdstukje met meer plekken of taken: `func test_door_elkaar(): for z in 20: await _zwerf(3, z)` laat twintig kinderen rondtikken, weggaan en terugkomen, en ze moeten er allemaal uitkomen; `_volgt_de_hints(3)` is een kind dat doet wat Stip aanwijst; en `_alle_standen(3)` loopt zonder toeval alles af: elke stand waar het hoofdstukje in kan komen, met alles wat het kind daar kan doen, en vanaf elke stand moet het einde te halen zijn.
- **De plekken en de figuren** (`test_kade.gd`, `test_plein.gd`, `test_werkplaats.gd`, `test_dak.gd`, `test_figuren.gd`): past de letter over zijn ding, raakt een vinger wat hij lijkt te raken, en is er overal ruimte. `test_reis_kaart.gd` en `test_reis_slot.gd` lopen langs elke plek die er is.
- **Schrijven:** `test_schrijver.gd` en `test_schrijf_*.gd` kijken naar het oordeel, het tekenvlak op een bord en de lucht, met de nagemaakte kinderhand (`kinderhand.gd`); `test_bordwerk.gd` en `test_toeter.gd` naar wat de regie ermee doet, en `test_bord_echt.gd` in echte tijd. Een proef met een regie op een plek maar zonder hoofdstukje begint met `Toneelproef` (`toneelproef.gd`).
- **De ruimte op het scherm:** `test_balk.gd` en `test_balk_echt.gd` (hoe de balk, de plek en het tekenvlak het scherm delen, ook als het toestel draait en als de film uit is).
- **Letters en hokjes:** `test_schrift.gd`, `test_hokjes.gd` (ze groeien nooit aan elkaar) en `test_lange_namen.gd` (elke letter met een lange naam, voor de verhalen die komen).
- **Praten en roepen** zonder hoofdstukje, met elk soort kind: `test_roepen*.gd` en `test_praten*.gd` (`roepplek.gd` zet een plek klaar, `kind_oor.gd` is een kind dat even nadenkt, `roepproef.gd` doet het in echte tijd, en `letterproef.gd` kijkt of er niemand half achter de grote letter staat), en `test_samen_roepen*.gd` op alle vier de plekken (`roepboek.gd`).
- **Rondlopen en bewaren:** `test_reis*.gd`, `test_tas.gd` en `test_staat.gd`, met het nagemaakte hoofdstukje in `tests/nep/` en plekken die alleen in de proeven bestaan.
- **Weggaan en terugkomen**, door het hele spel heen: `test_h<n>_weg_elk_beeld.gd` gaat vanaf elk bewaarpunt op elk beeld weg. In `test_heel_spel.gd` springt een kind van raampje naar raampje, en laadt de bladzijde steeds opnieuw; `test_heel_spel_echt.gd` doet dat in echte tijd. `test_oude_spellen*.gd` openen wat eerdere uitgaven bewaarden.
- **Bijten ze nog?** `python3 gereedschap/spel/stukmaken.py` maakt in een kopie steeds een ding stuk, ruim vierhonderd na elkaar, en dan hoort er een proef rood te worden. Alles duurt een paar uur. Met `-v` stopt hij bij de eerste proef die het merkt, en begint hij met wie het de vorige keer merkte: dan is het een klein uur. Met `-d 1/2` op de ene computer en `-d 2/2` op een andere gaat het in delen. Doe dat als je aan de regie of aan de proeven zat, en zet elke fout die je herstelt erbij.

In een browser, op een bouw (`bouw.sh`):
- `node gereedschap/spel/speel.mjs` speelt een bouw, of de echte site, in een browser zonder scherm, met een vinger. `--hoofdstuk 3` begint daar, en `--verder` speelt na het slot door naar het volgende. `--oor geen`, `--zwijg` en `--mis` zijn andere kinderen, en `--door-elkaar 7` is een kind dat doet waar het zin in heeft, ook weggaan en terugkomen (een ander getal, een ander kind). `--foto <map>` maakt van elke stap een foto: bekijk die ook echt. Met `--oor echt` roept het kind hoorbaar (`mond.mjs`) en luistert het echte oor. Met `--wachtspel` speelt het eerst het spelletje op het wachtvel; zet er `--net 1` (MB per tel) en `--traag 4` bij, dan duurt het laden zoals op een gewone telefoon.
- `andere-browser.mjs --in firefox` of `--in webkit` speelt hetzelfde in een andere browser, ook met `--verder`. WebKit is de motor van Safari, dus van elke iPhone en iPad: doe dat voor elke uitgave, met `--oor echt`.
- `maten.mjs` zet een scherm op alle maten naast elkaar.
- `bezoek.mjs` kijkt of het spel terugkomt zonder internet, of iemand met de vorige uitgave vanzelf de nieuwe krijgt (geef hem twee mappen), of het goed gaat als de lijn wegvalt of traag is voor het tweede pakket er is, en of het ook begint in een browser die niets mag bewaren. Draai hem voor elke uitgave, met een debug-bouw.
- `leesmijfotos.mjs` maakt de foto's van het spel in `README.md` opnieuw: een nagedaan kind speelt alles, en op achttien momenten komt er een foto. Doe dat als er iets anders uitziet dan toen, en bekijk ze daarna.
- `nepbouw.sh` maakt een bouw met het nagemaakte hoofdstukje van de proeven erin, als hoofdstukje 2 en 3. `roepstukje.gd` is een ander klein hoofdstukje, met alles van roepen achter elkaar: leg het in een kopie van het spel neer als `verhaal/hoofdstuk1.gd` (met `roepplek.gd` erbij) en je kunt het in een browser spelen.
- **Hoe het klinkt:** `speel.mjs --geluid <map>` neemt op wat er uit de luidsprekers komt, met de naam van elk geluid erbij (een debug-bouw), en `gereedschap/geluid/meng.py <map>` meet het na: stemmen door elkaar of afgekapt, een stem of een eerste letter die onder iets anders verdwijnt, een klik, te weinig rust, een stilte. `--verloop` zet alles op volgorde, om naast het verhaal te leggen; `--mp3` maakt er een stukje van om te beluisteren. Doe dat na elke verandering in wie wanneer praat, op een computer die verder niets doet: is hij druk, dan worden de rusten langer dan ze zijn.
- `node gereedschap/spel/onderbroken.mjs` pakt midden in een zin het geluid af (een telefoontje, wegklikken) en kijkt of er geen woord verloren gaat, en gooit op drie manieren de verbinding met de opslag dicht: dan moet het spel gewoon blijven bewaren, ook als de browser er niets van zegt, en ook als er pas na een herlading weer een verbinding is. Ook met `--in webkit` en `--in firefox`.
