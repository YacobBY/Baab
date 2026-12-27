# SPDX-License-Identifier: GPL-3.0-or-later
class_name LampZee
extends Node2D
## De nacht vanuit de lamp van de toren (docs/VERHAAL-7.md, hoofdstukje 5): de hemel, de zee, en de stad als een rij zwarte daken. Bij elke letter schijnt er een straat aan, en staat hij even op elk huis
## van die straat. Is het liedje uit, dan straalt alles. Hoort bij ui/lampvlak.gd; alle maten zijn kunstpixels.
## Is de plek `lamp` er (gereedschap/kunst/plekken/lamp), dan is het haar stad en haar zee, met haar raampjes: zo verspringt er niets als het spelletje opkomt. Anders een eenvoudige rij daken.

const LUCHT := [Color("0b0d2a"), Color("121540"), Color("1b2056"), Color("29306b"), Color("3b437f")]
const ZEE := {"ver": Color("26407c"), "vol": Color("1a2c60"), "diep": Color("121f49")}
const HUIS := [Color("0d1030"), Color("131741"), Color("191e4e")]
const RAAM := Color("ffce6b")
const HUIZEN := 21
const WAL := 167.0                    ## de rij van plekken/lamp/avond.png waar de stad het water raakt
const ZEE_TOT := 230.0                 ## en waar daar de vensterbank begint

var _m := Vector2(270, 360)
var _licht_p := Vector2(135, 110)
var _r := 100.0
var _einder := 200.0
var _vast := Node2D.new()              ## wat nooit beweegt: een keer getekend
var _ramen := Node2D.new()             ## en dit alleen als er een straat bij komt
var _huis: Array = []                  ## {x, b, h, laag, ramen: [Vector2]}
var _aan := {}                         ## huis -> s sinds het aanging
var _letter := ""
var _letter_s := 0.0
var _straat := 0
var _t := 0.0
var _kleur := Color.WHITE
var _sterk := 0.0
var _x := 135.0
var _feest := 0.0
var _alles := false
var _plek := {}                        ## lamp.json; leeg = de plek is er niet
var _s := 1.0                          ## zoveel is een beeldpunt van de plek hier

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_vast.draw.connect(_teken_vast)
	_ramen.draw.connect(_teken_ramen)
	for n: Node2D in [_vast, _ramen]:
		n.show_behind_parent = true
		add_child(n)

func zet(m: Vector2, licht_: Vector2, r: float, top: float) -> void:
	_m = m
	_licht_p = licht_
	_r = r
	_einder = top - 34.0
	_huis.clear()
	if ResourceLoader.exists("res://plekken/lamp/avond.png") and _plek.is_empty(): _plek = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/lamp/lamp.json"))
	_s = _m.x / 270.0
	if not _plek.is_empty():
		_van_de_plek()
		return
	var lot := RandomNumberGenerator.new()
	lot.seed = 28
	for i in HUIZEN:                                         # de stad ligt aan de einder, met een baai in het midden; een straat is een laag daken
		var laag := i % 3
		var kant := i % 2
		var ver := (i / 2) / float(HUIZEN / 2)
		var x := lerpf(-6.0, _m.x * 0.36, ver) if kant == 0 else lerpf(_m.x + 6.0, _m.x * 0.66, ver)
		var h := roundf(lerpf(40.0, 15.0, ver) + lot.randf_range(-4, 6) - laag * 5.0)
		var b := roundf(lot.randf_range(19, 27))
		var ramen: Array = []
		for k in 2: ramen.append(Vector2(x - b * 0.5 + 4.0 + k * (b - 11.0), -h + 9.0 + lot.randi_range(0, 4)).round())
		_huis.append({"x": roundf(x), "b": b, "h": h, "laag": laag, "ramen": ramen, "nr": i})
	_huis.sort_custom(func(a: Dictionary, c: Dictionary) -> bool: return a["laag"] > c["laag"])
	_vast.queue_redraw()
	_ramen.queue_redraw()

## Zeven straten met de raampjes van de plek. `boven`: hier staat de letter even, boven het hoogste raam aan elke kant van de straat.
func _van_de_plek() -> void:
	for nr in _plek["straten"].size():
		var rij: Array = _plek["straten"][nr].map(func(q: Array) -> Vector2: return _hier(Vector2(q[0], q[1])))
		rij.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y < b.y)
		var boven: Array = [rij[0]]
		for p: Vector2 in rij: if boven.size() < 2 and absf(p.x - rij[0].x) > 24.0: boven.append(p)
		_huis.append({"nr": nr, "raampjes": rij, "boven": boven.filter(func(p: Vector2) -> bool: return p.x > 14.0 and p.x < _m.x - 14.0)})
	_vast.queue_redraw()
	_ramen.queue_redraw()

## Van een punt op de plek naar hier.
func _hier(p: Vector2) -> Vector2: return Vector2(p.x * _s, _einder + 3.0 + (p.y - WAL) * _s)

## Een letter erbij: hij staat even op de huizen van de volgende straat, en daarna blijft het daar licht.
func stap(letter: String, nr: int, k: Color) -> void:
	_letter = letter
	_letter_s = 0.0
	_kleur = k
	_straat = nr % 7
	for h: Dictionary in _huis: if h["nr"] % 7 == _straat and not _aan.has(h["nr"]): _aan[h["nr"]] = _t
	_ramen.queue_redraw()

func alles_aan() -> void:
	_alles = true
	for h: Dictionary in _huis: if not _aan.has(h["nr"]): _aan[h["nr"]] = _t
	_ramen.queue_redraw()

func schijnsel(k: Color, sterk: float, x: float, feest: float) -> void:
	_kleur = k
	_sterk = sterk
	_x = x
	_feest = feest

func _process(dt: float) -> void:
	_t += dt
	_letter_s += dt
	queue_redraw()

func _teken_vast() -> void:
	if not _plek.is_empty():
		_vast.draw_rect(Rect2(0, 0, _m.x, _einder), LUCHT[0])
		_vast.draw_rect(Rect2(0, _einder, _m.x, _m.y - _einder), ZEE["diep"])
		_vast.draw_texture_rect_region(Platen.beeld("lamp", "avond"), Rect2(_hier(Vector2.ZERO), Vector2(270, ZEE_TOT) * _s), Rect2(0, 0, 270, ZEE_TOT))
		if _hier(Vector2.ZERO).y > 0.0: _vast.draw_rect(Rect2(0, 0, _m.x, _hier(Vector2.ZERO).y + 1.0), Color("0b0d2a"))
		return
	var n := LUCHT.size()
	for i in n:                                              # banden lucht, met een korrelige rand
		var y0 := roundf(_einder * pow(i / float(n), 0.85))
		var y1 := roundf(_einder * pow((i + 1) / float(n), 0.85))
		_vast.draw_rect(Rect2(0, y0, _m.x, y1 - y0 + 1.0), LUCHT[i])
		if i > 0: for x in range(0, int(_m.x), 4): _vast.draw_rect(Rect2(x + (i % 2) * 2, y0 - 2.0, 2, 2), LUCHT[i])
	_vast.draw_rect(Rect2(0, _einder, _m.x, _m.y - _einder), ZEE["vol"])
	_vast.draw_rect(Rect2(0, _einder, _m.x, 5), ZEE["ver"])
	_vast.draw_rect(Rect2(0, _einder + 40.0, _m.x, _m.y), ZEE["diep"])
	for h: Dictionary in _huis:                              # de huizen staan met hun voeten in het donker van de kade
		var v := Rect2(h["x"] - h["b"] * 0.5, _einder - h["h"] + 3.0, h["b"], h["h"])
		_vast.draw_rect(v, HUIS[h["laag"]])
		_vast.draw_rect(Rect2(v.position - Vector2(1, 2), Vector2(v.size.x + 2.0, 2)), HUIS[h["laag"]])
		if h["nr"] % 4 == 1: _vast.draw_rect(Rect2(v.position + Vector2(4, -7), Vector2(4, 6)), HUIS[h["laag"]])      # een schoorsteen
	for kant: float in [0.0, 1.0]: _vast.draw_rect(Rect2(0.0 if kant == 0.0 else _m.x * 0.6, _einder + 1.0, _m.x * 0.4, 3), Color("0a0c26"))

func _teken_ramen() -> void:
	if not _plek.is_empty():
		for q: Array in _plek["boot"]["thuis"]:              # de vierentwintig in de haven
			var p := (_hier(Vector2(q[0], q[1]))).round()
			_ramen.draw_rect(Rect2(p + Vector2(0, 2), Vector2(1, 8)), Color(0.42, 0.38, 0.54))
			_ramen.draw_rect(Rect2(p + Vector2(-3, 10), Vector2(7, 2)), Color(0.10, 0.09, 0.22))
			_ramen.draw_rect(Rect2(p - Vector2(2, 2), Vector2(5, 5)), Color(1.0, 0.8, 0.4, 0.18))
			_ramen.draw_rect(Rect2(p - Vector2(1, 0), Vector2(3, 1)), Color(1.0, 0.86, 0.5))
			_ramen.draw_rect(Rect2(p - Vector2(0, 1), Vector2(1, 3)), Color(1.0, 0.95, 0.76))
		for h: Dictionary in _huis: if _aan.has(h["nr"]): for p: Vector2 in h["raampjes"]:
			_ramen.draw_texture_rect(TekenLicht.gloed(), Rect2(p - Vector2(7, 7), Vector2(14, 15)), false, Color(1.0, 0.75, 0.35, 0.5))
			_ramen.draw_rect(Rect2((p - Vector2(1, 1) * _s).round(), (Vector2(2, 3) * _s).round()), RAAM)
		return
	for h: Dictionary in _huis:
		var brandt: bool = _aan.has(h["nr"])
		for p: Vector2 in h["ramen"]:
			var q := Vector2(p.x, _einder + p.y + 3.0)
			if brandt: _ramen.draw_texture_rect(TekenLicht.gloed(), Rect2(q - Vector2(6, 6), Vector2(16, 17)), false, Color(1.0, 0.75, 0.35, 0.5))
			_ramen.draw_rect(Rect2(q, Vector2(4, 5)), RAAM if brandt else Color("242a5c"))

func _draw() -> void:
	for i in 46:                                             # sterren; als alles straalt twinkelen ze door elkaar
		var p := Vector2(fposmod(i * 61.8034 + 9.0, _m.x), fposmod(i * 37.71, _einder - 34.0)).round()
		var a := 0.35 + 0.35 * sin(_t * (1.0 + (i % 5) * 0.4) * (3.0 if _feest > 0.0 else 1.0) + i)
		draw_rect(Rect2(p, Vector2(2, 2) if i % 7 == 0 else Vector2.ONE), Color(1.0, 0.97, 0.85, a))
	for i in 30:                                             # de zee: strepen die langzaam schuiven, en in het licht van de lamp gloeien
		var y := _einder + 3.0 + pow(i / 30.0, 1.3) * (_m.y - _einder - 8.0)
		var x := fposmod(i * 47.0 + sin(_t * 0.5 + i) * 9.0, _m.x)
		var in_het_licht := clampf(1.0 - absf(x - _x) / (30.0 + (y - _einder) * 0.9), 0.0, 1.0) * _sterk
		draw_rect(Rect2(roundf(x) - 6.0, roundf(y), 10 + i % 9, 1), ZEE["ver"].lightened(0.12).lerp(_kleur, in_het_licht))
	for i in 16:                                             # de weg van licht op het water
		var y := _einder + 3.0 + i * 4.2
		var b := (7.0 + i * 3.1) * (0.75 + 0.25 * sin(_t * 3.0 + i * 1.9))
		draw_rect(Rect2(roundf(_x - b * 0.5 + sin(_t * 1.7 + i * 2.4) * 3.0), roundf(y), roundf(b), 1), Color(_kleur.lerp(Color.WHITE, 0.4), 0.65 * maxf(_sterk, minf(1.0, _feest))))
	_teken_boten()
	if _letter != "" and _letter_s < 1.6 and _feest <= 0.0:
		for h: Dictionary in _huis: if h.has("boven") and h["nr"] == _straat: for p: Vector2 in h["boven"]: _klein(p - Vector2(0, 14.0 + 3.0 * minf(1.0, _letter_s * 6.0)), clampf(minf(_letter_s * 8.0, (1.6 - _letter_s) * 3.0), 0.0, 1.0))
		for h: Dictionary in _huis: if h.has("x") and h["nr"] % 7 == _straat and h["x"] > 14.0 and h["x"] < _m.x - 14.0: _klein(Vector2(h["x"], _einder - h["h"] - 13.0 - 3.0 * minf(1.0, _letter_s * 6.0)), clampf(minf(_letter_s * 8.0, (1.6 - _letter_s) * 3.0), 0.0, 1.0))
	if _feest > 0.0:                                         # alles tegelijk: drie banen licht zwaaien over de zee
		for k in 3:
			var a := sin(_t * 1.1 + k * 2.1) * 0.9
			var van := Vector2(_m.x * 0.5, _m.y - 90.0)
			for d in range(20, 260, 4):
				var p := van + Vector2(sin(a), -cos(a)) * d
				if p.y > 0.0 and p.y < _einder: draw_rect(Rect2(roundf(p.x - d * 0.07), roundf(p.y), roundf(d * 0.14), 4), Color(LampBeeld.kleur(int(_t * 5.0) + k * 9, 0.3), 0.13 * minf(1.0, _feest)))

## Op zee zoeken er nog vier: hun lantaarn wiegt.
func _teken_boten() -> void:
	for i in 4:
		var p := Vector2(_m.x * [0.42, 0.55, 0.47, 0.61][i], _einder + 5.0 + [2, 7, 15, 20][i] + sin(_t * 1.2 + i * 1.7)).round()
		draw_texture_rect(TekenLicht.gloed(), Rect2(p - Vector2(7, 9), Vector2(14, 14)), false, Color(1.0, 0.8, 0.45, 0.55))
		draw_rect(Rect2(p - Vector2(3, 0), Vector2(7, 1)), Color("0a0c26"))
		draw_rect(Rect2(p - Vector2(2, -1), Vector2(5, 1)), Color("0a0c26"))
		draw_rect(Rect2(p - Vector2(0, 3), Vector2(1, 2)), Color("ffe9a6"))

## Een kleine letter van licht op een dak, in pennenstreken van twee dik.
func _klein(m: Vector2, a: float) -> void:
	var teken := _letter + "_los"
	if not Schrijver.bron().has(teken): return
	var k := LetterWissel.kader(_letter, "los")
	var s := minf(0.17, minf(20.0 / k.size.x, 20.0 / k.size.y))
	draw_texture_rect(TekenLicht.gloed(), Rect2(m - Vector2(15, 15), Vector2(30, 30)), false, Color(_kleur, 0.5 * a))
	for l in Schrijver.romp(teken): for p in Schrijver.verdeel(l, clampi(ceili(Schrijver.lengte(l) * s), 2, 40)): draw_rect(Rect2((m + (p - k.get_center()) * s).round(), Vector2(2, 2)), Color(1.0, 0.97, 0.84, a))
	for p in Schrijver.puntjes(teken): draw_rect(Rect2((m + (p - k.get_center()) * s).round() - Vector2(0, 1), Vector2(2, 2)), Color(1.0, 0.82, 0.35, a))
