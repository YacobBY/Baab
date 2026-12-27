# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Het raam van de werkplaats van dichtbij, in de laatste nacht (docs/VERHAAL-7.md, hoofdstukje 5, stap 7). In de kamer is het raam te klein om er iets in te lezen. Hier zie je de haven zoals je
## haar vanuit je bed ziet: de toren met zijn lamp, achtentwintig bootjes, en drie plankjes aan een touw, onder elkaar: toesbihoena, 'alaa, chajr.
##   const Havenraam := preload("res://plekken/werkplaats/havenraam.gd")
##   var h := await Havenraam.open(r)       in de werkplaats. De plankjes hangen er al, in het donker
##   await h.lamp_langs()                   de lamp glijdt langs het raam, en een voor een lichten ze op
##   await r.tik("raam")                    een tik op een plankje, op het touw, of waar dan ook, is een tik op `raam`
##   h.wijs(0)                              dit plankje komt even naar je toe (0, 1 of 2), voor r.lees("toesbihoena", true) en r.lees("alaa_chajr")
##   await h.zegt_na()                      de haven zegt het na: er gaat een golfje door de bootjes
##   await h.dicht()                        terug naar de kamer; de drie plankjes blijven aan (Werknacht7.raam(r, 3))

const WOORDEN := ["toesbihoena", "alaa", "chajr"]
const ZICHT := Vector2(230, 250)       ## zo groot is het gat (nacht7.gd)
const PLANK := Vector2(150, 42)
const PLANKX := 137.0                  ## het midden van de plankjes, in het raam
const PLANKY := [31.0, 84.0, 137.0]
const LAMP := Vector2(34, 46)
const RIJEN := [[189.0, 10], [205.0, 9], [221.0, 9]]
const ALFABET := ["alif", "baa", "taa", "thaa", "djiem", "haa_dik", "chaa", "daal", "dhaal", "raa", "zaaj", "sien", "sjien", "saad", "daad", "taa_dik", "dhaa_dik", "ajn", "ghajn", "faa", "qaaf", "kaaf", "laam", "miem", "noen", "haa", "waaw", "jaa"]      ## zoals ze op de kade liggen (kade.json, nacht7)
const KOMT_S := 0.5
const LANGS_S := 2.6

var r: Regie
var aan := 0                           ## zoveel plankjes geven licht
var _t := 0.0
var _langs := -1.0                     ## 0 tot 1: de lamp glijdt langs
var _hup := {}                         ## bootje -> s
var _wijst := [9.0, 9.0, 9.0]
var _letters: Array[Opschrift] = []
var _hoek := Vector2.ZERO              ## linksboven van het gat, in kunstpixels van de plek

static func open(regie: Regie) -> Control:
	var h: Control = load("res://plekken/werkplaats/havenraam.gd").new()
	h.r = regie
	h.name = "havenraam"
	h.z_index = 4010                    # voor alles wat er in de kamer staat en hangt, ook voor de letters op de borden
	h.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	h.position = Vector2(-60, -200)
	h.size = Vector2(390, 760)
	if not regie.op_plek(): return h
	for i in 3:
		var o := Opschrift.maak(WOORDEN[i], {"midden": [0, 0], "breed": PLANK.x, "hoog": PLANK.y, "helling": 0, "heel": true})
		o.z_index = 1
		h.add_child(o)
		h._letters.append(o)
	h._meet()
	regie.wereld.toneel().add_child(h)
	await h._zacht(0.0, 1.0)
	return h

func lamp_langs() -> void:
	if not is_inside_tree(): return
	r.hoor("lamp_langs")
	if Hoofd.rust: _langs = 1.0
	else:
		_langs = 0.0
		var t := create_tween()
		t.tween_property(self, "_langs", 1.0, LANGS_S)
	var hier := [self]
	for i in 3:
		await r.tot(func() -> bool: return not is_instance_valid(hier[0]) or _langs >= 0.42 + 0.16 * i, LANGS_S + 1.0)
		if not is_inside_tree() or r.gestopt: return
		aan = maxi(aan, i + 1)
		_letters[i].wakker(true)
		_wijst[i] = 0.3
		Geluid.toon("plankje_aan", [0, 4, 7][i])
		r.beeld("raam", "raam7#%d" % aan)
	await r.tot(func() -> bool: return not is_instance_valid(hier[0]) or _langs >= 1.0, LANGS_S + 1.0)

func wijs(i: int) -> void:
	if not is_inside_tree(): return
	_wijst[clampi(i, 0, 2)] = 0.0
	r.hoor("klop", -8.0)

func zegt_na() -> void:
	for i in 28:
		if not is_inside_tree() or r.gestopt: return
		_hup[i] = 0.0
		await r.pauze(0.05)
	await r.pauze(0.5)

func dicht() -> void:
	if not is_inside_tree(): return
	await _zacht(1.0, 0.0)
	if is_instance_valid(self): queue_free()

func _zacht(van: float, naar: float) -> void:
	modulate.a = naar
	if Hoofd.rust: return
	modulate.a = van
	var t := create_tween()
	t.tween_property(self, "modulate:a", naar, KOMT_S)
	await r.tot(func() -> bool: return not t.is_running(), 1.5)

## Het raam hangt in het midden van wat er in beeld is. Op een lage tablet valt er boven en onder een randje van af; de plankjes en de bootjes passen altijd.
func _meet() -> void:
	if not is_instance_valid(r) or not r.op_plek(): return
	var top: float = r.wereld.van_scherm(Vector2.ZERO).y
	var eind: float = r.wereld.van_scherm(Vector2(0, r.paneel.position.y)).y
	_hoek = Vector2(20, roundf((top + eind) * 0.5 - ZICHT.y * 0.5 + (2.0 if eind - top > 262.0 else 0.0)))
	for i in _letters.size(): _letters[i].position = _midden(i) - position

func _midden(i: int) -> Vector2:
	var u: float = clampf(_wijst[i] / 0.9, 0.0, 1.0)
	return (_hoek + Vector2(PLANKX + sin(_t * 0.7 + i) * 0.6, PLANKY[i] - sin(u * PI) * 5.0)).round()

func _process(delta: float) -> void:
	_t += delta
	for i in 3: _wijst[i] += delta
	for i: int in _hup.keys():
		_hup[i] += delta
		if _hup[i] > 0.5: _hup.erase(i)
	_meet()
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if not Scherm.is_tik(e): return
	accept_event()
	var p := (e.position as Vector2) + position
	for i in 3: if Rect2(_midden(i) - PLANK * 0.5, PLANK).grow(6.0).has_point(p): wijs(i)
	if r.op_plek(): r.wereld.getikt.emit("raam")

func plank_vlak(i: int) -> Rect2: return Rect2(_midden(i) - PLANK * 0.5, PLANK)

func _plaat(q: Platen.Plaat, p: Vector2, tint := Color.WHITE) -> void: if q != null: draw_texture(q.tex, (p - position + q.schuif).round(), tint)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.07, 0.07, 0.17, 0.90))
	_plaat(Platen.ding("werkplaats", "havenzicht7"), _hoek)
	_baan()
	# het touw, en de plankjes eraan
	var touw := Color("#7A6288")
	for x: float in [PLANKX - 61.0, PLANKX + 61.0]: draw_rect(Rect2((_hoek + Vector2(x, 0)).round() - position, Vector2(2, PLANKY[2])), touw)
	var nr := 0
	for rij: Array in RIJEN: for k: int in rij[1]:
		var q := Platen.ding("kade", "vlootje7/" + ALFABET[nr])
		var x := 219.0 - k * 22.0 - (11.0 if rij[1] == 9 else 0.0)
		var op := roundf(sin(_t * 1.1 + nr * 2.2) * 0.7) - (roundf(sin(_hup[nr] / 0.5 * PI) * 5.0) if _hup.has(nr) else 0.0)
		_plaat(q, _hoek + Vector2(x, float(rij[0]) + op))
		nr += 1
	for i in 3: _plaat(Platen.ding("werkplaats", "plankje7#licht" if i < aan else "plankje7"), _midden(i))
	_plaat(Platen.ding("werkplaats", "havenlijst7"), _hoek)

## De baan licht van de toren: hij komt van opzij, glijdt langs het raam, en gaat verder. Alleen binnen het gat.
func _baan() -> void:
	var u := _langs if _langs >= 0.0 and _langs < 1.0 else -1.0
	var hoek := lerpf(-0.95, 1.15, u) if u >= 0.0 else -0.25 + 0.12 * sin(_t * 0.5)
	var sterk := 0.42 if u >= 0.0 else 0.20
	for x in range(8, int(ZICHT.x - LAMP.x), 2):
		var half := 2.0 + x * 0.17
		var y := LAMP.y + tan(hoek) * x
		var van := clampf(y - half, 0.0, ZICHT.y)
		var tot := clampf(y + half, 0.0, ZICHT.y)
		if tot <= van: continue
		var a := sterk * (1.0 - x / 300.0)
		draw_rect(Rect2((_hoek - position + Vector2(LAMP.x + x, roundf(van))), Vector2(2, roundf(tot - van))), Color(1.0, 0.92, 0.66, a))
