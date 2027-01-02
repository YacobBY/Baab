# SPDX-License-Identifier: GPL-3.0-or-later
class_name Regie
extends Node
## Speelt een hoofdstukje. verhaal/hoofdstuk<nr>.gd zegt wat er na elkaar gebeurt; hier staat hoe elk ding gaat (docs/VERHAAL.md, "Zo gaat ...").
##   await r.zeg(["poort_is_dicht", "lichtjes_weg"])                Stip zegt iets; verder als haar stem klaar is
##   await r.tik("sloep", ["hint_water", "hint_blauwe_boot"])       wacht op een tik; blijft het stil, dan komen de hints vanzelf
##   await r.nazeggen("baa")                                        het kind zegt de letter na
##   await r.schrijf("baa", "los", "gleuf", ["giet_hem_vol"])       het tekenvlak, tot de letter er staat
##   await r.lees("baab", true)                                     een bord lezen
## Elke stap houdt meteen op als het verhaal gestopt is (`gestopt`): dan loopt het script in een beeld leeg.

const BEURT_S := 6.0                   ## zo lang wacht het oor voor er hulp komt
const MEEROEP_S := 3.5                 ## na het schrijven: het kind mag meeroepen, maar het hoeft niet
const ZELF_S := 1.8                    ## zonder microfoon: zo lang heeft het kind om het zelf te zeggen
const KORT_S := 2.5                    ## zo lang luistert het oor nog naar een kind dat al twee keer stil bleef
const HINT_S := 10.0
const ADEM_S := 0.16                   ## na een zin, en na een letter die iets zegt. Met het uitklinken van de opname erbij hoor je twee dingen, en niet "noen-n"
const STAART_S := 0.3                  ## s: zoveel mag er van een zin nog uit als er iets overheen komt. Het laatste woord half afkappen klinkt stuk ...
const LETTER_S := 0.9                  ## ... en een letter of een woord in het Arabisch mag helemaal uit
const STER_S := 0.3                    ## s: het sterretje zegt "ik hoorde je", en dan pas zegt de letter zijn naam: eronder was de r van "raa" niet te horen
const LETTER_HOOG := 58.0              ## de letter met ogen, in eenheden

var _uit := false                      ## het verhaal is gestopt
var gestopt: bool:                     ## ... of het kind loopt net uit een losse taak weg: alles wat nog loopt houdt dan op (regie/wachten.gd)
	get: return _uit or wachten.breekt
var nummer := 1
var wereld: Scherm
var paneel: Paneel
var kade := {}                         ## kade.json: punten van de plek
var vlak: TekenVlak
var bord: Bord
var stip: Stipje                       ## Stip van dichtbij, onder een bord ...
var plank: Plank                       ## ... op een plank aan twee touwen
var _klein := false                    ## het bord staat klein boven het tekenvlak
var figuur: LetterFiguur               ## de letter die nu leeft
var _weg_ding := ""                    ## het ding dat nu even een letter is
var stil_geroepen := 0                 ## zo vaak bleef het kind stil in dit hoofdstukje

var _stap := ""
var stappen: Array[String] = []        ## alles wat al geweest is, voor proeven
var _wacht := {"soort": "", "wat": ""}
var veegt_van := []                    ## het kind mag over de plek vegen (de wolken op zee): van hier naar daar, in kunstpixels. Voor de proefspeler, met _wacht "hand"
var _boven := Control.new()            ## alles wat over de plek heen ligt
var _spreekt := "":                    ## de zin die nu klinkt
	set(w):
		_spreekt = w
		if w != "" and bord != null and is_instance_valid(bord): bord.tikbaar = false      # meteen dicht, anders kapt een tik in dit beeld de zin nog af; _process maakt het weer open
var _bord_praat := false               ## het bord leest zichzelf voor
var _beurt := 0                        ## een nieuwe zin neemt het over
var _rij := 0                          ## wat er nog achteraan kwam vervalt
var _tussendoor: Array = []            ## zinnen bij een tik op iets leuks ...
var _ertussen := 0                     ## ... en hoeveel er al klonken sinds de laatste zin van het verhaal
var _laatste := ""                       ## wat Stip het laatst vroeg: dat zegt ze nog eens (herhaal). Een opmerking tussendoor telt niet
var _vraag_ervoor := ""                  ## en wat ze vroeg voor ze naar het lichtje vroeg, ...
var _vroeg_erbij: Array = []            ## ... met deze zinnen
var gevraagd: Array = []               ## wat het verhaal het laatst zei, zoals het in de ballon staat: [wie, gevoel, tekst]. Mag het kind dan roepen of lezen, dan was dat de vraag
var _hints: Array = []
var _hint_nr := 0
var _vraag := ""
var _stil := 0.0
var _gespeeld := 0.0                   ## s: zo lang speelt het kind dit hoofdstukje al, ook voor het even wegging

# ------------------------------------------------------------------ beginnen en stoppen

var _script: RefCounted               ## het hoofdstukje dat nu speelt

func speel(hoofdstuk: int) -> void:
	nummer = hoofdstuk
	Stipje.bordje_om = hoofdstuk >= 35                       # sinds hoofdstukje 34 heeft Stip een eigen bordje
	PratendPortret.figuren["wachter"]["portret"] = "wachter@bril" if hoofdstuk >= 34 else "wachter"      # zijn bril vond hij in 33; ook als hij op de rug van Baba zit
	reis.begin_hoofdstuk()
	_gespeeld = float(Staat.gegevens.get("gebleven", {}).get("s", 0.0)) if gebleven() != "" else 0.0
	if gebleven() == "": roep.vers()
	var script := load(Hoofd.hoofdstuk(hoofdstuk)) as GDScript
	_script = script.new()                                   # blijft er tot de regie zelf weggaat: ging het kind weg, dan wacht een lus van het verhaal (_lokt) nog een beeld, en moet zijn script er nog zijn
	await _script.speel(self)

func stop() -> void:
	if _uit: return
	_uit = true
	if gebleven() != "":
		Staat.gegevens["gebleven"]["s"] = _gespeeld
		Staat.bewaar()
	_wacht = {"soort": "", "wat": ""}
	grapjes = {}                                             # wie nog naar een dier onderweg is komt aan als het script er al niet meer is
	Oor.stop()
	Geluid.zwijg()
	Geluid.stop_geluidjes()
	get_tree().create_timer(4.0).timeout.connect(queue_free)      # wie nog op een tel wacht ziet dan dat het klaar is

## Een geluidje bij het verhaal. Is het gestopt, dan niet meer: het script loopt dan nog even leeg.
func hoor(naam: String, db := 0.0) -> void: if not gestopt: Geluid.speel(naam, db)

## Een geluid waar meteen daarna iemand naar vraagt: "Hoor je dat?" Het kind moet het dan ook echt gehoord hebben. Het klinkt boven de zee en de markt uit, en wie erna praat wacht `s`: zodra er iemand praat
## zakt al het andere weg. (test_hoor_je_dat.gd let erop.)
func laat_horen(naam: String, s := 1.0, db := 3.0) -> void:
	hoor(naam, db)
	await pauze(s)

## Het eigen geluid van een letter die nu meteen zijn naam zegt. Het begint op de klinker, net als bij de toeter: onder het gebrom van Raa was de r van "raa" niet te horen.
func eigen_geluid(letter: String) -> void:
	await tot(func() -> bool: return Geluid._id == "ar/naam_" + letter, 0.4)      # praat er nog iemand, dan maar zonder zijn naam
	await pauze(Geluid.KLINKER_S)
	hoor("letter_" + letter, 3.0)

func stand() -> Dictionary: return {"hoofdstuk": nummer, "stap": _stap, "wacht": _wacht, "zin": _spreekt, "kan": wachten.mogelijk()}

func vlakken() -> Dictionary:
	var uit := roep.vlakken()
	if op_plek() and _wacht["soort"] == "tik": for b in bootjes: if is_instance_valid(b) and "bootje:" + b.letter in wachten.mogelijk(): uit["bootje:" + b.letter] = Rect2(wereld.op_scherm(b.vlak().position), b.vlak().size * wereld.maat())
	if op_plek() and _wacht["soort"] == "tik": for w: String in wachten.mogelijk(): if w.begins_with("tas:") and paneel.vakje(w.replace(":", "/")) != null: uit[w] = paneel.vakje(w.replace(":", "/")).get_global_rect()
	var pl := Plekjes.in_beeld(self) if op_plek() else null
	if pl != null: for p: String in Plekjes.PLEKKEN: uit["plekjes:" + p] = pl.vak(p)
	if _wacht["soort"] == "hand": uit.merge(Handen.vlakken(self))
	if _wacht["soort"] == "hand" and not veegt_van.is_empty() and op_plek(): for i in 2: uit[["pen_van", "pen_naar"][i]] = Rect2(wereld.op_scherm(veegt_van[i]) - Vector2(4, 4), Vector2(8, 8))
	if _wacht["wat"] == "snuit" and is_instance_valid(groot): uit["snuit"] = groot.get_global_rect()
	if _bel != null: uit.merge(_bel.vlakken())
	if is_instance_valid(groot) and groot.has_method("vlakken"): uit.merge(groot.vlakken())
	for k: String in ["straal", "lichtjelos"]: if _zeespel.has(k): uit.merge(_zeespel[k].vlakken())
	if vlak == null or not is_instance_valid(vlak) or _wacht["soort"] != "schrijf": return uit
	var pen: Dictionary = vlak.vlakken()
	for k: String in pen: uit[k] = Rect2(pen[k].position + vlak.global_position, pen[k].size)
	return uit

## Naar de plek, met de balk eronder. `klaarzet` legt klaar wat er al moet staan; dan pas gaat het doek open. Met `r.plekken` gaat wie eerder wegging naar waar
## hij toen was, en legt de functie van die plek alles klaar.
func begin(plek: String, gegevens := {}, klaarzet := Callable()) -> void: if not gestopt: await reis.begin(plek, gegevens, klaarzet)

## Deze letter van je tas staat nu groot in beeld. Een functie met een naam: is de regie weg en het boekje nog open, dan merkt het boekje dat; aan een losse functie ziet het dat niet.
func _wie_is_groot() -> String: return roep._groot

## Er komt een plek in beeld, en het doek is nog dicht. De balk en wat er nu gezegd wordt gaan mee van de vorige.
func _in_de_wereld(w: Scherm) -> void:
	var nieuw := paneel == null
	if nieuw:
		paneel = Paneel.new()
		paneel.andere_hoogte.connect(_leg)
		paneel.boekje_mist = _wie_is_groot
	else: for n: Control in [_boven, paneel]: n.get_parent().remove_child(n)
	wereld = w
	kade = Platen.punten(Staat.plek)
	bootjes.clear()
	grapjes = {}
	_opschriften = {}
	figuur = null
	_weg_ding = ""
	_boven.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wereld.hang_op(_boven)
	wereld.hang_op(paneel)
	_boven.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_leg()
	wereld.resized.connect(_leg)
	wereld.resized.connect(func() -> void:                  # schoof er net iets, dan komt dat op de oude plek uit: straks nog eens
		await get_tree().create_timer(1.0).timeout
		if op_plek(): _leg())
	wereld.getikt.connect(_op_tik)
	wereld.dier_getikt.connect(_op_dier)
	wereld.uitgang.connect(wachten.op_uitgang)
	wereld.mag_weg = wachten.mag_weg
	wereld.eerst = _tik_eerst
	wereld.letters = _losse_letters.bind(wereld)
	if not nieuw: return
	Hoofd.nu.randen_veranderd.connect(_leg)
	paneel.getikt.connect(_op_paneel)
	_kon = Oor.kan()
	Oor.toestand.connect(_op_oor)

## Waar er nu letters los in beeld staan, in kunstpixels: de letters met ogen, ook die aan het eind komen zwaaien, de letter die het kind schrijft, en die op de zeilen. Daar houdt
## Stip de gouden stip aan haar staart van af.
func _losse_letters(w: Scherm) -> Array:
	var uit: Array = []
	var t: Transform2D = w.toneel().get_global_transform().affine_inverse()
	for f: LetterFiguur in w.get_tree().get_nodes_in_group("letterfiguur"):
		if w.is_ancestor_of(f) and f.is_visible_in_tree() and f.modulate.a > 0.3: uit.append(t * f.get_global_transform() * f.vlak())
	if vlak != null and is_instance_valid(vlak) and w.is_ancestor_of(vlak) and vlak.is_visible_in_tree() and vlak.bord == null: uit.append(t * vlak.letter_vak())
	for b: Variant in bootjes: if is_instance_valid(b) and w.is_ancestor_of(b) and b.visible: uit.append(Rect2(b.zeil() - b.zeil_maat() * 0.3, b.zeil_maat() * 0.6))
	return uit

var _meer := 0.0                       ## zoveel kunstpixels lucht is er boven de plek te zien
var leg_anders := Callable()           ## een ander legt het beeld nu zelf: de film (er ligt dan geen balk, en hij zegt hoeveel lucht er boven de plek te zien is), of de toeter
func _leg() -> void:
	if paneel == null or not is_instance_valid(paneel): return
	_meer = paneel.leg_onder(wereld.size, wereld.lucht_erbij())
	wereld.zet_meer(_meer if paneel.visible else 0.0)
	if leg_anders.is_valid(): return leg_anders.call()
	wereld.zet_vrij(paneel.position.y)
	if vlak != null and is_instance_valid(vlak): _leg_vlak()
	if bord != null and is_instance_valid(bord): _leg_bord()
	if _bordwerk != null: _bordwerk.leg()
	roep.leg()

## Tot waar het kind de vorige keer kwam in dit hoofdstukje; "" = begin vooraan. Wie het uitspeelde begint ook vooraan.
func gebleven() -> String:
	var g: Dictionary = Staat.gegevens.get("gebleven", {})
	return str(g.get("tot", "")) if int(g.get("hoofdstuk", 0)) == nummer else ""

## Dit stuk is af: gaat het kind nu weg, dan gaat het hier straks verder.
func af(naam: String) -> void:
	if not gestopt and _stap != "klaar": reis.af(naam)       # is het hoofdstukje uit, dan is er niets meer om naar terug te gaan

func stap(naam: String) -> void:
	if gestopt or naam == _stap: return
	_stap = naam
	stappen.append(naam)
	print("[proef] stap ", naam)

func _zet_wacht(soort: String, wat := "") -> void:
	_wacht = {"soort": soort, "wat": wat}
	if soort != "" and roep.keus.size() > 1: _wacht["keus"] = roep.keus.duplicate()      # bij bootjes mag het kind kiezen: `wat` is die van het verhaal

## Wacht tot `klaar` waar is, of zoveel tellen. false = te lang, of het verhaal stopte: dan wordt het niet meer gevraagd, want waar het naar kijkt is er misschien niet meer.
## Telt op de klok: op een traag toestel loopt de tijd van de motor achter, en dan zou het verhaal achter de stem aan lopen. Was de app even weg, dan telt die tijd niet mee.
func tot(klaar: Callable, seconden := INF) -> bool:
	var t := 0.0
	var was := Time.get_ticks_usec()
	while not gestopt and not klaar.call():
		if t >= seconden: return false
		await get_tree().process_frame
		var nu := Time.get_ticks_usec()
		t += minf((nu - was) / 1000000.0 * Engine.time_scale, 0.5) if not Hoofd.rust else 0.25
		was = nu
	return not gestopt

func pauze(s: float) -> void: await tot(func() -> bool: return false, s)

# ------------------------------------------------------------------ praten

func _vrij() -> bool: return _spreekt == "" and not _bord_praat and (_tussendoor.is_empty() or not _mag_ertussen())

## Hoogstens twee opmerkingen tussen twee zinnen van het verhaal: een kind dat blijft tikken houdt het anders tegen. Wacht het verhaal zelf, dan mag het altijd.
func _mag_ertussen() -> bool: return _ertussen < 2 or _wacht["soort"] != ""

## Een of meer zinnen achter elkaar.
func zeg(ids: Variant) -> void:
	var nr := _rij
	for id: String in (ids if ids is Array else [ids]):
		await tot(_vrij)
		if gestopt or nr != _rij: return
		await _zeg_een(id, true)
		_ertussen = 0
		if gestopt or nr != _rij: return

## Meteen, over de vorige zin heen; wat daar nog achteraan kwam vervalt. Zegt net een letter iets, of is de zin bijna uit, dan mag dat eerst nog uit.
func zeg_nu(ids: Variant) -> void:
	_rij += 1
	var nr := _rij
	var klinkt: String = Geluid._id
	var nog: float = Geluid.stem_duur()
	if nog > 0.0 and nog < (LETTER_S if klinkt.begins_with("ar/") else STAART_S): await tot(func() -> bool: return Geluid._id != klinkt or nr != _rij, LETTER_S)
	if nr != _rij: return                                    # intussen moest er weer iets anders gezegd worden
	_wees_stil()
	await zeg(ids)

## Stip vroeg «En zijn krul?», en die staat er: dan gaat die vraag uit de ballon. Anders staat hij er nog als het kind Kaaf roept, of het hele woord leest.
func krul_is_er() -> void:
	const VRAGEN := ["en_zijn_krul", "en_zijn_stok"]
	await tot(func() -> bool: return not _spreekt in VRAGEN, 3.0)
	var vraag := VRAGEN.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty()).map(Zinnen.tekst)
	if gestopt or gevraagd.is_empty() or not gevraagd[2] in vraag: return
	gevraagd = []
	if paneel.tekst() in vraag: paneel.stil()

## Bij een tik op iets leuks: zodra er plaats is, en het verhaal gaat daarna gewoon verder. Alleen het laatste telt: wat er nog stond te wachten hoort bij iets
## waar het kind allang niet meer naar kijkt.
func tussendoor(ids: Array) -> void:
	if ids.is_empty() or ids.any(func(id: String) -> bool: return id in _tussendoor or id == _spreekt): return
	_tussendoor.assign(ids)

## Er staat een letter, een tekenvlak of een bord in beeld: dat is de les. Een tik ergens anders speelt dan alleen zijn grapje, en Stip zegt er niets bij.
func les() -> bool: return figuur != null and is_instance_valid(figuur) or vlak != null and is_instance_valid(vlak) or bord != null and is_instance_valid(bord) or is_instance_valid(groot)

## s rust na elke letter of klank midden in een zin: als iets voor het eerst uitgelegd wordt mag je die op je gemak horen ("B ... en a ... Samen: ba!").
var adem_in_de_zin := 0.0

func _zeg_een(id: String, verhaal := false) -> void:
	if ":" in id:                                            # een groet, of iets dat fluistert
		await praten.spreek(id)
		return
	_beurt += 1
	var b := _beurt
	var z := Zinnen.van(id)
	_spreekt = id
	if id in WIJST: _hupt_mee(id)
	if z["wie"] == "stip" and not _is_opmerking(id) and (verhaal or not id in [PIJL, VOLG]): _laatste = id
	paneel.zeg(praten.begin(str(z["wie"]), id), str(z.get("gezicht", z.get("gevoel", "neutraal"))), Zinnen.tekst(id))
	if verhaal: gevraagd = paneel._gezegd.duplicate()
	if z["wie"] == "stip" and STIP in str(z["tekst"]): _glinster_mee(str(z["tekst"]), b)
	var vorige := ""
	for deel: String in Zinnen.delen(id):                    # de Nederlandse woorden, en waar een letter of een leeswoord staat de Arabische stem
		if vorige.begins_with("ar/") and adem_in_de_zin > 0.0: await pauze(adem_in_de_zin)
		elif vorige.begins_with("ar/") and deel.begins_with("ar/"): await pauze(0.25)      # "Ra! Naa!": in een Nederlandse opname zit de rust er al in, tussen twee Arabische niet
		if gestopt or b != _beurt: return
		await _klink(deel, b)
		if gestopt or b != _beurt: return
		vorige = deel
	await pauze(ADEM_S)
	if b == _beurt: _spreekt = ""

## Zegt Stip «Kijk eens op je tas», dan huppen de letters daar even, en bij «Kijk eens in je boekje» het boekje. Zo ziet een kind waar dat is. Welke letter het moet zijn verklapt het niet: ze huppen
## allemaal. (Een speler tikte op het boekje toen Stip de letters op de tas bedoelde.)
const WIJST := ["hint_op_je_tas", "hint_in_je_boekje"]
func _hupt_mee(id: String) -> void:
	if Hoofd.rust or not paneel.visible: return
	var op := "tas/" + Paneel.BOEKJE if id == "hint_in_je_boekje" else str(_wacht["wat"]).replace("tas:", "tas/") if str(_wacht["wat"]).begins_with("tas:") else ""
	if op != "": return paneel.hup(op)
	for l: String in Paneel._op_de_tas():
		if gestopt or paneel == null: return
		paneel.hup("speld/" + l)
		await pauze(0.12)

## «Stip!» zegt ze als het lichtje van een letter goed staat, en dan glinstert de gouden stip aan haar eigen staart even mee: bij elke keer dat ze het in deze zin zegt.
const STIP := "Stip!"
const STIP_NA := 0.15                  ## s: na de st en voor de i
func _glinster_mee(tekst: String, b: int) -> void:
	if Hoofd.rust: return
	await get_tree().process_frame                           # nu klinkt het, en is bekend hoe lang het duurt
	var duur := Geluid.stem_duur()
	var was := 0.0
	var i := tekst.find(STIP)
	while i >= 0:
		var bij := float(i) / tekst.length() * duur + STIP_NA
		await pauze(bij - was)
		if gestopt or b != _beurt: return
		was = bij
		for wie: Variant in [paneel.hoofd, stip, wereld.dier("maatje") if op_plek() else null]: if is_instance_valid(wie): wie.glinster()
		i = tekst.find(STIP, i + 1)

## Een opname, met de mond die erbij hoort. `db` onder nul = zacht.
func _klink(id: String, b: int, db := 0.0) -> void:
	var klaar := [false]
	var af := func(uit: String) -> void: if uit == id: klaar[0] = true      # breekt deze een vorige af, dan komt eerst nog die van de vorige
	Geluid.stem_klaar.connect(af)
	Geluid.stem(id, db)
	paneel.hoofd.praat = praten.eigen(id)
	praten.mond(paneel.hoofd.praat)
	if figuur != null and is_instance_valid(figuur): figuur.praat = id.begins_with("ar/") and Woorden.wie(id) == figuur.letter      # niet met de stem van een ander
	await tot(func() -> bool: return klaar[0] or b != _beurt, 12.0)
	Geluid.stem_klaar.disconnect(af)
	if gestopt or b != _beurt: return
	paneel.hoofd.praat = false
	praten.mond(false)
	if figuur != null and is_instance_valid(figuur): figuur.praat = false

## Een letter zegt zijn naam ("naam_baa") of zijn klank ("klank_baa"). In de ballon staat hoe je dat zegt, in de kleur van de hokjes. `even`: daarna staat er
## weer wat er stond. `db` onder nul = zacht.
func klank(id: String, even := false, db := 0.0) -> bool:              # false = er kwam iets tussen
	if gestopt: return false
	id = Woorden.naam_van(id)
	await tot(func() -> bool: return _spreekt == "" and not _bord_praat)
	if gestopt: return false
	_beurt += 1
	var b := _beurt
	_spreekt = id
	praten.kop_van_stip()
	paneel.zeg_klank(Woorden.zo_zeg_je(id), Woorden.dik(id))
	await _klink("ar/" + id, b, db)
	if gestopt or b != _beurt: return false
	await pauze(0.35 if even else ADEM_S)
	if gestopt or b != _beurt: return false
	if even: paneel.zeg_weer()
	_spreekt = ""
	return true

## "Baa. b."
func naam_en_klank(letter: String, even := false) -> void:
	if await klank("naam_" + letter, even): await klank("klank_" + letter, even)

func _wees_stil() -> void:
	_beurt += 1
	Geluid.zwijg()
	_spreekt = ""
	praten.zwijg()

func _process(delta: float) -> void:
	if gestopt or paneel == null: return
	wachten.stap(delta)
	roep.stap()
	_gespeeld += minf(delta, 0.5)                            # was de app even weg, dan telt dat niet
	if bord != null and is_instance_valid(bord) and bord.tikbaar != (_spreekt == ""): bord.tikbaar = _spreekt == ""      # niet door elkaar heen praten
	_maak_plaats(delta)
	if _spreekt == "" and not _bord_praat and not _tussendoor.is_empty() and _mag_ertussen():
		_ertussen += 1
		_zeg_een(str(_tussendoor.pop_front()))
	if _wacht["soort"] in ["roep", "zelf"] and _vrij(): praten.vraag_weer(_wacht["soort"] == "roep")
	_hint_klok(delta)

# ------------------------------------------------------------------ tikken en hints

## Wacht op een tik op dit ding (of een van deze). Blijft het stil, dan komen de hints vanzelf; een tik op Stip vraagt erom. `vraag` = de zin waarmee Stip erom
## vroeg: die zegt ze nog eens als ze het aanwijst.
func tik(ding: Variant, hints: Array = [], vraag := "") -> String: return await wachten.tik(ding if ding is Array else [ding], hints, vraag)
## Hier mag het kind op tikken, en het hoeft niet: "tik:glas", "dier:nabil", "bootje:waaw". `lokt` = wat er steeds gebeurt tot het tikt. Doet het niets, dan gaat het vanzelf verder.
func lok(hoe: String, lokt: Callable, om_de := 1.4, vanzelf_na := 4.0) -> bool: return await wachten.lok(hoe, lokt, om_de, vanzelf_na)

func _hint_klok(delta: float) -> void:
	if _wacht["soort"] == "schrijf": _schrijf_klok()
	if _wacht["soort"] != "tik" or _spreekt != "" or Hoofd.nu.blad() != null: return
	_stil += delta
	if _stil < HINT_S: return
	_stil = 0.0
	if _hint_nr > _hints.size() and wachten.dan_maar_vanzelf(): return      # Stip zei alles, en wees het aan
	if Staat.heeft("weet_van_stip"): _hint()
	else:                                                    # de eerste keer dat het stil blijft: nu weet het kind wat het ermee kan
		Staat.vlag("weet_van_stip")
		tussendoor(["tik_op_mij"])

## Doet het kind niets op het tekenvlak, dan zegt de letter wie hij is, en later zegt Stip het nog eens (docs/VERHAAL.md, "Zo gaat schrijven op een bord").
const SCHRIJF_HULP: Array[float] = [9.0, 20.0, 34.0, 52.0, 75.0]
var _schrijf_nr := 0
func _schrijf_klok() -> void:
	if vlak == null or not is_instance_valid(vlak) or Hoofd.nu.blad() != null: return
	var s := vlak.stil()
	if s < 1.0: _schrijf_nr = 0
	if _spreekt != "" or _schrijf_nr >= SCHRIJF_HULP.size() or s < SCHRIJF_HULP[_schrijf_nr]: return
	_schrijf_nr += 1
	if _schrijf_nr % 2 == 1: klank("naam_" + str(_wacht["wat"]))
	else: herhaal()

## De volgende trede: op welke plek, dan bij wat, en dan hupt Stip ernaartoe en wijst, en ze vraagt het nog eens. Vroeg er niemand iets, dan zegt ze haar laatste hint weer:
## wie niet kan lezen moet het blijven horen.
func _hint() -> void:
	_stil = 0.0
	if _hint_nr < _hints.size(): tussendoor([_hints[_hint_nr]])
	else:
		if _vraag != "" or not _hints.is_empty(): tussendoor([_vraag if _vraag != "" else _hints.back()])
		_wijs_aan(str(_wacht["wat"]))
	_hint_nr += 1

func _wijs_aan(wat: String) -> void:
	if not op_plek(): return
	var m: Node2D = wereld.dier("maatje")
	if m == null or wat in ["", "dier:maatje"]: return       # wacht het verhaal op een tik op haar, dan blijft ze staan waar ze staat
	if wat.begins_with("tas:"): return _wijs_in_de_tas(m, paneel.vakje(wat.replace(":", "/")))
	if not ":" in wat: wereld.gloei([wat])
	var q := reis.wijsplek(wat)                              # waar ze gaat staan, en waar ze naar wijst
	if q[0].is_finite(): await wereld.loop("maatje", q[0])
	if gestopt or not is_instance_valid(m): return
	m.kijk_naar(q[1], true)
	m.doe("wijs", 1600)

func _op_dier(id: String) -> void:
	_stil = 0.0
	if wachten.dier_getikt(id): return
	if id == "maatje": _op_stip()
	else: praten.getikt(id)

func _op_stip() -> void:
	if _spreekt != "": return
	match str(_wacht["soort"]):
		"tik":
			Staat.vlag("weet_van_stip")
			_hint()
		"schrijf":                                       # ze zegt het nog eens, en het vuurvliegje doet het voor
			if vlak != null and is_instance_valid(vlak): vlak.vraagt_hulp()
			herhaal()
		"roep": roep.help_nu()

## Stip zegt haar laatste zin nog eens. Staat het oor open, dan gaat het zolang dicht.
func herhaal() -> void:
	if _vraag_ervoor != "" and _laatste in _vroeg_erbij and vlak != null and is_instance_valid(vlak) and not vlak.romp_staat(): _laatste = _vraag_ervoor      # de letter waaide weg: dan is er nog geen lichtje aan de beurt
	if _laatste != "" and not Oor.nu == "luistert": tussendoor([_laatste])

## Wat Stip zegt bij iets dat het kind net deed. Dat is geen vraag: zegt ze het later nog eens, dan klopt het niet meer («Hoi Raa!» terwijl Raa allang weg is, «Nog een stukje» bij een leeg
## bord). Daar liepen drie spelers die het spel niet kenden op vast (27 december 2026).
const OPMERKING := ["nog_een_lichtje", "nog_twee_lichtjes", "stip", "stip_stip", "stip_stip_stip", "lichtje_zoekt", "die_komt_later"]      ## en alles wat ze zegt als er nog iets mist (Schrijver.NOG)
static func _is_opmerking(id: String) -> bool: return id in OPMERKING or id.begins_with("hoi_") and id.ends_with("_kijken") or Schrijver.NOG.values().any(func(ids: Array) -> bool: return id in ids)

## De romp staat er, en Stip vraagt om wat erbij hoort.
func vraag_erbij(ids: Array) -> void:
	ids = ids.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())
	if ids.is_empty(): return
	if not _laatste in _vroeg_erbij: _vraag_ervoor = _laatste
	_vroeg_erbij = ids
	zeg_nu(ids)

## Het kind tikte in de gleuf, of begon ergens anders dan bij de pijl, en er liep geen licht mee. Het vuurvliegje doet het al voor, en Stip zegt waar je begint. Haar vraag blijft wat hij was.
func begin_bij_de_pijl() -> void:
	if vlak == null or not is_instance_valid(vlak) or vlak.hulp != "gleuf": herhaal()
	elif not Oor.nu == "luistert": tussendoor([VOLG if vlak.begon_goed() and nummer > 1 else PIJL])
const PIJL := "begin_groene_pijl"
const VOLG := "kijk_naar_het_lichtje"      ## het kind begon wel bij de pijl, en ging een andere kant op. Dan is «Begin bij de groene pijl» raar: kijk naar het vuurvliegje, dat gaat voor

func _op_paneel(wat: String) -> void:
	if wat.begins_with("tas:"):                              # iets in de tas: wacht het verhaal daar niet op, dan was het alleen een hupje
		if wachten.getikt("tas", wat.substr(4)): _stil = 0.0
		elif wat == "tas:" + Paneel.BOEKJE: _op_boekje()
		elif wat == "tas:lampje": lampje_vrij()
		return
	_stil = 0.0
	match wat.get_slice(":", 0):
		"ballon": _op_stip()
		"deur": paneel.vraag_weg(naar_de_deur)
		"oor": _vraag_oor()
		"speldje":
			if _plekjes_bij(wat.get_slice(":", 1)): return
			if _zeespel.has("trapgat") and _zeespel["trapgat"].roept(wat.get_slice(":", 1)): return      # het kind roept hem het trapgat in (verhaal 7)
			roep.speldje_getikt(wat.get_slice(":", 1))
			_zeg_wie(wat.get_slice(":", 1), func() -> void: paneel.hup("speld/" + wat.get_slice(":", 1)))

## De eerste tik op een speldje blijft wat hij is, en dan steekt het even een armpje uit. Nog een tik op hetzelfde, en zijn plekjes gaan open (ui/plekjes.gd). true = het is afgehandeld.
var _tikte_speldje := ["", -INF]
func _plekjes_bij(letter: String) -> bool:
	var open := Plekjes.in_beeld(self)
	if open != null: open.sluit()
	var nu := Time.get_ticks_msec() / 1000.0
	var weer: bool = _tikte_speldje[0] == letter and nu - float(_tikte_speldje[1]) < Plekjes.TWEEDE_S
	_tikte_speldje = ["", -INF]
	if open != null and open.letter == letter: return true   # nog een tik doet hem weer dicht
	if not Plekjes.mag(self) or not Plekjes.kan(letter): return false
	if weer:
		plekjes(letter)
		return true
	_tikte_speldje = [letter, nu]
	paneel.armpje("speld/" + letter, Plekjes.TWEEDE_S)
	return false
func plekjes(letter: String) -> void: await Plekjes.speel(self, letter)

## Een tik op het oortje vraagt opnieuw om de microfoon, zodra Stip is uitgepraat.
var _vraagt := false
func _vraag_oor() -> void:
	if Oor.kan() or _vraagt: return
	_vraagt = true
	Geluid.speel("tik")
	await tot(func() -> bool: return _spreekt == "", 6.0)
	if not gestopt and not await Oor.vraag_microfoon(): tussendoor(["ik_hoor_je_niet", "vraag_een_groot_mens"])
	_vraagt = false

## Mag de microfoon ineens wel, ook lang nadat erom gevraagd werd, dan laat Stip dat merken.
var _kon := false
func _op_oor(_naam: String) -> void:
	if Oor.kan() and not _kon and not gestopt: tussendoor(["ik_hoor_je"])
	_kon = Oor.kan()

func naar_de_deur() -> void:
	Hoofd.nu.stop_verhaal()
	Hoofd.nu.ga("titel")

## Dingen waar Stip iets bij zegt; het hoofdstukje vult dit in: {ding: [zinnen] of Callable}.
var grapjes := {}
const ZEI_NET := 25.0                  ## s: zo lang na haar opmerking speelt een ding alleen nog zijn grapje; anders hoort wie doortikt steeds dezelfde zin
var _zei_bij := {}
func _op_tik(id: String) -> void:
	_stil = 0.0
	if wachten.getikt("tik", id) or reis.bij_dichte_deur(id): return
	_tussendoor.clear()                                      # het kind kijkt nu hiernaar; wat er nog over iets anders wachtte komt te laat
	if praten.fluister_weer(id): return
	if naambord.getikt(id): return
	if not grapjes.has(id): return
	if les() or Time.get_ticks_msec() / 1000.0 - float(_zei_bij.get(id, -INF)) < ZEI_NET: return
	_zei_bij[id] = Time.get_ticks_msec() / 1000.0
	if grapjes[id] is Callable: grapjes[id].call()
	else: tussendoor(grapjes[id])

## Een letter die je aantikt beweegt, en zegt zijn naam en zijn klank als er plaats is. Terwijl het kind mag roepen beweegt hij alleen.
func _zeg_wie(letter: String, beweeg: Callable) -> void:
	beweeg.call()
	Geluid.speel("tik")
	if _spreekt == "" and not _bord_praat and not _wacht["soort"] in ["roep", "zelf"]: naam_en_klank(letter, true)

var bootjes: Array[Bootje] = []
## Een tik is eerst voor Stip op haar plank, dan voor de letter met ogen, en dan voor een zeilbootje; ligt de vinger echt op een ding dat ervoor staat, dan is de tik daarvoor.
func _tik_eerst(px: Vector2, op_een_ding: bool) -> bool:
	if is_instance_valid(stip) and stip.visible and stip.vlak().has_point(wereld.op_scherm(px)):      # ook onder een bord geeft ze een hint, en ook op haar gouden stip: die is geen lichtje om te vangen
		Geluid.speel("tik")
		stip.giechel()
		_op_dier("maatje")
		return true
	if op_een_ding and _wacht["soort"] == "tik": return false
	if figuur != null and is_instance_valid(figuur) and figuur.is_visible_in_tree() and not roep.is_voor_stip(px) and Rect2(figuur.position + figuur.ruimte().position * figuur.scale, figuur.ruimte().size * figuur.scale).has_point(px):
		_zeg_wie(figuur.letter, figuur.doe.bind("stuiter"))
		return true
	if op_een_ding: return false
	var geraakt := bootjes.filter(func(b: Variant) -> bool: return is_instance_valid(b) and b.vlak().has_point(px))
	var wil := wachten.mogelijk()
	for b: Bootje in geraakt.filter(func(b: Bootje) -> bool: return "bootje:" + b.letter in wil) + geraakt:      # ze liggen vlak naast elkaar: het bootje waar het verhaal op wacht gaat voor
		_stil = 0.0
		if wachten.getikt("bootje", b.letter):
			b.hop()
			return true
		Geluid.speel("plonsje", -6.0)
		roep.op_zeil(b)
		if b.wakker: _zeg_wie(b.letter, b.hop)
		else: b.hop()
		return true
	return false

# ------------------------------------------------------------------ roepen (docs/ONTWERP.md, hoofdstuk 8)

func _luister(verwacht: Array, seconden: float, wat: String) -> Dictionary:
	await tot(_vrij)
	if gestopt or not Oor.kan(): return {"soort": "geen", "wie": ""}
	praten.vraag_weer(true)
	praten.kop_van_stip()
	_zet_wacht("roep", wat)
	paneel.luistert = true
	_stip_luistert(true)
	var u: Dictionary = await Oor.beurt(PackedStringArray(verwacht), seconden)
	if is_instance_valid(paneel): paneel.luistert = false
	_stip_luistert(false)
	_zet_wacht("")
	return u

## Zolang het oor open is luistert Stip: op haar plank onder het bord, en op de plek zelf.
func _stip_luistert(ja: bool) -> void:
	if is_instance_valid(stip): stip.luister(ja)
	var m: Node2D = wereld.dier("maatje") if op_plek() else null
	if m != null and m.heeft("luistert") and m.houding in ["", "luistert"]: m.houding = "luistert" if ja else ""

## Zonder microfoon: even tijd om het zelf te zeggen. Een letter die je dan aantikt beweegt alleen.
func _zelf(wat: String) -> void:
	_zet_wacht("zelf", wat)
	await pauze(ZELF_S)
	_zet_wacht("")

## Luistert naar de naam van een letter. Klonk er een stem die het oor niet kent (een andere letter, of iemand anders in de kamer), dan klinkt `nog_eens` en mag het kind
## het nog een keer zeggen; dan telt elke stem. Een kind dat al twee keer stil bleef hoeft niet steeds zo lang te wachten.
func _roep(letter: String, seconden: float, nog_eens: String) -> String:
	var u := await _luister(["naam_" + letter], seconden if stil_geroepen < 2 else minf(seconden, KORT_S), letter)
	if u["soort"] == "stem":
		await klank(nog_eens + letter)
		var v := await _luister(["naam_" + letter], MEEROEP_S, letter)
		return "goed" if v["soort"] == "goed" else "stem"
	if u["soort"] in ["goed", "stil"]: stil_geroepen = 0 if u["soort"] == "goed" else stil_geroepen + 1
	return u["soort"]

## De letter zei net zijn naam, en het kind zegt hem na. Er komt nooit een tekenvlak. Blijft het stil, dan zegt de letter het zelf nog eens.
func nazeggen(letter: String) -> void:
	if gestopt: return
	var hoe := await _roep(letter, BEURT_S, "naam_")
	if gestopt: return
	if hoe == "geen": await _zelf(letter)
	if gestopt: return
	if hoe in ["goed", "stem"]: await _blij()
	await klank("naam_" + letter)

## Het kind schreef de letter net: dat telt. Het mag meeroepen; de letter roept zichzelf toch, met zijn klank erbij: daar lees je mee.
func meeroepen(letter: String) -> void:
	if gestopt: return
	var hoe := await _roep(letter, MEEROEP_S, "klank_")
	if gestopt: return
	if hoe == "geen": await _zelf(letter)
	if gestopt: return
	if hoe in ["goed", "stem"]: await _blij()
	await naam_en_klank(letter)

func _blij() -> void:
	hoor("ster")
	paneel.hoofd.hop()
	if figuur != null and is_instance_valid(figuur): figuur.doe("stuiter")
	await pauze(STER_S)

# ------------------------------------------------------------------ een letter met ogen

## Het ding wordt de letter: hij licht precies op waar het ding zijn vorm heeft (`vak` in kade.json), krijgt ogen en komt los (`letter`). Hangt in het
## toneel, dus hij schuift en zoomt mee. `erop`: het ding zelf is zolang weg.
func verschijn(letter: String, ding: String, lichtjes := false, erop := false) -> LetterFiguur:
	if not op_plek(): return null
	weg_met_figuur()
	var s := 270.0 / wereld.size.x                       # eenheden -> kunstpixels
	var v: Array = kade[ding]["vak"]
	var vak := Rect2(v[0], v[1], v[2], v[3])
	var doel := Vector2(kade[ding]["letter"][0], kade[ding]["letter"][1])
	figuur = LetterFiguur.maak(letter, float(kade[ding].get("hoog", LETTER_HOOG)))
	var hij := figuur
	figuur.lichtjes = lichtjes
	figuur.goud = lichtjes
	figuur.z_index = 4050
	wereld.toneel().add_child(figuur)
	var past := vak.size.y / figuur.vlak().size.y        # zo groot als het ding
	var ruim := figuur.ruimte()
	if kade[ding].get("blijft", false):                       # hij blijft liggen waar hij is, zo groot als het dier zelf (Qamar is Qaaf, verhaal 6)
		doel = vak.get_center()
		s = past
	doel.x = clampf(doel.x, 2.0 - ruim.position.x * s, 268.0 - ruim.end.x * s)      # helemaal in beeld, ook zijn ogen, en als hij stuitert
	_weg_ding = ding if erop else ""
	Geluid.speel("glinster")
	wereld.deeltjes().strooi("ster", vak.get_center(), 12, vak.size.x * 0.4)
	figuur.position = vak.get_center() if not Hoofd.rust else doel
	figuur.scale = Vector2.ONE * (past if not Hoofd.rust else s)
	if Hoofd.rust:
		if erop: wereld.toon_ding(ding, false)
		return hij
	figuur.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(figuur, "modulate:a", 1.0, 0.35)
	if erop: t.tween_callback(func() -> void: if op_plek() and _weg_ding == ding: wereld.toon_ding(ding, false))      # nu pas: het ding wordt de letter
	t.tween_interval(0.5)
	t.tween_property(figuur, "position", doel, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(figuur, "scale", Vector2.ONE * (s if not erop else maxf(s, past)), 0.45)
	await tot(func() -> bool: return not t.is_running(), 2.0)
	if not is_instance_valid(hij): return null               # het verhaal ging intussen verder: hij is al weg. (Een figuur van null is voor Godot gelijk aan een die weg is)
	if op_plek() and figuur == hij: hij.doe("stuiter")
	return hij

func weg_met_figuur() -> void:
	if figuur != null and is_instance_valid(figuur): figuur.queue_free()
	figuur = null
	if _weg_ding != "" and op_plek(): wereld.toon_ding(_weg_ding, true)
	_weg_ding = ""

# ------------------------------------------------------------------ schrijven

## Waar het tekenvlak ligt: onder het kleine bord, en boven de balk. Van wat er op een lange telefoon meer is (`meer`, in eenheden) gaat het meeste hierheen; de rest is voor het kleine
## bord, en zo zie je ook nog waar de lichtjes vandaan komen. Heeft een telefoon een cameragat, en is er een leeg stuk boven de ballon, dan zakt het vlak daar een eindje overheen.
static func vak_vlak(veilig: Rect2, balk: Paneel, meer: float) -> Rect2:
	var onder := balk.position.y - 6.0 + clampf(balk.leeg_boven() - 16.0, 0.0, veilig.position.y)
	var top := clampf(onder - 352.0, veilig.position.y + 56.0, veilig.position.y + 126.0 + meer * 0.4) if balk.size.x < Scherm.TABLET else maxf(veilig.position.y + 56.0, onder - minf(440.0, onder * 0.72))
	var b := minf(veilig.size.x - 16.0, maxf(344.0, (onder - top) * 1.12))
	return Rect2(veilig.get_center().x - b * 0.5, top, b, onder - top)
static func maat_bord(veilig: Rect2, balk: Paneel) -> Vector2: return Vector2(minf(veilig.size.x - 16.0, 460.0), clampf(balk.position.y * 0.46, 190.0, 280.0)).round()

## Hetzelfde voor er een plek is: {"vlak": Rect2, "bord": Vector2} op een scherm van deze maat. Voor vooruit() van een hoofdstukje: klaarzetten helpt alleen op de maat die het straks krijgt.
static func maten(scherm: Vector2) -> Dictionary:
	var r := Hoofd.randen
	var veilig := Rect2(r[0], r[1], scherm.x - r[0] - r[2], scherm.y - r[1] - r[3])
	var balk := Paneel.new()
	var meer := balk.leg_onder(scherm, 120.0) * scherm.x / 270.0
	balk._leg_uit()
	var uit := {"vlak": vak_vlak(veilig, balk, meer), "bord": maat_bord(veilig, balk)}
	balk.free()
	return uit

func _vak_vlak() -> Rect2: return vak_vlak(wereld.veilig(), paneel, _meer * wereld.size.x / 270.0)
func _vlak_top() -> float: return _vak_vlak().position.y
func _vlak_onder() -> float: return _vak_vlak().end.y

func _leg_vlak() -> void:
	var v := _vak_vlak()
	var hier := Rect2(v.position.round(), v.size.round()) if not roep.in_de_lucht() else roep.lucht_vak()
	vlak.position = hier.position
	vlak.size = hier.size
	var p: Array = kade.get("toren", {}).get("top", [38, 24])
	vlak.vandaan = wereld.op_scherm(Vector2(p[0], p[1]))

## Het tekenvlak, tot de letter er staat. `erbij` = wat Stip zegt terwijl het kind al mag beginnen. `lichtje` = wat ze zegt als de romp er staat (["en_zijn_jojos"]); laat je het weg,
## dan vraagt ze naar zijn lichtje, of zijn lichtjes. (true = het eerste van het spel: dan zegt ze ook waar het hoort.) Geeft wat het tekenvlak zegt; het vlak blijft staan tot
## sluit_vlak() of spring_naar().
func schrijf(letter: String, vorm: String, hulp: String, erbij: Array = [], lichtje: Variant = []) -> Dictionary:
	if gestopt: return {}
	var begon := Time.get_ticks_msec()
	vlak = TekenVlak.new()
	roep.zet_vlak(vlak)
	vlak.kent = PackedStringArray(Staat.gegevens["thuis"])
	_boven.add_child(vlak)
	_leg_vlak()
	var v := vlak
	var klaar := [{}]
	v.romp_af.connect(func() -> void: vraag_erbij(Schrijver.vraag_om_lichtjes(v.teken, true) if v.zonder_stok() else lichtje if lichtje is Array and not lichtje.is_empty() else Schrijver.vraag_om_lichtjes(v.teken) + (["een_onder"] if lichtje is bool and lichtje else [])))
	v.raak.connect(krul_is_er)
	var stip_gezegd := [false]
	v.lichtje_geland.connect(func(nr: int) -> void:
		if stip_gezegd[0] or not v.klopt() or nr + 1 < v.hoeveel_lichtjes(): return
		stip_gezegd[0] = true
		zeg_nu("stip_stip_ssst" if letter == "marboeta" else ["stip", "stip_stip", "stip_stip_stip"][mini(nr, 2)]))      # hij slaapt
	v.andere.connect(_andere)
	v.nog.connect(zeg_nog.bind(v))
	var zei := [-INF]
	v.niets.connect(func() -> void:                          # het vuurvliegje doet het al voor; Stip zegt het af en toe nog eens
		var nu := Time.get_ticks_msec() / 1000.0
		if _spreekt != "" or nu - float(zei[0]) < 6.0: return
		zei[0] = nu
		begin_bij_de_pijl())
	v.klaar.connect(func(u: Dictionary) -> void: klaar[0] = u, CONNECT_ONE_SHOT)
	_zet_wacht("schrijf", letter)
	v.vraag(letter, vorm, hulp)
	_kom_op(v)
	zeg(erbij)
	var dit := v.get_instance_id()
	await tot(func() -> bool: return not klaar[0].is_empty() or not is_instance_valid(vlak) or vlak.get_instance_id() != dit)
	_zet_wacht("")
	if gestopt or klaar[0].is_empty(): return {}             # gestopt, of iemand deed het vlak dicht voor er iets stond
	Staat.schreef(letter, str(klaar[0].get("hulp", hulp)))
	onthoud_handschrift(klaar[0])
	Staat.tel("schrijf_keer")
	Staat.tel("schrijf_s", (Time.get_ticks_msec() - begon) / 1000.0)
	return klaar[0]

## Er mist nog iets aan de letter, en het kind houdt op (TekenVlak.nog). Praat er iemand, dan wacht Stip even; gaat het kind intussen verder, dan zegt ze niets. En hoogstens eens in de zes tellen.
var _zei_nog := {}
func zeg_nog(wat: String, hoeveel: int, v: TekenVlak) -> void:
	var ids := Schrijver.wat_nog(wat, hoeveel).filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())
	var nu := Time.get_ticks_msec() / 1000.0
	if ids.is_empty() or nu - float(_zei_nog.get(wat, -INF)) < 6.0: return
	_zei_nog[wat] = nu
	if wat == "slapen":                                      # zijn lichtjes huppen er nu af
		await zeg_nu(ids)
		return
	var hier := [v]
	await tot(func() -> bool: return _spreekt == "" or not is_instance_valid(hier[0]) or hier[0].stilte() < 1.0)
	if not gestopt and _spreekt == "" and is_instance_valid(hier[0]) and (wat != "stukje" or hier[0]._bijna_af()) and hier[0].stilte() >= 1.0: zeg_nu(ids)

## Een andere letter is nooit fout: hij komt even hallo zeggen (docs/VERHAAL.md, "Zo gaat een andere letter").
var later := ""                        ## wat Stip zegt als het een letter van later is. "" = «Die komt later.»; keek hij net al om de hoek, dan mag een hoofdstukje iets anders kiezen
func _andere(soort: String, letter: String) -> void:
	Staat.tel("andere_" + soort)
	if roep.andere(soort, letter): return
	match soort:
		"zoekt": zeg_nu("lichtje_zoekt")
		"later":
			_gluur(letter)
			await zeg_nu([])
			await klank("naam_" + letter)                    # is er nog geen opname van hem, dan staat zijn naam er alleen
			if not gestopt: await zeg(later if later != "" else "die_komt_later")
		"bekend":
			_gluur(letter)
			await zeg_nu([])
			await klank("naam_" + letter)
			if not gestopt and _wacht["soort"] == "schrijf" and MAAR.has([letter, _wacht["wat"]]): await zeg(MAAR[[letter, _wacht["wat"]]])
			elif gestopt: return
			elif letter == "haa" and _wacht["soort"] == "schrijf" and _wacht["wat"] == "haa_dik": await zeg(["hoi_haa_van_de_hut", "ik_zoek_de_diepe"])      # ze heten allebei Haa: dan zegt Stip welke
			else: await zeg(_die_er_zijn(["hoi_%s_kijken" % letter, _wie_zocht_je(str(_wacht["wat"]))] if _wacht["soort"] == "schrijf" and not roep.in_de_lucht() else ["hoi_%s_kijken" % letter]))

## Na het hallo zegt Stip meteen weer wie ze zoekt. Hangt er geen bord dat wacht, en is er een zin met zijn plaatje ("De baan met de bij"), dan die: zo weet het kind weer wat het kan doen.
## Verschillen ze maar een lichtje, dan zegt ze dat er meteen bij.
const MAAR := {["faa", "qaaf"]: ["faa_maar_qaaf_heeft_er_twee"], ["alif", "jaa_kaal"]: ["hoi_alif_hier_staat_jaa"]}      # Jaa zonder lichtjes klinkt net als Alif
const NU := {"sjien": "nu_sjien", "thaa": "nu_thaa", "zaaj": "nu_zaaj", "haa": "en_nu_haa", "haa_dik": "nu_haa_dik", "qaaf": "nu_qaaf", "ajn": "nu_ajn", "ghajn": "en_nu_ghajn", "saad": "eerst_saad", "taa_dik": "nu_taa_dik", "dhaa_dik": "nu_dhaa_dik", "daad": "en_de_laatste"}
const WACHT_OP := {"hamza": "het_vogeltje_helemaal_alleen"}      ## dit heeft geen naam: dan zegt ze het zo
func _wie_zocht_je(letter: String) -> String: return NU[letter] if NU.has(letter) and (bord == null or not is_instance_valid(bord)) else str(WACHT_OP.get(letter, "bord_wacht_op_" + letter))
## Alleen de zinnen die er zijn: voor een teken als de opgerolde Taa is er geen "Dit bord wacht nog op".
static func _die_er_zijn(ids: Array) -> Array: return ids.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())

## Een letter kijkt om de hoek van het tekenvlak en duikt weer weg.
func _gluur(letter: String) -> void:
	if Hoofd.rust or vlak == null or not is_instance_valid(vlak): return
	var l := LetterFiguur.maak(letter, 44.0)
	_boven.add_child(l)
	_boven.move_child(l, vlak.get_index())
	var thuis := vlak.position + Vector2(vlak.size.x * 0.24, 34.0)
	l.position = thuis
	var t := create_tween()
	t.tween_property(l, "position:y", thuis.y - 66.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(1.7)
	t.tween_property(l, "position:y", thuis.y, 0.2)
	t.tween_callback(l.queue_free)

static func _dekking(c: CanvasItem, d: float) -> void:
	c.modulate.a = d
	if c is TekenVlak: (c as TekenVlak).dekking = d         # zijn licht wordt anders gemengd, en zou opflitsen

func _kom_op(c: CanvasItem, geluid := true) -> void:
	if Hoofd.rust: return
	if geluid: Geluid.speel("blad")
	var y: float = c.get("position").y
	_dekking(c, 0.0)
	c.set("position", Vector2(c.get("position").x, y + 26.0))
	var t := c.create_tween().set_parallel()                 # van hemzelf: gaat het kind intussen weg, dan houdt ook dit op
	t.tween_method(func(d: float) -> void: _dekking(c, d), 0.0, 1.0, 0.16)
	t.tween_property(c, "position:y", y, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func sluit_vlak() -> void:
	if vlak == null or not is_instance_valid(vlak): return
	if _bordwerk != null and _bordwerk.is_het_leitje(vlak): return toeter_weg()      # zonder zijn leitje kan de toeter niet: dan gaat hij helemaal
	var v := vlak
	vlak = null
	if Hoofd.rust:
		v.queue_free()
		return
	var t := v.create_tween()
	t.tween_method(func(d: float) -> void: _dekking(v, d), 1.0, 0.0, 0.18)
	t.tween_callback(v.queue_free)

## De geschreven letter krimpt, vliegt naar de tas en wordt daar een speldje.
func thuis(letter: String) -> void:
	if gestopt: return
	var van := Rect2(wereld.size * 0.5, Vector2.ZERO)
	if vlak != null and is_instance_valid(vlak):
		van = vlak.letter_vak()
		vlak.verberg_letter()
	sluit_vlak()
	await paneel.speld(letter, van)

# ------------------------------------------------------------------ een bord van dichtbij

const ZIN_HOGER := 64.0                ## zoveel hoger is het bord voor een zin van drie woorden: die staat op twee regels (de zesde deur, docs/REEKS.md)
const ZIN_ONDER := 150.0               ## en zoveel blijft er onder dat bord vrij, voor Stip op haar plank en het bordje met het plaatje
var _zin := false

func _leg_bord() -> void:
	bord.size = maat_bord(wereld.veilig(), paneel)
	if _zin: bord.size.y += clampf(paneel.position.y - _bord_plek(false).y - bord.size.y - ZIN_ONDER, 0.0, ZIN_HOGER)
	bord.pivot_offset = Vector2(bord.size.x * 0.5, 0.0)
	var d := _bord_plek()
	bord.position = Vector2(d.x, d.y)
	bord.scale = Vector2(d.z, d.z)
	if plank == null or not is_instance_valid(plank): return
	var groot := _bord_plek(false)                           # Stip en haar plank horen bij het grote bord, ook als het nu klein staat
	plank.position = Vector2(groot.x + bord.size.x * 0.5, _stip_y())
	plank.zet(bord.size.x - 24.0, _stip_y() - groot.y - bord.size.y)
	stip.position = Vector2(clampf(stip.position.x, groot.x + 30.0, groot.x + bord.size.x - 30.0), _stip_y())

## Waar het bord hoort, en hoe groot (z). Tijdens het schrijven staat het klein tussen de bovenrand en het tekenvlak.
func _bord_plek(klein := _klein) -> Vector3:
	var v := wereld.veilig()
	var x := roundf(v.get_center().x - bord.size.x * 0.5)
	if klein: return Vector3(x, v.position.y + 4.0, clampf((_vlak_top() - v.position.y - 8.0) / bord.size.y, 0.2, 0.7))
	return Vector3(x, roundf(v.position.y + (paneel.position.y - v.position.y) * 0.2), 1.0)

## Het bord komt van de plek naar je toe; Stip gaat eronder staan, bij de groene pijl. Komt ze straks ook ergens anders te staan, dan geeft `ook` die plaatsen (x op het scherm).
func toon_bord(woord: String, standen: Array, ook := Callable()) -> void:
	if gestopt: return
	if _boek != null and _boek.is_open(): _boek.weg()        # er kan er maar een van dichtbij zijn
	_klein = false
	_zin = Woorden.woord(woord).get("woorden", []).size() >= 3
	plank = Plank.new()
	bord = Bord.new()
	stip = Stipje.maak(Stipje.op_de_plank(), 3)
	stip.mag = wereld.stip_mag
	plank.stip = stip
	bord.ondertitel = str(Staat.instelling("ondertitel", "hokjes"))
	for n: Node in [plank, bord, stip]: _boven.add_child(n)
	_leg_bord()
	bord.zet(woord, standen)
	_zet_hokjes(woord)
	_ogen_vrij(ook.call() if ook.is_valid() else [])
	bord.praat.connect(func(ja: bool) -> void:
		_bord_praat = ja
		if ja: Oor.stop())
	bord.zegt.connect(func(latijn: String) -> void:          # wat het bord zegt staat zolang in de ballon
		if latijn == "": return
		praten.kop_van_stip()
		paneel.zeg_klank(latijn))
	stip.position.x = _op_de_plank(bord.position.x + bord.size.x - 34.0, BIJ_DE_PIJL)
	bord.wijst.connect(func(x: float) -> void: if is_instance_valid(stip): stip.hup_naar(_op_de_plank(x)))
	var m: Node2D = wereld.dier("maatje")
	if m != null: m.visible = false
	for n: CanvasItem in [plank, bord, stip]: _kom_op(n, n == bord)

## Kent het kind een letter al, dan heeft het zijn hokje niet meer nodig: met pijlen geschreven = licht en klein, uit het hoofd geschreven en ooit gelezen = een
## leeg hokje. Hoort er een klinkerteken bij, dan telt dat ook mee: het moet twee keer zonder gleuf geschreven zijn (docs/ONTWERP.md, hoofdstuk 6).
func _zet_hokjes(woord: String) -> void:
	var w := Woorden.woord(woord)
	for k: int in w["hokjes"].size():
		var s := 0.0
		for i: int in w["hokjes"][k]["letters"]:
			var l: Dictionary = w["letters"][i]
			var trede := Staat.trede(str(l["wie"]))
			if trede == 2 and int(Staat.gegevens["gelezen"].get(l["wie"], 0)) == 0: trede = 1
			var klinker := Schrift.klinker(w, i)
			if klinker != "" and Staat.keer_zonder_gleuf(klinker) < 2: trede = 0
			s = maxf(s, [1.0, 0.5, 0.0][trede])
		bord.zet_hokje(k, s)

func _stip_y() -> float: return roundf(minf(_bord_plek(false).y + bord.size.y + 74.0 + _zakt, paneel.position.y - 10.0))

## Haar plank hangt voor de plek langs. Zit het hout voor iemands ogen, of zit zij er zelf voor waar ze het meest staat (bij de pijl, en midden onder het woord), dan hangt hij een stukje
## lager, of anders iets hoger. De eerste die goed is; is er geen, dan die waar het minst in de weg zit. Zoomt het beeld nog, dan is ieders gezicht straks ergens anders: dan telt alleen het
## hout, en blijft hij hoog. Laat het verhaal daar dus eerst op wachten (r.roep._zoom_klaar()), als er iemand vlak bij haar plank staat ...
const LAGER: Array[float] = [0.0, 6.0, 12.0, -12.0, 18.0, 24.0, 30.0, 36.0, 42.0, 48.0, 54.0, 60.0, 66.0]
var _zakt := 0.0
func _ogen_vrij(ook := []) -> void:
	var ogen := _ogen_op_het_scherm()
	var van := _bord_plek(false).x
	var stil: bool = wereld.staat_stil()
	var minst := INF
	var beste := 0.0
	for lager in LAGER if stil else LAGER.filter(func(q: float) -> bool: return q >= 0.0 and q <= 36.0):
		_zakt = lager
		var mis := 100 * int(ogen.any(func(g: Rect2) -> bool: return g.end.y > _stip_y() and g.position.y < _stip_y() + 9.0))
		if stil and mis < minst:
			mis += 10 * int(_plek_op_de_plank(van + bord.size.x - 34.0, BIJ_DE_PIJL, ogen) == INF) + 10 * int(_plek_op_de_plank(van + bord.midden(), OPZIJ, ogen) == INF)
			for x: float in ook: mis += 10 * int(_plek_op_de_plank(x, OPZIJ, ogen) == INF)
			for i in bord.schrift().letters.size(): mis += int(_plek_op_de_plank(van + bord._vlak(i).get_center().x, OPZIJ, ogen) == INF)
		if mis >= minst: continue
		minst = mis
		beste = lager
		if mis < 10: break
	_zakt = beste
	_leg_bord()

## ... en zit zij zelf ervoor, dan staat ze een stukje opzij: het eerste uit `opzij` dat goed is.
const BIJ_DE_PIJL: Array[float] = [0.0, -12.0, -24.0, -36.0, -48.0, -60.0, -72.0]
const OPZIJ: Array[float] = [0.0, -10.0, 10.0, -20.0, 20.0, -30.0, 30.0, -40.0, 40.0, -50.0, 50.0]
func _op_de_plank(x: float, opzij: Array[float] = OPZIJ) -> float:
	var ogen := _ogen_op_het_scherm()
	var hier := _plek_op_de_plank(x, opzij, ogen)
	if hier == INF: hier = _plek_op_de_plank(x, VER_OPZIJ, ogen)      # vlakbij is er geen plaats: dan liever een eind verder dan voor iemands ogen
	return hier if hier != INF else clampf(x, 30.0, wereld.size.x - 30.0)

## Kijkt er straks toch iemand langs het bord, precies waar zij zit, dan hupt ze op haar plank opzij: ook terwijl het kind leest. Wijst het bord net een letter aan, dan blijft ze daarbij.
## Ze wacht even of diegene niet alleen langskomt, en hupt niet heen en weer.
const VER_OPZIJ: Array[float] = [0.0, 10.0, -10.0, 20.0, -20.0, 30.0, -30.0, 40.0, -40.0, 50.0, -50.0, 60.0, -60.0, 70.0, -70.0, 80.0, -80.0, 95.0, -95.0, 110.0, -110.0, 130.0, -130.0]
const ERVOOR_S := 0.2
const BLIJFT_S := 1.0
var _ervoor := 0.0                     ## zo lang zit ze al voor iemands ogen; onder nul = ze hupte net
func _maak_plaats(delta: float) -> void:
	if not is_instance_valid(stip) or not stip.visible or stip._sprong < 1.0 or _bord_praat or not is_instance_valid(bord) or bord.wijst_aan() or not op_plek() or not wereld.staat_stil(): return
	var ogen := _ogen_op_het_scherm()
	_ervoor = minf(0.0, _ervoor + delta) if _plek_op_de_plank(stip.position.x, [0.0], ogen) != INF else _ervoor + delta
	if _ervoor < ERVOOR_S: return
	_ervoor = -BLIJFT_S
	var hier := _plek_op_de_plank(stip.position.x, VER_OPZIJ, ogen)
	if hier != INF: stip.hup_naar(hier)

func _plek_op_de_plank(x: float, opzij: Array[float], ogen: Array) -> float:
	var y := _stip_y() - 58.0
	for af in opzij:
		var hier := clampf(x + af, 30.0, wereld.size.x - 30.0)
		var vrij := true
		for g: Rect2 in ogen: if g.intersects(Rect2(hier - 24.0, y, 48.0, 58.0)): vrij = false
		if vrij: return hier
	return INF

func _ogen_op_het_scherm() -> Array:
	var zie: Array = wereld.dieren().values().filter(func(n: Node2D) -> bool: return n.visible and n.wie != "maatje" and n.gezicht().has_area())
	return zie.map(func(n: Node2D) -> Rect2: return Rect2(wereld.op_scherm(n.gezicht().position), n.gezicht().size * wereld.maat()))

## Tijdens het schrijven staat het bord klein boven het tekenvlak, zodat je ziet waar de letter heen gaat.
func bord_klein(ja: bool) -> void:
	if gestopt or bord == null: return
	_klein = ja
	if _boek != null and _boek.is_open():                    # het bord van de bladzijde: het hele boek gaat mee
		await _boek.bord_klein(ja)
		return
	for n: CanvasItem in [stip, plank]: n.visible = not ja
	var d := _bord_plek()
	if Hoofd.rust:
		_leg_bord()
		return
	var t := create_tween().set_parallel()
	t.tween_property(bord, "scale", Vector2(d.z, d.z), 0.25).set_trans(Tween.TRANS_QUAD)
	t.tween_property(bord, "position", Vector2(d.x, d.y), 0.25).set_trans(Tween.TRANS_QUAD)
	await tot(func() -> bool: return not t.is_running(), 1.0)

## Het bord gaat weg, met Stip op haar plank. Pas als die helemaal weg is staat ze weer op de plek zelf: anders zie je haar even twee keer.
func sluit_bord() -> void:
	if _boek != null and _boek.is_open() and is_instance_valid(bord):      # dit is het bord van een bladzijde
		_boek.weg()
		return
	var m := [wereld.dier("maatje") if is_instance_valid(wereld) else null]      # in een rij: loopt het kind weg voor het bord weg is, dan is zij er al niet meer
	var weer_daar := func() -> void: if is_instance_valid(m[0]) and bord == null: m[0].visible = true      # hangt er intussen alweer een bord, dan staat ze daar
	if is_instance_valid(stip) and not Hoofd.rust: _stip_gaat = stip
	for n: Variant in [bord, stip, plank]:
		if not is_instance_valid(n): continue
		if Hoofd.rust:
			n.queue_free()
			continue
		var t := create_tween()
		t.tween_property(n, "modulate:a", 0.0, 0.2)
		t.tween_callback(n.queue_free)
		if n == stip: t.tween_callback(weer_daar)
	bord = null
	stip = null
	plank = null
	_bord_praat = false
	if not is_instance_valid(_stip_gaat) or _stip_gaat.is_queued_for_deletion(): weer_daar.call()
var _stip_gaat: Stipje                 ## die gaat nu weg, met haar plank

## Lezen (docs/VERHAAL.md, "Zo gaat lezen"). `voorgedaan`: het bord doet het eerst voor. Geeft hoe het ging: "goed" (het oor hoorde het woord), "stem" (twee keer
## een stem die het niet kende) of "hand".
func lees(woord: String, voorgedaan: bool) -> String:
	if gestopt: return ""
	if voorgedaan:
		await bord.lees_voor(["namen", "stukjes"])
		if gestopt: return ""
		bord.wijs_hokjes(0.9)
		await zeg(["hieronder_staat", "nu_jij"])
	if gestopt: return ""
	paneel.klank_weg()                                       # de laatste letter zei net nog "naa": wie meekijkt denkt anders dat het kind dat moet lezen
	if paneel.tekst() == "" or paneel._gezegd != gevraagd: await zeg("nu_jij")      # en niemand vroeg nog om te lezen
	if gestopt: return ""
	if not Oor.kan(): await zelf_lezen(woord)
	elif not voorgedaan: bord.wijs_rij(0.8)
	var stil := stil_geroepen >= 2                           # wie toch niet praat krijgt nog een korte kans, en dan mag de hand het doen
	var hulp: Array = [] if stil else [["stukjes"]] if voorgedaan else [["namen"], ["stukjes"]]
	var hoe := "hand"
	var stemmen := 0
	while Oor.kan() and not gestopt:
		var u := await _luister(["woord_" + woord], KORT_S if stil else BEURT_S, woord)
		if gestopt: return ""
		if u["soort"] == "goed" or u["soort"] == "stem" and stemmen > 0:
			hoe = u["soort"]
			break
		if u["soort"] == "weg":                              # het kind tikte op het bord: dat las voor, en nu mag het weer
			paneel.zeg_weer()
			continue
		if u["soort"] == "stem": stemmen += 1
		elif u["soort"] == "stil" and not hulp.is_empty(): pass
		else:
			stil_geroepen += 1
			break
		await bord.lees_voor(PackedStringArray(hulp.pop_front() if u["soort"] == "stil" else ["stukjes"]))
		await zeg("nu_jij")
	return await gelezen(woord, hoe)

## Zonder microfoon is er ook tijd om het zelf te lezen.
func zelf_lezen(woord: String) -> void:
	_zet_wacht("zelf", woord)
	await bord.wijs_rij(1.0)
	_zet_wacht("")

## Zo ging het lezen. Bleef het kind stil, dan schrijft het de eerste letter. Vanaf verhaal 3 niet als het dit bord in dit hoofdstukje al las, of er net zelf een letter op schreef: dan
## lichten de letters nog een keer op, en heeft het drie tellen om het zelf te zeggen. Daarna zegt het bord het.
var _deed := {}                        ## woord -> true: dat las het kind in dit hoofdstukje al, of het schreef er een letter op
func gelezen(woord: String, hoe: String) -> String:
	if hoe == "hand" and not gestopt:                        # ging het kind weg terwijl het bord voorlas, dan is er geen bord meer
		if not _deed.has(woord) or Staat.verhaal(nummer) < 3: await _schrijf_de_eerste(woord)
		elif Oor.kan(): await zelf_lezen(woord)
	if gestopt: return ""
	_deed[woord] = true
	Staat.tel("lees_hand" if hoe == "hand" else "lees_stem")
	if hoe != "hand" or not Oor.kan(): for l: Dictionary in Woorden.woord(woord)["letters"]: Staat.las(str(l["wie"]))
	Staat.las_woord(woord)                                   # een bladzijde in het grote boek
	await zeg_woord()
	return hoe

func _schrijf_de_eerste(woord: String) -> void:
	var l: String = Woorden.woord(woord)["letters"][0]["wie"]
	bord.stap_uit(0)                                         # in zijn losse vorm, zoals het kind hem leerde; het bord laat zien wat het moet schrijven
	await zeg("schrijf_de_eerste")
	await bord_klein(true)
	await schrijf(l, "los", "pijlen" if Staat.trede(l) < 2 else "hoofd")
	if gestopt: return
	bord.stap_in()
	await vlak.spring(bord.vak(0))
	sluit_vlak()
	await bord_klein(false)

## Het bord zegt het woord; zijn plaatje van licht komt vanzelf.
func zeg_woord() -> void:
	await tot(_vrij)
	if gestopt: return
	await bord.lees_voor(["woord"])
	await pauze(0.4)

## Een tik op een bord in de plek dat licht geeft: het komt naar je toe en leest zichzelf voor, eerst de namen, dan de stukjes, dan het woord. Dat kan alleen als het verhaal op
## het kind wacht; gaat het intussen verder, of loopt het kind weg, dan is het bord meteen weg.
##   r.grapjes["hutbord"] = r.lees_bord.bind("ranaa")
func lees_bord(woord: String) -> void:
	if not op_plek() or bezig() or not wachten.wacht_nu or wachten._los != null: return
	var w := wereld
	toon_bord(woord, Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud"))
	var hij := [bord, false]                                 # het bord, en of het uitgelezen is
	var voor := func() -> void:
		await pauze(0.4)
		if is_instance_valid(hij[0]): await hij[0].lees_voor(["namen", "stukjes", "woord"])
		await pauze(1.2)
		hij[1] = true
	voor.call()
	while not hij[1] and not gestopt and is_instance_valid(w) and w == wereld and wachten.wacht_nu and wachten._raak == null and wachten._door == "":
		_stil = 0.0                                          # een lang woord voorlezen duurt langer dan het geduld van Stip. Het kind luistert: dan komt er geen hint doorheen
		await get_tree().process_frame
	if gestopt or not is_instance_valid(hij[0]) or bord != hij[0]: return
	bord.stop_voorlezen()
	sluit_bord()

# ------------------------------------------------------------------ de plek: kijken, lopen, inzoomen, opschriften

func bezig() -> bool: return _spreekt != "" or _wacht["soort"] in ["roep", "zelf", "schrijf"] or les()
func op_plek() -> bool: return not gestopt and is_instance_valid(wereld)

## Iedereen kijkt naar dit ding, en het glinstert.
func kijk_naar(ding: String) -> void:
	if not op_plek(): return
	var px: Vector2 = wereld.van_scherm(wereld.ding_vlak(ding).get_center())
	for id: String in ["speler", "maatje"]:
		var n: Node2D = wereld.dier(id)
		if n != null: n.kijk_naar(px, true)
	var m: Node2D = wereld.dier("maatje")
	if m != null: m.doe("wijs", 1500)
	for i in 5: wereld.deeltjes().glans((px + Vector2(randf_range(-18, 18), randf_range(-14, 14))).round(), i * 0.16)

## En weer met hun neus naar het kind toe. Wie links staat kijkt naar rechts, en andersom: zo hangt de staart van Stip aan de buitenkant, en niet over jou heen.
func kijk_naar_ons() -> void: for id: String in ["speler", "maatje"]: naar_ons(id)
func naar_ons(id: String) -> void:
	var n: Node2D = wereld.dier(id) if op_plek() else null
	var ander: Node2D = wereld.dier("maatje" if id == "speler" else "speler") if n != null else null
	if n != null: n.draai(3 if (n.voet().x > ander.voet().x if ander != null and absf(n.voet().x - ander.voet().x) > 6.0 else id == "speler") else 0)

func loop(wie: String, waar: String) -> void: if op_plek() and wereld.staplek(waar) != Vector2.INF: await wereld.loop(wie, waar)

## Van dichtbij: een punt uit kade.json ("zee", "bord"), of "" = weer gewoon.
func zoom(wat: String) -> void:
	if not op_plek(): return
	var z: Array = kade.get("zoom", {}).get(wat, [135, 1.0])
	var op := 2 if wereld.ruim() else 3                      # zoveel schuift er boven uit beeld: op een tablet, en waar alles laag staat (het dak) ook op een telefoon
	wereld.van_dichtbij(float(z[1]), float(z[0]), float(z[op]) if z.size() > op else 0.0)

func zoom_uit_na(s: float) -> void:
	await pauze(s)
	zoom("")

func beeld(ding: String, naam: String, lus := false) -> void: if not gestopt: reis.beeld(ding, naam, lus)      # ook voor r.begin(), of van een andere plek
func gewoon(ding: String) -> void: if not gestopt: reis.gewoon(ding)
func grapje(ding: String) -> void: if op_plek(): wereld.speel_grapje(ding)

var _opschriften := {}
## De letters op een bord dat in de plek hangt. Eerst dof; met wakker() worden ze goud, en met wek() letter voor letter. `goud` = wie er al wakker is: "alles", of een
## lijst met letters; "zelf" = niemand, en het slaapt door bij wek(): dit bord schrijft het kind straks zelf. Wat het kind hier wakker riep weet het bord nog. Hing daar al
## iets, dan komt dit ervoor in de plaats.
## `goud` mag ook een rij nummers zijn: 0 is de eerste letter, de meest rechtse. `wacht` = de nummers van wie nog op zijn klinkerteken wacht: die wordt wakker zonder, en krijgt het met
## r.wakker(waar).
func opschrift(waar: String, woord: String, goud: Variant = [], wacht: Array = []) -> void:
	if not op_plek(): return
	if is_instance_valid(_opschriften.get(waar)): _opschriften[waar].queue_free()
	var o := Opschrift.maak(woord, kade["borden"][waar])
	wereld.toneel().add_child(o)
	if kade["borden"][waar].has("langs"): wereld.laat_voorlangs(kade["borden"][waar]["langs"], o)
	_opschriften[waar] = o
	o.zelf = goud is String and goud == "zelf"
	o.wacht = wacht
	if goud is String and goud == "alles": o.wakker(true)
	elif goud is String: pass
	else: for l: Variant in goud: for i: int in (o.waar(l) if l is String else [int(l)]): o.wek(i, true)
	roep.herinner(o)
func borden() -> Array: return _opschriften.values().filter(func(o: Variant) -> bool: return is_instance_valid(o) and not o.is_queued_for_deletion())
func wakker(waar: String) -> void: if op_plek() and _opschriften.has(waar): _opschriften[waar].wakker()
func brom() -> void:
	hoor("brom")
	if op_plek(): for o: Opschrift in borden(): o.brom()

## Waar de puntjes op alle borden van de plek horen, in kunstpixels.
func lichtjes_op_borden() -> Array[Vector2]:
	var uit: Array[Vector2] = []
	for o: Opschrift in borden(): uit.append_array(o.lichtjes())
	return uit

func dof_alles() -> void: for o: Opschrift in borden(): o.dof()

## De film is uit: de balk komt tevoorschijn en het verhaal begint.
func einde_film() -> void:
	if not op_plek(): return
	paneel.show()
	_leg()

## De balk schuift van onderen in beeld. `van` = zoveel kunstpixels lucht was er boven de plek te zien toen er nog geen balk lag (de film); `mee`: f(lucht), voor wat er meeschuift.
func paneel_komt(van := 0.0, mee := Callable()) -> void:
	if not op_plek() or Hoofd.rust: return
	var y := paneel.position.y
	var schuif := func(d: float) -> void:
		paneel.position.y = lerpf(wereld.size.y, y, d)
		wereld.zet_meer(lerpf(van, _meer, d))            # de film had het hele scherm: zo schuift de plek in een beweging naar haar plaats
		if mee.is_valid(): mee.call(lerpf(van, _meer, d))
		wereld.zet_vrij(paneel.position.y)               # op een tablet past er minder boven de balk: dan schuift het beeld mee
	schuif.call(0.0)
	paneel.create_tween().tween_method(schuif, 0.0, 1.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

## De letter met ogen springt naar het midden van het tekenvlak, en daar begint het schrijven.
func naar_het_vlak() -> void:
	if not op_plek() or figuur == null: return
	var doel: Vector2 = wereld.van_scherm(Vector2(wereld.size.x * 0.5, paneel.position.y * 0.6))
	Geluid.speel("zwiep")
	await figuur.vlieg(doel, 0.35)
	weg_met_figuur()

## Een ding ligt even voor alles, ook voor de letter met ogen.
func voorop(ding: String, ja: bool) -> void:
	if not op_plek() or wereld.ding(ding).is_empty(): return
	var s: Sprite2D = wereld.ding(ding)["s"]
	if ja:
		s.set_meta("z", s.z_index)
		s.z_index = 4055
	elif s.has_meta("z"): s.z_index = s.get_meta("z")

## Het ding dat even een letter was staat er weer, en er zit een grapje aan.
func toon(ding: String, stappen_: Array) -> void: if op_plek(): await wereld.toon(ding, stappen_)
func geen_grapje(ding: String) -> void: if op_plek(): wereld.gegevens.get_or_add("zinnen", {})[ding] = {"uit": true}

# --- v2: spullen (ui/kleintje.gd, en een tik op de tas) ---

## Het kleintje van Waaw kruipt van hier naar daar: een dier, een ding, een plant ("plant_4"), een punt in kunstpixels, of iets op het scherm (r.toeter_in_beeld()). `krult`: daar rolt
## het zich op tot een oe-krul. Kruipt het naar iets op de plek waar zijn eigen ding `kleintje` op zit, dan gaat het daar zitten, en blijft het er.
func kleintje(van: Variant, waarheen: Variant, krult := false) -> void: if op_plek(): await Kleintje.kruip(self, van, waarheen, krult)

## Het ligt in de tas, onder in beeld: Stip blijft staan waar ze staat, en wijst naar beneden.
func _wijs_in_de_tas(m: Node2D, k: Control) -> void:
	if k == null: return
	paneel.gloei([str(k.get_meta("wat")).trim_prefix("tas/")])
	paneel.hup(str(k.get_meta("wat")))
	m.kijk_naar(wereld.van_scherm(k.get_global_rect().get_center()), true)
	m.doe("wijs", 1600)

## Een letter die het kind al kent springt van zijn speldje naar zijn plek op het bord.
func spring_uit_de_tas(letter: String, i: int) -> void:
	if not op_plek() or bord == null: return
	if Paneel.heeft_boekje(): paneel.hup("speld/" + letter)      # hij springt uit je boekje
	var van := paneel.vakje("speld/" + letter)
	stip.hup_naar(bord.vak(i).get_center().x)
	if van != null and not Hoofd.rust:
		var s := Sprite2D.new()
		s.texture = TekenVlak.plaat(letter + "_los", 34.0)
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.scale = Vector2.ONE * PixelVak.PX
		_boven.add_child(s)
		Geluid.speel("zwiep")
		var a := van.get_global_rect().get_center()
		var b := bord.vak(i).get_center()
		var hoog := Vector2((a.x + b.x) * 0.5, minf(a.y, b.y) - 70.0)
		var t := s.create_tween()
		t.tween_method(func(d: float) -> void: s.global_position = a.lerp(hoog, d).lerp(hoog.lerp(b, d), d), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		await tot(func() -> bool: return not t.is_running(), 1.2)
		s.queue_free()
		if not op_plek() or bord == null: return
	var kaal := Schrift.klinker(bord._w, i) != ""            # zijn klinkerteken komt zo pas: teken_stelt_zich_voor()
	bord.zet_letter(i, "kaal" if kaal else "goud")
	Geluid.speel("letter_" + letter)
	await pauze(0.3)
	if not kaal: await klank("klank_" + letter)

## De letter die net geschreven is springt van het tekenvlak in het bord. Het bord komt weer naar je toe, en de letter zegt zijn klank. `zegt` onwaar: het hoofdstukje vertelt zelf wat er nu staat.
func spring_in_het_bord(i: int, zegt := true) -> void:
	if not op_plek() or vlak == null or bord == null: return
	var l := Schrijver.letter(vlak.teken)
	await vlak.spring(bord.vak(i))
	if not op_plek(): return
	for k: int in bord._w["hokjes"].size(): if i in bord._w["hokjes"][k]["letters"]: bord.houd_kort(k)      # maakt hij de letter ervoor lang, dan rekt het hokje pas uit als je dat hoort
	bord.zet_letter(i, "goud")
	Geluid.speel("letter_" + l)
	sluit_vlak()
	await bord_klein(false)                                  # eerst weer groot: dan zie je wie er iets zegt
	if not op_plek() or bord == null or not zegt: return
	if i > 0 and bord._w["letters"][i - 1]["vorm"] in ["begin", "midden"]:      # wie ervoor staat pakt zijn hand
		bord.hup(i - 1)
		Geluid.speel("hand_klik", -8.0)
	await bordwerk().tekens().zegt_nu(i)

# --- A3: rondlopen en bewaren (kern/regie/reis.gd, wachten.gd, haven.gd, slot.gd) ---

var reis := Reis.new(self)
var wachten := Wachten.new(self)
var plekken: Dictionary:               ## plek -> wat het script daar klaarlegt
	get: return reis.plekken
	set(w): reis.plekken = w
var punten: Dictionary:                ## <plek>.json van de plek waar het kind nu is; hetzelfde als `kade`, dat heet nog zo uit hoofdstukje 1
	get: return kade
var avond: bool:                       ## het is nacht, op elke plek
	get: return reis.avond
	set(w): reis.avond = w

func naar(plek: String) -> void: await reis.naar(plek)
func sluit(plek: String, zinnen: Variant = []) -> void: if not gestopt: reis.sluit(plek, zinnen)
func open(plek: String) -> void: if not gestopt: reis.open(plek)
func zet(id: String, waar := "", erbij := {}) -> void: if not gestopt: reis.zet(id, waar, erbij)
func weg(id: String) -> void: if not gestopt: reis.weg(id)
func loopt(id: String, waarheen: String) -> void: if not gestopt: await reis.loopt(id, waarheen)
func vliegt(id: String, naar_ := Vector2(120, -330), s := 0.8) -> void: if not gestopt: await reis.vliegt(id, naar_, s)      # de haan
func houding(id: String, naam: String) -> void: if not gestopt: reis.houding(id, naam)
func toon_ding(ding: String, ja: bool) -> void: if not gestopt: reis.toon_ding(ding, ja)
func krijg(ding: String, van: Variant) -> void: if not gestopt: await reis.krijg(ding, van)
func geef(ding: String, aan: Variant) -> void: if not gestopt: await reis.geef(ding, aan)
func ruil(was: String, wordt: String) -> void: if not gestopt: reis.ruil(was, wordt)
func zet_bootje(letter: String, lading: String, nr: int, doek := true) -> Bootje: return reis.haven.zet_bootje(letter, lading, nr, doek)
func vaart_binnen(letter: String, nr: int, s := Haven.VAART_S, weg: Array = []) -> Bootje: return await reis.haven.vaart_binnen(letter, nr, s, weg)
func uitladen(b: Variant, naar := "") -> void: await reis.haven.uitladen(b, naar)
func taak(naam: String, plek: String, hoe: Variant, doe: Callable, hints: Array = []) -> Wachten.Taak: return wachten.taak(naam, plek, hoe, doe, hints)
func taken(lijst: Array) -> void: if not gestopt: await wachten.doe(lijst)
func slot(zin := "") -> void: if not gestopt: await Slot.speel(self, zin)
func is_af(naam: String) -> bool: return naam in reis.klaar
func van_voren() -> bool: return gebleven() == ""
# --- v2: geraamte (kern/regie/reis.gd) ---
func springt(id: String, van: Variant, waar: String) -> void: if not gestopt: await reis.springt(id, van, waar)
func samen(stukken: Array) -> void: await reis.samen(stukken)

## Wat er nu klinkt of voorgelezen wordt houdt op, en wat er op het glas ligt gaat weg: het kind loopt uit een losse taak weg.
func _houd_op() -> void:
	_rij += 1
	_tussendoor.clear()
	if bord != null and is_instance_valid(bord): bord.stop_voorlezen()
	Oor.stop()
	_wees_stil()

func _ruim_op() -> void:
	if _boek != null: _boek.weg()
	sluit_vlak()
	sluit_bord()
	weg_met_figuur()
	for k: CanvasItem in _boven.get_children():              # en wat er verder nog lag: meteen uit beeld, en straks echt weg (er kan nog iets aan bewegen)
		if k.has_meta("van_de_plek"): continue               # het touw van een bel, een brood voor het raam: dat hoort bij de plek, en blijft tot het kind daar weg is
		k.hide()
		get_tree().create_timer(1.0).timeout.connect(k.queue_free)
	leg_anders = Callable()
	paneel.luistert = false
	zoom("")
	_leg()

## Het hoofdstukje is uit: bewaren.
func klaar() -> void:
	if gestopt or _stap == "klaar": return
	stap("klaar")
	Staat.uit(nummer)
	Staat.tel("keer_%d" % nummer)
	Staat.gegevens["geteld"]["duur_%d" % nummer] = roundf(_gespeeld)
	Staat.bewaar()

# --- A1: praten en roepen ---
# Het werk staat in regie/praten.gd en regie/roepen.gd; daar staat ook hoe het gaat.
var praten := Praten.new(self)
var roep := Roepen.new(self)

## Zelf een letter herkennen: "goed", "stem" of "hand". `bij` = waar die letter staat, als dat niet de tas is. `ook` = wie het kind in plaats daarvan mag roepen (r.roep.werd).
func roepen(letter: String, bij: Variant = null, ook: Array = []) -> String: return await roep.roepen(letter, bij, ook)
## Een rijtje: de letters van je tas roepen, en op de borden van deze plek worden ze goud. `net_geschreven`: het kind schreef ze net, en mag alleen nog meeroepen.
func wek(letters: Array, net_geschreven := false) -> void: await roep.wek(letters, net_geschreven)
## Al deze letters op de borden van deze plek worden goud, zonder dat iemand roept.
func maak_wakker(letter: String) -> void: await roep.maak_wakker(letter)
# --- v2: spelstukken (kern/regie/tuinwerk.gd) ---
var _tuinwerk := {}
func tuinwerk(deel := "groeien") -> RefCounted:               # pas geladen als een hoofdstukje het nodig heeft; welke delen er zijn staat in tuinwerk.gd
	if not _tuinwerk.has(deel): _tuinwerk[deel] = load("res://kern/regie/tuin_%s.gd" % deel).new(self)
	return _tuinwerk[deel]
func veeg(letter: String, hoe := {}) -> bool: return await tuinwerk("vegen").veeg(letter, hoe)
func ruit_poot() -> void: await tuinwerk("vegen").ruit_poot()
func veeg_vrij() -> void: await tuinwerk("vegen").veeg_vrij()
func zet_planten(hoe := {}) -> void: tuinwerk().zet_planten(hoe)
func groei(nr: String, letter: String, hulp := "hoofd", hoe := {}) -> String: return await tuinwerk().groei(nr, letter, hulp, hoe)
func groei_vrij(nr := "los") -> void: await tuinwerk().groei_vrij(nr)
func ruil_lichtjes(woord: String, anders: String, hoe := {}) -> int: return await tuinwerk("ruilen").ruil_lichtjes(woord, anders, hoe)
func vul_het_gat(woord: String, i: int, hoe := {}) -> String: return await tuinwerk("gat").vul_het_gat(woord, i, hoe)
func wissel_letter(woord: String, i: int) -> void: await tuinwerk("gat").wissel_letter(woord, i)
func stap_in_het_woord(woord: String, hoe := {}) -> bool: return await tuinwerk("instap").stap_in_het_woord(woord, hoe)
func stap_in_het_bord(woord: String, i: int, hoe := {}) -> bool: return await tuinwerk("instap").stap_in_het_bord(woord, i, hoe)
func nat_scherm(s := 4.0) -> void: tuinwerk().nat_scherm(s)
func druipt(wie: String, s := 8.0) -> void: tuinwerk().druipt(wie, s)
# --- einde spelstukken ---
# --- v3: antwoorden, en twee woorden op een bord (kern/regie/tweewoorden.gd) ---
## Iemand vraagt iets, en het kind zegt wat het wil (docs/VERHAAL-3.md, [antwoorden]). Het oor let alleen op of er een stem is, en er wordt niets van bewaard. true = het zei iets. Blijft het
## stil, of is er geen microfoon, dan is het false, en gaat het verhaal net zo goed verder: daar zegt niemand iets van.
const ANTWOORD_S := 6.0
func antwoorden(seconden := ANTWOORD_S) -> bool:
	if gestopt: return false
	if not Oor.kan():
		await _zelf("antwoord")
		return false
	for keer in 3:                                           # tikte het intussen ergens op, dan mag het daarna nog
		var u := await _luister([], seconden, "antwoord")
		if gestopt: return false
		if u["soort"] != "weg": return u["soort"] in ["goed", "stem"]
	return false
func lees_twee(woord: String, nieuw := -1) -> String: return await load("res://kern/regie/tweewoorden.gd").new(self).lees(woord, nieuw)
func kies_letter(woord: String, i: int, hoe := {}) -> String: return await load("res://kern/regie/wijzerwerk.gd").new(self).kies_letter(woord, i, hoe)      # een gat dat de rest meebrengt
# --- v3: anta of anti (kern/regie/jij.gd) ---
var _jij: RefCounted
func _van_jij() -> RefCounted:
	if _jij == null: _jij = load("res://kern/regie/jij.gd").new(self)
	return _jij
func jij(hij := "anta", zij := "anti") -> String: return zij if Staat.jij() == "anti" else hij      # wat je tegen dit kind zegt
func vraag_jij() -> String: return await _van_jij().vraag()
func jij_hupt(naar: String, zin := "") -> void: await _van_jij().hupt(naar, zin)
func jij_bord(ding: String) -> void: await _van_jij().bord(ding)
# --- v3: een bord uit je tas, en een ding dat zijn eigen woord zegt (kern/regie/uitdetas.gd) ---
var _uitdetas: RefCounted
func _uit_de_tas() -> RefCounted:
	if _uitdetas == null: _uitdetas = load("res://kern/regie/uitdetas.gd").new(self)
	return _uitdetas
func bord_uit_de_tas(ding: String, woord: String, standen: Array = []) -> bool: return await _uit_de_tas().eruit(ding, woord, standen)
func bord_in_de_tas() -> void: await _uit_de_tas().erin()
func ding_zegt(ding: String, woord: String) -> void: await _uit_de_tas().zegt(ding, woord)
# --- v3: het boek (kern/regie/boek.gd) ---
var _boek: RefCounted
func boek() -> RefCounted:                                    # pas geladen als een hoofdstukje het nodig heeft
	if _boek == null: _boek = load("res://kern/regie/boek.gd").new(self)
	return _boek
func boek_open(woord: String, hoe := {}) -> bool: return await boek().open(woord, hoe)
func boek_naar(woord: String, hoe := {}) -> bool: return await boek().naar(woord, hoe)
func boek_wek(letters: Array) -> bool: return await boek().wek(letters)
func boek_roep() -> String: return await boek().roep()
func boek_vul() -> bool: return await boek().vul()
func boek_zeg() -> void: await boek().zeg()
func boek_ritselt() -> void: await boek().ritselt()
func boek_vrij(van := "", wappert := false) -> void: await boek().vrij(van, wappert)
func boek_weg(letters := false) -> void: boek().weg(letters)
func boek_letters_landen(eerste := 0) -> void: await boek().landen(eerste)
func krijg_boekje(van: Variant) -> void: await boek().krijg_boekje(van)
func boekje_open(letter := "") -> void: await boek().boekje_open(letter)
func boekje_dicht() -> void: if paneel != null: paneel.boekje_dicht()
func schrijf_in_boekje(letter: String, hulp := "pijlen", erbij: Array = []) -> bool: return await boek().schrijf_in_boekje(letter, hulp, erbij)

## Een tik op je boekje: open, of weer dicht. Vraagt het tekenvlak nu een letter die erin staat, dan gaat het open bij zijn bladzijde.
func _op_boekje() -> void:
	_stil = 0.0
	if paneel.boekje_is_open(): paneel.boekje_dicht()
	else: paneel.boekje_open(str(_wacht["wat"]) if _wacht["soort"] == "schrijf" else "")

## Zo schreef het kind deze letter net, los: zo staat hij straks in zijn boekje. `u` = wat het tekenvlak zei.
func onthoud_handschrift(u: Dictionary) -> void: if Staat.verhaal(nummer) > 2 and u.get("vorm", "") == "los": load(Paneel.BOEKJE_UI).bewaar(str(u["letter"]), u["lijnen"])
func boek_vak(i: int) -> Rect2: return boek().vak(i)
# --- einde boek ---
## Bootjes met een letter op het zeil (`bootjes`): welke mag er komen?
func roep_bootjes(letters: Array) -> String: return await roep.bootjes(letters)

## Een dier groet in het Arabisch. De groeten staan in kern/woorden.json.
func groet(wie: String, welke: String) -> void: await zeg("groet:%s:%s" % [wie, welke])
## Een ding of een dier fluistert een leeswoord in stukjes, en doet dat vanaf nu bij elke tik nog eens.
func fluister(woord: String, wie := "") -> void:
	praten.fluisteraars[wie] = woord
	await zeg("fluister:%s:%s" % [woord, wie])
## Iemand is te zien, maar staat niet als dier op de plek (in een raam, boven een rand): f(ja) beweegt zijn mond. Zonder f houdt dat op.
func laat_praten(wie: String, f := Callable()) -> void:
	if f.is_valid(): praten.monden[wie] = f
	else: praten.monden.erase(wie)

# --- A2: schrijven en borden ---
## Het werk staat in kern/regie/bordwerk.gd. Dat komt er pas bij als een hoofdstukje het nodig heeft.
var _bordwerk: RefCounted
func bordwerk() -> RefCounted:
	if _bordwerk == null: _bordwerk = load("res://kern/regie/bordwerk.gd").new(self)
	return _bordwerk
func schrijf_bord(woord: String, hoe := {}) -> bool: return await bordwerk().schrijf_bord(woord, hoe)
func kies_puntje(woord: String, i: int, hoe: Dictionary) -> int: return await bordwerk().kies_puntje(woord, i, hoe)
func schrijf_een_van(letters: Array, hulp := "hoofd", waar := "lucht", erbij: Array = [], lichtje: Array = [], groot: Array = []) -> String: return await bordwerk().schrijf_een_van(letters, hulp, waar, erbij, lichtje, groot)
func strooi(punten: Array, toren := false, landt := Callable()) -> void: await bordwerk().strooi(punten, toren, landt)
func toon_eigen_bord(naam: String) -> void: bordwerk().toon_eigen(naam)
func eigen_bord(naam: String, waar: String) -> void: bordwerk().hang_eigen_op(naam, waar)
func toeter(letter: String, lang := false, klinker := "streepje", plaats: Array = []) -> void: bordwerk().toeter(letter, lang, klinker, plaats)
func toeter_pfff() -> void: await bordwerk().toeter_pfff()
func toeter_streepje(hulp: String, erbij: Array = []) -> bool: return await bordwerk().toeter_streepje(hulp, erbij)
func toeter_vrij() -> void: await bordwerk().toeter_vrij()
func toeter_weg() -> void: bordwerk().toeter_weg()
func toeter_in_beeld() -> Control: return bordwerk().toeter_in_beeld()

# --- v2: schrijven en borden (kern/regie/bordwerk.gd) ---
func toeter_lang(hulp := "", erbij: Array = []) -> bool: return await bordwerk().toeter_lang(hulp, erbij)
var naambord := Naambord.new(self)      ## een dier dat een letter is, en het bordje met zijn naam
func naamdier(ding: String, woord: String, zin: String) -> void: naambord.dier(ding, woord, zin)
func naambordje(woord: String, ding: String) -> void: await naambord.toon(woord, ding)
func teken_landt(i: int, v: TekenVlak = null) -> void: await bordwerk().tekens().landt(i, v)
func teken_stelt_zich_voor(i: int) -> void: await bordwerk().tekens().teken_stelt_zich_voor(i)
## Een letter op het bord pakt de letter erna; het kind veegt van de een naar de ander (kern/regie/handen.gd).
var _handen: Handen
func handen() -> Handen:
	if _handen == null: _handen = Handen.new(self)
	return _handen
func geeft_hand(i: int, v: TekenVlak = null) -> void: await handen().geeft(i, v)
func zakt_in_het_woord(letter: String, i: int, zin: String) -> void: await handen().zakt_erin(letter, i, zin)
func alif_maakt_lang(i: int) -> void: await bordwerk().tekens().alif_maakt_lang(i)
func zeg_met_licht(zin: String, op: Variant, i: int) -> void: await bordwerk().tekens().zeg_met_licht(zin, op, i)
func toeter_doet_voor(zakt := false) -> void: await bordwerk().tekens().toeter_doet_voor(zakt)
func wek_op(waar: String, nummers: Array) -> void: await bordwerk().wek_op(waar, nummers)
# --- v4: de knikkerbaan (kern/regie/knikkerbaan.gd) ---
var _knikkers: RefCounted
func _baan() -> RefCounted:                                   # pas geladen als een hoofdstukje hem nodig heeft
	if _knikkers == null: _knikkers = load("res://kern/regie/knikkerbaan.gd").new(self)
	return _knikkers
func knikkerbaan(letter: String, hoe := {}) -> bool: return await _baan().baan(letter, hoe)
func knikkerbaan_toon(letter: String) -> bool: return await _baan().toon(letter)
func knikker_rolt() -> bool: return await _baan().rol()
func knikker_nog_eens() -> void: await _baan().nog_eens()
func knikker_vrij() -> void: await _baan().vrij()
func knikkerbaan_weg() -> void: _baan().weg()

# --- v4: een bord met meer uitkomsten, en Stips snuit ---
func kies_puntjes(woord: String, i: int, hoe := {}) -> String: return await load("res://kern/regie/puntwerk.gd").new(self).kies(woord, i, hoe)
var groot: Control                                            # iets anders dat groot in beeld staat: Stips snuit
func snuit(wat: String, hoe := {}) -> void: await load("res://kern/regie/snuit.gd").toon(self, wat, hoe)
func snuit_weg() -> void: if is_instance_valid(groot) and groot.has_method("ga_weg"): groot.ga_weg()

# --- v5: luiden, en de berg die terugpraat (kern/regie/luiden.gd, echo.gd) ---
var _bel: RefCounted
func bel() -> RefCounted:                                     # pas geladen als een hoofdstukje hem nodig heeft
	if _bel == null: _bel = load("res://kern/regie/luiden.gd").new(self)
	return _bel
func zet_bel(hoe := {}) -> void: if not gestopt: bel().zet(hoe)
func luiden(hoe := {}) -> bool: return await bel().speel(hoe)
## Ligt er op dit punt van het scherm iets waar het verhaal nu op wacht? Dan is de tik daarvoor, ook als er een touw of een brood voor hangt.
func verhaal_wil(p: Vector2) -> bool:
	if not op_plek() or not wachten.wacht_nu: return false
	var v: Dictionary = wereld.vlakken()
	return wachten.mogelijk().any(func(w: String) -> bool: return not w in ["ding:touw", "ding:bel"] and v.has(w) and v[w].has_point(p))
func echo(id: String, hoe := {}) -> void: await load("res://kern/regie/echo.gd").zeg(self, id, hoe)
func berg_zegt_na() -> void: await echo(Geluid.laatste_klank)

# --- v5: de bakplaat en het deeg (kern/regie/strooien.gd) ---
var _oven: RefCounted
func oven() -> RefCounted:
	if _oven == null: _oven = load("res://kern/regie/strooien.gd").new(self)
	return _oven
func bakplaat(hoe := {}) -> bool: return await oven().strooien(hoe)
func bakplaat_vrij() -> void: await oven().vrij()
func bak(letter: String, hulp := "pijlen", hoe := {}) -> String: return await oven().bak(letter, hulp, hoe)
func bak_vrij() -> void: await oven().bak_vrij()
func zet_broden() -> void: if not gestopt: oven().zet_broden()
func bakken(hoe := {}) -> bool: return await _zee_("bakken").speel(hoe)      # de winkel van de bakker: letterbroden, klanten en een oven (kern/regie/bakken.gd)
func bakken_vrij() -> void: await _zee_("bakken").vrij()

# --- v5: kleine stukken met borden, en voor wie iets is (kern/regie/bordjes5.gd) ---
func veeg_streepje_weg(woord: String, wordt: String, hoe := {}) -> bool: return await load("res://kern/regie/bordjes5.gd").new(self).veeg_weg(woord, wordt, hoe)
func woord_groeit(woord: String, wordt: String, hoe := {}) -> bool: return await load("res://kern/regie/bordjes5.gd").new(self).groeit(woord, wordt, hoe)
func halve_borden(woord: String, hoe := {}) -> bool: return await load("res://kern/regie/bordjes5.gd").new(self).halve(woord, hoe)
func voor_wie(keus: Dictionary, hoe := {}) -> String: return await load("res://kern/regie/bordjes5.gd").new(self).voor_wie(keus, hoe)

# --- v6: de sleep achter de walvis, de schelpen, en de straal van de fontein (kern/regie/sleep.gd, schelpen.gd, straal.gd) ---
var _zeespel := {}
func _zee_(wat: String) -> RefCounted:                        # pas geladen als een hoofdstukje hem nodig heeft
	if not _zeespel.has(wat): _zeespel[wat] = load("res://kern/regie/%s.gd" % wat).new(self)
	return _zeespel[wat]
func sleep(hoe := {}) -> bool: return await _zee_("sleep").speel(hoe)
func sleep_vrij() -> void: await _zee_("sleep").vrij()
func sleep_weg() -> void: _zee_("sleep").weg()
func schelpen(hoe := {}) -> bool: return await _zee_("schelpen").speel(hoe)
func schelpen_vrij() -> void: await _zee_("schelpen").vrij()
func schelpen_weg() -> void: _zee_("schelpen").weg()
func straal(hoe := {}) -> bool: return await _zee_("straal").speel(hoe)
func lichtje_los(woord: String, i: int, hoe := {}) -> bool: return await _zee_("lichtjelos").speel(woord, i, hoe)
func zet_straal(hoe := {}) -> void: if not gestopt: _zee_("straal").zet(hoe)
func straal_weg() -> void: if _zeespel.has("straal"): _zeespel["straal"].weg()

# --- v7: het lampje, druppels vangen, en het trapgat dat terugpraat (kern/regie/lampje.gd, druppels.gd, trapgat.gd); de kleine stukken staan in torenwerk.gd ---
func lampje(hoe := {}) -> bool: return await _zee_("lampje").speel(hoe)
func lampje_vrij(groot_ := false) -> void: await _zee_("lampje").vrij(groot_)
func lampje_weg() -> void: _zee_("lampje").weg()
func ruitje_aan(letter: String) -> void: await _zee_("lampje").ruitje(letter)
func druppels(hoe := {}) -> bool: return await _zee_("druppels").speel(hoe)
func druppels_vrij(waar := "trap") -> void: await _zee_("druppels").vrij(waar)
func druppels_weg() -> void: _zee_("druppels").weg()
func trapgat(letter: String, hoe := {}) -> bool: return await _zee_("trapgat").terug(letter, hoe)
func trapgat_zegt(zin: String) -> bool: return await _zee_("trapgat").zin(zin)
func trapgat_vrij() -> void: await _zee_("trapgat").vrij()
func trapgat_weg() -> void: _zee_("trapgat").weg()
func snuiten(letter: String, hoe := {}) -> bool: return await _zee_("tweesnuiten").speel(letter, hoe)
func snuiten_weg() -> void: _zee_("tweesnuiten").weg()
func eigen_naam(hoe := {}) -> bool: return await _zee_("eigennaam").speel(hoe)
func eigen_naam_vrij(kleur := "") -> void: await _zee_("eigennaam").vrij(kleur)
func zet_eigen_naam(waar: String) -> void: if not gestopt: _zee_("eigennaam").hang_op(waar)
func schrijf_donker(letter: String, hulp := "gleuf", zinnen: Array = [], er_komt_niets := Callable(), lichtje: Array = []) -> Dictionary: return await _zee_("torenwerk").schrijf_donker(letter, hulp, zinnen, er_komt_niets, lichtje)
func donker_getikt(s: float) -> String: return await _zee_("torenwerk").donker_getikt(s)
func over_zee(letter: String, naar: Array = []) -> void: await _zee_("torenwerk").over_zee(letter, naar)
func glas_vrij() -> void: await _zee_("torenwerk").glas_vrij()
func mand_voorbij(raam: Variant, hoe := {}) -> void: await _zee_("torenwerk").mand_voorbij(raam, hoe)
func roetsj(wie: Array, hoe := {}) -> void: await _zee_("torenwerk").roetsj(wie, hoe)
