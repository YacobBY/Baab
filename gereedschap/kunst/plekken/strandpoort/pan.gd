# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De steelpan van de markt, op een vuurtje op Baba's tafeltje. Hij is de letter Sien (de drie vingers van de want over zijn steel zijn de tandjes), en met drie druppels erboven is hij Sjien:
## twee naast elkaar, en een erop, precies waar de lichtjes van de letter komen. De lijn en de lichtjes komen uit spel/kern/letters.json.
##   pan({"damp": 0, "druppels": 0, "water": false, "borrel": 0})
##        damp: 0 niets, 1 en 2 slierten (hij sist)      druppels: 0 niet, 1 tot 4 ze dansen (elk een beetje hoger of lager), 5 ze hangen stil      water: hij staat vol, borrel 1 en 2: het kookt
##   vuurtje({"beeld": 0})           op het tafeltje, met vlammen; 0 tot 2
## Voetpunt van allebei: M.PAN.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Letters := preload("res://plekken/markt/letters.gd")
const M := preload("res://plekken/strandpoort/maten.gd")
const R := preload("res://plekken/strandpoort/rijen.gd")

const S := 0.28                        ## kunstpixels per letterhonderdste
const NUL := Vector2(M.PAN.x - 18, M.PAN.y - 31)      ## waar (0, 0) van de letter ligt, op de plek
const VINGERS := [[193, 64], [156, 41], [117, 25]]      ## het midden van elke vinger van de want, in letterhonderdsten
const LICHTJES := [[165, 107], [125, 107], [140, 150]]      ## tot Sjien in letters.json staat
const DANS := [[0, 0, 0], [0, -2, -1], [-2, -1, 0], [-1, 0, -2], [0, 0, 0]]      ## zoveel hoger is elke druppel, per beeldje

static func licht(_x: int, _y: int) -> float: return 1.0
static func vak() -> Rect2: return Letters.vak("sien_los", S, NUL)

## Waar de drie druppels hangen, op de plek: de lichtjes van Sjien.
static func punten() -> Array:
	var pad := ProjectSettings.globalize_path("res://").path_join("../../spel/kern/letters.json")
	var tekst: String = JSON.parse_string(FileAccess.get_file_as_string(pad))["letters"].get("sjien_los", "")
	var uit: Array = LICHTJES
	if tekst.get_slice_count("/") == 4: uit = range(1, 4).map(func(i: int) -> Array: return Array(tekst.get_slice("/", i).strip_edges().split_floats(",")))
	return uit.map(func(q: Array) -> Vector2: return NUL + Vector2(q[0], -q[1]) * S)

static func pan(p := {}) -> Art.Plaat:
	var damp: int = p.get("damp", 0)
	var v := Vel.new(270, 290)
	var op := func(x: float, y: float) -> Vector2: return NUL + Vector2(x, -y) * S
	var l := Letters.lijn("sien_los", S, NUL)
	var knip := 0                                              # waar de want ophoudt en de buik begint
	for i in l.size(): if l[i].x > NUL.x + 95.0 * S and l[i].y < NUL.y: knip = i
	var tanden := Array(l.slice(0, knip + 1)).map(func(q: Vector2) -> Array: return [q.x, q.y])
	var buik := Array(l.slice(knip)).map(func(q: Vector2) -> Array: return [q.x, q.y])
	var van: Vector2 = op.call(96, 2)
	var tot: Vector2 = op.call(212, 46)
	v.st([[van.x, van.y], [tot.x, tot.y]], 4.0, R.IJZER, 3)
	var want := PackedVector2Array([op.call(106, 2), op.call(150, 8), op.call(184, 20), op.call(203, 34), op.call(204, 58), op.call(182, 40), op.call(166, 30), op.call(144, 22), op.call(128, 14), op.call(106, 18)])
	v._vorm(Rect2(op.call(100, 94), Vector2(116, 100) * S), func(q: Vector2) -> bool:
		if Geometry2D.is_point_in_polygon(q, want) or Vel.tot_lijn(q, tanden) <= Letters.DIK * S: return true
		for t: Array in VINGERS: if ((q - op.call(t[0], t[1])) / Vector2(4.0, 6.0)).length() <= 1.0: return true
		return false, R.KLAP, func(x: int, y: int) -> int: return 0 if posmod(x + y, 6) == 0 and posmod(x - y, 6) == 0 else 2, {})
	for t: Array in VINGERS:
		var m: Vector2 = op.call(t[0], t[1])
		for i in 3: v.zet(int(m.x) - 1 + i, int(m.y) - 4 + (1 if i == 0 else 0), R.KLAP, 0)
	var r := Letters._kader_van(buik)
	var rand := r.position.y - 1.5
	var om := PackedVector2Array(buik.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])))
	om.append(Vector2(r.position.x + 1.0, rand))
	om.append(Vector2(r.end.x, rand))
	var hart := Vector2(r.position.x + r.size.x * 0.66, r.position.y + r.size.y * 0.36)
	v._vorm(Rect2(r.position, r.size).grow(5.0), func(q: Vector2) -> bool: return q.y >= rand and (Geometry2D.is_point_in_polygon(q, om) or Vel.tot_lijn(q, buik) <= Letters.DIK * S), R.IJZER,
		func(x: int, y: int) -> int:
			var d := ((Vector2(x + 0.5, y + 0.5) - hart) / Vector2(r.size.x * 0.5, r.size.y * 0.72)).length()
			return 1 if d < 0.24 else 2 if d < 0.55 else 3 if d < 0.95 else 4, {})
	# onderin gloeit hij: hij is heet
	if not p.get("water", false): for y in range(int(r.end.y) - 1, int(r.end.y) + 3): for x in range(int(r.position.x) + 4, int(r.end.x) - 4): if v.vol(x, y) and (y > int(r.end.y) or (x + y) % 2 == 0): v.zet(x, y, R.KLAP, 3)
	var m := Vector2(r.get_center().x - 0.5, rand)
	v.ov(m.x, m.y, r.size.x * 0.5 + 3.2, 3.2, R.IJZER, 1, {"kant": false})
	if p.get("water", false):
		var b: int = p.get("borrel", 0)
		v.ov(m.x, m.y + 0.2, r.size.x * 0.5 + 1.4, 2.1, R.DRUP, 2, {"kant": false, "lijn": false})
		for q: Array in ([[-8, 0, 2.2], [-1, -1, 2.8], [7, 0, 2.0]] if b == 1 else [[-5, -1, 2.8], [3, 0, 2.2], [9, -1, 2.0]] if b == 2 else []): v.ov(m.x + q[0], m.y + q[1], q[2], q[2], R.DRUP, 0)
	else: v.ov(m.x, m.y + 0.2, r.size.x * 0.5 + 1.4, 1.9, R.IJZER, 6, {"kant": false, "lijn": false})
	v.omlijn(6)
	if damp > 0:                                               # slierten zonder rand
		for q: Array in ([[-9, 9, 0], [0, 14, 1], [8, 8, 2]] if damp == 1 else [[-7, 13, 2], [3, 9, 0], [9, 12, 1]]):
			for j in q[1]:
				var x := roundi(m.x + q[0] + 1.8 * sin((j + q[2] * 2) * 0.8))
				for k in (2 if j < q[1] - 4 else 1): v.kleur(x + k, int(m.y) - 5 - j, Color("#FFFEF6") if (j + k) % 5 != 4 else Color("#E9EEF2"))
	var dans: int = p.get("druppels", 0)
	if dans > 0: _druppels(v, DANS[dans - 1] if dans < 5 else DANS[0], dans < 5)
	return v.plaat(M.PAN, licht)

static func _druppels(v: Vel, hoger: Array, vonk: bool) -> void:
	var waar := punten()
	for i in 3: druppel(v, waar[i] + Vector2(0, hoger[i]))
	if vonk: for i in 2:                                       # eronder een wolkje: ze raken de want niet
		for k in 3: v.kleur(int(waar[i].x) - 1 + k, int(waar[i].y) + 5 + (1 if k == 1 else 0), Color("#FFFEF6"))

## Een ronde, dikke druppel, zo groot als een lichtje, met een glimpje licht.
const DRUPPEL := ["....o....", "...obo...", "..obbbo..", ".obwbbbo.", "obwwbbbdo", "obwbbbbdo", "obbbbbddo", ".obbbddo.", "..ooooo.."]
static func druppel(v: Vel, m: Vector2) -> void:
	v.stempel(int(m.x) - 4, int(m.y) - 5, DRUPPEL, {"o": [R.DRUP, 5], "b": [R.DRUP, 1], "w": [R.DRUP, -1], "d": [R.DRUP, 2]})

static func vuurtje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new(270, 290)
	var m := Vector2(M.PAN)
	v.blok(m.x - 14, m.y - 5, m.x + 14, m.y, R.KLAP, func(x: int, _y: int) -> int: return 5 if x < m.x - 8 else 3 if x < m.x + 6 else 2, {"rond": 2.0})
	v.blok(m.x - 15, m.y - 7, m.x + 15, m.y - 4, R.IJZER, 3, {"rond": 1.0})
	for x: int in [-13, 11]: v.blok(m.x + x, m.y - 13, m.x + x + 2, m.y - 6, R.IJZER, 4)
	v.omlijn(6)
	for i in 5:                                                # de vlammen, die blijven helder
		var hoog: int = [[4, 6, 5, 7, 4], [6, 4, 7, 5, 5], [5, 7, 4, 6, 6]][k][i]
		for j in hoog:
			var b := 2.4 * (1.0 - j / float(hoog))
			for x in range(int(m.x - 9 + i * 4.5 - b), int(m.x - 9 + i * 4.5 + b) + 1): v.kleur(x, int(m.y) - 8 - j, Palet.LICHT if j < hoog / 2 and absf(x - m.x + 9 - i * 4.5) < 1.2 else Palet.VUUR if j < hoog - 2 else Color("#F0845C"))
	return v.plaat(M.PAN, licht)
