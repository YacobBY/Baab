# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/dak/stad.gd"
## De stad, van boven op de berg gezien: rijen huizen met straten ertussen, het plein met de fontein, de markt, en links aan het water het winkeltje van de goudsmid. De huizen zijn die van het dak
## (plekken/dak/stad.gd), en y is hier gewoon de rij van de plek. De straten zijn licht en leeg: daar loopt straks het spoor van hoopjes.
##   Stad.teken() -> Image           270 bij 360, van de kade tot de rand van de berg
##   Stad.raampjes() -> Array        elk raam, [x, y]: hier gaan de luikjes open
const M := preload("res://plekken/berg/maten.gd")
const K := preload("res://plekken/berg/rijen.gd")

var deuren: Array = []                 ## midden onder aan elk huis

func _z(x: int, y: int, rij: Array, toon: int) -> void: if y >= M.KADE - 60 and y < M.RAND + 8: d.zet(x, y, rij, toon + _hier - 1)

static func _maak() -> Object:
	var s := new()
	s.d = Doek.new(B, 360)
	s._alles()
	return s
static func teken() -> Image: return _maak().d.klaar(func(_x: int, _y: int) -> float: return 0.0)
static func raampjes() -> Array: return _maak().licht
## Midden onder aan elk huis, [x, y]: daar gaan de deurtjes open.
static func deurtjes() -> Array: return _maak().deuren

func _rijtje(voet: int, huizen: Array) -> void:
	var muren: Array = [T.MUUR, OKER, ROZE, T.STEEN]
	for q: Array in huizen:
		deuren.append([q[0] + q[1] / 2, voet])
		_huis(q[0], voet - (q[5] if q.size() > 5 else 0), q[1], q[2], {"dak": q[3], "muur": muren[q[4]], "diep": 5 if q[3] == "pan" else 4, "ramen": 2, "rijen": 1, "luiken": false})

func _alles() -> void:
	_hier = 1
	# de grond: lichte straten
	for y in range(M.KADE, M.RAND + 8): for x in B:
		_z(x, y, T.VLOER, 0 if y == M.KADE else 4 if y < M.KADE + 3 else 3 + (1 if Ruis.punt(x / 3, y, 4) < 0.10 else 0))
	# een stukje haven naast het winkeltje
	for y in range(M.KADE, 181): for x in range(0, 27):
		var kant := 25.0 - 0.12 * (y - M.KADE)
		if x < kant and y < 178: _z(x, y, K.ZEE, 3 + (y - M.KADE) / 9 - (2 if Ruis.punt(x / 3, y, 8) > 0.88 else 0))
		elif y >= 178 and y < 181 or x < kant + 2: _z(x, y, T.STEEN, 1 if y == 178 or x < kant + 1 else 3)
	_plein()
	_rijtje(182, [[70, 15, 11, "plat", 0], [86, 12, 13, "pan", 2], [166, 15, 11, "plat", 3], [182, 13, 13, "pan", 1], [196, 14, 10, "plat", 2], [211, 15, 12, "pan", 0], [250, 14, 12, "pan", 3], [264, 12, 10, "plat", 1]])
	for q: Array in [[104, 12, 12, "plat", 1], [117, 13, 10, "pan", 3], [131, 14, 12, "plat", 0]]: _rijtje(180, [q])
	_winkeltje()
	_rijtje(211, [[42, 14, 11, "pan", 1], [57, 13, 12, "plat", 3], [71, 15, 10, "pan", 0], [186, 15, 11, "plat", 0], [202, 13, 12, "pan", 2], [216, 16, 10, "plat", 1], [250, 13, 13, "plat", 2], [263, 14, 11, "pan", 0], [-4, 14, 12, "pan", 2], [10, 10, 10, "plat", 0]])
	_bakker()
	_fontein()
	_markt()
	_rijtje(240, [[42, 15, 12, "plat", 2], [58, 14, 11, "pan", 0], [73, 13, 13, "plat", 1], [87, 15, 11, "pan", 3], [103, 14, 12, "plat", 0], [118, 13, 11, "pan", 2], [132, 14, 12, "plat", 3], [-3, 12, 12, "plat", 1], [9, 11, 11, "pan", 3], [254, 18, 12, "pan", 1]])
	_rijtje(266, [[0, 16, 11, "pan", 0], [17, 15, 10, "plat", 2], [60, 15, 11, "pan", 1], [76, 14, 10, "plat", 0], [112, 16, 11, "plat", 3], [129, 14, 10, "pan", 2], [170, 15, 11, "pan", 0], [186, 14, 10, "plat", 1], [222, 16, 11, "plat", 2], [240, 14, 10, "pan", 3]])
	for q: Array in [[100, 184, 2.0, 11], [160, 183, 2.2, 10], [229, 184, 1.8, 11], [90, 212, 2.4, 9], [181, 212, 2.0, 11], [155, 241, 2.2, 10], [38, 212, 1.6, 9], [236, 212, 2.0, 10], [40, 265, 2.4, 11], [98, 265, 2.2, 10], [152, 265, 2.6, 11], [208, 265, 2.2, 11]]: _boom(q[0], q[1], q[2], q[3])

func _plein() -> void:
	_hier = 1
	for y in range(184, 217): for x in range(88, 156):
		var q := (Vector2(x + 0.5, y + 0.5) - M.FONTEIN) / Vector2(33, 16)
		if q.length() < 1.0: _z(x, y, K.PLAVEI, 2 if fposmod(q.length() * 4.0, 1.0) < 0.75 else 3)

func _fontein() -> void:
	_hier = 1
	var m := M.FONTEIN
	for q: Array in [[14.0, 6.2, 0.0, T.STEEN, 2], [14.0, 6.2, -2.0, T.STEEN, 0], [11.6, 4.6, -2.0, K.ZEE, 2]]:
		for y in range(int(m.y) - 9, int(m.y) + 8): for x in range(int(m.x) - 15, int(m.x) + 16):
			if ((Vector2(x + 0.5, y + 0.5) - m - Vector2(0, q[2])) / Vector2(q[0], q[1])).length() <= 1.0: _z(x, y, q[3], q[4])
	_vak(int(m.x) - 1, int(m.y) - 13, 3, 11, T.STEEN, 1)
	# (het water dat eruit spuit is een los ding: spul.gd)

## Het winkeltje van de goudsmid: klein, geel, met een gestreept luifeltje en een gouden bordje. Het staat los van de andere, vlak aan het water: hier begint het spoor.
func _winkeltje() -> void:
	var w := M.WINKEL
	_huis(w.x - 10, w.y, 20, 13, {"dak": "pan", "diep": 6, "muur": K.GEEL, "ramen": 1, "rijen": 1, "luiken": false})
	licht.pop_back()
	_hier = 1
	for i in 22: for j in 4: _z(w.x - 11 + i, w.y - 11 + j, K.KORAAL if (i / 3) % 2 == 0 else T.STEEN, 2 if (i / 3) % 2 == 0 else 0)
	_vak(w.x - 3, w.y - 7, 6, 7, K.DIEP, 2)
	_vak(w.x + 5, w.y - 7, 4, 3, T.GOUD, 1)

func _bakker() -> void:
	var w := M.BAKKER
	_huis(w.x - 11, w.y, 23, 14, {"dak": "pan", "diep": 6, "muur": T.STEEN, "ramen": 2, "rijen": 1, "luiken": false})
	_hier = 1
	_vak(int(M.PIJP.x) - 2, int(M.PIJP.y), 5, 7, T.POT, 2)
	_vak(int(M.PIJP.x) - 3, int(M.PIJP.y) - 1, 7, 2, T.STEEN, 1)
	_vak(w.x - 2, w.y - 8, 6, 8, T.POT, 5)
	for i in 10: for j in 2: _z(w.x - 4 + i, w.y - 9 + j, T.GOUD if (i / 2) % 2 == 0 else T.STEEN, 2 if (i / 2) % 2 == 0 else 0)

## De markt: kraampjes met gekleurde doeken, op een open stuk.
func _markt() -> void:
	_hier = 1
	for q: Array in [[172, 224, K.KORAAL], [192, 226, K.TEAL], [214, 223, K.OKER], [186, 241, K.LILA], [210, 241, K.KORAAL], [172, 239, K.TEAL], [229, 240, K.BLAUW]]:
		var b := 13
		for j in 5: for i in b: _z(q[0] + i, q[1] - 6 - j, q[2] if (i / 2) % 2 == 0 else T.STEEN, (2 if (i / 2) % 2 == 0 else 0) + (1 if j == 0 else 0))
		for i in [0, b - 1]: _vak(q[0] + i, q[1] - 5, 1, 5, K.HOUT, 4)
		_vak(q[0] + 1, q[1] - 3, b - 2, 3, K.HOUT, 3)
		for i in 5: _z(q[0] + 2 + i * 2, q[1] - 4, [K.KORAAL, K.GRAS, K.OKER, K.LILA, K.GEEL][(i + q[0]) % 5], 2)
