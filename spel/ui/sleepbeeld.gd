# SPDX-License-Identifier: GPL-3.0-or-later
class_name SleepBeeld
extends RefCounted
## Hoe alles van de sleep eruitziet (ui/sleepzee.gd): de walvis van ver, zijn staart, het bootje, een bel, druppels, en de lantaarn in de mist. Kunstpixels; elk plaatje wordt een keer gemaakt.
##   SleepBeeld.walvis(1.0)      zijn oog: 1 = open, 0.5 = half, 0 = dicht. Neus naar rechts, en zijn voetpunt (WALVIS_VOET) ligt op de waterlijn
## Staat er een gebakken plaat met dezelfde naam (Platen), dan neemt het spel die: `walvis/ver#0` tot `#3`, `walvis/staart#0`.

const BLAUW := {"rand": Color("22304f"), "diep": Color("406399"), "vol": Color("456ca1"), "licht": Color("6c8cb8"), "glans": Color("8cafd0"), "buik": Color("a9dbea"), "plooi": Color("7ba1c5")}
const HOUT := {"rand": Color("4a2e3e"), "diep": Color("8a4f38"), "vol": Color("b9714a"), "licht": Color("dc9a62"), "boord": Color("f3cf94"), "band": Color("3f8f92"), "bandlicht": Color("6cbcb4")}
const WALVIS := Vector2i(74, 34)
const WALVIS_VOET := Vector2(38, 30)
const BOOT := Vector2i(82, 24)
const BOOT_VOET := Vector2(41, 19)
const BEL := 24                        ## straal
const STAART := Vector2i(70, 60)

static var _kas := {}
static func _een_keer(sleutel: String, maak: Callable) -> ImageTexture:
	if not _kas.has(sleutel): _kas[sleutel] = ImageTexture.create_from_image(maak.call())
	return _kas[sleutel]

static func _leeg(m: Vector2i) -> Image: return Image.create_empty(m.x, m.y, false, Image.FORMAT_RGBA8)

## Zo hoog is zijn rug op x (van -36 tot 34): een ronde kop, en naar achteren loopt hij af.
static func _rug(x: float) -> float:
	var d := (x - 8.0) / (26.0 if x > 8.0 else 44.0)
	return 0.0 if absf(d) >= 1.0 else 28.0 * pow(1.0 - pow(absf(d), 2.3), 0.62)

static func walvis(oog := 1.0) -> ImageTexture:
	return _een_keer("walvis %.1f" % oog, func() -> Image:
		var b := _leeg(WALVIS)
		for px in WALVIS.x: for py in WALVIS.y:
			var x := px - WALVIS_VOET.x
			var y := WALVIS_VOET.y - py                          # hoe hoog boven het water
			var h := _rug(x)
			if y < 0.0 or y > h: continue
			var kant := y > h - 1.3 or y > _rug(x + 1.0) or y > _rug(x - 1.0)
			var kaak := 8.0 + (x - 4.0) * 0.07 + (2.5 if x > 26.0 else 0.0)      # tot hier loopt zijn lichte buik
			var kleur: Color = BLAUW["rand"] if kant else BLAUW["vol"]
			if not kant:
				if x > -4.0 and y < kaak: kleur = BLAUW["plooi"] if int(y) % 3 == 1 and x < 27.0 else BLAUW["buik"]
				elif x > -4.0 and y < kaak + 1.2: kleur = BLAUW["rand"]          # zijn grote mond
				elif y < 3.0 or x < -24.0: kleur = BLAUW["diep"]
				elif y > h * 0.80 and x > -18.0 and x < 22.0: kleur = BLAUW["glans"] if y > h * 0.88 and x > -6.0 and x < 14.0 else BLAUW["licht"]
				elif y > h * 0.62: kleur = BLAUW["licht"] if (px + py) % 2 == 0 else BLAUW["vol"]
				elif y < h * 0.36: kleur = BLAUW["diep"]
			b.set_pixel(px, py, kleur)
		var m := Vector2(17, 15)                                 # zijn oog, zo groot als een bord
		for px in WALVIS.x: for py in WALVIS.y:
			var p := Vector2(px - WALVIS_VOET.x, WALVIS_VOET.y - py) - m
			var l := p.length()
			if l > 5.4: continue
			var open := absf(p.y) <= 4.6 * oog
			b.set_pixel(px, py, BLAUW["rand"] if l > 4.5 or oog < 0.2 and absf(p.y + 0.6) < 0.8 else BLAUW["licht"] if not open else Color.WHITE if (p - Vector2(-0.6, 1.4)).length() < 1.2 else Color("2a2036") if (p - Vector2(0.8, 0.0)).length() < 3.0 else Color("fffdf6"))
		if oog >= 0.2: b.set_pixel(int(WALVIS_VOET.x) + 24, int(WALVIS_VOET.y) - 13, Color("d98f86"))      # een blosje
		if oog >= 0.2: b.set_pixel(int(WALVIS_VOET.x) + 25, int(WALVIS_VOET.y) - 13, Color("d98f86"))
		return b)

## Zijn staart, uit het water: twee grote bladen op een steel. `klein` = zoals hij achter hem aan komt.
static func staart(klein := false) -> ImageTexture:
	return _een_keer("staart %s" % klein, func() -> Image:
		var s := 0.42 if klein else 1.0
		var b := _leeg(Vector2i((Vector2(STAART) * s).ceil()))
		for px in b.get_width(): for py in b.get_height():
			var p := Vector2(px + 0.5, py + 0.5) / s - Vector2(35, 0)
			var d := absf(p.x)
			# de bladen: boven hol, onder bol; de punten wijzen omhoog en naar opzij
			var boven := 9.0 - 8.0 * pow(d / 34.0, 1.5) + 6.0 * exp(-d * d / 14.0)
			var onder := 24.0 - 18.0 * pow(d / 34.0, 1.8)
			var blad := d < 34.0 and p.y > boven and p.y < onder
			var steel := p.y >= 16.0 and d < 6.0 + 7.0 * pow((p.y - 16.0) / 44.0, 1.6)
			if not (blad or steel): continue
			var rand := 1.6 / s if klein else 1.7
			var kant := blad and not steel and (p.y < boven + rand or p.y > onder - rand or d > 34.0 - rand) or steel and not blad and d > 6.0 + 7.0 * pow((p.y - 16.0) / 44.0, 1.6) - rand
			if blad and p.y < boven + rand: kant = true
			b.set_pixel(px, py, BLAUW["rand"] if kant else BLAUW["licht"] if blad and p.y < boven + 5.0 or steel and p.x < -2.0 and p.y > 24.0 else BLAUW["diep"] if p.x > 3.0 and steel or blad and p.y > onder - 5.0 else BLAUW["vol"])
		return b)

## Het bootje van opzij, met zijn boeg naar rechts. Jij en Stip zitten erachter: ze steken boven de rand uit.
static func boot() -> ImageTexture:
	return _een_keer("boot", func() -> Image:
		var b := _leeg(BOOT)
		for px in BOOT.x: for py in BOOT.y:
			var x := px - BOOT_VOET.x
			var d := x / 41.0
			var boven := 6.0 - 6.0 * pow(maxf(0.0, d), 3.0) - 3.0 * pow(maxf(0.0, -d), 3.0)      # de boeg krult op
			var breed := 41.0 - pow(maxf(0.0, py - boven) / 17.0, 2.0) * (15.0 if x > 0.0 else 9.0)
			if py < boven or absf(x) > breed or py > 22: continue
			var y := py - boven
			var kant := y < 1.0 or absf(x) > breed - 1.3 or py == 22
			b.set_pixel(px, py, HOUT["rand"] if kant else HOUT["boord"] if y < 3.6 else HOUT["rand"] if y < 4.6 else HOUT["bandlicht"] if y < 6.0 else HOUT["band"] if y < 9.0 else HOUT["diep"] if py > 18 or int(y) % 5 == 3 else HOUT["licht"] if y < 11.0 else HOUT["vol"])
		return b)

## Een grote bel, met licht erop. De letter staat erin.
static func bel() -> ImageTexture:
	return _een_keer("bel", func() -> Image:
		var b := _leeg(Vector2i.ONE * (BEL * 2 + 1))
		for px in b.get_width(): for py in b.get_height():
			var p := Vector2(px - BEL, py - BEL)
			var d := p.length() / (BEL + 0.3)
			if d > 1.0: continue
			var kleur := Color(0.80, 0.95, 1.0, 0.20 + 0.16 * d * d)
			if d > 1.0 - 1.4 / BEL: kleur = Color(0.96, 1.0, 1.0, 0.95)
			elif d > 1.0 - 2.7 / BEL: kleur = Color(0.62, 0.86, 0.95, 0.75) if p.y < 0.0 else Color(0.98, 0.80, 0.88, 0.7)      # onderin een zweem roze
			var glans := p.rotated(PI / 4.0)
			if d > 0.72 and d < 0.86 and absf(p.angle() + PI * 0.72) < 0.42: kleur = Color(1, 1, 1, 0.95)
			if d > 0.74 and d < 0.84 and absf(p.angle() + PI * 0.52) < 0.07: kleur = Color(1, 1, 1, 0.9)
			if d > 0.76 and d < 0.86 and absf(p.angle() - PI * 0.24) < 0.22: kleur = Color(1, 1, 1, 0.55)
			b.set_pixel(px, py, kleur)
		return b)

static func druppel(r: int) -> ImageTexture:
	return _een_keer("druppel %d" % r, func() -> Image:
		var b := _leeg(Vector2i.ONE * (r * 2 + 1))
		for px in b.get_width(): for py in b.get_height():
			var p := Vector2(px - r, py - r)
			if p.length() > r + 0.35: continue
			b.set_pixel(px, py, Color.WHITE if (p + Vector2(r, r) * 0.35).length() < r * 0.42 + 0.3 else Color("bfe6f2") if p.y < r * 0.3 else Color("7fbcd6"))
		return b)

## Een grote druppel op het glas van het beeld: je ziet de zee er een beetje door.
static func spat(r: int) -> ImageTexture:
	return _een_keer("spat %d" % r, func() -> Image:
		var b := _leeg(Vector2i(r * 2 + 1, r * 3 + 1))
		for px in b.get_width(): for py in b.get_height():
			var p := Vector2(px - r, py - r * 1.8)
			var breed := r * (1.0 if p.y > 0.0 else clampf(1.0 + p.y / (r * 1.8), 0.0, 1.0))
			var d := Vector2(p.x / maxf(0.5, breed), p.y / (r * 1.1) if p.y > 0.0 else 0.0).length()
			if d > 1.0: continue
			b.set_pixel(px, py, Color(1, 1, 1, 0.9) if (p - Vector2(-r * 0.4, 0.0)).length() < r * 0.28 + 0.4 else Color(0.93, 0.99, 1.0, 0.75) if d > 0.78 else Color(0.78, 0.93, 0.98, 0.45))
		return b)

## Een klein bootje met een lantaarn aan een stok (in de mist). Zijn letter staat naast de stok.
static func lantaarnboot() -> ImageTexture:
	return _een_keer("lantaarnboot", func() -> Image:
		var b := _leeg(Vector2i(46, 44))
		b.fill_rect(Rect2i(9, 6, 2, 30), HOUT["rand"])
		b.fill_rect(Rect2i(9, 5, 9, 2), HOUT["rand"])
		b.fill_rect(Rect2i(13, 8, 8, 10), HOUT["rand"])
		b.fill_rect(Rect2i(14, 9, 6, 8), Color("ffd65c"))
		b.fill_rect(Rect2i(15, 10, 4, 5), Color("fff6cf"))
		for px in 46: for py in range(32, 44):
			var d := absf(px - 22.5) / 22.5
			if py - 32 < 0.0 + 2.0 * (1.0 - d) or d > 1.0 - pow((py - 32) / 11.0, 2.0) * 0.4: continue
			b.set_pixel(px, py, HOUT["rand"] if py < 35 or py > 42 else HOUT["licht"] if py < 38 else HOUT["vol"])
		return b)
