# SPDX-License-Identifier: GPL-3.0-or-later
class_name Opschrift
extends Node2D
## De letters op een bord dat in de plek hangt, klein en schuin mee met de muur. Hangt in het toneel: alle maten zijn kunstpixels.
##   var o := Opschrift.maak("baab", {"midden": [62, 118], "breed": 40, "hoog": 14, "helling": -0.5})      o.brom()      o.wakker()      o.dof()

var woord := ""
var gegevens := {}
var goud := 0.0:                       ## 0 = dof, 1 = goud met lichtjes
	set(w):
		goud = w
		queue_redraw()
var _bromt := 0.0
var _t := 0.0

static var _kas := {}

static func maak(woord_: String, gegevens_: Dictionary) -> Opschrift:
	var o := Opschrift.new()
	o.woord = woord_
	o.gegevens = gegevens_
	o.position = Vector2(gegevens_["midden"][0], gegevens_["midden"][1])
	o.z_index = 3000
	o.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return o

func brom() -> void: _bromt = 1.6

func wakker() -> void:
	if Hoofd.rust: goud = 1.0
	else: create_tween().tween_property(self, "goud", 1.0, 0.6)

func dof() -> void:
	if Hoofd.rust: goud = 0.0
	else: create_tween().tween_property(self, "goud", 0.0, 0.35)

func _process(delta: float) -> void:
	if _bromt <= 0.0: return
	_t += delta
	_bromt = maxf(0.0, _bromt - delta)
	queue_redraw()

## Het woord in een plaatje, kolom voor kolom verschoven zodat het met de muur meeloopt.
static func _beeld(woord_: String, breed: int, hoog: int, helling: float, stand: String) -> ImageTexture:
	var k := [woord_, breed, hoog, helling, stand]
	if not _kas.has(k):
		var s := Schrift.woord(woord_)
		var recht := s.beeld(s.past(Vector2(breed, hoog)), Array(s.letters.map(func(_l: Dictionary) -> String: return stand))).get_image()
		var b := recht.get_width()
		var op := ceili(absf(helling) * b)
		var uit := Image.create_empty(b, recht.get_height() + op, false, Image.FORMAT_RGBA8)
		for x in b: uit.blit_rect(recht, Rect2i(x, 0, 1, recht.get_height()), Vector2i(x, roundi(x * helling) + (op if helling < 0.0 else 0)))
		_kas[k] = ImageTexture.create_from_image(uit)
	return _kas[k]

func _draw() -> void:
	var wip := Vector2(0, roundf(sin(_t * 30.0) * 0.8)) if _bromt > 0.0 else Vector2.ZERO
	for q: Array in [["dof", 1.0 - goud], ["goud", goud]]:
		if q[1] <= 0.0: continue
		var t := _beeld(woord, int(gegevens["breed"]), int(gegevens["hoog"]), float(gegevens["helling"]), q[0])
		draw_texture(t, (-t.get_size() * 0.5).round() + wip, Color(1, 1, 1, q[1]))
