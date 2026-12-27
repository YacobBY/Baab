# SPDX-License-Identifier: GPL-3.0-or-later
class_name Nacht7proef
extends Tuinproef
## Wat de proeven van de laatste nacht samen gebruiken: de kade en de werkplaats zoals ze dan zijn, op elke maat, en of een vinger raakt wat hij lijkt te raken.

const Kadenacht7 := preload("res://plekken/kade/kadenacht7.gd")
const Werknacht7 := preload("res://plekken/werkplaats/werknacht7.gd")
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]

func _begin(plek: String, maat: Vector2i, staplek: String) -> Regie:
	var h := await hoofd(maat)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 35
	Staat.begin_van(35)
	r.avond = true
	await r.begin(plek, {"avond": true, "staplek": staplek})
	r.paneel.leg()
	return r

func _kade(maat := MATEN[0]) -> Regie:
	var r := await _begin("kade", maat, "speler7")
	Kadenacht7.zet7(r)
	r.zet("maatje", "kade/maatje7", {"plaat": Reis.SPELERS["maatje"]})
	r.zet("baba", "kade/baba7")
	await beelden(2)
	return r

func _werkplaats(maat := MATEN[0]) -> Regie:
	var r := await _begin("werkplaats", maat, "speler")
	Werknacht7.zet7(r)
	r.zet("baba", "werkplaats/baba7")
	await beelden(2)
	return r

static func _om(b: Dictionary) -> Rect2: return Rect2(Vector2(b["midden"][0], b["midden"][1]) - Vector2(b["breed"], b["hoog"]) / 2.0, Vector2(b["breed"], b["hoog"]))
func _in_beeld(r: Regie, q: Rect2) -> bool: return Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).grow(1.0).encloses(Rect2(r.wereld.op_scherm(q.position), r.wereld.op_scherm(q.end) - r.wereld.op_scherm(q.position)))
func _nu(r: Regie, id: String) -> String: return r.wereld.ding(id)["naam"]
func _ding(plek: String, id: String) -> Dictionary: return Platen.plek(plek)["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]
func _zoom(r: Regie, wat: String) -> void:
	r.zoom(wat)
	r.wereld._zoom.x = r.wereld._zoom.z if wat != "" else 1.0
	r.wereld._zet_camera()

## Het verhaal wacht op een tik op dit ding: op een lage tablet schuift het toneel er dan naartoe.
func _wacht_op(r: Regie, id: String) -> void:
	r.wereld.gegevens["tikbaar"] = [id]
	r.wereld._zak_rand.z = -INF
	r.wereld._zak = r.wereld._zak_doel()
	r.wereld._zet_camera()

## Wat er van dit ding te zien is, in kunstpixels.
func _vlak(plek: String, id: String, naam: String) -> Rect2:
	var d := _ding(plek, id)
	var q := Platen.ding(plek, naam)
	return Rect2(Platen.op_plek(Platen.plek(plek), d["x"], d["z"], d["y"]) + q.schuif, q.maat())

## Elk punt dat er van dit beeldje te zien is, en waar niemand en niets voor staat: raakt een vinger daar wat hij lijkt te raken? Geeft [hoeveel, hoeveel mis, een voorbeeld].
func _tikt(r: Regie, plek: String, id: String, naam: String, goed: Array) -> Array:
	var img := Platen.ding(plek, naam).tex.atlas.get_image().get_region(Rect2i(Platen.ding(plek, naam).tex.region))
	var hoek := _vlak(plek, id, naam).position
	var z: int = r.wereld.ding(id)["s"].z_index
	var telt := 0
	var mis := 0
	var eerste := ""
	for y in range(0, img.get_height(), 2): for x in range(0, img.get_width(), 2):
		if img.get_pixel(x, y).a <= 0.9: continue
		var p := hoek + Vector2(x + 0.5, y + 0.5)
		if r.wereld.op_scherm(p).y > r.paneel.position.y or r.wereld.op_scherm(p).y < 0.0: continue
		if r.wereld.dieren().values().any(func(n: Node2D) -> bool: return n.z_index > z and n.vlak().has_point(p)): continue
		if r.wereld.dingen().values().any(func(e: Dictionary) -> bool: return e["s"] != r.wereld.ding(id)["s"] and (e["s"].z_index > z or e["s"].z_index == z and e["s"].get_index() > r.wereld.ding(id)["s"].get_index()) and r.wereld._raakt_plaat(e["s"], p)): continue
		telt += 1
		var raak: String = r.wereld._wat(r.wereld.op_scherm(p))
		if not raak in goed:
			mis += 1
			eerste = "%s bij %s" % [raak, p]
	return [telt, mis, eerste]

## Een echte tik op een vlak dat over de plek heen ligt, op dit punt in kunstpixels van de plek.
func _tik_op(vlak: Control, p: Vector2) -> void:
	var e := InputEventScreenTouch.new()
	e.pressed = true
	e.position = p - vlak.position
	vlak._gui_input(e)
