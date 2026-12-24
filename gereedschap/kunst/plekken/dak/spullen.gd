# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er op het dak staat, recht van voren getekend, met de zon van rechts: het roepbord, het bordje van de hut, de toeter met zijn leitje, het luik,
## de schoorsteen met het nest, het theeblad, de potten verf en de kussens. Het voetpunt staat steeds in `_plaat`: waar het ding de vloer raakt.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const Teken := preload("res://kern/teken.gd")
const R := preload("res://plekken/dak/rijen.gd")
const T := preload("res://beeld1/rijen.gd")

const BORD := Color("#5F473D")                 ## leeg hout: een kleur, en donker. Het spel tekent er de letters op
const LEI := Color("#424B66")
const GLOED := 13                              ## zo ver schijnt een bord dat licht geeft om zich heen

static func _plaat(t: Penseel, voet: Vector2i) -> Art.Plaat: return Art.Plaat.new(t.klaar(), -voet.x, -voet.y)

## Houtnerf over wat er al staat.
static func _nerf(t: Penseel, waar: Rect2i, rij: Array, lang := 7, zaad := 1) -> void:
	t.verf(waar, func(x: int, y: int, c: Color) -> Color:
		var i := rij.find(c)
		if i < 0: return c
		var n := Ruis.punt(floori((x + y * 5) / float(lang)), y, zaad)
		return rij[mini(i + 1, rij.size() - 1)] if n < 0.16 else rij[maxi(i - 1, 0)] if n > 0.93 else c)

# ------------------------------------------------------------------ de borden

## Het roepbord: groot, op een stevige paal, met een dakje van pannen erop. licht: zoals het 's nachts brandt.
static func roepbord(p := {}) -> Art.Plaat:
	var t := Penseel.new(76, 78)
	t.bk(35, 40, 42, 75, R.HOUT, {"toon": 4})
	t.bk(39, 40, 41, 75, R.HOUT, {"toon": 3, "op": true, "glad": true})
	t.st([[38, 60], [22, 48]], 3.0, R.HOUT, {"toon": 4})
	t.st([[39, 60], [55, 48]], 3.0, R.HOUT, {"toon": 3})
	t.vh([[31, 77], [33, 71.5], [44, 71.5], [46.5, 77]], T.STEEN, {"toon": 3})
	t.bk(9, 14, 68, 49, R.HOUT, {"toon": 3, "rond": 2})
	_nerf(t, Rect2i(9, 14, 59, 35), R.HOUT, 9, 3)
	t.bk(13, 18, 64, 45, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(14, 19, 64, 45, [BORD], {"lijn": false, "glad": true})
	# het dakje: twee rijen pannen, met een nok erop
	t.vh([[13, 5.4], [64, 5.4], [72, 14.6], [5, 14.6]], T.DAK, {"toon": 3})
	t.verf(Rect2i(0, 0, 76, 16), func(x: int, y: int, c: Color) -> Color:
		if not c in T.DAK or y < 6: return c
		var u := (x + 0.5 - 38.5) / (25.5 + (y - 5.4) * 0.87) * 8.0                  # de pannen lopen naar beneden toe uit elkaar
		var f := fposmod(u, 1.0)
		var i := 5 if f < 0.16 else 2 if f > 0.55 and f < 0.86 else 3
		return T.DAK[i + (1 if y in [9, 14] else 0) - (1 if x > 44 else 0)])
	t.bk(12, 3, 65, 6.4, T.DAK, {"toon": 2, "rond": 1.4})
	return _bord(t, Vector2i(38, 75), Rect2i(13, 18, 51, 27), p)

## Het bordje dat Rana zelf maakte: een plankje op een stok, met een rood lint eraan.
static func hutbord(p := {}) -> Art.Plaat:
	var t := Penseel.new(48, 56)
	t.bk(22, 30, 26, 54, R.HOUT, {"toon": 4})
	t.vh([[4.6, 4.6], [43.4, 3.4], [44.4, 8], [43.8, 32.4], [38, 33.6], [5, 33], [4, 27], [3.6, 10]], R.HOUT, {"toon": 2})
	_nerf(t, Rect2i(0, 0, 48, 36), R.HOUT, 8, 5)
	t.bk(7, 7, 41, 30, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(8, 8, 41, 30, [BORD], {"lijn": false, "glad": true})
	# het lint om de stok: twee lussen en twee slippen
	t.vh([[23, 38], [16, 34.6], [15, 40], [17, 42.6]], Palet.ROOD, {"toon": 2})
	t.vh([[25, 38], [32, 34.6], [33.4, 40], [31, 42.6]], Palet.ROOD, {"toon": 1})
	t.vh([[23, 39], [20, 48], [22.6, 47.4], [24.4, 40]], Palet.ROOD, {"toon": 3})
	t.vh([[25, 39], [27, 48.6], [29.6, 47], [26.4, 39]], Palet.ROOD, {"toon": 2})
	t.bk(22, 36.6, 26.4, 41, Palet.ROOD, {"toon": 2, "rond": 1})
	return _bord(t, Vector2i(24, 53), Rect2i(7, 7, 34, 23), p)

## Een bord dat licht geeft: de rand om het hout gloeit, en er hangt licht omheen. Het hout zelf blijft donker, dan zie je de gouden letters goed.
static func _bord(t: Penseel, voet: Vector2i, vak: Rect2i, p: Dictionary) -> Art.Plaat:
	if not p.get("licht", false): return _plaat(t, voet)
	for x in range(vak.position.x - 1, vak.end.x + 1): for y in range(vak.position.y - 1, vak.end.y + 1):
		var rand := x < vak.position.x or y < vak.position.y or x >= vak.end.x or y >= vak.end.y
		if rand: t._stip(x, y, Palet.LICHT if y < vak.position.y or x >= vak.end.x else Palet.LICHT_D)
	var bord := t.klaar()
	var img := Image.create_empty(bord.get_width() + GLOED * 2, bord.get_height() + GLOED * 2, false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var q := Vector2(x - GLOED + 0.5, y - GLOED + 0.5)
			var d := Vector2(maxf(0.0, maxf(vak.position.x - 5 - q.x, q.x - vak.end.x - 5)), maxf(0.0, maxf(vak.position.y - 5 - q.y, q.y - vak.end.y - 5))).length()
			var a := snappedf(0.50 * (1.0 - d / GLOED) + (0.03 if (x + y) & 1 else -0.03), 0.1)
			if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	img.blend_rect(bord, Rect2i(Vector2i.ZERO, bord.get_size()), Vector2i(GLOED, GLOED))
	return Art.Plaat.new(img, -voet.x - GLOED, -voet.y - GLOED)

# ------------------------------------------------------------------ de toeter

## Een koperen toeter op een paal: een wijde beker, een bocht, en een blauwe bal om in te knijpen. stand: 0 stil, 1 hij wordt ingeknepen, 2 hij toetert.
static func toeter(p := {}) -> Art.Plaat:
	var k: int = p.get("stand", 0)
	var t := Penseel.new(62, 76)
	var o := Vector2(18, 8)
	t.schuif = o
	t.bk(17.5, 20, 21.5, 66, R.HOUT, {"toon": 4})
	t.vh([[14, 67.5], [15.6, 63], [23.6, 63], [25.4, 67.5]], T.STEEN, {"toon": 3})
	# de bal
	var knijp: float = [0.0, 2.2, 0.8][k]
	t.st([[25, 21], [30, 17.6]], 3.4, R.KOPER, {"toon": 4})
	t.ov(33.0 - knijp * 0.3, 14.6, 6.2 - knijp * 0.7, 6.6 - knijp * 0.4, T.IJZER, {"toon": 3, "bol": true})
	t.ov(33.0 - knijp * 0.3, 14.6, 6.2 - knijp * 0.7, 6.6 - knijp * 0.4, Palet.BLAUW, {"toon": 3, "bol": true, "lijn": false})
	# de bocht
	t.ring(20.5, 20, 8.6, 7.4, 3.4, R.KOPER, {"toon": 3, "van": -20, "tot": 200})
	t.st([[12.4, 18.6], [15, 14.6], [21, 13.4], [27, 15.6]], 3.8, R.KOPER, {"toon": 2})
	# de beker: van smal naar wijd, en in de mond is het donker
	var wijd: float = [0.0, -1.2, 1.8][k]
	t.vh([[18, 11.2], [18.4, 16.8], [12, 17.6 + wijd * 0.4], [4.4, 22.4 + wijd], [1.2, 21 + wijd], [-1.6 - wijd * 0.5, 9], [0.6, 0.6 - wijd], [3.6, 0.2 - wijd], [9, 7 - wijd * 0.3]], R.KOPER, {"toon": 2})
	t.vh([[17, 11.6], [17.4, 13.4], [8, 12.4], [2.6, 5 - wijd], [3.6, 1.8 - wijd], [9.4, 7.8]], R.KOPER, {"toon": 1, "op": true, "glad": true})
	t.vh([[17.6, 15.6], [11.6, 16.4], [5, 20.6 + wijd], [3.6, 18 + wijd], [10, 14.6]], R.KOPER, {"toon": 4, "op": true, "glad": true})
	t.ov(1.4, 11.0, 4.4 + wijd * 0.3, 11.2 + wijd, R.KOPER, {"toon": 1, "hoek": -8})
	t.ov(1.0, 11.0, 2.8 + wijd * 0.3, 8.8 + wijd, R.KOPER, {"toon": 6, "hoek": -8, "glad": true, "lijn": false})
	t.ov(1.6, 13.0, 1.6, 5.4 + wijd, R.KOPER, {"toon": 5, "hoek": -8, "glad": true, "lijn": false})
	var pl := _plaat(t, Vector2i(int(o.x) + 19, int(o.y) + 65))
	if k == 2:                                               # hij toetert: drie boogjes geluid, zonder rand
		for i in 3:
			for h in range(-34, 35, 3):
				var q := Vector2(24.0 - (12.0 + i * 4.0) * cos(deg_to_rad(h)), 19.0 + (11.0 + i * 5.0) * sin(deg_to_rad(h)))
				if Rect2i(0, 0, 62, 76).has_point(Vector2i(q)): pl.img.set_pixelv(Vector2i(q), Color("#FFF9E2"))
	return pl

## Het leitje aan de paal van de toeter: daar staat wat hij zegt.
static func leitje(_p := {}) -> Art.Plaat:
	var t := Penseel.new(34, 34)
	t.bk(3, 6, 31, 32, R.HOUT, {"toon": 2, "rond": 2})
	_nerf(t, Rect2i(0, 0, 34, 34), R.HOUT, 6, 9)
	t.bk(6, 9, 28, 29, [R.LEI[6]], {"lijn": false, "glad": true})
	t.bk(7, 10, 28, 29, [LEI], {"lijn": false, "glad": true})
	return _plaat(t, Vector2i(17, 33))

# ------------------------------------------------------------------ het luik

## Het luik in de vloer: blauwe planken met twee dwarslatten, scharnieren en een ring, in een houten raam. open: het deksel staat rechtop, en je ziet de bovenste
## treden van de trap, met licht van beneden. Voetpunt: het midden van de voorste rand.
static func luik(p := {}) -> Art.Plaat:
	var open: bool = p.get("open", false)
	var t := Penseel.new(72, 66)
	var o := Vector2(36, 60)
	t.schuif = o
	t.vh([[-27, -22], [27, -22], [31.5, 0], [-31.5, 0]], R.HOUT, {"toon": 2})
	t.vh([[-31.5, 0], [31.5, 0], [31, 4.6], [-31, 4.6]], R.HOUT, {"toon": 4, "glad": true})
	if not open:
		t.vh([[-23.6, -21], [23.6, -21], [27.4, -4.6], [-27.4, -4.6]], T.DEUR, {"toon": 3, "glad": true})
		_planken(t, o, -21.0, -4.6, 23.6, 27.4, 3)
		t.vh([[-27.4, -4.6], [27.4, -4.6], [27.2, -2.0], [-27.2, -2.0]], T.DEUR, {"toon": 5, "glad": true})      # het deksel ligt er een stukje bovenop
		for y: float in [-17.8, -10.0]:
			var half := 23.6 + 3.8 * (y + 21.0) / 16.4 - 1.6
			t.vh([[-half, y], [half, y], [half + 0.6, y + 2.6], [-half - 0.6, y + 2.6]], T.DEUR, {"toon": 2})
		for x: float in [-15, 15]:                              # scharnieren
			t.bk(x - 2.4, -23.4, x + 2.4, -16.6, T.IJZER, {"toon": 2, "rond": 1})
		t.ring(0, -7.0, 5.0, 2.8, 1.6, T.GOUD, {"toon": 3})
	else:
		t.vh([[-23.4, -19.4], [23.4, -19.4], [26.6, -3.4], [-26.6, -3.4]], R.HOUT, {"toon": 8, "glad": true})
		for i in 3:                                          # de treden, en onderin schijnt de werkplaats
			var y := -16.6 + i * 4.2
			t.vh([[-19.4 - i * 0.7, y], [19.4 + i * 0.7, y], [20.2 + i * 0.7, y + 2.6], [-20.2 - i * 0.7, y + 2.6]], R.HOUT, {"toon": 6 - i, "glad": true, "lijn": false})
			t.st([[-19.4 - i * 0.7, y + 0.5], [19.4 + i * 0.7, y + 0.5]], 1.0, [[R.HOUT[4], Palet.VUUR, Palet.LICHT_D][i]], {"lijn": false, "glad": true})
		t.vh([[-25.4, -48], [25.4, -48], [23.8, -20], [-23.8, -20]], T.DEUR, {"toon": 4, "glad": true})
		_planken(t, o, -48.0, -20.0, 25.4, 23.8, 4)
		for q: Array in [[-43.4, -39.8], [-29.0, -25.4]]: t.bk(-22.6, q[0], 22.6, q[1], T.DEUR, {"toon": 3})
		t.vh([[-20.4, -29], [-15.6, -29], [20.4, -39.8], [15.6, -39.8]], T.DEUR, {"toon": 3})
	return _plaat(t, Vector2i(int(o.x), int(o.y) + 4))

## Vijf brede planken naast elkaar op een deksel dat van boven `b0` en van onder `b1` half breed is: een donkere naad, en links daarvan een lichte kant.
static func _planken(t: Penseel, o: Vector2, y0: float, y1: float, b0: float, b1: float, toon: int) -> void:
	t.verf(Rect2i(0, int(o.y + y0), 72, int(y1 - y0) + 1), func(x: int, y: int, c: Color) -> Color:
		if not c in T.DEUR: return c
		var half := lerpf(b0, b1, clampf((y + 0.5 - o.y - y0) / (y1 - y0), 0.0, 1.0))
		var u := (x + 0.5 - o.x) / half * 2.5 + 2.5
		var f := fposmod(u, 1.0) * half / 2.5
		var i: int = toon + [0, 1, 0, 0, 1][clampi(int(u), 0, 4)]
		return T.DEUR[i + 3 if f < 1.0 else i - 1 if f < 2.0 else i])

# ------------------------------------------------------------------ de schoorsteen

## De schoorsteen: wit gepleisterd, breed en laag, met een rand van terracotta. Voetpunt: midden onder. Het nest ligt PIJP pixels hoger.
const PIJP := 18
static func schoorsteen(_p := {}) -> Art.Plaat:
	var t := Penseel.new(48, 28)
	t.bk(8, 8, 40, 25, T.MUUR, {"toon": 3})
	t.verf(Rect2i(0, 0, 48, 28), func(x: int, y: int, c: Color) -> Color:
		var i := T.MUUR.find(c)
		if i < 0: return c
		if x > 36: i -= 2                                       # hier strijkt de zon erlangs
		elif x > 34: i -= 1
		elif x < 12: i += 1
		if y < 12: i += 1                                       # de schaduw van de rand
		if y > 22: i += 1
		if Ruis.vlek(x, y * 1.3, 6.0, 9) < 0.28: i += 1
		return T.MUUR[clampi(i, 0, 9)])
	# een plekje waar het pleister eraf is: daar zie je de stenen
	t.verf(Rect2i(8, 10, 18, 14), func(x: int, y: int, c: Color) -> Color:
		var in_ := func(px: int, py: int) -> bool: return Vector2((px + 0.5 - 16.0) / 6.6, (py + 0.5 - 17.5) / 4.6).length() + (Ruis.vlek(px * 1.5, py * 1.5, 4.0, 3) - 0.5) * 0.7 < 0.92
		if not in_.call(x, y): return T.MUUR[1] if in_.call(x - 1, y) or in_.call(x, y - 1) else c
		var rij := y / 3
		if y % 3 == 0 or posmod(x + rij * 3, 6) == 0: return T.MUUR[4]
		return T.DAK[2 + Ruis.heel((x + rij * 3) / 6, rij, 2) % 2 + (1 if not in_.call(x, y - 1) or not in_.call(x + 1, y) else 0)])
	t.bk(5, 5, 43, 10.4, T.DAK, {"toon": 3, "rond": 1})
	t.bk(7, 1.4, 41, 5.4, T.DAK, {"toon": 2, "rond": 1})
	return _plaat(t, Vector2i(24, 24))

## Dezelfde donkere rand als Penseel maakt, om een plaatje dat pixel voor pixel getekend is. Het wordt aan elke kant een pixel groter.
static func _omlijn(img: Image) -> Image:
	var b := img.get_width()
	var h := img.get_height()
	var uit := Image.create_empty(b + 2, h + 2, false, Image.FORMAT_RGBA8)
	for y in h + 2:
		for x in b + 2:
			var k := img.get_pixel(x - 1, y - 1) if x > 0 and y > 0 and x <= b and y <= h else Color(0, 0, 0, 0)
			if k.a == 0.0:
				for q: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
					var n := Vector2i(x - 1, y - 1) + q
					if n.x < 0 or n.y < 0 or n.x >= b or n.y >= h or img.get_pixelv(n).a == 0.0: continue
					var c := img.get_pixelv(n)
					k = Color(c.r * Art.P_OMLIJN, c.g * Art.P_OMLIJN, c.b * Art.P_OMLIJN)
					break
			if k.a > 0.0: uit.set_pixel(x, y, k)
	return uit

# ------------------------------------------------------------------ thee, verf en kussens

## Een koperen blad met een opstaande rand, en twee glazen thee: precies de letter Taa, met zijn twee lichtjes. Voetpunt: midden onder.
static func theeblad(_p := {}) -> Art.Plaat:
	var t := Penseel.new(50, 36)
	t.schuif = Vector2(24, 32)
	t.vh([[-20.4, -12.4], [-18, -7.6], [-11.6, -5.2], [0, -4.4], [11.6, -5.2], [18.6, -8.4], [21, -14.4], [19.4, -16], [17, -11.4], [10, -8.6], [0, -7.8], [-10, -8.4], [-16.8, -10.6], [-18.8, -13.8]], R.KOPER, {"toon": 5})
	for x: float in [-5.8, 5.4]: _glas(t, x, -5.4)
	t.vh([[-22, -13.6], [-19.6, -7], [-12.8, -1.6], [-3, 0.4], [4, 0.4], [13.4, -1.8], [20.4, -7.6], [22.8, -16.4], [20.6, -16.6], [18, -10.2], [11, -6.2], [0, -5.0], [-11, -6.0], [-17.2, -9.4], [-19.6, -14]], R.KOPER, {"toon": 2})
	t.vh([[2, -4.2], [11, -5.4], [17.4, -9], [19.4, -7.4], [13, -3], [5, -1.2]], R.KOPER, {"toon": 1, "op": true, "glad": true})
	t.vh([[-18.6, -6.8], [-12, -2.6], [-3, -0.9], [-3, 0.4], [-12.8, -1.2], [-19.4, -6.2]], R.KOPER, {"toon": 4, "op": true, "glad": true})
	return _plaat(t, Vector2i(24, 32))

static func _glas(t: Penseel, x: float, y: float) -> void:
	var thee: Array = [Color("#FFE3A0"), Color("#F9C267"), Color("#E99C4A"), Color("#CF7A3C")]
	t.vh([[x - 4.0, y - 12.6], [x + 4.0, y - 12.6], [x + 3.0, y], [x - 3.0, y]], Palet.WATER, {"toon": 0})
	t.vh([[x - 3.4, y - 9.4], [x + 3.4, y - 9.4], [x + 2.6, y - 1], [x - 2.6, y - 1]], thee, {"toon": 2, "lijn": false, "glad": true})
	t.vh([[x + 0.6, y - 9.4], [x + 2.8, y - 9.4], [x + 2.2, y - 2], [x + 0.4, y - 2]], thee, {"toon": 1, "lijn": false, "glad": true})
	t.st([[x - 3.2, y - 9.6], [x + 3.2, y - 9.6]], 1.0, [Color("#FFF3CF")], {"lijn": false})
	t.ov(x - 1.0, y - 13.2, 2.6, 1.5, Palet.LOOF, {"toon": 3, "hoek": -24})      # een blaadje munt
	t.ov(x + 1.4, y - 13.8, 2.2, 1.3, Palet.LOOF, {"toon": 2, "hoek": 28})

## Een pot verf, met een kwast erin en een druppel over de rand. kleur: rood geel blauw. Hij komt pas in hoofdstukje 5, en is dus in nachtkleuren getekend.
static func verfpot(p := {}) -> Art.Plaat:
	var rij: Array = {"rood": Palet.ROOD, "geel": Palet.GEEL, "blauw": Palet.BLAUW}[p.get("kleur", "blauw")]
	var toon: int = 3 if rij == Palet.BLAUW else 2
	var t := Penseel.new(36, 40)
	t.schuif = Vector2(18, 36)
	t.st([[3.4, -18], [9.6, -32]], 2.8, R.HOUT, {"toon": 2})
	t.vh([[-10.4, -17.4], [10.4, -17.4], [10, -2.6], [6, 0.6], [-6, 0.6], [-10, -2.6]], Palet.STEEN, {"toon": 2})
	t.vh([[-10.4, -12.4], [10.4, -12.4], [10.2, -4.6], [6, -2.2], [-6, -2.2], [-10.2, -4.6]], rij, {"toon": toon, "glad": true})
	t.bk(4.6, -12, 8.6, -3.4, rij, {"toon": toon - 1, "op": true, "glad": true, "lijn": false})
	t.bk(-10, -12, -7.4, -4, rij, {"toon": toon + 1, "op": true, "glad": true, "lijn": false})
	t.ov(0, -17.6, 10.6, 4.4, Palet.STEEN, {"toon": 0})
	t.ov(0, -17.4, 8.4, 3.0, rij, {"toon": toon, "glad": true, "lijn": false})
	t.ov(1.6, -18.0, 5.0, 1.4, rij, {"toon": toon - 1, "glad": true, "lijn": false})
	t.vh([[-8.4, -15.6], [-2.6, -14.4], [-2.6, -9], [-3.8, -6.4], [-5.2, -9.4], [-6.2, -11], [-8.4, -11]], rij, {"toon": toon - 1, "lijn": false, "glad": true})
	t.st([[3.6, -18.6], [5, -22]], 4.4, rij, {"toon": toon - 1})
	var pl := _plaat(t, Vector2i(18, 36))
	for y in 40:                                             # in het licht van de nacht, half zo donker als de rest
		for x in 36:
			var c := pl.img.get_pixel(x, y)
			if c.a > 0.0: pl.img.set_pixel(x, y, Color(c.r * 0.70 + 0.03, c.g * 0.70 + 0.03, c.b * 0.84 + 0.07))
	return pl

## Drie kussens op een hoop. Voetpunt: midden onder.
static func kussens(_p := {}) -> Art.Plaat:
	var t := Penseel.new(60, 40)
	t.schuif = Vector2(30, 36)
	_kussen(t, Vector2(1, -19.6), Vector2(11.6, 8.6), -7.0, Palet.ROZE, 2)
	_kussen(t, Vector2(-12.6, -8.0), Vector2(12.8, 8.2), 4.0, Palet.BLAUW, 3)
	_kussen(t, Vector2(12.8, -7.8), Vector2(12.4, 8.0), -4.0, Palet.GEEL, 2)
	return _plaat(t, Vector2i(30, 36))

## Een vol kussen: vier punten, en ertussen zijden die een beetje naar binnen lopen. m = het midden, half = hoe breed en hoog, scheef in graden.
static func _kussen(t: Penseel, m: Vector2, half: Vector2, scheef: float, rij: Array, toon: int) -> void:
	var vorm: Array = []
	for kant in 4:
		for i in 8:
			var s := i / 4.0 - 1.0
			var uit := 0.84 + 0.16 * pow(absf(s), 3.0)
			var q: Vector2 = [Vector2(s, -uit), Vector2(uit, s), Vector2(-s, uit), Vector2(-uit, -s)][kant]
			q = (q * half).rotated(deg_to_rad(scheef)) + m
			vorm.append([q.x, q.y])
	t.vh(vorm, rij, {"toon": toon, "bol": true})
	t.st([[m.x - half.x * 0.86, m.y + half.y * 0.72], [m.x - half.x * 0.5, m.y + half.y * 0.44]], 1.0, rij, {"toon": toon + 1, "op": true, "glad": true})      # plooien bij de hoeken
	t.st([[m.x + half.x * 0.86, m.y + half.y * 0.70], [m.x + half.x * 0.56, m.y + half.y * 0.46]], 1.0, rij, {"toon": toon + 2, "op": true, "glad": true})
	t.st([[m.x - half.x * 0.84, m.y - half.y * 0.72], [m.x - half.x * 0.52, m.y - half.y * 0.5]], 1.0, rij, {"toon": toon + 1, "op": true, "glad": true})

# ------------------------------------------------------------------ klein leven

## Een gekko op de warme schoorsteen, van boven gezien, met zijn kop omhoog. doet: "zit", "loopt0", "loopt1". Voetpunt: onder zijn staart.
static func gekko(p := {}) -> Art.Plaat:
	var beeld: Array = {
		"zit": ["...gg...", "..oggo..", "g.gGGg.g", ".gGGGGg.", "...GG...", "...GG...", ".gGGGGg.", "g..GG..g", "...G....", "....G...", "...G...."],
		"loopt0": ["...gg...", "..oggo..", "g.gGGg..", ".gGGGGg.", "...GG..g", "...GG...", ".gGGGGg.", "...GG..g", "..G.....", "..G.....", "...G...."],
		"loopt1": ["...gg...", "..oggo..", "..gGGg.g", ".gGGGGg.", "g..GG...", "...GG...", ".gGGGGg.", "g..GG...", "....G...", ".....G..", "....G..."]}[p.get("doet", "zit")]
	return Teken.vel(beeld, {"g": Color("#8FAF6E"), "G": Color("#6E9160"), "o": Color("#3E3550")})
