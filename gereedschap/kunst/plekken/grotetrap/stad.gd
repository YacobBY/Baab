# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/dak/stad.gd"
## Wat je tussen de leuningen door ziet: links de daken van de stad, rechts de kade van de haven, met een paar bootjes. Dezelfde huizen als vanaf het dak (plekken/dak/stad.gd).
##   Stad.beeld(nacht) -> Image       270 x 360, leeg waar geen stad is; 's nachts al donker, met een enkel raam waar licht brandt
##   Stad.bootje({"nr": 0, "nacht": true})      een bootje met zijn zeilen opgerold: er staat dus geen letter op. 's Nachts brandt zijn lantaarn. Voetpunt: midden op de waterlijn
## Alles telt y vanaf de einder.
const M := preload("maten.gd")
const BOVEN := -40                     ## rij 0 van dit doek
const HOOG := 170
const DAGNEVEL := Color("#F6E6D6")

func _z(x: int, y: int, rij: Array, toon: int) -> void:
	d.zet(x, y - BOVEN, rij, toon + _hier)
	if x >= 0 and x < B and y >= BOVEN and y < BOVEN + HOOG: ver[(y - BOVEN) * B + x] = _nevel

static func beeld(nacht: bool) -> Image:
	var s := new()
	s.d = Doek.new(B, HOOG)
	s.ver.resize(B * HOOG)
	s._teken()
	var los: Image = s.d.klaar(func(_x: int, _y: int) -> float: return 2.0 if nacht else 0.0)
	var uit := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	for y in HOOG:
		for x in B:
			var c := los.get_pixel(x, y)
			if c.a == 0.0: continue
			if nacht: c = Color(c.r * 0.22 + 0.05, c.g * 0.26 + 0.05, c.b * 0.46 + 0.11)
			else: c = c.lerp(DAGNEVEL, s.ver[y * B + x])
			if y + BOVEN + M.EINDER < 360: uit.set_pixel(x, y + BOVEN + M.EINDER, c)
	if nacht:                                                    # hier en daar slaapt er nog iemand niet
		for i in s.licht.size():
			if i % 7 != 3: continue
			var q := Vector2i(s.licht[i][0], s.licht[i][1] + M.EINDER)
			if q.x > 1 and q.x < 268 and q.y < 358: for k in 3: for m in 2: uit.set_pixel(q.x - 1 + m, q.y - 1 + k, Palet.LICHT_D if k else Palet.LICHT)
	return uit

func _teken() -> void:
	_nevel = 0.20
	_hier = 1
	# links: de stad, die naar je toe lager wordt
	for y in range(8, HOOG + BOVEN): for x in range(0, 96): _z(x, y, OKER, 3)
	var muren: Array = [T.MUUR, ROZE, T.STEEN, OKER]
	for r: Array in [[14, 11, 3, 13, 0.30], [27, 12, 4, 14, 0.18], [41, 13, 5, 16, 0.08], [57, 15, 6, 18, 0.0], [76, 16, 7, 20, 0.0], [96, 17, 8, 22, 0.0]]:
		_nevel = r[4]
		var x := -4 + Ruis.heel(r[0], 1, 4) % 7
		var i := 0
		while x < 96:
			i += 1
			var breed: int = r[3] + Ruis.heel(i, r[0], 6) % 5 - 1
			_huis(x, r[0], breed, r[1] + Ruis.heel(i, r[0], 8) % 4 - 1, {"muur": muren[Ruis.heel(i, r[0], 9) % 4], "dak": "pan" if Ruis.heel(i, r[0], 7) % 3 == 0 else "plat", "diep": r[2], "ramen": 2, "rijen": 1})
			x += breed + 1
			if Ruis.heel(i, r[0], 10) % 4 == 0:
				_boom(x + 2, r[0], 2.0, 11)
				x += 4
	# rechts: de kade, met een paar pakhuizen erachter
	_nevel = 0.0
	_hier = 1
	for y in range(50, HOOG + BOVEN): for x in range(174, B): _z(x, y, T.STEEN if y < 58 else OKER, 0 if y == 50 else 3 if y == 51 else 2 if y < 58 else 3)
	for x: int in [184, 202, 222, 244]: for y in range(45, 52): for k in 2: _z(x + k, y, R.HOUT, 3 if k else 5)
	for q: Array in [[176, 74, 15, 12], [193, 73, 17, 13], [212, 74, 16, 12]]: _huis(q[0], q[1], q[2], q[3], {"dak": "pan" if q[0] % 2 else "plat", "muur": muren[q[0] % 4], "diep": 5, "ramen": 2, "rijen": 1})

## Een bootje dat ligt te dobberen: een gekleurde romp, een mast met een opgerold zeil, en bovenin een lantaarn.
static func bootje(p := {}) -> Art.Plaat:
	var nr: int = p.get("nr", 0)
	var klein := nr == 2
	var img := Image.create_empty(34, 40, false, Image.FORMAT_RGBA8)
	var zet := func(x: int, y: int, k: Color) -> void: if Rect2i(0, 0, 34, 40).has_point(Vector2i(x + 16, y + 34)): img.set_pixel(x + 16, y + 34, k)
	var romp: Array = [Palet.ROOD, Palet.BLAUW, Palet.MINT][nr]
	var half := 8 if klein else 11
	var hoog := 5 if klein else 7
	var mast := 20 if klein else 28
	for y in range(-mast, -hoog + 1): zet.call(0, y, R.HOUT[4]); if not klein: zet.call(1, y, R.HOUT[2])
	for x in range(-half + 2, half - 2):                         # het zeil, opgerold langs de giek
		for j in 3: zet.call(x, -hoog - 5 + j + (1 if absi(x) > half - 4 else 0), R.LAKEN[[1, 3, 5][j] + (1 if posmod(x, 4) == 0 else 0)])
	for kant: int in [-1, 1]:                                     # het touw naar de top
		for k in mast - hoog - 2: zet.call(kant * roundi((half - 1.0) * (1.0 - k / float(mast - hoog - 2))), -hoog - k, R.LAKEN[4])
	for y in range(-hoog, 1):
		var w := half - maxi(0, int((y + hoog) * 0.7)) + (1 if y == -hoog else 0)
		for x in range(-w, w + 1): zet.call(x, y, R.HOUT[2] if y == -hoog else Color("#FFF4DC") if y == -hoog + 2 else romp[1 + (1 if x < w * 0.4 else 0) + (1 if x < -w * 0.4 else 0) + (1 if y > -2 else 0)])
	if p.get("nacht", false):
		for y in range(-9, 10): for x in range(-9, 10):
			var a := snappedf(0.6 * pow(maxf(0.0, 1.0 - Vector2(x, y).length() / 9.0), 1.2) + (0.03 if (x + y) & 1 else -0.03), 0.1)
			var q := Vector2i(x + 16, y - mast + 34)
			if a > 0.0 and Rect2i(0, 0, 34, 40).has_point(q): img.set_pixelv(q, Color(Palet.LICHT_D, a) if img.get_pixelv(q).a == 0.0 else img.get_pixelv(q).lerp(Palet.LICHT_D, a))
		for y in 3: for x in 3: zet.call(x - 1, y - mast - 1, Palet.LICHT)
	else: for y in 3: for x in 3: zet.call(x - 1, y - mast - 1, R.KOPER[3] if y != 1 or x != 1 else R.LAKEN[2])
	for x in range(-half, half): if posmod(x, 3) != 0: img.set_pixel(x + 16, 35, Color(R.STREEP[3], 0.6))      # zijn spiegeling
	return Art.Plaat.new(img, -16, -34)
