# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De muur van klimop naast de boom. Er zit iets achter: aan het eind van hoofdstukje 7 tilt een tak hem op, en dan loopt daar een paadje, met aan het eind een schuine punt.
##   Klimop.klimop({"stand": "dicht"})      dicht, ritselt, tilt (hij gaat omhoog) of paadje (open)
const Art := preload("res://kern/art.gd")
const Doek := preload("res://beeld1/doek.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const R := preload("res://plekken/tuin/rijen.gd")
const Licht := preload("res://plekken/tuin/licht.gd")
const Maat := preload("res://plekken/tuin/maten.gd")

const VOL := [[50, 196, 23, 13], [30, 214, 26, 34], [60, 214, 20, 24], [64, 236, 19, 24], [40, 240, 34, 20], [12, 232, 26, 30], [81, 230, 7, 28]]      ## bollen [x, y, straal x, straal y]
const BLAD := [["..a..", "aabbb", ".bbbc", ".bcb.", "..c.."], [".a.a.", "aabbb", "abbbc", ".bbc.", "..c.."], ["a.ab.", "abbbb", ".bbbc", "..bc."], [".aa.", "abbb", "bbbc", ".bc."]]
const ZON := Vector2(0.62, -0.78)
const GAT := Vector3(63, 212, 14.5)    ## de opening: midden, de rij waar de boog begint, en half zo breed

static func in_gat(x: float, y: float, op: float) -> float:
	var top := lerpf(Maat.KLIMOP.y + 2.0, GAT.y, op)                          # hij gaat van onder naar boven open
	return GAT.z - Vector2(x - GAT.x, (y - top) * (1.0 if op >= 1.0 else 1.7)).length() if y < top else GAT.z - absf(x - GAT.x)

static func klimop(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var op: float = {"tilt": 0.42, "paadje": 1.0}.get(stand, 0.0)
	var v := Vel.new(270, 270)
	var weg := func(x: float, y: float) -> float: return in_gat(x, y, op) + 2.2 * (Ruis.vlek(x, y, 5.0, 33) - 0.5) if op > 0.0 else -99.0
	if op > 0.0: _erachter(v, op)
	for y in range(182, Maat.KLIMOP.y + 2):
		for x in range(0, 86):
			if weg.call(x + 0.5, y + 0.5) > 1.0: continue
			var f := _veld(x + 0.5, y + 0.5)
			if f[0] > 0.10 + 0.24 * Ruis.punt(x / 3, y / 3, 21): v.zet(x, y, R.KLIMOP, 5 - roundi((f[1] as Vector2).dot(ZON) * 0.8))
	var lijst: Array = []
	var i := 0
	const STAP := 4.3
	for r in 18:
		for c in 22:
			i += 1
			var q := Vector2(-4.0 + (c + (0.5 if r % 2 else 0.0) + (Ruis.punt(i, 1, 22) - 0.5) * 0.9) * STAP, 183.0 + (r + (Ruis.punt(i, 2, 22) - 0.5) * 0.9) * STAP)
			var f := _veld(q.x, q.y)
			if f[0] < 0.04 + 0.12 * Ruis.punt(i, 3, 22) or q.y > Maat.KLIMOP.y + 1: continue
			if weg.call(q.x, q.y) > (0.0 if q.x < GAT.x else 1.4): continue
			if stand == "ritselt": q += Vector2(roundf(sin(i * 1.3) * 1.3), roundf(cos(i * 0.9)))
			lijst.append([(f[1] as Vector2).dot(ZON) + (Ruis.punt(i, 4, 22) - 0.5) * 0.7, q, i])
	lijst.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for q: Array in lijst: _blad(v, q[1], q[2], roundi(-float(q[0]) * 1.8) + 2)
	if op > 0.0: _tak(v, op)
	for q: Array in [[74, 244, 12], [80, 236, 9], [48, 248, 8]]:              # ranken die over het gras kruipen
		if op >= 1.0 and q[0] == 48: continue
		for k in q[2] / 3: _blad(v, Vector2(q[0] + k * 2.6, q[1] + 6.0 + sin(k * 1.4) * 1.6), q[0] + k, 2)
	v.omlijn(7)
	if op > 0.0: _uitloop(v)
	return v.plaat(Maat.KLIMOP, Licht.op)

## Waar het paadje de tuin in komt: het zand loopt een stukje door over het gras, met polletjes langs de rand. Zonder donkere lijn eronder.
static func _uitloop(v: Vel) -> void:
	var y0 := Maat.KLIMOP.y + 1
	for y in range(y0, y0 + 7):
		for x in range(47, 80):
			v.wis(x, y)
			var midden := 64.0 + 3.0 * sin((y0 - 228) * 0.11) + (y - y0) * 0.3
			var rand := 11.5 - pow((y - y0) / 6.0, 2.0) * 9.0 + 2.4 * (Ruis.vlek(x, y * 2.0, 4.0, 43) - 0.5) - absf(x + 0.5 - midden)
			if rand > 0.0: v.zet(x, y, R.VLOER, 0 if rand > 1.2 else 2)
			elif y == y0: v.zet(x, y, R.GRAS, 1 + Ruis.heel(x, 4, 43) % 2)
	for i in 14:
		var x := 48 + i * 2 + Ruis.heel(i, 1, 41) % 3 + (2 if i > 9 else 0)
		if absf(x - 65.0) < 7.0 and i % 3 > 0: continue
		for j in 2 + Ruis.heel(i, 2, 41) % 3: v.zet(x + (j / 2) * (1 if i % 2 else -1), y0 + 2 - j - Ruis.heel(i, 3, 41) % 2, R.GRAS, 4 - mini(j, 3))

static func _veld(x: float, y: float) -> Array:
	var som := 0.0
	var n := Vector2.ZERO
	for b: Array in VOL:
		var q := Vector2((x - b[0]) / b[2], (y - b[1]) / b[3])
		var w := 1.0 - q.length_squared()
		if w <= 0.0: continue
		som += w
		n += q * w
	return [som, n / som if som > 0.0 else n]

static func _blad(v: Vel, q: Vector2, nr: int, t: int) -> void:
	v.stempel(roundi(q.x) - 2, roundi(q.y) - 2, BLAD[Ruis.heel(nr, 5, 22) % BLAD.size()], {"a": [R.KLIMOP, t - 1], "b": [R.KLIMOP, t], "c": [R.KLIMOP, t + 2]})

## Een tak van de moerbeiboom houdt de klimop omhoog, met een paar ranken eroverheen.
static func _tak(v: Vel, op: float) -> void:
	var top := lerpf(Maat.KLIMOP.y - 8.0, GAT.y - GAT.z - 1.0, op)
	v.slinger([[32, 206], [42, top + 8.0], [58, top], [76, top + 3.0], [85, top - 4.0]], 4.4, R.STAM, 1)
	v.slinger([[72, top + 2.0], [78, top + 9.0]], 2.4, R.STAM, 2)
	for k in 9:
		var x := 40.0 + k * 5.0
		_blad(v, Vector2(x, top + 5.0 - 4.0 * sin((x - 36.0) / 14.0) + (k % 3) * 2.0), 60 + k, 1 + k % 2)

## Wat je dan ziet: een zonnig paadje, met aan het eind iets groots onder de klimop, en daarachter de zee. Alleen een schuine punt steekt eruit.
static func _erachter(v: Vel, op: float) -> void:
	for y in range(188, Maat.KLIMOP.y + 2):
		for x in range(44, 84):
			if in_gat(x + 0.5, y + 0.5, op) <= -1.0: continue
			var midden := 64.0 + 3.0 * sin((y - 228) * 0.11)
			var half := 2.0 + (y - 228) * 0.42
			if y >= 228 and absf(x + 0.5 - midden) < half: v.zet(x, y, R.VLOER, 0 if absf(x + 0.5 - midden) < half - 1.0 else 2)
			elif y >= 228: v.zet(x, y, R.GRAS, 1 if Ruis.punt(x / 2, y, 5) > 0.25 else 2)
			elif y > _bult(x + 0.5): v.zet(x, y, R.KLIMOP, 4)
			elif y >= EINDER: v.kleur(x, y, R.ZEE[1 if y == EINDER else 3 if Ruis.punt(x / 4, y, 7) > 0.22 else 2])
			else: v.kleur(x, y, R.LUCHT[clampi(Doek.trap(2.0 + (y - 194) / 5.0, x, y), 0, 6)])
	for i in 60:                                                              # de bult is ook klimop, maar verder weg: met kleinere blaadjes
		var q := Vector2i(50 + int((i % 12) * 2.5) + Ruis.heel(i, 1, 44) % 2, 206 + int((i / 12) * 4.4) + Ruis.heel(i, 2, 44) % 3)
		if q.y - 1 <= _bult(q.x) or q.y > 226 or in_gat(q.x, q.y, op) <= 1.0: continue
		var t := 0 if q.x > 62 else 1
		v.stempel(q.x - 1, q.y - 1, ["ab.", ".bb"] if i % 2 else [".ab", "bb."], {"a": [R.KLIMOP, t], "b": [R.KLIMOP, t + 1]})
	if op >= 1.0: _punt(v)

const EINDER := 209                    ## de rij waar de zee begint
const DAAL := [[44, 88], [58, 69], [80, 43], [67, 19], [33, 14], [12, 3]]      ## de streek van Daal (spel/kern/letters.json, daal_los), in letterhonderdsten, y omhoog

## De bovenkant van de bult, met een piek onder de balk.
static func _bult(x: float) -> float:
	var rond := 229.0 - 11.5 * sqrt(maxf(0.0, 1.0 - pow((x - 65.0) / 14.5, 2.0)))
	var piek := lerpf(206.0, 221.0, (64.0 - x) / 7.0) if x < 64.0 else lerpf(206.0, 214.0, (x - 64.0) / 7.0) if x < 71.0 else 999.0
	return minf(rond, piek)

## Wat eruit steekt is een kromme balk van licht hout: de letter Daal, in het klein. In hoofdstukje 8 staat diezelfde balk groot voor je (plekken/tuinhuis/huis.gd).
static func _punt(v: Vel) -> void:
	var lijn := Vel.vloeiend(DAAL.map(func(q: Array) -> Array: return [65.0 + (q[0] - 46) * 0.19, 221.0 - (q[1] - 4) * 0.19]))
	for y in range(200, 227):
		for x in range(54, 78):
			var q := Vector2(x + 0.5, y + 0.5)
			var af := Vel.tot_lijn(q, lijn)
			if af > 2.7: continue
			var zon := Vel.tot_lijn(q + Vector2(0.9, -1.1), lijn) - af            # hij is rond, en de zon komt van rechtsboven
			v.kleur(x, y, R.HOUT[5] if af > 1.8 else R.HOUT[1] if zon > 0.3 else R.HOUT[2] if zon > -0.7 else R.HOUT[3])
