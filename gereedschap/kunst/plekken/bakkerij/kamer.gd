# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bakkerij van binnen: balken, een warme gestucte wand, en een vloer van tegels met meel erop. Het licht komt van twee kanten: van het vuur links, en laag door het raam.
##   Kamer.teken() -> Vel        270 bij 480: de bovenste 120 rijen zijn wat er op een lange telefoon nog boven het beeld zit (BOVEN)
##   Kamer.licht(x, y) -> float  zoveel trappen onder vol licht; ook voor alles wat er los staat
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/bakkerij/maten.gd")
const R := preload("res://plekken/bakkerij/rijen.gd")
const BOVEN := 120

static func licht(x: int, y: int) -> float:
	var vuur := clampf(1.0 - (Vector2(x, y) - M.MOND).length() / 170.0, 0.0, 1.0)
	var t := 2.7 - 1.3 * vuur
	if y < 84: t += minf(1.4, (84 - y) / 50.0)               # onder het dak wordt het donker
	return t

## Het late licht door het raam en de deur, schuin over de vloer naar je toe.
static func _vlek(x: float, y: float) -> bool:
	var s := x + (y - M.GROND) * 0.75
	return y > 274 and y < 318 and s > 116 and s < 214 and absf(s - 164) > 2.0

static func teken() -> Vel:
	var d := Vel.new(270, 360 + BOVEN)
	_wand(d)
	_schoorsteen(d)
	_dak(d)
	_schap(d)
	_vloer(d)
	return d

static func _wand(d: Vel) -> void:
	for y in range(-BOVEN, M.GROND):
		for x in 270:
			var v := Ruis.wolk(x, y * 1.4, 26.0, 7)
			var t := 1 if v < 0.36 else 2 if v < 0.72 else 3
			if Ruis.punt(x, y, 3) > 0.985: t += 1
			d.zet(x, y + BOVEN, R.STUC, t)
	# hier en daar is het stuc eraf, en zie je de stenen
	for q: Array in [[214, 200, 13, 8], [96, 186, 12, 7], [204, 78, 14, 6], [262, 106, 12, 7]]:
		for y in range(q[1] - q[3] - 2, q[1] + q[3] + 3): for x in range(q[0] - q[2] - 2, q[0] + q[2] + 3):
			var r := (Vector2(x + 0.5 - q[0], y + 0.5 - q[1]) / Vector2(q[2], q[3])).length() + (Ruis.vlek(x, y, 4.0, 5) - 0.5) * 0.7
			if r < 0.9 and x < 270: _steen(d, x, y, 3)
			elif r < 1.02 and x < 270: d.zet(x, y + BOVEN, R.STUC, 5)
	# een donkere plint van tegels
	d.blok(0, 226 + BOVEN, 270, M.GROND + BOVEN, R.TEAL, func(x: int, y: int) -> int: return 1 if y == 226 + BOVEN else 6 if posmod(x, 18) == 0 or y == 237 + BOVEN else 4 + (Ruis.heel(x / 18, y / 11, 4) % 2), {"kant": false, "lijn": false})

static func _steen(d: Vel, x: int, y: int, toon: int) -> void:
	var rij := floori(y / 7.0)
	var u := x + (8 if rij % 2 == 0 else 0)
	var voeg := posmod(y, 7) == 6 or posmod(u, 16) == 15
	d.zet(x, y + BOVEN, R.BAKSTEEN, toon + (3 if voeg else Ruis.heel(floori(u / 16.0), rij, 8) % 2) - (1 if posmod(y, 7) == 0 and not voeg else 0))

## De pijp van de oven gaat door het dak.
static func _schoorsteen(d: Vel) -> void:
	for y in range(-BOVEN, 140):
		var half := 24 + (int((y - 104) * 0.4) if y > 104 else 0)
		for x in range(37 - half, 37 + half + 1):
			if x < 0: continue
			_steen(d, x, y, 5 if x == 37 - half else 2 if x > 37 + half - 3 else 3)
		d.zet(37 + half + 1, y + BOVEN, R.STUC, 5)
	d.blok(8, 92 + BOVEN, 66, 98 + BOVEN, R.BLOK, 2, {})

static func _dak(d: Vel) -> void:
	for y in range(-BOVEN, 40): for x in 270:
		var f := posmod(x, 22)
		d.zet(x, y + BOVEN, R.HOUT, 7 if f == 0 else 5 + (1 if Ruis.punt(x, floori(y / 9.0), 3) < 0.2 else 0) - (1 if f == 1 else 0))
	for m: int in [84, 172, 252]:                              # balken die naar ons toe komen
		for y in range(-BOVEN, 40):
			var half := 7 + int((40 - y) / 40.0)
			for x in range(m - half, m + half + 1): if x < 270: d.zet(x, y + BOVEN, R.HOUT, 7 if x == m - half else 2 if x == m + half else 4 + (1 if Ruis.punt(x, floori(y / 13.0), 9) < 0.2 else 0))
	_schoorsteen_top(d)
	d.blok(0, 40 + BOVEN, 270, 54 + BOVEN, R.HOUT, func(x: int, y: int) -> int: return 3 + (1 if Ruis.punt(floori((x + y * 5) / 15.0), y, 6) < 0.22 else 0) - (1 if y < 43 + BOVEN else 0) + (1 if y > 50 + BOVEN else 0), {"kant": false})
	for y in range(54, 60): for x in 270: if y < 57 or (x + y) % 2 == 0: d.tint(x, y + BOVEN, 1)

static func _schoorsteen_top(d: Vel) -> void:
	for y in range(-BOVEN, 40): for x in range(13, 62): _steen(d, x, y, 5 if x == 13 else 3)

## Boven de deur een smalle plank met potten, en aan de balk een rij lepels en een zeef: alleen om naar te kijken.
static func _schap(d: Vel) -> void:
	var o := BOVEN
	for q: Array in [[92, 62], [104, 70], [116, 60]]:         # drie houten lepels
		d.st([[q[0], 54 + o], [q[0], q[1] + o]], 2.0, R.HOUT, 3)
		d.ov(q[0], q[1] + 4 + o, 3.4, 5.0, R.HOUT, 2)
	d.st([[150, 54 + o], [150, 60 + o]], 1.4, R.IJZER, 3)     # een zeef
	d._vorm(Rect2(140, 58 + o, 20, 20), func(q: Vector2) -> bool: return (q - Vector2(150, 68 + o)).length() < 9.5, R.HOUT, 3, {})
	d._vorm(Rect2(140, 58 + o, 20, 20), func(q: Vector2) -> bool: return (q - Vector2(150, 68 + o)).length() < 7.0, R.JUTE, func(x: int, y: int) -> int: return 5 if (x + y) % 2 == 0 else 3, {"kant": false, "lijn": false})
	for i in 5:                                                # een streng koren
		d.st([[182 + i * 3, 54 + o], [178 + i * 5, 74 + o]], 1.4, R.RIET, 3)
		d.ov(177 + i * 5.2, 76 + o, 2.2, 5.0, R.GOUD, 3)
	d.blok(181, 60 + o, 199, 63 + o, R.KORAAL, 3, {})
	d.blok(222, 99 + o, 270, 103 + o, R.HOUT, 2, {})          # de plank met potten
	for q: Array in [[229, 13, 8, R.PETROL], [243, 17, 9, R.KORAAL], [259, 12, 10, R.OKER]]:
		d.blok(q[0] - q[2] / 2.0 - 1, 99 - q[1] + o, q[0] + q[2] / 2.0 + 1, 99 + o, q[3], 3, {"rond": 2.0})
		d.blok(q[0] - q[2] / 2.0, 97 - q[1] + o, q[0] + q[2] / 2.0, 100 - q[1] + o, R.HOUT, 2, {})

static func _vloer(d: Vel) -> void:
	for y in range(M.GROND, 360):
		var diep := (y - M.GROND) / 112.0
		var rij := floori(pow(diep, 0.8) * 7.0)
		var volgende := floori(pow((y + 1 - M.GROND) / 112.0, 0.8) * 7.0)
		var breed := 30.0 + diep * 16.0
		for x in 270:
			var u := (x - 135) / breed + (0.5 if rij % 2 == 0 else 0.0) + 20.0
			var k := floori(u)
			var t := 1 + Ruis.heel(k, rij, 31) % 3
			if volgende != rij or (u - k) * breed < 1.0: t = 5
			elif Ruis.vlek(x * 0.7, y * 2.0, 5.0, 9) > 0.80: t += 1
			d.zet(x, y + BOVEN, R.TEGELS, t)
	# meel op de vloer, het meest bij de tafel en bij de zak
	for q: Array in [[132, 292, 64, 10], [40, 312, 38, 7], [222, 330, 34, 7], [96, 340, 40, 8]]:
		for yy in range(q[1] - q[3], q[1] + q[3] + 1): for x in range(maxi(0, q[0] - q[2]), mini(270, q[0] + q[2] + 1)):
			var r := (Vector2(x + 0.5 - q[0], yy + 0.5 - q[1]) / Vector2(q[2], q[3])).length() + (Ruis.vlek(x * 1.0, yy * 2.6, 7.0, 13) - 0.5) * 0.9
			if r < 0.55 or r < 0.95 and (x + yy) % 2 == 0: d.zet(x, yy + BOVEN, R.DEEG, 1 + (1 if Ruis.vlek(x * 0.8, yy * 3.0, 6.0, 4) > 0.55 else 0))
	for yy in range(270, 320): for x in 270: if _vlek(x, yy): d.tint(x, yy + BOVEN, -1)

## Zoveel donkerder is het onder en achter wat er staat (alleen op de vloer).
static func schaduw(x: int, y: int) -> float:
	if y < M.GROND: return 0.0
	var p := Vector2(x + 0.5, y + 0.5)
	if x < M.OVEN.end.x + 4 and y < 263: return 2.0
	if x > M.TAFEL.position.x - 2 and x < M.TAFEL.end.x + 4 and y > 262 and y < 291: return 2.0
	if x > M.KIST.position.x - 5 and y > 296 and y < 315: return 1.0
	if ((p - Vector2(M.ZAK)) / Vector2(24, 4)).length() < 1.0: return 1.0
	return 0.0
