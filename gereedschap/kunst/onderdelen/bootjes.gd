# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De zeilbootjes van de letters: spel/beeld/bootjes.png + .json. Van opzij, met een groot leeg zeil waar het spel de letter op tekent.
##   boot/<lading>#0..3    leeg doek verf thee bananen kist krab lucifers laarzen knijpers kussens; vier beeldjes om te deinen. krab = de lege kist, met de krab erin
##   boot/nacht#0..3       in het donker, met een brandende lantaarn op de achtersteven. De nacht zit er al in: geef hem in het spel geen tint. Het zeil staat in
##                         het licht, dus daar komt gewoon een letter op
##   boot/ver#0..3         een heel eind weg, 30 breed: zo zie je hem van het dak. boot/nacht_ver#0..3 is dezelfde in het donker. Ook daar past een letter op (VER)
## Voetpunt: midden onder de romp, op de waterlijn. Waar het zeil en de lading daarvandaan liggen, en hoeveel alles per beeldje op en neer
## gaat, staat in spel/plekken/kade/kade.json bij "boot": zo deint de letter mee.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")

const LADING := ["leeg", "doek", "verf", "thee", "bananen", "kist", "krab", "lucifers", "laarzen", "knijpers", "kussens", "nacht"]
const OP := [0, 1, 1, 0]             ## zoveel pixels ligt alles in elk beeldje hoger
const B := 70
const H := 84
const VOET := Vector2i(33, 74)

const ROMP := [Color("#F2AC8C"), Color("#E08A6C"), Color("#C96C55"), Color("#A5534A")]
const DOEK := [Color("#FFFEF8"), Color("#FFF8EA"), Color("#F4E8D8"), Color("#DDCFCB")]
const SCHUIM := Color(0.96, 1.0, 0.99, 0.9)

static func bak(uit: String) -> void:
	var platen := {}
	for l: String in LADING: for k in 4: platen["boot/%s#%d" % [l, k]] = boot(l, k)
	for k in 4:
		platen["boot/ver#%d" % k] = ver(k)
		platen["boot/nacht_ver#%d" % k] = ver(k, true)
	var at := Teken.atlas(platen, 500)
	Teken.bewaar(at[0], uit + "/bootjes.png")
	load("res://kern/bak.gd")._schrijf(uit + "/bootjes.json", {"platen": at[1], "ver": VER})

## Wat `boot` in de .json van een plek zegt (zie kade.json), voor de verre bootjes: waar het zeil en de letter zitten en hoe ze deinen.
const VER := {"zeil": [1, -16], "zeil_breed": 16, "zeil_hoog": 13, "doek": [0, -6], "deint": [0, -1, -1, 0], "ms": 700}

## Een bootje in de verte, kleiner getekend en niet verkleind: zo blijft elke pixel even groot.
static func ver(k: int, nacht := false) -> Art.Plaat:
	const V := Vector2(14, 32)
	var ho: Array = Palet.HOUT
	var p := func(l: Array) -> Array: return l.map(func(q: Array) -> Array: return [V.x + q[0], V.y - q[1]])
	var t := Penseel.new(30, 37)
	t.schuif = Vector2(0, -OP[k])
	t.st(p.call([[1, 5], [1, 29]]), 1.8, ho, {"toon": 3, "glad": true})
	t.stip([[V.x - 1, V.y - 29], [V.x - 2, V.y - 29], [V.x - 3, V.y - 29], [V.x - 1, V.y - 28], [V.x - 2, V.y - 28]].map(func(q: Array) -> Array: return [int(q[0]), int(q[1])]), Palet.BLAUW[4])
	t.vh(p.call([[-11.6, 7.4], [-6, 5.4], [0, 4.8], [7, 5.2], [11.6, 7], [10, 1], [8, -2], [-8, -2], [-10, 1]]), ROMP, {"toon": 1})
	t.st(p.call([[-10.6, 4.6], [-6, 2.8], [0, 2.2], [7, 2.6], [10.6, 4]]), 1.0, DOEK, {"toon": 1, "glad": true, "op": true, "lijn": false})
	t.vh(p.call([[-7.4, 22.4], [1, 24.6], [9, 26.4], [9.4, 18], [9, 10], [1, 9], [-7, 10], [-6.6, 16]]), DOEK, {"toon": 1, "glad": true})
	t.vh(p.call([[1, 24.6], [9, 26.4], [9.4, 18], [9, 11]]), DOEK, {"toon": 0, "glad": true, "lijn": false})
	t.st(p.call([[-8.8, 22.2], [10, 27.2]]), 1.5, ho, {"toon": 2})
	if nacht:
		t.bk(V.x + 10, V.y - 12, V.x + 12, V.y - 6, ho, {"toon": 4, "glad": true})
		t.bk(V.x + 9, V.y - 13, V.x + 13, V.y - 9, [Palet.LICHT], {"glad": true})
	var img := t.klaar()
	for y in range(int(V.y), 37): for x in 30: img.set_pixel(x, y, Color(0, 0, 0, 0))
	for x in range(-12, 12): if (x + k * 3) % 7 != 0: img.set_pixel(int(V.x) + x, int(V.y) + (1 if absi(x) < 9 and (x + k) % 5 < 2 else 0), SCHUIM)
	if nacht: _donker_ver(img, V, k)
	return Art.Plaat.new(img, -int(V.x), -int(V.y))

static func _donker_ver(img: Image, v: Vector2, k: int) -> void:
	var m := Vector2(v.x + 11.0, v.y - 11.0 - OP[k])
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.is_equal_approx(Palet.LICHT): continue
			var af := Vector2(x + 0.5, y + 0.5).distance_to(m)
			if c.a == 0.0:
				if af < 6.0: img.set_pixel(x, y, Color(Palet.LICHT_D, 0.3 if af < 4.0 else 0.1))
			elif c in DOEK and y < v.y - 8 - OP[k]: img.set_pixel(x, y, VAN_LICHT[clampi(floori(af / 9.0), 0, 2)])
			else: img.set_pixel(x, y, _nachtkleur(c, 0.5 if af < 6.0 else 0.25 if af < 10.0 else 0.0))
	for r in 3: img.set_pixel(int(m.x) + [0, 1, 0, -1][(r + k) % 4], int(v.y) + 2 + r, Color(Palet.LICHT_D, 0.8))

## Een punt van het bootje (x naar rechts, y omhoog vanaf de waterlijn) op het doek.
static func _p(x: float, y: float) -> Array: return [VOET.x + x, VOET.y - y]
static func _ps(l: Array) -> Array: return l.map(func(q): return _p(q[0], q[1]))

## `eigen`: wat een ander vel (bootjes2.gd) aan dek legt: {"laad": f(t), achter het boord; "voor": f(t), wie eroverheen kijkt}.
static func boot(lading: String, k := 0, eigen := {}) -> Art.Plaat:
	var t := Penseel.new(B, H)
	t.schuif = Vector2(0, -OP[k])
	var ho: Array = Palet.HOUT
	# mast, en een vaantje dat naar de boeg waait
	t.bk(VOET.x + 1, VOET.y - 68, VOET.x + 4, VOET.y - 6, ho, {"toon": 3})
	var w: Array = [[0, 0, 1, 1], [0, 1, 1, 0], [0, 1, 0, 0], [0, 0, 0, 1]][k]
	for i in 9: for j in maxi(1, 5 - i / 2): t.stip([_p(-1 - i, 68 - j - w[i / 3])], [Palet.BLAUW[3], Palet.BLAUW[4]][int(j > 1)])
	# de binnenkant van de romp, met het verre boord
	t.vh(_ps([[-22, 17], [-14, 14.5], [0, 13], [14, 13.6], [22, 15.5], [20, 8], [-19, 8]]), ho, {"toon": 5, "glad": true})
	t.st(_ps([[-22, 17], [-14, 14.5], [0, 13], [14, 13.6], [22, 15.5]]), 1.6, ho, {"toon": 2, "glad": true})
	if eigen.has("laad"): eigen["laad"].call(t)
	elif lading != "leeg" and lading != "nacht": _laad(t, lading)
	# de romp: rond, met een licht boord en een witte band
	var romp := [[-24, 16.5], [-14, 12], [0, 10], [14, 11], [23.5, 14.5], [22.5, 7], [19.5, 1], [16, -4], [-15, -4], [-19.5, 1], [-22.6, 8]]
	t.vh(_ps(romp), ROMP, {"toon": 1})
	t.st(_ps([[-23, 12.4], [-13, 8], [0, 6], [14, 7], [22.6, 10]]), 1.7, DOEK, {"toon": 1, "glad": true, "op": true, "lijn": false})
	t.verf(Rect2i(0, VOET.y - 4, B, 8), func(_x: int, _y: int, c: Color) -> Color: return ROMP[3] if c in ROMP else c)
	t.st(_ps([[-24.4, 16.6], [-14, 12.4], [0, 10.4], [14, 11.4], [24, 14.8]]), 2.0, ho, {"toon": 1, "glad": true})
	_zeil(t)
	if eigen.has("voor"): eigen["voor"].call(t)
	if lading == "nacht": _lantaarn(t)
	var img := t.klaar()
	_waterlijn(img, k)
	if lading == "nacht": _donker(img, k)
	return Art.Plaat.new(img, -VOET.x, -VOET.y)

## Het zeil aan een schuine ra: licht en leeg, een beetje bol.
static func _zeil(t: Penseel) -> void:
	var ho: Array = Palet.HOUT
	t.st(_ps([[16, 28], [21.5, 15]]), 1.0, ho, {"toon": 2, "glad": true})
	t.st(_ps([[-15, 28], [-22, 17]]), 1.0, ho, {"toon": 2, "glad": true})
	var vorm := _ps([[-16, 53.5], [1, 58.6], [18, 62], [19, 53], [19, 41], [17, 28], [8, 26.6], [0, 26], [-8, 26.6], [-15, 28], [-14, 38], [-15, 47]])
	t.vh(vorm, DOEK, {"toon": 1, "glad": true})
	var punten := PackedVector2Array()
	for q in vorm: punten.append(Vector2(q[0], q[1]) + t.schuif)
	t.verf(Rect2i(0, 0, B, H), func(x: int, y: int, c: Color) -> Color:
		var q := Vector2(x + 0.5, y + 0.5)
		if not Geometry2D.is_point_in_polygon(q, punten): return c
		var bol := (q.x - VOET.x + 15.0) / 34.0 * 0.6 + (VOET.y - q.y + t.schuif.y - 26.0) / 34.0 * 0.4      # licht waar de zon staat: achter en boven
		return DOEK[0] if bol > 0.62 else (DOEK[1] if bol > 0.26 else DOEK[2]))
	t.st(_ps([[-18.5, 53.5], [-2, 58.8], [19.5, 63.6]]), 2.2, ho, {"toon": 2})

static func _waterlijn(img: Image, k: int) -> void:
	for y in range(VOET.y, H):
		for x in B: img.set_pixel(x, y, Color(0, 0, 0, 0))
	for r in 6:
		var half := 21.0 - r * 3.2
		for x in range(-int(half), int(half) + 1):
			if (x + r * 5 + k * 2) % (4 + r) < 1 + r / 2: continue
			img.set_pixel(VOET.x + x + [0, 1, 1, 0][(k + r) % 4], VOET.y + 1 + r, Color(ROMP[3].lerp(Palet.ZEE[5], 0.45), 0.62 - r * 0.09))
	for x in range(-25, 25):
		if (x + k * 3) % 11 in [0, 5]: continue
		img.set_pixel(VOET.x + x, VOET.y + (1 if absi(x) < 20 and (x + k) % 7 < 3 else 0), SCHUIM)

# ------------------------------------------------------------------ wat er aan dek ligt

## Alles staat tussen x -12 en 12, vanaf y 8 (dat zit achter het boord) tot hoogstens y 26 (dan komt het zeil).
static func _laad(t: Penseel, lading: String) -> void:
	var ho: Array = Palet.HOUT
	var blok := func(x0: float, y0: float, x1: float, y1: float, rij: Array, o := {}) -> void: t.bk(VOET.x + x0, VOET.y - y1, VOET.x + x1, VOET.y - y0, rij, o)
	match lading:
		"doek":
			t.vh(_ps([[-13, 8], [-12, 15], [-8.5, 20.5], [-2, 24], [4, 23.4], [9, 20], [12, 14.5], [13, 8]]), Palet.MINT, {"toon": 2})
			for q in [[[-7, 21], [-10, 9]], [[-1, 24], [-3.4, 9]], [[5.4, 22.6], [6.6, 9]]]: t.st(_ps(q), 1.0, Palet.MINT, {"toon": 3, "glad": true, "op": true, "lijn": false})
			t.st(_ps([[-12.6, 13.6], [0, 15.6], [12.6, 13.6]]), 1.2, Palet.ZAND, {"toon": 1, "glad": true, "op": true, "lijn": false})
		"verf":
			for i in 3:
				var x := -12.0 + i * 8.2
				var y := 21.0 + (2.0 if i == 1 else 0.0)
				var kl: Array = [Palet.ROOD, Palet.BLAUW, Palet.GEEL][i]
				blok.call(x, 8, x + 7.4, y, Palet.STEEN, {"toon": 1})
				blok.call(x, 8, x + 7.4, y - 6.4, kl, {"toon": 2, "glad": true, "lijn": false})
				t.ov(_p(x + 3.7, 0)[0], _p(0, y)[1], 4.0, 2.0, Palet.STEEN, {"toon": 0, "glad": true})
				t.ov(_p(x + 3.7, 0)[0], _p(0, y)[1], 3.0, 1.2, kl, {"toon": 2, "glad": true, "lijn": false})
				t.stip([_p(x + 1.6, y - 1.6), _p(x + 1.6, y - 2.6), _p(x + 1.6, y - 3.6), _p(x + 2.6, y - 1.6), _p(x + 2.6, y - 2.6)], kl[2])      # een druppel over de rand
		"thee":
			blok.call(-11, 8, 11, 22, ho, {"toon": 2})
			blok.call(-12, 21, 12, 24, ho, {"toon": 1})
			blok.call(-8, 10, 8, 20.6, Palet.MINT, {"toon": 3, "glad": true})
			t.zet(VOET.x - 5, VOET.y - 20, [".....w.....", "....www....", "w..wwwww...", "ww.wwwwwww.", ".wwwwwwww.w", ".wwwwwwww.w", "..wwwwwwww.", "...wwwww..."])
		"bananen":
			for q in [[[-10.5, 17], [-8, 11.6], [-2, 9.6]], [[-9, 21.4], [-6, 14.6], [0, 11.6]], [[11, 17.4], [8, 12], [2, 9.8]], [[8.6, 22], [6.4, 15.6], [1, 12.2]], [[-3.4, 23], [-2, 17], [1.6, 12.6]], [[3.4, 23], [3, 17.4], [1.4, 13]]]:
				t.slinger(_ps(q), 4.2, Palet.GEEL, {"toon": 2})
				t.stip([_ps(q)[0]], ho[5])
			blok.call(-0.6, 20.5, 2.2, 25, ho, {"toon": 4})
		"kist":
			blok.call(-11.5, 8, 11.5, 21, ho, {"toon": 2})
			t.vh(_ps([[-11.4, 21], [11.4, 21], [9, 24.6], [-9, 24.6]]), ho, {"toon": 6, "glad": true})
			t.st(_ps([[-11.4, 21], [-9, 24.6], [9, 24.6], [11.4, 21]]), 1.2, ho, {"toon": 1, "glad": true})
			for y in [16.6, 12.2]: t.st(_ps([[-11, y], [11, y]]), 1.0, ho, {"toon": 4, "glad": true, "op": true, "lijn": false})
		"lucifers":
			for i in 4:
				t.st(_ps([[-6.0 + i * 4.0, 14], [-7.2 + i * 4.6, 22]]), 1.8, ho, {"toon": 0, "glad": true})
				t.ov(_p(-7.3 + i * 4.7, 0)[0], _p(0, 23)[1], 2.0, 2.2, Palet.ROOD, {"toon": 2})
			blok.call(-12, 8, 12, 18, Palet.BLAUW, {"toon": 3})
			t.vh(_ps([[-3.4, 11.4], [-3, 14.6], [0, 17], [3, 14.6], [3.4, 11.4], [0, 10.4]]), Palet.GEEL, {"toon": 2, "glad": true, "lijn": false})
			t.stip([_p(-0.5, 12.4), _p(0.5, 12.4), _p(0.5, 13.4)], Palet.HERFST[3])
		"laarzen":                                            # allemaal voor dezelfde voet
			for q in [[-13.0, Palet.GEEL], [-4.4, Palet.MINT], [4.2, Palet.ROZE]]:
				var x: float = q[0]
				t.vh(_ps([[x, 25.4], [x + 5.2, 25.4], [x + 5.2, 18.0], [x + 7.8, 17.0], [x + 8.8, 15.0], [x + 8.8, 12.0], [x, 12.0]]), q[1], {"toon": 2})
				blok.call(x, 22.4, x + 5.2, 24.2, Palet.WITHOUT, {"toon": 0, "glad": true, "lijn": false})
				blok.call(x, 11.0, x + 8.8, 12.8, Palet.GROT, {"toon": 3, "glad": true, "lijn": false})
		"knijpers":                                           # in een mand, met hun bekjes omhoog
			for i in 4:
				var x := -9.0 + i * 6.0
				var y: float = [23.6, 25.2, 24.4, 25.4][i]
				var kl: Array = [Palet.ROZE, Palet.GEEL, Palet.BLAUW, Palet.MINT][i]
				t.vh(_ps([[x - 2.6, y], [x - 0.6, y], [x - 0.6, 19.4], [x + 0.6, 19.4], [x + 0.6, y], [x + 2.6, y], [x + 2.0, 14], [x - 2.0, 14]]), kl, {"toon": 2, "glad": true})
				t.st(_ps([[x + 1.6, y - 1.0], [x + 1.6, 16]]), 1.0, [kl[1]], {"op": true, "glad": true, "lijn": false})
			t.vh(_ps([[-12.4, 17.6], [12.4, 17.6], [10, 7], [-10, 7]]), ho, {"toon": 1})
			t.verf(Rect2i(VOET.x - 13, VOET.y - 17, 26, 10), func(x: int, y: int, c: Color) -> Color: return ho[3] if c == ho[1] and (x + (y / 2) * 2) % 4 < 2 and y % 2 == 0 else c)
		"kussens":
			for q in [[-6.6, 12.4, Palet.BLAUW, 2], [7.0, 12.4, Palet.GEEL, 1], [0.0, 20.0, Palet.ROZE, 1]]: _kussen(t, q[0], q[1], q[2], q[3])
		"krab":
			blok.call(-11.5, 8, 11.5, 17.4, ho, {"toon": 6})
			for s: float in [-1.0, 1.0]:
				t.vh(_ps([[s * 6.6, 16.0], [s * 10.2, 17.0], [s * 12.2, 20.4], [s * 11.6, 23.6], [s * 9.8, 21.6], [s * 8.4, 23.4], [s * 6.8, 20.6]]), KRAB, {"toon": 1})
				t.st(_ps([[s * 3.0, 17.0], [s * 3.2, 20.0]]), 1.6, KRAB, {"toon": 2})
				t.ov(_p(s * 3.2, 0)[0], _p(0, 21.6)[1], 2.6, 2.6, Palet.WITHOUT, {"toon": 0, "glad": true})
				blok.call(s * 3.2 - 0.6, 20.0, s * 3.2 + 1.4, 23.0, [Color("#4A3540")], {"lijn": false, "glad": true})
			t.vh(_ps([[-6.0, 15.0], [-5.0, 18.0], [0, 19.0], [5.0, 18.0], [6.0, 15.0]]), KRAB, {"toon": 1})
			blok.call(-11.5, 8, 11.5, 16.4, ho, {"toon": 2})
			for y in [12.6]: t.st(_ps([[-11, y], [11, y]]), 1.0, ho, {"toon": 4, "glad": true, "op": true, "lijn": false})

const KRAB := [Color("#F2A08A"), Color("#E9826E"), Color("#C95F58"), Color("#A34A4E")]

## Een kussen: rond, met een kwastje aan elke hoek en een knoop in het midden.
static func _kussen(t: Penseel, x: float, y: float, rij: Array, toon: int) -> void:
	for q in [[-1, -1], [-1, 1], [1, -1], [1, 1]]: t.ov(_p(x + q[0] * 6.4, 0)[0], _p(0, y + q[1] * 4.2)[1], 1.3, 1.3, rij, {"toon": mini(rij.size() - 1, toon + 2)})
	t.bk(VOET.x + x - 7.0, VOET.y - y - 4.8, VOET.x + x + 7.0, VOET.y - y + 4.8, rij, {"toon": toon, "rond": 3.6})
	t.stip([_p(x - 0.9, y), _p(x + 0.1, y)], rij[mini(rij.size() - 1, toon + 2)])

## Een lantaarn op een stokje, op de achtersteven: daar blijft hij te zien als er bootjes naast elkaar liggen.
const LANTAARN := Vector2(21.0, 24.5)
static func _lantaarn(t: Penseel) -> void:
	var blok := func(half: float, onder: float, boven: float, rij: Array, toon: int) -> void:
		t.bk(VOET.x + LANTAARN.x - half, VOET.y - LANTAARN.y - boven, VOET.x + LANTAARN.x + half, VOET.y - LANTAARN.y - onder, rij, {"toon": toon, "glad": true})
	blok.call(0.9, -10.5, 0.0, Palet.HOUT, 4)
	blok.call(3.0, -4.0, 4.0, [Palet.LICHT], 0)
	blok.call(4.0, 3.5, 5.5, Palet.GROT, 4)
	blok.call(3.0, -4.9, -3.5, Palet.GROT, 4)

## De nacht over het hele bootje, zoals op de kade, met het licht van de lantaarn: het zeil staat er helemaal in, de romp aan zijn kant. Wat zelf licht geeft blijft helder.
const TINT := Vector3(0.36, 0.43, 0.70)      ## dezelfde als `tint` in plekken/kade/plek.gd
const VAN_LICHT: Array = [Color("#FFF2CC"), Color("#FFEAB6"), Color("#F3D19C"), Color("#CBAA98"), Color("#9490AC")]
static func _donker(img: Image, k: int) -> void:
	var m := Vector2(VOET.x + LANTAARN.x, VOET.y - LANTAARN.y - OP[k])
	for y in H:
		for x in B:
			var c := img.get_pixel(x, y)
			if c.a == 0.0 or c.is_equal_approx(Palet.LICHT): continue
			var p := Vector2(x + 0.5, y + 0.5)
			var korrel := ((x + y) % 2) * 0.34
			if c in DOEK and p.y < VOET.y - 24 - OP[k]:
				var ver := ((p - Vector2(VOET.x + 5.0, VOET.y - 38.0 - OP[k])) / Vector2(28.0, 23.0)).length()
				img.set_pixel(x, y, VAN_LICHT[clampi(floori((ver - 0.8) * 7.0 + korrel) + 1, 0, 4)])
				continue
			var t := ceilf(clampf(1.0 - p.distance_to(m) / 30.0, 0.0, 1.0) * 3.0 + korrel) / 4.0 if c.a == 1.0 and p.distance_to(m) < 30.0 else 0.0
			img.set_pixel(x, y, _nachtkleur(c, t))
	for r in 7: for x in range(-2 + r / 3, 3 - r / 3): if (r + x) % 3 != 0: img.set_pixel(VOET.x + int(LANTAARN.x) + x + [0, 1, 0, -1][(r + k) % 4], VOET.y + 2 + r, Color(Palet.LICHT_D, 0.8 if r < 4 else 0.5))      # zijn spiegelbeeld
	_gloed(img, m)

## Een kleur in de nacht; t = hoeveel licht van de lantaarn erop valt. Afgerond op weinig kleuren, want alle bootjes samen passen in een vel van 256.
static func _nachtkleur(c: Color, t: float) -> Color:
	var uit := Color(c.r * TINT.x + 0.04, c.g * TINT.y + 0.03, c.b * TINT.z + 0.094).lerp(Color(c.r, c.g * 0.87, c.b * 0.62), t)
	return Color(snappedf(uit.r, 0.08), snappedf(uit.g, 0.08), snappedf(uit.b, 0.08), 1.0 if c.a == 1.0 else snappedf(c.a, 0.3))

## Een zachte warme gloed om de lantaarn, in de lucht.
static func _gloed(img: Image, m: Vector2) -> void:
	for y in H:
		for x in B:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(m)
			if d > 12.0 or img.get_pixel(x, y).a > 0.0: continue
			var a := snappedf(0.5 * (1.0 - d / 12.0) + (0.02 if (x + y) & 1 else -0.02), 0.1)
			if a <= 0.0: continue
			img.set_pixel(x, y, Color(Palet.LICHT_D, a))
