# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kar van Nabil, van opzij: leeg, met een palmboom die boven het beeld uitsteekt, of met twee (dan zakt hij door). En de honingpot met zijn bordje, en wat er uit de boom valt.
##   kar({"palmen": 0})      0, 1 of 2; schud: 1 = de blaadjes trillen
##   pot({"stand": "dicht"})      dicht, wip0 en wip1 (het deksel danst), open, vol (honing tot over de rand); licht: de rand van zijn bordje geeft licht
##   dadel({})
## Voetpunt van de kar: M.KAR. Van de pot: M.POT, op de laadvloer. Het lege hout van het bordje is M.POTHOUT.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const M := preload("res://plekken/zeepoort/maten.gd")
const R := preload("res://plekken/zeepoort/rijen.gd")

static func licht(_x: int, _y: int) -> float: return 1.0
static func _nerf(x: int, y: int, toon: int, zaad: int) -> int:
	var n := Ruis.punt(floori((x + y * 5) / 9.0), y, zaad)
	return toon + (1 if n < 0.16 else -1 if n > 0.93 else 0)

static func kar(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var n: int = p.get("palmen", 0)
	var zak := 5.0 if n > 1 else 0.0                            # aan de kant van de bomen zakt hij door
	var b := M.BAK
	var hoog := func(x: float) -> float: return b.position.y + zak * clampf((52.0 - x) / 52.0, 0.0, 1.0)
	v.ov(M.KAR.x + 2, M.KAR.y, 46, 3.4, [Color("#9C96AC"), Color("#9C96AC"), Color("#9089A2")], 0, {"kant": false, "lijn": false})
	if n > 1: _palm(v, Vector2(M.PALM2.x, hoog.call(M.PALM2.x)), Vector2(14, -92), 31.0, p.get("schud", 0) + 1, 7)
	if n > 0: _palm(v, Vector2(M.PALM.x, hoog.call(M.PALM.x)), Vector2(8, -150), 46.0, p.get("schud", 0), 3)
	# de bodem en de zijkant
	v.vh([[b.position.x, hoog.call(0.0)], [52, b.position.y], [b.end.x, b.position.y], [b.end.x, b.end.y], [52, b.end.y], [b.position.x, hoog.call(0.0) + 8]], R.HOUT, func(x: int, y: int) -> int: return _nerf(x, y, 3, 6))
	v.st([[b.end.x - 2, b.position.y + 5], [b.end.x + 12, b.end.y + 14]], 3.0, R.HOUT, 4)      # de boom om aan te trekken, op de grond
	for x: int in [20, 66]: _wiel(v, Vector2(x, M.KAR.y - 13 + (zak * 0.4 if x < 30 else 0.0)))
	v.omlijn(6)
	return v.plaat(M.KAR, licht)

static func _wiel(v: Vel, m: Vector2) -> void:
	v.ov(m.x, m.y, 13, 13, R.HOUT, 4, {})
	v.ov(m.x, m.y, 9.6, 9.6, R.HAVEN, 6, {"kant": false, "lijn": false})
	for i in 4:
		var a := i * PI / 4.0 + 0.3
		var u := Vector2.from_angle(a) * 10.0
		v.st([[m.x - u.x, m.y - u.y], [m.x + u.x, m.y + u.y]], 2.0, R.HOUT, 3, {"lijn": false})
	v.ov(m.x, m.y, 3.4, 3.4, R.KOPERGLANS, 3, {})

## Een palmboom in een pot. `op`: hoeveel zijn kruin van de voet af staat.
static func _palm(v: Vel, voet: Vector2, op: Vector2, groot: float, schud: int, zaad: int) -> void:
	var half := groot * 0.29
	var rand := voet.y - groot * 0.52
	var top := voet + op
	var stam := Vel.vloeiend([[voet.x, rand + 2], [voet.x + op.x * 0.1 - 2, rand + (top.y - rand) * 0.45], [top.x, top.y]])
	for i in stam.size() - 1: v.st([stam[i], stam[i + 1]], lerpf(8.0, 5.0, i / float(stam.size())) * groot / 46.0, R.STAM, 3, {"lijn": false})
	for y in range(int(top.y), int(rand) + 2): for x in range(int(voet.x) - 14, int(top.x) + 14):      # ringen in de bast
		if v.vol(x, y) and posmod(y + (x % 3), 7) == 0 and Vel.tot_lijn(Vector2(x + 0.5, y + 0.5), stam) < 5.0: v.zet(x, y, R.STAM, 5)
	# de pot
	v.vh([[voet.x - half, rand], [voet.x + half, rand], [voet.x + half * 0.72, voet.y], [voet.x - half * 0.72, voet.y]], R.KLEI, func(x: int, _y: int) -> int: return 4 if x < voet.x - half * 0.4 else 2 if x > voet.x + half * 0.2 else 3)
	v.blok(voet.x - half - 2, rand - 3, voet.x + half + 2, rand + 3, R.KLEI, 2, {"rond": 1.5})
	# de dadels, onder de kruin
	for q: Vector2 in [Vector2(-7, 9), Vector2(7, 10)]:
		for i in 9: v.ov(top.x + q.x * groot / 46.0 + (i % 3 - 1) * 2.6, top.y + q.y * groot / 46.0 + (i / 3) * 3.0, 1.9, 2.2, R.DADEL, 1 + i % 3, {"kant": false, "lijn": false})
	# de blaadjes: lange bogen, elk met veertjes die naar beneden hangen
	for i: int in [0, 6, 1, 5, 2, 4, 3]:
		var a := lerpf(-PI - 0.35, 0.35, i / 6.0) + (0.05 if (schud + i) % 2 else 0.0)
		var ver := groot * (0.98 + 0.12 * Ruis.punt(i, zaad, 5))
		var eind := top + Vector2(cos(a), sin(a) * 0.72) * ver + Vector2(0, groot * 0.30 + (1.0 if schud % 2 else 0.0))
		var bocht := top + Vector2(cos(a) * 0.52, sin(a) * 0.72 - 0.14) * ver
		var nerf := Vel.vloeiend([[top.x, top.y], [bocht.x, bocht.y], [eind.x, eind.y]])
		var lang := nerf.size()
		for j in range(1, (lang - 1) * 3):
			var u := j / 3.0
			var k := mini(int(u), lang - 2)
			var q := Vector2(nerf[k][0], nerf[k][1]).lerp(Vector2(nerf[k + 1][0], nerf[k + 1][1]), u - k)
			var veer := groot * 0.24 * sin(clampf(u / (lang - 1.0) * 0.96 + 0.06, 0.0, 1.0) * PI)
			for s: float in [-1.0, 1.0]:
				var tip := q + Vector2(s * veer * 0.45 + cos(a) * veer * 0.5, veer * (0.95 if s * cos(a) < 0.0 else 0.55))
				v.st([[q.x, q.y], [tip.x, tip.y]], 1.1, R.PALM, (3 if s < 0.0 else 2) + (1 if i in [0, 6] else 0) + j % 2, {"kant": false, "lijn": false})
		v.st(nerf, 1.4, R.PALM, 1, {"kant": false, "lijn": false})

static func dadel(_p := {}) -> Art.Plaat:
	var v := Vel.new(20, 20)
	v.ov(10, 12, 3.4, 4.4, R.DADEL, 2, {"bol": true})
	v.blok(9, 6, 11, 8, R.PALM, 3, {})
	v.omlijn(6)
	return v.plaat(Vector2i(10, 16), licht)

# ------------------------------------------------------------------ de honingpot

static func pot(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 290)
	var m := Vector2(M.POT)
	var rand := m.y - 27.0
	v._vorm(Rect2(m.x - 18, rand, 36, 27), func(q: Vector2) -> bool: return ((q - Vector2(m.x, m.y - 12.0)) / Vector2(17.5, 15.5)).length() <= 1.0 and q.y < m.y, R.KLEI, func(x: int, y: int) -> int: return (2 if x > m.x + 5 else 4 if x < m.x - 9 else 3) + (1 if y > m.y - 5 else 0), {})
	v.blok(m.x - 13, rand - 3, m.x + 13, rand + 3, R.KLEI, 2, {"rond": 1.5})
	if stand in ["open", "vol"]:
		v.ov(m.x, rand - 2, 11.4, 2.6, R.HONING if stand == "vol" else R.KLEI, 1 if stand == "vol" else 7, {"kant": false})
		if stand == "vol":                                       # tot over de rand
			for q: Array in [[-9, 5], [8, 3]]: v.st([[m.x + q[0], rand - 1], [m.x + q[0], rand + q[1]]], 3.4, R.HONING, 2, {"lijn": false})
			v.ov(m.x + 4, rand - 3, 3.0, 0.9, R.HONING, 0, {"kant": false, "lijn": false})
	else:
		var wip: float = {"wip0": 5.0, "wip1": 3.0}.get(stand, 0.0)
		var scheef: float = {"wip0": 1.6, "wip1": -1.6}.get(stand, 0.0)
		if wip > 0.0: v.ov(m.x, rand - 2, 11.4, 2.2, R.KLEI, 7, {"kant": false})
		v.vh([[m.x - 14, rand - 3 - wip + scheef], [m.x - 10, rand - 8 - wip + scheef], [m.x + 10, rand - 8 - wip - scheef], [m.x + 14, rand - 3 - wip - scheef]], R.KLEI, 1)
		v.ov(m.x, rand - 10 - wip, 3.0, 2.6, R.KLEI, 2)
	var h := M.POTHOUT
	for k: int in [-1, 1]: v.st([[m.x + k * 10, rand + 1], [m.x + k * 14, h.position.y - 2]], 1.2, R.RIET, 4, {"lijn": false})
	v.blok(h.position.x - 3, h.position.y - 3, h.end.x + 3, h.end.y + 3, R.HOUT, func(x: int, y: int) -> int: return _nerf(x, y, 2, 11), {"rond": 1.5})
	for y in range(h.position.y, h.end.y): for x in range(h.position.x, h.end.x): v.kleur(x, y, Spullen.BORD)
	if p.get("licht", false): for x in range(h.position.x - 1, h.end.x + 1): for y in range(h.position.y - 1, h.end.y + 1):
		if not h.has_point(Vector2i(x, y)): v.kleur(x, y, Palet.LICHT if y < h.position.y or x >= h.end.x else Palet.LICHT_D)
	v.omlijn(6)
	return v.plaat(M.POT, licht)
