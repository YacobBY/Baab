# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vuurtoren, ver weg achter het blok met de deur: die van het dak (plekken/dak/toren.gd), maar het schildpadje zit weer een raam lager dan in verhaal 2. De twee ramen erboven zijn leeg.
##   Toren.toren({"raam": "schildpad"})      schildpad, knipper, duikt (nog net te zien) of leeg
## Voetpunt: het midden onder aan de toren, die daar achter het blok verdwijnt.
const Art := preload("res://kern/art.gd")
const Dak := preload("res://plekken/dak/toren.gd")

const RAMEN := [25, 9]                 ## het midden van de onderste ramen, boven het voetpunt

static func toren(p := {}) -> Art.Plaat:
	var pl := Dak.toren({"raam": "leeg"})
	var raam := str(p.get("raam", "schildpad"))
	var zet := func(x: int, y: int, k: Color) -> void: pl.img.set_pixel(x + Dak.B / 2, Dak.H - 1 - y, k)
	for r: int in RAMEN:
		for y in range(r - 5, r + 5): for x in range(-5, 5): zet.call(x, y, Dak.WIT[0] if x > -4 else Dak.WIT[2])
		for y in range(r - 3, r + 4): for x in range(-4, 4): zet.call(x, y, Dak.DONKER)
	var beest: Array = {"schildpad": ["..sss...", ".sSsSsg.", ".SsSsggg", "sssSsgog", ".SSSsggg"], "knipper": ["..sss...", ".sSsSsg.", ".SsSsggg", "sssSsggg", ".SSSsggg"], "duikt": ["..sss...", ".sSsSsg."]}.get(raam, [])
	for j in beest.size():
		for i in 8:
			var c: String = beest[j][i]
			if c != ".": zet.call(i - 4, RAMEN[1] - 4 + beest.size() - j, {"g": Color("#9CCB74"), "o": Color("#3E3550"), "s": Color("#C69B69"), "S": Color("#94704F")}[c])
	return pl
