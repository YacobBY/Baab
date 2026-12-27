# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Jullie en de toren in een beeld (docs/VERHAAL-4.md, hoofdstukje 5, stap 4). Is het raam in de toren van dichtbij te zien (torenzwaai.gd), dan komt onderaan de rand van jullie eigen dak
## ervoor, met jou en Stip op de rug gezien: zo zwaai je naar hem terwijl hij naar jou zwaait. Jullie blijven staan waar jullie stonden; alleen het dak om jullie heen is even weg.
##   const Dakrand := preload("res://plekken/dak/dakrand.gd")
##   var rand := await Dakrand.op(r, t, ["speler", "maatje"], 4020)      t = de toren van dichtbij; 4020 = de laag waar jullie zolang op staan
##   await rand.weg()                                                     alleen de toren is er weer
## En het grote bord dat Baba over het dak draagt:
##   var last := Dakrand.Last.maak(r, baba, "hier", r.kade["borden"]["hier"], Vector2(0, -62))      hij houdt het boven zijn kop, waar hij ook loopt
##   await last.naar(punt, 0.5)                                                                      en dan hangt hij het hier op. Haal het daarna zelf weg

const VLOER := 264                     ## hier begint de vloer van het dak
const KOMT_S := 0.6

var r: Regie
var _wie: Array = []
var _weg: Array = []                   ## wie er zolang niet te zien is
var _hoe := 1.0:                       ## 0 = weg, 1 = helemaal te zien
	set(w):
		_hoe = w
		modulate.a = w
		for d: Variant in _wie: if is_instance_valid(d): d.modulate.a = w

static func op(regie: Regie, toren: Control, wie: Array, laag: int) -> Control:
	var q: Control = load("res://plekken/dak/dakrand.gd").new()
	if not regie.op_plek() or not is_instance_valid(toren): return q
	q.r = regie
	q.name = "dakrand"
	q.mouse_filter = Control.MOUSE_FILTER_IGNORE
	q.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	q.z_index = laag - 1
	q.size = Vector2(270, 360)
	var muur := Sprite2D.new()
	var plaat := Platen.ding("dak", "rand")
	muur.texture = plaat.tex
	muur.centered = false
	muur.offset = plaat.schuif
	for g: Dictionary in Platen.plek("dak")["dingen"]: if g["id"] == "rand": muur.position = Platen.op_plek(regie.wereld.plek, g["x"], g["z"])
	muur.material = regie.wereld.licht_voor()
	q.add_child(muur)
	regie.wereld.toneel().add_child(q)
	for id: String in regie.wereld.dieren(): if not id in wie:      # die staan achter de toren
		var ander: Node2D = regie.wereld.dier(id)
		if ander.visible: q._weg.append(ander)
		ander.visible = false
	for id: String in wie:
		var d: Node2D = regie.wereld.dier(id)
		if d == null: continue
		q._wie.append(d)
		d.z_index = laag
		d.kijk_naar(toren.STAAT, true)
	await q._zacht(0.0, 1.0)
	return q

func weg() -> void:
	await _zacht(1.0, 0.0)
	for d: Variant in _wie: if is_instance_valid(d):
		d.zet_neer(d.voxel)                                  # terug in zijn eigen laag
		d.modulate.a = 1.0
	for d: Variant in _weg: if is_instance_valid(d): d.visible = true
	_wie = []
	queue_free()

func _zacht(van: float, naar_: float) -> void:
	_hoe = naar_
	if Hoofd.rust: return
	_hoe = van
	var t := create_tween()
	t.tween_property(self, "_hoe", naar_, KOMT_S)
	await r.tot(func() -> bool: return not t.is_running(), KOMT_S + 1.0)

func _draw() -> void: draw_texture_rect_region(Platen.beeld("dak", "avond"), Rect2(0, VLOER, 270, 360 - VLOER), Rect2(0, VLOER, 270, 360 - VLOER))

class Last extends Node2D:
	const DIEP := 74.0                 ## zo ver hangt het midden van het hout boven het voetpunt van het ding hierbord
	var _drager: Node2D
	var _af := Vector2.ZERO
	var r: Regie

	static func maak(regie: Regie, drager: Node2D, naam_: String, hout: Dictionary, af: Vector2) -> Last:
		var l := Last.new()
		l.r = regie
		l._drager = drager
		l._af = af
		l.z_index = 3500
		l.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var plank := Sprite2D.new()
		var q := Platen.ding("dak", "hierbord")
		plank.texture = q.tex
		plank.centered = false
		plank.offset = q.schuif
		plank.position = Vector2(0, DIEP)
		plank.material = regie.wereld.licht_voor()
		l.add_child(plank)
		if EigenBord.is_er(naam_):
			var letters := EigenBord.maak(naam_, hout.merged({"midden": [0, 0]}, true))
			letters.z_index = 1
			l.add_child(letters)
		regie.wereld.toneel().add_child(l)
		l._process(0.0)
		return l

	func _process(_delta: float) -> void: if is_instance_valid(_drager): position = (_drager.position + _af).round()

	func naar(punt: Vector2, s: float) -> void:
		_drager = null
		if Hoofd.rust: position = punt
		else:
			var t := create_tween()
			t.tween_property(self, "position", punt, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			await r.tot(func() -> bool: return not t.is_running(), s + 1.0)
