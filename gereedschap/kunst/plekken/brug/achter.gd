# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er achter de losse dingen ligt: de ochtendlucht, een berg met een pad naar boven, de overkant, het water in de diepte, en het eind van de stad.
##   Achter.lucht(x, y) -> Color      onder nul voor de lucht boven het beeld
##   Achter.teken() -> Image          270 bij 360, alles onder de lucht
##   Achter.kam(x) -> float           de rij waar de berg begint
const Doek := preload("res://beeld1/doek.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/brug/maten.gd")
const R := preload("res://plekken/brug/rijen.gd")
const HEMEL: Array = [Color("#9CC3E8"), Color("#ABCDEB"), Color("#BCD6EC"), Color("#CEDDE9"), Color("#DFE2E3"), Color("#EEE5DA"), Color("#FAE6CF"), Color("#FFE9C9"), Color("#FFEFD2")]
const KAM := [[-20, 202], [6, 180], [26, 160], [44, 142], [58, 128], [66, 121], [90, 121], [99, 130], [114, 147], [134, 158], [156, 172], [186, 190], [222, 200], [270, 205], [300, 206]]
## Het pad: van de overkant in vier bochten naar de bel.
const PAD := [[104, 212], [110, 202], [96, 194], [66, 186], [58, 178], [72, 170], [102, 163], [104, 156], [88, 150], [68, 145], [66, 139], [80, 134], [88, 128], [82, 122]]

static func lucht(x: int, y: int) -> Color:
	var t := 0.4 + maxf(0.0, y) / 21.0 + minf(0.0, y) / 70.0
	t += 1.5 * maxf(0.0, 1.0 - Vector2((x - 232.0) / 90.0, (y - 150.0) / 80.0).length())      # daar komt de zon zo op
	return HEMEL[clampi(Doek.trap(t, x, y), 0, HEMEL.size() - 1)]

static func kam(x: float) -> float:
	for i in KAM.size() - 1:
		if x <= KAM[i + 1][0]: return lerpf(KAM[i][1], KAM[i + 1][1], (x - KAM[i][0]) / float(KAM[i + 1][0] - KAM[i][0])) + 1.1 * sin(x * 0.31) * float(x < 64.0 or x > 92.0)
	return KAM[-1][1]

static func teken() -> Image:
	var d := Vel.new(270, 360)
	_ver(d)
	_berg(d)
	_overkant(d)
	_water(d)
	_stad(d)
	return d.klaar(func(_x: int, _y: int) -> float: return 0.0)

## Twee rijen heuvels, bijna weg in de nevel.
static func _ver(d: Vel) -> void:
	for x in 270:
		var a := 176.0 - 12.0 * sin((x + 40) * 0.021) - 4.0 * sin(x * 0.07)
		var c := 190.0 - 9.0 * sin((x - 60) * 0.027) - 3.0 * sin(x * 0.11 + 1.0)
		for y in range(int(a), M.VOET + 2): d.kleur(x, y, Color("#D5DEDF") if y < int(a) + 2 else Color("#CAD7DB"))
		for y in range(int(c), M.VOET + 2): d.kleur(x, y, Color("#BFD0D4") if y < int(c) + 2 else Color("#B3C8CE"))

static func _berg(d: Vel) -> void:
	for x in 270:
		var top := kam(x)
		for y in range(int(top), M.VOET + 3):
			var diep := y - top
			var zon := (kam(x - 5) - kam(x + 5)) / 10.0        # de kant van de zon loopt naar rechts af
			var t := 3.0 - (1.3 if zon < -0.1 else 0.0) + (1.0 if zon > 0.25 else 0.0)
			t += (Ruis.vlek(x * 1.0, y * 1.6, 13.0, 3) - 0.5) * 2.2
			if diep < 2.0: t -= 1.6
			t -= 1.6 * clampf((y - 180.0) / 26.0, 0.0, 1.0)     # onderaan hangt nevel
			var rots := Ruis.vlek(x * 1.3 + y * 0.7, y * 0.8, 11.0, 9)
			if rots > 0.69 and diep > 3.0: d.zet(x, y, R.ROTS, clampi(int(t) + (0 if rots > 0.74 else 1), 1, 6))
			else: d.zet(x, y, R.BERG, clampi(int(t) + (1 if Ruis.punt(x / 2, y, 5) < 0.09 else 0), 0, 7))
	var pad := Vel.vloeiend(PAD)
	for i in pad.size() - 1:
		var af := lerpf(4.2, 1.5, i / float(pad.size()))
		var q := Vector2(pad[i][0], pad[i][1])
		var s := Vector2(pad[i + 1][0], pad[i + 1][1])
		for k in 5:
			var m := q.lerp(s, k / 5.0)
			for yy in range(int(m.y - af), int(m.y + af) + 1): for xx in range(int(m.x - af * 1.6), int(m.x + af * 1.6) + 1):
				var u := (Vector2(xx + 0.5, yy + 0.5) - m) / Vector2(af * 1.5, af * 0.8)
				if u.length() <= 1.0 and yy > kam(xx) + 1: d.zet(xx, yy, R.ZAND, 1 if u.y < 0.35 else 3)
	for q: Array in [[20, 184, 4, 5], [34, 172, 3, 4], [122, 178, 4, 5], [12, 196, 5, 6], [46, 200, 5, 6], [120, 196, 5, 6]]:      # struiken
		d.ov(q[0], q[1] - q[3], q[2], q[3], R.WEI, 3, {"bol": true, "lijn": false})

## De overkant: nat gras, het pad naar de brug, en een steile rand van steen naar het water.
static func _overkant(d: Vel) -> void:
	for y in range(M.VOET, M.OEVER): for x in 270:
		var rand := M.VOET + 1.5 * sin(x * 0.09) + 1.0 * sin(x * 0.23)
		if y < rand: continue
		var n := Ruis.vlek(x * 0.8, y * 2.4, 9.0, 6)
		var t := 2 + (1 if n > 0.6 else -1 if n < 0.3 else 0) + (1 if Ruis.punt(x, y / 2, 11) < 0.06 else 0) - (1 if Ruis.punt(x, y, 12) > 0.985 else 0)
		var midden := lerpf(104.0, 172.0, clampf((y - 210.0) / 24.0, 0.0, 1.0))
		var half := lerpf(5.0, 38.0, pow(clampf((y - 208.0) / 28.0, 0.0, 1.0), 1.3)) + 1.6 * sin(y * 0.9)
		if absf(x - midden) < half and y > 208: d.zet(x, y, R.ZAND, 2 + (1 if n > 0.55 else 0) + (1 if absf(x - midden) > half - 1.4 else 0))
		else: d.zet(x, y, R.WEI, clampi(t, 0, 5))
	for y in range(M.OEVER, M.DIEP + 1): for x in 270:
		var u := posmod(x + (9 if y < M.OEVER + 4 else 0), 19)
		d.zet(x, y, R.ROTS, 1 if y == M.OEVER else 6 if u == 0 or y == M.OEVER + 4 else 3 + (y - M.OEVER) / 4 + Ruis.heel(floori(x / 19.0), y / 4, 5) % 2)

static func _water(d: Vel) -> void:
	for y in range(M.DIEP, M.KADE): for x in 270:
		var j := y - M.DIEP
		var t := 6.0 - 2.6 * clampf(j / 26.0, 0.0, 1.0) + (Ruis.vlek(x * 0.5, y * 3.0, 15.0, 3) - 0.5) * 1.4
		var golf := Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 13) / (5.0 + j / 6.0)), y, 8)
		if golf > 0.93: t -= 2.0
		elif golf < 0.06: t += 1.0
		if j == 0: t = 8.0
		elif j == 1: t = 2.0 if Ruis.punt(x / 4, 1, 2) > 0.4 else 5.0
		d.zet(x, y, R.KLOOF, clampi(int(t), 1, 8))

## Het eind van de stad: een rand van platte stenen langs het water, en stoeptegels die nog in de schaduw liggen.
static func _stad(d: Vel) -> void:
	for y in range(M.KADE, M.KADE + 7): for x in 270:
		var naad := posmod(x + 7, 31) == 0
		d.zet(x, y, R.BLOK, 5 if y == M.KADE + 6 else 4 if naad else 0 if y < M.KADE + 2 else 2 if y < M.KADE + 4 else 3)
	var y := M.KADE + 7
	var rij := 0
	while y < 360:
		var hoog := roundi(5.0 + (y - M.KADE) / 12.0)
		var breed := 18.0 + (y - M.KADE) / 4.5
		for j in hoog:
			if y + j >= 360: break
			for x in 270:
				var u := (x - 135.0) / breed + (0.5 if rij % 2 else 0.0)
				var k := floori(u)
				var f := (u - k) * breed
				var toon: int = [2, 3, 2, 2, 3, 2, 3, 2, 3][Ruis.heel(k, rij, 21) % 9]
				if j == hoog - 1 or f < 1.0: toon = 5
				elif j == 0 or f > breed - 1.6: toon -= 1
				d.zet(x, y + j, R.PLAVEI, toon)
		y += hoog
		rij += 1
	for q: Array in [[8, 300, 14, 5], [262, 340, 26, 7], [140, 344, 30, 6]]:      # gras tussen de stenen
		for i in 26:
			var x: int = q[0] + int((Ruis.punt(i, q[0], 3) - 0.5) * 2.0 * q[2])
			var yy: int = q[1] + int((Ruis.punt(i, q[0], 4) - 0.5) * 2.0 * q[3])
			for j in 2 + Ruis.heel(i, 2, 7) % 3: d.zet(x, yy - j, R.WEI, 3 if j == 0 else 1)
