# SPDX-License-Identifier: GPL-3.0-or-later
class_name SpelBeeld
extends RefCounted
## Hoe de spelletjes van het beginscherm eruitzien (docs/BOUW.md, "De spelletjes op het beginscherm"): een letter in een kleur, een broodje, een vis, een kaartje, de zon en de maan van de tijd.
## Kunstpixels; elk plaatje wordt een keer gemaakt.
##   SpelBeeld.letter("baa_los", Vector2(40, 28), SpelBeeld.INKT)      een letter met een rand, zo groot als hij in dat vak past, met zijn lichtjes
##   SpelBeeld.vis("baa", 2, true)      SpelBeeld.broodje()      SpelBeeld.icoon("vissen")

const PX := PixelVak.PX
const INKT := {"rand": Color("fff6e0"), "vol": Color("4a2f63"), "stip": Color("ffc233"), "stip_rand": Color("7a4212")}      ## donker op licht
const GOUD := {"rand": Color("6b3d12"), "vol": Color("ffd35a"), "stip": Color("fff6cf"), "stip_rand": Color("6b3d12")}      ## licht op donker
const VISSEN := [["d95f4c", "f28a6b", "ffc09a"], ["2b8a92", "48b3b0", "9fe3d2"], ["c98a1f", "f0b73c", "ffe28a"], ["7c5bb0", "a083d3", "d8c3f2"], ["4c8a3f", "74b65a", "c2e59a"], ["c2547f", "e883a4", "ffc6d3"]]      ## rand, vol, licht
const VIS := Vector2i(86, 56)
const BROOD := Vector2i(40, 30)

static var _kas := {}
static func _een_keer(sleutel: String, maak: Callable) -> ImageTexture:
	if not _kas.has(sleutel): _kas[sleutel] = ImageTexture.create_from_image(maak.call())
	return _kas[sleutel]
## Hetzelfde voor een plaatje dat even mag wachten: hoogstens een nieuw plaatje per beeld, anders staat een trage telefoon een tel stil. null = het komt zo.
static var _laatst := -1
static func _om_de_beurt(sleutel: String, maak: Callable) -> ImageTexture:
	if not _kas.has(sleutel):
		if Engine.get_process_frames() == _laatst: return null
		_laatst = Engine.get_process_frames()
	return _een_keer(sleutel, maak)
static func _leeg(m: Vector2i) -> Image: return Image.create_empty(m.x, m.y, false, Image.FORMAT_RGBA8)

static func _stip(p: Image, q: Vector2, r: int, kleur: Color) -> void:
	var m := Vector2i(q.floor())
	for y in range(-r, r + 1):
		var half := int(sqrt((r + 0.35) * (r + 0.35) - y * y))
		p.fill_rect(Rect2i(m.x - half, m.y + y, 2 * half + 1, 1), kleur)

## Drukt een letter in dit vak. `dik`: halve dikte van zijn lijn. Klein getekend zijn de lichtjes het belangrijkst: ze blijven los van de letter, en van elkaar.
## Heeft de verf een "lijn", dan ligt daar de schrijflijn onder: Daal staat erop en Raa zakt erdoorheen, en meer verschil is er tussen die twee niet (de eigenaar, 31 december 2026).
const BASIS := -12.0                   ## daar loopt de streek van een letter die op de lijn staat (letters.json: Alif 6, Baa 9, Daal 14, met de y omgekeerd)
static func druk(p: Image, teken: String, vak: Rect2, verf: Dictionary, dik := 1, lichtjes := true) -> void:
	var romp := Schrijver.romp(teken)
	var gaten := Schrijver.puntjes(teken) if lichtjes else PackedVector2Array()
	var ruim := vak.grow(-dik - 2.0)
	var lijn := verf.has("lijn")
	var k := _met_lijn(Schrijver.kader(romp + ([gaten] if not gaten.is_empty() else [])), lijn)
	var keer := minf(minf(ruim.size.x / maxf(k.size.x, 1.0), ruim.size.y / maxf(k.size.y, 1.0)), 0.36)
	var op := -1.0 if not gaten.is_empty() and Schrijver.staat_boven(teken, gaten[0], romp) else 1.0
	if gaten.size() > 1:
		var m := Schrijver.kader([gaten]).get_center()
		var wijd := maxf(1.0, (2.0 * dik + 5.0) / keer / gaten[0].distance_to(gaten[1]))
		for i in gaten.size(): gaten[i] = m + (gaten[i] - m) * wijd
	for poging in 14:
		if Array(gaten).all(func(g: Vector2) -> bool: return romp.all(func(l: PackedVector2Array) -> bool: return g.distance_to(TekenLicht.dichtst(g, l)) >= (2.0 * dik + 4.0) / keer)): break
		for i in gaten.size(): gaten[i].y += op / keer
	k = _met_lijn(Schrijver.kader(romp + ([gaten] if not gaten.is_empty() else [])), lijn)
	keer = minf(keer, minf(ruim.size.x / maxf(k.size.x, 1.0), ruim.size.y / maxf(k.size.y, 1.0)))
	var naar := Transform2D(0.0, Vector2(keer, keer), 0.0, vak.get_center() - k.get_center() * keer)
	if lijn:
		var y := clampi(roundi((naar * Vector2(0, BASIS)).y) + dik + 1, int(vak.position.y) + 1, int(vak.end.y) - 2)
		var half := maxf(k.size.x * keer * 0.5 + 5.0, vak.size.x * 0.3)
		var van := maxi(int(vak.position.x) + 1, roundi(vak.get_center().x - half))
		p.fill_rect(Rect2i(van, y, mini(int(vak.end.x) - 1, roundi(vak.get_center().x + half)) - van, 1), verf["lijn"])
	for laag: Array in [[dik + 1, verf["rand"]], [dik, verf["vol"]]]:
		for l: PackedVector2Array in romp: for q in Schrijver.verdeel(naar * l, maxi(2, ceili(Schrijver.lengte(naar * l)))): _stip(p, q, laag[0], laag[1])
	for laag: Array in [[dik + 2, verf["stip_rand"]], [dik + 1, verf["stip"]]]: for q in naar * gaten: _stip(p, q, laag[0], laag[1])

## De lijn telt mee in wat er moet passen: een letter die erop staat schuift er niet overheen, en ook niet tegen de rand.
static func _met_lijn(k: Rect2, lijn: bool) -> Rect2: return k.expand(Vector2(k.get_center().x, BASIS + 8.0)) if lijn else k

static func letter(teken: String, maat: Vector2, verf := INKT, dik := 1, lichtjes := true) -> ImageTexture:
	return _een_keer("letter %s %s %s %d %s %s" % [teken, maat, verf["vol"], dik, lichtjes, verf.get("lijn", "")], func() -> Image:
		var p := _leeg(Vector2i(maat))
		druk(p, teken, Rect2(Vector2.ZERO, maat), verf, dik, lichtjes)
		return p)

static func _bol(p: Image, m: Vector2, rx: float, ry: float, kleur: Color) -> void:
	for y in range(-int(ry), int(ry) + 1):
		var b := int(rx * sqrt(maxf(0.0, 1.0 - y * y / ((ry + 0.4) * (ry + 0.4)))))
		p.fill_rect(Rect2i(roundi(m.x) - b, roundi(m.y) + y, b * 2 + 1, 1), kleur)

## Een vis met een letter op zijn buik ("baa", of "baa_begin": smal, zoals vooraan in een woord). `rechts`: zo zwemt hij. De letter staat altijd gewoon, ook als de vis zich omdraait.
static func vis(wie: String, kleur: int, rechts := false) -> ImageTexture:
	return _een_keer("vis %s %d %s" % [wie, kleur, rechts], func() -> Image:
		var k: Array = VISSEN[kleur % VISSEN.size()].map(func(s: String) -> Color: return Color(s))
		var p := _leeg(VIS)
		var m := Vector2(37, 29)
		for laag: Array in [[1.0, k[0].darkened(0.35)], [0.0, k[1]]]:      # zijn staart en zijn vinnen, met een rand
			var r: float = laag[0]
			for x in range(0, 21):
				var h := 5.0 + absf(x - 4.0) * 0.72
				p.fill_rect(Rect2i(63 + x - int(r), int(m.y - h - r), 1 + 2 * int(r), int(h * 2.0 + r * 2.0)), laag[1])
			_bol(p, m + Vector2(2, -21), 14.0 + r, 7.0 + r, laag[1])
			_bol(p, m + Vector2(8, 21), 8.0 + r, 5.0 + r, laag[1])
		for x in range(66, 83, 4): p.fill_rect(Rect2i(x, int(m.y) - 5 - (x - 66) / 2, 1, 11 + (x - 66)), k[0])
		_bol(p, m, 34.0, 23.0, k[0].darkened(0.35))
		_bol(p, m, 33.0, 22.0, k[0])
		_bol(p, m + Vector2(0, -1), 32.0, 20.0, k[1])
		_bol(p, m + Vector2(-2, -12), 17.0, 5.0, k[1].lerp(k[2], 0.55))
		_bol(p, m + Vector2(8, 1), 23.0, 16.0, k[2].lerp(Color("fffaf0"), 0.7))      # een lichte buik: daar staat zijn letter
		_bol(p, Vector2(14, 22), 5.0, 5.0, k[0].darkened(0.35))
		_bol(p, Vector2(14, 22), 4.0, 4.0, Color("fffdf6"))
		_bol(p, Vector2(13, 22), 2.0, 2.0, Color("3d2a38"))
		p.set_pixel(12, 21, Color.WHITE)
		for q: Vector2i in [Vector2i(7, 34), Vector2i(8, 35), Vector2i(9, 36), Vector2i(10, 36), Vector2i(11, 35)]: p.set_pixelv(q, k[0].darkened(0.45))
		if rechts: p.flip_x()
		druk(p, wie if "_begin" in wie else wie + "_los", Rect2((22.0 if not rechts else VIS.x - 22.0 - 47.0), 12, 47, 36), {"rand": Color("fffaf0"), "vol": Color("4a2f63"), "stip": Color("ff9d2e"), "stip_rand": Color("4a2f63"), "lijn": Color("a994b8")}, 1)
		return p)

## Een klein bruin broodje met een Baa erin.
static func broodje(teken := "baa_los") -> ImageTexture:
	return _een_keer("broodje " + teken, func() -> Image:
		var p := _leeg(BROOD)
		var m := Vector2(BROOD) * 0.5
		_bol(p, m, 18.5, 13.5, Color("5f3115"))
		_bol(p, m, 17.0, 12.2, Color("b3642c"))
		_bol(p, m + Vector2(0, -1), 16.5, 11.0, Color("dc954a"))
		_bol(p, m + Vector2(-3, -6), 10.0, 4.0, Color("f3bd78"))
		druk(p, teken, Rect2(7, 5, 26, 20), {"rand": Color("7d4119"), "vol": Color("fff0c4"), "stip": Color("ffd55e"), "stip_rand": Color("7d4119")}, 0)
		return p)

## Een handje dat wijst: de vingertop zit linksboven.
static func hand() -> ImageTexture:
	return _een_keer("hand", func() -> Image:
		var p := _leeg(Vector2i(19, 24))
		var vorm := ["....##............", "...#oo#...........", "...#oo#...........", "...#oo#...........", "...#oo###.........", "...#oo#oo###......", "...#oo#oo#oo##....", "...#oo#oo#oo#o#...", ".###oo#oo#oo#oo#..", "#oo#oooooooooooo#.", "#ooooooooooooooo#.", ".#oooooooooooooo#.", ".#oooooooooooooo#.", "..#ooooooooooooo#.", "..#oooooooooooo#..", "...#ooooooooooo#..", "...#oooooooooo#...", "....#ooooooooo#...", "....###########...", "....#ddddddddd#...", "....#ddddddddd#...", "....###########..."]
		for y in vorm.size(): for x in (vorm[y] as String).length():
			var t: String = vorm[y][x]
			if t != ".": p.set_pixel(x, y + 1, Color("4b3f52") if t == "#" else Color("7c5bb0") if t == "d" else Color("fffaf0"))
		return p)

static func ster(r := 6, aan := true) -> ImageTexture:
	return _een_keer("ster %d %s" % [r, aan], func() -> Image:
		var p := _leeg(Vector2i(2 * r + 5, 2 * r + 5))
		var m := Vector2(r + 2, r + 2) + Vector2(0.5, 0.5)
		for laag: Array in [[r + 1.6, Color("8a5a1c") if aan else Color("6b5876")], [float(r), Color("ffd35a") if aan else Color("cfc4dc")]]:
			var hoeken := PackedVector2Array()
			for i in 10: hoeken.append(m + Vector2.from_angle(-PI * 0.5 + i * PI / 5.0) * (laag[0] if i % 2 == 0 else laag[0] * 0.5))
			for y in p.get_height(): for x in p.get_width(): if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), hoeken): p.set_pixel(x, y, laag[1])
		if aan: p.fill_rect(Rect2i(r, r - 1, 2, 2), Color("fff6cf"))
		return p)

static func zon() -> ImageTexture:
	return _een_keer("zon", func() -> Image:
		var p := _leeg(Vector2i(23, 23))
		for i in 8:
			var a := i * TAU / 8.0
			for d in [8, 9, 10]: _stip(p, Vector2(11.5, 11.5) + Vector2.from_angle(a) * d, 0 if d > 9 else 1, Color("f29a3a"))
		_bol(p, Vector2(11, 11), 7.0, 7.0, Color("c8701f"))
		_bol(p, Vector2(11, 11), 6.0, 6.0, Color("ffc94a"))
		_bol(p, Vector2(10, 9), 3.0, 2.0, Color("fff0b0"))
		return p)

static func maan() -> ImageTexture:
	return _een_keer("maan", func() -> Image:
		var p := _leeg(Vector2i(17, 17))
		for y in 17: for x in 17:
			var q := Vector2(x + 0.5, y + 0.5)
			if q.distance_to(Vector2(8.5, 8.5)) < 7.6 and q.distance_to(Vector2(12.0, 6.5)) > 6.0: p.set_pixel(x, y, Color("fff3b0") if q.distance_to(Vector2(8.5, 8.5)) < 6.6 else Color("c9a93c"))
		return p)

## Een kaartje van Zoek de twee: met een letter ("baa_los", of "baa_begin": zoals hij vooraan in een woord staat), of omgekeerd (""), dan met een ster op de rug.
static func kaartje(wie: String, m: Vector2i, gevonden := false) -> ImageTexture:
	return _om_de_beurt("kaartje %s %s %s" % [wie, m, gevonden], func() -> Image: return _kaart(wie, m, gevonden))
static func _kaart(wie: String, m: Vector2i, gevonden: bool) -> Image:
	var p := _leeg(m)
	var rug := wie == ""
	var om := Color("2f3b66") if rug else Color("8a5a1c") if gevonden else Color("6b5876")
	var vol := Color("4d6cb3") if rug else Color("ffe9a8") if gevonden else Color("fffaf0")
	for q: Array in [[0, om], [2, vol]]:
		var d: int = q[0]
		p.fill_rect(Rect2i(d + 2, d, m.x - 2 * d - 4, m.y - 2 * d), q[1])
		p.fill_rect(Rect2i(d, d + 2, m.x - 2 * d, m.y - 2 * d - 4), q[1])
	p.fill_rect(Rect2i(3, m.y - 5, m.x - 6, 2), vol.darkened(0.14))
	if rug:
		var licht := Color("7f9fdc")
		var ruit := licht.lerp(vol, 0.45)
		for y in range(6, m.y - 8): for schuin: int in [posmod(-y, 10), posmod(y, 10)]: for x in range(schuin, m.x - 6, 10): if x >= 6: p.set_pixel(x, y, ruit)
		var s := ster(clampi(m.x / 7, 5, 11)).get_image()
		p.blend_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), (m - s.get_size()) / 2)
	else: druk(p, wie, Rect2(Vector2(4, 4), Vector2(m) - Vector2(8, 10)), {"rand": Color(vol, 1.0), "vol": Color("4a2f63"), "stip": Color("f08a1c"), "stip_rand": Color("4a2f63"), "lijn": vol.lerp(Color("4a2f63"), 0.3)}, 2 if mini(m.x, m.y) > 44 else 1)
	return p

## Het plaatje van een spelletje op zijn kaart. 76 bij 60 kunstpixels.
const ICOON := Vector2i(76, 60)
static func icoon(naam: String) -> ImageTexture:
	return _om_de_beurt("icoon " + naam, func() -> Image:
		var p := _leeg(ICOON)
		match naam:
			"een_of_de":                                             # twee bordjes: op het ene de twee krullen, op het andere Alif en Laam
				_vak(p, Color("b98a5a"), Color("efd9b4"))
				for q: Array in [[8, "8a5a33"], [40, "7a4a3a"]]:
					p.fill_rect(Rect2i(q[0], 14, 28, 34), Color(q[1]).darkened(0.4))
					p.fill_rect(Rect2i(q[0] + 2, 16, 24, 30), Color(q[1]))
				for x: int in [13, 21]: _stip(p, Vector2(x + 3, 26), 3, Color("ffd35a"))
				p.fill_rect(Rect2i(12, 36, 20, 3), Color("ffd35a"))
				p.fill_rect(Rect2i(60, 20, 3, 22), Color("ffd35a"))
				p.fill_rect(Rect2i(50, 20, 3, 22), Color("ffd35a"))
				p.fill_rect(Rect2i(45, 39, 8, 3), Color("ffd35a"))
			"zon_maan":                                              # links de zon, rechts de maan
				p.fill_rect(Rect2i(4, 4, 34, 52), Color("f6d79a"))
				p.fill_rect(Rect2i(38, 4, 34, 52), Color("3b3a6e"))
				_bol(p, Vector2(21, 30), 11.0, 11.0, Color("e0891c"))
				_bol(p, Vector2(21, 30), 9.0, 9.0, Color("ffd35a"))
				_bol(p, Vector2(55, 30), 10.0, 10.0, Color("f4f1dc"))
				_bol(p, Vector2(59, 28), 9.0, 9.0, Color("3b3a6e"))
			"groot_klein":                                           # een grote deur en een kleine
				_vak(p, Color("2a2340"), Color("3a2f5c"))
				for q: Array in [[12, 12, 26, 40], [48, 34, 12, 18]]:
					p.fill_rect(Rect2i(q[0], q[1], q[2], q[3]), Color("fff0b0"))
					p.fill_rect(Rect2i(q[0] + 2, q[1] + 2, q[2] - 4, q[3] - 2), Color("3a2f5c"))
					p.fill_rect(Rect2i(q[0] + q[2] - 6, q[1] + q[3] / 2, 2, 2), Color("fff0b0"))
			"waar_is_rana", "lees_waar", "spring_rana":              # een kist van licht op een donker bordje, en een kopje: erop (met een vraag: drie plekken), eronder een bord, of met een sprong
				_vak(p, Color("2a2340"), Color("4a4468"))
				var licht := Color("fff0b0")
				var kist := Rect2i(24, 30, 28, 18) if naam != "lees_waar" else Rect2i(8, 12, 24, 16)
				p.fill_rect(kist, licht)
				p.fill_rect(kist.grow(-2), Color("2f2a4c"))
				p.fill_rect(Rect2i(kist.position.x, kist.position.y + 4, kist.size.x, 2), licht)
				var kop := Vector2(kist.position.x + kist.size.x * 0.5, kist.position.y - 6.0)
				if naam == "waar_is_rana": for q: Vector2 in [Vector2(12, 40), Vector2(64, 24)]: _stip(p, q, 4, Color(licht, 0.45))
				if naam == "spring_rana":
					for k in 7: _stip(p, Vector2(10.0 + k * 4.6, 44.0 - 30.0 * sin(k / 6.0 * PI * 0.62)), 1, licht)
					_stip(p, Vector2(10, 46), 4, Color(licht, 0.45))
				_stip(p, kop, 5, Color("f08a1c"))
				_stip(p, kop, 3, Color("ffd35a"))
				if naam == "lees_waar":                                  # het bord dat het zegt
					p.fill_rect(Rect2i(38, 30, 32, 20), Color("4a2f1c"))
					p.fill_rect(Rect2i(40, 32, 28, 16), Color("8a5a33"))
					p.fill_rect(Rect2i(44, 38, 9, 3), Color("ffd35a"))
					p.fill_rect(Rect2i(56, 36, 8, 3), Color("ffd35a"))
					p.fill_rect(Rect2i(58, 41, 3, 3), Color("ffd35a"))
			"hij_of_zij", "wat_deed", "doe_bord":                    # een deur van licht die openstaat, met iemand ernaast (twee: hij of zij), of met een bord erbij
				_vak(p, Color("2a2340"), Color("4a4468"))
				var licht := Color("fff0b0")
				var x0 := 10 if naam == "doe_bord" else 22
				p.fill_rect(Rect2i(x0, 12, 22, 38), licht)
				p.fill_rect(Rect2i(x0 + 2, 14, 18, 36), Color("c9a455"))      # erachter brandt licht
				p.fill_rect(Rect2i(x0, 12, 8, 42), licht)                      # de deur zelf, open
				p.fill_rect(Rect2i(x0 + 2, 14, 4, 38), Color("2f2a4c"))
				if naam == "doe_bord":
					p.fill_rect(Rect2i(38, 28, 32, 20), Color("4a2f1c"))
					p.fill_rect(Rect2i(40, 30, 28, 16), Color("8a5a33"))
					p.fill_rect(Rect2i(44, 36, 9, 3), Color("ffd35a"))
					p.fill_rect(Rect2i(56, 34, 8, 3), Color("ffd35a"))
				else:
					_stip(p, Vector2(54, 40), 6, Color("f08a1c"))
					_stip(p, Vector2(54, 40), 4, Color("ffd35a"))
				if naam == "hij_of_zij":                                 # zij, met een strik
					_stip(p, Vector2(12, 40), 6, Color("f08a1c"))
					_stip(p, Vector2(12, 40), 4, Color("ffd35a"))
					p.fill_rect(Rect2i(6, 31, 4, 4), Color("e2564a"))
					p.fill_rect(Rect2i(14, 31, 4, 4), Color("e2564a"))
				if naam == "wat_deed":                                   # het doe-woord erboven
					p.fill_rect(Rect2i(44, 10, 24, 14), Color("4a2f1c"))
					p.fill_rect(Rect2i(46, 12, 20, 10), Color("8a5a33"))
					p.fill_rect(Rect2i(49, 16, 14, 3), Color("ffd35a"))
			"familie", "wie_wat_waar", "welk_woord":                 # drie lichtjes op een rij: de drie letters. Eronder nog drie (dezelfde familie), of wie-wat-waar, of een bord
				_vak(p, Color("6f4a2b"), Color("b98a5a"))
				var goud := Color("ffd35a")
				for k in 3:
					_stip(p, Vector2(20 + k * 18, 18), 6, Color("4a2f1c"))
					_stip(p, Vector2(20 + k * 18, 18), 4, goud)
				if naam == "familie":
					p.fill_rect(Rect2i(12, 34, 52, 16), Color("4a2f1c"))
					p.fill_rect(Rect2i(14, 36, 48, 12), Color("8a5a33"))
					for x: int in [20, 34, 52]: _stip(p, Vector2(x, 42), 3, goud)
					p.fill_rect(Rect2i(42, 40, 5, 3), Color("d9b98a"))
				elif naam == "wie_wat_waar":
					_stip(p, Vector2(18, 44), 6, Color("f08a1c"))            # wie
					_stip(p, Vector2(18, 44), 4, goud)
					p.fill_rect(Rect2i(31, 38, 14, 12), goud)                # wat: een pakje
					p.fill_rect(Rect2i(37, 38, 2, 12), Color("e2564a"))
					p.fill_rect(Rect2i(52, 42, 14, 9), goud)                 # waar: een huis
					for k in 8: p.fill_rect(Rect2i(51 + k, 41 - mini(k, 15 - k), 16 - 2 * k, 1), goud)
				else:
					p.fill_rect(Rect2i(12, 34, 52, 16), Color("4a2f1c"))
					p.fill_rect(Rect2i(14, 36, 48, 12), Color("8a5a33"))
					p.fill_rect(Rect2i(20, 41, 12, 3), goud)
					p.fill_rect(Rect2i(36, 39, 8, 3), goud)
					p.fill_rect(Rect2i(48, 41, 10, 3), goud)
			"wie_deed", "zin_plaatje", "plaatje_zin":                # een blad met regels: drie koppen eronder (wie), een plaatje ernaast, of een regel die oplicht
				_vak(p, Color("2a2340"), Color("4a4468"))
				var goud := Color("ffd35a")
				var rijen := 2 if naam == "wie_deed" else 3
				for k in rijen:
					var x0 := 10 if naam != "zin_plaatje" else 36
					var aan := naam == "plaatje_zin" and k == 1
					if aan: p.fill_rect(Rect2i(x0 - 2, 10 + k * 14, 58, 10), Color(1.0, 0.9, 0.5, 0.25))
					for q: Array in [[0, 14], [18, 10], [32, 22]]: p.fill_rect(Rect2i(x0 + q[0], 13 + k * 14, mini(q[1], 66 - x0 - q[0]), 3), goud if aan or naam != "plaatje_zin" else Color(goud, 0.45))
				if naam == "wie_deed":
					for k in 3:
						_stip(p, Vector2(18 + k * 20, 46), 6, Color("f08a1c"))
						_stip(p, Vector2(18 + k * 20, 46), 4, goud)
				elif naam == "zin_plaatje":
					p.fill_rect(Rect2i(8, 14, 20, 34), Color("fff0b0"))
					p.fill_rect(Rect2i(10, 16, 16, 32), Color("c9a455"))
					p.fill_rect(Rect2i(8, 14, 7, 38), Color("fff0b0"))
			"bakkerij":                                              # een brood in de gloed van de oven
				p.fill_rect(Rect2i(4, 2, 68, 56), Color("5a2b2b"))
				p.fill_rect(Rect2i(6, 4, 64, 52), Color("b0604f"))
				for y in range(4, 56, 8): for x in range(6 + (y / 8 % 2) * 6, 70, 12): p.fill_rect(Rect2i(x, y, 1, 8), Color("8f4a40"))
				for y in range(4, 56, 8): p.fill_rect(Rect2i(6, y, 64, 1), Color("8f4a40"))
				_bol(p, Vector2(38, 34), 29.0, 21.0, Color("3a1518"))
				p.fill_rect(Rect2i(9, 34, 59, 22), Color("3a1518"))
				for i in 9: _bol(p, Vector2(14 + i * 6, 52), 4.0, 5.0 + (i * 7 % 5), Color("f79a3a") if i % 2 == 0 else Color("e2552d"))
				var b := broodje().get_image()
				p.blend_rect(b, Rect2i(Vector2i.ZERO, BROOD), Vector2i(18, 20))
			"vissen":
				_vak(p, Color("1f5f86"), Color("3f9cc0"))
				for y: int in [12, 28, 46]: for x in range(4, 70, 14): p.fill_rect(Rect2i(x + y % 9, y, 7, 1), Color("7cc6dc"))
				var v := vis("baa", 0).get_image()
				v.resize(65, 42, Image.INTERPOLATE_NEAREST)
				v = _leeg(VIS)
				v.blit_rect(vis("baa", 0).get_image(), Rect2i(Vector2i.ZERO, VIS), Vector2i.ZERO)
				p.blend_rect(v, Rect2i(0, 0, 72, 56), Vector2i(4, 2))
			"lampjes":                                               # een huis in de nacht, met een letter in het raam
				_vak(p, Color("171b40"), Color("2f3a78"))
				for q: Vector2i in [Vector2i(10, 9), Vector2i(66, 14), Vector2i(60, 6), Vector2i(12, 24)]: p.set_pixelv(q, Color("fff3b0"))
				p.fill_rect(Rect2i(18, 18, 40, 38), Color("23203f"))
				for i in 10: p.fill_rect(Rect2i(16 + i * 2, 18 - i, 44 - i * 4, 1), Color("6b3b4a"))
				_bol(p, Vector2(38, 36), 20.0, 17.0, Color("6a5a4a"))
				p.fill_rect(Rect2i(20, 20, 36, 34), Color("ffd98a"))
				p.fill_rect(Rect2i(22, 22, 32, 30), Color("fff0b8"))
				druk(p, "noen_los", Rect2(22, 22, 32, 30), {"rand": Color("fff0b8"), "vol": Color("6b3d12"), "stip": Color("f08a1c"), "stip_rand": Color("6b3d12")}, 1)
			"memory":
				_vak(p, Color("35618a"), Color("8fc4c9"))
				for q: Array in [["", 8], ["raa", 26], ["raa", 44]].slice(1): pass
				for q: Array in [["raa_los", 7, 12], ["raa_los", 39, 8]]:
					var k := _kaart(q[0], Vector2i(30, 40), false)
					p.blend_rect(k, Rect2i(0, 0, 30, 40), Vector2i(q[1], q[2]))
			"roepen":                                                # een zeilbootje in het licht van de vuurtoren
				_vak(p, Color("1d3a6b"), Color("3a3a7c"))
				p.fill_rect(Rect2i(0, 40, 76, 18), Color("1d3a6b"))
				for y in range(8, 52):                           # de straal
					var b := int((y - 4) * 0.5)
					for x in range(maxi(1, 12 + y - b), mini(75, 12 + y + b)): p.set_pixel(x, y, p.get_pixel(x, y).lerp(Color("ffe9a0"), 0.35))
				for i in 5: p.fill_rect(Rect2i(5 + i / 2, 48 - i * 8, 11 - i, 8), Color("d9665a") if i % 2 == 0 else Color("fff3e4"))
				_bol(p, Vector2(11, 12), 5.0, 4.0, Color("ffe9a0"))
				p.fill_rect(Rect2i(7, 6, 9, 3), Color("b0483f"))
				var z: Image = load("res://spelletjes/roepen.gd").zeilboot("raa").get_image().duplicate()
				z.resize(46, 52, Image.INTERPOLATE_BILINEAR)
				p.blend_rect(z, Rect2i(0, 0, 46, 52), Vector2i(26, 4))
				for x in range(3, 72, 9): p.fill_rect(Rect2i(x, 55, 6, 1), Color("7cc6dc"))
			"borden":                                                # een bord met een half woord, en een vinger die schrijft
				_vak(p, Color("d9a27a"), Color("f0cda4"))
				for i in 10: p.fill_rect(Rect2i(i * 8, 0, 8, 6), Color("2f8f8f") if i % 2 == 0 else Color("fff3dc"))
				p.fill_rect(Rect2i(6, 11, 64, 36), Color("4d3428"))
				p.fill_rect(Rect2i(7, 12, 62, 34), Color("8a5a35"))
				p.fill_rect(Rect2i(10, 15, 56, 28), Color("a8713f"))
				var bw := Schrift.woord("baab")
				var bt := bw.teken(bw.past(Vector2(48, 24)), ["goud", "gat", "gat"])
				p.blend_rect(bt, Rect2i(Vector2i.ZERO, bt.get_size()), Vector2i(38, 29) - bt.get_size() / 2)
				var hd := hand().get_image()
				p.blend_rect(hd, Rect2i(Vector2i.ZERO, hd.get_size()), Vector2i(36, 34))
			"race":                                                  # een vlag met blokjes, en sterren die voorbij vliegen
				_vak(p, Color("c2553f"), Color("f0b25a"))
				for q: Array in [[4, 14, 16], [2, 30, 12], [6, 46, 18]]: p.fill_rect(Rect2i(q[0], q[1], q[2], 2), Color("ffe9a8"))
				p.fill_rect(Rect2i(25, 6, 3, 50), Color("5f3d22"))
				p.fill_rect(Rect2i(26, 6, 1, 50), Color("a8713f"))
				for y in 5: for x in 7:
					var golf := roundi(2.0 * sin(x * 0.9))
					p.fill_rect(Rect2i(28 + x * 6, 8 + y * 6 + golf, 6, 6), Color("3a2f45") if (x + y) % 2 == 0 else Color("fffaf0"))
				var st := ster(6).get_image()
				for q: Vector2i in [Vector2i(4, 2), Vector2i(8, 34)]: p.blend_rect(st, Rect2i(Vector2i.ZERO, st.get_size()), q)
			"post":                                                  # een huis met een woord erop, en een pakje
				_vak(p, Color("cbb59a"), Color("a8daee"))
				for i in 9: p.fill_rect(Rect2i(26 - i * 2, 6 + i * 2, 26 + i * 4, 2), Color("a34f45") if i % 2 == 0 else Color("b05c50"))
				p.fill_rect(Rect2i(11, 24, 56, 34), Color("8a5a4a"))
				p.fill_rect(Rect2i(12, 24, 54, 33), Color("e0a583"))
				p.fill_rect(Rect2i(15, 25, 48, 20), Color("4d3428"))
				p.fill_rect(Rect2i(16, 26, 46, 18), Color("a8713f"))
				var pw := Schrift.woord("baab")
				var pt := pw.beeld(pw.past(Vector2(38, 15)), "goud").get_image()
				p.blend_rect(pt, Rect2i(Vector2i.ZERO, pt.get_size()), Vector2i(39, 35) - pt.get_size() / 2)
				p.fill_rect(Rect2i(32, 47, 13, 11), Color("2f7f8a"))
				p.fill_rect(Rect2i(35, 52, 7, 2), Color("ffd35a"))
				p.fill_rect(Rect2i(50, 42, 22, 16), Color("5f3d22"))
				p.fill_rect(Rect2i(51, 43, 20, 14), Color("d9ad74"))
				p.fill_rect(Rect2i(59, 43, 4, 14), Color("d9665a"))
				p.fill_rect(Rect2i(51, 49, 20, 3), Color("d9665a"))
			"boot":                                                  # een bootje met een bord erop
				_vak(p, Color("3f9fba"), Color("c6e8ee"))
				p.fill_rect(Rect2i(0, 40, 76, 18), Color("3f9fba"))
				p.fill_rect(Rect2i(1, 58, 74, 1), Color("3f9fba"))
				for q: int in [18, 55]: p.fill_rect(Rect2i(q, 28, 3, 12), Color("6b4227"))
				p.fill_rect(Rect2i(10, 5, 56, 27), Color("4d3428"))
				p.fill_rect(Rect2i(11, 6, 54, 25), Color("8a5a35"))
				p.fill_rect(Rect2i(14, 9, 48, 19), Color("a8713f"))
				var w := Schrift.woord("baab")
				var tex := w.beeld(w.past(Vector2(42, 17)), "goud").get_image()
				p.blend_rect(tex, Rect2i(Vector2i.ZERO, tex.get_size()), Vector2i(38, 18) - tex.get_size() / 2)
				for y in 15:
					var in_ := int(pow(y / 15.0, 1.8) * 11.0)
					p.fill_rect(Rect2i(5 + in_, 36 + y, 66 - 2 * in_, 1), Color("f4dcae") if y < 2 else Color("c2553f") if y < 8 else Color("8a3634"))
				for x in range(2, 72, 9): p.fill_rect(Rect2i(x, 48, 6, 1), Color("bfe9ea"))
				p.fill_rect(Rect2i(0, 49, 76, 9), Color("338aad"))
				p.fill_rect(Rect2i(1, 58, 74, 1), Color("338aad"))
				p.fill_rect(Rect2i(2, 59, 72, 1), Color("338aad"))
			"mijnletters":                                           # een letter die slaapt, en een die wakker is
				_vak(p, Color("6d5a9c"), Color("1d2050"))
				for q: Vector2i in [Vector2i(9, 9), Vector2i(66, 8), Vector2i(40, 6), Vector2i(58, 20), Vector2i(12, 26)]: p.set_pixelv(q, Color("fff3b0"))
				for q: Array in [[20, 47, 15], [55, 47, 15]]:
					_bol(p, Vector2(q[0], q[1]), q[2], 4.0, Color("8f86c4"))
					_bol(p, Vector2(q[0], q[1] - 3), q[2] - 5.0, 3.0, Color("a79fd6"))
				druk(p, "noen_los", Rect2(4, 16, 32, 28), {"rand": Color("4b4378"), "vol": Color("b9b2dc"), "stip": Color("d8d2ee"), "stip_rand": Color("4b4378")}, 1)
				druk(p, "baa_los", Rect2(38, 22, 34, 24), GOUD, 1)
				for q: Array in [[Vector2i(66, 24), 3], [Vector2i(59, 24), 3]]:
					_stip(p, q[0], q[1], Color("3d2a38"))
					_stip(p, q[0], 2, Color("fffdf6"))
					_stip(p, q[0], 1, Color("3d2a38"))
				for q: Array in [[30, 14, 2], [36, 7, 1]]:
					for d: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(2, 1), Vector2i(1, 2), Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 3)]: p.fill_rect(Rect2i(Vector2i(q[0], q[1]) + d * q[2], Vector2i(q[2], q[2])), Color("fffdf6"))
			"deurtjes":                                              # een deurtje dat open staat, met een kat erachter, en een dat nog dicht is
				_vak(p, Color("dba878"), Color("f0cda4"))
				for q: int in [6, 41]:
					p.fill_rect(Rect2i(q - 2, 7, 33, 46), Color("4b3f52"))
					p.fill_rect(Rect2i(q - 1, 8, 31, 44), Color("cdbcc6"))
				p.fill_rect(Rect2i(8, 11, 25, 38), Color("ffd98a"))
				var kop := Spelerplaatje.plaat("kat")
				if kop != null:
					var k := kop.atlas.get_image()
					if k.is_compressed(): k.decompress()
					k = k.get_region(Rect2i(kop.region))
					k.convert(Image.FORMAT_RGBA8)
					k.resize(24, 24, Image.INTERPOLATE_NEAREST)
					p.blend_rect(k, Rect2i(0, 0, 24, 24), Vector2i(9, 22))
				p.fill_rect(Rect2i(6, 10, 4, 40), Color("1f6f78"))
				p.fill_rect(Rect2i(41, 10, 29, 40), Color("154f56"))
				p.fill_rect(Rect2i(42, 11, 27, 38), Color("2f97a0"))
				p.fill_rect(Rect2i(45, 14, 21, 32), Color("1a5d65"))
				var s := Schrift.van(Schrift.klank("baa", false, "streepje"))
				var tex := s.beeld(s.past(Vector2(17, 26)), "goud").get_image()
				p.blend_rect(tex, Rect2i(Vector2i.ZERO, tex.get_size()), Vector2i(55, 30) - tex.get_size() / 2)
			"lichtjes":                                              # een letter zonder lichtje, en lichtjes die eraan komen
				_vak(p, Color("241f4a"), Color("4a3f7f"))
				druk(p, "baa_los", Rect2(10, 16, 56, 26), GOUD, 2, false)
				for q: Array in [[Vector2(30, 11), 4], [Vector2(46, 11), 4], [Vector2(38, 50), 4]]:
					_stip(p, q[0], q[1] + 2, Color("8a6a4a"))
					_stip(p, q[0], q[1], Color("ffc233"))
					_stip(p, q[0] - Vector2(1, 1), 1, Color("fffde8"))
		return p)

static func _vak(p: Image, onder: Color, boven: Color) -> void:
	var m := p.get_size()
	for y in m.y: p.fill_rect(Rect2i(2 if y in [0, m.y - 1] else 1 if y in [1, m.y - 2] else 0, y, m.x - (4 if y in [0, m.y - 1] else 2 if y in [1, m.y - 2] else 0), 1), boven.lerp(onder, floorf(y * 6.0 / m.y) / 5.0))
