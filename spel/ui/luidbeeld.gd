# SPDX-License-Identifier: GPL-3.0-or-later
class_name LuidBeeld
extends RefCounted
## Hoe de bel, het touw, de wolkjes en de duiven van het luiden eruitzien (ui/luidspel.gd). Alles in kunstpixels, en elk plaatje wordt een keer gemaakt.
##   LuidBeeld.bel(62)      een bel van 62 hoog; (0, 0) is waar hij aan zijn balk hangt: teken hem op LuidBeeld.hoek(62)
##   LuidBeeld.klepel(62)   LuidBeeld.greep()   LuidBeeld.duif(0, true)      vleugels omhoog (0), opzij (1) of omlaag (2), en welke kant hij op vliegt

const BRONS := {"rand": Color("3b2019"), "diep": Color("6b3a28"), "vol": Color("93553a"), "licht": Color("d99a63")}
const GOUD := {"rand": Color("6b3d14"), "diep": Color("b97a27"), "vol": Color("dea33c"), "licht": Color("ffe39a")}
const TOUW := {"rand": Color("6a4526"), "vol": Color("d3a467"), "licht": Color("f1cf96")}
const KLEUR := {"w": Color("fdf8ee"), "g": Color("b9c3d6"), "r": Color("6b7391"), "o": Color("f0a64a"), "k": Color("3d2a38")}
const DUIVEN := [
	["......rr........", ".....rwwr.......", ".....rwwwr......", "......rwwwr.....", ".rr...rgwwwrrr..", "rwwrrrwwwwwwwwr.", "rgwwwwwwwwwwwkro", ".rrgwwwwwwwwwroo", "...rrgggggwwr...", ".....rrrrrrr...."],
	["................", "................", "................", ".....rrrrr......", ".rr.rwwwwwrrrr..", "rwwrrgwwwwwwwwr.", "rgwwwggggwwwwkro", ".rrgwwwwwwwwwroo", "...rrgggggwwr...", ".....rrrrrrr...."],
	["................", "................", "................", "..........rrr...", ".rr..rrrrrwwwr..", "rwwrrwwwwwwwwwr.", "rgwwwgwwwwwwwkro", ".rrgwrgwwwwwwroo", "...rrrgwwgwwr...", "......rgwrrr....", ".......rr......."]]

static var _kas := {}
static func _een_keer(sleutel: String, maak: Callable) -> ImageTexture:
	if not _kas.has(sleutel): _kas[sleutel] = ImageTexture.create_from_image(maak.call())
	return _kas[sleutel]

## Halve breedte van de bel op deel d van zijn hoogte (0 = zijn kruin, 1 = zijn rand): smal, dan een ronde schouder, en onderaan loopt hij wijd uit.
static func half(d: float) -> float: return 0.34 * sqrt(minf(1.0, d / 0.26)) + 0.05 * d + 0.14 * pow(d, 5.0)

static func _strepen(hoog: int) -> Array[Rect2i]:
	var uit: Array[Rect2i] = []
	var oog := maxi(2, roundi(hoog * 0.1))                   # het oog waar hij aan hangt
	for y in oog + 1:
		var b := maxi(1, roundi(hoog * 0.055))
		uit.append(Rect2i(-b, y, b * 2 + 1, 1))
	for y in range(oog, hoog):
		var b := maxi(1, roundi(hoog * half(float(y - oog + 1) / (hoog - oog))))
		uit.append(Rect2i(-b, y, b * 2 + 1, 1))
	return uit

static func hoek(hoog: int) -> Vector2: return Vector2(-roundi(hoog * 0.5) - 3, -2)
static func bel(hoog: int, goud := false) -> ImageTexture:
	return _een_keer("bel %d %s" % [hoog, goud], func() -> Image:
		var om := Rect2i(Vector2i(hoek(hoog)), Vector2i(roundi(hoog * 0.5) * 2 + 7, hoog + 5))
		var verf: Dictionary = GOUD if goud else BRONS
		var s := _strepen(hoog)
		var b := Schrift.relief(s, om, verf)
		var p: Image = b[0]
		p.blit_rect_mask(b[1], b[1], Rect2i(Vector2i.ZERO, om.size), Vector2i.ZERO)
		var licht := Rect2i(-roundi(hoog * 0.29), roundi(hoog * 0.3), maxi(1, roundi(hoog * 0.04)), roundi(hoog * 0.36))      # daar valt het licht erop
		p.fill_rect(Rect2i(licht.position - om.position, licht.size), verf["licht"])
		for d: float in [0.78, 0.86]:                            # twee ringen boven zijn rand
			var y := roundi(hoog * d)
			var h := roundi(hoog * half((d - 0.1) / 0.9)) - 1
			if hoog > 24: p.fill_rect(Rect2i(-h - om.position.x, y - om.position.y, h * 2 + 1, 1), verf["diep"] if d < 0.8 else verf["licht"])
		return p)

static func klepel(hoog: int) -> ImageTexture: return Schrift.rondje(maxi(1, roundi(hoog * 0.09)), Color("33201c"))

## Het houten handvat onder aan het touw.
static func greep() -> ImageTexture:
	return _een_keer("greep", func() -> Image:
		var s: Array[Rect2i] = []
		for y in 13: s.append(Rect2i(-3 if y in [0, 12] else -4, y, 7 if y in [0, 12] else 9, 1))
		var om := Rect2i(-6, -2, 13, 17)
		var b := Schrift.relief(s, om, {"rand": Color("5a2320"), "diep": Color("b2433a"), "vol": Color("d9604a"), "licht": Color("f7a07d")})
		b[0].blit_rect_mask(b[1], b[1], Rect2i(Vector2i.ZERO, om.size), Vector2i.ZERO)
		return b[0])

## Een plankje aan het touw, waar de letter van een klein belletje op staat.
static func plankje() -> ImageTexture:
	return _een_keer("plankje", func() -> Image:
		var s: Array[Rect2i] = []
		for y in 24: s.append(Rect2i(-11 if y in [0, 23] else -12, y, 23 if y in [0, 23] else 25, 1))
		var om := Rect2i(-14, -2, 29, 28)
		var b := Schrift.relief(s, om, {"rand": Color("4d3024"), "diep": Color("7a4f33"), "vol": Color("8f6340"), "licht": Color("b98a55")})
		b[0].blit_rect_mask(b[1], b[1], Rect2i(Vector2i.ZERO, om.size), Vector2i.ZERO)
		return b[0])

static func duif(stand: int, naar_rechts := true) -> ImageTexture:
	return _een_keer("duif %d %s" % [stand, naar_rechts], func() -> Image:
		var rijen: Array = DUIVEN[stand]
		var b := Image.create_empty(rijen[0].length(), rijen.size(), false, Image.FORMAT_RGBA8)
		for y in rijen.size(): for x in rijen[y].length(): if rijen[y][x] != ".": b.set_pixel(x, y, KLEUR[rijen[y][x]])
		if not naar_rechts: b.flip_x()
		return b)

## Een pluk van een wolkje.
static func pluk(r: int, schaduw := false) -> ImageTexture: return Schrift.rondje(r, Color("fffaf0") if not schaduw else Color("b9c6e2"))
