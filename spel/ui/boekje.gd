# SPDX-License-Identifier: GPL-3.0-or-later
class_name Boekje
extends Control
## Je boekje, open in de balk (docs/VERHAAL-3.md, "Je boekje"). Vier letters op een bladzijde, van rechts naar links; links een omgevouwen hoekje om om te slaan, rechts de rug. De
## letters van verhaal 1 en 2 staan er in goud in, die van daarna in het handschrift van het kind. Het hangt in ui/paneel.gd, over de onderste rij letters heen: zo blijft te zien wat
## het kind schrijft. Na tien tellen niets gaat het weer dicht.
##   Boekje.letters()      wie erin staan      Boekje.bewaar("kaaf", lijnen)      zo schreef het kind hem net (lijnen van het tekenvlak)
##   b.leg(Rect2(..), 48.0)      waar, en hoe breed een plekje is      b.naar("taa")      bij de bladzijde van deze letter      b.cel("taa")      zijn plekje, null = een andere bladzijde
## Dicht is het een ding in de tas, `boekje`: Boekje.teken_dicht() tekent dat.

signal getikt(letter: String)

const PX := PixelVak.PX
const PER := 4                         ## letters op een bladzijde
const DICHT_S := 10.0                  ## s
const HOEK := 40.0                     ## eenheden: zo breed is het hoekje
const RUG := 6.0
const OM_S := 0.24                     ## s: omslaan
const HOOG := 25.0                     ## kunstpixels: zo groot past een letter op zijn plekje ...
const BREED := 27.0
const INKT := {"rand": Color("22326b"), "licht": Color("8fa6ea"), "vol": Color("3d57a8"), "diep": Color("2c3f80")}      ## zoals een pot verf: hiermee schrijft het kind ook (tekenvlak, `kwast`)
const KAFT := {"om": Color("4d3428"), "vol": Color("d98f52"), "licht": Color("f0b77c"), "diep": Color("b56f3c"), "rug": Color("8f4a4f"), "etiket": Color("fffaf0"), "etiket_goud": Color("3a4377")}
const WOORD := "kitaab"                ## op het etiket
static var goud_tot := 10              ## de letters die het kind aan het eind van dit hoofdstukje had staan er in goud in

var blz := 0
var leeg := ""                         ## deze letter komt er zo in: zijn plekje is nog leeg
var wie_is_eruit := Callable()         ## f() -> String: deze letter staat nu groot in beeld. Dan gaat het niet dicht, en is zijn plekje zolang leeg
var _eruit := ""
var _was := 0                          ## van deze bladzijde slaat het om ...
var _om := 1.0                         ## ... en zo ver is het
var _s := 0.0                          ## zo lang gebeurt er niets
var _stap := 48.0
var _wip := {}                         ## letter -> s: die springt nog even
var _cel: Array[Control] = []
var _doek := Node2D.new()

func _init() -> void:
	name = "boekje"
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for i in PER:
		_cel.append(Control.new())
		_cel[i].mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_cel[i])
	add_child(_doek)
	_doek.draw.connect(_teken)

# ------------------------------------------------------------------ wie erin staat

static func letters() -> Array: return Staat.gegevens["thuis"]
static func bladzijde(letter: String) -> int: return maxi(0, letters().find(letter)) / PER
static func hoeveel() -> int: return maxi(1, ceili(letters().size() / float(PER)))
static func op(nr: int) -> Array: return letters().slice(nr * PER, nr * PER + PER)
static func is_goud(letter: String) -> bool: return letter in Staat.BEGIN[mini(goud_tot, Staat.BEGIN.size())]["thuis"]

static func _handschrift() -> Dictionary: return Staat.gegevens.get_or_add("handschrift", {})
static func bewaar(letter: String, lijnen: Array) -> void:
	_handschrift()[letter] = lijnen.map(func(l: PackedVector2Array) -> String: return EigenBord._schrijf(l, l.size() > 2))
	Staat.bewaar()

# ------------------------------------------------------------------ bladeren

func leg(r: Rect2, stap: float) -> void:
	position = r.position
	size = r.size
	_stap = stap
	for i in PER:
		_cel[i].size = Vector2(stap, r.size.y)
		_cel[i].position = Vector2(r.size.x - RUG * PX - (i + 1) * stap, 0.0)
	_doek.queue_redraw()

func naar(letter: String) -> void:
	_s = 0.0
	if letter in letters(): sla_om(bladzijde(letter))

func sla_om(nr: int) -> void:
	_s = 0.0
	if nr == blz: return _doek.queue_redraw()
	_was = blz
	blz = nr
	_om = 1.0 if Hoofd.rust else 0.0
	_doek.queue_redraw()

func cel(letter: String) -> Control:
	var i := op(blz).find(letter)
	return _cel[i] if i >= 0 else null

func hup(letter: String) -> void:
	_s = 0.0
	if not Hoofd.rust: _wip[letter] = 0.32
	_doek.queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if not Scherm.is_tik(e): return
	accept_event()
	_s = 0.0
	if e.position.x < size.x - RUG * PX - PER * _stap:
		Geluid.speel("bladzijde", -6.0)
		return sla_om((blz + 1) % hoeveel())
	for i in op(blz).size(): if absf(_cel[i].position.x + _stap * 0.5 - e.position.x) <= _stap * 0.5:
		getikt.emit(op(blz)[i])
		return

func _process(delta: float) -> void:
	var nu: String = wie_is_eruit.call() if wie_is_eruit.is_valid() else ""
	if nu != _eruit:
		_eruit = nu
		_doek.queue_redraw()
	_s = 0.0 if _blijft() else _s + minf(delta, 0.5)
	if _om >= 1.0 and _wip.is_empty(): return
	_om = minf(1.0, _om + delta / OM_S)
	for l: String in _wip.keys():
		_wip[l] -= delta
		if _wip[l] <= 0.0: _wip.erase(l)
	_doek.queue_redraw()

## Is het tijd om dicht te gaan?
func klaar() -> bool: return _s > DICHT_S and not _blijft()
func _blijft() -> bool: return leeg != "" or wie_is_eruit.is_valid() and wie_is_eruit.call() != ""

# ------------------------------------------------------------------ tekenen

func _vak(r: Rect2, kleur: Color, hoek := 0) -> void: PixelVak._vorm(_doek.get_canvas_item(), Rect2(r.position * PX, r.size * PX), kleur, hoek)

func _teken() -> void:
	var b := (size / PX).floor()
	var k: Dictionary = BoekBlad.KLEUR
	_vak(Rect2(0, 0, b.x, b.y), KAFT["om"], 3)
	_vak(Rect2(1, 1, b.x - 2.0, b.y - 2.0), KAFT["vol"], 2)
	_vak(Rect2(b.x - RUG, 1, RUG - 1.0, b.y - 2.0), KAFT["rug"], 1)
	for y in range(4, int(b.y) - 5, 6): _vak(Rect2(b.x - RUG + 2.0, y, 1, 3), k["papier"])
	_vak(Rect2(2, 2, b.x - RUG - 2.0, b.y - 4.0), k["rand"], 1)
	_vak(Rect2(2, 2, b.x - RUG - 2.0, b.y - 5.0), k["papier"], 1)
	for i in PER - 1: for y in range(6, int(b.y) - 8, 4): _vak(Rect2(roundf(_cel[i].position.x / PX), y, 1, 2), k["vouw"])      # tussen twee plekjes een stippellijn: zo lees je geen woord
	_teken_hoekje(b.y)
	var x := lerpf(0.0, size.x, _om)                         # tot hier ligt de nieuwe bladzijde er al
	for i in PER:
		var nr := blz if _cel[i].position.x + _stap * 0.5 < x or _om >= 1.0 else _was
		if i < op(nr).size(): _teken_letter(op(nr)[i], _cel[i].position + _cel[i].size * 0.5)
	if _om < 1.0:                                            # en dit is hem, rechtop
		var q := roundf(x / PX)
		_vak(Rect2(q - 5.0, 0, 6, b.y), k["rand"])
		_vak(Rect2(q - 4.0, 1, 4, b.y - 2.0), k["hokje"])

func _teken_hoekje(hoog: float) -> void:
	var k: Dictionary = BoekBlad.KLEUR
	var n := 17
	var y0 := hoog - 3.0 - n
	for i in n: _vak(Rect2(2, y0 + i, i + 1.0, 1), k["schaduw"].lerp(k["vouw"], 0.4 + 0.5 * i / n))
	for i in n:
		_vak(Rect2(2.0 + i, y0 + i, n - i, 1), k["rand"] if i == 0 else k["hokje"].lerp(k["vouw"], 0.6 * i / n))
		_vak(Rect2(2.0 + i, y0 + i, 1, 1), k["om"])
	_vak(Rect2(2.0 + n, y0, 1, n), k["rand"])

func _teken_letter(letter: String, midden: Vector2) -> void:
	if letter == leeg:                                       # hier komt hij: een plekje met een stippelrand
		var c := ((midden - Vector2(_stap, size.y) * 0.5) / PX).round()
		var maat := (Vector2(_stap, size.y) / PX).round()
		for x in range(4, int(maat.x) - 5, 4): for y: float in [4.0, maat.y - 6.0]: _vak(Rect2(c + Vector2(x, y), Vector2(2, 1)), INKT["vol"])
		for y in range(5, int(maat.y) - 7, 4): for x: float in [3.0, maat.x - 4.0]: _vak(Rect2(c + Vector2(x, y), Vector2(1, 2)), INKT["vol"])
		return
	var t := TekenVlak.plaat(letter + "_los", 14.0 if letter == "alif" else 17.0) if is_goud(letter) else plaat(letter)
	var x := 1.0 - float(_wip.get(letter, 0.0)) / 0.32
	var s := 1.0 + (0.35 * sin(x * PI) if _wip.has(letter) else 0.0)
	var m := t.get_size() * PX
	_doek.draw_set_transform(midden.round(), 0.0, Vector2(s, s))
	_doek.draw_texture_rect(t, Rect2((-m * 0.5).round(), m), false, Color(1, 1, 1, 1.0 if letter != _eruit else 0.22))
	_doek.draw_set_transform(Vector2.ZERO)

static var _platen := {}
## Een letter in inkt, zoals het kind hem schreef; schreef het hem hier nog nooit, dan zoals het tekenvlak hem voordoet.
## `keer` = zoveel keer zo groot: voor als hij van het papier naar zijn plekje springt.
static func plaat(letter: String, keer := 1) -> ImageTexture:
	var sleutel := hash([letter, keer, _handschrift().get(letter, [])])
	if not _platen.has(sleutel): _platen[sleutel] = ImageTexture.create_from_image(_schrijf(letter, keer))
	return _platen[sleutel]

static func _schrijf(letter: String, keer: int) -> Image:
	var t := letter + "_los"
	var romp: Array = []
	var lijnen: Array = _handschrift().get(letter, [])
	if not lijnen.is_empty(): romp = Schrijver.splits(t, lijnen.map(EigenBord._lees))["romp"].filter(func(l: PackedVector2Array) -> bool: return l.size() > 1)
	if romp.is_empty(): romp = Array(Schrijver.romp(t))
	var gaten: PackedVector2Array = Schrijver.horen(t, romp) if not Schrijver.puntjes(t).is_empty() else PackedVector2Array()
	var k := Schrijver.kader(romp + ([gaten] if not gaten.is_empty() else []))
	var s := minf(0.19, minf((BREED - 5.0) / maxf(k.size.x, 1.0), (HOOG - 5.0) / maxf(k.size.y, 1.0))) * keer
	var om := Vector2i((k.size * s).ceil()) + Vector2i(5, 5) * keer
	var beeld := Image.create_empty(om.x, om.y, false, Image.FORMAT_RGBA8)
	beeld.fill(Color(INKT["diep"], 0.0))
	var stip := func(p: Vector2, r: Rect2i, kleur: Color) -> void: beeld.fill_rect(Rect2i(Vector2i(p.round()) + r.position * keer, r.size * keer).intersection(Rect2i(Vector2i.ZERO, om)), kleur)
	for laag: Array in [["diep", 1], ["vol", 0]]:
		for l: PackedVector2Array in romp: for p in Schrijver.verdeel(l, maxi(2, ceili(Schrijver.lengte(l) * s * 2.0))):
			var hier := (p - k.position) * s + Vector2(1, 1 + laag[1]) * keer
			stip.call(hier, Rect2i(0, 0, 3, 2), INKT[laag[0]])
			stip.call(hier, Rect2i(1, -1, 1, 4), INKT[laag[0]])
	for g in gaten:
		var hier := (g - k.position) * s + Vector2(1, 1) * keer
		stip.call(hier, Rect2i(-1, 0, 5, 3), Schrift.STIJL["goud"]["rand"])
		stip.call(hier, Rect2i(0, -1, 3, 5), Schrift.STIJL["goud"]["rand"])
		stip.call(hier, Rect2i(0, 0, 3, 3), Schrift.STIJL["goud"]["vol"])
	return beeld

# ------------------------------------------------------------------ onderweg naar de tas

## Het boekje, los in beeld: Baba geeft het, en de letters huppen erin.
class Los extends Node2D:
	var open := false:
		set(w):
			open = w
			queue_redraw()
	func _init() -> void:
		z_index = 50
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func hop() -> void:
		var t := create_tween()
		for s: float in [1.12, 0.96, 1.0]: t.tween_property(self, "scale", Vector2.ONE * s, 0.06)
	func _draw() -> void:
		if not open: return Boekje.teken_dicht(self, Vector2.ZERO)
		var vak := func(r: Rect2, kleur: Color, hoek := 0) -> void: PixelVak._vorm(get_canvas_item(), Rect2(r.position * PX, r.size * PX), kleur, hoek)
		vak.call(Rect2(-35, -15, 70, 31), KAFT["om"], 3)
		vak.call(Rect2(-34, -14, 68, 29), KAFT["vol"], 2)
		for kant: float in [-32.0, 1.0]:                     # twee bladzijden, wijd open
			vak.call(Rect2(kant, -16, 31, 29), BoekBlad.KLEUR["rand"], 2)
			vak.call(Rect2(kant, -16, 31, 27), BoekBlad.KLEUR["papier"], 2)
			for y in [-8, -1, 6]: vak.call(Rect2(kant + 4.0, y, 23, 1), BoekBlad.KLEUR["vouw"])
		vak.call(Rect2(-1, -15, 2, 29), KAFT["rug"])

# ------------------------------------------------------------------ dicht, in de tas

static var _dicht := {}
## Zo ligt het in de tas: een klein schrift met een gevlekte kaft. Op het etiket staat hetzelfde woord als op de deur; las het kind dat, dan is het goud.
## `open`, 0 tot 1: het wappert. De kaft klapt om de rug heen (die zit rechts), en eronder zie je de bladzijden.
static func teken_dicht(op_: CanvasItem, midden: Vector2, open := 0.0) -> void:
	var goud := Staat.keer_gelezen(WOORD) > 0
	if not _dicht.has(goud): _dicht[goud] = ImageTexture.create_from_image(_dichte_plaat(goud))
	var m: Vector2 = _dicht[goud].get_size() * PX
	var hier := (midden - m * 0.5).round()
	if open <= 0.0: return op_.draw_texture_rect(_dicht[goud], Rect2(hier, m), false)
	for q: Array in [[Rect2(1, 2, 33, 27), "rand"], [Rect2(2, 2, 30, 25), "papier"]]: PixelVak._vorm(op_.get_canvas_item(), Rect2(hier + q[0].position * PX, q[0].size * PX), BoekBlad.KLEUR[q[1]], 2)
	for y in [8, 14, 20]: op_.draw_rect(Rect2(hier + Vector2(6, y) * PX, Vector2(20, 1) * PX), BoekBlad.KLEUR["vouw"])
	var smal := m.x * (1.0 - 0.8 * open)
	op_.draw_texture_rect(_dicht[goud], Rect2(hier + Vector2(m.x - smal, -6.0 * open), Vector2(smal, m.y)), false)

static func _dichte_plaat(goud: bool) -> Image:
	const B := Vector2i(35, 31)
	var beeld := Image.create_empty(B.x, B.y, false, Image.FORMAT_RGBA8)
	var vak := func(x: int, y: int, b: int, h: int, kleur: Color) -> void: beeld.fill_rect(Rect2i(x, y, b, h), kleur)
	vak.call(1, 0, B.x - 2, B.y, KAFT["om"])
	vak.call(0, 1, B.x, B.y - 2, KAFT["om"])
	vak.call(1, B.y - 4, B.x - 2, 2, BoekBlad.KLEUR["papier"])
	vak.call(1, 1, B.x - 2, B.y - 5, KAFT["vol"])
	var lot := RandomNumberGenerator.new()
	lot.seed = 4
	for i in 46: vak.call(lot.randi_range(1, B.x - 9), lot.randi_range(1, B.y - 6), lot.randi_range(1, 3), 1, KAFT["licht" if i % 2 == 0 else "diep"])
	vak.call(1, 1, B.x - 2, 1, KAFT["licht"])
	vak.call(B.x - 6, 1, 5, B.y - 5, KAFT["rug"])
	for y in range(3, B.y - 6, 5): vak.call(B.x - 4, y, 1, 3, BoekBlad.KLEUR["papier"])
	vak.call(2, 5, B.x - 9, 17, KAFT["om"])
	vak.call(3, 6, B.x - 11, 15, KAFT["etiket" if not goud else "etiket_goud"])
	var s := Streken.van_woord(Woorden.woord(WOORD)) as Streken if not Woorden.woord(WOORD).is_empty() else null
	if s == null: return beeld
	var alles: Array = []                                    # in pennenstreken van een punt dik: uit het lettertype vallen zo klein de dunne stukken weg
	for i in s.lijnen.size(): alles += s.lijnen[i] + s.tekens[i]
	var k := Schrijver.kader(alles)
	var maat := minf((B.x - 14.0) / k.size.x, 12.0 / k.size.y)
	var hier := Vector2(3 + (B.x - 12) * 0.5, 6 + 7.0) - k.get_center() * maat
	var kleur: Color = Schrift.STIJL["goud" if goud else "dof"]["vol" if goud else "diep"]
	for l: PackedVector2Array in alles: for p in Schrijver.verdeel(l, maxi(2, ceili(Schrijver.lengte(l) * maat * 3.0))): vak.call(roundi(hier.x + p.x * maat), roundi(hier.y + p.y * maat), 1, 1, kleur)
	for l: Dictionary in s.letters: for p: Vector2 in l["lichtjes"]: vak.call(roundi(hier.x + p.x * Schrift.HONDERD * maat), roundi(hier.y + p.y * Schrift.HONDERD * maat), 1, 1, kleur)
	return beeld
