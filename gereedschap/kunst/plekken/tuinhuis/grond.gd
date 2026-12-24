# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De grond voor het tuinhuis: gras, en een paadje van platte stenen dat bij het deurtje begint en rechts door de haag gaat.
##   Grond.teken(nacht) -> Image      270 breed en 360 hoog, leeg boven de grond
const Ruis := preload("res://kern/ruis.gd")
const Doek := preload("res://beeld1/doek.gd")
const T := preload("res://beeld1/rijen.gd")

const TOP := 292
const PAD := [[62, 292, 13.0], [66, 299, 12.0], [84, 306, 9.0], [120, 309, 7.0], [170, 306, 6.6], [214, 301, 6.0], [250, 297, 5.4], [280, 295, 5.2]]      ## x, y, half zo breed
const GRAS: Array = [Color("#E4F0A6"), Color("#CBE394"), Color("#B0D585"), Color("#97C67C"), Color("#7FB577"), Color("#699F72"), Color("#56896D"), Color("#477168")]
const STEEN: Array = [Color("#FFF8E6"), Color("#F9EBD3"), Color("#EEDAC3"), Color("#DDC5B6"), Color("#C4ABA8"), Color("#A68F98")]

## Hoe ver dit punt van het midden van het paadje ligt, met 1 = op de rand. Naar je toe is alles breder: een pixel omlaag telt voor twee opzij.
static func _pad(x: float, y: float) -> float:
	var beste := 9.0
	for i in PAD.size() - 1:
		var a := Vector2(PAD[i][0], PAD[i][1] * 2.0)
		var b := Vector2(PAD[i + 1][0], PAD[i + 1][1] * 2.0)
		var q := Vector2(x, y * 2.0)
		var t := clampf((q - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
		beste = minf(beste, (q - a.lerp(b, t)).length() / (lerpf(PAD[i][2], PAD[i + 1][2], t) * 1.5))
	return beste

static func teken(_nacht: bool) -> Image:
	var d := Doek.new(270, 360)
	for y in range(TOP, 360):
		for x in 270:
			var diep := (y - TOP) / 68.0
			var t := 2.6 + (Ruis.vlek(x * 0.8, y * 2.3, 13.0, 5) - 0.5) * 2.2 + (Ruis.vlek(x, y * 2.0, 5.0, 8) - 0.5) * 1.0 - 0.5 * diep
			if y < TOP + 5: t += (1.0 - (y - TOP) / 5.0) * 2.2                   # tegen het huis en het muurtje aan is het donker
			d.zet(x, y, GRAS, clampi(roundi(t), 1, 6))
	_sprieten(d)
	for y in range(TOP, 340):
		for x in 270:
			var af := _pad(x + 0.5, y + 0.5) + (Ruis.vlek(x * 1.3, y * 2.6, 5.0, 3) - 0.5) * 0.5
			if af >= 1.0: continue
			var q := _steen(x + 0.5, y + 0.5)
			if q[1] < 1.5: d.zet(x, y, GRAS, 5 if Ruis.punt(x, y, 4) < 0.6 else 4)      # gras tussen de stenen
			else:
				var toon: float = 1.4 + (q[0] % 5) * 0.32 + (Ruis.vlek(x, y * 2.0, 4.0, 6) - 0.5) * 0.8
				if _steen(x + 0.5, y - 0.5)[1] < 1.5 or _steen(x + 1.5, y + 0.5)[1] < 1.5: toon -= 1.2
				elif _steen(x + 0.5, y + 1.5)[1] < 1.5: toon += 2.0
				if y < TOP + 3: toon += 1.2
				d.zet(x, y, STEEN, clampi(roundi(toon), 0, 5))
	return d.klaar(func(_x: int, _y: int) -> float: return 0.0)

## Bij welke steen dit punt hoort, en hoe ver het van de voeg af ligt.
static func _steen(x: float, y: float) -> Array:
	const BREED := 15.0
	const HOOG := 5.6
	var c := Vector2i(floori(x / BREED), floori(y / HOOG))
	var een := 1e9
	var twee := 1e9
	var wie := 0
	for j in range(-1, 2): for i in range(-1, 2):
		var k := c + Vector2i(i, j)
		var m := Vector2((k.x + 0.5 + (Ruis.punt(k.x, k.y, 31) - 0.5) * 0.7 + (0.5 if posmod(k.y, 2) else 0.0)) * BREED, (k.y + 0.5 + (Ruis.punt(k.x, k.y, 32) - 0.5) * 0.4) * HOOG)
		var af := ((Vector2(x, y) - m) * Vector2(1.0, 2.5)).length()
		if af < een:
			twee = een
			een = af
			wie = Ruis.heel(k.x, k.y, 33)
		elif af < twee: twee = af
	return [wie, twee - een]

## Losse sprieten en polletjes, van achter naar voren, naar voren toe groter; op het paadje niet.
static func _sprieten(d: Doek) -> void:
	for i in 210:
		var x := Ruis.heel(i, 1, 41) % 268 + 1
		var y := TOP + 3 + int(pow(Ruis.punt(i, 2, 41), 0.9) * 64.0)
		if _pad(x, y) < 1.3: continue
		var hoog := 2 + int((y - TOP) / 24.0) + Ruis.heel(i, 3, 41) % 2
		var licht := Ruis.heel(i, 4, 41) % 3 == 0
		for q: Array in [[0, 0], [-1, 1], [2, 1]] if i % 3 else [[0, 0]]:
			for k in hoog - q[1]: d.zet(x + q[0] + (1 if k == hoog - 1 - q[1] and i % 2 else 0), y - k, GRAS, (1 if k > 0 else 2) if licht else 4 + (0 if k > 0 else 1))
