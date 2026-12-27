# SPDX-License-Identifier: GPL-3.0-or-later
class_name Boek
extends RefCounted
## Het grote boek van verhaal 3 (docs/VERHAAL-3.md, "Zo gaat het boek"): een bladzijde tegelijk, met een bord, en een tekening van licht erboven. Een bladzijde slaapt tot al haar
## letters wakker zijn; dan zegt het boek het woord. De regie geeft het door; hoe je het aanroept staat in docs/BOUW.md. Hoe het eruitziet: ui/grootboek.gd en ui/boekblad.gd.
##   await r.boek_open("noer", {"slaapt": true})
##   await r.boek_wek(["noen", "waaw", "raa"])
##   r.grapjes["boek"] = r.boek_vrij
## Elke functie houdt meteen op als het verhaal gestopt is.

const ZONDER_NAAM: Array[String] = ["asad"]      ## bij wie het boek het kleine woord bovenaan niet zegt
const EEN_TEL_S := 0.75                ## s: tussen het kleine woord en het bord. Aan elkaar hoort er in het Arabisch nog iets tussen
const UITGESPEELD_S := 20.0            ## s: zo lang niets, en het boek gaat weer dicht
const STIP_X := [0.36, 0.94]           ## tussen deze delen van de bladzijde loopt Stip: links zit het hoekje

var r: Regie
var ui: GrootBoek                      ## null = het boek is dicht
var _bord: Bord                        ## het bord van de bladzijde die open ligt
var _stip: Stipje
var _plek_op := Vector2i.ZERO          ## op deze maat van het scherm ligt het nu
var _hier := 0                         ## op deze plek ging het open
var _speelt := false                   ## het kind bladert
var _wachtte := false
var _waar := ""                        ## hier was het de vorige keer
var _niets_s := 0.0
var _klein := false                    ## het staat klein boven het tekenvlak

func _init(regie: Regie) -> void: r = regie

# ------------------------------------------------------------------ open en dicht

func is_open() -> bool: return is_instance_valid(ui) and not ui.is_queued_for_deletion() and ui.is_inside_tree() and ui.mouse_filter == Control.MOUSE_FILTER_STOP

func open(woord: String, hoe := {}) -> bool:
	if _speelt: weg()                                        # het kind bladerde: nu heeft het verhaal het boek nodig
	if is_open() and ui.blad() != null: return await naar(woord, hoe)
	return await _gaat_open(woord, hoe)

func _gaat_open(woord: String, hoe: Dictionary) -> bool:
	if r.gestopt or not r.op_plek(): return false
	if is_open(): weg()
	r.sluit_vlak()
	r.sluit_bord()
	_klein = false
	ui = GrootBoek.new()
	ui.z_index = -20                                         # boven de dingen van de plek, en onder de grote letter van je tas
	_hier = r.wereld.get_instance_id()
	var dit := ui
	r._boven.add_child(ui)
	r._boven.move_child(ui, 0)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.leg_anders = _leg
	r.roep.waar_groot = _in_de_lijst
	r.roep.ook_wakker = _letter_wakker
	_leg()
	var m: Node2D = r.wereld.dier("maatje")
	if m != null: m.visible = false
	var ding := str(hoe.get("van", ""))
	ui.komt(r.wereld.ding_vlak(ding).get_center() if ding != "" else Vector2.INF)
	r.hoor("boek_open")
	await r.get_tree().process_frame                         # de kaft en de bladzijde samen in een beeld is voor een trage telefoon te veel
	if not _nog_open() or ui != dit: return false
	ui.toon(inhoud(woord, hoe))
	_stip = Stipje.maak(Stipje.nu(), 3)
	_stip.hide()
	ui.add_child(_stip)
	_neem_het_bord()
	await r.pauze(0.45)
	return _nog_open() and ui == dit

## Is het er na het wachten nog, en is het verhaal er nog?
func _nog_open() -> bool: return not r.gestopt and is_open()

## `letters` = zij blijven in de lucht hangen waar ze op de bladzijde stonden, tot landen(): van het papier springen ze op een ander bord.
func weg(letters := false) -> void:
	_speelt = false
	if letters: _hang_los()
	if r.leg_anders == _leg: r.leg_anders = Callable()
	r.roep.waar_groot = Callable()
	r.roep.ook_wakker = Callable()
	var was := ui
	var b := _bord
	ui = null
	_bord = null
	if is_instance_valid(r.bord) and r.bord == b:
		b.stop_voorlezen()
		r.bord = null
		r._bord_praat = false
	if is_instance_valid(r.stip) and r.stip == _stip: r.stip = null
	_stip = null
	if is_instance_valid(was) and not was.is_queued_for_deletion():
		was.gaat()
		r.hoor("blad", -6.0)
	var m: Node2D = r.wereld.dier("maatje") if is_instance_valid(r.wereld) else null
	if m != null and r.bord == null: m.visible = true
	if r.op_plek(): r._leg()

## De bladzijde slaat om. Ligt er al hetzelfde, dan verandert alleen hoe het erbij staat.
func naar(woord: String, hoe := {}) -> bool:
	if _speelt or not is_open() or ui.blad() == null: return await open(woord, hoe)
	_laat_het_bord_los()
	var dit := ui
	await ui.sla_om(inhoud(woord, hoe), -1 if hoe.get("terug", false) else 1)
	if not _nog_open() or ui != dit: return false
	_neem_het_bord()
	return true

## Wat er op een bladzijde staat, voor ui/boekblad.gd.
func inhoud(woord: String, hoe := {}) -> Dictionary:
	var uit := {"woord": woord, "kop_stand": "goud" if Staat.keer_gelezen(BoekBlad.KOP) > 0 else "dof"}
	var n: int = Woorden.woord(woord).get("letters", []).size()
	if hoe.get("leeg", false): uit["woord"] = ""
	elif hoe.has("standen"): uit["standen"] = hoe["standen"]
	elif hoe.get("slaapt", false) or hoe.has("gloeit"): uit["standen"] = range(n).map(func(_i: int) -> String: return "dof")
	if Staat.LEEST.keys().any(func(nr: int) -> bool: return nr > Staat.nu and Staat.nu > 0 and woord in Staat.LEEST[nr]): uit["later"] = true      # het woord van het briefje, in hoofdstukje 14: dat leest het kind pas in verhaal 7
	for k: String in ["plaatje", "gloeit", "kop", "kop_stand"]: if hoe.has(k): uit[k] = hoe[k]
	uit["straks"] = woord                                    # voor een lege bladzijde: wie hier komt te staan
	return uit

## Zolang het boek open is zijn het bord en Stip van de regie die van deze bladzijde: zo werken r.lees en r.zeg_woord gewoon.
func _neem_het_bord() -> void:
	_bord = ui.blad().bord
	r.bord = _bord
	r._klein = false
	r.stip = _stip if _bord != null else null
	_stip.visible = _bord != null and not ui.blad().krap
	_leg_stip()
	if _bord == null: return
	_bord.praat.connect(func(ja: bool) -> void:
		r._bord_praat = ja
		if ja: Oor.stop())
	_bord.zegt.connect(func(latijn: String) -> void:
		if latijn == "": return
		r.praten.kop_van_stip()
		r.paneel.zeg_klank(latijn))
	_bord.wijst.connect(func(x: float) -> void: if is_instance_valid(_stip): _stip.hup_naar(_op_de_strook(x)))

func _laat_het_bord_los() -> void:
	if is_instance_valid(_bord): _bord.stop_voorlezen()
	if is_instance_valid(r.bord) and r.bord == _bord: r.bord = null
	r._bord_praat = false
	_bord = null

# ------------------------------------------------------------------ waar het ligt

## Zo groot als het kan, tussen de bovenrand en de balk. Schrijft het kind een letter van de bladzijde in de lucht, dan schuift het boek omhoog, met alleen het bord: dat moet het kunnen
## blijven lezen (net als bij de toeter).
func _leg() -> void:
	r.wereld.zet_vrij(r.paneel.position.y)
	if not is_open(): return
	var v: Rect2 = r.wereld.veilig()
	ui.balk = r.paneel.position.y
	var onder: float = r.paneel.position.y - 5.0
	var eronder: bool = r.roep.in_de_lucht() and r.roep._groot == "" or _klein
	if eronder: onder = r.roep.lucht_vak().position.y - 4.0 if not _klein else r._vlak_top() - 4.0
	var hoog := onder - v.position.y - 4.0
	var breed := minf(v.size.x - 10.0, clampf(hoog * 0.92, 344.0, 520.0))
	ui.schaal = minf(1.0, hoog / 200.0) if eronder else 1.0
	if eronder: hoog = clampf(hoog, 200.0, 270.0)            # zo laag staat alleen het bord erop, en hoger wordt dat toch niet. Is er nog minder plaats, dan wordt het hele boek kleiner
	ui.leg(Rect2(v.get_center().x - breed * 0.5, v.position.y + 4.0, breed, hoog))
	if is_instance_valid(_stip): _stip.visible = _bord != null and ui.blad() != null and not ui.blad().krap
	_leg_stip()
	if r.vlak != null and is_instance_valid(r.vlak): r._leg_vlak()
	if _plek_op != Vector2i(r.wereld.size):                  # het toestel draaide: de grote letter gaat mee
		_plek_op = Vector2i(r.wereld.size)
		r.roep.leg()

## Het kind schrijft op het tekenvlak wat er op deze bladzijde hoort (`r.lees`, als het stil blijft): het boek staat zolang klein erboven.
func bord_klein(ja: bool) -> void:
	_klein = ja
	_leg()
	await r.pauze(0.1)

func _leg_stip() -> void:
	if not is_open() or not is_instance_valid(_stip) or ui.blad() == null: return
	_stip.position = Vector2(clampf(_stip.position.x, _rand(0), _rand(1)) if _stip.position.x > 0.0 else _rand(1), ui._vak.position.y + ui.blad().strook())

func _rand(kant: int) -> float: return ui._vak.position.x + ui._vak.size.x * STIP_X[kant]
func _op_de_strook(x: float) -> float: return clampf(x, _rand(0), _rand(1)) if is_open() else x

## De grote letter van je tas staat in de lege lijst.
func _in_de_lijst(f: LetterFiguur) -> Vector2:
	var om := f.ruimte()
	var v: Rect2 = r.wereld.veilig()
	if not is_open() or ui.blad() == null or ui.blad().krap: return v.get_center()
	var l := ui.blad().lijst()
	var hier := ui._vak.position + l.get_center() - Vector2(0.0, om.get_center().y)
	hier.y = maxf(hier.y, v.position.y + 4.0 - om.position.y)
	f.vrij_boven = maxf(0.0, hier.y + om.position.y - v.position.y - 2.0)
	return hier

## Waar letter i op de bladzijde staat, op het scherm.
func vak(i: int) -> Rect2: return _bord.vak(i) if is_instance_valid(_bord) else Rect2()

var _los: Array = []                   ## de letters die van het papier kwamen

func _hang_los() -> void:
	for s: Variant in _los: if is_instance_valid(s): s.queue_free()
	_los = []
	if not _nog_open() or not is_instance_valid(_bord): return
	for l: Dictionary in Woorden.woord(_bord.woord)["letters"]:
		var s := Sprite2D.new()
		var hier := _bord.vak(_los.size())
		s.texture = TekenVlak.plaat("%s_los" % l["wie"], 44.0)
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.scale = Vector2.ONE * PixelVak.PX
		s.position = hier.get_center()
		r._boven.add_child(s)
		_los.append(s)

## Ze landen op het bord dat er nu hangt, een voor een, vanaf letter `eerste`: het tweede woord van jouw eigen bord.
func landen(eerste := 0) -> void:
	for i in _los.size():
		var s: Variant = _los[i]
		if r.gestopt or not is_instance_valid(r.bord): break
		if is_instance_valid(s):
			r._boven.move_child(s, -1)
			r.hoor("zwiep", -6.0)
			if not Hoofd.rust: await _vliegt(s, s.global_position, r.bord.vak(eerste + i).get_center(), 0.42)
			if is_instance_valid(s): s.queue_free()
		if r.gestopt or not is_instance_valid(r.bord): break
		r.bord.zet_letter(eerste + i, "goud")
		r.hoor("letter_" + str(Woorden.woord(r.bord.woord)["letters"][eerste + i]["wie"]))
	for s: Variant in _los: if is_instance_valid(s): s.queue_free()
	_los = []

# ------------------------------------------------------------------ wakker worden

## Een rijtje roepen: `r.wek`, met de bladzijde erbij.
func wek(letters: Array) -> bool:
	if r.gestopt or not is_open(): return false
	await r.wek(letters)
	if not _nog_open(): return false
	return await _wordt_wakker()

## Deze letter werd geroepen: op de bladzijde wordt hij goud, overal waar hij staat.
func _letter_wakker(letter: String) -> void:
	if not is_instance_valid(_bord): return
	var ls: Array = Woorden.woord(_bord.woord)["letters"]
	for i in ls.size(): if ls[i]["wie"] == letter and _bord.letter_stand(i) == "dof":
		_bord.zet_letter(i, "goud")
		if ui.blad().gloei == i: ui.blad().gloei = -1
		r.hoor("letter_" + letter)
		await r.pauze(0.17)
		if not is_instance_valid(_bord): return

## De letter die gloeit: het kind leest hem op de bladzijde zelf, en roept hem.
func roep() -> String:
	if r.gestopt or not is_open() or not is_instance_valid(_bord) or ui.blad().gloei < 0: return ""
	var i := ui.blad().gloei
	var letter := str(Woorden.woord(_bord.woord)["letters"][i]["wie"])
	var plek := Letterplek.new()
	plek.boek = self
	plek.i = i
	ui.add_child(plek)
	var hoe: String = await r.roepen(letter, plek)
	if is_instance_valid(plek): plek.queue_free()
	if not _nog_open(): return ""
	r._leg()
	await alles_goud(letter)
	return hoe if await _wordt_wakker() else ""

## Precies over de letter die gloeit, waar het boek ook ligt: daarheen springt wat het kind in de lucht schreef.
class Letterplek extends Control:
	var boek: Boek
	var i := 0
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _ready() -> void: _leg()
	func _process(_d: float) -> void: _leg()
	func _leg() -> void:
		var v := boek.vak(i)
		if not v.has_area(): return
		global_position = v.position
		size = v.size
	func hup() -> void: if is_instance_valid(boek._bord): boek._bord.hup(i)

## Het hele woord in een keer: `eerst` begint, en de rest springt mee.
func alles_goud(eerst := "") -> void:
	if not is_instance_valid(_bord): return
	ui.blad().gloei = -1
	var ls: Array = Woorden.woord(_bord.woord)["letters"]
	for i in ls.size(): _bord.zet_letter(i, "goud")
	if eerst != "": r.hoor("letter_" + eerst)
	r.hoor("glinster")
	await r.pauze(0.5)

## Slaapt er niemand meer, dan zegt het boek het woord, en komt de tekening uit het papier. Daarna is het een bladzijde die blijft.
func _wordt_wakker() -> bool:
	if not _nog_open(): return false
	var b := ui.blad()
	if b == null or not b.wakker(): return true
	Staat.las_woord(b.bord.woord)
	b.licht()
	r.hoor("tinkel")
	await zeg()
	return _nog_open()

## Een lege bladzijde: de letters springen er een voor een op, van boven.
func vul() -> bool:
	if r.gestopt or not is_open() or ui.blad() == null: return false
	var g: Dictionary = ui.blad().inhoud
	var woord := str(g.get("straks", ""))
	if ui.blad().bord == null:                               # er lag nog niets: nu komt het bord erop
		if Woorden.woord(woord).is_empty(): return false
		var weg_: Array = Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "weg")
		ui.toon(g.merged({"woord": woord, "standen": weg_}, true))
		_neem_het_bord()
		r.hoor("plop")
		await r.pauze(0.35)
	if not _nog_open(): return false
	var ls: Array = Woorden.woord(_bord.woord)["letters"]
	for i in ls.size():
		if _bord.letter_stand(i) == "goud": continue
		_bord.zet_letter(i, "goud")
		r.hoor("letter_" + str(ls[i]["wie"]))
		r.hoor("plop", -6.0)
		await r.pauze(0.34)
		if not _nog_open() or not is_instance_valid(_bord): return false
	await r.pauze(0.25)
	return await _wordt_wakker() if _nog_open() else false

# ------------------------------------------------------------------ voorlezen

## Eerst het kleine woord bovenaan, als dat wakker is, en dan het bord.
func zeg() -> void:
	if not is_open() or ui.blad() == null: return
	var b := ui.blad()
	if b.kop != "" and b.kop_stand == "goud" and not str(b.inhoud.get("woord", "")) in ZONDER_NAAM:
		_kop_licht_op(b, true)
		await r.klank("woord_" + b.kop)
		if is_instance_valid(b): _kop_licht_op(b, false)
		await r.pauze(EEN_TEL_S)
	if _nog_open() and is_instance_valid(b) and is_instance_valid(b.bord) and b.wakker(): await r.zeg_woord()

func _kop_licht_op(b: BoekBlad, ja: bool) -> void:
	if Hoofd.rust: b.kop_aan = 0.0
	else: b.create_tween().tween_property(b, "kop_aan", 1.0 if ja else 0.0, 0.15)

## Een paar van de laatste bladzijden vliegen voorbij, en dan ligt het weer open waar het was.
func ritselt() -> void:
	if r.gestopt or not is_open() or ui.blad() == null: return
	var hier: Dictionary = ui.blad().inhoud.duplicate()
	if ui.blad().bord != null: hier["standen"] = ui.blad().bord.stand()["standen"]
	if Hoofd.rust: return
	_laat_het_bord_los()
	_stip.hide()
	for w: String in bladzijden().filter(func(w: String) -> bool: return w != hier["woord"]).slice(-4):
		await ui.sla_om(inhoud(w), 1, 0.2)
		if not _nog_open(): return
	await ui.sla_om(hier, 1, 0.34)
	if _nog_open(): _neem_het_bord()

# ------------------------------------------------------------------ bladeren

## Elk woord dat het kind ooit las, in de volgorde waarin het dat deed. Wat er in deze uitgave geen bord meer is valt weg, net als het kleine woord dat al boven elke bladzijde staat.
static func bladzijden() -> Array: return Staat.woorden().filter(func(w: String) -> bool: return Woorden.woord(w).get("leesbaar", false) and w != BoekBlad.KOP)

## Het kind bladert, zo lang het wil. Het verhaal houdt dat niet op, en andersom ook niet. `wappert`: er ligt iemand op te snurken.
func vrij(van := "", wappert := false) -> void:
	if r.gestopt or _speelt or r.les() or r._wacht["soort"] in ["roep", "zelf", "schrijf"] or not r.op_plek(): return
	var alle := bladzijden()
	for ding: String in r._zei_bij.keys(): if r.grapjes.get(ding) is Callable and (r.grapjes[ding] as Callable).get_object() == r: r._zei_bij.erase(ding)      # het mag meteen nog eens
	if alle.is_empty(): return r.tussendoor(["die_slapen_nog"])
	_speelt = true
	_wachtte = r.wachten.wacht_nu
	_niets_s = 0.0
	if not _wachtte: r._zet_wacht("tik", "toeter_klaar")     # niemand wacht: dan lijkt het voor de proefspeler alsof er niets meer gebeurt
	if not _waar in alle: _waar = alle[0]
	if not await _gaat_open(_waar, {"van": van}):
		_speelt = false
		if not _wachtte and not r.gestopt and r._wacht["wat"] == "toeter_klaar": r._zet_wacht("")
		return
	var dit := [ui]                                          # in een rij: is het boek weg, dan houdt het wachten op
	ui.vraag = func(kant: int) -> Dictionary:
		var i: int = bladzijden().find(_waar) + kant
		return inhoud(bladzijden()[i]) if i >= 0 and i < bladzijden().size() else {}
	ui.vrij = true
	ui.wappert = wappert
	ui.omgeslagen.connect(_omgeslagen)
	ui.slaapt_nog.connect(func(kant: int) -> void:
		_niets_s = 0.0
		if kant < 0: return
		r.hoor("brom", -6.0)
		r.tussendoor(["die_slapen_nog"]))
	ui.getikt.connect(func(waar: String) -> void:
		_niets_s = 0.0
		if waar == "klaar": _speelt = false
		elif r._spreekt == "" and not r._bord_praat: zeg())
	ui.leg_klaar(ui.vraag.call(1))
	await r.tot(func() -> bool:
		if not is_instance_valid(dit[0]) or ui != dit[0] or not _bladert_nog(): return true
		r._stil = 0.0                                        # zolang het bladert komen er geen hints van het verhaal
		if ui.slaat_om() and r._bord_praat and is_instance_valid(_bord): _bord.stop_voorlezen()
		_niets_s = 0.0 if r._spreekt != "" or r._bord_praat or ui._pen >= 0 or Hoofd.nu.blad() != null else _niets_s + minf(r.get_process_delta_time(), 0.5)
		return _niets_s > UITGESPEELD_S)
	if not _wachtte and not r.gestopt and r._wacht["wat"] == "toeter_klaar": r._zet_wacht("")
	if is_instance_valid(dit[0]) and ui == dit[0]: weg()     # pakte het verhaal het boek intussen zelf, dan blijft dat open

func _omgeslagen(kant: int) -> void:
	_niets_s = 0.0
	var i := bladzijden().find(_waar) + kant
	if i >= 0 and i < bladzijden().size(): _waar = bladzijden()[i]
	if not is_open(): return
	_laat_het_bord_los()
	_neem_het_bord()
	ui.leg_klaar(ui.vraag.call(kant))

func _bladert_nog() -> bool:
	if not _speelt or r.gestopt or not is_open() or not is_instance_valid(r.wereld) or r.wereld.get_instance_id() != _hier: return false
	return not _wachtte or r.wachten.wacht_nu and r.wachten._raak == null and r.wachten._door == ""

# ------------------------------------------------------------------ je boekje (ui/boekje.gd)

const HUPT_S := 0.42                   ## s: zo lang springt een letter van je tas in het boekje

## Hij geeft het: het vliegt naar je tas en blijft er even boven hangen, en de letters huppen er een voor een in. Klap, dicht.
func krijg_boekje(van: Variant) -> void:
	if not r.op_plek() or Paneel.heeft_boekje(): return
	var p: Paneel = r.paneel
	if not Hoofd.rust:
		var b := Boekje.Los.new()
		p.add_child(b)
		var rij: Rect2 = p._rij.get_global_rect()
		var doel := Vector2(r.wereld.size.x * 0.5, rij.position.y + p._rij_op * (2.0 if p.lang() else 1.0) - 8.0)
		await _vliegt(b, r.reis._op_scherm(van), doel, 0.65)
		if r.gestopt or not is_instance_valid(b): return
		r.hoor("boekje_open")
		b.open = true
		await r.pauze(0.35)
		var over := [0]
		for l: String in Paneel._op_de_tas():
			if r.gestopt or not is_instance_valid(b): return
			over[0] += 1
			_hupt_erin(l, b, over)
			await r.pauze(0.24)
		await r.tot(func() -> bool: return over[0] <= 0, 3.0)
		if r.gestopt or not is_instance_valid(b): return
		b.open = false
		r.hoor("boekje_dicht")
		await r.pauze(0.3)
		if r.gestopt or not is_instance_valid(b): return
		await _vliegt(b, b.global_position, rij.position + Vector2(Paneel.VAK * 0.5, p._rij_op + Paneel.VAK * 0.5), 0.3)
		if is_instance_valid(b): b.queue_free()
		if r.gestopt: return
	Staat.pak(Paneel.BOEKJE)
	p.leg()
	r._leg()
	p.hup("tas/" + Paneel.BOEKJE)
	r.hoor("tas_in")

func _hupt_erin(l: String, b: Node2D, over: Array) -> void:
	var k := r.paneel.vakje("speld/" + l)
	if k != null:
		var s := Sprite2D.new()
		s.texture = TekenVlak.plaat(l + "_los", 17.0)
		s.scale = Vector2.ONE * PixelVak.PX
		s.z_index = 51
		r.paneel.add_child(s)
		k.modulate.a = 0.0
		await _vliegt(s, k.get_global_rect().get_center(), b.global_position, HUPT_S)
		if is_instance_valid(s): s.queue_free()
	if is_instance_valid(b): b.hop()
	r.hoor("letter_" + l)
	over[0] -= 1

func _vliegt(s: Node2D, van: Vector2, daar: Vector2, duur: float) -> void:
	var hoog := Vector2((van.x + daar.x) * 0.5, minf(van.y, daar.y) - 46.0)
	s.global_position = van
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void: s.global_position = van.lerp(hoog, d).lerp(hoog.lerp(daar, d), d), 0.0, 1.0, duur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await r.tot(func() -> bool: return not t.is_running(), duur + 0.5)

func boekje_open(letter := "") -> void:
	if r.gestopt or r.paneel == null or not Paneel.heeft_boekje(): return
	r.paneel.boekje_open(letter)
	await r.pauze(0.3)

## "Nu in je boekje. Dat is van jou." De letter is al thuis; zijn plekje in het boekje is nog leeg, en het kind schrijft hem op papier. false = gestopt.
func schrijf_in_boekje(letter: String, hulp := "pijlen", zinnen: Array = []) -> bool:
	if r.gestopt or not Paneel.heeft_boekje(): return false
	Staat.thuis(letter)
	r.paneel.leg()
	r.paneel.boekje_open(letter)
	r.paneel._boekje.leeg = letter
	r.paneel._boekje._doek.queue_redraw()
	await r.pauze(0.4)
	if r.gestopt: return false
	var b: Bordwerk = r.bordwerk()
	var v: TekenVlak = b._maak_vlak("papier")
	v.kwast = Boekje.INKT                                    # met inkt, want op licht papier zie je geen licht; en zo blijft staan wat het kind schreef
	r._leg_vlak()
	v.vraag(letter, "los", hulp)
	b._gevraagd = zinnen
	r._kom_op(v)
	r.zeg(zinnen)
	var u: Dictionary = await b._tot_klaar(v, letter, func() -> void: r.klank("naam_" + letter))
	if u.is_empty() or r.gestopt: return false
	Staat.schreef(letter, str(u["hulp"]))
	r.hoor("letter_" + letter)
	if r.paneel.boekje_is_open(): r.paneel._boekje.naar(letter)
	var cel: Control = r.paneel._boekje.cel(letter) if r.paneel.boekje_is_open() else null
	if cel != null and is_instance_valid(v) and not Hoofd.rust: await _naar_zijn_plekje(letter, v.letter_vak(), cel)
	if r.gestopt: return false
	r.sluit_vlak()
	if r.paneel.boekje_is_open():
		r.paneel._boekje.leeg = ""
		r.paneel._boekje.hup(letter)
	r.hoor("ster")
	await r.pauze(0.6)
	return not r.gestopt

## De letter krimpt, van het papier tot op zijn plekje.
func _naar_zijn_plekje(letter: String, van: Rect2, cel: Control) -> void:
	const KEER := 6
	var s := Sprite2D.new()
	s.texture = Boekje.plaat(letter, KEER)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.z_index = 50
	s.scale = Vector2.ONE * van.size.y / s.texture.get_height()
	r._boven.add_child(s)
	r.sluit_vlak()
	r.hoor("zwiep")
	s.create_tween().tween_property(s, "scale", Vector2.ONE * PixelVak.PX / KEER, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await _vliegt(s, van.get_center(), cel.get_global_rect().get_center(), 0.6)
	if is_instance_valid(s): s.queue_free()

# ------------------------------------------------------------------ vast klaarzetten

## Voor `vooruit()` van een hoofdstukje: de letters van deze woorden, op de maat waarin ze straks op de bladzijde staan.
static func vooruit(woorden: Array) -> Array[Callable]:
	var uit: Array[Callable] = []
	for w: String in woorden:
		for stand: String in ["dof", "goud"]: uit.append(func(bij: Control) -> void:
			var g := GrootBoek.new()
			g.size = bij.size
			bij.add_child(g)
			var hoog: float = Regie.maten(bij.size)["vlak"].end.y - Hoofd.randen[1] - 3.0
			g.leg(Rect2(5.0, Hoofd.randen[1] + 4.0, minf(bij.size.x - 10.0, clampf(hoog * 0.92, 344.0, 520.0)), hoog))
			g.toon({"woord": w, "standen": Woorden.woord(w)["letters"].map(func(_l: Dictionary) -> String: return stand)}))
	return uit
