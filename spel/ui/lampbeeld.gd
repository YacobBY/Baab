# SPDX-License-Identifier: GPL-3.0-or-later
class_name LampBeeld
extends RefCounted
## Hoe het lampje van de wachter eruitziet (ui/lampvlak.gd): de ruitjes, de bundel, het rondje licht en het lampje in de tas. Kunstpixels; elk plaatje wordt een keer gemaakt.
##   LampBeeld.kleur(3)   de kleur van het vierde ruitje: het wiel is een regenboog, en het licht op de muur neemt die kleur aan
##   LampBeeld.ruit("baa", "aan", 1)      "aan", "uit" (het kind deed hem dicht) of "donker" (die letter kent het nog niet)
##   LampBeeld.klein(["saad"])            zoals het in de tas zit

const BRONS := {"rand": Color("4a2c1c"), "diep": Color("96602a"), "vol": Color("cf9440"), "licht": Color("f6cf7c"), "glans": Color("fff3c8")}
const RUIT := Vector2i(38, 42)

static var _kas := {}
static func _een_keer(sleutel: String, maak: Callable) -> ImageTexture:
	if not _kas.has(sleutel): _kas[sleutel] = ImageTexture.create_from_image(maak.call())
	return _kas[sleutel]
static func _leeg(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

static func kleur(nr: int, vol := 0.42) -> Color: return Color.from_hsv(fposmod(0.105 + nr / 28.0, 1.0), vol, 1.0)

## Zo breed is een ruitje op rij y: van buiten breder dan van binnen, want ze zitten in een wiel.
static func _half(y: int) -> float: return lerpf(17.6, 13.2, y / float(RUIT.y - 1))

static func ruit(letter: String, stand: String, nr: int) -> ImageTexture:
	return _een_keer("ruit %s %s" % [letter, stand], func() -> Image:
		var b := _leeg(RUIT.x, RUIT.y)
		var k := kleur(nr, 0.55)
		var glas: Dictionary = {"aan": {"rand": k.darkened(0.58), "vol": k, "licht": k.lerp(Color.WHITE, 0.55), "diep": k.darkened(0.2)},
			"uit": {"rand": k.darkened(0.78), "vol": k.darkened(0.62), "licht": k.darkened(0.5), "diep": k.darkened(0.7)},
			"donker": {"rand": Color("151329"), "vol": Color("26233f"), "licht": Color("38345a"), "diep": Color("1d1a33")}}[stand]
		for y in RUIT.y: for x in RUIT.x:
			var d := absf(x - (RUIT.x - 1) * 0.5)
			var half := _half(y) - (2.0 if y < 1 or y > RUIT.y - 2 else 1.0 if y < 2 or y > RUIT.y - 3 else 0.0)
			if d > half: continue
			var kant := d > half - 2.0 or y < 2 or y > RUIT.y - 3
			var streep := (x + y) % 19 < 3 and y < RUIT.y - 8      # een glimp op het glas
			b.set_pixel(x, y, glas["rand"] if kant else glas["licht"] if streep or y < 4 else glas["diep"] if y > RUIT.y - 7 else glas["vol"])
		if stand != "donker": letter_op(b, letter, Rect2(6, 7, RUIT.x - 12, RUIT.y - 15), k.darkened(0.78) if stand == "aan" else k.darkened(0.3))
		return b)

## Een letter in inkt op een beeld: klein, met streken van drie dik, en lichtjes die los blijven.
static func letter_op(b: Image, letter: String, in_: Rect2, kleur_: Color, dik := 3) -> void:
	var teken := letter + "_los"
	if not Schrijver.bron().has(teken): return
	var romp := Schrijver.romp(teken)
	var gaten := Schrijver.puntjes(teken)
	var k := Schrijver.kader(Array(romp) + ([gaten] if not gaten.is_empty() else []))
	var s := minf(0.3, minf((in_.size.x - dik) / maxf(k.size.x, 1.0), (in_.size.y - dik) / maxf(k.size.y, 1.0)))
	var stip := func(p: Vector2, d: int, erbij := 0) -> void:
		var q := Vector2i((in_.get_center() + (p - k.get_center()) * s - Vector2.ONE * (d - 1) * 0.5).round())
		b.fill_rect(Rect2i(q, Vector2i(d, d)), kleur_)
		if erbij > 0:
			b.fill_rect(Rect2i(q - Vector2i(1, 0), Vector2i(d + 2, d)), kleur_)
	for l in romp: for p in Schrijver.verdeel(l, maxi(2, ceili(Schrijver.lengte(l) * s * 1.5))): stip.call(p, dik)
	for g in gaten: stip.call(g, 3, 1)

## Het rondje licht op de muur, wit: het vlak geeft het zijn kleur. In vier trapjes, met een korrelige rand ertussen, zoals licht in dit spel overal valt.
static func rondje(r: int) -> ImageTexture:
	return _een_keer("rondje %d" % r, func() -> Image:
		var b := _leeg(r * 2, r * 2)
		for y in r * 2: for x in r * 2:
			var d := Vector2(x + 0.5 - r, y + 0.5 - r).length() / r
			var korrel := (0.022 if (x + y) % 2 else -0.022)
			d += korrel
			var a := 0.0 if d > 0.985 else 0.13 if d > 0.90 else 0.30 if d > 0.80 else 0.42 if d > 0.52 else 0.52
			if a > 0.0: b.set_pixel(x, y, Color(1, 1, 1, a))
		return b)

## De bundel van de lamp naar de muur: onder smal, boven breed. Hij is honderd hoog; het vlak rekt hem uit.
static func bundel() -> ImageTexture:
	return _een_keer("bundel", func() -> Image:
		var b := _leeg(120, 100)
		for y in 100: for x in 120:
			var half := lerpf(58.0, 13.0, y / 99.0)
			var d := absf(x - 59.5) / half
			if d > 1.0: continue
			b.set_pixel(x, y, Color(1, 1, 1, (0.20 if d < 0.55 else 0.13 if d < 0.85 or (x + y) % 2 else 0.05) * lerpf(0.55, 1.0, y / 99.0)))
		return b)

## Het huisje om de vlam, van voren: een koperen kap met een ruit, en een voet. Midden onder = (32, 66).
static func huisje(hoog := 66) -> ImageTexture:
	return _een_keer("huisje %d" % hoog, func() -> Image:
		var b := _leeg(64, hoog)
		var vul := func(y: int, half: int, k: Dictionary) -> void:
			for x in range(32 - half, 32 + half):
				var d := (x - 32 + half) / float(half * 2)
				b.set_pixel(x, y, k["rand"] if x < 33 - half or x > 30 + half else k["licht"] if d < 0.2 else k["diep"] if d > 0.74 else k["vol"])
		for y in hoog:
			if y < 5: vul.call(y, 9 + y, BRONS if y > 0 else {"rand": BRONS["rand"], "licht": BRONS["rand"], "diep": BRONS["rand"], "vol": BRONS["rand"]})
			elif y < 9: vul.call(y, 17, BRONS)
			elif y < 44:                                     # de ruit, met een warme gloed erachter
				for x in range(16, 48):
					var kant := x < 19 or x > 44
					var d := Vector2(x - 31.5, (y - 28) * 0.8).length()
					b.set_pixel(x, y, BRONS["rand"] if x == 16 or x == 47 else BRONS["vol"] if kant else Color("ffe9a6") if d < 8.0 else Color("ffc65e") if d < 12.5 else Color("e08a3c"))
			elif y < 49: vul.call(y, 19, BRONS)
			else: vul.call(y, 15 + (y - 49), BRONS)
		return b)

## Een vlammetje, vier beelden: hij wiegt.
static func vlam(nr: int) -> ImageTexture:
	return _een_keer("vlam %d" % nr, func() -> Image:
		var b := _leeg(15, 22)
		var zwaai: float = [0.0, 1.2, 0.0, -1.2][nr]
		for y in 22: for x in 15:
			var t := y / 21.0
			var m := 7.0 + zwaai * (1.0 - t) * 1.6
			var half := 6.6 * pow(t, 0.8) * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, t - 0.72) / 0.28, 2.0)))
			var d := absf(x - m) / maxf(half, 0.01)
			if d > 1.0: continue
			b.set_pixel(x, y, Color("fffdf0") if d < 0.5 and t > 0.45 else Color("ffe27a") if d < 0.78 or t > 0.5 else Color("ff9d3c"))
		return b)

## In de tas: een handlampje met een wieltje eromheen. Zoveel ruitjes branden er als er letters thuis zijn.
static func klein(aan: int) -> ImageTexture:
	return _een_keer("klein %d" % aan, func() -> Image:
		var b := _leeg(31, 31)
		for y in 31: for x in 31:
			var p := Vector2(x - 15, y - 15)
			var d := p.length()
			if d > 15.2: continue
			if d > 14.0 or d < 8.6 and d > 7.4: b.set_pixel(x, y, BRONS["rand"])
			elif d > 8.6:
				var nr := posmod(floori(-(p.angle() + PI / 2.0) / TAU * 28.0 + 0.5), 28)
				b.set_pixel(x, y, kleur(nr, 0.5) if nr < aan else Color("26233f"))
			else: b.set_pixel(x, y, Color("fffdf0") if d < 2.6 else Color("ffe27a") if d < 4.6 else BRONS["vol"])
		for q: Array in [[Rect2i(13, 0, 5, 2), "licht"], [Rect2i(13, 29, 5, 2), "diep"]]: b.fill_rect(q[0], BRONS[q[1]])
		return b)
