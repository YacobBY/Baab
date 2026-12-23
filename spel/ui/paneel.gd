# SPDX-License-Identifier: GPL-3.0-or-later
class_name Paneel
extends Control
## Wat er onder de plek staat: het hoofd van wie praat met een ballon, en daaronder de tas: de speldjes van de letters die thuis zijn, en wat je bij je hebt.
##   p.zeg("stip", "blij", "Hoi! Ik ben Stip.")     p.zeg_klank("baab")     de ballon in de kleur van de hokjes: zo zeg je het
##   p.leg()                                        zet de tas zoals Staat hem kent
##   await p.vang(plaat, van, "verf")               iets vliegt met een boog naar de tas
##   await p.speld("baa", van)                      een letter wordt een speldje

signal getikt(wat: String)             ## "ballon", "oor", "deur" of "speldje:<letter>"

const HOOG := 160.0                    ## minstens zo hoog: ballon en tas
const HOOG_RUIM := 172.0               ## ... op een tablet
const RIJ := 56.0                      ## de tas
const HOOFD := Vector2(88, 88)
const VAK := 46.0

var hoofd := PratendPortret.new()
var _ballon := Ballon.new()
var _tekst := Label.new()
var _rij := HBoxContainer.new()
var _oor := Knopje.maak("oor", "oor")
var _deur := Knopje.maak("deur", "terug")
var _maat := 22
var _luister := 0.0                    ## 0 tot 1: hoe open het oor staat
var luistert := false:
	set(w):
		luistert = w
		hoofd.luistert = w

## Een knop met een plaatje uit beeld/spul.
class Knopje extends Button:
	var _naam := ""
	static func maak(naam_: String, plaat: String) -> Knopje:
		var k := Knopje.new()
		k.name = naam_
		k.theme_type_variation = "Rond"
		k.custom_minimum_size = Vector2(48, 48)
		k.size = Vector2(48, 48)
		k.focus_mode = Control.FOCUS_NONE
		k.zet(plaat)
		return k
	func zet(plaat: String) -> void:
		if plaat == _naam: return
		_naam = plaat
		queue_redraw()
	func _draw() -> void:
		if not Platen.heeft("spul", "knop/" + _naam): return
		var q := Platen.plaat("spul", "knop/" + _naam)
		var m := q.maat() * PixelVak.PX
		draw_texture_rect(q.tex, Rect2(((size - m) * 0.5 - Vector2(0, 2)).round() + Vector2(0, 2.0 if button_pressed else 0.0), m), false)

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hoofd.zet("stip")
	_ballon.links = true
	_ballon.punt = 0.45
	_ballon.add_theme_stylebox_override("panel", PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2(12, 4), 2))
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tekst.theme_type_variation = "Dier"
	_tekst.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tekst.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tekst.add_theme_constant_override("line_spacing", -7)            # Andika is ruim: twee regels moeten naast het hoofd passen
	_tekst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.add_child(_tekst)
	_rij.add_theme_constant_override("separation", 4)
	_rij.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for n: Control in [hoofd, _ballon, _rij, _oor, _deur]: add_child(n)
	_oor.pressed.connect(func() -> void: getikt.emit("oor"))
	_deur.pressed.connect(func() -> void: getikt.emit("deur"))
	_ballon.hide()

func _ready() -> void:
	resized.connect(_leg_uit)
	Staat.veranderd.connect(leg)
	Oor.toestand.connect(func(_n: String) -> void: _zet_oor())
	leg()
	_zet_oor()
	_leg_uit()

static func hoog(breed: float) -> float: return HOOG_RUIM if breed >= Scherm.TABLET else HOOG

func _leg_uit() -> void:
	var r := Hoofd.randen
	var b := Rect2(r[0], 0.0, size.x - r[0] - r[2], size.y - r[3])
	var boven := b.size.y - RIJ - 4.0
	hoofd.size = HOOFD
	hoofd.position = Vector2(b.position.x + 2.0, maxf(2.0, (boven - HOOFD.y) * 0.5 + 2.0)).round()
	var x := hoofd.position.x + HOOFD.x + 6.0
	var ruim := size.x >= Scherm.TABLET
	_maat = 25 if ruim else 22
	var h := clampf(boven - 14.0, 78.0, 96.0)
	_ballon.custom_minimum_size = Vector2(minf(b.end.x - x - 10.0, 470.0), h)
	_ballon.size = _ballon.custom_minimum_size
	_ballon.position = Vector2(x, maxf(7.0, (boven - h) * 0.5)).round()
	if not _tekst.has_theme_color_override("font_color"): _tekst.add_theme_font_size_override("font_size", _maat)
	_rij.position = Vector2(b.position.x + 8.0, b.end.y - RIJ + 2.0)
	_rij.size = Vector2(b.size.x - 116.0, VAK)
	_oor.position = Vector2(b.end.x - 104.0, b.end.y - RIJ + 2.0)
	_deur.position = Vector2(b.end.x - 54.0, b.end.y - RIJ + 2.0)
	queue_redraw()

# ------------------------------------------------------------------ praten

func zeg(wie: String, gevoel: String, tekst: String) -> void:
	hoofd.zet(wie, gevoel)
	_tekst.text = tekst
	_tekst.remove_theme_color_override("font_color")
	_tekst.add_theme_font_size_override("font_size", _maat)
	_tekst.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_ballon.show()

## Een Arabisch woord in gewone letters, terwijl het klinkt.
func zeg_klank(latijn: String) -> void:
	_tekst.text = latijn
	_tekst.add_theme_color_override("font_color", Bord.KLANK)
	_tekst.add_theme_font_size_override("font_size", 38)
	_tekst.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ballon.show()

func stil() -> void: _ballon.hide()
func tekst() -> String: return _tekst.text if _ballon.visible else ""

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed): return
	accept_event()
	if Rect2(hoofd.position, Vector2(size.x, HOOFD.y)).has_point(e.position):
		getikt.emit("ballon")
		return
	for k: Control in _rij.get_children(): if k.has_meta("letter") and k.get_global_rect().has_point(e.global_position): getikt.emit("speldje:" + str(k.get_meta("letter")))

# ------------------------------------------------------------------ de tas

## Eerst de letters, van rechts naar links zoals overal; dan de spullen.
func leg() -> void:
	var letters: Array = Staat.gegevens["thuis"].map(func(l: String) -> String: return "speld/" + l)
	letters.reverse()
	var wil: Array = letters + Staat.tas.map(func(d: String) -> String: return "tas/" + d)
	var is_: Array = _rij.get_children().map(func(k: Node) -> String: return str(k.get_meta("wat")))
	if wil == is_: return
	for k in _rij.get_children():
		_rij.remove_child(k)
		k.queue_free()
	for w: String in wil: _rij.add_child(_vakje(w))

func _vakje(wat: String) -> Control:
	var v := Vakje.new()
	v.set_meta("wat", wat)
	v.wat = wat
	if wat.begins_with("speld/"): v.set_meta("letter", wat.get_slice("/", 1))
	v.custom_minimum_size = Vector2(VAK, VAK)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v

## Een plek in de tas: een ding, of een speldje.
class Vakje extends Control:
	var wat := ""
	var groei := 1.0:
		set(w):
			groei = w
			queue_redraw()
	func _draw() -> void:
		var m := size * 0.5
		draw_set_transform(m - m * groei, 0.0, Vector2(groei, groei))
		if wat.begins_with("speld/"):
			var l := wat.get_slice("/", 1)
			PixelVak._vorm(get_canvas_item(), Rect2(m - Vector2(21, 21), Vector2(42, 42)), Stijl.RAND, 5)
			PixelVak._vorm(get_canvas_item(), Rect2(m - Vector2(21, 21), Vector2(42, 42)).grow(-2.0 * PixelVak.PX), Color("3a4377"), 4)
			var t := TekenVlak.plaat(l + "_los", 14.0 if l == "alif" else 17.0)
			var b := t.get_size() * PixelVak.PX
			draw_texture_rect(t, Rect2((m - b * 0.5).round(), b), false)
		elif Platen.heeft("spul", wat):
			var q := Platen.plaat("spul", wat)
			var b := q.maat() * PixelVak.PX
			draw_texture_rect(q.tex, Rect2((m - b * 0.5).round(), b), false)

func vakje(wat: String) -> Control:
	for k: Control in _rij.get_children(): if k.get_meta("wat") == wat: return k
	return null

## Waar het volgende ding komt, op het scherm.
func _volgend() -> Vector2:
	return _rij.global_position + Vector2(_rij.get_child_count() * (VAK + 4.0) + VAK * 0.5, VAK * 0.5)

## Iets vliegt met een boog van `van` (op het scherm) naar de tas, en zit er dan in.
func vang(plaat: Platen.Plaat, van: Vector2, id: String) -> void:
	if not Hoofd.rust and plaat != null:
		var s := Sprite2D.new()
		s.texture = plaat.tex
		s.scale = Vector2.ONE * PixelVak.PX
		s.z_index = 50
		add_child(s)
		await _vlieg(s, van, _volgend())
		s.queue_free()
	Staat.pak(id)
	leg()
	_hup("tas/" + id)
	Geluid.speel("tas_in")

## Een letter die net thuiskwam wordt een speldje.
func speld(letter: String, van: Vector2) -> void:
	if not Staat.is_thuis(letter):
		if not Hoofd.rust:
			var s := Sprite2D.new()
			s.texture = TekenVlak.plaat(letter + "_los", 40.0)
			s.scale = Vector2.ONE * PixelVak.PX
			s.z_index = 50
			add_child(s)
			await _vlieg(s, van, _rij.global_position + Vector2(VAK, VAK) * 0.5, 0.45)      # vooraan; wie er al zat schuift op
			s.queue_free()
		Staat.thuis(letter)
		leg()
	_hup("speld/" + letter)
	Geluid.speel("ster")

func _hup(wat: String) -> void:
	var k := vakje(wat)
	if k == null or Hoofd.rust: return
	var t := create_tween()
	t.tween_property(k, "groei", 1.35, 0.09)
	t.tween_property(k, "groei", 0.92, 0.1)
	t.tween_property(k, "groei", 1.0, 0.1)

func _vlieg(s: Node2D, van: Vector2, naar: Vector2, klein := 1.0) -> void:
	var m := s.scale
	var hoog := Vector2((van.x + naar.x) * 0.5, minf(van.y, naar.y) - 90.0)
	var t := create_tween()
	t.tween_method(func(d: float) -> void:
		s.global_position = van.lerp(hoog, d).lerp(hoog.lerp(naar, d), d)
		s.scale = m * lerpf(1.0, klein, d), 0.0, 1.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished

# ------------------------------------------------------------------ het oor

func _zet_oor() -> void: _oor.zet("oor" if Oor.kan() else "oor_uit")

func _process(delta: float) -> void:
	var was := _luister
	_luister = move_toward(_luister, 1.0 if luistert else 0.0, delta * 6.0)
	if _luister > 0.0 or was > 0.0: queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Stijl.PAPIER)
	draw_rect(Rect2(0, 0, size.x, 2.0 * PixelVak.PX), Stijl.RAND)
	draw_rect(Rect2(0, size.y - RIJ - Hoofd.randen[3] - 2.0, size.x, PixelVak.PX), Color(Stijl.RAND, 0.25))
	if _luister <= 0.0: return
	# het oor staat open: golfjes rond het hoofd, die meedeinen met je stem
	var m := hoofd.position + HOOFD * 0.5
	for i in 3:
		var r := 40.0 + i * 9.0 + (0.0 if Hoofd.rust else 5.0 * sin(Time.get_ticks_msec() / 260.0 - i * 0.9)) + Oor.sterkte * 14.0
		draw_arc(m, r, -0.9, 0.9, 14, Color(Bord.KLANK, _luister * (0.75 - i * 0.2)), 3.0)
