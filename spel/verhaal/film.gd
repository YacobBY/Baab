# SPDX-License-Identifier: GPL-3.0-or-later
class_name Film
extends RefCounted
## De film aan het begin, nog geen halve minuut en zonder woorden, op de kade zelf (docs/VERHAAL.md, 0:30). De tijden zijn die van de vier filmgeluiden.
## Nacht: alle borden geven licht en de grote lamp brandt. De lamp knippert en gaat uit; de lichtjes schrikken en vliegen als een zwerm naar de toren.
## Dan ochtend: een sloep vaart de haven in, met een konijn en Stip erin, en die springen aan wal.
##   f.zet_klaar(regie, bootjes)      terwijl het doek nog dicht is      await f.speel()
## Een tik geeft een sterretje. Hij hoort bij het begin: wie het hoofdstukje van voren af aan speelt ziet hem, wie halverwege verdergaat niet.

var r: Regie
var _zwerm: Zwerm
var _rand: ColorRect                   ## donker onder het beeld, op een lange telefoon: daar komt straks de balk
var _lucht := 0.0                      ## zoveel kunstpixels lucht is er boven het beeld te zien
var _scherm := Control.new()
var _boten: Array = []
var _mee: Sprite2D                     ## het konijn en Stip in de sloep
var _tikken := 0

const NACHT := Color(0.42, 0.48, 0.78)
const NACHT_S := 5.6

func zet_klaar(regie: Regie, bootjes: Array) -> void:
	r = regie
	_boten = bootjes
	for b: Bootje in bootjes:                            # ook op hun zeil zit nu nog licht
		b.modulate = NACHT
		b.wakker = true
	var w := r.wereld
	r.paneel.hide()
	_rand = ColorRect.new()
	_rand.name = "filmrand"
	_rand.color = Color("171b38")
	_rand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	w.hang_op(_rand)
	_scherm.gui_input.connect(_op_tik)                   # vangt elke tik: dit is om naar te kijken
	w.hang_op(_scherm)
	r.leg_anders = _leg
	_leg()
	w.toon_ding("sloep", false)
	w.toon_ding("zwerm", false)
	w.toon_ding("schildpad", false)
	for b: String in ["poort", "stad"]: r.wakker(b)
	for b: String in ["poortbord", "stadsbord"]: r.beeld(b, b + "#licht")
	r.beeld("torenlamp", "torenlamp#aan")
	_zwerm = Zwerm.new()
	_zwerm.z_index = 3500
	w.toneel().add_child(_zwerm)
	var top := _punt(r.kade["toren"]["top"])
	_zwerm.begin(_plekken(), top)

## Het beeld onder een grote lucht, tot boven aan het scherm: er ligt nog geen balk, dus er is meer te zien dan straks. Op een lange telefoon blijft er onderin een donkere strook over,
## waar de balk komt. Ook als het toestel draait.
func _leg() -> void:
	var w := r.wereld
	var px := w.size.x / 270.0
	_lucht = minf(maxf(0.0, floorf(w.size.y / px - 360.0)), w.lucht_erbij())
	w.zet_meer(_lucht)
	_leg_rand(_lucht)
	_scherm.position = Vector2.ZERO
	_scherm.size = w.size
	w.zet_vrij(w.size.y)

func _leg_rand(lucht: float) -> void:
	var w := r.wereld
	_rand.position = Vector2(0.0, (360.0 + lucht) * w.size.x / 270.0)
	_rand.size = Vector2(w.size.x, maxf(0.0, w.size.y - _rand.position.y))

func _op_tik(e: InputEvent) -> void:
	if not Scherm.is_tik(e): return
	if not r.op_plek(): return
	_tikken += 1
	Geluid.toon("tinkel", [0, 4, 7, 12, 9, 5][_tikken % 6], -4.0)
	r.wereld.deeltjes().strooi("ster", r.wereld.van_scherm(e.position + _scherm.position), 5, 6.0)

func speel() -> void:
	var w := r.wereld
	var bootjes := _boten
	r.stap("film_nacht")
	r.hoor("film_nacht")
	await r.pauze(NACHT_S)
	r.stap("film_uit")
	r.hoor("film_uit")
	for q: Array in [["aan", 0.35], ["uit", 0.15], ["aan", 0.25], ["uit", 0.1], ["aan", 0.13], ["uit", 0.24], ["aan", 0.23], ["uit", 0.1], ["aan", 0.3], ["uit", 1.75]]:      # samen met het geknetter
		r.beeld("torenlamp", "torenlamp#" + str(q[0]))
		await r.pauze(q[1])
	if not r.op_plek(): return                            # het kind ging weg: dan is de zwerm er misschien al niet meer
	r.stap("film_vlucht")
	r.hoor("film_vlucht")
	_borden_uit()
	for b: Variant in bootjes: if is_instance_valid(b): b.wakker = false
	_zwerm.schrik()
	await r.pauze(5.2)
	if not r.op_plek(): return
	w.toon_ding("zwerm", true)
	_zwerm.weg()
	await r.pauze(1.0)
	if not r.op_plek(): return
	r.stap("film_ochtend")
	r.hoor("film_ochtend")
	w.zet_tijd({"licht": "dag"}, "zacht")
	for b: Variant in bootjes: if is_instance_valid(b): w.create_tween().tween_property(b, "modulate", Color.WHITE, 1.2)
	if is_instance_valid(_rand): w.create_tween().tween_property(_rand, "color", Stijl.PAPIER, 1.2)      # ook onderin wordt het licht: dat is het papier waar straks de balk op ligt
	await r.pauze(2.2)
	await _sloep_komt()
	for b: Variant in bootjes: if is_instance_valid(b):
		b.modulate = Color.WHITE
		b.wakker = false
	_af()
	await r.pauze(0.9)                                   # eerst staan ze op de kade, dan pas begint Stip te praten

func _borden_uit() -> void:
	r.dof_alles()
	for b: String in ["poortbord", "stadsbord"]: r.beeld(b, b)

func _sloep_komt() -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding("sloep", true)
	r.wereld.toon_ding("schildpad", true)
	if Hoofd.rust: return
	_mee = _passagiers()
	var s: Sprite2D = r.wereld.ding("sloep")["s"]
	_mee.position = s.offset - Vector2(RUIM, RUIM)
	s.add_child(_mee)
	r.wereld.toon("sloep", [{"schuif": [96, -16], "ms": 1}, {"schuif": [-96 + AAN.x, 16 + AAN.y], "ms": 5800}])
	await r.pauze(6.1)

const RUIM := 40                       ## zoveel steken ze hoogstens boven en naast de sloep uit
const ZIT := {"speler": Vector2i(24, 22), "maatje": Vector2i(56, 20)}      ## waar hun voeten zijn, in het plaatje van de sloep
const AAN := Vector2(-20, -10)          ## zo ver langs de kade legt de sloep eerst aan: dan is Stip helemaal in beeld, ook haar staart. Springen ze eraf, dan drijft hij naar zijn plek
## Het konijn en Stip zoals ze in de sloep zitten: wat onder de rand valt zie je niet. De rand is waar het bruin van de binnenkant ophoudt.
## Hun koppen steken er helemaal bovenuit, en Stip zit voor de staart van het konijn: het kind ziet hier voor het eerst wie het is.
static var _mee_beeld: Texture2D
static func _passagiers(stip: Vector2i = ZIT["maatje"], konijn: Vector2i = ZIT["speler"]) -> Sprite2D:
	var klaar := Sprite2D.new()
	klaar.centered = false
	klaar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if _mee_beeld == null: _mee_beeld = _teken_passagiers(stip, konijn)
	klaar.texture = _mee_beeld
	return klaar

static func _teken_passagiers(stip: Vector2i, konijn: Vector2i) -> Texture2D:
	var boot := Platen.ding("kade", "sloep#0").tex.get_image()
	var b := boot.get_width()
	var uit := Image.create_empty(b + 2 * RUIM, boot.get_height() + RUIM, false, Image.FORMAT_RGBA8)
	for d: Array in [["konijn", 3, konijn], [Stipje.PLAAT, 3, stip]]:
		var q := Platen.dier(d[0], "rust", d[1])
		var i := q.tex.get_image()
		i.convert(Image.FORMAT_RGBA8)
		uit.blend_rect(i, Rect2i(Vector2i.ZERO, i.get_size()), (d[2] as Vector2i) + Vector2i(q.schuif) + Vector2i(RUIM, RUIM))
	var rand := PackedInt32Array()
	for x in b:
		var laag := -1
		for y in boot.get_height():
			var k := boot.get_pixel(x, y)
			if k.a > 0.9 and k.r > k.b and k.r < 0.85 and k.r - k.g < 0.3: laag = y
		rand.append(laag)
	var binnen := range(b).filter(func(x: int) -> bool: return rand[x] >= 0)
	for x in uit.get_width():
		var laag := rand[clampi(x - RUIM, binnen[0], binnen[-1])]
		for y in range(maxi(0, laag + RUIM + 1), uit.get_height()): uit.set_pixel(x, y, Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(uit)

## Alles klaar voor het verhaal: konijn en Stip springen aan wal, en de balk schuift in beeld.
func _af() -> void:
	if not r.op_plek(): return
	var w := r.wereld
	w.toon_ding("sloep", true)
	w.toon_ding("schildpad", true)
	w.toon_ding("zwerm", true)
	r.beeld("torenlamp", "torenlamp#uit")
	_borden_uit()
	if w.donkerte() != "dag": w.zet_tijd({"licht": "dag"})
	var boot: Vector2 = w.ding_px("sloep") + w.ding("sloep")["s"].offset + AAN
	for id: String in ["speler", "maatje"]:
		var s: Vector2 = w.staplek(id)
		w.zet_dier({"id": id, "plaat": Reis.SPELERS[id], "x": s.x, "z": s.y, "kijkt": w.staplek_kijkt(id, 3)})
		if is_instance_valid(_mee): _spring(w.dier(id), boot + Vector2(ZIT[id]), 0.0 if id == "speler" else 0.14)
		else: w.dier(id).doe("blij", 700)
	if is_instance_valid(_mee):
		_mee.queue_free()
		w.toon("sloep", [{"schuif": [-AAN.x, -AAN.y], "ms": 900}])
	if is_instance_valid(_zwerm): _zwerm.queue_free()
	_scherm.queue_free()
	r.leg_anders = Callable()
	r.einde_film()
	Staat.vlag("zag_film")
	if Hoofd.rust: return _rand.queue_free()
	r.paneel_komt(_lucht, _leg_rand)                         # de balk duwt het beeld omhoog, tot het ligt waar het hoort
	var rand := _rand
	w.create_tween().tween_callback(func() -> void: if is_instance_valid(rand): rand.queue_free()).set_delay(0.55)

## Met een boog uit de sloep de kade op. Stip springt zoals ze altijd springt.
func _spring(n: Node2D, van: Vector2, na: float) -> void:
	var weg: Vector2 = van - n.voet()
	var kijkt: int = n.kijkt
	n.draai(3)                                           # met hun neus naar de kade
	n.offset_lucht = weg
	var t := n.create_tween()
	t.tween_interval(na)
	t.tween_callback(r.hoor.bind("zwiep", -6.0))
	t.tween_method(func(d: float) -> void:
		n.offset_lucht = weg * (1.0 - d) - Vector2(0.0, sin(d * PI) * 26.0)
		if Hup.kan(n.plaat): n.houding = Hup.beeld(d), 0.0, 1.0, 0.45)
	t.tween_callback(func() -> void:
		n.offset_lucht = Vector2.ZERO
		n.houding = ""
		n.draai(kijkt)
		r.hoor("plof", -6.0)
		n.doe("blij", 700))

func _punt(p: Array) -> Vector2: return Vector2(p[0], p[1])

## Waar in de nacht lichtjes zitten: precies op de puntjes van de borden, en op het zeil van Baa.
func _plekken() -> Array[Vector2]:
	var uit: Array[Vector2] = []
	uit.append_array(r.lichtjes_op_borden())
	for b: Bootje in _boten: if b.letter == "baa": uit.append(b.zeil() + Vector2(0, 7))
	return uit

## Een zwerm lichtjes: eerst elk op zijn letter, dan samen naar de top van de toren.
class Zwerm extends Node2D:
	var _p: Array[Vector2] = []
	var _van: Array[Vector2] = []
	var _na: Array[float] = []
	var _top := Vector2.ZERO
	var _t := -1.0                       ## -1 = nog rustig
	var _klok := 0.0
	var _dooft := 1.0

	func begin(plekken: Array[Vector2], top: Vector2) -> void:
		var lot := RandomNumberGenerator.new()
		lot.seed = 5
		_top = top
		for k in 5: for p in plekken: _van.append(p if k == 0 else p + Vector2(lot.randf_range(-5, 5), lot.randf_range(-4, 4)))
		for i in _van.size():
			_p.append(_van[i])
			_na.append(lot.randf_range(0.0, 1.5) if i >= plekken.size() else lot.randf_range(0.0, 0.5))

	func schrik() -> void: _t = 0.0
	func weg() -> void: create_tween().tween_property(self, "_dooft", 0.0, 0.8)

	func _process(delta: float) -> void:
		_klok += delta
		if _t >= 0.0: _t += delta
		queue_redraw()

	func _draw() -> void:
		for i in _van.size():
			var p := _van[i]
			var t := clampf((_t - 0.15 - _na[i]) / 2.4, 0.0, 1.0) if _t >= 0.0 else 0.0
			if i >= _van.size() / 5 and t <= 0.0: continue                       # de meeste komen pas te voorschijn als ze opvliegen
			if _t >= 0.0 and t <= 0.0: p += Vector2(sin(_klok * 40.0 + i) * 1.2, -absf(sin(_t * 14.0)) * 3.0)      # ze schrikken
			if t > 0.0:
				var d := t * t * (3.0 - 2.0 * t)
				var om := Vector2.from_angle(_klok * 1.9 + i * 0.7) * (9.0 + (i % 5) * 3.0) * Vector2(1.0, 0.7)
				var hoog := Vector2((p.x + _top.x) * 0.5 + sin(i * 2.1) * 26.0, minf(p.y, _top.y) - 14.0 + sin(i * 1.3) * 18.0)
				p = p.lerp(hoog, d).lerp(hoog.lerp(_top + om, d), d)
			p = p.round()
			var a := _dooft * (0.75 + 0.25 * sin(_klok * 5.0 + i * 1.7))
			draw_rect(Rect2(p - Vector2(2, 2), Vector2(5, 5)), Color(1.0, 0.86, 0.45, 0.22 * a))
			draw_rect(Rect2(p - Vector2(1, 0), Vector2(3, 1)), Color(1.0, 0.92, 0.62, a))
			draw_rect(Rect2(p - Vector2(0, 1), Vector2(1, 3)), Color(1.0, 0.92, 0.62, a))
