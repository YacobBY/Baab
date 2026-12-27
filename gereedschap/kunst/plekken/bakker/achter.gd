# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er achter de losse dingen ligt: de lucht van de ochtend, de zee met een laag muurtje, de roze gevel, de bakkerij zoals je die door het luik en door de deur ziet, en de stenen van het plein.
## Het is hier dag. De nacht, en hoe het licht wordt, legt het spel eroverheen (spel/plekken/bakker/dageraad.gd): die leest de dakrand uit bakker.json (`daklijn`).
##   Achter.lucht(x, y) -> Color      onder nul voor de lucht boven het beeld
##   Achter.teken(schaduw) -> Image   270 bij 360, alles onder de lucht. schaduw(x, y) -> trappen donkerder op de grond
const Doek := preload("res://beeld1/doek.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/bakker/maten.gd")
const R := preload("res://plekken/bakker/rijen.gd")
const HEMEL: Array = [Color("#86C6EE"), Color("#93CDEF"), Color("#A3D5F0"), Color("#B6DEF1"), Color("#CAE7EF"), Color("#DEEEE6"), Color("#F0F1D8"), Color("#FDF0CB")]      ## dezelfde acht als DAG in dageraad.gd

static func lucht(x: int, y: int) -> Color: return HEMEL[clampi(Doek.trap(0.6 + 7.2 * maxf(0.0, y) / M.EINDER + minf(0.0, y) / 90.0, x, y), 0, HEMEL.size() - 1)]

static func teken(schaduw: Callable) -> Image:
	var d := Vel.new(270, 360)
	_zee(d)
	_muurtje(d)
	_gevel(d)
	_binnen(d)
	_gang(d)
	_grond(d)
	return d.klaar(func(x: int, y: int) -> float:
		if M.OPENING.has_point(Vector2i(x, y)) or M.DEUR.has_point(Vector2i(x, y)): return 0.0
		return 0.6 if y < M.GROND else schaduw.call(x, y))

# ------------------------------------------------------------------ rechts, naast het huis

static func _zee(d: Vel) -> void:
	for y in range(M.EINDER, M.MUUR + 2): for x in range(M.GEVEL, 270):
		var diep := y - M.EINDER
		var golf := Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 11) / (3.0 + diep / 9.0)), y, 8)
		d.zet(x, y, R.ZEE, 0 if diep == 0 else clampi(1 + diep / 8 - (2 if golf > 0.86 else 0), 0, 6))
	# de rots onder de toren
	for x in range(228, 262):
		var hoog := roundi(7.0 * sin((x - 228) / 34.0 * PI) + 1.6 * Ruis.punt(x / 3, 1, 4))
		for j in hoog: d.zet(x, M.MUUR - 1 - j, R.KEI, 3 if j == hoog - 1 else 5 if x < 240 else 4)

## Een laag muurtje van grote stenen, met een rand erop en een rank die eroverheen hangt.
static func _muurtje(d: Vel) -> void:
	for y in range(M.MUUR, M.GROND):
		var rij := floori((y - M.MUUR) / 12.0)
		for x in range(M.GEVEL, 270):
			var u := x + (10 if rij % 2 else 0)
			var naad := posmod(y - M.MUUR, 12) == 11 or posmod(u, 21) == 0
			d.zet(x, y, R.KALK, 4 if naad else 1 + Ruis.heel(floori(u / 21.0), rij, 5) % 2 + (1 if x < M.GEVEL + 5 else 0))
	for y in range(M.MUUR - 3, M.MUUR + 4): for x in range(M.GEVEL, 270): d.zet(x, y, R.BLOK, 5 if y == M.MUUR + 3 else 4 if posmod(x + 4, 24) == 0 else 0 if y < M.MUUR - 1 else 2)
	for i in 46:
		var t := i / 45.0
		var q := Vector2(270.0 - 26.0 * t + 5.0 * sin(t * 9.0), M.MUUR - 3 + 34.0 * t * t + 6.0 * Ruis.punt(i, 2, 7))
		d.ov(q.x, q.y, 2.6 + Ruis.punt(i, 3, 7) * 1.8, 2.2, R.KLIMOP, 1 + Ruis.heel(i, 4, 7) % 3, {"kant": false})
		if i % 6 == 2: d.ov(q.x - 1, q.y + 1, 1.7, 1.7, R.KORAAL, 1, {"lijn": false, "kant": false})

# ------------------------------------------------------------------ het huis

static func _gevel(d: Vel) -> void:
	for y in range(M.DAK + 8, M.GROND): for x in M.GEVEL:
		var kaal := Ruis.vlek(x * 1.0, y * 1.3, 16.0, 11) > 0.76 or y > M.GROND - 12 + 4 * Ruis.vlek(x * 1.0, 1.0, 9.0, 2)
		if kaal:
			var rij := floori(y / 7.0)
			var u := x + (7 if rij % 2 else 0)
			d.zet(x, y, R.PAN, 4 if posmod(y, 7) == 6 or posmod(u, 14) == 0 else 1 + Ruis.heel(floori(u / 14.0), rij, 5) % 2)
		else: d.zet(x, y, R.GEVEL, 1 + (1 if Ruis.vlek(x * 0.7, y * 1.1, 24.0, 9) > 0.62 else 0) + (1 if y < M.DAK + 14 else 0) + (1 if Ruis.punt(x / 3, y / 2, 6) < 0.03 else 0))
	for y in range(M.DAK + 8, M.GROND): for x in range(M.GEVEL - 3, M.GEVEL): d.zet(x, y, R.GEVEL, [2, 1, 0][x - M.GEVEL + 3])
	# een rij dakpannen boven op de gevel, en een lijst eronder
	for y in range(M.DAK, M.DAK + 9): for x in M.GEVEL:
		var u := posmod(x + 3, 12)
		var bol := absf(u - 5.5)
		if y < M.DAK + 2 and bol > 4.4: d.zet(x, y, R.PAN, 5)
		else: d.zet(x, y, R.PAN, 5 if bol > 5.0 else (0 if u in [6, 7] else 1 if u > 3 else 3) + (2 if y == M.DAK + 8 else 0) + (1 if y > M.DAK + 5 else 0))
	for y in range(M.DAK + 9, M.DAK + 13): for x in M.GEVEL: d.zet(x, y, R.WIT, [4, 1, 2, 5][y - M.DAK - 9])
	# een plint
	for y in range(M.GROND - 5, M.GROND): for x in M.GEVEL: d.zet(x, y, R.BLOK, 5 if y == M.GROND - 1 else 4 if posmod(x, 26) == 0 else 1 if y == M.GROND - 5 else 2)
	# de lijst om het luik
	var o := M.OPENING
	d.blok(o.position.x - 5, o.position.y - 6, o.end.x + 5, o.end.y + 2, R.HOUT, func(x: int, y: int) -> int: return 2 + (1 if Ruis.punt(floori((x + y * 5) / 9.0), y, 3) < 0.15 else 0), {"rond": 1.0})
	# en de stenen boog om de deur
	var r := M.DEUR
	var m := Vector2(r.get_center().x, r.position.y + r.size.x / 2.0)
	for y in range(r.position.y - 9, M.GROND): for x in range(r.position.x - 9, r.end.x + 9):
		var q := Vector2(x + 0.5, y + 0.5) - m
		var af := q.length() if q.y < 0.0 else absf(q.x)
		if af < r.size.x / 2.0 or af > r.size.x / 2.0 + 7.0: continue
		var steen := fposmod(rad_to_deg(q.angle()) + 180.0, 180.0) / 16.4 if q.y < 0.0 else q.y / 12.0
		var naad := absf(steen - roundf(steen)) * (af * 0.286 if q.y < 0.0 else 12.0) < 0.6
		d.zet(x, y, R.BLOK, 4 if naad or af > r.size.x / 2.0 + 6.0 else 3 if af < r.size.x / 2.0 + 1.2 else 1 + floori(steen) % 2)

## De bakkerij door het open luik: links de mond van de oven, met vuur; achterin een plank voor de broden, en bovenin de plank waar het bolletje deeg op ligt. Zolang het luik dicht is zie je er niets van.
static func _binnen(d: Vel) -> void:
	var o := M.OPENING
	for y in range(o.position.y, o.end.y + 1): for x in range(o.position.x, o.end.x):
		var ver := (Vector2(x - 104.0, (y - 192.0) * 1.1)).length()                  # het vuur schijnt op de muur
		var rij := floori(y / 8.0)
		var u := x + (8 if rij % 2 else 0)
		d.zet(x, y, R.BINNEN, clampi(int(1.4 + ver / 34.0), 1, 5) + (1 if posmod(y, 8) == 7 or posmod(u, 17) == 0 else 0) + (1 if y < o.position.y + 4 or x < o.position.x + 3 else 0))
	# de oven: een boog van baksteen met vuur erin
	var m := Vector2(105, 190)
	d._vorm(Rect2(m.x - 21, m.y - 21, 42, 40), func(q: Vector2) -> bool: return (q - m).length() < 20.5 if q.y < m.y else absf(q.x - m.x) < 20.5, R.PAN, func(x: int, y: int) -> int:
		var q := Vector2(x + 0.5, y + 0.5) - m
		var s := fposmod(rad_to_deg(q.angle()) + 180.0, 180.0) / 20.0 if q.y < 0.0 else q.y / 7.0
		return 4 if absf(s - roundf(s)) < 0.09 else 2, {})
	d._vorm(Rect2(m.x - 14, m.y - 14, 28, 34), func(q: Vector2) -> bool: return (q - m).length() < 13.5 if q.y < m.y else absf(q.x - m.x) < 13.5, R.VUUR, func(x: int, y: int) -> int:
		var v := (y - m.y + 13.0) / 28.0 + (Ruis.vlek(x * 2.2, y * 0.9, 7.0, 5) - 0.5) * 0.7
		return 1 if v > 0.82 else 2 if v > 0.6 else 4 if v > 0.36 else 7, {"kant": false})
	for q: Array in [[M.ACHTERPLANK, 1], [M.PLANK, 0]]:
		d.blok(o.position.x, q[0], o.end.x, q[0] + 4, R.HOUT, func(_x: int, y: int) -> int: return q[1] + (1 if y < q[0] + 1 else 3 if y < q[0] + 3 else 5), {"kant": false})
		for x in range(o.position.x, o.end.x): for j in 2: d.tint(x, q[0] + 4 + j, 1)
	# op de bovenste plank: een kruikje, een stapel kommen en een deegrol
	d.ov(94, M.PLANK - 3.5, 4.4, 4.0, R.PETROL, 2, {"bol": true})
	d.blok(110, M.PLANK - 4, 122, M.PLANK, R.WIT, 2, {"rond": 2.0})
	d.st([[138, M.PLANK - 2.5], [162, M.PLANK - 2.5]], 4.6, R.KORST, 1)

## Achter de deur: een gang in hetzelfde warme licht, met een tegelvloer en zakken meel.
static func _gang(d: Vel) -> void:
	var r := M.DEUR
	var m := Vector2(r.get_center().x, r.position.y + r.size.x / 2.0)
	for y in range(r.position.y, M.GROND): for x in range(r.position.x, r.end.x):
		var q := Vector2(x + 0.5, y + 0.5) - m
		if (q.length() if q.y < 0.0 else absf(q.x)) >= r.size.x / 2.0: continue
		if y > 236: d.zet(x, y, R.KORST, (4 if posmod(floori((x - m.x) / (0.6 + (y - 236) / 30.0) / 8.0) + floori(sqrt(y - 236.0) * 1.4), 2) else 2))
		else: d.zet(x, y, R.BINNEN, clampi(int(1.2 + (Vector2(x, y) - Vector2(52, 214)).length() / 26.0), 1, 5) + (1 if posmod(y, 9) == 8 else 0))
	for q: Array in [[25, 240, 12, 22], [52, 238, 10, 17]]:
		d.blok(q[0] - q[2], q[1] - q[3], q[0] + q[2], q[1], R.DEEG, func(x: int, _y: int) -> int: return 3 if x < q[0] else 2, {"rond": 5.0})
		d.st([[q[0] - 4, q[1] - q[3] + 3], [q[0] + 4, q[1] - q[3] + 3]], 2.0, R.HOUT, 4)

# ------------------------------------------------------------------ de grond

## De stenen van het plein, groter naar voren toe, met een streepje meel voor de deur.
static func _grond(d: Vel) -> void:
	var y := M.GROND
	var rij := 0
	while y < 360:
		var hoog := roundi(5.0 + (y - M.GROND) / 13.0)
		var breed := 18.0 + (y - M.GROND) / 5.0
		for j in hoog:
			if y + j >= 360: break
			for x in 270:
				var u := (x - 135.0) / breed + (0.5 if rij % 2 else 0.0)
				var k := floori(u)
				var f := (u - k) * breed
				var toon: int = [1, 2, 1, 1, 2, 1, 2, 1, 2][Ruis.heel(k, rij, 31) % 9]
				if j == hoog - 1 or f < 1.0: toon = 4
				elif j == 0 or f > breed - 1.6: toon -= 1
				elif Ruis.punt(x / 2, y + j, 6) < 0.03: toon += 1
				d.zet(x, y + j, R.PLAVEI, maxi(0, toon))
		y += hoog
		rij += 1
	# de stoep voor de deur
	d.blok(M.DEUR.position.x - 11, M.GROND - 2, M.DEUR.end.x + 11, M.GROND + 6, R.BLOK, func(x: int, yy: int) -> int: return 0 if yy < M.GROND + 2 else 4 if posmod(x, 24) == 0 else 2)
	for q: Array in [[40, 268, 30, 5], [104, 266, 26, 4], [214, 344, 36, 6]]:
		for yy in range(q[1] - q[3], q[1] + q[3] + 1): for x in range(q[0] - q[2], q[0] + q[2] + 1):
			var r := (Vector2(x + 0.5 - q[0], yy + 0.5 - q[1]) / Vector2(q[2], q[3])).length() + (Ruis.vlek(x * 1.0, yy * 2.6, 7.0, 13) - 0.5) * 0.9
			if yy > M.GROND + 5 and r < 0.9 and (r < 0.5 or (x + yy) % 2 == 0): d.zet(x, yy, R.DEEG, 1)
