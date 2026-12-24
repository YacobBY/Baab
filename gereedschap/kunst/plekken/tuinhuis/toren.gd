# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vuurtoren zoals hij er in verhaal 2 bij staat: die van het dak (plekken/dak/toren.gd), maar het raam bovenin is leeg, en het schildpadje zit een raam lager.
##   Toren.toren({"raam": "schildpad"})      schildpad, knipper, duikt (nog net te zien), leeg, of luikje (het is dicht, voor de nacht)
## Voetpunt: het midden onder aan de toren.
const Art := preload("res://kern/art.gd")
const Dak := preload("res://plekken/dak/toren.gd")

const RAAM := Vector2i(0, 25)          ## het midden van dat onderste raam, boven het voetpunt
const LUIK: Array[Color] = [Color("#A2CCEA"), Color("#7099C9"), Color("#506C9B")]

static func toren(p := {}) -> Art.Plaat:
	var pl := Dak.toren({"raam": "leeg"})
	var raam := str(p.get("raam", "schildpad"))
	var zet := func(x: int, y: int, k: Color) -> void: pl.img.set_pixel(x + Dak.B / 2, Dak.H - 1 - y, k)
	for y in range(RAAM.y - 5, RAAM.y + 5): for x in range(-5, 5): zet.call(x, y, Dak.WIT[0] if x > -4 else Dak.WIT[2])
	for y in range(RAAM.y - 3, RAAM.y + 4): for x in range(-4, 4): zet.call(x, y, Dak.DONKER)
	if raam == "luikje":
		for y in range(RAAM.y - 3, RAAM.y + 4): for x in range(-4, 4): zet.call(x, y, LUIK[2] if x == 0 or y == RAAM.y - 3 else LUIK[0] if x == 3 or y == RAAM.y + 3 else LUIK[1])
	var beest: Array = {"schildpad": ["..sss...", ".sSsSsg.", ".SsSsggg", "sssSsgog", ".SSSsggg"], "knipper": ["..sss...", ".sSsSsg.", ".SsSsggg", "sssSsggg", ".SSSsggg"], "duikt": ["..sss...", ".sSsSsg."]}.get(raam, [])
	for j in beest.size():
		for i in 8:
			var c: String = beest[j][i]                        # hij kijkt naar de stad
			if c != ".": zet.call(i - 4, RAAM.y - 4 + beest.size() - j, {"g": Color("#9CCB74"), "o": Color("#3E3550"), "s": Color("#C69B69"), "S": Color("#94704F")}[c])
	return pl
