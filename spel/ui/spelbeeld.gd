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
static func _leeg(m: Vector2i) -> Image: return Image.create_empty(m.x, m.y, false, Image.FORMAT_RGBA8)

static func _stip(p: Image, q: Vector2, r: int, kleur: Color) -> void:
	var m := Vector2i(q.floor())
	for y in range(-r, r + 1):
		var half := int(sqrt((r + 0.35) * (r + 0.35) - y * y))
		p.fill_rect(Rect2i(m.x - half, m.y + y, 2 * half + 1, 1), kleur)

## Drukt een letter in dit vak. `dik`: halve dikte van zijn lijn. Klein getekend zijn de lichtjes het belangrijkst: ze blijven los van de letter, en van elkaar.
static func druk(p: Image, teken: String, vak: Rect2, verf: Dictionary, dik := 1, lichtjes := true) -> void:
	var romp := Schrijver.romp(teken)
	var gaten := Schrijver.puntjes(teken) if lichtjes else PackedVector2Array()
	var ruim := vak.grow(-dik - 2.0)
	var k := Schrijver.kader(romp + ([gaten] if not gaten.is_empty() else []))
	var keer := minf(minf(ruim.size.x / maxf(k.size.x, 1.0), ruim.size.y / maxf(k.size.y, 1.0)), 0.36)
	var op := -1.0 if not gaten.is_empty() and Schrijver.staat_boven(teken, gaten[0], romp) else 1.0
	if gaten.size() > 1:
		var m := Schrijver.kader([gaten]).get_center()
		var wijd := maxf(1.0, (2.0 * dik + 5.0) / keer / gaten[0].distance_to(gaten[1]))
		for i in gaten.size(): gaten[i] = m + (gaten[i] - m) * wijd
	for poging in 14:
		if Array(gaten).all(func(g: Vector2) -> bool: return romp.all(func(l: PackedVector2Array) -> bool: return g.distance_to(TekenLicht.dichtst(g, l)) >= (2.0 * dik + 4.0) / keer)): break
		for i in gaten.size(): gaten[i].y += op / keer
	k = Schrijver.kader(romp + ([gaten] if not gaten.is_empty() else []))
	keer = minf(keer, minf(ruim.size.x / maxf(k.size.x, 1.0), ruim.size.y / maxf(k.size.y, 1.0)))
	var naar := Transform2D(0.0, Vector2(keer, keer), 0.0, vak.get_center() - k.get_center() * keer)
	for laag: Array in [[dik + 1, verf["rand"]], [dik, verf["vol"]]]:
		for l: PackedVector2Array in romp: for q in Schrijver.verdeel(naar * l, maxi(2, ceili(Schrijver.lengte(naar * l) * 1.5))): _stip(p, q, laag[0], laag[1])
	for laag: Array in [[dik + 2, verf["stip_rand"]], [dik + 1, verf["stip"]]]: for q in naar * gaten: _stip(p, q, laag[0], laag[1])

static func letter(teken: String, maat: Vector2, verf := INKT, dik := 1, lichtjes := true) -> ImageTexture:
	return _een_keer("letter %s %s %s %d %s" % [teken, maat, verf["vol"], dik, lichtjes], func() -> Image:
		var p := _leeg(Vector2i(maat))
		druk(p, teken, Rect2(Vector2.ZERO, maat), verf, dik, lichtjes)
		return p)

static func _bol(p: Image, m: Vector2, rx: float, ry: float, kleur: Color) -> void:
	for y in range(-int(ry), int(ry) + 1):
		var b := int(rx * sqrt(maxf(0.0, 1.0 - y * y / ((ry + 0.4) * (ry + 0.4)))))
		p.fill_rect(Rect2i(roundi(m.x) - b, roundi(m.y) + y, b * 2 + 1, 1), kleur)

## Een vis met een letter op zijn buik. `rechts`: zo zwemt hij. De letter staat altijd gewoon, ook als de vis zich omdraait.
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
		druk(p, wie + "_los", Rect2((22.0 if not rechts else VIS.x - 22.0 - 47.0), 12, 47, 36), {"rand": Color("fffaf0"), "vol": Color("4a2f63"), "stip": Color("ff9d2e"), "stip_rand": Color("4a2f63")}, 1)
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

## Een kaartje van Zoek de twee: met een letter, of omgekeerd (`wie` = ""), dan met een ster op de rug.
static func kaartje(wie: String, m: Vector2i, gevonden := false) -> ImageTexture:
	return _een_keer("kaartje %s %s %s" % [wie, m, gevonden], func() -> Image:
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
			for y in range(6, m.y - 8): for x in range(6, m.x - 6): if (x + y) % 10 == 0 or (x - y + 400) % 10 == 0: p.set_pixel(x, y, licht.lerp(vol, 0.45))
			var s := ster(clampi(m.x / 7, 5, 11)).get_image()
			p.blend_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), (m - s.get_size()) / 2)
		else: druk(p, wie + "_los", Rect2(Vector2(4, 4), Vector2(m) - Vector2(8, 10)), {"rand": Color(vol, 1.0), "vol": Color("4a2f63"), "stip": Color("f08a1c"), "stip_rand": Color("4a2f63")}, 2 if mini(m.x, m.y) > 44 else 1)
		return p)

## Het plaatje van een spelletje op zijn kaart. 76 bij 60 kunstpixels.
const ICOON := Vector2i(76, 60)
static func icoon(naam: String) -> ImageTexture:
	return _een_keer("icoon " + naam, func() -> Image:
		var p := _leeg(ICOON)
		match naam:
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
				for q: Array in [["raa", 7, 12], ["raa", 39, 8]]:
					var k := kaartje(q[0], Vector2i(30, 40)).get_image()
					p.blend_rect(k, Rect2i(0, 0, 30, 40), Vector2i(q[1], q[2]))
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
