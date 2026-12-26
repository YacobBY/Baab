# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Helemaal vooraan, in de twee hoeken onder in beeld: een kist groente, en een pot met bloemen. Op een tablet en een korte telefoon ligt daar de balk.
##   Voor.groente()   Voor.pot()      Voetpunt: midden onder
const Art := preload("res://kern/art.gd")
const Groen := preload("res://beeld1/groen.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Spul := preload("res://plekken/markt/spul.gd")
const R := preload("res://plekken/markt/rijen.gd")
const T := preload("res://beeld1/rijen.gd")

## Tomaten, citroenen en een krop sla in een lage kist.
static func groente(_p := {}) -> Art.Plaat:
	var v := Vel.new(90, 60)
	Groen.bos(v, [[17, 19, 13, 11]], Groen.BLAD, R.GRAS, {"zaad": 4, "toon": 1, "vol": true})
	Groen.bos(v, [[70, 21, 11, 9]], Groen.BLAD, R.KLIMOP, {"zaad": 9, "toon": 1, "vol": true})
	for q: Array in [[36, 21, T.CITROEN], [47, 18, T.CITROEN], [57, 22, T.CITROEN], [31, 28, R.KLAP], [42, 27, R.KLAP], [53, 28, R.KLAP], [64, 28, R.KLAP], [20, 29, R.KLAP]]:
		v.ov(q[0], q[1], 6.4 if q[2] == T.CITROEN else 6.0, 5.2 if q[2] == T.CITROEN else 5.8, q[2], 2, {"bol": true})
		if q[2] == R.KLAP: v.stempel(int(q[0]) - 2, int(q[1]) - 6, [".a.a.", "..a..", ".a.a."], {"a": [R.GRAS, 5]})
	Spul._krat(v, 5, 30, 85, 60, 3, 2, 21)
	v.omlijn(6)
	return v.plaat(Vector2i(45, 60), Spul.licht)

## Een pot van klei met roze bloemen.
static func pot(_p := {}) -> Art.Plaat:
	var v := Vel.new(80, 90)
	var bos := [[40, 40, 25, 17], [26, 48, 15, 12], [55, 49, 16, 12], [42, 27, 14, 11]]
	Groen.bos(v, bos, Groen.BLAD, R.KLIMOP, {"zaad": 6, "toon": 1, "vol": true})
	Groen.bos(v, bos, Groen.BLOEM, T.BLOEM, {"zaad": 16, "stap": 5.4, "kaal": 0.38, "toon": 0, "steil": 1.4, "krimp": 0.10, "hart": [T.CITROEN, 1]})
	v.vh([[20, 58], [60, 58], [56, 90], [24, 90]], T.POT, func(x: int, _y: int) -> int: return 4 if x < 28 else 2 if x > 48 else 3)
	v.blok(17, 54, 63, 62, T.POT, func(x: int, _y: int) -> int: return 3 if x < 26 else 1 if x > 50 else 2, {"rond": 1.5})
	v.omlijn(6)
	return v.plaat(Vector2i(40, 90), Spul.licht)
