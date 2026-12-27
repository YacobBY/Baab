# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er achter de losse dingen ligt: een koude ochtendlucht, een platte grijze zee, de muur van de haven met de stenen om de poort, en de grond ervoor.
##   Achter.lucht(x, y) -> Color        van rij 0 tot de einder; onder nul voor de lucht boven het beeld
##   Achter.teken(schaduw) -> Image     270 bij 360, alles onder de lucht. schaduw(x, y) -> float: 0 = in het licht, 1 = in de schaduw van iets
const Doek := preload("res://beeld1/doek.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/zeepoort/maten.gd")
const R := preload("res://plekken/zeepoort/rijen.gd")

## Van grijsblauw boven naar een bleke streep licht vlak boven zee: de zon is er nog niet.
const HEMEL: Array = [Color("#93ACCB"), Color("#9FB6D0"), Color("#ADC1D5"), Color("#BCCBD9"), Color("#CBD5DC"), Color("#D9DDDE"), Color("#E6E2DE"), Color("#F0E5DC"), Color("#F8E8DA"), Color("#FDEBDA")]

static func lucht(x: int, y: int) -> Color:
	var t := 0.4 + 8.4 * pow(maxf(0.0, y) / M.EINDER, 1.25) + minf(0.0, y) / 60.0
	# lange, dunne wolkenbanken
	var band := Ruis.vlek(x * 0.45 + 40.0, y * 3.1, 26.0, 11)
	if band > 0.62: t += 0.9
	return HEMEL[clampi(Doek.trap(t, x, y), 0, HEMEL.size() - 1)]

static func teken(schaduw: Callable) -> Image:
	var d := Vel.new(270, 360)
	_zee(d)
	_muur(d)
	_grond(d)
	_blok(d)
	return d.klaar(func(x: int, y: int) -> float: return (0.0 if y < M.MUUR else schaduw.call(x, y) * 2.0))

static func _zee(d: Vel) -> void:
	for y in range(M.EINDER, M.MUUR + 2):
		var diep := y - M.EINDER
		for x in 270:
			var t := 1.2 + 2.6 * pow(diep / 40.0, 0.6) + (Ruis.vlek(x * 0.35, y * 4.2, 19.0, 3) - 0.5) * 0.9
			if diep == 0: t = 0.0
			elif Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 17) / (6.0 + diep / 6.0)), y, 8) > 0.95: t -= 1.0      # bijna geen golf
			d.zet(x, y, R.GRIJS, clampi(int(t), 0, 6))
	# een rots onder de toren
	for q: Array in [[M.TOREN.x - 1, M.TOREN.y + 7, 24, 9], [M.TOREN.x + 15, M.TOREN.y + 10, 12, 7], [M.TOREN.x - 18, M.TOREN.y + 11, 9, 5]]:
		d.ov(q[0], q[1], q[2], q[3], R.HAVEN, func(x: int, y: int) -> int: return 4 + (1 if y > q[1] + 1 else 0) + (1 if Ruis.punt(x / 3, y / 2, 5) < 0.3 else 0) - (1 if Ruis.punt(x / 4, y / 2, 9) > 0.85 else 0), {})

# ------------------------------------------------------------------ de muur

## Grote grijze blokken, onderaan groen van het wier: zo hoog komt het water.
static func _muur(d: Vel) -> void:
	for y in range(M.MUUR, M.GROND):
		var rij := floori((y - M.MUUR) / 16.0)
		for x in 270:
			var u: int = x + [0, 15, 7][rij % 3]
			var k := floori(u / 31.0)
			var naad := posmod(y - M.MUUR, 16) == 15 or posmod(u, 31) == 0
			var nat := M.GROND - 17 + int(9.0 * Ruis.vlek(x * 1.0, 1.0, 13.0, 2))
			var n := Ruis.punt(x / 2, y / 2, 6)
			if naad: d.zet(x, y, R.HAVEN, 5)
			elif y > nat: d.zet(x, y, R.WIER, 3 + (1 if y > nat + 7 else 0) + (1 if n < 0.18 else 0))
			else: d.zet(x, y, R.HAVEN, 2 + Ruis.heel(k, rij, 5) % 2 + (1 if n < 0.07 else 0) - (1 if posmod(y - M.MUUR, 16) == 0 else 0))
	# een ring in de muur, aan elke kant een
	for x: int in [54, 232]:
		d.blok(x - 2, 176, x + 2, 180, R.IJZER, 4)
		for i in 40:
			var a := i / 40.0 * TAU
			d.zet(roundi(x + 5.0 * cos(a)), roundi(185 + 5.5 * sin(a)), R.IJZER, 3 if a > 3.0 else 5)
	for y in range(M.MUUR - 4, M.MUUR + 4):
		for x in 270: d.zet(x, y, R.KANT, 5 if y == M.MUUR + 3 else 4 if posmod(x + 9, 34) == 0 else 0 if y < M.MUUR - 2 else 1 if y < M.MUUR + 1 else 2)

static func in_poort(x: float, y: float, meer := 0.0) -> bool:
	if absf(x - M.HART) > M.HALF + meer: return false
	return y >= M.BOOG or Vector2((x - M.HART) / (M.HALF + meer), (y - M.BOOG) / (M.TOP + meer)).length() <= 1.0

## De stenen om de poort: twee dikke zuilen, en een lage boog van wigvormige stenen.
static func _blok(d: Vel) -> void:
	var b := M.BLOK
	for y in range(b.position.y, b.end.y + 2):
		var rij := floori((y - b.position.y) / 17.0)
		for x in range(b.position.x, b.end.x):
			var u := x - b.position.x + (12 if rij % 2 else 0)
			var naad := posmod(y - b.position.y, 17) == 16 or posmod(u, 24) == 0
			var t: int = 4 if naad else 1 + (Ruis.heel(floori(u / 24.0), rij, 9) % 5) / 4
			if x < b.position.x + 2: t += 2
			elif x >= b.end.x - 2: t -= 1
			elif not naad and Ruis.punt(x / 2, y / 2, 12) < 0.05: t += 1
			if y > M.GROND - 14 + 5 * Ruis.vlek(x * 1.0, 3.0, 8.0, 4) and not naad: d.zet(x, y, R.WIER, t + 2)
			else: d.zet(x, y, R.KANT, t)
	for y in range(M.BOOG - M.TOP - 9, M.BOOG + 3):
		for x in range(M.HART - M.HALF - 9, M.HART + M.HALF + 9):
			if in_poort(x + 0.5, y + 0.5) or not in_poort(x + 0.5, y + 0.5, 8.0): continue
			var h := (x + 0.5 - M.HART) / (M.HALF + 6.0) * 6.5 + 0.5
			var t := 1 + posmod(floori(h), 2)
			if absf(h - roundf(h)) < 0.06 or not in_poort(x + 0.5, y + 0.5, 7.0): t = 4
			elif in_poort(x + 0.5, y + 0.5, 1.4): t = 3
			d.zet(x, y, R.KANT, t)
	d.blok(b.position.x - 5, b.position.y, b.end.x + 5, b.position.y + 6, R.KANT, func(x: int, y: int) -> int: return 3 if posmod(x + 5, 26) == 0 else 0 if y < b.position.y + 2 else 1)
	d.blok(b.position.x - 2, b.position.y + 6, b.end.x + 2, b.position.y + 8, R.KANT, 4)

# ------------------------------------------------------------------ de grond

## Grote platte stenen, nat bij het water.
static func _grond(d: Vel) -> void:
	var y := M.GROND
	var rij := 0
	while y < 360:
		var hoog := roundi(6.0 + (y - M.GROND) / 13.0)
		var breed := 23.0 + (y - M.GROND) / 4.8
		for j in hoog:
			if y + j >= 360: break
			for x in 270:
				var u := (x - 135.0) / breed + (0.5 if rij % 2 else 0.0)
				var k := floori(u)
				var f := (u - k) * breed
				var toon: int = [1, 2, 1, 2, 2, 1, 2, 1, 2][Ruis.heel(k, rij, 21) % 9]
				if j == hoog - 1 or f < 1.0: toon = 4
				elif j == 0 or f > breed - 1.6: toon -= 1
				elif Ruis.punt(x / 2, y + j, 6) < 0.03: toon += 1
				var nat := (Vector2(x + 0.5 - M.HART, y + j + 0.5 - M.GROND) / Vector2(92, 42)).length() + (Ruis.vlek(x * 1.0, (y + j) * 2.4, 9.0, 13) - 0.5) * 0.3
				if nat < 1.0: toon += 1
				d.zet(x, y + j, R.PLEIN, maxi(0, toon))
		y += hoog
		rij += 1
