# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De stad achter het muurtje: huizen langs het water, een heuvel vol huizen, en het plein van Baba, heel klein. Overdag in het late licht, 's nachts een rij donkere daken.
##   Stad.plaat({"nacht": true})      los, want een bootje dat binnenvaart verdwijnt erachter
##   Stad.ramen() -> Array            het midden van elk raam waar 's nachts een lichtje aan kan, in pixels van de plek
## Alles hieronder telt y vanaf de einder: 10 is tien rijen eronder, -10 erboven.
const Art := preload("res://kern/art.gd")
const Doek := preload("res://beeld1/doek.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const T := preload("res://beeld1/rijen.gd")
const R := preload("res://plekken/dak/rijen.gd")
const Lucht := preload("res://plekken/dak/lucht.gd")

const B := 270
const TOP := -32                       ## rij 0 van het doek
const H := 92
const FONTEIN := Vector2i(150, 47)     ## midden onder de fontein op het plein
const ROZE: Array = [Color("#FFF0E4"), Color("#FFDFD2"), Color("#F9CBC2"), Color("#EDB5B2"), Color("#DB9FA7"), Color("#C38A9E"), Color("#A67795"), Color("#87678B"), Color("#6A567C"), Color("#52476B")]
const OKER: Array = [Color("#FFF6D8"), Color("#FFEBB9"), Color("#FCDB9C"), Color("#F0C68A"), Color("#DEAE82"), Color("#C49682"), Color("#A57F81"), Color("#856B7C"), Color("#685872"), Color("#514862")]
const NEVEL := Color("#FFDDB4")

var d: Doek
var licht: Array = []                  ## waar een lichtje aan kan
var ver := PackedFloat32Array()        ## per pixel: hoeveel nevel ervoor hangt
var _nevel := 0.0
var _hier := 1                         ## hoeveel trappen onder vol licht wat nu getekend wordt ligt

static func plaat(p := {}) -> Art.Plaat:
	var s := new()
	s._bouw()
	var nacht: bool = p.get("nacht", false)
	var img: Image = s.d.klaar(func(_x: int, _y: int) -> float: return 2.0 if nacht else 0.0)
	for y in H:
		for x in B:
			var c := img.get_pixel(x, y)
			if c.a == 0.0: continue
			if nacht: img.set_pixel(x, y, Color(c.r * 0.20 + 0.045, c.g * 0.245 + 0.045, c.b * 0.44 + 0.105))      # daar beneden brandt niets
			else: img.set_pixel(x, y, c.lerp(NEVEL, s.ver[y * B + x]))
	return Art.Plaat.new(img, 0, TOP + Lucht.EINDER)

static func ramen() -> Array:
	var s := new()
	s._bouw()
	return s.licht.map(func(q: Array) -> Array: return [q[0], q[1] + Lucht.EINDER])

## Zoveel trappen onder vol licht ligt iets hier: hoe dichter bij de zon, hoe lichter. Per huis een keer, dan blijven de muren rustig.
static func _schijn(x: float, y: float) -> int: return roundi(1.6 - 0.9 * clampf(1.0 - absf(x - Lucht.ZON.x) / 90.0, 0.0, 1.0) + 0.7 * clampf((y - 26.0) / 26.0, 0.0, 1.0))

# ------------------------------------------------------------------ een huis

func _z(x: int, y: int, rij: Array, toon: int) -> void:
	d.zet(x, y - TOP, rij, toon + _hier)
	if x >= 0 and x < B and y >= TOP and y < TOP + H: ver[(y - TOP) * B + x] = _nevel

func _vak(x0: int, y0: int, b: int, h: int, rij: Array, toon: int) -> void: for y in range(y0, y0 + h): for x in range(x0, x0 + b): _z(x, y, rij, toon)

## Een huis: x links, y de stoep, b breed, h hoog tot de dakrand. dak: "plat" of "pan", diep = zoveel rijen dak je ziet, ramen naast elkaar, rijen boven elkaar,
## deur = het raam dat een deur is.
func _huis(x: int, y: int, b: int, h: int, o := {}) -> void:
	var muur: Array = o.get("muur", T.MUUR)
	var diep: int = o.get("diep", 3)
	_hier = _schijn(x + b / 2.0, y)
	for j in h:                                              # de gevel, in de schaduw; rechts strijkt de zon erlangs
		for i in b: _z(x + i, y - 1 - j, muur, 2 + (1 if i == 0 else 0) - (2 if i == b - 1 else 0) + (1 if j == h - 1 else 0) + (1 if j == 0 else 0))
	if o.get("dak", "plat") == "plat":
		for j in range(1, diep): for i in b: _z(x + i, y - h - j, R.TEGEL, 1 if (i + j) % 5 else 2)
		for i in b: _z(x + i, y - h, T.STEEN, 0)
		for i in b: _z(x + i, y - h - diep, T.STEEN, 1)
		for j in diep + 1: _z(x, y - h - j, T.STEEN, 2); _z(x + b - 1, y - h - j, T.STEEN, -1)
	else:
		for j in diep:
			var in_ := j / 2
			for i in range(in_ - 1, b + 1 - in_): _z(x + i, y - h - j, T.DAK, (0 if i > b * 0.6 else 1) + (1 if (i + j / 2) % 3 == 0 else 0) + (2 if j == 0 else 0) - (1 if j == diep - 1 else 0))
	var n: int = o.get("ramen", maxi(1, (b - 1) / 5))
	var rijen: int = o.get("rijen", maxi(1, (h - 2) / 6))
	for r in rijen:
		var ry := y - h + 2 + r * 6
		for i in n:
			var rx := x + roundi((i + 0.5) * b / n) - 1
			if o.get("deur", -1) == i and r == rijen - 1:
				for k in range(ry, y): for m in 3: _z(rx - 1 + m, k, T.DEUR, 2 if m < 2 else 1)
				continue
			for k in 3: for m in 2: _z(rx + m, ry + k, T.IJZER, 3 if k == 0 or m == 0 else 2)
			if o.get("luiken", Ruis.punt(rx, ry, 3) < 0.4): for k in 3: _z(rx - 1, ry + k, T.DEUR, 2); _z(rx + 2, ry + k, T.DEUR, 1)
			_z(rx, ry + 3, T.STEEN, 0); _z(rx + 1, ry + 3, T.STEEN, 0)
			licht.append([rx + 1, ry + 1])

## Een cipres of een ronde boom; (x, y) is zijn voet.
func _boom(x: int, y: int, b: float, h: int) -> void:
	_hier = _schijn(x, y)
	for j in h:
		for i in range(-ceili(b), ceili(b) + 1):
			var v := (j + 0.5) / h
			var half := b * (sin(PI * pow(v, 0.62)) + 0.12) if h > b * 2.6 else b * sqrt(maxf(0.0, 1.0 - pow(v * 2.0 - 1.0, 2.0)))
			if absf(i) <= half + (Ruis.punt(x + i, y - j, 3) - 0.5) * 0.8: _z(x + i, y - 1 - j, T.GROEN, 3 - (1 if i > 0 else 0) - (1 if v > 0.6 else 0) + (1 if j < 2 else 0))

# ------------------------------------------------------------------ de hele stad

func _bouw() -> void:
	d = Doek.new(B, H)
	ver.resize(B * H)
	_nevel = 0.2
	_heuvel()
	_water()
	_nevel = 0.0
	_straten()
	_plein()
	_daken()

## De heuvel rechts: een helling met huizen boven elkaar, en bovenop een tuin met een muurtje en een deur.
static func _kam(x: float) -> float: return 28.0 - 40.0 * pow(clampf((x - 180.0) / 84.0, 0.0, 1.0), 0.66) - 1.2 * sin(x * 0.21)

func _heuvel() -> void:
	_hier = 1
	for x in range(180, B): for y in range(ceili(_kam(x)), TOP + H): _z(x, y, T.GROEN if Ruis.vlek(x * 1.4, y * 2.0, 7.0, 5) > 0.42 else OKER, 3)
	for q: Array in [[235, -10, 2.0, 9], [240, -11, 1.6, 11], [262, -13, 3.4, 7], [269, -13, 3.0, 8], [211, 3, 1.8, 9]]: _boom(q[0], q[1], q[2], q[3])
	_hier = 1
	_vak(243, -17, 27, 6, T.STEEN, 2)                         # de tuin: een wit muurtje, met een deur
	_vak(243, -18, 27, 1, T.STEEN, -1)
	_vak(250, -17, 5, 6, T.STEEN, 0)
	_vak(251, -16, 3, 5, T.DEUR, 2)
	var muren: Array = [T.MUUR, ROZE, T.STEEN, OKER, T.MUUR]
	for q: Array in [[255, -3, 15, 7, 2], [241, -2, 13, 7, 2], [228, -1, 12, 7, 2], [216, 3, 11, 7, 2], [262, 6, 12, 8, 2], [249, 7, 13, 8, 2], [236, 7, 12, 7, 2], [224, 10, 12, 8, 2], [205, 9, 11, 7, 2], [213, 13, 11, 8, 2],
			[256, 16, 14, 8, 2], [241, 17, 13, 8, 2], [228, 19, 12, 8, 2], [195, 17, 11, 7, 2], [205, 21, 13, 8, 2], [250, 26, 16, 8, 2], [234, 28, 14, 8, 2], [218, 29, 13, 9, 2], [186, 27, 11, 8, 2], [198, 31, 12, 9, 2],
			[256, 38, 16, 9, 2], [240, 39, 14, 9, 2], [224, 40, 14, 9, 2], [208, 41, 14, 9, 2]]:
		var n := int(q[0]) * 3 + int(q[1])
		_huis(q[0], q[1], q[2], q[3], {"muur": muren[n % 5], "dak": "pan" if n % 3 == 0 else "plat", "diep": 3 if n % 3 else 4, "ramen": q[4]})

## Langs het water: een kade, en daarop een rij huizen, geen twee gelijk.
func _water() -> void:
	_hier = 1
	for y in range(27, 36): for x in range(0, 200): _z(x, y, T.STEEN, 0 if y == 27 else 2 if y == 28 else 3)
	for q: Array in [[-3, 12, 20, "plat", 1, 1], [33, 11, 17, "plat", 0, 2], [45, 12, 19, "pan", 1, 2], [58, 12, 17, "plat", 2, 2], [71, 9, 20, "plat", 3, 1], [81, 12, 20, "pan", 0, 2], [93, 11, 16, "plat", 1, 2], [105, 10, 18, "pan", 2, 1], [116, 11, 20, "plat", 0, 2],
			[130, 10, 23, "pan", 3, 1], [143, 13, 21, "plat", 2, 2], [162, 11, 23, "plat", 1, 1], [174, 13, 21, "pan", 0, 2]]:
		_huis(q[0], 35, q[1], q[2], {"dak": q[3], "muur": [T.MUUR, OKER, ROZE, T.STEEN][q[4]], "ramen": q[5], "diep": 3 if q[3] == "plat" else 4, "rijen": 2 if q[2] > 21 else 1})
	for x: int in [44, 93, 127, 161]: _boom(x, 36, 2.0, 12)

## De straten tussen het water en het muurtje.
func _straten() -> void:
	_hier = 2
	for y in range(36, TOP + H): for x in range(0, B): if x < 122 or x > 181: _z(x, y, T.GROEN if Ruis.vlek(x * 1.2, y * 2.0, 8.0, 12) > 0.62 else OKER, 3)
	for q: Array in [[-3, 14, 9, "pan", 0], [13, 12, 11, "plat", 2], [27, 15, 9, "pan", 1], [44, 12, 10, "plat", 3], [58, 14, 9, "pan", 0], [74, 13, 11, "plat", 1], [89, 14, 9, "pan", 2], [105, 13, 10, "plat", 0], [186, 14, 10, "pan", 0]]:
		_huis(q[0], 48, q[1], q[2], {"dak": q[3], "muur": [T.MUUR, OKER, ROZE, T.STEEN][q[4]], "diep": 4, "ramen": 2, "rijen": 1})
	for x: int in [26, 72, 103]: _boom(x, 50, 2.4, 11)

## Het plein van Baba, van boven: de poort naar de kade, de kring van blauwe en witte steentjes om de fontein, en rechts de luifel van de bakker.
func _plein() -> void:
	_hier = 1
	for y in range(36, TOP + H): for x in range(122, 182): _z(x, y, T.VLOER, 0 if (y % 4 or y < 39) and posmod(x + y / 4 * 5, 9) else 1)
	_vak(137, 29, 26, 7, T.STEEN, 2)                         # de muur met de poort, die openstaat
	_vak(136, 26, 28, 3, T.DAK, 1)
	for x in range(136, 164, 3): _z(x, 27, T.DAK, 3); _z(x, 28, T.DAK, 3)
	for y in range(30, 36): for x in range(145, 155): if y > 30 or x > 146 and x < 153: _z(x, y, T.STEEN, -1)
	for y in range(31, 36): for x in range(146, 154): if y > 31 or x > 147 and x < 152: _z(x, y, T.DEUR if x in [146, 147, 152, 153] else T.GOUD, 3 if x in [146, 147, 152, 153] else 0)
	for i in 120:
		var h := TAU * i / 120.0
		_z(roundi(FONTEIN.x + cos(h) * 19.0), roundi(FONTEIN.y - 2 + sin(h) * 7.4), R.STREEP if (i / 5) % 2 else R.LAKEN, 4 if (i / 5) % 2 else 0)
	for y in range(-3, 4): for x in range(-14, 6): if Vector2((x + 4.0) / 9.0, y / 2.6).length() < 1.0: _z(FONTEIN.x + x, FONTEIN.y + y, T.VLOER, 4)
	_huis(171, 48, 16, 14, {"muur": ROZE, "dak": "plat", "diep": 5, "ramen": 2, "luiken": false, "rijen": 1})
	_hier = 1
	for x in range(170, 186): for y in 3: _z(x, 41 + y, T.GOUD if (x / 2) % 2 else R.LAKEN, 0 if y < 2 else 1)
	_huis(121, 51, 11, 15, {"muur": OKER, "dak": "pan", "diep": 6, "ramen": 1})
	_boom(135, 51, 2.0, 12)

## De daken vlak achter het muurtje, links en rechts van het plein: je kijkt erbovenop.
func _daken() -> void:
	_huis(-6, 70, 22, 20, {"dak": "plat", "diep": 7, "ramen": 2})
	_huis(18, 72, 40, 20, {"dak": "pan", "diep": 8, "muur": ROZE, "ramen": 4})
	_huis(60, 70, 34, 20, {"dak": "plat", "diep": 7, "ramen": 3})
	_huis(96, 72, 27, 20, {"dak": "pan", "diep": 8, "muur": OKER, "ramen": 3})
	_huis(190, 70, 30, 18, {"dak": "plat", "diep": 7, "ramen": 3})
	_huis(222, 72, 52, 20, {"dak": "pan", "diep": 8, "muur": T.STEEN, "ramen": 5})

# ------------------------------------------------------------------ het pleintje, dat beweegt

const BAK := [".ssswwwwwsss.", "sswwwwwwwwwss", "sSwwwwwwwwwSs", ".bsbsbsbsbsb.", "..sbsbsbsbs.."]
const STRAAL := [["......c......", ".....cwc.....", "....cwwwc....", "...c.www.c...", "...c..s..c..."], [".............", "......c......", ".....cwc.....", "....cwwwc....", "...cc.s.cc..."], [".............", "......w......", "....cwwwc....", "...cwwwwwc...", "...w..s..w..."]]
## De fontein op het plein in de diepte, met een paar duiven eromheen. water: 0 tot 2; vlucht: 0 = ze zitten, 1 tot 7 = ze vliegen een rondje. Voetpunt: onder de fontein.
static func pleintje(p := {}) -> Art.Plaat:
	const M := Vector2i(34, 45)
	var img := Image.create_empty(68, 52, false, Image.FORMAT_RGBA8)
	var kl := {"s": Color("#FFF6E2"), "S": Color("#D9BFBB"), "w": Color("#BFE6F2"), "c": Color("#F2FBFA"), "b": Color("#6E9FD6")}
	var teken := func(rijen: Array, x0: int, y0: int) -> void:
		for j in rijen.size(): for i in rijen[j].length(): if rijen[j][i] != ".": img.set_pixel(x0 + i, y0 + j, kl[rijen[j][i]])
	teken.call(BAK, M.x - 6, M.y - 4)
	teken.call(STRAAL[int(p.get("water", 0)) % 3], M.x - 6, M.y - 9)
	var v: int = p.get("vlucht", 0)
	for i in 6:
		var zit := Vector2(M) + Vector2([-15, 11, -11, 15, 8, -18][i], [1, 2, 3, -2, 3, -3][i])
		if v == 0:
			var q := Vector2i(zit)
			for r: Array in [[0, 0, "#FFFFFF"], [1, 0, "#F4E9EC"], [0, -1, "#FFFFFF"], [1, 1, "#C9A9B4"]]: img.set_pixelv(q + Vector2i(r[0] * (1 if i % 2 else -1), r[1]), Color(r[2]))
			continue
		var t := clampf((v + i * 0.25) / 8.4, 0.0, 1.0)
		var h := t * TAU - PI * 0.5
		var lucht := Vector2(M.x + cos(h) * 25.0 + i * 1.8 - 5.0, M.y - 30.0 + sin(h) * 6.0 + (i % 3) * 3.0)
		var los := sin(minf(1.0, minf(t, 1.0 - t) * 4.0) * PI * 0.5)
		var q := Vector2i(zit.lerp(lucht, los).round())
		var op := (v + i) % 2 == 0
		for r: Array in ([[0, 0], [-1, -1], [1, -1], [-2, -2], [2, -2]] if op else [[0, 0], [-1, 0], [1, 0], [-2, 1], [2, 1]]):
			var n := q + Vector2i(r[0], r[1])
			if Rect2i(0, 0, 68, 52).has_point(n): img.set_pixelv(n, Color("#FFFFFF") if r[0] <= 0 else Color("#E9D6DC"))
	return Art.Plaat.new(img, -M.x, -M.y)

## Rook uit een schoorsteen op de heuvel: een dun sliertje, vier beeldjes. Voetpunt: onderaan.
static func rook(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(20, 34, false, Image.FORMAT_RGBA8)
	for y in 34:
		var t := (33 - y) / 33.0
		var x := 13.0 - t * 7.0 + sin(t * 6.0 - k * TAU / 4.0) * 2.2 * t
		var dik := 0.8 + 2.2 * t
		for i in 20:
			var a := (1.0 - absf(i + 0.5 - x) / dik) * (1.0 - t) * 0.75
			a = snappedf(a + (0.05 if (i + y) & 1 else -0.05), 0.15)
			if a > 0.0: img.set_pixel(i, y, Color(Color("#FFF4EC"), a))
	return Art.Plaat.new(img, -13, -33)

# ------------------------------------------------------------------ de lichtjes van de stad

const MINI := {
	"baa": ["g.....g", "gg...gg", ".ggggg.", ".......", "...L..."],
	"noen": ["...L...", ".......", ".g...g.", ".g...g.", ".gg.gg.", "..ggg.."],
	"raa": ["....g", "....g", "....g", "...gg", "..gg.", "gg..."],
	"alif": ["g", "g", "g", "g", "g", "g"],
	"kaaf": ["....g", "....g", ".gg.g", ".g..g", ".gg.g", "g...g", ".ggg."],      # verhaal 3
	"laam": ["...g", "...g", "...g", "...g", "g..g", "g..g", ".gg."],
	"miem": [".gg", "g.g", "ggg", "g..", "g..", "g.."],
	"sien": ["....g.g.g", "g...ggggg", "g...g....", "g...g....", ".ggg....."],
	"sjien": ["......L..", ".....L.L.", ".........", "....g.g.g", "g...ggggg", "g...g....", ".ggg....."],      # verhaal 4
	"thaa": ["...L...", "..L.L..", ".......", "g.....g", "gg...gg", ".ggggg."],
	"zaaj": ["....L", ".....", "....g", "....g", "...gg", "..gg.", "gg..."],
	"haa": ["..g..", ".g.g.", "g...g", "g...g", ".ggg."],
}
## Een letter op een bordje in de verte die net wakker werd: klein en van goud, met licht eromheen. Baa en Noen hebben hun lichtje erbij. wie, en beeld 0 tot 2 (hij twinkelt).
## Voetpunt: zijn midden; het spel zet hem op een punt uit `stad` in dak.json, zonder nachtkleur eroverheen.
static func letterlicht(p := {}) -> Art.Plaat:
	var rijen: Array = MINI[p.get("wie", "baa")]
	var k: int = p.get("beeld", 0)
	const M := Vector2i(10, 9)
	var img := Image.create_empty(21, 19, false, Image.FORMAT_RGBA8)
	var ver_: float = [8.4, 9.4, 7.6][k]
	for y in 19:
		for x in 21:
			var af := Vector2(x - M.x, (y - M.y) * 1.12).length()
			var a := snappedf(0.62 * pow(maxf(0.0, 1.0 - af / ver_), 1.15) + (0.03 if (x + y) & 1 else -0.03), 0.1)
			if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	var hoek := M - Vector2i(rijen[0].length() / 2, rijen.size() / 2)
	for j in rijen.size():
		for i in rijen[j].length():
			var c: String = rijen[j][i]
			if c == ".": continue
			img.set_pixelv(hoek + Vector2i(i, j), Palet.LICHT if c == "L" else Color("#FFE27A") if j < 2 or k == 1 else Color("#FFCB52"))
			if c == "L" and k == 1: for q: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: img.set_pixelv(hoek + Vector2i(i, j) + q, Palet.LICHT_D)
	return Art.Plaat.new(img, -M.x, -M.y)

## De deur in het muurtje boven op de heuvel glimt: de volgende deur. beeld 0 tot 5: op, en weer weg. Voetpunt: het midden van die deur.
const TUINDEUR := Vector2i(252, -13)
static func deurglimp(p := {}) -> Art.Plaat:
	var img := Image.create_empty(13, 13, false, Image.FORMAT_RGBA8)
	var ver_: int = [1, 3, 4, 3, 1, 0][int(p.get("beeld", 2))]
	if ver_ > 0:
		for y in 13:
			for x in 13:
				var a := snappedf(0.5 * maxf(0.0, 1.0 - Vector2(x - 6, y - 6).length() / (ver_ + 2.5)), 0.1)
				if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
		for i in range(-ver_, ver_ + 1): for q: Vector2i in [Vector2i(6 + i, 6), Vector2i(6, 6 + i)]: img.set_pixelv(q, Palet.LICHT if absi(i) < 2 else Palet.LICHT_D)
	return Art.Plaat.new(img, -6, -6)

## Verhaal 3: op de landtong ver weg, tussen de zeilen door, ligt een strandje, en daar glimt een vierde deur. beeld 0 tot 5: op, en weer weg. Voetpunt: midden onder de deur, op de einder.
const STRANDDEUR := Vector2i(65, 0)
static func stranddeur(p := {}) -> Art.Plaat:
	const M := Vector2i(9, 13)
	var img := Image.create_empty(19, 17, false, Image.FORMAT_RGBA8)
	var ver_: int = [1, 3, 4, 3, 1, 0][int(p.get("beeld", 2))]
	for x in 19: for y in 3: if absi(x - M.x) < 9 - y * 2 - (1 if x > M.x else 0): img.set_pixel(x, M.y - y, Color("#B7A6A9") if y else Color("#948BA0"))      # zand in het maanlicht
	for y in range(3, 9): for x in range(-3, 4): if y < 8 or absi(x) < 3: img.set_pixelv(M + Vector2i(x, -y + 1), Color("#A9B0D6") if x > -3 else Color("#8089B4"))
	for y in range(3, 7): for x in range(-1, 2): img.set_pixelv(M + Vector2i(x, -y + 1), Palet.LICHT_D if x or y < 5 else Palet.LICHT)
	var m := M + Vector2i(0, -4)
	for y in 17: for x in 19:
		var a := snappedf(0.5 * maxf(0.0, 1.0 - Vector2(x - m.x, y - m.y).length() / (ver_ + 3.0)), 0.1)
		if a > 0.0 and img.get_pixel(x, y).a == 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	for i in range(-ver_, ver_ + 1): for q: Vector2i in [m + Vector2i(i, 0), m + Vector2i(0, i)]: img.set_pixelv(q, Palet.LICHT if absi(i) < 2 else Palet.LICHT_D)
	return Art.Plaat.new(img, -M.x, -M.y)
