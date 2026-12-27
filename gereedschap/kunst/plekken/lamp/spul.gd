# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de lamp los staat: de spijlen van het glas, de lamp met haar hart van glas, het wiel eronder, de kan met olie, de leuning die naar beneden loopt, en het nest van Qamar op het dak.
## Alles staat op het doek waar het op de plek ook staat (maten.gd). De ruitjes van het wiel zijn hier donker: hun kleur, en hoe ze ronddraaien, tekent het spel (spel/plekken/lamp/lampwiel.gd).
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const M := preload("res://plekken/lamp/maten.gd")
const R := preload("res://plekken/lamp/rijen.gd")

static func licht(_x: int, _y: int) -> float: return 0.6
static func _koper(u: float) -> int: return 5 if u < -0.82 else 4 if u < -0.5 else 3 if u < 0.05 else 2 if u < 0.42 else 0 if u < 0.66 else 2 if u < 0.86 else 4      ## een staaf of een zuil van koper: het licht valt van rechts

# ------------------------------------------------------------------ het glas

## De spijlen, met de ring bovenin en de ribben van de koepel. Het glas zelf is leeg, op een paar glimpen na.
static func glas(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 262)
	for x in 270:
		var y := M.ring(x)
		for j in 5: v.zet(x, floori(y) + j, R.MESSING, [2, 1, 3, 5, 7][j])
	for s: int in M.SPIJLEN:
		var dik := 4 if absi(s - 135) > 60 else 5
		for y in range(floori(M.ring(s)), ceili(M.bank(s)) + 1): for i in dik: v.zet(s - dik / 2 + i, y, R.MESSING, _koper((i + 0.5) / dik * 2.0 - 1.0) + 1)
		for q: float in [M.ring(s) + 4.0, M.bank(s) - 4.0]: v.blok(s - 4, q - 2, s + 4, q + 3, R.MESSING, 2, {"rond": 1.0})
		var naar := Vector2(135 + (s - 135) * 0.36, -60)                      # de rib loopt door in de koepel
		for y in range(0, floori(M.ring(s))):
			var x := lerpf(naar.x, s, (y + 60.0) / (M.ring(s) + 60.0))
			for i in 3: v.zet(roundi(x) - 1 + i, y, R.MESSING, [5, 2, 4][i])
	return v.plaat(Vector2i(135, 262), licht)

# ------------------------------------------------------------------ de lamp

static func _half(y: float) -> float:
	var u := (y - M.LENS.y) / M.LENSHALF.y
	return M.LENSHALF.x * (0.60 + 0.40 * sqrt(maxf(0.0, 1.0 - u * u)))

## De voet, het hart van geslepen glas, en de kap. glim: er valt een ster in het glas. aan: 0 = uit, 1 = er brandt een vlammetje in, 2 en 3 = het glas pakt de vlam op.
static func lamp(p := {}) -> Art.Plaat:
	var aan: int = p.get("aan", 0)
	var v := Vel.new(270, 280)
	var m := M.LAMP
	# de voet
	for q: Array in [[34.0, 9.0, 0.0, 4], [31.0, 7.5, -4.0, 2], [22.0, 5.0, -9.0, 3]]: v.ov(m.x, m.y - 4 + q[2], q[0], q[1], R.MESSING, func(x: int, _y: int) -> int: return q[3] + _koper((x - m.x) / float(q[0])) / 2)
	for y in range(222, m.y - 10):
		var half := 11.0 + 5.0 * pow(absf(y - 234) / 20.0, 2.0)
		for x in range(int(m.x - half), int(m.x + half) + 1): v.zet(x, y, R.MESSING, _koper((x - m.x) / half) + (1 if y in [232, 233, 238, 239] else 0))
	# de schijf waar het hart op staat
	v.ov(m.x, 183, 40, 8, R.MESSING, func(x: int, _y: int) -> int: return 3 + _koper((x - m.x) / 40.0) / 2)
	v.ov(m.x, 180, 35, 6, R.MESSING, func(x: int, _y: int) -> int: return 1 + _koper((x - m.x) / 36.0) / 2)
	_hart(v, aan)
	if p.get("glim", false): for i in range(-5, 6): for q: Vector2i in [Vector2i(i, 0), Vector2i(0, i)]: v.kleur(int(M.LENS.x) + 11 + q.x, int(M.LENS.y) - 16 + q.y, Color("#FFFDF0") if absi(i) < 3 else R.KOUDGLAS[0])
	# de kap, met een knop
	v._vorm(Rect2(m.x - 24, 92, 48, 16), func(q: Vector2) -> bool: return q.y < 106 and absf(q.x - m.x) < 23.0 * sqrt(maxf(0.0, 1.0 - pow((106.0 - q.y) / 12.5, 2.0))) + 0.5, R.MESSING, func(x: int, y: int) -> int: return _koper((x - m.x) / 23.0) + (1 if y > 103 else 0), {})
	v.blok(m.x - 24, 104, m.x + 24, 108, R.MESSING, func(x: int, _y: int) -> int: return _koper((x - m.x) / 24.0))
	v.ov(m.x, 92, 3.5, 3.5, R.MESSING, 1, {"bol": true})
	v.omlijn(8)
	return v.plaat(M.LAMP, licht)

## Ringen van geslepen glas om een bol glas in het midden, zoals in een echte vuurtoren.
static func _hart(v: Vel, aan: int) -> void:
	var m := M.LENS
	for y in range(int(m.y - M.LENSHALF.y) + 2, int(m.y + M.LENSHALF.y) + 1):
		var half := _half(y)
		for x in range(ceili(m.x - half), floori(m.x + half) + 1):
			var q := Vector2(x + 0.5 - m.x, y + 0.5 - m.y)
			var u := q.x / half
			var ver := (q * Vector2(1.0, 0.92)).length()
			var trede := fposmod(ver - 11.0, 5.0)
			var bol := ver < 11.0
			var t: float
			if bol: t = 1.0 + (2.0 if (q - Vector2(3.5, -3.5)).length() > 9.0 else 0.0) - (1.0 if (q - Vector2(4.0, -4.5)).length() < 3.0 else 0.0)
			else: t = 3.0 + (2.0 if trede < 1.3 else -1.0 if trede > 3.6 else 0.0) + (1.0 if u < -0.3 else 0.0) + (1.0 if absf(u) > 0.86 else 0.0)
			if aan == 0: v.kleur(x, y, R.KOUDGLAS[clampi(int(t) + 2, 0, 9)])
			elif aan == 1:                                   # een vlammetje, niet groter dan de stip van Stip: alleen het hart gloeit
				var g := ver / 17.0
				v.kleur(x, y, R.VUURGLAS[2].lerp(R.KOUDGLAS[clampi(int(t) + 2, 0, 9)], 0.55 + 0.1 * floorf(g * 4.0)) if g < 1.0 else R.KOUDGLAS[clampi(int(t) + 2, 0, 9)])
			else:
				var stap := ver / (13.0 if aan == 2 else 16.0) + (1.2 if trede < 1.3 and not bol else -0.4 if trede > 3.6 and not bol else 0.0)
				v.kleur(x, y, [Palet.LICHT, Palet.LICHT, Palet.LICHT_D, Palet.VUUR][clampi(int(stap), 0, 3)])
	for k: float in [-0.66, 0.66]: for y in range(int(m.y - M.LENSHALF.y) + 2, int(m.y + M.LENSHALF.y) + 1):       # twee koperen spijltjes langs het glas
		var x := int(m.x + k * _half(y))
		for i in 2: v.zet(x + i, y, R.MESSING, 2 + i * 3)
	if aan > 0:
		var h := 6 if aan == 1 else 11
		for y in h: for x in range(-3, 4):
			var breed := (1.0 if aan == 1 else 2.6) * sin(PI * pow((y + 1.0) / (h + 1.0), 0.7)) + 0.6
			if absf(x) <= breed: v.kleur(int(m.x) + x, int(m.y) + h / 2 - h + y + 2, Color("#FFFDF0") if y > h / 2 and absf(x) < breed - 0.6 or aan > 1 else Palet.LICHT)

# ------------------------------------------------------------------ het wiel

static func bolt(x: float) -> float: return M.BOLT * sqrt(maxf(0.0, 1.0 - pow((x - 134.5) / (M.STRAAL + 2.0), 2.0)))

## Een trommel van koper met ruitjes erin, om de voet van de lamp. Vooraan zitten er handvatten aan.
static func wiel(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 260)
	for x in range(135 - int(M.STRAAL) - 1, 135 + int(M.STRAAL) + 1):
		var u := (x - 134.5) / M.STRAAL
		var op := bolt(x)
		for y in range(int(M.RUIT[0] - op * 0.55) - 3, int(M.RUIT[0] + op)): if absf(x - 134.5) > 0.0: v.zet(x, y, R.MESSING, 6 + int(absf(u) * 2.0))      # de binnenkant, van boven gezien
		for y in range(int(M.RUIT[0] + op), int(M.RUIT[1] + op)): v.kleur(x, y, Color("#26233F") if posmod(x + y, 19) > 2 else Color("#38345A"))
		for q: Array in [[M.RUIT[0], -4, 0], [M.RUIT[1], 0, 5]]: for j in range(q[1], q[2]): v.zet(x, int(q[0] + op) + j, R.MESSING, _koper(u) / 2 + 1 + (2 if j == q[2] - 1 else 0) - (1 if j == q[1] else 0))
	for i in range(-3, 4):                                   # de handvatten
		var x := 134.5 + sin(i * 0.42) * M.STRAAL
		var y := M.RUIT[1] + bolt(x) + 5.0
		v.st([[x, y - 1], [x, y + 5]], 2.4, R.MESSING, 4)
		v.ov(x, y + 6, 2.8, 2.6, R.MESSING, 1, {"bol": true})
	v.omlijn(8)
	return v.plaat(M.LAMP, licht)

# ------------------------------------------------------------------ de kan, de leuning en het nest

## Een kan met olie: een buik van koper, een lange dunne tuit, en een oor.
## kantelt: hij wiebelt, en er hangt een druppel aan de tuit.
static func kan(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 280)
	var m := M.KAN
	v.slinger([[m.x - 8, m.y - 21], [m.x - 17, m.y - 22], [m.x - 17, m.y - 8], [m.x - 10, m.y - 6]], 2.6, R.MESSING, 4)
	v.vh([[m.x + 9, m.y - 6], [m.x + 20, m.y - 27], [m.x + 23, m.y - 27], [m.x + 23, m.y - 30], [m.x + 17, m.y - 30], [m.x + 7, m.y - 13]], R.POT, 4)
	if p.get("druppel", false): v.ov(m.x + 21, m.y - 23, 1.8, 2.6, R.OKER, 1, {"bol": true})
	v.vh([[m.x + 11, m.y], [m.x - 12, m.y], [m.x - 11, m.y - 12], [m.x - 6, m.y - 21], [m.x + 5, m.y - 21], [m.x + 11, m.y - 11]], R.POT, func(x: int, y: int) -> int: return _koper((x - m.x) / 12.0) / 2 + 3 + (1 if y > m.y - 3 else 0))
	v.blok(m.x - 7, m.y - 25, m.x + 6, m.y - 20, R.POT, 3, {"rond": 1.0})
	v.ov(m.x, m.y - 27, 2.6, 2.4, R.MESSING, 1, {"bol": true})
	v.omlijn(8)
	return v.plaat(m, licht)

## Het trapgat in de vloer, van opzij: de treden zakken naar rechts weg in het donker, en de koperen leuning gaat mee, met een krul aan het begin. De bovenste tree is het lichtst.
## glim: zo ver is een glimp over het koper gegleden, 0 tot 8; -1 = geen.
static func leuning(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 330)
	for x in range(202, 270): for y in range(274, 311):       # het gat
		if y > 274 + 3.0 * absf(x - 236) / 34.0: v.zet(x, y, R.MESSING, 8 if y < 277 else 9)
	for i in 5:
		var x := 203 + i * 14
		var y := 277 + i * 7
		for yy in range(y, 311): for xx in range(x, mini(270, x + 14)):
			var voor := yy - y > 5
			v.zet(xx, yy, R.PARKET, mini(9, 1 + i + (3 + (yy - y) / 9 if voor else 0) + (1 if xx == x else 0) - (1 if yy == y else 0)))
	v.blok(200, 309, 270, 312, R.MESSING, 3)
	v.blok(200, 274, 203, 312, R.MESSING, 2)
	for i in 5: v.st([[206 + i * 14, 278 + i * 7], [206 + i * 14, 245 + i * 7]], 2.2, R.MESSING, 4)
	var baan := []
	for i in 9: baan.append([200 + i * 9, 239.5 + i * 4.5])
	v.st(baan, 5.0, R.MESSING, 2)
	v.st(baan.map(func(q: Array) -> Array: return [q[0], q[1] - 1.4]), 1.4, R.MESSING, 0, {"lijn": false, "kant": false})
	var glim: int = p.get("glim", -1)
	if glim >= 0: v.st([baan[glim], baan[mini(8, glim + 1)]], 5.0, R.MESSING, 0, {"lijn": false, "kant": false})
	for k in 26:                                              # de krul
		var h := k / 25.0 * TAU * 1.2 + 0.4
		var s := 8.0 - k * 0.24
		v.ov(201.0 + cos(h) * s - 1.0, 247.0 + sin(h) * s, 2.2, 2.2, R.MESSING, 1 if sin(h) < 0.2 else 3, {"lijn": false})
	v.omlijn(8)
	return v.plaat(M.LEUNING + Vector2i(0, 10), licht)

## Het nest van Qamar ligt boven op het dak: door de koepel zie je de onderkant, en haar snavel over de rand. praat: ze klepert.
## knipper: haar oog is dicht.
static func nest(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 60)
	var m := M.NEST
	for i in 26:
		var x := m.x - 20.0 + (i * 17) % 41
		var y := m.y - 5.0 - (i * 7) % 9 + absf(x - m.x) * -0.22
		var s := (Ruis.punt(i, 1, 4) - 0.5) * 9.0
		v.st([[x - 8, y - s], [x + 8, y + s]], 1.7, R.HOUT, 4 + i % 3, {"lijn": false})
	v.st([[m.x - 22, m.y - 14], [m.x + 22, m.y - 14]], 3.0, R.HOUT, 4, {"lijn": false})
	var open: float = p.get("open", 0.0)
	v.ov(m.x - 9, m.y - 21, 6.0, 5.4, R.STEEN, 1, {"bol": true})
	for k: int in [-1, 1]: v.vh([[m.x - 14, m.y - 22 + k], [m.x - 14, m.y - 19 + k], [m.x - 33, m.y - 13 + k * (1.0 + open * 4.0)]], R.KORAAL, 2 + int(k > 0))
	v.blok(m.x - 12, m.y - (23 if not p.get("knipper", false) else 22), m.x - 10, m.y - 21, R.IJZER, 6, {"kant": false, "lijn": false})
	v.omlijn(7)
	return v.plaat(m, licht)
