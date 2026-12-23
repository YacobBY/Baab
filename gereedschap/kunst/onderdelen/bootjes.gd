# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De zeilbootjes van de letters: spel/beeld/bootjes.png + .json. Van opzij, met een groot leeg zeil waar het spel de letter op tekent.
##   boot/<lading>#0..3    leeg doek verf thee bananen kist lucifers laarzen knijpers kussens; vier beeldjes om te deinen
##   boot/nacht#0..3       leeg, met een brandende lantaarn op de achtersteven
## Voetpunt: midden onder de romp, op de waterlijn. Waar het zeil en de lading daarvandaan liggen, en hoeveel alles per beeldje op en neer
## gaat, staat in spel/plekken/kade/kade.json bij "boot": zo deint de letter mee.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")

const LADING := ["leeg", "doek", "verf", "thee", "bananen", "kist", "lucifers", "laarzen", "knijpers", "kussens", "nacht"]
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
	var at := Teken.atlas(platen, 500)
	Teken.bewaar(at[0], uit + "/bootjes.png")
	load("res://kern/bak.gd")._schrijf(uit + "/bootjes.json", {"platen": at[1]})

## Een punt van het bootje (x naar rechts, y omhoog vanaf de waterlijn) op het doek.
static func _p(x: float, y: float) -> Array: return [VOET.x + x, VOET.y - y]
static func _ps(l: Array) -> Array: return l.map(func(q): return _p(q[0], q[1]))

static func boot(lading: String, k := 0) -> Art.Plaat:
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
	if lading != "leeg" and lading != "nacht": _laad(t, lading)
	# de romp: rond, met een licht boord en een witte band
	var romp := [[-24, 16.5], [-14, 12], [0, 10], [14, 11], [23.5, 14.5], [22.5, 7], [19.5, 1], [16, -4], [-15, -4], [-19.5, 1], [-22.6, 8]]
	t.vh(_ps(romp), ROMP, {"toon": 1})
	t.st(_ps([[-23, 12.4], [-13, 8], [0, 6], [14, 7], [22.6, 10]]), 1.7, DOEK, {"toon": 1, "glad": true, "op": true, "lijn": false})
	t.verf(Rect2i(0, VOET.y - 4, B, 8), func(_x: int, _y: int, c: Color) -> Color: return ROMP[3] if c in ROMP else c)
	t.st(_ps([[-24.4, 16.6], [-14, 12.4], [0, 10.4], [14, 11.4], [24, 14.8]]), 2.0, ho, {"toon": 1, "glad": true})
	_zeil(t)
	if lading == "nacht": _lantaarn(t)
	var img := t.klaar()
	if lading == "nacht": _gloed(img, Vector2(VOET.x + LANTAARN.x, VOET.y - LANTAARN.y - OP[k]))
	_waterlijn(img, k)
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
		"laarzen":
			for q in [[-12.5, 10.5, Palet.GEEL], [3.6, 10.5, Palet.GEEL], [-4.6, 13.5, Palet.MINT]]:
				blok.call(q[0], 8, q[0] + 5, q[1] + 11, q[2], {"toon": 2, "rond": 1.0})
				blok.call(q[0], q[1] - 0.5, q[0] + 8.4, q[1] + 4.4, q[2], {"toon": 2, "rond": 2.0})
				blok.call(q[0], q[1] + 7.6, q[0] + 5, q[1] + 9, Palet.WITHOUT, {"toon": 0, "glad": true, "lijn": false})
		"knijpers":
			for i in 7: t.st(_ps([[-8.4 + i * 2.9, 16], [-9.6 + i * 3.2, 22.6 + [0, 1.6, 0.4, 1.8, 0.2, 1.4, 0.4][i]]]), 2.2, [Palet.ROZE, Palet.GEEL, Palet.BLAUW, Palet.MINT, Palet.ROOD, Palet.LILA, Palet.GEEL][i], {"toon": 2})
			t.vh(_ps([[-12.4, 18.6], [12.4, 18.6], [10, 7], [-10, 7]]), ho, {"toon": 1})
			t.verf(Rect2i(VOET.x - 13, VOET.y - 18, 26, 11), func(x: int, y: int, c: Color) -> Color: return ho[3] if c == ho[1] and (x + (y / 2) * 2) % 4 < 2 and y % 2 == 0 else c)
		"kussens":
			blok.call(-12.5, 7, 1, 16.6, Palet.BLAUW, {"toon": 2, "rond": 3.4})
			blok.call(0, 7, 13, 16.6, Palet.GEEL, {"toon": 1, "rond": 3.4})
			blok.call(-7.4, 15, 7.4, 24.4, Palet.ROZE, {"toon": 1, "rond": 3.8})
			t.stip([_p(-0.5, 20), _p(0.5, 20)], Palet.ROZE[3])

## Een lantaarn op een stokje, op de achtersteven: daar blijft hij te zien als er bootjes naast elkaar liggen.
const LANTAARN := Vector2(21.0, 24.5)
static func _lantaarn(t: Penseel) -> void:
	var blok := func(half: float, onder: float, boven: float, rij: Array, toon: int) -> void:
		t.bk(VOET.x + LANTAARN.x - half, VOET.y - LANTAARN.y - boven, VOET.x + LANTAARN.x + half, VOET.y - LANTAARN.y - onder, rij, {"toon": toon, "glad": true})
	blok.call(0.9, -10.5, 0.0, Palet.HOUT, 4)
	blok.call(3.0, -4.0, 4.0, [Palet.LICHT], 0)
	blok.call(4.0, 3.5, 5.5, Palet.GROT, 4)
	blok.call(3.0, -4.9, -3.5, Palet.GROT, 4)

## Een zachte warme gloed om de lantaarn, over wat er staat heen.
static func _gloed(img: Image, m: Vector2) -> void:
	for y in H:
		for x in B:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(m)
			if d > 12.0 or (absf(x + 0.5 - m.x) < 4.0 and absf(y + 0.5 - m.y) < 5.5): continue
			var a := snappedf(0.5 * (1.0 - d / 12.0) + (0.02 if (x + y) & 1 else -0.02), 0.1)
			if a <= 0.0: continue
			var c := img.get_pixel(x, y)
			img.set_pixel(x, y, Color(Palet.LICHT_D, a) if c.a == 0.0 else c.lerp(Palet.LICHT_D, a))
