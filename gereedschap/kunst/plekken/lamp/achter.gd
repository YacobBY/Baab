# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er niet beweegt: buiten de lucht, het water en de stad (stad.gd), en binnen de lage muur onder het glas en de ronde vloer. Alles is een tekening met twee soorten licht:
##   nacht = true    in het donker (avond.png): zo is de plek
##   nacht = false   in het licht van de lamp (achter.png). Dat zie je nooit in een keer: het spel laat er een baan van zien die ronddraait (spel/plekken/lamp/baan.gdshader)
##   Achter.lucht(x, y, nacht) -> Color      onder nul voor de lucht boven het beeld      Achter.buiten(nacht)   Achter.binnen(nacht) -> Image
const Doek := preload("res://beeld1/doek.gd")
const Ruis := preload("res://kern/ruis.gd")
const Stad := preload("res://plekken/lamp/stad.gd")
const M := preload("res://plekken/lamp/maten.gd")
const R := preload("res://plekken/lamp/rijen.gd")

static func lucht(x: int, y: int, nacht: bool) -> Color:
	var t := 9.2 * pow(clampf((y + 110) / float(M.EINDER + 110), 0.0, 1.0), 2.2)
	t += 1.5 * clampf(1.0 - absf((x - 70) * 0.55 + (y - 20)) / 34.0, 0.0, 1.0) * (0.5 + Ruis.vlek(x, y, 19.0, 8)) * clampf((90 - y) / 60.0, 0.0, 1.0)      # een baan van heel ver sterrenlicht
	return (R.LUCHT_N if nacht else R.LUCHT_L)[clampi(Doek.trap(t, x, y), 0, 9)]

static func ster(x: int, y: int) -> bool: return y < M.EINDER - 10 and Ruis.punt(x, y, 61) > 0.9965

static func buiten(nacht: bool) -> Image:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	for y in 270: for x in 270:
		if y < M.EINDER:
			var c := lucht(x, y, nacht)
			if ster(x, y): c = Color("#E8ECFF") if (x + y) % 3 else Color("#8E9CD0")
			img.set_pixel(x, y, c)
		else: img.set_pixel(x, y, _zee(x, y, nacht))
	img.blend_rect(Stad.teken(nacht), Rect2i(0, 0, 270, 360), Vector2i.ZERO)
	return img

static func _zee(x: int, y: int, nacht: bool) -> Color:
	var diep := (y - M.EINDER) / 116.0
	var t := (3.0 if nacht else 2.6) + 4.2 * pow(diep, 0.9) + (Ruis.vlek(x * 0.45, y * 2.6, 15.0, 3) - 0.5) * 1.6
	var golf := Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 13) / (3.0 + diep * 9.0)), y, 8)
	if golf > 0.95: t -= 1.8 if nacht else 2.6
	elif golf > 0.86: t -= 0.9
	elif golf < 0.06: t += 0.9
	if y > M.WAL and y < M.WAL + 16 and Ruis.punt(x / 2, y, 14) < 0.5: t += 0.9      # de schaduw van de kade in het water
	return (R.ZEE_N if nacht else R.ZEE_L)[clampi(Doek.trap(t, x, y), 0, 7)]

## De ronde vloer: ringen van planken om de voet van de lamp, met een koperen rand; en de lage muur eromheen. Hoe dichter bij de lamp, hoe lichter.
static func binnen(nacht: bool) -> Image:
	var d := Doek.new(270, 360)
	var hart := Vector2(134.5, 262)
	for x in 270:
		var bank := M.bank(x)
		var plint := M.plint(x)
		for y in range(floori(bank), 360):
			var q := (Vector2(x + 0.5, y + 0.5) - hart) * Vector2(1.0, 2.4)
			var ver := q.length()
			var licht := ver / 78.0
			if y < bank + 5.0: d.zet(x, y, R.MESSING, 1 + (2 if y > bank + 3.0 else 0) + int(absf(x - 134.5) / 55.0) - (1 if y < bank + 1.0 else 0))
			elif y < plint:                                  # panelen van hout, met koperen latjes ertussen
				var u := asin(clampf((x - 134.5) / 172.0, -1.0, 1.0)) / 0.145
				var in_ := absf(fposmod(u, 1.0) - 0.5)
				d.zet(x, y, R.PARKET, 4 + int(absf(x - 134.5) / 60.0) + (2 if in_ > 0.44 else -1 if in_ < 0.36 and in_ > 0.33 else 0) + (2 if y > plint - 2.0 else 0) + (1 if y < bank + 7.0 else 0))
			else:
				var ring := int(ver / 25.0)
				var hoek := q.angle() * (3 + ring * 2) + ring * 1.7
				var naad := fposmod(ver, 25.0) < 1.7 or absf(fposmod(hoek, 1.0) - 0.5) > 0.5 - 0.35 / maxf(1.0, ver / 40.0)
				var plank := Ruis.punt(floori(hoek), ring, 5)
				var t := 1.0 + licht + (1.1 if naad else 0.0) + (0.8 if plank < 0.3 else -0.5 if plank > 0.8 else 0.0) + (0.7 if Ruis.punt(floori(q.angle() * ver * 0.12), int(ver), 9) < 0.08 else 0.0) + (1.2 if y < plint + 3.0 else 0.0)
				if absf(ver - 101.0) < 3.4: d.zet(x, y, R.MESSING, clampi(int(licht * 1.2) + (1 if absf(ver - 101.0) > 2.2 else 0) + 1, 0, 9))
				else: d.zet(x, y, R.PARKET, clampi(Doek.trap(t, x, y), 0, 9))
	var img := d.klaar(func(_x: int, _y: int) -> float: return 0.0)
	if nacht: for y in range(220, 360): for x in 270:
		var c := img.get_pixel(x, y)
		if c.a > 0.0: img.set_pixel(x, y, Color(c.r * 0.26 + 0.035, c.g * 0.31 + 0.04, c.b * 0.52 + 0.105))
	return img
