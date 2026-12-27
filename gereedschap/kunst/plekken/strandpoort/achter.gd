# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er achter de losse dingen ligt: een hete ochtendlucht, een streep zee, de witte muur met de stenen poort, en de grond ervoor.
##   Achter.lucht(x, y) -> Color        van rij 0 tot de einder; onder nul voor de lucht boven het beeld
##   Achter.teken(schaduw) -> Image     270 bij 360, alles onder de lucht. schaduw(x, y) -> float: 0 = in de zon, 1 = in de schaduw van iets
const Doek := preload("res://beeld1/doek.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/strandpoort/maten.gd")
const R := preload("res://plekken/strandpoort/rijen.gd")

## Van blauw boven naar bijna wit geel bij de zee: zo heet is het al.
const HEMEL: Array = [Color("#84C3EC"), Color("#90CBEE"), Color("#9FD4EF"), Color("#B8E0EE"), Color("#CCE8EA"), Color("#DEEEE2"), Color("#EDF2D9"), Color("#F9F3CF"), Color("#FFF3C8"), Color("#FFF7D8")]
const ZON := Vector2(216, 46)

static func lucht(x: int, y: int) -> Color:
	var af := (Vector2(x + 0.5, y + 0.5) - ZON).length()
	if af < 13.4: return Color("#FFFFF6")
	if af < 15.0: return Color("#FFFBDD")
	var t := 0.6 + 8.6 * pow(maxf(0.0, y) / M.EINDER, 1.1) + minf(0.0, y) / 60.0
	if af < 52.0: t = maxf(t, lerpf(9.0, minf(8.0, t), (af - 15.0) / 37.0))
	# lange zachte stralen, om en om
	elif posmod(floori(((Vector2(x, y) - ZON).angle() + PI) / TAU * 16.0), 2) == 0 and af < 128.0: t += 0.75 * (1.0 - (af - 52.0) / 76.0)
	return HEMEL[clampi(Doek.trap(t, x, y), 0, HEMEL.size() - 1)]

static func teken(schaduw: Callable) -> Image:
	var d := Vel.new(270, 360)
	_zee(d)
	_muur(d)
	_grond(d)
	_blok(d)
	return d.klaar(func(x: int, y: int) -> float: return (0.0 if y < M.MUUR else schaduw.call(x, y) * 2.0))

# ------------------------------------------------------------------ de zee

static func _zee(d: Vel) -> void:
	for y in range(M.EINDER, M.MUUR + 2):
		var diep := y - M.EINDER
		for x in 270:
			var t := 1.0 + 3.0 * pow(diep / 40.0, 0.7) + (Ruis.vlek(x * 0.5, y * 3.4, 17.0, 3) - 0.5) * 1.2
			var golf := Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 11) / (3.0 + diep / 9.0)), y, 8)
			if diep == 0: t = 0.0
			elif golf > 0.93 - 0.10 * maxf(0.0, 1.0 - absf(x - ZON.x) / (18.0 + diep)): t -= 2.0      # onder de zon glinstert het meer
			elif golf < 0.05: t += 0.8
			d.zet(x, y, R.ZEE, clampi(int(t), 0, 6))
	# een smalle kust in de verte, bijna weg in de hitte
	for x in range(96, 206):
		var hoog := roundi(4.6 * sin((x - 96) / 110.0 * PI) * (0.8 + 0.2 * sin(x * 0.13)))
		for j in maxi(0, hoog): d.kleur(x, M.EINDER - 1 - j, Color("#DDE3D3") if j == hoog - 1 else Color("#CBD8D2"))

# ------------------------------------------------------------------ de muur

## Witte kalk op grote stenen. Hier en daar is de kalk weg.
static func _muur(d: Vel) -> void:
	for y in range(M.MUUR, M.GROND):
		var rij := floori((y - M.MUUR) / 13.0)
		for x in 270:
			var u := x + (11 if rij % 2 else 0)
			var k := floori(u / 23.0)
			var naad := posmod(y - M.MUUR, 13) == 12 or posmod(u, 23) == 0
			var kaal := Ruis.vlek(x * 1.0, y * 1.35, 15.0, 7) > 0.725 or y > M.GROND - 9 + 3 * Ruis.vlek(x * 1.0, 1.0, 9.0, 2)
			if kaal: d.zet(x, y, R.BLOK, 4 if naad else 2 + Ruis.heel(k, rij, 5) % 2)
			else: d.zet(x, y, R.KALK, (2 if naad and Ruis.punt(x / 5, y / 5, 4) < 0.6 else 1) + (1 if y > M.GROND - 26 and Ruis.punt(x / 3, y, 6) < 0.12 else 0))
	# een rand van platte stenen bovenop
	for y in range(M.MUUR - 4, M.MUUR + 4):
		for x in 270:
			var n := posmod(x + 4, 27) == 0
			d.zet(x, y, R.BLOK, 5 if y == M.MUUR + 3 else 4 if n else 0 if y < M.MUUR - 2 else 1 if y < M.MUUR + 1 else 2)

## De stenen om de poort: twee dikke zuilen en een boog, met een brede rand erop waar Moenier zit.
static func _blok(d: Vel) -> void:
	var b := M.BLOK
	for y in range(b.position.y, b.end.y + 3):
		var rij := floori((y - b.position.y) / 14.0)
		for x in range(b.position.x, b.end.x):
			var u := x - b.position.x + (9 if rij % 2 else 0)
			var naad := posmod(y - b.position.y, 14) == 13 or posmod(u, 18) == 0
			var t: int = 4 if naad else 1 + (Ruis.heel(floori(u / 18.0), rij, 9) % 5) / 4
			if x < b.position.x + 2: t += 2
			elif x >= b.end.x - 2: t -= 1
			elif not naad and Ruis.punt(x / 2, y / 2, 12) < 0.035: t += 1
			d.zet(x, y, R.BLOK, t)
	# de boog: wigvormige stenen rondom de opening
	for y in range(M.BOOG - M.HALF - 10, M.BOOG + 1):
		for x in range(M.HART - M.HALF - 10, M.HART + M.HALF + 10):
			var q := Vector2(x + 0.5 - M.HART, y + 0.5 - M.BOOG)
			var r := q.length()
			if r < M.HALF or r > M.HALF + 9.0: continue
			var h := fposmod(rad_to_deg(q.angle()) + 180.0, 180.0) / (180.0 / 13.0)
			var steen := floori(h)
			var t := 1 + steen % 2
			if absf(h - roundf(h)) * r * 0.242 < 0.6 or r > M.HALF + 8.0: t = 4
			elif r < M.HALF + 1.4: t = 3
			d.zet(x, y, R.BLOK, t)
	# de rand
	d.blok(b.position.x - 5, b.position.y, b.end.x + 8, b.position.y + 6, R.BLOK, func(x: int, y: int) -> int: return 3 if posmod(x + 5, 22) == 0 else 0 if y < b.position.y + 2 else 1)
	d.blok(b.position.x - 2, b.position.y + 6, b.end.x + 2, b.position.y + 9, R.BLOK, 4)
	# een drempel
	d.blok(b.position.x - 3, M.GROND - 1, b.end.x + 3, M.GROND + 5, R.BLOK, func(x: int, _y: int) -> int: return 4 if posmod(x, 21) == 0 else 1)

# ------------------------------------------------------------------ de grond

## Lichte stenen, en waaiers van zand die onder de poort door gewaaid zijn.
static func _grond(d: Vel) -> void:
	var y := M.GROND
	var rij := 0
	while y < 360:
		var hoog := roundi(5.0 + (y - M.GROND) / 14.0)
		var breed := 17.0 + (y - M.GROND) / 5.5
		for j in hoog:
			if y + j >= 360: break
			for x in 270:
				var u := (x - 135.0) / breed + (0.5 if rij % 2 else 0.0)
				var k := floori(u)
				var f := (u - k) * breed
				var toon: int = [1, 2, 1, 1, 2, 1, 2, 1, 2][Ruis.heel(k, rij, 21) % 9]
				if j == hoog - 1 or f < 1.0: toon = 4
				elif j == 0 or f > breed - 1.6: toon -= 1
				elif Ruis.punt(x / 2, y + j, 6) < 0.03: toon += 1
				d.zet(x, y + j, R.PLAVEI, maxi(0, toon))
		y += hoog
		rij += 1
	for q: Array in [[123, 257, 46, 9], [98, 262, 30, 7], [150, 264, 26, 6], [262, 256, 30, 7], [6, 300, 26, 7], [214, 336, 40, 9], [60, 340, 34, 7]]:
		for yy in range(q[1] - q[3], q[1] + q[3] + 1):
			for x in range(q[0] - q[2], q[0] + q[2] + 1):
				if yy < M.GROND: continue
				var r := (Vector2(x + 0.5 - q[0], yy + 0.5 - q[1]) / Vector2(q[2], q[3])).length() + (Ruis.vlek(x * 1.0, yy * 2.6, 7.0, 13) - 0.5) * 0.55
				if r < 0.8 or r < 1.0 and (x + yy) % 2 == 0: d.zet(x, yy, R.ZAND, 1 + (1 if Ruis.vlek(x * 0.8, yy * 3.0, 6.0, 4) > 0.58 else 0) - (1 if Ruis.punt(x, yy, 3) > 0.97 else 0))
