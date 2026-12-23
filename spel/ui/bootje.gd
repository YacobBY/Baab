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

func _beeldje() -> int: return int(_t * 1000.0 / float(gegevens["ms"])) % gegevens["deint"].size() if not Hoofd.rust else 0
func _plaat() -> Platen.Plaat: return Platen.plaat("bootjes", "boot/%s#%d" % ["doek" if doek and lading != "leeg" else lading, _beeldje()])

## Waar de lading ligt, en het midden van het zeil, in kunstpixels van de plek.
func dek() -> Vector2: return position + _punt("doek")
func zeil() -> Vector2: return position + _punt("zeil")
func _punt(naam: String) -> Vector2: return Vector2(gegevens[naam][0], gegevens[naam][1])

func vlak() -> Rect2: return Rect2(position + _plaat().schuif, _plaat().maat())

func _draw() -> void:
	var q := _plaat()
	draw_texture_rect(q.tex, Rect2(q.schuif, q.maat()), false)
	var t := _letter(letter, wakker, int(gegevens["zeil_breed"]) - 4, int(gegevens["zeil_hoog"]) - 2)
	draw_texture(t, (_punt("zeil") + Vector2(0, gegevens["deint"][_beeldje()]) - t.get_size() * 0.5).round())

static var _letters := {}
## De grootste letter die op het zeil past. Slaapt hij, dan is hij grijspaars in plaats van goud, en is zijn lichtje weg.
static func _letter(l: String, wakker_: bool, breed: int, hoog: int) -> Texture2D:
	var sleutel := [l, wakker_, breed, hoog]
	if not _letters.has(sleutel):
		var h := 30.0
		var b := TekenLicht.goud_beeld(l + "_los", h)
		if b.get_width() > breed or b.get_height() > hoog: h = minf(h, ceilf(h * minf(float(breed) / b.get_width(), float(hoog) / b.get_height())) + 2.0)      # vast een eind in de goede richting
		while h > 8.0:
			b = TekenLicht.goud_beeld(l + "_los", h)
			if b.get_width() <= breed and b.get_height() <= hoog: break
			h -= 1.0
		_letters[sleutel] = ImageTexture.create_from_image(b if wakker_ else _dof(TekenLicht.goud_beeld(l + "_los", h, false)))
	return _letters[sleutel]

static func _dof(b: Image) -> Image:
	for y in b.get_height(): for x in b.get_width():
		var k := b.get_pixel(x, y)
		if k.a > 0.0: b.set_pixel(x, y, Color("8f8aa6").lerp(Color("6d6785"), 1.0 - k.get_luminance()))
	return b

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

var _hop: Tween
## Een sprongetje, en weer op dezelfde waterlijn, hoe vaak je ook tikt.
func hop() -> void:
	if Hoofd.rust: return
	if _hop != null and _hop.is_running(): return
	_hop = create_tween()
	for h: float in [-3.0, 0.0, -1.5, 0.0]: _hop.tween_property(self, "position:y", position.y + h, 0.09)
