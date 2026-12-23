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

## Zo klein valt een letter uit het lettertype uit elkaar. Deze zijn met de hand getekend, in kunstpixels: [x, y, breed, hoog]. Een lichtje is 2 bij 2.
const KLEIN := {
	"baab": {"maat": [40, 17],
		"romp": [[37, 4, 1, 1], [36, 5, 2, 5], [24, 10, 13, 2], [36, 10, 1, 1], [22, 1, 2, 10], [23, 11, 2, 1],      # Baa vooraan, en Alif
			[18, 4, 1, 1], [17, 5, 2, 5], [16, 9, 2, 2], [4, 11, 13, 1], [3, 10, 14, 1], [2, 9, 2, 1], [1, 5, 2, 5], [2, 4, 1, 1]],      # Baa alleen
		"teken": [[34, 1, 3, 1], [32, 2, 3, 1], [30, 3, 3, 1]],
		"licht": [[30, 14], [9, 14]]},
}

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
		var recht := _met_de_hand(woord_, stand)
		if recht == null:
			var s := Schrift.woord(woord_)
			recht = s.beeld(s.past(Vector2(breed, hoog)), Array(s.letters.map(func(_l: Dictionary) -> String: return stand))).get_image()
		var b := recht.get_width()
		var op := ceili(absf(helling) * b)
		var uit := Image.create_empty(b, recht.get_height() + op, false, Image.FORMAT_RGBA8)
		for x in b: uit.blit_rect(recht, Rect2i(x, 0, 1, recht.get_height()), Vector2i(x, roundi(x * helling) + (op if helling < 0.0 else 0)))
		_kas[k] = ImageTexture.create_from_image(uit)
	return _kas[k]

static func _met_de_hand(woord_: String, stand: String) -> Image:
	if not KLEIN.has(woord_): return null
	var k: Dictionary = KLEIN[woord_]
	var om := Rect2i(-1, -1, int(k["maat"][0]) + 2, int(k["maat"][1]) + 2)
	var vorm: Array[Rect2i] = []
	for q: Array in k["romp"] + (k["teken"] if stand == "goud" else []): vorm.append(Rect2i(q[0], q[1], q[2], q[3]))
	var lagen := Schrift.relief(vorm, om, Schrift.STIJL[stand])
	var uit := lagen[0]
	uit.blit_rect_mask(lagen[1], lagen[1], Rect2i(Vector2i.ZERO, om.size), Vector2i.ZERO)
	if stand == "goud": for q: Array in k["licht"]:
		var p := Vector2i(q[0], q[1]) - om.position
		for r: Rect2i in [Rect2i(p.x - 1, p.y, 4, 2), Rect2i(p.x, p.y - 1, 2, 4)]: uit.fill_rect(r, Schrift.STIJL["goud"]["rand"])
		uit.fill_rect(Rect2i(p, Vector2i(2, 2)), Schrift.LICHT)
	return uit

## Waar de lichtjes van dit woord horen, in kunstpixels van de plek: daar zitten ze 's nachts, en daar vliegen ze weg.
func lichtjes() -> Array[Vector2]:
	var uit: Array[Vector2] = []
	var helling := float(gegevens["helling"])
	if KLEIN.has(woord):
		var m := Vector2(KLEIN[woord]["maat"][0], KLEIN[woord]["maat"][1]) * 0.5
		for q: Array in KLEIN[woord]["licht"]: uit.append(Vector2(q[0] + 1.0, q[1] + 1.0) - m)
	else:
		var s := Schrift.woord(woord)
		var maat := s.past(Vector2(gegevens["breed"], gegevens["hoog"]))
		for i in s.letters.size(): for p in s.lichtjes(i, maat): uit.append(p - s.kader().get_center() * maat)
	for i in uit.size(): uit[i] = position + Vector2(uit[i].x, uit[i].y + uit[i].x * helling)
	return uit

func _draw() -> void:
	var wip := Vector2(0, roundf(sin(_t * 30.0) * 0.8)) if _bromt > 0.0 else Vector2.ZERO
	for q: Array in [["dof", 1.0 - goud], ["goud", goud]]:
		if q[1] <= 0.0: continue
		var t := _beeld(woord, int(gegevens["breed"]), int(gegevens["hoog"]), float(gegevens["helling"]), q[0])
		draw_texture(t, (-t.get_size() * 0.5).round() + wip, Color(1, 1, 1, q[1]))
