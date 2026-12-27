# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/dak/stad.gd"
## De hele stad van verhaal 1 tot en met 7, vanaf de toren gezien, aan de overkant van het water. Een tekening met twee soorten licht: in het donker een rij zwarte daken, en in de baan van de lamp
## alles in zijn eigen kleur. Van links naar rechts: het strand met de hut van de beer, de gele strandpoort, de poort van de kade met de haven ervoor, het plein met de fontein, de grote trap met de
## leeszaal erboven, de markt, de heuvel met de tuin, de zeepoort met de steiger, de brug, het winkeltje van de goudsmid, en de berg met de bel. De huizen zijn die van het dak (plekken/dak/stad.gd).
##   Stad.teken(nacht) -> Image      270 bij 360, alleen de stad: wat er niet is is doorzichtig
##   Stad.straten() -> Array         zeven straten met de raampjes die daar aangaan: [[x, y], ...]
const M := preload("res://plekken/lamp/maten.gd")
const K := preload("res://plekken/lamp/rijen.gd")
const S := preload("res://plekken/strandpoort/rijen.gd")

const LAND := [[-2, 171], [8, 163], [20, 154], [40, 146], [60, 136], [80, 129], [100, 123], [122, 117], [150, 113], [168, 109], [182, 102], [196, 100], [208, 105], [217, 112], [226, 107], [238, 95], [247, 88], [257, 86], [266, 91], [274, 97]]

var laag := PackedInt32Array()                    ## per pixel: hoe ver weg (0 = vooraan)
var _ver := 0

func _z(x: int, y: int, rij: Array, toon: int) -> void:
	if y < 60 or y > 200 or x < 0 or x >= B: return
	d.zet(x, y, rij, toon + _hier - 1)
	laag[y * B + x] = _ver

static func _maak() -> Object:
	var s := new()
	s.d = Doek.new(B, 360)
	s.laag.resize(B * 360)
	s._alles()
	return s

static func teken(nacht: bool) -> Image:
	var s := _maak()
	var img: Image = s.d.klaar(func(_x: int, _y: int) -> float: return 0.0)
	for y in 360: for x in B:
		var c := img.get_pixel(x, y)
		if c.a == 0.0: continue
		if nacht:
			var hoe := K.HUIS_N[s.laag[y * B + x]] as Color
			img.set_pixel(x, y, hoe.lerp(Color("#4A548E"), snappedf(0.26 * clampf(c.get_luminance() * 1.5 - 0.62, 0.0, 1.0), 0.065)))
		else: img.set_pixel(x, y, Color(c.r, c.g * 0.95, c.b * 0.82).lerp(Color("#6C6C9A"), 0.13 * s.laag[y * B + x]))
	return img

static func straten() -> Array:
	var uit: Array = [[], [], [], [], [], [], []]
	var zien: Array = _maak().licht
	for q: Array in zien:
		if q[0] < 4 or q[0] > 265 or q[1] < 88 or q[1] > 165: continue
		uit[clampi(int((q[0] + (q[1] - 140) * 0.3) / 38.6), 0, 6)].append(q)
	return uit

# ------------------------------------------------------------------ het land

static func kam(x: float) -> float:
	for i in LAND.size() - 1: if x <= LAND[i + 1][0]: return lerpf(LAND[i][1], LAND[i + 1][1], smoothstep(0.0, 1.0, (x - LAND[i][0]) / float(LAND[i + 1][0] - LAND[i][0])) * 0.5 + 0.5 * (x - LAND[i][0]) / float(LAND[i + 1][0] - LAND[i][0]))
	return 98.0

static func wal(x: float) -> float: return 165.0 + 1.5 * sin(x * 0.13) if x < 58 else float(M.WAL)

func _alles() -> void:
	_hier = 1
	for x in B:
		var top := kam(x)
		for y in range(ceili(top), int(wal(x)) + 1):
			var af := y - top
			_ver = 3 if x > 215 + maxf(0.0, y - 111) * 0.5 and y < 142 else 2 if x > 168 and y < 138 else 1
			if x < 58 + (y - 150) * 0.4: _z(x, y, S.ZAND, 1 + (1 if af < 2 else 0) + (1 if Ruis.punt(x / 2, y, 4) < 0.12 else 0) + (3 if y >= wal(x) - 1 else 0))
			elif x > 215 + maxf(0.0, y - 111) * 0.5 + 2.5 * sin(y * 0.5): _berg(x, y, af)
			elif x > 160 + maxf(0.0, y - 140) * 3.0 + 9.0 * Ruis.vlek(x, y, 5.0, 31): _z(x, y, K.WEI, 2 + int(af / 12.0) + (1 if Ruis.vlek(x, y * 2.0, 6.0, 3) > 0.56 else 0) - (1 if af < 1.5 else 0))
			else: _z(x, y, OKER if Ruis.vlek(x * 1.2, y * 2.0, 8.0, 12) < 0.62 else T.GROEN, 3)
	_ver = 1
	for x in range(58, B): for y in range(M.WAL - 3, M.WAL + 2): _z(x, y, T.STEEN, 0 if y == M.WAL - 3 else 3 + (1 if (x + y * 4) % 7 == 0 else 0) + (2 if y > M.WAL else 0))      # de kade
	_heuvel_met_tuin()
	_huizen()
	_trap()
	_plein_()
	_markt()
	_kant()
	_strand()
	_haven()

## De berg, met het pad van de brug naar boven, en op de top de bel aan zijn balk.
func _berg(x: int, y: int, af: float) -> void:
	var n := Ruis.vlek(x * 1.0, y * 1.6, 9.0, 21)
	if y > 128 + 8.0 * sin(x * 0.2) or n > 0.60 and af > 3.0: _z(x, y, K.WEI, 3 + (1 if n > 0.5 else 0) + (1 if x < 238 else 0))
	else: _z(x, y, K.ROTS, 2 + (2 if x + n * 14.0 < 246 + af * 0.12 else 0) + (1 if n < 0.38 else 0) - (1 if af < 1.5 else 0))

func _pad(l: Array, breed: int, rij: Array, toon: int) -> void:
	var c := Curve2D.new()
	for q: Array in l: c.add_point(Vector2(q[0], q[1]))
	for i in int(c.get_baked_length()): for k in breed: _z(int(c.sample_baked(i).x) + k, int(c.sample_baked(i).y), rij, toon)

func _heuvel_met_tuin() -> void:
	_ver = 3
	_pad([[224, 158], [246, 150], [232, 140], [256, 130], [240, 119], [258, 108], [248, 98], [254, 89]], 2, S.ZAND, 2)
	for x: int in [248, 260]: _vak(x, 74, 2, 14, K.HOUT, 4)
	_vak(246, 73, 18, 2, K.HOUT, 2)
	for q: Array in [[0, 1], [1, 2], [2, 2], [3, 3], [4, 3], [5, 4]]: _vak(255 - q[1], 76 + q[0], q[1] * 2 + 0, 1, T.GOUD, 1 if q[0] < 4 else 3)
	_ver = 2
	for q: Array in [[176, 113, 3.6, 9], [214, 117, 3.0, 9], [171, 119, 2.0, 11], [208, 110, 1.8, 11], [203, 109, 2.0, 12]]: _boom(q[0], q[1], q[2], q[3])
	_hier = 1
	_vak(178, 111, 32, 7, T.STEEN, 2)                         # de tuinmuur met haar deur
	_vak(178, 110, 32, 1, T.STEEN, 0)
	_vak(190, 111, 6, 7, T.STEEN, 0)
	_vak(191, 112, 4, 6, T.DEUR, 2)
	_huis(182, 109, 15, 10, {"dak": "pan", "muur": T.MUUR, "diep": 5, "ramen": 2, "rijen": 1})
	_hier = 1
	for i in 9: for j in 3: _z(180 + i, 99 + j + (i * 7) % 3, T.GROEN, 2 + (i + j) % 2)      # de klimop

## Rijen huizen, van achter naar voren. Waar iets bijzonders staat blijft het open.
const RIJEN := [[121, 98, 124], [127, 78, 124], [127, 154, 172], [134, 66, 124], [134, 153, 214], [141, 60, 124], [141, 155, 206], [148, 66, 122], [148, 155, 196], [155, 66, 72], [157, 226, 264]]
func _huizen() -> void:
	var muren: Array = [T.MUUR, OKER, ROZE, T.STEEN, T.MUUR]
	for q: Array in RIJEN:
		var voet: int = q[0]
		_ver = 2 if voet < 130 else 1 if voet < 156 else 0
		var x: int = q[1]
		while x < q[2] - 8:
			var n := Ruis.heel(x, voet, 5)
			var b := mini(10 + n % 5, q[2] - x)
			var h := 7 + (n / 7) % 4
			if voet - h - 4 < 88: h = 6
			if x > 164 and n % 5 < 2 or n % 9 == 0:
				_boom(x + 4, voet, 2.4, 9)
				x += 8
				continue
			_huis(x, voet, b, h, {"dak": "pan" if n % 3 == 0 else "plat", "muur": muren[(n / 3) % 5], "diep": 4 if n % 3 == 0 else 3, "ramen": 2, "rijen": 1, "luiken": false})
			x += b + (n / 5) % 3

## De grote trap, met lantaarns aan weerskanten, en bovenaan de leeszaal met haar koepel.
func _trap() -> void:
	_ver = 1
	_hier = 1
	for y in range(121, 165):
		var half := lerpf(7.0, 13.0, (y - 121) / 43.0)
		for x in range(int(138 - half), int(138 + half) + 1): _z(x, y, T.STEEN, 0 if y % 3 == 0 else 2 if y % 3 == 1 else 4)
		for k: int in [-1, 1]: _z(int(138 + k * (half + 1)), y, T.STEEN, 5)
	for y: int in [126, 134, 142, 150, 158]:
		var half := lerpf(7.0, 13.0, (y - 121) / 43.0) + 3.0
		for k: int in [-1, 1]:
			_vak(int(138 + k * half), y - 5, 1, 6, T.IJZER, 3)
			licht.append([int(138 + k * half), y - 6])
	_vak(124, 109, 29, 13, T.MUUR, 1)
	_vak(123, 107, 31, 2, T.STEEN, 0)
	for i in 7: if i != 3: _vak(125 + i * 4, 110, 2, 11, T.STEEN, 0); _vak(127 + i * 4, 110, 1, 11, T.MUUR, 4)
	_vak(136, 112, 5, 10, T.DEUR, 2)
	for y in range(97, 107):
		var half := sqrt(maxf(0.0, 1.0 - pow((107 - y) / 10.5, 2.0))) * 11.0
		for x in range(int(138 - half), int(138 + half) + 1): _z(x, y, S.PETROL, 2 + (2 if x < 134 else 0) - (1 if x > 142 and x < 146 else 0))
	_vak(138, 92, 1, 5, T.GOUD, 1)
	for q: Array in [[130, 115], [146, 115]]: licht.append(q)

func _plein_() -> void:
	_ver = 0
	_hier = 1
	for y in range(151, 164): for x in range(94, 125): if Vector2((x - 109.5) / 15.5, (y - 158) / 6.0).length() < 1.0: _z(x, y, S.KALK, 2 if (x + y) % 5 else 3)
	for q: Array in [[6.0, 2.4, 158, T.STEEN, 1], [4.6, 1.5, 157, S.DRUP, 2]]:
		for y in range(153, 162): for x in range(102, 118): if Vector2((x - 109.5) / q[0], (y - q[2]) / q[1]).length() < 1.0: _z(x, y, q[3], q[4])
	_vak(109, 150, 2, 7, T.STEEN, 0)
	for q: Array in [[107, 151], [106, 153], [112, 151], [113, 153], [109, 149], [110, 149]]: _z(q[0], q[1], S.DRUP, 0)
	_huis(94, 150, 12, 9, {"dak": "pan", "diep": 4, "muur": T.STEEN, "ramen": 2, "rijen": 1, "luiken": false})      # de bakker, met zijn schoorsteen
	_huis(111, 150, 13, 11, {"dak": "plat", "diep": 3, "muur": OKER, "ramen": 2, "rijen": 1, "luiken": false})      # Baba, met zijn dak
	_hier = 1
	_vak(102, 132, 3, 6, T.POT, 2)

func _markt() -> void:
	_hier = 1
	_ver = 0
	for q: Array in [[158, 156, K.KORAAL], [170, 154, K.TEAL], [181, 157, K.OKER]]:
		for j in 4: for i in 11: _z(q[0] + i, q[1] - 5 - j, q[2] if (i / 2) % 2 == 0 else T.STEEN, 1 if j > 0 else 3)
		for i: int in [0, 10]: _vak(q[0] + i, q[1] - 5, 1, 5, K.HOUT, 4)
		_vak(q[0] + 1, q[1] - 3, 9, 3, K.HOUT, 3)
		for i in 4: _z(q[0] + 2 + i * 2, q[1] - 4, [K.KORAAL, K.GRAS, K.OKER, K.LILA][i], 2)

## Langs het water: de poort van de kade, de groene zeepoort met de steiger, de brug over haar geul, en het gele winkeltje van de goudsmid.
func _kant() -> void:
	_hier = 1
	_ver = 0
	_vak(70, 147, 23, 18, T.STEEN, 1)
	for i in range(-2, 25): for j in 5: if absi(i - 11) < 14 - j: _z(70 + i, 146 - j, T.DAK, 1 + (1 if i % 3 == 0 else 0) + (1 if j == 0 else 0))
	for y in range(151, 165): for x in range(75, 88): if y > 157 or Vector2((x - 81) / 6.5, (y - 157) / 6.0).length() < 1.0: _z(x, y, T.IJZER, 6)
	for q: Array in [[91, 148], [92, 150], [90, 152], [92, 154], [91, 157], [92, 160]]: _vak(q[0], q[1], 3, 2, T.BLOEM, 2)
	_vak(192, 149, 13, 15, K.TEAL, 3)
	_vak(191, 148, 15, 2, T.STEEN, 0)
	for y in range(152, 164): for x in range(194, 203): _z(x, y, T.GROEN, 3 if x != 198 else 6)
	for y in range(166, 171): for x in range(196, 203): _z(x + (y - 166), y, K.HOUT, 3 if y % 2 else 4)
	for y in range(142, 169): for x in range(int(214 - (y - 142) * 0.05), int(217 + (y - 142) * 0.22)): _z(x, y, K.KLOOF, 3 + (1 if y % 4 == 0 else 0))
	for x in range(207, 228):
		var y := 157 - roundi(4.0 * sqrt(maxf(0.0, 1.0 - pow((x - 217) / 10.5, 2.0))))
		_vak(x, y, 1, 3, K.PLANK, 2 + x % 2)
		if x % 4 == 0: _vak(x, y - 4, 1, 4, K.PLANK, 4)
		_z(x, y - 4, K.PLANK, 1)
	_huis(230, 164, 16, 9, {"dak": "pan", "diep": 5, "muur": S.GEEL, "ramen": 2, "rijen": 1, "luiken": false})
	_huis(249, 164, 13, 9, {"dak": "plat", "diep": 3, "muur": ROZE, "ramen": 2, "rijen": 1, "luiken": false})

## Het strand: drie parasols, de hut van de beer, en de gele strandpoort.
func _strand() -> void:
	_hier = 1
	_ver = 0
	for q: Array in [[17, 162, K.KORAAL], [28, 158, K.TEAL], [27, 164, K.OKER]]:
		_vak(q[0], q[1] - 6, 1, 7, K.HOUT, 4)
		for j in 4: for i in range(-2 - j, 3 + j): _z(q[0] + i, q[1] - 9 + j, q[2] if posmod(i, 4) < 2 else T.STEEN, 1)
	for y in range(149, 159): for x in range(36, 50): _z(x, y, K.HOUT, 3 + (x % 3) / 2)
	for j in 6: for i in range(-2 + j, 16 - j): _z(36 + i, 148 - j, S.ZAND, 3 + (i + j) % 2)
	_vak(40, 152, 6, 7, T.IJZER, 5)
	licht.append([48, 153])
	for y in range(146, 166): for x in range(54, 67): if y > 151 or absi(x - 60) < 7 - (152 - y): _z(x, y, S.GEEL, 2 + (1 if x < 57 else 0))
	for y in range(153, 165): for x in range(57, 64): if y > 155 or absi(x - 60) < 3: _z(x, y, S.ZAND, 1)
	for i in 2: _boom(68 + i * 4, 165, 1.6, 9)

## De haven: twee armen van steen, met een opening ertussen.
func _haven() -> void:
	_hier = 1
	_ver = 0
	for q: Array in [[[42, 168], [35, 175], [37, 183], [58, 188]], [[126, 168], [133, 175], [131, 183], [110, 188]]]:
		var c := Curve2D.new()
		for p: Array in q: c.add_point(Vector2(p[0], p[1]))
		for i in int(c.get_baked_length()):
			var p := c.sample_baked(i).round()
			for j in 3: for k in 5: _z(int(p.x) + j, int(p.y) + k, T.STEEN, [1, 1, 3, 5, 6][k] + (1 if posmod(int(p.x) + j + k * 2, 6) == 0 else 0))
	for x: int in [58, 109]: _vak(x, 182, 4, 8, T.STEEN, 1); _vak(x, 180, 4, 2, K.KORAAL, 2); _vak(x + 1, 178, 2, 2, T.GOUD, 1)
