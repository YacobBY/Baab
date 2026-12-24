# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De tuindeur, het bord erboven, en het grote raam van de kas. Het voetpunt staat steeds onderaan in `Art.Plaat.new`.
const Art := preload("res://kern/art.gd")
const Doek := preload("res://beeld1/doek.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const Hout := preload("res://plekken/dak/rijen.gd")
const T := preload("res://beeld1/rijen.gd")
const R := preload("res://plekken/heuvel/rijen.gd")
const Muur := preload("res://plekken/heuvel/muur.gd")

const B := 60
const H := 70

# ------------------------------------------------------------------ de deur

## Groene planken met twee ijzeren banden en een ring. stand: "dicht", "rammel" (er wordt aan getrokken), "kier" (een streep licht) of "open" (je kijkt de tuin in).
## Voetpunt: midden onder, op de drempel.
static func tuindeur(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var d := Doek.new(B, H)
	var rm := 1 if stand == "rammel" else 0
	for y in H:
		for x in B:
			if not Muur.in_deur(x + 12.5, y + 192.5): continue
			var boog := not Muur.in_deur(x + 14.5, y + 190.5) or not Muur.in_deur(x + 12.5, y + 188.5)      # de dikte van de muur: boven en rechts valt er schaduw op de deur
			var deur := B if stand != "kier" and stand != "open" else 52 if stand == "kier" else 9
			if x < deur:
				var u := (x - rm) / 10.0 if stand != "open" else x / 3.0
				var f := fposmod(u, 1.0) * 10.0
				var k := floori(u)
				var toon: int = [3, 4, 3, 4, 3, 4][posmod(k, 6)]
				if f < 1.0: toon = 7
				elif f < 2.0: toon -= 1
				elif Ruis.punt(floori((y + x * 7) / 9.0), x, 5) < 0.12: toon += 1
				elif Ruis.punt(floori((y + x * 5) / 6.0), x, 6) > 0.94: toon -= 1
				if stand == "open": toon += 2
				d.zet(x, y, R.DEUR, toon + (2 if boog else 0))
				if stand != "open": for band: int in [20, 52]:
					if y >= band and y < band + 5 and x < 50 + (2 if absi(y - band - 2) < 2 else 0): d.zet(x, y, T.IJZER, (1 if y == band else 5 if y == band + 4 else 3) + (1 if boog else 0))
			elif stand == "kier" and x < 54: d.zet(x, y, R.DEUR, 6)
			else: _tuin(d, x, y, boog)
	if stand == "dicht" or stand == "rammel":
		for band: int in [20, 52]: for x: int in [6, 24, 42]: d.stempel(x + rm, band + 1, ["ab", "bc"], {"a": [T.IJZER, 0], "b": [T.IJZER, 3], "c": [T.IJZER, 6]})
	if stand != "open": _ring(d, 46 + rm - (6 if stand == "kier" else 0), 34, stand == "rammel")
	return Art.Plaat.new(d.klaar(func(_x: int, _y: int) -> float: return 0.0), -B / 2, -H)

static func _ring(d: Doek, x: int, y: int, omhoog: bool) -> void:
	d.stempel(x + 1, y, [".ab.", "abbc", "bbbc", ".cc."], {"a": [T.GOUD, 1], "b": [T.GOUD, 3], "c": [T.GOUD, 5]})
	var ring: Array = ["ab..bc", "a....c", "b....c", "bb..cc", ".bbcc."] if omhoog else [".a..c.", "a....c", "a....c", "b....c", "bb..cc", ".bbcc."]
	d.stempel(x, y + (2 if omhoog else 3), ring, {"a": [T.GOUD, 1], "b": [T.GOUD, 2], "c": [T.GOUD, 4]})

## Een stukje van de tuin, in de zon: achterin een muur vol klimop, een boom met een brede kroon, een rand bloemen, gras, en een pad dat naar binnen loopt.
static func _tuin(d: Doek, x: int, y: int, boog: bool) -> void:
	var bobbel := 2.2 * sin(x * 0.55) + 1.4 * sin(x * 0.23 + 2.0)
	var kroon := (Vector2((x - 43.0) / 24.0, (y - 6.0) / 17.0).length() - 1.0) * 17.0 + bobbel * 0.7
	var stam := absf(x + 0.5 - 45.0 - (y - 30) * 0.03) - (2.6 + maxf(0.0, y - 40.0) * 0.4)
	var m := 27.0 - (y - 46) * 0.12
	if kroon < 0.0: d.zet(x, y, T.GROEN, 4 if kroon > -2.0 and y > 10 else 3 if Vector2(x - 50.0, y - 2.0).length() > 13.0 else 2)
	elif stam < 0.0 and y < 47: d.zet(x, y, Hout.HOUT, 3 if stam > -1.4 and x > 45 else 5 if x < 44 else 4)
	elif y < 42 + int(bobbel * 0.4): d.zet(x, y, R.GRAS, 1 if Ruis.vlek(x * 1.1, y * 1.3, 7.0, 12) > 0.52 else 2 if y < 34 else 3)
	elif y < 48 and absf(x + 0.5 - m) > 5.0: d.zet(x, y, [T.BLOEM, T.STEEN, T.CITROEN, T.BLOEM][Ruis.heel((x + y / 2) / 3, 2, 9) % 4] if (x + y * 2) % 5 < 3 and y > 42 else T.GROEN, 2 if y > 45 else 1)
	elif absf(x + 0.5 - m) < 4.0 + (y - 46) * 0.62: d.zet(x, y, R.ZAND, 0 if Ruis.vlek(x, y * 2.0, 6.0, 4) > 0.36 else 1)
	else: d.zet(x, y, R.GRAS, 1 if Ruis.vlek(x * 1.2, y * 2.2, 7.0, 3) > 0.42 else 2)
	if boog: d.tint(x, y, 2)

# ------------------------------------------------------------------ het bord

## Een stevig bord boven de deur, aan twee haken. Van binnen 42 bij 32, leeg en donker: het spel tekent er de letters op. licht: zoals het licht geeft als het woord erop wakker is.
static func tuindeurbord(p := {}) -> Art.Plaat:
	var t := Penseel.new(56, 46)
	for x: int in [11, 43]: t.bk(x, 0.5, x + 3, 6, T.IJZER, {"toon": 4, "glad": true})
	t.bk(2, 3, 54, 45, Hout.HOUT, {"toon": 3, "rond": 2})
	Spullen._nerf(t, Rect2i(2, 3, 52, 42), Hout.HOUT, 9, 4)
	t.bk(6, 7, 49, 40, [Hout.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(7, 8, 49, 40, [Spullen.BORD], {"lijn": false, "glad": true})
	return Spullen._bord(t, Vector2i(28, 45), Rect2i(6, 7, 43, 33), p)

# ------------------------------------------------------------------ het raam van de kas

const RB := 64
const RH := 57

## Het grote raam: helemaal wit van de damp, met een paar druppels die naar beneden liepen. schaduw 1 en 2: daarbinnen beweegt iemand met een hoed. Voetpunt: midden onder.
static func kasraam(p := {}) -> Art.Plaat:
	var wie: int = p.get("schaduw", 0)
	var d := Doek.new(RB, RH)
	for y in RH:
		for x in RB:
			var rand := mini(mini(x, RB - 1 - x), mini(y, RH - 1 - y))
			if rand < 4:
				var zon := x >= RB - 4 and rand == RB - 1 - x or y < 4 and rand == y
				d.zet(x, y, R.LIJST, 4 if rand == 0 and not zon else 0 if zon and rand < 3 else 3 if rand == 3 else 1)
				continue
			d.zet(x, y, R.RUIT, _damp(x, y))
	for q: Array in [[14, 8, 22], [23, 4, 11], [37, 4, 30], [51, 10, 17]]: _druppel(d, q[0], q[1], q[2])
	if wie > 0:
		var m := Vector2(27, 53) if wie == 1 else Vector2(38, 53)
		for y in range(5, RH - 4):
			for x in range(5, RB - 4):
				var af := _gast(Vector2(x + 0.5, y + 0.5) - m, wie == 2)
				if af < -1.5 or af < 0.0 and (x + y) % 2 == 0 or af < 1.2 and x % 2 == 0 and y % 2 == 0: d.tint(x, y, 3 if af < -1.5 else 2)
	return Art.Plaat.new(d.klaar(func(_x: int, _y: int) -> float: return 0.0), -RB / 2, -RH)

## Zo wit is het hier: de damp hangt er in vlekken, en in de hoeken onderaan schijnt er iets groens door.
static func _damp(x: int, y: int) -> int:
	var hoek := minf(Vector2(x - 4, RH - 5 - y).length(), Vector2(RB - 5 - x, RH - 5 - y).length()) + (Ruis.vlek(x * 2.0, y * 2.0, 5.0, 7) - 0.5) * 6.0
	var t := 0.15 + 0.75 * y / RH + (Ruis.vlek(x * 0.7, y * 1.0, 13.0, 15) - 0.5) * 0.7
	if hoek < 10.0: t += (10.0 - hoek) * 0.28
	return clampi(Doek.trap(t, x, y), 0, 3)

## Een druppel die naar beneden liep: een dun spoor, een beetje kronkelig.
static func _druppel(d: Doek, x: int, van: int, lang: int) -> void:
	var px := x
	for j in lang:
		if j > 3 and Ruis.punt(x, j / 5, 3) < 0.3 and j % 5 == 0: px += 1 if Ruis.punt(x, j, 4) < 0.5 else -1
		d.zet(px, van + j, R.RUIT, 1 if j < 4 else 2)
	d.stempel(px - 1, van + lang, [".b.", "bab", "bbb", ".c."], {"a": [R.RUIT, 0], "b": [R.RUIT, 3], "c": [R.RUIT, 5]})

## Hoe ver een punt buiten de gast in de damp ligt (onder nul = erin): schouders, een kop met een spitse snuit, en een strohoed. Het punt (0, 0) is midden onder.
static func _gast(q: Vector2, drinkt: bool) -> float:
	var af := func(m: Vector2, r: Vector2) -> float: return (((q - m) / r).length() - 1.0) * minf(r.x, r.y)
	var uit: float = af.call(Vector2(-1, -5), Vector2(13, 14))
	uit = minf(uit, af.call(Vector2(1, -23), Vector2(9, 8)))
	uit = minf(uit, af.call(Vector2(9, -20), Vector2(6, 4.0)))
	uit = minf(uit, af.call(Vector2(0, -31), Vector2(18, 4.6)))
	uit = minf(uit, af.call(Vector2(0, -36), Vector2(9, 7)))
	if drinkt: uit = minf(uit, minf(af.call(Vector2(17, -14), Vector2(4.2, 6)), af.call(Vector2(12, -9), Vector2(5, 4))))
	return uit
