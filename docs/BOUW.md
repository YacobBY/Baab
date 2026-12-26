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
| regie | `kern/regie.gd`, en in `kern/regie/`: `reis.gd` rondlopen en onthouden, `wachten.gd` waar het verhaal op wacht, `haven.gd` de bootjes, `slot.gd` het einde, `praten.gd`, `roepen.gd`, `bordwerk.gd` alles wat het kind schrijft, `meekijkers.gd` wie er opkijkt als er een letter landt, `tuinwerk.gd` en `tuin_*.gd` de spelstukken van verhaal 2 (vegen, groeien, lichtjes ruilen, een gat, instappen), elk in een eigen bestand, en van verhaal 3 `boek.gd` het grote boek en `tweewoorden.gd` twee woorden op een bord lezen, en `wijzerwerk.gd` een gat dat de rest van zijn woord meebrengt; en `ui/grootboek.gd` en `ui/boekblad.gd` | hoe elk ding gaat; een hoofdstukje gebruikt alles via `r` |
| onderin | `ui/paneel.gd`, `ui/ballon.gd`, `ui/portret.gd`, `ui/stipje.gd`, `ui/glinster.gd`, `ui/plank.gd`, `ui/kleintje.gd`, `ui/boekje.gd` | de balk met de tas en de ballon, ingedeeld naar hoeveel plaats er is; wie er praat; Stip van dichtbij op haar plank onder een bord; en het kleintje van Waaw dat ergens heen kruipt |
| wereld | `schermen/wereld/`, `schermen/slapers/`, `kern/platen.gd`, `kern/hup.gd`, `los/` | rondlopen en dingen aantikken; geleend van Leesspel, zo weinig mogelijk veranderen. `slapers/` is wat een slapend dier op en boven zijn kop heeft, en `los/` zijn kleine plaatsvervangers voor wat Leesspel daar verder nog heeft |
| schrift | `kern/schrift.gd`, `kern/woorden.gd`, `kern/woorden.json`, `ui/bord.gd`, `ui/letterfiguur.gd`, `ui/letterwissel.gd`, `ui/plekjes.gd`, `ui/opschrift.gd`, `ui/naambordje.gd`, `letters/`, `gereedschap/woorden/`, `gereedschap/letters/` | Arabische woorden tekenen, letter voor letter oplichten, lichtjes los, hokjes; letters met ogen; en de letters op een bord dat in een plek hangt |
| schrijven | `kern/schrijver.gd`, `kern/letters.json`, `kern/streken.gd`, `ui/tekenvlak.gd` met zijn shaders `ui/tekenvlak*.gdshader`, `ui/tekenvlak_kind.gd` (leeg: dan gaat het inlezen in kleinere stukken), `ui/tekenlicht.gd`, `ui/tekengrond.gd`, `ui/tekenbord.gd`, `ui/toeter.gd`, `ui/eigenbord.gd`, `ui/damp.gd` met `ui/damp*.gdshader`, `ui/letterplant.gd`, `ui/druppels.gd`, `gereedschap/streken/` | een letter schrijven met je vinger en het oordeel; een heel bord onder de hand, de toeter, je eigen bord met de kwast; een beslagen raam, en een letter die groeit |
| plekken | `plekken/`: `kade`, `plein`, `werkplaats` en `dak`, voor verhaal 2 `heuvel`, `tuin` en `tuinhuis`, en voor verhaal 3 `grotetrap`, `leeszaal` en `markt`, elk met zijn bron in `gereedschap/kunst/plekken/`; `ui/bootje.gd` | waar het verhaal speelt, en de zeilbootjes. In `dak/` staan ook `stadslichtjes.gd` (de lichtjes in de stad), `lantaarn.gd` (bootjes heel ver weg in de nacht) en `kijkgat.gd` (wie achter een rand vandaan komt), in `tuinhuis/` `avondzon.gd` en `verre_lantaarn.gd`, in `leeszaal/` `zaallicht.gd` (donker, aan, middag), en in `markt/` `marktdag.gd` (de markt gaat open en dicht) |
| beeld | `beeld/`, `web/icoon-192.png`, `web/icoon-512.png`, `web/wacht.png`, `gereedschap/kunst/` | het beginscherm, wat je door de poort ziet, de plaatjes van licht, spullen, knopjes, bootjes, en de dieren |
| geluid | `kern/geluid.gd`, `geluid/`, `gereedschap/geluid/` | geluidjes, de lagen die rondlopen (de zee, de nacht), en stemmen afspelen |
| stemmen | `stem/nl/`, `stem/ar/`, `gereedschap/stem/` | de opnames: het Nederlands van de dieren, en het Arabisch (`gereedschap/stem/arabisch/`) |
| oor | `kern/oor.gd`, `../oor/` | luisteren (`oor/LEESMIJ.md`) |
| pagina | `web/`, `kern/brug.gd`, `kern/straks.gd` | de webpagina eromheen: `shell.html` laadt het spel, `brug.js` praat ermee, `straks.js` haalt de pakketten op die later komen (hoofdstukje 2 en verder, en verhaal 2), `toestel.js` (geluid op een iPhone, terugknop, volledig scherm), `opslag.js`, `waker.js` en `sw.js` (bewaren, spelen zonder internet, een nieuwe versie), en `wachtspel.js` met `wachtletters.js` en `wachtnamen.js` (het spelletje terwijl er geladen wordt) |
| bouwen en proeven | `gereedschap/godot/`, `gereedschap/spel/`, `tests/` | de kleine Godot, de webversie maken en in pakketten splitsen (`splits.py`), de proeven en de proefspeler, en `zet-online.sh`: een nieuwe uitgave op de site. Wanneer dat mag staat in `AGENTS.md`, "Veilig" |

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
await r.schrijf("baa", "los", "gleuf", [zinnen])      het tekenvlak, tot de letter er staat. Daarna thuis("baa") (een speldje op de tas) of spring_in_het_bord(i). Nog een rij erachter = wat Stip zegt
                                           als de romp er staat (["en_zijn_jojos"]); zonder vraagt ze naar zijn lichtje, of zijn lichtjes
await r.lees("baab", voorgedaan) -> String "goed" (het oor hoorde het woord), "stem" (het hoorde iets) of "hand". Het bord komt met toon_bord(woord, standen), en gaat met sluit_bord()
                                           Blijft het kind stil, dan schrijft het de eerste letter. Vanaf verhaal 3 niet als het dit bord in dit hoofdstukje al las, of er net een letter op schreef
await r.antwoorden() -> bool               iemand vroeg iets, en het kind zegt wat het wil: true = er klonk een stem. Stil, of geen microfoon: false, en het verhaal gaat net zo goed verder
await r.kies_letter("jamien", 1, {"ook": {"sien": "jasaar"}, "zinnen": [...], "anders": "...", "denkt": f}) -> String      de wijzer: een gat waar twee letters passen, en
                                           achter elke letter springt in hetzelfde beeld de rest van zijn eigen woord erbij. Geeft wie het werd; daarna r.lees(r.bord.woord, false).
                                           denkt = f(letter): denkt het kind nog na, dan komt die om de beurt voor elke letter, en fluistert het bord dat woord
await r.kies_puntje("tamr", 0, {"tandje": true, "kaal": [1], "anders": {"noen": "namir"}, "zinnen": [...], "zeg": f}) -> int      de dadelkraam: het tandje staat er al, en het kind kiest
                                           hoeveel lichtjes erop komen. Een maakt er namir van (dat hupt er weer af), twee tamr. kaal = daar hangt het klinkerteken van de keuze af
await r.lees_twee("man_anta", 1) -> String   hetzelfde met twee woorden op een bord. Het tweede doet het bord eerst voor (0 = het eerste, -1 = geen van beide). Ze mogen ook een voor een
await r.vraag_jij() -> String              het kind zet het laatste streepje van het bord van de leeuw: boven Taa voor een jongen (anta), eronder voor een meisje (anti). Het streepje doet het voor, met
                                           Nabil en Rana ernaast, de leeuw vraagt het, en het bord zegt wat er staat; dan hangt het er groot. Zet het kind niets neer, dan wordt het
                                           anta, en zegt niemand er iets van. Koos het al eens, dan vraagt niemand iets, en hupt het streepje zelf.
r.jij("man_anta", "man_anti") -> String    het eerste tegen een jongen (en als niemand het weet), het tweede tegen een meisje: await r.groet("leeuw", r.jij("man_anta", "man_anti")). Zonder iets
                                           erin "anta" of "anti". Tegen de leeuw, en tegen wie je niet ziet, gewoon "man_anta"
await r.jij_hupt("anta", "leeuw_is_een_hij")      op het grote bord hupt het streepje boven Taa; staat het er al, dan gebeurt er niets, en blijft die zin weg
await r.stap_in_het_bord("kitaab", 0, {"al": [2, 3], "zinnen": [...]}) -> bool      een letter doet voor hoe hij in dit woord staat: los naar zijn plek, zijn krul weg en zijn arm omhoog, en hij hupt er
                                           weer uit. al = wie er al goud staat. Het bord blijft hangen: daarna r.schrijf_bord("kitaab", ...)
await r.bord_uit_de_tas("deksel", "laa") -> bool      iets uit je tas wordt een groot bord, klaar voor r.lees(). await r.bord_in_de_tas() = en weer terug (kern/regie/uitdetas.gd)
await r.ding_zegt("koektrommel", "laa")    een ding schudt en zegt zijn eigen woord, zonder bord. Voor elke tik: r.grapjes["koektrommel"] = r.ding_zegt.bind("koektrommel", "laa")
r.grapjes["baliebord"] = r.jij_bord.bind("baliebord")      een tik op het bord in de plek: het leest zichzelf voor. Nog een tik, en het kind mag het streepje opnieuw zetten (kern/regie/jij.gd)
r.lees_bord("ranaa")                       voor r.grapjes: een bord in de plek dat licht geeft komt bij een tik naar je toe en leest zichzelf voor. Het verhaal blijft gewoon wachten
r.naamdier("tuinhuis/dana", "daanaa", "dana_naam")     een dier dat een letter is (Dana, Yasmin, Moenier), waar je ook r.grapjes zet: een tik en Stip zegt zijn naam, nog een tik binnen acht
                                           tellen en er hangt een bordje van licht bij. Zet hem dan niet ook in r.grapjes; zijn geluid staat bij het ding in plek.json
await r.naambordje("daanaa", "tuinhuis/dana")          dat bordje: het leest zichzelf voor (letters, stukjes, woord) en gaat na vijf tellen weg. Alleen als alle letters van de naam thuis zijn, en
                                           alleen als het verhaal op het kind wacht: gaat dat verder, dan is het meteen weg. De namen staan in NAMEN in spel.py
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
r.zoom("nest")   r.zoom("")                van dichtbij, en weer gewoon. Was het beeld al dichtbij, dan schuift het naar het andere stuk. In <plek>.json staat `zoom`: [x, keer, zoveel kunstpixels boven uit beeld op een tablet, en op een telefoon]
r.kijk_naar("poort")   r.kijk_naar_ons()   jij en Stip kijken ernaar en Stip wijst; en dan weer naar het kind
await r.loop("maatje", "stip_nest")        jij of Stip loopt naar een staplek
r.grapje("ketel")   r.geen_grapje("raam")  het grapje van een ding, nu; en dit ding doet er geen meer (zet dat in de functie van de plek)
await r.toon("krab", [{"beeld": "krab#loopt0", "schuif": [-13, 1], "ms": 85}, {"geluid": "plop"}])      een ding speelt een filmpje, beeldje voor beeldje
r.brom()   r.wakker("fornuis")             de slapende letters op de borden van deze plek brommen; en alle letters op dit bord zijn wakker
```
Haal een dier na `r.zet(...)` opnieuw op met `r.wereld.dier("rana")`: er staat dan een nieuw beeld.

Daarnaast heeft het `static func vooruit() -> Array[Callable]`: wat er straks in beeld komt, in stukjes van een beeld. `Hoofd.laad_vooruit` zet die klaar, achter wat er te zien is: terwijl het spel nog laadt, en tijdens het slot van het vorige hoofdstukje. Zo blijft het beeld er later niet op hangen. Tikt het kind al op verder als dat nog bezig is, dan houdt het op; de grote scripts die er dan nog niet zijn leest `Hoofd.speel` in achter het dichte doek. In verhaal 2 begint het klaarzetten al aan het begin van het slot, en komt wat er dan nog over is tijdens het verhaal, stuk voor stuk: als er iemand praat of het verhaal op een tik wacht, niemand loopt, en het kind niets onder zijn hand heeft (`_zet_de_rest_klaar`). Een stuk mag daarom niet rekenen op wat er op dat moment te zien is, en niet langer duren dan een paar beelden: maak er liever twee. Zet iets klaar in de maat die het straks krijgt (`Regie.maten`), anders helpt het niet. Hoofdstukje 1 zegt met `EERST_KLAAR` hoeveel stukken er voor het beginscherm klaar moeten staan (wat er meteen achter de deur ligt); de andere komen als het kind al naar de deur kijkt. Een stuk krijgt de `Control` waar het zolang in hangt, en verandert niets aan wat het spel onthoudt. Voor plekken en dieren is er `Reis.vooruit(["werkplaats", "plein"], ["baba", "rana"])`.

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
          hoe hij begint: tik:<ding> · dier:<wie> · geef:<ding>><wie> (dan zit dat in de tas) · bootje:<letter> · tas:<ding> (een tik op iets in de tas) · vanzelf (zodra het kind er is). Alles over .na .zegt .gloeit
          .hoeft_niet .tenzij .brengt .los en .anders_vanzelf staat bovenin wachten.gd
await r.naar("kade")                              het verhaal brengt jou en Stip er zelf heen

r.zet("nabil", "nabil_opzij")   r.zet("nabil", "kade/nabil_kruk", {"plaat": "nabil@kruk"})      een dier hier, of op een andere plek. r.zet("nabil", "", {"plaat": "nabil"}) = alleen een ander vel
await r.loopt("nabil", "kade")                    naar een staplek; heet een uitgang zo, dan het beeld uit      r.weg("nabil")      r.houding("rana", "zit")
r.zet("zusjes", "heuvel/muur")   r.loopt("zusjes", "tuin")   r.houding("zusjes", "zit")   r.weg("zusjes")      Noera en Yara samen: op noera_muur en yara_muur. Bij r.loopt wacht je op allebei
await r.springt("rana", "karretje", "rana_muur")  met een boog, van een dier, een ding of een punt (kunstpixels) naar een staplek. Stond het dier er nog niet, dan staat het er daarna. Ook "zusjes"
await r.samen([f, g])                             deze stukken tegelijk; verder als ze allemaal uit zijn
r.beeld("plein/deur", "deur#open")   r.toon_ding("ketel", false)      een ding, hier of ergens anders
await r.krijg("kwast", "baba")   await r.geef("pet", "nabil")   r.ruil("ketel", "ketel_vol")      in de tas, eruit, en iets wat in de tas verandert. Van en naar: een dier, een ding of een punt
await r.tik("tas:briefje", hints)                 het verhaal wacht op een tik op iets in de tas; het gloeit daar. Je krijgt "tas:briefje" terug, en zo heet het ook in stand()
await r.kleintje("tak", r.toeter_in_beeld(), true)      het kleintje van Waaw kruipt van hier naar daar: een dier, een ding, een plant ("plant_4"), een punt, of iets op het scherm. true = daar krult het zich
                                                  op tot een oe-krul, zo groot als een letter; dan komt de gleuf. Zit op dat ding het `kleintje` van de plek, dan gaat het daar zitten, en blijft het er
r.zet_bootje("noen", "lucifers", 0, false)   await r.uitladen(await r.vaart_binnen("noen", 0))      een bootje op zee, of aan de kade als het al binnen was; false = zonder doek. En zijn lading in de tas
await r.uitladen(b, "bankje")                     de lading is te groot voor de tas: ze vliegt van het dek naar het ding `bankje` op de plek, dat daar tot dan nog niet stond, en blijft er
r.avond = true                                    het is nacht, op elke plek
await r.slot()                                    het einde, op de plek zelf: het wordt rustig, de letters zwaaien boven de dieren, en dan "verder" en "nog eens"
```
- **De tas en het slot vanaf verhaal 2.** Zodra `Staat.nu` 6 of hoger is staan de letters in twee rijen (`Paneel.rijen()`): boven die van verhaal 1, onder die van dit verhaal, elk van rechts naar links in de volgorde waarin ze thuiskwamen. De spullen, hoogstens drie, liggen naast de bovenste rij; op een lange telefoon op een eigen rij daarboven. De balk is zo een heel hoofdstukje lang even hoog, 46 eenheden hoger dan in verhaal 1. Aan het eind zwaaien ze net zo, en staan de twee knoppen in de balk, naast de ballon: zo blijft iedereen op de plek te zien, ook wie helemaal vooraan staat. De onderste rij begint daar minstens een halve letter verder dan de bovenste. Hangt Baa recht boven Taa, dan staan er drie lichtjes in een driehoek boven een kom, en dat is een andere letter; let daar overal op waar letters onder elkaar staan. Passen alle acht naast elkaar (op een tablet), dan is het een rij: daar is weinig lucht, en de onderste rij zou over de zeilen en de borden hangen. De letters voor `vooruit()` maak je met `LetterFiguur.maak(l, Slot.hoog(bij.size.x, 2))`: in twee rijen zijn ze wat kleiner.
- **Wat de reis onthoudt:** alles wat je met `r.zet`, `r.weg`, `r.loopt`, `r.houding`, `r.beeld`, `r.gewoon`, `r.toon_ding`, `r.sluit`, `r.open` en `r.vaart_binnen` deed. Komt het kind terug, dan staat het weer zo; ook volgende week. Wat je rechtstreeks met `r.wereld` of met `r.toon` doet niet.
- **Tussen twee taken is er niets groot in beeld.** Laat een taak een bord, een tekenvlak of een letter met ogen staan, dan is dat weg voor de volgende begint. Moet het bord nog ergens heen (het bord van Nabil, in hoofdstukje 5), doe dat dan nog in dezelfde taak, na `r.af(<naam>)`.
- **Een taak is alles of niets.** Gaat het kind er middenin uit het spel, dan begint hij opnieuw, met de tas en de plek van toen. Maak een lange taak dus liever twee: na elke taak kan een kind stoppen. Wil je eerder bewaren, zeg dan zelf `r.af(<naam van de taak>)`.
- **Weglopen.** In een taak kan het kind alleen weg als die op een `r.tik` wacht. Tikt het op een uitgang terwijl er iets gebeurt, dan loopt je dier er vast heen, en gaat het erdoor zodra het verhaal weer wacht (hoogstens vijf tellen later). Uit een losse taak (`.los()`) mag het altijd weg: dan is `r.gestopt` heel even waar.
- **Hints** weten waar het kind is: eerst op welke plek het moet zijn (`waar_zin` in `reis.gd`; zet die zin er niet zelf bij), dan die van de taak, en dan wijst Stip het ding aan, of de uitgang erheen, en zegt ze haar vraag (`.zegt`) nog eens, of anders haar laatste hint. Ze gaan over wat er op deze plek te doen is, en anders over de eerste taak van de lijst.
- **Zeg meteen waar het verder kan** als er iets af is, of als iemand zegt wat er nog mist: `r.af("ketel")`, en dan `await r.zeg(r.wachten.wijs_verder())`. Dat is de eerste hint van wat er nu te doen is, dus het klopt in elke volgorde. Blijft het kind daarna stil, dan komt de volgende trede.
- **Een lang stuk praten breek je** met iets kleins dat bij het verhaal past: het raam waar iemand op klopt, de kwast die Baba je voorhoudt. Dat is een gewone tik, met `.anders_vanzelf()`: doet het kind niets, ook niet na alle hints, dan gebeurt het vanzelf, en mist het niets. De proeven `_echt` tellen hoe lang een kind alleen maar kijkt. Midden in een taak gaat het zo: `if not await r.lok("tik:glas", _glas_rinkelt): return` (ook `"dier:nabil"` en `"bootje:waaw"`). Om de anderhalve tel doet `_glas_rinkelt` iets waar je op wilt tikken, en na vier tellen stilte gaat het vanzelf verder.
- **Vier keer hetzelfde verveelt.** Doet het kind een paar keer achter elkaar hetzelfde (vier planten, vier letters in de lucht), laat er dan elke keer iets anders gebeuren: wie er meedoet, waar het op tikt, of het beeld van dichtbij is of juist niet. Boven `_plant` in hoofdstukje 7 en boven `_komt_thuis` in hoofdstukje 10 staat het in een rijtje.
- **Klopt het script niet** (een taak wacht op iets dat nooit komt, een staplek bestaat niet, het kind kan ergens niet komen, een stuk blijft steken), dan staat er een fout in de console, en komt een kind er toch uit.
- **`r.grapjes`** werkt ook voor een dier, en is per plek: zet het in de functie van die plek.
- **Twee uitgangen op dezelfde plaats** (de poort op de kade: in verhaal 1 ligt het plein erachter, in verhaal 2 de heuvel) mogen, met hetzelfde `vlak`. Er is er dan maar een: die naar een plek die het hoofdstukje kent (`r.plekken`, of met `r.sluit`), en anders de eerste. `r.reis.uitgangen("kade")` zegt welke er zijn; vraag het daar, en niet aan `plek.json`.
- **Een plek om heen te lopen** heeft in `uitgangen` bij elke uitgang `naar` staan, en op die andere plek een uitgang terug: bij de `loop` daarvan kom je binnen. Een ding dat midden in het vlak van een uitgang staat (een deur) hoort bij die uitgang. Geef Stip een plekje `stip_<uitgang>`, waar ze wijst zonder iets te bedekken; anders gaat ze ernaast staan. `test_reis_kaart.gd` en `test_reis_slot.gd` lopen vanzelf langs elke plek die er is.
- **`r.kade`** zijn de punten van de plek waar het kind nu is; `r.punten` is hetzelfde.

**Voor elk hoofdstukje, met een of met meer plekken:**
- **Een nieuw hoofdstukje** vraagt: het script (dan gaat zijn raampje op het beginscherm vanzelf open), zijn borden in de tabel bovenin `gereedschap/woorden/spel.py`, zijn zinnen, wie er praat in `figuren` in `ui/portret.gd`, de proeven onderaan, en een plek met `<plek>.json` en met wat er op een lange telefoon boven te zien is (`bouw_boven()` in `plek.gd`). Zet in `gereedschap/kunst/plekken/<plek>/plek.gd` bij `staan` voor elk ding dat Stip aanwijst een plekje `stip_<ding>`, waar ze niets bedekt (daar blijft ze staan, ook als er vlakbij iemand staat; ergens anders doet ze dan een stap opzij), en bak de plek opnieuw; `plek.json` zelf verander je nooit met de hand.
- **De nummers lopen door.** Elk verhaal heeft vijf hoofdstukjes (`Staat.PER_VERHAAL`): 6 tot en met 10 zijn die van verhaal 2, 11 tot en met 15 die van verhaal 3, en `Staat.verhaal(7)` is 2. Wat er aan het begin van een hoofdstukje al is staat in `BEGIN` in `staat.gd`: de letters thuis, de tas, en de klinkertekens die het kind kent.
- **Een verhaal erbij** vraagt verder: het woord op de deur (`WOORD` in `titel.gd`; daar is nu plaats voor twee verhalen), en wat er alleen van dat verhaal is in `splits.py`. Vast op verhaal 1 staat nog `kijkje.gd`: dat is alleen het slot van hoofdstukje 1.
- Elke letter die op een bord gevraagd wordt heeft een zin nodig: `hoi_<letter>_kijken` en `bord_wacht_op_<letter>`.

### Praten en roepen (`kern/regie/praten.gd`, `kern/regie/roepen.gd`)
Een hoofdstukje gebruikt alles hiervan via `r`; bovenaan die twee bestanden staat hoe het precies gaat.
```
await r.zeg("nabil_kan_niet_weg")            wie er praat staat in zinnen.json. Baba, Rana en Nabil: het dier op de plek kijkt naar jou en zijn mond gaat, met zijn portret naast de
                                             ballon. Staat het met zijn rug naar ons (`achter_om`, `leest`), dan kijkt het om zolang het praat of groet. Doet het iets anders (het zit, het
                                             wijst), dan blijft het dat doen, en wipt het een beetje
r.laat_praten("baba", f)                     hij staat niet op de plek maar is wel te zien (in zijn raam): f(ja) beweegt daar zijn mond. Zonder f houdt dat op
await r.groet("nabil", "marhaban")           hij zwaait, buigt of springt, en in de ballon staat hoe je het zegt. Opname: ar/groet_<id>_<wie>, anders ar/groet_<id>; is er geen, dan is het 1,5 s stil.
                                             "rana@weg" = je hoort haar, maar er staat nog niemand naast de ballon. "zusjes" = Noera zegt het en Yara doet mee, en Rana ook als ze erbij staat:
                                             ar/groet_<id>_zusjes. Los mag ook, met dezelfde stem: r.groet("yara", "anaa_jaaraa")
                                             "rana@vol" = met haar mond vol dadels: eerst ar/groet_<id>_vol_rana, en is die er niet, dan haar gewone. Zo met elk pak
await r.fluister("naar", "fornuis")          een ding of een dier zegt een leeswoord zacht in stukjes: "naa… r". Vanaf dan doet het dat bij elke tik, ook tijdens het schrijven
await r.roepen("raa", bij) -> String         zelf een letter herkennen, met de hele ladder: "goed", "stem" of "hand". Daarna roept de letter zichzelf. `bij` = een Control of Rect2 waar hij te zien
                                             is: dat blijft vrij als het tekenvlak komt, en de geschreven letter springt erheen. Zonder `bij` wordt zijn speldje op de tas groot, zoals bij wek()
await r.wek(["baa", "alif"])                 een rijtje: het speldje wordt groot, het kind roept, en die letters op alle opschriften van deze plek worden goud, met een lichtje van `toren.top` in de
                                             json van de plek (binnen: uit het ding `raam`). wek(["noen"], true) = het kind schreef hem net; het tekenvlak mag nog openstaan
await r.maak_wakker("raa")                   hetzelfde zonder roepen
await r.roep_bootjes(["alif", "raa"]) -> String      welk bootje er komt. De eerste is die het verhaal nodig heeft. Zoomt zelf in op `zoom.zee`. Vraag daarna de rest: dat hoort bij hetzelfde rijtje.
                                             Neerzetten en binnen laten varen doet de haven (`kern/regie/haven.gd`)
```
- **Wie van de drie zusjes praat zie je vanzelf:** staan er van Rana, Noera en Yara meer dan een, dan stapt wie er praat zes kunstpixels naar voren en wipt op, en gaat daarna terug. Zit of loopt ze, dan niet.
- Een groet en een fluistering zijn ook gewoon zinnen: `r.zeg(["groet:nabil:marhaban", "hallo_nabil"])`, `r.tussendoor(["fluister:naar:fornuis"])`.
- **Wat er van het kind gevraagd wordt** (`r.gevraagd`, de laatste zin van het verhaal) blijft in de ballon staan zolang het oor open is, ook als een ander dan Stip het vroeg en ook als er daarna nog iemand iets zei. Laat dus altijd iemand het vragen voor je `roepen`, `wek` of `roep_bootjes` aanroept: «Roep zijn naam!» is er altijd goed voor. `r.lees` vraagt het zelf als nog niemand dat deed: «Nu jij.» `test_vraag_in_de_ballon.gd` kijkt het na in elk hoofdstukje.
- **De grote letter van je tas staat voor niemand.** Op een tablet schuift het toneel er zover voor omhoog als kan zonder dat er een bord of een dier uit beeld gaat, en wie er dan nog half achter staat, of er met een tik achter loopt, doet een stap opzij (`maak_plaats()` in `wereld.gd`). Wat telt is de echte vorm van de letter (`LetterFiguur.bedekt(p)`). Zet jullie in het script toch vast zo neer dat er plaats voor hem is.
- **Een tik op een dier:** het zegt zijn laatste zin (of groet) nog eens; niet in de les, niet als het kind mag roepen, en niet als `_wacht` zelf op die tik wacht.
- **Een tik op Stip terwijl het kind mag roepen** haalt de volgende hulp naar voren: eerst de naam, dan het tekenvlak. Dat werkt ook als de grote letter half voor haar staat.
- `r.opschrift(waar, woord, goud)` hangt letters op een bord van de plek. `goud` = wie er al wakker is: `"alles"`, of een lijst letters, of een lijst nummers (0 is de eerste letter, de meest rechtse: zo kan van twee Alifs er een wakker zijn). Nog een lijst erachter, ook nummers = wie nog op zijn klinkerteken wacht: `r.opschrift("brievenbus", "baried", [], [1])`. Die wordt wakker zonder, en krijgt het met `r.wakker("brievenbus")`. `await r.wek_op("bloembed", [3])` maakt alleen deze letters van dit ene bord wakker, met hun toon. `"zelf"` = het kind schrijft dit bord straks zelf (het fornuis): dan slaapt het door als er letters gewekt worden. Wat het kind er zelf wakker riep staat in `Staat.gegevens["wakker"]` (`{"plein": {"baa": 2}}`, met het hoofdstukje) en komt vanzelf terug, ook na het weggaan. Speelt het dat hoofdstukje van voren af aan, dan slapen ze weer.
- **Wie is wie** staat in `PratendPortret.figuren` (`baba rana nabil nabil@kaal noera yara tuinman`). Neem voor een dier op de plek altijd `PratendPortret.plaat("nabil")`: is er nog geen plaat, dan is dat de olifant. Hoe hij er op de plek bij staat (met of zonder pet) neemt zijn portret vanzelf over.
- **Een ver bootje** is klein: `boot.maat` in de json van de plek, of een derde getal bij een punt van `vaart`: `[x, y, 1.0]`. Zolang het kind mag roepen bollen de zeilen op: 70 eenheden breed, of zo ver als er plaats is (de vier op het dak: 50), want er steekt er geen uit beeld en er valt er geen over zijn buurman. Wachten er meer naast elkaar, lees de zeilen dan van rechts naar links: samen mogen ze geen woord zijn dat je niet bedoelt, en nooit Raa met Baa erachter. Het tekenvlak eronder is minstens 200 eenheden hoog: laat bootjes dus in de bovenste helft van het beeld wachten.
- **Legt een ander het beeld** terwijl er geroepen wordt (`r.leg_anders`: de toeter van dichtbij), dan roept `roepen()` die functie aan als er een tekenvlak komt en als het weer weg is. `r.roep.in_de_lucht()` zegt of het er is en `r.roep.lucht_vak()` waar: blijf daarboven, anders ligt het over de letter die het kind moet lezen.
- `Roepen.vooruit(["baa", "alif"], punten, [["fontein", "maa'"]])` geeft stukken voor `vooruit()` van een hoofdstukje.

### Schermen (`hoofd.gd`, `kern/scherm.gd`)
**Het beginscherm** (`schermen/titel/`): een deur met het woord van het verhaal waar het kind in is, en vijf raampjes erboven. Is verhaal 1 uit, dan staat het volgende op de deur, en hangt er onder de lamp een klein bordje met het woord van het andere. Een tik, en ze ruilen van plaats; de Arabische stem zegt wat er nu op de deur staat. Is verhaal 2 ook uit, dan staat op het bordje steeds het volgende, en is het na drie tikken rond. Zit het volgende verhaal niet in deze uitgave, dan is er niets te merken. (Een voorstel: de eigenaar kiest nog.)
```
await Hoofd.nu.ga("kijkje", {...}, klaarzet) -> Scherm      een ander scherm: schermen/<naam>/<naam>.tscn. klaarzet(scherm) loopt terwijl het doek nog dicht is: zo zie je nooit een half beeld
await Hoofd.nu.vraag("ouder") -> Dictionary                 een blad eroverheen, tot het klaar is
Hoofd.nu.speel(1)   Hoofd.nu.stop_verhaal()                 verder waar het kind in dit hoofdstukje was, en anders van voren af aan      Hoofd.is_er(2)   zit dat hoofdstukje in deze uitgave?
await Hoofd.nu.laad_vooruit(2, 0.15)                        zet alvast klaar wat daar in beeld komt (`vooruit()`), met zoveel tellen ertussen; je ziet er niets van
Hoofd.verhaal_nu() -> int   Hoofd.achter_de_deur(v) -> int    welk verhaal er op de deur van het beginscherm staat, en naar welk hoofdstukje die gaat (in dat verhaal)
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
wereld.kijk_omhoog()   kijk_omhoog(false)      op een tablet: de bovenkant van de plek in beeld, en weer gewoon. Schrijven in de lucht doet dit zelf, waar de plek `lucht_lijn` heeft; na de taak gaat het terug. Met `kijk_omhoog(true, true)` blijft het zo tot je zelf `false` zegt (de borden van Baba in hoofdstukje 15)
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
Staat.tekens() -> Array             welke tekens het kind nu kent: ["streepje", "krul", "istreepje"] (a, oe, i), en vanaf verhaal 3 ook "rondje" en "vogeltje". Die uit BEGIN, en wat het zelf al schreef. Rekent met Staat.nu, het hoofdstukje
                                    dat speelt; in een proef dus eerst Staat.begin_van(7). In verhaal 1 is er nooit meer dan het streepje
Staat.las_woord("baab")             dit woord las het kind: r.lees() zegt het zelf. Staat.woorden() is elk woord dat het ooit las, in die volgorde; Staat.keer_gelezen("baab") hoe vaak
Staat.jij() -> String                zegt het spel "anta" of "anti" tegen dit kind? Staat.kies_jij("anti") zet het. In gegevens["jij"] staat "" zolang het niet gevraagd is. Alleen dit woord wordt
                                    bewaard, en alleen op dit toestel; tel het nergens, en zeg nergens wat het kind is. begin_opnieuw() maakt het weer leeg: misschien speelt er een ander kind
gegevens["planten"]                 wat er in de tuin groeit: {"1": {"wie": "noen", "lijnen": ["x,y x,y ..."]}}, per stokje, en "los". Wie hoofdstukje 7 van voren af aan speelt begint met een lege tuin
```

### Woorden (`kern/woorden.json`, gemaakt door `gereedschap/woorden/spel.py`)
```
letters.<id>:  ar, naam (uit arabisch.py), hokje (de klank in gewone letters), puntjes (0 tot 3), waar ("onder", "boven", "")
               De Alif met het vogeltje heet hier alif_vogel; op een bord is hij gewoon alif, met klinker "vogeltje"
groeten.<id>:  ar, latijn, nl      wat een dier in het Arabisch zegt; uit de tabel "In het spel" van gereedschap/woorden/GROETEN.md, met bron
woorden.<id>:  ar, teken (met het verbindingsstreepje ertussen; zo wordt het getekend), latijn, nl, leesbaar (mag een kind het lezen; false = alleen doffe letters)
               letters: [{wie, vorm (los begin midden eind), van, tot, zegt, tekst, klinker}]      van en tot = welke tekens van `teken` bij deze letter horen, met zijn klinkerteken en streepje
               hokjes:  [{tekst, letters: [nummers], klank (naam van de opname), dik}]
               plaatje  het plaatje van licht, in beeld/licht      letters.zegt = de opname van wat hij hier zegt, met zijn teken (stuk_ba); letters.tekst = hoe je dat leest (ba), voor in de
                        ballon; letters.klinker = welk teken het kind erbij schrijft: streepje (a), krul (oe), istreepje (i), rondje (geen klank), vogeltje (op Alif, met zijn
                        streepje erop), of "". Knip nooit tekst uit de naam van een opname: een lange oe heet stuk_toeoe, en
                        in de ballon staat toe
               zegt, hokjes en plaatje alleen bij een leesbaar woord; het hele woord klinkt met woord_<id>
woorden.man_anta:  twee woorden op een bord: hetzelfde, met een spatie in teken en latijn, en erbij: id, en woorden: [{woord: "man", letters: [0, 1], hokjes: [0, 1]}, {woord: "anta", ...}]
```
Een woord-id is zijn latijn (`baab`); van twee woorden met een `_` ertussen (`man_anta`, uit de tabel `SAMEN` in `spel.py`). Alles komt uit `arabisch.py` en de woordenbank; het script stopt bij een letter, teken of woord dat er nog niet mag zijn.

### Geluid (autoload)
```
Geluid.speel("plons", db)   Geluid.toon("tinkel", halve_tonen, db)   Geluid.stap()   Geluid.sfeer("zee")   Geluid.bestaat(naam)
Geluid.stem(id, db) -> bool speelt res://stem/<id>.ogg; id = "nl/<zin-id>" of "ar/<klank>". Er klinkt er hoogstens een. Is de opname er niet: false,
                            en `stem_klaar` komt toch, na ongeveer zo lang als het zou duren. db onder nul = zacht (voorzeggen, fluisteren)
signal stem_klaar(id)       Geluid.stem_duur()   Geluid.praat()   Geluid.zwijg()   Geluid.stop_geluidjes()      wat nog klinkt sterft uit
signal begint(naam, db)     er begint iets te klinken: "plop", "stem/nl/stip", "sfeer/zee". Voor een proef die op de volgorde let, en voor wie het spel opneemt
Geluid.lus("vuurtje", db)   iets dat blijft klinken over de laag van de plek heen, tot Geluid.lus("") of tot het verhaal stopt
Geluid.demp(ja)             het oor luistert: alles wordt stil, en komt daarna terug. Een stem gaat voor: die is dan toch te horen, en het oor gaat zolang dicht
```
Een plek zet haar eigen laag aan (`geluid` in `plek.json`): `zee` kade, `plein`, `binnen` werkplaats, `dak`, `heuvel` (ook bij het tuinhuis, overdag) en `tuin`. Wordt het er nacht, dan zegt het verhaal `Geluid.sfeer("nacht")`.
- **Een geluidje dat bij een zin hoort komt eerst.** Onder een stem zakt al het andere 8 dB, in 0,06 s: wie er tegelijk mee begint is niet te horen. Laat dus even los (`await r.pauze(0.4)`) wat het kind moet horen: het doek van een bootje, iemand die klopt, iets dat in de tas valt. Dan pas de zin. Zo ook als het kind goed riep: eerst het sterretje, en 0,3 tel later de naam van de letter (`STER_S`). Een letter die zijn naam gaat zeggen krijgt zijn eigen geluid met `r.eigen_geluid("raa")` en niet met `r.hoor("letter_raa")`: dan begint het op de klinker.
- **De toeter** klinkt samen met de stem, en begint op de klinker (`Geluid.KLINKER_S` later): beginnen ze tegelijk, dan is de r van "ra!" niet te horen, en om die letter gaat het. Hij staat dan 6 dB harder, zodat je hem net onder de stem hoort. Is er geen opname, dan klinkt hij alleen, meteen, en op gewone sterkte. Met Alif erachter `toeter_lang` en `stuk_naa`, zonder streepje alleen `toeter_pfff`. Kort en lang hebben dezelfde toon. Zo ook het roepbord: `roepbord_dreun` met `ar/woord_baabaa`. En op een bord begint het wijsje van een letter (`letter_alif`) een tiende tel nadat het bord zegt wat er staat (`_wijsje_erna` in `bordwerk.gd`): de d van "daa" is zacht.
- **Verder:** `ketel_rammel` (leeg), `ketel_vol` (hij loopt vol), `ketel_fluit`, `lucifer`, `vuur_aan`, `thee_schenk`, `fontein_spuit`, `wapper` (was of laken), `blub`, `kwast_streek` (twee, om de beurt), `papier`, `kast_open`, `luik_open` en `luik_dicht` (het luik, een raam, luiken op het plein), `deur_schuur` (de deur van Baba), `poort_toe` (de poort gaat zacht dicht), `roets` (van de leuning), `slurf`, `hap` (de tros bananen), `slok` (een slokje thee), `gaap` en `snurk`, `lantaarn` (een lichtje gaat aan), `lichtjes_sliert` (uit de toren, over de daken).
- **In verhaal 2:** `veeg` (drie, om de beurt) en `druppel` (twee) bij het natte raam, `groeit` (een plant, ruim twee tellen), `glijdt` en `kruipt` (het kleintje van Waaw: naar beneden, en elk stapje; `ui/kleintje.gd` doet het zelf), `gieten`, `splasj` (een hele gieter in een keer), `klimop_valt`, `plop_los` (los uit een te klein deurtje: eerst driekwart tel trekken, dan de plop), `jojo`, `klep` (van de brievenbus), `glazen` (ting, ting), `kikker`, `koe` (ver weg), `eend_kwak` (Yasmin; twee, om de beurt), `nies` (Stip: ha, tsjie; de tsjie komt na een derde tel), en `vuur_uit` (tsss). Het vuurtje zelf is een lus: `Geluid.lus("vuurtje")`, en `Geluid.lus("")` samen met `r.hoor("vuur_uit")`.

Breekt een stem een andere af, dan komt `stem_klaar` ook van die eerste: vergelijk het id. Een geluid dat er niet is blijft stil; `gereedschap/spel/namen.py` vindt ze, en ook een geluid dat gemaakt is en nergens klinkt.
Namen van Arabische opnames: `naam_<letter>` (met een hikje aan het eind), `klank_<letter>` (b, aa), `stuk_<latijn>` (open en lang: baa), `woord_<latijn>`, `groet_<id>` (of `groet_<id>_<wie>`). De dikke Taa, Haa en Zaa hebben `_dik` achter hun naam (`naam_taa_dik`), en zo heten ze overal (`letters.<id>`, `letters.json`, `oor/kaartjes.json`); Saad, Daad en Ajn niet. Knip zo'n naam dus nooit zelf in stukken: `Woorden.wie("naam_taa_dik")` geeft de letter, en `Woorden.zo_zeg_je("naam_taa_dik")` wat er in de ballon staat.

### Zinnen (`verhaal/zinnen.json`)
```
<id>: {"wie": "stip", "tekst": "Kijk. De poort is dicht.", "gevoel": "blij"}     wat er in de ballon staat en wat de stem zegt (stem/nl/<id>.ogg)
      "tekst": "Hij heet {Baa}."   "{Baab|woord_baab}. Dat is een deur."      tussen accolades zegt de Arabische stem het: de naam van die letter (naam_baa), of de opname achter het streepje; ook twee woorden samen: {Man anta|woord_man_anta}
      "vanaf": 2                                                 pas nodig vanaf dit hoofdstukje
      "gezicht": "sst"                                           zo kijkt hij op zijn portret, als dat iets anders is dan hoe hij klinkt (gevoel). De opname hoeft er niet voor over
```
In de ballon staat zo'n zin zonder accolades (`Zinnen.tekst`). Zijn Nederlandse stukjes heten `<id>-1`, `<id>-2`; `Zinnen.delen` zegt wat er na elkaar klinkt. De rust na een punt of een dubbele punt zit in die stukjes: speel ze zo achter elkaar, zonder pauze ertussen. Alleen tussen twee Arabische opnames ("{Ra}! {Naa}!") zit er geen: daar wacht de regie een kwart tel. Zijn die stukjes er nog niet, dan klinkt `<id>.ogg`, de hele zin door een Nederlandse stem. Zo is de Arabische stem later in een keer te verwisselen: alleen `stem/ar/` verandert.

`gereedschap/verhaal/zinnen.py` kijkt of elke zin hoogstens negen woorden heeft en letterlijk in `VERHAAL.md` staat, en meldt wie er nog geen opname heeft. `gereedschap/spel/namen.py` kijkt of elke zin en elke groet die de code noemt bestaat, en andersom. Een zin inspreken: `spel/stem/LEESMIJ.md`.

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
zet_welk(1)   woorden()                twee woorden op een bord: de hokjes hangen alleen onder het woord dat aan de beurt is. Wie een letter of een hokje aanwijst wisselt vanzelf
await lees_voor(["namen", "stukjes"], 1)     alleen het tweede. Zonder nummer: "woord" = eerst het ene, dan het andere, en dan samen (woord_man, woord_anta, woord_man_anta)
wijs_woord(0)   gelezen(0)             dat hele woord licht op; of het kind las het al: het blijft aan, en Stip hupt over het gat
stap_uit(i)   stap_in()                letter i staat zolang los en groot op het bord, in de vorm die hij alleen heeft: zo moet het kind hem schrijven
zet_hokje(k, sterkte)                  1 = vol · 0,5 = licht en klein · 0 = klein en leeg (een tik en het is er weer even). Het hangt er pas als zijn letters goud zijn
hokje_vlak(k, sterkte, aan) -> Rect2   waar het hangt, in kunstpixels. Licht het op, dan groeit het, maar nooit tot tegen zijn buur: het blijven losse stukjes, ook als het hele woord klinkt
zet_teken(i)                           zijn klinkerteken zakte op zijn plek en ligt er nu: het veert na, de letter hupt, en het teken gloeit even blauw   plek_van_teken(i) = waar dat hoort, op het scherm
                                       Staat van een lang stukje ("baa") de eerste letter er al met zijn teken, dan hangt er een klein hokje ("ba"). Komt de tweede, dan rekt het uit. houd_kort(k) = nog even niet, of weer terug; houd_kort(k, false) = nu
licht_deel(i, "romp")                  alleen dat deel van de letter licht op: "romp" (zonder zijn teken), "teken" (alleen dat) of "alles"   alleen([0]) = de rest gaat naar de achtergrond; alleen([]) = weer gewoon
toon_hokjes = false                    er wordt nog iets uitgelegd: de hokjes komen straks pas
ondertitel = "hokjes" | "regel" | "geen"      tikbaar = true      toon_plaatje("deur")
signal wijst(x)                        hier hoort Stip onder te staan (x op het scherm)
signal zegt(latijn)                    wat er nu klinkt: een naam, een stukje of het hele woord. Het staat zolang in de ballon van Stip. "" = het is uit
signal praat(ja)                       het bord zegt iets: dan is het oor dicht
signal getikt(soort, nr)
```
Een tik op het woord of een letter handelt het bord zelf af, zoals `ONTWERP.md` hoofdstuk 7 het zegt. Letters worden minstens 72 groot getekend.

### Letterfiguur (`ui/letterfiguur.gd`, Node2D)
De gouden letter met ogen. `LetterFiguur.maak("baa", hoog)`, of smal: `LetterFiguur.maak("taa", hoog, "begin")`; het midden van de letter ligt op (0, 0). `doe("stuiter" | "rek" | "wiebel" | "zwaai")`, `kijk_naar(p)`, `praat`, `lichtjes` (heeft hij zijn lichtje al), `goud` (of nog bleek), `vlak()`, `ruimte(zwaait)` (hoeveel plaats hij nodig heeft met zijn ogen en als hij beweegt: zo blijft hij helemaal in beeld), `bedekt(p)` (zit er op dit punt iets van hem), `await vlieg(naar, s)`.

### Schrijven in het verhaal (`kern/regie/bordwerk.gd`)
Een losse letter is `r.schrijf()` van de regie. Al het andere wat een kind schrijft gaat zo:
```
await r.schrijf_bord("naar", {...}) -> bool          een heel bord, letter voor letter, in de vorm van die plek. false = gestopt. Daarna staat het bord er groot, klaar voor lees()
      "hulp": "gleuf"                                of een rij, per letter: ["gleuf", "gleuf", "pijlen"]
      "zinnen": [["noen_smal"], [...], [...]]        per letter wat Stip zegt terwijl het kind al mag beginnen
      "streepje": "pijlen"                           het kind schrijft het klinkerteken zelf, na de letter, met deze hulp, ook per letter. Laat je het weg, dan komt het vanzelf (r.teken_landt)
      "wie": ["tas", "kind", "er", "teken"]          per letter wie hem zet: kind = het kind · tas = hij springt van de tas, met zijn klinkerteken (staan er twee naast elkaar, dan samen) · er = hij
                                                     stond er al · teken = hij staat er al, en alleen zijn klinkerteken moet nog. Laat je het weg, dan schrijft het kind alles
      "erbij": "taa"                                 deze letter springt eerst van de tas, en zit zolang smal op de rand te kijken. Schrijft het kind hem, dan zegt hij vanaf daar hallo
      "al": 2    "na": func(i)                       zoveel letters staan er al; en letter i staat erop, met alles erbij (om te bewaren)
      "volgorde": [2, 0]                             niet van voren naar achteren: eerst de laatste, dan de eerste. Voor een bord waar onderweg iets anders zou staan (samak: eerst Kaaf, dan Sien)
      "kwast": "blauw", "eigen": "nabil"             schilderen op leeg hout; bewaard als eigen bord "nabil" (boven een vogeltje springt het a-streepje vanzelf mee)      "plaatje": "slagtand" = dit licht zolang op naast het kleine bord
      "kijkers": ["schrik", "op", "juich"]           per letter wat wie eromheen staat doet als hij landt: schrikken (hij landt hard, en het bord schommelt), opkijken of juichen; "" = niets. Ligt het
                                                     tekenvlak voor ze, dan kijken ze over de rand. Het verhaal wacht er nooit op (kern/regie/meekijkers.gd). Voor een lang bord, dat vooral werk is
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
await r.toeter_doet_voor()                           hij doet het voor met het a-streepje: "r", "a", "ra!", en pfff, het waait eraf. toeter_doet_voor(true): het zakt naar onder de letter, waar het
                                                     i-streepje hoort. Laat dan meteen plaats voor allebei: r.toeter("raa", false, "istreepje", ["streepje", "istreepje"]). Daarna is het kind: toeter_streepje()
r.toeter("baa", false, "krul")                       met een ander klinkerteken: "krul", "istreepje" of "rondje"; toeter_streepje() vraagt het kind dan daarom: "boe!", "ri!"
await r.toeter_lang() -> bool                        de letter die lang maakt (Alif, Waaw of Jaa, bij het teken dat er staat) kruipt er zelf achter, en hij toetert lang; toeter_lang("pijlen", [zinnen]) = het
                                                     kind schrijft hem erachter
await r.toeter_vrij()                                vrij spelen, zo lang het kind wil: r.grapjes["toeter"] = r.toeter_vrij. Een verhaal dat op een tik wacht blijft gewoon wachten. Het kind mag elk
                                                     klinkerteken zetten dat het kent (Staat.tekens()), en daarna de letter die erbij hoort
r.toon_eigen_bord("nabil")                           het bord dat het kind schilderde komt groot naar je toe, om te lezen; als het er al is
r.eigen_bord("nabil", "kruk")                        en klein op het lege hout van een bord in de plek (<plek>.json, "borden")
```
De deur van Baba helemaal, met wat iedereen zegt: `_deur` in `verhaal/hoofdstuk2.gd`. Het tandje schrijft het kind maar een keer. Na de tweede keer Noen springt Baa uit de tas en gaat naast het bord staan, na de derde gloeit er een zacht plekje.

**Drie klinkertekens, en in verhaal 3 het rondje en het vogeltje**, en zo heten ze overal (in `Staat.schreef`, in `klaar()` van het tekenvlak, in `klinker` van `woorden.json`): `streepje` (a, met Alif lang), `krul` (oe, met Waaw), `istreepje` (i, met Jaa), `rondje` (de letter zegt alleen zichzelf) en `vogeltje` (op Alif als hij vooraan staat; zijn streepje springt mee). In `letters.json` heten hun streken `streepje_boven`, `krul_boven`, `istreepje_onder`, `rondje_boven` en `vogeltje_boven`: `Schrijver.KLINKERS`. `Schrift.klinker(woord, i)` zegt welk er bij letter i hoort, en `Schrift.zegt_hier(woord, i)` wat er dan in de ballon staat.
- **Zo komt een teken erbij** (`kern/regie/tekenkomst.gd`), elke keer hetzelfde, en steeds een ding tegelijk: `await r.teken_landt(i)` op het grote bord, of `await r.teken_landt(i, r.vlak)` ook op dat onder de hand. De letter staat er `kaal`, licht op en zegt "b"; het teken zakt op zijn plek, licht op en zegt "a"; en dan samen "ba", of "ba ... baa" als de letter die lang maakt er al staat. Dat duurt drie tot vijf tellen. Kende het kind het teken al voor dit hoofdstukje (`Staat.BEGIN`, "tekens"), dan valt het er gewoon op en klinkt alleen "ba". `schrijf_bord` en `kies_puntje` doen het zelf.
- **De allereerste keer** (hoofdstukje 1): `await r.teken_stelt_zich_voor(0)`, en als Alif er staat `await r.alif_maakt_lang(1)`. Stip zegt het dan rechtstreeks, en een tik op het bord doet zolang niets. `r.spring_uit_de_tas` laat de letter daarvoor kaal staan, en `r.spring_in_het_bord(1, false)` laat het zeggen aan het hoofdstukje over.
- **Twee letters geven elkaar een hand** (`kern/regie/handen.gd`), altijd nadat de letter landde en voor zijn klinkerteken: `await r.geeft_hand(i)` op het grote bord, of `await r.geeft_hand(i, r.vlak)` op dat onder de hand. Letter `i` en de letter erna gaan uit elkaar (`Bord.open_gat`), zijn arm wiebelt, en er lichten drie witte puntjes op. Een veeg over de helft van het gat, welke kant ook op, en ze pakken elkaar vast (`Bord.pak_vast`, `hand_klik`). Een tik telt niet: dan zwaait de arm nog eens. Na vier tellen gaat het vanzelf. Het verhaal wacht zolang op soort `hand`. Geeft letter `i` links geen hand, dan komen er geen puntjes en gaat het meteen door; veegt het kind daar toch, dan schudt die letter zijn kop, op elk groot bord en altijd.
- Waar: `schrijf_bord` met `"hand": [0]` (hoofdstukje 3), `stap_in_het_woord` met `"hand": 0` (9), `r.geeft_hand(1)` in het script van 12 (Jaa pakt Laam), `alif_maakt_lang` doet het zelf (1), en in 7 staat het in het script. Overal anders pakken ze elkaar vanzelf, met een zachte `hand_klik`. Hoogstens een plek per hoofdstukje: `Staat.hand_gegeven(nr)` onthoudt per hoofdstukje dat het gebeurd is, en dan gaat het de volgende keer in datzelfde hoofdstukje meteen vanzelf (het kind ging weg en kwam terug). `Staat.begin_van(nr)` vergeet het weer.
- `await r.zakt_in_het_woord("baa", 0, "eerste_maakt_zich_smal")`: een letter springt van de tas, hangt los en met ogen boven zijn plek, en verandert terwijl hij zakt en Stip het zegt. Het is een `LetterWissel` (`ui/letterwissel.gd`): `LetterWissel.van("baa", "los", eenheden_per_letterhonderdste)`, `await l.verander("midden", 0.4)`; (0, 0) is het nulpunt van zijn streken, op de schrijfregel.
- `await r.zeg_met_licht("r_en_a_ra", bord, 0)`: Stip zegt een zin, en elke keer dat de Arabische stem erin klinkt licht op dat bord op wat dat is: de letter, zijn teken, of samen.
- Een ander teken dan er hoort is nooit fout. De toeter zegt wat er staat ("ba!"), of er komt lucht uit als het kind dat teken nog niet kent, en dan springt het eraf. Op een bord waait het weg, en klinkt nog eens wat er hoort. In verhaal 1 is er maar een teken: daar blijft het zoals het was.
- De krul is boven een letter kleiner dan een vingertop. Daar komt het bord onder de hand dichterbij, tot hij zo groot is als een letter, en daarna gaat het weer terug. Dat gaat vanzelf.
- Bij het a-streepje kijkt het bord onder de hand omhoog. Vallen de lichtjes van de letter er dan onder af (Baa en Jaa, op een laag vlak), dan gaat het bord een stukje naar achteren, tot de hele letter er weer op staat. Bij de volgende letter ligt het weer gewoon. Ook dat gaat vanzelf. Zit er een vogeltje op Alif, dan gaat het bord zo ook naar achteren bij de letters ernaast, zolang het vogeltje anders half boven uit beeld zou vallen.
- Kent het kind al meer dan een teken, dan zegt het bord bij de letter die lang maakt het hele stukje ("toe"), en niet alleen zijn klank.
- **Het rondje en het vogeltje** komen net zo dichterbij als de krul. Is er een rondje gevraagd, dan is elke lus er een, ook met een staartje of nog een stukje open. Mag het kind zelf kiezen, dan is het pas een krul als de staart langer is dan de lus breed is; en kent het het rondje nog niet, dan is elke lus een krul, zoals in verhaal 2. Een vogeltje mag ook een 2, een z of een s zijn.
- **Op de toeter** stoot een letter met een rondje niet: `r.toeter("laam", false, "rondje")` en dan `await r.toeter_streepje("gleuf")` geeft een pufje, en "l". `r.toeter("alif")` is Alif vooraan, met zijn vogeltje: "a!", en met een i-streepje zit het onder zijn voet: "i!" Achter een rondje en achter een Alif vooraan komt nooit een letter die lang maakt. Bij vrij spelen mag Alif vooraan zodra het kind het vogeltje kent.

**Kaaf heeft twee streken:** zijn kar, en dan zijn krul (vooraan: een arm). In de gleuf wijst de pijl ze na elkaar aan. Staat de kar er en zijn krul niet, dan komt `romp_af`, vraagt Stip `en_zijn_krul`, en wacht het vlak tot hij er is, hoe lang dat ook duurt. Mag er ook een Laam komen (in de lucht), dan is een kar zonder krul alleen een Laam als hij daar beter op lijkt.

**Laam en Alif samen:** staat Alif achter een Laam vooraan, dan hebben ze allebei de vorm `knuffel` (`Woorden` zet dat zelf, ook voor de toeter): `laam_knuffel` en `alif_knuffel` zijn de twee streken van `laamalif_los`. In het lettertype is het een teken; `Schrift` geeft ze elk hun eigen helft. Zo schrijf je `laa` als elk ander bord: `{"hulp": ["pijlen", "gleuf"]}`, eerst Laam, en dan Alif van boven, schuin omlaag. Hun hokje hebben ze samen.

**Twee lichtjes** (Taa, Jaa): na het eerste wacht het vlak vijf tellen op het tweede, en gloeit waar dat hoort. Twee in een veeg telt ook. Daarna zegt Stip `stip_stip`.

Dag of nacht maakt niet uit: overdag wordt de lucht zolang een beetje donker, anders zie je het licht niet. Waar de lucht is zegt `lucht` in `<plek>.json`: [x, y, breed, hoog] in kunstpixels; staat dat er niet, dan is het de bovenste helft. Met `"lucht_lijn": true` loopt er een dunne lijn van licht, en staan alle letters daarop, even groot.

**Als het stil blijft** zegt het vak na zes tellen de naam van zijn letter, en later zegt Stip haar zin nog eens. Een tik op het speldje van de letter die gevraagd wordt laat hem even groot zien, en een tik op het kleine bord fluistert het woord nog eens, in stukjes: dat zijn de hints van hoofdstukje 5.

Voor `vooruit()` geeft `Bordwerk.vooruit(["naar", "kwast", "toeter"])` de stukjes: de woorden die het kind schrijft, en de kwast of de toeter als die voorkomt. `"toeter:baa:krul"` zet de toeter klaar met die letter en dat klinkerteken, en ook wie er straks zelf achter kruipt (`r.toeter_lang()`): een letter met ogen kost de eerste keer 11 ms, en op een trage telefoon zie je dat.

### De spelstukken van verhaal 2 (`kern/regie/tuinwerk.gd` en `tuin_*.gd`, met `ui/damp.gd`, `ui/letterplant.gd` en `ui/druppels.gd`)
```
await r.veeg("taa", {...}) -> bool                   een raam vol damp vult het tekenvlak: een druppel loopt langs de letter, en op dat spoor veegt het kind het glas voorgoed open. false = gestopt
      "beeld": "ruit/theeblad"                       wat erachter staat (beeld/spul, 270 bij 270)      "zinnen": terwijl het kind al mag beginnen   "romp": als het spoor open is
      "af": [...]                                    als de twee rondjes er zijn. Daarna staat de letter er met ogen (r.figuur), en blijft het raam open: r.weg_met_figuur() of r.thuis("taa") doet het dicht
await r.ruit_poot()                                  achter dat raam pakt een poot een glas thee weg, en schuift het andere naar voren
await r.veeg_vrij()                                  tekenen op het raam, zo lang het kind wil: r.grapjes["kasraam"] = r.veeg_vrij
r.zet_planten({...})                                 in de functie van de tuin, elke keer: de planten die er al zijn, op de stokjes uit `planten` in <plek>.json
      "slaapt": true                                 blaadjes en bloemen dicht, tot r.wek(["noen"]), of r.wakker("plant_los") voor die ene erbij. Wie het kind in dit hoofdstukje al riep is wakker
      "standaard": true                              wat er op 1 tot en met 4 nog mist staat er meteen: Noen, Baa, Taa, Waaw
await r.groei("1", "noen", "hoofd", {...}) -> String      het kind schrijft op het bordje van stok_1, het vlak gaat dicht, `voor`, het roept hem, water, hij groeit, en is bewaard. "" = gestopt
      "zinnen": [...]   "voor": func()   "giet": "tuinman" (staat hij er niet, dan is de aarde nog nat)   "dichtbij": false = het beeld zoomt niet in als hij groeit
      "water": func()                                in plaats van "giet": het water komt ergens anders vandaan. Een boog maak je met Druppels.boog(r.wereld, van, naar), en thee met Druppels.THEE erachter
await r.groei_vrij("los")                            stok_los: elke letter die het kind kent, zo vaak als het wil: r.grapjes["stok_los"] = r.groei_vrij
await r.ruil_lichtjes("nabaat", "banaat", {...}) -> int   eerst wat het moet worden, dan wat er ook kan staan. Geeft hoe vaak het eerst dat andere werd (-1 = gestopt), en het bord staat er groot
      "zinnen": [...]   "zeg": func(keer)   "helpt": "noen"      het bord zei het andere woord al (het bord mag daarin dicht); na twee keer staat die letter naast het bord, na drie gloeit er een plekje
      "vrij": true                                   het kind speelt: het kiest een keer, en het bord gaat weer weg. 1 = het andere woord, 0 = het eerste, -1 = het koos niets
await r.vul_het_gat("noer", 1, {...}) -> String      een bord met een gat waar meer letters passen. Geeft wie het werd; zijn klinkerteken staat er dan bij, en het bord hangt er groot (het zegt nog niets)
      "ook": {"alif": "naar"}   "hulp": "hoofd"   "zinnen": [...]   "plaatjes": {"waaw": "lantaarn", "alif": "vlam"} (het eerste rechts; een tik, en het fluistert dat woord)
      "rand": "alif"   "anders": "bord_wacht_op_..."      die was er al: hij zit links op de rand en telt niet meer; en wat Stip zegt als er een heel andere letter kwam kijken
await r.wissel_letter("naar", 1)                     op het grote bord springt de letter van dat woord op plek 1, en het bord zegt wat er nu staat. Terug met r.wissel_letter("noer", 1)
await r.stap_in_het_woord("jad", {...}) -> bool      de letters staan los op het bord en stappen dan een voor een in het woord. Daarna klaar voor r.lees()
      "wie": ["tas", "er"]   "zinnen": [[...], [...]]     wie er van de tas springt en wie er al staat; en wat Stip zegt bij elke letter die instapt
r.nat_scherm(4.0)   r.druipt("zusjes", 8.0)          druppels op het glas van het scherm; en er druipt water van een dier (bij de zusjes ook van Rana, als ze erbij staat)
```
- **Elk spelstuk is een eigen bestand:** `tuin_vegen.gd`, `tuin_groeien.gd` (ook het water), `tuin_ruilen.gd`, `tuin_gat.gd` (met `tuin_rand.gd`) en `tuin_instap.gd`; wat ze samen gebruiken staat in `tuin_basis.gd`. `r.tuinwerk()` geeft het stuk van het groeien, `r.tuinwerk("ruilen")` een ander. Een groot script inlezen houdt op een trage telefoon alles op, en dat kan de motor alleen in een keer. Maak een nieuw spelstuk dus ook in een eigen bestand, hoogstens zo'n tweehonderd regels, en zet het in `VERHAAL_2` of `VERHAAL_3` (pad -> hoofdstukjes) in `hoofd.gd`, met de hoofdstukjes die het nodig hebben. Noem een groot script (`Bordwerk`) niet bij naam in een script dat later ingelezen wordt: dan rekent de motor dat eerst nog eens helemaal uit.
- **Wat vrij is** (`veeg_vrij`, `groei_vrij`, `ruil_lichtjes` met `vrij`) zet je in `r.grapjes`. Het verhaal wacht intussen gewoon door. Een tik op het vinkje, weglopen, verdergaan met het verhaal, of twintig tellen niets doen, en het is weg. Daarna mag het meteen weer.
- **Een plant** (`LetterPlant`) is een `Opschrift` met een letter en staat in `r._opschriften` als `plant_1` tot en met `plant_4` en `plant_los`: zo werken `r.wek`, `r.wakker` en `r.brom` ook voor planten. Een tik op een plant die wakker is gaat vanzelf goed: hij wiebelt, en zegt zijn naam en zijn klank. Mag het kind hem net roepen, dan helpt een tik op hem, net als een tik op Stip.
- **Plaats voor een plant:** hij hangt links aan zijn stokje, van `voet.x - 35` tot `voet.x + 2` en van `voet.y - 42` tot `voet.y - 3` (met `hoog` 24). `test_planten.gd` meet dat met vijfentwintig kinderhanden per letter. Wat het kind schreef staat in `Staat.gegevens["planten"]`: `{"1": {"wie": "noen", "lijnen": [...]}}`, de streken zoals in `ui/eigenbord.gd`.
- **Wat er achter het raam staat** zie je alleen waar het open is. Is het spoor af, dan wordt de damp dunner; zijn de rondjes er ook, dan is het raam helder tot aan de randen. De twee glazen horen niet in de plaat: die komen waar het kind zijn rondjes veegt.
- Voor `vooruit()`: `load("res://kern/regie/tuinwerk.gd").vooruit(["veeg:taa", "planten:noen,baa,taa,waaw", "ruil:nabaat:banaat", "gat:noer:naar", "stap:jad"])`, alleen wat er in dat hoofdstukje zit. Doe dat echt: zonder blijft een trage telefoon bij het ruilen en het gat een vijfde tel stilstaan. Bij `gat` horen alle woorden die er kunnen komen te staan. Komt er iets nieuws op zo'n bord, kijk dan of `test_wat_klaarstaat_is_genoeg` (`test_vegen.gd`) nog goed is.

### Het boek (`kern/regie/boek.gd`, met `ui/grootboek.gd` en `ui/boekblad.gd`; en je boekje, `ui/boekje.gd`)
```
r.grapjes["boek"] = r.boek_vrij.bind("boek")          bladeren door elk woord dat het kind ooit las, zo lang het wil: een veeg, of een tik op het hoekje. Een tik op het bord leest voor
await r.boek_open("noer", {...}) -> bool             het boek komt groot naar je toe, opengeslagen bij dit woord. false = gestopt
      "slaapt": true                                 alle letters dof, en de lijst leeg. Laat je het weg, dan is de bladzijde wakker: het woord goud, met zijn tekening van licht
      "standen": ["dof", "dof", "goud"]              of per letter, zoals bij een bord      "gloeit": 2   deze letter gloeit: die roept het kind straks (boek_roep). De rest slaapt
      "leeg": true                                   er staat nog niemand op, alleen het hokje bovenaan (boek_vul)      "plaatje": "konijn"   anders dat van het woord
      "van": "boek"                                  het ding op de plek waar het vandaan komt
await r.boek_naar("daar", {...}) -> bool             de bladzijde slaat om, en daar staat dit. Hetzelfde `hoe`, en "terug": true = de andere kant op. Is het boek dicht, dan gaat het open
await r.boek_wek(["noen", "waaw", "raa"]) -> bool    een rijtje roepen, zoals r.wek: ook op de bladzijde worden ze goud. Slaapt er niemand meer, dan wordt de bladzijde wakker: het boek zegt
                                                     het woord, en de tekening komt omhoog uit het papier
await r.boek_roep() -> String                        het kind leest de letter die gloeit en roept hem ("goed", "stem" of "hand"). Dan is het hele woord in een keer goud, en de bladzijde wakker
await r.boek_vul() -> bool                           de letters springen een voor een op een lege bladzijde, en die wordt wakker. Er hoeft niemand iets te doen
await r.boek_zeg()                                   het boek leest de bladzijde voor: eerst het kleine woord bovenaan (als dat wakker is), een tel stil, en dan het bord
await r.boek_ritselt()                               de bladzijden die het kind al kent ritselen voorbij, goud, en dan ligt het weer open waar het was
r.boek_weg()                                         het gaat dicht      r.boek_vak(i) -> Rect2   waar letter i op de bladzijde staat, op het scherm
r.boek_weg(true)   r.toon_bord("anaa_arnab", [...])   await r.boek_letters_landen(3)      het boek gaat dicht, maar zijn letters blijven hangen, en springen een voor een op het bord dat er nu
                                                     is, vanaf letter 3: het tweede woord van jouw eigen bord
r.boek_vrij.bind("boek", true)                       hetzelfde bladeren, terwijl er iemand op ligt te snurken: de bladzijden wapperen mee
await r.krijg_boekje("baba")                         je boekje: het komt van hem in je tas, klapt open, en alle letters van je tas huppen erin, elk met zijn toon. Klap, dicht
await r.boekje_open("kaaf")                          het gaat open in de balk, bij de bladzijde van deze letter ("" = waar het was)      r.boekje_dicht()
await r.schrijf_in_boekje("kaaf", "pijlen", [...])   het gaat open bij een lege plek, en het kind schrijft de letter met inkt op papier. Zo blijft hij daar staan, in zijn handschrift. false =
                                                     gestopt. De letter hoort dan al thuis te zijn (r.thuis)
```
- **Een bladzijde per woord.** `r.lees()` zegt het zelf tegen `Staat.las_woord()`. De volgorde is die waarin het kind ze voor het eerst las; wat iemand las voor het spel dat onthield, of wat het oversloeg, komt uit `Staat.LEEST`. Zet daar bij een nieuw hoofdstukje zijn leeswoorden in (`test_boek.gd` klaagt als je het vergeet).
- **Zolang het boek open is** zijn `r.bord` en `r.stip` die van de bladzijde. `await r.lees("noer", false)` werkt dus gewoon in het boek, en `r.zeg_woord()` ook. Komt er een ander bord (`r.schrijf_bord`, `r.toon_bord`), of roep je `r.sluit_bord()`, dan gaat het boek dicht.
- **De balk blijft van het kind,** ook als het boek open ligt: het verhaal mag dan op iets in je tas wachten (`r.tik("tas:briefje", ...)`, in hoofdstukje 14).
- **Het kleine woord bovenaan** is `ism`. Zolang dat niet in `woorden.json` staat is het hokje leeg; las het kind het, dan is het goud, op elke bladzijde. `Boek.ZONDER_NAAM` zijn de bladzijden waar het boek het niet bij zegt.
- **Vrij bladeren** gaat zoals de andere vrije spelstukken: het verhaal wacht gewoon door, en een tik op het vinkje of naast het boek, weglopen, verdergaan met het verhaal, of twintig tellen niets, en het is dicht. Na de laatste bladzijde komt de volgende maar half omhoog, en zegt Stip `die_slapen_nog`.
- **Hoe het eruitziet** staat in een paar tabellen bovenaan `ui/boekblad.gd` en `ui/grootboek.gd`: een plakboek met een gevlekte kaft, plakband en kruimels. Kruimels liggen nooit bij een letter: daar is een stip een lichtje.
- **Je boekje** is een ding in de tas, `boekje`, altijd vooraan. Heeft het kind het, dan zitten de letters van eerdere verhalen daarin, en liggen alleen die van dit verhaal nog in de onderste rij. `r.wek`, `r.roepen` en alles wat een letter van de tas laat springen doet het gewoon: is hij niet van dit verhaal, dan gaat het boekje open, en komt hij daaruit. Een tik op een letter erin is `speldje:<letter>`, net als bij een speldje.
- **Op het etiket** van je boekje staat `kitaab`. Dat wordt vanzelf goud als het kind het las; laat het dan even hupsen met `r.paneel.hup("tas/boekje")`.
- **Het handschrift** staat in `Staat.gegevens["handschrift"]`: van elke letter hoe het kind hem het laatst los schreef, zoals in `ui/eigenbord.gd`. In je boekje staan de letters van verhaal 1 en 2 in goud, en die van daarna in dat handschrift.
- Voor `vooruit()`: `load("res://kern/regie/boek.gd").vooruit(["noer", "daar"])`, de woorden die het kind in dat hoofdstukje in het boek ziet.

### Tekenvlak (`ui/tekenvlak.gd`, Control)
```
vraag("baa", "los", "gleuf")           letter, vorm (los begin midden eind), hulp (gleuf pijlen hoofd)
vandaan = <punt op het scherm>         hier komen de lichtjes vandaan: de top van de toren
kent = ["alif"]                        letters die het kind al kent
signal romp_af()                       de romp staat er en er hoort nog een lichtje bij (Stip: "En zijn lichtje?"), of bij Kaaf zijn krul ("En zijn krul?")
signal lichtje_geland(nr)              er landde een lichtje; ook op een verkeerde plek, en nog eens als het zelf naar de goede hupt
klopt() -> bool                        ligt wat er ligt aan de goede kant, en is het niet te veel? Pas dan zegt Stip haar naam, een keer
signal niets()                         in de gleuf liep er geen licht mee: het kind tikte, of begon niet bij de pijl. Het vuurvliegje doet het dan voor
doe_voor()                             er is op Stip getikt: de hulp die anders vanzelf komt, komt nu
signal andere(soort, letter)           soort: bekend (een letter die het kind kent) · later (taa, thaa ...) · zoekt (zo'n letter bestaat niet)
signal ander_teken(klinker)            er staat een ander klinkerteken dan er hoort. Wie het laat horen vraagt het daarna weer met vraag_streepje_weer(i); anders waait het weg
licht_bij(p) -> bool                   staat er op dit punt al licht van de letter?      hoeveel_lichtjes()      zoveel horen erbij
signal te_klein()                      alleen in de lucht: wat er stond is van ver niet te zien. Er kwam een lichtje kijken, dat halverwege niets zag; het gaat terug, en het kind mag opnieuw
signal raak()                          hij is het; nu wordt hij goud
signal klaar(uit)                      {letter, vorm, hulp (waar het mee lukte), keer (hoeveel pogingen), lijnen (wat het kind tekende)}
await spring(vak)                      de letter springt met een boog naar een vak op het scherm
letter_vak()   verberg_letter()        waar hij nu staat, en weg ermee: er vliegt een kleine vandoor, naar de tas
stijl = "hout"                         waarop: hout nacht lei muur kaal bordje ruit papier (ui/tekengrond.gd); lucht = geen ondergrond, met vlak = false, binnen = <waar de letter komt> en sluier = <hoe donker>
regel = 0.57                           in de lucht: op dit deel van de hoogte loopt een lijn waar elke letter op staat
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
vraag_streepje(1, "pijlen")            het klinkerteken van die letter; tekens = ["streepje", "krul"] erna = deze zijn allemaal goed      await streepje_erbij(1)     het springt er vanzelf op
bord                                   het TekenBord (ui/tekenbord.gd): een Bord, maar groot. bord.letter_stand(i)      haal_bord_weg()
```
Zijn vingerstreken worden daar meteen de letter van het bord, en hij pakt zijn buur een hand. Schrijft het kind de losse vorm op een smalle plek, dan is dat goed: hij wordt smal. In het midden van een woord mag het tandje ook zonder zijn rechterarm.

In de gleuf loopt het licht alleen van de pijl af: tikken is geen schrijven, en wie aan de andere kant begint krijgt geen licht mee. Met de pijlen of uit het hoofd telt de richting niet; daar loopt het goud na afloop van de pijl af door de letter.

`letters.json` heeft als sleutel `<letter>_<vorm>`; `gereedschap/streken/streken.py` maakt hem uit het lettertype van de borden (`letters/Bordletter-Bold.ttf`), dus de gleuf en het bord zijn dezelfde letter. `Streken` (`kern/streken.gd`) is een `Schrift` van diezelfde streken in plaats van het lettertype: zo ziet een bord er van dichtbij uit, en zo zijn de letters die het kind zelf zette (`zet(i, lijnen, puntjes)`).

Het oordeel is `Schrijver.oordeel(teken, lijnen, plek, ook)`: `soort` (goed, ander, stuk, anders, leeg), en `teken` = welke van de goede het is. Een letter die vastzit mag een arm van elke lengte hebben. Mist bij Kaaf alleen zijn krul, dan is `soort` stuk en `krul` waar. `Schrijver.klinker(lijnen, vak, schaal, gevraagd, ken)` zegt welk klinkerteken er bij de letter in `vak` staat: `streepje krul istreepje rondje vogeltje anders leeg`. Raa en Daal zijn met de hand bijna hetzelfde: daar telt waar begin, midden en eind liggen. Kent het kind Waaw, Daal, Jaa of een letter van verhaal 3 nog niet (`kent`), dan ziet het oordeel ze ook niet: een Raa met een hoekje is dan gewoon een Raa. Voor verhaal 1 en 2 is elk oordeel daardoor precies gelijk gebleven toen die letters erbij kwamen (`test_schrijver_3.gd`). Schreef het kind iets dat ook goed is, maar dat nog een halve van de gevraagde letter kan zijn (een halve Baa lijkt op Raa), dan gloeit eerst de rest en wacht het tekenvlak vijf tellen.

### Plekjes (`ui/plekjes.gd`)
De tweede tik op hetzelfde speldje binnen vier tellen opent `r.plekjes("baa")`: een plank met drie plekjes en twee grijze tandjes, op de plaats van het tekenvlak, en de letter los op de grond eronder. Slepen of een plekje aantikken; hij krijgt de vorm van die plek (`Plekjes.vorm`), en de tandjes strekken hun arm uit naar wie ze kan vasthouden. Na de eerste tik steekt het speldje een armpje uit (`Paneel.armpje`). Het mag alleen als het verhaal wacht tot het kind iets doet en er niets anders in beeld is (`Plekjes.mag`), en vanaf dat *baab* af is. Dicht: acht tellen niets, een tik ernaast, nog een tik op dat speldje, of het verhaal gaat verder. In `vlakken()` heten ze `plekjes:begin`, `plekjes:midden` en `plekjes:eind`. Een letter waarvan een vorm mist in `letters.json` gaat niet open (`Plekjes.kan`). In verhaal 3 kan het ook vanuit je boekje.

### Toeter (`ui/toeter.gd`) en eigen bord (`ui/eigenbord.gd`)
```
var t := Toeter.new()    t.zet("raa")    t.zet("noen", true)    t.maak_leeg()      de hoorn met zijn blauwe bal, en `t.vlak`: het leitje is een gewoon tekenvlak
t.zet("baa", false, ["kaal"], "krul")    met een ander klinkerteken; wat er dan staat en klinkt maakt Schrift.klank("baa", lang, "krul")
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

**Een uitgave heeft vier pakketten, en nu nog drie.** `index.pck` heeft wat het beginscherm en hoofdstukje 1 nodig hebben, en alle scripts die een ander script kan noemen. `straks.pck` heeft de rest van verhaal 1: de scripts, zinnen, plekken, dieren en geluiden van hoofdstukje 2 tot en met 5. `verhaal2.pck` heeft wat pas vanaf hoofdstukje 6 nodig is, en `verhaal3.pck` wat pas vanaf 11 nodig is. `gereedschap/spel/splits.py` verdeelt ze (bovenaan staat hoe hij kiest); bij een nieuw hoofdstukje hoef je niets te doen. Komt er een plek, een dier, een vel of een script bij dat alleen een later verhaal gebruikt, zet dat dan in `VERHALEN` in `splits.py`. Is er nog geen hoofdstukje 11, dan zit er niets van verhaal 3 in het spel, ook niet in een ander pakket: `splits.py` zegt wat hij wegliet.
- `web/straks.js` haalt de andere pakketten op zodra het beginscherm er staat, na elkaar, kijkt of de inhoud klopt, en bewaart ze voor spelen zonder internet. Lukt het niet, dan probeert het dat steeds opnieuw. Bij een nieuwe uitgave haalt `sw.js` alles op voor die ingaat, dus dan zijn ze er allemaal.
- `Hoofd.is_er(2)` is ook waar als hoofdstukje 2 nog onderweg is. `Hoofd.speel(2)` wacht er dan op: het doek gaat dicht, en de pagina hangt haar wachtvel met het spelletje ervoor. Komt er twintig tellen niets bij, of lukt het drie keer niet, dan staat het kind weer voor de deur en zegt Stip "Die komt later."
- In de editor en in de proeven is er maar een pakket. Of hoofdstukje 1 echt zonder de andere kan zie je met `speel.mjs --adres "straks=nee" --verder`, of verhaal 1 zonder verhaal 2 kan met `--adres "verhaal2=nee"`, en verhaal 2 zonder verhaal 3 met `--adres "verhaal3=nee"`.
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

**Voor verhaal 2** (het is dezelfde kade, een ochtend later):
```
uitgang heuvel                                   op hetzelfde vlak als plein: van die twee is er maar een, die het hoofdstukje kent
r.beeld("schildpad", "niets")   r.beeld("schildpad_lager", "schildpad_lager", true)      het schildpadje zit een raam lager, en knippert af en toe (#duikt, #leeg). Zijn grapje heet ook schildpad_lager
r.beeld("bankje", "bankje")                      het bankje van de zusjes, tussen de kruk en Stip. Meestal doet r.uitladen(b, "bankje") dat
r.grapjes["krukbord"] = f                        het bord dat het kind schilderde is aan te tikken zodra het er hangt
noera_kade   yara_kade                           waar de zusjes van hun bootje aan wal springen. stip_heuvel = stip_plein: ze wijst dezelfde poort aan
```
Lading erbij, uit `beeld/bootjes2`: `zusjes` (Noera en Yara kijken over het boord en zwaaien, met hun koffer onder een doek), `koffer` en `bankje`. Zet de zusjes neer zonder doek: `r.zet_bootje("noen", "zusjes", 3, false)`. Zijn ze eraf gesprongen, maak er dan `b.lading = "koffer"` van. Moet het kind het doek er zelf af trekken, neem dan de lading `doek`, ook zonder doek (`r.zet_bootje("raa", "doek", 2, false)`): dan blijft hij erop liggen als het bootje aanlegt, tot je er `b.lading = "bankje"` van maakt. Wacht het verhaal op `bootje:raa`, dan is een tik voor dat bootje, ook waar het zeil van een ander ervoor hangt.

De letters op een bord in de plek: `Opschrift.maak(woord, {...})`, ook een losse letter (`"raa"`), met `brom()`, `wakker()`, `dof()`, `wek(i)` (alleen letter i), `waar("baa")` (welke dat zijn), `midden(i)` en `lichtjes(i)` (waar zijn puntjes horen: daar vliegen ze in de film weg, en daar komen ze terug). Een leeg stuk hout van 40 bij 17 kunstpixels is genoeg voor elk woord. Op een bord om letters op te wekken staan geen klinkertekens als de letters er kleiner van worden. Dat is elk bord met een woord dat het kind niet leest, en elk bord met `"wek": true` in zijn gegevens: het boek en het bed op de wand van Baba leest het pas in verhaal 3, ergens anders. Zo klein valt een woord uit het lettertype soms uit elkaar; de leeswoorden zijn daarom met de hand getekend, uit de stukken in `STUK` en `KLEIN`, en van een ander woord schuift een letter die in stukken ligt of een tand kwijt is een achtste kunstpixel op (`_heel`): een los stipje lijkt hier een lichtje, en zonder zijn tandje is een Taa die slaapt er niet. De krul en de streepjes van de andere leeswoorden zijn op een klein bord ook met de hand getekend (`TEKENTJES`): anders is een krul een veegje. Daarvoor is lettermaat 20 nodig; *toet*, *noeraa* en *noer* komen met de maten uit `VERHAAL-2.md` op 22. `standen[i]` is `dof`, `goud`, of `kaal`: goud, maar zijn klinkerteken mist nog.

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

**De nacht van verhaal 3** (hoofdstukje 5): `r.avond = true`. Buiten is het donker, het fornuis gloeit na, en de oude verfkast is je bed. Wat erbij kwam staat in een eigen vel, `dingen3`, en zit in het pakket van verhaal 3; je vraagt het zoals altijd.
```
const Bed := preload("res://plekken/werkplaats/bed.gd")
Bed.nacht(r)                              elke keer bij het binnenkomen: raam#nacht, fornuis#gloeit, verfkast = bedstee#dicht, en er giechelt niemand meer in de kast of de mand
r.beeld("verfkast", "bedstee#licht")      er brandt binnen iets. Ook #kier en #open
r.beeld("bedbord", "bedbord")             leeg hout boven de kast, #licht als het geschilderd is. De letters: r.eigen_bord("deur", "bed")      dichtbij: r.zoom("bed")
                                          het hangt voor het bord van de rivier (wand_7): hang daar die nacht geen letters op. Alle andere borden blijven vrij
r.beeld("verfpot_1", "verfpot_1")         drie potten op het kleed: rood, geel, blauw, net als op het dak. "niets" = weg
r.zet("rana", "werkplaats/rana_mand", {"houding": "slaapt"})      opgerold in haar mand. Verder: `bed` en `bed_maatje` (jullie, voor de kast) en `baba_bed`
var b := await Bed.open(r, "krab")        het deurtje open, en je kijkt van dichtbij naar binnen: een groot en een heel klein kussen. "krab" = zijn lantaarntje hangt erin, "meeuw" = haar veer
                                          ligt op het kleine kussen, "" = niets. Een tik op het bed is een tik op `verfkast`
await b.erin()                            jullie kruipen onder de deken, en staan niet meer in de kamer
await b.dicht()                           terug naar de kamer, met het deurtje op een kier (b.dicht(false) = dicht)
```
Loopt Rana met houding `sip`, dan sjokt ze, met haar ogen dicht.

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

**De nacht van verhaal 3** (hoofdstukje 5), ook in een eigen vel (`dingen3`):
```
const Daknacht := preload("res://plekken/dak/daknacht.gd")
var stad := Daknacht.zet(r, ["miem"])     elke keer bij het binnenkomen, met wie er al thuis is: acht lantaarns in de haven, zestien puntjes tegen de einder, de letters van eerder als gewone
                                          raampjes, een lijn in de lucht om op te schrijven, de hut die snurkt, en een lichtje in de toren
await Daknacht.draait_bij(r, "kaaf")      zijn lantaarn wordt een bootje, en komt dichterbij      await Daknacht.vaart_binnen(r, "kaaf")      en de haven in, elk op zijn eigen manier
await stad.gaat_aan("kaaf")               Kaaf, Laam, Miem en Sien staan elk op vier huizen
const Torenraam := preload("res://plekken/dak/torenraam.gd")
var t := await Torenraam.open(r)          het beeld gaat naar het raam in de toren, en dan van dichtbij      await t.schim()      er komt iemand voor het licht langs, met een rond schild en
                                          een klein kopje, en hij blijft staan      await t.uit()      het lichtje gaat uit      await t.dicht()      terug naar het dak
Daknacht.slot(r)                          het laatste beeld: een raam lager brandt het weer (toren#lager), en bij het strand glimt een vierde deur (`stranddeur`)
r.beeld("krab", "krab#rust")              de krab van de trap liep mee, met zijn lantaarntje. "niets" = weg
r.zet("baba", "dak/baba", {"houding": "dut"})      Baba zit naast het luik met zijn ogen dicht, en praat zo ook      r.houding("baba", "dut_oog")      een oog open
```
- Zet `lucht_lijn` niet zelf in `r.kade`: dat is het bestand zelf, en dan loopt die lijn er in verhaal 1 ook. `Daknacht.zet` maakt een kopie.
- Van rechts naar links varen ze binnen op 0 Miem, 2 Laam, 3 Sien en 1 Kaaf (`Daknacht.PLAATS`). De lantaarns van wie er al ligt (`boot.thuis`) hangen naast de zeilen, nooit erboven: een lichtje boven een letter is een andere letter.
- Geef een plaat die zelf licht geeft een eigen nachtplaat: zet hem in `zelf_nacht` in `bouw()` van de plek. Zonder komt er in de nacht een donker randje om elk lampje.

### Tuinhuis (`plekken/tuinhuis/`)
De plek van hoofdstukje 8, 9 en 10, recht van voren getekend, met drie keer licht: gewoon = overdag, `Avondzon` eroverheen = laat in de middag, en `"avond": true` = de nacht. Wat er vaste letters heeft hangt aan de dakrand of aan de paal: `borden.huis noera yara bankje lantaarn wegwijzer brievenbus leitje`, allemaal recht, en alles boven rij 250 blijft vrij van wie ervoor staat. Zo staat het er uit zichzelf bij: met de klimop over alles heen en de punt eruit, zoals hoofdstukje 8 begint. **Voor 9 en 10** zet je die weg, voor `r.begin`: `r.beeld("tuinhuis/klimop", "")` en `r.beeld("tuinhuis/punt", "")`.

| ding | hoe het erbij kan staan |
|---|---|
| `klimop` | `#dicht`, en als hij valt `#valt0 #valt1 #valt2` (0,2 tel per beeldje), daarna `""`. Eronder zijn de wegwijzer en de brievenbus er al; een tik is voor de klimop. Letters liggen altijd bovenop: hang ze pas op de borden als hij gevallen is |
| `punt` | `#0`: de nok van het puntdak, zoals hij uit de klimop steekt. Een gewoon dak, geen letter. Het huis heeft diezelfde nok: is de klimop weg, haal de punt dan ook weg |
| `dana` | de dolfijn, en dat is de letter Daal. `#0` tot `#5` een kleine sprong uit zee, `#weg` onder water, `#kop` `#half` `#hangt` `#plons` groot, met `dana` in `tuinhuis.json` voor waar de letter ligt. Is er pas als het verhaal dat zegt. `Dana.is_er(r)` en `await Dana.springt(r)` staan in `spel/verhaal/dana.gd`; liggen er bootjes in de haven, zeg dan `Dana.is_er(r, Dana.HAVEN)`. Een tik op de zee is voor haar |
| `huis` | `#0` · `#nat`. Je tikt op het hele huis, behalve waar een bord, het deurtje of een luik zit; dan komt er een wolkje uit de schoorsteen. `r.beeld("rook", "rook", true)` = het blijft roken |
| `deurtje`, `luiken` | `#dicht` · `#open`. `luiken` is van twee ramen tegelijk |
| `lantaarn` | `#uit` · `r.beeld("lantaarn", "lantaarn#aan", true)`: hij brandt en schommelt. Hij hangt aan een haak boven het dak uit, zodat er nooit iemand voor staat; zijn bord (`lantaarnbord`) hangt eronder |
| `kring` | `#leeg` · `r.beeld("kring", "kring#vuur", true)` · `#as` |
| `cadeau` | `#pakje` · `#open`. Hoofdstukje 9 zet het tussen de zusjes in (`CADEAU` in `hoofdstuk9.gd`): waar het in de plek staat zit de kop van Noera achter de lantaarn |
| `wegwijzer`, `brievenbus` | `#0 #wiebel0 #wiebel1` (alleen de vinger) · `#dicht #klap #open` |
| `toren` | `#schildpad` (lus) · `#duikt` · `#0` · `#luikje`. Het schildpadje zit een raam lager dan in verhaal 1 |
| `bankje koffer kleintje karretje toeter leitje rook trapdeur verfpot_1..3`, `bankjebord`, `lantaarnbord` | er is eerst niets te zien, en ook niets om aan te tikken. `r.beeld("trapdeur", "trapdeur", true)`: in de stad glimt een derde deur, onder de grote trap |

- **Yasmin en haar plas** (vanaf hoofdstukje 9): `plas#0`, en `#1 #2` als er een kring over loopt; `yasmin#zwemt` (lus), `#trappelt0 #trappelt1`, `#jojos`, `#duikt` (alleen haar staartje), `#slaapt` en `#jojo` (een los). Ze zijn er pas als het verhaal ze neerzet, en dat gebeurt in de functie van de plek, elke keer: zo zijn ze er ook bij een kind dat al verder was. In 9 zwemt ze op [166, 314], in 10 slaapt ze op [252, 326]: elk hoofdstukje zet haar zelf op haar plaats (`speel`). Ze ligt half voor het bankje; wat je onder je vinger ziet wint. Voor een andere plek: `gereedschap/kunst/beeld1/eend.gd`.
- **Elk bord** heeft ook `<bord>#licht`. In de nachtplaat zit het schijnsel van drie borden al: `huisbord`, `noerabord` en `yarabord`. Zet daarom ook het eigen bord aan zodra het af is (`r.beeld("bankjebord", "bankjebord#licht")`), anders is dat het enige donkere bord in de rij.
- **Wie waar staat.** Vooraan van het muurtje naar het paadje: Stip (`maatje`), jij (`speler`), de zusjes (`huis`), en dan Nabil (`nabil`) of de tuinman (`tuinman_huis`). Staat Nabil bij de brievenbus (`nabil_huis`), dan jij en Stip op `speler_brievenbus` en `maatje_brievenbus`. Naast de kring, bij de paal: `speler_kring` en `maatje_kring`; op de gewone plek zou je voor de kring staan. Brandt het vuurtje, dan staan jullie en de tuinman op `speler_vuur`, `maatje_vuur` en `tuinman_vuur` (`STAAN` in `hoofdstuk10.gd`). Daar zit net genoeg tussen: staat er iemand dichterbij, dan schuift de wereld jou op, en Stip half het beeld uit. Op het bankje past een rijtje van drie: `rana_ noera_ yara_bankje`, of `baba_ speler_ maatje_bankje`. Die staplekken zijn hoger dan de vloer: zet jou en Stip er neer met `w.dier("speler").zet_neer(w.staplek("speler_bankje"))`, `w.til_op(w.dier("speler"), "speler_bankje")` en de houding `zit`.
- **Rond het deurtje** (hoofdstukje 8): `noera_opzij` en `yara_opzij` laten het vrij, `yara_deur` is erin, `tuinman_opzij` rechts vooraan, `tuinman_raam` tussen de twee ramen, en op `tuinman_giet` (met `tuinman@gieter`, `kijkt` 2) valt het water op het bord van het huis. Houd jou en Stip minstens 44 kunstpixels van wie er staat, tussen 30 en 240: dichterbij schuift de wereld jullie op, en dan staat er iemand voor. Goede plekken staan in `hoofdstuk8.gd` (`NAAST_DE_DEUR`, `NAAST_DE_KOFFER`).
- **Waar Stip gaat staan als ze iemand aanwijst** (`stip_<wie>`) hoort bij waar die dan staat. Staat hij in jouw hoofdstukje ergens anders, zet er dan zolang een andere plek neer (`_wijst_yara_aan` in `hoofdstuk9.gd`), anders gaat ze er precies voor staan. Een kind dat niets doet ziet dat als eerste. Van dichtbij: `_dichtbij(BIJ_HET_DEURTJE)` in `hoofdstuk8.gd` en `hoofdstuk9.gd` legt een rij van de plek precies boven de balk. Zo staat er op elk scherm hetzelfde in beeld.
- **Wie binnenkomt** loopt door tot voor het huis (`binnen` bij de uitgang), en praat je met Noera op `noera_opzij` of met wie in het deurtje staat, dan sta je ernaast (`bij`).
- **Het huis fluistert met zijn deurtje:** `r.fluister("daar", "deurtje")`. Dan staat het deurtje naast de ballon, en wipt het mee; van `huisbord` zie je daar alleen een bruin vlekje. Zet `r.praten.fluisteraars` voor `huis`, `huisbord` en `luiken` op `"daar:deurtje"`: dan mag het kind op het hele huis tikken, en fluistert steeds het deurtje.
- **Losse stukjes** (`Kijkgat`): `ramen.noera|yara|zusjes`, `deurtje.wie`, en `eend.wie` voor Yasmin van dichtbij. Die hangt boven alles (`z_index` 4040); haal haar weg zodra Jaa loskomt, want haar jojo's zijn nu zijn lichtjes. Hoofdstukje 9 laat haar klein beginnen waar ze zwemt, en hangt haar en de letter hoger als er plaats is (`_hang_hoger`): dan liggen de lichtjes van Jaa voor geen bord. De pet van Nabil gaat van `muurtje.pet[0]` naar `[1]`, en dan zie je hem links en rechts van de paal.
- **In de lucht schrijven op een tablet:** daar valt de lucht buiten beeld. `r.schrijf_een_van(.., "lucht")` kijkt daarom eerst zelf omhoog (dat hoort bij `lucht_lijn`): de letter staat boven de haven, en eronder zie je de bootjes en de stad. Zo blijft het tot de taak uit is, dus tussen twee letters gaat het beeld niet op en neer. Wil je eerder weer gewoon kijken: `r.wereld.kijk_omhoog(false)`; loopt jouw dier, dan gaat het vanzelf. Op een telefoon verandert er niets.
- **Bootjes** liggen op 0 Jaa, 1 Taa, 2 Daal, 3 Waaw, 4 Noen, 5 Raa, 6 Alif, 7 Baa (`boot.lig`); `ver`, `wacht` en `vaart` zijn er voor de eerste vier. In `ver` dobbert eerst hun lantaarn, elk boven zijn eigen plaats in de haven: daar komt nooit een zeil voor. En elk bootje heeft zijn eigen weg naar binnen: Jaa wipt als een jojo, Taa komt met een bocht, Daal vaart recht op de kade af en gaat dan scherp de hoek om, Waaw draait eerst een rondje. Van rechts naar links staat er zo nooit iets wat we niet bedoelen, wie er ook al binnen is en wie er nog op zee is. Verschuif je iets aan de haven of de stad, draai dan `test_tuinhuis.gd`: die leest alles na.
```
var s := Stadslichtjes.maak(r.wereld, r.kade)          zoals op het dak; werkt op elke plek met `stad` in zijn .json en letterlicht/<letter> in zijn vel
Avondzon.zet(r.wereld, 0.4)                            in de functie van de plek, elke keer: 0 = dag, 0.4 = laat in de middag, 1 = de zon raakt de zee. In de tuin is het alleen de tint
await Avondzon.zakt(r.wereld, 5.0)                     en zo zakt hij. Dit komt altijd terug, ook als het kind intussen weggaat: kijk daarna dus naar r.gestopt
r.reis.haven.binnen["tuinhuis/noen"] = {"nr": 4, "lading": "nacht"}      een bootje dat er al ligt: zeg dit eerst, en dan r.zet_bootje("noen", "nacht", 4, false). Anders zoekt het zijn plaats op zee, en die is er voor 4 tot en met 7 niet. Overdag staat het ook mooi, met "leeg" in plaats van "nacht": in hoofdstukje 8 en 9 liggen die vier er al
var l := VerreLantaarn.maak(r.wereld, r.kade["boot"]["ver"][0])      een bootje dat de haven nog zoekt: een lantaarn die alle kanten op dobbert. l.position = waar hij nu is; l.queue_free() als het bootje komt
VerreLantaarn.andere(r.wereld)                                       de twintig bootjes van de letters die later komen: puntjes tegen de einder. Het knoopje heet in_het_donker, en met licht_op() lichten ze een voor een op
```

### Leeszaal (`plekken/leeszaal/`)
De plek van hoofdstukje 12 en 14, onder de grote trap en recht van voren getekend. Links de balie van de leeuw, met zijn bord eraan en de koektrommel erop; in het midden het grote boek op een lage tafel, met erboven het raam, het gordijn en het bord met twee kanten; rechts de deur. Eén uitgang: `grotetrap`. Vier borden, allemaal recht: `borden.boek` (het etiket op het dichte boek), `borden.balie`, `borden.trommel` (op het deksel) en `borden.gordijn`; en `borden.leitje` als de toeter er staat.

| ding | hoe het erbij kan staan |
|---|---|
| `boek` | `#dicht` (met zijn elastiek) · `#open` (de rechterbladzijde slaapt) · `#goud` (ze is wakker, met een lantaarn) · `#leeg` (alleen het hokje bovenaan). Ertussenin `#los #gaat0 #gaat1` en `#slaat0 #slaat1 #slaat2`. Groot, met een woord erop, is het van `kern/regie/boek.gd` |
| `raam`, `luiken` | `#0` · `#lichtje` (er brandt een lampje in de toren) · `#open`; en `#dicht #half #open` |
| `gordijn` | `#open` · `#val0 #val1` · `#dicht` (met sterren) · `#kier` |
| `nachtbord` | twee kanten: `#nacht` en `#dag`, met `#draai0 #draai1 #draai2` ertussen. Geeft het licht: `#nachtlicht` `#daglicht` |
| `baliebord` | leeg hout, ook met `#licht`. Neemt het kind het mee: `r.beeld("baliebord", "")` |
| `koektrommel` | `#0` met zijn deksel, `#licht` als het woord erop wakker is · `#wipt` · `#zonder` · `#koekjes` (open en vol) · `#om` (het deksel ligt er ondersteboven op) |
| `lamp_1` tot en met `lamp_4` | `#uit` · `#aan`. Dat doet `Zaallicht` |
| `laars`, `boeken`, `laarzen` | de houten boekensteun die Laam is (`laars.vak` in `leeszaal.json`), de vier boeken die hij rechtop houdt (`#0 #val1 #val2 #val3 #om`), en alle andere steunen samen (`#0 #wip`). Eerst waren het laarzen: de namen zijn gebleven, want ze staan in bewaarde spellen |
| `deur` | `#open` · `#dicht` · `#luik` (dicht, met het luikje open) · `#klem` (een meeuw, een krab en een kikkertje zitten er samen in vast) |
| `karretje toeter leitje sok`, `deksel`, `dadelzak`, `meeuw`, `krab`, `kikker` | er is eerst niets. `sok` zit in de mond van de toeter (`#in`); `meeuw` zit op de vensterbank (`#vis #tikt #zit #roept #vlieg0 #vlieg1 #glijdt`), de andere twee op het kleed (`#zit #doet0 #doet1`) |

```
Zaallicht.zet(r.wereld, "donker")                in de functie van de plek, elke keer: "donker", "aan" (de lampen) of "middag" (de zon door het raam)
await Zaallicht.naar(r.wereld, "aan", 2.4, f)    zacht erheen; bij "aan" gaan de lampen een voor een aan, met f(nummer) bij elke lamp
await Zaaldingen.boek_open(r)   bladzijde(r, "goud")   licht_aan(r)   laars_om(r)   laars_weg(r)   laarzen_wippen(r)   ladder(r)   gordijn(r, true)   kier(r)   bord_om(r, "dag", "jawm")   deksel(r, "zonder")   rammel(r)   sok(r, true)   meeuw_op_alif(r)   meeuw_weg(r)
                                                 beeldjes, geluid en licht in een keer; wat elk doet staat bovenin zaaldingen.gd. Wat iemand erbij zegt hoort in het hoofdstukje
```
- **Eén beeld, drie keer ander licht.** De plek is getekend met de lampen aan. `Zaallicht` legt er een donkere laag over, boven iedereen en onder de letters op de borden: goud blijft in het donker goud. Door de deur valt licht zolang ze open is, en door de sterren in de luiken zolang het gordijn open is. Wie er staat krijgt een beetje licht mee.
- **Wie waar staat.** `leeuw_balie` en `leeuw_boek` zijn van de leeuw: het midden van de achterrand van zijn blad, en van het open boek. Rana staat met haar karretje op `rana_kar`, en sluipt naar `rana_trommel`. Staat Nabil voor de balie (`nabil_balie`), zet jou en Stip dan op `speler_opzij` en `maatje_opzij`. De haan komt om de rand van de deur op `deur.haan`.
- **Verder in `leeszaal.json`:** `ladder.klim|glij` (Stips voeten), `sok.gooi|schiet`, `mondje` (hier begint het belletje, als je het anker van de leeuw niet neemt), en `zoom.boek|balie|trommel|gordijn|raam|laars|deur|toeter`.
- **Een voorbeeld** dat dit allemaal een keer doet, in de volgorde van hoofdstukje 12 en 14: `tests/nep/leeszaalrondje.gd`.
- **Het boek is een plakboek:** pakpapier met vlekken, plakband en plaatjes, een elastiek, en kruimels tussen de bladzijden. Geen standaard, geen goud, geen stralen.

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

### Heuvel (`plekken/heuvel/`)
De plek van hoofdstukje 6 (verhaal 2, hoofdstukje 1), en alleen daarvan: de ochtend, geen nacht. Recht van voren getekend, zoals het dak. Van links naar rechts: het poortje met de tuindeur, de kas tegen de muur, de tak erboven, en rechts het pad naar beneden met de stad en de toren in de diepte.

| ding | hoe het erbij kan staan |
|---|---|
| `tuindeur` | `#dicht` · `#rammel` · `#kier` · `#open`: dan kijk je de tuin in. Zet dan zijn grapje uit (`r.geen_grapje("tuindeur")`): dat rammelt aan een dichte deur |
| `tuindeurbord` | gewoon, of `tuindeurbord#licht`. De letters komen op `borden.tuindeur`; `borden.leitje` is het leitje van de toeter |
| `kasraam` | `#wit` · `#schaduw` met lus: daarbinnen loopt iemand met een hoed heen en weer (bij `#schaduw1` drinkt hij) |
| `tak` | `#0`: in de dikke bes zit de worm · `#wiebel` met lus: de bes wiebelt · `#zonder`: hij is eruit, en de dikke bes is weg |
| `bes` | eerst niets. `await r.loop("maatje", "maatje")`, `r.kijk_naar_ons()` en dan `await r.toon("bes", r.kade["valt"]["bes"])`: er valt een bes op de neus van Stip, met paarse spetters, en dan is hij weer weg |
| `kleintje` | eerst niets. `kleintje#0`, `#krul0 #krul1`: hij zit op de muur, naast het poortje, en krult zich op bij een tik |
| `toeter` `leitje` `karretje` | de toeter en het leitje van het dak, op een karretje: `#0` · `#stoot0` · `#stoot1`. Een tik op het karretje is er ook een op de toeter |
| `toren` | `#schildpad` (lus, met knipperen) · `#duikt` · `#0`. Het schildpadje zit een raam lager dan op het dak |

- **Waaw:** `r.verschijn("waaw", "tak")`, en zet daarna `tak#zonder`: de worm ligt precies onder `tak.vak`. Dan zweeft de letter in de lucht (`tak.letter`), en `tak.muur` is waar hij op de dekstenen staat: `await r.figuur.vlieg(Vector2(...), 0.6)`. Beide zijn het midden van de letter, in kunstpixels.
- **Wie waar staat.** De zusjes staan onder het raam bij de muur, tegen elkaar aan (`noera_muur yara_muur rana_muur`); jij en Stip vooraan, naast het leitje (`speler maatje`). Zo zie je alle gezichten, en staat er niemand voor de deur, het raam, het bord of het leitje. Wie van de kade komt loopt vanzelf door tot daar (`binnen` bij die uitgang), en wie iets of iemand aantikt blijft er ook staan (`loop` en `bij`): bij de tuindeur en de tuinman is dat `tuindeur`, vlak onder de deur. `rana_karretje` is echt achter het karretje: je ziet haar strik en haar staart, en ze komt er met een sprong vandaan. Knijpt ze in de bal van de toeter, zet haar dan op `rana_toeter`: daar is haar kop te zien. Gaat het om de tuindeur, dan staan jij en Stip in hoofdstukje 6 op `VOOR_DE_DEUR`, naast elkaar: loop je er zelf heen, dan komt zij achter je te staan.
- **De tuinman** staat in de open deur op `tuinman`, met `tuinman@thee`: zijn twee glazen zijn te zien. Wie de tuin in rent gaat achter hem langs, en verdwijnt daar in de deur (`buiten` bij die uitgang): `r.loopt("zusjes", "tuin")` en `r.loopt("rana", "tuin")`.
- **Van dichtbij:** `zoom.kasraam|tak|toeter|tuindeur`. Met `tuindeur` past het bord met de hele deur in beeld, ook op een tablet.

### Markt (`plekken/markt/`)
De plek van verhaal 3, hoofdstukje 3 (`hoofdstuk13.gd`): midden op de dag, geen nacht. Recht van voren getekend, zoals de heuvel. Links de viskraam, rechts de dadelkraam, ertussen de haan op zijn kratten; erachter het water, met links de toren en rechts een roze huis. Zoals hij in `plek.json` staat is alles dicht. Uitgang: `grotetrap`, rechts.

```
Marktdag.geluid(r)                   in de functie van de plek: dicht hoor je alleen de zeilen (laag markt), open is er geroezemoes (markt_open)
await Marktdag.open(r)               alle luiken een voor een open, de zonneschermen rollen uit, de slingers hangen. De dadelkraam blijft onder zijn doek
await Marktdag.dicht(r)              klap, klap: de luiken weer dicht. Ligt het doek er niet meer, dan gaat de dadelkraam mee dicht
await Marktdag.doek_eraf(r, f)       het doek glijdt van de dadelkraam. f() is het moment dat je erin kijkt: zet daar Rana neer
r.zet("rana", "markt/rana_kraam", {"plaat": "rana@vol"})      ze zit tussen de dadels, met bolle wangen en het masker op haar kop. Rent ze weg met de zak dadels, dan is ze rana@zak: r.zet("rana", "markt/rana_dadels", {"plaat": "rana@zak"}), en dan r.loopt("rana", "grotetrap")
r.zet("nabil", "markt/nabil_boot", {"plaat": "nabil@kist"})   de kist drupt op zijn rug. Houding sip: hij loopt krom. await r.loopt("nabil", "nabil_links") en r.weg("nabil"): achter een kraam zie je hem niet
```

| ding | hoe het erbij kan staan |
|---|---|
| `viskraam` `dadelkraam` | het huisje zelf: palen, toonbank, en wat je binnen ziet als het luik open is |
| `luik` (van de viskraam) `luik_dadel` | `#dicht` · `#kier` (twee ogen) · `#knipper` · `#open`. Is het open, zet zijn grapje dan uit: `r.geen_grapje("luik")` |
| `scherm_vis` `scherm_dadel` | het zonnescherm: `#op` (opgerold) · `#half` · `#uit`. Het grapje zit op `scherm_dadel`: uit tot het dag is |
| `slingers` | `#rol` · `#waai` met lus |
| `huisluiken` | `#dicht` · `#een` · `#open` |
| `viskraambord` `dadelkraambord` `haanbord` | leeg hout, ook met `#licht`. Alleen dat van de dadelkraam geeft uit zichzelf al licht, zwak (`#zwak0` tot `2`). Letters op `borden.viskraam`, `dadelkraam`, `haan`, en `mand` (het halve bordje) |
| `pan` `vuurtje` | de steelpan is de letter Sien (de drie vingers van de ovenwant over zijn steel zijn de tandjes): `#0` · `#sis` met lus. Het vuurtje brandt altijd |
| `viskist` | eerst niets. `#0` · `#1` `#2`: een staart zwiept |
| `doek` | `#ligt` · `#beweegt` met lus · `#glijdt0` tot `2` · `niets` |
| `moenier` `kraamplankje` | de muis die de letter Miem is, op zijn plankje links aan de dadelkraam: eerst niets, dan `#0` · `#kauwt` met lus · `#kijkt` · `#rust` met lus (hij zit, en neemt zo nu en dan een hapje). Hij blijft zitten, ook als de luiken dichtklappen. Dezelfde muis zit in de leeszaal bij de ladder (hoofdstukje 14) en slaapt op de vensterbank van de werkplaats (`#slaapt`, 15). Hoe hij getekend is: `muis.gd` |
| `dana` | Dana de dolfijn, ver weg op het water: `r.grapje("dana")`, en ze springt een keer |
| `masker` | eerst niets. Een kop met vlekken op een stokje: `#0`, en met een gekkere bek `#bek1` `#bek2` `#bek3`. Omhoog en omlaag: `await r.toon("masker", r.kade["valt"]["masker_op"])` en `masker_weg` |
| `dadels` `zakdadels` | twee bakken op de toonbank (die staan er altijd: het doek ligt erover), en een zak om mee te nemen (eerst niets) |
| `pit` `meeuw` | eerst niets. `await r.toon("pit", r.kade["valt"]["pit"])`: hij rolt onder het doek vandaan. `valt.meeuw`: ze duikt, pakt een vis en is weg |
| `mand` | eerst niets: `r.uitladen(b, "mand")` zet hem dicht naast de haan (`mand`). `#wiebel0` `#wiebel1` · `#kier` (twee oogjes) · `#krab` met `#krab1` |
| `kratten` | de haan staat er bovenop: `r.zet("haan", "markt/haan")` |

- **Bootjes:** twee die wachten en twee die liggen, zoals op de kade (`boot` in `markt.json`). Aan de kade hangen hun zeilen tussen de twee borden, boven de haan. Een tik op de haan is voor hem, en niet voor het zeil achter hem: een dier dat je echt raakt gaat voor een bootje.
- **Sien naast Miem zonder Kaaf is vergif.** Wek op de markt dus nooit met `r.wek()` of `r.maak_wakker()`, want die wekken op elk bord tegelijk: neem `r.wek_op("viskraam", [1])`, en is *samak* af, dan in een keer `"alles"`. Wat er op welk moment in goud mag staan staat in `HALF` in `tests/h13proef.gd`; elk ander stukje is daar een fout.
- **Sien en Miem:** `r.verschijn("sien", "pan")` en `r.verschijn("miem", "moenier")`: `vak` is waar de letter precies over het ding past, `letter` waar hij daarna zweeft. De lijn komt uit `letters.json`: verandert een streek, bak de markt dan opnieuw, en kijk `vak` na.
- **Wie waar staat.** Jij en Stip vooraan (`speler maatje`), en voor de dadelkraam blijft het leeg: daar rolt de pit, en rent Rana weg. De mand staat helemaal vooraan, dus daar kan niemand voor staan. Wat je ook aantikt, je staat nooit voor een bord of voor de pan; Stip wijst van opzij (`stip_viskraam stip_dadelkraam stip_kratten stip_mand`). Komt Nabil bij de viskraam (`nabil_vis`), haal Stip dan eerst naar `stip_viskraam`: anders staan ze op elkaar.
- **Van dichtbij:** `zoom.zee|haan|viskraam|dadelkraam|moenier|pan|mand`.

### Tuin (`plekken/tuin/`)
De plek van hoofdstukje 7, en van een stuk van 8 en 9. Recht van voren getekend, zoals het dak, en altijd dag; alle borden hangen recht. Uitgangen: `heuvel` (de poort) en `tuinhuis` (het paadje in de klimop: houd het dicht tot de klimop open is).

| ding | hoe het erbij kan staan |
|---|---|
| `bloembed` | `#slap` (zo begint het) · `#fris` (ze hebben water gehad) |
| `strik_rood` `strik_geel` `strik_blauw` | `#0` · `#duikt0` `#duikt1`. Bloemen met een strik: ze staan waar straks de koppen van Rana, Noera en Yara zitten. Haal ze dan weg (`r.beeld("strik_rood", "")`) |
| `bedspul` | er is eerst niets. `#kussen` · `#deken` (en het kussen) · `#thee` (en die twee, met drie lege glazen) |
| `moerbeiboom` | `#dorst` (zo begint hij) · `#1` `#2` `#3` steeds groener · `#vol`, met rijpe bessen |
| `klimop` | `#dicht` · `#ritselt` · `#tilt` (een tak tilt hem op) · `#paadje` (open; aan het eind steekt de nok van het tuinhuis omhoog, in het klein) |
| `kruiwagen` | `#vol` (met een kussen en een deken) · `#leeg` |
| `glas` | jouw thee, op de paal van het hekje: `#vol` · `#leeg`. Een tik: hij is even leeg, en wordt weer volgeschonken |
| `regenton` | een tik, en er springt een kikkertje uit, en weer in |
| `kleintje` | er is eerst niets. `r.beeld("kleintje", "kleintje#0")`: het zit op het hekje, naast stokje 4 |
| `geel_blad` `bloemblad` | er is eerst niets. `await r.toon("geel_blad", r.kade["valt"]["geel_blad"])`: er dwarrelt een blad uit de boom, en `bloemblad` valt uit het bed. Op Stips neus staat in `tuin.json` bij `valt_uitleg` |
| `bloembedbord` `boombord` | leeg hout, ook met `#licht` |
| `stok_1` tot en met `stok_4`, `stok_los` | een stokje met een leeg bordje. `stok_1` staat het dichtst bij de poort |

- In `tuin.json`: `toren.top`, `borden.bloembed|boom`, `kruiwagen.wie` (daar ligt de tuinman als hij slaapt), `zoom.strook|bed|boom|klimop`, en
- **de planten:** `planten.1|2|3|4|los`: `voet` = waar het stokje in de aarde staat. Een letter hangt er links aan als een vlag, van `voet` - 35 tot `voet` + 2, en past dan boven het hekje en naast zijn buur; `hoog` is een Alif op die maat. `bordje` is het lege hout. Het tikvlak van een stokje neemt de plant mee.
- **de koppen:** `bed.rana|noera|yara`, voor `Kijkgat.los(r.wereld, "rana/bed#0", r.kade["bed"]["rana"])`. Ze zitten voor de bloemen en het bord, en achter de rand van het bed (`bedrand`) en wat er in `bedspul` ligt. Boven hun oren begint het bord.
- **Waar je naar luistert:** de stokjes, het bed en de twee borden schudden bij een tik alleen even, maar het verhaal hoort het wel: `r.grapjes["stok_los"]`, `r.tik("bloembed", ...)`. Elk ding zegt zelf waar jouw dier ervoor gaat staan (`loop` in `plek.json`): voor geen bord en geen plant.
- **Wie waar staat:** iedereen vooraan op een rij, van links naar rechts `stip_moerbeiboom`, `bed`, `tuinman_boom`, `speler`, `stip_bloembed`, `boom`, `noera_bed` en de zusjes, `strook`, `tuinman_bed`. `tuinman_strook` is in de poort, naast de planten; op `tuinman_giet` valt het water van zijn gieter in het bloembed. Zet niemand anders op `tuinman_boom` als Stip nog op `stip_klimop` of `stip_regenton` staat: dat is dezelfde plaats. `test_tuin.gd` zegt welke er samen kunnen (`SAMEN`).

### De grote trap (`plekken/grotetrap/`)
De plek van hoofdstukje 11 (ochtend) en 15 (nacht), recht van voren getekend. In het midden een blok met een deur als een boek, met de rug rechts; aan twee kanten een trap die met een bocht het beeld uit loopt. Rechts zie je achter de leuning een stukje haven, links hangt 's nachts de maan: daar kiest het kind tussen, en dat is op elke maat te zien. `kant` is hieronder altijd `"rechts"` (jamien, langs de bootjes, waar Miem zit) of `"links"` (jasaar, langs de maan, waar Sien zit).

| ding | hoe het erbij kan staan |
|---|---|
| `boekdeur` | `#dicht #kier #half #open`. Staat ze open, dan is het erachter donker, en is het `luikje` op de deur weg (`Trap.deur` doet het allebei) |
| `luikje` | `#dicht #half #open`: open is het er donker, met plaats voor twee ogen |
| `leeslint` | gewoon · `#trek` (je trekt eraan) · `#wapper0 #wapper1 #wapper2` |
| `kar` | `#doek` · `#beweeg0 #beweeg1` · `#krult0 #krult1` (er krult een staartje onderuit) · `#glijdt0 #glijdt1` · `#open` (met de krul: de letter Kaaf past er precies overheen, `r.verschijn("kaaf", "kar")`) · `#leeg` (Rana is eruit). In de nacht: `""` |
| `pijl` | draait vanzelf rond, `#0` tot `#7`; `#0` is naar rechts, `#4` naar links. Met de haan erop: `Wijzer`, hieronder |
| `lantaarn_links_0..9`, `lantaarn_rechts_0..9` | `lantaarn#uit` · `lantaarn#aan`; 0 is de onderste |
| `boekdeurbord`, `wijzerbord`, `rondbord` | elk ook `#licht`. In de nachtplaat zit het schijnsel van `boekdeurbord` al. Het ronde bordje is er eerst niet: `r.beeld("rondbord", "rondbord")` |
| `yasmin` | de eend, op het water rechts van de deur. Overdag zwemt ze, met een kurk in haar snavel; in de nacht `#slaapt` en `#kijkt` |
| `krab`, `meeuw`, `veer` | eerst niets, en alleen voor de nacht. `r.beeld("krab", "krab#rust")` op een tree van de rechter trap (ook `#loopA #loopB #knipA`), `r.beeld("meeuw", "meeuw", true)` slapend op de linker leuning, met de maan achter zich |
| `trap_links`, `trap_rechts` | de leuningen. Hier tikt het kind op een trap: `await r.tik("trap_rechts")`, en dan gloeit ze. Een trap is geen uitgang: het verhaal brengt je zelf naar het dak. Voor een tik tussendoor: `r.grapjes["trap_links"]` = `Trap.hup` |
| `toren` | `#schildpad` (lus) · `#duikt` · `#0`. Het schildpadje zit weer een raam lager dan in verhaal 2 |

```
const Trap := preload("res://plekken/grotetrap/trap.gd")
await Trap.hup(r, "links")            Stip hupt drie treden op en weer af; een derde woord zegt hoeveel
await Trap.lantaarns(r, "rechts")     een voor een aan, van onder naar boven, elk een toon hoger. De reis onthoudt het
await Trap.halverwege(r, "rechts")    jij en Stip gaan de trap op, tot bij de krab of de meeuw
await Trap.verder(r, "rechts")        ... en het beeld uit. Daarna `await r.reis.ga("dak")`, en niet r.naar("dak"): ze zijn hier al weg
await Trap.luikje(r, true)            het schuift open; false = heel zacht weer dicht
await Trap.deur(r, true)              ze draait open als een kaft, met een wolk stof; false = dicht
await Trap.snurk(r)                   zo hard als tien toeters: de deur trilt, en het leeslint wappert
const Wijzer := preload("res://plekken/grotetrap/wijzer.gd")
var z := Wijzer.zet(r, true)          in de functie van de plek, elke keer. true = met de haan erop: die draait mee, en zijn snavel gaat als hij praat
z.kijk("rechts")                      hij draait even naar die kant, wacht, en gaat dan verder: om de beurt, zolang het kind nog denkt
await z.tol()                         drie keer vlug rond, met gepiep: voor een tik op de wijzer (r.grapjes["wijzer"]). Zonder haan doet de plek dat zelf
await z.sta_stil("links")             met een ruk stil, en de haan wijst met zijn snavel. De reis onthoudt het
z.slaap()                             weg is zijn kop
```
- **Wie waar staat.** Stip (`maatje`), het leeslint, jij (`speler`), en dan wie erbij is: `baba` of `rana`. (Op `rana_kar` staat ze achter de kar, en dan is haar gezicht niet te zien.) Gaat de deur open, dan jij en Stip op `speler_opzij` en `maatje_opzij`: dan is de hele opening te zien. In de nacht `speler_nacht` en `maatje_nacht`: de twee trappen, de borden en de letters op de leuningen blijven vrij.
- **De leeuw** is eerst alleen twee ogen (`leeuw@ogen`): `r.zet("leeuw", "grotetrap/luikje", {"plaat": "leeuw@ogen"})`, en in de open deur `ogen_laag`, `ogen_midden` en `ogen_hoog`. Daar zitten ze net zo hoog als bij `leeuw@deur` op `leeuw`.
- **Halverwege blijf je op je tree** als je op de krab of de meeuw tikt (`blijf` bij dat ding in `plek.json`). Iets anders waar het verhaal om vraagt laat jouw dier naar beneden springen, en vooraan gaan staan.
- **De treden** staan in `treden` (`links`, `rechts`: tien keer `[x, y, hoog]`, van onder naar boven): `Trap.spring(r, "maatje", r.kade["treden"]["links"][0])` is een sprongetje erheen, voor wie hier al staat. De eerste drie zijn ook staplekken (`trap_links_1` tot en met `_3`), net als `speler_halte_links` en `maatje_halte_links`; `trap_links` en `trap_rechts` zijn ervoor, op de grond.
- **De letters op de leuning** (`leuning.links|rechts`: `letter`, `hoog`, `vorm`) maak je met `LetterFiguur.maak("miem", 28.0, "midden")`: onderaan, naast de deur. De paal met Jaa staat verder naar links, dus Jaa komt nooit voor Sien. Gaat het tekenvlak open, dan ligt dat over de trappen heen: `r.zoom("kiezen")`, en laat ze naar `boven` springen. Boven het vlak zie je dan nog de maan met Sien, en de bootjes met Miem.
- `grotetrap.json`: `borden.boekdeur|wijzer|rond`, `luikje`, `deur.gat|ogen|leeuw`, `wijzer.haan`, `kar`, `leuning`, `valt.veer` (`r.toon("veer", ...)`: hij dwarrelt naar je toe), `zoom.kiezen|boekdeur|luikje|kar|wijzer|trap_links|trap_rechts`. Van licht (vel `licht3`): `boek pijl_jamien pijl_jasaar pijlen bed`.
- **Terwijl het kind kiest zweeft er niets boven het bord:** een bootje van licht zou zeggen dat *jamien* bootje betekent. De pijl van licht komt pas als het gelezen is.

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
- **Op haar plank** hangt haar staart achter het hout omlaag, en zwaait na als ze landt. Hangt daar net een bord van de plek achter (`wereld.stip_mag`), dan houdt ze hem zolang bij zich. Hangt hij over de balk, dan ook. Zit het hout voor iemands ogen, of zij zelf, dan hangt de plank lager, of een klein stukje hoger (`_ogen_vrij()` in `regie.gd`), en helpt dat niet, dan gaat ze een stukje opzij staan (`_op_de_plank()`). Dat rekent ze uit als het bord komt: zoomt het beeld dan nog, wacht dan eerst op `r.roep._zoom_klaar()`. Een nieuw dier heeft zijn ogen in `OGEN` in `dier.gd` nodig. Een tik op haar of op haar stip geeft een hint, zoals overal. Komt er later iemand met zijn ogen achter haar terecht, dan hupt ze alsnog opzij, ook terwijl het kind leest (`_maak_plaats()`); alleen zolang het bord een letter aanwijst blijft ze daarbij.
- **In de balk** zit hij links, aan de rand van het scherm, en de rij speldjes begint er net naast (`NAAST_DE_STIP` in `paneel.gd`).
- **Zegt ze «Stip!», dan licht hij mee op**, bij elke keer dat ze het in die zin zegt (`regie._glinster_mee`, `ui/glinster.gd`): in de balk, op haar plank en op de plek. Dat gaat vanzelf, ook bij een nieuwe zin met «Stip!» erin.
- **In de avond en de nacht** krijgt zij meer licht dan de anderen (`_licht_dier()` in `wereld.gd`): haar vacht is donker.
- **Ze springt in plaats van te lopen**, ook met `r.loop` en `dier.ga()`: vier beeldjes per sprong (`Hup.beeld`, `Hup.boog`), en precies zoveel sprongen dat ze landt waar ze heen moet. Elk dier met een `hupA` in zijn vel doet dat.
- **Luisteren gaat vanzelf.** Is het oor open, dan luistert ze op de plek, op haar plank en op haar portret (het gevoel `luistert`; `paneel.luistert`). Zit ze of doet ze iets anders, dan blijft ze dat doen.
- Verder kan ze alles wat elk dier kan, en `kwispel` en `hap`; dragen, sjouwen en aan de vloer ruiken niet. Haar staart is altijd aan de kant waar ze niet heen kijkt: kijkt ze naar rechts, laat links van haar dan 27 kunstpixels vrij. Luistert ze dan zijn het er 32, is ze blij 35, en als ze schrikt 39.
- **In de sloep** (`film.gd`): `ZIT` zegt waar ze zitten, en `AAN` hoe ver langs de kade de sloep eerst aanlegt. Zo is ze daar helemaal in beeld, ook haar staart. `test_stip.gd` kijkt dat na.

**Verhaal 3 heeft er drie, een per plek**: `licht3` van de grote trap, `licht4` van de leeszaal en `licht5` van de markt, en zo ook `spul`, `bootjes` en `figuren`; en een dier mag een derde vel hebben (`dieren/rana3`). Het werkt net als bij verhaal 2.

**Verhaal 2 heeft een tweede vel**: `licht2`, `spul2`, `bootjes2` en `figuren2`. Je vraagt gewoon `Platen.plaat("licht", "moerbeien")`: staat het niet in het eerste vel, dan kijkt `Platen` in het tweede. Een dier kan er ook een hebben, met houdingen van later (`dieren/baba2`). In `licht2`: `moerbeien meisjes planten huis hand noera yara post lantaarn`. In `spul2`:
- `tas/koffer`, `tas/pakje` en `tas/briefje_waaw`, en `briefje_waaw` van dichtbij: de middelste letter is goud.
- Achter het natte raam van de kas, met (0, 0) in het midden: `ruit/theeblad` (de voorste rand is precies de lijn van Taa: wie de letter veegt ziet het blad), `ruit/kas` (om vrij op te tekenen: een bloempot, blad, en een natte neus), `ruit/glas` (vol, met damp; zijn voeten horen op rij -5) en `ruit/poot` (hij komt van links; (0, 0) is het midden van het glas dat hij pakt).
- `kleintje#0 #1` kruipt, `#krul0` is half opgekruld, `#krul1` is een oe-krul · `bes` · `druppel#0` valt of loopt, `druppel#1` blijft rond op het glas zitten.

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

### Noera, Yara en de tuinman (verhaal 2)
`noera yara tuinman` werken net zo, met een eigen portret en alle gewone houdingen. Wie wie is van de zusjes zie je aan haar strik (rood, geel en blauw uit `EigenBord.KLEUR`), en ook aan haar vacht en hoe ze doet: Rana is rossig, Noera zilvergrijs en rustig, Yara crème met vlekken en altijd in beweging. De tuinman is een oude das met zijn poten op zijn rug; op zijn schort zit een lapje waar zijn naam hoort, en dat is leeg. Erbij:

| wie | houding | wat je ziet |
|---|---|---|
| `rana` `noera` `yara` | `schud` | ze schudt het water uit haar vacht, en de druppels vliegen in het rond (bij Rana uit een tweede vel, `dieren/rana2`: het spel vindt het vanzelf) |
| `noera` en `yara` | `springt` `glijdt` `duikt` `gaapt` `kwispel` | zoals Rana. Bij Noera gaat alleen het puntje van haar staart heen en weer, Yara hupst van de ene poot op de andere. `gaapt` is ook goed om een bes op te vangen: zittend, met haar mond wijd open |
| `yara` | `jojo` | ze zit, met een poot vooruit, en daaronder gaan twee blauwe jojo's op en neer (alleen van voren) |
| `tuinman` | `giet` `giet_leeg` | uit de gieter in zijn poot; er komt niets uit |
| | `buigt` `schort` | over de aarde; hij kijkt op zijn schort (er staat niets op) |
| | `hap` | een glas thee |
| `baba` | `springt` | van het bankje af. Dit ligt in een tweede vel (`dieren/baba2`), en het spel vindt het vanzelf |
| `baba` | `dut` `dut_oog` | verhaal 3 (`dieren/baba3`): hij zit met zijn ogen dicht; er gaat een oog open. Hij praat ook zo |
| `rana` | `kruimels` `koekjes`, en `sip` als ze loopt | verhaal 3 (`dieren/rana3`): kruimels op haar neus; op haar achterpoten met in elke poot een koekje (zo praat ze ook, allebei); ze sjokt, met haar ogen dicht |

**Met iets erbij** (`"plaat": "tuinman@thee"`): staan, kijken, knipperen, praten en lopen kunnen ze allemaal, en `blij` ook. Een houding die er niet is wordt gewoon staan, dus zet iemand die iets draagt niet op `zit`.
- `tuinman@thee`: een glas in elke poot. Bij `wijs` houdt hij je er een voor. `tuinman@gieter`: `giet`, `giet_leeg`, `buigt`, `wijs`, `wuif` en `sip` doen het ook.
- `rana@handdoeken`: op haar achterpoten, en ze kijkt net over de stapel heen. `zit` doet het ook: zo gaat ze op het bankje zitten.
- `nabil@bankje`: het bankje op zijn rug en het pakje aan zijn slurf; `nabil@pakje` alleen het pakje. Bij allebei wuift hij met `wuif` of `wiebelt` met zijn slurf, en het pakje zwaait mee.
- `baba@verf`: zoals `baba@theepot`, met drie potten op een blad. Bij `kijk` gaat er een oog open.

**Losse stukjes** staan in `beeld/figuren2`. Vraag ze gewoon bij `figuren`: `Kijkgat.los(r.wereld, "noera/bed#0", r.kade["bed"]["noera"])`. Praten: `n.wissel("noera/bed_praat" if ja else "noera/bed#0")`; knipperen gaat vanzelf.

| plaat | wat je ziet, en waar het punt (0, 0) ligt |
|---|---|
| `rana/bed` `noera/bed` `yara/bed` | een kop met een bloem erop, tussen de blaadjes: een paar rijen onder haar kin. `#0`, `#nat` (na de plons), `_praat` |
| `noera/raam` `yara/raam` | een kop in een raam, 29 breed en 25 hoog: midden op de vensterbank, haar poten hangen er 3 overheen. `#0`, `_praat` |
| `zusjes/raam` | drie koppen in een raam, 54 breed en 28 hoog, hetzelfde punt. `#0`, `_praat`, `#slaap` (slaperig), `_slaap_praat` (dan praat Yara) |
| `yasmin/groot#0`, `#gloeit` | Yasmin, de eend, van dichtbij in haar plas, met een jojo aan elke poot: midden onder de jojo's. In `figuren2.json` staat bij `eend` waar Jaa eroverheen past (`vak`, vanaf dat punt) en waar de jojo's zijn |
| `tuinman/kruiwagen`, `#schrik` | onderuit, zijn hoed over zijn ogen, en hij ademt: midden op de rand van de bak. Bij `#schrik` schiet hij overeind |
| `tuinman/billen#0`, `#wiebel` | hij zit vast in het deurtje: de vloer, midden in de opening |
| `nabil/pet` | alleen zijn pet: midden op de muur waar hij achter loopt. Met de klep naar rechts; loopt hij naar links, dan gespiegeld |

`test_figuren_2.gd` kijkt na of de letter over de hand past, en of de koppen passen in het echte bed en de echte ramen.

### De leeuw (verhaal 3)
Een reus in een gebreid vest, met een leesbrilletje laag op zijn neus en kruimels in zijn manen. Hij loopt nergens, en je ziet hem altijd van voren: kijkt hij de andere kant op (`kijkt` 0 of 3), dan draait alleen zijn kop, en de arm waarmee hij wijst. Zijn pen houdt hij altijd in dezelfde poot. Er zijn drie vellen:

| `plaat` | wat je ziet | (0, 0) |
|---|---|---|
| `leeuw` | achter zijn balie: 88 breed, 99 hoog, zijn poten 13 rijen over het blad. Onder de rand is hij al weggesneden, dus hij wordt óver de balie heen getekend | midden op de achterrand van het blad. Slaapt hij op het grote boek, dan de achterrand van het boek |
| `leeuw@deur` | helemaal, in de boekdeur: 104 hoog, en zijn manen puilen aan twee kanten net over de opening | midden op de drempel |
| `leeuw@ogen` | alleen zijn gouden ogen: 27 breed, 8 hoog. Teken zelf het donker erachter | midden ertussen |

```
r.zet("leeuw", "leeszaal/leeuw_balie")      r.wereld.dier("leeuw").houding = "schrijft"
r.zet("leeuw", "grotetrap/leeuw", {"plaat": "leeuw@deur", "houding": "donker"})
r.zet("leeuw", "grotetrap/<staplek>", {"plaat": "leeuw@ogen", "houding": "laag"})        zolang hij zo heet staat het luikje met twee ogen naast de ballon, en niet de leeuw
var o := Kijkgat.los(r.wereld, "leeuw@ogen/omlaag#0", punt, "dieren")                     of los: recht, opzij (naar rechts) en omlaag, met #0 en _praat; verder dicht#0 en blij#0
```
- **Praten in elke houding.** Heeft een dier `wijs_praatA` en `wijs_praatB`, dan gaat zijn mond terwijl hij wijst (`PRAAT_OOK` in `praten.gd`). De leeuw kan dat bij `sst wijs wijs_op schrijft buigt buigt_blij kaartje pen blij sip in_trommel reikt ik denkt geeft geeft_dadel`. Bij `leeuw@ogen` zie je het aan zijn oogleden.
- **Van ogen naar leeuw** gaat met `plekken/grotetrap/leeuwkomt.gd` (na `Trap.luikje` en `Trap.deur`): `await Leeuwkomt.kijkt(r, "baba")`, `kijkt(r, "speler")` (ze zoeken, en zakken tot bij jou), `knikt(r)` en `dicht(r)` achter het luikje; `await Leeuwkomt.ogen(r)` (heel laag, in de open deur) en `await Leeuwkomt.leeuw(r)` (hoger, en hoger, en dan komt hij eromheen uit het donker). Zijn ogen eindigen op het beeldpunt waar de leeuw ze heeft: `Platen.anker("dieren", "leeuw@deur/donker", "ogen", 0)`.
- **Hij wipt niet op achter zijn balie** (`GEEN_WIP` in `dier.gd`): anders kijk je onder hem door.

| houding | wat je ziet |
|---|---|
| `sst` | een teen voor zijn lippen, en zijn mond klein en rond. Waar zijn mond is staat in `leeuw.json` bij `anker["leeuw/sst"]["bek"][kijkt]`: daar begint het belletje. Ook in de deur |
| `waait` | zijn manen liggen plat en wapperen weg, met een paar kruimels: de wind komt van de kant die hij op kijkt |
| `wijs` `wijs_op` | opzij, over de koektrommel heen; schuin omhoog, naar het bord boven het gordijn |
| `schrijft` `pen` | hij schrijft op een blaadje, van rechts naar links zoals hij het ziet; hij kijkt op, met zijn pen omhoog |
| `tikt` `buigt` `buigt_blij` | hij hangt over de balie, met zijn neus bijna tegen de jouwe. Bij `tikt` gaat zijn pen op en neer, boven het bord aan de voorkant |
| `kaartje` | een leeg kaartje in twee poten: tussen zijn poten is er 30 bij 20 plaats voor letters, en het midden staat bij `anker` als `kaart` |
| `in_trommel` `reikt` `reikt_koek` `geeft` `hap` | hij kijkt opzij omlaag; zijn poot gaat naar de trommel, leeg of met een koekje; hij houdt je er een voor; hij eet er een |
| `dadel` `geeft_dadel` | hetzelfde met een dadel, uit de zak op zijn balie |
| `gooit` | hij gooit een sok, naar de kant die hij op kijkt. Bij `gooitB` is de sok weg |
| `bladert` | hij veegt een bladzijde om, zoals in het grote boek: van links naar rechts |
| `ik` `denkt` `om` `duikt` | zijn poot op zijn borst; een poot tegen zijn kin; hij kijkt achter zich; alleen zijn ogen en zijn manen nog boven de rand |
| `gaapt` `slaapt` `slaapt_oog` | zonder geluid; met zijn kop op het blad of het boek, en hij snurkt (bij `slaaptB` met zijn mond open); er gaat een oog open |
| `leeuw@deur`: `donker` `wenk` | zie hierboven; kom maar binnen |

Zijn portret heeft twee gevoelens erbij: `sst` en `slaap`. `test_figuren_3_leeuw.gd` kijkt na of zijn ogen op het beeldpunt overgaan in zijn gezicht, en of hij past in het luikje, in de deur en achter zijn balie.

### De haan (verhaal 3)
De omroeper van de markt: een gouden kraag, een kam, een speld aan een lint, en een staart in de kleuren van de zonneschermen. `haan` is een gewoon dier van 47 breed en 56 hoog, met alle gewone houdingen (hij kan lopen, maar in het verhaal doet hij dat nooit). Praat hij, dan houdt hij een vleugel naast zijn snavel. Erbij:

| houding | wat je ziet |
|---|---|
| `open` | hij staat met zijn snavel wijd open, en ademt: zo staat hij al drie dagen |
| `kraai` | `dier.doe("kraai", 1500)`: een diepe teug, omhoog, en dan alles eruit. Alleen de teug: `houding = "kraaiA"` |
| `kraait` | hetzelfde einde, zolang als de stem duurt; hij trilt. Op zijn portret is dat het gevoel `kraait` |
| `bord` `wijs` | hij wijst naar het bord onder zijn poten, of opzij, en kijkt er zelf niet naar. Praten kan zo ook (`bord_praatA` en `B`) |
| `borst` | zijn borst vooruit en zijn ogen dicht: hij wacht op jou |
| `slaapt` | op een poot, met zijn kop onder zijn vleugel |
| `snavel` | hij wijst met zijn snavel |

**Met geluid:** `dier.doe("kraai", 2900)`, en een halve tel later `Geluid.speel("haan_kraait")` (2,4 tellen, zonder woorden). Zijn zin met *Kukelekuuu* zegt zijn stem zelf: dan is `houding = "kraait"` genoeg.

`await r.vliegt("haan")`: in een sprong het beeld uit, en dan is hij weg tot `r.zet()` zegt waar hij is. `r.vliegt("haan", Vector2(-120, -330), 1.0)` = de andere kant op, en langzamer.

**Los**, in `beeld/figuren5` (vraag het gewoon bij `figuren`, met `Kijkgat.los`):

| plaat | wat je ziet, en waar (0, 0) ligt |
|---|---|
| `haan/draai#0` tot `#7` | op de wijzer, elke keer een achtste slag verder: 0 = naar rechts, 2 = recht naar je toe, 4 = naar links, 6 = van achteren. De pijl van de grote trap heeft dezelfde acht standen. (0, 0) = waar hij op de pijl staat (`wijzer.haan` in `grotetrap.json`). Praat hij, wissel dan met `haan/draai_praat#n`; en is hij duizelig, dan `haan/draai_duizelig#n` |
| `haan/jamien` `haan/jasaar` | hij wijst met zijn snavel, naar rechts of naar links: hetzelfde punt. `#0` `_praat`, en dan valt hij in slaap: `_moe#0` `_moe_praat` `_slaap` |
| `haan/deur_rechts` `haan/deur_links` | alleen zijn kop, van achter die kant van een deuropening. (0, 0) = de rand, op de vloer. Hij komt in drie stappen: `_komt#0` `_komt#1` `#0`; dan `_praat` en `_schrik#0` |

Zijn portret heeft drie gevoelens erbij: `slaap`, `kraait` en `duizelig` (er draait een krul in zijn ogen). `test_figuren_3_haan.gd` kijkt na of je van ver ziet dat zijn snavel open is, of hij dezelfde kant op kijkt als de pijl, en of hij past in de deur van de leeszaal.

**Voor de markt en de leeszaal** zijn er ook `rana@vol` (tussen de dadels, met bolle wangen en een masker op haar kop; een eigen portret), `nabil@kist` (`sip` = krom, en `sjouw` = helemaal krom, met zweet: zo loopt en praat hij ook) en `nabil@kaartje` (een leeg kaartje op zijn pet; een eigen portret, met bij `anker` waar er letters op passen).

## Proeven
`gereedschap/spel/test.sh` draait alles in `spel/tests/`, zonder scherm: ruim zevenhonderd proeven in honderdvijftig bestanden. `test.sh h3` draait alleen wat h3 in zijn naam heeft. Bovenaan elk bestand staat wat het nakijkt. Vraagt het spel iets aan een plek of een figuur die al weg is, dan zegt de motor in een proef waar dat gebeurt, en is de proef rood. In de browser valt het spel daar om: het beeld staat stil.
- **Per hoofdstukje** (`test_h1_*` tot en met `test_h10_*`). Van begin tot eind in de rust-stand: `_met_stem`, `_stem_onbekend`, `_stil` en `_zonder_microfoon`. Dat gaat snel, maar daar valt niet op wat er tussen twee stappen misgaat. Daarom ook in echte tijd, tien keer zo snel, met de stemmen, het wachten en een echte vinger op het glas (`echtproef.gd`): `_echt`, `_tikken`, `_weg_en_terug` en `_draai`. `_echt` kan ook meten hoe lang het kind achter elkaar alleen maar kijkt (`Kijkt` in `echtproef.gd`): in hoofdstukje 2 tot en met 5 is dat hoogstens 20 tellen, en langer dan 25 mag het daar niet worden. `_vooruit` kijkt naar wat er vast klaargezet wordt. Een nieuw hoofdstukje krijgt ze allemaal. (Soms staan er een paar samen: bij 5 zitten de laatste drie van de rust-stand in `_stil`, bij 3 zit het tikken in `_anders`, en bij 5 in `_hints` en `_spelen`.)
- **De tabellen uit `VERHAAL.md`** ("Waar je op kunt tikken", "Als het anders loopt", "Hints") staan in `test_h2_anders.gd` en `_hints`, `test_h3_anders.gd`, `test_h4_tikken.gd`, en `test_h5_hints.gd` met `_spelen`.
- **Een kind dat alles door elkaar doet** (`zwerfproef.gd`), voor elk hoofdstukje met meer plekken of taken: `func test_door_elkaar(): for z in 20: await _zwerf(3, z)` laat twintig kinderen rondtikken, weggaan en terugkomen, en ze moeten er allemaal uitkomen; `_volgt_de_hints(3)` is een kind dat doet wat Stip aanwijst; en `_alle_standen(3)` loopt zonder toeval alles af: elke stand waar het hoofdstukje in kan komen, met alles wat het kind daar kan doen, en vanaf elke stand moet het einde te halen zijn.
- **De plekken en de figuren** (`test_kade.gd`, `test_plein.gd`, `test_werkplaats.gd`, `test_dak.gd`, `test_tuin.gd`, `test_figuren.gd`): past de letter over zijn ding, raakt een vinger wat hij lijkt te raken, en is er overal ruimte. `test_reis_kaart.gd` en `test_reis_slot.gd` lopen langs elke plek die er is.
- **Schrijven:** `test_schrijver.gd` en `test_schrijf_*.gd` kijken naar het oordeel, het tekenvlak op een bord en de lucht, met de nagemaakte kinderhand (`kinderhand.gd`); `test_bordwerk.gd`, `test_tekenkomst.gd`, `test_handen.gd`, `test_plekjes.gd` en `test_toeter.gd` naar wat de regie ermee doet, en `test_bord_echt.gd` in echte tijd. `test_lichtjes_in_beeld.gd` kijkt op elke maat of de lichtjes van een letter bij het streepje te zien blijven, en `test_meekijkers_echt.gd` wie er opkijkt als er een letter landt. Voor verhaal 2 zijn er `test_tekens.gd` (de drie klinkertekens, twee lichtjes, de lijn in de lucht; en dat de borden van verhaal 1 op het beeldpunt gelijk blijven), `test_midden.gd` (een letter in het midden, en Raa naast Daal), `test_half_bord.gd` en `test_toeter_2.gd`. Een proef met een regie op een plek maar zonder hoofdstukje begint met `Toneelproef` (`toneelproef.gd`).
- **De ruimte op het scherm:** `test_balk.gd` en `test_balk_echt.gd` (hoe de balk, de plek en het tekenvlak het scherm delen, ook als het toestel draait en als de film uit is).
- **Letters en hokjes:** `test_schrift.gd`, `test_hokjes.gd` (ze groeien nooit aan elkaar) en `test_lange_namen.gd` (elke letter met een lange naam, voor de verhalen die komen).
- **Is alles er voor verhaal 3** (`test_verhaal_3_lijst.gd`): de lijst achter in `VERHAAL-3.md`, naast wat er echt is: licht, tas, lading, streken, houdingen, portretten, geluid, en elk ding op elke plek, ook in de laatste nacht (`tests/nep/boekplekken.gd`). Heeft een hoofdstukje iets nieuws nodig, zet het daar dan bij.
- **Het boek en je boekje** (`test_boek*.gd`, `test_boekje.gd`): een bladzijde die wakker wordt, vegen, bladeren, wie het verhaal of het kind het boek afpakt, elk scherm, en elk soort kind door het nagemaakte `nep/hoofdstuk11.gd`. In een browser: `gereedschap/spel/nepbouw.sh tmp/uit-nep11 11`.
- **Praten en roepen** zonder hoofdstukje, met elk soort kind: `test_roepen*.gd` en `test_praten*.gd` (`roepplek.gd` zet een plek klaar, `kind_oor.gd` is een kind dat even nadenkt, `roepproef.gd` doet het in echte tijd, en `letterproef.gd` kijkt of er niemand half achter de grote letter staat), en `test_samen_roepen*.gd` op alle vier de plekken (`roepboek.gd`).
- **Rondlopen en bewaren:** `test_reis*.gd`, `test_tas.gd` en `test_staat.gd`, met het nagemaakte hoofdstukje in `tests/nep/` en plekken die alleen in de proeven bestaan.
- **Verhaal 2:** `test_verhaal_2.gd` kijkt of elke plek alles heeft waar de hoofdstukjes op rekenen (`tests/nep/tuinplekken.gd`: elk ding met zijn beelden, elke staplek, elke uitgang, en wat er in `<plek>.json` hoort), en speelt het nagemaakte hoofdstukje met elk soort kind. `test_zusjes.gd` doet Noera en Yara, de sprong, en de poort met twee kanten.
- **De spelstukken van verhaal 2** hebben elk hun eigen: `test_vegen.gd`, `test_groeien.gd`, `test_planten.gd`, `test_ruilen.gd`, `test_gat.gd` en `test_instappen.gd`, in de tuin en in de rust-stand (`tuinproef.gd`), en `test_tuinwerk_echt.gd` in echte tijd.
- **Weggaan en terugkomen**, door het hele spel heen: `test_h<n>_weg_elk_beeld.gd` gaat vanaf elk bewaarpunt op elk beeld weg. In `test_heel_spel.gd` springt een kind van raampje naar raampje, en laadt de bladzijde steeds opnieuw; `test_heel_spel_echt.gd` doet dat in echte tijd. `test_oude_spellen*.gd` openen wat eerdere uitgaven bewaarden.
- **Bijten ze nog?** `python3 gereedschap/spel/stukmaken.py` maakt in een kopie steeds een ding stuk, ruim vierhonderd na elkaar, en dan hoort er een proef rood te worden. Alles duurt een paar uur. Met `-v` stopt hij bij de eerste proef die het merkt, en begint hij met wie het de vorige keer merkte: dan is het een klein uur. Met `-d 1/2` op de ene computer en `-d 2/2` op een andere gaat het in delen. Doe dat als je aan de regie of aan de proeven zat, en zet elke fout die je herstelt erbij.

In een browser, op een bouw (`bouw.sh`):
- `node gereedschap/spel/speel.mjs` speelt een bouw, of de echte site, in een browser zonder scherm, met een vinger. `--hoofdstuk 3` begint daar, en `--verder` speelt na het slot door naar het volgende. `--oor geen`, `--zwijg` en `--mis` zijn andere kinderen, en `--door-elkaar 7` is een kind dat doet waar het zin in heeft, ook weggaan en terugkomen (een ander getal, een ander kind). `--foto <map>` maakt van elke stap een foto: bekijk die ook echt. Met `--bewaar tmp/h8.json` onthoudt hij hoe het spel er bij elke stap voor staat, en met `--vanaf tmp/h8.json:hekje` begin je een volgende keer bij die stap: dan hoef je niet steeds alles ervoor te spelen. Met `--oor echt` roept het kind hoorbaar (`mond.mjs`) en luistert het echte oor. Met `--wachtspel` speelt het eerst het spelletje op het wachtvel; zet er `--net 1` (MB per tel) en `--traag 4` bij, dan duurt het laden zoals op een gewone telefoon.
- `andere-browser.mjs --in firefox` of `--in webkit` speelt hetzelfde in een andere browser, ook met `--verder`. WebKit is de motor van Safari, dus van elke iPhone en iPad: doe dat voor elke uitgave, met `--oor echt`.
- `maten.mjs` zet een scherm op alle maten naast elkaar.
- `bezoek.mjs` kijkt of het spel terugkomt zonder internet, of iemand met de vorige uitgave vanzelf de nieuwe krijgt (geef hem twee mappen), of het goed gaat als de lijn wegvalt of traag is voor het tweede pakket er is, en of het ook begint in een browser die niets mag bewaren. Draai hem voor elke uitgave, met een debug-bouw.
- `leesmijfotos.mjs` maakt de foto's van het spel in `README.md` opnieuw: een nagedaan kind speelt alles, en op achttien momenten komt er een foto. Doe dat als er iets anders uitziet dan toen, en bekijk ze daarna.
- `nepbouw.sh` maakt een bouw met het nagemaakte hoofdstukje van de proeven erin, als hoofdstukje 2 en 3. Met `6` erachter komt hoofdstukje 6 uit `tests/nep/hoofdstuk6.gd` erin: dat roept alles van verhaal 2 een keer aan, op de echte plekken, van de kade tot de nacht. Zo speel je dat na de echte 1 tot en met 5. `roepstukje.gd` is een ander klein hoofdstukje, met alles van roepen achter elkaar: leg het in een kopie van het spel neer als `verhaal/hoofdstuk1.gd` (met `roepplek.gd` erbij) en je kunt het in een browser spelen. Met `12` komen er twee van verhaal 3 in: `hoofdstuk11.gd` (het boek en je boekje) en `hoofdstuk12.gd` (een rondje markt, grote trap, leeszaal, met de haan, de leeuw, en borden met een en met twee woorden). Speel dan `--hoofdstuk 11` of `12`. `test_verhaal_3.gd` kijkt of elke plek van verhaal 3 alles heeft wat de hoofdstukjes nodig hebben (de lijst staat in `tests/nep/boekplekken.gd`).
- **Hoe het klinkt:** `speel.mjs --geluid <map>` neemt op wat er uit de luidsprekers komt, met de naam van elk geluid erbij (een debug-bouw), en `gereedschap/geluid/meng.py <map>` meet het na: stemmen door elkaar of afgekapt, een stem of een eerste letter die onder iets anders verdwijnt, een klik, te weinig rust, een stilte. `--verloop` zet alles op volgorde, om naast het verhaal te leggen; `--mp3` maakt er een stukje van om te beluisteren. Doe dat na elke verandering in wie wanneer praat, op een computer die verder niets doet: is hij druk, dan worden de rusten langer dan ze zijn.
- `node gereedschap/spel/onderbroken.mjs` pakt midden in een zin het geluid af (een telefoontje, wegklikken) en kijkt of er geen woord verloren gaat, en gooit op drie manieren de verbinding met de opslag dicht: dan moet het spel gewoon blijven bewaren, ook als de browser er niets van zegt, en ook als er pas na een herlading weer een verbinding is. Ook met `--in webkit` en `--in firefox`.
