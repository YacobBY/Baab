# SPDX-License-Identifier: GPL-3.0-or-later
class_name Luiden
extends RefCounted
## Luiden (docs/VERHAAL-5.md, "Zo gaat luiden"): kort trekken aan het touw zegt "dja!", blijven trekken zegt "djaaa!", en de berg luidt het na. Zo hoort een kind kort en lang.
##   r.zet_bel()                    in de functie van de plek: de bel hangt er, en het kind mag trekken zo vaak en zo lang het wil. Niemand hoeft er iets voor aan te zetten
##   r.zet_bel({"wakker": true})    ... en alle luiken in de stad zijn al open
##   r.zet_bel({"bij": func(lang, nr, wie)})      iets van de plek beweegt mee: een lantaarntje dat wipt. nr = de hoeveelste, wie = "kind", "stip" of "berg"
##   await r.luiden({"zinnen": ["trek_kort_en_dan_lang"]}) -> bool        in het verhaal: tot het kind drie keer luidde. Trekt het niet, dan doet Stip het een keer, en begint de berg. false = gestopt
## Wat er in de plek staat zegt "luiden" in <plek>.json: {"bellen": [{"top", "hoog", "touw", "letter"}], "duiven", "berg", "luiken", "straten"}.
## Het luiden zelf staat in ui/luidspel.gd. Een letter uit het boekje of van de tas: naar de bel slepen, of aantikken terwijl het kind net luidde, en de bel zegt voortaan die.

const TREK_NA := 10.0                  ## s: trekt het kind niet, dan doet Stip het
const ECHO_DB := -9.0

var r: Regie
var spel: LuidSpel
var greep: Greep
var _mijn := ""                        ## wat de bel nu zegt: dat mag de volgende klank afbreken
var _keer := 0
var _door := ""                        ## "stip" als die trok

func _init(regie: Regie) -> void:
	r = regie
	r.tree_exiting.connect(weg)                              # het verhaal is weg en de plek hangt er nog: dan luidt er niets meer

func hangt() -> bool: return is_instance_valid(r) and is_instance_valid(spel) and spel.is_inside_tree() and not spel.is_queued_for_deletion() and r.op_plek() and r.wereld.is_ancestor_of(spel)

func zet(hoe := {}) -> void:
	if not r.op_plek() or not r.kade.has("luiden"): return
	weg()
	spel = LuidSpel.van(r.kade["luiden"])
	spel.z_index = int(r.kade["luiden"].get("laag", _laag()))
	r.wereld.toneel().add_child(spel)
	for i in spel.bellen.size(): spel.bellen[i]["letter"] = str(_letters().get(str(i), spel.bellen[i]["letter"]))
	if hoe.get("wakker", false): spel.alles_aan()
	spel.klinkt.connect(_klinkt)
	if hoe.has("bij"):
		var telt := [-1]
		spel.klinkt.connect(func(_bel: int, lang: bool, wie: String) -> void:
			telt[0] += 1
			if r.op_plek(): hoe["bij"].call(lang, telt[0], wie))
	spel.pakt.connect(func() -> void: r._stil = 0.0)
	spel.mag_echo = func() -> bool: return not r.gestopt and r._spreekt == "" and not r._bord_praat and not r.les()
	greep = Greep.new()
	greep.l = self
	greep.set_meta("van_de_plek", true)
	r._boven.add_child(greep)
	r._boven.move_child(greep, 0)
	greep.leg()

func weg() -> void:
	for n: Variant in [spel, greep]: if is_instance_valid(n): n.queue_free()
	spel = null
	greep = null

## Achter wie ervoor staat, en voor de rest van de plek.
func _laag() -> int:
	var t: Array = r.kade["luiden"]["bellen"][0]["touw"]
	return r.wereld.laag(Vector2(t[0], t[2] + 60.0)) - 1

## Welke letter het kind op de bel zette: dat blijft zo tot het hoofdstukje uit is.
func _letters() -> Dictionary: return Staat.gegevens.get_or_add("bel", {}).get_or_add(str(r.reis.plek), {})

const HOORBAAR := 1.2                  ## zoveel keer zo lang als de korte moet de lange minstens zijn
static var _past := {}

## Op de bel past elke letter waarvan de korte en de lange a er allebei zijn, en waar je het verschil ook hoort: daar gaat het om.
static func kan(letter: String) -> bool:
	if _past.has(letter): return _past[letter]
	if letter == "alif" or not Schrijver.bron().has(letter + "_los") or Woorden.letter(letter).is_empty(): return false
	var duur := [false, true].map(func(lang: bool) -> float:
		var pad := "res://stem/ar/%s.ogg" % opname(letter, lang)
		return (load(pad) as AudioStream).get_length() if ResourceLoader.exists(pad) else 0.0)
	if minf(duur[0], duur[1]) > 0.0: _past[letter] = duur[1] >= duur[0] * HOORBAAR      # is het pakket er nog niet, dan straks nog eens
	return _past.get(letter, false)

## Taa, Kaaf, Waaw en Daal hebben voor de bel een eigen paar (bel_ta, bel_taa): bij hun stukjes uit verhaal 1 tot en met 3 hoor je bijna niet welke de lange is.
static func opname(letter: String, lang: bool) -> String:
	var id := str(Schrift.klank(letter, lang)["hokjes"][0]["klank"])
	var eigen := id.replace("stuk_", "bel_")
	return eigen if ResourceLoader.exists("res://stem/ar/%s.ogg" % eigen) else id

func zet_letter(letter: String, bel := 0) -> bool:
	if not hangt() or not kan(letter): return false
	_letters()[str(bel)] = letter
	Staat.bewaar()
	spel.zet_letter(bel, letter)
	Geluid.speel("letter_" + letter, -4.0)
	spel.luid(bel, false, "kind")
	return true

# ------------------------------------------------------------------ wat er klinkt

func _klinkt(bel: int, lang: bool, wie: String) -> void:
	if not hangt() or r.gestopt: return
	if wie == "kind": _keer += 1
	_zegt(opname(spel.bellen[bel]["letter"], lang), ECHO_DB if wie == "berg" else 0.0)

## De bel zegt zijn stukje meteen, ook over zijn eigen vorige heen. Praat er iemand, dan klinkt alleen de bel.
func _zegt(id: String, db: float) -> void:
	if r._bord_praat or r._spreekt != "" and r._spreekt != _mijn: return
	r._spreekt = ""
	_mijn = id
	r.klank(id, true, db)

# ------------------------------------------------------------------ in het verhaal

func speel(hoe := {}) -> bool:
	if r.gestopt: return false
	if not hangt(): zet(hoe)
	if not hangt(): return true
	_keer = 0
	var nodig := int(hoe.get("keer", 3))
	spel.gloeit = true
	r._zet_wacht("tik", "touw")
	r.zeg(hoe.get("zinnen", []))
	var stil := [0.0]
	var trok := func() -> bool: return _keer > 0
	await r.tot(func() -> bool:
		r._stil = 0.0                                        # de hints van het verhaal wachten: hier helpt Stip zelf
		if r._spreekt == "" and not spel.doet_iets: stil[0] += minf(r.get_process_delta_time(), 0.5) if not Hoofd.rust else 0.25
		return trok.call() or stil[0] >= TREK_NA)
	if r.gestopt: return false
	if _keer == 0: await _stip_trekt()
	else: await r.tot(func() -> bool:
		r._stil = 0.0
		stil[0] = 0.0 if spel == null or spel.doet_iets else stil[0]
		return not hangt() or _keer >= nodig or not spel.doet_iets)
	if r.gestopt: return false
	r._zet_wacht("")
	if hangt(): spel.gloeit = false
	# het laatste deuntje mag eerst uit, met de echo erbij; blijft het kind trekken, dan luistert het verhaal nog even mee en gaat dan verder
	if hangt(): await r.tot(func() -> bool: return not hangt() or spel._hand < 0 and spel._net.is_empty() and spel._berg.is_empty() and spel._stil > 0.6, 9.0)
	if hangt(): spel.alles_aan()
	return not r.gestopt

## Stip hangt met haar hele lijf aan het touw. Een keer, en lang. Dan luidt de berg zelf iets.
func _stip_trekt() -> void:
	r._zet_wacht("")
	var m: Node2D = r.wereld.dier("maatje") if r.op_plek() else null
	if m != null: m.doe("juich", 900)
	spel.luid(0, true, "stip")
	await r.pauze(1.6)
	if r.gestopt or not hangt(): return
	spel.begin_zelf()
	await r.tot(func() -> bool: return not hangt() or spel._berg.is_empty(), 8.0)

func vlakken() -> Dictionary:
	if not hangt() or not greep.aan(): return {}
	var uit := {}
	for i in spel.bellen.size():
		var v := spel.touw_vlak(i)
		uit["ding:touw" if i == 0 else "ding:touw_%d" % i] = Rect2(r.wereld.op_scherm(v.position), v.size * r.wereld.maat())
	return uit

# ------------------------------------------------------------------ waar het kind het vastpakt

## Ligt onzichtbaar over de touwen en de bellen heen. De rest van de plek blijft gewoon te tikken.
class Greep extends Control:
	var l: Luiden
	var _vinger := -1
	var _sleept := ""                          ## deze letter sleept het kind naar de bel
	var _van := Vector2.ZERO
	var _mee: LetterFiguur

	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_STOP
	func leg() -> void: set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	## Staat er een letter, een bord of een tekenvlak, dan is dat de les.
	func aan() -> bool: return l.hangt() and not l.r.les() and not l.r._wacht["soort"] in ["roep", "zelf", "schrijf"] and Hoofd.nu.blad() == null
	func _has_point(p: Vector2) -> bool: return aan() and l.spel.welke(l.r.wereld.van_scherm(p)) >= 0 and not l.r.verhaal_wil(p)

	func _gui_input(e: InputEvent) -> void:
		if e.device == InputEvent.DEVICE_ID_EMULATION: return
		if not (e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
		if not e.pressed:
			if _vinger >= 0: _laat_los()
			return
		accept_event()
		if _vinger >= 0: return
		_vinger = e.index if e is InputEventScreenTouch else 0
		var bel: int = l.spel.welke(l.r.wereld.van_scherm(e.position))
		if bel < 0: return
		l.spel.druk(bel)
		if not l.r.wachten.getikt("tik", "touw"): l.r.wachten.getikt("tik", "bel")      # wacht het verhaal op een tik op het touw, dan is dit hem

	## Loslaten mag overal, ook naast het touw. En een letter die van de tas of uit het boekje komt mag naar de bel gesleept worden.
	func _input(e: InputEvent) -> void:
		if e.device == InputEvent.DEVICE_ID_EMULATION: return
		var knop: bool = e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT
		if knop and not e.pressed:
			if _vinger >= 0 and (not e is InputEventScreenTouch or e.index == _vinger): _laat_los()
			if _sleept != "": _laat_vallen(e.position)
		elif knop and e.pressed and aan() and _vinger < 0:
			_sleept = _letter_onder(e.position)
			_van = e.position
		elif (e is InputEventScreenDrag or e is InputEventMouseMotion) and _sleept != "": _sleep(e.position)

	func _laat_los() -> void:
		_vinger = -1
		if l.hangt(): l.spel.los()

	func _letter_onder(p: Vector2) -> String:
		for letter: String in Staat.gegevens["thuis"]:
			var k: Control = l.r.paneel.vakje("speld/" + letter)
			if k != null and k.get_meta("wat", "") != "tas/" + Paneel.BOEKJE and k.get_global_rect().has_point(p) and Luiden.kan(letter): return letter
		return ""

	func _sleep(p: Vector2) -> void:
		if _mee == null:
			if p.distance_to(_van) < 14.0: return
			_mee = LetterFiguur.maak(_sleept, 40.0)
			_mee.z_index = 100
			get_parent().add_child(_mee)
			Geluid.speel("zwiep", -10.0)
		_mee.position = p - Vector2(0, 26)

	func _laat_vallen(p: Vector2) -> void:
		var letter := _sleept
		_sleept = ""
		if _mee == null: return
		_mee.queue_free()
		_mee = null
		var bel: int = l.spel.welke(l.r.wereld.van_scherm(p - Vector2(0, 13))) if aan() else -1
		if bel >= 0: l.zet_letter(letter, bel)

	func _notification(wat: int) -> void:
		if wat == NOTIFICATION_APPLICATION_FOCUS_OUT and _vinger >= 0: _laat_los()

	func _process(_dt: float) -> void: if _vinger >= 0 and not aan(): _laat_los()

# ------------------------------------------------------------------ vast klaarzetten

## De letter op de bel, kort en lang, en de duiven. `hoe` = ["djiem"]
static func klaar(hoe: Array) -> Array[Callable]:
	var uit: Array[Callable] = [func(_bij: Control) -> void:
		LuidBeeld.bel(62)
		for i in 3: for k: bool in [true, false]: LuidBeeld.duif(i, k)]
	for letter: String in hoe: for lang: bool in [false, true]: uit.append(func(_bij: Control) -> void: LuidSpel._letter(letter, lang, LuidSpel.op_de_bel(62)))
	return uit
