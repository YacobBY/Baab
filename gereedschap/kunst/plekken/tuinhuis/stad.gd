# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/dak/stad.gd"
## De stad beneden, vanaf de heuvel gezien: de haven met de kade, en daarvoor de daken, die naar je toe steeds groter worden. Dezelfde huizen als vanaf het dak (plekken/dak/stad.gd), op een
## andere plek. Overdag met een beetje nevel van zee, 's nachts donker: daar gaat een letter pas aan als het kind hem schrijft (stad in tuinhuis.json).
##   Stad.plaat({"nacht": true})      los, want een bootje dat binnenvaart verdwijnt erachter
## Alles telt y vanaf de einder.
const Eigen := preload("res://plekken/tuinhuis/lucht.gd")
const BOVEN := -8                      ## rij 0 van dit doek
const HOOG := 160
const DAGNEVEL := Color("#CFE4EC")

static func plaat(p := {}) -> Art.Plaat:
	var s := new()
	s._bouw()
	var nacht: bool = p.get("nacht", false)
	var img: Image = s.d.klaar(func(_x: int, _y: int) -> float: return 2.0 if nacht else 0.0)
	for y in HOOG:
		for x in B:
			var c := img.get_pixel(x, y)
			if c.a == 0.0: continue
			if nacht: img.set_pixel(x, y, _rond(Color(c.r * 0.20 + 0.045, c.g * 0.245 + 0.045, c.b * 0.44 + 0.105), 9))      # daar beneden brandt niets
			else: img.set_pixel(x, y, _rond(c.lerp(DAGNEVEL, s.ver[y * B + x]), 13))
	return Art.Plaat.new(img, 0, BOVEN + Eigen.EINDER)

## Ver weg zie je geen fijne verschillen, en alle dingen van een plek samen mogen maar 256 kleuren hebben.
static func _rond(c: Color, stap: int) -> Color: return Color8(mini(255, roundi(c.r8 / float(stap)) * stap), mini(255, roundi(c.g8 / float(stap)) * stap), mini(255, roundi(c.b8 / float(stap)) * stap))

func _z(x: int, y: int, rij: Array, toon: int) -> void:
	d.zet(x, y - BOVEN, rij, toon + _hier)
	if x >= 0 and x < B and y >= BOVEN and y < BOVEN + HOOG: ver[(y - BOVEN) * B + x] = _nevel

func _bouw() -> void:
	d = Doek.new(B, HOOG)
	ver.resize(B * HOOG)
	_nevel = 0.24
	_pier()
	_kade()
	_hier = 1
	for y in range(38, HOOG + BOVEN): for x in range(0, B): _z(x, y, OKER, 3)
	var muren: Array = [T.MUUR, OKER, ROZE, T.STEEN]
	for r: Array in [[44, 7, 3, 11, 0.24], [53, 7, 3, 12, 0.12], [62, 8, 3, 13, 0.12], [74, 10, 4, 15, 0.0], [90, 12, 5, 18, 0.0], [110, 14, 6, 22, 0.0], [134, 15, 7, 24, 0.0]]:
		_nevel = r[4]
		var x := -6 + Ruis.heel(r[0], 1, 4) % 7
		var i := 0
		while x < B:
			i += 1
			var breed: int = r[3] + Ruis.heel(i, r[0], 6) % 5 - 1
			_huis(x, r[0], breed, r[1] + Ruis.heel(i, r[0], 8) % 3 - (1 if i % 4 == 0 else 0), {"muur": muren[Ruis.heel(i, r[0], 9) % 4], "dak": "pan" if Ruis.heel(i, r[0], 7) % 3 == 0 else "plat", "diep": r[2], "ramen": 2, "rijen": 1})
			x += breed + 1
			if Ruis.heel(i, r[0], 10) % 5 == 0:                      # een steegje met een boom erin
				_boom(x + 2, r[0], 1.8 + r[1] * 0.05, 9 + int(r[1]) / 2)
				x += 4
	_nevel = 0.12
	_trap()

## De kade langs de haven, met steigers waar de bootjes tussen liggen (boot.lig in tuinhuis.json).
func _kade() -> void:
	_hier = 1
	for y in range(31, 39): for x in range(38, B): _z(x, y, T.STEEN, 0 if y == 31 else 3 if y == 32 else 2)
	for x: int in [51, 75, 99, 123, 147, 171, 199, 223, 247]: for y in range(27, 32): for k in 2: _z(x + k, y, R.HOUT, 3 if k else 5)

## De grote trap, midden in de stad, met een deur eronder: daar gaat het later verder. In de laatste nacht glimt die deur (`trapdeur`).
const TRAP := Vector2i(216, 58)        ## het midden, en de stoep
func _trap() -> void:
	_hier = 1
	for i in 9:
		var half := 9 - i / 2
		for k in 2: for x in range(-half, half + 1): _z(TRAP.x + x, TRAP.y - 1 - i * 2 - k, T.STEEN, (3 if k == 0 else 0) + (1 if x < -half + 2 else 0))
	for y in range(TRAP.y - 9, TRAP.y): for x in range(-4, 5):
		if y < TRAP.y - 6 and absi(x) > 2 + (y - TRAP.y + 9): continue
		_z(TRAP.x + x, y, T.STEEN if absi(x) == 4 or y == TRAP.y - 9 else T.DEUR, 1 if absi(x) == 4 or y == TRAP.y - 9 else 4)

## De pier met de vuurtoren, links in het beeld.
func _pier() -> void:
	_hier = 1
	for y in range(24, 40): for x in range(0, 44): if x < 44 - maxi(0, 32 - y): _z(x, y, T.STEEN, 1 if y < 26 else 3)

const KLEIN := {
	"taa": ["..L.L..", ".......", "g.....g", "gg...gg", ".ggggg."],
	"waaw": [".ggg", ".g.g", ".ggg", "...g", "..gg", "gg.."],
	"daal": [".gg.", "..gg", "...g", "..gg", "ggg."],
	"jaa": ["...ggg", "..g...", "...gg.", "g....g", ".gggg.", "......", "..L.L."],
}
## Een letter op een huis die net wakker werd, voor alle acht. De vier van verhaal 1 zijn precies die van het dak.
static func letterlicht(p := {}) -> Art.Plaat:
	return _licht(KLEIN.get(p.get("wie", "baa"), MINI.get(p.get("wie", "baa"), [])), p.get("beeld", 0))

static func _licht(rijen: Array, k: int) -> Art.Plaat:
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
	return Art.Plaat.new(img, -M.x, -M.y)
