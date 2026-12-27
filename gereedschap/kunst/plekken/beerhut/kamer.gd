# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het hutje van binnen: het rieten dak op zijn balken, de wand van planken waar de zon doorheen komt, en de vloer met strepen licht.
##   Kamer.teken() -> Vel        270 bij 480: de bovenste 120 rijen zijn wat er op een lange telefoon nog boven het beeld zit (BOVEN)
##   Kamer.licht(x, y) -> float  zoveel trappen onder vol zonlicht; ook voor alles wat er los staat. Rechtsboven, bij het raampje, is het het lichtst
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/beerhut/maten.gd")
const R := preload("res://plekken/beerhut/rijen.gd")

const BOVEN := 120
const KIER := Color("#FFF3BE")
const PLANK := 15                      ## zo breed is een plank

## Schuine banen licht, van rechtsboven naar linksonder: 1 midden in een baan, 0 ernaast. Ze komen door de kieren.
static func baan(x: float, y: float) -> float:
	var s := x + (y - 60.0) * 0.62
	var uit := 0.0
	for q: Array in [[92.0, 5.0], [138.0, 9.0], [232.0, 12.0], [300.0, 8.0], [362.0, 10.0]]: uit = maxf(uit, clampf((q[1] - absf(s - q[0])) / 3.0, 0.0, 1.0))
	return uit * clampf((y - 74.0) / 24.0, 0.0, 1.0)

static func licht(x: int, y: int) -> float:
	var t := 2.0 + 0.8 * clampf((Vector2(x, y) - Vector2(190, 170)).length() / 170.0, 0.0, 1.4)
	return t - 0.9 * baan(x, y)

static func teken() -> Vel:
	var d := Vel.new(270, 360 + BOVEN)
	_wand(d)
	_dak(d)
	_vloer(d)
	return d

# ------------------------------------------------------------------ de wand

static func _wand(d: Vel) -> void:
	for y in range(40, M.GROND):
		for x in 270:
			var k := floori((x + 4) / float(PLANK))
			var f := posmod(x + 4, PLANK)
			var t := 3 + Ruis.heel(k, 3, 5) % 2
			var n := Ruis.punt(floori((y + k * 13) / 12.0), x, 17)
			if n < 0.10: t += 1
			elif n > 0.95: t -= 1
			var ky := Ruis.heel(k, 1, 9) % 60 + 90                          # een kwast in het hout
			var kw := (Vector2(f - 7.5, (y - ky) * 0.6)).length()
			if kw < 2.6: t += 2 if kw < 1.4 else 1
			if f == 1: t -= 1
			elif f == PLANK - 1: t += 1
			d.zet(x, y + BOVEN, R.PLANK, t)
			if f == 0:
				# tussen twee planken: hier en daar een kier waar de zon door komt
				var open := Ruis.punt(k, floori((y + k * 17) / 34.0), 41) < 0.46 and posmod(y + k * 17, 34) > 3
				if open: d.kleur(x, y + BOVEN, KIER)
				else: d.zet(x, y + BOVEN, R.PLANK, 7)
	# de plint, en een schaduw onder het dak
	d.blok(0, M.GROND - 7 + BOVEN, 270, M.GROND + BOVEN, R.HOUT, func(x: int, y: int) -> int: return 3 if y == M.GROND - 7 + BOVEN else 6 if posmod(x, 67) == 0 else 4, {"kant": false, "lijn": false})
	for y in range(80, 90): for x in 270: if y < 86 or (x + y) % 2 == 0: d.tint(x, y + BOVEN, 1)

# ------------------------------------------------------------------ het dak

## Riet, in lagen, met balken die naar ons toe komen, en een dikke balk waar het op rust.
static func _dak(d: Vel) -> void:
	for y in range(-BOVEN, 74):
		for x in 270:
			var laag := posmod(y + BOVEN + (Ruis.heel(x / 3, 2, 7) % 4), 17)
			var t := 4 + (1 if y < 10 else 0) + (1 if y < -60 else 0) + (2 if laag == 0 else 1 if laag < 3 else -1 if laag > 14 else 0)
			var n := Ruis.punt(x, floori((y + x * 3) / 7.0), 23)
			if n < 0.22: t += 1
			elif n > 0.88: t -= 1
			d.zet(x, y + BOVEN, R.RIET, t)
	# gaatjes in het riet
	for q: Array in [[34, 30], [35, 31], [96, 12], [171, 40], [172, 40], [226, 18], [240, 52], [130, -34], [60, -62], [204, -48]]: d.kleur(q[0], q[1] + BOVEN, KIER)
	for q: Array in [[-6, 26], [66, 82], [135, 135], [204, 188], [276, 244]]:       # de balken: boven dichter bij het midden
		for y in range(-BOVEN, 74):
			var u := (y + BOVEN) / 194.0
			var m := lerpf(q[1], q[0], u)
			for i in range(-5, 6): d.zet(roundi(m) + i, y + BOVEN, R.HOUT, 6 if i == -5 or i == 5 else 3 if i > 2 else 5 if i < -2 else 4)
	d.blok(0, 70 + BOVEN, 270, 82 + BOVEN, R.HOUT, func(x: int, y: int) -> int: return 3 + (1 if Ruis.punt(floori((x + y * 5) / 13.0), y, 6) < 0.2 else 0) - (1 if y < 73 + BOVEN else 0) + (1 if y > 79 + BOVEN else 0), {"kant": false})
	for x: int in [66, 204]: for i in 4: d.blok(x - 7, 71 + i * 3 + BOVEN, x + 7, 73 + i * 3 + BOVEN, R.RIET, 2 + i % 2, {"lijn": false, "kant": false})      # touw om de balk

# ------------------------------------------------------------------ de vloer

static func _vloer(d: Vel) -> void:
	var y := M.GROND
	var rij := 0
	while y < 360:
		var hoog := roundi(6.0 + (y - M.GROND) / 11.0)
		for j in hoog:
			if y + j >= 360: break
			for x in 270:
				var u := x + Ruis.heel(rij, 4, 3) % 90
				var k := floori(u / 90.0)
				var t := 2 + Ruis.heel(k, rij, 21) % 2
				if j == hoog - 1: t = 5
				elif posmod(u, 90) == 0: t = 5
				elif j == 0: t -= 1
				elif Ruis.punt(floori((x + j * 5) / 11.0), y + j, 6) < 0.14: t += 1
				d.zet(x, y + j + BOVEN, R.VLOERHOUT, t)
		y += hoog
		rij += 1
	# zand dat door de deur naar binnen waaide
	for q: Array in [[244, 252, 34, 7], [262, 268, 22, 6], [214, 340, 40, 8], [40, 346, 34, 7]]:
		for yy in range(q[1] - q[3], q[1] + q[3] + 1):
			for x in range(q[0] - q[2], q[0] + q[2] + 1):
				if yy < M.GROND or yy > 359: continue
				var r := (Vector2(x + 0.5 - q[0], yy + 0.5 - q[1]) / Vector2(q[2], q[3])).length() + (Ruis.vlek(x * 1.0, yy * 2.6, 7.0, 13) - 0.5) * 0.55
				if r < 0.75 or r < 0.95 and (x + yy) % 2 == 0: d.zet(x, yy + BOVEN, R.ZAND, 1 + (1 if Ruis.vlek(x * 0.8, yy * 3.0, 6.0, 4) > 0.55 else 0))
	# een rond kleed van gevlochten riet, waar de beer op zit
	for yy in range(272, 330):
		for x in range(48, 240):
			var r := (Vector2(x + 0.5 - 142, yy + 0.5 - 300) / Vector2(92, 25)).length()
			if r > 1.0: continue
			var ring := floori(r * 9.0)
			d.zet(x, yy + BOVEN, R.KORAAL if ring == 6 else R.RIET, (1 if ring % 2 == 0 else 2) + (1 if posmod(x + ring * 3, 5) == 0 else 0) + (3 if r > 0.965 else 0))

## Zoveel donkerder is het onder en achter wat er staat (alleen op de vloer).
static func schaduw(x: int, y: int) -> float:
	if y < M.GROND: return 0.0
	if x < M.BED.end.x + 3 and y < 262: return 2.0 if y < 257 else 1.0
	var p := Vector2(x + 0.5, y + 0.5)
	if ((p - Vector2(40, 303)) / Vector2(46, 5)).length() < 1.0: return 1.0
	return 0.0
