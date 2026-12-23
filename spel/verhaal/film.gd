# SPDX-License-Identifier: GPL-3.0-or-later
class_name Film
extends RefCounted
## De film aan het begin, een halve minuut en zonder woorden, op de kade zelf (docs/VERHAAL.md, 0:30). De tijden zijn die van de vier filmgeluiden.
## Nacht: alle borden geven licht en de grote lamp brandt. De lamp knippert en gaat uit; de lichtjes schrikken en vliegen als een zwerm naar de toren.
## Dan ochtend: een sloep vaart de haven in, met een konijn en een springmuis erin.
## Wie hem al eens zag mag hem met een tik overslaan.

var r: Regie
var _sla_over := false
var _zwerm: Zwerm
var _rand := ColorRect.new()
var _scherm := Control.new()

const NACHT := Color(0.42, 0.48, 0.78)

func speel(regie: Regie, bootjes: Array) -> void:
	r = regie
	for b: Bootje in bootjes:                            # ook op hun zeil zit nu nog licht
		b.modulate = NACHT
		b.wakker = true
	var w := r.wereld
	r.paneel.hide()
	_rand.color = Color("232a52")
	_rand.position = Vector2(0.0, 360.0 * w.size.x / 270.0)
	_rand.size = Vector2(w.size.x, maxf(0.0, w.size.y - _rand.position.y))
	w.hang_op(_rand)
	_scherm.size = w.size                                # vangt elke tik: dit is om naar te kijken
	_scherm.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed and Staat.heeft("film_gezien"): _sla_over = true)
	w.hang_op(_scherm)
	w.zet_vrij(w.size.y)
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
	r.stap("film_nacht")
	Geluid.speel("film_nacht")
	await _tel(9.2)
	r.stap("film_uit")
	Geluid.speel("film_uit")
	for q: Array in [["aan", 0.35], ["uit", 0.15], ["aan", 0.25], ["uit", 0.1], ["aan", 0.13], ["uit", 0.24], ["aan", 0.23], ["uit", 0.1], ["aan", 0.3], ["uit", 1.75]]:      # samen met het geknetter
		r.beeld("torenlamp", "torenlamp#" + str(q[0]))
		await _tel(q[1])
	r.stap("film_vlucht")
	Geluid.speel("film_vlucht")
	_borden_uit()
	for b: Variant in bootjes: if is_instance_valid(b): b.wakker = false
	_zwerm.schrik()
	await _tel(5.2)
	if r.op_plek(): w.toon_ding("zwerm", true)
	_zwerm.weg()
	await _tel(1.0)
	r.stap("film_ochtend")
	Geluid.speel("film_ochtend")
	if r.op_plek():
		w.zet_tijd({"licht": "dag"}, "zacht")
		for b: Variant in bootjes: if is_instance_valid(b): w.create_tween().tween_property(b, "modulate", Color.WHITE, 1.2)
	await _tel(2.2)
	await _sloep_komt()
	for b: Variant in bootjes: if is_instance_valid(b):
		b.modulate = Color.WHITE
		b.wakker = false
	_af()

func _borden_uit() -> void:
	r.dof_alles()
	for b: String in ["poortbord", "stadsbord"]: r.beeld(b, b)

func _sloep_komt() -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding("sloep", true)
	r.wereld.toon_ding("schildpad", true)
	if _sla_over: return
	r.wereld.toon("sloep", [{"schuif": [96, -16], "ms": 1}, {"schuif": [-96, 16], "ms": 5800}])
	await _tel(6.4)

## Alles klaar voor het verhaal: konijn en Stip stappen aan wal.
func _af() -> void:
	if not r.op_plek(): return
	var w := r.wereld
	w.toon_ding("sloep", true)
	w.toon_ding("schildpad", true)
	w.toon_ding("zwerm", true)
	r.beeld("torenlamp", "torenlamp#uit")
	_borden_uit()
	if w.donkerte() != "dag": w.zet_tijd({"licht": "dag"})
	for id: String in ["speler", "maatje"]:
		var s: Vector2 = w.staplek(id)
		w.zet_dier({"id": id, "plaat": {"speler": "konijn", "maatje": "muis"}[id], "x": s.x, "z": s.y, "kijkt": w.staplek_kijkt(id, 3)})
		w.dier(id).doe("blij", 700)
	Geluid.speel("plof")
	for k: Node in [_rand, _scherm, _zwerm]: if is_instance_valid(k): k.queue_free()
	r.einde_film()
	Staat.vlag("film_gezien")

func _tel(s: float) -> void: await r.tot(func() -> bool: return _sla_over, s if not Hoofd.rust else 0.0)

func _punt(p: Array) -> Vector2: return Vector2(p[0], p[1])

## Waar in de nacht lichtjes zitten: op elke letter van de borden, en hier en daar een raam in de verte.
func _plekken() -> Array[Vector2]:
	var uit: Array[Vector2] = []
	for b: Dictionary in r.kade["borden"].values():
		var m := _punt(b["midden"])
		for i in 5:
			var x := (i - 2) * float(b["breed"]) / 5.0
			uit.append(m + Vector2(x, x * float(b["helling"]) + (4.0 if i % 2 == 0 else -4.0)))
	for p: Array in r.kade.get("lichtjes", []): uit.append(_punt(p))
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
		for k in 3: for p in plekken: _van.append(p if k == 0 else p + Vector2(lot.randf_range(-5, 5), lot.randf_range(-4, 4)))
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
			if i >= _van.size() / 3 and t <= 0.0: continue                       # de meeste komen pas te voorschijn als ze opvliegen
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
