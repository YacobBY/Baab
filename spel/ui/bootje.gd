# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bootje
extends Node2D
## Een zeilbootje met een letter op het zeil. Hangt in het toneel van de wereld: alle maten zijn kunstpixels, position = het voetpunt op de waterlijn.
##   var b := Bootje.maak("baa", kade["boot"])     b.lading = "verf"     b.wakker = true (met lichtje)     await b.vaar(punten, 3.0)     b.doek = false

var letter := ""
var lading := "leeg"
var doek := true                       ## er ligt een doek over de lading
var wakker := false                    ## heeft de letter zijn lichtje?
var gegevens := {}
var spiegel := false
var _t := 0.0
var _golf := 1.0

static func maak(letter_: String, gegevens_: Dictionary) -> Bootje:
	var b := Bootje.new()
	b.letter = letter_
	b.gegevens = gegevens_
	b._t = randf() * 4.0
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return b

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _plaat() -> Platen.Plaat:
	var naam := "doek" if doek and lading != "leeg" else lading
	for n: String in [naam, "leeg"]:
		var i := int(_t * 2.6)
		var k := 0
		while Platen.heeft("bootjes", "boot/%s#%d" % [n, k]): k += 1
		if k > 0: return Platen.plaat("bootjes", "boot/%s#%d" % [n, i % k])
	return null

## Waar de lading ligt, en het midden van het zeil, in kunstpixels van de plek.
func dek() -> Vector2: return position + _punt("doek", Vector2(0, -8))
func zeil() -> Vector2: return position + _punt("zeil", Vector2(0, -30))
func _punt(naam: String, anders: Vector2) -> Vector2:
	var p: Array = gegevens.get(naam, [anders.x, anders.y])
	return Vector2(p[0], p[1])

func vlak() -> Rect2:
	var q := _plaat()
	return Rect2(position + q.schuif, q.maat()) if q != null else Rect2(position - Vector2(22, 54), Vector2(44, 56))

func _draw() -> void:
	var q := _plaat()
	var op := 0.0 if Hoofd.rust else roundf(sin(_t * 1.7) * 1.0)
	if q != null: draw_texture_rect(q.tex, Rect2(q.schuif + Vector2(0, op), q.maat()), false)
	var t := TekenVlak.plaat(letter + "_los", float(gegevens.get("zeil_hoog", 20)) * (0.72 if letter == "alif" else 1.0) * PixelVak.PX, wakker)
	draw_texture(t if wakker else _dof(t), (_punt("zeil", Vector2(0, -30)) + Vector2(0, op) - t.get_size() * 0.5).round())

static var _doffe := {}
## Dezelfde letter, slapend: grijspaars in plaats van goud.
static func _dof(t: Texture2D) -> Texture2D:
	if not _doffe.has(t):
		var img := t.get_image()
		for y in img.get_height(): for x in img.get_width():
			var k := img.get_pixel(x, y)
			if k.a > 0.0: img.set_pixel(x, y, Color("8f8aa6").lerp(Color("6d6785"), 1.0 - k.get_luminance()))
		_doffe[t] = ImageTexture.create_from_image(img)
	return _doffe[t]

## Vaart langs deze punten (kunstpixels), rustig aan aan het begin en het eind.
func vaar(weg: Array, s: float) -> void:
	var eind := Vector2(weg[-1][0], weg[-1][1])
	if not Hoofd.rust:
		var baan := Curve2D.new()
		baan.add_point(position)
		for p: Array in weg: baan.add_point(Vector2(p[0], p[1]))
		var lang := baan.get_baked_length()
		var t := create_tween()
		t.tween_method(func(d: float) -> void: position = baan.sample_baked(lang * d, true), 0.0, 1.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await t.finished
	position = eind

func hop() -> void:
	if Hoofd.rust: return
	var t := create_tween()
	for h: float in [-3.0, 0.0, -1.5, 0.0]: t.tween_property(self, "position:y", position.y + h, 0.09)
