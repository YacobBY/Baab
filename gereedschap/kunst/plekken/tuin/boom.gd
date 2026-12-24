# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De oude moerbeiboom, met het bordje aan zijn voet. Hij heeft dorst: zijn blad is geel, hangt, en je kijkt tussen de takken door. Met elke letter op zijn bordje wordt hij groener.
##   Boom.boom({"stand": 0})        0 dorst, 1 tot en met 3 steeds groener, 4 vol: groen, en vol rijpe bessen
##   Boom.bord({"licht": true})     het bordje, zoals het licht geeft
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Dakspullen := preload("res://plekken/dak/spullen.gd")
const R := preload("res://plekken/tuin/rijen.gd")
const Licht := preload("res://plekken/tuin/licht.gd")
const Maat := preload("res://plekken/tuin/maten.gd")

## De kruin: bollen [x, y, straal x, straal y] die in elkaar overlopen. Onder rij 138 komt hij niet verder dan kolom 66: daar begint de laatste plant.
const KRUIN := [[18, 92, 40, 30], [52, 100, 27, 24], [-2, 124, 34, 32], [30, 126, 36, 30], [64, 122, 17, 15], [6, 158, 28, 24], [42, 156, 22, 22]]
const BLAD := [[".aab.", "aabbb", "abbbc", ".bbc.", "..c.."], ["aab..", "abbb.", "bbbbc", ".bbc.", "..c.."], ["..aab", ".abbb", "abbbc", ".bbc.", ".c..."], [".aa.", "abba", "abbc", ".bc."]]
const HANGT := [[".a..", "ab..", "abb.", ".bb.", ".bc.", "..c."], ["..a.", ".ab.", ".abb", ".bb.", ".bc.", ".c.."], [".a.", "abb", "abb", ".bc", ".c."]]
const ZON := Vector2(0.62, -0.78)

static func boom(p := {}) -> Art.Plaat:
	var s: int = p.get("stand", 0)
	var v := Vel.new(270, 270)
	_stam(v)
	_kruin(v, [0.0, 0.30, 0.64, 0.92, 1.0][s], [0.44, 0.34, 0.22, 0.12, 0.0][s])
	if s == 4: _bessen(v)
	v.omlijn(6)
	return v.plaat(Maat.BOOM, Licht.op)

## De takken: punten van de stam af, en hoe dik hij begint. Ze lopen naar hun punt toe dun uit; de dunne dragen het blad als de boom dorst heeft.
const TAKKEN := [
	[[[22, 196], [16, 176], [2, 156], [-8, 126], [-6, 98]], 9.0], [[[32, 196], [40, 172], [54, 150], [62, 130], [70, 112]], 8.0], [[[27, 192], [28, 160], [23, 124], [27, 90], [24, 70]], 11.0],
	[[[30, 164], [42, 138], [48, 108], [58, 84]], 6.0], [[[24, 136], [11, 112], [8, 84], [2, 70]], 5.0], [[[52, 153], [48, 134], [40, 118], [42, 100]], 3.6], [[[61, 132], [74, 124], [80, 118]], 2.6],
	[[[48, 108], [38, 92], [38, 76]], 2.6], [[[27, 96], [14, 86], [12, 72]], 2.4], [[[4, 158], [-2, 168], [-4, 174]], 2.6], [[[46, 162], [54, 166], [58, 172]], 2.6],
	[[[55, 90], [66, 94], [72, 102]], 2.2], [[[-6, 118], [6, 108], [14, 104]], 2.2], [[[26, 150], [34, 142], [36, 132]], 2.2], [[[27, 82], [34, 76], [42, 74]], 2.0]]

static func _stam(v: Vel) -> void:
	var bast := func(x: int, y: int) -> int:
		var m := 26.0 + sin(y * 0.045) * 3.0
		var u := (x - m) / 12.0
		var groef := Ruis.vlek(x * 1.9 + sin(y * 0.09) * 5.0, y * 0.32, 4.0, 12)
		return (3 if u < -0.55 else 2 if u < 0.05 else 1 if u < 0.6 else 0) + (2 if groef < 0.26 else -1 if groef > 0.80 else 0)
	v.vh([[12, 252], [13, 226], [14, 204], [16, 190], [24, 180], [30, 180], [38, 190], [38, 206], [38, 226], [41, 250], [50, 259], [53, 263], [38, 261], [31, 264], [23, 261], [10, 265], [0, 263], [6, 257]], R.STAM, bast)
	for t: Array in TAKKEN:
		var l: Array = Vel.vloeiend(t[0])
		for i in l.size() - 1:
			var dik := maxf(1.2, lerpf(t[1], 1.0, i / float(l.size() - 1)))
			v.st([l[i], l[i + 1]], dik, R.STAM, func(x: int, y: int) -> int:
				var opzij: float = x + 0.5 - (l[i][0] + l[i + 1][0]) * 0.5
				return (1 if opzij > dik * 0.18 else 2 if opzij > -dik * 0.22 else 3) + int(Ruis.punt(x / 2, y / 4, 4) < 0.22), {"lijn": false, "kant": false})
	v.ov(27, 208, 3.4, 4.6, R.STAM, 6, {"kant": false})                       # een oud gat, waar eens een tak zat
	v.ov(27.4, 208.6, 2.0, 3.2, R.STAM, 8, {"kant": false, "lijn": false})

## Zo ver is het hier naar de dichtstbijzijnde tak.
static func _tot_tak(p: Vector2) -> float:
	var af := INF
	for t: Array in TAKKEN: af = minf(af, Vel.tot_lijn(p, t[0]))
	return af

static func _veld(x: float, y: float) -> Array:
	var som := 0.0
	var n := Vector2.ZERO
	for b: Array in KRUIN:
		var q := Vector2((x - b[0]) / b[2], (y - b[1]) / b[3])
		var w := 1.0 - q.length_squared()
		if w <= 0.0: continue
		som += w
		n += q * w
	return [som, n / som if som > 0.0 else n]

## `groen` = welk deel van zijn blad alweer groen is, `kaal` = welk deel eraf is.
static func _kruin(v: Vel, groen: float, kaal: float) -> void:
	if kaal < 0.3:                                                            # achter het blad is het donker groen
		for y in range(58, 186):
			for x in range(0, 84):
				var f := _veld(x + 0.5, y + 0.5)
				if f[0] > 0.16 + 0.26 * Ruis.punt(x / 3, y / 3, 3) + kaal * 0.9: v.zet(x, y, R.GROEN, 4 - roundi((f[1] as Vector2).dot(ZON) * 1.1))
	var lijst: Array = []
	var i := 0
	const STAP := 4.4
	for r in 31:
		for c in 22:
			i += 1
			var p := Vector2(-6.0 + (c + (0.5 if r % 2 else 0.0) + (Ruis.punt(i, 1, 3) - 0.5) * 0.9) * STAP, 60.0 + (r + (Ruis.punt(i, 2, 3) - 0.5) * 0.9) * STAP)
			var f := _veld(p.x, p.y)
			if f[0] < 0.05 + 0.16 * Ruis.punt(i, 3, 3): continue
			if Ruis.vlek(p.x, p.y, 13.0, 8) * 0.55 + Ruis.punt(i, 7, 3) * 0.45 < kaal: continue
			if kaal > 0.3 and _tot_tak(p) > 5.0 + 9.0 * groen: continue              # wat dorst heeft hangt aan een tak, en niet in de lucht
			lijst.append([(f[1] as Vector2).dot(ZON) + (Ruis.punt(i, 4, 3) - 0.5) * 0.45, p, i])
	lijst.sort_custom(func(a: Array, c: Array) -> bool: return a[0] < c[0])
	for q: Array in lijst:
		var fris := Ruis.punt(q[2], 11, 3) < groen
		var vormen: Array = BLAD if fris else HANGT
		var rij: Array = R.GROEN if fris else R.DOR
		var t := roundi(-float(q[0]) * 2.3) + (1 if fris else 1)
		v.stempel(roundi(q[1].x) - 2, roundi(q[1].y) - 2, vormen[Ruis.heel(q[2], 5, 3) % vormen.size()], {"a": [rij, t - 1], "b": [rij, t], "c": [rij, t + 2]})

const TROSSEN := [[12, 86], [30, 76], [46, 90], [62, 104], [22, 104], [40, 114], [6, 120], [58, 124], [27, 134], [48, 142], [12, 148], [34, 158], [50, 158], [6, 168], [20, 170]]
static func _bessen(v: Vel) -> void:
	for i in TROSSEN.size():
		var q: Array = TROSSEN[i]
		for k in [2, 3, 2][i % 3]:
			v.stempel(q[0] + [0, 5, 2][k], q[1] + [0, 2, 6][k], [["..s..", ".bab.", "bbabb", "bcbbc", ".bcb.", "..c.."], [".s..", "bab.", "babb", "bcbc", ".bb.", "..c."]][(i + k) % 2], {"s": [R.GROEN, 4], "a": [R.PAARS, 0], "b": [R.PAARS, 2], "c": [R.PAARS, 4]})

# ------------------------------------------------------------------ het bordje

static func bord(p := {}) -> Art.Plaat:
	var t := Penseel.new(52, 64)
	t.bk(24, 40, 28, 62, R.HOUT, {"toon": 4})
	t.bk(26, 40, 28, 62, R.HOUT, {"toon": 3, "op": true, "glad": true})
	t.vh([[2, 4.4], [49.6, 3.2], [50, 9], [49.4, 43.6], [44, 45], [3, 44.4], [2, 38]], R.HOUT, {"toon": 2})
	Dakspullen._nerf(t, Rect2i(0, 0, 52, 47), R.HOUT, 9, 21)
	t.bk(5, 7, 47, 42, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(6, 8, 47, 42, [Dakspullen.BORD], {"lijn": false, "glad": true})
	return Licht.bord(t, Vector2i(26, 61), Rect2i(5, 7, 42, 35), p.get("licht", false))
