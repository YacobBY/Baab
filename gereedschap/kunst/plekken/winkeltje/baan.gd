# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De knikkerbaan: een plank van zacht hout, schuin tegen de muur, met een goot erin. De goot is de letter Raa, precies zoals het kind hem schrijft (spel/kern/letters.json); met een gaatje erboven is hij Zaaj.
##   plank({"goot": true, "gat": false})        zonder goot is het hout glad: dan is de baan van het kind
##   knikker({"draai": 0})   pan({"in": false})
##   Baan.lijn() -> PackedVector2Array          het midden van de goot, van het begin naar het eind, op de plek
##   Baan.gat() -> Vector2                      waar het lichtje van Zaaj komt: daar hangt Zayn
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Letters := preload("res://plekken/markt/letters.gd")
const M := preload("res://plekken/winkeltje/maten.gd")
const R := preload("res://plekken/winkeltje/rijen.gd")
const GOOT := 4.4                      ## halve breedte van de goot
const VOET := Vector2i(239, 219)

static func licht(_x: int, _y: int) -> float: return 1.2
static func lijn() -> PackedVector2Array: return Letters.lijn("raa_los", M.S, M.BAAN)
static func vak() -> Rect2: return Letters.vak("raa_los", M.S, M.BAAN)
static func gat() -> Vector2:
	var pad := ProjectSettings.globalize_path("res://").path_join("../../spel/kern/letters.json")
	var q: PackedFloat64Array = JSON.parse_string(FileAccess.get_file_as_string(pad))["letters"]["zaaj_los"].get_slice("/", 1).strip_edges().split_floats(",")
	return M.BAAN + Vector2(q[0], -q[1]) * M.S

static func plank(p := {}) -> Art.Plaat:
	var v := Vel.new(276, 230)
	var r := M.PLANK
	# een latje eronder, dan glijdt hij niet weg
	v.blok(r.position.x + 1, r.end.y - 1, r.end.x - 1, r.end.y + 4, R.HOUT, 4)
	v.vh([[r.position.x + 3, r.position.y], [r.end.x - 3, r.position.y], [r.end.x, r.end.y], [r.position.x, r.end.y]], R.BAAN, func(x: int, y: int) -> int:
		var n := Ruis.punt(floori((y + x * 3) / 10.0), x, 21)
		return 2 + (1 if n < 0.18 else -1 if n > 0.92 else 0) + (1 if y > r.end.y - 5 else 0))
	if p.get("goot", true): goot(v, Array(lijn()).map(func(q: Vector2) -> Array: return [q.x, q.y]))
	if p.get("gat", false): kuil(v, gat(), 4.6)
	for q: Array in [[4, 4], [r.size.x - 5, 4], [3, r.size.y - 6], [r.size.x - 4, r.size.y - 6]]: v.zet(r.position.x + q[0], r.position.y + q[1], R.IJZER, 3)
	v.omlijn(6)
	return v.plaat(VOET, licht)

## Een gleuf in zacht hout: donker aan de kant van het licht, en een lichte rand waar de zon erin valt.
static func goot(v: Vel, l: Array) -> void:
	var k := Vel._kader(l).grow(GOOT + 2.0)
	for y in range(int(k.position.y), int(k.end.y) + 1): for x in range(int(k.position.x), int(k.end.x) + 1):
		var q := Vector2(x + 0.5, y + 0.5)
		var af := Vel.tot_lijn(q, l)
		if af > GOOT + 1.0: continue
		var boven := Vel.tot_lijn(q + Vector2(1.4, -1.8), l) > GOOT      # hier staat de rand van het hout boven je
		var onder := Vel.tot_lijn(q + Vector2(-1.2, 1.6), l) > GOOT
		if af > GOOT: v.zet(x, y, R.BAAN, 1 if onder else 5)
		else: v.zet(x, y, R.BAAN, 7 if boven else 4 if onder else 6 if af > GOOT - 1.8 else 5)

static func kuil(v: Vel, m: Vector2, straal: float) -> void:
	for y in range(int(m.y - straal) - 2, int(m.y + straal) + 3): for x in range(int(m.x - straal) - 2, int(m.x + straal) + 3):
		var q := Vector2(x + 0.5, y + 0.5) - m
		var af := q.length()
		if af < straal: v.zet(x, y, R.BAAN, 8 if (q + Vector2(-1.2, 1.6)).length() < straal - 1.0 else 6)
		elif af < straal + 1.0: v.zet(x, y, R.BAAN, 1 if q.y > 0.0 else 5)

## Een glazen knikker, met een sliertje erin. Voetpunt: zijn midden.
static func knikker(p := {}) -> Art.Plaat:
	var v := Vel.new(20, 20)
	var m := Vector2(10, 10)
	v._vorm(Rect2(6, 6, 8, 8), func(q: Vector2) -> bool: return (q - m).length() <= 4.0, R.KNIKKER, 3, {"bol": true})
	for i in 5: v.zet(int(m.x + 2.6 * cos(i * 0.5 + p.get("draai", 0) * PI / 2.0)), int(m.y + 2.6 * sin(i * 0.5 + p.get("draai", 0) * PI / 2.0)), R.OKER, 1)
	v.zet(11, 7, R.KNIKKER, -1)
	v.zet(10, 7, R.KNIKKER, -1)
	v.omlijn(6)
	return v.plaat(Vector2i(m), func(_x: int, _y: int) -> float: return 0.6)

## Een koperen pannetje onder het eind van de goot: tok.
static func pan(p := {}) -> Art.Plaat:
	var v := Vel.new(276, 240)
	var m := Vector2(M.PAN)
	v.st([[m.x - 8, m.y - 9], [m.x - 17, m.y - 12]], 2.6, R.KOPER, 4)
	v._vorm(Rect2(m.x - 10, m.y - 11, 20, 11), func(q: Vector2) -> bool: return q.y > m.y - 10.0 and absf(q.x - m.x) < lerpf(10.0, 7.5, (q.y - m.y + 10.0) / 10.0), R.KOPER, func(x: int, _y: int) -> int: return 2 if x > m.x + 3 else 3, {})
	v.ov(m.x, m.y - 10, 10.4, 2.8, R.KOPER, 1, {"kant": false})
	v.ov(m.x, m.y - 9.7, 8.6, 1.8, R.KOPER, 6, {"kant": false, "lijn": false})
	if p.get("in", false): v.ov(m.x + 1, m.y - 10.4, 3.2, 2.4, R.KNIKKER, 2, {"lijn": false})
	v.omlijn(6)
	return v.plaat(M.PAN, licht)
