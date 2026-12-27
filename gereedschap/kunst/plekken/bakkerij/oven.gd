# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De oven, links: een blok van baksteen met een ronde mond, een deurtje met een ruitje, een vak met hout eronder, en de lange schep ertegenaan. Alles staat op het doek waar het op de plek ook staat (maten.gd).
##   oven({"stand": "dicht", "beeld": 0})     dicht: het deurtje met zijn ruitje, en daarachter vuur (beeld 0 tot 3) · open: het deurtje staat open, en je kijkt in het vuur · na: hij gloeit alleen nog
##        rauw dik bruin: het deurtje is dicht, en achter het ruitje wordt er iets gebakken. Je ziet niet wie
##   schep({"weg": false})                    ovenbrood({"beeld": 0}) wat er op de schep naar buiten komt: 0 en 1, het wiebelt
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Kamer := preload("res://plekken/bakkerij/kamer.gd")
const M := preload("res://plekken/bakkerij/maten.gd")
const R := preload("res://plekken/bakkerij/rijen.gd")
const VOET := Vector2i(39, 258)

static func licht(x: int, y: int) -> float: return floorf((Kamer.licht(x, y) - 0.6) * 2.0) / 2.0
static func hel(_x: int, _y: int) -> float: return 0.0

## Hoe ver een punt buiten de mond ligt: een boog met een rechte onderkant. Onder nul is erin.
static func mond(q: Vector2) -> float:
	var d := q - M.MOND
	var af := d.length() - M.MONDR if d.y < 0.0 else absf(d.x) - M.MONDR
	return maxf(af, q.y - M.MONDVOET)

static func oven(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var k: int = p.get("beeld", 0)
	var v := Vel.new(270, 270)
	var b := M.OVEN
	# het blok, met ronde schouders
	v._vorm(Rect2(b.position.x - 4, b.position.y, b.size.x + 4, b.size.y), func(q: Vector2) -> bool: return q.x < b.end.x and q.y < b.end.y and (q.y > b.position.y + 16 or ((q - Vector2(b.end.x - 16, b.position.y + 16)) / 16.0).length() < 1.0 or q.x < b.end.x - 16), R.BAKSTEEN, func(x: int, y: int) -> int:
		var rij := floori(y / 8.0)
		var u := x + (9 if rij % 2 == 0 else 0)
		if posmod(y, 8) == 7 or posmod(u, 18) == 17: return 6
		return 3 + Ruis.heel(floori(u / 18.0), rij, 8) % 2 - (1 if posmod(y, 8) == 0 else 0) + (1 if x > b.end.x - 4 else 0), {"kant": false})
	v.blok(b.position.x - 2, 154, b.end.x + 2, 160, R.BLOK, 2, {})
	v.blok(b.position.x - 2, 212, b.end.x + 3, 219, R.BLOK, func(_x: int, y: int) -> int: return 1 if y < 214 else 3, {})      # de stenen rand onder de mond
	# de stenen om de boog
	v._vorm(Rect2(4, 158, 66, 54), func(q: Vector2) -> bool: return mond(q) < 7.5 and q.y < 212, R.BLOK, func(x: int, y: int) -> int:
		var d := Vector2(x + 0.5, y + 0.5) - M.MOND
		var voeg := posmod(roundi(d.angle() / PI * 26.0), 4) == 0 if d.y < 0 else posmod(y, 9) == 0
		return 5 if voeg else 2 + (1 if d.x < 0 else 0), {})
	# het vak met hout
	v.blok(14, 226, 62, 256, [R.BAKSTEEN[8]], 0, {"rond": 5.0, "kant": false})
	for q: Array in [[24, 249, 6.5], [38, 249, 6.5], [52, 249, 6.5], [31, 238, 6.0], [45, 238, 6.0]]:
		v.ov(q[0], q[1], q[2], q[2] - 0.6, R.HOUT, 6)
		v.ov(q[0], q[1], q[2] - 1.6, q[2] - 2.2, R.RIET, func(x: int, y: int) -> int: return 5 if int((Vector2(x + 0.5, y + 0.5) - Vector2(q[0], q[1])).length() * 0.9) % 2 == 1 else 3, {"lijn": false, "kant": false})
	v.omlijn(6)
	var uit := v.plaat(VOET, licht)
	_vuur(uit, stand, k)
	return uit

## Wat er in de mond te zien is, op een eigen doek: het vuur geeft zelf licht.
static func _vuur(pl: Art.Plaat, stand: String, k: int) -> void:
	var w := Vel.new(270, 270)
	var open := stand == "open"
	var na := stand == "na"
	for y in range(158, M.MONDVOET): for x in range(8, 68):
		var q := Vector2(x + 0.5, y + 0.5)
		if mond(q) >= 0.0: continue
		if na: w.zet(x, y, R.GLOED, 8 if q.distance_to(Vector2(37, 206)) > 17.0 + 2.0 * sin(x * 0.8) else 7)
		else: w.zet(x, y, R.GLOED, 7 if q.distance_to(Vector2(37, 208)) > 34.0 else 6)
	if na:
		for i in 13: w.ov(20 + i * 2.9, 205 - (i * 5 % 4), 2.6, 2.2, R.GLOED, [4, 5, 3, 6][(i + k) % 4], {"lijn": false})
	else:
		for i in 5:                                            # vijf tongen, die elk anders wiegen
			var hoog: float = [22.0, 31.0, 36.0, 28.0, 20.0][i] + [0.0, 3.0, -2.0, 2.0][(k + i * 3) % 4]
			var zwaai: float = [-1.6, 0.6, 1.8, -0.4][(k + i) % 4]
			for laag: Array in [[1.0, 4], [0.72, 3], [0.46, 2], [0.24, 1]]:
				var h: float = hoog * laag[0]
				var m := 19.0 + i * 9.0
				var br: float = 8.4 * laag[0] + 1.0
				w.vh(Vel.vloeiend([[m - br, 208], [m - br * 0.8, 208 - h * 0.4], [m + zwaai, 208 - h], [m + br * 0.8, 208 - h * 0.45], [m + br, 208]]), R.GLOED, laag[1], {"lijn": false, "kant": false})
	if stand in ["rauw", "dik", "bruin"]:                      # iets op de plaat: eerst plat en licht, dan steeds dikker en bruiner
		var h: float = {"rauw": 7.0, "dik": 13.0, "bruin": 17.0}[stand]
		var br: float = {"rauw": 11.0, "dik": 13.0, "bruin": 14.5}[stand]
		w.ov(37, 205 - h * 0.45, br, h * 0.62, R.DEEG if stand == "rauw" else R.KORST, {"rauw": 4, "dik": 3, "bruin": 5}[stand], {"bol": true, "lijn": false})
	for y in 270: for x in 78: if w.vol(x, y) and mond(Vector2(x + 0.5, y + 0.5)) >= 0.0: w.wis(x, y)
	if open:                                                   # het deurtje staat open: het hangt links, van opzij gezien
		w.vh([[14, 166], [5, 172], [5, 214], [14, 208]], R.IJZER, 4)
		w.st([[8, 188], [8, 196]], 2.0, R.OKER, 2)
		w.blok(14, 205, 61, 208, R.GLOED, 1, {"kant": false, "lijn": false})
	else:                                                      # ijzer, met een rond ruitje, twee scharnieren en een kruk
		for y in range(158, M.MONDVOET): for x in range(8, 68):
			var q := Vector2(x + 0.5, y + 0.5)
			var d := mond(q)
			if d >= 0.0: continue
			var ruit := (q - M.MOND - Vector2(0, 1)).length()
			if ruit > 15.0: w.zet(x, y, R.IJZER, 2 if d > -1.5 and q.x > 37 else 5 if d > -1.5 else 3 + (1 if (x + y * 2) % 11 == 0 else 0))
			elif ruit > 13.0: w.zet(x, y, R.OKER, 2 if q.x + 190 - q.y > 37 else 4)
		for i in 5: w.kleur(28 + i, 185 - i, Color("#FFF6D8"))        # een glans op het glas
		w.blok(54, 189, 60, 192, R.OKER, 2)
		for yy: int in [176, 200]: w.blok(11, yy, 20, yy + 3, R.IJZER, 5)
	var img: Image = w.klaar(hel)
	for y in img.get_height(): for x in img.get_width():
		if img.get_pixel(x, y).a > 0.0: pl.img.set_pixel(x - VOET.x - pl.dx, y - VOET.y - pl.dy, img.get_pixel(x, y))

## De schep: een lange steel, met een plat blad bovenaan. Hij staat schuin tegen de oven.
static func schep(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 270)
	if not p.get("weg", false):
		var s := func(x: float, y: float) -> Vector2: return Vector2(M.SCHEP) + Vector2(x, y).rotated(-0.07)
		var l := func(pt: Array) -> Array: return pt.map(func(q: Array) -> Array: var w: Vector2 = s.call(q[0], q[1]); return [w.x, w.y])
		v.st(l.call([[0, -1], [0, -88]]), 3.6, R.HOUT, 2)
		v.vh(l.call([[-3, -84], [-11, -92], [-12, -116], [-6, -124], [6, -124], [12, -116], [11, -92], [3, -84]]), R.HOUT, func(x: int, y: int) -> int: return 2 + (1 if Ruis.punt(floori(x / 3.0), floori(y / 11.0), 4) < 0.3 else 0))
		v.st(l.call([[-6, -118], [6, -118]]), 1.4, R.DEEG, 1, {"lijn": false})
		v.omlijn(6)
	else: v.kleur(M.SCHEP.x, M.SCHEP.y, Color(0, 0, 0, 0.01))
	return v.plaat(M.SCHEP, licht)

## Wat er op de schep uit de oven komt, in de mond: een rond brood, nog te heet om te zien wie het is.
static func ovenbrood(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 270)
	var k: int = p.get("beeld", 0)
	v.st([[37, 212], [52, 236]], 4.0, R.HOUT, 2)
	v.blok(18, 205, 57, 210, R.HOUT, 1, {"rond": 2.0})
	v.ov(37 + k, 197 - k, 15, 9.5, R.KORST, 2, {"bol": true})
	for i in 3: v.st([[29 + i * 7 + k, 192 - k], [32 + i * 7 + k, 197 - k]], 1.6, R.KORST, 5, {"lijn": false, "kant": false})
	v.omlijn(6)
	return v.plaat(VOET, hel)
