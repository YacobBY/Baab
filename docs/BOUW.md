# Hoe het spel in elkaar zit

Voor wie eraan bouwt. Wat het spel doet staat in `VERHAAL.md` en `ONTWERP.md`; hier staat welk stuk code wat doet, en wat stukken van elkaar mogen verwachten. Bovenaan elk bestand staat hoe je het gebruikt, met een voorbeeld; hier staat alleen wat een ander stuk ervan moet weten. Verandert een afspraak, verander dan eerst dit bestand.

## Regels voor de code
- Godot 4.7.2, GDScript, in de browser. Nederlandse namen, korte bestanden, bovenaan `SPDX-License-Identifier: GPL-3.0-or-later` en een paar regels uitleg met een voorbeeld. Geen paden, namen van mensen of machines.
- Alleen klassen die in de kleine Godot zitten: `gereedschap/godot/weg.txt` zegt wat er **niet** is (onder andere RegEx, AnimationPlayer, deeltjes, RichTextLabel, mp3). `bouw.sh` controleert het. Het maakt een debug-bouw als je niets zegt; speel die, want een gewone bouw zwijgt over fouten.
- Maten in eenheden: een telefoon is 360 breed en minstens 640 hoog, een staande tablet 480 tot 600 breed. Op een computer en een liggende tablet is het spel een staande kolom met diezelfde maten. Reken met `size` en `veilig()`, nooit met een vaste breedte. Alles waar je op tikt is minstens 48 bij 48.
- Het beeld van een plek is 270 bij 360 kunstpixels; 1 kunstpixel is 4/3 eenheid op een telefoon (`PixelVak.PX`). Op een lange telefoon komt er lucht boven, hoogstens 120 kunstpixels: reken dus nooit met 480 eenheden voor de plek, maar met `r.wereld.op_scherm(punt)` en `r.paneel.position.y` ("De ruimte op het scherm").
- `Hoofd.rust` = zonder bewegen en wachten (proeven). Alles moet dan ook werken, en meteen klaar zijn.
- Geen Arabische tekens in namen van bestanden, sleutels of zinnen: `baa`, `alif`, `baab`. De namen komen uit `arabisch.py`.
- Nooit een kruis, nooit rood, nooit "fout", geen klok, geen punten. (Haast zit er alleen in het bakspel, "Letterbroden bakken", en in de spelletjes op het beginscherm.) Geen stem of tekst zegt ooit links of rechts.

## Wie doet wat

| stuk | bestanden | wat |
|---|---|---|
| hoofd | `start.gd`, `hoofd.gd`, `kern/scherm.gd`, `kern/staat.gd`, `schermen/titel/`, `schermen/ouder/`, `schermen/profielen/`, `schermen/kijkje/`, `ui/stijl.gd`, `ui/pixelvak.gd`, `ui/spelerplaatje.gd` | schermen wisselen en bewaren; het beginscherm, "Voor grote mensen" en het slot van hoofdstukje 1; hoe knoppen, vakken en letters eruitzien |
| verhaal | `verhaal/`, `kern/zinnen.gd`, `gereedschap/verhaal/` | per hoofdstukje een script met wat er na elkaar gebeurt, de film, en alle zinnen met wie ze zegt |
| regie | `kern/regie.gd`, en in `kern/regie/`: `reis.gd` rondlopen en onthouden, `wachten.gd` waar het verhaal op wacht, `haven.gd` de bootjes, `slot.gd` het einde, `praten.gd`, `roepen.gd`, `bordwerk.gd` alles wat het kind schrijft, `meekijkers.gd` wie er opkijkt als er een letter landt, `tuinwerk.gd` en `tuin_*.gd` de spelstukken van verhaal 2 (vegen, groeien, lichtjes ruilen, een gat, instappen), elk in een eigen bestand, en van verhaal 3 `boek.gd` het grote boek en `tweewoorden.gd` twee woorden op een bord lezen, en `wijzerwerk.gd` een gat dat de rest van zijn woord meebrengt, en van verhaal 4 `knikkerbaan.gd`, `puntwerk.gd` (een bord met meer uitkomsten) en `snuit.gd` (Stips mond groot in beeld), en van verhaal 5 `luiden.gd`, `echo.gd`, `strooien.gd`, `bakken.gd` en `bordjes5.gd`, en van verhaal 6 `sleep.gd`, `schelpen.gd`, `straal.gd` en `lichtjelos.gd`, met `zeespel.gd` waar in staat wat die delen, en van verhaal 7 `lampje.gd`, `druppels.gd`, `trapgat.gd`, `tweesnuiten.gd`, `eigennaam.gd` en `torenwerk.gd`; en `ui/grootboek.gd` en `ui/boekblad.gd` | hoe elk ding gaat; een hoofdstukje gebruikt alles via `r` |
| onderin | `ui/paneel.gd`, `ui/ballon.gd`, `ui/portret.gd`, `ui/stipje.gd`, `ui/glinster.gd`, `ui/plank.gd`, `ui/zayn.gd`, `ui/kleintje.gd`, `ui/boekje.gd` | de balk met de tas en de ballon, ingedeeld naar hoeveel plaats er is; wie er praat; Stip van dichtbij op haar plank onder een bord; en het kleintje van Waaw dat ergens heen kruipt |
| wereld | `schermen/wereld/`, `schermen/slapers/`, `kern/platen.gd`, `kern/hup.gd`, `los/` | rondlopen en dingen aantikken; geleend van Leesspel, zo weinig mogelijk veranderen. `slapers/` is wat een slapend dier op en boven zijn kop heeft, en `los/` zijn kleine plaatsvervangers voor wat Leesspel daar verder nog heeft |
| schrift | `kern/schrift.gd`, `kern/woorden.gd`, `kern/woorden.json`, `ui/bord.gd`, `ui/letterfiguur.gd`, `ui/letterwissel.gd`, `ui/plekjes.gd`, `ui/opschrift.gd`, `ui/naambordje.gd`, `letters/`, `gereedschap/woorden/`, `gereedschap/letters/` | Arabische woorden tekenen, letter voor letter oplichten, lichtjes los, hokjes; letters met ogen; en de letters op een bord dat in een plek hangt |
| schrijven | `kern/schrijver.gd`, `kern/letters.json`, `kern/streken.gd`, `ui/tekenvlak.gd` met zijn shaders `ui/tekenvlak*.gdshader`, `ui/tekenvlak_kind.gd` (leeg: dan gaat het inlezen in kleinere stukken), `ui/tekenlicht.gd`, `ui/tekengrond.gd`, `ui/tekenbord.gd`, `ui/toeter.gd`, `ui/eigenbord.gd`, `ui/damp.gd` met `ui/damp*.gdshader`, `ui/letterplant.gd`, `ui/druppels.gd`, `ui/knikkervlak.gd` met `ui/knikkergoot.gdshader` en `ui/knikkerbeeld.gd`, voor verhaal 6 `ui/sleepzee.gd` met `ui/sleepletter.gd`, `ui/sleepbeeld.gd` en `ui/sleepmist.gdshader`, `ui/schelpvlak.gd` met `ui/schelpbeeld.gd`, en `ui/straalbeeld.gd`, voor verhaal 7 `ui/lampvlak.gd` met `ui/lampbeeld.gd` en `ui/lampzee.gd`, `ui/druppelvang.gd` met `ui/druppelbeeld.gd`, `ui/gatvlak.gd` (het trapgat) en `ui/tweesnuit.gd`, `ui/strooivlak.gd` met `ui/deegbrood.gd`, `ui/bakvlak.gd` met `ui/bakbeeld.gd`, `ui/luidspel.gd` met `ui/luidbeeld.gd`, `ui/zayn.gd` (de bij van Zaaj), `gereedschap/streken/` | een letter schrijven met je vinger en het oordeel; een heel bord onder de hand, de toeter, je eigen bord met de kwast; een beslagen raam, een letter die groeit, de knikkerbaan, de bakplaat en de bel |
| plekken | `plekken/`: `kade`, `plein`, `werkplaats` en `dak`, voor verhaal 2 `heuvel`, `tuin` en `tuinhuis`, voor verhaal 3 `grotetrap`, `leeszaal` en `markt`, voor verhaal 4 `strandpoort`, `beerhut`, `winkeltje` en `strand`, voor verhaal 5 `bakker`, `brug`, `berg`, `goudsmid` en `bakkerij`, voor verhaal 6 `zeepoort`, `steiger` en `zee`, en voor verhaal 7 `rots`, `trapgat`, `wachterskamer`, `lampdeur` en `lamp`, elk met zijn bron in `gereedschap/kunst/plekken/`; `ui/bootje.gd` | waar het verhaal speelt, en de zeilbootjes. In `dak/` staan ook `stadslichtjes.gd` (de lichtjes in de stad), `lantaarn.gd` (bootjes heel ver weg in de nacht) en `kijkgat.gd` (wie achter een rand vandaan komt), in `tuinhuis/` `avondzon.gd` en `verre_lantaarn.gd`, in `leeszaal/` `zaallicht.gd` (donker, aan, middag), en in `markt/` `marktdag.gd` (de markt gaat open en dicht), en in `strandpoort/` `strandpoort.gd` (de druppels, de thee, en de poort die openzwaait), en voor verhaal 5 in `brug/` `brug.gd` en `belplaat.gd` (de bel van dichtbij), en in `berg/` `berg.gd`, en in `bakker/` `bakker.gd` (het luik, het brood en het bord), `dageraad.gd` (van nacht tot dag) en `zweeflicht.gd` (een lichtje dat blijft hangen), en voor verhaal 6 in `zeepoort/` `zeepoort.gd`, in `steiger/` `steiger.gd`, en in `zee/` `zee.gd` met `mist.gd` en `stroom.gd`; de laatste nacht van verhaal 6 staat in `plein/pleinavond.gd` en `kade/kadenacht6.gd`, en die van verhaal 7 in `kade/kadenacht7.gd`, `kade/schaduwdans.gd` en `werkplaats/werknacht7.gd` |
| beeld | `beeld/`, `web/icoon-192.png`, `web/icoon-512.png`, `web/wacht.png`, `gereedschap/kunst/` | het beginscherm, wat je door de poort ziet, de plaatjes van licht, spullen, knopjes, bootjes, en de dieren |
| geluid | `kern/geluid.gd`, `geluid/`, `gereedschap/geluid/` | geluidjes, de lagen die rondlopen (de zee, de nacht), en stemmen afspelen |
| stemmen | `stem/nl/`, `stem/ar/`, `gereedschap/stem/` | de opnames: het Nederlands van de dieren, en het Arabisch (`gereedschap/stem/arabisch/`) |
| oor | `kern/oor.gd`, `../oor/` | luisteren (`oor/LEESMIJ.md`) |
| spelletjes | `spelletjes/`, `schermen/spelletjes/`, `schermen/spel/`, `schermen/mijnletters/`, `ui/spelbeeld.gd` | de spelletjes met een tijd achter het broodje, per deur een eigen rij (`Spelletje.lijst()`); *Mijn letters* |
| deuren | `schermen/straat/`, `kern/regie/kopstaart.gd`, `kern/regie/waar.gd`, `kern/regie/doe.gd`, `kern/regie/wortel.gd`, `ui/waarbeeld.gd`, `ui/doebeeld.gd`, `ui/hangbeeld.gd` | de straat met de zes deuren, en het kunstje van de tweede tot en met de zesde deur (zie "De deuren"; voor de zesde ook `kern/regie/zinlezen.gd`, `kern/regie/tekst.gd` en `ui/blad.gd`) |
| pagina | `web/`, `kern/brug.gd`, `kern/straks.gd` | de webpagina eromheen: `shell.html` laadt het spel, `brug.js` praat ermee, `straks.js` haalt de pakketten op die later komen (de rest van verhaal 1, en dan een per verhaal), `toestel.js` (geluid op een iPhone, terugknop, volledig scherm), `opslag.js`, `waker.js` en `sw.js` (bewaren, spelen zonder internet, een nieuwe versie), en `wachtspel.js` met `wachtletters.js` en `wachtnamen.js` (het spelletje terwijl er geladen wordt) |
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
await r.laat_horen("gaap", 1.5)            een geluid waar meteen daarna iemand naar vraagt ("Hoor je dat?"): harder, en de zin komt pas als het kind het gehoord heeft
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
Hangt een dier ergens, of staat het op een tree (`d.offset_lucht`), zet dan ook `d.hangt` op diezelfde plek: anders staat het weer op de grond zodra het praat.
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
- **De nummers lopen door.** Elk verhaal heeft vijf hoofdstukjes (`Staat.PER_VERHAAL`): 6 tot en met 10 zijn die van verhaal 2, 11 tot en met 15 die van verhaal 3, 16 tot en met 20 die van verhaal 4, 21 tot en met 25 die van verhaal 5, 26 tot en met 30 die van verhaal 6, 31 tot en met 35 die van verhaal 7, en `Staat.verhaal(7)` is 2. Wat er aan het begin van een hoofdstukje al is staat in `BEGIN` in `staat.gd`: de letters thuis, de tas, en de klinkertekens die het kind kent. De opgerolde Taa (`marboeta`) staat bij de tekens en niet bij `thuis`: het kind schrijft hem als een letter, maar hij is geen van de 28. Zo ook de twee an-streepjes (`anstreepjes`) en het vogeltje alleen (`hamza`).
- **Een verhaal erbij** vraagt verder: het woord op de deur (`WOORD` in `titel.gd`), zijn regels in `spel.py`, `BEGIN` en `LEEST` in `staat.gd`, wat er voor elk hoofdstukje vast ingelezen wordt (`VERHAAL_4` in `hoofd.gd`), wat er alleen van dat verhaal is in `splits.py` en de naam van zijn pakket in `pagina.sh`, `_vier()` in `ouder.gd`, en de kaartjes voor het oor. `tests/test_verhaal_4.gd` loopt het na. Vast op verhaal 1 staat nog `kijkje.gd`: dat is alleen het slot van hoofdstukje 1.
- Elke letter die op een bord gevraagd wordt heeft een zin nodig: `hoi_<letter>_kijken` en `bord_wacht_op_<letter>`. Het losse vogeltje heeft geen naam: daar zegt Stip `WACHT_OP` in `regie.gd`.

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
                                             r.roepen("sien", null, ["miem"]) = roept het die ander, dan is dat ook goed; r.roep.werd zegt wie het werd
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
**Het beginscherm** (`schermen/titel/`): een deur met het woord van het verhaal waar het kind in is, en vijf raampjes erboven. Is verhaal 1 uit, dan staat het volgende op de deur, en hangt er onder de lamp een klein bordje met het woord van het andere. Een tik, en ze ruilen van plaats; de Arabische stem zegt wat er nu op de deur staat. Is verhaal 2 ook uit, dan staat op het bordje steeds het volgende, en is het rond als je ze allemaal had. Zit het volgende verhaal niet in deze uitgave, dan is er niets te merken. (Een voorstel: de eigenaar kiest nog.)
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

**De deuren** (de eigenaar, 2 januari 2027; `docs/REEKS.md`). Een deur is een spel voor een leesniveau: een rij verhalen in hetzelfde project en hetzelfde bestand.
```
Staat.DEUREN = [[1, 35], [36, 50], ...]     het eerste en het laatste hoofdstukje van elke deur. Deur 1 is Baab zelf
Staat.deur   Staat.kies_deur(2)             voor welke deur het kind nu staat; bewaard bij de instellingen ("deur"), per profiel. `?deur=2` achter het adres zet hem ook
Staat.aan_de_beurt()   Staat.in_deur(nr)    het eerste hoofdstukje achter deze deur dat nog niet uit is; achter deur 1 is dat `gegevens["hoofdstuk"]`, zoals altijd. Achter een andere deur telt wat er in `klaar` staat
Straat.is_er(2)   Straat.meer_dan_een()     is dat spel er in deze uitgave (zijn eerste hoofdstukje ligt er)
Spelletje.lijst()                           de spelletjes van deze deur (`"deur": 2` in `Spelletje.ALLE`)
```
- **Baab merkt er niets van.** `Staat.uit(nr)` zet de wijzer `gegevens["hoofdstuk"]` alleen voor hoofdstukje 1 tot en met 35. Het beginscherm laat alleen de verhalen van de deur zien waar het kind voor staat (`Hoofd.verhaal_nu`, `Titel._open_verhalen`); een spel dat Baab uit heeft staat dus nog steeds voor de deur van verhaal 7. `test_deuren.gd`.
- **Wie achter deur 2 begint kent alle letters**, ook zonder Baab: `BEGIN[36]` heeft ze alle 28 thuis.
- **Het beginscherm** heeft een knop `deuren` (twee kleine deuren, onder het broodje) zodra er meer dan een deur is; die gaat naar `schermen/straat/`. Daar staat op elke deur wat je er leert lezen; een deur die er nog niet is, is grijs.
- **Een verhaal achter een andere deur** vraagt hetzelfde als elk verhaal (hieronder, "Een verhaal erbij"), en: zijn regels in `DEUREN`, zijn pakket in `VERHALEN` van `splits.py` (verhaal 8 heeft geen eigen plekken of dieren), en zijn zinnen in `docs/VERHAAL-<nr>.md`, dat `zinnen.py` meeleest.
- **Een woord met iets ervoor of erachter** (بَابٌ, اَلْبَابُ) komt uit `gereedschap/woorden/vormen.tsv`: `vormen.py` maakt het uit het grondwoord en keurt het. In `woorden.json` heeft zo'n woord `grond` en `regel`, en het plaatje van zijn grondwoord. Voor een zonletter zegt de Laam niets (`zegt` = `naam_laam`, `tekst` leeg), en onder hem hangt het hokje van de letter erna (`sj-`).
- **Het teken `oenkrullen`** (ـٌ) is twee krullen naast elkaar: `Schrijver.klinker(..., "oenkrullen")` geeft `een_krul` zolang er een staat, en dan gloeit waar de andere hoort (`nog_een_krul`).
- **Het kunstje van deur 2** (`kern/regie/kopstaart.gd`): `ks.een(vorm, zelf)` de twee krullen op de laatste letter, `ks.de(vorm)` Alif en Laam ervoor, `ks.ervoor(vorm)` een letter ervoor, `ks.lees(vorm, keer, n, tint)` lezen met het plaatje zo groot en zo vaak (`Bord.plaatje_keer`, `plaatje_n`; groter dan anderhalf steekt het achter het bord uit).
- **De spelletjes van deur 2** erven van `spelletjes/kiesspel.gd`: een opgave en twee of vier kaarten. `een_of_de` (horen), `zon_maan` (kijken naar de tekens), `groot_klein` (een zin lezen en het plaatje kiezen). Ze nemen alleen woorden waar een opname van is.
- **Het kunstje van deur 3** (`kern/regie/waar.gd`, `ui/waarbeeld.gd`): het kleine woord zegt waar. `w.lees("fie_l_bajti")` zet het bord neer met een donker bordje eronder waar het ding op staat (huis, kist, bed of deur, in lijnen van licht); leest het kind het, dan springt Rana naar die plek. `w.schrijf_streepje(zin, zelf)` is de i onder de laatste letter, `w.schrijf_woord(zin)` het kleine woord zelf. Welk klein woord welke plek is staat in `Waar.REL`, welk woord welk ding in `Waar.DING`, en waar Rana dan zit in `WaarBeeld.DING`. `tmp/werk/reeks/waarvel.gd` (niet in git) tekent alle plekken op een vel.
- **Het kunstje van deur 4** (`kern/regie/doe.gd`, `ui/doebeeld.gd`): wat je leest, gebeurt. `d.lees("fataha_l_baaba")` zet het bord neer met het bordje eronder: wie het doet (Nabil bij een hij, Rana bij een doe-woord met een Taa erachter) en het ding (deur, kist, huis, brood). Leest het kind het, dan gebeurt het: de deur gaat open, hij stapt het huis in, zij eet het brood op. `d.schrijf_a(zin, zelf)` is het a-streepje op de laatste letter, `d.schrijf_staart("fatahat", "kist")` de Taa achter het doe-woord: eerst staat Nabil er, daarna Rana. Welk doe-woord wat is staat in `Doe.DOET`, welk woord welk ding in `Doe.DING`. Het bordje zelf is `ui/hangbeeld.gd`, voor deur 3 en 4 samen; het zit met `ui/waarbeeld.gd` in het eerste pakket. `tmp/werk/reeks/doevel.gd` (niet in git) tekent alles op een vel; zo'n los script laadt `DoeBeeld` pas na het eerste beeld (`load(...)`), anders zijn de autoloads er nog niet en doet het script maar half wat er staat.
- **De spelletjes van deur 4** erven van `spelletjes/doespel.gd`: `hij_of_zij` (horen: zit er een t aan het eind?), `wat_deed` (het doe-woord lezen, en het plaatje kiezen), `doe_bord` (het plaatje zien, en het bord kiezen). `DoeSpel.woorden()` geeft de doe-woorden met een opname die het kind al las.
- **Het kunstje van deur 5** (`kern/regie/wortel.gd`): drie letters zijn een familie. `Wortel.FAMILIES` zegt per familie welk woord het doe-woord is, wie het doet, wat gedaan is en waar het gebeurt; `Wortel.letters("maktoeb")` zegt waar de drie letters staan. `w.schrijf_vorm("maktoeb")` zet het bord neer met de familie er al op, en het kind schrijft de letters eromheen; `w.familie(woord)` laat de drie letters een voor een oplichten en hun naam zeggen. Een woord erbij: eerst in de woordenbank (met bron), dan in `TABEL` van `spel.py`, dan in `FAMILIES`; `test_de_families_van_de_vijfde_deur` kijkt na of de letters staan waar de vorm zegt.
- **De spelletjes van deur 5** erven van `spelletjes/wortelspel.gd`: `familie` (welk bord heeft dezelfde drie letters), `wie_wat_waar` (naar de vorm kijken, en op iemand, een pakje of een huis tikken), `welk_woord` (horen, en het bord kiezen: dezelfde familie in een andere vorm ligt ernaast).
- **Een woord van een latere deur** heeft in `woorden.json` `"verhaal": 8` of hoger (van `spel.py`). Zo'n woord hangt nergens in de stad (`test_roepen_borden.gd`), mag op een bord kleiner staan (`test_schrift.gd`, `_minst`), en heeft alleen een `plaatje` als dat plaatje van licht er ook is.
- **Het kunstje van deur 6** (`kern/regie/zinlezen.gd`, `kern/regie/tekst.gd`, `ui/blad.gd`): een zin, en een stukje tekst. Een zin is een bord met twee of drie woorden waar in `SAMEN` (`spel.py`) een punt of een vraagteken achter staat: dan heeft hij `"stop": true`, en zijn de hokjes en de ondertitel van het laatste woord die van het woord zonder uitgang (geschreven الْبَابَ, gezegd *l-baab*). Het laatste woord zelf (`woorden[-1]["woord"]`) is het woord met uitgang: zo heet ook zijn opname. Een zin van drie woorden staat op twee regels als de letters dan groter kunnen (`Schrift.van_twee_regels`, `Schrift.grootst`; `Bord._leg` kiest), op een bord dat tot `Regie.ZIN_HOGER` hoger is. `Doe.lees(zin)` leest een bord met drie woorden woord voor woord (`zinlezen.gd`), en zet op het bordje eronder wie het doet: staat er een naam in (`Doe.NAAM`), dan die; anders zeg je het erbij (`wie_`). `Tekst.new(r).lees_voor([zinnen])` hangt het blad op (`ui/blad.gd`) en laat de stem de zinnen achter elkaar lezen.
- **De spelletjes van deur 6** erven van `spelletjes/zinspel.gd` (dat erft van `doespel.gd`): `wie_deed` (de zin lezen, en op Baba, Rana of Nabil tikken), `zin_plaatje` (de zin horen, en het plaatje kiezen), `plaatje_zin` (het plaatje zien, en de zin kiezen). Ze nemen alleen zinnen met een opname waar een naam in staat.
- **De spelletjes van deur 3** erven van `spelletjes/waarspel.gd` (dat erft van `kiesspel.gd`): `waar_is_rana` (horen, en het plaatje kiezen), `lees_waar` (het plaatje zien, en het bord kiezen dat het zegt), `spring_rana` (het bord lezen, en tikken waar ze heen moet: dan springt ze). `WaarSpel.borden()` geeft alleen de borden met een opname die het kind al las (`LEEST_IN`); `anders()` legt er borden naast met hetzelfde ding of hetzelfde kleine woord. Bij een leesopgave zegt de stem het pas als het kind erom vraagt, ernaast tikte of lang zoekt (`"help"` in de opgave).

**De spelletjes op het beginscherm** (de eigenaar, 30 december 2026). Los van het verhaal: er is geen `Regie`, en niets hiervan verandert waar het kind is, wat er in de tas zit of wie er thuis is (`test_spelletjes.gd` let erop). Alleen wat het kind schrijft telt mee (`Staat.schreef`), en het beste staat in `Staat.gegevens["geteld"]["beste_<naam>"]`: daar is in een bewaard spel altijd al plaats voor.
- `schermen/spelletjes/`: het kiesscherm, met een kaart per spelletje. `schermen/spel/`: speelt er een (`Hoofd.nu.ga("spel", {"spel": "vissen"})`), met de uitleg, 3-2-1, de zon en de maan, het tellen en het eind. Van het kiesscherm gaat het via `Hoofd.nu.speel_los("vissen")`: dat wacht op het pakket waar de letters in zitten.
- `spelletjes/spelletje.gd` is de basis, met de lijst `ALLE` (hoe lang, bij hoeveel letters open, wat Stip zegt). Een nieuw spelletje is een bestand `spelletjes/<naam>.gd` met `klaarzetten()`, `start()`, `stop()` en `erbij.emit(waar)`, een regel in `ALLE`, een zin in `zinnen.json` en een plaatje in `SpelBeeld.icoon`.
- `Spelletje.ken()` zijn de letters die het kind kent, ook als het nu een oud hoofdstukje overdoet: dan staan er in `thuis` minder.
- **Wat het kind lastig vindt komt vaker.** Elk spelletje zegt na een letter `Spelletje.oefende("taa", in_een_keer_goed)`. Daaruit volgt `Spelletje.kan("taa")` (0 tot 1), dat met de weken zakt, en `Spelletje.kies(van, niet)` kiest wat laag staat vaker. Het staat in `geteld`, als `kan_<letter>` en `dag_<letter>` (ook voor de drie klinkertekens). Voeg je een spelletje toe, gebruik dan allebei.
- `schermen/mijnletters/` (Mijn letters) hoort bij het kiesscherm, maar is geen spelletje met een tijd en staat niet in `ALLE`. Wie onder `WAKKER` zakt slaapt; het kind schrijft hem wakker (`Spelletje.maak_wakker`).
- `spelletjes/roepen.gd` luistert met `Oor.beurt()`. Staat er `"mic": true` bij een spelletje in `ALLE`, dan vraagt het kiesscherm eerst om de microfoon. Staat de vraag van het toestel er na `VRAAGT_S` nog, dan zegt Stip wat het is, met dezelfde zinnen als op het beginscherm. Gaat het kind weg terwijl het oor open is, dan sluit `_exit_tree` het eerst.
- `spelletjes/boot.gd` neemt woorden uit `Staat.LEEST`: alleen wat het kind in het verhaal al las, met een plaatje; `spelletjes/post.gd` neemt dezelfde. `spelletjes/deurtjes.gd` neemt de stukjes (`stuk_boe`) die ingesproken zijn.
- `"race": true` bij een spelletje in `ALLE`: `schermen/spel/` speelt dan `Spelletje.rondes()` na elkaar, met steeds een nieuw `Spelletje` op dezelfde plek. `stand().spel.nu` zegt welk er nu is.
- `web/oefenblad.js`: de oefenbladen en het diploma om te printen, uit "Voor grote mensen". Het spel stuurt de streken mee die het tekenvlak ook heeft (`Ouder.oefenblad`); de pagina tekent er svg van, en het toestel print. `gereedschap/spel/oefenblad.mjs <bouw> <uit.pdf>` maakt er een pdf van om na te kijken.
- `schermen/ouder/letters.gd`: de 28 letters bij "Voor grote mensen", met de kleuren die uit `Spelletje.kan` volgen.
- `spelletjes/bakkerij.gd` neemt de winkel van het verhaal (`ui/bakvlak.gd`) zonder `kern/regie/bakken.gd`, en zit in `verhaal5.pck`. De andere zitten in `index.pck`; hun geluidjes komen later (`PAS_LATER` in `splits.py`).
- **De schrijflijn** (de eigenaar, 31 december 2026). Staat er een letter op iets (een vis, een kaartje, een raam, een zeil, een kist), dan ligt er een dunne lijn onder: geef `SpelBeeld.druk` verf met een `"lijn"`. De letter en de lijn passen samen in het vak, de lijn ligt waar een letter die erop staat zijn streek heeft (`SpelBeeld.BASIS`). Op een deur staat een klank in de letters van de borden; daar zegt `Schrift.lijn(maat)` waar de lijn in het plaatje ligt. `test_schrijflijn.gd`: Daal staat erop, Raa zakt erdoor.
- **Een trage telefoon.** Het beginscherm en het kiesscherm lezen alvast in wat het kind zo kan kiezen (`Hoofd.lees_vast`), en een plaatje dat even mag wachten komt om de beurt, een per beeld (`SpelBeeld._om_de_beurt`). Zonder dat staat het beeld na een tik een tel stil.
- **Wacht nooit op een timer of een beeld van de boom** in deze schermen: het kind kan elk moment weg, en dan loopt het door in iets wat er niet meer is. Wacht op `_beeld`, het signaal van het scherm zelf.
- In een echte browser: `gereedschap/spel/spelletjes.mjs <bouw> <naam> [maat] [fotos] --klaar 24` speelt er een uit, vanaf het broodje; ook `mijnletters`. Bij `roepen` kan er `--oor echt` bij: dan roept het kind met de opnames van het spel, en luistert het echte oor.

**Profielen: meer kinderen op een toestel** (de eigenaar, 27 december 2026). Elk profiel heeft zijn eigen bestand: profiel 1 in `user://baab.json`, zoals altijd, en profiel 2 tot en met 6 in `baab-2.json` tot en met `baab-6.json`. In `spelers.json` staat wie er nu speelt, en per profiel de naam en het dier die iemand koos: `{"nu": 2, "wie": {"2": {"naam": "Sara", "dier": "leeuw"}}}`. Is er een profiel en vulde niemand iets in, dan is dat bestand er niet, en is alles zoals het vroeger was. **Een spel van een oudere uitgave is dus vanzelf profiel 1, en heet "Profiel 1". Aan dat bestand verandert niets** als er een profiel bij komt, gewisseld wordt, een naam of dier gekozen wordt of een profiel weggaat (`test_spelers.gd` vergelijkt het spel erin, op het tijdstip van bewaren na).

```
Staat.spelers()                 [1, 2]: welke profielen er zijn. Profiel 1 is er altijd
Staat.wissel(2)                 een ander kind is aan de beurt; het vorige is eerst bewaard. Alleen als er geen verhaal speelt: daarna Hoofd.nu.ga("titel")
Staat.speler_erbij()            een profiel erbij, dat meteen speelt: 2 tot en met 6, of 0 als er geen plaats is. Uit een bestand: Staat.speler_erbij(spel, naam, dier)
Staat.speler_weg(2)             zijn bestand is weg. Profiel 1 kan niet weg: dat begint opnieuw
Staat.naam_van(2)   Staat.dier_van(2)        "Sara" en "leeuw"; zonder keuze "Profiel 2" en het dier van zijn nummer
Staat.noem(2, "Sara", "leeuw")  een naam en een dier (Staat.DIEREN). Het spel doet er niets mee: ze zijn er om je eigen spel te herkennen
Staat.als_bestand()             het spel van dit profiel als tekst: {"soort": "baab-spel", "versie": 1, "naam": ..., "dier": ..., "spel": {...}}
Staat.uit_bestand(tekst)        en terug: het spel, of {} als het geen spel van Baab is (het kale baab.json mag ook).   Staat.wie_uit_bestand(tekst): de naam en het dier erin
```

- **Het knopje `profiel`** staat rechtsboven op het beginscherm, met het dier van wie er speelt (`ui/spelerplaatje.gd`). Op een telefoon zit daar al de knop van het hele scherm, die van de pagina is: dan staat het ernaast (`_vol_knop` in `titel.gd`).
- **Het blad `schermen/profielen/`** ("Wie speelt er?"): `profiel_<nr>` kiest een profiel en gaat terug naar de deur, `profiel_nieuw` maakt er een bij en blijft open, `dier_<naam>` kiest een dier, en `naam` vraagt de naam. In de browser doet het toestel dat met zijn eigen vraagvenster (`vraag_naam` in `web/brug.js`, het antwoord komt als het bericht `naam`): zo komt het toetsenbord op elk toestel.
- **De dieren** zijn koppen uit `beeld/portretten` (`PORTRET` in `ui/spelerplaatje.gd`). Ze zitten in het eerste pakket (`PROFIEL` in `splits.py`): het beginscherm heeft ze meteen nodig. Dat kost ruim 0,1 MB bij het eerste bezoek.
- **Een naam** is hoogstens veertien tekens. Arabische letters mogen (de bordletter springt bij); een letter waar het spel geen teken voor heeft wordt de gewone letter die erop lijkt (`_nette_naam`).
- **Bij "Voor grote mensen"** staan `bewaar_bestand`, `open_bestand` en `speler_weg` (twee keer tikken). Een bestand dat je opent komt er altijd als profiel bij: zo kan het nooit een spel overschrijven. In de browser zet `bewaar_bestand` in `web/brug.js` het bestand bij de downloads. `open_bestand` legt een vel van de pagina zelf neer, met de knop "Kies het bestand" (`#kiesbestand`): het toestel vraagt alleen welk bestand als een mens zelf op een knop van de pagina tikt, en in Firefox telt een tik in het spel daar niet voor. De tekst van het bestand komt terug als het bericht `bestand`. Er gaat niets naar buiten.
- **Firefox zegt "de pagina gaat weg"** zodra er een bestand bewaard wordt. Godot hoort dat niet meer (`beforeunload` bovenaan `web/brug.js`): anders stopt het spel. Wat in Firefox nog niet goed gaat: eerst bewaren en dan op dezelfde pagina een bestand openen doet niets tot je herlaadt (nagespeeld met Firefox op een computer; andersom gaat het goed).
- **Een proef** zet `Staat.map` op een eigen map: de bestanden van een andere proef, of van wie hier zelf speelt, blijven dan met rust.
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
               De Alif met het vogeltje heet hier alif_vogel; op een bord is hij gewoon alif, met klinker "vogeltje". Met het vogeltje eronder (alif_vogel_onder) is de klinker "istreepje"
groeten.<id>:  ar, latijn, nl      wat een dier in het Arabisch zegt; uit de tabel "In het spel" van gereedschap/woorden/GROETEN.md, met bron
woorden.<id>:  ar, teken (met het verbindingsstreepje ertussen; zo wordt het getekend), latijn, nl, leesbaar (mag een kind het lezen; false = alleen doffe letters)
               letters: [{wie, vorm (los begin midden eind), van, tot, zegt, tekst, klinker}]      van en tot = welke tekens van `teken` bij deze letter horen, met zijn klinkerteken en streepje
               hokjes:  [{tekst, letters: [nummers], klank (naam van de opname), dik}]
               plaatje  het plaatje van licht, in beeld/licht      letters.zegt = de opname van wat hij hier zegt, met zijn teken (stuk_ba); letters.tekst = hoe je dat leest (ba), voor in de
                        ballon; letters.klinker = welk teken het kind erbij schrijft: streepje (a), krul (oe), istreepje (i), rondje (geen klank), vogeltje (op Alif, met zijn
                        streepje erop), dubbel (de letter twee keer), of "". Zit er op een dubbel-teken nog een klinker,
                        dan staat die in letters.erbij (kkaa: streepje): die springt mee. Knip nooit tekst uit de naam van een opname: een lange oe heet stuk_toeoe, en
                        in de ballon staat toe. Net zo de ie: in thiejaab is hij kort (stuk_thi), want Jaa
                        zegt daar zijn eigen klank; in kathier is hij lang (stuk_thie). In het hokje staat allebei thie
               zegt, hokjes en plaatje alleen bij een leesbaar woord; het hele woord klinkt met woord_<id>
woorden.man_anta:  twee woorden op een bord: hetzelfde, met een spatie in teken en latijn, en erbij: id, en woorden: [{woord: "man", letters: [0, 1], hokjes: [0, 1]}, {woord: "anta", ...}]
paren.<id>:  [ids]      wie er achter deze letter mag als het kind zelf twee letters naast elkaar zet, op de knikkerbaan: Woorden.mag_naast("zaaj", "alif"). Mag het niet, maak de plank dan weer leeg
deeg.<vorm>: letters, naast      een letter van deeg zonder lichtjes, voor het strooien van verhaal 5: Woorden.deeg("kop"). letters = wie het wordt: {"boven1": "chaa", "onder1": "djiem"}, met "0" voor zonder lichtjes;
             staat het er niet, dan slaapt hij nog (0) of wordt het een grappig broodje. naast = welke vormen er LINKS van mogen liggen: dan staat er met geen enkel lichtje iets naars. De zeven
             vormen: kop, sprong, glijbaan, boot, hobbels, rondje en slurf. De eerste plaat ligt van rechts naar links dus zo: glijbaan, sprong, kop
                        en laat het kind de tweede opnieuw kiezen, zonder iets te zeggen. Vraag het voor de tweede letter blijft staan. Uit grof.txt, dat zelf nooit in het spel komt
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
- **Een geluidje dat bij een zin hoort komt eerst.** Onder een stem zakt al het andere 8 dB, in 0,06 s: wie er tegelijk mee begint is niet te horen. Laat dus even los (`await r.pauze(0.4)`) wat het kind moet horen: het doek van een bootje, iemand die klopt, iets dat in de tas valt. Dan pas de zin. Vraagt de zin er zelf naar ("Hoor je dat?"), neem dan `r.laat_horen()`, en zet de zin in `tests/hoorproef.gd`. Zo ook als het kind goed riep: eerst het sterretje, en 0,3 tel later de naam van de letter (`STER_S`). Een letter die zijn naam gaat zeggen krijgt zijn eigen geluid met `r.eigen_geluid("raa")` en niet met `r.hoor("letter_raa")`: dan begint het op de klinker.
- **De toeter** klinkt samen met de stem, en begint op de klinker (`Geluid.KLINKER_S` later): beginnen ze tegelijk, dan is de r van "ra!" niet te horen, en om die letter gaat het. Hij staat dan 6 dB harder, zodat je hem net onder de stem hoort. Is er geen opname, dan klinkt hij alleen, meteen, en op gewone sterkte. Met Alif erachter `toeter_lang` en `stuk_naa`, zonder streepje alleen `toeter_pfff`. Kort en lang hebben dezelfde toon. Zo ook het roepbord: `roepbord_dreun` met `ar/woord_baabaa`. En op een bord begint het wijsje van een letter (`letter_alif`) een tiende tel nadat het bord zegt wat er staat (`_wijsje_erna` in `bordwerk.gd`): de d van "daa" is zacht.
- **Verder:** `ketel_rammel` (leeg), `ketel_vol` (hij loopt vol), `ketel_fluit`, `lucifer`, `vuur_aan`, `thee_schenk`, `fontein_spuit`, `wapper` (was of laken), `blub`, `kwast_streek` (twee, om de beurt), `papier`, `kast_open`, `luik_open` en `luik_dicht` (het luik, een raam, luiken op het plein), `deur_schuur` (de deur van Baba), `poort_toe` (de poort gaat zacht dicht), `roets` (van de leuning), `slurf`, `hap` (de tros bananen), `slok` (een slokje thee), `gaap` en `snurk`, `lantaarn` (een lichtje gaat aan), `lichtjes_sliert` (uit de toren, over de daken).
- **In verhaal 2:** `veeg` (drie, om de beurt) en `druppel` (twee) bij het natte raam, `groeit` (een plant, ruim twee tellen), `glijdt` en `kruipt` (het kleintje van Waaw: naar beneden, en elk stapje; `ui/kleintje.gd` doet het zelf), `gieten`, `splasj` (een hele gieter in een keer), `klimop_valt`, `plop_los` (los uit een te klein deurtje: eerst driekwart tel trekken, dan de plop), `jojo`, `klep` (van de brievenbus), `glazen` (ting, ting), `kikker`, `koe` (ver weg), `eend_kwak` (Yasmin; twee, om de beurt), `nies` (Stip: ha, tsjie; de tsjie komt na een derde tel), en `vuur_uit` (tsss). Het vuurtje zelf is een lus: `Geluid.lus("vuurtje")`, en `Geluid.lus("")` samen met `r.hoor("vuur_uit")`.

Breekt een stem een andere af, dan komt `stem_klaar` ook van die eerste: vergelijk het id. Een geluid dat er niet is blijft stil; `gereedschap/spel/namen.py` vindt ze, en ook een geluid dat gemaakt is en nergens klinkt.
Namen van Arabische opnames: `naam_<letter>` (met een hikje aan het eind), `klank_<letter>` (b, aa), `stuk_<latijn>` (open en lang: baa), `woord_<latijn>`, `groet_<id>` (of `groet_<id>_<wie>`). De dikke Taa, de diepe Haa en Zaa hebben `_dik` achter hun naam (`naam_taa_dik`, `naam_haa_dik`, `naam_dhaa_dik`), en zo heten ze overal (`letters.<id>`, `letters.json`, `oor/kaartjes.json`); Saad, Daad en Ajn niet. Knip zo'n naam dus nooit zelf in stukken: `Woorden.wie("naam_taa_dik")` geeft de letter, en `Woorden.zo_zeg_je("naam_taa_dik")` wat er in de ballon staat.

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
zonder_hokjes()                        het kind leest zelf, zonder hokjes (de torendeur van verhaal 7). Zodra het bord iets voorleest, bij een tik of bij hulp, hangen ze er weer
ondertitel = "hokjes" | "regel" | "geen"      tikbaar = true      toon_plaatje("deur")
signal wijst(x)                        hier hoort Stip onder te staan (x op het scherm)
signal zegt(latijn)                    wat er nu klinkt: een naam, een stukje of het hele woord. Het staat zolang in de ballon van Stip. "" = het is uit
signal praat(ja)                       het bord zegt iets: dan is het oor dicht
signal getikt(soort, nr)
```
Een tik op het woord of een letter handelt het bord zelf af, zoals `ONTWERP.md` hoofdstuk 7 het zegt. Letters worden minstens 72 groot getekend.

### Letterfiguur (`ui/letterfiguur.gd`, Node2D)
De gouden letter met ogen. `LetterFiguur.maak("baa", hoog)`, of smal: `LetterFiguur.maak("taa", hoog, "begin")`; het midden van de letter ligt op (0, 0). `doe("stuiter" | "rek" | "wiebel" | "zwaai")`, `kijk_naar(p)`, `praat`, `lichtjes` (heeft hij zijn lichtje al), `toont` (zoveel van zijn lichtjes zijn er al: 0, 1, 2 ... en dan is er ook geen leeg rondje te zien; -1 = gewoon), `lichtje_plek(i)` (waar dat hoort, in de maat van zijn ouder), `goud` (of nog bleek), `slaapt` (ogen dicht, en hij ligt stil; `gluurt` = een oog even open), `vlak()`, `ruimte(zwaait)` (hoeveel plaats hij nodig heeft met zijn ogen en als hij beweegt: zo blijft hij helemaal in beeld), `bedekt(p)` (zit er op dit punt iets van hem), `await vlieg(naar, s)`.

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

**Drie klinkertekens, in verhaal 3 het rondje en het vogeltje, en in verhaal 4 het dubbel-teken**, en zo heten ze overal (in `Staat.schreef`, in `klaar()` van het tekenvlak, in `klinker` van `woorden.json`): `streepje` (a, met Alif lang), `krul` (oe, met Waaw), `istreepje` (i, met Jaa), `rondje` (de letter zegt alleen zichzelf) en `vogeltje` (op Alif als hij vooraan staat; zijn streepje springt mee). In verhaal 5 komt het `alifje` erbij, boven Haa in *haadhaa*: dat schrijft het kind nooit, het springt mee. In `letters.json` heten hun streken `streepje_boven`, `krul_boven`, `istreepje_onder`, `rondje_boven`, `vogeltje_boven` en `dubbel_boven`: `Schrijver.KLINKERS`. `Schrift.klinker(woord, i)` zegt welk er bij letter i hoort, en `Schrift.zegt_hier(woord, i)` wat er dan in de ballon staat.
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
- **Met het dubbel-teken stoot de toeter twee keer:** `r.toeter("baa", false, "dubbel")` en dan `await r.toeter_streepje("gleuf")` geeft "b", en vlak erna nog eens; in de ballon staat eerst `b` en dan `bb`.
- **Een ding dat een kind steeds opnieuw mag aantikken** zet zichzelf terug met `r._zei_bij.erase("knikkerbaan")`. Anders doet het na een tik 25 tellen niets meer, ook als het kind te vroeg was.

**Kaaf heeft twee streken:** zijn kar, en dan zijn krul (vooraan: een arm). In de gleuf wijst de pijl ze na elkaar aan. Staat de kar er en zijn krul niet, dan komt `romp_af`, vraagt Stip `en_zijn_krul`, en wacht het vlak tot hij er is, hoe lang dat ook duurt. Mag er ook een Laam komen (in de lucht), dan is een kar zonder krul alleen een Laam als hij daar beter op lijkt.

**Laam en Alif samen:** staat Alif achter een Laam vooraan, dan hebben ze allebei de vorm `knuffel` (`Woorden` zet dat zelf, ook voor de toeter): `laam_knuffel` en `alif_knuffel` zijn de twee streken van `laamalif_los`. In het lettertype is het een teken; `Schrift` geeft ze elk hun eigen helft. Zo schrijf je `laa` als elk ander bord: `{"hulp": ["pijlen", "gleuf"]}`, eerst Laam, en dan Alif van boven, schuin omlaag. Hun hokje hebben ze samen.

**Zo ruim is de gleuf** (gemeten op een telefoon, waar een vingertop 40 tot 50 eenheden breed is). Beginnen mag tot 44 eenheden naast de pijl (`BEGIN_RUIM`), en onderweg mag de vinger 30 ernaast (`RUIM`). Snijdt het kind een tandje af, dan loopt het licht door, en blijft dat tandje leeg met de pijl erbij; komt de vinger daar terug, dan loopt het vol, welke kant hij ook op gaat. Tegen de streek in schrijven geeft geen licht.

**Een letter van later** kijkt om de hoek, en Stip zegt «Die komt later.» Keek hij net al, dan kiest het hoofdstukje een andere zin: `r.later = "jij_hebt_haast"`, en daarna weer `r.later = ""` (de zomer, hoofdstukje 31).

**Wat Stip nog eens zegt** (`r.herhaal`) is altijd haar vraag. Een opmerking over iets dat net gebeurde (`Regie.OPMERKING`, en elke `hoi_..._kijken`) hoort daar niet bij: maak je er een bij, zet hem dan in die lijst.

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
      zonder plaatjes springen na zes tellen de letters die erin passen van de tas: de eerste rechts van het bordje, de tweede links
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

### De spelstukken van verhaal 4 (`kern/regie/knikkerbaan.gd`, `puntwerk.gd` en `snuit.gd`, met `ui/knikkervlak.gd` en `ui/knikkerbeeld.gd`)
```
await r.knikkerbaan_toon("raa") -> bool              de plank van zacht hout komt groot, met een goot die er al ligt; de knikker rolt met de klank ("r"), en valt in de pan. De plank blijft liggen
await r.knikkerbaan("zaaj", {...}) -> bool           het kind schrijft, en de knikker rolt langs zijn streek, in het gaatje: ting. false = gestopt. Ligt er al een plank, dan komt deze ervoor in de plaats
      "hulp": "gleuf"   "zinnen": ["maak_een_baan"]   "lichtje": ["lichtje_een_boven"]      wat Stip zegt terwijl het kind al mag beginnen, en als de romp er staat
await r.knikker_rolt() -> bool                       nog een keer, door wat er ligt
await r.knikker_nog_eens()                           bij elke tik op de plank rolt hij nog eens, zo vaak als het kind wil; vijf tellen niets, en het verhaal gaat verder
r.knikkerbaan_weg()   await r.thuis("zaaj")          de plank gaat weg; bij thuis() vliegt de letter van de plank naar de tas
await r.knikker_vrij()                               elke letter die het kind kent, ook twee naast elkaar: r.grapjes["knikkerbaan"] = r.knikker_vrij
r.vul_het_gat("hoewa", 1, {"ook": {"jaa": "hieja"}, "meteen": true, "plaatjes": {...}, ...})      meteen = de letters die erin passen gaan meteen onder hun plaatje zitten, en niet pas na zes tellen stilte
await r.kies_puntjes("nawm", 0, {...}) -> String     een kaal tandje op een bord, ook midden in een woord, en het kind kiest de lichtjes. Geeft wie het werd ("noen"); dan hangt het bord er groot, klaar voor
                                                     r.lees(). "" = gestopt
      "anders": {"baa": "boem", "jaa": "jawm", "thaa": "thoem"}      wie het ook mag worden, en welk woord er dan staat, met zijn eigen klinkertekens
      "zinnen": [...]   "zeg": func(wie, keer)      het bord las het andere woord al voor; hier gebeurt er iets (het bord mag dicht). Daarna hupt het lichtje er weer af, en kiest het kind nog eens
      "zweven": 3   "helpt": "noen"                  zoveel lichtjes hangen er klaar (van de drie van kathier); en wie er na twee keer naast het bord komt staan (anders de letter van het woord)
      "vrij": true                                   het kind speelt: het kiest een keer, `zeg`, en het bord gaat weer weg
      "vast": 1   "elders": {2: {"zaaj": "choebz"}}      (verhaal 5, het vlaggetje) er zit al een lichtje onder het tandje, en dat blijft; het andere mag eronder, of boven letter 2: dan wordt die
                                                     Zaaj, en staat er dat woord. Het bord fluistert dan het hele woord, want aan het eind hoort het kind het verschil
await r.vul_het_gat("mawz", 0, {"ook": {"laam": "lawz"}, "hulp": "pijlen", "straks": [2], "kaal": [1], ...})      een gat, en daarna schrijft het kind zelf verder. straks = deze plek blijft leeg; kaal =
                                                     hier landt het klinkerteken pas als het gat vol is. Dan: r.schrijf_bord(r.bord.woord, {"wie": ["er", "er", "kind"], "hulp": "pijlen"})
await r.snuit("th", {"tong": [...], "blaast": [...], "klank": "klank_thaa"})      Stips snuit groot in beeld. Hij wacht op een tik (na vier tellen gaat het vanzelf), en dan doet ze het voor: de zinnen
                                                     van `tong`, die van `blaast`, en de klank. Zolang hij er staat doet ze het bij elke tik nog eens.   r.snuit_weg()
```
- **De goot is van het kind.** Met de pijlen of uit het hoofd snijdt zijn vinger zelf in het hout, en de knikker rolt van waar het begon naar waar het ophield, ook als dat omhoog is. In de gleuf ligt de goot er al, en giet het kind licht, zoals altijd: dat loopt weg als de letter af is. Een lichtje wordt hier een gaatje. Zoveel gaatjes, zoveel knikkers; geen gaatje, dan valt hij in de pan. Heeft een letter twee streken (Kaaf), dan hupt hij naar de tweede.
- **Twee naast elkaar.** Twee tellen na het rollen schuift de letter opzij (of meteen, als het kind begint te schrijven), en is er links plaats voor een tweede. Houdt de eerste de tweede vast, dan worden ze allebei smal, uit `letters.json`, en is het een goot: de knikker rolt in een keer door. Houdt hij hem niet vast, dan blijven het de streken van het kind, en begint er een nieuwe knikker. Mag het paar niet (`Woorden.mag_naast`), dan ligt de tweede er alleen, en zegt niemand er iets van. Liggen er twee, dan is de plank weer leeg zodra het kind schrijft. Een tik en geen streek: hij rolt nog eens.
- **Twintig tellen niets**, het vinkje, weglopen, of een verhaal dat verdergaat: dan is de plank weg, zoals bij elk stuk dat vrij is.
- **Het vlak zelf** (`KnikkerVlak`) is een tekenvlak: `leg_klaar("raa")`, `await rol()`, `vraag_vrij(letters)`, `maak_leeg()`, `delen` en `banen` (wat er ligt), en de signalen `komt_op(letter)` (dan klinkt de klank) en `getikt()`.
- **Bij `kies_puntjes`** gloeit om de zes tellen even waar een lichtje heen kan, boven en onder, zolang het kind er nog geen zette. Een tik op het tandje doet dat meteen, en dan zegt Stip `lichtje_zoekt`. Mag het lichtje ook boven een andere letter, dan niet.
- **Bij `kies_puntjes`** fluistert het bord eerst het begin van het woord (`na`, of `ka, bie`), en nog eens als het stil blijft. Een aantal dat hier geen woord maakt (Taa op het bed) komt alleen kijken, en niemand zegt op wie het bord wacht. Mag het lichtje ook boven een andere letter (`elders`), dan hangt het klaar in de hoek boven het begin van het woord: boven een van de twee zou het al zeggen waar het hoort. Boven passen er drie, eronder twee; na elk lichtje is er twee tellen tijd voor het volgende, en een dakje telt voor drie. Na drie keer gloeit er een zacht plekje.
- **Na een hallo** ("Hoi Raa! Kom je kijken?") zegt Stip bij `r.schrijf()` meteen weer wie ze zocht. Voor Sjien, Thaa, Zaaj en Haa is dat de zin met zijn plaatje (`Regie.NU`: "Nu Zaaj. De baan met de bij."), en hangt er een bord, dan "Dit bord wacht nog op Zaaj."
- **Een andere mond** (verhaal 5 en 6): vier beelden in `beeld/spul`, `snuit/<naam>_rust`, `_0` (de mond staat goed) en `_1` en `_2` (er waait lucht langs). Dan is het `r.snuit("<naam>", ...)`.
- **Alles een keer in een echte browser:** `gereedschap/spel/nepbouw.sh tmp/uit-nep18 18`, en dan `speel.mjs tmp/uit-nep18 --hoofdstuk 18`. Het script is `tests/nep/hoofdstuk18.gd`: daar staat elke aanroep.
- Voor `vooruit()`: `load("res://kern/regie/knikkerbaan.gd").klaar(["zaaj"])` en `load("res://kern/regie/puntwerk.gd").klaar(["nawm", "0", "boem", "jawm", "thoem"])` (het woord, de plek van het tandje, en de andere woorden); voor het gat `tuinwerk.gd` met `"gat:mawz:lawz"`.

### De spelstukken van verhaal 5 (`kern/regie/luiden.gd`, `echo.gd`, `strooien.gd` en `bordjes5.gd`, met `ui/luidspel.gd`, `ui/luidbeeld.gd`, `ui/strooivlak.gd` en `ui/deegbrood.gd`)
```
r.zet_bel({"wakker": true})                          in de functie van de plek, elke keer: de bel hangt er, en het kind luidt zo vaak en zo lang het wil. wakker = alle luiken in de stad zijn al open. Zet hem
                                                     pas neer als het verhaal zover is: hij klinkt meteen. Wacht het verhaal met r.tik("touw", ...), dan is de eerste trek die tik
r.zet_bel({"bij": func(lang, nr, wie): ...})         iets van de plek beweegt mee met elke klank: een lantaarntje dat wipt, of een golf door de hele lijn. nr = de hoeveelste, wie = "kind", "stip" of "berg"
await r.luiden({"zinnen": ["trek_kort_en_dan_lang"]}) -> bool      in het verhaal: tot het kind drie keer luidde ("keer": 3), en de berg uit is. Trekt het tien tellen niet, dan trekt Stip een keer, en begint
                                                     de berg. Daarna is de stad wakker, en blijft het touw hangen. false = gestopt
await r.echo("naam_sien", {"bij": "berg"})           de berg zegt een opname nog twee keer, steeds later en zachter; kringen bij dat ding, of bij "luiden"."berg" in <plek>.json
r.grapjes["berg"] = r.berg_zegt_na                   een tik: het laatste Arabisch dat het spel zei. Nooit de stem van het kind
await r.bakplaat({...}) -> bool                      strooien, in het verhaal: drie stukken deeg, een potje lichtjes, en de oven. Tot er een plaat gebakken is en het kind klaar is (het vinkje, of zes tellen niets)
      "zinnen": [...]   "bij": func(nr, wie)         na elk brood: de hoeveelste, en wie het werd ("chaa", "krab", "vis", "schildpad", "gans", "slaapt" of "later"); klap hier met de vleugels van de bakker
      "bakker_strooit": func()   "lokt": func()      strooit het kind niets, dan komt dit, en strooit de bakker er twee op de kop (een krab); en dit om de acht tellen als het kind maar doorgaat (de kist: fff)
r.grapjes["bakplaat"] = r.bakplaat_vrij              zo lang het kind wil
await r.bak("dhaal", "pijlen", {"zinnen": [...], "voor": f}) -> String      schrijven in het deeg, en bakken: het brood heeft de vorm die het kind schreef, en staat daarna voor het raam. "" = gestopt
      "weer": [...]                                  bakte het eerst een andere letter, dan wordt dit gezegd, en mag het de gevraagde nog eens
r.grapjes["deeglap"] = r.bak_vrij                    elke letter die het kind kent
r.zet_broden()                                       in de functie van de plek, elke keer: de letterbroden die er staan. Een tik, en het zegt zijn naam en zijn klank
await r.veeg_streepje_weg("dhahaba", "dhahab", {"zinnen": [...], "hints": [...]}) -> bool      het streepje waarin de twee verschillen is een sliertje stof: een tik of een veeg. De andere zeggen hun stukje
await r.woord_groeit("fie", "fiel") -> bool          er komt achteraan een slapende letter bij; daarna r.schrijf_bord("fiel", {"al": 2, ...})
await r.woord_groeit("chajr", "chajra", {"rolt": true})      de letter rolt zelf aan, en wie een streepje mist krijgt dat
await r.halve_borden("maadhaa", {"na": 2, "zinnen": [...]}) -> bool      twee helften met dezelfde scheur, na de tweede letter: schuiven of tikken, en het is een bord
r.schrijf_bord("manaara", {"al": 4, "hulp": "pijlen", "verf": "goud"})      schrijven met gouden verf
await r.voor_wie({"toren": "tik:toren5", "rana": "tik:wielamp5_rana", "nabil": "tik:wielamp5_nabil"}, {"hints": [...], "vraag": "..."}) -> String      wie het kind koos; kiest het niet, dan de eerste.
                                                     Bewaard als Staat.heeft("belletje_toren"), en alleen die ene
```
- **Wat een plek met een bel heeft** staat bij `luiden` in `<plek>.json`: `{"bellen": [{"top": [x, y], "hoog": 62, "touw": [x, boven, onder], "letter": "djiem"}], "duiven": [x, y, breed, hoog], "berg": [x, y], "luiken": [[x, y], ...], "straten": [[0, 1, 2], ...]}`. De bel, het touw, de duiven en de lichtjes in de luiken tekent `LuidSpel`; de balk en de stad zijn van de plek. Een bel lager dan 40 is een gouden belletje, met zijn letter op een plankje aan het touw. Hangt hij achter iets, zet er dan `"laag"` bij (z_index).
- **Kort en lang.** Bij loslaten voor een halve tel klinkt `stuk_dja`. Houdt het kind langer vast, dan klikt het touw, springt Alif erbij, en begint `stuk_djaa`: een lange is nooit een opgerekte korte. Twee tellen stil, en de berg doet de laatste vier na, met de tijden ertussen. Vier tellen later begint hij zelf een deuntje. Doet het kind precies dat, dan vliegen alle duiven door de bel; doet het iets anders, dan doet de berg dat na.
- **Praat er iemand,** dan luidt de bel wel, maar zegt hij niets, en de berg wacht. Hangt er een bord of een tekenvlak, dan is het touw niet te pakken.
- **Een andere letter op de bel:** slepen, van de tas of uit het open boekje. Het kan met elke letter waarvan de korte en de lange a er allebei zijn, en de lange minstens een vijfde langer duurt (`Luiden.kan`): anders hoort een kind het verschil niet. Taa, Kaaf, Waaw en Daal hebben daarvoor een eigen paar (`bel_ta` en `bel_taa`): in hun stukjes uit verhaal 1 tot en met 3 hoor je het verschil niet. Is er zo'n paar, dan neemt `Luiden.opname` het vanzelf. En de bel onthoudt hem tot het volgende hoofdstukje.
- **Wie het wordt** zegt `StrooiVlak.wie_wordt(vorm, punten, schaal)`: het puntjesoordeel van `Schrijver`, en de tabel `Woorden.deeg()`. Wat naast wat ligt kiest `Strooien.kies()`; de slurf en het rondje liggen er pas na hun eigen les. De hele plaat gaat in een keer de oven in, ook wat nog kaal is: zo ziet het kind Daal en Dhaal naast elkaar.
- **Voor het raam:** `"broden": [[x, y, hoog], ...]` in `<plek>.json`, van rechts naar links, met x en y midden onder. `"broden_laag"` is hun z_index, als de gewone niet klopt. Met `"strooien_erbij": true` (de kade) gaan ook de letters van de bakplaat erbij staan. Bewaard in `Staat.gegevens["broden"]`.
- **De opgerolde Taa** zegt bij het voorlezen zijn naam zacht, en snurkt dan even (`marboeta_snurkt`).
- **Alles een keer in een echte browser:** `gereedschap/spel/nepbouw.sh tmp/uit-nep22 22`, en dan `speel.mjs tmp/uit-nep22 --hoofdstuk 22` (luiden op de berg), `23` (het streepje, de halve borden en de belletjes bij de goudsmid), `24` (het deeg, strooien en een woord dat groeit in de bakkerij) of `25` (de kade in de nacht). In `tests/nep/hoofdstuk22.gd` tot en met `hoofdstuk25.gd` staat elke aanroep.
- Voor `vooruit()`: `load("res://kern/regie/luiden.gd").klaar(["djiem"])` en `load("res://kern/regie/strooien.gd").klaar()`.

### Letterbroden bakken (`kern/regie/bakken.gd`, met `ui/bakvlak.gd` en `ui/bakbeeld.gd`)
```
r.grapjes["oven"] = r.bakken_vrij                    zomaar spelen, ronde na ronde. In de bakkerij kan dat zodra hoofdstukje 24 een keer uit is
Ovenwenk.zet(r, true)                                het ruitje van de oven gloeit zacht (plekken/bakkerij/ovenwenk.gd): hier kan het. false = weg
await r.bakken({...}) -> bool                        in een verhaal: een ronde, en daarna zo vaak het kind wil. false = gestopt
      "bestellingen": [["beer", "baa"], ["yara", "choebz", true]]      deze klanten in de eerste ronde; true = een woord. Laat je het weg, dan kiest Bakken.bestellingen()
      "vakken": 2     "opening": false               meteen twee ovens; en zonder dat de bakker eerst gaat slapen
      "baktijd": 12.0                                s in de oven, in plaats van BAKTIJD
      "rondes": 1     "avond": true                  na een ronde is het uit, zonder te vragen of het nog eens wil; en buiten is het avond
Bakken.kort(3, ["chaa", "faa"])                      zoveel klanten, die alleen deze letters willen: voor "bestellingen"
Bakken.letters(6)   Bakken.woord()                   wat klanten willen: letters die thuis zijn, met wat het kind het minst schreef vooraan; en een woord dat het al las
BakBeeld.brood(BakBeeld.letter("baa", lijnen), "bruin")      een broodje met die letter erop: "rauw", "bruin" of "donker"
```
- **In het verhaal** (`_winkel` in `hoofdstuk24.gd`, stap 7) is het een korte ronde: `await r.bakken({"bestellingen": Bakken.kort(3, VAN_NU), "vakken": 1, "rondes": 1, "avond": true, "baktijd": BAKT_S})`. Voor de tweede oven telt alleen een hele ronde (`RONDE` klanten). Proeven: `test_h24_winkel.gd`; de testkinderen in `zwerfproef.gd`, `echtproef.gd` en `speel.mjs` tikken op de oven als de bel gaat.
- **Alle tijden staan bovenaan `ui/bakvlak.gd`:** `BAKTIJD` (15 s in de oven), `KLAARTIJD` (5 s om te tikken) en `SIS_S` (de laatste 2 daarvan sist het). `RONDE`, `NIETS_S` en de rest staan bovenaan `bakken.gd`.
- **Twee dingen tegelijk.** De winkel (`BakVlak`, in `r.groot`) loopt door terwijl er een gewoon tekenvlak (`r.vlak`, stijl `deeg`, `vlak = false`) op `lap_vlak()` ligt. Een tik op de oven komt dus nooit bij de letter. De regie luistert naar de seinen van de winkel: `ting`, `oven_getikt("op_tijd" | "vroeg" | "leeg")`, `donker`, `bezorgd`, `klant_getikt`.
- **De maat van het tekenvlak** wordt alleen gezet als die echt anders is (`_leg_deeg`): bij elke nieuwe maat begint een letter opnieuw.
- **Is de oven vol,** dan wacht het volgende broodje op de toonbank ernaast, hoogstens een (`plaats()`). Er staan nooit meer dan twee klanten; wie zijn brood heeft loopt weg, en de volgende schuift aan.
- **Wat niet donker wordt** zegt `wacht_op_kind`: elk brood tot het kind de bel kent (`Staat.heeft("bakken_bel")`), en alles als `Staat.instelling("haast", true)` uit staat ("Voor grote mensen").
- **Niemand blijft steken.** Doet het kind 20 tellen niets, dan haalt Stip het brood eruit. Komt een letter 20 tellen niet verder, dan komt er meer hulp, en 12 tellen later schrijft Stip hem zelf (`_zij_schrijft`), langs dezelfde weg als de proefspeler. Werd het brood van een klant twee keer donker, dan haalt ze het de derde keer op tijd uit de oven.
- **Bewaard** worden twee vlaggen: `bakken_bel`, en `bakken_ronde` (een ronde uitgespeeld: voortaan twee ovens). Er wordt niets geteld.
- **In een echte browser:** `gereedschap/spel/nepbouw.sh tmp/uit-bakken bakken`, en dan `speel.mjs tmp/uit-bakken --hoofdstuk 24 --adres "rondes=1"`: het begint er meteen in (`tests/nep/bakken.gd`). Een brood dat klaar is heet voor de proefspeler `ding:bakoven`. Met `--mis` laat hij er een donker worden, en tikt hij een keer te vroeg. De proeven: `test_bakken.gd` en `test_bakken_echt.gd`.
- Geluid: `gereedschap/geluid/bakken.py`. Voor `vooruit()`: `load("res://kern/regie/bakken.gd").klaar()`.

### De spelletjes van verhaal 6 (`kern/regie/sleep.gd`, `schelpen.gd` en `straal.gd`, met `ui/sleepzee.gd`, `ui/schelpvlak.gd` en `ui/straalbeeld.gd`)
```
await r.sleep({...}) -> bool                         de sleep: het kind stuurt de walvis met zijn vinger, en letters haken achter de boot aan. Verder als ze er allemaal aan hangen en de golf ze
                                                     een keer liet roepen. false = gestopt
      "zinnen": ["jij_mag_sturen"]                   wat Stip zegt terwijl het kind al mag sturen
      "hand": ["ze_geven_elkaar_een_hand"]           en dit als de tweede vasthoudt
      "letters": ["miem", "ajn", "alif"]             de bellen (dit is wat er staat als je niets zegt). Alleen uit Sleep.LETTERS; de eerste ligt recht voor de walvis, en die haakt vanzelf aan
      "mist": true, "lantaarns": ["faa", "qaaf"]     in de wolken (29): bootjes met een lantaarn. Waar het kind vaart wordt het even helder
      "door": true                                   na de golf vaart een kind dat stuurde meteen verder, met meer bellen, tot het op het vinkje tikt of twintig tellen niet stuurt (na zeven zegt Stip de `zinnen` nog een keer)
      "blijft": true                                 het beeld blijft staan, tot r.sleep_weg()
r.grapjes["water"] = r.sleep_vrij                    vrij spelen, na de les: acht bellen, en bij vijf op een rij gooit de staart ze weer op
await r.schelpen({...}) -> bool                      de schelpen: vier, twee aan twee dezelfde klank. Na twee keer slepen gaat het verhaal verder, wat het kind ook bij elkaar legde
      "zinnen": ["twee_dezelfde_schelpen"]   "paar": ["haa", "haa_dik"]   "pot": "glas" (het theeglas van Baba; anders een glazen pot)   "blijft": true, tot r.schelpen_weg()
      "hints": ["hint_een_bij_je_oor"]               bij de schelpen, de sleep en lichtje_los: doet het kind vijf tellen niets, dan zegt Stip deze, een voor een (hoogstens twee). Pas daarna helpt het
                                                     spelletje zelf: een golf, de walvis die zelf zwemt, het lichtje dat wegwaait
r.grapjes["schelpenmand"] = r.schelpen_vrij          vrij spelen: zes schelpen, twee paren die bijna gelijk klinken en twee grapjes, en steeds weer nieuwe
r.zet_straal({"bij": func(p)})                       in de functie van de plek, als de fontein het doet: hij spuit, en buigt mee met een vinger, zo vaak als het kind wil. p = waar het water dan
                                                     neerkomt (kunstpixels van de plek): iemand wordt nat, er komt een poot uit een raam
await r.straal({"zinnen": [], "bij": func(p)})       de eerste keer, in het verhaal: hij schiet omhoog, en het verhaal wacht tot het kind losliet (of vier tellen niets deed). Hij blijft spuiten
r.straal_weg()
await r.lichtje_los("nahl", 1, {...}) -> bool        er staat nachl, en het lichtje op letter 1 zit los: het kind pakt het, en laat het los. Ernaast (waar dan ook) is het eraf: true, en het
                                                     bord hangt er groot met nahl, klaar voor r.lees(). false = gestopt. (kern/regie/lichtjelos.gd) Na een tik wipt het even van de letter af,
                                                     en komt het terug: zo ziet het kind dat het eraf kan
      "boven": "nachl"                               het woord met het lichtje erop; laat het kind het daar weer los, dan leest het bord dat voor, en zit het lichtje weer los
      "buik": "djiem"                                die komt kijken als het in zijn buik valt, en het lichtje hupt terug
      "zinnen": [...]   "zeg": func(keer)            Stip, en wat er gebeurt als het weer erboven lag (een tweede palmboom op de kar)
      "weg": func(p)   "blaas": func(p)              het lichtje viel hier (scherm): Zayn vangt het; en na lang niets doen blaast hij het weg. "helpt": wie er na twee keer naast het bord komt
await r.snuit("keel_haa_dik", {"klank": "klank_haa_dik", "naast": "keel_haa", ...})      het plaatje van de keel met een kaartje ernaast: een tik daarop, en ze doet de andere klank voor
                                                     "wacht": 0.6 = zo lang wacht hij op de eerste tik. En zelf om en om: r.groot.ruil(), en dan await r.groot.doe() (_om_en_om in verhaal/hoofdstuk26.gd)
      "meteen": true                                 ze wacht eerst niet op een tik (voor de eerste van twee na elkaar)
await r.groot.heen_en_weer()                         daarna: het kaartje wipt, en het kind tikt heen en weer tussen de twee, zo vaak als het wil. Tikt het niet, dan doet ze ze een keer om en om voor. Eindigt
                                                     altijd bij de letter waar het om gaat. Kijk eerst of r.groot er nog is (r.groot is Snuit)
await r.vul_het_gat("qalb", 0, {"ook": {"kaaf": "kalb"}, "kiest": ["schrijf_wie_je_wilt"], ...})      kiezen op het gehoor: Kaaf en Qaaf komen uit het boekje, en gaan naast het bordje zitten. Een tik, en
                                                     het bord fluistert dat woord, en de pijlen van die letter liggen klaar. Tikt het kind niet, dan laten ze zich vanzelf horen. Daarna zegt Stip wat er bij kiest staat
r.naambord.dier("steiger/ooievaar", "qamar", "")     een naambordje bij wie los op de plek staat; bij een tik (r.grapjes) r.naambord.tik_op("steiger/ooievaar"): true = het is de tweede tik, en het bordje komt
```
- **Niets is fout, en het verhaal wacht nergens op.** Doet het kind niets, dan zwemt de walvis zelf langs de bellen; vaart het rondjes, dan drijven de bellen na een poosje naar hem toe. Bij de schelpen legt na tien tellen een golf er twee tegen elkaar die hetzelfde klinken. De spelletjes tellen niets en onthouden niets.
- **De rij loopt van rechts naar links,** en spiegelt nooit. Wijst het kind achter de boeg, dan zwemt de walvis om en duwt hij de boot terug met zijn neus; hij komt dus nooit links van de boeg. De letters hangen aan elkaar en niet aan een spoor: ze golven mee, maar nooit zo ver dat je ze niet meer kunt lezen (`_trek` in `sleepzee.gd`). Hun vorm komt uit hun plek (`SleepZee.vormen`): achter Alif blijft een gat, en begint de volgende opnieuw.
- **De acht letters** (`Sleep.LETTERS`) staan vast: `arabisch_proef.py` rekent na dat er in geen enkele volgorde iets naars komt te staan. `r.sleep` laat een andere letter weg. Vrij varen neemt daarvan alleen wie thuis is: in hoofdstukje 28 is Ghajn er nog niet, en vaart Ajn er twee keer rond.
- **De letters op een bord dat zolang weg is** (`weg` in `<plek>.json`: het zeil, het touw, het bord van licht) zijn dan ook weg, en komen met het bord terug.
- **Wat de plek geeft** staat in `<plek>.json` onder `sleep`: `water` (de rij waar het water begint; daaronder tekent het spelletje alles zelf), `weg` (de dingen die er zolang niet zijn: de grote boot) en `kleuren`. In de mist komt daar `sleep_wolken` overheen, en staat het ding `rots` er, dan `sleep_rots`. De dieren van de plek zitten zolang in het kleine bootje (Qamar als ze op de plek staat); daarna staat alles er weer. De straal wil `straal`: `{"van": [x, y], "hoog": rijen, "bak": [x, y, half breed]}`.
- **De walvis van ver** komt uit `beeld/figuren18` (`walvis/ver`, `ver_blij`, `ver_duik`). Is dat vel er niet, dan tekent `SleepBeeld` er een.
- **Speelt het kind vrij op zee,** dan zijn de grote boot, het zeil en de vlag er zolang niet, ook als het verhaal daar op een tik wacht. Het vinkje, of twintig tellen niets, brengt alles terug, en het verhaal wacht gewoon.
- **Een letter op zee** (`SleepLetter`) tekent zijn lijf alleen als hij van vorm verandert, en verder alleen zijn ogen en lichtjes: met dertien letters tegelijk scheelt dat een trage telefoon duizenden stempels per beeld.
- **Zo zie je een klank.** Uit elke schelp komt de lucht anders (`SchelpVlak.LUCHT`): bij de lichte Haa een wijde wolk, bij de diepe een smalle warme straal en een beslagen schelp, bij Kaaf een tikje vooraan en bij Qaaf een heel achterin. Zo gaat het spelletje ook met het geluid uit. De paren staan in `Schelpen.PAREN`; een paar doet mee zodra het kind allebei de letters kent en de opnames er zijn.
- **Een duim op de rand** stuurt de walvis niet, en een hand die op het zand rust pakt geen schelp: de vinger die erbij komt gaat voor.
- **Een nieuw spelletje** dat geen tekenvlak is bouwt op `ZeeSpel` (`zeespel.gd`), en zegt met `leeft()` dat het bezig is. Anders denkt `wachten.gd` na 25 stille tellen dat het verhaal bleef steken, en breekt het af terwijl het kind vaart.
- Voor `vooruit()`: `load("res://kern/regie/sleep.gd").klaar()` en `load("res://kern/regie/schelpen.gd").klaar()`.
- **Een lus die naloopt** (`_lokt()` in elk hoofdstukje) mag: het script van een hoofdstukje blijft er tot de regie zelf weg is, vier tellen na het stoppen.
- **Alles een keer in een echte browser:** `gereedschap/spel/nepbouw.sh tmp/uit-nep28 28`, en dan `speel.mjs tmp/uit-nep28 --hoofdstuk 28`. Het script is `tests/nep/hoofdstuk28.gd`. De proeven: `test_sleep.gd`, `test_sleep_echt.gd`, `test_schelpen.gd` (ook de straal), `test_schelpen_echt.gd` `test_lichtje_los.gd` (ook het kaartje bij de snuit), en `test_verhaal_6_stukken.gd`: alles na elkaar, met elk soort kind.

### De spelletjes van verhaal 7 (`kern/regie/lampje.gd`, `druppels.gd`, `trapgat.gd`, `tweesnuiten.gd`, `eigennaam.gd` en `torenwerk.gd`, met `ui/lampvlak.gd`, `lampbeeld.gd`, `lampzee.gd`, `druppelvang.gd`, `druppelbeeld.gd`, `gatvlak.gd`, `tweesnuit.gd` en `eigennaam.gd`)
```
await r.lampje({...}) -> bool                        het lampje: het kind draait aan het wiel, laat los, en het liedje loopt uit tot waar het ophoudt. false = gestopt
      "zinnen": ["hint_een_rondje_met_je_vinger"]    terwijl het kind al mag draaien      "blijft": true = het blijft staan tot r.lampje_weg(): dan kan Stip er iets van zeggen
      "groot": true                                  de lamp van de toren, over de hele zee. Daarna klinkt het liedje altijd een keer helemaal, van de eerste tot de achtentwintigste toon, en straalt alles
      "bij": func(letter, nr)                        bij elke letter die schijnt doet iets van de plek mee
een tik op `lampje` in de tas                        zomaar spelen, in elk hoofdstukje: dat gaat vanzelf. Ook r.lampje_vrij(); de grote lamp: r.grapjes["wiel"] = r.lampje_vrij.bind(true)
await r.ruitje_aan("saad")                           na r.thuis("saad"): het lampje hupt even uit de tas, zijn ruitje gaat branden, en het eind van het liedje klinkt, met een toon erbij
await r.druppels({...}) -> bool                      druppels vangen: acht druppels, en dan speelt de toren ze als wijsje. Pas na r.thuis("taa_dik"), want alleen paren die allebei thuis zijn doen mee
      "zinnen": ["op_het_glas_wordt_alles_dun", "op_de_trommel_wordt_alles_dik"]   "waar": "kamer" = op een dienblad, bij de wachter   "blijft": true, tot r.druppels_weg()
      "hints": ["hint_rijd_met_de_plank"]            doet het kind niets, dan zegt Stip dit eerst, en pas daarna duwt ze      "bij": func(dik, nr)      na elke druppel
r.grapjes["trommel"] = r.druppels_vrij               zomaar spelen, steeds acht nieuwe. Bij de wachter: r.druppels_vrij.bind("kamer")
await r.trapgat("sien") -> bool                      na r.roepen("sien", null, ["saad"]): Sien vliegt het gat in, en Saad komt terug, lager en met een galm. "blijft": true, tot r.trapgat_weg()
await r.trapgat_zegt("hallo_in_de_toren") -> bool    een zin die het spel al heeft komt terug uit de toren; kringen bij het ding `trapgat`
r.grapjes["trapgat"] = r.trapgat_vrij                zomaar roepen: het boekje gaat open, en elke letter waar het kind op tikt vliegt het gat in
await r.snuiten("saad", {"zinnen": [...]}) -> bool   twee snuiten van Stip: dun, dik. Ze doet het een keer voor, en dan tikt het kind. "doet_voor": false = het wacht eerst op een tik. "blijft": true, tot r.snuiten_weg()
await r.schrijf_donker("daad", "gleuf", [...], er_komt_niets, ["lichtje_een_boven"]) -> Dictionary      als r.schrijf, maar het puntje blijft donker, en ligt altijd precies goed. Stip hupt op de rand van
                                                     het tekenvlak, en er_komt_niets(stip) loopt (het verhaal: iedereen kijkt omhoog). Daarna steekt zij het aan met het puntje van haar staart, en klinkt vanzelf «Stip!»
                                                     Zolang het donker is vraagt niemand nog om een lichtje, en verandert er niets aan de letter. De laatste lijst: wat ze zegt als de romp er staat
await r.donker_getikt(4.0) -> String                 in er_komt_niets: het kind mag tikken. "stip" = op haar, en dan meteen; "puntje" = alleen op het puntje (een zacht tikje); "" = nergens op
await r.over_zee("saad", [x, y])                     na r.schrijf_een_van([...], "hoofd", "lucht"): wat er op het glas staat gaat als een baan licht over de zee, en landt daar
r.grapjes["glas"] = r.glas_vrij                      elke letter op het glas van de lamp, zo vaak als het kind wil
await r.mand_voorbij("raam", {"zinnen": [...]})      de mand komt achter het ding `raam` (of [x, y, breed, hoog]) langs omhoog, hangt stil zolang er gepraat wordt, en gaat verder. "beeld": "wachter@mand"
await r.roetsj(["baba", "speler", "maatje"], {"baan": [[x, y], ...]})      achter elkaar van de leuning. Zonder "baan" die uit "roetsj" in <plek>.json. "blijft": true = ze blijven onderaan zitten
await r.eigen_naam({"kleur": "blauw", "zinnen": ["schrijf_hem_zoals_jij_wilt"]}) -> bool      een leeg bord, tot het vinkje, of na twee keer tien tellen niets. true = er staat iets op
r.zet_eigen_naam("naam")                             in de functie van de plek: hij hangt op "borden"."naam" in <plek>.json.   r.grapjes["naambord"] = r.eigen_naam_vrij = verder schrijven
```
- **Niets is fout, en het verhaal wacht nergens op.** Doet het kind niets, dan speelt het lampje zichzelf een keer, duwt Stip de plank, en doen de snuiten het voor. Een hand die stil op het glas ligt telt na vier tellen als losgelaten. Er wordt niets geteld en niets bewaard, behalve welke ruitjes het kind dichtdeed (tot het hoofdstukje uit is, in het geheugen) en zijn eigen naam.
- **Ze tekenen hun eigen beeld,** over de hele breedte en tot aan de balk. Van een plek hebben ze dus alleen een ding nodig om op te tikken. Het lampje maakt de plek erachter donker, en schijnt op wat daar staat: op elke muur. De grote lamp tekent zelf de nacht, de zee en de stad (`LampZee`), de druppels hun eigen muur, en het trapgat de trap van onderen.
- **De volgorde van de ruitjes** (`LampVlak.RIJ`) is die van het liedje van de stad: per verhaal vier tonen, zoals ze in `gereedschap/geluid/LEESMIJ.md` staan. Dat is net iets anders dan de volgorde waarin het kind ze leerde (in verhaal 1 Alif voor Baa). Een letter schijnt zodra hij thuis is; wat het nog niet kent is donker, en dan houdt het liedje daar op.
- **Draaien** kan op drie manieren: het wiel vastpakken, een veeg waar dan ook, en rondjes. Bij rondjes telt hoe de vinger draait en niet waar: zo werkt ook een klein rondje op de muur. Een tik op een ruitje doet het dicht of open, en na twee tellen speelt het lampje je wijsje. In een donker ruitje knipperen twee oogjes. Een tik op de vlam speelt alles.
- **Dun en dik zie je ook:** bij de druppels en in het trapgat staat een dunne letter dun en blauw, en een dikke dik en goud. Zo gaat het ook met het geluid uit. De toon is die van de dunne broer, en op de trommel een octaaf lager. Er staat steeds maar een letter in beeld; het wijsje onderaan zijn stippen.
- **De galm** zit niet in opnames. `Geluid.galmt = "ar/naam_saad"`, en dan die stem: drie halve tonen lager, met vier echo's. Verandert een opname, dan verandert de echo mee. De stem van het kind klinkt er nooit uit.
- **De eigen naam** staat in `Staat.gegevens["eigen_naam"]`, als streken. Niets leest of telt hem. Bij "Voor grote mensen" kan hij weg.
- **De plaatjes van de snuiten** komen uit `beeld/spul` (`snuit/dun_rust`, `dun_0`, `dun_1`, `dun_2`, en zo ook `dik_`, `dun_tik_`, `dik_tik_`, `dun_th_`, `dik_th_`); zijn die er niet, dan tekent `ui/tweesnuit.gd` haar mond zelf.
- Voor `vooruit()`: `load("res://kern/regie/lampje.gd").klaar()`, `druppels.gd").klaar("trap")` (of `"kamer"`) en `trapgat.gd").klaar()`.
- **Alles een keer in een echte browser:** `gereedschap/spel/nepbouw.sh tmp/uit-nep33 33`, en dan `speel.mjs tmp/uit-nep33 --hoofdstuk 33`. Het script is `tests/nep/hoofdstuk33.gd`. De proeven: `test_lampje.gd`, `test_lampje_echt.gd`, `test_druppels_vangen.gd`, `test_druppels_vangen_echt.gd`, `test_trapgat.gd` (ook de kleine stukken), en `test_verhaal_7_stukken_*.gd`: alles na elkaar, met elk soort kind.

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
signal romp_af()                       de romp staat er en er hoort nog een lichtje bij (Stip: "En zijn lichtje?"), of bij Kaaf zijn krul ("En zijn krul?"), of bij de dikke Taa en Zaa zijn stok (zonder_stok() is dan waar: "En zijn stok?")
signal lichtje_geland(nr)              er landde een lichtje; ook op een verkeerde plek, en nog eens als het zelf naar de goede hupt
klopt() -> bool                        ligt wat er ligt aan de goede kant, en is het niet te veel? Pas dan zegt Stip haar naam, een keer
signal niets()                         (de tweede keer achter elkaar, als er al licht staat: nog("stukje", 1), en dan gloeit alles wat nog leeg is. Begon het kind wel bij de pijl, en ging het de verkeerde kant op, dan meteen de eerste keer) in de gleuf liep er geen licht mee: het kind tikte, of begon niet bij de pijl. Het vuurvliegje doet het dan voor, en Stip zegt waar je begint (r.begin_bij_de_pijl)
romp_staat() -> bool                   de romp is af (of bij Kaaf de kar): dan gaat het om wat erbij hoort
doe_voor()                             er is op Stip getikt: de hulp die anders vanzelf komt, komt nu
signal andere(soort, letter)           soort: bekend (een letter die het kind kent) · later (taa, thaa ...) · zoekt (zo'n letter bestaat niet)
signal ander_teken(klinker)            er staat een ander klinkerteken dan er hoort. Wie het laat horen vraagt het daarna weer met vraag_streepje_weer(i); anders waait het weg
licht_bij(p) -> bool                   staat er op dit punt al licht van de letter?      hoeveel_lichtjes()      zoveel horen erbij
signal nog(wat, hoeveel)               het kind houdt op, en er mist nog iets: ("stukje", 1) na vier tellen, als de letter bijna af is (het lege stukje gloeit, en het vuurvliegje vliegt erheen) ·
                                       ("sien", 3) ("taa", 1) ("raa", 1) er staat een oude letter waar een nieuwe gevraagd is · ("lichtje", n) er missen er nog n · ("kuiltje", 1) van het dubbel-teken ·
                                       ("slapen", n) het kind zette lichtjes onder Jaa zonder lichtjes, en ze huppen er weer af.
                                       Wat Stip dan zegt: Schrijver.wat_nog(wat, hoeveel). r.schrijf() en de borden doen dat zelf (r.zeg_nog); wie zelf een vlak neerzet verbindt v.nog met r.zeg_nog.bind(v)
signal tikt_op_lichtje()               het kind tikte op het lichtje van laat_zweven(), en bracht het nergens heen. Op de borden zegt Stip dan `lichtje_zoekt`
signal te_klein()                      alleen in de lucht: wat er stond is van ver niet te zien. Er kwam een lichtje kijken, dat halverwege niets zag; het gaat terug, en het kind mag opnieuw
begon_goed() -> bool                   de laatste haal zonder licht begon wel bij de pijl: dan zegt Stip «Kijk naar het lichtje.» en niet «Begin bij de groene pijl.»
RESTJE, RESTJE_S, RESTJE_KEER          mist er in de gleuf hoogstens een kwart, dan is een tik erop genoeg; en na tien tellen gloeien of drie keer niets maakt het vuurvliegje het af (niet bij `rustig`)
signal raak()                          hij is het; nu wordt hij goud
signal klaar(uit)                      {letter, vorm, hulp (waar het mee lukte), keer (hoeveel pogingen), lijnen (wat het kind tekende)}
await spring(vak)                      de letter springt met een boog naar een vak op het scherm
letter_vak()   verberg_letter()        waar hij nu staat, en weg ermee: er vliegt een kleine vandoor, naar de tas
stijl = "hout"                         waarop: hout nacht lei muur kaal bordje ruit papier (ui/tekengrond.gd); lucht = geen ondergrond, met vlak = false, binnen = <waar de letter komt> en sluier = <hoe donker>
regel = 0.57                           in de lucht: op dit deel van de hoogte loopt een lijn waar elke letter op staat
kwast = EigenBord.KLEUR["blauw"]       met verf in plaats van licht, en wat het kind tekende blijft staan zoals het het zette
ook = ["noen_los"]                     wat er ook goed is, als sleutels uit letters.json; na elke vraag opnieuw. klaar() zegt in `teken` wat het werd
gaatje = false   wenk = true           in de gleuf: er is niet te zien waar het lichtje hoort; en dan toch een zacht plekje
laat_zweven(p)                         hier hangt al een lichtje (de deur van Baba): dat vliegt straks naar waar het kind tikt. Of het kind pakt het op en brengt het erheen. Tikt het alleen op het lichtje, dan gloeit het even boven en onder de letter: daar kan het heen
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

Het oordeel is `Schrijver.oordeel(teken, lijnen, plek, ook)`: `soort` (goed, ander, stuk, anders, leeg), en `teken` = welke van de goede het is. Een letter die vastzit mag een arm van elke lengte hebben. Mist bij Kaaf alleen zijn krul, dan is `soort` stuk en `krul` waar. `Schrijver.klinker(lijnen, vak, schaal, gevraagd, ken)` zegt welk klinkerteken er bij de letter in `vak` staat: `streepje krul istreepje rondje vogeltje dubbel anders leeg`; en is er om het dubbel-teken gevraagd en staat er een kuiltje, dan `kuiltje`. Raa en Daal zijn met de hand bijna hetzelfde: daar telt waar begin, midden en eind liggen. Kent het kind Waaw, Daal, Jaa of een letter van verhaal 3 nog niet (`kent`), dan ziet het oordeel ze ook niet: een Raa met een hoekje is dan gewoon een Raa. Voor verhaal 1 en 2 is elk oordeel daardoor precies gelijk gebleven toen die letters erbij kwamen (`test_schrijver_3.gd`). Schreef het kind iets dat ook goed is, maar dat nog een halve van de gevraagde letter kan zijn (een halve Baa lijkt op Raa), dan gloeit eerst de rest en wacht het tekenvlak vijf tellen.

**Een oude letter met nieuwe lichtjes** (`Schrijver.OUD`; verhaal 4: Sien en Sjien, Taa en Thaa, Raa en Zaaj; verhaal 5: Daal en Dhaal, en Haa en de opgerolde Taa; verhaal 6: Ajn en Ghajn; verhaal 7: Saad en Daad, en de dikke Taa en Zaa). Schrijft het kind alleen de oude, dan blijft die staan tot de lichtjes er zijn, hoe lang het ook duurt. Mag het kind zelf kiezen hoeveel lichtjes er komen (`gaatje = false`, of de oude staat in `ook`), dan wacht het vlak niet: dan is de oude ook goed. Horen er drie, dan telt een klein dakje ook voor drie.

**De kop met de buik** (`Schrijver.BUIK`: Chaa en Djiem) is een romp voor twee letters, en alleen het lichtje zegt wie het is: boven zijn kop, of in zijn buik (of eronder, als de buik thuis bleef). Vraag dat met `Schrijver.staat_boven("chaa_los", punt, romp, ook)`, en niet met `is_boven()`: die telt "binnenin" als boven, zoals bij Noen. Is er een van de twee gevraagd, dan mag het lichtje een beetje aan de verkeerde kant van de streep liggen (`BUIK_RUIM`); staat de ander in `ook` (in de lucht), dan telt wat er staat. `Schrijver.letter_van("chaa_los", boven, onder)` zegt dan wie het is.

**De letters van verhaal 6** staan er al (streken en oordeel): `haa_dik` (de diepe Haa: de kop met de buik zonder lichtje), `qaaf`, `ajn`, `ghajn`, en `hamza_los` (het vogeltje alleen). De diepe Haa is af zodra zijn romp er staat, maar het vlak wacht nog twee tellen (`NOG_EVEN`), voor wie er toch een lichtje bij zet: dan komt Djiem of Chaa kijken. Bij Ajn doet het dat alleen als er ook een Ghajn mag komen. Zolang het kind `haa_dik` niet kent wacht die romp zonder lichtje, zoals in verhaal 5.

**De letters van verhaal 7:** `saad`, `daad`, `taa_dik`, `dhaa_dik` (Zaa), en `jaa_kaal` (Jaa zonder lichtjes; alleen `los` en `eind`). `r.schrijf("saad", "los", ...)` en de borden werken zoals bij elke letter.
- **Een trommel met een stok** (`Schrijver.STOK`). De stok is een tweede streek, zoals de krul van Kaaf. Staat de trommel er en de stok niet, dan komt `romp_af` met `v.zonder_stok()`, vraagt Stip `en_zijn_stok`, gloeit de stok, en wacht het vlak zo lang als het duurt; pas daarna gaat het om het lichtje van Zaa. Eerst de stok en dan de trommel mag ook, ook in de gleuf: landt de vinger boven op de stok, dan is die het eerst aan de beurt. Wie alles in een streek schrijft heeft het ook goed.
- **Een lichtje dat er niet hoort** (`Schrijver.BLIJFT`: Saad, de dikke Taa en Jaa zonder lichtjes). Ze zijn af zonder lichtje, maar met de pijlen en uit het hoofd wacht het vlak nog twee tellen (`NOG_EVEN`). Zet het kind er toch een op Saad, dan meldt het vlak `andere("later" of "bekend", "daad")`, het lichtje zweeft weer op, en Saad blijft staan; na 4,5 tel (`BLIJFT_S`) is hij gewoon af. Bij de dikke Taa net zo, met Zaa. Bij Jaa komt er niemand kijken: het vlak meldt `nog("slapen", n)`, en Stip zegt `die_slapen_laat_ze_maar`.
- **In de lucht** (hoofdstukje 35): vraagt Stip Zaa of Daad, laat dan `taa_dik_los` en `saad_los` uit `ook`. Het vlak wacht dan op het lichtje, en Stip zegt "Hoi Saad! Nu nog een lichtje." Staan ze er wel in, dan wacht het vlak ook, maar groet ze niet.
- **Jaa zonder lichtjes** kent het kind als hij in `Staat.tekens()` staat. Voor die tijd wacht Jaa zonder lichtjes gewoon op zijn lichtjes.
- **Hun ogen** (`LetterFiguur.KOP`): Saad en Daad zijn een slak, met hun kop aan het eind van hun lijf. In een woord blijft dat lijf thuis, en kijken ze uit hun huisje. De dikke Taa en Zaa hebben hun ogen op de trommel.

**De twee an-streepjes** (`anstreepjes`, verhaal 6) zijn een klinkerteken van twee streken. Staat er een, dan gloeit het andere, en meldt het vlak `nog("streepje", 1)`. `Schrift.klank("raa", false, "anstreepjes")` is "ran", met de opname `stuk_ran`. In `woorden.json` staat `"klinker": "anstreepjes"` bij de letter waar ze op zitten (Raa in *sjoekran*, Baa in *marhaban*). De Alif erachter zegt niets: hij heeft geen eigen hokje, en wie erop tikt hoort alleen zijn naam. Laat het kind op *sjoekran* alleen de streepjes schrijven met `r.schrijf_bord("sjoekran", {"wie": ["er", "er", "teken", "er"], "streepje": ["", "", "gleuf", ""]})`. De eerste keer klinkt "r", "an", "ran" (`stuk_an`).

**Het vogeltje alleen** (`hamza`, verhaal 6) is op een bord een letter als elke andere: `{"wie": "hamza", "vorm": "los"}`, dus in `schrijf_bord` heeft het een plek in `wie`. Het heeft een klank (`klank_hamza`, het hikje) en een eigen hokje met een dun haakje, maar geen naam: vraagt iets om `naam_hamza`, dan maakt `Woorden.naam_van()` daar het hikje van. Roepen of nazeggen vraag je het dus nooit. Op de toeter komt het niet.

**Namen zonder haakje.** Ajn en het hikje schrijf je met een haakje, en dat kan niet in een bestandsnaam. Een woord heet dus `ma_a`, `oessj`, `samaa`, `djaa_a`, `daw`; *maa'* heet `maa_hamza` (`maa` is al *wat*), en *'ajn* heet `ajn_oog` (`ajn` is de letter, en `Opschrift` kent letters en woorden allebei). Is de naam anders dan het latijn, dan staat er `id` bij; `Woorden.id(w)` geeft hem altijd, dus gebruik nooit `w["latijn"]` als naam. Een stukje van Ajn eindigt op `_ajn` (`stuk_a_ajn`), dat van het hikje op `_hamza`, en dat van een dikke letter op `_dik`; `Schrift.stuk_van("ajn", "'a")` maakt die naam.

**De dikke letters van verhaal 7** heten `saad`, `taa_dik`, `dhaa_dik` en `daad`. ظ is klassiek de dikke broer van Dhaal en staat dus in het hokje als `dh`; in een Nederlandse zin heet hij *Zaa* (`{Zaa|naam_dhaa_dik}`). In een hokje staat een dikke letter met dezelfde letters als zijn dunne broer, alleen dik, en zijn opname is een andere: `stuk_sa` en `stuk_sa_dik`. Of iets in de ballon dik staat zegt `Woorden.dik("naam_saad")`; `r.klank()` doet dat zelf. Het oor legt de dunne broer altijd bij "lijkt erop": vraag dun en dik dus nooit vlak na elkaar, en laat het oor er nooit tussen kiezen.

**Jaa zonder lichtjes** (`jaa_kaal`, ى) is op een bord een letter als elke andere, achteraan (`eind`, of `los` na een letter die geen hand geeft, in *halwaa*). In `Staat` staat hij bij de tekens en niet bij `thuis`, net als de opgerolde Taa. Hij heeft geen eigen opnames: hij heet Jaa en zegt aa. `Woorden.naam_van()` maakt van `naam_jaa_kaal` en `klank_jaa_kaal` vanzelf `naam_jaa` en `klank_alif`. Op de toeter komt hij niet. **إ** in *ilaa* is gewoon Alif, met `"klinker": "istreepje"`; het kind leest hem alleen.

**Een leeswoord uit een groet** (*toesbihoena*) staat niet in de woordenbank: `UIT_EEN_GROET` in `spel.py` zegt uit welke groet van `GROETEN.md` het komt. ***'Alaa chajr*** is een woord van twee (`r.lees("alaa_chajr")`): op 360 breed komt het op lettermaat 58. In de haven hangt het op twee plankjes, en van dichtbij is het een bord.

**In welke volgorde iets goud wordt** (`grof.txt`, nagerekend in `gereedschap/woorden/arabisch_proef.py`, `ProefKiezen6`; op de borden van verhaal 7 maakt het nergens uit, `ProefKiezen7`): op *bahr* is Baa wakker voor de diepe Haa er staat; op *qaarib* zijn Raa en Baa niet allebei goud zolang Qaaf nog slaapt; op *sjoekran* is Sjien er voor Kaaf en Raa. Op de andere borden van verhaal 6 maakt het niet uit.

**De opgerolde Taa** heet `marboeta`, en wordt geschreven zoals elke letter: `r.schrijf("marboeta", "los", "pijlen")`. Het kind kent hem pas als hij in `Staat.tekens()` staat. Tot dan zegt niemand iets van twee lichtjes op Haa (`Schrijver.STIL`). Een Faa met twee lichtjes is Qaaf, een letter van later; los heeft die een andere romp, daarom staat dat apart (`TWEELINGEN`).

**Het kleine Alifje** (`alifje`, boven de Haa van *haadhaa*) is een teken zoals het a-streepje, maar het kind schrijft het nooit: zet geen `streepje` bij die letter in `schrijf_bord`, dan springt het mee.

**Het dubbel-teken** (`dubbel`) werkt zoals het vogeltje (`Schrift.EROP`): zit er een a-streepje op, dan schrijft het kind alleen het dubbel-teken en springt het streepje vanzelf mee. Op de toeter is `Schrift.klank("baa", false, "dubbel")` "bb", met de losse klank als opname: die laat je twee keer kort na elkaar horen.

**Hoe Haa gaat, en het rondje van Faa,** staat op een plek: `HAA_LOS`, `HAA_BEGIN` en `FAA_RONDJE` in `gereedschap/streken/streken.py`. Zet het om en draai het bestand.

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

**Een uitgave heeft een pakket voor het begin, een voor de rest van verhaal 1, en dan een per verhaal.** `index.pck` heeft wat het beginscherm en hoofdstukje 1 nodig hebben, en alle scripts die een ander script kan noemen. `straks.pck` heeft de rest van verhaal 1: de scripts, zinnen, plekken, dieren en geluiden van hoofdstukje 2 tot en met 5. `verhaal2.pck` heeft wat pas vanaf hoofdstukje 6 nodig is, `verhaal3.pck` wat pas vanaf 11 nodig is, `verhaal4.pck` wat pas vanaf 16 nodig is, `verhaal5.pck` wat pas vanaf 21 nodig is, `verhaal6.pck` wat pas vanaf 26 nodig is, en `verhaal7.pck` wat pas vanaf 31 nodig is. `gereedschap/spel/splits.py` verdeelt ze (bovenaan staat hoe hij kiest); bij een nieuw hoofdstukje hoef je niets te doen. Komt er een plek, een dier, een vel of een script bij dat alleen een later verhaal gebruikt, zet dat dan in `VERHALEN` in `splits.py`. Is er nog geen hoofdstukje 21, dan zit er niets van verhaal 5 in het spel, ook niet in een ander pakket: `splits.py` zegt wat hij wegliet.
- `web/straks.js` haalt de andere pakketten op zodra het beginscherm er staat, na elkaar, kijkt of de inhoud klopt, en bewaart ze voor spelen zonder internet. Lukt het niet, dan probeert het dat steeds opnieuw. Bij een nieuwe uitgave haalt `sw.js` alles op voor die ingaat, dus dan zijn ze er allemaal.
- `Hoofd.is_er(2)` is ook waar als hoofdstukje 2 nog onderweg is. `Hoofd.speel(2)` wacht er dan op: het doek gaat dicht, en de pagina hangt haar wachtvel met het spelletje ervoor. Komt er twintig tellen niets bij, of lukt het drie keer niet, dan staat het kind weer voor de deur en zegt Stip "Die komt later."
- In de editor en in de proeven is er maar een pakket. Of hoofdstukje 1 echt zonder de andere kan zie je met `speel.mjs --adres "straks=nee" --verder`, of verhaal 1 zonder verhaal 2 kan met `--adres "verhaal2=nee"`, verhaal 2 zonder verhaal 3 met `--adres "verhaal3=nee"`, verhaal 3 zonder verhaal 4 met `--adres "verhaal4=nee"`, verhaal 4 zonder verhaal 5 met `--adres "verhaal5=nee"`, verhaal 5 zonder verhaal 6 met `--adres "verhaal6=nee"`, en verhaal 6 zonder verhaal 7 met `--adres "verhaal7=nee"`.
- Een nagemaakt hoofdstukje 16 (`tests/nep/hoofdstuk16.gd`) speelde de strandpoort al van begin tot eind voor het echte er was, en laat zien hoe elke aanroep eruitziet. Nu het echte er staat bouwt dit het echte: `gereedschap/spel/nepbouw.sh tmp/uit-nep16 16`, en dan `speel.mjs tmp/uit-nep16 --hoofdstuk 16`.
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

**De nacht van verhaal 5** (hoofdstukje 25), in het vel `dingen5`. Verhaal 1 tot en met 4 merken er niets van: de punten staan in `kade.json` onder `nacht5`, en `Kadenacht5.zet` legt ze in een kopie van `r.kade`.
```
const Kadenacht5 := preload("res://plekken/kade/kadenacht5.gd")
await r.begin("kade", {"avond": true, "staplek": "speler5"})
Kadenacht5.zet(r, thuis)                  in de functie van de plek, elke keer: de tafel, de lijn met vijf lantaarntjes, de muur die het water in loopt, zestien lantaarns in de haven, vier die nog zoeken
                                          (chaa djiem dhaal faa), acht puntjes, een slapende meeuw, en een lichtje laag in de toren. De sloep is er deze nacht niet
r.opschrift("vlag", "chajr", "alles")     het vlaggetje in het grootste brood (vlag5, #licht)      r.opschrift("stad", "manaara", [0, 1, 2, 3])      het grote bord, zoals altijd
Kadenacht5.blad(r, "kopjes")              Baba zet het blad neer; "bord" = omgedraaid, letters op borden.blad; "licht"; "" = weg
Kadenacht5.pakje(r)   potten(r)           het pakje met zijn lege bordje (letters op borden.pakje; pakje(r, "open") laat het belletje zien) en drie potten verf: verfpot5_rood, _geel, _blauw. potten(r, false) = weg
Kadenacht5.lantaarns(r)                   een lantaarn bij Rana en een bij Nabil; de derde brandt al in de toren. Waar ze hangen: r.kade["voor_wie"]
Kadenacht5.luidt(r)                       in de functie van de plek, na zet(r): het belletje aan de stok. Kort = een lantaarntje wipt, lang = een golf. Staat het pakje er, dan hangt het er niet; daarna opnieuw
Kadenacht5.wip(r, 2)   golf(r)            een lantaarntje, of de hele lijn      await Kadenacht5.lampjes(r, false)      ze gaan uit, en de tafel is leeg
await Kadenacht5.naam_van_de_stad(r)      het goud loopt van het bord over alle daken tot op de berg (stadgoud.gd). Moet er iets gezegd worden terwijl het er ligt: var s = await Stadgoud.open(r), await s.goud(), await s.dicht()
await Kadenacht5.draait_bij(r, "chaa")   await Kadenacht5.vaart_binnen(r, "chaa")   await Kadenacht5.gaat_aan(r, "chaa")      zoals op het dak; de letter gaat aan op de muur en boven de poort
await Torenpoot.speel(r)                  het pakje komt aan bij de toren: het raam van dichtbij, en een poot die het naar binnen trekt (torenpoot.gd; de muur is die van dak/torenraam.gd)
dana5#bal0 tot #bal5, #pak0.. en #ver0..      platen, geen ding: Dana springt van rechts naar links met de gouden bal of het pakje op haar neus; ver = verder weg. _dana() in hoofdstuk25.gd speelt ze af
r.beeld("zakken5", "zakken5")             drie zakken meel; zakken5#slaapt0 en #slaapt1: jij en Stip ertussen (zet jullie dieren dan op visible = false)
await Kadenacht5.ramen(r)                 na r.zoom("toren"): een voor een gloeien de vijf ramen op      Kadenacht5.slot(r)      het laatste beeld: een tree lager, en de zesde deur glimt (zeemuur5#glim)
```
- **Wie waar staat:** `speler5 maatje5 baba5` bij de tafel, `speler5_bord maatje5_bord nabil5_bord` (met `nabil@lantaarn`) bij het grote bord, `bakker5` en `baba5_tafel` erachter, `bakker5_pakje`, met Baba op `baba5`, zolang het pakje er staat (erachter zie je ze niet), `speler5_pot maatje5_pot` als de potten er staan, en `rana5 nabil5` bij hun lantaarn, met jullie ertussen op `speler5_wie maatje5_wie`. `poort5` = in de poort: daar komen Baba en Nabil vandaan. Liggen de zakken meel er, dan `speler5_zak maatje5_zak baba5_zak`. Niemand staat lager dan rij 262: op een tablet ligt daar de balk.
- **De haven, van rechts naar links: Dhaal, Chaa, Djiem, Faa** (`PLAATS`), en zo ook op de muur. In de volgorde van het verhaal zou Chaa vlak voor Dhaal liggen zolang Djiem nog zoekt.
- **Het goud** zijn twee platen van 270 bij 360 die precies op elkaar passen; de shader laat de gouden zien waar het licht al was. Op een kleine telefoon en op een tablet klimt het beeld mee, want daar passen het bord en de berg niet samen in beeld.
- **Alles in `dingen5` is al nachtkleurig getekend** (`_nacht` in `gereedschap/kunst/plekken/kade/nacht5.gd`), met het warme licht van de lampen erin. Het hoort dus alleen bij `"avond": true`.

**De nacht van verhaal 6** (hoofdstukje 30), in het vel `dingen6`, op dezelfde manier: `nacht6` in `kade.json`, en `Kadenacht6.zet6`. Het script erft van `kadenacht5.gd`; de muur in het water en het lichtje in de toren zijn die van verhaal 5.
```
const Kadenacht6 := preload("res://plekken/kade/kadenacht6.gd")
await r.begin("kade", {"avond": true, "staplek": "speler6"})
Kadenacht6.zet6(r, thuis)                 in de functie van de plek, elke keer: twee masten met de lege plank eraan, de lijst van Nabil met zijn lantaarntje en pen, de mand schelpen, twintig lantaarns in de haven, vier
                                          bootjes die nog zoeken (qaaf ajn ghajn haa_dik), vier puntjes tegen de einder, en een lichtje in het onderste raam van de toren
r.zet("nabil", "kade/nabil_kruk", {"houding": "zit"})      r.opschrift("lijst", "djaa_a")      Kadenacht6.lijst(r, "licht")      "" = weg
await Kadenacht6.draait_bij6(r, "ajn")   await Kadenacht6.vaart_binnen6(r, "ajn")   await Kadenacht6.gaat_aan(r, "ajn")      de diepe Haa komt in een wolkje adem, Ghajn spuit een straaltje, Ajn knipoogt met zijn lantaarn
Kadenacht6.potten6(r)                     drie potten verf (verfpot6_rood, _geel, _blauw), en de lijst gaat weg; potten6(r, false) haalt ze weer weg
await Kadenacht6.zakt(r)   await Kadenacht6.hijst(r)      de plank komt aan zijn kettingen omlaag, en gaat weer omhoog. Het bord van het kind komt daarna op borden.plank
await Kadenacht6.plank_aan(r, "geel")     hij geeft licht, in de kleur van het kind, en de laatste vier puntjes komen een stukje dichterbij      Kadenacht6.slot6(r)      de haven, en het bord erboven
```
- **Kijk naar de haven als het kind op de plank moet tikken:** `r.zoom("haven")`. Op een lage tablet (480 bij 640) schuift het toneel zo ver omhoog voor wie er op de kade staat, dat de plank anders half buiten beeld valt. `plank_aan` en `slot6` doen het zelf.
- **De mand** heet `schelpenmand`: een tik is `r.grapjes["schelpenmand"] = r.schelpen_vrij`. Wacht het verhaal op een pot verf, dan is `tik:verfpot6_rood` dat.
- **Wie waar staat:** `speler6 maatje6`, `baba6`, en als de potten er staan (en als de plank omhooggaat: dan staan ze ook op een tablet in beeld) `speler6_pot maatje6_pot baba6_potten`. Baba komt binnen op `poort6`, en het hondje slaapt op `hond6`: `r.zet("hond", "kade/hond6", {"plaat": "hondje", "houding": "slaapt"})`. Het laatste beeld, met de toren van dichtbij, speelt op de plek `zee` (`Zee.zakt`).

**De laatste nacht, die van verhaal 7** (hoofdstukje 35, stap 5 en 8), in het vel `dingen7`, op dezelfde manier: `nacht7` in `kade.json`, en `Kadenacht7.zet7`. Het script erft van `kadenacht6.gd`.
```
const Kadenacht7 := preload("res://plekken/kade/kadenacht7.gd")
await r.begin("kade", {"avond": true, "staplek": "speler7"})
Kadenacht7.zet7(r)                        in de functie van de plek, elke keer: slingers, vlaggetjes en zes lampionnen, achtentwintig bootjes met elk hun letter, de trommel op zijn krukje, een kist vol slingers,
                                          licht op de lege muur met de schaduwen van jou en Stip, de lamp die over het water draait, en in de toren de wachter (boven) en twee aan de thee (het zomerraam)
await Kadenacht7.tok(r)                   de trommel: de lampionnen wippen, en de kleine schaduwen op de muur gaan dansen      Kadenacht7.muur(r, "stil")   "danst"   "" = donker
var d := await Kadenacht7.Schaduwdans.open(r)      de muur van dichtbij; iedereen staat nog stil. open(r, true) = ook Baba staat er, op de rug gezien
await r.tik("trommel7")                   een tik waar dan ook is een tok, en voor het verhaal een tik op `trommel7`. Zonder kind: d.tok()
await d.dans(14.0)                        zoveel tellen dansen, op het liedje van de stad; trommelt het kind, dan duurt het wat langer      await d.dicht()
await Kadenacht7.zwaait(r)                na r.zoom("toren"): de wachter zwaait, heel langzaam      r.zoom("zomerraam")   r.zoom("haven")   r.zoom("muur")
Kadenacht7.slot7(r)                       het laatste beeld: niemand meer op de kade, de bootjes liggen stil, en de lamp draait
```
- **Zomaar spelen zit er al aan:** een tik op `trommel7` is een tok, op `muurlicht7` begint de dans (`Schaduwdans.vrij`: tot het vinkje, of tien tellen niets), op `vloot7` zingen de bootjes het hele liedje, en op `toren7` zwaait de wachter.
- **Iedereen is erbij, en het blijft rustig:** op de muur trekken twee rijen van samen veertien schaduwen langs jou en Stip (`GROOT` en `KLEIN`). Van dichtbij zie je alleen jou en Stip, en hoogstens Baba. De wachter danst niet mee: die draait aan het wiel.
- **De muur moet leeg zijn:** het bord van de stad hangt er deze nacht niet, en de sloep, de kruk en de pet zijn weg. Zet er geen `r.opschrift("stad", ...)` op.
- **De bootjes liggen in de volgorde van het alfabet,** van rechts naar links en van ver weg naar dichtbij. Hun lantaarn hangt laag: boven een letter zou hij een lichtje zijn. Verschuif je er een, dan leest `test_nacht_7_kade.gd` ze na.
- **De maat:** `Schaduwdans.TEL` en `TEL` in `gereedschap/geluid/kadenacht7.py` zijn hetzelfde getal. `feest` is een laag (`Geluid.lus("feest")`), en houdt vanzelf op als de dans weggaat.
- **Wie waar staat:** `speler7 maatje7 baba7` bij de trommel; `speler7_thuis maatje7_thuis baba7_thuis` waar jullie van de walvis stappen.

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

**De warme nacht van verhaal 4** (hoofdstukje 20), in het vel `dingen4`:
```
const Werknacht4 := preload("res://plekken/werkplaats/werknacht4.gd")
Werknacht4.zet(r)                         zoals Bed.nacht, met het raam wijd open, jouw bord boven je bed, en twee borden die bijna licht geven. Daarna pas:
r.opschrift("rivier", "nahr", [...])      r.opschrift("winkel", "doekkaan", [...], [1])      op rivierbord en winkelbord. Een tik telt op het hele bord, met zijn lijst
Werknacht4.wakker(r, "rivier")            het geeft licht      dichtbij: r.zoom("rivier"), r.zoom("winkel")      Baba staat op baba_wand, met "plaat": "baba@kussens" (zo loopt en praat hij ook)
```
Het bord van de rivier staat die nacht op de ezel: jouw bord hangt sinds verhaal 3 op haar plek. Daar is ze groter, en dat moet ook: het kind ziet er een rondje boven en een onder. Hang op `wand_7` en `wand_8` dan geen andere letters. De twee borden staan in `borden_4` en niet in `borden`, want verhaal 1 en 3 lopen alle borden af.

**De laatste nacht, die van verhaal 7** (hoofdstukje 35, stap 6 tot en met 8), in het vel `dingen7`:
```
const Werknacht7 := preload("res://plekken/werkplaats/werknacht7.gd")
Werknacht7.zet7(r)                        zoals Bed.nacht, met het raam zonder luiken en de haven erachter, het lege bord (`naambord`) onder jouw arnab, en het achtste bord (`misbaahbord`) dat bijna licht geeft.
                                          De letters boven je bed, zoals altijd: r.eigen_bord("deur", "bed"). De ezel is opgeruimd: daar hangt nu jouw bord
await Werknacht7.leeuw(r)                 zijn kop komt van onderen in het raam, en past er precies in; hij praat als `leeuw`      await Werknacht7.leeuw_weg(r)      hij knikt, en zakt weg
Werknacht7.potten7(r)                     verfpot_1 (rood), _2 (geel), _3 (blauw)      jullie: `bed` en `bed_maatje`      Baba: `baba7`
await r.eigen_naam({"kleur": Werknacht7.kleur(pot), "zinnen": [...]})      en dan Werknacht7.hangt(r): het bord geeft licht, met de naam erop. Ook als er niets op staat. Een tik erop = verder schrijven
Werknacht7.misbaah(r)                     het achtste bord is wakker, met zijn klinkertekens (borden.misbaah)
var h := await Werknacht7.Havenraam.open(r)      het raam van dichtbij, zoals je het uit je bed ziet: de toren, de bootjes, en drie plankjes aan een touw, nog donker
await h.lamp_langs()                      de lamp glijdt langs, en ze lichten een voor een op: toesbihoena, 'alaa, chajr
await r.tik("raam")                       elke tik in het raam telt      h.wijs(0)      dit plankje wipt even op, voor r.lees("toesbihoena", true) en r.lees("alaa_chajr")
await h.zegt_na()                         er gaat een golfje door de bootjes: de haven zegt het na      await h.dicht()      in de kamer blijven de drie plankjes aan
```
- **Je eigen naam** hangt op 62 bij 26 kunstpixels (op een telefoon ruim 80 breed), en het spel zegt er niets over. `r.zoom("naam")`, `r.zoom("misbaah")` en `r.zoom("raam")` kijken van dichtbij.
- **De leeuw** hangt in een `Kijkgat` zo groot als het glas (`raam7` in `werkplaats.json`): zonder dat gat is zijn kop groter dan het raam.
- **In de kamer zijn de plankjes te klein om te lezen;** daarom gaat het lezen in het raam van dichtbij. De bootjes daar komen uit het vel van de kade.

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
- **De warme nacht van verhaal 4** (hoofdstukje 20), in het vel `dingen4`:
```
const Daknacht4 := preload("res://plekken/dak/daknacht4.gd")
var stad := Daknacht4.zet4(r, thuis)      twaalf lantaarns in de haven, twaalf puntjes, vier bootjes die zoeken (sjien zaaj thaa haa), de matrasjes (`bedden`), en licht halverwege de toren
await Daknacht4.draait_bij4(r, "sjien")   await Daknacht4.vaart_binnen4(r, "sjien")   await stad.gaat_aan("sjien")
Daknacht4.zoekt(r)                        het lichtje gaat heen en weer (toren#half_zoekt); met false staat het stil
await Daknacht4.hang_op(r)                het grote bord (`hierbord`) aan de hut van Rana. De letters: op borden.hier, dat zet4 erbij zet
Daknacht4.gaat_aan(r, "geel")             het geeft licht in de kleur van het kind (rood geel blauw), tot ver over de daken (`hierglans`)
const Torenzwaai := preload("res://plekken/dak/torenzwaai.gd")
var t := await Torenzwaai.ga(r)           van dichtbij      await t.raam_open()      await t.leest()      await t.zwaait() (hij gaat door tot t.stil())      await t.raam_dicht()      await t.dicht()
const Dakrand := preload("res://plekken/dak/dakrand.gd")
var rand := await Dakrand.op(r, t, ["speler", "maatje"], 4020)      onderaan komt de rand van jullie dak voor de toren, met jou en Stip op de rug gezien: zo zwaai je naar hem terwijl hij zwaait
await rand.weg()                          en daarna staan jullie weer gewoon op het dak. Wie er verder op het dak is zie je zolang niet
var last := Dakrand.Last.maak(r, baba, "hier", r.kade["borden"]["hier"], Vector2(0, -62))      Baba draagt het bord dat het kind schilderde boven zijn kop, waar hij ook loopt; await last.naar(punt, 0.5)
Daknacht4.slot4(r)                        het lichtje een raam lager, en bij de bakker een luik op een kier met een wolkje meel (`bakkerdeur`)
r.beeld("toeter", "ranabriefje")          op de plek van de toeter staat een briefje van Rana met twee kersen; haal ook `leitje` weg
```
  Op een lage tablet is de bovenkant van het dak niet te zien, en daar zit het raam in de toren van dichtbij. Het zakt daarom mee (`omlaag` in `torenraam.gd`), ook dat van hoofdstukje 15. Dichtbij: `zoom.toren_4` (Stip staat er dan helemaal op, of helemaal niet), `zoom.toren_slaap` en `zoom.bakker` (en nu slapen jullie op de matrasjes). Baba in het luik: `_in_het_luik` en `_op_de_treden` in `verhaal/hoofdstuk20.gd`; hij staat dan met een `hoogte` onder nul in een vlak dat bij rij 286 ophoudt.
  Slapen: `w.dier("speler").zet_neer(w.staplek("speler_bed"))` met houding `slaapt`, en Stip op `maatje_bed`. Baba bij het bord: `baba_bord`, en halverwege terug `baba_half`. Achter het grote bord liggen de bootjes van Thaa en Haa: hangt het er, dan zijn hun zeilen weg. Voor wie het bord is staat nergens in de plek: is het toch voor Rana, laat dan alleen `Torenzwaai` weg.
- **Geen staplek op het dak lager dan rij 302:** een tablet schuift het hele dak op tot wie het laagst staat er net op past, ook in verhaal 1.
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

**De avond van verhaal 6** (hoofdstukje 30). Het beeld is `avond.png`; wat er los bij komt zit in `dingen6`, en de punten staan in `plein.json` onder `avond6`. Overdag verandert er geen beeldpunt.
```
const Pleinavond := preload("res://plekken/plein/pleinavond.gd")
await r.begin("plein", {"avond": true, "staplek": "speler6"})
Pleinavond.zet(r)                         in de functie van de plek, elke keer: licht achter de ramen, een warme streep uit het luik, en de fontein droog (of zoals hij al was)
r.zet("baba", "plein/baba6", {"houding": "zit"})      Pleinavond.ketel(r)      ketel(r, true) = vol. Hij zit op de rand van de fontein
await Pleinavond.gorgelt(r)               de pijp trilt, en er komt een druppel uit: voor een tik op de fontein, r.grapjes["fontein"] = Pleinavond.gorgelt.bind(r)
await Pleinavond.kurk(r)                  plop, de kurk vliegt eruit en stuitert weg      Pleinavond.stroomt(r)      het water loopt weer, haar bord gaat aan, en elke druppel geeft licht
r.kade["straal"]                          {van, bak, hoog}: waar de hoge straal uit komt, voor r.straal(...) (kern/regie/straal.gd)
await Pleinavond.ramen_open(r)            het raam, het luik en de deur gaan open, en overal voelt er een poot      Pleinavond.ramen_dicht(r)
await Pleinavond.chaira(r)                een tik op het luik: ze steekt haar kop naar buiten, met meel op haar snavel, en zwaait
```
De letters op haar bord zet het hoofdstukje: `r.opschrift("fontein", "maa_hamza", [0, 1])`.

**Hoofdstukje 30** (`verhaal/hoofdstuk30.gd`) laat twee dingen achter voor verhaal 7: het eigen bord `welkom` (`EigenBord.is_er("welkom")`, *marhaban*, in de kleur van het kind), en het briefje met twee letters wakker (`briefje_hamza` en `tas/briefje_hamza`, vel `spul19`). Vanaf hoofdstukje 31 staat dat vanzelf in de tas (`Paneel.plaat_van`). Waar het water van de straal neerkomt staat in `NAT`. In een browser: `gereedschap/spel/nepbouw.sh tmp/uit-h30 30`, en dan `speel.mjs tmp/uit-h30 --hoofdstuk 30`.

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

### De strandpoort (`plekken/strandpoort/`)
De plek van hoofdstukje 16 (verhaal 4, hoofdstukje 1): een hete ochtend, recht van voren getekend. In het midden de gele poort met haar bord erop, rechts Baba achter zijn tafeltje, links een streepje schaduw waar Nabil net in past. Zoals hij in `plek.json` staat is de poort dicht. Uitgang: `strand`, door de poort.

```
r.zet("baba", "strandpoort/baba", {"houding": "zit"})      altijd zit: staand zit zijn gezicht achter de theepot
r.zet("nabil", "strandpoort/nabil")                        in de schaduw, met zijn slurf in de zon. Voor de poort: nabil_poort; als ze open is: nabil_open
await Strandpoort.druppels(r)        de lepel komt uit de emmer en giet, en drie druppels dansen boven de hete pan
Strandpoort.kookt(r)                 de rest van het water erbij
Strandpoort.til_op(r)   zet_neer(r)  Baba tilt zijn theepot op en zet hem weer neer; de letters op het bordje zijn zolang weg
await Strandpoort.schenk(r)          Baba tilt de theepot hoog op: een glas naast de pot, en dat van jou op het krukje (glas). De letters op het bordje zijn zolang weg
await Strandpoort.open(r, f)         de poort zwaait open, overal zon, en drie parasols klappen open. f() gebeurt als ze net open is
await Strandpoort.zucht(r)           de parasols wiebelen van de zucht uit het hutje
Strandpoort.is_open(r) -> bool
r.zet("nabil", "strandpoort/nabil_open", {"plaat": "nabil@parasol"}); r.beeld("parasol", "parasol#weg")      de parasol op zijn pet. Hij praat, loopt, wuift en juicht zo
```

`druppels.gd` (`DruppelLicht`) laat druppels een voor een vallen, naar een punt in kunstpixels: `var d := DruppelLicht.hang(r.wereld.toneel())`, `d.val(punt, land)`, `d.blijf(punt)` (daar blijft hij als lichtje hangen) en `d.wip_weg()`. Zo wordt Sien Sjien (`_lichtjes_erbij` in `verhaal/hoofdstuk16.gd`), en zo gaat ook de pan bij een tik. Voor Taa en Raa in 17 en 18 gaat het net zo.

| ding | hoe het erbij kan staan |
|---|---|
| `strandpoort` | `#dicht` (er schijnt licht door de kieren) · `#rammel0 #rammel1` · `#kier #half #open`: dan zie je het strand, met het hutje van de beer (`hutje`) |
| `poortbord` | leeg hout, ook `#licht`. Letters op `borden.poort` |
| `zonlicht` | eerst niets; `#0` als de poort open is: stralen over de muur en de grond, achter wie er staat |
| `steelpan` `vuurtje` | de pan van de markt, de letter Sien: `#leeg` (gloeiend heet) · `#sis` met lus · `#dans` met lus (drie druppels dansen) · `#druppels` (ze hangen stil) · `#vol` · `#kookt` met lus |
| `theepot` | met haar bordje en het glas ernaast, samen een ding: `#leeg` · `#wip` (het deksel) · `#op` · `#schenkt` met lus · `#vol` (het glas). Letters op `borden.theepot` |
| `glas` | eerst niets: jouw glas, op een krukje vooraan. `#vol` met lus (het dampt) · `#leeg` |
| `emmer` `lepel` | gewoon · `#golf` · `#zonder` (de lepel is eruit) · `#zonder_golf`. De lepel zelf is eerst niets: `valt.lepel` |
| `parasol` | gewoon · `#draait0` tot `3` · `#weg` (alleen de paal) |
| `moenier` | `#zit` (zo begint het: zijn staart ligt achter de rand) · `#zit_kauwt` met lus · `#0`: zijn staart hangt over de rand, en dan is hij Miem · `#kauwt` met lus · `#kijkt` |
| `strandparasol_0` tot `2` | boven de muur: `#dicht #half #open #wiebel0 #wiebel1` |
| `schaduw` | het streepje schaduw. Het ligt over Nabil heen: loopt hij eruit, dan staat hij vanzelf in de zon |
| `toren` | zoals op de markt, met het schildpadje een raam lager |

- **Een tik telt op wat je ziet.** De pan staat half voor de poort en de theepot half voor Baba. Hun tikvlakken liggen daarom een stukje over elkaar, en de plaat zelf beslist. `test_wat_stip_noemt` tikt op elk stukje van alles wat Stip noemt: de steel, de damp, het vuurtje, de lepel, het bordje. Een nieuw beeldje dat groter is dan zijn `vlak` valt daar door de mand.
- **De druppels hangen waar de lichtjes van Sjien komen** (`steelpan.lichtjes`): boven de want over de steel, want daar zitten de tandjes. `pan.gd` leest ze uit `letters.json`. Verandert Sjien daar, bak dan opnieuw en zet de drie punten gelijk. Laat ze weghalen (`steelpan#leeg`) voor de letter met zijn eigen lichtjes verschijnt, anders telt een kind er zes.
- **Het bordje op de theepot is zo hoog als het kan:** lager, en de drie lichtjes van Sjien lopen in elkaar.
- **Sien en Miem:** `r.verschijn("sien", "steelpan")` en `r.verschijn("miem", "moenier")`; zet Moenier eerst op `#0`.
- **Van dichtbij:** `zoom.bord|poort|moenier|steelpan|theepot|nabil`. Van licht (vel `licht6`): `thee grotezon`; de tweede is zo groot dat ze half achter het bord blijft (`HALF` in `ui/bord.gd`).

### Het strand (`plekken/strand/`)
De plek van hoofdstukje 19 (verhaal 4, hoofdstukje 4): laat in de middag, recht van voren getekend, achter de poort van de strandpoort. Links twee kleedhokjes, in het midden de hut van handdoeken, rechts de waslijn en het bord van de hut, en erachter overal zee. Uitgangen: `winkeltje`, `strandpoort` en `beerhut`, alle drie op dezelfde plaats: een hoofdstukje kent er steeds maar een.

```
r.zet_bootje("sjien", "parasol", 0, false)   r.zet_bootje("zaaj", "wasmand", 1, false)      ze wachten op zee; 0 komt links van de hut te liggen, 1 rechts. Lading in bootjes9
Strand.klapt_open(r, b)              de parasol op dat bootje
await Strand.was_vliegt(r, b)        de mand wipt om (wasmand_leeg), en alles vliegt aan de lijn
Strand.puft(r)   Strand.ogen(r)      warme lucht uit de hut; twee ogen in het donker (met false erachter weer gewoon)
r.verschijn("haa", Strand.HAA)       de ingang is de letter. Kiest de eigenaar een ander ding: alleen die naam, en een rijtje als `hut` in strand.json
await Strand.hut_valt(r, f)          de hut valt om. f() als ze begint te zakken: laat Rana dan springen (r.zet("rana", "strand/rana_hut"))      await Strand.hut_wiebelt(r)      ze zit er weer onder
await Strand.omkleden(r)             badpak en zwembroek van de lijn, klap, klap, en je ziet poten onder de deurtjes
await Strand.deurtje(r, "hij")       "hij" = het blauwe (Baba), "zij" = het gele (Rana). r.zet("baba", "strand/baba_hokje", {"plaat": "baba@zwem"})
await Strand.draai(r, func(): r.opschrift("hokjes", "hoewa_hirr", ...))      het bord draait om; de letters zijn zolang weg
await Strand.dana(r)   Strand.spetter(r)      ze springt tussen Baba (baba_zee) en Rana (rana_zee) in; druppels bij zijn teen
Strand.lichtje(r)                    het lichtje in de toren. De avond zelf: Avondzon.zet(r.wereld, 0.7)
```

| ding | hoe het erbij kan staan |
|---|---|
| `hokje_hij` `hokje_zij` | `#dicht` · `#poten` met lus · `#rammel` · `#kier #half #open` |
| `hokjesbord` | leeg hout, ook `#licht` · `#draai1` tot `3`. Letters op `borden.hokjes` |
| `hut` | `#0` · `#puf` met lus · `#ogen #ogen_dicht` · `#valt0 #valt1 #om` · `#om_wiebel0 #om_wiebel1` |
| `hutbord` `wasbord` | leeg hout, ook `#licht`. Letters op `borden.hut` en `borden.waslijn` |
| `waslijn` | `#leeg` · `#vol` met lus · `#zonder` met lus: het badpak en de zwembroek zijn eraf |
| `toren` | `#schildpad` (flauw licht) · `#licht` · `#0 #duikt` |
| `krab` | `#rust` · `#op1 #op2`: hij trekt zijn handdoekje op |
| `dana` | `#0` tot `5`, vlak voor Baba. Er is eerst niets te zien. Bij een tik op de zee (grapje `zee`) springt `dana_ver` |

- **De borden van de hokjes hangen boven de deurtjes,** en niet erop: anders was het woord weg op het moment dat het deurtje openvliegt.
- **De zee is pas vrij als de hut om ligt.** `baba_zee` en `rana_zee` liggen erachter; je loopt er tussen de hokjes en de hut heen.
- **Een tik telt op wat je ziet.** Tussen twee vlakken zit nergens een spleet: `test_wat_stip_noemt` tikt op elk stukje van de hut, de hokjes met hun poten, de waslijn en de borden, op vier maten.
- **Dieren:** `baba@zwem` (ook `dicht`: zijn ogen dicht, en `teen`: een teen vooruit), `baba@nat`, `rana@zwem`. Van licht (vel `licht9`): `kleren hand hij zij kater`, en `golfje` voor de nacht erna. Zayn zit op de rand van de wasmand en vaart mee: `Strand.zayn(r, bootje)`.
- **`zoom.hut` laat ook Haa zien** die erboven zweeft: `test_h19_beeld` kijkt dat na op vier maten.
- **Van dichtbij:** `zoom.zee|waslijn|hut|hutbord|hokjesbord|hokjes|hokje_hij|hokje_zij|toren|teen`.
- **Hoofdstukje 19** (`verhaal/hoofdstuk19.gd`): het winkeltje is er ook open, met alles van hoofdstukje 18 wakker en de knikkerbaan om mee te spelen (`_winkeltje`). Voor een proef halverwege: `H19Stand.na("rana")` geeft wat er bewaard is als dat stuk net af is (`tests/h19_stand.gd`).

### Het winkeltje (`plekken/winkeltje/`)
De plek van hoofdstukje 18 (verhaal 4, hoofdstukje 3), recht van voren getekend, in de schaduw van een doek. Over de hele breedte de toonbank, met de wasbeer erachter. Erop: de emmer met sop, de ijskar, de toeter en de knikkerbaan. Erachter vijf potten op een plank, het bord van het winkeltje, en een raam. Uitgang: `strand`, door dat raam: een tik erop, en het kind loopt naar buiten.

```
r.zet("wasbeer", "winkeltje/wasbeer")                      achter de toonbank
r.zet("beer", "winkeltje/beer", {"plaat": "beer@kruk"})    half op een kruk. Na tweede_kruk(): beer_twee, met plaat beer@krukken
var bij := Winkeltje.zayn(r)                               Zayn hangt boven de goot, waar het lichtje van Zaaj komt. Op het lichtje: Winkeltje.zayn(r, true)
await Winkeltje.rolt_eraf(r)       de knikker rolt door de goot van Raa, en in de pan: tok
Winkeltje.gaatje(r)                nu zit er een gaatje boven de goot: Zaaj
await Winkeltje.rolt_erin(r)       hij wipt omhoog, en blijft in het gaatje liggen. Zo vaak als het kind wil. Winkeltje.knikker_terug(r): hij ligt weer bovenaan
await Winkeltje.twintig(r)         twintig kleine ijsjes, het laatste op jouw hoofd (sta dan op `speler`). Nog een keer: er komt er op elk een bij. Winkeltje.ruim_ijsjes_op(r)
await Winkeltje.groot_ijs(r)       het deksel gaat open, en het grote ijs komt omhoog; dan staat het voor de toonbank, naast jou. Winkeltje.lik(r): er is een hap uit
await Winkeltje.tweede_kruk(r)     er schuift een tweede kruk naast de eerste
await Winkeltje.potten_naar_voren(r)      waar het kind uit kiest staat voor op de toonbank, voor de ijskar. Winkeltje.potten_terug(r)
await Winkeltje.vrucht(r, "kers")  een kers (of "olijf") rolt over de toonbank tot voor de wasbeer. Daar blinkt hij
await Winkeltje.zeepbel(r)         uit de emmer, met het strand erin. Plop
```

| ding | hoe het erbij kan staan |
|---|---|
| `winkelbord` `ijskarbord` | leeg hout, ook `#licht`. Letters op `borden.winkel` en `borden.ijskar` |
| `ijskar` | `#dicht` · `#kier` met lus (er komt kou uit) · `#open` met lus |
| `pot_kersen` `pot_olijven` `pot_suiker` | met een leeg bordje, letters op `borden.kersen`, `.olijven` en `.suiker` · `#op`: het deksel wipt |
| `pot_banaan` `pot_amandel` | met een plaatje · `#op`. Vooraan heten ze `voor_banaan` en `voor_amandel` (eerst niets); daar staan Miem en Laam erop |
| `knikkerbaan` | met de goot van Raa · `#gat`: Zaaj · `#glad`: leeg, voor als hij van het kind is |
| `knikker` `knikkerpan` | bovenaan de goot · `#rolt0` tot `3` · `#erin`. De pan ook `#in` |
| `zaynbord` | eerst niets: een bordje op de plank, naast Zayn. Letters op `borden.zayn` |
| `toeter` | als op het dak: `#0 #stoot0 #stoot1` |
| `emmer` `zeepbel` | gewoon, `#golf` · eerst niets, `#0`, `#plop` |
| `kruk` `kruk2` `krukken` | die met het bordje, letters op `borden.kruk` · de tweede, eerst niets · die tegen de toonbank staan: `#twee #een` |
| `leitje` | eerst niets: `#nat` (het druipt), of gewoon. Letters op `borden.leitje` |
| `grootijs` | eerst niets · `#komt0` tot `2` (uit de kar) · `#staat #gelikt #gelikt2 #leeg` |
| `jouwijs` | eerst niets: `#banaan #amandel #leeg`, op een krukje naast jou |
| `ijsje_0` tot `19` | eerst niets: `ijsje#0` tot `3`, en `ijsje#0_dubbel` |
| `rolt` | eerst niets: `#kers0` tot `3`, `#kers_schoon`, en zo ook `olijf` |

- **De smaken staan op een plaats:** `Winkeltje.SMAKEN`. Alleen bananen? Haal `"amandel"` eruit, en alleen die pot komt naar voren. De amandelpot op de plank kan dan blijven staan, of weg met `r.beeld("pot_amandel", "niets")`.
- **De goot is Raa.** `baan.gd` leest de streek en het lichtje uit `letters.json`. Verandert Raa of Zaaj daar, bak dan opnieuw, en zet `knikkerbaan` en `valt.eraf` en `valt.erin` in `winkeltje.json` gelijk: de proef zegt welke stap ernaast ligt.
- **`"heel": true` op elk bord:** op een bordje van deze maat viel de bovenste rij van een oe-krul eraf, en dan leek hij open. Een nieuw klein bord krijgt dit ook (`ui/opschrift.gd`). De borden van verhaal 1 tot en met 3 hebben het niet: die blijven zoals ze online staan.
- **Letters op een bord liggen boven alles,** ook boven wat ervoor staat. `groot_ijs()` en `potten_naar_voren()` halen ze daarom zolang weg. Zet een hoofdstukje zelf iets voor een bord, doe dat dan ook.
- **De kruk staat voor de beer,** dus zijn bordje blijft leesbaar. Stip zit op de kruk op `stip_kruk`.
- **Op een tablet valt de bovenste rand van het winkelbord en van het raam uit beeld.** De letters zie je er wel helemaal; `zoom.bord` en `zoom.raam` laten alles zien.
- **Van dichtbij:** `zoom.bord|ijskar|kruk|knikkerbaan|toeter|potten|voor|raam|leitje|grootijs`. Van licht (vel `licht8`): `bolletjes grootijs beer bananen amandelen kersen olijven suiker kraampje`.
- **Wat hoofdstukje 18 er zelf bij doet** (`verhaal/hoofdstuk18.gd`): Zayn en de letters op de potten zijn geen dingen van de plek, dus een tik op hen vangt het hoofdstukje op in `r.wereld.eerst`; daarna gaat de tik gewoon door naar de regie. `zoom.zaaj` is voor een tablet, als het lichtje landt: met `zoom.knikkerbaan` vielen het lichtje en Zayn daar boven uit beeld. Zolang het verhaal op een tik wacht is er tijd om te spelen: na stap 3 met de knikkerbaan, na stap 4 met de ijskar, na stap 5 met de toeter. In een proef begint het bij elke taak met `H18Stand.bij("kruk")` (`tests/h18_stand.gd`).
- **Geluid:** de plek heeft de laag `zee`, en leent wat er al was (`pit_rolt`, `tinkel`, `deksel_op`, `blub`). Het zoemen van Zayn staat in `gereedschap/geluid/winkeltje.py`, en de knikker in `knikker.py`.

### De bakkerij (`plekken/bakkerij/`)
De plek van hoofdstukje 24 (verhaal 5, hoofdstukje 4): binnen, recht van voren, het eind van de middag. Links de oven met de schep, in het midden de tafel met de bakker erachter, rechts vooraan de kist, en daarachter de deur. Uitgang: `bakker`. Naar de kade brengt het verhaal je zelf, in hoofdstukje 25.

```
Ovenlicht.zet(r.wereld, 0.0)                               in de functie van de plek, elke keer: 0 = middag, 1 = donker, en alleen de oven gloeit
r.zet("bakker", "bakkerij/bakker")                         achter haar tafel, met haar vleugels op het blad
await Bakkerij.bakt(r, f)                                  de schep erin, dik en bruin achter het ruitje, en eruit. f() als het brood eruit is
await Bakkerij.fff(r)                                      het deksel van de kist wipt op
Bakkerij.kist_open(r); r.zet("nabil", "bakkerij/nabil_kist", {"plaat": "nabil@broodkist"}); Bakkerij.pet_zweeft(r)
Bakkerij.pet_zweeft(r, false); await r.verschijn("faa", "slurf")      eerst de pet weg: anders heeft Faa twee lichtjes
Bakkerij.plop(r); r.zet("nabil", "bakkerij/nabil")         hij schiet eruit, het deksel valt dicht, en hij staat achter de kist: op de voorkant staat zijn bord. Bakkerij.kist_vol(r): er zit brood in. Bakkerij.kist_weg(r): hij draagt hem
await Bakkerij.rolt_op(r)                                  het sliertje deeg wordt een rond broodje; de bakplaat gaat ervoor weg
await Bakkerij.wordt_donker(r)   await Bakkerij.wordt_licht(r)      Taa gaat slapen, en daarna: het vuur weer aan, en buiten blijft het avond
```

| ding | hoe het erbij kan staan |
|---|---|
| `oven` | `#dicht` `#open` `#na`, alle drie met lus · `#rauw #dik #bruin`: wat er achter het ruitje bakt |
| `schep` `ovenbrood` | `#0 #weg` · eerst niets, `#0 #1`: het brood op de schep, in de mond van de oven |
| `raambord` `kistbord` | leeg hout, ook `#licht`. Letters op `borden.raam` en `borden.kist`. Het kistbord is links afgebroken: `#heel` en `#heellicht` als er een letter bij kwam, `#weg` |
| `vlagbrood` | het halve brood met het vlaggetje, letters op `borden.vlag` · `#licht` · `#kaal` (jij hebt het vlaggetje) · `#doek` (alleen het vlaggetje) |
| `deeglap` `bakplaat` `rolbrood` | `#rolt` met lus, `#weg` · eerst niets, `#0 #leeg` · eerst niets, `#sliert #half #rond` |
| `kist` | `#dicht` (er steekt een puntje blauw onderuit) · `#toe` (hij is eruit) · `#wip0 #wip1` · `#open #vol` (het deksel leunt erachter) · `#weg` |
| `pet` | eerst niets, `pet` met lus: hij zweeft waar het lichtje van Faa komt |
| `raam` `deur` | `#dag #avond` · `#dicht #open #avond #avondopen` |
| `meelzak` | `#pof0` tot `2` |

- **De bakplaat ligt van rechts naar links:** glijbaan, sprong, kop. De kop vlak voor een van die twee geeft met een lichtje iets naars. Het strooien zelf speelt van dichtbij, en tekent zijn eigen plaat (`kern/regie/strooien.gd`); hier is hij alleen om op te tikken.
- **`broden`** zijn de vier plekken voor het raam, van rechts naar links, voor `r.zet_broden()`.
- **Faa ligt over Nabil:** `slurf.vak` komt uit `letter` in `dieren/nabil@broodkist.json`. Verandert hij daar, zet het vak en de pet dan gelijk (`test_faa_is_de_slurf`).
- **De rand van de open kist is recht,** op rij 266: `nabil_kist` is het midden van die rand, en Nabil hangt eroverheen.
- **De letters op de borden liggen boven het donker,** dus ze blijven te lezen als Taa slaapt. Verberg ze als dat te druk is.
- **Taa** staat op `taa.letter`, naast het broodje (`rolbrood`). Slaapt hij daar, dan is een tik op hem een tik op `rolbrood`.
- **Faa** zweeft op `slurf.letter`, en `zoom.slurf` ligt zo dat hij daar op elk scherm helemaal te zien is (`test_h24_beeld.gd`). Bij `zoom.bakplaat` kijkt de bakker boven de rand van het strooien mee.
- **Van dichtbij:** `zoom.raam|oven|tafel|bakplaat|vlag|kist|slurf|taa`. Van licht (vel `licht14`): `mond doosin olifant gansmuts`, en voor de kade erna `kopje vuurtoren pakje`.
- **Geluid** (`bakkerij.py`): de laag `bakkerij`, en `vuur_gloeit oven_open oven_dicht schep_steen deeg_rolt kist_wipt kist_open slurf_fff kurk taa_snurkt`; de zak meel klinkt als die voor de bakker (`meel_pof` in `bakker.py`).

### De zeepoort (`plekken/zeepoort/`)
De plek van hoofdstukje 26 (verhaal 6, hoofdstukje 1): een koude, stille ochtend, recht van voren getekend. In het midden een lage, brede poort van groen hout, onder in de muur van de haven, met een grote koperen haak op allebei de deuren. Rechts Baba op zijn krukje, links de kar van Nabil. Zoals hij in `plek.json` staat is de poort dicht. Uitgang: `steiger`, door de poort.

```
Zeepoort.zet(r)                      in de functie van de plek, elke keer: uit ieders mond komt af en toe een wolkje
r.zet("baba", "zeepoort/baba", {"houding": "zit"})         op zijn krukje. Poetst hij, dan staat hij op baba_haak, met plaat baba@haak
await Zeepoort.poetst(r)             hij ademt en wrijft, en de haak glimt (haak#glimt)
r.verschijn("haa_dik", "haak")       de haak is de letter
await Zeepoort.ademt(r, 0.8)         een vlek adem op het koper, zo groot als het geluid van het kind lang was (in tellen), en hij trekt weer weg
await Zeepoort.schelpen(r)           een golf onder de poort door, en er liggen vier schelpen. Het spelletje is r.schelpen(...). Na de les: r.beeld("theeglas", "theeglas#parel")
Zeepoort.spat(r)                     water door de kier, op Stips neus
await Zeepoort.open(r, f)            de haak springt los, en de poort zwaait open. f() als ze net open is      Zeepoort.is_open(r)
Zeepoort.kar_weg(r)   await Zeepoort.kar_komt(r)      krakend, met een palmboom en de honingpot. r.zet("nabil", "zeepoort/nabil"); r.opschrift("pot", "nachl")
await Zeepoort.dadel(r)              een tik op de boom: er valt een dadel, en Moenier zit er meteen naast
await Zeepoort.tweede_palm(r)        het lichtje weer erboven: nog een boom, en de kar zakt door. Nog een keer: er is er weer een
var bij := Zeepoort.zayn(r)          Zayn komt onder het deksel uit (ui/zayn.gd); await bij.vliegt(...) naar het lichtje
await Zeepoort.bijen(r)              zeven kleine bijen, en de pot loopt vol      Zeepoort.bijen_weg(r)
await Zeepoort.doek_eraf(r)   await Zeepoort.hijst(r)      r.zet("rana", "zeepoort/rana"), en Nabil naar nabil_opzij; daarna r.opschrift("zeil", "nahnoe_hoenaa")
await Zeepoort.schaduw(r)            een grote vogel vliegt over: zijn schaduw glijdt over het zeil
```

| ding | hoe het erbij kan staan |
|---|---|
| `zeepoort` | `#dicht` · `#rammel0 #rammel1` · `#kier #half` · `#open` (met de boot onder zijn doek erachter) · `#leeg` (open; de boot is dan het ding `boot`) |
| `haak` | `#dof` (zo begint het) · `#glimt` · `#blinkt` · `#los0 #los1`. `adem` ligt eroverheen: eerst niets, `#klein #midden #groot` |
| `poortbord` | leeg hout, ook `#licht`. Letters op `borden.poort` |
| `plas` `zonlicht` | het water voor de poort, `#0` tot `3` vanzelf, `#golf0` tot `3` · eerst niets: `#0`, het licht door de open poort |
| `kar` | `#leeg` · `#palm` · `#palm2` · `#schud #schud2`: de blaadjes trillen |
| `honingpot` | eerst niets: `#dicht #wip0 #wip1 #open #vol`, en met een bordje dat licht geeft `#licht #openlicht #vollicht`. Letters op `borden.pot` |
| `boot` | eerst niets: `#boot #hijs0 #hijs1 #zeil #licht`. Letters op `borden.zeil` |
| `theeglas` | `#vol0` met lus (het dampt) · `#leeg` · `#parel` |
| `schelpen` `dadel` `moenier` `schaduw` | eerst niets |
| `toren` | `#schildpad` (in het onderste raam) · `#duikt #0` · `#zwaait0 #zwaait1` |

- **De haak is de diepe Haa.** `poort.gd` leest de streek uit `letters.json`. Verandert die daar, bak dan opnieuw, en zet `haak.vak` in `zeepoort.json` gelijk: de proef zegt het als hij ernaast ligt.
- **Een tik telt op wat je ziet.** De haak ligt op de poort en de pot staat op de kar: de plaat zelf beslist. `test_wat_stip_noemt` tikt op vier maten op elk stukje van alles wat Stip noemt.
- **Het zeil** heeft dezelfde donkerblauwe baan (`#38486F`) als op de steiger en op zee: gouden letters zie je op wit niet.
- **Van dichtbij:** `zoom.bord|haak|poort|water|kar|pot|zeil|toren`. Van licht (vel `licht15`): `golf palmboom bij`. In de tas: `tas/honingpot` (vel `spul15`).

### Het hutje van de beer (`plekken/beerhut/`)
De plek van hoofdstukje 17 (verhaal 4, hoofdstukje 2): binnen, schemerig, recht van voren. Het bed gaat van de ene kant tot bijna de andere, met op zijn hoge achterkant het bord; erboven het raampje met de knoflook ernaast, links vooraan het tafeltje met het ijsje, rechts de deur. Uitgang: `strand`.

```
r.zet("beer", "beerhut/beer", {"plaat": "beer@kussen"})            op de vloer, rug tegen het bed
r.zet("beer", "beerhut/beer_bed", {"plaat": "beer@bed"})           hij ligt; met Beerhut.in_bed(r, "slaapt")
r.zet("beer", "beerhut/beer_overeind", {"plaat": "beer@overeind"}) met Beerhut.in_bed(r, "overeind"). beer_op: hij staat op het kleed
await Beerhut.uilen_komen(r) .oehoe(r)      drie uilen onder de deken vandaan, en ze roepen;  Beerhut.uilen(r, "scheef")  kijkt, scheef, snavel
await Beerhut.knoflook_in_bed(r)            de streng van de spijker op de deken; de uilen steken hun snavel onder hun vleugel
await Beerhut.uilen_weg(r)                  luik open, achter elkaar aan eruit (onder het bord langs), luik dicht
await IjsBol.val(r, punt)                   de groene bol valt naar dit punt (bol.gd): zo landt het derde lichtje van Thaa
await Beerhut.gebeurt(r, "jawm")            wat het bord zegt gebeurt: boem thoem jawm nawm.   Beerhut.weer_gewoon(r)  en alles is weer zoals het was
await Beerhut.smelt(r)                      het ijsje smelt tot het bakje leeg is
await r.verschijn("taa", "ijsje", true), en dan r.verschijn("thaa", "ijsje_thaa", true)      zet het bakje eerst op ijsje#bakje
```

| ding | hoe het erbij kan staan |
|---|---|
| `bed` `bedbord` | `bedbord` leeg hout, ook `#licht`. Letters op `borden.bed` |
| `deken` | `#bobbels` (zo begint het) · `#bobbel0` tot `2` (die beweegt) · `#plat` · `#slaapt` met lus (hij ademt) · `#overeind` |
| `kussen` `knoflook_bed` | eerst niets: `#0` |
| `uil_0` tot `2` | eerst niets: `#kijkt #knipper #oehoe #scheef #snavel #vliegt0 #vliegt1 #ver` |
| `raampje` | `#dicht #kier #half #open` · `#ogen` met lus (drie paar ogen in de boom) · `#uilen` (drie koppen op het kozijn) |
| `zonlicht` | eerst niets: `#kier` (een streep op de neus van de beer op de vloer) · `#open` |
| `knoflook` `sloffen` | gewoon · `knoflook#wiebel0 #wiebel1` · `sloffen#hop1 #hop2` · allebei `#weg` |
| `ijsje` `tafeltje` | `#vol` · `#gelikt` · `#twee` (de bovenste bol is weg) · `#bakje` (geen bol) · `#smelt0 #smelt1 #leeg` · `#weg` (alleen de lepel: de beer of de tas heeft het) |
| `deur` | `#dicht #kier #open` |

- **Het bakje is Thaa.** Zijn rand is de streek uit `letters.json`, en de bollen liggen waar de lichtjes komen. Taa en Thaa zijn niet even hoog, en hebben dus elk een eigen `vak`: `ijsje` en `ijsje_thaa`.
- **Kiest de eigenaar drie bollen knoflook in plaats van ijs:** zet in `gereedschap/kunst/plekken/beerhut/maten.gd` `BOLLEN` op `"knoflook"` en bak opnieuw. Alle vormen en punten blijven gelijk.
- **Het bed is een ding van drie:** Stip noemt "het bed", en dan telt `ding:bed`, `ding:deken` en `ding:bedbord`. Bij het ijsje tellen `ding:ijsje` en `ding:tafeltje`. `test_wat_stip_noemt` tikt op elk stukje.
- **Voor het bord zweeft niets,** ook geen stofje of zonlicht: een stip is daar een lichtje.
- **Stips snuit** (vel `spul7`, 112 bij 104): `snuit/th_rust`, `snuit/th_0` (tong tussen haar tanden), en `snuit/th_1` en `th_2` om de beurt (ze blaast). In de tas: `tas/ijsbakje`. Van licht (vel `licht7`): `uil knoflook kussen`.
- **Geluid:** `uil_oehoe`, `ijs_lik` en `snurk_th` (`gereedschap/geluid/beerhut.py`); daarachter ligt de laag `zee`.
- **Als het kind lichtjes telt zijn de uilen er niet** (`_uilen_duiken` in `hoofdstuk17.gd`): hun gele ogen zitten van dichtbij precies waar de lichtjes van Thaa landen.

### De brug (`plekken/brug/`)
De eerste plek van hoofdstukje 22 (verhaal 5, hoofdstukje 2): vroeg in de ochtend, met nevel, recht van voren getekend. Vooraan het eind van de stad, dan een smal en diep water, en aan de overkant een berg met een pad en een bel erop, heel klein. De brug staat rechtop: je kijkt tegen de onderkant. Uitgangen: `berg` (het pad omhoog) en `bakker`. Het script heet `brug.gd`, met de klasse `Ophaalbrug`; `Brug` is iets anders (`kern/brug.gd`).

```
await Ophaalbrug.mand_open(r)        het deksel vliegt open, en Rana zit erin (plaat rana@broodmand)      Ophaalbrug.mand_leeg(r)      en zet haar dan zelf ergens neer, met plaat rana
await Ophaalbrug.wind(r)             het waait over de berg, en de bel wiebelt: dj, dj
var b := await Ophaalbrug.bel(r)     de bel van dichtbij, over de hele plek heen
await b.waait()                      de wind duwt hem schuin, en zo is hij Djiem: b.klepel_weg() (die wordt zijn lichtje), en r.verschijn("djiem", "bel", true, true): dan is hij op een tablet ook zo groot als de bel
b.klepel_weg()   b.schommelt()       geen klepel zolang het kind zijn lichtje zet; daarna zwaait hij zacht      await b.dicht()
await Ophaalbrug.zakt(r)             krrr, en plof. Vanaf nu kan iedereen eroverheen (het ding `kloof` is weg)      Ophaalbrug.ligt(r)      await Ophaalbrug.veert(r)
Ophaalbrug.hoopje(r, true)           het hoopje met het scheve bordje, en Rana erop (plaat rana@hoopje); r.opschrift("hoop", "djabal")
await Ophaalbrug.bord_bij_het_pad(r) het bordje staat recht bij het pad (de letters van `hoop` zijn dan weg): r.opschrift("pad", "djabal", "alles")
await Ophaalbrug.hoopje_loopt_weg(r) het schuift opzij, met Rana erop      Ophaalbrug.hoopje_leeg(r)   ze is eraf      await Ophaalbrug.meer_hoopjes(r)      er komen er twee naast
```

| ding | hoe het erbij kan staan |
|---|---|
| `verrebel` | `#0 #links #rechts`. De bel, zijn balk en de hele top tellen samen |
| `berg` | `#0` · `#echo0` tot `2`: bogen geluid om de bel heen |
| `brug` | `#op` · `#rammel0 #rammel1` (de kettingen) · `#zakt0` tot `2` · `#neer` · `#veer` |
| `brugbord` `padbord` | leeg hout, ook `#licht`. Letters op `borden.brug` en `borden.pad` |
| `hoopbord` | eerst niets: hetzelfde bordje, scheef in het hoopje. Letters op `borden.hoop` (helling 0.14) |
| `hoopje_0` tot `2` | eerst niets: `#0 #schud0 #schud1 #komt0 #komt1`; de eerste ook `#opzij` |
| `broodmand` | `#dicht #kraakt #staart #open #leeg` |
| `vis` | `#stil` (niets te zien) · `#0` tot `#4`: hij springt, kijkt, knippert en duikt. Grapje `water` |
| `paal` `mist` `watermist` | een lantaarn die nog brandt, ook `#uit` · nevel die langzaam drijft |

- **Het bord hangt aan de balk van de poort, voor de onderkant van de brug.** Zakt de brug, dan blijft het hangen, en de letters ook.
- **De brug ligt naar je toe.** Hij zit aan de overkant vast en valt op de rand van de stad. `over` en `over_maatje` staan aan de overkant tussen de palen; `rana_brug` is midden op de brug.
- **De bel van dichtbij is Djiem uit `letters.json`** (`gereedschap/kunst/plekken/brug/groot.gd`): de balk is de streep, zijn rug de buik, en de klepel hangt waar het lichtje komt. Verandert Djiem daar, bak dan opnieuw, en zet `bel` in `brug.json` gelijk: de proef zegt hoeveel het scheelt.
- **Komt er een ander ding voor Djiem** (een muizenhol met kaas), dan verander je `groot.gd`, `belplaat.gd` en het rijtje `bel` in `brug.json`. De rest blijft.
- **In de mand en op het hoopje zitten de mand en het zand in het plaatje van Rana.** De functies hierboven halen het ding van de plek dan weg, en zetten het terug. Doe je het zelf, denk daar dan aan: anders staan er twee.
- **Van dichtbij:** `zoom.bel|bord|brug|mand|hoopjes|pad`. Van licht (vel `licht11`): `brug berg bel`. In vel `spul11`: `snuit/dj_rust`, `dj_0`, en `dj_1` en `dj_2` om de beurt, en `tas/broodmand`.

### De berg (`plekken/berg/`)
De tweede plek van hoofdstukje 22: boven op de berg, met de hele stad eronder. Boven hangt een balk over de hele breedte: links het bord, in het midden de bel, rechts loopt het touw naar beneden. Uitgang: `brug`. Het script heet `berg.gd`, met de klasse `Bergtop`.

```
Bergtop.luidt(r)                     de bel van het luiden hangt er (r.zet_bel), en die stille van de plek is weg. In de functie van de plek, elke keer als het bord al gelezen is
                                     de punten staan bij `luiden` in berg.json: bel, touw, duiven, en vijftien raampjes in vijf straten
Bergtop.wakker(r)                    witte rook uit de schoorsteen van de bakker, en van alle kanten lopen er mensen heen. Dat blijft zo
await Bergtop.hoopje_komt(r)         naast jouw voeten komt een hoopje omhoog, en daar is de mol (plaat goudsmid@hoopje, houding neus)
await Bergtop.hij_gaat(r)            hij duikt, en het hoopje is leeg, en heel diep
await Bergtop.spoor(r)               het spoor van hoopjes, stukje voor stukje, vanaf het winkeltje aan het water (de mensen zijn dan binnen)
```

| ding | hoe het erbij kan staan |
|---|---|
| `bel` `touw` | stil, voor als er niet geluid wordt: `bel#0 #links #rechts`, `touw#0 #links #rechts` |
| `balk` | met de palen en de katrol, die voor het begin van het touw hangt |
| `belbord` | leeg hout, ook `#licht`. Letters op `borden.bel` |
| `hoopje` | eerst niets: `#0 #schud0 #schud1 #komt0 #komt1 #gat` |
| `spoor` | eerst niets: `#0` tot `#5`, steeds een stukje langer |
| `volk` `rook` | eerst niets: met lus (`r.beeld("volk", "volk", true)`) |
| `deurtjes` | `#dicht` · `#0` (open, met licht) · `#1` (er kijkt iemand, met een broodje). Grapje `stad` |
| `fontein` `toren` | met lus, ook `fontein#hoog` · `toren#0 #duikt #leeg`: het schildpadje, een raam lager |

- **Naast het touw is er niets anders om op te tikken,** en wie op `speler` staat heeft het eind op schouderhoogte.
- **Het spoor is een lijn** (`SPOOR` in `maten.gd`): van het winkeltje om de fontein, over de markt, en over de onderste straat terug. Zet je een huis neer, houd die lijn dan vrij; de proef loopt hem na.
- **De raampjes van `luiden.luiken` zijn echte raampjes** van de getekende huizen. Verschuif je een huis, zet ze dan gelijk.
- **Van dichtbij:** `zoom.bord|bel|touw|stad|winkel|hoopje`.

### De winkel van de goudsmid (`plekken/goudsmid/`)
De plek van hoofdstukje 23 (verhaal 5, hoofdstukje 3): midden op de dag, recht van voren getekend. Rechts de winkel, open aan de voorkant, met het bord erboven, een plank en een tafel vol dingen die glimmen, en een groot kaartje voor de tafel. Links het water, met plaats voor twee bootjes en voor Dana dichtbij. Vooraan jij en Stip, rechts het gat van de goudsmid en het spoor van zijn hoopjes. Er zijn geen uitgangen.

```
r.zet_bootje("djiem", "trapje", 1, false)   r.zet_bootje("chaa", "spons", 0, false)      0 is dichtbij, 1 is heel ver weg en klein (het derde getal in boot.wacht). Lading in bootjes13
Goudsmidwinkel.streepje(r)          het losse streepje boven Baa. Hang de letters zelf op als dhahab: het streepje is een los ding. await Goudsmidwinkel.veeg(r): het waait weg
await Goudsmidwinkel.lepel_valt(r)   ladder(r)   bal_valt(r)      een lepel; het laddertje onder het bord; de gouden bal van de tafel, het water in
await Goudsmidwinkel.dana_komt(r)   bal_erboven(r)                Dana hangt, en de bal geeft licht boven haar neus. Dan r.verschijn("daal", "dana"); bal_weg(r) als het echte lichtje er is
await Goudsmidwinkel.dana_valt(r)   bal_terug(r)                  ze valt terug, en de bal landt weer op de tafel
await Goudsmidwinkel.langs(r)   weg(r)                            de goudsmid in zijn hoopje: nu kan hij wat zeggen; en hij duikt weer
await Goudsmidwinkel.glimt(r)                                     de hele winkel glimt
await Goudsmidwinkel.komt_op(r)                                   het zand komt omhoog, en daar staat hij (goudsmid@zand) naast een gat
await Goudsmidwinkel.draai(r, "kaart", func(): r.opschrift("kaart", "haadhaa", ...))      het grote kaartje draait om; de letters zijn zolang weg
Goudsmidwinkel.schoon(r)                                          piep, piep: zijn bril is schoon
await Goudsmidwinkel.krab_komt(r)   andere_helft(r)   klik(r)     de twee halve bordjes, en ze passen. Letters daarna op borden.wat
await Goudsmidwinkel.dicht(r)                                     een kleedje over het gat, en hij zit op zijn krukje (goudsmid@kruk)
await Goudsmidwinkel.voor_dana(r)   pet(r)                        Dana krijgt de bal; er vliegt een pet voorbij. Daarna: r.grapjes["dana"] = Goudsmidwinkel.dana_speelt.bind(r)
```

| ding | hoe het erbij kan staan |
|---|---|
| `goudbord` | leeg hout, ook `#licht`. Letters op `borden.winkel` |
| `losstreepje` | eerst niets: gewoon · `#wiebel0 #wiebel1` · `#los0` tot `2` |
| `lepels` `knopen` `kroontje` | op de plank, elk met een kaartje: gewoon · `#glim` · `#half #om` (het kaartje draait) |
| `bal` `kaart` | de bal: gewoon · `#glim` · `#weg`. Het grote kaartje hangt eraan: `#dof` (half uitgeveegd, zo begint het) · leeg · `#half` · `#licht`. Letters op `borden.kaart` (*haadhaa*, rechts) of `borden.kaart2` (*haadhaa dhahab*) |
| `lamp` `klok` | `lamp#flakkert` · ze bewegen vanzelf |
| `toeter` `belletjes` | `Goudsmidwinkel.luidt(r)` hangt de drie van het luiden op, met de letters aan hun touwtjes · `toeter#0 #stoot0 #stoot1 #zie` (je ziet jezelf erin) `#om` · `belletjes` gewoon, `#zwaai0 #zwaai1 #om`. Het `rekje` blijft staan als het spelletje luiden zijn eigen belletjes ophangt (`luiden` in `goudsmid.json`) |
| `trapje` `lepel` `potje` `rolbal` | eerst niets: het laddertje · `#ligt` · het potje gouden verf, ook `#glim` · wat er rolt |
| `hoopje` `gat` | `#0`, `#neus0 #neus1` (zijn neus, en dan zijn bril) · eerst niets: `#0` tot `2` (het zand komt op), `#open`, `#kleed` |
| `dana` `danabal` | `#0` tot `5`, `#weg`, `#kop #half #hangt #plons`, en `#vangt0` tot `5` met de bal op haar neus · `#0`, `#licht` met lus |
| `krab` `watbord` | eerst niets: `#rust #klik0 #klik1 #bordje` · `#maa #dhaa` (een helft), `#los #bijna #heel #licht` |
| `pet` | eerst niets: hij vliegt over het zonnescherm |

- **Noemt Stip "het kaartje", dan telt alles waar er een aan hangt:** `Goudsmidwinkel.KAARTJES`. Bij Dana telt `ding:dana`, ook op de bal. Bij de bril telt `dier:goudsmid`. `test_wat_stip_noemt` en `test_de_goudsmid` tikken op elk stukje, op vier maten.
- **Alles wat glimt is warmer en doffer dan een lichtje,** en de bal heeft een ring: `OUDGOUD` in `rijen.gd`. Er zweeft niets, behalve de bal boven Dana. Haal die weg voor het echte lichtje van Dhaal verschijnt, anders telt een kind er twee. Hoofdstukje 23 doet het zo: `bal_erboven` komt er niet bij, de bal valt op de plek van het lichtje en is het dan (`_de_bal_erboven`).
- **Dana is de Dana van overal** (`beeld1/dolfijn.gd`), en `dana.lichtje` ligt op `Dolfijn.BAL`. Verandert Dhaal in `letters.json`, kijk dan of de bal nog goed hangt: de proef zegt het.
- **Wie waar staat.** De goudsmid op `goudsmid` (naast het gat, en later op zijn krukje), op `goudsmid_zand` als hij opkomt, en op `goudsmid_hoopje` als hij langskomt. Jij op `speler`; Stip wijst alles aan vanaf haar eigen plaats, want verder is overal wel iets te lezen.
- **De bal hoort na stap 7 bij Dana,** en het grote kaartje blijft aan het lege standaardje hangen.
- **Van dichtbij:** `zoom.zee|bord|dana|kaart|goudsmid|wat|belletjes`. `zoom.dana` is minder dichtbij dan de andere: op elk scherm moet het lichtje boven Dana te zien blijven, ook als Dhaal stuitert (`test_h23_beeld.gd`). Van licht (vel `licht13`): `voetstappen goudenbal vraaguitroep`. Stips snuit (vel `spul13`): `snuit/dh_rust`, `dh_0`, en `dh_1` en `dh_2` om de beurt (ze zoemt: boogjes uit haar keel). In de tas: `tas/spons` en `tas/goudverf`.
- **Geluid** (`gereedschap/geluid/goudsmid.py`): de laag `goudsmid` (een klok die tikt, en de zee); zolang het kind de klank van Dhaal leert klinkt alleen `zee`, en `goud_glim kaartje_om lepel_tinkt lepel_valt bal_rolt bal_stuit klok_tik lamp_flakkert belletjes streepje_weg winkel_glimt planken_klik bril_piept pet_vliegt zand_op`.

### Voor de bakker (`plekken/bakker/`)
De plek van hoofdstukje 21 (verhaal 5, hoofdstukje 1), recht van voren getekend: links de bolle deur met een haak erboven, in het midden een breed luik met een toonbank, rechts een laag muurtje met de zee en de toren, en Nabil als eerste in de rij. Het begint in de nacht, en bij elke stap wordt het een beetje lichter. Uitgangen: `brug`, links vooraan, en `bakkerij`, door de bolle deur; in hoofdstukje 21 zijn ze allebei dicht.

```
Bakkersluik.licht(r)                       in de functie van de plek: zo licht als het hoort bij wat er al gebeurd is (Bakkersluik.uur(r), 0 = nacht, 1 = dag). Daarna gaat het vanzelf
r.zet("nabil", "bakker/nabil")             rechts vooraan. Dichter bij het brood: nabil_brood
await Bakkersluik.open(r)                  klop, klop, en het luik gaat omhoog. Dan pas: r.zet("bakker", "bakker/bakker")      achter het blad, van voren
await Bakkersluik.zwart(r)   hap(r)        een zwart brood op de toonbank; Nabil nam een hap, en likte een streep.   Bakkersluik.vinger(r): jouw vingerafdruk erop
await Bakkersluik.zet_bord(r)              het bord komt waar het zwarte brood lag. Daarna r.opschrift("bakker", "hibr", [1]), en later "choebz"
await Bakkersluik.lichtje_zweeft(r)        van de toren komt het lichtje van Zaaj, en het blijft boven het bord hangen.   Bakkersluik.lichtje_weg(r)
r.zet("bakker", "bakker/bakker_slaapt", {"plaat": "bakker@slaap"})      van opzij, op het blad: dan is ze Chaa
await Bakkersluik.plop(r, func() -> void: r.wereld.dier("bakker").houding = "bol")      het bolletje deeg rolt van de plank en valt op haar kop. Dan r.verschijn("chaa", "gans")
r.zet("bakker", "bakker/bakker", {"plaat": "bakker"})      ze schrikt wakker: weer van voren. Zonder plaat blijft ze van opzij
await Bakkersluik.hang_op(r)               het bord naar de haak; het geeft licht, en de letters gaan mee (borden.haak)
await Bakkersluik.deur_open(r)             de deur open, een wolk warme lucht, het zwarte brood weg, en witte rook
await Bakkersluik.nieuw_brood(r)   prik(r)   hap_goed(r)      een rond brood dat dampt; het vlaggetje erin, dan r.opschrift("vlaggetje", "chajr", [0]); en er is een hap uit
await Bakkersluik.dag(r)                   de zon komt op, de toonbank ligt vol, en de mand staat klaar: r.krijg("broodmand", "mand")
r.grapjes["schoorsteen"] = Bakkersluik.ring.bind(r)      een ring die een vlinder wordt, in de kleur die de rook nu heeft
```

| ding | hoe het erbij kan staan |
|---|---|
| `luik` `streep` | `#kier` (dicht, met licht eronder) · `#klop0 #klop1` · `#half #open`. De streep licht op de grond, ook `#zwak`; is het luik open, dan is hij weg |
| `toonbank` `likstreep` | · eerst niets |
| `bakkerbord` `haakbord` | allebei eerst niets: leeg hout, ook `#licht`. Letters op `borden.bakker` en `borden.haak` |
| `haak` `deur` `warmte` | · `#dicht #kraak0 #kraak1 #kier #open` · eerst niets, `#0` tot `3` |
| `zwartbrood` `brood` | eerst niets: `#heel #hap #vinger` · `#kaal` en `#vlag` met lus (het dampt), `#hap` (met de vlag). Letters op `borden.vlaggetje` |
| `binnenplank` `toonbankbrood` `mand` | `#zwart #goud`, de broden achterin · eerst niets · eerst niets |
| `bolletje` | eerst niets; `#rol1` tot `3`, `#plat`, `#op_haar_kop` |
| `meelzak` | gewoon · `#pof1 #pof2`. Stip wordt er wit van: `stip@meel` |
| `rook` `schoorsteen` | `#zwart` en `#wit` met lus · `#vlinder0` tot `5`, en `#wvlinder0` tot `5` |
| `toren` `zwerm` | zoals bij de strandpoort |

- **Nacht en dag zijn een beeld.** De plek is getekend bij dag. `dageraad.gd` (`Dageraad.zet(r.wereld, t)`, `await Dageraad.naar(r.wereld, t, s)`) legt er het donker overheen, zoals `Zaallicht` in de leeszaal, en tekent zelf de lucht boven de `daklijn` uit `bakker.json`: sterren, roze, de zon. De letters op de borden liggen erboven. Verandert de dakrand of de schoorsteen, pas dan `daklijn` aan; verandert de lucht in `achter.gd`, dan ook de laatste rij van `LUCHT`. De proef vergelijkt ze.
- **Wat licht geeft kijkt hij af van de plek:** de streep onder het dichte luik, het open luik, de open deur. Er staan dus geen lampen in het script.
- **De bakker slaapt precies als Chaa.** `gans.vak` is het vak van `bakker@slaap`, en het bolletje valt waar zijn lichtje komt. Haal het bolletje weg (`Bakkersluik.bolletje_weg(r)`, of de houding `slaaptA`) voor de letter met zijn eigen lichtje verschijnt, anders telt een kind er twee.
- **Een tik op de slapende bakker** is bij haar rand (haar staart, haar poten, haar snavel) er een op het luik of de toonbank: zo werkt een tik op elk dier. Wacht dus op alle drie: `["dier:bakker", "tik:luik", "tik:toonbank"]`. Net zo voor het begin: `["tik:luik", "tik:toonbank", "tik:streep"]`.
- **Op dit bord wordt Chaa voor Zaaj goud:** Baa en Zaaj samen, terwijl Chaa nog slaapt, is een grof woord. Het lichtje van Zaaj blijft daarom zweven (`Zweeflicht`) tot het kind hem schrijft.
- **Geen kruis in een brood:** de sneden liggen naast elkaar, ook op het plaatje van licht.
- **Van dichtbij:** `zoom.luik|bakkerbord|brood|gans|haak|deur`. Op een tablet valt de rook buiten beeld, en van de haak het bovenste randje; het bord dat eraan hangt zie je helemaal.
- **Stips snuit** (vel `spul10`): `snuit/ch_rust`, `ch_0` (haar mond een stukje open), en `ch_1` en `ch_2` om de beurt (golfjes achter in haar keel; ze lopen gelijk op, anders worden het kruisjes).
- **Van licht** (vel `licht10`): `inktpot rondbrood lachgezicht`. **Geluid** (`gereedschap/geluid/bakker.py`): de laag `bakker`, en `korst_kraakt korst_open hap_korst rook_plof meel_pof bord_hangt`; de bakker snurkt met `r.hoor("snurk_ch")`.

### Op zee (`plekken/zee/`)
De plek van hoofdstukje 28 (vanaf stap 4), 29 en het laatste beeld van 30 (verhaal 6): een boot van opzij, met jullie erin. De boot blijft liggen waar ze ligt, links, met haar boeg naar rechts; het water en de lucht erachter veranderen. Rechts liggen de rots met het bord en de toren. Er is geen uitgang. Roep in de functie van je plek altijd een van de drie waters aan: de wolken en het schuiven horen bij het beeld van nu, en staan er na terugkomen niet vanzelf.

```
await r.begin("zee", {"speler": "konijn@zwemvest", "maatje": "stip@zwemvest"})      en zet hun houding op "zit": de rand van de boot zit voor hun poten
r.zet("ooievaar", "zee/qamar_rand")   r.zet("walvis", "zee/walvis", {"plaat": "walvis"})   r.zet("ooievaar", "zee/qamar_nest", {"plaat": "ooievaar@nest"})
Zee.open_zee(r)   Zee.in_de_wolken(r)   Zee.in_de_wolken(r, "paal")   Zee.bij_de_rots(r)      de drie waters. "paal": je ziet de rots, en het bord is te lezen
r.beeld("zee/haven", "haven#zwaait", true), en dan await Zee.uitvaren(r)      28, stap 4. Baba staat op de muur en zwaait; dan schuift de haven naar achteren
Zee.vaart(r, 40.0)                   het water schuift langs, schuim bij de boeg, de vlag waait. Onder nul: achteruit. Met 0 drijft de boot uit
Zee.touw(r, "slap")                  slap, licht, strak; kaal en kaalstrak (zonder bordje, voor 29); "" = weg
await Zee.wolken_komen(r)            28, stap 9
var b := Zee.mistboot(r, "faa", 0)   29, stap 1. Is hij geroepen: Zee.zwaait(r, b). Vlak voor de sleep: Zee.mistboten_weg(r), want die tekent ze zelf (paal() doet het ook)
Zee.gat(r, punt)                     een gat in het grijs, dat weer dichtgroeit. Een vinger maakt ze vanzelf
await Zee.paal(r)   await Zee.weer_wolken(r)   await Zee.schapen(r)   await Zee.weg_vegen(r)
await Zee.wolken_worden_schapen(r, voor)      zo gaat het in 29: na elke haal rolt er een wolk weg, de kant op die het kind veegt, en wordt het helderder. De laatste drie dwarrelen op het gras, en
                                     krijgen pootjes. voor() = Qamar veegt het voor als het kind nog niets deed. Veegt het niet, dan blaast de wind er steeds een weg
await Zee.even_grijs(r)              drie tellen grijs als de wolken al weg zijn: het kind koos bij vrij spelen weer ghajm
Zee.vlag_blauw(r)   await Zee.meeuw_vliegt(r)   await Zee.meeuw_zit(r)
Zee.kaartje(r, false)                true = het geeft licht, null = weg        Zee.nestlicht(r)   await Zee.zeil_bol(r)   await Zee.schildpad(r)
Zee.gorgel(r, "walvis")              of "stip"
Zee.nacht(r)   await Zee.zakt(r)     30, na r.begin("zee", {"avond": true, "speler": "", "maatje": ""})
```

Ajn komt uit het oog: zijn kop boven (houding `rust`), `r.verschijn("ajn", "walvis", true, true)` (punt `walvis` in `zee.json`), en dan houding `letter`. Een tik op de walvis of op Qamar laat je dier zitten waar het zit (`bij` in `plek.json`). Bij het binnenkomen zet de plek jij en Stip zonder zwemvest neer: `_jullie()` in `hoofdstuk28.gd` zet ze terug zoals de reis ze kent.

| ding | hoe het erbij kan staan |
|---|---|
| `boot` `binnen` `mast` | `boot#stil` · `#vaart` met lus. `binnen` is de andere kant van de boot, achter wie erin zit |
| `zeil` | `#slap` · `#half #bol`. Letters op `borden.zeil`, op een donkerblauwe baan |
| `vlag` | `#slap` · `#grijs` en `#blauw`, met lus. Letters op `borden.vlag`: alleen als ze waait |
| `meeuw` | `#zit #knipper #kijkt #roept` · `#vliegt` met lus |
| `touw` | eerst niets: `#slap #slap_licht` · `#strak` met lus · `#kaal` · `#kaalstrak` met lus. Letters op `borden.touw` |
| `oogbord` | eerst niets: `#dof #licht`, een bord van licht op het water. Letters op `borden.oog` |
| `nestkaart` | eerst niets: `#dof #licht`, het kaartje van Qamar over de rand van de boot. Letters op `borden.nest` |
| `haven` `torenvoet` | eerst niets: `haven#zwaait` met lus · `#kleiner #ver` · `torenvoet#` met lus |
| `rots` `rotsbord` | leeg hout, ook `#licht`. Letters op `borden.rots` |
| `schapen` | `#graast` met lus · `#kijkt` · `#mee` met lus (ze lopen met je op) |
| `toren` `deurbord` | `#schildpad #knipper #leeg` · `#wuift` met lus · `#wijst` · `#licht #uit` (de nacht). `bij_de_rots` hangt `boerdj` op `borden.deur`, dof |
| `trots` | de rots van de toren, met de trap: `#droog0` tot `6` |
| `water` `zee` | het water om de boot, en midden op zee ook ernaast: een kringetje. Voor vrij varen: `r.grapjes["water"] = r.sleep_vrij` |

- **De boot is van twee plekken.** `gereedschap/kunst/plekken/zee/boot.gd` tekent haar, en de steiger neemt haar daarvandaan (korter, en met de boeg naar links). Verandert er iets, bak dan allebei.
- **In de boot loopt niemand.** Met `"zitten": true` in `zee.json` blijven jij en Stip zitten waar jullie zitten, waar het kind ook op tikt. Precies op jezelf tikken lukt niet, want de rand van de boot hangt ervoor: wacht je op `dier:speler`, laat dan elke tik tellen (`_zwaai` in `hoofdstuk29.gd`).
- **Achter de mist:** `r.veeg("ajn", {"beeld": "ruit/walvis"})`, en daarna `ruit/walvis_open` (`onderdelen/spul17.gd`). De boog van zijn mond ligt precies achter de letter. Een tik in de damp, en geen veeg, geeft het signaal `tikje(punt)`: zo ziet het hoofdstukje dat het kind al een lichtje boven Ajn zet.
- **Aan de rots ligt de walvis laag** (houding `bult`): met zijn kop omhoog zit hij voor de trap, en Stip zegt juist: kijk, de trap.
- **Letters op een bord liggen boven alles,** ook boven de wolken. Hang ze pas op als je het bord ziet. `weer_wolken()` haalt ze zelf zolang weg.
- **Elke aanroep hier staat in een nagemaakt hoofdstukje:** `tests/nep/hoofdstuk29.gd` (op zee), `hoofdstuk27.gd` (de steiger) en `hoofdstuk30.gd` (de laatste nacht). `nepbouw.sh tmp/uit-nep28 28`, en dan `speel.mjs tmp/uit-nep28 --hoofdstuk 29`.
- **De walvis is een dier:** het verhaal wacht op `"dier:walvis"`, en niet op `"tik:walvis"`.
- **Een bootje uit `mistboot` kan al weg zijn** als het kind intussen heen en weer ging: bewaar het als `var b: Variant`.
- **De wolken houden geen tik tegen.** `mist.gd` luistert mee met de vinger, en de tik gaat gewoon door. Er zijn drie lagen: achter de rots, voor de rots, en over de boot (op de oren van Stip na).
- **De zee past aan zichzelf:** links en rechts sluiten op elkaar aan, want `stroom.gd` schuift de achtergrond rond. Teken in `achter.gd` dus niets in het water dat stil moet liggen.
- **De sleep** neemt zijn kleuren en zijn waterlijn uit `sleep`, `sleep_wolken` en `sleep_rots` in `zee.json`.
- **De meeuw is het hoogste dat Stip noemt.** Op een kleine tablet is er net plaats voor: zet je iets tikbaars lager dan rij 312, dan schuift ze buiten beeld. `test_zee_tikken.gd` tikt op elk stukje van alles wat Stip noemt, op vier maten.
- **Van dichtbij:** `zoom.vlag|zeil|bord|schapen|toren|nest|raam|deur|trap|oog|oogbord|touw|nestkaart|boot`. Van licht (vel `licht17`): `wolk schaap meeuwlucht nest`.
- **Geluid** (`gereedschap/geluid/zee.py`): de lagen `open_zee` en `zee_wolken` (die wisselen vanzelf mee), `adem_groot` (de walvis komt boven), `gorgel_walvis`, `gorgel_stip`, `druppel_plop`, `schaap`, `touw_strak`, `zeil_bol`, `wind_grijs`, `wolken_weg`, `plons_boot`, `klots`, `zee_zakt`.

### De rots onder de toren (`plekken/rots/`)
De plek van hoofdstukje 31 (verhaal 7, hoofdstukje 1), en even in de nacht van 35: een ochtend met dikke mist, recht van voren. In het midden de toren van heel dichtbij, met de hoge deur en haar bord; rechts de boot half op het zand, met Baba erin en een stuk walvis erachter; links een plas met de krab. Zoals hij in `plek.json` staat is de deur dicht. Uitgang: `trapgat`, door de deur.

```
await r.begin("rots", {"speler": "konijn@zwemvest", "maatje": "stip@zwemvest"})
Rots.zet(r)                               in de functie van je plek, elke keer: de mist hoort bij het beeld van nu
r.zet("baba", "rots/baba", {"plaat": "baba@zwemvest", "houding": "zit"})      in de boot, met de rand voor zijn poten
await Rots.duw(r)                         stap 1: de walvis duwt de boot nog een keer aan, met Baba erin, tot hij vastzit
var b := Rots.mistboot(r, "qaaf", 0)      een bootje in de mist: 0 links, 1 rechts van de toren. Is hij geroepen: Rots.zwaait(r, b). Als ze niet meer nodig zijn: Rots.mistboten_weg(r)
r.zet("nabil", "rots/nabil", {"plaat": "nabil@touw", "houding": "rolt"})      links van de trap.   r.zet("hond", "rots/hond", {"plaat": "hondje@touw", "houding": "trekt"})
Rots.mand_erbij(r)                        het tweede bootje brengt de mand
await Rots.open(r, false)                 stap 2: het knarst heel lang, het zeewier valt eraf, de deur gaat open, en het lampje staat op de tree. true = met het gouden belletje van hoofdstukje 21
r.zet("wachter", "rots/wachter", {"plaat": "wachter", "houding": "poot"})     hij zit in de deur, en daarna: zit, tree
Rots.touw(r)                              het touw van Nabil gaat de mist in, en de mand hangt eraan. Zet zijn houding eerst op "" (met `rolt` heeft hij geen touw omhoog)
Rots.in_de_mand(r)                        de wachter zit in de mand. Het is dezelfde "wachter", dus r.zeg werkt gewoon
await Rots.mand_omhoog(r)                 ruk voor ruk omhoog, tot hij naast het bord hangt: daar zegt hij zijn zin over het lampje
await r.krijg("lampje", "lampje")   Rots.lampje_weg(r)   await Rots.mand_weg(r)      en dan verder, de mist in. Daarna is er geen wachter meer op deze plek
Rots.is_open(r) -> bool

await r.begin("rots", {"avond": true})   Rots.nacht(r)      35, stap 4: helder, de deur open, een hoop zeewier voor de trap, en het bordje. Baba, jij en Stip: hoop, hoop_speler, hoop_maatje
await r.roetsj(["baba", "speler", "maatje"], {"blijft": true})   await Rots.in_het_wier(r)      de baan (`roetsj` in rots.json) begint in de deur en houdt op in de hoop.   Rots.treebord(r): ard geeft licht
```

| ding | hoe het erbij kan staan |
|---|---|
| `torendeur` | `#dicht` (er valt een streepje licht onderdoor) · `#kraakt0 #kraakt1` · `#wier_valt0` tot `2` · `#kier #half`. Is ze open, dan is dit `niets` |
| `opendeur` | eerst niets: `#0`, met de treden en de leuning erachter. Een eigen ding zonder grapje: een tik gaat dan naar wie erin zit, of naar binnen |
| `torenbord` | leeg hout, ook `#licht`. Letters op `borden.deur` |
| `zeewier` `wierplukje` | een pluk naast de deur: `#hangt0 #hangt1` om en om · `#valt0` tot `2`. Na een tik ligt hij op de steen, en is het `wierplukje#0 #plets` |
| `lampje` | eerst niets: `#0 #1` met lus · `#bel0 #bel1` |
| `mand` `touw` | eerst niets: `mand#los` · `#vast` (aan het touw; dezelfde plaat als `wachter@mand/leeg`) · `touw#0`. Het touw boven de mand tekent `Rots.touw()` zelf |
| `walvis` | `#0` tot `2` om en om · `#blaast1` tot `3` |
| `plas` | `#krab #knipA #knipB #loop #leeg` |
| `boot` `binnen` `mast` | die van op zee, 120 lang, met de boeg naar links en het zeil opgerold |
| `raam_onder` `raam_boven` | `#0` niets te zien · `#1` tot `3`: er glijdt iets over het glas |
| `treebord` `wierhoop` | alleen in 35, eerst niets: `#dof #licht`, letters op `borden.tree` · `#0 #plat` |

- **De toren is die van op zee** (`plekken/zee/rots.gd`), 2,6 keer zo dichtbij: dezelfde banden, dezelfde boog om de deur, hetzelfde bord. De deur is daar petrolblauw; van dichtbij is er vooral grijs hout over, met resten van die verf.
- **De mist** is `Zeemist` van op zee (een laag, `voor`): om de toren en de rots houdt `Rots.mist()` een gat open. Boven in het beeld lost de toren op in de achtergrond zelf (`achter.gd`, `dicht()`), ook boven rij 0.
- **Naast jou en Stip staan er hoogstens twee dieren.** Komt de wachter erbij, dan is Baba er een te veel: `r.zoom("deur")`, en dan `r.weg("baba")`. Is de mand weg, dan zit hij er weer. Het hondje heet `hond`, want zo weten de proeven dat het klein leven is.
- **Doe de uitgang op slot tot de mand weg is:** `r.sluit("trapgat", "dicht_eerst_het_bord")` meteen na `r.begin`, en `r.open("trapgat")` voor `r.naar("trapgat")`. Anders loopt een kind bij de eerste tik zo door de dichte deur, en gaat een tik op de wachter naar binnen.
- **De wachter staat onder `precies`** (`plek.gd`): elk stukje van zijn plaat telt, ook zijn bril, en een tik op hem gaat niet naar binnen.
- **Een tik op de deur is ook het zeewier dat eraan hangt en het bord:** wacht op `tik:torendeur` en `tik:torenbord`. De mand is `tik:mand`; zit de wachter erin, dan `dier:wachter`.
- **Van dichtbij:** `zoom.bord|deur|mand|boot|raam|tree`, en in hoofdstukje 31 `hallo` (de wachter, de mand, en jullie ervoor, op elke maat, maar niet de boot: Baba is dan even van de plek) en `hijs` (een stukje hoger, als de mand omhooggaat). Van licht (vel `licht21`): `toren` (boerdj) en `zomerzon` (sajf, voor het trapgat).
- **Geluid** (`gereedschap/geluid/rots.py`): de laag `rots`; `deur_kraakt torendeur_open wier_plets wier_plof walvis_pfff boot_schuurt touw_hijst`. De krab klikt met `krab_klik` van de schelpen.
- **De proeven:** `test_rots.gd`, `test_rots_verhaal.gd`, en `test_rots_tikken.gd`, die op vier maten tikt op elk stukje van alles wat Stip noemt.

### De steiger (`plekken/steiger/`)
De plek van hoofdstukje 27 en 28 (verhaal 6, hoofdstukje 2 en 3): overdag, met nevel, recht van voren getekend. Links de hoge paal, in het midden de boot met haar boeg naar links, rechts het tafeltje van Nabil en de open deur van de zeepoort. Zoals hij in `plek.json` staat is het hoofdstukje 27: de boot op haar blok. Uitgang: `zeepoort`, door die deur. Naar zee ga je met `r.ga` (na `vaart_weg`).

```
r.zet("nabil", "steiger/nabil", {"houding": "schrijft"})      op een kistje achter zijn tafeltje, dus zijn gezicht is vrij
await Steiger.bonk(r)                     Qamar vliegt tegen de mast. Dan r.zet("ooievaar", "steiger/qamar", {"plaat": "ooievaar@lus"}): links van de boot, en ze is Qaaf
r.verschijn("qaaf", "qamar", true)        de letter komt precies over haar heen (punt `qamar`), met zijn lichtjes op de sterretjes, en blijft daar liggen (`"blijft": true` in de json). Zet haar dan op houding lus: anders telt een kind er vier
await r.veeg("haa_dik", {"beeld": "ruit/honing"})      het beslagen glas van de honingpot, met de honing erachter (vel spul16). Daarna Steiger.plop(r)
Steiger.honing(r)                         de pot op zijn krukje, met een beslagen deksel.   await Steiger.plop(r): het springt los.   Steiger.kaartje(r): sjoekran hangt eraan.   Steiger.honing_weg(r)
r.zet("ooievaar", "steiger/qamar_paal", {"plaat": "ooievaar", "houding": "een_poot"})      op het plankje.   Dan r.beeld("nestkaart", "nestkaart"): het kaartje aan haar poot
await Steiger.glijdt(r, f)                de boot glijdt het water in, met haar letters; de golf wipt de mand om. f() als hij omligt: laat dan het hondje rollen (hond_rolt)
Steiger.kist_erbij(r)   await Steiger.rommelt(r)      iets groots onder een doek, achter het tafeltje. rommelt() gaat ook over de kist van 28
r.zet("hond", "steiger/hond_mand", {"plaat": "hondje", "houding": "zit"})      het hondje in zijn mand. In 28: hond_mand28; naast Nabil: hond_nabil

Steiger.dag_van_het_touw(r)               hoofdstukje 28: zet alles klaar, in de functie van de plek
Steiger.borden28(r, "kalb")               en de letters die er al wakker zijn. Het laatste: wat het kind op de mand schreef
r.zet("nabil", "steiger/nabil28", {"houding": "bang"})      achter de lijn van krijt. Jij en Stip staan op speler28 en maatje28
await Steiger.open(r)                     de sleutel, krak, en de kist is open: het touw, en Moenier met een noot
await Steiger.touw(r)   Steiger.aan_de_boeg(r)      het touw op de planken, en dan vast aan de boot.   Steiger.petkaart(r): het kaartje aan de pet van Nabil
await Steiger.vaart_weg(r)                de boot glijdt de nevel in, en alles wordt wit. Zet jou en Stip eerst op boot_speler en boot_maatje, met konijn@zwemvest en stip@zwemvest, houding zit
await Steiger.dana(r)                     ze springt, met haar gouden bal (ook bij een tik op het water)
```

| ding | hoe het erbij kan staan |
|---|---|
| `boot` `mast` `zeil` | `#blok` · `#glijdt0 #glijdt1` · `#water`; de boot ook `#blok_licht #water_licht`: het bordje op de boeg geeft licht. Op het blok: `borden.zeil` en `borden.boeg`; in het water `zeil28` en `boeg28` |
| `paalbord` `nestkaart` | leeg hout, ook `#licht`; letters op `borden.paal` · eerst niets; letters op `borden.nest` |
| `honingpot` | eerst niets: `#dicht #damp #wip #open` · `#kaart`, letters op `borden.kaartje` |
| `mand` `mand28` | `#0` en `#1` om en om: het kussen ademt · `#zucht #om` · `#leeg #licht`. Letters op `borden.mand` · bij Nabil in 28, eerst niets; letters op `borden.mand28` |
| `lijst` | gewoon · `#krast0 #krast1` |
| `schelpenmand` | gewoon · `#wip1 #wip2`. Een tik: `r.grapjes["schelpenmand"] = r.schelpen_vrij` |
| `toeter` | op de ton, eerst niets: `#0 #stoot0 #stoot1` |
| `kistdoek` | eerst niets: `#0 #rammel0 #rammel1` |
| `kist` `krijtlijn` | eerst niets: `#dicht #licht #rammel0 #rammel1 #sleutel #kier` · `#open` (met het touw) `#muis` (en Moenier) `#leeg` · `#muis_kauwt` met lus (het touw is eruit). Letters op `borden.kist` |
| `sleutel` | aan de haak, eerst niets: `#0 #links #rechts` · `#licht` en `#weg`: alleen het bordje. Letters op `borden.sleutel` |
| `petkaart` | eerst niets, ook `#licht`: het hangt boven Nabil op `nabil28`. Letters op `borden.pet` |
| `touw` `plons` `dana` | eerst niets: `#rol #boeg` · `#0` tot `3` · `#0` tot `5` |

- **De boot is die van op zee** (`gereedschap/kunst/plekken/zee/boot.gd`, van daar geladen): 120 lang, met de boeg naar links. Verandert hij daar, bak dan ook de steiger opnieuw.
- **Het zeil heeft een donkerblauwe baan:** op wit zie je gouden letters niet.
- **Naast jou en Stip staan er nooit meer dan Qamar en Nabil.** Het hondje, Moenier en Dana zijn klein leven. Wat bij 27 hoort gaat weg in 28 (`Steiger.VAN_28`): het tafeltje, de lijst, de schelpen en de ton met de toeter.
- **Raa en Baa van *qaarib* mogen niet goud zijn zolang Qaaf nog slaapt** (`grof.txt`): begin met Baa dof. Op *sjoekran* wordt Sjien eerder goud dan Kaaf en Raa.
- **In een hoofdstukje heet ze `ooievaar`** (`r.zet("ooievaar", "steiger/qamar_paal", ...)`): zo heet ze ook in `zinnen.json`, en dan beweegt haar snavel als ze praat. Op de mand staat wat het kind koos: `Staat.heeft("mand_kalb")`, en anders *qalb*.
- **Aan het slot van 27 staat Qamar op `qamar_vooraan`,** naast Stip, en niet op haar paal: boven de paal is er geen plaats voor de letters die zwaaien (`test_slot_2.gd`).
- **Een houding `honing` heeft zijn eigen potje:** zet `honingpot` dan zolang op `niets`.
- **De sleutel en de toeter hangen en staan voor de open deur** naar de zeepoort. Die uitgang noemt ze in `laat` (`plek.gd`): een tik erop is voor hen, en niet voor de deur. Een ding dat los in een uitgang staat hoort daar altijd bij.
- **Een tik telt op wat je ziet.** De haak zit in de plaat van de sleutel, dus een tik op de haak is er een op de sleutel. Het onderste puntje van de knijper aan de pet is Nabil, en het touwtje van het nestkaartje begint bij de poot van Qamar: wacht daar ook op `dier:qamar`.
- **Op een tablet** valt de top van de mast buiten beeld, tot en met de stok; het zeil zelf zie je helemaal, en Qamar op haar paal net.
- **Van dichtbij:** `zoom.zeil|boot|paal|honing|mand|lijst|qamar|qamar_paal` en `zeil28|boot28|kist|sleutel|pet|mand28|nest`. Van licht (vel `licht16`): `buiging ooievaar bootje hart hond` en voor 28, ook op zee, `touwrol kistopen oog potenvast sleutel walvis`.
- **Geluid** (`gereedschap/geluid/steiger.py`): de laag `steiger`; `klepper klepper_kort klepper_ver mast_bonk boot_klopt boot_glijdt mand_zucht mand_om hond_blaft kist_rommelt sleutel_rinkelt slot_krak touwkist_open touw_rolt krijt kaart_wappert`. De snavel is uitgerekend: een echte ooievaar mag er zo voor in de plaats.


### Het trapgat (`plekken/trapgat/`)
De plek van hoofdstukje 31 (vanaf stap 5), 32 en 33 (verhaal 7): de toren van binnen, recht van voren, schemerig. Een tekening, twee verdiepingen: `onder` met de deur van de zomer, en `half` met het raam in de regen, de trommel en het warme luikje. Wat op de andere verdieping hoort is weg uit beeld en niet aan te tikken, maar onthoudt hoe het erbij stond. De klasse heet `Torentrap`: `Trapgat` is het spelletje. Uitgangen: `wachterskamer` en `lampdeur` (links, omhoog) en `rots` (rechts, omlaag); een hoofdstukje kent er steeds maar een van elk.

```
Torentrap.zet(r, "onder")                in de functie van de plek, elke keer, en voor je letters ophangt. "onder" = 31, "half" = 32. Liep het kind daarna de trap op of af, dan blijft dat zo
if Torentrap.waar(r) == "half": r.opschrift("raam", "matar", ...)      letters alleen op de borden van deze verdieping
Wacht het verhaal op iets van de andere verdieping, zet dan ook de hints en de vraag van je taken om, zeg r.wachten.opnieuw(), en hang een pijl bij de trap: r.wereld.hang_pijl("trapop", vlak) (hoofdstuk32.gd, _wacht_op_de_trap)
r.grapjes["trapaf"] = Torentrap.loop.bind(r, "onder")      32: terug naar de zomer. Daar: r.grapjes["trapop"] = Torentrap.loop.bind(r, "half"). De functie van de plek loopt dan nog een keer
r.grapjes["trapgat"] = r.trapgat_vrij    r.grapjes["trommel"] = r.druppels_vrij    en net zo voor `glas`
await Torentrap.zomer_open(r)            31. Dan r.zet("baba", "trapgat/baba_zomer", {"plaat": "baba@dicht", "houding": "zit"}), en r.mand_voorbij("raam", {...})
Torentrap.sabirbord(r)                   een bordje onder Sabir; dan r.opschrift("sabir", "saabir", "alles")
await Torentrap.golf(r)                  32: een windvlaag en een golf. Dan Baba als baba@dun
await Torentrap.spoor_weg(r)   Torentrap.spoor(r)      de regen veegt het spoor van het glas; het kind schreef het terug
await Torentrap.klappert(r)   tik(r)   tok(r)          het raam; een druppel op het glas (dun), en een op de trommel (dik)
await Torentrap.raam_dicht(r)            klap, en het is stil: geen regen naar binnen, geen druppels meer, en een andere laag geluid
await Torentrap.luik_open(r)   luik_dicht(r)   Torentrap.bord_mee(r)      Baba steekt het bordje bij zich. Haal de letters zelf weg, en hang ze niet meer op
await Torentrap.zon(r)                   de mist trekt op: een baan zon over de vloer
Torentrap.zonder_trommel(r)              33: Baba nam hem mee
```

| ding | hoe het erbij kan staan |
|---|---|
| `trapgat` | het donkere gat boven je hoofd: gewoon · `#1 #2`: er gaat een licht rond |
| `slak` | Sabir met het stuk richel waar hij op rust: gewoon · `#kijkA #kijkB #krult #in1 #in2 #wiegA #wiegB #letter #lichtje` · `#weg`: alleen de richel |
| `raam` | wat je buiten ziet: `#mist` en `#regen` met lus · `#zon` |
| `raamlijst` | de lijst met het glas: `#dicht` · `#open`, `#openspoor`, `#openspoor1` (half weg) · `#spoor` (dicht) · `#klap0 #klap1` |
| `regent` `plas` `zonstreep` | druppels die naar binnen waaien, met lus · gewoon, `#1 #2` · eerst niets |
| `trommel` | met zijn stok, het krukje en een druppel die valt (met lus) · `#stil` · `#tok0 #tok1` |
| `trommelbord` `raambord` `luikbord` `zomerbord` | leeg hout, ook `#licht`; `luikbord#weg`. Letters op `borden.trommel`, `.raam`, `.luik` en `.zomer` |
| `zomerdeur` `luikje` | `#dicht #kier #open` · `#dicht` en `#open` met lus, `#wip` |
| `glas` `plank` `trapop` `trapaf` `sabirbord` | `sabirbord` is eerst niets |

- **Sabir en de trommel zijn hier dingen,** geen dieren: `"tik:slak"`, `"tik:trommel"`, `r.verschijn("saad", "slak")` en `r.verschijn("taa_dik", "trommel")`. Zo telt een tik op de richel en op het krukje ook. Hun plaat komt bij het bakken uit `spel/beeld/dieren/slak.png` en `trommel.png`: verandert die, bak dan het trapgat en de lampdeur opnieuw. De proef vergelijkt het vak van de letter.
- **De mand komt tussen `raam` en `raamlijst` door omhoog.** `raam` is daarom precies de opening, en `raamlijst` ligt ervoor.
- **De treden links en rechts horen op allebei de verdiepingen.** Zet je een uitgang open, dan is een tik daarop voor de uitgang.
- **Van dichtbij:** `zoom.gat|slak|zomer|zomerbord|raam|raambord|trommel|luik`, en `daad`: het bord van de zomer met de lucht erboven (hoofdstukje 31, daar kijkt Daad om de hoek). Van licht (vel `licht22`): `regenwolk kat`. Achter het natte raam (vel `spul22`): `r.veeg("saad", {"beeld": "ruit/toren"})`.
- **Twee verdiepingen, een plek:** wacht het verhaal boven op iets, en is het kind beneden, dan is dat ding er niet. `hoofdstuk32.gd` laat zijn taken dan op `tik:trapop` wachten (`_wacht_op_de_trap`), en elk stuk loopt eerst de trap op.
- **Geluid** (`trapgat.py`): de lagen `trapgat` en `trapgat_regen` (die wisselen vanzelf), `tik_glas` (dun) en `tok_groot` (dik), `raam_klappert raam_klap golf_raam plets ruit_tikt slak_kijkt warm_puf warm_zoemt`.

### De deur van de lamp (`plekken/lampdeur/`)
De plek van hoofdstukje 34 en het begin van 35 (verhaal 7): twee beelden in een plek. `trap`: de laatste treden in het donker, van rechts naar links omhoog, met een streep op de muur, een bord en een pijl. `deur`: een deur van oud koper met het oudste bord van de stad, links een muur vol krijt, rechts drie haakjes onder elkaar, en boven het bord een rond raam. Uitgang: `trapgat` (rechts, de trap af). Door de deur brengt het verhaal je zelf: `await r.naar("lamp")`, na een tik op `lampdeur`.

```
await r.begin("lampdeur", {"staplek": "speler_trap"})
Lampdeur.zet(r, "trap")                  in de functie van de plek, elke keer, en voor je letters ophangt: "trap" = 34, "deur" = 35. Na naar_boven() blijft het de deur. Lampdeur.waar(r) zegt welke
r.zet("baba", "lampdeur/baba_trap", {"plaat": "baba@wachter"})
await Lampdeur.zafir(r)                  hij zoemt de trap op, en licht bij. Nu pas: r.opschrift("lijn", "chatt", ...)
await Lampdeur.lijn_brandt(r)            de streep loopt met de trap mee omhoog
Lampdeur.pijl_gloeit(r)                  dan r.opschrift("pijl", "ilaa", "alles")
await Lampdeur.naar_boven(r)             het doek even dicht; de functie van de plek loopt nog een keer
r.opschrift("lamp", "daw", [1, 2])       r.zet("wachter", "lampdeur/wachter_krijt", {"plaat": "wachter@bril", "houding": "krijt"})
await Krijtmuur.hier(r).verschijn(1.7)   de streep komt boven, en wordt letters: een woord na het andere. Zet .tot = 0 in de functie van de plek, dan is de muur eerst leeg
await Lampdeur.rijen(r)                  om de beurt: alle woorden met een lichtje, alle zonder.   Een tik op de muur doet vanzelf brokkelt(r)
Lampdeur.hang_op(r, 0, "arnab")   hang_op(r, 1, "qitt")   hang_op(r, 2)      een bordje met letters, of een leeg.   haal_af(r, 2)
await r.verschijn("saad", "slak")        en dan met zijn lichtje: r.verschijn("daad", "slak_daad", true)
await Lampdeur.schijnt(r)   deur_open(r)   Lampdeur.lamp_aan(r)      35. Erachter: een paar treden, glas en de nacht
```

| ding | hoe het erbij kan staan |
|---|---|
| `lijn` `treden` | `#0` (dof) tot `#4` (helemaal) · gewoon, `#licht` |
| `lijnbord` `pijl` `lampbord` | leeg hout, ook `#licht`; `lampbord#schijnt` met lus. Letters op `borden.lijn`, `.pijl` en `.lamp` |
| `haak_0` tot `haak_2` | `#leeg` · `#bord` · `#licht`. Letters op `borden.haak_0` tot `haak_2` |
| `lampdeur` | `#dicht #bonk #kier #half #open` · `#openlicht`: de lamp brandt |
| `rondraam` | `#avond` met lus (een meeuw) · `#haven0 #haven1` · `#nacht` |
| `slak` | als in het trapgat, op een richeltje aan de deurpost |

- **De letters liggen boven het donker** (`torenlicht.gd`, Z 2990). Hang `lijn` en `pijl` dus pas op als je dat bord ziet, anders zweven er letters in het zwart.
- **Donker is nergens zwart:** de streep, het bord, de pijl en de onderste treden krijgen vanaf het begin een beetje licht, en wie er staat ook. Zo ziet een kind waar het kan tikken.
- **De muur vol krijt** (`krijtmuur.gd`) tekent *daw'* met het lettertype van het spel, zestien keer, met en zonder lichtje. Zonder lichtje is het geen ander woord uit de bank. Klinkertekens staan er niet bij.
- **Drie haakjes onder elkaar,** en niet naast elkaar: zo is elk bordje op een smalle telefoon te lezen (lettermaat 19 en hoger).
- **Van dichtbij:** `zoom.trap|lijn|pijl|deur|lampbord|raam|muur|haken|haak_2|slak`. Van licht (vel `licht24`): `lijn pijlomhoog goudenpuntje`.
- **Geluid** (`lampdeur.py`): de laag `lampdeur`, en `hommel_ver lijn_loopt lijn_glim krijt_brokkelt krijt_glimt koper_bonk koper_open bord_schijnt`.
- **Allebei de plekken in een echte browser:** `tests/nep/hoofdstuk34.gd` roept alles hierboven een keer aan. `nepbouw.sh tmp/uit-nep33 33`, en dan `speel.mjs tmp/uit-nep33 --hoofdstuk 34`. De proeven: `test_trapgat_plek.gd`, `test_lampdeur_plek.gd` (samen in `torenproef.gd`) en `test_verhaal_7_toren_*.gd`.

### De kamer van de wachter (`plekken/wachterskamer/`)
De plek van hoofdstukje 33 (verhaal 7, hoofdstukje 3): een ronde kamer hoog in de toren, laat in de middag, recht van voren getekend. Links de deur naar de trap en de trommel op zijn krukje, aan de wand de plank en de brillendoos, in het midden het bed (een halve schelp), rechts het raam met het rolgordijn, en vooraan een bobbelig kussen. Zoals hij in `plek.json` staat is er alleen nog een krukje, en geen trommel. Uitgang: `trapgat`, door de deur links.

```
r.zet("baba", "wachterskamer/baba_trommel", {"plaat": "baba@trommel"})      Wachterskamer.trommel_neer(r)      hij zet hem op het krukje
r.zet("baba", "wachterskamer/baba", {"plaat": "baba@rand", "houding": "zit"})      en gaat op het kussen zitten.   Staat hij op: baba_sta, gewoon als baba
await Wachterskamer.mand_komt(r)   mand_trekt(r)      de mand voor het raam, met de wachter erin; hij heeft een poot op de vensterbank, en de mand wil door omhoog. Als hij dan praat hangt hij stil
await Wachterskamer.tok(r)                  tok, tok, tok. tok(r, 1) is een keer
await Wachterskamer.mand_zakt(r)   rolt_binnen(r)      het touw staat stil; hij springt van de vensterbank naar `wachter`, en de lege mand zakt weg
Wachterskamer.schaduw(r)                    de reuzenschaduw op de muur; met false is hij weg. Het geluid erbij: hommel_schaduw, en van dichtbij hommel_zoemt
var h := Wachterskamer.zafir(r)             hij zit op de vensterbank. await h.vliegt(Wachterskamer.punt(r, "zafir_trommel")): hij hangt waar het lichtje landt.   zafir_bordje(r)
r.verschijn("taa_dik", "trommel")           en dhaa_dik: precies over de trommel en zijn stok
r.grapjes["gordijn"] = Wachterskamer.gordijn_om.bind(r)      om de beurt omlaag (weg zon, weg schaduw) en op. Zelf: await gordijn(r, true)
r.grapjes["trommel"] = r.druppels_vrij.bind("kamer")         druppels vangen, op een dienblad
r.zet("wachter", "wachterskamer/wachter_baba", {"plaat": "wachter"})      vlak voor Baba
await Wachterskamer.doos_open(r)   bril(r)      een wolk stof en een bosje dat blijft liggen; en later: plof, zijn bril zakt op zijn neus (de plaat wordt wachter@bril)
await Wachterskamer.lichtjes(r)             de lichtjes van Jaa gapen onder het bord van de plank, huppen eraf en slapen in het stof
await Wachterskamer.van_het_kussen(r)   op_de_plank(r)      het kleed glijdt weg: het kussen was de snoepdoos. En die vliegt naar het lege plekje
await Wachterskamer.snoep(r)                het deksel springt open, en iedereen krijgt een snoepje. Nog een: snoep(r, ["speler"]). Daarna Stip als stip@snoep
```

| ding | hoe het erbij kan staan |
|---|---|
| `trommel` | het krukje, de trommel en zijn bord samen: `#kruk` (zo begint het) `#kruk_licht` · gewoon, `#licht` · `#tok0 #tok1`, `#licht_tok0 #licht_tok1` · `#drup`. Letters op `borden.trommel` |
| `gordijn` | leeg hout aan de rol, ook `#licht` · `#zakt #laag`. Het bord blijft hangen waar het hangt. Letters op `borden.gordijn` |
| `brillendoos` | gewoon, ook `#licht` · `#links #rechts` (hij zwaait) · `#pof #open`. Letters op `borden.doos` |
| `plank` | gewoon, ook `#licht` · `#stof1 #stof2`. Letters op `borden.plank` |
| `snoepdoos` `slaaplichtjes` | eerst niets: gewoon, ook `#licht` · `#kier #kier_licht` · `#open`, letters op `borden.snoep` · eerst niets: `#gaapt`, en met lus slapen ze |
| `kussen` | gewoon · `#plat` · `#glijdt #doos #kleed` |
| `raam` `uitzicht` `mand` | het kozijn met de vensterbank, en de muur eromheen; `#meeuw1` tot `4` (die vliegt langs bij een tik) · de zee en de stad, `#0` tot `3` met lus · eerst niets: de lege mand |
| `schaduw` `zonlicht` | eerst niets: `schaduw` met lus · `niets` als het gordijn dicht is |
| `slak` `zafirbord` | Sabir, zoals hij gewoon zit · `#in` · eerst niets, ook `#licht`; letters op `borden.zafir` |
| `bed` `dienblad` `deur` | `#links #rechts #half` · `#drup1` tot `3` · `#open #dicht` |

- **Alles achter elkaar in een echte browser:** `gereedschap/spel/nepbouw.sh tmp/uit-kamer 33kamer`, en dan `speel.mjs tmp/uit-kamer --hoofdstuk 33`. Het script is `tests/nep/kamer33.gd`: elke aanroep hierboven staat erin, in de volgorde van het verhaal.
- **Een tik op de bril telt.** Die zit helemaal boven op zijn kop, en bij een dier telt de rand van zijn plaat anders niet mee. Daarom staat er `"precies": ["wachter"]` in `plek.json`: bij hem telt elk stukje van de plaat (`wereld.gd`). Wacht op `"dier:wachter"`.
- **Zafir is geen ding:** een tik op hem is er een op het raam, en dat is wat Stip bedoelt. Hangt hij bij de trommel, vang de tik dan op in `r.wereld.eerst`, zoals bij Zayn in hoofdstukje 18.
- **De reuzenschaduw doet wat Zafir doet:** dat staat in `verhaal/hoofdstuk33.gd` (`_schaduw_mee`), en niet in de plek. Hoe verder hij van het raam is, hoe vager; bij de trommel is er geen schaduw. Vliegt Zafir ergens anders in deze kamer, neem die functie dan mee.
- **De mand hangt tussen het uitzicht en het raam.** De plaat van het raam heeft de muur erboven en eronder bij zich: zo verdwijnt de mand achter de muur. Verandert de muur in `kamer.gd`, bak dan gewoon opnieuw: het is dezelfde tekening.
- **De trommel en Sabir komen bij het bakken uit `beeld/dieren/`** (`trommel.png`, `slak.png`, `wachter@mand.png`), en de schaduw uit `onderdelen/figuren20.gd`. Veranderen ze daar, bak dan ook deze kamer.
- **De lichtjes van Jaa slapen naast het ronde plekje,** want daar komt de doos. De doos is daarom smaller dan de plank.
- **Het vlak van het gordijn begint hoog op de muur** (rij 32): zo schuift een kleine tablet niet te ver, en staat het raam er heel op.
- **Letters op een bord liggen boven alles,** ook boven de reuzenschaduw en boven een snoepje. Hang die van `snoep` pas op na `op_de_plank()`, en die van `zafir` na `zafir_bordje()`.
- **Van dichtbij:** `zoom.trommel|raam|gordijn|schaduw|doos|plank|snoep|bed|wachter|kussen|deur`. Van licht (vel `licht23`): `bril opdeplank snoepje`.
- **Geluid** (`gereedschap/geluid/wachterskamer.py`): de laag `wachterskamer`, en `trommel_neer trommel_tok katrol mand_plof schild_rolt hommel_schaduw hommel_zoemt gordijn_rolt doos_zwaait doos_springt bril_plof schelp_wiebelt plank_stof lichtjes_gapen lichtjes_huppen kleed_glijdt kussen_pof snoepdoos_wip snoepje slak_in druppel_tik`.

### De lamp (`plekken/lamp/`)
De plek van hoofdstukje 35 (verhaal 7, hoofdstukje 5), stap 2 tot en met 4: een ronde kamer van glas boven in de toren, met de zee en de hele stad eromheen. Recht van voren. In het midden de grote lamp met haar wiel, links de kan met olie, rechts het trapgat met de koperen leuning. Het is er **altijd nacht**: `r.avond = true`. Er is geen uitgang: het verhaal brengt je er, en over de leuning weer weg.

**Aan is geen tweede tekening.** De plek wordt een keer getekend, met twee soorten licht: `avond.png` is het donker, en `achter.png` is hetzelfde in het licht van de lamp. Het spel laat altijd het donker zien, en legt er een baan van het andere overheen die ronddraait (`baan.gdshader`, door `lamplicht.gd`). Wat in de baan ligt krijgt zijn kleuren.

```
r.avond = true;  r.zet("baba", "lamp/baba", {"plaat": "baba@wachter"});  await r.begin("lamp", {"avond": true, "maatje": "stip@bordje"})
Lampkamer.zet(r, thuis)              in de functie van de plek, ELKE KEER: het licht hoort bij het beeld van nu. thuis = de letters waarvan het bootje al binnen is
await Lampkamer.wachter_eraf(r)      de wachter klimt van de rug van Baba, en loopt naar de lamp (dier `wachter`, plaat wachter@bril)
await Lampkamer.olie(r)              hij pakt de kan, giet, en zet hem terug
await Lampkamer.vlam(r)              een lucifer, en een vlammetje niet groter dan de stip van Stip
await Lampkamer.gaat_aan(r)          na de tik op `wiel`: het komt los, het glas pakt de vlam op, en er schijnt een baan over de zee. De laag geluid wordt `lamp_draait`
await r.lampje({"groot": true, "bij": Lampkamer.straat.bind(r)})      elke letter zet een straat aan, ook achter het spelletje
Lampkamer.stad_aan(r)                alle zeven straten, een voor een
await Lampkamer.aan_het_glas(r)      het beeld dooft even, en jullie staan aan het glas: lamp, wiel, kan en leuning zijn weg, en de baan komt van achter jullie. Zet Baba en de wachter daarna op glas_baba en glas_wachter
var l := await r.schrijf_een_van(nog, "hoofd", "lucht", [...])         het glas is het tekenvlak
await r.over_zee(l, r.kade["letters"][l])                              de letter vliegt naar zijn bootje
await Lampkamer.draait_bij(r, l)     de baan zoekt het bootje op, en het komt dichterbij, met wat er aan dek ligt. Dan r.zoom("boot_" + l), en r.zoom("")
await Lampkamer.vaart_binnen(r, l)   het vaart naar de kade, en de baan gaat mee. In elke volgorde
await Lampkamer.terug(r)             weer bij de lamp
Lampkamer.leuning(r)                 een glimp over de leuning.   await r.roetsj(["baba", "speler", "maatje"])      de baan staat in lamp.json
r.grapjes["wiel"] = r.lampje_vrij.bind(true)   r.grapjes["glas"] = r.glas_vrij      als de les geweest is, na Lampkamer.zet
```

| ding | hoe het erbij kan staan |
|---|---|
| `lamp` | `#uit` · `#vlam` · `#aan` met lus · `#glim` (haar grapje). Aan het glas: `niets` |
| `wiel` | een trommel met donkere ruitjes. Hun achtentwintig kleuren, en hoe ze draaien, tekent `lampwiel.gd`, in de kleuren van `LampBeeld.kleur(nr)`. `Lampkamer.wiel(r)` = een zwieper |
| `kan` | gewoon · `#druppel` |
| `leuning` | met de bovenste tree · `#0` tot `#7`: een glimp die naar beneden loopt |
| `glas` | de spijlen. Een tik op de ruit ernaast telt ook. `#aan` = jullie staan aan het glas en de lamp brandt; het ziet er hetzelfde uit |
| `nest` | het nest van Qamar op het dak, door de koepel gezien. Alleen op een telefoon in beeld |

- **De stad** (`gereedschap/kunst/plekken/lamp/stad.gd`), van links naar rechts: het strand met de hut van de beer, de strandpoort, de poort van de kade met de haven ervoor, het plein, de grote trap met de leeszaal, de markt, de heuvel met de tuin, de zeepoort, de brug, de goudsmid, en de berg met de bel. Verschuif je een huis, haal de raampjes in `lamp.json` (`straten`) dan opnieuw uit `Stad.straten()`; `test_de_straten` kijkt of er echt een raam zit.
- **Er staan geen letters op de huizen,** want naast elkaar zouden ze een woord kunnen worden. In het spelletje staat er steeds maar een.
- **Het spelletje met de grote lamp tekent deze stad ook** (`ui/lampzee.gd`), met dezelfde raampjes en dezelfde haven: zo verspringt er niets. Is de plek er niet, dan tekent het zijn eigen rij daken.
- **Het licht op wie er staat** gaat niet met `lichtje()` in `plek.gd`, want dat staat vast. `LampLicht` zet het in de materialen van de wereld (`_materialen`), elke keer als het verandert.
- **Wat buiten is ligt op laag 0,** na `lamplicht` en voor `glas`: anders ligt een bootje voor de spijlen. `Lampkamer` regelt dat; gebruik dus niet zelf `r.zet_bootje` of `r.vaart_binnen` op deze plek.
- **Het flitst nooit:** er komt om de negen tellen een baan langs, en het wordt nooit ineens licht. Laat dat zo.
- **Vegen telt.** Aan een wiel wil je draaien: een veeg over het wiel of langs de leuning is een tik erop, ook als hij ernaast begint (`lampwiel.gd`).
- **De bootjes** (vel `bootjes25`): `slingers` `trommel` `lampionnen` `oma`, in het donker, met hun lantaarn; ze liggen van rechts naar links als saad, taa_dik, dhaa_dik, daad. De kade mag ze ook gebruiken: `Platen.plaat("bootjes", "boot/oma#0")`.
- **Van dichtbij:** `zoom.lamp|wiel|kan|leuning|stad|boot_saad|boot_taa_dik|boot_dhaa_dik|boot_daad`. Van licht (vel `licht25`): `havenmaan` (*'alaa chajr*) en `handgrond` (*ard*).
- **Geluid** (`gereedschap/geluid/lamp.py`): de lagen `lamp` en `lamp_draait`; `glas_tik wiel_kraakt wiel_ratelt olie_klotst olie_giet vlammetje lamp_gaat_aan leuning_ting bootje_trommelt bootje_zoemt`. Duurt een rondje van de lamp anders, verander dan ook `RONDJE`.
- **Alles achter elkaar, in een echte browser:** `nepbouw.sh tmp/uit-nep35 35`, en dan `speel.mjs tmp/uit-nep35 --hoofdstuk 35` (`tests/nep/hoofdstuk35.gd`). De proeven: `test_lamp.gd` en `test_lamp_verhaal.gd`.

**Hoofdstukje 35** (`verhaal/hoofdstuk35.gd`), het slot van het hele spel, gaat langs zes plekken: `lampdeur lamp trapgat rots kade werkplaats`, en dan nog een keer de kade. Het verhaal brengt het kind overal zelf heen (`r.reis.ga(...)`, met `.brengt()` op de eerste taak van elke plek), en elke uitgang is dicht.
- **Van de leuning** gaat in vier beelden: de lamp, het trapgat halverwege en onderin (met een eigen leuning, `Leuning`, en `BAAN_HALF`, `BAAN_ONDER` en `BAAN_VERDER`), en de rots. Jij, Stip en Baba krijgen zolang hun vel `@leuning`. Een taak die pas onderweg uit is begint na het weggaan opnieuw bij de leuning.
- **Tijd om te spelen:** na de dans en na je naam wacht het verhaal op Baba of op het bed. Hij gaapt dan af en toe (`_baba_gaapt`), en pas als het kind op hem tikt, of niets meer doet, gaat het verder.
- **Midden in de toren wordt *sajf* *dajf*:** een lichtje zoekt boven het bord, een tik en het landt op de eerste letter.
- **Als het uit is** brandt op het beginscherm de lamp van de toren (`lamp_brandt()` in `titel.gd`): de toren staat klein boven het dak, en zijn lamp draait.
- **De proeven** (`test_h35_*`) beginnen na elk stuk dat je wilt: `h35proef.gd`.

### Beeld
`beeld/titel` (`dicht`, `open`: 270 breed, 600 hoog, het belangrijkste tussen rij 120 en 480; `kier#n`, `gloed`, `raam#dicht|nu|open`) · `beeld/kijkje` (`plein`: wat je door de poort ziet, en `boven`: de muur daarboven, voor een lange telefoon) · `beeld/licht` (`deur slagtand vlam rana baba`: plaatjes van licht) · `beeld/spul` (`tas/<naam>` met pet verf thee bananen kwast ketel ketel_vol lucifers briefje, `knop/<naam>`, `mic`; `briefje` van dichtbij, 92 bij 68; `papiertje#0..3` zoals het uit de toren dwarrelt; `theeblad`) · `beeld/dieren` (`konijn stip`, en van Leesspel nog `olifant`) en `beeld/portretten` (`stip`).

### Stip (`beeld/dieren/stip`, `beeld/portretten/stip`, `kern/hup.gd`, `ui/stipje.gd`, `ui/glinster.gd`)
```
Stipje.PLAAT                          haar vel, op een plek: het maatje (Reis.SPELERS), haar portret, onder een bord, op het beginscherm en in de film (noem je het anders, zet dan ook start.gd om)
Stipje.nu()   Stipje.op_de_plank()     dezelfde twee, zoals ze er nu uitziet: met haar bordje om vanaf hoofdstukje 35 (de regie zet Stipje.bordje_om), en in 34 zodra het af is. Gebruik in een hoofdstukje altijd deze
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

### De beer, de wasbeer en Zayn (verhaal 4)
**De beer** is heel groot en heel moe: een pyjamabroek, een slaapmasker op zijn voorhoofd, en oogleden die nooit helemaal open zijn. Waar hij is zit in de naam van zijn plaat; praten, knipperen en kijken gaat overal vanzelf. Praten kan ook in elke houding die `_praatA` heeft (in de lijst: ·p).

| `plaat` | wat je ziet, en waar (0, 0) ligt | erbij, naast de gewone houdingen |
|---|---|---|
| `beer` | staand en lopend: 57 breed, 77 hoog | `gaapt` `zucht` `knik` · `neus`·p (hij knijpt hem dicht) · `streng`·p (de knoflook in zijn poot) · `streng_neus`·p (allebei) · `zon`·p (een poot voor zijn ogen) |
| `beer@vloer` | hij zit op de vloer; midden onder zijn billen | `gaapt` `zucht` `knik` `schrik` · `ijs`·p (het bakje in zijn poot) · `lik` · `th` (zijn tong tussen zijn tanden, met ijs op zijn neus) |
| `beer@kussen` | zo ook, met een kussen op zijn kop, over zijn ogen; een eigen portret | `zakt` ("Mmmpf.") · `oog`·p (het gaat omhoog, en er komt een oog onderuit; zo praat hij ook) · `oog_blij` · `knik` |
| `beer@bed` | zijn kop op het hoofdkussen, een schouder, en een poot over de deken: 49 breed, 37 hoog; het matras, onder zijn schouder | `snurk` (met zijn tong; ook als hij praat blijven zijn ogen dicht) · `wakker`·p |
| `beer@overeind` | rechtop in bed; midden op de deken over zijn benen | `neus`·p · `gaapt` · `schrik` |
| `beer@sloffen` | zoals `beer`, met zijn sloffen aan | `zon`·p · `gaapt` |
| `beer@kruk` | hij hangt half op een kruk; de zitting, onder zijn billen: tien links van het midden van de kruk | `sip` |
| `beer@krukken` | hij zit goed op twee; de zitting, midden ertussen | `ijs`·p · `lik` `th` `zucht` `slaapt` `blij` |

- Het kussen, het bakje, de knoflook en de sloffen zitten in zijn plaat: haal die van de plek dan weg (`ijsje#weg`, `knoflook#weg`, `sloffen#weg`).
- In bed en op een kruk draait hij niet om, wat `kijkt` ook zegt (`ALTIJD_ZO` in `dier.gd`): zijn hoofdkussen en zijn kruk doen dat ook niet. Zijn benen blijven naast en boven het bordje van de kruk.
- Zijn portret heeft drie gevoelens erbij: `slaap` (met zijn tong tussen zijn tanden), `th` (hij doet het voor) en `neus`.

**De wasbeer** (een zij) staat achter haar toonbank, van voren, zoals de leeuw achter zijn balie: `wasbeer`, 51 breed en 42 hoog boven het blad. (0, 0) = midden op de bovenkant van het blad; haar poten liggen 14 rijen over het blad heen. Teken haar dus óver de toonbank. In elke poot heeft ze een doek.

| houding | wat je ziet |
|---|---|
| `poetst`·p `veegt` | het blad, met twee doeken; en opzij omhoog, over het bord van de ijskar |
| `oren`·p `schuim`·p | ze wast haar oren; en daarna zit er nog schuim op, en hoort ze niets |
| `schuift`·p `telt` | ze schuift iets naar je toe (het leitje; teken dat zelf); ze telt met haar vinger iets na op het blad |
| `deelt` `geeft`·p `geeft_ijs`·p | een klein bakje ijs opzij neerzetten (bij `deeltB` staat het er); ze houdt je een leeg bakje voor, of een met ijs |
| `schept` `schenkt` | in de ijskar (`scheptB`: de bol op haar schep); uit een kan |
| `klapt` `wijs`·p | in haar poten; opzij |

`wasbeer@heel` is dezelfde wasbeer voor de toonbank langs, 53 bij 50, van vier kanten: ze loopt, praat, en met `duwt` duwt ze een kruk of de ijskar naar de kant die ze op kijkt. Haar portret heeft `schuim` erbij.

**Zayn de bij** is klein leven zonder stem, 12 breed en 12 hoog, zo groot als het lichtje van Zaaj op de knikkerbaan:
```
const Zayn := preload("res://ui/zayn.gd")
var bij := Zayn.maak(r.wereld, Vector2(250, 142))      hij hangt en zoemt; het midden van zijn lijf
await bij.vliegt(Vector2(120, 60), 1.0)                met een lus. Hij kijkt de kant op die hij op gaat
bij.zit(Vector2(250, 138))      bij.hangt()      bij.blij()      op een lichtje, een rand of een mast (het punt waar hij op zit); weer omhoog; even blij
bij.rijdt_mee(bootje, Vector2(9, -21))                 hij zit op een bootje en vaart mee; dat punt telt vanaf het voetpunt van het bootje. Voor een mast net zo
```
In het winkeltje en op het strand zetten `Winkeltje.zayn(r)` en `Strand.zayn(r, bootje)` hem goed, ook voor de plank langs.
Komt er van de eigenaar iets anders boven de goot, dan verandert alleen `WIE` in dat bestand. `test_figuren_4_beer.gd` en `test_figuren_4_wasbeer.gd` kijken na of ze passen: voor en in het bed, op de krukken met het bordje vrij, en achter de toonbank.

### De bakker, de goudsmid en de anderen (verhaal 5)
**De bakker** (Chaira, een zij) is een witte gans met een hoge muts, een zeegroen schort vol meel, en oogleden die half hangen. ·p = praten kan ook in die houding.

| `plaat` | wat je ziet, en waar (0, 0) ligt | erbij, naast de gewone houdingen |
|---|---|---|
| `bakker` | achter haar toonbank of haar tafel, van voren: 40 breed (54 als ze praat), 58 hoog boven het blad; (0, 0) = midden op de achterrand van het blad, haar vleugels liggen er 10 rijen overheen. Teken haar óver de toonbank | `dut` `slaapt`·p (haar kop zakt, en haar muts ook) · `gaapt` · `rolt` · `geeft`·p (een brood) `legt` · `zwartbrood`·p · `pakje`·p · `zet` (iets neerzetten dat de plek tekent: `zetA`, dan `zetB`) · `klapt` · `strooit` (met haar ogen dicht) · `veegt` (haar vleugels, aan een lap) · `trots`·p · `gooitA` `gooitB` `vangt` (een bolletje deeg omhoog, en met haar muts gevangen) |
| `bakker@slaap` | van opzij, staand óp de toonbank: **dit is Chaa**; onder haar poten, 57 breed en 71 hoog. Ze draait nooit om (`ALTIJD_ZO`) | `slaapt` (zonder bolletje) · `bol`·p (met) · `ach`·p (een oog open: "Ach!") · `bolletje` alleen het bolletje, op zijn plek: `Kijkgat.los(r.wereld, "bakker@slaap/bolletje/0", punt, "dieren")` |
| `bakker@heel` | helemaal, van vier kanten; de vloer: 40 breed, 74 hoog | loopt; `geeft`·p `pakje`·p `klapt` `veegt` `zet` `trots`·p `slaapt` |
| `bakker@vlag` `bakker@vlagheel` | hetzelfde, met het vlaggetje in haar muts: ruim zes hoger. `bakker@vlag` heeft een eigen portret | zonder `gooit`, `vangt` en `zwartbrood` |

**De goudsmid** is een oude mol met een groot gouden brilletje en een leren schort, zo groot als Stip.

| `plaat` | wat je ziet, en waar (0, 0) ligt | erbij |
|---|---|---|
| `goudsmid@hoopje` | uit een hoopje zand, en dat zit in het plaatje: 45 breed; de vloer, midden onder het hoopje | `leeg` · `neus` (alleen zijn neus, en hij snuft) · `bril`·p (tot zijn kin) · gewoon: tot zijn middel · `duikt` (`A`, dan `B`: weg is hij) · `voelt` |
| `goudsmid@zand` | heel, met zijn bril vol zand; een eigen portret | `voelt`·p · `buigt` · `plank`·p |
| `goudsmid` | heel, met een schone bril: 34 breed, 43 hoog | `knijpt`·p · `wat` ("maadhaa?!": grote ogen; op zijn portret `schrik`) · `geeft`·p (het potje gouden verf) · `gooit` (`A` met de gouden bal, bij `B` is hij weg) · `buigt` · `plank`·p (het halve bordje aan zijn rug; het midden staat bij `anker` als `plank`) |
| `goudsmid@kruk` | op zijn krukje, dat zit in het plaatje: 52 hoog; de vloer | `wat` `geeft`·p `gooit` |

**Een dier dat van opzij een letter is** erft van `kern/dieren/_letterdier.gd`: daar bouw je in de maat van `letters.json`, en dan ligt de letter er vanzelf overheen. Waar hij ligt staat in de `.json` van het dier bij `rollen` als `letter` ([links, boven, breed, hoog] vanaf (0, 0), met zijn lichtje): neem dat over in het `vak` van je plek. `test_figuren_5_*.gd` legt de echte letter eroverheen.

| wie | wat je ziet |
|---|---|
| `nabil@broodkist` | van opzij, boven de rand van de kist: **dit is Faa**. 81 breed, 46 hoog; (0, 0) = midden op de voorrand, en die is recht en waterpas. `blaast`·p · `broodje`·p (op het puntje van zijn slurf) · `pet_rust` `pet_knipper` `pet_praatA` `pet_praatB` met zijn pet op. Zweeft de pet, dan is dat een los ding van de plek |
| `nabil@zwart` | na de hap: `tong`·p (zwart, en hij kijkt er scheel naar) · `likt` · `dicht`·p (zijn slurf voor zijn mond) |
| `nabil@lantaarn` | een lantaarn aan zijn slurf; `hoog`·p. Waar het vlammetje is staat bij `anker` als `vlam`, per kant: hang daar de gloed |
| `baba@kopjes` | een bord als dienblad, met vijf kopjes; `geeft`·p; `leeg`·p = het blad is weg, en hij heeft in elke poot een kopje |
| `rana@broodmand` | recht van voren, de mand zit erbij: `dicht` · `staart` (hij steekt eruit) · `leeg` · en verder zij zelf, met een korst; `hap` |
| `rana@hoopje` | boven op haar berg, het hoopje zit erbij: `trots`·p · `schuift`·p (schuif ondertussen het dier zelf opzij) |
| `rana@roetsj` | op haar buik, naar rechts of naar links omlaag (`kijkt` 0 of 3): `roetsj`·p |
| `stip@meel` | wit; ze springt en praat gewoon. `doe("niest")`: `niestA`, dan `niestB` · `schud`, en daarna is ze weer `stip` |
| `konijn@spons` | jij, met de spons: `veegt` |

**Klein leven,** los in `beeld/figuren11` (vraag het bij `figuren`): `krab/loopt` `krab/bordje` `krab/leeg` · `vis/op` `vis/hangt` `vis/kijkt` `vis/neer` · `meeuw/slaapt` `meeuw/wakker` · `schildpad/poot#0` tot `#2`, en terug met het pakje `#pak2` tot `#pak0` (en `poot_groot`, twee keer zo groot) · `dana/bal#0` tot `#3`. Wat waar is staat boven in `onderdelen/figuren11.gd`. Dana zelf tekent `beeld1/dolfijn.gd`: `Dolfijn.hangt({"bal": true})` = met de gouden bal waar het lichtje van Dhaal hoort; komt de bal later, zet dan `dana/bal` op `Dolfijn.BAL` vanaf haar voetpunt.

### Qamar, de walvis, het hondje en de anderen (verhaal 6)
**Qamar de ooievaar** (een zij) is lang, wit en een beetje waardig: een blauwe reissjaal, zwarte slagpennen, een lange rode snavel. ·p = praten kan ook in die houding.

| `plaat` | wat je ziet, en waar (0, 0) ligt | erbij, naast de gewone houdingen |
|---|---|---|
| `ooievaar` | van vier kanten, 55 breed en 64 hoog; de vloer | `klepper` (haar kop in haar nek: 77 hoog) · `kriebel` ("q! q!") · `honing` (haar snavel in een potje, en dat zit in het plaatje: zet dat van de plek zolang weg) `slik` · `een_poot`·p (op een paal; `een_poot_klepper`) · `zit`·p (op de rand van de boot, 48 hoog; `zit_klepper` `zit_gooit`) · `veegt` (met haar vleugel, naar de kant die ze op kijkt) · `gooit` · `kaartje`·p (ze steekt haar poot uit; het midden van het lege kaartje staat bij `anker` als `kaart`, 20 bij 12 voor letters) · `durft_niet` · `schudt` · `vliegt` `landt` |
| `ooievaar@lus` | op de grond, van opzij: **dit is Qaaf**; de vloer, midden onder haar, 59 breed. Ze draait nooit om (`ALTIJD_ZO`) | `rust` met de twee sterretjes op de plek van de lichtjes · `duizel` (ze draaien) · `lus`·p zonder sterretjes · `kriebel` · `sterren` alleen de sterretjes |
| `ooievaar@kriebel` | tot de honing helpt: haar hals ingetrokken; praat ze, dan is het "q!". Een eigen portret | `honing` `slik` |
| `ooievaar@nest` | in haar nest, en dat zit in het plaatje: 49 breed; midden onder het nest | `klepper` `slaapt` `wuif` · `leeg` = alleen het nest |

Op de paal heeft ze haar kaartje niet om: daar hangt het aan een touwtje, en dat tekent de plek. Haar portret heeft `klepper` en `slaap` erbij. Heel klein, voor in de verte (vraag het bij `figuren`): `ooievaar/ver#0 #1` (vliegend, naar rechts) en `ooievaar/ver_nest#0 #klep #leeg`.

**De walvis** heeft geen stem. `walvis` is van opzij, met zijn neus naar rechts; (0, 0) = de waterlijn, midden onder hem. Onder water is hij al weggesneden, met een randje schuim. Hij draait nooit om: zijn oog met de plooi en de lijn van zijn mond zijn samen **Ajn**, en met de druppel erboven **Ghajn**.

| houding | wat je ziet |
|---|---|
| `dicht` `bult` | eerst alleen zijn bult: zijn oog dicht, en dan open (52 hoog; hij kijkt naar de boot, links van hem) |
| `rust` `kijk` `wijd` `blij` `knipoog` | zijn hele kop: 129 breed met zijn schuim, 86 hoog. `knipoog` is het kneepje van Ajn |
| `gorgel` `spuit` `druppel` | zijn kop achterover met belletjes; de druppel schiet omhoog; en hij blijft hangen waar het lichtje van Ghajn hoort. `drup` = alleen de druppel: `Kijkgat.los(r.wereld, "walvis/drup/0", punt, "dieren")` |
| `letter` `letter_druppel` | zonder oog: neem deze zodra de letter met ogen op hem ligt, anders kijken er drie |
| `touw` `trekt` | met het touw in zijn mond. Waar het naar de boot gaat staat bij `anker` als `touw` |

Waar de letters liggen staat in `walvis.json` bij `rollen`: `letter` (Ajn) en `letter_ghajn`. Van ver, voor de sleep, bij `figuren`: `walvis/ver#0` tot `#3` (70 breed) `walvis/ver_blij#0` `walvis/ver_duik#0` tot `#2` `walvis/staart#0` tot `#3`.

**Het plaatje van de keel** staat bij `spul`: Stips snuit van opzij, 112 bij 104, met een blauwe gloed waar de klank gemaakt wordt. `r.snuit("keel_ajn", {...})` werkt net als bij Thaa. Er zijn `keel_haa` (wijd open) `keel_haa_dik` (smal, met een vlek adem) `keel_kaaf` (om naast Qaaf te leggen) `keel_qaaf` `keel_ajn` (knijpt) en `keel_ghajn` (borrelt), elk met `_rust _0 _1 _2`. Een andere klank erbij is een regel in `KLANK` in `onderdelen/spul18.gd`.

| wie | wat je ziet |
|---|---|
| `konijn@zwemvest` `stip@zwemvest` | jij en Stip op zee. In de boot: `houding = "zit"`, en dan vindt `dier.doe("wuif")` (ook `praat blij kijk wijs schrik`) vanzelf `zitwuifA` en `B` |
| `baba@haak` | met zijn poetslap; zet hem rechts van de haak, met `kijkt` 3: `poetst`·p · `ademt` (`A` een teug, `B` zijn mond open; de damp maakt de plek) · `laat_zien` · `zit` op zijn krukje, met `zitpoetst` `zitademt` `zitwuif` `zitpraat` |
| `baba@fontein` `baba@druipt` | kletsnat, met en zonder een volle ketel in zijn poten; `zit` op de rand, met `zitpraat` `zitblij` `zitkijk` |
| `baba@rand` | droog, op de rand van de fontein: `zit`, met `zitpraat` `zitwuif` `zitkijk` `zitblij` |
| `rana@zeil` `rana@mast` | het opgerolde zeil in haar armen; en ze trekt aan een touw: `hijst` `klaar`. Het touw zit in het plaatje, 14 rechts van haar voet en 44 hoog |
| `nabil` (vel `nabil6`) | `schrijft`·p (een pen in zijn slurf, op iets dat voor hem ligt) `likt` `ernstig` · `bang`·p (achter zijn lijn) · `sleutel`·p (met zijn ogen dicht) `krak` · `duwt` · `trots`·p |
| `nabil@lijst` | op zijn kruk, zoals `nabil@kruk`, met zijn lijst op schoot: `schrijft` · `laat_zien`·p (het midden van het lege blad staat bij `anker` als `lijst`) · `slaapt` |
| `hondje` | het kleine bruine hondje, 30 breed: `dier.toon("rolt0")` tot `rolt3` · `zit` `zitkijk` `zitkwispelt` · `blaft` `kwispelt` `slaapt` |

`test_figuren_6_ooievaar.gd`, `_walvis.gd` en `_anderen.gd` leggen de echte letters over Qamar en de walvis heen, en kijken of het zwemvest boven de rand van de boot uitkomt.

### De wachter, Sabir, de trommel en de anderen (verhaal 7)
**De wachter** van de lamp is de schildpad die je al zeven verhalen in de toren ziet: hetzelfde groen, hetzelfde bolle schild met ronde platen, dezelfde witte wenkbrauwen. Alles aan hem gaat twee keer zo langzaam als bij een ander (`TRAAG` in `dier.gd`). ·p = praten kan ook in die houding.

| `plaat` | wat je ziet, en waar (0, 0) ligt | erbij, naast de gewone houdingen |
|---|---|---|
| `wachter` | zijn bril staat op zijn kop, en niemand zegt er iets van: 44 breed, 58 hoog; de vloer. Eigen portret | `poot`·p (gezeten, een poot in de lucht: zo tref je hem aan) `zit`·p (en `dier.doe("wuif")` zoekt dan vanzelf `zitwuifA`; ook praat, blij, kijk, wijs, schrik, hap) · `tree` (een poot op de volgende tree) · `krabt`·p (zijn bril schuift) · `geeft`·p (een leeg bordje; het midden staat bij `anker` als `bord`) · `krijt` `olie` `strijkt` (een lucifer) `draait` (aan het wiel) · `verlegen`·p `trots`·p `snoept` · `glim`: `doe("glim", 300)`, en er springt een lichtje over zijn bril |
| `wachter@bril` | dezelfde, met zijn bril op zijn neus: vanaf het midden van hoofdstukje 33. Eigen portret | ook `schuift`·p (hij zet hem recht) |
| `wachter@mand` | in de mand, van voren; de mand en 26 touw erboven zitten erbij: 52 breed, 86 hoog; midden onder de mand | `schild` (alleen zijn schild) `gluur` `nat`·p · `klem`·p (half eruit, zijn poot naar links; `kijkt` 3 is naar rechts) · `leeg` |
| `baba@wachter` | op de rug van Baba, die zijn ogen dicht heeft: 52 breed, 69 hoog | `praat` is Baba, `wachter_praat` is de wachter; `kijk` (een oog) en `wijd` (allebei) zijn van Baba |

**Sabir de slak** (`slak`), **de trommel** (`trommel`) en **Zafir de hommel** (`zafir`) zijn klein leven zonder stem. De slak en de trommel zijn van voren een letter, en draaien nooit om (`_letterdier.gd`).

| `plaat` | wat je ziet | erbij |
|---|---|---|
| `slak` | **dit is Saad**. (0, 0) = de hoek van de richel, op de bovenkant: rechts daarvan rust zijn huisje (27 breed), links hangt hij vrij (27 opzij, 17 omlaag). De richel tekent de plek, en die houdt dus op bij (0, 0) | `kijkA` `kijkB` (eerst zijn ene oog, dan het andere) `krult` `in1` `in2` (zijn voelsprieten trekken in) `wieg` · `lichtje` **dit is Daad** · `letter` en `lichtje_letter` zonder ogen, voor als de letter met ogen op hem ligt · `zit` `zit_in2`: gewoon op iets plats, en dan is hij geen letter |
| `trommel` | **dit is de dikke Taa**, 52 bij 50. (0, 0) = midden onder zijn blok | `tok` (het vel veert) · `drup` · `zonder` (zonder stok) en `stok` (alleen de stok) · `lichtje` **dit is de dikke Dhaa**. Bij `anker`: `vel` (daar landt een druppel), `licht` (daar hangt Zafir) en `stok` |
| `zafir` | 17 breed. `Zayn.maak(r.wereld, punt, INF, "zafir")`: hij hangt, zit, vliegt en vaart mee zoals Zayn | `h.licht = true`: met een lichtje onder zijn buik. Zijn reuzenschaduw: `schaduw/hommel#0 #1` bij `figuren` |

Waar de letters liggen staat in de `.json` bij `rollen`: `letter`, en met het lichtje `letter_daad` en `letter_dhaa`.

| wie | wat je ziet |
|---|---|
| `oma` | grijs, op twee poten, met een sjaal, een brilletje en een tas. Geen stem en geen portret. `zit` (met `zitwuif` `zitkijk` `zitblij`) `thee`. Heel klein: `oma/bootje#0 #1` bij `figuren` |
| `baba@dicht` `baba@zwemvest` | met zijn ogen dicht, een poot op jouw schouder; en zo in de boot (`zit`, `zitpraat`, `zitkijk`). `kijk` = een oog open, `wijd`·p = allebei |
| `baba@dun` `baba@bol` | na de golf: `schudt`; en uit het warme luikje: `pof`, en `bord`·p (het lege bordje; `anker` `bord`) |
| `baba@trommel` | hij draagt de trommel. Zet hij hem neer, dan is het weer `baba` |
| `baba@leuning` `stip@leuning` `konijn@leuning` | van de leuning: `roetsj`. (0, 0) = de leuning; schuif ze zelf |
| `baba@deur` | tegen de deurpost: `gaapt` `half`·p `slaapt`·p `lacht` |
| `nabil@touw` `hondje@touw` | `rolt` (het touw van de boot), `hijst`, en vasthouden met praten; het hondje `trekt`. Waar het touw verdergaat staat bij `anker` als `touw` |
| `stip@bordje` | Stip met haar eigen bordje om, vanaf hoofdstukje 34. Alles wat `stip` kan, ook `plank_...` en een portret. Het hout is leeg: `anker` `bord` (12 bij 6). `leest`; `zwaait` en dan `tikt`: haar gouden stip gaat hoog en opzij, naar het puntje van de letter (waar hij is staat bij `anker` als `stip`) |
| `stip@snoep` | een snoepje in allebei haar wangen, ook op haar portret: `kauwt` |
| `leeuw@raam` | alleen zijn kop; (0, 0) = de vensterbank: `knik` `zakt1` `zakt2` |

**De schaduwdans:** `schaduw/<wie>#0` tot `#3` bij `figuren`, voor `jij stip baba nabil` (met het hondje op zijn kop) `rana noera yara tuinman haan leeuw beer wasbeer bakker goudsmid qamar hondje wachter oma`. Anderhalf keer zo groot als in het echt; `#0` en `#1` zijn twee passen, `#2` en `#3` dezelfde in spiegelbeeld. Een kleur zonder doorzichtigheid: zet `modulate.a` op ongeveer 0.55. Verder `raam/thee#0 #1` (het zomerraam), `wachter/ver#0` tot `#2` (heel klein in het hoogste raam) en `wachter/wiel#0 #1`.

**De twee snuiten** staan bij `spul`: `snuit/dun` en `snuit/dik` (Sien, Saad), `dun_tik` en `dik_tik` (Taa en Daal, de dikke Taa en Daad), `dun_th` en `dik_th` (Dhaal, de dikke Dhaa), elk met `_rust _0 _1 _2`. Dun is plat; in dik past een ei van licht. `LETTER` in `onderdelen/spul20.gd` zegt welke bij welke letter hoort.

`test_figuren_7_letters.gd`, `_wachter.gd` en `_anderen.gd` leggen de echte letters over de slak en de trommel, en kijken of je de bril ziet, of iedereen past, en of dik echt holler is dan dun.

## Proeven
`gereedschap/spel/test.sh` draait alles in `spel/tests/`, zonder scherm: ruim drieduizend proeven in bijna negenhonderd bestanden. `test.sh h3` draait alleen wat h3 in zijn naam heeft. Bovenaan elk bestand staat wat het nakijkt. Vraagt het spel iets aan een plek of een figuur die al weg is, dan zegt de motor in een proef waar dat gebeurt, en is de proef rood. In de browser valt het spel daar om: het beeld staat stil.
- **Per hoofdstukje** (`test_h1_*` tot en met `test_h35_*`). Van begin tot eind in de rust-stand: `_met_stem`, `_stem_onbekend`, `_stil` en `_zonder_microfoon`. Dat gaat snel, maar daar valt niet op wat er tussen twee stappen misgaat. Daarom ook in echte tijd, tien keer zo snel, met de stemmen, het wachten en een echte vinger op het glas (`echtproef.gd`): `_echt`, `_tikken`, `_weg_en_terug` en `_draai`. `_echt` kan ook meten hoe lang het kind achter elkaar alleen maar kijkt (`Kijkt` in `echtproef.gd`): in hoofdstukje 2 tot en met 5 is dat hoogstens 20 tellen, en langer dan 25 mag het daar niet worden. `_vooruit` kijkt naar wat er vast klaargezet wordt. Een nieuw hoofdstukje krijgt ze allemaal. (Soms staan er een paar samen: bij 5 zitten de laatste drie van de rust-stand in `_stil`, bij 3 zit het tikken in `_anders`, en bij 5 in `_hints` en `_spelen`.)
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
