# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het raam van de toren. Wat je erdoor ziet en de lijst met het glas zijn twee dingen: de mand van de wachter komt er tussendoor omhoog (r.mand_voorbij("raam")).
##   raam({"stand": "regen", "beeld": 0})    precies de opening: mist (0, 1), regen (0 tot 3), of zon
##   raamlijst({"stand": "open", "spoor": 2})  dicht · open (de linkerhelft staat open, de regen kan erin) · klap0 klap1 (hij klappert). spoor: 2 het zilveren spoor van Sabir op het glas, 1 half weg, 0 weg
##   raambord({"licht": false})   regent({"beeld": 0})  druppels die naar binnen waaien   plas({"beeld": 0})  0 stil, 1 en 2 plets   zonstreep()  een baan zon over de muur en de vloer
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Toren := preload("res://plekken/trapgat/toren.gd")
const M := preload("res://plekken/trapgat/maten.gd")
const R := preload("res://plekken/trapgat/rijen.gd")
const VOET := Vector2i(219, 218)
const LIJSTVOET := Vector2i(219, 226)
const GLASRUIT := Rect2i(221, 139, 26, 76)      ## het glas van de rechterhelft: daar loopt het spoor

static func raam(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "mist")
	var k: int = p.get("beeld", 0)
	var v := Vel.new(270, 260)
	var g := M.RAAM
	for y in range(g.position.y, g.end.y): for x in range(g.position.x, g.end.x):
		var t := float(y - g.position.y) / g.size.y
		if stand == "zon":
			if y > 196: v.zet(x, y, R.ZEE, 2 + (1 if y % 4 == 0 and (x + y * 3) % 9 < 4 else 0))
			else: v.kleur(x, y, Color("#FFF1C4") if (Vector2(x, y) - Vector2(236, 152)).length() < 8.0 else Color("#A9DCEB").lerp(Color("#E6F2E4"), floorf(t * 6.0) / 6.0))
		else:
			var w := Ruis.wolk(x * 1.0 + k * 3.0, y * 2.2, 22.0, 5)
			var toon := (1.2 if stand == "mist" else 4.2) + w * 2.4 + t * 0.6
			if y > 200 and stand == "regen": toon += 1.6 + (0.8 if y == 200 else 0.0)
			v.zet(x, y, R.GRIJSLUCHT, floori(toon))
	if stand == "zon": for q: Array in [[200, 150, 9], [208, 154, 7], [194, 155, 6], [226, 178, 8], [234, 181, 6]]: v.ov(q[0], q[1], q[2], 3.6, R.WIT, 0, {"kant": false, "lijn": false, "op": true})
	if stand == "regen":
		for i in 34:                                                 # vier beeldjes, en dan weer van voren af aan
			var x0 := 184 + (i * 37) % 74
			var y0 := 136 + posmod(i * 53 + k * 21, 84)
			for j in 11:
				var x := x0 - j / 3 + 2
				if g.has_point(Vector2i(x, y0 + j)): v.zet(x, y0 + j, R.GRIJSLUCHT, 0 if i % 3 else 1)
	return v.plaat(VOET, Toren.hel)

static func _ruit(v: Vel, r: Rect2i, zaad: int) -> void:
	for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x):      # glas: alleen wat schuine glans, anders zie je de mand niet
		var s := posmod(x + y + zaad, 40)
		if s < 3 or s == 5: v.kleur(x, y, Color(1, 1, 1, 1).lerp(Color("#CBDCF0"), 0.35)) if (x + y) % 2 == 0 and s < 3 else null

static func raamlijst(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var g := M.RAAM
	var v := Vel.new(270, 260)
	# de stenen rand, met een vensterbank
	var rand := func(x: int, y: int) -> int: return 5 if posmod(y, 15) == 0 or x == g.position.x - 6 else 2
	v.blok(g.position.x - 6, g.position.y - 6, g.position.x, g.end.y, R.TOREN, rand, {})
	v.blok(g.end.x, g.position.y - 6, g.end.x + 6, g.end.y, R.TOREN, rand, {})
	v.blok(g.position.x - 6, g.position.y - 6, g.end.x + 6, g.position.y, R.TOREN, func(x: int, _y: int) -> int: return 5 if posmod(x, 17) == 0 else 1, {})
	v.blok(g.position.x - 9, g.end.y, g.end.x + 9, g.end.y + 8, R.TOREN, func(x: int, y: int) -> int: return 0 if y < g.end.y + 2 else 5 if posmod(x, 22) == 0 else 2, {})
	v.omlijn(7)
	var mid := g.position.x + 31
	var hout := func(x: int, y: int) -> int: return Toren.nerf(x, y, 2, 3)
	var ruiten := [Rect2i(mid + 2, g.position.y + 3, 26, 76)]
	v.blok(mid, g.position.y, g.end.x, g.end.y, R.PETROL, hout, {"lijn": false})
	match stand:
		"dicht":
			v.blok(g.position.x, g.position.y, mid, g.end.y, R.PETROL, hout, {"lijn": false})
			ruiten.append(Rect2i(g.position.x + 3, g.position.y + 3, 26, 76))
		"klap1":
			v.vh([[g.position.x, g.position.y], [g.position.x + 20, g.position.y + 4], [g.position.x + 20, g.end.y - 4], [g.position.x, g.end.y]], R.PETROL, hout, {"lijn": false})
			ruiten.append(Rect2i(g.position.x + 4, g.position.y + 7, 13, 68))
		_:
			var b := 12 if stand == "klap0" else 8
			v.vh([[g.position.x, g.position.y], [g.position.x + b, g.position.y + 7], [g.position.x + b, g.end.y - 7], [g.position.x, g.end.y]], R.PETROL, hout, {"lijn": false})
			ruiten.append(Rect2i(g.position.x + 3, g.position.y + 9, b - 5, 64))
	for r: Rect2i in ruiten:
		for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x): v.wis(x, y)
	var goed: Rect2i = ruiten[0]
	for r: Rect2i in ruiten:
		if r.size.x < 9: continue
		for y: int in [r.position.y + 25, r.position.y + 51]: for x in range(r.position.x, r.end.x): v.zet(x, y, R.PETROL, 3)      # roeden
		_ruit(v, r, 0)
	v.ov(mid + 1, 178, 1.6, 2.4, R.GOUD, 2, {})
	var spoor: int = p.get("spoor", 0)
	if spoor > 0:
		for q: Vector2i in _spoor(goed):
			if spoor == 1 and Ruis.vlek(q.x * 1.0, q.y * 1.0, 6.0, 8) > 0.45: continue
			v.zet(q.x, q.y, R.ZILVER, 0 if Ruis.punt(q.x, q.y, 6) < 0.5 else 2)
	return v.plaat(LIJSTVOET, Toren.los)

## Het spoor slingert van onder naar boven over het glas, zoals een slak loopt; geen letter.
static func _spoor(r: Rect2i) -> Array[Vector2i]:
	var uit: Array[Vector2i] = []
	for i in 160:
		var t := i / 159.0
		var x := r.position.x + 13.0 + 8.0 * sin(t * 9.0 + 0.6)
		var y := r.end.y - 2 - t * (r.size.y - 5)
		for d in 3: if r.has_point(Vector2i(roundi(x) + d, roundi(y))) and not Vector2i(roundi(x) + d, roundi(y)) in uit: uit.append(Vector2i(roundi(x) + d, roundi(y)))
	return uit

static func raambord(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 200)
	Toren.bord(v, M.RAAMBORD, M.RAAMHOUT, p.merged({"rij": R.PETROL, "toon": 3}))
	v.omlijn(7)
	return v.plaat(Vector2i(219, 130), Toren.los)

static func regent(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 280)
	for i in 24:
		var t := fposmod(i * 0.618 + p.get("beeld", 0) / 4.0, 1.0)
		var x := 212.0 - t * (26.0 + (i * 7) % 22)
		var y := 146.0 + (i * 29) % 40 + t * t * (96.0 - (i * 29) % 40)
		for j in 3: v.kleur(int(x - j * 0.7), int(y) + j, Color("#DCEBFA") if j < 2 else Color("#9FC2E8"))
	return v.plaat(Vector2i(206, 249), Toren.hel)

static func plas(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 280)
	var k: int = p.get("beeld", 0)
	var q := Vector2(M.PLAS.x, M.PLAS.y + 2)
	v.ov(q.x, q.y, 27, 6.5, R.DRUP, 4, {"kant": false})
	v.ov(q.x - 21, q.y + 5, 8, 2.6, R.DRUP, 4, {"kant": false, "lijn": false})
	v.ov(q.x + 2, q.y - 1, 22, 4.4, R.DRUP, 3, {"kant": false, "lijn": false})
	for i in 11: v.zet(int(q.x) - 14 + i, int(q.y) - 3, R.DRUP, 1)
	for i in 7: v.zet(int(q.x) + 5 + i, int(q.y) + 1, R.DRUP, 1)
	if k > 0:
		for i in 7:
			var h := (-1.0 + i / 3.0) * 1.1 - PI / 2.0
			var r := 13.0 if k == 1 else 21.0
			var w := q + Vector2(cos(h) * r * 1.3, sin(h) * r + (6.0 if k == 2 and i in [0, 6] else 0.0))
			v.ov(w.x, w.y, 1.6, 2.2, R.DRUP, 1, {"lijn": false})
	return v.plaat(M.PLAS, Toren.hel)

## De zon valt schuin naar binnen: om en om een pixel, dan zie je er alles doorheen.
static func zonstreep(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 330)
	for y in range(138, 316): for x in 270:
		var s := x + (y - 138) * 0.62
		if s > 190 and s < 250 and absf(s - 219) > 2.0 and x < 188 + maxf(0.0, (218 - y) * 9.0) and (x + y) % 2 == 0 and (y > 222 or x < 188):
			v.kleur(x, y, Color("#FFDF94"))
	return v.plaat(Vector2i(130, 315), Toren.hel)
