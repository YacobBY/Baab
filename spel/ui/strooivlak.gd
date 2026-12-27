# SPDX-License-Identifier: GPL-3.0-or-later
class_name StrooiVlak
extends Control
## De bakplaat van dichtbij (docs/VERHAAL-5.md, "Zo gaat strooien"): drie letters van deeg, een potje met bolletjes licht, en de oven. Het lichtje maakt de letter, en wie het wordt zie je pas als de
## oven opengaat. Wat het verhaal ermee doet staat in kern/regie/strooien.gd.
##   var v := StrooiVlak.new()      add_child(v)      v.size = ..
##   v.leg(["glijbaan", "sprong", "kop"])      drie vormen, van rechts naar links
##   v.leg_een("dhaal", lijnen)                een letter die het kind zelf in het deeg schreef: alleen nog bakken
##   v.zegt = func(wie, brood)                 (met await) wat er klinkt als dit brood eruit springt; wie = "chaa", "slaapt", "later" of "krab"
##   await v.bak()                             de plaat gaat de oven in, en alles wat erop ligt springt er een voor een uit
## Strooien: een tik op of bij een stuk deeg, of een bolletje uit het potje slepen. Een tik op een bolletje, en het rolt terug. Bakken: een tik op de schep of de oven, of een duw omhoog tegen de plaat.
## Er is niets fout: wat geen letter is wordt een krab, een vis, een schildpad of een gans.

signal strooide()                      ## er ligt een bolletje bij
signal getikt(brood: Node2D)           ## een brood op de plank
signal gebakken(wie: Array)            ## deze plaat is klaar: wat het werd, van rechts naar links

const PX := PixelVak.PX
const VORM := {"kop": "chaa", "sprong": "daal", "glijbaan": "raa", "boot": "baa", "hobbels": "sien", "rondje": "haa", "slurf": "faa"}      ## de romp van elke vorm is die van deze letter
const MEEST := 3                       ## bolletjes op een stuk deeg
const RAAK := 24.0                     ## zo dicht bij een bolletje tik je dat bolletje aan
const BAK_S := 1.5
const OP_DE_PLANK := 3

const STEEN := {"rand": Color("7a3b33"), "diep": Color("a9584a"), "vol": Color("c87862"), "licht": Color("e09b80")}
const MUUR := Color("f0d9b5")
const TAFEL := {"vlak": Color("d9a066"), "nerf": Color("cb9058"), "rand": Color("8f5a33"), "licht": Color("eebf87")}
const PLAAT := {"rand": Color("2f2c3b"), "diep": Color("474357"), "vol": Color("5d596f"), "licht": Color("8f8aa3")}
const IJZER := {"rand": Color("26222f"), "diep": Color("3b3646"), "vol": Color("4f4a5c"), "licht": Color("77718a")}

var zegt := func(_wie: String, _brood: Node2D) -> void: pass
var kent: Array = []                   ## deze letters kent het kind; een andere is er een van later
var alleen_bakken := false             ## er ligt een letter die het kind zelf schreef
var gloeit := ""                       ## "potje" of "schep": hier mag je iets doen
var gebakken_platen := 0

var _stukken: Array = []               ## {vorm, deeg: DegBrood, ballen: [Vector2 vanaf het midden van het stuk], lijnen, letter}
var _fase := "strooit"                 ## "strooit" of "bakt"
var _plaat := Node2D.new()             ## de bakplaat met wat erop ligt
var _erop := Node2D.new()              ## de bolletjes, boven het deeg
var _voor := Node2D.new()              ## de ovendeur, en wat er los rondvliegt
var _broden := Node2D.new()
var _plank: Array = []                 ## wat er op de plank staat
var _hand := {}                        ## het bolletje onder de vinger: {p, van: stuk of -1}
var _druk := Vector2.INF
var _vinger := 0
var _drukte_op := ""
var _deur := 0.0                       ## 0 dicht, 1 open
var _vuur := 0.35                      ## hoe fel het vuur gloeit
var _t := 0.0
var _stil := 0.0
var _los: Array = []                   ## bolletjes die rollen of vliegen: {van, naar, t, duur}
var _grap := 0
var _nr := 0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for n: Node2D in [_plaat, _broden, _voor]: add_child(n)
	_plaat.add_child(_erop)
	_plaat.draw.connect(_teken_plaat)
	_erop.draw.connect(_teken_ballen)
	_voor.draw.connect(_teken_voor)
	_erop.z_index = 1
	resized.connect(_leg_alles)

func stilte() -> float: return _stil
func bezig() -> bool: return _fase == "bakt" or not _hand.is_empty()

# ------------------------------------------------------------------ waar alles staat

func _boven() -> float: return roundf(size.y * 0.37)
func oven_vlak() -> Rect2: return Rect2(12.0, 10.0, minf(size.x * 0.42, 150.0), _boven() - 12.0)
func _mond() -> Vector2: return oven_vlak().position + oven_vlak().size * Vector2(0.5, 0.62)
func plank_y() -> float: return _boven() - 16.0
func _voet() -> float: return minf(size.y * 0.17, 74.0)
func plaat_vlak() -> Rect2: return Rect2(10.0, _boven() + 10.0, size.x - 20.0, size.y - _boven() - _voet() - 16.0)
func potje_vlak() -> Rect2: return Rect2(size.x * 0.5 - 116.0, size.y - _voet() - 2.0, 104.0, _voet())
func schep_vlak() -> Rect2: return Rect2(size.x * 0.5 + 6.0, size.y - _voet() - 2.0, size.x * 0.5 - 16.0, _voet())
## Van rechts naar links: stuk 0 ligt helemaal rechts.
func stuk_midden(i: int) -> Vector2:
	var p := plaat_vlak()
	var n := maxi(1, _stukken.size())
	return Vector2(p.end.x - p.size.x * (i + 0.5) / n, p.position.y + p.size.y * 0.5).round()
func _vak(i: int) -> Rect2:
	var p := plaat_vlak()
	var b := p.size.x / maxi(1, _stukken.size())
	return Rect2(p.end.x - b * (i + 1), p.position.y, b, p.size.y)

# ------------------------------------------------------------------ deeg op de plaat

func leg(vormen: Array) -> void:
	alleen_bakken = false
	_maak(vormen.map(func(v: String) -> Dictionary: return {"vorm": v, "letter": "", "lijnen": []}))

func leg_een(letter: String, lijnen: Array) -> void:
	alleen_bakken = true
	_maak([{"vorm": "", "letter": letter, "lijnen": lijnen}])

func _maak(stukken: Array) -> void:
	_nr += 1
	for q: Dictionary in _stukken: q["deeg"].queue_free()
	_stukken = []
	for q: Dictionary in stukken: _stukken.append({"vorm": q["vorm"], "letter": q["letter"], "lijnen": q["lijnen"], "ballen": [], "deeg": null, "schaal": 1.0, "hoek": Vector2.ZERO})
	for i in _stukken.size(): _zet_deeg(i)
	_fase = "strooit"
	_stil = 0.0
	_plaat.position = Vector2.ZERO
	_plaat.scale = Vector2.ONE
	_plaat.visible = true
	if not Hoofd.rust and is_inside_tree():
		var t := create_tween()
		_plaat.modulate.a = 0.0
		t.set_parallel().tween_property(_plaat, "position:y", 0.0, 0.3).from(60.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(_plaat, "modulate:a", 1.0, 0.12)
	_teken_weer()

## Zo groot als het past, met lucht voor de bolletjes erboven en eronder. (0, 0) van een stuk is het midden van zijn romp.
func _zet_deeg(i: int) -> void:
	var q: Dictionary = _stukken[i]
	if size.x < 40.0: return
	var letter: String = q["letter"] if q["letter"] != "" else VORM[q["vorm"]]
	var om := Schrijver.kader(Schrijver.romp(letter + "_los"))
	var ruim := _vak(i).size - Vector2(30.0, 88.0)
	var s := 1.0 if _stukken.size() > 1 else 1.5              # allemaal even groot: anders lijkt de sprong een dikke letter naast de glijbaan
	for ander: Dictionary in _stukken:
		var k := Schrijver.kader(Schrijver.romp((ander["letter"] if ander["letter"] != "" else VORM[ander["vorm"]]) + "_los"))
		s = minf(s, minf(ruim.x / k.size.x, ruim.y / k.size.y))
	if q["deeg"] != null: q["deeg"].queue_free()
	var was: float = q["schaal"]
	q["schaal"] = s
	q["om"] = om
	var d: DeegBrood = DeegBrood.deeg(letter + "_los", s * 102.0)
	if not (q["lijnen"] as Array).is_empty(): d = DeegBrood._nieuw("deeg", letter, s * 102.0, q["lijnen"])
	d.position = stuk_midden(i)
	q["deeg"] = d
	q["ballen"] = q["ballen"].map(func(p: Vector2) -> Vector2: return p * s / was)
	if q["letter"] != "":                                    # zijn lichtjes liggen er al: die schreef het kind zelf
		q["ballen"] = Array(LetterPlant.pas(letter, q["lijnen"])["lichtjes"]).map(func(p: Vector2) -> Vector2: return (p - om.get_center()) * s)
	_plaat.add_child(d)
	_plaat.move_child(d, 0)

func _leg_alles() -> void:
	for i in _stukken.size(): _zet_deeg(i)
	_schik_plank(false)
	_teken_weer()

func _teken_weer() -> void: for n: CanvasItem in [self, _plaat, _erop, _voor]: n.queue_redraw()

func vormen() -> Array: return _stukken.map(func(q: Dictionary) -> String: return q["vorm"])
func ballen(i: int) -> int: return _stukken[i]["ballen"].size()
func hoeveel() -> int: return _stukken.reduce(func(n: int, q: Dictionary) -> int: return n + q["ballen"].size(), 0)

# ------------------------------------------------------------------ strooien

## Een bolletje valt hier. Ligt er al genoeg op dat stuk, dan rolt het terug.
func strooi(p: Vector2, van := Vector2.INF) -> bool:
	if _fase != "strooit" or alleen_bakken: return false
	var i := _welk(p)
	if i < 0 or _stukken[i]["ballen"].size() >= MEEST:
		_rolt_terug(p)
		return false
	var m := stuk_midden(i)
	var q := p - m
	var half := _vak(i).size * 0.5 - Vector2(12, 12)         # een bolletje rolt nooit half van de plaat of naar de buren
	q = q.clamp(-half, half)
	for k in 8: for ander: Vector2 in _stukken[i]["ballen"]: if q.distance_to(ander) < 17.0: q = (ander + (q - ander).normalized() * 17.0 if q != ander else ander + Vector2(17, 0)).clamp(-half, half)
	_stukken[i]["ballen"].append(q)
	Geluid.speel("deeg_tik", -2.0)
	if van != Vector2.INF and not Hoofd.rust: _los.append({"van": van, "naar": m + q, "t": 0.0, "duur": 0.16})
	_wiebel(i)
	_stil = 0.0
	_teken_weer()
	strooide.emit()
	return true

func _welk(p: Vector2) -> int:
	for i in _stukken.size(): if _vak(i).grow_individual(0, 6, 0, 6).has_point(p): return i
	return -1

func _bal_bij(p: Vector2) -> Array:
	var uit := []
	var af := RAAK
	for i in _stukken.size(): for k in _stukken[i]["ballen"].size():
		var d := p.distance_to(stuk_midden(i) + _stukken[i]["ballen"][k])
		if d < af:
			af = d
			uit = [i, k]
	return uit

func _rolt_terug(p: Vector2) -> void:
	Geluid.speel("potje_rrrt", -5.0)
	if not Hoofd.rust: _los.append({"van": p, "naar": potje_vlak().get_center() - Vector2(0, 10), "t": 0.0, "duur": 0.3})
	_teken_weer()

## Een tik op het potje: er wipt een bolletje uit, tot boven het deeg, en het rolt weer terug. Zo zie je dat ze eruit kunnen, en waar ze heen willen. Waar het blijft liggen kiest het kind.
func _wipt_uit_het_potje() -> void:
	Geluid.speel("potje_rrrt", -9.0)
	if Hoofd.rust or _stukken.is_empty(): return
	var uit := potje_vlak().get_center() - Vector2(0, 14)
	var naar := stuk_midden(_stukken.size() / 2) + Vector2(0, plaat_vlak().size.y * 0.3)
	_los.append({"van": uit, "naar": naar, "t": 0.0, "duur": 0.35})
	_los.append({"van": naar, "naar": uit, "t": -0.35, "duur": 0.35})
	for i in _stukken.size(): _wiebel(i)

func _wiebel(i: int) -> void:
	if Hoofd.rust or not is_inside_tree(): return
	var t := create_tween()
	t.tween_property(_stukken[i]["deeg"], "scale", Vector2(1.08, 0.9), 0.06)
	t.tween_property(_stukken[i]["deeg"], "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ------------------------------------------------------------------ wie het wordt

## Wie dit stuk deeg wordt met deze bolletjes (in eenheden vanaf het midden van zijn romp): een letter, "slaapt", of "" = een grappig broodje.
static func wie_wordt(vorm: String, punten: Array, schaal: float) -> String:
	var letters: Dictionary = Woorden.deeg(vorm)["letters"]
	if punten.is_empty(): return letters.get("0", "slaapt")
	var teken: String = VORM[vorm] + "_los"
	var romp := Schrijver.romp(teken)
	var m := Schrijver.kader(romp).get_center()
	var boven := punten.filter(func(p: Vector2) -> bool: return Schrijver.staat_boven(teken, p / schaal + m, romp, ["djiem_los"])).size()
	if boven != 0 and boven != punten.size(): return ""
	return letters.get(("boven%d" if boven > 0 else "onder%d") % punten.size(), "")

func wordt(i: int) -> String:
	var q: Dictionary = _stukken[i]
	return q["letter"] if q["letter"] != "" else wie_wordt(q["vorm"], q["ballen"], q["schaal"])

# ------------------------------------------------------------------ de vinger

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	var nr: int = e.index if e is InputEventScreenTouch or e is InputEventScreenDrag else 0
	if e is InputEventScreenDrag or e is InputEventMouseMotion:
		if _druk != Vector2.INF and nr == _vinger: _sleept(e.position)
	elif e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if e.pressed:
			if _druk != Vector2.INF: return                  # een tweede vinger of een duim telt niet
			_vinger = nr
			_neer(e.position)
		elif _druk != Vector2.INF and nr == _vinger: _op(e.position)

func _neer(p: Vector2) -> void:
	_stil = 0.0
	if _fase != "strooit": return _tik_brood(p)
	_druk = p
	var bal := _bal_bij(p) if not alleen_bakken else []
	if potje_vlak().grow(6).has_point(p) and not alleen_bakken:
		_drukte_op = "potje"
		_hand = {"p": p, "stuk": -1}
		Geluid.speel("deeg_tik", -12.0)
	elif not bal.is_empty():
		_drukte_op = "bal"
		_hand = {"p": stuk_midden(bal[0]) + _stukken[bal[0]]["ballen"][bal[1]], "stuk": bal[0]}
		_stukken[bal[0]]["ballen"].remove_at(bal[1])
	elif schep_vlak().has_point(p) or oven_vlak().has_point(p): _drukte_op = "schep"
	elif plaat_vlak().has_point(p): _drukte_op = "plaat"
	else:
		_drukte_op = ""
		_tik_brood(p)
	_teken_weer()

func _sleept(p: Vector2) -> void:
	_stil = 0.0
	if not _hand.is_empty() and p.distance_to(_druk) > 8.0:
		_hand["p"] = p - Vector2(0, 22)                      # boven de vinger: anders zie je niet waar het valt
		_hand["sleept"] = true
		_teken_weer()
	elif _drukte_op == "plaat" and _druk.y - p.y > 60.0 and absf(p.x - _druk.x) < 70.0:      # een duw omhoog: de oven in
		_druk = Vector2.INF
		bak()

func _op(p: Vector2) -> void:
	var was := _druk
	_druk = Vector2.INF
	match _drukte_op:
		"potje", "bal":
			var q: Vector2 = _hand["p"]
			var sleepte: bool = _hand.get("sleept", false)
			_hand = {}
			if sleepte: strooi(q)
			elif _drukte_op == "bal": _rolt_terug(q)
			else: _wipt_uit_het_potje()                      # alleen een tik op het potje
		"plaat": if p.distance_to(was) < 40.0: strooi(p, potje_vlak().get_center() - Vector2(0, 14))
		"schep": bak()
	_drukte_op = ""
	_teken_weer()

## Een brood op de plank of op tafel stuitert, en zegt het nog eens.
func _tik_brood(p: Vector2) -> void:
	for b: DeegBrood in _broden.get_children(): if not b.is_queued_for_deletion() and p.distance_to(b.position) < maxf(26.0, b.vlak().size.x * 0.5 * b.scale.x):
		b.doe("stuiter")
		getikt.emit(b)
		return

# ------------------------------------------------------------------ de oven

func bak() -> void:
	if _fase != "strooit" or _stukken.is_empty(): return
	_fase = "bakt"
	_hand = {}
	_nr += 1
	var nr := _nr
	var wie := range(_stukken.size()).map(func(i: int) -> String: return wordt(i))
	var plekken := range(_stukken.size()).map(func(i: int) -> Vector2: return stuk_midden(i))
	Geluid.speel("schep_over")
	if not Hoofd.rust:
		var t := create_tween().set_parallel()
		t.tween_property(self, "_deur", 1.0, 0.15)
		var naar := _mond() - plaat_vlak().get_center() * 0.24
		t.tween_property(_plaat, "position", naar, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(_plaat, "scale", Vector2.ONE * 0.24, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		if not await _wacht(0.45, nr): return
	_plaat.visible = false
	Geluid.speel("oven_gloeit")
	if not Hoofd.rust:
		var t := create_tween()
		t.tween_property(self, "_deur", 0.0, 0.12)
		t.tween_property(self, "_vuur", 1.0, BAK_S * 0.5)
		if not await _wacht(BAK_S, nr): return
	Geluid.speel("ovendeur_open")
	if not Hoofd.rust:
		create_tween().tween_property(self, "_deur", 1.0, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if not await _wacht(0.3, nr): return
	var uit := []
	for i in wie.size():
		var werd: String = wie[i]
		if werd not in ["", "slaapt"] and not werd in kent and _stukken[i]["letter"] == "": werd = "later"
		if werd == "":
			werd = DeegBrood.GRAPPEN[_grap % DeegBrood.GRAPPEN.size()]
			_grap += 1
		uit.append(werd)
		var b := _brood(i, werd)
		_broden.add_child(b)
		Geluid.speel("brood_plof")
		await _springt(b, _mond(), plekken[i], 90.0, 0.5)
		if nr != _nr or not is_inside_tree(): return
		b.doe("stuiter")
		await zegt.call(werd, b)
		if nr != _nr or not is_inside_tree(): return
	gebakken_platen += 1
	if not Hoofd.rust: create_tween().tween_property(self, "_vuur", 0.35, 0.6)
	_deur = 0.0
	if not await _wacht(0.25, nr): return
	for b: Node2D in _broden.get_children(): if not b in _plank: _plank.append(b)
	await _schik_plank(true)
	if nr != _nr or not is_inside_tree(): return
	gebakken.emit(uit)

func _brood(i: int, werd: String) -> DeegBrood:
	var q: Dictionary = _stukken[i]
	var hoog: float = q["schaal"] * 102.0
	var b: DeegBrood
	if werd in DeegBrood.GRAPPEN: b = DeegBrood.grap(werd, q["ballen"].size(), minf(_vak(i).size.x * 0.66, 84.0))
	elif werd in ["slaapt", "later"]:                        # hij slaapt nog: zijn romp van brood, met de bolletjes die erop liggen, en zijn ogen dicht
		b = DeegBrood._nieuw("brood", VORM[q["vorm"]], hoog, [])
		b.toont = 0 if werd == "slaapt" else -1
		b.slaapt = true
	else: b = DeegBrood.brood(werd, hoog, q["lijnen"])
	b.set_meta("wie", werd)
	return b

func _springt(b: Node2D, van: Vector2, naar: Vector2, boog: float, s: float, klein := 1.0) -> void:
	if Hoofd.rust or not is_inside_tree():
		b.position = naar
		b.scale = Vector2.ONE * klein
		return
	var was := b.scale if klein != 1.0 or van != _mond() else Vector2.ONE * 0.2
	b.position = van
	b.scale = was
	var top := Vector2((van.x + naar.x) * 0.5, minf(van.y, naar.y) - boog)
	var t := b.create_tween()
	t.tween_method(func(d: float) -> void:
		b.position = van.lerp(top, d).lerp(top.lerp(naar, d), d)
		b.scale = was.lerp(Vector2.ONE * klein, minf(1.0, d * 1.6)), 0.0, 1.0, s)
	await t.finished

## Drie op de plank, met de nieuwste rechts; wie er niet meer op past hupt de deur uit. Er ligt altijd een rond broodje tussen twee: naast elkaar zouden ze een woord zijn.
func _schik_plank(springt: bool) -> void:
	while _plank.size() > OP_DE_PLANK:
		var weg: Node2D = _plank.pop_front()
		if springt and not Hoofd.rust and is_inside_tree():
			var t := weg.create_tween()
			t.tween_property(weg, "position", Vector2(size.x + 60.0, plank_y() - 30.0), 0.35)
			t.tween_callback(weg.queue_free)
		else: weg.queue_free()
	var laatste: Array = []
	for i in _plank.size():
		var b: DeegBrood = _plank[i]
		var keer := minf(0.7, minf((plank_y() - 20.0) / b.vlak().size.y, (_stap_op_plank() - 14.0) / b.vlak().size.x))
		var naar := Vector2(_plek_op_plank(i), plank_y() - b.vlak().size.y * 0.5 * keer - 2.0)
		if not springt or b.position.distance_to(naar) < 2.0:
			b.position = naar
			b.scale = Vector2.ONE * keer
		else:
			Geluid.speel("brood_plof", -12.0)
			laatste = [b]
			_springt(b, b.position, naar, 30.0, 0.35, keer)
			if not await _wacht(0.12, _nr): return
	if not laatste.is_empty(): await _wacht(0.3, _nr)
	queue_redraw()

func _plek_op_plank(i: int) -> float:
	return oven_vlak().end.x + 12.0 + _stap_op_plank() * (i + 0.5)
func _stap_op_plank() -> float: return (size.x - 24.0 - oven_vlak().end.x) / OP_DE_PLANK

## Tellen op de klok van het beeld. false = er kwam intussen iets anders, of het vlak is weg.
func _wacht(s: float, nr: int) -> bool:
	if Hoofd.rust or not is_inside_tree(): return is_inside_tree()
	var hij: Array = [self]
	var over := s
	while over > 0.0:
		await get_tree().process_frame
		if not is_instance_valid(hij[0]) or not is_inside_tree() or nr != _nr: return false
		over -= minf(get_process_delta_time(), 0.1)
	return true

# ------------------------------------------------------------------ tekenen

func _process(delta: float) -> void:
	_t += delta
	if _fase == "strooit" and _hand.is_empty(): _stil += minf(delta, 0.5) if not Hoofd.rust else 0.25
	for q: Dictionary in _los: q["t"] += delta
	_los = _los.filter(func(q: Dictionary) -> bool: return q["t"] < q["duur"])
	for n: CanvasItem in [_erop, _voor]: n.queue_redraw()

func _px(op: CanvasItem, r: Rect2, kleur: Color) -> void: op.draw_rect(Rect2((r.position / PX).round() * PX, (r.size / PX).round() * PX), kleur)

func _draw() -> void:
	PixelVak.maak(MUUR, Stijl.RAND)._draw(get_canvas_item(), Rect2(Vector2.ZERO, size))
	var b := Rect2(Vector2(8, 8), size - Vector2(16, 16))
	# de tafel, met meel
	_px(self, Rect2(b.position.x, _boven(), b.size.x, b.end.y - _boven()), TAFEL["vlak"])
	_px(self, Rect2(b.position.x, _boven(), b.size.x, 4), TAFEL["licht"])
	for i in 7: _px(self, Rect2(b.position.x + 10 + (i * 67) % int(b.size.x - 80), _boven() + 16 + i * (b.end.y - _boven() - 24) / 7.0, 60, PX), TAFEL["nerf"])
	# de plank, met ronde broodjes tussen de letters
	var x := oven_vlak().end.x + 10.0
	_px(self, Rect2(x, plank_y() - 2, size.x - x - 10.0, 7), TAFEL["rand"])
	_px(self, Rect2(x, plank_y() - 2, size.x - x - 10.0, 3), TAFEL["licht"])
	for i in range(1, _plank.size()):
		var m := Vector2((_plek_op_plank(i) + _plek_op_plank(i - 1)) * 0.5, plank_y() - 6.0)
		var rond := rond_brood(4)
		draw_texture_rect(rond, Rect2(m - rond.get_size() * 0.5 * PX, rond.get_size() * PX), false)
	_teken_oven()
	if alleen_bakken: _teken_schep(Rect2(size.x * 0.5 - 60.0, schep_vlak().position.y, 120.0, _voet()))
	else:
		_teken_potje()
		_teken_schep(schep_vlak())

static func rond_brood(r: int) -> ImageTexture:
	return LuidBeeld._een_keer("rond brood %d" % r, func() -> Image:
		var s: Array[Rect2i] = []
		DeegBrood._bol(s, 0, 0, r * 1.25, r)
		var om := Rect2i(-r * 2, -r - 3, r * 4 + 1, r * 2 + 7)
		var b := Schrift.relief(s, om, DeegBrood.BROOD)
		b[0].blit_rect_mask(b[1], b[1], Rect2i(Vector2i.ZERO, om.size), Vector2i.ZERO)
		return b[0])

## De oven: een boog van steen, met daarin de ijzeren deur. Wat erachter gloeit tekent _teken_voor.
func _teken_oven() -> void:
	var o := oven_vlak()
	var tex: ImageTexture = LuidBeeld._een_keer("oven %d %d" % [roundi(o.size.x / PX), roundi(o.size.y / PX)], func() -> Image:
		var b := Vector2i((o.size / PX).round())
		var p := Image.create_empty(b.x, b.y, false, Image.FORMAT_RGBA8)
		var r := b.x * 0.5
		for y in b.y: for x in b.x:
			var d := Vector2(x + 0.5 - r, minf(0.0, y - r)).length()
			if d > r: continue
			var rij := y / 7 if y > r else int(rad_to_deg(atan2(y - r, x + 0.5 - r)) + 180.0) / 20
			var voeg: bool = (y % 7 == 0 or (x + rij * 5) % 13 == 0) if y > r else (int(d) % 9 == 0 or absf(fmod(rad_to_deg(atan2(y - r, x + 0.5 - r)) + 180.0, 20.0)) < 2.2)
			p.set_pixel(x, y, STEEN["rand"] if d > r - 1.6 else STEEN["diep"] if voeg else STEEN["licht"] if (rij * 7 + x / 13) % 5 == 0 else STEEN["vol"])
		return p)
	draw_texture_rect(tex, Rect2(o.position, tex.get_size() * PX), false)

func _teken_potje() -> void:
	var p := potje_vlak()
	var m := Vector2(p.get_center().x, p.end.y - 10.0)
	if gloeit == "potje": draw_texture_rect(TekenLicht.gloed(), Rect2(p.get_center() - Vector2(70, 60), Vector2(140, 110)), false, Color(1.0, 0.9, 0.5, 0.35 + 0.25 * sin(_t * 4.0)))
	var tex: ImageTexture = LuidBeeld._een_keer("potje", func() -> Image:
		var s: Array[Rect2i] = []
		for y in 26: s.append(Rect2i(-(33 - y * y / 60), y, (33 - y * y / 60) * 2 + 1, 1))
		var om := Rect2i(-37, -3, 75, 33)
		var b := Schrift.relief(s, om, {"rand": Color("2c4a63"), "diep": Color("3f7fa0"), "vol": Color("5fb0c4"), "licht": Color("c2ecec")})
		b[0].blit_rect_mask(b[1], b[1], Rect2i(Vector2i.ZERO, om.size), Vector2i.ZERO)
		b[0].fill_rect(Rect2i(8, 14, 59, 2), Color("fff6dc"))
		return b[0])
	var top := m - Vector2(37 * PX, 33 * PX)
	for rij in 2: for i in 7 - rij:                          # eerst de bolletjes, dan de pot ervoor
		var q := Vector2(m.x + (i - (6 - rij) * 0.5) * 12.0, top.y + 6.0 - rij * 8.0)
		_licht(self, q, 5, i * 0.7 + rij)
	draw_texture_rect(tex, Rect2(top, tex.get_size() * PX), false)

## De lange houten schep: zijn steel wijst naar jou toe, met een pijl omhoog.
func _teken_schep(p: Rect2) -> void:
	var aan := gloeit == "schep"
	var m := p.get_center() + Vector2(0, (-3.0 * absf(sin(_t * 4.5))) if aan and not Hoofd.rust else 0.0)
	if aan: draw_texture_rect(TekenLicht.gloed(), Rect2(m - Vector2(80, 56), Vector2(160, 112)), false, Color(1.0, 0.9, 0.5, 0.35 + 0.25 * sin(_t * 4.0)))
	var tex: ImageTexture = LuidBeeld._een_keer("schep", func() -> Image:
		var s: Array[Rect2i] = []
		for y in 26: s.append(Rect2i(-(30 if y > 3 else 24 + y * 2), y, (30 if y > 3 else 24 + y * 2) * 2 + 1, 1))
		for y in range(26, 42): s.append(Rect2i(-5, y, 11, 1))
		var om := Rect2i(-34, -3, 69, 48)
		var b := Schrift.relief(s, om, {"rand": Color("5d3a22"), "diep": Color("b07a46"), "vol": Color("d29c60"), "licht": Color("f3ca8e")})
		b[0].blit_rect_mask(b[1], b[1], Rect2i(Vector2i.ZERO, om.size), Vector2i.ZERO)
		for y in 9: b[0].fill_rect(Rect2i(34 - y, 8 + y, y * 2 + 1, 1), Color("fff6dc"))      # hiermee gaat het de oven in: omhoog
		b[0].fill_rect(Rect2i(31, 17, 7, 7), Color("fff6dc"))
		return b[0])
	draw_texture_rect(tex, Rect2(m - Vector2(34 * PX, 20 * PX), tex.get_size() * PX), false)

func _teken_plaat() -> void:
	var p := plaat_vlak()
	_px(_plaat, p.grow(3), PLAAT["rand"])
	_px(_plaat, p, PLAAT["licht"])
	_px(_plaat, p.grow_individual(-3, -3, 0, 0), PLAAT["diep"])
	_px(_plaat, p.grow(-5), PLAAT["vol"])
	var lot := RandomNumberGenerator.new()
	lot.seed = 5
	for i in 46: _px(_plaat, Rect2(p.position + Vector2(lot.randf_range(10, p.size.x - 14), lot.randf_range(10, p.size.y - 14)), Vector2(PX * lot.randi_range(1, 3), PX)), Color("cfc7c9", 0.5))      # meel
	for i in range(1, _stukken.size()): _px(_plaat, Rect2(_vak(i).end.x - PX * 0.5, p.position.y + 22.0, PX, p.size.y - 44.0), PLAAT["diep"])

func _teken_ballen() -> void:
	for i in _stukken.size(): for k in _stukken[i]["ballen"].size(): _licht(_erop, stuk_midden(i) + _stukken[i]["ballen"][k], 6, i + k * 1.3)

func _licht(op: CanvasItem, p: Vector2, r: int, bij: float) -> void:
	op.draw_set_transform(Vector2.ZERO, 0.0, Vector2(PX, PX))
	Schrift.teken_lichtje(op, (p / PX).round(), r, _t + bij)
	op.draw_set_transform(Vector2.ZERO)

## De mond van de oven met zijn vuur, de deur met het ruitje ervoor, en wat er door de lucht vliegt.
func _teken_voor() -> void:
	var o := oven_vlak()
	var m := _mond()
	var half := Vector2(o.size.x * 0.33, o.size.y * 0.32)
	var gat := Rect2(m - half, half * 2.0)
	var bakt := _fase == "bakt" and not _plaat.visible
	_px(_voor, gat.grow(4), STEEN["rand"])
	_px(_voor, gat, Color("3a1518"))
	for i in 9:                                              # vlammen
		var h: float = gat.size.y * (0.25 + 0.55 * _vuur) * (0.55 + 0.45 * absf(sin(_t * (3.1 + i * 0.37) + i * 1.9)))
		var x := gat.position.x + gat.size.x * (i + 0.1) / 9.0
		for q: Array in [[1.0, Color("e2552d")], [0.66, Color("f79a3a")], [0.34, Color("ffe07a")]]: _px(_voor, Rect2(x + gat.size.x / 18.0 * (1.0 - q[0]), gat.end.y - h * q[0], gat.size.x / 9.0 * q[0], h * q[0]), q[1])
	if bakt and _deur < 0.5: for i in _stukken.size():       # achter het ruitje wordt er iets dik en bruin; wie het is zie je nog niet
		var dik: float = lerpf(0.3, 1.0, _vuur)
		_px(_voor, Rect2(m.x - (i - (_stukken.size() - 1) * 0.5) * half.x * 0.42 - 7.0 * dik, m.y + half.y * 0.2 - 12.0 * dik, 14.0 * dik, 14.0 * dik), Color("7a3a1c").lerp(Color("b0602a"), _vuur))
	var breed := gat.size.x * (1.0 - _deur * 0.86)           # de deur draait naar links open
	var d := Rect2(gat.position.x, gat.position.y, breed, gat.size.y)
	for q: Array in [[d.grow(2), IJZER["rand"]], [d, IJZER["vol"]], [Rect2(d.position, Vector2(d.size.x, 3)), IJZER["licht"]]]: _px(_voor, q[0], q[1]) if _deur > 0.05 or q[0] != d else null
	if _deur < 0.05:                                         # dicht: door het ruitje zie je het gloeien
		var ruit := gat.grow_individual(-gat.size.x * 0.16, -gat.size.y * 0.18, -gat.size.x * 0.16, -gat.size.y * 0.2)
		_px(_voor, ruit.grow(3), IJZER["rand"])
		_px(_voor, ruit, Color("6b2418").lerp(Color("ff9d3c"), 0.25 + 0.6 * _vuur * (0.85 + 0.15 * sin(_t * 9.0))))
		if bakt: for i in _stukken.size():
			var dik: float = lerpf(0.35, 1.0, _vuur)
			var b := Vector2(ruit.get_center().x - (i - (_stukken.size() - 1) * 0.5) * ruit.size.x * 0.32, ruit.end.y - 3.0)
			_px(_voor, Rect2(b - Vector2(8, 15) * dik, Vector2(16, 15) * dik), Color("5a2612").lerp(Color("8a451d"), _vuur))
			_px(_voor, Rect2(b - Vector2(6, 17) * dik, Vector2(12, 3) * dik), Color("5a2612").lerp(Color("8a451d"), _vuur))
		_px(_voor, Rect2(ruit.position + Vector2(4, 4), Vector2(ruit.size.x * 0.24, 3)), Color(1, 1, 1, 0.5))
		_px(_voor, Rect2(gat.end.x - 9.0, gat.get_center().y - 8.0, 4, 16), IJZER["licht"])
	if _vuur > 0.5: _voor.draw_texture_rect(TekenLicht.gloed(), Rect2(m - Vector2(90, 80), Vector2(180, 160)), false, Color(1.0, 0.62, 0.25, 0.3 * _vuur))
	for q: Dictionary in _los: if q["t"] >= 0.0:
		var e: float = clampf(q["t"] / q["duur"], 0.0, 1.0)
		_licht(_voor, (q["van"] as Vector2).lerp(q["naar"], e) - Vector2(0, sin(e * PI) * 24.0), 6, 0.0)
	if not _hand.is_empty(): _licht(_voor, _hand["p"], 7, 0.0)

## Voor de proefspeler: waar je op tikt.
func vlakken() -> Dictionary:
	if _fase != "strooit": return {}
	var uit := {"ding:schep": Rect2(global_position + schep_vlak().position, schep_vlak().size)}
	if alleen_bakken or _stukken.is_empty(): return uit
	var v := _vak(hoeveel() % _stukken.size())
	uit["ding:bakplaat"] = Rect2(global_position + v.position + Vector2(8, 4), Vector2(v.size.x - 16.0, 56.0))
	return uit
