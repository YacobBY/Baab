# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er achter de losse dingen ligt: de lucht van een lange warme middag, de zee over de hele breedte, en het zand.
##   Achter.lucht(x, y) -> Color        van rij 0 tot de einder; onder nul voor de lucht boven het beeld
##   Achter.kust(x) -> float            hier houdt het water op
##   Achter.teken(schaduw) -> Image     270 bij 360, alles onder de lucht. schaduw(x, y) -> float: 0 = in de zon, 1 = in de schaduw van iets
##   branding({"beeld": 0})             het schuim dat over het natte zand loopt, vier beeldjes. Voetpunt: helemaal links, op rij KUST
##   glinster({"beeld": 0})             glinsteringen, vier beeldjes. Voetpunt: de einder, helemaal links
const Art := preload("res://kern/art.gd")
const Doek := preload("res://beeld1/doek.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/strand/maten.gd")
const R := preload("res://plekken/strand/rijen.gd")

const HEMEL: Array = [Color("#7FBDE9"), Color("#8CC6EC"), Color("#9DD0EE"), Color("#B5DCEE"), Color("#CBE5EA"), Color("#DEEBE0"), Color("#EDEED5"), Color("#F9ECC8"), Color("#FFE9BC"), Color("#FFF0C8")]
const ZON := Vector2(238, 58)

static func lucht(x: int, y: int) -> Color:
	var af := (Vector2(x + 0.5, y + 0.5) - ZON).length()
	if af < 12.4: return Color("#FFFFF2")
	if af < 14.0: return Color("#FFF6D0")
	var t := 0.3 + 8.4 * pow(maxf(0.0, y) / M.EINDER, 1.25) + minf(0.0, y) / 60.0
	if af < 50.0: t = maxf(t, lerpf(9.0, minf(8.0, t), (af - 14.0) / 36.0))
	return HEMEL[clampi(Doek.trap(t, x, y), 0, HEMEL.size() - 1)]

static func kust(x: float) -> float: return M.KUST + 2.4 * sin(x * 0.045 + 0.6) + 1.2 * sin(x * 0.13)

static func teken(schaduw: Callable) -> Image:
	var d := Vel.new(270, 360)
	_zand(d)
	_zee(d)
	return d.klaar(func(x: int, y: int) -> float: return 0.0 if y < kust(x) else schaduw.call(x, y) * 1.7)

static func _zee(d: Vel) -> void:
	for x in range(150, 270):                                  # een verre kust, bijna weg in de hitte
		var hoog := roundi(6.0 * sin((x - 150) / 150.0 * PI) * (0.8 + 0.2 * sin(x * 0.11)))
		for j in maxi(0, hoog): d.kleur(x, M.EINDER - 1 - j, Color("#D9E0D2") if j == hoog - 1 else Color("#C5D5D2"))
	for y in range(M.EINDER, M.KUST + 6):
		var diep := y - M.EINDER
		for x in 270:
			var k := kust(x)
			if y >= k: continue
			var t := 1.0 + 2.6 * sin(clampf(diep / 74.0, 0.0, 1.0) * PI) + (Ruis.vlek(x * 0.4, y * 2.4, 17.0, 3) - 0.5) * 1.3
			if k - y < 14.0: t = lerpf(0.4, t, (k - y) / 14.0)     # bij het strand is het ondiep, en licht
			var golf := Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 13) / (3.0 + diep / 8.0)), y, 8)
			if diep == 0: t = 0.0
			elif golf > 0.94 - 0.10 * maxf(0.0, 1.0 - absf(x - ZON.x) / (18.0 + diep * 0.6)): t -= 2.0
			elif golf < 0.045: t += 0.9
			d.zet(x, y, R.ZEE, clampi(int(t), 0, 6))
	# de rots waar de toren op staat
	var m := M.TOREN
	for q: Array in [[-13, 1, 8, 4], [12, 2, 9, 4], [0, 0, 16, 6], [22, 5, 4, 2]]:
		d.ov(m.x + q[0], m.y + q[1], q[2], q[3], R.BLOK, func(x: int, y: int) -> int: return 3 + (1 if x < m.x + q[0] else 0) + (1 if Ruis.punt(x / 3, y / 2, 5) < 0.3 else 0))
	for x in range(m.x - 24, m.x + 30): if (x * 7) % 5 != 0: d.kleur(x, m.y + 5 + (1 if posmod(x, 7) < 3 else 0), Color("#F4FFFC"))

## Nat zand langs het water, dan ribbels, en vooraan los zand met schelpen en voetstapjes.
static func _zand(d: Vel) -> void:
	for y in range(M.KUST - 6, 360):
		for x in 270:
			var af := y - kust(x)
			if af < 0.0: continue
			var nat := 9.0 + 2.6 * sin(x * 0.07 + 2.0)
			if af < nat:
				d.zet(x, y, R.NAT, 1 if af < nat * 0.55 else 0)
				continue
			var ribbel := Ruis.vlek(x * 0.7, y * 3.0 - x * 0.25, 13.0, 6)
			var t := 1 + (1 if ribbel > 0.64 else 0) - (1 if ribbel < 0.28 else 0) + (1 if Ruis.punt(x, y, 9) < 0.02 else 0) - (1 if Ruis.punt(x, y, 19) > 0.985 else 0)
			d.zet(x, y, R.ZAND, maxi(0, t))
	for q: Array in [[60, 268, 1], [47, 335, 0], [206, 279, 2], [112, 272, 0], [246, 330, 1], [150, 341, 2], [198, 341, 0], [10, 262, 2], [104, 214, 1], [196, 209, 0]]: _schelp(d, q[0], q[1], q[2])
	for i in 7:                                                # pootjes van iemand die van de hokjes naar de zee rende
		var u := i / 6.0
		var p := Vector2(lerpf(104, 126, u), lerpf(262, 206, u)) + Vector2(2.5 if i % 2 else -2.5, 0)
		for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, -2), Vector2i(1, -2), Vector2i(3, -1)]: d.zet(int(p.x) + q.x, int(p.y) + q.y, R.ZAND, 3)

static func _schelp(d: Vel, x: int, y: int, soort: int) -> void:
	var rij: Array = [R.KLAP, R.WIT, R.KORAAL][soort]
	d.stempel(x, y, [".aaa.", "aabaa", "ababa", ".cbc."] if soort != 1 else [".aa.", "abca", ".cc."], {"a": [rij, 1], "b": [rij, 3], "c": [rij, 4]})

static func branding(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 30, false, Image.FORMAT_RGBA8)
	for x in 270:
		var op: float = [0.0, 2.4, 4.0, 1.6][k] + 1.4 * sin(x * 0.09 + k)
		var rand := kust(x) + op - M.KUST + 12
		for y in range(int(kust(x)) - M.KUST + 12, 30):
			if y < rand - 1.0: img.set_pixel(x, y, Color("#C9EFEA"))
			elif y < rand + 1.0: img.set_pixel(x, y, Color("#FFFFFA"))
		for lijn: float in [7.0, 15.0]:                          # en golfjes die eraan komen
			var y := int(kust(x) - M.KUST + 12 - lijn + [0, 1, 2, 1][k] + 1.3 * sin(x * 0.08 + lijn))
			if y >= 0 and Ruis.vlek(x + k * 2.0, lijn * 9.0, 22.0, 4) > 0.46: img.set_pixel(x, y, Color("#F6FFFC"))
	return Art.Plaat.new(img, 0, -12)

static func glinster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 62, false, Image.FORMAT_RGBA8)
	for y in range(1, 62):
		for x in 270:
			var s := floori((x + Ruis.heel(y, 7, 3) % 11) / (3.0 + y / 9.0))
			if Ruis.punt(s, y * 4 + (k + s % 3) % 4, 31) < 0.012 + 0.10 * maxf(0.0, 1.0 - absf(x - ZON.x) / (12.0 + y * 0.6)): img.set_pixel(x, y, Color("#FFFEF0"))
	return Art.Plaat.new(img, 0, 0)
