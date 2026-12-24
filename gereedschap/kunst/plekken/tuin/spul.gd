# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Losse dingen in de tuin: de regenton met het kikkertje, de kruiwagen van de tuinman, en het topje van de vuurtoren dat boven de muur uit komt.
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Toren := preload("res://plekken/dak/toren.gd")
const R := preload("res://plekken/tuin/rijen.gd")
const Licht := preload("res://plekken/tuin/licht.gd")
const Maat := preload("res://plekken/tuin/maten.gd")

# ------------------------------------------------------------------ ver weg

## Wat achter de muur zit is niet te zien: `voet` = de rij waar het voetpunt staat.
static func _boven_de_muur(pl: Art.Plaat, voet: int) -> Art.Plaat:
	var hoog := clampi(Maat.MUUR - 3 - voet - pl.dy, 1, pl.img.get_height())
	return Art.Plaat.new(pl.img.get_region(Rect2i(0, 0, pl.img.get_width(), hoog)), pl.dx, pl.dy)
static func toren(_p := {}) -> Art.Plaat: return _boven_de_muur(Toren.toren({"raam": "leeg"}), Maat.TOREN.y)
static func zwerm(p := {}) -> Art.Plaat: return _boven_de_muur(Toren.zwerm(p), Maat.TOREN.y - Toren.LAMP)

# ------------------------------------------------------------------ de regenton

## water: 0 tot 2, de rimpels schuiven een beetje op.   kikker: 0 niemand · 1 twee ogen boven het water · 2 hij springt · 3 en hangt in de lucht
static func ton(p := {}) -> Art.Plaat:
	var v := Vel.new(80, 330)
	var m := 19.0
	var onder := float(Maat.REGENTON.y)
	var top := onder - 38.0
	var rimpel: int = p.get("water", 0)
	var half := func(y: float) -> float: return 14.6 + 2.6 * sin(clampf((y - top) / (onder - top), 0.0, 1.0) * PI)
	for y in range(int(top), int(onder) + 4):
		for x in range(0, 40):
			var h: float = half.call(y + 0.5)
			var u := (x + 0.5 - m) / h
			if absf(u) > 1.0 or y + 0.5 > onder + 2.6 * sqrt(1.0 - u * u) - 1.6: continue
			var hoek := asin(clampf(u, -1.0, 1.0)) / PI * 9.0                        # de duigen, om de bolle buik heen
			var t := 4 if u < -0.72 else 3 if u < -0.2 else 2 if u < 0.45 else 1 if u < 0.85 else 2
			if absf(fposmod(hoek + 0.5, 1.0) - 0.5) < 0.075: t += 2
			elif Ruis.punt(floori(hoek), y / 5, 71) < 0.2: t += 1
			v.zet(x, y, R.HOUT, t)
			var d := y - top + 1.8 * (1.0 - sqrt(1.0 - u * u))
			if (d > 8.0 and d < 12.0) or (d > 27.0 and d < 31.0): v.zet(x, y, R.IJZER, (1 if u > 0.3 else 2 if u > -0.4 else 4) + int(int(d) in [11, 30]))
	for y in range(int(top) - 5, int(top) + 6):
		for x in range(0, 40):
			var q := Vector2((x + 0.5 - m) / 15.6, (y + 0.5 - top) / 4.8)
			if q.length() > 1.0: continue
			var binnen := Vector2((x + 0.5 - m) / 13.0, (y + 0.3 - top) / 3.4).length()
			if binnen > 1.0: v.zet(x, y, R.HOUT, 1 if q.x > 0.0 else 2)
			else: v.zet(x, y, R.ZEE, 5 if y < top - 1.4 else 1 if Ruis.punt((x + rimpel * (1 if y % 2 else -1)) / 4, y, 72) > 0.80 else 3)
	v.ov(m - 5 + rimpel * 0.5, top + 0.6, 4.6, 1.5, R.GROEN, 2, {"lijn": false})                     # een blad van een waterlelie
	var k: int = p.get("kikker", 0)
	if k > 0: _kikker(v, k, m + 3.0, top)
	v.omlijn(6)
	return v.plaat(Maat.REGENTON, Licht.op)

static func _kikker(v: Vel, k: int, m: float, top: float) -> void:
	var g := {"g": [R.GRAS, 2], "G": [R.GRAS, 4], "l": [R.GRAS, 0], "o": Color("#3E3550"), "w": Color("#FFFDF6"), "r": [R.KORAAL, 2]}
	if k == 1: v.stempel(int(m) - 5, int(top) - 7, [".gg...gg.", "gwog.gwog", "gwogggwog", "ggggggggg", "GgggggggG"], g)
	else:
		var y := int(top) - (14 if k == 2 else 22)
		v.stempel(int(m) - 7, y, ["..gg...gg...", ".gwog.gwog..", ".gwogggwogg.", ".gggggggggg.", ".glrrrrrlgg.", "ggglllllggg.", "G.ggllllgg.G", "..Gggggg.G..", ".Gg....gG...", "Gg......gG..", "G........G.."] if k == 2 else
			["..gg...gg...", ".gwog.gwog..", ".gwogggwogg.", ".gggggggggg.", "gglrrrrrlggg", "G.glllllgg.G", "..Gggggg.G..", ".Ggg..ggG...", ".gG....Gg..."], g)
		for q: Array in [[-9, 9], [8, 6], [-4, 15], [5, 14]] if k == 2 else [[-8, 14], [7, 12]]: v.stempel(int(m) + q[0], y + q[1], [".a", "ab", "ab"], {"a": [R.ZEE, 1], "b": [R.ZEE, 3]})

## Een blauwe vlinder. dicht: zijn vleugels tegen elkaar. Voetpunt: onder zijn lijfje.
static func vlinder(p := {}) -> Art.Plaat:
	var k := {"a": R.BLAUW[2], "b": R.BLAUW[3], "c": R.BLAUW[5], "o": R.BLAUW[7]}
	if p.get("dicht", false): return Teken.vel([".oo..", "oabo.", "oabbo", ".obco", "..oo."], k)
	return Teken.vel([".oo...oo.", "oaboobaao", "oabbobbao", ".obcocbo.", "..oooco..", "...o.o..."], k)

## Een blad dat valt, in drie standen: plat, schuin, en bijna van opzij. soort: "geel" (uit de boom, als hij dorst heeft) of "roze" (van een bloem).
static func valblad(p := {}) -> Art.Plaat:
	var rij: Array = R.DOR if p.get("soort", "geel") == "geel" else R.BLOEM
	var vorm: Array = [["..oo..", ".oabo.", "oaabbo", "oabbbo", ".obco.", "..oo.."], ["..ooo.", ".oaabo", "oabbbo", "obbco.", ".ooo.."], ["....oo", "..ooao", ".oabbo", "obbco.", "oooo.."]][int(p.get("beeld", 0))]
	if rij == R.BLOEM: vorm = [[".oo.", "oabo", "obco", ".oo."], [".ooo", "oabo", "ooo."], ["..oo", "oabo", "ooo."]][int(p.get("beeld", 0))]
	return Teken.vel(vorm, {"a": rij[1], "b": rij[2], "c": rij[4], "o": rij[6]})

# ------------------------------------------------------------------ de kruiwagen

## Een houten kruiwagen van opzij, groen geverfd, met zijn wiel naar het bed. vol: er liggen een kussen en een deken in. Hij is getekend met zijn voetpunt in kolom 248.
static func kruiwagen(p := {}) -> Art.Plaat:
	var v := Vel.new(300, 270)
	var y := float(Maat.KRUIWAGEN.y)
	if p.get("vol", false):
		kussen(v, Rect2(229, y - 45, 25, 12))
		deken(v, [[247, y - 44], [266, y - 43], [269, y - 33], [246, y - 33]])
	v.st([[232, y - 9], [276, y - 24]], 3.0, R.HOUT, 4)                              # de boom aan de achterkant
	v.st([[261, y - 16], [264, y]], 3.4, R.HOUT, 3)                                  # de poot
	v.vh([[223, y - 36], [270, y - 35], [262, y - 14], [235, y - 14]], R.DEURGROEN, func(x: int, q: int) -> int: return 3 if q in [int(y) - 29, int(y) - 22] else 1 + int(Ruis.punt(x / 5, q / 7, 81) < 0.25))
	v.blok(221, y - 38, 272, y - 34, R.DEURGROEN, 1, {"rond": 1.0})
	v.st([[230, y - 8], [276, y - 20]], 3.2, R.HOUT, 2)
	# het wiel, met een ijzeren band en spaken
	v.ov(231, y - 9, 9.6, 9.6, R.IJZER, 3)
	v.ov(231, y - 9, 7.4, 7.4, R.HOUT, func(x: int, q: int) -> int:
		var h := fposmod(Vector2(x + 0.5 - 231.0, q + 0.5 - (y - 9.0)).angle() / PI * 4.0, 1.0)
		return 2 if h < 0.36 or h > 0.86 else 7, {"lijn": false, "kant": false})
	v.ov(231, y - 9, 2.4, 2.4, R.IJZER, 2)
	v.omlijn(6)
	return v.plaat(Vector2i(248, Maat.KRUIWAGEN.y), Licht.op)

## Het lange kussen en de geruite deken: in de kruiwagen, en later in het bloembed (bed.gd).
static func kussen(v: Vel, r: Rect2) -> void:
	var m := r.get_center()
	v._vorm(r, func(q: Vector2) -> bool:
		var u := (q - m) / (r.size * 0.5)
		return absf(u.x) <= 1.0 and absf(u.y) <= 0.80 + 0.20 * pow(absf(u.x), 4.0) and absf(u.x) <= 0.93 + 0.07 * absf(u.y), R.WIT,
		func(x: int, y: int) -> int: return 1 + int((y - r.position.y) / r.size.y > 0.62), {})
	for x in range(int(r.position.x) + 2, int(r.end.x) - 1):
		if posmod(x - int(r.position.x), 6) > 1: continue
		for y in range(int(r.position.y) + 1, int(r.end.y) - 1): v.zet(x, y, R.LILA, 2 + int((y - r.position.y) / r.size.y > 0.62))

static func deken(v: Vel, punten: Array) -> void:
	v.vh(punten, R.KORAAL, func(x: int, y: int) -> int:
		var a := posmod(x + y / 6, 8) < 4
		var b := posmod(y, 8) < 4
		return 3 if a and b else 2 if a != b else 0)
