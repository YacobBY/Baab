# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vuurtoren van de kade (plekken/kade/toren.gd), verder weg: wit met twee rode banden, een omloop, een donkere lamp, en bovenin het raam met het schildpadje.
## Voetpunt van alles hier: het midden onder aan de toren.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const LIJF := 50                       ## zo hoog is hij tot de omloop
const LAMP := LIJF + 8                 ## het midden van de lamp, boven het voetpunt
const RAAM := Vector2i(0, LIJF - 7)    ## het midden van het raam
const B := 28
const H := 80

const ROOD: Array = [Color("#F9B094"), Color("#EE8A70"), Color("#D66C63"), Color("#AE565F")]
const WIT: Array = [Color("#FFF9E4"), Color("#FDEBD3"), Color("#E9D2CB"), Color("#C9B2C2")]
const IJZER: Array = [Color("#B7AAB8"), Color("#8D8199"), Color("#675D7C")]
const DONKER := Color("#4A4163")

static func _rond(u: float) -> int: return 0 if u > 0.40 else 1 if u > -0.25 else 2 if u > -0.70 else 3

## raam: "leeg", "schildpad" (hij kijkt), "knipper", of "duikt" (nog net te zien). De nacht van verhaal 3: "licht" (er brandt daar iets), "schim0" "schim1" "schim2" (er komt iemand voor het
## licht langs, met een rond schild en een klein kopje, en hij blijft staan), en "lager" (dit raam is donker, en een raam lager brandt het).
const SCHIM := {"licht": ["........", "........", "........", "........", "........", "........", "........"],
	"schim0": ["........", "......##", "......##", ".......#", ".......#", "........", "........"],
	"schim1": ["........", "...##...", "...##.##", "....#.##", "....####", ".....###", ".....###"],
	"schim2": ["........", ".##.....", ".##..##.", "..#.####", "..######", "...#####", "...#####"]}
static func toren(p := {}) -> Art.Plaat:
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var zet := func(x: int, y: int, k: Color) -> void: if x + B / 2 >= 0 and x + B / 2 < B and y >= 0 and y < H: img.set_pixel(x + B / 2, H - 1 - y, k)
	for y in LIJF:
		var half := lerpf(9.4, 6.4, pow(y / float(LIJF), 0.85))
		for x in range(-11, 11):
			var u := (x + 0.5) / half
			if absf(u) > 1.0: continue
			var band := int((y + (1.0 - sqrt(1.0 - u * u)) * 2.0) / (LIJF / 5.0))
			zet.call(x, y, (ROOD if clampi(band, 0, 4) in [1, 3] else WIT)[_rond(u)])
	for y in range(23, 28): for x in range(0, 3): zet.call(x, y, WIT[2] if y == 23 else DONKER if p.get("raam", "") != "lager" else Palet.LICHT if x == 1 and y < 27 else Palet.LICHT_D)
	# het raam: een witte lijst, en daarin het schildpadje
	for y in range(RAAM.y - 5, RAAM.y + 5): for x in range(-5, 5): zet.call(x, y, WIT[0] if x > -4 else WIT[2])
	for y in range(RAAM.y - 3, RAAM.y + 4): for x in range(-4, 4): zet.call(x, y, DONKER)
	var schim: Array = SCHIM.get(p.get("raam", ""), [])
	for j in schim.size(): for i in 8: if schim[j][i] == ".": zet.call(i - 4, RAAM.y + 3 - j, Palet.LICHT if Vector2(i - 3.5, j - 3.0).length() < 2.6 else Palet.LICHT_D)
	var beest: Array = {"schildpad": ["..sss...", ".sSsSsg.", ".SsSsggg", "sssSsgog", ".SSSsggg"], "knipper": ["..sss...", ".sSsSsg.", ".SsSsggg", "sssSsggg", ".SSSsggg"], "duikt": ["..sss...", ".sSsSsg."]}.get(p.get("raam", "schildpad"), [])
	for j in beest.size():
		for i in 8:
			var c: String = beest[j][i]                        # hij kijkt naar de stad
			if c != ".": zet.call(i - 4, RAAM.y - 4 + beest.size() - j, {"g": Color("#9CCB74"), "o": Color("#3E3550"), "s": Color("#C69B69"), "S": Color("#94704F")}[c])
	# de omloop, het lampenhuis en het dak
	for y in 2: for x in range(-9 - y, 9 + y): zet.call(x, LIJF + y, WIT[2 if x < -4 else 1] if y else IJZER[2])
	for x in range(-10, 10):
		if posmod(x, 3) == 0: for y in range(2, 5): zet.call(x, LIJF + y, IJZER[1 if x < 3 else 0])
		zet.call(x, LIJF + 5, IJZER[1 if x < 3 else 0])
	for y in range(2, 13):
		for x in range(-5, 5):
			var k: Color = WIT[1 if x > 0 else 2] if x in [-5, -2, 1, 4] else DONKER
			if x in [2, 3] and y > 6 and x + y < 12: k = Color("#C8A9B0")
			zet.call(x, LIJF + y, k)
	for y in 6:
		var h: float = [7.6, 7.0, 5.4, 4.0, 2.6, 1.6][y]
		for x in range(-8, 8): if absf(x + 0.5) < h: zet.call(x, LIJF + 13 + y, ROOD[_rond((x + 0.5) / h)] if y else ROOD[3])
	for y in 3: for x in range(-1, 1): zet.call(x, LIJF + 19 + y, Palet.GEEL[2 if x == 0 else 3])
	for y in 3: zet.call(0, LIJF + 22 + y, IJZER[2])
	return Art.Plaat.new(img, -B / 2, -H + 1)

## De lichtjes die naar de toren vlogen: een wolkje dat zacht om de top draait. Acht beeldjes, rond. Voetpunt: het midden van de lamp.
const LICHTJES := 24
static func zwerm(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(52, 46, false, Image.FORMAT_RGBA8)
	var waar: Array = []
	for i in LICHTJES:
		var hoek := i * 2.39996                                           # de gulden hoek: overal even dicht
		var ver := sqrt((i + 1.5) / LICHTJES)
		var t := TAU * (k / 8.0 + Ruis.punt(i, 1, 7))
		waar.append(Vector2(26.0 + cos(hoek) * 20.0 * ver + cos(t) * 2.0, 22.0 + sin(hoek) * 16.0 * ver + sin(t * (1 if i & 1 else -1)) * 1.6))
	for y in 46:
		for x in 52:
			var a := 0.0
			for q: Vector2 in waar: a += 0.16 * maxf(0.0, 1.0 - (Vector2(x + 0.5, y + 0.5) - q).length() / 5.4)
			a = snappedf(minf(a, 0.40) + (0.02 if (x + y) & 1 else -0.02), 0.08)
			if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT, a))
	for i in LICHTJES:
		var m := Vector2i(waar[i])
		var fel := posmod(k + Ruis.heel(i, 2, 7), 8)                       # 7 = even heel klein, 0 tot 2 = groot
		if fel < 7: for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: img.set_pixelv(m + d, Palet.LICHT_D)
		if fel < 2: for d: Vector2i in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]: img.set_pixelv(m + d, Palet.VUUR)
		img.set_pixelv(m, Palet.LICHT)
	return Art.Plaat.new(img, -26, -22)
