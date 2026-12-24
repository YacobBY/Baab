# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat op het plein plat van opzij getekend is: de sokken aan de lijn, de toren ver weg met de lichtjes erom, een tak vooraan, en de vleugel die uit het luik
## van de bakker zwaait.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")

# ------------------------------------------------------------------ de was

const SOKKEN := [["rood", 0], ["rood", 1], ["streep", 2], ["mint", 3]]

## De waslijn op het dak: van de schoorsteen naar links, het beeld uit, met sokken eraan. beeld 0 tot 3: ze waaien zacht; wapper 1 of 2: een windvlaag.
## Voetpunt: waar de lijn aan de schoorsteen vastzit.
static func was(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var wapper: int = p.get("wapper", 0)
	const B := 54
	const H := 46
	var t := Penseel.new(B, H)
	var lijn := func(x: float) -> float: return 6.0 + (B - 2.0 - x) * 0.5 + sin((B - 2.0 - x) / 50.0 * PI) * 2.6      # de lijn hangt een beetje door
	for x in range(0, B - 1): t._stip(x, roundi(lijn.call(float(x))), Color("#F2E8E0") if x % 7 else Color("#D8CAD0"))
	for i in SOKKEN.size():
		var x0 := 40.0 - i * 10.6
		_sok(t, Vector2(x0, lijn.call(x0) + 1.0), SOKKEN[i][0], [0.0, 0.8, 1.4, 0.6][(k + i) % 4] - 0.5 if wapper == 0 else [0.0, 6.5, 5.0][wapper] + (1.0 if (i + wapper) % 2 else -0.6), wapper > 0)
	return Art.Plaat.new(t.klaar(), -(B - 2), -6)

## Een sok aan een knijper. `waai`: zoveel pixels waait zijn teen naar links.
static func _sok(t: Penseel, op: Vector2, soort: String, waai: float, hoog: bool) -> void:
	var rijen: Dictionary = {"rood": [Color("#F6AE9C"), Color("#EC8473"), Color("#D9655B"), Color("#B64F54")], "streep": [Color("#FFFDF6"), Color("#EDF1F8"), Color("#C9D6EA"), Color("#8FA9D0")],
		"mint": [Color("#C9EBDA"), Color("#9DD5BF"), Color("#79BBA5"), Color("#58998A")]}
	var rij: Array = rijen[soort]
	const LANG := 15
	for j in LANG:
		var s := pow(j / float(LANG - 1), 1.4)
		var dx := -waai * s
		var dy := j - (absf(waai) * s * 0.45 if hoog else 0.0)
		var van := 0
		var tot := 5
		if j > 9:                                                     # de voet wijst naar links
			van = -[2, 4, 5, 5, 4][j - 10]
			tot = [5, 5, 5, 4, 2][j - 10]
		for x in range(van, tot):
			var toon := 1 + int(x == van) + int(j == LANG - 1) - int(x == tot - 1)
			var k: Color = rij[clampi(toon, 0, 3)]
			if soort == "streep" and j % 4 in [2, 3] and j < 10: k = Palet.BLAUW[3 if x < tot - 1 else 2]
			if j < 2: k = Palet.WITHOUT[0 if x > 0 else 1]                 # een wit boordje
			if j > 9 and x < van + 3 or j in [10, 11] and x >= 3: k = Palet.WITHOUT[0 if j < 13 else 2] if soort != "streep" else Palet.BLAUW[3]      # teen en hiel
			t._stip(roundi(op.x + x + dx), roundi(op.y + dy), k)
	for j in 4: t._stip(roundi(op.x + 2), roundi(op.y - 2 + j), Palet.HOUT[3 if j < 2 else 4])

# ------------------------------------------------------------------ ver weg: de toren

const LAMP := 45                          ## zo hoog boven het voetpunt zit het midden van de lamp
const ROOD := [Color("#F2A08D"), Color("#E5796A"), Color("#CB5F5B"), Color("#A84D54")]
const WIT := [Color("#FFFEFA"), Color("#FAF3E9"), Color("#E6DCD9"), Color("#C9BECA")]
const NEVEL := Color("#D5E8F1")

## De vuurtoren van de kade, kleiner en een beetje in de ochtendnevel. Voetpunt: midden onder. achter: zo hoog boven zijn voet loopt de rand van het dak ervoor
## (schuin naar rechts omlaag); wat eronder zit zie je niet.
static func toren(p := {}) -> Art.Plaat:
	const B := 34
	const TOP := 66
	var t := Penseel.new(B, TOP + 2)
	var mx := B / 2
	var zet := func(x: int, y: int, k: Color) -> void: t._stip(mx + x, TOP - y, k.lerp(NEVEL, 0.16))
	var rond := func(u: float) -> int: return 0 if u > 0.42 else (1 if u > -0.28 else (2 if u > -0.72 else 3))
	for y in 39:
		var h := lerpf(8.0, 5.4, pow(y / 39.0, 0.85))
		for x in range(-9, 9):
			var u := (x + 0.5) / h
			if absf(u) > 1.0: continue
			var band := clampi(int((y + (1.0 - sqrt(1.0 - u * u)) * 1.8) / 7.8), 0, 4)
			zet.call(x, y, (ROOD if band in [1, 3] else WIT)[rond.call(u)])
	for y in range(32, 37): for x in range(-1, 2): zet.call(x, y, Palet.GROT[4])
	for x in range(-7, 7): zet.call(x, 39, WIT[2 if x < -3 else 1])
	for x in range(-8, 8):
		zet.call(x, 40, WIT[1 if x < -3 else 0])
		if posmod(x, 3) == 0: zet.call(x, 41, Color("#7F7A94"))
	for y in range(41, 50): for x in range(-4, 4): zet.call(x, y, WIT[1 if x > -3 else 2] if x in [-4, -1, 3] else Palet.GROT[4 if (x + y) % 5 else 2])
	for y in 5:
		var h: float = [6.4, 5.4, 4.0, 2.6, 1.5][y]
		for x in range(-7, 7): if absf(x + 0.5) < h: zet.call(x, 50 + y, ROOD[rond.call((x + 0.5) / h)])
	for y in 2: for x in range(-1, 1): zet.call(x, 55 + y, Palet.GEEL[3])
	for y in 3: zet.call(0, 57 + y, Color("#5E5876"))
	var img := t.klaar()
	for x in B: for y in range(maxi(0, ceili(TOP - float(p.get("achter", -99.0)) + (x - mx) / 2.0)), TOP + 2): img.set_pixel(x, y, Color(0, 0, 0, 0))
	return Art.Plaat.new(img, -mx, -TOP)

## De lichtjes om zijn top. Acht beeldjes, rond; voetpunt: het midden van de lamp.
static func zwerm(p := {}) -> Art.Plaat:
	const N := 18
	const B := 44
	const H := 38
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var waar: Array = []
	for i in N:
		var hoek := i * 2.39996
		var ver := sqrt((i + 1.5) / N)
		var t := TAU * (k / 8.0 + Ruis.punt(i, 1, 7))
		waar.append(Vector2(B / 2.0 + cos(hoek) * 16.0 * ver + cos(t) * 1.7, H / 2.0 + sin(hoek) * 12.5 * ver + sin(t * (1 if i & 1 else -1)) * 1.4))
	for y in H:
		for x in B:
			var a := 0.0
			for q: Vector2 in waar: a += 0.18 * maxf(0.0, 1.0 - (Vector2(x + 0.5, y + 0.5) - q).length() / 5.0)
			a = snappedf(minf(a, 0.44) + (0.02 if (x + y) & 1 else -0.02), 0.08)
			if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT, a))
	for i in N:
		var m := Vector2i(waar[i])
		var fel := posmod(k + Ruis.heel(i, 2, 7), 8)
		if fel < 5: for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: img.set_pixelv(m + d, Palet.VUUR if fel > 2 else Palet.LICHT_D)
		img.set_pixelv(m, Color("#FFF7D6") if fel < 3 else Palet.LICHT_D)
	return Art.Plaat.new(img, -B / 2, -H / 2)

# ------------------------------------------------------------------ vooraan, en uit het luik

## Een tak met roze bloemen van heel dichtbij, die rechtsonder het beeld in steekt. Voetpunt: de hoek rechtsonder.
static func tak(_p := {}) -> Art.Plaat:
	const B := 74
	const H := 64
	var t := Penseel.new(B, H)
	var blad: Array = [Color("#C2E08E"), Color("#93C573"), Color("#6CAA66"), Color("#4C8A60"), Color("#38705A")]
	var roze: Array = [Color("#FFD3E2"), Color("#FBB0CC"), Color("#F08DB4"), Color("#DB6C9B"), Color("#B9517F")]
	t.slinger([[80, 60], [62, 50], [44, 45], [20, 48]], 2.6, Palet.HOUT, {"toon": 4})
	t.slinger([[62, 50], [54, 34], [40, 22]], 2.0, Palet.HOUT, {"toon": 4})
	t.slinger([[72, 54], [70, 34], [62, 14]], 2.0, Palet.HOUT, {"toon": 4})
	for q: Array in [[66, 60, 20, 4], [50, 57, 30, 4], [30, 54, 28, 3], [14, 50, 170, 2], [36, 40, -40, 3], [48, 40, 60, 3], [60, 41, -20, 3], [34, 26, 200, 2], [46, 22, -50, 2], [58, 24, 210, 3], [70, 24, -60, 2], [56, 10, 200, 1], [68, 8, -40, 1], [24, 42, 200, 2]]:
		t.ov(q[0], q[1], 7.0, 3.2, blad, {"hoek": q[2], "toon": q[3]})
		var r := Vector2.from_angle(deg_to_rad(q[2])) * 5.0
		t.st([[q[0] - r.x, q[1] - r.y], [q[0] + r.x, q[1] + r.y]], 1.0, blad, {"toon": maxi(0, q[3] - 1), "glad": true, "op": true, "lijn": false})
	for q: Array in [[70, 48, 2, 7.0], [58, 53, 3, 6.0], [42, 49, 2, 6.4], [24, 47, 1, 5.6], [40, 30, 1, 6.0], [52, 31, 2, 6.4], [66, 34, 1, 6.6], [63, 16, 0, 6.0], [71, 14, 1, 5.0], [33, 20, 0, 4.4]]:
		_bloem(t, Vector2(q[0], q[1]), q[3], roze, q[2])
	return Art.Plaat.new(t.klaar(), -B, -H)

## Drie dunne blaadjes om een klein wit hartje, zoals een bougainville ze heeft.
static func _bloem(t: Penseel, m: Vector2, r: float, rij: Array, toon: int) -> void:
	var draai := Ruis.punt(int(m.x), int(m.y), 4) * 2.0
	for i in 3:
		var a := draai + i * TAU / 3.0
		var q := m + Vector2.from_angle(a) * r * 0.46
		t.ov(q.x, q.y, r * 0.62, r * 0.5, rij, {"hoek": rad_to_deg(a), "toon": clampi(toon + (1 if sin(a) > 0.4 else 0), 0, 4)})
	t._stip(int(m.x), int(m.y), Color("#FFF9E8"))
	t._stip(int(m.x) + 1, int(m.y), Color("#FBE3A0"))

## Een witte vleugel zwaait met een theedoek over de vensterbank van de bakker (hij is een gans, maar dat weet nog niemand). `pl` is het open luik, `voor` wat
## ervoor hangt (de luifel), en `om` = de andere kant op.
static func vleugel(pl: Art.Plaat, voor: Art.Plaat, om: bool) -> Art.Plaat:
	const B := 60
	const H := 46
	var hoek := Vector2i(26, -26)                                         # linksboven op het doek, gerekend vanaf de hoek van de bakker
	var t := Penseel.new(B, H)
	var veer: Array = [Color("#FFFFFF"), Color("#FBF7F2"), Color("#E6DDE6"), Color("#C6B9CC")]
	var doek: Array = [Color("#FFF2C2"), Color("#FBDD88"), Color("#EDBE5C"), Color("#CF9A4A")]
	var s := -1.0 if om else 1.0
	var voet := Vector2(23.0, 34.0)
	var top := voet + Vector2(s * 5.0, -15.0)
	t.vh([[top.x, top.y + 1], [top.x - s * 7.0, top.y - 2.0], [top.x - s * 12.0, top.y + 3.0], [top.x - s * 10.0, top.y + 9.0], [top.x - s * 4.0, top.y + 7.0]], doek, {"toon": 1})
	t.st([[voet.x, voet.y + 3], [voet.x + s * 1.5, voet.y - 5], [top.x - s, top.y + 4]], 7.0, veer, {"toon": 1})
	for q: Array in [[Vector2(-3.5, 0.5), 1], [Vector2(0.5, -2.0), 0], [Vector2(4.0, 0.5), 1]]: t.st([[top.x - s, top.y + 5], [top.x + q[0].x, top.y + q[0].y]], 3.6, veer, {"toon": q[1]})
	var img := t.klaar()
	var uit := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	uit.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - hoek)
	uit.blend_rect(img, Rect2i(0, 0, B, H), Vector2i.ZERO)
	for y in H:                                                            # wat achter de luifel zit zie je niet, en onder de vensterbank ook niet
		for x in B:
			var q := Vector2i(x, y) + hoek
			var a := q - Vector2i(voor.dx, voor.dy)
			if Rect2i(Vector2i.ZERO, voor.img.get_size()).has_point(a) and voor.img.get_pixelv(a).a > 0.0 or q.y > q.x / 2 - 17: uit.set_pixel(x, y, Color(0, 0, 0, 0))
	return Art.Plaat.new(uit, hoek.x, hoek.y)
