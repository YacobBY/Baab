# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat op de kade een letter wordt, plat van opzij getekend: de sloep is Baa, de meerpaal is Alif. De lijnen van de romp komen uit
## Scheherazade New Regular (de letter op de borden is zijn vette broer), omgerekend naar 60 kunstpixels breed; de boei ligt waar het puntje hoort.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")

## Van de linker punt langs de binnenkant naar de rechter punt, en langs de buitenkant terug.
const BINNEN := [[5.0, 6.0], [5.6, 6.6], [3.9, 9.9], [3.4, 12.6], [3.6, 14.8], [4.7, 16.9], [6.6, 18.6], [9.7, 20.2], [14.2, 21.4], [19.0, 22.1],
	[27.8, 21.9], [38.7, 20.4], [48.4, 17.9], [52.8, 16.4], [55.3, 15.1], [57.0, 13.8], [57.5, 12.6], [57.1, 11.3], [55.0, 7.7], [54.6, 6.4], [54.9, 4.5], [56.6, 0.0]]
const BUITEN := [[57.8, 1.7], [59.0, 4.3], [59.7, 7.0], [60.0, 9.7], [59.6, 13.6], [58.7, 16.2], [57.0, 18.8], [54.4, 21.0], [49.5, 23.5], [44.5, 25.4], [37.5, 27.2],
	[31.5, 28.2], [25.6, 28.8], [18.8, 28.9], [14.2, 28.5], [8.6, 27.3], [4.2, 25.2], [2.2, 23.3], [0.8, 21.1], [0.1, 18.5], [0.1, 15.9], [1.0, 12.7], [3.1, 8.4]]
const PUNTJE := Vector2(31.1, 41.7)       ## het midden van het puntje, in dezelfde maat, waar de geschreven letter het heeft (letters.json)
const DIEP := 29                          ## zo hoog is de romp van de letter

const VERF := [Color("#7FB0EA"), Color("#4F86CF"), Color("#3A6BB4"), Color("#2C528F")]      ## het blauw van de sloep
const ROOD := [Color("#F79C8A"), Color("#EC6A5C"), Color("#D24F4E"), Color("#A83E49")]
const SCHUIM := Color(0.96, 1.0, 0.99, 0.9)

## `kantel`: zoveel pixels gaat de rechter punt omlaag, en de linker omhoog.
static func _met(p: Array, waar: Vector2, kantel: float) -> PackedVector2Array:
	var uit := PackedVector2Array()
	for q in p: uit.append(Vector2(q[0], q[1] + (q[0] - 30.0) / 30.0 * kantel) + waar)
	return uit

static func _tot(q: Vector2, lijn: PackedVector2Array) -> float:
	var d := 1e9
	for i in lijn.size() - 1: d = minf(d, q.distance_to(Geometry2D.get_closest_point_to_segment(q, lijn[i], lijn[i + 1])))
	return d

## De sloep. Voetpunt: midden onder de romp, op de waterlijn. Vier beeldjes: hij deint, en de boei een tel later.
## kantel: schommelen; zoveel pixels gaat de rechter punt omlaag.
static func sloep(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kantel: float = p.get("kantel", 0.0)
	var op: int = [0, 1, 1, 0][k]
	var boei_op: int = [0, 0, 1, 1][k]
	const B := 68
	const H := 54
	var o := Vector2(4, 3 + op)
	var t := Penseel.new(B, H)
	var binnen := _met(BINNEN, o, kantel)
	var romp := _met(BINNEN + BUITEN, o, kantel)
	# de binnenkant, over het boord heen gezien: eerst het verre boord, dan de planken en twee bankjes
	var ver := PackedVector2Array()
	for i in 25:
		var u := i / 24.0
		ver.append(o + Vector2(lerpf(4.6, 55.4, u), 7.0 + 8.0 * pow(sin(u * PI), 0.62) + (u * 2.0 - 1.0) * kantel))
	var kuip := ver.duplicate()
	for i in range(binnen.size() - 3, 1, -1): kuip.append(binnen[i])
	t._vorm(func(q: Vector2): return Geometry2D.is_point_in_polygon(q, kuip), Palet.HOUT, {"toon": 4, "glad": true, "lijn": false})
	t.verf(Rect2i(0, 0, B, H), func(x: int, y: int, c: Color) -> Color:
		var q := Vector2(x + 0.5, y + 0.5)
		var d := _tot(q, ver)
		if d < 1.1: return Palet.HOUT[0]
		if d < 2.1: return Palet.HOUT[2]
		return Palet.HOUT[5] if posmod(int(y - o.y - 7.0 * pow(sin(clampf((q.x - o.x) / 60.0, 0.0, 1.0) * PI), 0.62)), 4) == 0 else c)
	for x0: int in [17, 38]:
		for x in 7: for y in 3: t._stip(int(o.x) + x0 + x, int(o.y) + (17 if x0 < 30 else 16) + y, [Palet.HOUT[0], Palet.HOUT[1], Palet.HOUT[4]][y])
	# de romp: precies de letter, met een licht boord langs de binnenkant
	t._vorm(func(q: Vector2): return Geometry2D.is_point_in_polygon(q, romp), VERF, {"toon": 1, "glad": true})
	t.verf(Rect2i(0, 0, B, H), func(x: int, y: int, c: Color) -> Color:
		var q := Vector2(x + 0.5, y + 0.5)
		if not Geometry2D.is_point_in_polygon(q, romp): return c
		var d := _tot(q, binnen)
		if d < 1.35: return Color("#FFF9EC") if q.x > o.x + 8.0 else Color("#E9E2EC")
		if d < 2.3: return VERF[2]
		var u := (q.y - o.y) / DIEP
		if u > 0.93: return VERF[3]
		if d > 5.2: return VERF[2]
		return VERF[0] if q.x > o.x + 40.0 and d < 3.6 else VERF[1])
	var img := t.klaar()
	_water(img, o, k)
	_boei(img, o + PUNTJE + Vector2(0, boei_op - op), k)
	return Art.Plaat.new(img, -34, -int(3 + DIEP))

## Een mengpixel: over wat er al is heen, of half doorzichtig op het water eronder.
static func _pix(img: Image, x: int, y: int, k: Color) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): return
	var c := img.get_pixel(x, y)
	img.set_pixel(x, y, k if c.a == 0.0 else c.lerp(Color(k, 1.0), k.a))

## Donkere streepjes spiegelbeeld en een lijntje schuim onder de romp.
static func _water(img: Image, o: Vector2, k: int) -> void:
	for r in 5:
		var half := 20.0 - r * 3.4
		for x in range(-int(half), int(half) + 1):
			if (x + r * 5 + k * 2) % (4 + r) < 1 + r / 2: continue
			var q := Vector2i(int(o.x) + 24 + x + [0, 1, 1, 0][(k + r) % 4], 3 + DIEP + 1 + r)
			if img.get_pixelv(q).a == 0.0: img.set_pixelv(q, Color(VERF[3], 0.55 - r * 0.08))
	for s in [[4, 25, 5], [46, 25, 8], [10, 29, 4], [36, 29, 6]]:
		for x in s[2]:
			var q := Vector2i(int(o.x) + s[0] + x - 1 + k % 2, 3 + s[1])
			if img.get_pixelv(q).a < 0.7 and (x + k) % 5 != 4: img.set_pixelv(q, SCHUIM)

## De ronde boei, met een kring in het water.
static func _boei(img: Image, m: Vector2, k: int) -> void:
	const R := 4.9
	for y in range(-7, 9):
		for x in range(-10, 11):
			var q := Vector2(x + 0.5, y + 0.5)
			var i := Vector2i(floori(m.x) + x, floori(m.y) + y)
			if i.x < 0 or i.y < 0 or i.x >= img.get_width() or i.y >= img.get_height(): continue
			var d := q.length()
			var ring := absf(Vector2(q.x / (8.4 - 0.8 * (k / 2)), (q.y - 3.2) / 3.0).length() - 1.0)
			if d < R:
				var l := (q - Vector2(1.4, -1.6)).length()
				img.set_pixelv(i, ROOD[0] if l < 1.7 else (ROOD[1] if l < 4.4 else ROOD[2]))
			elif d < R + 1.0: img.set_pixelv(i, ROOD[3].darkened(0.25))
			elif y > 0 and ring < 0.17: _pix(img, i.x, i.y, SCHUIM)
	_pix(img, floori(m.x) + 2, floori(m.y) - 3, Color.WHITE)
	_pix(img, floori(m.x) + 1, floori(m.y) - 3, Color.WHITE)

# ------------------------------------------------------------------ de meerpaal

const PAALHOOG := 64

## De meerpaal: hoog, recht en slank, van rond hout. Voetpunt: midden onder.
static func paal(_p := {}) -> Art.Plaat:
	var t := Penseel.new(20, PAALHOOG + 6)
	var ho: Array = Palet.HOUT
	for y in range(1, PAALHOOG + 2):
		for x in 8:
			if y == PAALHOOG and x in [0, 7] or y == PAALHOOG + 1 and x in [0, 1, 6, 7]: continue      # onder is hij rond
			var c: Color = [ho[5], ho[4], ho[4], ho[3], ho[3], ho[2], ho[2], ho[3]][x]
			var nerf := Ruis.punt(x, (y + x * 5) / 7, 3)
			if nerf < 0.13: c = ho[5] if x < 5 else ho[4]
			elif nerf > 0.93: c = ho[1]
			t._stip(6 + x, 2 + y, c)
	# de zaagsnede bovenop, en een touw dat er een paar keer omheen ligt
	for q in [[1, 1, 6, ho[1]], [0, 2, 8, ho[0]], [1, 3, 6, ho[1]]]: for x in q[2]: t._stip(6 + q[0] + x, q[1], q[3])
	for r in [44, 46, 48]:
		for x in 10:
			t._stip(5 + x, 2 + r, Palet.ZAND[[4, 3, 2, 2, 1, 1, 1, 1, 1, 2][x]])
			t._stip(5 + x, 3 + r, Palet.ZAND[5 if x < 6 else 4])
	return Art.Plaat.new(t.klaar(), -10, -PAALHOOG - 1)

# ------------------------------------------------------------------ op de kruk

## De pet van de havenmeester, een grote: blauw en bol, met een donkere rand, een gouden koord en een ronde gesp, en een klep.
## Voetpunt: midden op de zitting.
static func pet(_p := {}) -> Art.Plaat:
	var t := Penseel.new(42, 30)
	var b: Array = Palet.BLAUW
	var klep: Array = [Color("#7C95C4"), Color("#4A5F93"), Color("#36486F"), Color("#2A3859")]
	var goud: Array = [Color("#FFE278"), Color("#F0BE50"), Color("#CD963C"), Color("#A57337")]      # niet het geel van een lamp: dat zou in de nacht branden
	t.vh([[12, 18], [20, 21], [33, 17], [38, 20], [37, 24], [29, 27.5], [19, 27], [12, 23]], klep, {"toon": 2})
	t.vh([[5, 11], [36, 11], [34.5, 18], [27, 21.5], [17, 22], [8, 18.5]], klep, {"toon": 1, "glad": true})
	t.slinger([[7.4, 17.6], [17, 20.6], [27, 20.2], [34.6, 16.6]], 1.3, goud, {"toon": 1, "glad": true, "op": true, "lijn": false})
	t.vh([[2, 9], [4, 4.5], [11, 2], [21, 1], [31, 2.4], [38, 6], [39.6, 10], [36, 13.6], [27, 16.4], [16, 16.8], [7, 14.4]], b, {"toon": 3, "bol": true})
	t.ov(21.5, 17.4, 3.1, 3.1, goud, {"toon": 1, "bol": true})
	return Art.Plaat.new(t.klaar(), -21, -22)

# ------------------------------------------------------------------ ver weg, in de laatste nacht

## Op de heuvel aan de overkant glimt een tweede deur, heel klein. Drie beeldjes: het licht wordt sterker en zwakker. Voetpunt: midden onder de deur.
static func heuveldeur(p := {}) -> Art.Plaat:
	const R := 10
	var sterk: float = [0.55, 0.75, 1.0][p.get("beeld", 0)]
	var img := Image.create_empty(R * 2 + 1, R * 2, false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var a := snappedf(0.8 * sterk * (1.0 - Vector2(x - R, (y - R - 1) * 1.1).length() / R) + (0.03 if (x + y) & 1 else -0.03), 0.11)
			if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, minf(a, 0.66)))
	for y in 7:
		for x in 5:
			if y == 0 and x in [0, 4]: continue                                    # bovenin is hij rond
			var rand := x in [0, 4] or y == 0 or y == 1 and x in [1, 3]
			img.set_pixel(R - 2 + x, R - 3 + y, Palet.LICHT_D if rand else Palet.LICHT)
	return Art.Plaat.new(img, -R, -R - 3)

# ------------------------------------------------------------------ vooraan

## Een tak met citroenen, van heel dichtbij, die links onder het beeld in steekt. Voetpunt: de hoek linksonder.
static func tak(_p := {}) -> Art.Plaat:
	var t := Penseel.new(66, 52)
	var blad: Array = [Color("#C2E08E"), Color("#93C573"), Color("#6CAA66"), Color("#4C8A60"), Color("#38705A")]
	t.slinger([[-4, 50], [14, 38], [30, 32], [50, 31]], 2.4, Palet.HOUT, {"toon": 4})
	t.slinger([[12, 39], [16, 28], [26, 18]], 1.8, Palet.HOUT, {"toon": 4})
	for q in [[4, 34, -58, 3], [10, 25, -72, 2], [6, 48, 40, 3], [20, 46, 62, 3], [21, 22, -100, 3], [31, 14, -28, 1], [27, 24, 22, 2], [18, 14, -78, 2], [36, 25, -38, 2], [45, 24, -58, 1], [33, 41, 48, 3], [46, 38, 34, 2], [56, 30, -8, 1]]:
		t.ov(q[0], q[1], 7.6, 3.1, blad, {"hoek": q[2], "toon": q[3]})
		var r := Vector2.from_angle(deg_to_rad(q[2])) * 5.6
		t.st([[q[0] - r.x, q[1] - r.y], [q[0] + r.x, q[1] + r.y]], 1.0, blad, {"toon": q[3] - 1, "glad": true, "op": true, "lijn": false})
	for q in [[27, 47, 6.4], [42, 47, 5.6]]:
		t.ov(q[0], q[1], q[2], q[2] + 1.2, Palet.GEEL, {"toon": 2, "bol": true})
	return Art.Plaat.new(t.klaar(), 0, -52)
