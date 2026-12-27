# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er bij Baba staat: het tafeltje, de theepot met zijn bordje, de glazen, de emmer met de lepel, het krukje en de te kleine parasol. En de parasols op het strand, en het streepje schaduw van Nabil.
## Alles staat op het doek waar het op de plek ook staat (maten.gd). Voetpunt: dat uit maten.gd.
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const Pan := preload("res://plekken/strandpoort/pan.gd")
const M := preload("res://plekken/strandpoort/maten.gd")
const R := preload("res://plekken/strandpoort/rijen.gd")

static func licht(_x: int, _y: int) -> float: return 1.0
static func _nerf(x: int, y: int, toon: int, zaad: int) -> int:
	var n := Ruis.punt(floori((x + y * 5) / 9.0), y, zaad)
	return toon + (1 if n < 0.16 else -1 if n > 0.93 else 0)

# ------------------------------------------------------------------ het tafeltje en het krukje

static func tafeltje(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 320)
	var t := M.TAFEL
	for x: int in [t.position.x + 5, t.end.x - 10]: v.blok(x, t.position.y + 5, x + 5, t.end.y, R.HOUT, 4)
	v.st([[t.position.x + 8, t.end.y - 7], [t.end.x - 8, t.end.y - 7]], 2.4, R.HOUT, 5)
	v.blok(t.position.x + 3, t.position.y + 5, t.end.x - 3, t.position.y + 9, R.HOUT, 4)
	v.blok(t.position.x, t.position.y, t.end.x, t.position.y + 5, R.HOUT, func(x: int, y: int) -> int: return 1 if y == t.position.y else _nerf(x, y, 2, 6), {"rond": 1.0})
	v.omlijn(6)
	return v.plaat(Vector2i(t.get_center().x, t.end.y), licht)

## Het krukje waar Baba op zit. Voetpunt: M.BABA.
static func krukje(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var m := Vector2(M.BABA) + Vector2(0, 4)
	for q: Array in [[-9, -13], [9, 13]]: v.st([[m.x + q[0], m.y - 14], [m.x + q[1], m.y + 6]], 3.0, R.TEAL, 4)
	v.blok(m.x - 15, m.y - 18, m.x + 15, m.y - 13, R.TEAL, 2, {"rond": 1.5})
	v.omlijn(6)
	return v.plaat(M.BABA, licht)

# ------------------------------------------------------------------ thee

## Een smal glaasje met een gouden rand. vol: 0 leeg, 0.5 half, 1 vol.
static func _glas(v: Vel, m: Vector2, vol: float) -> void:
	v.vh([[m.x - 5, m.y - 14], [m.x + 5, m.y - 14], [m.x + 3.6, m.y - 7], [m.x + 4.4, m.y], [m.x - 4.4, m.y], [m.x - 3.6, m.y - 7]], R.BLAUW, func(x: int, _y: int) -> int: return 0 if x > m.x + 1 else 1)
	if vol > 0.0:
		for y in range(int(m.y - 1 - 10.0 * vol), int(m.y) - 1): for x in range(int(m.x) - 3, int(m.x) + 3): v.zet(x, y, R.THEE, 1 if x > m.x else 2)
		if vol >= 1.0: v.stempel(int(m.x) - 3, int(m.y) - 13, [".gg.", "gGgg"], {"g": [R.GRAS, 3], "G": [R.GRAS, 5]})      # een blaadje munt
	for x in range(int(m.x) - 5, int(m.x) + 5): v.zet(x, int(m.y) - 14, R.OKER, 1)
	for x in range(int(m.x) - 4, int(m.x) + 4): v.zet(x, int(m.y) - 7, R.OKER, 2)

## De theepot, met het glas ernaast onder haar tuit. hoog: zoveel tilt Baba haar op; straal: 1 en 2, er loopt thee uit; glas: hoe vol; wip: haar deksel danst.
static func theepot(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var hoog: float = p.get("hoog", 0)
	var m := Vector2(M.POT) - Vector2(0, hoog)
	_glas(v, Vector2(M.GLAS), p.get("glas", 0.0))
	# de beugel eroverheen
	v.slinger([[m.x - 15, m.y - 29], [m.x - 13, m.y - 39], [m.x, m.y - 43], [m.x + 13, m.y - 39], [m.x + 15, m.y - 29]], 3.0, R.HOUT, 3)
	# de tuit
	v.vh([[m.x - 16, m.y - 9], [m.x - 23, m.y - 13], [m.x - 29, m.y - 23], [m.x - 34, m.y - 25], [m.x - 33, m.y - 28], [m.x - 25, m.y - 27], [m.x - 19, m.y - 20], [m.x - 14, m.y - 21]], R.PETROL, 3)
	# de buik
	v._vorm(Rect2(m.x - 20, m.y - 35, 40, 35), func(q: Vector2) -> bool: return q.y < m.y - 1.0 and ((q - Vector2(m.x, m.y - 16.5)) / Vector2(20, 18)).length() <= 1.0, R.PETROL, 3, {"bol": true})
	v.blok(m.x - 11, m.y - 3, m.x + 11, m.y, R.PETROL, 4, {"rond": 1.0})
	# het deksel, met een knop
	var wip: float = p.get("wip", 0)
	v._vorm(Rect2(m.x - 11, m.y - 38 - wip, 22, 8), func(q: Vector2) -> bool: return q.y < m.y - 32.0 - wip and ((q - Vector2(m.x, m.y - 32.0 - wip)) / Vector2(11, 5.4)).length() <= 1.0, R.PETROL, 2, {})
	v.ov(m.x, m.y - 38.5 - wip, 2.6, 2.2, R.OKER, 2)
	# het bordje, met twee touwtjes aan de beugel
	for k: int in [-1, 1]: v.st([[m.x + k * 12, m.y - 36], [m.x + k * 13, m.y - 30]], 1.2, R.RIET, 4, {"lijn": false})
	v.blok(m.x - 17, m.y - 30, m.x + 17, m.y - 2, R.HOUT, func(x: int, y: int) -> int: return _nerf(x, y, 2, 11), {"rond": 1.5})
	v.blok(m.x - 15, m.y - 28, m.x + 15, m.y - 4, [Spullen.BORD], 0, {"lijn": false, "kant": false})
	v.omlijn(6)
	var straal: int = p.get("straal", 0)
	if straal > 0:                                             # van heel hoog, in het glas
		var x := M.GLAS.x
		for y in range(int(m.y - 25), M.GLAS.y - 8): for k in 2: v.zet(x + k - (1 if (y / 3 + straal) % 4 == 0 else 0), y, R.THEE, 0 if k == straal - 1 else 1)
	return v.plaat(M.POT, licht)

## Jouw glas, op een laag krukje vooraan. vol: 1 of 0; damp: 0 tot 2.
static func glas(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 330)
	var m := Vector2(M.JOUWGLAS)
	v.ov(m.x - 3, m.y - 1, 18, 2.6, SCHADUW, 0, {"kant": false, "lijn": false})
	for q: Array in [[-9, -11], [9, 11]]: v.st([[m.x + q[0], m.y - 14], [m.x + q[1], m.y - 1]], 3.0, R.HOUT, 4)
	v.blok(m.x - 14, m.y - 18, m.x + 14, m.y - 13, R.HOUT, func(x: int, y: int) -> int: return _nerf(x, y, 2, 4), {"rond": 1.5})
	v.ov(m.x, m.y - 18.5, 9, 2.0, R.OKER, 2)
	_glas(v, m + Vector2(0, -18), p.get("vol", 1.0))
	v.omlijn(6)
	var k: int = p.get("damp", 0)
	if k > 0: for q: Array in ([[-2, 7, 0], [3, 5, 1]] if k == 1 else [[-2, 5, 2], [3, 7, 0]]):
		for j in q[1]: v.kleur(roundi(m.x + q[0] + 1.3 * sin((j + q[2] * 2) * 0.9)), int(m.y) - 34 - j, Color("#FFFEF6"))
	return v.plaat(M.JOUWGLAS, licht)

# ------------------------------------------------------------------ de emmer

const SCHADUW: Array = [Color("#CDB1A2"), Color("#CDB1A2"), Color("#C2A69C")]      ## op de stenen, onder wat er staat

## Een blauwe emmer vol water. lepel: hij staat erin; golf: 1, er plonst iets in.
static func emmer(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 330)
	var m := Vector2(M.EMMER)
	v.ov(m.x - 4, m.y - 1, 17, 2.8, SCHADUW, 0, {"kant": false, "lijn": false})
	v.slinger([[m.x - 14, m.y - 24], [m.x - 17, m.y - 14], [m.x - 11, m.y - 7], [m.x, m.y - 5]], 1.6, R.IJZER, 2, {"lijn": false})
	v.ov(m.x, m.y - 25, 15.5, 4.6, R.BLAUW, 1)
	v.ov(m.x, m.y - 24.6, 13.4, 3.4, R.DRUP, func(x: int, y: int) -> int: return 0 if posmod(x + y * 3 + 2 * int(p.get("golf", 0)), 9) < 2 else 2, {"kant": false})
	if p.get("lepel", true): v.st([[m.x + 1, m.y - 25], [m.x + 14, m.y - 37]], 2.6, R.IJZER, 2)
	if p.get("lepel", true): v.st([[m.x + 14, m.y - 37], [m.x + 17, m.y - 35]], 2.2, R.IJZER, 2)      # een haakje aan het eind
	v._vorm(Rect2(m.x - 16, m.y - 26, 32, 26), func(q: Vector2) -> bool:
		if ((q - Vector2(m.x, m.y - 25)) / Vector2(14.0, 3.8)).length() <= 1.0 or q.y < m.y - 25.0: return false
		return absf(q.x - m.x) <= lerpf(15.5, 11.0, (q.y - m.y + 25.0) / 25.0) and (q.y < m.y - 2.0 or ((q - Vector2(m.x, m.y - 3.0)) / Vector2(11.5, 3.0)).length() <= 1.0), R.BLAUW,
		func(x: int, y: int) -> int: return (1 if absf(y - m.y + 12.5) < 1.6 else 4 if x < m.x - 8 else 2 if x > m.x + 5 else 3), {})
	v.omlijn(6)
	return v.plaat(M.EMMER, licht)

## De lepel, met water erin, los in de lucht. giet: 0 recht, 1 tot 3 er vallen druppels, steeds een meer; leeg: er zit niets meer in. Voetpunt: het midden van zijn kom.
static func lepel(p := {}) -> Art.Plaat:
	var v := Vel.new(60, 70)
	var m := Vector2(20, 30)
	var giet: int = p.get("giet", 0)
	if giet == 0: v.st([[m.x + 6, m.y - 1], [m.x + 27, m.y - 13]], 2.6, R.IJZER, 2)
	else: v.st([[m.x + 6, m.y - 4], [m.x + 22, m.y - 21]], 2.6, R.IJZER, 2)
	v._vorm(Rect2(m.x - 9, m.y - 5, 18, 13), func(q: Vector2) -> bool:
		var u := (q - m).rotated(0.45 if giet > 0 else 0.0)
		return u.y > -3.0 and (u / Vector2(8.6, 7.0)).length() <= 1.0, R.IJZER, 3, {})
	if giet == 0 and not p.get("leeg", false): v.ov(m.x, m.y - 3, 7.4, 1.8, R.DRUP, 1, {"kant": false})
	v.omlijn(6)
	for i in giet: Pan.druppel(v, m + Vector2([-6, -2, -8][i], [30, 21, 12][i] - (3 - giet) * 8.0))
	return v.plaat(Vector2i(m), licht)

# ------------------------------------------------------------------ parasols

## Baba's parasol: te klein. draai: 0 tot 3, de banen schuiven op. weg: het doek is eraf (Nabil heeft het), alleen de paal staat er nog.
static func parasol(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var m := Vector2(M.PARASOL)
	v.st([[m.x, m.y + 3], [m.x, m.y - 100]], 2.6, R.HOUT, 2)
	if not p.get("weg", false): scherm(v, Vector2(m.x, m.y - 74), 25.0, 28.0, R.KLAP, p.get("draai", 0) / 4.0)
	v.omlijn(6)
	return v.plaat(M.PARASOL, licht)

## Een open parasol: een koepel met banen en een geschulpte rand. m = midden onder de rand; draai: 0 tot 1 = een baan verder en nog een.
static func scherm(v: Vel, m: Vector2, half: float, hoog: float, kleur: Array, draai := 0.0) -> void:
	v.st([[m.x, m.y - hoog - 3.0], [m.x, m.y - hoog]], 2.4, R.OKER, 2)
	for y in range(int(m.y - hoog), int(m.y) + 6):
		for x in range(int(m.x - half), int(m.x + half)):
			var u := (x + 0.5 - m.x) / half
			var top := m.y - hoog * sqrt(maxf(0.0, 1.0 - u * u))
			var w := asin(clampf(u, -1.0, 1.0)) / PI * 6.0 + draai * 2.0      # rond: aan de kanten zijn de banen smaller
			var f := absf(fposmod(w, 1.0) - 0.5)
			var zoom := m.y - 2.0 + 5.0 * sqrt(maxf(0.0, 1.0 - 4.0 * f * f)) - 3.0 * u * u
			if y + 0.5 < top or y + 0.5 > zoom: continue
			var t := 1 + (1 if u < -0.45 else 0) - (1 if u > 0.05 and y < m.y - hoog * 0.55 else 0) + (1 if y > zoom - 1.6 else 0) + (1 if f > 0.44 else 0)
			v.zet(x, y, kleur if posmod(floori(w), 2) == 0 else R.WIT, t + (1 if y > m.y - 4.0 else 0))

const KLEUREN := ["BLAUW", "OKER", "TEAL"]

## Een parasol op het strand, achter de muur. nr 0 tot 2; stand: dicht, half, open; wiebel: -1 of 1.
static func strandparasol(p := {}) -> Art.Plaat:
	var nr: int = p.get("nr", 0)
	var stand: String = p.get("stand", "dicht")
	var kleur: Array = {"BLAUW": R.BLAUW, "OKER": R.KORAAL, "TEAL": R.TEAL}[KLEUREN[nr]]
	var v := Vel.new(60, 60)
	var m := Vector2(30, 56)
	var w: float = p.get("wiebel", 0)
	v.st([[m.x, m.y - 1], [m.x + w, m.y - 30]], 2.0, R.HOUT, 2)
	if stand == "dicht":
		for y in range(-34, -5):
			var u := (y + 34) / 28.0
			var b := 0.8 + 3.6 * sin(clampf(u * 1.15, 0.0, 1.0) * PI * 0.62)
			for x in range(int(m.x - b), int(m.x + b) + 1): v.zet(x, int(m.y) + y, kleur if posmod(x - int(m.x) + int(u * 5.0), 4) < 2 else R.WIT, 1 + (1 if x < m.x - 1 else 0))
		v.blok(m.x - 4, m.y - 14, m.x + 4, m.y - 12, R.OKER, 3, {"lijn": false})      # een bandje eromheen
		v.st([[m.x, m.y - 38], [m.x, m.y - 34]], 1.6, R.OKER, 2)
	elif stand == "half": scherm(v, m + Vector2(w, -14), 11.0, 18.0, kleur)
	else: scherm(v, m + Vector2(w, -17), 17.0, 14.0, kleur)
	v.omlijn(5)
	return v.plaat(Vector2i(m), licht)

# ------------------------------------------------------------------ de schaduw

## De schaduw van de poort valt schuin over de muur en de grond: een streepje, en daar past Nabil net in. Doorzichtig, en het ligt over hem heen; zijn slurf steekt eruit.
static func schaduw(_p := {}) -> Art.Plaat:
	const KLEUR := Color("#5D4F92")
	var img := Image.create_empty(66, 140, false, Image.FORMAT_RGBA8)
	var y0 := M.MUUR + 4
	var wand := M.BLOK.position.x                              # de linkerkant van de stenen om de poort
	for y in range(y0, M.SCHADUW.y + 3):
		var rechts := wand - 1.0 if y < 214 else lerpf(wand - 1.0, 49.0, clampf((y - 214) / 8.0, 0.0, 1.0))      # voor de muur schuift de rand op
		var onder := M.SCHADUW.y + 1.0
		for x in range(0, wand):
			if x > rechts or y > onder - x * 0.03 or y < y0 + (wand - 1 - x) * 0.42: continue
			img.set_pixel(x, y - y0, Color(KLEUR, 0.34))
	return Art.Plaat.new(img, -M.SCHADUW.x, y0 - M.SCHADUW.y)
