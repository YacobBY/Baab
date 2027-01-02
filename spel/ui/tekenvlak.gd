# SPDX-License-Identifier: GPL-3.0-or-later
class_name TekenVlak
extends Control
## Hier schrijft het kind een letter, met een vinger, een muis of een pen. De vinger giet licht: de letter is een gleuf in het hout die volloopt, of het kind
## schrijft hem zelf, met een lijn van licht. Elk puntje is een lichtje dat komt aanvliegen.
##   var v := TekenVlak.new()
##   add_child(v); v.position = ..; v.size = ..         344 x 352 op een telefoon, groter mag
##   v.vandaan = <punt op het scherm>                   hier komen de lichtjes vandaan
##   v.vraag("baa", "los", "gleuf")                     "gleuf" = de letter staat er · "pijlen" = alleen waar je begint · "hoofd" = niets
##   var u: Dictionary = await v.klaar                  {letter, vorm, hulp (waar het mee lukte), keer (hoeveel pogingen), lijnen (wat het kind schreef)}
##   await v.spring(vak)                                de letter springt naar zijn plek op het bord (Rect2 op het scherm)
##   TekenVlak.plaat("baa_los", 40.0)                   de gouden letter als plaatje
## Een heel bord, letter voor letter: het woord ligt onder de hand (ui/tekenbord.gd), en het kind schrijft elke letter op zijn plek, in de vorm van die plek.
##   v.leg_bord("naar", ["dof", "dof", "dof"])
##   v.vraag_letter(0, "gleuf")      await v.klaar      het bord schuift tot die letter goed ligt; is hij af, dan ligt hij in het bord en pakt hij zijn buur een hand
##   v.vraag_streepje(0, "pijlen")   await v.klaar      zijn klinkerteken ("letter" is dan "streepje", "krul" of "istreepje")
## In de lucht: v.stijl = "lucht", en v.binnen = <waar de letter ongeveer komt> (Rect2 op het vlak); het vlak zelf mag veel groter zijn. Met v.regel = 0.57 loopt daar een dunne lijn
## van licht, en alle letters staan daarop, even groot.
## Met de kwast: v.kwast = EigenBord.KLEUR["blauw"], en v.leg_bord("naab", [..], {"letters": Streken.leeg(..)}): de streken blijven zoals het kind ze zette, en staan dan in die Streken.
## Is er meer goed dan een ding, zet dat dan na vraag() in v.ook: ["noen_los", "raa_los"]. `klaar` zegt wie het werd.
## Het oordeel staat in kern/schrijver.gd, het licht in ui/tekenlicht.gd en tekenvlak.gdshader. Lukt het niet, dan waait de lijn weg; na twee keer komt er
## vanzelf meer hulp. Er is geen fout, en niemand zegt er iets van.

signal klaar(uit: Dictionary)
signal raak()                          ## hij is het: nu wordt hij goud, en straks komt `klaar`
signal romp_af()                       ## de romp staat er, en er hoort nog een lichtje bij, of (bij Kaaf) zijn krul of zijn arm
signal lichtje_geland(nr: int)         ## een lichtje kwam aanvliegen en landde; het eerste is 0
signal niets()                         ## het kind tikte in de gleuf, of begon ergens anders dan bij de pijl: er liep geen licht mee
signal andere(soort: String, letter: String)      ## het kind schreef iets anders: "bekend" (een letter uit `kent`), "later" (een letter van later), "zoekt" (zo'n letter bestaat niet)
signal ander_teken(klinker: String)    ## er staat een ander klinkerteken dan er hoort: "streepje", "krul" of "istreepje". Dat is nooit fout: wie luistert laat het horen, en vraagt het
                                       ## dan weer (vraag_streepje_weer). Doet niemand iets, dan waait het weg
signal nog(wat: String, hoeveel: int)  ## het kind houdt op, en er mist nog iets: "stukje" (het gloeit, en het vuurvliegje vliegt erheen) · "sien" "taa" "raa" "daal" "haa" (een oude letter: er horen nog
                                       ## zoveel lichtjes op) · "lichtje" (nog zoveel) · "kuiltje" (van het dubbel-teken) · "streepje" (van de twee an-streepjes). Wat Stip dan zegt: Schrijver.wat_nog()
signal tikt_op_lichtje()               ## het kind tikte op het lichtje dat hier rondzweeft, en bracht het nergens heen: er gloeit nu waar het heen kan
signal te_klein()                      ## in de lucht: hiervoor kwam er een lichtje kijken, maar het zag niets. Nu gaat het terug, en is het vlak weer leeg
signal bleef_donker(p: Vector2)        ## `donker`: het kind zette een puntje, en er komt geen lichtje. p = waar, op het scherm
signal _beeld(delta: float)            ## elk beeld. Wie hierop wacht houdt vanzelf op als het vlak weg is

const PX := PixelVak.PX
const GLEUF := 0.058                   ## halve breedte van de gleuf, als deel van het vlak: 20 eenheden op een telefoon
const RUIM := 1.5                      ## zo ver mag een vinger naast het midden, in halve gleuven ...
const RUIMST := 28.0                   ## ... en nooit minder dan dit, in eenheden: een vinger wordt niet smaller als de gleuf smaller is
const BEGIN_RUIM := 2.2                ## waar nog geen licht staat, bij de pijl, mag een vinger zo ver naast het midden landen, in halve gleuven: 44 eenheden op een telefoon, zo breed als een vingertop
const DWARS := 0.6                     ## en als hij er dwars overheen gaat
const VOORUIT := 2.4                   ## in de gleuf loopt het licht alleen verder vanaf waar het al is: zo ver mag een vinger vooruit zijn, in halve gleuven
const SCHUIF := 12.0                   ## tikken is geen schrijven: pas als een vinger zo ver schoof loopt er licht mee, in eenheden
const GAATJE := 30.0                   ## zo'n stukje overslaan mag, in eenheden
const GROOTST := 4.0                   ## eenheden per letterhonderdste
const MARGE := 20.0
const KIJK_NA := 0.4                   ## s na de laatste streek: staat de romp er?
const ZEG_NA := 1.8                    ## s zonder vinger: nu mag er een stuk gaan gloeien, of waait de lijn weg
const GLOEIT_KEER := 3                 ## zo vaak gloeit er bij een poging een stuk. Blijft het daarna nog missen, dan waait alles weg en mag het opnieuw: anders tekent een kind door tot het vlak vol is
const NEEM_NA := 5.0                   ## s: het kon een halve letter zijn, of een hele andere die ook goed is. Komt er niets meer bij, dan is het die andere
const WENK_NA := 18.0                  ## s dat er een stuk gloeit en er niets gebeurt: dan mag het opnieuw. Na vier tellen zegt Stip pas dat er nog een stukje mist; dan is er nog tijd om het te doen
const TEL_NA := 1.2                    ## s na het laatste lichtje: komt er nog een bij? Zo niet, dan tellen
const TWEEDE_NA := 5.0                 ## s: er horen er meer, en wat er ligt klopt. Zo lang wacht het vlak op het volgende ...
const TWEEDE_GLOEIT := 2.0             ## ... en zo lang na het eerste gloeit waar dat hoort
const BIJNA := 0.7                     ## is zo'n deel van de gleuf vol, dan is de letter bijna af ...
const BIJNA_NA := 4.0                  ## ... en doet het kind zo lang niets (s), dan gloeit het lege stukje, en vliegt het vuurvliegje erheen
const VLIEG_S := 0.7                   ## s: zo lang vliegt het
const LOOPT_VOOR := 130.0              ## eenheden per s: zo vlug maakt het vuurvliegje een restje af
const PAK := 40.0                      ## eenheden: zo dicht bij het lichtje dat hier rondzweeft pakt een vinger het op
const NOG_EVEN := 2.0                  ## s: een letter die zonder lichtje al af is, en met een lichtje iemand anders was
const RESTJE := 0.75                   ## is zo'n deel van de gleuf vol, dan is wat er nog mist maar een restje: een tik erop, of op de pijl, is genoeg ...
const RESTJE_S := 10.0                 ## ... en gloeit het al zo lang (s), of ging het zo vaak niet, dan doet het vuurvliegje het voor, en loopt het licht achter hem aan
const RESTJE_KEER := 3
const GAT_DOF := 0.3                   ## zolang de romp er niet staat zijn de gaten van de lichtjes maar zo goed te zien: er is steeds een ding aan de beurt
const BLIJFT_S := 4.5                  ## s: en zette het er een bij dat er niet hoort (Daad waar Saad gevraagd is), dan blijft hij nog zo lang staan: zo is er tijd voor wie er komt kijken
const BLIJFT_KEER := 3                 ## zo vaak
const KAN_HIER_S := 2.4                ## s: tikt het kind alleen op het lichtje dat hier rondzweeft, dan gloeit zo lang waar het heen kan: boven en onder de letter
const LIGT_NA := 0.4                   ## s dat een lichtje in de gleuf even ligt voor er iets gebeurt
const GIDS_NA := {"gleuf": 2.0, "pijlen": 5.0, "hoofd": INF}         ## s stil: het vuurvliegje doet de streek voor
const GLOEI_NA := {"gleuf": 1.0, "pijlen": 5.0, "hoofd": 5.0}        ## s zonder lichtje: er gloeit een plekje waar het hoort
const GLEUF_NA := 28.0                 ## s stil bij `pijlen`: wie zo lang naar een leeg vlak kijkt is de vorm kwijt, en dan komt de gleuf
const NOG_EENS_VOOR := 1.5             ## s nadat er een haal wegwaaide doet het vuurvliegje de streek voor (bij `hoofd`: licht de letter op). Anders ziet een kind alleen zijn eigen lijn verdwijnen
const VRAAGT_HULP := {"hoofd": 3, "pijlen": 2}      ## tikt het kind zo vaak op Stip zonder dat er iets staat, dan komt er een trede hulp bij
const REST_NA := 2                     ## zo vaak liep er in de gleuf geen licht mee, terwijl er al wat staat: dan gloeit wat er nog leeg is, ook als het meer is dan een stukje
const TERUG := 0.95                    ## in halve gleuven: loopt de streek zo dicht langs zijn eigen heenweg terug, dan staat daar voor het oog al licht (_dezelfde_weg_terug)
const LICHTJE_MAG := 0.9               ## is zo'n deel van de gleuf vol, en tikt het kind nog eens op het gat van het lichtje, dan is de rest goed
const NOG_EENS := 6.0                  ## in halve gleuven: een haal die langer is, en langs de letter loopt die er al staat, is die letter nog eens
const VERDER_NA := 3                   ## begon het kind zo vaak bij de pijl, en ging het de verkeerde kant op (tikken telt niet, en ergens anders beginnen ook niet): dan loopt het licht vanaf de pijl zo ver als de vinger ging, welke kant dat ook was. Niemand blijft hier vastzitten
const LICHT_OP := 6.0                  ## s stil bij `hoofd`: de letter licht een tel op ...
const PIJLEN_NA := 12.0                ## ... en dan komen de pijlen
const LOKT_NA := 9.0                   ## s: speelt het kind zomaar, dan licht op waar nog iets kan komen, en zo steeds weer
const VLUCHT := 0.75                   ## s dat een lichtje erover doet
const ZOEKT_NA := [0.75, 1.9]          ## s: zo lang vliegt een lichtje dat komt kijken naar iets heel kleins in de lucht, tot halverwege; en dan gaat het weer terug
const MINDER := {"hoofd": "pijlen", "pijlen": "gleuf", "gleuf": "gleuf"}      ## een trede terug
const TOON := [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24]      ## halve tonen: zo klimt het wijsje mee
const TREE := 44.0                     ## eenheden lijn per toon
const VOGEL_TIK := 5.0                 ## letterhonderdsten: korter dan dit is een streek van het vogeltje maar een tikje
const HAAL := 110.0                    ## en met de kwast: zo vaak hoor je hem weer over het hout strijken
const GLOED := 31                      ## kunstpixels: zo ver om de letter heen valt zijn licht nog

## Op een lijn zijn alle letters even groot: zoveel letterhonderdsten heeft er een boven de lijn nodig (Jaa), eronder (Jaa, met zijn lichtjes) en opzij (Taa).
const BOVEN_DE_LIJN := 98.0
const ONDER_DE_LIJN := 68.0
const BREED_OP_DE_LIJN := 174.0

const LETTER := preload("res://ui/tekenvlak.gdshader")
const VELD := preload("res://ui/tekenvlak_veld.gdshader")
const VERF := preload("res://ui/tekenvlak_verf.gdshader")
const KRUIST := ["waaw", "krul", "kaaf", "laam", "laamalif", "miem", "sien", "sjien", "haa", "chaa", "djiem", "faa", "marboeta", "haa_dik", "qaaf", "ajn", "ghajn", "hamza", "saad", "daad", "taa_dik", "dhaa_dik", "rondje", "vogeltje", "dubbel"]      ## hun streek kruist zichzelf, of gaat langs dezelfde weg terug: daar vult het licht de kruising al
                                       ## de eerste keer (tekenvlak_veld.gdshader)
const WARM := Color("ff9b3d")          ## telt op bij wat eronder ligt
const LIJN := Color("ffe6a8")          ## de lijn in de lucht

var stijl := "hout"                    ## hout nacht lei muur kaal (ui/tekengrond.gd); of lucht: geen ondergrond, dan is de plek zelf het papier
var vlak := true                       ## false: geen ondergrond, dan tekent de bouwer die zelf
var binnen := Rect2()                  ## hier komt de letter ongeveer (op het vlak); leeg = zo groot als het vlak
var sluier := 0.0                      ## in de lucht, overdag: zo donker wordt die, anders zie je het licht niet
var regel := 0.0                       ## op dit deel van de hoogte van `binnen` loopt een lijn van licht waar de letters op staan; 0 = geen lijn, en elke letter zo groot als kan
var kwast := {}                        ## met deze verf schrijft het kind, in plaats van met licht: {rand, licht, vol, diep}
var ook: Array = []                    ## wat ook goed is, als sleutels ("noen_los"). Geldt tot de volgende vraag
var tekens: Array = []                 ## op de toeter mag het kind zelf kiezen welk klinkerteken het zet: deze zijn allemaal goed
var gaatje := true                     ## false: in de gleuf is geen gaatje voor het lichtje, en er gloeit niets. Waar het hoort weet het kind zelf ...
var wenk := false                      ## ... of er gloeit alleen een zacht plekje
var rustig := false                    ## het kind speelt zomaar: er komt geen hulp uit zichzelf, alleen licht af en toe op waar iets hoort
var eigen_hulp := false                ## wie het vlak neerzette zegt zelf iets als het stil blijft (stilte()); dan is stil() altijd 0
var vandaan := Vector2.INF             ## waar de lichtjes vandaan komen (op het scherm); INF = van linksboven
var kent: PackedStringArray = []       ## de letters die het kind al kent
var dekking := 1.0:                    ## van 1 tot 0 verdwijnt het licht rustig; zet modulate.a er even hoog bij. (Zijn kleuren zijn al met hun dekking vermenigvuldigd.)
	set(w):
		dekking = w
		for n: CanvasItem in [_licht, _gloed]: n.self_modulate = Color(w, w, w)
var teken := ""                        ## "baa_los"
var hulp := "gleuf"                    ## waar het kind nu mee schrijft
var bord: TekenBord                    ## het hele woord ligt onder de hand; null = een losse letter

var _nr := 0                           ## de hoeveelste vraag: wat nog beweegt van de vorige houdt dan op
var _fase := ""                        ## "" · "schuift" (het bord) · "schrijft" · "hupt" (de lichtjes gaan zelf naar hun plek) · "goud" (hij wordt het) · "af"
var _i := 0                            ## deze letter van het bord ...
var _streep := false                   ## ... of zijn klinkerteken
var _weer := {}                        ## hoe het ervoor stond toen er een ander klinkerteken kwam
var _keer := 1
var _mis := 0                          ## pogingen die niets werden, met deze hulp
var _tik_op_rest := 0                  ## zo vaak tikte het op een stuk dat gloeit, bij deze poging
var _rest_s := 0.0                     ## s dat het restje al gloeit zonder dat er licht bij kwam
var _af_s := -INF                     ## s: het vuurvliegje maakt het restje af. Onder nul vliegt het er nog heen
var _af_stuk := Vector2i.ZERO           ## dat is nog leeg: [van, tot]
var _hulp_gevraagd := 0                ## zo vaak tikte het kind op Stip, met deze hulp
var _vast := 0                         ## zo vaak achter elkaar liep er in de gleuf geen licht mee
var _voorsprong := 0.0                 ## s: na een haal die wegwaaide komt het voordoen eerder. Voor al het andere (de letter zegt zijn naam, er komt meer hulp) telt de stilte gewoon vanaf nul
var _begon_goed := false               ## de laatste haal zonder licht begon bij de pijl: dan helpt «Begin bij de groene pijl» niet
var _van_de_pijl := 0                  ## en zo vaak was dat een haal die wel bij de pijl begon
var _net_gloeide := {}                 ## wat er gloeide toen deze vinger neerkwam
var _zocht := 0                        ## hoe vaak er een lichtje weer opzweefde

# de letter op het vlak
var _schaal := 1.0
var _nul := Vector2.ZERO
var _dik := 20.0                       ## halve breedte van de gleuf, in eenheden
var _ruim := 30.0                      ## zo ver mag een vinger ernaast
var _punt := PackedVector2Array()      ## de romp: elk punt van elke streek
var _streek := PackedInt32Array()      ## bij welke streek
var _langs := PackedVector2Array()     ## welke kant het op gaat
var _lussen := {}                      ## begin van een streek -> komt hij verderop weer bij zichzelf uit?
var _gaten := PackedVector2Array()     ## waar de lichtjes horen
var _raak := PackedByteArray()         ## was de vinger bij dit punt?
var _peil := PackedFloat32Array()      ## hoe hoog het licht er staat
var _vers := PackedFloat32Array()      ## net gegoten licht is nog wit
var _vloeit := false

# wat het kind schrijft
var _lijnen: Array[PackedVector2Array] = []
var _vanaf := 0                        ## deze lijnen kwamen nadat er een stuk gloeide: ze mogen ook samen de letter zijn
var _romp := false                     ## de romp staat er; nu de lichtjes
var _romp_tot := 0                     ## bij de gleuf: wat hierna komt zijn puntjes
var _horen := PackedVector2Array()     ## waar de lichtjes horen, in wat het kind schreef
var _pen := false
var _schoof := false                   ## deze vinger schoof al een stukje ...
var _liep := false                     ## ... en er liep licht mee
var _houdt := false                    ## ... en hij houdt het lichtje vast dat hier rondzweefde
var _tussen: Array[Vector2i] = []      ## gaten met licht aan allebei de kanten, van voor deze vinger er was: waar die er een raakt loopt het vol
var _kan_hier := 0.0                   ## s dat er nog gloeit waar het lichtje heen kan
var _vinger := -1
var _stil := 0.0                       ## s zonder vinger
var _stap := 0                         ## 1 = er is gekeken · 2 = en er is iets mee gedaan
var _mist: Array = []                  ## het stuk dat nog mist, en gloeit
var _gloeide := 0                      ## zo vaak gloeide er bij deze poging al een stuk
var _zoeker: TekenLicht.Lichtje        ## een lichtje dat komt kijken, maar halverwege niets ziet: wat er staat is te klein
var _zei_nog := false                  ## dat er nog iets mist is al gemeld, voor dit keer stilte
var _straks := {}                      ## het kan een halve letter zijn, of deze hele andere, die ook goed is
var _eerste_streek := 0                         ## in de gleuf: deze streek is het eerst aan de beurt. Begint het kind bij de dikke Taa met de stok, dan is dat die
var _bleef := 0                        ## zo vaak zweefde er een lichtje op van een letter die er geen heeft (Schrijver.BLIJFT)
var _zonder_krul := false              ## de kar van Kaaf staat er, en zijn krul nog niet: daar wacht het vlak op
var _toon := 0                         ## hoe ver het wijsje al geklommen is
var _lang := 0.0                       ## zoveel lijn staat er

# wat er beweegt
var _t := 0.0
var _plek := Vector2(-9999, 0)         ## waar de vinger is, of het laatst was
var _vaart := 0.0                      ## hoe hard hij gaat, van 0 tot 1: zo lang is de staart van de druppel
var _warm := 0.0                       ## zo heet is het licht onder de vinger
var _schim := 0.0                      ## zo licht is de letter die even oplicht ...
var _op_s := 0.0                       ## ... en zo lang doet hij dat nog
static var _hangen := 0                  ## zoveel tekenvlakken zijn er nu
static var _los_oud := true
var _bewegingen: Array[Tween] = []
var _groep := Node2D.new()             ## de letter en alles wat meebeweegt als hij stuitert of springt
var _licht := TekenLicht.Stuk.new()    ## _doek, op het vlak
var _doek := SubViewport.new()         ## hier wordt al het licht gemengd, een beeldpunt per kunstpixel: dat scheelt een telefoon het meeste werk
var _letter := TekenLicht.Stuk.new()   ## de gleuf met het licht erin, en straks het goud
var _stand: ImageTexture               ## per punt van de romp hoe ver het licht is, voor de shader
var _veld := SubViewport.new()         ## de kaart van de letter (tekenvlak_veld.gdshader)
var _veldvlak := ColorRect.new()
var _inkt := TekenLicht.Inkt.new()
var _wenk := TekenLicht.Inkt.new()     ## het stuk dat gloeit
var _gloed := Node2D.new()             ## telt op bij wat eronder ligt
var _lichtjes: Array[TekenLicht.Lichtje] = []
var _zwever: TekenLicht.Lichtje        ## een lichtje dat hier al rondzweeft: dat komt als eerste
var _wijzer := Node2D.new()            ## de groene pijl en het vuurvliegje
var _sterren := TekenLicht.Sterren.new()
var _druppel := Node2D.new()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_veld.add_child(_veldvlak)
	_doek.transparent_bg = true
	for n: Node in [_veld, _letter, _wenk, _inkt]: _doek.add_child(n)      # _veld in _doek: dan is de kaart er altijd eerder dan het licht
	add_child(_doek)
	for q: Array in [[_letter, LETTER], [_veldvlak, VELD], [_inkt, LETTER], [_wenk, LETTER]]:
		var m := ShaderMaterial.new()
		m.shader = q[1]
		(q[0] as Control).material = m
		(q[0] as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zet(_letter, {"veld": _veld.get_texture()})
	_letter.plaat = _veld.get_texture()
	_licht.plaat = _doek.get_texture()
	_licht.keer = PX
	for q: Array in [[_licht, CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA], [_gloed, CanvasItemMaterial.BLEND_MODE_ADD]]:
		var m := CanvasItemMaterial.new()
		m.blend_mode = q[1]
		(q[0] as CanvasItem).material = m
	_gloed.draw.connect(_teken_gloed)
	_wijzer.draw.connect(_teken_wijzer)
	_druppel.draw.connect(_teken_druppel)
	_druppel.hide()
	for n: Node in [_licht, _gloed]: _groep.add_child(n)
	for n: Node in [_groep, _wijzer, _sterren, _druppel]: add_child(n)
	resized.connect(_herleg)
	TekenLicht.gloed()                                  # dan hoeft het niet als de vinger al beweegt

func _enter_tree() -> void:
	if _hangen == 0: _los_oud = Input.use_accumulated_input
	_hangen += 1
	Input.use_accumulated_input = false                 # elke tussenstap van de vinger telt, ook als het toestel hapert

func _exit_tree() -> void:
	_hangen -= 1
	if _hangen == 0: Input.use_accumulated_input = _los_oud      # er kan nog een vlak hangen: dat wat er klaargezet wordt, of dat van het kind

## De gouden letter als plaatje, met zijn lichtjes of nog zonder; allebei even groot. `hoog` = hoe hoog 100 letterhonderdsten worden (Alif is er 150), in
## eenheden. Teken hem PixelVak.PX keer zo groot.
static func plaat(teken_: String, hoog := 40.0, lichtjes := true) -> ImageTexture: return TekenLicht.goud(teken_, hoog, lichtjes)

## Een geluidje dat er misschien nog niet is: dan blijft het gewoon stil.
static func klink(naam: String, db := 0.0) -> void: if Geluid.bestaat(naam): Geluid.speel(naam, db)

# ------------------------------------------------------------------ vragen

## vraag("baa", "los", "gleuf")      vorm: los begin midden eind; hulp: gleuf pijlen hoofd
func vraag(letter: String, vorm := "los", hulp_ := "gleuf") -> void:
	haal_bord_weg()
	_begin("%s_%s" % [letter, vorm], hulp_)

## Het hele woord ligt onder de hand: een id uit woorden.json, of wat Schrift.klank() geeft. `standen` zoals bij het gewone bord. `hoe`:
##   schrijft    welke letters het kind schrijft: die moeten passen (anders allemaal)
##   ook         die mag het ook worden ("noen_begin"): dan is er ook plaats voor hun lichtjes
##   letters     andere letters dan die van het lettertype: de Streken van het kind zelf
##   heel        het hele woord past erop: dan schuift het bord nooit
##   ook_woorden ["anta", "anti"]: er is plaats voor elk van deze: hetzelfde woord, met een ander klinkerteken
##   klinkers    ["streepje", "krul"]: er is plaats voor elk van deze klinkertekens (de toeter, als het kind zelf kiest)
func leg_bord(woord: Variant, standen: Array, hoe := {}) -> void:
	var w: Dictionary = woord if woord is Dictionary else Woorden.woord(woord)
	haal_bord_weg()
	_fase = ""
	bord = TekenBord.new()
	bord.stijl = stijl
	bord.schrijft = hoe.get("schrijft", range(w["letters"].size()))
	bord.ook = hoe.get("ook", [])
	bord.heel = hoe.get("heel", false)
	bord.erbij = hoe.get("klinkers", [])
	bord.ook_woorden = hoe.get("ook_woorden", [])
	add_child(bord)
	move_child(bord, 0)
	_leg_bord()
	var letters: Schrift = hoe.get("letters", Streken.van_woord(w))
	bord.zet_los(w, letters if letters != null else Schrift.van(w), standen)
	bord.tussen(_licht, true)
	_licht.hide()
	queue_redraw()

## Het bord ligt binnen de lijst van het vlak.
func _leg_bord() -> void:
	var rand := TekenGrond.DIK * PX if vlak else 0.0
	bord.position = Vector2(rand, rand)
	bord.size = size - Vector2(rand, rand) * 2.0
	_licht.position = -bord.position

func haal_bord_weg() -> void:
	if bord == null: return
	_licht.reparent(_groep, false)
	_groep.move_child(_licht, 0)
	_licht.position = Vector2.ZERO
	_licht.show()
	bord.queue_free()
	bord = null
	_streep = false

## Schrijf letter i van het bord, op zijn plek en in de vorm die hij daar heeft. Het bord schuift erheen; wie al begint hoeft daar niet op te wachten.
## `romp`: het licht staat al in de gleuf, en alleen het lichtje moet nog.
func vraag_letter(i: int, hulp_ := "gleuf", romp := false) -> void:
	_i = i
	_streep = false
	_begin("%s_%s" % [bord.letter(i)["wie"], bord.letter(i)["vorm"]], hulp_)
	var wie := Schrijver.letter(teken)
	if Schrijver.vorm(teken) != "los": ook = [wie + "_los"]      # zoals het kind hem leerde is ook goed: hij wordt hier smal, of zijn buur steekt zijn arm uit
	if Schrijver.vorm(teken) == "midden" or teken == "laam_knuffel": ook.append(wie + "_begin")      # en zonder zijn rechterarm ook; en Laam recht, al buigt hij hier naar Alif toe
	if romp: _romp_staat_er()

## En dan zijn klinkerteken, erboven of eronder: het a-streepje, de oe-krul of het i-streepje, wat er daar hoort. De krul is daar kleiner dan een vingertop: dan komt het bord dichterbij,
## en is hij af, dan gaat het weer terug, met de krul op zijn plek.
func vraag_streepje(i: int, hulp_ := "gleuf") -> void:
	_i = i
	_streep = true
	_begin(Schrijver.KLINKERS.get(bord.klinker(i), "streepje_boven"), hulp_)

## Er stond net een ander klinkerteken, en dat was te horen. Nu nog eens, en na twee keer komt er meer hulp, zoals altijd.
func vraag_streepje_weer(i: int) -> void:
	vraag_streepje(i, _weer.get("hulp", hulp))
	ook = _weer.get("ook", [])
	tekens = _weer.get("tekens", [])
	_keer = _weer.get("keer", 1)
	_mis = _weer.get("mis", 0)
	if _mis >= 2 and not rustig: _help()

func _begin(teken_: String, hulp_: String) -> void:
	teken = teken_
	hulp = hulp_
	ook = []
	tekens = []
	_nr += 1
	for b in _bewegingen: b.kill()                      # een nieuwe vraag mag altijd, ook als de vorige nog goud aan het worden is
	_bewegingen.clear()
	_keer = 1
	_mis = 0
	_hulp_gevraagd = 0
	_zocht = 0
	_rek(1.0, Vector2.ZERO, Vector2.ZERO)
	_groep.show()
	if bord != null:
		bord.kijk_naar(_i, _streep)
		_licht.hide()
	_leg()
	_fase = "schuift"
	if bord == null or not bord.schuift: _ligt_goed()

## Het bord ligt goed: op de plek van de letter gaat het vak open.
func _ligt_goed() -> void:
	_fase = "schrijft"
	if bord == null: return
	bord.lig_stil()
	if not _streep: bord.zet_letter(_i, "weg", true)
	bord.tussen(_licht, hulp == "gleuf")
	_licht.show()
	if hulp == "gleuf" and not Hoofd.rust:
		_zet(_letter, {"gleuf": 0.0})
		_schuif(_letter, "gleuf", _diep(), 0.25)

## De romp van een vorige keer staat er nog.
func _romp_staat_er() -> void:
	for rij: Variant in [_raak, _peil]: rij.fill(1)
	_vloeit = true
	_romp = true
	_romp_tot = 0
	_horen = _gaten
	_zet(_letter, {"gaten": 1.0})

## Leeg: er staat nog niets, en er vloog nog niets.
func _veeg() -> void:
	if is_instance_valid(_zoeker): _zoeker_terug()
	_lijnen.clear()
	_vanaf = 0
	_gloeide = 0
	_vast = 0
	_van_de_pijl = 0
	_rest_s = 0.0
	_tik_op_rest = 0
	_af_s = -INF
	_voorsprong = 0.0
	_zei_nog = false
	_zonder_krul = false
	_eerste_streek = 0
	_bleef = 0
	_romp = false
	_horen.clear()
	_pen = false
	_houdt = false
	_stil = 0.0
	_stap = 0
	_straks = {}
	_toon = 0
	_lang = 0.0
	for l in _lichtjes: l.queue_free()
	_lichtjes.clear()
	if is_instance_valid(_donker_puntje): _donker_puntje.queue_free()
	for rij: Variant in [_raak, _peil, _vers]: rij.fill(0)
	_vloeit = true
	_inkt.leeg()
	_gloei([])
	_zet(_inkt, {"rijp": 0.0, "helder": 1.0})

# ------------------------------------------------------------------ waar de letter staat

func _leg() -> void:
	_leg_letter()
	_veeg()
	_sterren.weg()
	queue_redraw()

## Legt de letter op zijn plek op het bord, en anders zo groot mogelijk in het vlak. En maakt de gleuf.
func _leg_letter() -> void:
	var romp := Schrijver.romp(teken)
	_gaten = Schrijver.puntjes(teken)
	if bord != null:
		_schaal = bord.schaal()
		_nul = bord.past(_i, _streep).origin
		_dik = clampf(_schaal * TekenLicht.dik(teken), 15.0, 28.0)
		var hand := bord.hand(_i) if not _streep else Vector2.INF
		if hand != Vector2.INF:                                                # hij steekt zijn arm uit tot aan zijn buur
			var arm := PackedVector2Array([romp[0][-1], hand])         # met zijn eerste streek: bij Kaaf is de tweede de arm waarmee hij zwaait
			romp[0].append_array(Schrijver.verdeel(arm, maxi(2, roundi(Schrijver.lengte(arm) / Schrijver.FIJN) + 1)).slice(1))
	else:
		var k := Schrijver.kader(romp + ([_gaten] if not _gaten.is_empty() else []))
		var hier := binnen if binnen.has_area() else Rect2(Vector2.ZERO, size)
		_dik = clampf(minf(hier.size.x, hier.size.y) * GLEUF, 16.0, 28.0)
		var past := (hier.size - Vector2.ONE * 2.0 * (MARGE + _dik)) / k.size.max(Vector2.ONE)
		_schaal = clampf(minf(past.x, past.y), 0.1, GROOTST)
		_nul = hier.get_center() - k.get_center() * _schaal
		if regel > 0.0:
			var op := hier.size.y * regel - MARGE * 0.5 - _dik       # zoveel is er boven de lijn, en eronder
			var onder := hier.size.y * (1.0 - regel) - MARGE * 0.5 - _dik
			_schaal = clampf(minf(minf(op / maxf(BOVEN_DE_LIJN, -k.position.y), onder / maxf(ONDER_DE_LIJN, k.end.y)), (hier.size.x - 2.0 * (MARGE + _dik)) / maxf(BREED_OP_DE_LIJN, k.size.x)), 0.1, GROOTST)
			_nul = Vector2(hier.get_center().x - k.get_center().x * _schaal, roundf((hier.position.y + hier.size.y * regel) / PX) * PX)
	_ruim = maxf(RUIM * _dik, RUIMST)
	_gaten = _op_vlak() * _gaten
	for rij: Variant in [_punt, _streek, _langs, _lussen]: rij.clear()
	for nr in romp.size():
		var s := romp[nr]
		_punt.append_array(_op_vlak() * s)
		for i in s.size():
			_streek.append(nr)
			_langs.append((s[mini(i + 1, s.size() - 1)] - s[maxi(i - 1, 0)]).normalized())
	for rij: Variant in [_raak, _peil, _vers]: rij.resize(_punt.size())
	_maak_veld(Vector2i((size / PX).ceil()).maxi(1))

## Het vlak kreeg een andere maat, omdat het toestel draait: wat het kind al schreef groeit of krimpt mee. Alleen een lichtje dat er al lag moet opnieuw.
func _herleg() -> void:
	if bord != null: _leg_bord()
	if _fase == "schuift": _ligt_goed()
	if _fase != "schrijft": return
	var van := _op_vlak().affine_inverse()
	if is_instance_valid(_zoeker): _stap = 1             # er was net een lichtje op zoek: straks komt er weer een
	var was := {"_lijnen": _lijnen.duplicate(true), "_raak": _raak.duplicate(), "_horen": _horen.duplicate()}
	for naam: String in ["_romp", "_romp_tot", "_vanaf", "_stil", "_stap", "_toon"]: was[naam] = get(naam)
	_leg()
	var mee := _op_vlak() * van
	for l: PackedVector2Array in was["_lijnen"]: _lijnen.append(mee * l)
	_horen = mee * (was["_horen"] as PackedVector2Array)
	_raak = was["_raak"]
	for i in _raak.size(): _peil[i] = float(_raak[i])
	for naam: String in ["_romp", "_romp_tot", "_vanaf", "_stil", "_stap", "_toon"]: set(naam, was[naam])
	if _romp: _lijnen.assign(_romp_lijnen())
	if hulp != "gleuf":
		_inkt.teken(_lijnen)
		if _romp: _zet(_inkt, {"rijp": 1.0})

## Van letterhonderdsten naar het vlak.
func _op_vlak() -> Transform2D: return Transform2D(0.0, Vector2(_schaal, _schaal), 0.0, _nul)

## De kaart van de letter, en alle knoppen van de shaders. `maat` = het vlak in kunstpixels.
func _maak_veld(maat: Vector2i) -> void:
	var p := PackedVector4Array()
	for i in _punt.size():
		var nieuw := i == 0 or _streek[i] != _streek[i - 1]
		if nieuw or i % 2 == 0 or i + 1 == _punt.size() or _streek[i + 1] != _streek[i]: p.append(Vector4(_punt[i].x / PX, _punt[i].y / PX, i, float(nieuw)))
	if gaatje: for i in _gaten.size(): p.append(Vector4(_gaten[i].x / PX, _gaten[i].y / PX, _punt.size() + i, 1.0))
	_veld.size = maat
	_veldvlak.size = maat
	_veld.render_target_update_mode = SubViewport.UPDATE_ONCE
	_zet(_veldvlak, {"maat": Vector2(maat), "aantal": p.size(), "punt": p, "lus": _dik / PX if Schrijver.letter(teken) in KRUIST else 0.0})
	_stand = ImageTexture.create_from_image(Image.create_empty(256, 1, false, Image.FORMAT_RG8))
	_doek.size = maat
	_letter.size = maat
	_letter.vak = Rect2i(Rect2(_kader().position / PX, _kader().size / PX)).grow(ceili(_dik / PX) + GLOED).intersection(Rect2i(Vector2i.ZERO, maat))
	_licht.size = Vector2(maat) * PX
	var c: Dictionary = TekenGrond.KLEUR[stijl]
	_zet(_letter, {"maat": Vector2(maat), "stand": _stand, "straal": _dik / PX, "gat": _dik * TekenLicht.GAT / PX, "vanaf": float(_punt.size()), "stap": Schrijver.FIJN * _schaal / PX,
		"gleuf": _diep() * float(hulp == "gleuf"), "gaten": 1.0 if _romp else GAT_DOF, "schim": 0.0, "schijn": 1.0, "goud": -20.0, "midden": _midden() / PX, "bodem": c["bodem"], "schaduw": c["schaduw"], "lip": c["lip"]})
	_inkt.material.shader = LETTER if kwast.is_empty() else VERF
	_zet(_inkt, _inkt.begin(maat, roundi(_dik * (0.56 if kwast.is_empty() else 1.0) / PX)).merged(kwast))
	_zet(_wenk, _wenk.begin(maat, roundi(_dik * 0.6 / PX)))

## In de lucht is de gleuf van donker glas: je ziet de plek er nog doorheen.
func _diep() -> float: return 0.7 if stijl == "lucht" else 1.0

static func _zet(wat: CanvasItem, knoppen: Dictionary) -> void: for naam: String in knoppen: wat.material.set_shader_parameter(naam, knoppen[naam])

func _kader() -> Rect2: return Schrijver.kader([_punt, _gaten] if not _gaten.is_empty() else [_punt])
func _midden() -> Vector2: return _kader().get_center()

# ------------------------------------------------------------------ de vinger

## Een vinger geeft ook een namaakmuis, en een muis een namaakvinger: die tellen niet. Ligt er al een hand op het glas, dan wint de vinger die beweegt.
func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch and e.pressed: _neer(e.position, e.index)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed: _neer(e.position, 0)
	else: return
	accept_event()

func _input(e: InputEvent) -> void:
	if not _pen or e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenDrag and e.index == _vinger or e is InputEventMouseMotion and _vinger == 0: _sleep(make_input_local(e).position)
	elif e is InputEventScreenTouch and not e.pressed and e.index == _vinger: _op()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed: _op()

func _neer(p: Vector2, vinger: int) -> void:
	if _fase == "schuift": _ligt_goed()
	if _fase != "schrijft": return
	if _houdt: return
	if blijft_donker(): return Geluid.speel("tik", -10.0)    # een zacht tikje, meer niet
	if is_instance_valid(_zoeker): _mislukt()            # het begint al opnieuw: dan is wat er stond meteen weg
	if _pen:                                             # er lag al een hand: de vinger die erna komt schrijft, tenzij de eerste al echt bezig was
		if _liep if hulp == "gleuf" else Schrijver.lengte(_lijnen[-1]) > 14.0: return
		_lijnen.pop_back()
		if hulp != "gleuf" or not kwast.is_empty(): _inkt.teken(_lijnen)
	_pen = true
	_af_s = -INF                                        # het kind doet het toch zelf
	_schoof = false
	_liep = false
	_vinger = vinger
	_stap = 0
	_voorsprong = 0.0
	_zei_nog = false
	_lijnen.append(PackedVector2Array([p]))
	_net_gloeide = {"mist": _mist, "straks": _straks} if hulp != "gleuf" and not _mist.is_empty() else {}
	_gloei([])
	_straks = {}
	_plek = p
	_vaart = 0.0
	if kwast.is_empty(): Geluid.speel("tik", -14.0)
	else: klink("kwast_streek", -6.0)
	_giet(p, p)
	_tussen.clear()
	if hulp == "gleuf" and not _romp and Schrijver.letter(teken) in Schrijver.STOK: _eerste_streek = _begint_met_de_stok(p)
	if hulp == "gleuf" and not _romp: _tussen = _gaten_tussen()
	_kan_hier = 0.0
	_houdt = _romp and _zwever != null and _zwever.position.distance_to(p) < PAK
	if _houdt: _zwever.pak(p)
	else: _raken(p, p)

## Welke streek is het eerst: de trommel, of de stok? De vinger zegt het.
func _begint_met_de_stok(p: Vector2) -> int:
	var stok := _streek.find(1)
	var bezig := _raak.slice(stok).has(1)
	if bezig: return int(_open(1).x >= 0)
	return int(not _raak.has(1) and p.distance_to(_punt[stok]) < BEGIN_RUIM * _dik)

func _sleep(p: Vector2) -> void:
	p = p.clamp(Vector2.ZERO, size)
	var l := _lijnen[-1]
	var a := l[-1]
	if a.distance_to(p) < 2.0: return
	var b := l[-2].lerp(a, 0.5) if l.size() > 1 else a
	_lijnen[-1].append(p)
	var m := a.lerp(p, 0.5)                              # van midden naar midden, met een bocht: ook met weinig tussenstappen loopt de lijn rond
	var n := clampi(ceili(b.distance_to(m) / 6.0), 1, 12)
	var vorig := b
	for i in range(1, n + 1):
		var t := float(i) / n
		var q := b.lerp(a, t).lerp(a.lerp(m, t), t)
		_giet(vorig, q)
		vorig = q
	if _houdt: _zwever.position = p
	else: _raken(a, p)

func _op() -> void:
	_pen = false
	_stil = 0.0
	var l := _lijnen[-1]
	var van_de_pijl := _van_de_pijl
	if l.size() > 1: _giet(l[-2].lerp(l[-1], 0.5), l[-1])
	if hulp == "gleuf" and not _romp and not _houdt:
		if _liep: _dezelfde_weg_terug()
		else: _loopt_toch(l)
	if _houdt: _laat_vallen(l)
	elif _romp: _kijk_puntjes()
	elif not _net_gloeide.is_empty() and Schrijver.lengte(l) < SCHUIF and _net_gloeide["mist"].any(func(m: PackedVector2Array) -> bool: return TekenLicht.dichtst(l[0], m).distance_to(l[0]) < _ruim): _tikt_op_wat_gloeit()
	elif hulp == "gleuf" and not _liep and _vast > 0 and _tikt_op_het_gat(l):
		for i in _punt.size(): if _raak[i] == 0: _vul(i)
		_romp_klaar(_gaten)
	elif hulp == "gleuf" and beurt().x < 0:
		if _geklad(): _mislukt()
		else: _romp_klaar(_gaten)
	elif hulp == "gleuf" and _liep and Schrijver.in_twee(teken) and _open(0).x < 0 and _raak[_streek.find(1)] == 0: _mist_zijn_krul()      # de kar is vol, en aan zijn krul is het nog niet begonnen
	elif hulp == "gleuf" and not _liep and _tikt_op_het_restje(l):
		_lijnen.pop_back()
		_maak_het_af(0.0)
	elif hulp == "gleuf" and not _liep:                                   # dan doet het vuurvliegje meteen voor waar je begint
		_vast += 1
		_begon_goed = beurt().x >= 0 and l[0].distance_to(_punt[beurt().x]) < BEGIN_RUIM * _dik
		if _van_de_pijl > van_de_pijl and _raak.count(1) > 0: _vast = maxi(_vast, REST_NA)      # het begon wel bij de pijl, en ging de verkeerde kant op: dan helpt «Begin bij de groene pijl» niet. Meteen gloeit de rest
		_lijnen.pop_back()                                                  # en deze haal telt niet: wie eerst krabbelt mag hem daarna gewoon volmaken
		if not kwast.is_empty(): _inkt.teken(_lijnen)
		doe_voor()
		if not _bijna_af(): niets.emit()                    # is hij bijna af, dan is dat het enige dat Stip zegt: ook als het kind al bij het lichtje bezig is

## Een streek die langs dezelfde weg terugkomt (Laam: van zijn buurman omhoog, en dan weer naar beneden; de diepe Haa in het midden: van de punt terug over zijn kop). Laat het kind op het keerpunt
## los, dan staat er op die terugweg al licht. Die hoeft het niet nog eens: de pijl staat waar het donker begint, en niet op het licht.
func _dezelfde_weg_terug() -> void:
	var o := beurt()
	if o.x <= 0: return
	var tot := -1
	for i in range(o.x, o.y + 1):
		if i - maxi(tot, o.x) > 5: break                     # de bocht zelf is een paar punten lang
		for j in range(_streek.find(_streek[i]), o.x):
			if _raak[j] == 1 and _punt[j].distance_to(_punt[i]) < TERUG * _dik and _langs[j].dot(_langs[i]) < -0.5:
				tot = i
				break
	for i in range(o.x, tot + 1): _vul(i)

## Het ging al een paar keer niet, en nu begon het kind weer bij de pijl: dan loopt het licht zo ver als zijn vinger ging. (Een speler die het spel niet kende begon vijf keer precies goed, en
## ging dan terug over het licht dat er al stond.)
func _loopt_toch(l: PackedVector2Array) -> void:
	var o := beurt()
	if o.x < 0 or Schrijver.lengte(l) < SCHUIF or l[0].distance_to(_punt[o.x]) > BEGIN_RUIM * _dik: return
	_van_de_pijl += 1
	if _van_de_pijl < VERDER_NA: return
	for i in range(o.x, mini(o.y, o.x + ceili(Schrijver.lengte(l) / (Schrijver.FIJN * _schaal))) + 1): _vul(i)
	_liep = true
	_vast = 0
	_van_de_pijl = 0
	_klim(-13.0)

## De letter staat er bijna helemaal, op een spleetje na, en het kind tikt al op het gat van het lichtje. De eerste keer gloeit dat spleetje (docs/VERHAAL-4.md). Tikt het nog eens, dan ziet het dat
## niet: het is klaar met schrijven, en het lichtje komt. (Bij Faa stond er
## nog een kiertje open boven in zijn lus. Een speler tikte op het gat, en er gebeurde niets.)
func _tikt_op_het_gat(l: PackedVector2Array) -> bool:
	if not gaatje or _gaten.is_empty() or _streep or _raak.count(1) < LICHTJE_MAG * _raak.size(): return false
	for nr in _streek[-1] + 1: if _raak[_streek.find(nr)] == 0: return false      # aan de stok van Zaa is nog niet begonnen
	var k := Schrijver.kader([l])
	return k.size.length() < 3.0 * _dik and k.get_center().distance_to(TekenLicht.dichtst(k.get_center(), _gaten)) < 1.8 * _dik

## Een tik op het stuk dat gloeit is geen lichtje: het kind wijst aan wat er nog mist. Het blijft gloeien, en het vuurvliegje doet het voor. (Bij Taa werd zo'n tik een lichtje, stond er ineens
## een Noen, en woei alles weg.)
func _tikt_op_wat_gloeit() -> void:
	_lijnen.pop_back()
	_inkt.teken(_lijnen)
	_gloei(_net_gloeide["mist"])
	_straks = _net_gloeide["straks"]
	_stap = 2
	_tik_op_rest += 1
	if _tik_op_rest > 1 and _straks.is_empty() and _mist.size() == 1 and Schrijver.lengte(_mist[0]) < (1.0 - RESTJE) * 1.4 * _romp_lengte():      # nog een tik, en er mist maar een klein stuk: dat is genoeg
		_lijnen.append(_mist[0])
		_inkt.teken(_lijnen)
		_gloei([])
		_stap = 0
		_stil = 0.0
	elif _straks.is_empty(): _stil = BIJNA_NA
func _romp_lengte() -> float: return Schrijver.romp(teken).reduce(func(som: float, l: PackedVector2Array) -> float: return som + Schrijver.lengte(l), 0.0) * _schaal

## Er mist nog maar een restje. Een tik erop, of op de pijl, is een heel korte haal: dat is genoeg.
func _een_restje() -> bool: return hulp == "gleuf" and not rustig and _raak.count(1) >= RESTJE * _raak.size() and _bijna_af()
func _tikt_op_het_restje(l: PackedVector2Array) -> bool:
	if not _een_restje() or Schrijver.lengte(l) > 1.5 * SCHUIF: return false
	var o := beurt()
	return l[0].distance_to(_punt[o.x]) < BEGIN_RUIM * _dik or l[0].distance_to(TekenLicht.dichtst(l[0], _punt.slice(o.x, o.y + 1))) < _ruim

## Het restje gloeit al een poos, of het ging al een paar keer niet: dan doet het vuurvliegje het voor, en loopt het licht achter hem aan tot de letter vol is. Niemand blijft op een krulletje zitten.
## (Bij Qaaf miste het laatste stukje van zijn staart. Een speler tikte en veegde er dertien keer naast, en een keer precies op de pijl, en er gebeurde niets.)
func _restje_vanzelf(delta: float) -> void:
	if _af_s > -INF: return _loopt_verder(delta)
	if _mist.is_empty() or not _een_restje(): return
	_rest_s += delta
	if _rest_s >= RESTJE_S or _vast >= RESTJE_KEER and _stil >= BIJNA_NA + 0.5: _maak_het_af(VLIEG_S)
func _maak_het_af(eerst: float) -> void:
	_af_s = -eerst
	_af_stuk = beurt()
	_lijnen.append(_punt.slice(beurt().x, beurt().x + 1))
	if Hoofd.rust: _loopt_verder(INF)
func _loopt_verder(delta: float) -> void:
	var o := _af_stuk
	_af_s += delta
	if _af_s < 0.0: return
	var l := _lijnen[-1]
	var tot := o.y if Hoofd.rust else mini(o.y, o.x + maxi(1, ceili(delta * LOOPT_VOOR / (Schrijver.FIJN * _schaal))))
	for i in range(o.x, tot + 1):
		_vul(i)
		l.append(_punt[i])
	_lijnen[-1] = l
	_af_stuk.x = tot + 1
	_plek = _punt[tot]
	if not kwast.is_empty(): _inkt.teken(_lijnen)
	if _toon < roundi(_raak.count(1) * (TOON.size() - 1.0) / _punt.size()): _klim(-13.0)
	if tot < o.y: return
	_af_s = -INF
	_rest_s = 0.0
	_vast = 0
	_gloei([])
	if beurt().x < 0: _romp_klaar(_gaten)
	elif Schrijver.in_twee(teken) and _open(0).x < 0 and _raak[_streek.find(1)] == 0: _mist_zijn_krul()

## Licht uit de vinger. In de gleuf loopt het vanzelf waar het moet; zonder gleuf blijft het staan als een lijn.
func _giet(a: Vector2, b: Vector2) -> void:
	if kwast.is_empty(): _sterren.spoor(a, b)
	if hulp == "gleuf" and kwast.is_empty(): return
	_inkt.lijn(a / PX, b / PX, _lang / PX)
	_lang += a.distance_to(b)
	if _lang <= (TREE if kwast.is_empty() else HAAL) * (_toon + 1): return
	if kwast.is_empty(): _klim(-15.0)
	else:
		_toon += 1
		klink("kwast_streek", -9.0)

func _klim(db: float) -> void:
	_toon += 1
	Geluid.toon("tinkel", TOON[mini(_toon, TOON.size() - 1)], db)

## Welke punten van de romp kwam de vinger langs? Daar loopt de gleuf vol, van de pijl af: wie achteraan begint of alleen tikt krijgt geen licht mee.
func _raken(a: Vector2, b: Vector2) -> void:
	var gleuf := hulp == "gleuf"
	var l := _lijnen[-1]
	if gleuf and not _schoof:
		if l[0].distance_to(b) < SCHUIF: return
		_schoof = true
		a = l[0]
	var k := l.size() - 1
	while k > 0 and l[k].distance_to(b) < 12.0: k -= 1
	var heen := (b - l[k]).normalized()                                  # nul bij een tik: dan telt alles wat eronder ligt
	var nieuw := false
	var verder := true
	while verder:                                                        # elk stukje licht maakt weer een stukje verder vrij
		verder = false
		var mag := _vrij_stuk() if gleuf else Vector2i(0, _punt.size() - 1)
		var begin := maxf(_ruim, BEGIN_RUIM * _dik) if gleuf and mag.y >= mag.x and _raak[mag.x] == 0 and l[0].distance_to(_punt[mag.x]) < BEGIN_RUIM * _dik else 0.0      # aan deze streek is nog niet begonnen, en de vinger landde bij de pijl
		for i in range(mag.x, mag.y + 1):
			var mee := heen == Vector2.ZERO or absf(heen.dot(_langs[i])) > 0.45           # dwars eroverheen vult alleen wat er vlak onder ligt
			if gleuf and heen.dot(_langs[i]) < 0.0: continue                              # tegen de streek in loopt er geen licht mee: zo leert de hand de goede kant
			if _raak[i] == 1 or Geometry2D.get_closest_point_to_segment(_punt[i], a, b).distance_to(_punt[i]) > maxf(begin, _ruim if mee else _dik * DWARS): continue
			nieuw = true
			verder = gleuf
			_vul(i)
	for g: Vector2i in _tussen.duplicate():                              # een overgeslagen tandje: de letter ging verder, en nu komt de vinger er terug. Welke kant hij op gaat is dan niet belangrijk
		if not range(g.x, g.y + 1).any(func(i: int) -> bool: return Geometry2D.get_closest_point_to_segment(_punt[i], a, b).distance_to(_punt[i]) < _ruim): continue
		for i in range(g.x, g.y + 1): _vul(i)
		_tussen.erase(g)
		nieuw = true
	if not nieuw: return
	_vast = 0
	_rest_s = 0.0
	_van_de_pijl = 0
	if gleuf and not _liep and kwast.is_empty(): _lijnen[-1] = PackedVector2Array([a, b])      # wat de vinger deed voor er licht liep telt niet mee
	_liep = true
	if gleuf and kwast.is_empty() and _toon < roundi(_raak.count(1) * (TOON.size() - 1.0) / _punt.size()): _klim(-13.0)
	for nr in _streek[-1] + 1: if _open(nr).x < 0: for i in _punt.size(): if _streek[i] == nr and _raak[i] == 0: _vul(i)

## Het stuk van de streek die aan de beurt is waar nu licht bij mag: van zijn begin tot een eindje voorbij het voorste licht. Sneed het kind een tandje af, dan loopt het licht dus door met
## zijn vinger, en blijft dat tandje leeg tot het er terugkomt.
func _vrij_stuk() -> Vector2i:
	var o := beurt()
	if o.x < 0: return Vector2i(0, -1)
	var van := _streek.find(_streek[o.x])
	var eind := van + _streek.count(_streek[o.x]) - 1
	return Vector2i(van, mini(eind, maxi(o.x, _voorste(van, eind) + 1) + ceili(VOORUIT * _dik / (Schrijver.FIJN * _schaal))))

## Het verste punt van deze streek waar al licht staat; van - 1 = nog nergens.
func _voorste(van: int, eind: int) -> int:
	for i in range(eind, van - 1, -1): if _raak[i] == 1: return i
	return van - 1

## De gaten in de streek die aan de beurt is, met licht aan allebei de kanten: [van, tot].
func _gaten_tussen() -> Array[Vector2i]:
	var uit: Array[Vector2i] = []
	var o := beurt()
	if o.x < 0: return uit
	var van := _streek.find(_streek[o.x])
	var voorste := _voorste(van, van + _streek.count(_streek[o.x]) - 1)
	var begin := -1
	for i in range(van, voorste + 1):
		if _raak[i] == 0:
			if begin < 0: begin = i
		elif begin >= 0:
			if begin > van: uit.append(Vector2i(begin, i - 1))
			begin = -1
	return uit

func _vul(i: int) -> void:
	_raak[i] = 1
	_vers[i] = 1.0
	_vloeit = true

## Het licht stroomt: elk geraakt punt loopt in een paar beelden vol. De shader krijgt per punt hoe ver het dichtste licht is, en hoe vers.
func _stroom(delta: float) -> void:
	if not _vloeit or hulp != "gleuf" and _fase != "goud" or not kwast.is_empty(): return
	_vloeit = false
	var n := _punt.size()
	var ver := PackedFloat32Array()
	ver.resize(n)
	for i in n:
		if _raak[i] == 1 and _peil[i] < 1.0: _peil[i] = 1.0 if Hoofd.rust else minf(1.0, _peil[i] + delta / 0.16)
		_vers[i] = maxf(0.0, _vers[i] - delta / 0.9)
		_vloeit = _vloeit or _vers[i] > 0.0
		ver[i] = 1.0 - _peil[i] if _peil[i] > 0.0 else 3.0                # in halve gleuven
	var stap := Schrijver.FIJN * _schaal / _dik
	for i in range(1, n): if _streek[i] == _streek[i - 1]: ver[i] = minf(ver[i], ver[i - 1] + stap)
	for i in range(n - 2, -1, -1): if _streek[i] == _streek[i + 1]: ver[i] = minf(ver[i], ver[i + 1] + stap)
	var rij := PackedByteArray()
	rij.resize(512)
	for i in n:
		for k: int in [i, i + 1]:                                         # ook in het vakje erna: de shader leest tussen twee punten in
			rij[k * 2] = int((1.0 - minf(ver[i], 3.0) / 3.0) * 255.0)
			rij[k * 2 + 1] = int(_vers[i] * 255.0)
	_stand.update(Image.create_from_data(256, 1, false, Image.FORMAT_RG8, rij))

## Het eerste stuk van een streek waar nog niemand was: [van, tot] in _punt; (-1, -1) = vol genoeg. Een klein gaatje telt niet.
func _open(nr: int) -> Vector2i:
	var van := _streek.find(nr)
	var n := _streek.count(nr)
	var begin := -1
	for i in range(van, van + n + 1):
		if i < van + n and _raak[i] == 0:
			if begin < 0: begin = i
		elif begin >= 0:
			if (i - begin) * Schrijver.FIJN * _schaal > GAATJE: return Vector2i(begin, i - 1)
			begin = -1
	return Vector2i(-1, -1)

## Het stuk van de romp dat nu aan de beurt is; (-1, -1) = de romp is vol.
func beurt() -> Vector2i:
	if not _romp and not _punt.is_empty(): for nr: int in range(_eerste_streek, _streek[-1] + 1) + range(_eerste_streek): if _open(nr).x >= 0: return _open(nr)
	return Vector2i(-1, -1)

## Ging de vinger vooral naast de letter? Dan was het kliederen, ook als onderweg alles geraakt is. Een gleuf inkleuren mag.
func _geklad() -> bool:
	var punten := _korrels(_lijnen, 200)
	return Array(punten).filter(func(p: Vector2) -> bool: return p.distance_to(TekenLicht.dichtst(p, _punt)) > _ruim).size() > punten.size() / 2

# ------------------------------------------------------------------ kijken wat er staat

func _process(delta: float) -> void:
	if teken == "": return
	_t += delta
	_stroom(delta)
	_inkt.bij()
	_wenk.bij()
	_sterren.stap(delta)
	_schijn(delta)
	_beeld.emit(delta)
	if _fase == "schuift" and not bord.schuift: _ligt_goed()
	if _fase != "schrijft" or _pen: return
	if blijft_donker(): return                               # zijn letter is goed en af: niemand vraagt nog om een lichtje, en er wijst niets
	_stil += delta
	if not rustig and not _zei_nog: _wat_mist_er_nog()
	_restje_vanzelf(delta)
	if _fase != "schrijft" or _af_s > -INF: return
	if _romp: _wacht_op_lichtjes()
	elif _lijnen.is_empty():
		if rustig:
			if bord != null and _stil > LOKT_NA:
				_stil = LOKT_NA * 0.4
				licht_op()
		elif hulp == "hoofd" and _stil - _voorsprong > PIJLEN_NA or hulp == "pijlen" and _stil - _voorsprong > GLEUF_NA: _help()
	elif hulp == "gleuf":
		if beurt().x < 0: _romp_klaar(_gaten)                # hij stond er al helemaal toen de gleuf kwam: het kind tikte op Stip voor er iemand naar zijn letter keek
	elif _stap == 2:
		if is_instance_valid(_zoeker):
			if _stil > ZEG_NA + ZOEKT_NA[1]: _zoeker_ziet_niets()
		elif not _straks.is_empty() and _stil > NEEM_NA: _neem(_straks)
		elif _stil > WENK_NA and not _zonder_krul: _mislukt()      # op een krul wacht het zo lang als het duurt, net als op een lichtje
	elif _stil > [KIJK_NA, ZEG_NA][_stap]:
		_stap += 1
		if _stap == 1: _kijk()
		else: _zeg()

## Is de letter bijna af? In de gleuf is er dan nog een klein stukje leeg; anders gloeit er al een stuk dat mist. Is er aan een streek nog niet begonnen (de krul van Kaaf), dan is het
## geen stukje.
func _bijna_af() -> bool:
	if _fase != "schrijft" or _romp or _streep and hulp != "gleuf": return false
	if hulp != "gleuf": return _stap == 2 and not _mist.is_empty() and _straks.is_empty() and not _zonder_krul
	var o := beurt()
	if o.x < 0 or _raak.count(1) < BIJNA * _raak.size() and _vast < REST_NA: return false
	var van := _streek.find(_streek[o.x])
	return _raak.slice(van, van + _streek.count(_streek[van])).count(1) > 0

## Het kind houdt op, en er mist nog iets. Is het een stukje van de letter, dan gloeit dat; de plek van zijn lichtje nog niet, want er is steeds maar een ding aan de beurt. Zijn het de
## lichtjes van een nieuwe letter die er een oude mee wordt (Sien, Taa, Raa), dan blijft die gewoon staan.
func _wat_mist_er_nog() -> void:
	if _bijna_af():
		if _stil < BIJNA_NA: return
		_zei_nog = true
		if hulp == "gleuf":
			var o := beurt()
			_gloei([_punt.slice(maxi(0, o.x - 1), o.y + 2)])
			Geluid.speel("hint", -8.0)
		nog.emit("stukje", 1)
	elif _romp and _stil >= TWEEDE_NA and _wacht_op_de_nieuwe() and _alles_ligt():
		_zei_nog = true
		var over := _horen.size() - _lichtjes.size()
		var oud: String = Schrijver.OUD.get(Schrijver.letter(teken), "-")
		if Schrijver.letter_van(teken, _lichtjes.size(), 0) == oud: nog.emit(oud, over)
		elif over < _horen.size(): nog.emit("lichtje", over)

## Hoort hier een nieuwe letter die een oude is met meer lichtjes, en staan die er nog niet allemaal? Dan wacht het vlak, zo lang als het duurt. Mag het kind zelf kiezen hoeveel, dan niet:
## dan is de oude ook goed. Ligt er bij Taa, Jaa of Qaaf een lichtje goed, dan blijft dat ook liggen, en wacht het op het tweede. (Een speler zette het eerste, keek even, en zette het tweede: toen
## vloog het eerste net weer weg.)
func _wacht_op_de_nieuwe() -> bool:
	return (Schrijver.OUD.has(Schrijver.letter(teken)) or not _lichtjes.is_empty()) and gaatje and not rustig and _lichtjes.size() < _horen.size() and klopt() \
		and not ook.any(func(t: String) -> bool: return Schrijver.letter(t) != Schrijver.letter(teken) and Schrijver.familie(t) == Schrijver.familie(teken))

## Kent het kind deze letter? De opgerolde Taa is geen letter die thuiskomt: die staat bij de tekens (kern/staat.gd).
func _kent(letter: String) -> bool: return letter in kent or letter in Staat.tekens()

## Wat staat er? `ook_goed` = wat er behalve de letter zelf nog goed is. Staat er een ander klinkerteken, dan zegt `klinker` welk.
func _oordeel(lijnen: Array, ook_goed := ook) -> Dictionary:
	var negeer := Schrijver.EIGEN_ROMP.filter(func(l: String) -> bool: return not _kent(l) and l != Schrijver.letter(teken) and not ook_goed.any(func(t: String) -> bool: return Schrijver.letter(t) == l))
	if not _streep: return Schrijver.oordeel(teken, lijnen, _op_vlak(), ook_goed, negeer)
	var s := Schrijver.klinker(lijnen, _letter_onder(), _schaal, Schrijver.letter(teken) if tekens.size() < 2 else "", Staat.tekens())
	if s in ["krul", "rondje", "vogeltje", "dubbel"] and ["waaw_los", "miem_los", "haa_los", "sien_los", "sjien_los"].any(func(t: String) -> bool: return t in ook) and _is_een_hele_letter(lijnen): s = "anders"
	if s == "anders" and not ook_goed.is_empty():             # of begint het kind aan een nieuwe letter?
		var u := Schrijver.oordeel(ook_goed[0], lijnen, Transform2D(), ook_goed.slice(1), negeer)
		if u["romp"]: return u
	if s == "kuiltje": return {"soort": "stuk", "teken": teken, "letter": "", "romp": false, "horen": PackedVector2Array(), "mist": [Schrijver.nog_een_kuiltje(lijnen, Rect2(Vector2.ZERO, size).grow(-_dik))], "klinker": "", "nog": "kuiltje"}
	if s == "een_krul": return {"soort": "stuk", "teken": teken, "letter": "", "romp": false, "horen": PackedVector2Array(), "mist": [Schrijver.nog_een_krul(lijnen, Rect2(Vector2.ZERO, size).grow(-_dik))], "klinker": "", "nog": "krul"}
	if s == "een_streepje": return {"soort": "stuk", "teken": teken, "letter": "", "romp": false, "horen": PackedVector2Array(), "mist": [Schrijver.nog_een_streepje(lijnen, Rect2(Vector2.ZERO, size).grow(-_dik))], "klinker": "", "nog": "streepje"}
	var goed := s == Schrijver.letter(teken) or s in tekens
	return {"soort": "goed" if goed else "leeg" if s == "leeg" else "anders", "teken": teken, "letter": "", "romp": goed, "horen": PackedVector2Array(), "mist": [], "klinker": s if s in Schrijver.KLINKERS else ""}

## Een krul is een kleine Waaw, of een kleine Miem. Op de toeter mag het kind ook een nieuwe letter schrijven: dan is het zo'n letter als hij groot is, en over de letter heen staat die er al is.
func _is_een_hele_letter(lijnen: Array) -> bool:
	var k := Schrijver.kader(lijnen)
	return k.size.y > 85.0 * _schaal and k.end.y > _letter_onder().get_center().y

## De letter waar het klinkerteken bij hoort, op het vlak.
func _letter_onder() -> Rect2:
	var v := bord.vlak_van(_i)
	return Rect2(v.position + bord.position, v.size)

## Het kind houdt even op. Staat de romp er al?
func _kijk() -> void:
	var zelf := ook.filter(func(t: String) -> bool: return Schrijver.letter(t) == Schrijver.letter(teken) or Schrijver.KRUL_VAN.has(t))      # op een andere letter wachten we nog even: een halve Baa lijkt op Raa. Alleen Kaaf herkent iedereen
	var u := _oordeel(_lijnen, zelf)
	if not u["romp"] and _vanaf > 0:                                      # of begon het naast wat er gloeide opnieuw?
		var v := _oordeel(_lijnen.slice(_vanaf), zelf)
		if v["romp"]:
			_laat_oud()
			u = v
	if u["teken"] != teken: _neem(u)
	elif u.get("krul", false) and Schrijver.in_twee(teken): _mist_zijn_krul()
	elif u["romp"]:
		if _streep and u["klinker"] != Schrijver.letter(teken): _wissel_klinker(u["klinker"])
		_romp_klaar(u["horen"])

## De kar van Kaaf staat er. En zijn krul? Of de trommel van de dikke Taa, en zijn stok? Dat vraagt Stip een keer; daarna gloeit waar hij hoort.
func _mist_zijn_krul() -> void:
	if _zonder_krul: return
	_zonder_krul = true
	romp_af.emit()

## Het is nog niet af, en het kind is klaar: een stuk dat mist gaat gloeien, een andere letter komt dag zeggen, en al het andere waait weg.
func _zeg() -> void:
	var u := _oordeel(_lijnen)
	if u["soort"] == "anders" and _vanaf > 0:
		var v := _oordeel(_lijnen.slice(_vanaf))
		if v["soort"] == "stuk" or v["romp"]:
			_laat_oud()
			u = v
	if u["teken"] != teken:                                   # iets anders dat ook goed is
		if u["mist"].is_empty() or u["letter"] == Schrijver.letter(teken): return _neem(u)
		_straks = u                                           # maar het kan nog het begin zijn van wat er gevraagd was: dan gloeit eerst de rest
	if u["soort"] == "leeg":                                  # heel klein geschreven: het waait weg, en het vuurvliegje laat zien hoe groot hij hoort te zijn
		if stijl == "lucht" and _lijnen.any(func(l: PackedVector2Array) -> bool: return Schrijver.lengte(l) > 2.0 * SCHUIF): return _komt_kijken()      # niet voor een tikje
		_mislukt()
		doe_voor()
		return
	if u["teken"] == teken and u["romp"] and not _streep: return _romp_klaar(u["horen"])      # _kijk() twijfelde nog of het een kar zonder krul was; nu past niets anders beter
	if u.has("straks"): _straks = u["straks"]                 # een kar zonder krul, of toch een Laam? Komt er geen krul, dan is het die
	if u.get("krul", false) and Schrijver.letter(teken) in Schrijver.STOK: u["mist"] = [_past_erin(u["mist"][0])]
	if u["soort"] == "ander": _andere_letter(u["letter"])
	elif u.get("klinker", "") != "": _ander_teken(u["klinker"])
	elif _gloeide < GLOEIT_KEER and (u["soort"] == "stuk" or not _straks.is_empty()) and Rect2(Vector2.ZERO, size).grow(_dik).encloses(Schrijver.kader(u["mist"])):      # past het stuk er niet meer bij, dan liever opnieuw
		_vanaf = _lijnen.size()
		_gloeide += 1
		_gloei(u["mist"])
		Geluid.speel("hint", -8.0)
		if u.has("nog"): nog.emit(u["nog"], 1)
	elif not _straks.is_empty(): _neem(_straks)
	else: _mislukt()

## Een stok die boven het vlak uitsteekt wordt korter: anders waait een trommel weg waar alleen nog een stok op moet.
func _past_erin(l: PackedVector2Array) -> PackedVector2Array:
	var kort := PackedVector2Array(Array(l).filter(func(p: Vector2) -> bool: return p.y > 0.5 * _dik))
	return kort if kort.size() > 1 and Schrijver.lengte(kort) > 0.45 * Schrijver.lengte(l) else l

## Een ander klinkerteken dan er hoort. Op de toeter laat de regie dat horen, en vraagt ze het daarna weer.
func _ander_teken(klinker: String) -> void:
	_weer = {"hulp": hulp, "keer": _keer + 1, "mis": _mis + 1, "ook": ook, "tekens": tekens}
	ander_teken.emit(klinker)
	if _fase == "schrijft" and not _lijnen.is_empty(): _mislukt()

## Op de toeter koos het kind dit klinkerteken: vanaf nu staat dat op het leitje.
func _wissel_klinker(klinker: String) -> void:
	var w := Schrift.klank(str(bord.letter(0)["wie"]), false, klinker)
	var s := Streken.van_woord(w)
	bord.zet_los(w, s if s != null else Schrift.van(w), ["kaal"])
	bord.kijk_naar(0, true, true)
	teken = Schrijver.KLINKERS[klinker]
	_leg_letter()
	_inkt.teken(_lijnen)
	_inkt.bij()

## Dit stuk mist nog, en gloeit. [] = er gloeit niets.
func _gloei(lijnen: Array) -> void:
	_mist = lijnen
	if lijnen.is_empty(): _wenk.leeg()
	else: _wenk.teken(lijnen)

## Wat het kind schreef is iets anders dat ook goed is: dan was dat de vraag. Is het dezelfde letter in een andere vorm, dan wordt hij hier de vorm van deze plek; alleen met
## de kwast kan dat niet, want daar blijft staan wat het kind schreef. Dan licht zijn vorm even op. Een Haa met een rondje in plaats van twee mag wel zo blijven staan (verhaal 4).
func _neem(u: Dictionary) -> void:
	_straks = {}
	_gloei([])
	if u["letter"] == Schrijver.letter(teken):
		if not kwast.is_empty() and not u["letter"] in ["alif", "haa"]:
			_mislukt()
			licht_op()
			return
	else: _word(u["teken"])
	_romp_klaar(u["horen"])

## Van nu af is dit de letter. Wat het kind schreef blijft staan waar het staat.
func _word(teken_: String) -> void:
	if _streep: haal_bord_weg()                               # een nieuwe letter, in plaats van een streepje op de oude
	teken = teken_
	_leg_letter()
	for rij: Variant in [_raak, _peil]: rij.fill(int(hulp == "gleuf"))      # in de gleuf staat het licht er al
	_vers.fill(0.0)
	_vloeit = true
	if hulp == "gleuf": return
	_inkt.teken(_lijnen)
	_inkt.bij()

## Wat er stond voor het stuk ging gloeien telt niet meer.
func _laat_oud() -> void:
	_sterren.waai(_korrels(_lijnen.slice(0, _vanaf), 50))
	_lijnen = _lijnen.slice(_vanaf)
	_vanaf = 0
	_inkt.teken(_lijnen)

# ------------------------------------------------------------------ te klein om van ver te zien

## In de lucht moet het groot. Is het te klein, dan ziet het kind waarom er niets gebeurt: van de toren komt een lichtje kijken, halverwege zoekt het rond, en het gaat weer terug.
## Pas dan waait weg wat er stond, en licht de letter op zo groot als hij hoort. Er is niets mis, en wie opnieuw begint hoeft er niet op te wachten.
func _komt_kijken() -> void:
	_zoeker = _nieuw_lichtje(_hier_vandaan())
	if Hoofd.rust: return _zoeker_ziet_niets()
	Geluid.speel("lichtje_vlieg", -4.0)
	_zoeker.vlieg(_zoeker.position.lerp(Schrijver.kader(_lijnen).get_center(), 0.6), ZOEKT_NA[0], func(l: TekenLicht.Lichtje) -> void: l.zoek())

func _zoeker_ziet_niets() -> void:
	_mislukt()                                           # en het lichtje gaat terug
	doe_voor()
	te_klein.emit()

func _zoeker_terug() -> void:
	if not Hoofd.rust: Geluid.speel("lichtje_op", -4.0)      # als een vraag
	_zoeker.vlieg(_hier_vandaan(), 0.7, func(l: TekenLicht.Lichtje) -> void: l.queue_free())
	_zoeker = null

# ------------------------------------------------------------------ de lichtjes

## De romp staat er. Zonder puntjes is de letter dan af. Zette het kind de puntjes er al, dan komen de lichtjes meteen.
func _romp_klaar(horen: PackedVector2Array) -> void:
	_stil = 0.0
	_romp = true
	_romp_tot = _lijnen.size()
	_horen = horen
	if hulp == "gleuf":                                                   # even wit van trots, en dan goudgeel
		_vers.fill(1.0)
		_vloeit = true
		_schuif(_letter, "gaten", 1.0, 0.4)                                # nu zijn de lichtjes aan de beurt
		var eind := _lijnen[-1][-1]
		if not _gaten.is_empty() and eind.distance_to(TekenLicht.dichtst(eind, _gaten)) < RUIM * _dik: _roep(TekenLicht.dichtst(eind, _gaten))      # in een adem door naar het puntje
	else:
		_schuif(_inkt, "rijp", 1.0, 0.5)
		_kijk_puntjes()
	if not _lichtjes.is_empty(): return
	if _gaten.is_empty() and not _kan_nog_een_ander_worden(): _gelukt()
	elif not _gaten.is_empty(): romp_af.emit()

## De diepe Haa is al af zonder lichtje, en Ajn ook als er een Ghajn mag komen (verhaal 6). Dan wacht het vlak nog even, voor wie er toch een lichtje bij wil zetten.
func _kan_nog_een_ander_worden() -> bool:
	var wie := Schrijver.letter(teken)
	return hulp != "gleuf" and not _streep and (wie == "haa_dik" or wie in Schrijver.BLIJFT or wie == "ajn" and ook.any(func(t: String) -> bool: return Schrijver.letter(t) == "ghajn"))

## In de gleuf: waar zou het lichtje van een letter uit `ook` horen, aan deze kant? Vector2.INF = nergens.
func _gat_van_een_ander(p: Vector2) -> Vector2:
	for t: String in ook: if Schrijver.familie(t) == Schrijver.familie(teken):
		for g in _op_vlak() * Schrijver.puntjes(t): if _boven(g) == _boven(p) and not _bezet(g, 1.0): return g
	return Vector2.INF

## De lijnen van de romp, zonder puntjes.
## Het vogeltje heeft geen puntjes: zet het kind het haakje en het streepje los van elkaar neer, dan horen ze er allebei bij. Bij het dubbel-teken de twee kuiltjes ook. Alleen een tikje telt niet mee.
func _romp_lijnen() -> Array:
	if hulp == "gleuf": return _lijnen.slice(0, _romp_tot)
	if teken in [Schrijver.KLINKERS["vogeltje"], Schrijver.KLINKERS["dubbel"], Schrijver.KLINKERS["anstreepjes"], Schrijver.KLINKERS["oenkrullen"]]: return _lijnen.filter(func(l: PackedVector2Array) -> bool: return Schrijver.lengte(l) > VOGEL_TIK * _schaal)
	return Schrijver.splits(teken, _lijnen, _schaal)["romp"]

## Er kwam iets bij: is het een puntje? Dan komt er een lichtje. In de gleuf is de goede kant van de letter al goed genoeg. Een a-streepje heeft er nooit een: zette het kind er
## een stip bij, dan is het streepje gewoon goed.
func _kijk_puntjes() -> void:
	if _streep: return
	if hulp != "gleuf":
		if _schreef_hem_nog_eens():
			_sterren.waai(_korrels([_lijnen.pop_back()], 40))
			_inkt.teken(_lijnen)
			return
		for p: Vector2 in Schrijver.splits(teken, _lijnen, _schaal)["puntjes"]:
			if not _bezet(p, Schrijver.SAMEN * _schaal): _roep(p)
		return
	var k := Schrijver.kader([_lijnen[-1]])
	var p := k.get_center()
	if _gaten.size() == 3 and _lichtjes.is_empty() and not Schrijver.dakje(_lijnen[-1], _schaal).is_empty() and _boven(p) == _boven(_gaten[0]) and p.distance_to(Schrijver.kader([_gaten]).get_center()) < 4.0 * _dik:
		for g in _gaten: _roep(g)                                         # drie puntjes als een dakje, zoals grote mensen ze schrijven
		return
	var vrij := PackedVector2Array(Array(_gaten).filter(func(g: Vector2) -> bool: return not _bezet(g, 1.0)))
	if vrij.size() > 1 and _veegt_er_twee(vrij): return
	if vrij.is_empty() or k.size.length() > 5.0 * _dik: return
	var gat := TekenLicht.dichtst(p, vrij)
	var los := p.distance_to(TekenLicht.dichtst(p, _punt)) > 1.2 * _dik
	if p.distance_to(gat) < 1.8 * _dik or los and _boven(p) == _boven(gat): _roep(gat)
	elif los: _roep(_gat_van_een_ander(p) if _gat_van_een_ander(p) != Vector2.INF else p)

## De romp staat er al, en het kind trekt hem nog eens over. Dat hoeft niet, en het blijft niet staan: anders telt het mee als het lichtje komt, en zegt Stip dat het nog een plekje zoekt terwijl het
## goed ligt. (Een speler schreef Faa drie keer over elkaar, en tikte toen precies op de goede plek.)
func _schreef_hem_nog_eens() -> bool:
	var l := _lijnen[-1]
	if _lijnen.size() <= _romp_tot or not kwast.is_empty() or Schrijver.lengte(l) < NOG_EENS * _dik: return false
	var punten := Array(_korrels([l], 40))
	var eerder := _lijnen.slice(0, -1)
	return punten.filter(func(p: Vector2) -> bool: return eerder.any(func(e: PackedVector2Array) -> bool: return TekenLicht.dichtst(p, e).distance_to(p) < 2.0 * _dik)).size() > 0.8 * punten.size()

## Twee puntjes in een veeg, zoals grote mensen ze schrijven: dan komen er twee lichtjes.
func _veegt_er_twee(vrij: PackedVector2Array) -> bool:
	var l := _lijnen[-1]
	var ver := Schrijver.lengte(l)
	var twee := Array(vrij)
	twee.sort_custom(func(a: Vector2, b: Vector2) -> bool: return TekenLicht.dichtst(a, l).distance_to(a) < TekenLicht.dichtst(b, l).distance_to(b))
	twee = twee.slice(0, 2)
	var tussen: float = twee[0].distance_to(twee[1])
	if ver < tussen * 0.6 or ver > tussen * 3.0 or TekenLicht.dichtst(twee[1], l).distance_to(twee[1]) > 1.8 * _dik: return false
	for g: Vector2 in twee: _roep(g)
	return true

## Het kind pakte het lichtje op dat hier rondzweefde, en laat het los. Onder of boven de letter telt dat als een tik daar. Kwam het bijna niet van zijn plaats, of ligt het ergens
## anders, dan springt het weer terug, en wacht het tot het kind weet waar het heen moet.
func _laat_vallen(l: PackedVector2Array) -> void:
	_houdt = false
	var k := Schrijver.kader([_punt])
	if l[0].distance_to(l[-1]) > 2.0 * _dik and absf(l[-1].x - k.get_center().x) < k.size.x * 0.5 + 2.0 * _dik:
		_lijnen[-1] = PackedVector2Array([l[-1]])
		_kijk_puntjes()
	if _zwever == null: return
	_lijnen.pop_back()
	Geluid.toon("tinkel", 12, -8.0)
	_zwever.terug()
	if l[0].distance_to(l[-1]) > 2.0 * _dik: return
	_kan_hier = KAN_HIER_S                               # alleen een tikje: dan ziet het kind waar het lichtje heen kan. Welke van de twee het wordt kiest het zelf
	tikt_op_lichtje.emit()

func _bezet(p: Vector2, ruim: float) -> bool: return _lichtjes.any(func(l: TekenLicht.Lichtje) -> bool: return l.naar.distance_to(p) < ruim)
func _boven(p: Vector2) -> bool: return Schrijver.staat_boven(teken, p, [_punt] if hulp == "gleuf" else _romp_lijnen(), ook)

## Een lichtje komt aanvliegen en landt op p.
func _roep(p: Vector2) -> void:
	if donker: return _blijft_donker(p)
	var l := _zwever if _zwever != null else _nieuw_lichtje(_hier_vandaan())
	_zwever = null
	_lichtjes.append(l)
	Geluid.speel("lichtje_vlieg")
	l.vlieg(p, VLUCHT, _geland)

## Bij de allerlaatste letter zijn alle lichtjes al thuis (docs/VERHAAL-7.md, hoofdstukje 4). Het puntje blijft donker, tot iemand het aansteekt: steek_aan().
var donker := false
var _donker_puntje: Sprite2D
func _blijft_donker(p: Vector2) -> void:
	_stil = 0.0
	Geluid.speel("tik", -10.0)
	if is_instance_valid(_donker_puntje): return
	_donker_puntje = Sprite2D.new()
	_donker_puntje.texture = Schrift.rondje(maxi(3, roundi(_dik * TekenLicht.GAT / PX)), Color("4a3a5a"))
	_donker_puntje.scale = Vector2(PX, PX)
	var hoort := _horen if not _horen.is_empty() else _gaten
	if not hoort.is_empty(): p = hoort[0]                    # waar het kind het ook zette, het ligt goed: het mag geen tel denken dat het aan zijn puntje ligt
	_donker_puntje.position = p
	_groep.add_child(_donker_puntje)
	bleef_donker.emit(get_global_transform() * p)
## Het puntje ligt er, en wacht op steek_aan().
func blijft_donker() -> bool: return donker and is_instance_valid(_donker_puntje)
func steek_aan() -> void:
	donker = false
	if not is_instance_valid(_donker_puntje): return
	var p := _donker_puntje.position
	_donker_puntje.queue_free()
	_donker_puntje = null
	var l := _nieuw_lichtje(p - Vector2(0, 3))
	_lichtjes.append(l)
	l.vlieg(p, 0.12, _geland)

## Waar de lichtjes vandaan komen, op het vlak.
func _hier_vandaan() -> Vector2: return get_global_transform().affine_inverse() * vandaan if vandaan != Vector2.INF else Vector2(-20.0, -120.0)

func _nieuw_lichtje(p: Vector2) -> TekenLicht.Lichtje:
	var l := TekenLicht.Lichtje.new()
	l.straal = roundi(_dik * TekenLicht.GAT / PX)
	l.sterren = _sterren
	l.position = p
	_groep.add_child(l)
	return l

## Er zweeft hier al een lichtje rond (een punt op het scherm): dat vliegt straks naar zijn plek, in plaats van een van de toren.
func laat_zweven(p: Vector2) -> void:
	if _zwever == null: _zwever = _nieuw_lichtje(get_global_transform().affine_inverse() * p)
	_zwever.zweef()

func _geland(l: TekenLicht.Lichtje) -> void:
	_stil = 0.0
	if hulp != "gleuf": _inkt.teken(_romp_lijnen())
	Geluid.toon("lichtje_land", TOON[mini(_lichtjes.find(l), TOON.size() - 1)], 0.0)
	lichtje_geland.emit(_lichtjes.find(l))

## Liggen de lichtjes die er zijn aan de goede kant, en zijn het er niet te veel?
func klopt() -> bool:
	var telt := func(l: Variant) -> int: return Array(l).filter(_boven).size()
	var ligt := _lichtjes.map(func(l: TekenLicht.Lichtje) -> Vector2: return l.naar)
	return telt.call(ligt) <= telt.call(_horen) and ligt.size() - telt.call(ligt) <= _horen.size() - telt.call(_horen)

func _alles_ligt() -> bool: return _lichtjes.all(func(l: TekenLicht.Lichtje) -> bool: return l.ligt())

## De romp staat er. Zijn er lichtjes, dan wachten we even of er nog een bij komt, en dan tellen we.
func _wacht_op_lichtjes() -> void:
	if _lichtjes.is_empty() and _gaten.is_empty() and _stil >= (NOG_EVEN if _bleef == 0 else BLIJFT_S):
		_gelukt()                                            # niet `return _gelukt()`: die wacht zelf nog, en dat geeft in de browser een motorfout
		return
	if _lichtjes.is_empty() or not _alles_ligt() or _stil < (LIGT_NA if hulp == "gleuf" else TEL_NA) and not (Hoofd.rust and _tel()["soort"] == "goed"): return
	if hulp == "gleuf" and gaatje and _lichtjes.size() < _gaten.size() and _lichtjes.all(func(l: TekenLicht.Lichtje) -> bool: return l.naar in _gaten): return
	if _lichtjes.size() < _horen.size() and (_stil < TWEEDE_NA or _wacht_op_de_nieuwe()) and klopt(): return      # Taa en Jaa hebben er twee: het eerste ligt goed, en het tweede komt nog. Kiest het kind zelf hoeveel (geen gaatje: de dadelkraam), dan telt een lichtje daarna ook
	var u := _tel()
	if u["soort"] == "goed":
		if u["letter"] != Schrijver.letter(teken): _word(u["teken"])
		_gelukt()
	elif _gaten.is_empty() and Schrijver.letter(teken) in Schrijver.BLIJFT and (u["soort"] == "ander" or not _lichtjes.any(func(l: TekenLicht.Lichtje) -> bool: return _boven(l.naar))): _blijft(u["letter"])
	elif u["soort"] == "ander": _andere_letter(u["letter"])
	else: _zoekt()

## Deze letter is af zonder lichtje, en het kind zette er toch een bij. Het lichtje zweeft weer op, en de letter blijft staan. Daad en Zaa kijken even om de hoek; Jaa hoeft dat niet te doen: zijn
## lichtjes slapen alleen maar (VERHAAL-7, "Zo gaat Jaa zonder lichtjes").
func _blijft(letter: String) -> void:
	_bleef += 1
	if Schrijver.letter(teken) == "jaa_kaal": nog.emit("slapen", _lichtjes.size())
	elif letter == "": return _zoekt()
	elif not _zeg_andere("bekend" if _kent(letter) else "later", letter): return
	_laat_los()
	if _bleef >= BLIJFT_KEER: _gelukt()

func _tel() -> Dictionary:
	if hulp != "gleuf": return _oordeel(_lijnen)
	var boven := _lichtjes.filter(func(l: TekenLicht.Lichtje) -> bool: return _boven(l.naar)).size()
	var wie := Schrijver.letter_van(teken, boven, _lichtjes.size() - boven)
	for t: String in ook: if wie == Schrijver.letter(t) and Schrijver.familie(t) == Schrijver.familie(teken): return {"soort": "goed", "teken": t, "letter": wie}
	return {"soort": "goed" if wie == Schrijver.letter(teken) else "ander" if wie != "" else "zoekt", "teken": teken, "letter": wie}

## Zo'n letter bestaat niet: het lichtje zweeft weer op, en de romp blijft staan. De tweede keer hupt het zelf naar de goede plek.
func _zoekt() -> void:
	_zocht += 1
	if not _zeg_andere("zoekt", ""): return
	if _zocht == 1 or _gaten.is_empty():
		_laat_los()
		if _gaten.is_empty(): _gelukt()                                  # Alif en Raa hebben er geen: dan is het nu goed
		return
	_fase = "hupt"
	for l: TekenLicht.Lichtje in _lichtjes.slice(_horen.size()): _zweef(l)
	for i in _horen.size():
		if i < _lichtjes.size(): _lichtjes[i].vlieg(_horen[i], 0.5, _geland)
		else: _roep(_horen[i])
	while not _alles_ligt(): if not await _wacht(): return
	if not Hoofd.rust and not await _wacht(LIGT_NA): return
	_gelukt()

func _laat_los() -> void:
	_lijnen.assign(_romp_lijnen())
	_stil = 0.0
	Geluid.speel("lichtje_op")                              # als een vraag: er is niets mis
	for l: TekenLicht.Lichtje in _lichtjes.duplicate(): _zweef(l)
	if hulp != "gleuf": _inkt.teken(_lijnen)

func _zweef(l: TekenLicht.Lichtje) -> void:
	_lichtjes.erase(l)
	l.ga_weg()

# ------------------------------------------------------------------ niet gelukt, of iemand anders

## Een andere letter: die komt dag zeggen, en het vlak is weer leeg voor een nieuwe poging. In de gleuf blijft de romp staan.
func _andere_letter(letter: String) -> void:
	if not _zeg_andere("bekend" if _kent(letter) else "later", letter): return
	if hulp == "gleuf":
		_keer += 1
		_laat_los()
	else: _mislukt()

## false = wie luisterde stelde meteen een nieuwe vraag.
func _zeg_andere(soort: String, letter: String) -> bool:
	var nr := _nr
	andere.emit(soort, letter)
	return nr == _nr

## De lijn laat los en waait weg, als pluisjes, en het kind mag meteen weer. Na twee keer komt er meer hulp.
func _mislukt() -> void:
	_keer += 1
	_mis += 1
	Geluid.speel("blaadjes", -6.0)
	_sterren.waai(_korrels(_lijnen, 80))
	for l: TekenLicht.Lichtje in _lichtjes.duplicate(): _zweef(l)
	_veeg()
	if rustig: return
	if _mis == 2: _help()
	_voorsprong = maxf(0.0, (LICHT_OP if hulp == "hoofd" else GIDS_NA[hulp]) - NOG_EENS_VOOR)
	_stil = _voorsprong

## De hulp komt een trede terug.
func _help() -> void:
	_mis = 0
	_hulp_gevraagd = 0
	hulp = MINDER[hulp]
	if hulp == "gleuf": _schuif(_letter, "gleuf", _diep(), 0.5)

## Laat een knop van de shader zacht naar een andere stand gaan.
func _schuif(wat: Control, knop: String, naar: float, s: float) -> void:
	if Hoofd.rust: _zet(wat, {knop: naar})
	else: _beweeg().tween_property(wat.material, "shader_parameter/" + knop, naar, s)

func _beweeg() -> Tween:
	_bewegingen.append(create_tween())
	return _bewegingen[-1]

## Een beeld, of zoveel tellen. false = er kwam intussen een nieuwe vraag.
func _wacht(s := 0.0) -> bool:
	var nr := _nr
	s -= await _beeld
	while s > 0.0: s -= await _beeld
	return nr == _nr

## Ongeveer n punten, eerlijk verdeeld over de lijnen.
func _korrels(lijnen: Array, n: int) -> PackedVector2Array:
	var uit := PackedVector2Array()
	var totaal := 0.0
	for l: PackedVector2Array in lijnen: totaal += Schrijver.lengte(l)
	for l: PackedVector2Array in lijnen: uit.append_array(Schrijver.verdeel(l, maxi(2, roundi(n * Schrijver.lengte(l) / maxf(totaal, 1.0)))))
	return uit

# ------------------------------------------------------------------ gelukt

func _gelukt() -> void:
	_fase = "goud"
	var lijnen := _romp_lijnen()
	var uit := _wat_er_staat(lijnen)
	raak.emit()
	if not kwast.is_empty():
		if not await _schik(uit): return
	elif Hoofd.rust: _zet(_letter, {"goud": 1000.0})
	elif not await _word_goud(lijnen): return
	if bord != null and (_streep or str(bord.letter(_i)["wie"]) == uit["letter"]): _in_het_bord()      # werd het een ander, dan hoort die hier niet
	_inkt.leeg()
	_fase = "af"
	klaar.emit(uit)

## Wat `klaar` geeft. lijnen: in letterhonderdsten; een puntje is een lijn van een punt.
func _wat_er_staat(lijnen: Array) -> Dictionary:
	var naar_letter := _op_vlak().affine_inverse()
	return {"letter": Schrijver.letter(teken), "teken": teken, "vorm": Schrijver.vorm(teken), "hulp": hulp, "keer": _keer,
		"lijnen": (lijnen + _lichtjes.map(func(l: TekenLicht.Lichtje) -> PackedVector2Array: return PackedVector2Array([l.naar]))).map(func(l: PackedVector2Array) -> PackedVector2Array: return naar_letter * l)}

## Nu ligt hij in het bord, en heeft hij de vorm van de letters daar. Hangt er een buur aan zijn hand, dan hupt die mee.
func _in_het_bord() -> void:
	if not _streep: bord.zet_letter(_i, "goud" if not bord.heeft_streepje(_i) else "kaal")
	else:
		bord.zet_teken(_i)                                   # het ligt al waar het kind het schreef: het valt er niet nog eens op
		bord.ga_terug()                                      # kwam het dichterbij voor de krul: nu gaat het met zijn letter mee naar achteren
	_licht.hide()
	for l in _lichtjes: l.queue_free()
	_lichtjes.clear()
	if is_instance_valid(_donker_puntje): _donker_puntje.queue_free()
	if not _streep and kwast.is_empty() and not hand_straks: pakt_een_hand(_i)

var hand_straks := false               ## het kind laat ze elkaar zo zelf een hand geven (kern/regie/handen.gd)

## Letter i ligt er net, en hij en zijn buren pakken elkaar vast.
func pakt_een_hand(i: int) -> void:
	if bord == null: return
	for buur: int in [i - 1, i + 1]:
		if buur < 0 or buur >= bord.aantal() or bord.hand(mini(i, buur)) == Vector2.INF or not bord.letter_stand(buur) in ["goud", "kaal"]: continue
		var p := bord.past(maxi(i, buur)) * Schrijver.romp("%s_%s" % [bord.letter(maxi(i, buur))["wie"], bord.letter(maxi(i, buur))["vorm"]])[0][0]
		for k in 12: _sterren.spat(p + Vector2.from_angle(k / 12.0 * TAU) * 5.0, p)
		bord.hup(buur)
		Geluid.speel("hand_klik", -8.0)

## Er vliegen sterren van de letter die er net staat naar een punt op het scherm.
func stuur_sterren(naar: Vector2, s: float) -> void:
	var doel := get_global_transform().affine_inverse() * naar
	for i in 26: _sterren.vlieg(_punt[i * _punt.size() / 26], doel + Vector2(randf_range(-9, 9), randf_range(-9, 9)), 0.12 * i / 26, s - 0.12)

## Het klinkerteken springt vanzelf op zijn plek.
func streepje_erbij(i: int) -> void:
	bord.kijk_naar(i, true, false, false)
	while bord != null and bord.schuift: await _beeld
	if bord == null: return
	bord.zet_letter(i, "goud")
	Geluid.speel("tik")
	await _wacht(Bord.STREEP + 0.15)

## Met de kwast blijft staan wat het kind schreef. Staat het ver naast zijn plek, of is het veel te groot of te klein, dan schuift het er zacht heen; de vorm blijft. Zo
## blijft het een woord. Daarna staat het in de Streken van het bord, en in uit["lijnen"].
const MAG_NAAST := 11.0                ## letterhonderdsten
const MAG_GROOT := 1.22
func _schik(uit: Dictionary) -> bool:
	var naar_letter := _op_vlak().affine_inverse()
	var romp := _romp_lijnen().map(func(l: PackedVector2Array) -> PackedVector2Array: return naar_letter * l)
	var hoort := Schrijver.kader(Schrijver.romp(teken))
	var k := Schrijver.kader(Schrijver.zonder_arm(teken, romp))
	var keer := k.size.length() / hoort.size.length()
	var maat := clampf(keer, 1.0 / MAG_GROOT, MAG_GROOT) / keer
	var naast := k.get_center() - hoort.get_center()
	var plek := Transform2D(0.0, Vector2.ONE * maat, 0.0, hoort.get_center() + naast.clamp(-Vector2.ONE * MAG_NAAST, Vector2.ONE * MAG_NAAST) - k.get_center() * maat)
	var op := _op_vlak() * plek * naar_letter                     # hetzelfde, op het vlak
	for l in _lichtjes: l.vlieg(op * l.naar, 0.3)
	if not Hoofd.rust and not op.is_equal_approx(Transform2D()):
		_beweeg().tween_method(func(d: float) -> void:
			_licht.scale = Vector2.ONE.lerp(op.get_scale(), d)
			_licht.position = Vector2.ZERO.lerp(op.origin, d) - (bord.position if bord != null else Vector2.ZERO), 0.0, 1.0, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	Geluid.speel("glinster", -6.0)
	if not Hoofd.rust and not await _wacht(0.42): return false
	_rek(1.0, Vector2.ZERO, Vector2.ZERO)
	uit["lijnen"] = romp.map(func(l: PackedVector2Array) -> PackedVector2Array: return plek * l) + _lichtjes.map(func(l: TekenLicht.Lichtje) -> PackedVector2Array: return PackedVector2Array([naar_letter * l.naar]))
	if bord == null or not bord.schrift() is Streken: return true
	var s: Streken = bord.schrift()
	var naar_woord := s.van_letter(_i, _streep) * plek
	romp = romp.map(func(l: PackedVector2Array) -> PackedVector2Array: return naar_woord * l)
	if _streep: s.zet_streepje(_i, _streepje_erop(s, romp) + romp)
	else:
		var stippen := PackedVector2Array()
		for l in _lichtjes: stippen.append(s.van_letter(_i) * (naar_letter * l.naar))
		s.zet(_i, romp, stippen)
		s.geef_hand(_i)
	return true

## Boven het vogeltje (en boven het dubbel-teken, als daar een a bij hoort) springt vanzelf zijn streepje mee, net als op elk ander bord: in dezelfde verf, en net zo ver boven het vogeltje van het kind als het hoort.
func _streepje_erop(s: Streken, vogel: Array) -> Array:
	if not bord.klinker(_i) in Schrift.EROP: return []
	var hoort := Streken._teken_van(s, _i)                       # [zijn streepje, het vogeltje]
	if hoort.size() < 2: return []
	var a := Schrijver.kader(vogel)
	var b := Schrijver.kader([hoort[1]])
	return [Transform2D(0.0, Vector2(a.get_center().x - b.get_center().x, a.position.y - b.position.y)) * (hoort[0] as PackedVector2Array)]

## De eigen lijn valt uiteen in sterren, en die vliegen elk naar hun plek in de letter: zo wordt jouw letter de letter van het bord. Dan wordt hij goud, van
## de pijl af, en stuitert even.
func _word_goud(lijnen: Array) -> bool:
	if hulp != "gleuf":
		var van := _korrels(lijnen, 90)
		for i in van.size(): _sterren.vlieg(van[i], _punt[i * _punt.size() / van.size()], 0.1 + 0.4 * i / van.size(), 0.42)
		for i in _lichtjes.size(): _lichtjes[i].vlieg(_gaten[i], 0.5)
		for i in 5: get_tree().create_timer(i * 0.09).timeout.connect(Geluid.toon.bind("tinkel", TOON[i * 2], -10.0))
		_raak.fill(0)
		var nr := _nr
		var klok := 0.0
		while klok < 0.95:
			klok += await _beeld
			if nr != _nr: return false
			_zet(_inkt, {"helder": 1.0 - smoothstep(0.1, 0.65, klok)})
			for i in clampi(int((klok - 0.25) / 0.55 * _punt.size()), 0, _punt.size()): if _raak[i] == 0: _vul(i)
	Geluid.speel("glinster", -3.0)
	var m := _midden()
	for i in range(0, _punt.size(), maxi(1, _punt.size() / 40)): _sterren.spat(_punt[i], m)
	_zet(_letter, {"goud": 0.0, "midden": _punt[0] / PX})      # het goud loopt van de pijl af: zo zie je nog een keer welke kant je op schreef
	_schuif(_letter, "goud", size.length() * 1.05 / PX, 0.6)
	var veer := _beweeg()
	var was := 1.0
	for s: Array in [[1.12, 0.1], [0.96, 0.1], [1.03, 0.09], [1.0, 0.08]]:
		veer.tween_method(_rek.bind(m, m), was, s[0], s[1])
		was = s[0]
	return await _wacht(0.8)

## De letter s keer zo groot, met zijn midden m op p.
func _rek(s: float, m: Vector2, p: Vector2) -> void:
	_groep.scale = Vector2(s, s)
	_groep.position = p - m * s
	if bord == null: return
	_licht.scale = Vector2(s, s)                              # die ligt dan tussen het hout en de letters
	_licht.position = p - m * s - bord.position

## Waar de letter nu staat, op het scherm; en weg ermee, want er vliegt al een kleine vandoor.
func letter_vak() -> Rect2: return get_global_transform() * _kader().grow(_dik) if not _punt.is_empty() else get_global_rect()
func verberg_letter() -> void:
	_groep.hide()
	_inkt.leeg()

## De letter springt met een boog naar een vak op het scherm, en laat sterren vallen. Daarna is het vlak leeg.
func spring(vak: Rect2) -> void:
	if _punt.is_empty(): return
	var k := _kader().grow(_dik)
	var m := k.get_center()
	var klein := minf(vak.size.x / k.size.x, vak.size.y / k.size.y)
	var doel := get_global_transform().affine_inverse() * vak.get_center()
	_zet(_letter, {"gleuf": 0.0, "schijn": 0.0})
	Geluid.speel("zwiep")
	var nr := _nr
	var klok := 1.0 if Hoofd.rust else 0.0
	while klok < 1.0:
		klok = minf(1.0, klok + await _beeld / 0.6)
		if nr != _nr: return
		var s := lerpf(1.0, klein, klok * klok)
		var p := m.lerp(doel, smoothstep(0.0, 1.0, klok)) - Vector2(0, sin(klok * PI) * 40.0)
		_rek(s, m, p)
		for i in 2: _sterren.een(p + Vector2(randf_range(-20, 20), randf_range(-20, 20)) * s, Vector2(0, 14), randi_range(1, 3))
	for i in 18: _sterren.spat(doel + Vector2.from_angle(i / 18.0 * TAU) * 6.0, doel)
	Geluid.speel("plop")
	_groep.hide()

# ------------------------------------------------------------------ voordoen, en voor de proefspeler

## Zo lang doet het kind niets, s.
func stil() -> float: return stilte() if not eigen_hulp else 0.0
func stilte() -> float: return maxf(0.0, _stil - _voorsprong) if _fase == "schrijft" and not _pen else 0.0

## Staat er op dit punt van het vlak al licht van de letter? (Voor het beslagen raam: daar blijft het glas open.)
func licht_bij(p: Vector2) -> bool:
	for i in _punt.size(): if _raak[i] == 1 and _punt[i].distance_to(p) < _dik: return true
	return _lichtjes.any(func(l: TekenLicht.Lichtje) -> bool: return l.ligt() and l.naar.distance_to(p) < _dik * TekenLicht.GAT)

## Staat de romp er, of (bij Kaaf) de kar waar alleen de krul nog op moet? Dan gaat het om wat erbij hoort.
func romp_staat() -> bool: return _romp or _zonder_krul
## Is het de stok van de dikke Taa of van Zaa waar het vlak op wacht?
func zonder_stok() -> bool: return _zonder_krul and not _romp and Schrijver.letter(teken) in Schrijver.STOK

## Zoveel lichtjes horen er bij deze letter.
func hoeveel_lichtjes() -> int: return _gaten.size()

## De letter licht even op waar hij hoort.
func licht_op() -> void: _op_s = 1.4

## Er is op Stip getikt: de hulp die na een tijdje vanzelf komt, komt nu meteen.
func doe_voor() -> void:
	_voorsprong = 0.0
	_zei_nog = false
	_stil = BIJNA_NA if _bijna_af() else GLOEI_NA[hulp] if _romp else LICHT_OP if hulp == "hoofd" else GIDS_NA[hulp]

## Er is op Stip getikt terwijl het kind schrijft. Vraagt het nog eens, en staat er nog niets, dan is de vorm weg: er komt een trede hulp bij.
func vraagt_hulp() -> void:
	_hulp_gevraagd += 1
	if not rustig and _fase == "schrijft" and _lijnen.is_empty() and not _romp and _hulp_gevraagd >= VRAAGT_HULP.get(hulp, INF): _help()
	doe_voor()

## Begon de laatste haal bij de pijl, en liep er toch geen licht mee?
func begon_goed() -> bool: return _begon_goed

## Waar het vuurvliegje nu is; INF = het rust even.
func _vliegje() -> Vector2:
	if not Hoofd.rust and _af_s >= 0.0: return _plek
	if not Hoofd.rust and _af_s > -INF:
		var t := smoothstep(0.0, 1.0, 1.0 + _af_s / VLIEG_S)
		return _plek.lerp(_punt[_af_stuk.x], t) + Vector2(0.0, -30.0 * sin(t * PI))
	if not Hoofd.rust and not _pen and not rustig and _bijna_af(): return _vliegt_naar_het_stukje()
	if Hoofd.rust or _fase != "schrijft" or _pen or _stil < GIDS_NA[hulp] or hulp != "gleuf" and not _lijnen.is_empty(): return Vector2.INF
	var o := beurt()
	if o.x < 0: return Vector2.INF
	var duur := maxf(0.8, (o.y - o.x) * Schrijver.FIJN * _schaal / 220.0)
	var nu := fmod(_stil - GIDS_NA[hulp], duur + 1.8)
	if nu > duur: return Vector2.INF
	var i := lerpf(o.x, o.y, nu / duur)
	return _punt[int(i)].lerp(_punt[mini(int(i) + 1, o.y)], fmod(i, 1.0))

## De letter is bijna af: van waar de vinger ophield vliegt het met een boogje naar het stukje dat nog mist, en loopt daar steeds langs.
func _vliegt_naar_het_stukje() -> Vector2:
	var nu := _stil - BIJNA_NA
	var stuk: PackedVector2Array = _punt.slice(beurt().x, beurt().y + 1) if hulp == "gleuf" else _mist[0]
	if nu < 0.0 or stuk.is_empty(): return Vector2.INF
	if nu < VLIEG_S:
		var t := smoothstep(0.0, 1.0, nu / VLIEG_S)
		return _plek.lerp(stuk[0], t) + Vector2(0.0, -30.0 * sin(t * PI))
	var duur := maxf(0.8, Schrijver.lengte(stuk) / 160.0)
	nu = fmod(nu - VLIEG_S, duur + 1.0)
	if nu > duur: return stuk[-1]                        # even wachten op het eind: hier moet het heen
	var i := (stuk.size() - 1) * nu / duur
	return stuk[int(i)].lerp(stuk[mini(int(i) + 1, stuk.size() - 1)], fmod(i, 1.0))

## De volgende haal: {"sleep": ["pen_van", "pen_naar"]}, ook voor een puntje; {} = even wachten.
func zet() -> Dictionary: return {"sleep": ["pen_van", "pen_naar"]} if not vlakken().is_empty() else {}

## De vlakken bij zet(), in de coordinaten van `van` (het scherm eromheen).
func vlakken(van: Control = null) -> Dictionary:
	if _fase != "schrijft" or _pen: return {}
	var o := beurt()
	var a := Vector2.INF
	var b := Vector2.INF
	if o.x >= 0:
		a = _punt[o.x]
		if o.x > 0 and _streek[o.x - 1] == _streek[o.x] and _lijnen[-1][-1].distance_to(a) < (0.6 if hulp == "gleuf" else 2.0 * RUIM) * _dik: a = _lijnen[-1][-1]      # verder waar de vorige haal ophield
		var tot := o.x
		while tot < o.y and a.distance_to(_punt[tot]) < 2.2 * SCHUIF:      # lang genoeg om schrijven te zijn; en keert de streek om (boven op een tandje), dan eerst tot daar
			if a.distance_to(_punt[tot]) > 1.2 * SCHUIF and a.distance_to(_punt[tot + 1]) < a.distance_to(_punt[tot]): break
			tot += 1
		while tot < o.y and range(o.x, tot + 1).all(func(i: int) -> bool: return Geometry2D.get_closest_point_to_segment(_punt[i], a, _punt[tot + 1]).distance_to(_punt[i]) < 6.0): tot += 1      # zo ver als een rechte haal nog langs de letter gaat
		b = _punt[tot]
		if a.distance_to(b) < 1.3 * SCHUIF: b = a + (b - a).normalized() * 1.7 * SCHUIF if a.distance_to(b) > 1.0 else a + _langs[o.x] * 1.7 * SCHUIF      # wat er nog mist zit opgevouwen boven op een tandje: korter dan dit telt niet als schrijven, en dan blijft een proefspeler daar voorgoed hangen
		if _lijnen.is_empty() and _heeft_een_lus(o.x): return _in_een_keer(o.x, van)
	elif _romp and _lichtjes.size() < _gaten.size():
		a = _vrij_gat()
		b = a + Vector2(3, 0)
	elif not _mist.is_empty() and _stap == 2: return _haal_langs(_mist[0], van)      # er gloeit nog een stuk: dat trekt het kind na
	else: return {}
	var schuif := (global_position - van.global_position if van != null else Vector2.ZERO) - Vector2(12, 12)
	return {"pen_van": Rect2(a + schuif, Vector2(24, 24)), "pen_naar": Rect2(b + schuif, Vector2(24, 24))}

## Waar er nog geen lichtje ligt. Zette het kind het eerste op de plek van het tweede, dan is de eerste nog vrij. Buiten de gleuf ligt een lichtje zelden precies goed: het hoort bij de plek
## die het dichtst bij is.
func _vrij_gat() -> Vector2:
	var vrij := Array(_gaten)
	for l in _lichtjes: vrij.erase(TekenLicht.dichtst(l.naar, PackedVector2Array(vrij)))
	return vrij[0]

## Komt de streek die hier begint verderop weer bij zichzelf uit (de kop van Waaw)? Is het kind dan aan de ene kant geweest, dan telt de andere kant al als geraakt, en zou een
## proefspeler die overslaan. Een tandje gaat langs dezelfde lijn weer terug, en heeft geen gat: dat is geen lus.
## De proefspeler vraagt dit elk beeld een paar keer: we rekenen het per letter een keer uit.
func _heeft_een_lus(van: int) -> bool:
	if not _lussen.has(van): _lussen[van] = _zoek_een_lus(van)
	return _lussen[van]
func _zoek_een_lus(van: int) -> bool:
	var ver := ceili(_ruim * 2.5 / (Schrijver.FIJN * _schaal))
	for i in range(van, _punt.size() - ver): for j in range(i + ver, _punt.size()):
		if _streek[j] != _streek[van]: break
		if _punt[i].distance_to(_punt[j]) > _ruim: continue
		var vlak := 0.0
		for n in range(i, j + 1): vlak += _punt[n].cross(_punt[n + 1 if n < j else i]) / 2.0
		if absf(vlak) > _ruim * _ruim: return true
	return false

## De hele streek in een keer, net als een kind.
func _in_een_keer(van: int, wie: Control) -> Dictionary: return _haal_langs(_punt.slice(van, van + _streek.slice(van).count(_streek[van])), wie)

## Een haal langs deze lijn: pen_van, pen_1, pen_2 ... en pen_naar. speel.mjs trekt hem zo door.
func _haal_langs(lijn: PackedVector2Array, wie: Control) -> Dictionary:
	var schuif := (global_position - wie.global_position if wie != null else Vector2.ZERO) - Vector2(12, 12)
	var vak := func(p: Vector2) -> Rect2: return Rect2(p + schuif, Vector2(24, 24))
	var uit := {"pen_van": vak.call(lijn[0])}
	var laatst := lijn[0]
	for p in lijn: if p.distance_to(laatst) > SCHUIF:
		uit["pen_%d" % uit.size()] = vak.call(p)
		laatst = p
	uit["pen_naar"] = vak.call(lijn[-1])
	return uit

func stand() -> Dictionary:
	return {"letter": Schrijver.letter(teken), "vorm": Schrijver.vorm(teken), "hulp": hulp, "fase": _fase, "romp": _romp, "lichtjes": _lichtjes.size(), "lijnen": _lijnen.size(), "keer": _keer}

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	if sluier > 0.0: TekenGrond.sluier(self, size, sluier)
	if regel > 0.0 and teken != "" and bord == null: _teken_lijn()
	if vlak: TekenGrond.teken(self, stijl, size, _nul.y if teken != "" and bord == null else INF, bord == null)

## Een dunne lijn van licht in de lucht: daar staan de letters op. Naar de randen toe loopt hij uit.
func _teken_lijn() -> void:
	var van := binnen.position.x + MARGE
	var n := int((binnen.size.x - 2.0 * MARGE) / (3.0 * PX))
	for i in n:
		var a := minf(1.0, minf(i + 1, n - i) / 14.0)
		for q: Array in [[-1.0, 3.0, 0.16], [0.0, 1.0, 0.85]]: draw_rect(Rect2(van + i * 3.0 * PX, _nul.y + float(q[0]) * PX, 3.0 * PX, float(q[1]) * PX), Color(LIJN, a * float(q[2])))

## Elk beeld: de knoppen van de shaders, en alles wat opnieuw getekend moet.
func _schijn(delta: float) -> void:
	if _pen:
		_vaart = lerpf(_vaart, minf(1.0, _plek.distance_to(_lijnen[-1][-1]) / maxf(delta, 0.001) / 300.0), minf(1.0, delta * 12.0))
		_plek = _lijnen[-1][-1]
	var op := hulp == "hoofd" and not rustig and _lijnen.is_empty() and _stil > LICHT_OP and _stil < LICHT_OP + 1.3 or _op_s > 0.0
	_op_s = maxf(0.0, _op_s - delta)
	_kan_hier = maxf(0.0, _kan_hier - delta)
	_warm = move_toward(_warm, float(_pen), 1.0 if Hoofd.rust else delta * 4.0)
	_schim = move_toward(_schim, float(op), 1.0 if Hoofd.rust else delta * 4.0)
	var tijd := 0.0 if Hoofd.rust else _t
	_letter.visible = hulp == "gleuf" or _schim > 0.0 or _fase in ["goud", "af"] and kwast.is_empty()      # is er niets van te zien, dan hoeft hij ook niet uitgerekend te worden
	if _letter.visible: _zet(_letter, {"tijd": tijd, "heet": _warm, "vinger": _plek / PX, "schim": _schim})
	var hier := Rect2i()                                      # en van het hele vlak komt alleen in beeld waar iets van te zien is
	for n: TekenLicht.Stuk in [_letter, _inkt, _wenk]: if n.visible and n.vak.has_area():
		var stuk := Rect2i(n.vak.position + Vector2i(n.position), n.vak.size)
		hier = stuk if not hier.has_area() else hier.merge(stuk)
	_licht.vak = hier.intersection(Rect2i(Vector2i.ZERO, _doek.size))
	if _inkt.visible: _zet(_inkt, {"tijd": tijd, "heet": _warm, "vinger": _plek / PX + Vector2.ONE * _inkt.rand})
	if _wenk.visible: _zet(_wenk, {"tijd": tijd, "helder": (0.3 if hulp != "gleuf" else 0.62) + 0.12 * sin(tijd * 4.0)})      # in de donkere gleuf is er meer voor nodig
	if _vliegje() != Vector2.INF and randf() < 0.6: _sterren.een(_vliegje(), Vector2(0, 8), randi_range(1, 2))
	_druppel.visible = _pen and not _houdt
	for n: Node2D in [_druppel, _gloed, _wijzer]: n.queue_redraw()

## De groene pijl waar je begint, en het vuurvliegje. In de gleuf blijft de pijl staan tot er licht loopt.
func _teken_wijzer() -> void:
	if _fase != "schrijft" or _pen and (_liep or hulp != "gleuf") or _romp: return
	if hulp != "hoofd" and _af_s == -INF: for nr in _streek[-1] + 1:
		var o := _open(nr)
		if o.x < 0 or hulp == "pijlen" and _lijnen.size() > nr and not (nr == 1 and _zonder_krul): continue
		var kant := (_punt[mini(o.x + ceili(26.0 / (Schrijver.FIJN * _schaal)), o.y)] - _punt[o.x]).normalized()
		TekenLicht.plak(_wijzer, TekenLicht.pijl(kant.angle()), _punt[o.x] + kant * (8.0 + (0.0 if Hoofd.rust else 3.0 * sin(_t * 4.5))))
		if hulp == "gleuf": break
	if _vliegje() != Vector2.INF: TekenLicht.plak(_wijzer, TekenLicht.bolletje(4), _vliegje())

## Wat gloeit telt op bij wat eronder ligt: de lichtjes, de plek waar een vergeten lichtje hoort, het vuurvliegje, en de vinger.
func _teken_gloed() -> void:
	for l in _groep.get_children(): if l is TekenLicht.Lichtje: _vlek(l.position, l.gloed() * l.straal * PX, 0.55 * l.modulate.a)
	if _pen and kwast.is_empty(): _vlek(_plek, _dik * 3.4, 0.6)
	if _streep and hulp == "hoofd" and _fase == "schrijft" and _lijnen.is_empty():      # hier hoort nog iets
		for p in _waar_het_teken_hoort(): for r: float in [3.4, 2.0]: _vlek(p, _dik * r, 0.55 * minf(1.0, _stil * 2.0) * (0.8 if Hoofd.rust else 0.75 + 0.25 * sin(_t * 3.5)))
	if _vliegje() != Vector2.INF: _vlek(_vliegje(), _dik * 1.8, 0.6)
	if _kan_hier > 0.0 and _zwever != null: for p in _waar_het_kan(): for r: float in [2.8, 1.3]: _vlek(p, _dik * r, 0.8 * minf(1.0, _kan_hier * 2.0) * (0.8 if Hoofd.rust else 0.75 + 0.25 * sin(_t * 6.0)))
	if _fase != "schrijft" or _pen or not _romp or _lichtjes.size() >= _horen.size() or not gaatje and not wenk: return
	var na: float = GLOEI_NA[hulp] if _lichtjes.is_empty() else minf(GLOEI_NA[hulp], TWEEDE_GLOEIT)
	var a := (smoothstep(na, na + 1.0, _stil) if gaatje else 0.8) * (0.8 if Hoofd.rust else 0.75 + 0.25 * sin(_t * 3.5))
	for g in _nog_leeg(): for r: float in [2.8, 1.3]: _vlek(g, _dik * r, a)

## Een lichtje kan boven of onder de letter. Allebei gloeien ze: dit verklapt niet wat er hoort.
func _waar_het_kan() -> Array[Vector2]:
	var k := Schrijver.kader([_punt])
	return [Vector2(k.get_center().x, maxf(k.position.y - 2.4 * _dik, _dik)), Vector2(k.get_center().x, minf(k.end.y + 2.4 * _dik, size.y - _dik))]

## Waar nog een lichtje hoort. Bij twee en drie telt een lichtje dat er een eindje naast ligt voor de plek die het dichtst bij is: anders gloeit het ook waar er al een is.
func _nog_leeg() -> Array:
	var vrij := Array(_horen)
	if vrij.size() < 2: return vrij.filter(func(g: Vector2) -> bool: return not _bezet(g, 1.0))
	for l in _lichtjes: if not vrij.is_empty(): vrij.erase(TekenLicht.dichtst(l.naar, PackedVector2Array(vrij)))
	return vrij

## Het midden van de plek van het klinkerteken. Mag het kind er zelf een kiezen, dan boven, en ook onder als het i-streepje erbij zit.
func _waar_het_teken_hoort() -> Array[Vector2]:
	var uit: Array[Vector2] = [_midden()]
	if tekens.size() < 2: return uit
	uit.clear()
	var v := _letter_onder()
	var hoog := _dik * 2.4
	if tekens.any(func(t: String) -> bool: return t != "istreepje"): uit.append(Vector2(v.get_center().x, v.position.y - hoog))
	if "istreepje" in tekens: uit.append(Vector2(v.get_center().x, v.end.y + hoog))
	return uit

func _vlek(p: Vector2, r: float, a: float) -> void: _gloed.draw_texture_rect(TekenLicht.gloed(), Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(WARM, a))

## De druppel warm licht onder de vinger, met een staart langs de lijn. Eerst alle randen, dan alle buiken: zo is het een druppel en geen rij kralen.
func _teken_druppel() -> void:
	if not _pen: return
	if not kwast.is_empty():
		var q := TekenLicht.kwast(kwast["vol"], kwast["diep"], kwast["rand"])
		_druppel.draw_texture_rect(q, Rect2((_plek / PX).round() * PX - Vector2(3, q.get_height() - 3) * PX, q.get_size() * PX), false)
		return
	for laag in 4: for i in range(6, -1, -1):
		var r := roundi((_dik * 0.72 - i * 1.8) * [1.0, 0.84, 0.64, 0.36][laag] / PX)
		if r > 0: TekenLicht.plak(_druppel, Schrift.rondje(r, TekenLicht.LICHT[laag]), _terug(_lijnen[-1], i * 6.0 * _vaart))

## Het punt dat zo ver voor het eind van de lijn ligt.
static func _terug(l: PackedVector2Array, ver: float) -> Vector2:
	for i in range(l.size() - 1, 0, -1):
		var d := l[i].distance_to(l[i - 1])
		if d >= ver: return l[i].move_toward(l[i - 1], ver)
		ver -= d
	return l[0]
