# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stadslichtjes
extends Node2D
## De letters op de borden van de stad, 's nachts vanaf het dak gezien (docs/VERHAAL.md, hoofdstukje 5). Eerst is alles donker; komt een letter thuis, dan gaan zijn huizen aan.
## Het werkt op elke plek met `stad` (en `toren.top` en `lucht`) in zijn .json, een ding dat `stad` heet, en letterlicht/<letter>#0 tot #2 in zijn vel: ook bij het tuinhuis.
##   var s := Stadslichtjes.maak(r.wereld, r.kade)       r.kade = dak.json. Hangt zichzelf in het toneel: voor de stad, achter alles wat op het dak staat
##   await s.gaat_aan("baa")                             uit de toren komt een sliert lichtjes, en bij elke Baa in de stad landt er een. Alif en Raa hebben geen lichtje:
##                                                       die worden een voor een goud, van rechts naar links
##   s.zijn_aan(["baa", "noen"])                         meteen, voor wie hier later terugkomt
##   s.raampjes()                                        in verhaal 3: de letters van eerder branden als gewone raampjes (`raampjes` in dak.json)
##   s.punten("baa")                                     waar ze zitten, in kunstpixels van de plek

const VLUCHT := 1.7                    ## s dat een lichtje onderweg is
const NA := 0.17                       ## s na elkaar
const OPKOMEN := 0.35                  ## s tot een letter vol licht geeft
const VONKEN := 16                     ## die vliegen mee en doven
const TOON := [0, 2, 4, 7, 9, 12, 14, 16, 19, 21]

var dak := {}
var _plek := "dak"                   ## hier hangen de plaatjes in
var _aan := {}                         ## letter -> hoe ver elk huis al aan is, 0 tot 1
var _vlucht: Array[Dictionary] = []    ## {van, om, naar, t, na, huis: [letter, nummer] of []}
var _t := 0.0

static func maak(wereld: Scherm, dak_: Dictionary) -> Stadslichtjes:
	var s := Stadslichtjes.new()
	s.dak = dak_
	s._plek = wereld.plek["id"]
	s.z_index = wereld.laag(Vector2(dak_["rand"]["hoofd"][0], dak_["rand"]["hoofd"][1])) - 1 if dak_.has("rand") else wereld.ding("stad")["s"].z_index + 1
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	wereld.toneel().add_child(s)
	return s

func punten(letter: String) -> Array: return dak["stad"].get(letter, []).map(func(p: Array) -> Vector2: return Vector2(p[0], p[1]))
func is_aan(letter: String) -> bool: return _aan.has(letter) and _aan[letter].all(func(d: float) -> bool: return d >= 1.0)

func zijn_aan(letters: Array) -> void:
	for l: String in letters: _aan[l] = punten(l).map(func(_p: Vector2) -> float: return 1.0)
	queue_redraw()

var _ramen: Array = []
func raampjes() -> void:
	_ramen = dak.get("raampjes", [])
	queue_redraw()

func gaat_aan(letter: String) -> void:
	var huizen := punten(letter)
	if Hoofd.rust or huizen.is_empty() or not is_inside_tree(): return zijn_aan([letter])
	_aan[letter] = huizen.map(func(_p: Vector2) -> float: return 0.0)
	var rij := range(huizen.size())
	rij.sort_custom(func(a: int, b: int) -> bool: return huizen[a].x > huizen[b].x)
	if int(Woorden.letter(letter)["puntjes"]) > 0:
		Geluid.speel("lichtjes_sliert")
		var top := Vector2(dak["toren"]["top"][0], dak["toren"]["top"][1])
		var lucht := Rect2(dak["lucht"][0], dak["lucht"][1], dak["lucht"][2], dak["lucht"][3])
		for i in huizen.size() + VONKEN:
			var echt := i < huizen.size()
			var naar: Vector2 = huizen[rij[i % huizen.size()]]
			var om := Vector2(lerpf(top.x, naar.x, 0.55), lucht.position.y + lucht.size.y * (0.12 + 0.1 * sin(i * 2.3)))
			_vlucht.append({"van": top + Vector2.from_angle(i * 2.4) * 7.0, "om": om, "naar": naar if echt else naar + Vector2(sin(i * 1.7) * 14.0, -16.0 - 9.0 * absf(cos(i * 2.9))),
				"t": 0.0, "na": i * NA if echt else (i - huizen.size()) * 0.07, "huis": [letter, rij[i]] if echt else [], "nr": i})
	else:
		for i in rij.size(): _vlucht.append({"t": 0.0, "na": i * NA * 1.3, "huis": [letter, rij[i]], "nr": i})
	while is_inside_tree() and not is_aan(letter): await get_tree().process_frame

func _process(delta: float) -> void:
	_t += delta
	for l: String in _aan: for i in _aan[l].size(): if _aan[l][i] > 0.0: _aan[l][i] = minf(1.0, _aan[l][i] + delta / OPKOMEN)
	for v in _vlucht.duplicate():
		v["t"] += delta
		if v["t"] < v["na"] + (VLUCHT if v.has("van") else 0.0): continue
		_vlucht.erase(v)
		if v["huis"].is_empty(): continue
		_aan[v["huis"][0]][v["huis"][1]] = 0.01
		Geluid.toon("tinkel", TOON[v["nr"] % TOON.size()], -3.0)
	if not _vlucht.is_empty() or not _aan.is_empty(): queue_redraw()

func _draw() -> void:
	for p: Array in _ramen:
		for q: Array in [[-3, -1, 7, 3], [-2, -3, 5, 7], [-4, 0, 9, 1], [-1, -4, 3, 9]]: draw_rect(Rect2(p[0] + q[0], p[1] + q[1], q[2], q[3]), Color(1.0, 0.82, 0.48, 0.09))      # een zacht rondje licht
		draw_rect(Rect2(p[0] - 1, p[1] - 1, 3, 4), Color(1.0, 0.82, 0.48))
		draw_rect(Rect2(p[0] - 1, p[1] - 1, 2, 2), Color(1.0, 0.92, 0.67))
	for l: String in _aan:
		var waar := punten(l)
		for i in waar.size():
			var d: float = _aan[l][i]
			if d <= 0.0: continue
			var k := posmod(int(_t * 2.2 + waar[i].x * 0.7), 9)              # af en toe twinkelt er een
			var q := Platen.ding(_plek, "letterlicht/%s#%d" % [l, k if k < 3 else 0])
			draw_texture(q.tex, waar[i] + q.schuif, Color(1, 1, 1, d))
			if d < 1.0: _ster(waar[i], 1.0 - d, 3)
	for v in _vlucht:
		if not v.has("van") or v["t"] < v["na"]: continue
		var t := clampf((v["t"] - v["na"]) / VLUCHT, 0.0, 1.0)
		var echt: bool = not v["huis"].is_empty()
		for staart in 5 if echt else 1:
			var d := smoothstep(0.0, 1.0, clampf(t - staart * 0.022, 0.0, 1.0))
			var p: Vector2 = v["van"].lerp(v["om"], d).lerp(v["om"].lerp(v["naar"], d), d)
			_ster(p, (1.0 - staart * 0.19) * (1.0 if echt else 0.8 * (1.0 - t * t)), 2 if staart == 0 and echt else 1 if staart < 3 and echt else 0)

## Een lichtje in kunstpixels: een punt, met een kruisje en een zachte gloed eromheen.
func _ster(p: Vector2, a: float, maat: int) -> void:
	p = p.round()
	if maat > 0: for r: Rect2 in [Rect2(p - Vector2(maat + 1, maat), Vector2(maat * 2 + 3, maat * 2 + 1)), Rect2(p - Vector2(maat, maat + 1), Vector2(maat * 2 + 1, maat * 2 + 3))]: draw_rect(r, Color(1.0, 0.86, 0.45, 0.11 * a))
	draw_rect(Rect2(p - Vector2(maat, 0), Vector2(maat * 2 + 1, 1)), Color(1.0, 0.90, 0.58, a))
	draw_rect(Rect2(p - Vector2(0, maat), Vector2(1, maat * 2 + 1)), Color(1.0, 0.90, 0.58, a))
	draw_rect(Rect2(p, Vector2.ONE), Color(1.0, 0.97, 0.84, a))
