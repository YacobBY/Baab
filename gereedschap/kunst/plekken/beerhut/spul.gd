# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er los in het hutje staat en hangt: het tafeltje, het bakje ijs, de streng knoflook, de sloffen, en een reddingsboei. Alles staat op het doek waar het op de plek ook staat (maten.gd).
##   ijsje({"bollen": 3, "soort": "ijs"})      het bakje is de letter Thaa: de lijn van de romp is de rand van het glas, en de bollen liggen precies waar zijn lichtjes komen (spel/kern/letters.json).
##        bollen: 3, 2 (de bovenste is weg), 0 (alleen het bakje). lik: van de bovenste is een hapje af. smelt: 1 er loopt een straaltje, 2 een half bakje, 3 alleen nog een plasje. weg: alleen de lepel ligt er nog
##        soort: "ijs" of "knoflook" (maten.gd, BOLLEN)
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Letters := preload("res://plekken/markt/letters.gd")
const Kamer := preload("res://plekken/beerhut/kamer.gd")
const M := preload("res://plekken/beerhut/maten.gd")
const R := preload("res://plekken/beerhut/rijen.gd")

const S := 0.31                        ## kunstpixels per letterhonderdste
const NUL := Vector2(M.IJS.x - 106.0 * S, M.IJS.y - 4.0)      ## waar (0, 0) van de letter ligt, op de plek
const BOL := 26.0                      ## straal van een bol, in letterhonderdsten: de twee onderste raken elkaar net

static func licht(x: int, y: int) -> float: return Kamer.licht(x, y) - 1.4
static func hel(_x: int, _y: int) -> float: return 0.0

static func _nerf(x: int, y: int, toon: int, zaad: int) -> int:
	var n := Ruis.punt(floori((x + y * 5) / 9.0), y, zaad)
	return toon + (1 if n < 0.16 else -1 if n > 0.93 else 0)

static func tafeltje(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 320)
	var t := M.TAFEL
	for x: int in [t.position.x + 6, t.end.x - 12]: v.blok(x, t.position.y + 5, x + 6, t.end.y, R.TEAL, 4)
	v.blok(t.position.x + 4, t.position.y + 6, t.end.x - 4, t.position.y + 11, R.TEAL, 4)
	v.blok(t.position.x, t.position.y - 3, t.end.x, t.position.y + 6, R.HOUT, func(x: int, y: int) -> int: return _nerf(x, y, 1, 6) if y < t.position.y + 2 else 3, {"rond": 1.5})
	v.omlijn(6)
	return v.plaat(Vector2i(t.get_center().x, t.end.y), licht)

# ------------------------------------------------------------------ het bakje is Thaa

static func vak() -> Rect2: return Letters.vak("thaa_los", S, NUL)

## Waar de drie bollen liggen, op de plek: de lichtjes van Thaa. Eerst de twee onderste, dan de bovenste.
static func punten() -> Array:
	var pad := ProjectSettings.globalize_path("res://").path_join("../../spel/kern/letters.json")
	var tekst: String = JSON.parse_string(FileAccess.get_file_as_string(pad))["letters"]["thaa_los"]
	return range(1, 4).map(func(i: int) -> Vector2:
		var q := tekst.get_slice("/", i).strip_edges().split_floats(",")
		return NUL + Vector2(q[0], -q[1]) * S)

static func ijsje(p := {}) -> Art.Plaat:
	var soort: String = p.get("soort", M.BOLLEN)
	var smelt: int = p.get("smelt", 0)
	var bollen: int = p.get("bollen", 3)
	var v := Vel.new(270, 300)
	_lepel(v, Vector2(74, 271))
	if p.get("weg", false):
		v.omlijn(6)
		return v.plaat(M.IJS, licht)
	var l := Letters.lijn("thaa_los", S, NUL)
	var om := PackedVector2Array(l)                              # het glas: alles tussen de twee randen
	var k := Letters._kader_van(Array(l).map(func(q: Vector2) -> Array: return [q.x, q.y]))
	var rand := maxf(l[0].y, l[-1].y)
	v.blok(M.IJS.x - 11, M.IJS.y - 4, M.IJS.x + 11, M.IJS.y, R.DRUP, 4, {"rond": 1.0})      # een voetje
	v._vorm(k, func(q: Vector2) -> bool: return Geometry2D.is_point_in_polygon(q, om), R.DRUP, func(_x: int, y: int) -> int: return 3 if y > k.end.y - 5 else 2, {"kant": false})
	var plas := {1: 11.0, 2: 15.0, 3: 12.0}.get(smelt, 8.0 if bollen > 0 else 0.0) as float      # gesmolten ijs onderin
	if soort == "ijs" and plas > 0.0: v._vorm(k, func(q: Vector2) -> bool: return q.y > k.end.y - plas + 0.8 * sin(q.x * 0.5) and Geometry2D.is_point_in_polygon(q, om), R.VANILLE, func(x: int, y: int) -> int: return 3 if y > k.end.y - 3 else 2 if x < k.get_center().x else 1, {"kant": false, "lijn": false})
	var q := punten()
	if smelt == 0 or smelt == 1:
		for i in mini(bollen, 3):
			var m: Vector2 = q[i] + Vector2(0, 1.5 if smelt == 1 else 0.0)
			if soort == "knoflook": _teen(v, m, BOL * S)
			else: _bol(v, m, BOL * S - (0.8 if smelt == 1 else 0.0), [R.VANILLE, R.AARDBEI, R.PISTACHE][i], p.get("lik", false) and i == 2)
	elif smelt == 2:                                           # twee lage bultjes
		for i in 2: v._vorm(Rect2(q[i] - Vector2(8, 2), Vector2(16, 14)), func(u: Vector2) -> bool: return ((u - q[i] - Vector2(0, 7)) / Vector2(8.0, 6.5)).length() <= 1.0 and Geometry2D.is_point_in_polygon(u, om), [R.VANILLE, R.AARDBEI][i], 2, {})
	# de rand van het glas: precies de streek die het kind schrijft
	var lijst := Array(l).map(func(u: Vector2) -> Array: return [u.x, u.y])
	v._vorm(k.grow(5.0), func(u: Vector2) -> bool: return Vel.tot_lijn(u, lijst) <= Letters.DIK * S * 0.94, R.PETROL, func(x: int, y: int) -> int: return 2 if y < rand + 3 else 3 if x > k.get_center().x else 4, {"lijn": true})
	for i in 5: v.zet(int(k.end.x) - 9 - i * 2, int(k.end.y) - 7 + i / 2, R.PETROL, 0)      # een glans
	if smelt in [1, 2]:                                        # een straaltje over de rand
		v.st([[l[-1].x - 3, l[-1].y + 1], [l[-1].x - 4, l[-1].y + 9]], 2.6, R.AARDBEI, 2, {"lijn": false})
		v.ov(M.IJS.x - 21, M.IJS.y - 0.5, 6, 1.6, R.AARDBEI, 2, {"lijn": false})
	v.omlijn(6)
	return v.plaat(M.IJS, hel)

static func _bol(v: Vel, m: Vector2, r: float, rij: Array, lik: bool) -> void:
	v._vorm(Rect2(m - Vector2(r, r), Vector2(r, r) * 2.0), func(q: Vector2) -> bool:
		var d := (q - m).length() + 0.35 * sin((q - m).angle() * 9.0)
		return d <= r and not (lik and (q - m - Vector2(r * 0.85, -r * 0.75)).length() < r * 0.72), rij, func(x: int, y: int) -> int:
			var u := (Vector2(x + 0.5, y + 0.5) - m) / r
			var af := (u - Vector2(0.34, -0.40)).length()
			return (0 if af < 0.45 else 1 if af < 0.95 else 2 if af < 1.35 else 3) + (1 if Ruis.punt(x, y, 4) < 0.10 else 0), {"kant": false})

## Een bol knoflook, zo groot als een bol ijs.
static func _teen(v: Vel, m: Vector2, r: float) -> void:
	v.st([[m.x, m.y - r * 0.5], [m.x + 1, m.y - r - 2.0]], 2.4, R.LOOK, 3)
	v._vorm(Rect2(m - Vector2(r, r), Vector2(r, r) * 2.0), func(q: Vector2) -> bool:
		var u := (q - m) / r
		return u.length() <= 1.0 and absf(u.x) <= 0.30 + (u.y + 1.0) * 0.95, R.LOOK, func(x: int, _y: int) -> int:
			var u := (x + 0.5 - m.x) / r
			return 3 if absf(absf(u) - 0.36) < 0.09 else 0 if u > 0.42 and u < 0.7 else 1 if u > -0.4 else 2, {})
	v.st([[m.x - 1.4, m.y + r - 0.8], [m.x + 1.4, m.y + r - 0.8]], 1.4, R.RIET, 5, {"lijn": false})

static func _lepel(v: Vel, m: Vector2) -> void:
	v.st([[m.x - 1, m.y - 1], [m.x + 9, m.y + 1.5]], 1.8, R.IJZER, 2)
	v.ov(m.x - 4, m.y - 1.6, 4.0, 2.2, R.IJZER, 1)

# ------------------------------------------------------------------ aan de wand

## Een streng knoflook aan een spijker. wiebel: -1 of 1. weg: alleen de spijker.
static func knoflook(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 150)
	var m := Vector2(M.KNOFLOOK)
	if not p.get("weg", false):
		var w: float = p.get("wiebel", 0) * 0.13
		var op := func(x: float, y: float) -> Vector2: return m + Vector2(x, y).rotated(w)
		var a: Vector2 = op.call(0, 1)
		var b: Vector2 = op.call(0, 36)
		v.st([[a.x, a.y], [b.x, b.y]], 3.4, R.RIET, func(_x: int, y: int) -> int: return 3 if posmod(y, 4) < 2 else 4)
		for q: Array in [[-6, 13], [6, 15], [-7, 23], [7, 25], [-6, 33], [6, 35], [0, 40]]:
			var c: Vector2 = op.call(q[0], q[1])
			_teen(v, c, 5.8)
	v.st([[m.x - 1, m.y - 1], [m.x + 1, m.y + 1]], 2.6, R.IJZER, 2)
	v.omlijn(6)
	return v.plaat(M.KNOFLOOK, licht)

## Dezelfde streng, in bed: hij ligt op de deken. Voetpunt: M.BEDVOET.
static func knoflook_bed(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 270)
	v.slinger([[56, 199], [72, 203], [92, 201], [110, 204]], 3.4, R.RIET, func(x: int, _y: int) -> int: return 3 if posmod(x, 4) < 2 else 4)
	for q: Array in [[63, 196], [66, 206], [75, 197], [80, 207], [88, 196], [93, 206], [101, 198]]: _teen(v, Vector2(q[0], q[1]), 5.8)
	v.omlijn(6)
	return v.plaat(M.BEDVOET, licht)

## Een reddingsboei, rood met wit, aan een haakje. wiebel: -1 of 1.
static func boei(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 150)
	var m := Vector2(M.BOEI)
	var w: float = p.get("wiebel", 0) * 0.16
	v.st([[m.x, m.y - 22], [m.x - 6, m.y - 13]], 1.4, R.RIET, 3)
	v.st([[m.x, m.y - 22], [m.x + 6, m.y - 13]], 1.4, R.RIET, 3)
	v.st([[m.x - 1, m.y - 23], [m.x + 1, m.y - 23]], 2.4, R.IJZER, 2)
	v._vorm(Rect2(m - Vector2(17, 17), Vector2(34, 34)), func(q: Vector2) -> bool: return (q - m).length() <= 16.5 and (q - m).length() >= 8.0, R.WIT, 2, {})
	for y in range(int(m.y) - 17, int(m.y) + 17): for x in range(int(m.x) - 17, int(m.x) + 17):
		var q := Vector2(x + 0.5, y + 0.5) - m
		if q.length() > 16.4 or q.length() < 8.1: continue
		if posmod(floori((q.angle() + w + PI / 8.0) / TAU * 8.0), 2) == 0: v.zet(x, y, R.KLAP, 3 + (1 if q.length() < 10.0 or q.y > 8.0 else 0) - (1 if q.length() > 14.0 and q.y < 0.0 else 0))
	v.omlijn(6)
	return v.plaat(M.BOEI, licht)

# ------------------------------------------------------------------ op de vloer

## Twee grote sloffen, met een bolletje erop. hop: 1 en 2, er wipt er een op.
static func sloffen(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 290)
	var hop: int = p.get("hop", 0)
	for i in 2:
		var m := Vector2(M.SLOFFEN) + Vector2(-9 + i * 18, (-1 if i == 0 else 0) - (4 if hop == i + 1 else 0))
		v._vorm(Rect2(m.x - 9, m.y - 13, 18, 14), func(q: Vector2) -> bool: return q.y < m.y and (((q - Vector2(m.x, m.y - 5)) / Vector2(8.6, 6.4)).length() <= 1.0 or absf(q.x - m.x) < 6.6 and q.y > m.y - 11 and q.y < m.y - 4), R.KORAAL, 4, {})
		v.ov(m.x, m.y - 10.5, 6.0, 2.6, R.LAKEN, 2)
		v.ov(m.x, m.y - 10.0, 4.2, 1.5, R.KORAAL, 7, {"lijn": false, "kant": false})
		v.ov(m.x, m.y - 5.5, 2.6, 2.4, R.LAKEN, 1)
	v.omlijn(6)
	return v.plaat(M.SLOFFEN, licht)
