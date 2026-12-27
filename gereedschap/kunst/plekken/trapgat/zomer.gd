# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De deur van de zomer (hoofdstukje 31) en het warme luikje (32): ze zitten op dezelfde plek in de muur, elk op zijn eigen verdieping.
##   zomerdeur({"stand": "dicht"})   dicht (er ligt zand op de drempel) · kier · open: een kamertje vol zand, met een strandstoel, een parasol, een schelp, en een tafel voor twee
##   zomerbord({"licht": false})     leeg hout; boven de eerste letter zit een klein leeg gaatje
##   luikje({"stand": "dicht", "beeld": 0})    dicht: er komt een warme gloed onderdoor (0, 1) · wip: hij klepert · open: rond, warm en droog (0, 1)      luikbord({"licht": false, "weg": false})
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Toren := preload("res://plekken/trapgat/toren.gd")
const M := preload("res://plekken/trapgat/maten.gd")
const R := preload("res://plekken/trapgat/rijen.gd")
const VOET := Vector2i(45, 250)
const LUIKVOET := Vector2i(43, 250)

## Binnen een opening die van boven rond is.
static func boog(r: Rect2, q: Vector2, hoog: float) -> bool:
	if q.x <= r.position.x or q.x >= r.end.x or q.y >= r.end.y: return false
	return q.y > r.position.y + hoog or ((q - Vector2(r.get_center().x, r.position.y + hoog)) / Vector2(r.size.x / 2.0, hoog)).length() < 1.0

static func _lijst(v: Vel, r: Rect2, hoog: float, dik: float) -> void:
	v._vorm(Rect2(r.position - Vector2(dik, dik), r.size + Vector2(2 * dik, dik)), func(q: Vector2) -> bool: return boog(Rect2(r.position - Vector2(dik, dik), r.size + Vector2(2.0 * dik, dik)), q, hoog + dik * 0.6), R.TOREN, func(x: int, y: int) -> int:
		var h := atan2(y - r.position.y - hoog, x - r.get_center().x) if y < r.position.y + hoog else 0.0
		return 5 if (y >= r.position.y + hoog and posmod(y, 14) == 0) or (y < r.position.y + hoog and fposmod(h * 5.0, 1.0) < 0.12) else 1, {})
	v.omlijn(7)

static func zomerdeur(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var r := Rect2(M.DEUR)
	var v := Vel.new(270, 280)
	_lijst(v, r, 22.0, 5.0)
	var binnen := func(q: Vector2) -> bool: return boog(r, q, 22.0)
	if stand != "dicht": _kamer(v, r, binnen)
	if stand != "open":
		var tot := r.end.x if stand == "dicht" else r.position.x + 50.0
		v._vorm(r, func(q: Vector2) -> bool: return boog(r, q, 22.0) and q.x < tot, R.GEEL, func(x: int, y: int) -> int: return 5 if posmod(x - int(r.position.x), 12) == 11 else 2 + (1 if Ruis.punt(x, floori(y / 9.0), 3) < 0.2 else 0), {})
		for y: int in [168, 222]: v.st([[r.position.x + 1, y], [r.position.x + 40, y]], 4.0, R.IJZER, 3, {"op": true})
		v.ov(tot - 10, 204, 3.4, 3.4, R.IJZER, 1, {"bol": true})
		if stand == "dicht": _zonnetje(v, Vector2(45, 185))
	else:                                                            # de deur staat open, plat tegen de muur
		v.vh([[r.position.x, r.position.y + 20], [r.position.x + 5, r.position.y + 14], [r.position.x + 5, r.end.y + 2], [r.position.x, r.end.y]], R.GEEL, 4)
	_zand(v, stand != "dicht")
	return v.plaat(VOET, Toren.los if stand == "dicht" else _binnenlicht)

## Een zon van messing op de deur: zo weet een kind dat het de zomer is, ook als er nog niets op het bord staat.
static func _zonnetje(v: Vel, m: Vector2) -> void:
	for i in 8: v.st([[m.x + cos(i * PI / 4) * 9, m.y + sin(i * PI / 4) * 9], [m.x + cos(i * PI / 4) * 13, m.y + sin(i * PI / 4) * 13]], 2.4, R.GOUD, 3)
	v.ov(m.x, m.y, 7, 7, R.GOUD, 2, {"bol": true})

static func _binnenlicht(x: int, y: int) -> float: return 0.0 if Rect2(M.DEUR).has_point(Vector2(x, y)) or y > 246 else Toren.los(x, y)

static func _kamer(v: Vel, r: Rect2, binnen: Callable) -> void:
	v._vorm(r, binnen, R.ZOMER, func(x: int, y: int) -> int: return 2 + (1 if y < 158 else 0) + (1 if posmod(x, 15) == 0 else 0), {"kant": false, "lijn": false})
	v._vorm(Rect2(18, 158, 20, 20), func(q: Vector2) -> bool: return (q - Vector2(28, 170)).length() < 9.5, R.BLAUW, 1, {"lijn": false})      # een patrijspoort, met zee
	v._vorm(Rect2(18, 170, 20, 10), func(q: Vector2) -> bool: return (q - Vector2(28, 170)).length() < 9.5 and q.y > 171, R.ZEE, 3, {"kant": false, "lijn": false})
	v._vorm(Rect2(16, 158, 24, 24), func(q: Vector2) -> bool: return absf((q - Vector2(28, 170)).length() - 10.2) < 1.5, R.HOUT, 2, {"kant": false, "lijn": false})
	v._vorm(Rect2(r.position.x, 214, r.size.x, 34), binnen, R.ZAND, func(x: int, y: int) -> int: return 1 + (1 if Ruis.vlek(x * 0.7, y * 2.4, 6.0, 4) > 0.55 else 0) + (1 if y < 217 else 0), {"kant": false, "lijn": false, "op": true})
	for x in range(8, 82): for y in range(210, 215): if v.vol(x, y) and y > 213 - 2.4 * sin(x * 0.21): v.zet(x, y, R.ZAND, 2)
	# de parasol, en de strandstoel eronder
	v.st([[63, 166], [61, 236]], 2.4, R.WIT, 2)
	v._vorm(Rect2(36, 150, 46, 22), func(q: Vector2) -> bool: return boog(Rect2(38, 151, 43, 19), q, 18.0) and binnen.call(q), R.KORAAL, 2, {})
	for i in 5: if i % 2 == 0: v._vorm(Rect2(38, 151, 43, 19), func(q: Vector2) -> bool: return boog(Rect2(38, 151, 43, 19), q, 18.0) and binnen.call(q) and floori((q.x - 59.5) / (4.0 + (q.y - 151.0) * 0.30) + 2.5) == i, R.WIT, 1, {"kant": false, "lijn": false})
	v.st([[49, 238], [72, 222], [79, 200]], 3.0, R.HOUT, 3)
	v.vh([[50, 230], [68, 219], [75, 198], [80, 200], [73, 224], [53, 236]], R.TEAL, func(x: int, y: int) -> int: return 1 if posmod(x + y / 2, 8) < 4 else 3)
	v.st([[56, 224], [70, 240]], 2.4, R.HOUT, 4)
	# een tafeltje voor twee
	v.st([[25, 216], [25, 240]], 3.0, R.HOUT, 4)
	v.ov(25, 241, 8, 2.4, R.HOUT, 4)
	v.ov(25, 214, 15, 4.4, R.WIT, 1)
	for q: Array in [[17, R.KORAAL], [33, R.PETROL]]:
		v.ov(q[0], 214, 4.6, 1.8, R.WIT, 3, {})
		v.blok(q[0] - 3, 206, q[0] + 3, 213, q[1], 2, {"rond": 1.5})
	# een schelp in het zand
	v.vh([[43, 244], [38, 238], [40, 234], [44, 232], [48, 234], [50, 238], [45, 244]], R.ROS, func(x: int, _y: int) -> int: return 3 if x % 3 == 0 else 1)

## Zand over de drempel, en een beetje op de vloer.
static func _zand(v: Vel, veel: bool) -> void:
	for y in range(243, 262 if veel else 257): for x in range(2, 98):
		var q := (Vector2(x + 0.5, y + 0.5) - Vector2(46, 249)) / Vector2(46 if veel else 38, 11 if veel else 7)
		var s := q.length() + (Ruis.vlek(x * 1.0, y * 2.6, 6.0, 13) - 0.5) * 0.7
		if (y > 246 or not veel and s < 0.8) and (s < 0.72 or s < 1.0 and (x + y) % 2 == 0): v.zet(x, y, R.ZAND, 2 + (1 if Ruis.vlek(x * 0.8, y * 3.0, 5.0, 4) > 0.5 else 0))

static func zomerbord(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 200)
	Toren.bord(v, M.ZOMERBORD, M.ZOMERHOUT, p)
	v.omlijn(7)
	return v.plaat(Vector2i(45, 135), Toren.los)

# ------------------------------------------------------------------ het luikje

static func luikje(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var k: int = p.get("beeld", 0)
	var r := Rect2(M.LUIK)
	var v := Vel.new(270, 280)
	_lijst(v, r, 26.0, 5.0)
	if stand != "dicht":
		v._vorm(r, func(q: Vector2) -> bool: return boog(r, q, 26.0), R.GLOED, func(x: int, y: int) -> int:
			var d := ((Vector2(x, y) - Vector2(43, 232)) / Vector2(24, 34)).length()
			return clampi(int(1.0 + d * 3.6 + (0.4 if k == 1 else 0.0)), 1, 7), {"kant": false, "lijn": false})
		v.ov(43, 243, 22, 6, R.KORAAL, 2, {"bol": true})                      # een kussen
		v.ov(43, 241, 15, 3, R.KORAAL, 1, {"lijn": false, "kant": false})
	if stand != "open":
		var op := 7 if stand == "wip" else 0
		v._vorm(r, func(q: Vector2) -> bool: return boog(r, q, 26.0) and q.y < r.end.y - 3 - op, R.HOUT, func(x: int, y: int) -> int: return 5 if posmod(y - int(r.position.y), 11) == 10 else Toren.nerf(x, y, 2, 5), {})
		for x: int in [24, 60]: v.st([[x, 192 + absi(x - 42) / 3], [x, r.end.y - 6 - op]], 4.0, R.IJZER, 3, {"op": true})
		v._vorm(Rect2(36, 208, 14, 14), func(q: Vector2) -> bool: return absf((q - Vector2(43, 215)).length() - 4.6) < 1.4, R.GOUD, 2, {})
		for y in range(int(r.end.y) - 3 - op, int(r.end.y)): for x in range(int(r.position.x) + 1, int(r.end.x) - 1): v.zet(x, y, R.GLOED, 1 if y > r.end.y - 3 else 2)
	else:
		v.vh([[r.position.x - 3, r.position.y + 22], [r.position.x + 3, r.position.y + 16], [r.position.x + 3, r.end.y + 2], [r.position.x - 3, r.end.y]], R.HOUT, 3)
	var ver := 13 if stand == "open" else 8 + k * 2                              # de gloed op de vloer
	for y in range(247, 248 + ver): for x in range(10, 77):
		var s := absf(x - 43.0) + (y - 247) * 1.3
		if s < 31 and ((x + y) % 2 == 0 or stand == "open" and y < 252): v.kleur(x, y, R.GLOED[2 if s < 20 else 3])
	return v.plaat(LUIKVOET, func(x: int, y: int) -> float: return 0.0 if stand == "open" and r.has_point(Vector2(x, y)) else Toren.los(x, y))

static func luikbord(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 200)
	if p.get("weg", false):                                          # Baba stak het bij zich: alleen de spijker zit er nog, en een lichte plek
		for y in range(M.LUIKBORD.position.y + 2, M.LUIKBORD.end.y - 2): for x in range(M.LUIKBORD.position.x + 2, M.LUIKBORD.end.x - 2): if (x + y) % 2 == 0: v.zet(x, y, R.TOREN, 2)
		v.ov(43, 145, 2, 2, R.IJZER, 3)
	else: Toren.bord(v, M.LUIKBORD, M.LUIKHOUT, p.merged({"rij": R.KORAAL, "toon": 3}))
	if not p.get("weg", false): v.omlijn(7)
	return v.plaat(Vector2i(43, 181), Toren.los)
