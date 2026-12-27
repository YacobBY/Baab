# SPDX-License-Identifier: GPL-3.0-or-later
class_name SchelpBeeld
extends RefCounted
## Hoe de schelpen, de parels en de pot eruitzien (ui/schelpvlak.gd). Kunstpixels; elk plaatje wordt een keer gemaakt.
##   SchelpBeeld.dop("wit")   de bovenste helft     .bak("roze")   de onderste     .binnen("wit")   de binnenkant van de dop, als hij open is     .parel(15)     .pot("glas")

const KLEUR := {
	"wit": {"rand": Color("7a5a5e"), "diep": Color("d9b9a4"), "vol": Color("f3e0cc"), "licht": Color("fff9ee"), "groef": Color("e3c8b2")},
	"roze": {"rand": Color("7d4458"), "diep": Color("d98a92"), "vol": Color("f2b3b0"), "licht": Color("ffdcd2"), "groef": Color("e19c9f")}}
const PAREL := {"rand": Color("1d3f78"), "diep": Color("2e63ad"), "vol": Color("4a8ad6"), "licht": Color("8cc0f2"), "glans": Color("eaf6ff")}
const BREED := 54
const DOP_HOOG := 31
const BAK_HOOG := 17

static var _kas := {}
static func _een_keer(sleutel: String, maak: Callable) -> ImageTexture:
	if not _kas.has(sleutel): _kas[sleutel] = ImageTexture.create_from_image(maak.call())
	return _kas[sleutel]
static func _leeg(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

## De golvende rand: zeven ribbels, x van -27 tot 27.
static func _ribbel(x: float) -> float: return absf(sin((x / 27.0 + 1.0) * PI * 3.5))

static func dop(soort: String) -> ImageTexture:
	return _een_keer("dop " + soort, func() -> Image:
		var k: Dictionary = KLEUR[soort]
		var b := _leeg(BREED, DOP_HOOG + 3)
		var top := Vector2(0, 1)                               # hier komen de ribbels samen
		for px in BREED: for py in DOP_HOOG + 3:
			var x := px - 26.5
			var boven := DOP_HOOG - 1.0 - (DOP_HOOG - 2.0) * pow(maxf(0.0, 1.0 - pow(absf(x) / 27.0, 2.2)), 0.55)
			var onder := DOP_HOOG - 1.0 + _ribbel(x) * 3.0
			if py < boven or py > onder: continue
			var kant := py < boven + 1.3 or py > onder - 1.3 or absf(x) > 25.6
			var hoek := (x / maxf(4.0, py + 4.0 - top.y)) * 1.0
			var strook := absf(fposmod(hoek * 4.2 + 0.5, 1.0) - 0.5) * 2.0      # 0 = in de groef
			var hoogte: float = (py - boven) / maxf(1.0, onder - boven)
			var kleur: Color = k["groef"] if strook < 0.24 else k["licht"] if hoogte < 0.42 and x < 9.0 and strook > 0.42 else k["diep"] if hoogte > 0.78 or x > 18.0 else k["vol"]
			b.set_pixel(px, py, k["rand"] if kant else kleur)
		return b)

static func bak(soort: String) -> ImageTexture:
	return _een_keer("bak " + soort, func() -> Image:
		var k: Dictionary = KLEUR[soort]
		var b := _leeg(BREED, BAK_HOOG)
		for px in BREED: for py in BAK_HOOG:
			var x := px - 26.5
			var boven := _ribbel(x) * 3.0
			var onder := 3.0 + (BAK_HOOG - 4.0) * pow(maxf(0.0, 1.0 - pow(absf(x) / 27.0, 2.4)), 0.6)
			if py < boven or py > onder: continue
			var kant := py < boven + 1.3 or py > onder - 1.3 or absf(x) > 25.6
			var strook := absf(fposmod(x / (30.0 - py) * 4.2 + 0.5, 1.0) - 0.5) * 2.0
			b.set_pixel(px, py, k["rand"] if kant else k["groef"] if strook < 0.24 else k["diep"] if py > onder - 5.0 or x > 16.0 else k["vol"])
		return b)

## Hij staat open: je kijkt tegen de binnenkant aan, glad en een beetje als een regenboog.
static func binnen(soort: String) -> ImageTexture:
	return _een_keer("binnen " + soort, func() -> Image:
		var k: Dictionary = KLEUR[soort]
		var b := _leeg(BREED, 36)
		for px in BREED: for py in 36:
			var x := px - 26.5
			var boven := 33.0 - 32.0 * pow(maxf(0.0, 1.0 - pow(absf(x) / 27.0, 2.2)), 0.5) + (1.0 - _ribbel(x)) * 2.0
			if py < boven or py > 35.0 - absf(x) * 0.08: continue
			var kant := py < boven + 1.4 or absf(x) > 25.6
			var d := Vector2(x / 24.0, (py - 30.0) / 28.0).length()
			b.set_pixel(px, py, k["rand"] if kant else k["vol"] if d > 0.9 else Color("ffeef2") if d > 0.68 else Color("e9f2ff") if d > 0.45 else Color("f8f3ff"))
		return b)

static func parel(r: int) -> ImageTexture:
	return _een_keer("parel %d" % r, func() -> Image:
		var b := _leeg(r * 2 + 1, r * 2 + 1)
		for px in r * 2 + 1: for py in r * 2 + 1:
			var p := Vector2(px - r, py - r)
			var d := p.length() / (r + 0.35)
			if d > 1.0: continue
			var l := (p + Vector2(r, r) * 0.34).length() / r
			b.set_pixel(px, py, PAREL["rand"] if d > 1.0 - 1.3 / r else PAREL["glans"] if l < 0.2 else PAREL["licht"] if l < 0.42 else PAREL["diep"] if l > 1.12 else PAREL["vol"])
		return b)

## "glas" = het lege theeglas van Baba; "pot" = een glazen pot. De voorkant (`voor`) ligt over de parels heen.
static func pot(soort: String, voor: bool) -> ImageTexture:
	return _een_keer("pot %s %s" % [soort, voor], func() -> Image:
		var breed := 40 if soort == "pot" else 32
		var hoog := 46 if soort == "pot" else 42
		var b := _leeg(breed + 2, hoog + 2)
		for px in breed: for py in hoog:
			var x := px - (breed - 1) * 0.5
			var d := py / float(hoog - 1)
			var half := breed * 0.5 - 1.0
			if soort == "pot": half -= 5.0 * clampf(1.0 - absf(d - 0.14) / 0.09, 0.0, 1.0) + 5.0 * maxf(0.0, (d - 0.9) / 0.1)      # een smalle hals en een ronde bodem
			else: half -= 4.0 * sin(clampf((d - 0.12) / 0.6, 0.0, 1.0) * PI) + 5.0 * maxf(0.0, (d - 0.88) / 0.12)      # een taille, zoals een theeglas
			if absf(x) > half: continue
			var kant := absf(x) > half - 1.4 or py >= hoog - 2 or py < 1
			if voor:
				if py < 3 or kant: b.set_pixel(px, py, Color(0.93, 1.0, 1.0, 0.95) if x < 0.0 or py < 3 else Color(0.55, 0.72, 0.80, 0.95))
				elif x < -half + 6.0 and x > -half + 3.0 and d > 0.24 and d < 0.8: b.set_pixel(px, py, Color(1, 1, 1, 0.75))
			else: b.set_pixel(px, py, Color(0.80, 0.94, 0.98, 0.42))
		return b)

## Een schaar van de krab: die steekt eruit als er geen klank in zit.
static func schaar(links: bool) -> ImageTexture:
	return _een_keer("schaar %s" % links, func() -> Image:
		var b := _leeg(15, 15)
		for px in 15: for py in 15:
			var p := Vector2(px - 7, py - 7)
			var d := p.length()
			if d > 7.2 or absf(p.angle() + PI * (0.62 if links else 0.38)) < 0.42 and d > 2.0: continue
			b.set_pixel(px, py, Color("7a2f2c") if d > 5.9 else Color("ffa27a") if p.y < -2.0 else Color("e8694c"))
		return b)
