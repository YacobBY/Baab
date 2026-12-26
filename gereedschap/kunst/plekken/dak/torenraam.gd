# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het raam van de toren van dichtbij, 's nachts (docs/VERHAAL-3.md, hoofdstukje 5, stap 4): het hele beeld is muur, met in het midden een raam waar licht brandt. Er komt iemand voor het licht
## langs. Je ziet alleen zijn schaduw: een rond schild, en een klein kopje. spel/plekken/dak/torenraam.gd zet het in elkaar.
##   wand()     een strook muur van 48 rijen, die boven en onder het raam steeds opnieuw past
##   raam()     de muur om het raam heen, met het kozijn en het kruis; het glas is open. Voetpunt: links boven, op rij TOP
##   binnen()   het licht erachter      gloed()   het schijnsel op de muur      schim({"beeld": 0 tot 2})   de schaduw; voetpunt: midden onder hem, op de vensterbank
## Alles is al nachtkleurig.
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const TOP := 60                        ## rij 0 van raam() ligt hier in het beeld ...
const HOOG := 144                      ## ... en zo hoog is hij: drie stroken muur
const GLAS := Rect2(90, 32, 90, 84)    ## de opening, vanaf TOP: met een ronde bovenkant
const BOL := 45.0
const MUUR: Array = [Color("#A3ACD3"), Color("#8F99C6"), Color("#7F89B9"), Color("#707AAB"), Color("#616A9B"), Color("#525B8B"), Color("#454D7A"), Color("#383F69"), Color("#2C3258")]
const KOZIJN: Array = [Color("#7FB0D8"), Color("#5E8FC2"), Color("#4873A8"), Color("#3A5C8E"), Color("#304A76"), Color("#273B60"), Color("#1F2E4E")]
const SCHIM: Array = [Color("#4A3358"), Color("#33264C"), Color("#281F42")]

## Hoe diep binnen het glas; onder nul = zoveel erbuiten.
static func _in(x: float, y: float) -> float:
	var m := GLAS.get_center().x
	if y < GLAS.position.y + BOL: return BOL - Vector2(x - m, y - GLAS.position.y - BOL).length()
	return minf(GLAS.size.x * 0.5 - absf(x - m), GLAS.end.y - y)

## Grote witte stenen, om en om; naar opzij wordt de toren rond, en donkerder.
static func _steen(x: int, y: int) -> int:
	var laag := posmod(y, 48) / 24
	var u := posmod(x + (0 if laag == 0 else 27), 54)
	var in_laag := posmod(y, 24)
	var kant := absf(x + 0.5 - 135.0) / 135.0
	var t := Vel.trap(3.0 + 3.0 * pow(kant, 1.7) + (0.8 * kant if x < 135 else 0.0), x, posmod(y, 48))
	if in_laag == 23 or u == 53: return t + 2
	if in_laag == 0 or u == 0: return t - 1
	return t + (1 if Ruis.punt(x / 5, posmod(y, 48) / 3, 11) < 0.10 else 0)

static func wand(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 48)
	for y in 48: for x in 270: v.zet(x, y, MUUR, _steen(x, y))
	return v.plaat(Vector2i.ZERO, _vol)

static func _vol(_x: int, _y: int) -> float: return 0.0

static func raam(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, HOOG)
	var m := GLAS.get_center().x
	for y in HOOG: for x in 270:
		var d := _in(x + 0.5, y + 0.5)
		if d > 3.0: continue                                                      # hier zie je naar binnen
		if d > 0.0: v.zet(x, y, KOZIJN, 1 if d < 1.0 else 3 if d > 2.2 else 2)     # het blauwe kozijn
		elif d > -9.0 and y < GLAS.end.y:                                         # een rand van stenen eromheen
			var naad := false
			if y < GLAS.position.y + BOL: naad = fposmod(rad_to_deg(Vector2(x + 0.5 - m, GLAS.position.y + BOL - y - 0.5).angle()), 22.5) < 1.5
			else: naad = posmod(y - int(GLAS.position.y + BOL), 14) == 13
			v.zet(x, y, MUUR, 4 if d > -1.0 or d < -8.0 else 3 if naad else 0 if d > -5.0 else 1)
		else: v.zet(x, y, MUUR, _steen(x, y) + (1 if d > -11.0 and y < GLAS.end.y else 0))
	# het kruis, en een brede vensterbank met een plantje
	v.blok(m - 1.5, GLAS.position.y + 1, m + 1.5, GLAS.end.y, KOZIJN, 2, {"lijn": false})
	v.blok(GLAS.position.x + 1, GLAS.position.y + 40, GLAS.end.x - 1, GLAS.position.y + 43, KOZIJN, 2, {"lijn": false})
	v.blok(GLAS.position.x - 13, GLAS.end.y - 2, GLAS.end.x + 13, GLAS.end.y + 7, MUUR, 0, {"rond": 1.0})
	for x in range(int(GLAS.position.x) - 11, int(GLAS.end.x) + 12): for y in 3: v.zet(x, int(GLAS.end.y) + 7 + y, MUUR, 6 - y)
	return v.plaat(Vector2i.ZERO, _vol)

## Een kamertje met een lamp: dichtbij wit, en naar de hoeken steeds warmer.
static func binnen(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, HOOG)
	var lamp := Vector2(GLAS.get_center().x, GLAS.position.y + 36.0)
	const RIJ: Array = [Color("#FFF8DC"), Color("#FFEBAA"), Color("#FFDD90"), Color("#FFD27A"), Color("#FCBE66"), Color("#F0A255"), Color("#D98549"), Color("#B96A43")]
	for y in range(int(GLAS.position.y), int(GLAS.end.y)): for x in range(int(GLAS.position.x), int(GLAS.end.x)):
		var d := _in(x + 0.5, y + 0.5)
		if d <= 0.0: continue
		var t := Vel.trap(Vector2(x + 0.5 - lamp.x, (y + 0.5 - lamp.y) * 1.1).length() / 9.0, x, y)
		v.zet(x, y, RIJ, clampi(t, 0, 7))
	for x in range(int(GLAS.position.x) + 3, int(GLAS.end.x) - 3, 1):              # een plank aan de muur, met opgerolde papieren en een potje
		if _in(x + 0.5, 82.5) > 3.0 and (x < 116 or x > 156): v.zet(x, 82, RIJ, 7); v.zet(x, 83, RIJ, 6)
	for q: Array in [[97, 78, 4, 4], [103, 77, 3, 5], [109, 79, 4, 3], [160, 76, 5, 6], [168, 79, 4, 3]]: for y in q[3]: for x in q[2]: v.zet(q[0] + x, q[1] + y, RIJ, 6 if y == 0 or x == 0 else 5)
	return v.plaat(Vector2i.ZERO, _vol)

static func gloed(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, HOOG, false, Image.FORMAT_RGBA8)
	for y in HOOG: for x in 270:
		var d := _in(x + 0.5, y + 0.5)
		if d > 0.0: continue
		var a := snappedf(0.44 * (1.0 + d / 27.0) + (0.03 if (x + y) & 1 else -0.03), 0.08)
		if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	return Art.Plaat.new(img, 0, 0)

## De schaduw. beeld 0 en 1: hij loopt; 2: hij staat stil, met een pootje op de vensterbank en zijn kopje een beetje scheef, en hij luistert.
static func schim(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new(110, 90)
	var x := 54.0
	var y := 78.0
	var op := 1.0 if k == 1 else 0.0
	var een := {"kant": false, "lijn": false}
	for q: Array in [[x - 15, 0.0], [x + 8, 1.0]]:                                  # zijn pootjes: om de beurt van de grond
		var til: float = 2.0 if k < 2 and int(q[1]) == k else 0.0
		v.blok(q[0], y - 12 - op, q[0] + 8, y - til, SCHIM, 2, {"rond": 3.0, "kant": false, "lijn": false})
	v.ov(x - 1, y - 24 - op, 23, 21, SCHIM, 1, een)                                 # het schild: een grote ronde bol
	v.blok(x - 25, y - 14 - op, x + 23, y - 9 - op, SCHIM, 2, {"rond": 2.0, "kant": false, "lijn": false})
	for q: Array in [[x - 12, y - 34], [x + 2, y - 38], [x + 13, y - 30], [x - 4, y - 25], [x + 8, y - 21], [x - 16, y - 23]]: v.ov(q[0], q[1] - op, 4.4, 3.6, SCHIM, 2, een)
	v.st([[x - 24, y - 11 - op], [x - 30, y - 8 - op]], 3.4, SCHIM, 2, een)          # een kort staartje
	var kop := Vector2(x + 29, y - 40 - op) if k == 2 else Vector2(x + 32, y - 30 - op)
	v.st([[x + 17, y - 16 - op], [kop.x - 4, kop.y + 9], [kop.x - 1, kop.y + 2]], 7.0, SCHIM, 1, een)
	v.ov(kop.x, kop.y, 7.4, 6.6, SCHIM, 1, een)
	v.ov(kop.x + 5.0, kop.y + 1.6, 4.2, 3.6, SCHIM, 1, een)
	if k == 2: v.st([[x + 15, y - 12], [x + 25, y - 14], [x + 31, y - 8]], 5.0, SCHIM, 2, een)
	for yy in 90: for xx in 110:                                                     # een randje licht, aan de kant van de lamp
		if v.vol(xx, yy) and not v.vol(xx, yy - 1): v.zet(xx, yy, SCHIM, 0)
	return v.plaat(Vector2i(int(x), int(y)), _vol)
