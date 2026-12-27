# SPDX-License-Identifier: GPL-3.0-or-later
class_name Zeeproef
extends Speelproef
## Wat de proeven van de zee delen (test_zee.gd, test_zee_tikken.gd en test_zee_verhaal.gd).
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
const ROTS := ["trots", "toren", "deurbord", "rots", "rotsbord", "schapen"]

var plek: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/zee/zee.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek("zee")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("zee"), d["x"], d["z"], d["y"]) + Platen.ding("zee", naam).schuif

## Alles wat er van dit beeldje te zien is, als punten op de plek.
func _punten(id: String, naam: String, stap := 1) -> Array[Vector2]:
	var img := _beeld(Platen.ding("zee", naam))
	var hoek := _hoek(id, naam)
	var uit: Array[Vector2] = []
	for y in range(0, img.get_height(), stap): for x in range(0, img.get_width(), stap): if img.get_pixel(x, y).a > 0.5: uit.append(hoek + Vector2(x + 0.5, y + 0.5))
	return uit

func _kleur(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(Platen.ding("zee", naam))
	var q := Vector2i((p - _hoek(id, naam)).floor())
	return img.get_pixelv(q) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) else Color(0, 0, 0, 0)

func _dekt(d: Node2D, p: Vector2) -> bool:
	var tex := d.lijf().texture as AtlasTexture
	var q := Vector2i((p - (d.vlak() as Rect2).position).floor())
	return Rect2i(Vector2i.ZERO, Vector2i(tex.region.size)).has_point(q) and tex.atlas.get_image().get_pixelv(Vector2i(tex.region.position) + q).a > 0.5

## De zee zoals het verhaal haar heeft, met een regie: jij en Stip in de boot, en Qamar op de boeg als ze er al is.
func _regie(maat := MATEN[0], gegevens := {}) -> Regie:
	var h := await hoofd(maat)
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 3
	await r.begin("zee", gegevens)
	if Platen.heeft("dieren", "ooievaar/rust/0") and gegevens.is_empty(): r.zet("ooievaar", "zee/qamar_rand", {"plaat": "ooievaar"})
	await beelden(3)
	return r

func _nu(r: Regie, id: String) -> String: return str(r.wereld.ding(id)["naam"])
