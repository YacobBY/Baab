# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/dak/stad.gd"
## De stad onder aan de heuvel, heel klein: de haven met de rots van de toren, en rijen huizen naar je toe. De huizen zijn die van het dak (plekken/dak/stad.gd).
##   Stadje.teken() -> Image      B breed en H hoog; plak hem op rij BOVENRIJ van de plek
const BOVENRIJ := 168                  ## rij 0 van het doek
const VANAF := 190                     ## links hiervan staat de tuinmuur ervoor

static func teken() -> Image:
	var s := new()
	s._stadje()
	return s.d.klaar(func(_x: int, _y: int) -> float: return 0.0)

## Een rij van de plek -> de rij waar _z, _huis en _boom mee rekenen.
static func _r(y: int) -> int: return y - BOVENRIJ + TOP

func _stadje() -> void:
	d = Doek.new(B, H)
	ver.resize(B * H)
	# de haven: een pier met de rots van de toren, en de kade ervoor
	_hier = 1
	for q: Array in [[240, 201, 17, 5], [228, 203, 6, 4], [254, 203, 7, 4], [234, 204, 6, 4], [247, 204, 6, 3], [241, 205, 5, 3]]: _rots(q[0], q[1], q[2], q[3])
	for y in range(206, 212): for x in range(VANAF, B): _z(x, _r(y), T.STEEN, 0 if y == 206 else 2 if y == 207 else 1)
	for y in range(212, BOVENRIJ + H): for x in range(VANAF, B): _z(x, _r(y), T.GROEN if Ruis.vlek(x * 1.3, y * 2.0, 7.0, 5) > 0.45 else OKER, 3)
	var muren: Array = [T.MUUR, ROZE, T.STEEN, OKER]
	for q: Array in [[189, 13, 11, "pan", 0], [201, 11, 9, "plat", 1], [213, 13, 12, "pan", 3], [227, 12, 9, "plat", 2], [240, 13, 11, "pan", 1], [254, 12, 10, "plat", 0], [265, 10, 12, "pan", 3]]: _rijtje(q, 220, muren, 3)
	for q: Array in [[194, 14, 10, "plat", 3], [209, 13, 12, "pan", 2], [223, 15, 10, "plat", 0], [239, 13, 11, "plat", 1], [253, 15, 12, "pan", 0]]: _rijtje(q, 234, muren, 4)
	for q: Array in [[188, 15, 12, "pan", 1], [204, 16, 11, "plat", 0], [221, 14, 12, "pan", 3], [236, 17, 11, "plat", 2], [254, 18, 12, "pan", 1]]: _rijtje(q, 249, muren, 4)
	for q: Array in [[207, 221, 2.0, 10], [238, 221, 1.8, 9], [222, 235, 2.0, 11], [252, 236, 2.2, 10], [203, 250, 2.2, 11], [235, 250, 2.0, 12]]: _boom(q[0], _r(q[1]), q[2], q[3])
	_tentje(241, 238)
	_bootje(216, 182)
	_bootje(262, 176)

func _rijtje(q: Array, voet: int, muren: Array, diep: int) -> void:
	_huis(q[0], _r(voet), q[1], q[2], {"dak": q[3], "muur": muren[q[4]], "diep": diep, "ramen": 2, "rijen": 1})

## Op een van de daken staat de hut van Rana: een laken met blauwe strepen.
func _tentje(x: int, y: int) -> void:
	_hier = 1
	for i in 7: for j in 4: _z(x + i, _r(y - j), R.STREEP if i % 3 == 1 else R.LAKEN, 3 if i % 3 == 1 else 0)
	for j in 6: _z(x - 1, _r(y - j), R.HOUT, 4); _z(x + 7, _r(y - j), R.HOUT, 4)

## Een ronde steen: rechtsboven licht.
func _rots(cx: int, cy: int, rx: int, ry: int) -> void:
	for y in range(cy - ry, mini(cy + ry, 206) + 1):
		for x in range(cx - rx, cx + rx + 1):
			var q := Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry)
			if q.length() > 1.0: continue
			var zon := q.dot(Vector2(0.5, -0.85))
			_z(x, _r(y), T.STEEN, 1 if zon > 0.45 else 3 if zon > -0.1 else 4)

## Een zeilbootje op zee, heel klein. Voetpunt: midden op de waterlijn.
func _bootje(x: int, y: int) -> void:
	_hier = 0
	for j in 7: for i in range(-1, 4 - j / 2): _z(x + i, _r(y - 3 - j), T.STEEN, 3 if i == -1 else 0 if j % 3 else 1)
	for i in range(-3, 5): _z(x + i, _r(y - 2), T.DAK, 3)
	for i in range(-2, 4): _z(x + i, _r(y - 1), T.DAK, 4)
	for i in range(-3, 4): _z(x + i, _r(y), T.STEEN, 0)
