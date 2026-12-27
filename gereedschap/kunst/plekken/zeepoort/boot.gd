# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kleine boot op de steiger, achter de poort: eerst iets op een blok, onder een doek. Trekt Rana het doek eraf, dan zie je hem; en dan hijst ze het zeil met de twee woorden.
##   boot({"stand": "boot"})      zeil (onder het doek), boot (met een kale mast), hijs0 en hijs1 (het zeil gaat omhoog), gehesen, licht (de rand van het zeil geeft licht)
## Voetpunt: M.BOOT, midden onder het blok. Het lege stuk van het zeil is M.ZEIL.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/zeepoort/maten.gd")
const R := preload("res://plekken/zeepoort/rijen.gd")
const LEEG := Color("#38486F")          ## het stuk waar de letters komen: een donkerblauwe baan, zoals op het zeil van de steiger en de zee (gouden letters zie je op wit niet)

static func licht(_x: int, _y: int) -> float: return 0.0

static func boot(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 270)
	schilder(v, p.get("stand", "boot"))
	return v.plaat(M.BOOT, licht)

static func schilder(v: Vel, stand: String) -> void:
	var m := Vector2(M.BOOT)
	for x: int in [-22, 14]: v.blok(m.x + x, m.y - 6, m.x + x + 9, m.y, R.HOUT, 4, {})      # het blok
	v.blok(m.x - 28, m.y - 9, m.x + 28, m.y - 5, R.HOUT, 3, {})
	if stand == "zeil":                                          # een doek eroverheen, met een puntje waar de mast zit
		var om := [[m.x - 39, m.y - 7], [m.x - 37, m.y - 22], [m.x - 26, m.y - 30], [m.x - 9, m.y - 36], [m.x - 2, m.y - 62], [m.x + 3, m.y - 62], [m.x + 8, m.y - 36], [m.x + 26, m.y - 31], [m.x + 35, m.y - 24], [m.x + 38, m.y - 7],
			[m.x + 28, m.y - 4], [m.x + 14, m.y - 8], [m.x, m.y - 4], [m.x - 14, m.y - 8], [m.x - 28, m.y - 4]]
		v.vh(om, R.DOEK, func(x: int, y: int) -> int:
			var plooi := sin((x - m.x) * 0.42 + (y - m.y) * 0.06)
			return 2 + (1 if plooi < -0.35 else -1 if plooi > 0.7 else 0) + (1 if y > m.y - 12 else 0) + (1 if x < m.x - 18 else 0))
		v.st([[m.x - 37, m.y - 16], [m.x - 12, m.y - 13], [m.x + 14, m.y - 14], [m.x + 37, m.y - 17]], 1.4, R.RIET, 4, {"lijn": false})      # een touw eromheen
		v.omlijn(6)
		return
	# de mast, en het zeil eraan
	v.st([[m.x - 1, m.y - 20], [m.x - 1, m.y - 77]], 3.0, R.HOUT, 2)
	var z := M.ZEIL
	if stand != "boot":
		var top: int = {"hijs0": z.end.y - 9, "hijs1": z.position.y + 14}.get(stand, z.position.y - 3)
		v.st([[z.position.x - 2, top - 1], [z.end.x + 1, top - 1]], 2.0, R.HOUT, 3)
		v.vh([[z.position.x - 3, top], [z.end.x + 2, top], [z.end.x + 2, z.end.y + 3], [m.x, z.end.y + 5], [z.position.x - 3, z.end.y + 3]], R.DOEK, func(x: int, y: int) -> int: return 1 + (1 if posmod(x, 13) == 0 else 0) + (1 if y > z.end.y else 0))
		if stand in ["gehesen", "licht"]:
			for y in range(z.position.y, z.end.y): for x in range(z.position.x, z.end.x): v.kleur(x, y, LEEG)
			if stand == "licht": for x in range(z.position.x - 1, z.end.x + 1): for y in range(z.position.y - 1, z.end.y + 1):
				if not z.has_point(Vector2i(x, y)): v.kleur(x, y, Palet.LICHT if y < z.position.y or x >= z.end.x else Palet.LICHT_D)
	# de romp: rood met een witte band
	var romp := [[m.x - 38, m.y - 30], [m.x + 37, m.y - 32], [m.x + 31, m.y - 14], [m.x + 24, m.y - 8], [m.x - 24, m.y - 8], [m.x - 33, m.y - 16]]
	v.vh(romp, R.KORAAL, func(x: int, y: int) -> int:
		if y > m.y - 25 and y < m.y - 21: return 0
		return 3 + (1 if y > m.y - 14 else 0) + (1 if x < m.x - 20 else 0) + (1 if posmod(y, 6) == 0 else 0))
	for y in range(int(m.y) - 24, int(m.y) - 21): for x in range(int(m.x) - 35, int(m.x) + 34): if v.vol(x, y): v.zet(x, y, R.WIT, 1 if x > m.x - 20 else 2)
	v.st([[m.x - 38, m.y - 30], [m.x + 37, m.y - 32]], 2.6, R.HOUT, 2)
	v.omlijn(6)
