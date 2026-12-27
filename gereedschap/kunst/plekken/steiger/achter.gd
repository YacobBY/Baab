# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er achter de losse dingen ligt: een lichte lucht met nevel, de zee, de rots van de toren, de open deur van de zeepoort, en de planken van de steiger.
##   Achter.lucht(x, y) -> Color        van rij 0 tot de einder; onder nul voor de lucht boven het beeld
##   Achter.teken(schaduw) -> Image     270 bij 360, alles onder de lucht. schaduw(x, y) -> float: 0 = in de zon, 1 = in de schaduw van iets
const Doek := preload("res://beeld1/doek.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/steiger/maten.gd")
const R := preload("res://plekken/steiger/rijen.gd")

## Van zacht blauw boven naar bijna wit bij de zee: daar hangt de nevel.
const HEMEL: Array = [Color("#9CCBE8"), Color("#A9D3EB"), Color("#B8DBED"), Color("#C7E3EE"), Color("#D5EAEF"), Color("#E2F0EF"), Color("#ECF4EF"), Color("#F4F6EE")]
const EIND := 7.4

static func lucht(x: int, y: int) -> Color:
	var t := 0.4 + 7.0 * pow(maxf(0.0, y) / M.EINDER, 1.15) + minf(0.0, y) / 90.0 + (Ruis.vlek(x * 0.35, y * 2.4, 19.0, 4) - 0.5) * (1.6 if y > 30 else maxf(0.0, y) / 19.0)
	return HEMEL[clampi(Doek.trap(t, x, y), 0, HEMEL.size() - 1)]

static func teken(schaduw: Callable) -> Image:
	var d := Vel.new(270, 360)
	_zee(d)
	_rots(d)
	_deur(d)
	_dek(d)
	return d.klaar(func(x: int, y: int) -> float: return schaduw.call(x, y) * 2.0)

## Bij de einder is de zee bijna zo licht als de lucht; dichterbij wordt hij blauwgroen, met lange lage golven.
static func _zee(d: Vel) -> void:
	for y in range(M.EINDER, M.RAND + 2):
		var diep := (y - M.EINDER) / float(M.RAND - M.EINDER)
		for x in 270:
			var t := 0.2 + 4.4 * pow(diep, 0.62) + (Ruis.vlek(x * 0.32, y * (3.0 - 1.6 * diep), 15.0, 3) - 0.5) * (0.6 + 1.3 * diep)
			var breed := 4.0 + diep * 15.0
			var golf := Ruis.punt(floori((x + Ruis.heel(y / (1 + int(diep * 2.0)), 1, 3) % 23) / breed), y / (1 + int(diep * 2.0)), 8)
			if golf > 0.94: t -= 1.3
			elif golf < 0.05: t += 0.8
			if y > M.RAND - 6: t += 1.6                       # in de schaduw van de steiger
			d.zet(x, y, R.NEVELZEE, clampi(Doek.trap(t, x, y), 0, 7))

## Een lage grijze rots, ver weg en dus bleek.
static func _rots(d: Vel) -> void:
	var m := Vector2(M.TOREN)
	d.vh([[m.x - 18, m.y + 4], [m.x - 14, m.y - 2], [m.x - 8, m.y - 5], [m.x + 1, m.y - 6], [m.x + 9, m.y - 4], [m.x + 14, m.y + 1], [m.x + 19, m.y + 4]], R.NEVELZEE, func(x: int, y: int) -> int: return 5 + (1 if Ruis.vlek(x * 1.0, y * 2.0, 5.0, 3) > 0.55 else 0) - (1 if x > m.x + 3 and y < m.y else 0))
	for x in range(int(m.x) - 19, int(m.x) + 20): if posmod(x * 3, 7) < 5: d.kleur(x, int(m.y) + 4, Color("#F6FAF6"))

## De deur van de zeepoort staat open, met zijn binnenkant naar ons toe: brede planken met twee balken eroverheen. Rechts de stenen waar hij aan hangt.
static func _deur(d: Vel) -> void:
	var r := M.DEUR
	d.blok(262, 78, 290, M.RAND + 2, R.PLAVEI, func(x: int, y: int) -> int: return 5 if posmod(y - 78, 17) == 0 or x == 262 else 2 + Ruis.heel(floori((y - 78) / 17.0), 1, 5) % 2)
	var top := func(x: float) -> float: return r.position.y + 13.0 * pow(1.0 - clampf((x - r.position.x) / 40.0, 0.0, 1.0), 2.0)      # van boven is hij rond, zoals de poort
	d._vorm(Rect2(r), func(q: Vector2) -> bool: return q.x > r.position.x and q.x < 266 and q.y < r.end.y and q.y > top.call(q.x), R.TEAL, func(x: int, y: int) -> int:
		var u := x - r.position.x
		var plank := floori(u / 13.0)
		var f := posmod(u, 13)
		var n := Ruis.punt(floori((y + plank * 9) / 11.0), x, 14)
		return 3 + plank % 2 + (3 if f == 0 else 0) + (1 if n < 0.15 else -1 if n > 0.92 else 0) + (1 if y > r.end.y - 10 else 0), {})
	for y0: int in [138, 214]:
		d.blok(r.position.x + 2, y0, 266, y0 + 9, R.TEAL, func(x: int, y: int) -> int: return 2 + (1 if Ruis.punt(floori((x + y * 5) / 9.0), y, 4) < 0.2 else 0))
		for x: int in [222, 235, 248, 260]: d.ov(x + 0.5, y0 + 4.5, 1.5, 1.5, R.IJZER, 3, {"lijn": false})
	d.st([[r.position.x + 0.5, top.call(r.position.x) + 1], [r.position.x + 0.5, r.end.y]], 1.0, R.TEAL, 8, {"kant": false, "lijn": false})
	for y0: int in [118, 196]: d.blok(252, y0, 270, y0 + 6, R.IJZER, 4, {"rond": 2.0})      # scharnieren

## Planken van links naar rechts, dichterbij steeds breder, en aan de zeekant een dikke balk.
static func _dek(d: Vel) -> void:
	var y := M.RAND
	var rij := 0
	while y < 360:
		var hoog := roundi(6.0 + (y - M.RAND) / 11.0)
		for j in hoog:
			if y + j >= 360: break
			for x in 270:
				var lang := 74.0 + (y - M.RAND) * 0.5
				var u := x + Ruis.heel(rij, 3, 5) % 74
				var k := floori(u / lang)
				var f := u - k * lang
				var toon: int = 1 + [0, 1, 0, 1, 1, 0, 1][Ruis.heel(k, rij, 21) % 7]
				var n := Ruis.punt(floori((x + rij * 13) / 13.0), y + j, 7)
				if n < 0.12: toon += 1
				elif n > 0.93: toon -= 1
				if j == hoog - 1: toon = 6
				elif f < 1.0: toon = 5
				elif j == 0: toon -= 1
				elif hoog > 7 and j in [2, hoog - 3] and (absf(f - 5.0) < 1.0 or absf(f - lang + 5.0) < 1.0): toon = 5      # spijkers
				d.zet(x, y + j, R.DEK, maxi(0, toon))
		y += hoog
		rij += 1
	d.blok(-2, M.RAND - 4, 272, M.RAND + 3, R.HOUT, func(x: int, yy: int) -> int: return 5 if posmod(x + 20, 96) == 0 else 2 + (1 if Ruis.punt(floori((x + yy * 5) / 11.0), yy, 4) < 0.2 else 0))

## Nevel die over het water schuift, vier beeldjes: lange zachte banen, doorzichtig. dicht: 0 gewoon; 1 en 2: hij komt dichterbij, tot er bijna niets meer te zien is. Voetpunt: links boven.
static func nevel(p := {}) -> RefCounted:
	const Art := preload("res://kern/art.gd")
	const TOP := 96
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 66, false, Image.FORMAT_RGBA8)
	for y in 66:
		for x in 270:
			var hart := 1.0 - absf(y - 32.0) / 33.0
			var n := Ruis.vlek((x + k * 3) * 0.45, y * 2.1 + 0.4 * k, 14.0, 9)
			var a := clampf((n - 0.40) * 3.0, 0.0, 1.0) * clampf(hart * 1.7, 0.0, 1.0) * 0.86
			a = floorf(a * 5.0 + (0.5 if (x + y) % 2 == 0 else 0.0)) / 5.0
			if a > 0.0: img.set_pixel(x, y, Color(Color("#F6F9F4"), a * 0.86))
	return Art.Plaat.new(img, 0, TOP)

## Kleine lichtjes op het water, vier beeldjes. Voetpunt: links boven.
static func glinster(p := {}) -> RefCounted:
	const Art := preload("res://kern/art.gd")
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, M.RAND - 4 - 150, false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in 270:
			var s := floori((x + Ruis.heel(y, 7, 3) % 17) / (4.0 + y / 12.0))
			if Ruis.punt(s, y * 4 + (k + s % 3) % 4, 31) < 0.022: img.set_pixel(x, y, Color("#F8FCF8"))
	return Art.Plaat.new(img, 0, 150)
