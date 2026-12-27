# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat op het plein staat. Je ziet het ook aan het eind van hoofdstukje 1, door de poort: dat is een foto van dit plein (onderdelen/kijkje.gd). Een deur, een raam en
## een luik kunnen open, en de borden zijn leeg: het spel tekent er de letters op.
## De gevels staan in huizen.gd, de fontein in bron.gd, het nest in nest.gd, en wat plat getekend is in plat.gd.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Plein := preload("res://beeld1/modellen.gd")
const Huizen := preload("huizen.gd")
const Bron := preload("bron.gd")
const Nest := preload("nest.gd")
const Plat := preload("plat.gd")
const Avond6 := preload("avond6.gd")

const HOUT: Array = Palet.HOUT

static func tabel() -> Dictionary:
	return {"huis_baba": Huizen.huis_baba, "bakker": Huizen.bakker, "poorthuis": Huizen.poorthuis, "deur": Huizen.deur, "raam": Huizen.raam, "bakkerluik": bakkerluik,
		"bord": bord, "fontein": Bron.fontein, "bankje": bankje, "bloempol_plein": bloempol, "huisje": Plein.huisje, "cipres": cipres,
		"nest": Nest.nest, "was": Plat.was, "toren_ver": Plat.toren, "zwerm": Plat.zwerm, "tak": Plat.tak,
		"fontein6": Avond6.fontein6, "kurk6": Avond6.kurk6, "ketel6": Avond6.ketel6, "kier6": Avond6.kier6, "streep6": Avond6.streep6, "chaira6": Avond6.chaira6, "poot6": Avond6.poot6, "niets": niets}

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Een leeg donker houten bord dat plat op de muur ligt; het spel tekent er de letters op. breed, hoog; rechts: aan een muur die naar linksonder kijkt; poot: zoveel
## voxels staat het van de grond op twee pootjes. gloed: 0 = donker, 0,4 = het geeft een beetje licht, 1 = zoals het er elke avond uitzag. Het hout zelf blijft
## donker: dan zie je de letters goed. buur: aan die kant (-1 links in beeld, 1 rechts) hangt nog een bord, en daar schijnt het niet overheen.
static func bord(p := {}):
	var v: Array = []
	var b: int = p.get("breed", 24)
	var h: int = p.get("hoog", 10)
	var poot: int = p.get("poot", 0)
	var gloed: float = p.get("gloed", 0.0)
	var buur: int = p.get("buur", 0)
	for x in b:
		for y in h:
			v.append({"x": x, "y": y + poot, "z": 0, "k": HOUT[6]})
			if x in [0, b - 1] or y in [0, h - 1]: v.append({"x": x, "y": y + poot, "z": 1, "k": HOUT[4].lerp(Palet.LICHT_D, minf(1.0, gloed * 1.1))})
	for x: int in ([1, b - 3] if poot > 0 else []): Vorm.bx(v, x, 0, 0, 2, poot, 1, HOUT[5])
	var rechts: bool = p.get("rechts", false)
	if not rechts: v = Vorm.draai(v)
	if gloed <= 0.0: return v
	var pl := Art.bak(v)
	const R := 12
	var img := Image.create_empty(pl.img.get_width() + R * 2, pl.img.get_height() + R * 2, false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var q := Vector2(x + pl.dx - R + 0.5, y + pl.dy - R + 0.5 + poot * 2.0)            # vanaf het voetpunt; terug naar een recht bord
			if rechts: q.x = -q.x
			var hoog := -(q.y + q.x * 0.5)
			var d := Vector2(maxf(0.0, maxf(q.x, -b * 2.0 - q.x)), maxf(0.0, maxf(-hoog, hoog - h * 2.0)))
			if q.x > 3.0 and buur > 0 or q.x < -b * 2.0 - 1.0 and buur < 0: continue
			var a := snappedf(0.62 * minf(1.0, gloed + 0.15) * (1.0 - d.length() / R) + (0.03 if (x + y) & 1 else -0.03), 0.11)
			if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(R, R))
	return Art.Plaat.new(img, pl.dx - R, pl.dy - R)

## Het luik van de bakker (huizen.gd). stand "zwaai0" en "zwaai1": het is open, en er zwaait iemand.
static func bakkerluik(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "0")
	if not stand.begins_with("zwaai"): return Huizen.bakkerluik(p)
	return Plat.vleugel(Huizen.bakkerluik({"stand": "open"}), Art.bak(Huizen._luifel(), false), stand == "zwaai1")

## Een bankje van blauwe latten, langs z; je zit met je gezicht naar het plein.
static func bankje(_p := {}) -> Array:
	var v: Array = []
	const L := 20
	var blauw := Huizen.BLAUW
	var wit: Array = Palet.WITHOUT
	for z: int in [2, L - 4]:
		Vorm.bx(v, 0, 0, z, 2, 6, 2, wit[2])
		Vorm.bx(v, 6, 0, z, 2, 6, 2, wit[1])
		Vorm.bx(v, 0, 6, z, 1, 9, 2, wit[1])
	for q: Array in [[6, 1], [6, 2], [6, 4], [6, 5], [6, 7], [6, 8], [9, 1], [10, 1], [13, 1], [14, 1]]:
		for z in L: v.append({"x": q[1], "y": q[0], "z": z, "k": blauw[1] if z % 10 != 4 else blauw[2]})
	for x: int in [3, 6]: for z in L: v.append({"x": x, "y": 6, "z": z, "k": blauw[3]})
	return v

## Een pot met rozen bij de bakker. Een ding dat "bloempol..." heet ritselt als je erop tikt (LOS in wereld.gd).
static func bloempol(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.6, 5, Palet.DAKPAN[2], 3.4)
	Vorm.cil(v, 0, 5, 0, 3.8, 2, Palet.DAKPAN[1])
	Vorm.loof(v, 0, 11, 0, 4.6, 5.0, 4.6, Huizen.GROEN, {"zaad": 3})
	for i in 14:
		var q := Vector3(Ruis.punt(i, 1, 3) - 0.3, Ruis.punt(i, 2, 3) - 0.2, Ruis.punt(i, 3, 3) - 0.3).normalized() * 5.0
		Vorm.bx(v, roundi(q.x), 11 + roundi(q.y), roundi(q.z), 1, 1, 1, Palet.ROZE[2 if i % 3 else 1])
	return v

## Een slanke cipres tussen de huizen.
static func cipres(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 0.8, 4, HOUT[4])
	Vorm.loof(v, 0, 14, 0, 2.7, 12.5, 2.7, [Palet.LOOF[2], Palet.LOOF[4], Palet.LOOF[5], Palet.LOOF[6]], {"zaad": p.get("zaad", 1), "ruw": 0.25})
	return v
