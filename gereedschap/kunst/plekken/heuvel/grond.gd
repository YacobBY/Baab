# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De grond boven op de heuvel: gras, en een zandpad dat van de deur langs de muur loopt en rechts over de rand naar beneden verdwijnt.
##   Grond.teken(schaduw) -> Image      schaduw(x, y) -> float: 0 = in de zon, 1 = in de schaduw van iets
const Doek := preload("res://beeld1/doek.gd")
const Ruis := preload("res://kern/ruis.gd")
const T := preload("res://beeld1/rijen.gd")
const R := preload("res://plekken/heuvel/rijen.gd")

const MUUR := 262                      ## de voet van de muur

## De bovenrand van de grond: recht langs de muur, en daarnaast de ronde rug van de heuvel.
static func rand(x: float) -> float:
	if x < 196.0: return MUUR
	var u := (x - 196.0) / 74.0
	return 258.0 - 9.0 * sin(clampf(u * 1.05, 0.0, 1.0) * PI * 0.62) + 2.0 * u

## Waar het pad loopt: [bovenkant, onderkant] op deze x.
static func pad(x: float) -> Vector2:
	var boven := 260.0 if x < 76.0 else 261.0 + 13.0 * smoothstep(76.0, 100.0, x)
	boven = lerpf(boven, rand(x) - 1.0, smoothstep(196.0, 236.0, x))
	var onder := 322.0 + 5.0 * sin(x * 0.021 + 0.6)
	onder = lerpf(onder, rand(x) + 6.0, smoothstep(206.0, 274.0, x))
	return Vector2(boven, onder)

static func teken(schaduw: Callable) -> Image:
	var d := Doek.new(270, 360)
	for y in range(246, 360):
		for x in 270:
			if y < rand(x): continue
			var p := pad(x)
			var ruw := (Ruis.vlek(x * 1.4, y * 2.2, 7.0, 4) - 0.5) * 7.0
			var in_ := minf(y - p.x - (ruw if x > 74 else 0.0), p.y - y + ruw)
			var toon := 0
			if in_ > 0.0:
				toon = 1 if Ruis.vlek(x * 0.8, y * 2.0, 15.0, 11) < 0.62 else 2
				if in_ < 1.6: toon += 1
				var korrel := Ruis.punt(x / 2, y, 6)
				if korrel < 0.022: toon += 2
				elif korrel > 0.975: toon -= 1
				d.zet(x, y, R.ZAND, toon)
			else:
				var ver := (y - 250.0) / 110.0
				toon = 2 + (1 if Ruis.vlek(x * 0.9, y * 2.3, 13.0, 3) < 0.42 else 0) + (1 if Ruis.vlek(x * 0.7, y * 1.6, 24.0, 17) < 0.36 else 0)
				if in_ > -1.6: toon += 1
				if y - rand(x) < 2.0: toon -= 1
				var spriet := Ruis.punt(x, y / 2, 8)
				if spriet < 0.05 + ver * 0.05: toon += 1
				elif spriet > 0.96 - ver * 0.04: toon -= 1
				d.zet(x, y, R.GRAS, toon)
	_stenen(d)
	_sporen(d)
	for y in 4: for x in range(8 - y / 2, 77 + y / 2): d.zet(x, MUUR + y, T.STEEN, [-1, 1, 1, 4][y] + (1 if posmod(x + 3, 23) == 0 and y < 3 else 0))      # de drempel van de tuindeur
	_gras(d)
	return d.klaar(func(x: int, y: int) -> float: return schaduw.call(x, y) * 1.9)

## Een paar platte stenen, half in het zand: net iets lichter, met een donker randje aan de onderkant.
static func _stenen(d: Doek) -> void:
	for q: Array in [[24, 272, 7, 2], [49, 280, 9, 2], [28, 291, 8, 2], [60, 295, 10, 3], [92, 303, 9, 2], [122, 314, 11, 3], [152, 299, 8, 2], [16, 309, 9, 3], [98, 286, 7, 2], [180, 283, 7, 2], [238, 273, 7, 2], [251, 263, 5, 1], [222, 289, 8, 2]]:
		for y in range(q[1] - q[3], q[1] + q[3] + 1):
			for x in range(q[0] - q[2], q[0] + q[2] + 1):
				var af := Vector2((x + 0.5 - q[0]) / q[2], (y + 0.5 - q[1]) / (q[3] + 0.5)).length() + (Ruis.vlek(x, y * 2.0, 4.0, q[0]) - 0.5) * 0.45
				if af < 1.0: d.zet(x, y, R.ZAND, 3 if y == q[1] + q[3] or af > 0.80 and y > q[1] else 0 if y < q[1] and af > 0.45 else 1)

## De sporen van het karretje: twee dunne lijnen die van de rand van de heuvel komen.
static func _sporen(d: Doek) -> void:
	for baan: Array in [[[262, 254], [250, 268], [234, 292], [220, 316]], [[252, 253], [238, 270], [214, 298], [186, 317]]]:
		var c := Curve2D.new()
		for i in baan.size():
			var a := Vector2(baan[maxi(0, i - 1)][0], baan[maxi(0, i - 1)][1])
			var b := Vector2(baan[mini(baan.size() - 1, i + 1)][0], baan[mini(baan.size() - 1, i + 1)][1])
			c.add_point(Vector2(baan[i][0], baan[i][1]), (a - b) / 6.0, (b - a) / 6.0)
		for q in c.tessellate(4, 4.0).size() * 12:
			var p := c.sample_baked(q / float(c.tessellate(4, 4.0).size() * 12) * c.get_baked_length())
			if d._rij[int(p.y) * 270 + mini(269, int(p.x))] != Doek.LEEG and Ruis.punt(int(p.x), int(p.y), 44) < 0.8: d.tint(int(p.x), int(p.y), 1)

## Pollen gras en bloemetjes: ver weg klein, vooraan groot.
static func _gras(d: Doek) -> void:
	for i in 210:
		var x := Ruis.heel(i, 1, 51) % 270
		var y := 252 + int(pow(Ruis.punt(i, 2, 51), 0.8) * 106.0)
		if y < rand(x) + 1.0: continue
		var p := pad(x)
		if y > p.x - 1.0 and y < p.y + 3.0: continue
		var h := 2 + int((y - 250) / 26.0) + Ruis.heel(i, 3, 51) % 2
		for k in 3:
			var scheef: int = [-1, 0, 1][k]
			for j in h - absi(scheef): d.zet(x + k * 2 - 2 + (scheef if j > h / 2 else 0), y - j, R.GRAS, 4 if j < h / 2 else 1 + k % 2)
	for i in 64:
		var x := Ruis.heel(i, 1, 61) % 270
		var y := 253 + int(pow(Ruis.punt(i, 2, 61), 0.7) * 104.0)
		var p := pad(x)
		if y < rand(x) + 2.0 or y > p.x - 2.0 and y < p.y + 4.0: continue
		var kl: Array = [T.STEEN, T.STEEN, T.CITROEN, T.BLOEM][Ruis.heel(i, 3, 61) % 4]
		if y > 322: d.stempel(x, y - 6, [".a.", "aha", ".a.", ".g.", ".g."], {"a": [kl, 0], "h": [T.CITROEN, 1], "g": [R.GRAS, 4]})
		else: d.stempel(x, y - 3, ["aa", ".g"] if i % 2 else ["a", "g"], {"a": [kl, 0], "g": [R.GRAS, 4]})
