# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er bij het tuinhuis staat: de paal met de wegwijzer en de brievenbus, het bankje, de lantaarn, de koffer, het cadeau en de kring van stenen. Het voetpunt staat bij elke functie.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const Dak := preload("res://plekken/dak/spullen.gd")
const R := preload("res://plekken/dak/rijen.gd")
const T := preload("res://beeld1/rijen.gd")

static func _plaat(t: Penseel, voet: Vector2) -> Art.Plaat: return Art.Plaat.new(t.klaar(), -int(voet.x), -int(voet.y))

# ------------------------------------------------------------------ de paal

## De paal alleen: een dikke stok met een knop erop, en onderaan een paar stenen. Voetpunt: midden onder.
static func paal(_p := {}) -> Art.Plaat:
	var t := Penseel.new(28, 112)
	t.schuif = Vector2(14, 108)
	t.bk(-3, -103, 3, 0, R.HOUT, {"toon": 4})
	t.bk(1, -102, 3, -1, R.HOUT, {"toon": 3, "op": true, "glad": true})
	Dak._nerf(t, Rect2i(0, 0, 28, 112), R.HOUT, 5, 3)
	t.ov(-6, -2, 5, 3.2, T.STEEN, {"toon": 4, "bol": true})
	t.ov(6, -2, 5.4, 3.4, T.STEEN, {"toon": 3, "bol": true})
	t.ov(0, 0, 4.4, 2.6, T.STEEN, {"toon": 3, "bol": true})
	return _plaat(t, t.schuif)

const MOUW: Array = [Color("#DCEBFA"), Color("#B9D5F1"), Color("#93BAE3"), Color("#739DD0"), Color("#5B81B7"), Color("#4A6A9C"), Color("#3D577F"), Color("#334764"), Color("#2A394F"), Color("#222E40")]

## Een platte plank in de vorm van een wijzende hand, met een geschilderde blauwe mouw; op de mouw zit het bord. Hij wijst opzij, met een vinger, en is van hout: je ziet de nerf, de spijkers en
## de dikte van de plank. wiebel: -1 of 1, en alleen de vinger beweegt. Voetpunt: het midden van het bord.
static func wegwijzer(p := {}) -> Art.Plaat:
	var w: float = p.get("wiebel", 0.0)
	var t := Penseel.new(66, 40)
	t.schuif = Vector2(16, 20)
	var hand: Array = R.HOUT
	# de vinger, en onder het bord vandaan de vuist met drie gevouwen vingers en een duim
	var punt := Vector2(44.0, -3.0 + w * 4.6)
	t.st([[22, -3.4], [33, -3.6 + w * 1.4], [punt.x, punt.y]], 7.0, hand, {"toon": 2})
	t.vh([[15, -9.4], [23, -8.8], [28.4, -5.0], [28.8, 6.4], [25, 11.0], [15, 11.0]], hand, {"toon": 2})
	for i in 3: t.st([[22.0, 1.4 + i * 3.6], [27.4 - i * 0.6, 1.2 + i * 3.6]], 3.6, hand, {"toon": 2})
	t.st([[17, -6.4], [24.4, -9.0]], 4.0, hand, {"toon": 1})
	t.st([[31, -5.2 + w * 1.2], [punt.x - 1.4, punt.y - 1.8]], 1.0, hand, {"toon": 1, "op": true, "glad": true})
	# de mouw, met een witte manchet
	t.vh([[-13.6, -14.8], [12.6, -14.8], [12.6, 14.6], [-13.6, 14.6], [-14.6, 6], [-13.8, 0], [-14.8, -7]], MOUW, {"toon": 4})
	t.bk(12.2, -13.6, 17, 13.4, T.STEEN, {"toon": 1, "rond": 1})
	t.st([[14.6, -12], [14.6, 12]], 1.0, T.STEEN, {"toon": 3, "op": true, "glad": true})
	Dak._nerf(t, Rect2i(0, 0, 66, 40), R.HOUT, 8, 6)
	return _plaat(t, t.schuif)

## De brievenbus: een rood kastje met een schuin dakje; het bord zit voorop, en daaronder de klep. stand: dicht, klap (de klep klappert), open. Voetpunt: het midden van zijn bord.
static func brievenbus(p := {}) -> Art.Plaat:
	var stand := str(p.get("stand", "dicht"))
	var t := Penseel.new(56, 62)
	t.schuif = Vector2(28, 24)
	t.bk(-20.5, -13, 20.5, 28, Palet.ROOD, {"toon": 2, "rond": 2})
	t.bk(17, -12, 20, 27, Palet.ROOD, {"toon": 1, "op": true, "glad": true})
	t.bk(-20, -12, -17.6, 27, Palet.ROOD, {"toon": 3, "op": true, "glad": true})
	t.vh([[-18, -20.6], [18, -20.6], [24, -12.6], [-24, -12.6]], T.IJZER, {"toon": 3})
	t.st([[-17.6, -19.8], [17.6, -19.8]], 1.0, T.IJZER, {"toon": 1, "op": true, "glad": true})
	# de klep onder het bord: koper, met een krul erop die een envelop is
	if stand == "dicht":
		t.bk(-13, 16.4, 13, 25.4, R.KOPER, {"toon": 2, "rond": 1})
		t.st([[-10, 18.6], [0, 22.4], [10, 18.6]], 1.0, R.KOPER, {"toon": 5, "op": true, "glad": true})
	else:
		t.bk(-13, 16.4, 13, 25.4, T.IJZER, {"toon": 7, "rond": 1})
		if stand == "klap": t.vh([[-13, 16], [13, 16], [15, 20.4], [-15, 20.4]], R.KOPER, {"toon": 1})
		else: t.vh([[-13, 15.8], [13, 15.8], [14.6, 11.4], [-14.6, 11.4]], R.KOPER, {"toon": 0})
	return _plaat(t, t.schuif)

# ------------------------------------------------------------------ wat er bij komt

## Het bankje van de zusjes: hout, met een gele en een blauwe plank in de leuning. Voetpunt: midden onder, tussen de voorpoten. De zitting is ZITTING hoog.
const ZITTING := 12
const GEEL: Array = [Color("#FFF1BE"), Color("#FBDA7C"), Color("#F2BE4E"), Color("#D9993D"), Color("#B37535"), Color("#8E5A32")]      ## het geel van Noera's strik: ver genoeg van dat van een lamp, anders brandt het 's nachts
static func bankje(_p := {}) -> Art.Plaat:
	var t := Penseel.new(122, 44)
	t.schuif = Vector2(61, 40)
	for x: float in [-45, 45]:                                  # de achterpoten lopen door tot boven de leuning
		t.bk(x - 2.6, -33, x + 2.6, -2, R.HOUT, {"toon": 5, "rond": 1})
	t.bk(-55, -31, 55, -25, GEEL, {"toon": 2, "rond": 1.4})
	t.bk(-55, -23, 55, -17, Palet.BLAUW, {"toon": 2, "rond": 1.4})
	for q: Array in [[-50, 0.0], [50, 0.0]]:                    # armleuningen
		t.st([[q[0], -20], [q[0], -8]], 3.6, R.HOUT, {"toon": 4})
		t.bk(q[0] - 4.6, -22.4, q[0] + 4.6, -19, R.HOUT, {"toon": 2, "rond": 1.4})
	t.vh([[-53, -14.4], [53, -14.4], [56, -8.6], [-56, -8.6]], R.HOUT, {"toon": 2})
	t.st([[-54, -11.6], [54, -11.6]], 1.0, R.HOUT, {"toon": 4, "op": true, "glad": true})
	t.bk(-56, -8.6, 56, -6, R.HOUT, {"toon": 4, "glad": true})
	for x: float in [-49, 49]: t.bk(x - 3, -6, x + 3, 0, R.HOUT, {"toon": 4, "rond": 1})
	Dak._nerf(t, Rect2i(0, 0, 122, 44), R.HOUT, 9, 4)
	return _plaat(t, t.schuif)

## De lantaarn aan de dakrand: een ijzeren haak die boven het dak uit krult, en daaraan een koperen lantaarn met glas aan alle kanten. aan: hij brandt, met zijn schijnsel eromheen;
## zwaai: -1 tot 1, en dan hangt hij scheef, met zijn licht. Voetpunt: waar hij aan de haak hangt.
static func lantaarn(p := {}) -> Art.Plaat:
	var t := Penseel.new(40, 56)
	var o := Vector2(26, 12)
	t.schuif = o
	t.slinger([[-12, 25], [-12, 8], [-11, -2], [-6, -7], [0, -6], [1, -1]], 2.6, T.IJZER, {"toon": 3})
	t.bk(-15, 22, -9, 27, T.IJZER, {"toon": 4, "rond": 1})
	var haak := _plaat(t, o)
	var lamp := _lamp(p.get("aan", false), p.get("zwaai", 0.0) * 9.0)
	var x0 := mini(haak.dx, lamp.dx)
	var y0 := mini(haak.dy, lamp.dy)
	var img := Image.create_empty(maxi(haak.dx + haak.img.get_width(), lamp.dx + lamp.img.get_width()) - x0, maxi(haak.dy + haak.img.get_height(), lamp.dy + lamp.img.get_height()) - y0, false, Image.FORMAT_RGBA8)
	for q: Art.Plaat in [haak, lamp]: img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(q.dx - x0, q.dy - y0))
	return Art.Plaat.new(img, x0, y0)

const GLOED := 50                      ## zo ver schijnt hij
static func _lamp(aan: bool, hoek: float) -> Art.Plaat:
	const B := 46
	var t := Penseel.new(B, 46)
	var o := Vector2(B / 2.0, 4)
	var om := func(x: float, y: float) -> Array:
		var q := Vector2(x, y).rotated(deg_to_rad(-hoek)) + o
		return [q.x, q.y]
	var vorm := func(punten: Array, rij: Variant, op := {}) -> void: t.vh(punten.map(func(q: Array) -> Array: return om.call(q[0], q[1])), rij, op)
	t.st([om.call(0, -1), om.call(0, 4)], 1.6, R.KOPER, {"toon": 5})
	vorm.call([[-2.6, 3], [2.6, 3], [4, 6], [-4, 6]], R.KOPER, {"toon": 3})
	var glas: Array = [Palet.LICHT, Palet.LICHT, Palet.LICHT_D] if aan else [Color("#8FA9C6"), Color("#B9CFE2"), Color("#6B83A6")]
	vorm.call([[-7, 9], [7, 9], [9, 15], [7.4, 23], [-7.4, 23], [-9, 15]], glas, {"toon": 0, "glad": true})
	if aan:
		vorm.call([[-9, 14], [-6, 10], [-6.4, 22], [-7.6, 21]], glas, {"toon": 2, "glad": true, "lijn": false, "op": true})
		vorm.call([[0, 11.4], [2.8, 16.6], [1.6, 21], [-1.6, 21], [-2.8, 16.6]], [Palet.VUUR], {"toon": 0, "glad": true, "lijn": false})
	else:
		vorm.call([[1, 10], [5, 10], [6.4, 15], [5, 22], [1, 22]], glas, {"toon": 1, "glad": true, "lijn": false, "op": true})
		t.st([om.call(0, 17), om.call(0, 22)], 2.0, [Color("#EFE6D6")], {"lijn": false})
	for x: float in ([-7.8, 7.8] if aan else [-7.8, 0.0, 7.8]): t.st([om.call(x * 0.86, 9), om.call(x, 15), om.call(x * 0.86, 23)], 1.4, R.KOPER, {"toon": 4, "lijn": false})
	vorm.call([[-9, 9.4], [-4, 5.4], [4, 5.4], [9, 9.4]], R.KOPER, {"toon": 2})
	vorm.call([[-8.4, 22.4], [8.4, 22.4], [6, 26], [-6, 26]], R.KOPER, {"toon": 3})
	var pl := _plaat(t, o)
	if not aan: return pl
	var midden := Vector2(0, 16).rotated(deg_to_rad(-hoek)) + o
	const BIJ := GLOED - 12
	var img := Image.create_empty(B + BIJ * 2, 46 + BIJ * 2, false, Image.FORMAT_RGBA8)
	for y in img.get_height(): for x in img.get_width():
		var af := (Vector2(x - BIJ + 0.5, y - BIJ + 0.5) - midden).length() / GLOED
		var a := snappedf(0.60 * pow(maxf(0.0, 1.0 - af), 1.25) + (0.025 if (x + y) & 1 else -0.025), 0.1)
		if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(BIJ, BIJ))
	return Art.Plaat.new(img, pl.dx - BIJ, pl.dy - BIJ)

## De koffer, open, met kussens erin, en twee blauwe jojo's. Voetpunt: midden onder.
static func koffer(_p := {}) -> Art.Plaat:
	var t := Penseel.new(50, 44)
	t.schuif = Vector2(25, 40)
	t.bk(-20, -36, 20, -14, Palet.HOUT, {"toon": 4, "rond": 3})
	t.bk(-17, -33, 17, -14, Palet.ROZE, {"toon": 4, "rond": 2, "glad": true})
	for x: float in [-11, 11]: t.bk(x - 2, -36, x + 2, -14, Palet.GEEL if x < 0 else Palet.BLAUW, {"toon": 3, "glad": true, "op": true})
	Dak._kussen(t, Vector2(-7, -17), Vector2(11, 7), -6.0, Palet.ROZE, 2)
	Dak._kussen(t, Vector2(9, -16), Vector2(10, 7), 5.0, Palet.MINT, 2)
	for q: Array in [[-1, -13], [15, -14]]:
		t.ov(q[0], q[1], 3.6, 3.6, Palet.BLAUW, {"toon": 3, "bol": true})
		t.ov(q[0], q[1], 1.0, 1.0, [Palet.BLAUW[0]], {"lijn": false, "glad": true})
	t.bk(-21, -12, 21, 0, Palet.HOUT, {"toon": 3, "rond": 2})
	t.bk(-13, -12, -9, 0, Palet.GEEL, {"toon": 2, "glad": true})
	t.bk(9, -12, 13, 0, Palet.BLAUW, {"toon": 3, "glad": true})
	t.bk(-3, -10, 3, -7, R.KOPER, {"toon": 2})
	return _plaat(t, t.schuif)

## Het cadeau van Baba: bruin papier met een touwtje; open is het papier eraf, en staat de lantaarn erin, nog uit. Voetpunt: midden onder.
static func cadeau(p := {}) -> Art.Plaat:
	var papier: Array = [Color("#E8C79B"), Color("#D7B083"), Color("#C0956A"), Color("#A47B57"), Color("#86634A")]
	if not p.get("open", false):
		var t := Penseel.new(36, 36)
		t.schuif = Vector2(18, 32)
		t.vh([[-12, -19], [11, -20], [12.4, -1], [-12.6, 0]], papier, {"toon": 1})
		t.vh([[-12, -19], [11, -20], [7, -14.4], [-7, -14]], papier, {"toon": 0, "op": true, "glad": true})
		t.st([[0, -20], [0.4, 0]], 1.8, T.STEEN, {"toon": 2, "op": true, "glad": true})
		t.st([[-12, -10], [12, -10.6]], 1.8, T.STEEN, {"toon": 2, "op": true, "glad": true})
		t.st([[0, -20], [-5, -25], [-7, -21.6], [0, -20], [6, -25], [7.4, -21.4], [0, -20]], 1.6, T.STEEN, {"toon": 2})
		return _plaat(t, t.schuif)
	var u := Penseel.new(52, 48)
	u.schuif = Vector2(26, 44)
	u.vh([[-20, -6], [-14, -15], [-6, -9], [2, -14], [10, -9], [17, -15], [21, -5], [14, 0], [-14, 0]], papier, {"toon": 3})
	u.plak(_lamp(false, 0.0).img, -23, -41)
	u.vh([[-22, -4], [-15, -9], [-9, -4], [-2, -8], [5, -3.6], [12, -8.4], [22, -4], [17, 0.6], [-17, 0.6]], papier, {"toon": 1})
	u.st([[12, -1.4], [18, -2.4], [23, 0.4]], 1.4, T.STEEN, {"toon": 2})
	return _plaat(u, u.schuif)

## De kring van stenen. stand: leeg (met een paar takken), vuur (beeld 0 tot 3) of as. Voetpunt: midden onder.
static func kring(p := {}) -> Art.Plaat:
	var stand := str(p.get("stand", "leeg"))
	var k: int = p.get("beeld", 0)
	const B := 84
	const O := Vector2(42, 60)
	var t := Penseel.new(B, 66)
	t.schuif = O
	var steen := func(i: int) -> void:
		var h := TAU * (i + 0.5) / 11.0
		t.ov(cos(h) * 19.0, -8.0 + sin(h) * 6.0, 4.6 + 0.8 * sin(i * 2.3), 3.6, T.STEEN, {"toon": 3 + (i * 7) % 3, "bol": true})
	for i in 11: if sin(TAU * (i + 0.5) / 11.0) < 0.0: steen.call(i)
	t.ov(0, -7.4, 16.5, 5.4, T.IJZER, {"toon": 7 if stand != "as" else 5, "glad": true})
	if stand == "as":
		t.ov(-1, -8.0, 10, 3.2, T.STEEN, {"toon": 5, "glad": true})
		t.ov(2, -8.6, 5, 1.8, T.STEEN, {"toon": 3, "glad": true, "lijn": false})
		t.st([[-9, -7], [-2, -9]], 2.4, T.IJZER, {"toon": 6})
		t.st([[4, -6.4], [10, -8.6]], 2.4, T.IJZER, {"toon": 6})
	else:
		for q: Array in [[-12, -5, 6, -11], [12, -5, -6, -11.4], [-8, -11, 9, -5.4]]: t.st([[q[0], q[1]], [q[2], q[3]]], 3.6, R.HOUT, {"toon": 5})
	if stand == "vuur":
		var tong := func(x: float, y: float, breed: float, hoog: float, scheef: float, rij: Array) -> void:
			t.vh([[x - breed, y - hoog * 0.18], [x - breed * 0.9, y - hoog * 0.45], [x + scheef - breed * 0.25, y - hoog * 0.8], [x + scheef, y - hoog], [x + scheef * 0.7 + breed * 0.35, y - hoog * 0.72], [x + breed * 0.95, y - hoog * 0.40], [x + breed * 0.8, y - hoog * 0.1], [x, y]], rij, {"toon": 0, "glad": true, "lijn": false})
		var heen: float = [0.0, 1.6, 0.4, -1.4][k]
		var hoogte: float = [0.0, 2.0, -1.4, 1.0][k]
		tong.call(-6, -5, 5.6, 15 - hoogte, -1.5 + heen, [Palet.VUUR])
		tong.call(6.4, -5, 5.4, 17 + hoogte, 1.4 + heen, [Palet.VUUR])
		tong.call(0.4, -4, 7.4, 26 + hoogte, heen * 1.4, [Palet.VUUR])
		tong.call(-4, -5, 3.0, 9 + hoogte, heen, [Palet.LICHT_D])
		tong.call(1.0, -4, 4.6, 17 + hoogte, heen, [Palet.LICHT_D])
		tong.call(5.4, -5, 2.6, 9 - hoogte, heen, [Palet.LICHT_D])
		tong.call(0.8, -4, 2.6, 10 + hoogte, heen * 0.6, [Palet.LICHT])
	for i in 11: if sin(TAU * (i + 0.5) / 11.0) >= 0.0: steen.call(i)
	var pl := _plaat(t, O)
	if stand != "vuur": return pl
	var gloed := Image.create_empty(B, 66, false, Image.FORMAT_RGBA8)      # zijn schijnsel, dat een beetje mee beweegt
	for y in 66: for x in B:
		var af := Vector2((x + 0.5 - O.x) / (40.0 + [0.0, 1.6, -1.0, 0.6][k]), (y + 0.5 - O.y + 16.0) / 32.0).length()
		var a := snappedf(0.46 * pow(maxf(0.0, 1.0 - af), 1.2) + (0.025 if (x + y) & 1 else -0.025), 0.1)
		if a > 0.0: gloed.set_pixel(x, y, Color(Palet.VUUR, a))
	gloed.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i.ZERO)
	return Art.Plaat.new(gloed, pl.dx, pl.dy)

# ------------------------------------------------------------------ de toeter

## De toeter van het dak, met een korte steel: zo staat hij op het karretje. Voetpunt: waar die steel op het karretje staat.
const KORT := 22                       ## zoveel is er van de paal af
static func toeter(p := {}) -> Art.Plaat:
	var pl := Dak.toeter(p)
	var h := -pl.dy - KORT + 1
	return Art.Plaat.new(pl.img.get_region(Rect2i(0, 0, pl.img.get_width(), h)), pl.dx, -h + 1)
