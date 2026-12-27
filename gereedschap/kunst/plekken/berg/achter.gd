# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er achter de losse dingen ligt: de ochtendlucht, de zee, de stad van boven (stad.gd), en de top van de berg.
##   Achter.lucht(x, y) -> Color      onder nul voor de lucht boven het beeld
##   Achter.teken() -> Image          270 bij 360, alles onder de lucht
const Doek := preload("res://beeld1/doek.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Stad := preload("res://plekken/berg/stad.gd")
const M := preload("res://plekken/berg/maten.gd")
const R := preload("res://plekken/berg/rijen.gd")
const HEMEL: Array = [Color("#8EC4EC"), Color("#9ECDEE"), Color("#AFD7F0"), Color("#C2E0F0"), Color("#D5E8ED"), Color("#E7EDE4"), Color("#F6EFD9"), Color("#FFF2D4")]

static func lucht(x: int, y: int) -> Color:
	var t := 0.4 + maxf(0.0, y) / 15.5 + minf(0.0, y) / 60.0
	return HEMEL[clampi(Doek.trap(t, x, y), 0, HEMEL.size() - 1)]

static func teken() -> Image:
	var d := Vel.new(270, 360)
	for y in range(M.EINDER, M.KADE + 1): for x in 270:
		var diep := y - M.EINDER
		var t := 0.6 + 3.2 * pow(diep / 42.0, 0.7) + (Ruis.vlek(x * 0.5, y * 3.4, 17.0, 3) - 0.5) * 1.2
		var golf := Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 11) / (3.0 + diep / 9.0)), y, 8)
		if golf > 0.93: t -= 1.6
		elif golf < 0.05: t += 0.8
		d.zet(x, y, R.ZEE, clampi(int(t), 0, 6))
	for q: Array in [[60, 121, 0.6], [104, 118, 0.5], [236, 124, 0.8], [30, 135, 1.0]]: _bootje(d, q[0], q[1], q[2])
	var img := d.klaar(func(_x: int, _y: int) -> float: return 0.0)
	img.blend_rect(Stad.teken(), Rect2i(0, 0, 270, 360), Vector2i.ZERO)
	var top := Vel.new(270, 360)
	_top(top)
	img.blend_rect(top.klaar(func(_x: int, _y: int) -> float: return 0.0), Rect2i(0, 0, 270, 360), Vector2i.ZERO)
	return img

static func _bootje(d: Vel, x: int, y: int, s: float) -> void:
	d.vh([[x, y - 11 * s], [x, y - 2], [x + 8 * s, y - 2]], R.WIT, 1, {"lijn": false})
	d.blok(x - 5 * s, y - 2, x + 7 * s, y + 1, R.KORAAL, 3, {"lijn": false})

static func rand(x: float) -> float: return M.RAND + 4.0 - 5.0 * sin((x + 10.0) / 290.0 * PI) + 1.6 * sin(x * 0.21) + 1.0 * sin(x * 0.47)

## Gras met stenen, en rechts het pad waar je langs gekomen bent.
static func _top(d: Vel) -> void:
	for x in 270:
		var kant := rand(x)
		for y in range(int(kant), 360):
			var af := y - kant
			var n := Ruis.vlek(x * 0.8, y * 2.0, 11.0, 6)
			var t := 1 + (1 if n > 0.58 else -1 if n < 0.28 else 0) + (1 if Ruis.punt(x, y / 2, 11) < 0.06 else 0) + (1 if y > 325 else 0)
			if af < 2.0: t = 0 if af < 1.0 else 1
			var pad := lerpf(256.0, 214.0, clampf((y - 262.0) / 60.0, 0.0, 1.0))
			var half := lerpf(9.0, 30.0, clampf((y - 262.0) / 70.0, 0.0, 1.0)) + 1.5 * sin(y * 0.6)
			if absf(x - pad) < half and af > 2.0: d.zet(x, y, R.ZAND, 2 + (1 if n > 0.55 else 0) + (1 if absf(x - pad) > half - 1.4 else 0))
			else: d.zet(x, y, R.WEI, clampi(t, 0, 5))
	for q: Array in [[18, 336, 16, 8], [34, 342, 11, 6], [254, 334, 15, 8], [148, 278, 8, 4], [100, 274, 6, 3]]: d.ov(q[0], q[1], q[2], q[3], R.ROTS, 2, {"bol": true})
	for q: Array in [[20, 290], [92, 292], [132, 332], [186, 338], [78, 334], [118, 270], [40, 276], [176, 284]]:      # pollen en bloemetjes
		for i in 5: d.st([[q[0] + i * 2 - 4, q[1]], [q[0] + i * 3 - 6, q[1] - 6 + absi(i - 2)]], 1.2, R.WEI, 3 - i % 2, {"lijn": false})
		if q[0] % 4 == 0: for i in 3: d.ov(q[0] + i * 5 - 5, q[1] - 7 + i % 2 * 2, 1.6, 1.6, R.WIT, 0, {"lijn": false, "kant": false})
