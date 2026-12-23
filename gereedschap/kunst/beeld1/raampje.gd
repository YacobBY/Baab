# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De raampjes boven de voordeur, een per hoofdstukje, 24 bij 28:  Raampje.bouw("dicht" | "nu" | "open")
##   dicht   de luiken zijn dicht en stil: dit komt nog
##   nu      nog dicht, maar er schijnt licht doorheen, net als bij de deur: hier ga je verder (met een gloed eromheen, 4 pixels groter aan elke kant)
##   open    de luiken staan open, er brandt licht en er staan bloemen: dit heb je gehad
const Doek := preload("res://beeld1/doek.gd")
const Groen := preload("res://beeld1/groen.gd")
const R := preload("res://beeld1/rijen.gd")
const Voordeur := preload("res://beeld1/voordeur.gd")

const RUIM := 4

static func bouw(stand: String) -> Image:
	var d := Doek.new(24 + 2 * RUIM, 28 + 2 * RUIM)
	var glas: Array = Voordeur.GLAS
	if stand == "nu": _gloed(d)
	# de stenen lijst: een boogje van 14 breed
	for y in range(2, 25):
		for x in range(3, 21):
			var a := _diep(x, y)
			if a <= -3.0: continue
			if a <= 0.0: _zet(d, x, y, R.STEEN, 3 if a <= -2.0 else 0 if x > 11 or y < 8 else 1)
			elif stand == "open": d.kleur(x + RUIM, y + RUIM, glas[3 if a < 1.0 else 1 if y > 14 else 2])
			else: _luik(d, x, y, a, stand == "nu")
	if stand == "open":
		for y in range(5, 24): for x: int in [11, 12]: _zet(d, x, y, R.DEUR, 1 if x == 11 else 0)
		for x in range(7, 17): _zet(d, x, 13, R.DEUR, 1)
		for y in range(7, 25):                                # de luiken tegen de muur
			for x in range(0, 24):
				var u := x if x < 5 else 23 - x
				if u > 4 or y < 10 - u: continue
				_zet(d, x, y, R.DEUR, 3 if u in [0, 4] or y == 24 or y == 10 - u else 2 if y % 3 == 0 else 0 if x > 12 else 1)
	for x in range(2, 22):                                    # de vensterbank
		for y in range(24, 28): _zet(d, x, y, R.STEEN, -1 if y == 24 else 0 if y == 25 else 1 if y == 26 else 4)
	if stand == "open":
		for x in range(5, 19): for y in range(21, 25): _zet(d, x, y, R.POT, 0 if y == 21 else 1 if x > 9 else 2)
		for q: Array in [[4, 17, 0], [8, 18, 1], [11, 17, 2], [14, 18, 1]]: d.stempel(q[0] + RUIM, q[1] + RUIM, [[".a.", "abb", "cbc"], ["ab.", "bba", ".cb"], [".ab", "abc", "bc."]][q[2]], {"a": [R.BLOEM, 0], "b": [R.BLOEM, 2], "c": [R.GROEN, 2]})
		for q: Array in [[5, 19], [10, 19], [16, 19], [18, 20]]: _zet(d, q[0], q[1], R.GROEN, 1)
	return d.klaar(func(_x: int, _y: int) -> float: return 2.0)

static func _zet(d: Doek, x: int, y: int, rij: Array, toon: int) -> void: d.zet(x + RUIM, y + RUIM, rij, toon)

static func _diep(x: int, y: int) -> float:
	var u := absf(x + 0.5 - 12.0)
	return 6.0 - (Vector2(u, y + 0.5 - 11.0).length() if y < 11 else u)

static func _luik(d: Doek, x: int, y: int, a: float, licht: bool) -> void:
	var midden := x in [11, 12]
	var lat := (y - 4) % 3 == 0 and a > 1.0 and not midden
	if licht and (midden or lat): d.kleur(x + RUIM, y + RUIM, Voordeur.GLAS[0 if midden else 2])
	else: _zet(d, x, y, R.DEUR, 4 if midden and x == 11 else 3 if lat or a < 1.0 else 0 if x == 12 or not licht and (y - 4) % 3 == 1 else 1)

## Een zachte gloed, doorschijnend.
static func _gloed(d: Doek) -> void:
	for y in d.h:
		for x in d.b:
			var a := _diep(x - RUIM, y - RUIM)
			if y - RUIM > 24: a = minf(a, 24.0 - (y - RUIM))
			if a > -3.0: continue
			var t := (a + 7.4) / 4.4
			if t > 0.0: d.kleur(x, y, Color("#FFF0A6", 0.9 if t > 0.66 else 0.55 if t > 0.33 else 0.25))
