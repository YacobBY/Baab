# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles om de voordeur heen: de lucht, het dak, de muur, de straat, en wat er staat en hangt.  Gevel.achter(d) tekent wat achter de deur hoort, Gevel.voor(d) wat ervoor staat;
## d is een Doek van BREED bij HOOG.
const Doek := preload("res://beeld1/doek.gd")
const Groen := preload("res://beeld1/groen.gd")
const R := preload("res://beeld1/rijen.gd")
const Ruis := preload("res://kern/ruis.gd")

const BREED := 270
const HOOG := 600
const MIDDEN := 135.0
const DAKRAND := 92
const GROND := 447                   ## hier raakt de muur de straat
const EINDER := 335.0                ## zo hoog kijken we: hier lopen de voegen van de straat naartoe, en hier ligt straks de zee

const LUCHT: Array = [Color("#7F9BDD"), Color("#93ABE4"), Color("#ACBBEA"), Color("#C6C8EC"), Color("#DFD2E8"), Color("#F3D9DE"), Color("#FDE1D0"), Color("#FFEAC6")]

static func achter(d: Doek) -> void:
	_lucht(d)
	_muur(d)
	_dak(d)

static func voor(d: Doek) -> void:
	_straat(d)
	_muizendeur(d)
	_lamp(d)
	_citroenboom(d)
	_klimmer(d)
	_meeuw(d)

# ------------------------------------------------------------------ lucht, dak en muur

static func _lucht(d: Doek) -> void:
	for y in DAKRAND + 6:
		for x in BREED: d.kleur(x, y, LUCHT[clampi(Doek.trap(float(y) / (DAKRAND + 4) * (LUCHT.size() - 1), x, y), 0, LUCHT.size() - 1)])
	for i in 13:                                            # de laatste sterren
		var p := Vector2i(Ruis.heel(i, 5, 2) % BREED, 3 + Ruis.heel(i, 6, 2) % 40)
		d.kleur(p.x, p.y, LUCHT[7])
		if i % 4 == 0: for q: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: d.kleur(p.x + q.x, p.y + q.y, LUCHT[clampi(2 + p.y / 12, 0, 5)])
	for w: Array in [[186, 47, 58], [22, 62, 44], [118, 30, 34], [262, 70, 40]]: _wolk(d, w[0], w[1], w[2])

## Een wolkje met een platte onderkant, roze van de zon die nog moet komen.
static func _wolk(d: Doek, x: int, y: int, breed: int) -> void:
	for py in range(y - breed / 3, y + 1):
		for px in range(x - breed, x + breed):
			var vol := -9.0
			for i in 5:
				var t := (i + 0.5) / 5.0
				var straal := breed * (0.08 + 0.12 * sin(t * PI) + 0.05 * Ruis.punt(i, x, 1))
				vol = maxf(vol, 1.0 - Vector2(px - x - breed * (t - 0.5), (py - y + straal * 0.5) * 1.3).length() / straal)
			if vol > 0.0: d.kleur(px, py, Color("#E9C9DF") if py > y - 2 else Color("#FFF1EA") if vol > 0.34 or py < y - breed / 9 else Color("#FADADF"))

static func _dak(d: Doek) -> void:
	# de kopse kanten van een rij dakpannen, en een witte kroonlijst eronder
	for k in range(-1, 24):
		var m := k * 12 + 5
		d.vorm(Rect2i(m - 6, DAKRAND - 7, 13, 14), R.DAK, func(x: int, y: int) -> bool:
			var u := x - m
			return absi(u) <= 5 and y >= DAKRAND - 7 + absi(u) / 3 and Vector2(u, maxf(0.0, y - DAKRAND) * 1.1).length() <= 5.6,
			func(x: int, y: int) -> int: return (-1 if x - m in [1, 2, 3] else 0 if x > m - 3 else 1) + (1 if y > DAKRAND + 2 else 0))
	d.vul(Rect2i(0, DAKRAND + 5, BREED, 11), R.STEEN, func(_x: int, y: int) -> int: return [2, 0, -1, 0, 1, 0, -1, 0, 1, 2, 3][y - DAKRAND - 5])

static func _muur(d: Doek) -> void:
	d.vul(Rect2i(0, DAKRAND + 6, BREED, GROND - DAKRAND - 6), R.MUUR, func(x: int, y: int) -> int: return 1 if y < DAKRAND + 21 else 0)
	# hier en daar een veeg van het pleisteren, en twee plekken waar het eraf viel: daar zie je de bakstenen
	for i in 46:
		var x0 := Ruis.heel(i, 1, 11) % BREED
		var y0 := DAKRAND + 26 + Ruis.heel(i, 2, 11) % (GROND - DAKRAND - 48)
		for x in range(x0, x0 + 5 + Ruis.heel(i, 3, 11) % 10): d.tint(x, y0 + (x - x0) / 7, 1 if i % 3 else -1)
	for q: Array in [[222, 352, 13, 10, 3], [18, 196, 11, 8, 8]]: _baksteen(d, q[0], q[1], q[2], q[3], q[4])
	for x: int in [106, 161]: d.stempel(x, 152, [".i.", "iki", "iji", ".j.", ".j.", ".j.", ".j.", ".j.", ".j."], {"i": [R.IJZER, 4], "j": [R.IJZER, 3], "k": [R.IJZER, 0]})      # hier hangt het bord aan
	d.vul(Rect2i(0, GROND - 13, BREED, 13), R.STEEN, func(x: int, y: int) -> int:
		var j := y - GROND + 13
		var k := posmod(x + 9, 31)
		return -1 if j == 0 else 3 if j == 12 or k == 0 else 0 if k == 1 else 1)

static func _baksteen(d: Doek, cx: int, cy: int, rx: int, ry: int, zaad: int) -> void:
	var in_ := func(x: int, y: int) -> bool: return Vector2(float(x - cx) / rx, float(y - cy) / ry).length() + (Ruis.vlek(x, y * 1.4, 6.0, zaad) - 0.5) * 0.9 < 0.9
	for y in range(cy - ry * 2, cy + ry * 2):
		for x in range(cx - rx * 2, cx + rx * 2):
			if not in_.call(x, y):
				if in_.call(x, y - 1) or in_.call(x - 1, y): d.tint(x, y, -1)          # de rand van het pleister vangt licht
				continue
			var rij := floori(y / 5.0)
			var u := posmod(x + (6 if rij % 2 else 0), 12)
			var voeg := posmod(y, 5) == 4 or u == 11
			var schaduw := 1 if not in_.call(x, y - 1) or not in_.call(x + 1, y) else 0
			d.zet(x, y, R.MUUR if voeg else R.DAK, (2 if voeg else -1 + Ruis.heel(floori((x + (6 if rij % 2 else 0)) / 12.0), rij, zaad) % 2) + schaduw)

# ------------------------------------------------------------------ straat

## De steen onder een pixel van de straat, in perspectief: (nummer in de rij, rij).
static func _tegel(x: int, y: int) -> Vector2i:
	var v := 112.5 / (y + 0.5 - EINDER)
	var rij := int((1.0 - v) / 0.078)
	var u := (x + 0.5 - MIDDEN) * v / 41.0 + (0.5 if rij % 2 else 0.0) + 50.0
	var k := floori(u)
	if u - k < Ruis.punt(k, rij, 7) * 0.34: k -= 1
	return Vector2i(k, rij)

static func _straat(d: Doek) -> void:
	d.vul(Rect2i(0, GROND, BREED, HOOG - GROND), R.VLOER, func(x: int, y: int) -> int:
		var ik := _tegel(x, y)
		if _tegel(x + 1, y) != ik or _tegel(x, y + 1).y != ik.y: return 2
		if y > GROND and _tegel(x, y - 1).y != ik.y: return -1
		return [0, 0, 1, 0, -1][Ruis.heel(ik.x, ik.y, 4) % 5])

# ------------------------------------------------------------------ wat er staat en hangt

## Een deurtje voor de muizen: de grote deur in het klein.
static func _muizendeur(d: Doek) -> void:
	var m := 242.0
	var boog := 426
	for y in range(415, GROND):
		for x in range(231, 253):
			var a := 7.0 - (Vector2(x + 0.5 - m, y + 0.5 - boog).length() if y < boog else absf(x + 0.5 - m))
			if a <= -3.0: continue
			if a <= 1.0: d.zet(x, y, R.STEEN, 4 if a <= -2.0 else 0 if a <= 0.0 else 5)
			elif y < boog - 1 and a > 2.0: d.kleur(x, y, R.GLAS[4 if a < 3.0 else 2 if y < boog - 3 else 1])
			else: d.zet(x, y, R.DEUR, 3 if x in [241, 242] and y > boog + 1 else 0 if a < 3.0 or y <= boog + 1 or y in [boog + 10, boog + 11] else 1)
	d.stempel(245, 435, ["ab", "bc"], {"a": [R.GOUD, -2], "b": [R.GOUD, 0], "c": [R.GOUD, 3]})
	d.vul(Rect2i(232, GROND - 2, 20, 5), R.STEEN, func(_x: int, y: int) -> int: return -1 if y < GROND else 3)

## Een scheepslamp aan de muur.
static func _lamp(d: Doek) -> void:
	d.stempel(26, 222, ["......iiii......", ".....ijjjji.....", "....ijjjjkki....", "...ijjjjjjkki...", "..ijjjjjjjjkki..", ".iiiiiiiiiiiiii.", "..gggggggggGGG..", "...g........g...", "...g........g...", "...g........g...", "...g........g...", "...g........g...",
		"...g........g...", "...g........g...", "...g........g...", "...g........g...", "..gggggggGGGGG..", "...iiiiiiiiii...", ".....ijjkki.....", "......iiii......"],
		{"i": [R.IJZER, 3], "j": [R.IJZER, 1], "k": [R.IJZER, -1], "g": [R.GOUD, 1], "G": [R.GOUD, 2]})
	for y in range(229, 238):
		for x in range(30, 38):
			var r := Vector2((x + 0.5 - 34.0) / 4.6, (y + 0.5 - 233.5) / 5.2).length()
			d.kleur(x, y, R.GLAS[0 if r < 0.45 else 1 if r < 0.75 else 2 if r < 0.95 else 3])
	for y in range(229, 238): for x: int in [32, 35]: if absi(y - 233) > 2: d.zet(x, y, R.GOUD, 1)

static func _citroenboom(d: Doek) -> void:
	for y in range(449, 463):
		for x in range(0, 46): if Vector2((x + 0.5 - 21.0) / 23.0, (y + 0.5 - 456.0) / 5.4).length() < 1.0: d.tint(x, y, 1)
	d.vorm(Rect2i(8, 414, 40, 48), R.POT, func(x: int, y: int) -> bool: return y >= 418 and absf(x + 0.5 - 27.0) < 16.0 - (y - 418) * 0.12 and y < 459 - pow(absf(x + 0.5 - 27.0) / 11.0, 2.0) * 3.0,
		func(x: int, y: int) -> int: return (2 if x < 17 else 1 if x < 26 else 0 if x < 34 else -1 if x < 38 else 0) + (1 if y < 421 else 0))
	d.vorm(Rect2i(6, 405, 42, 19), R.POT, func(x: int, y: int) -> bool:
			var u := pow((x + 0.5 - 27.0) / 19.0, 2.0)
			return u < 1.0 and y >= 412 - 4.0 * sqrt(1.0 - u) and y < 418 + 4.0 * sqrt(1.0 - u),
		func(x: int, _y: int) -> int: return 1 if x < 17 else 0 if x < 30 else -1)
	for y in range(409, 416):
		for x in range(9, 45): if Vector2((x + 0.5 - 27.0) / 16.5, (y + 0.5 - 412.0) / 3.0).length() < 1.0: d.zet(x, y, R.POT, 4 if y < 412 else 3)
	for y in range(374, 412):
		var k := 24 + (1 if y < 392 else 0)
		for x in range(k, k + 5): d.zet(x, y, R.POT, 5 if x == k else 4 if x < k + 3 else 2 if (x + y / 5) % 3 else 3)
	Groen.bos(d, [[27, 346, 25, 25], [14, 356, 16, 17], [40, 354, 15, 18], [29, 332, 19, 17], [26, 322, 12, 11]], Groen.BLAD, R.GROEN, {"zaad": 3, "vol": true, "kaal": 0.16})
	for q: Array in [[9, 341], [26, 327], [39, 344], [18, 358], [33, 366], [40, 330], [5, 357]]:
		d.stempel(q[0], q[1], [".kkk..", "kaabk.", "aaabbk", "abbbck", "kbbcck", ".kkkk."], {"a": [R.CITROEN, -2], "b": [R.CITROEN, -1], "c": [R.CITROEN, 1], "k": [R.GROEN, 4]})

## Een bougainville langs de rechterkant, om de plek van het rechter raampje heen.
static func _klimmer(d: Doek) -> void:
	for y in range(280, GROND + 1):
		var x0 := roundi(263.0 + sin(y * 0.055) * 2.4)
		for x in range(x0, x0 + 4): d.zet(x, y, R.POT, 5 if x == x0 else 3 if x == x0 + 2 else 4)
	for q: Array in [[216, 212, 20, -0.12, 1], [230, 214, 24, 0.05, 2], [249, 280, 32, 0.05, 3], [261, 290, 34, 0.12, 4]]: Groen.rank(d, q[0], q[1], q[2], q[3], q[4])
	var bol := [[274, 116, 30, 25], [252, 121, 19, 14], [236, 124, 10, 8], [270, 160, 17, 28], [258, 192, 24, 17], [236, 201, 20, 15], [221, 208, 13, 10], [254, 220, 23, 20], [266, 250, 17, 26], [254, 272, 13, 17]]
	Groen.bos(d, bol, Groen.BLAD, R.GROEN, {"zaad": 4, "toon": 1, "vol": true})
	Groen.bos(d, bol, Groen.BLOEM, R.BLOEM, {"zaad": 24, "stap": 4.2, "kaal": 0.40, "steil": 2.4, "krimp": 0.08, "hart": [R.CITROEN, -1]})
	for q: Array in [[256, 454], [248, 461], [262, 466], [234, 458], [221, 452], [267, 481], [251, 478]]: d.stempel(q[0], q[1], ["ab", ".b"] if int(q[0]) % 2 else ["ab"], {"a": [R.BLOEM, -1], "b": [R.BLOEM, 1]})      # gevallen

## Een meeuw op de dakrand (alleen op een telefoon te zien).
static func _meeuw(d: Doek) -> void:
	d.stempel(63, DAKRAND - 25, [".....rrr........", "....rwwwr.......", "...rwwwwwr......", "...rwwkwwr......", "ooorwwwwwr......", ".oorwwwwwwrrr...", "...rwwwgggggwr..", "...rwwggGGGGGGr.", "...rswwgGGGGGGkr", "....rswwwggggkkr", ".....rsswwwsrrr.", "......rorrorr...", ".......o..o.....", "......oo.oo....."],
		{"w": [R.STEEN, -3], "s": [R.STEEN, 2], "r": [R.STEEN, 5], "k": [R.IJZER, 4], "g": [R.IJZER, -1], "G": [R.IJZER, 0], "o": [R.CITROEN, 1]})
