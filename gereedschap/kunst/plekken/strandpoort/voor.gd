# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Helemaal vooraan, in de linkerhoek onder in beeld: een strandtas met een handdoek en een bal. Op een tablet en een korte telefoon ligt daar de balk. Voetpunt: midden onder.
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Spul := preload("res://plekken/strandpoort/spul.gd")
const R := preload("res://plekken/strandpoort/rijen.gd")

static func strandtas(_p := {}) -> Art.Plaat:
	var v := Vel.new(100, 70)
	v.blok(16, 16, 42, 40, R.KORAAL, func(_x: int, y: int) -> int: return 1 if posmod(y, 8) < 4 else 3, {"rond": 5.0})
	v.slinger([[14, 34], [18, 12], [34, 8], [46, 34]], 3.0, R.RIET, 4)
	v.vh([[6, 30], [54, 30], [50, 66], [10, 66]], R.RIET, func(x: int, y: int) -> int: return (2 if posmod(floori(x / 4.0) + floori(y / 3.0), 2) else 3) + (1 if x < 14 else 0))
	v.blok(6, 40, 54, 45, R.TEAL, 2, {"lijn": false})
	var m := Vector2(72, 48)
	v._vorm(Rect2(m.x - 16, m.y - 16, 32, 32), func(q: Vector2) -> bool: return (q - m).length() <= 16.0, R.WIT, 1, {"bol": true})
	for y in range(30, 66): for x in range(54, 90):
		var q := Vector2(x + 0.5, y + 0.5) - m
		if q.length() > 15.6: continue
		var s := posmod(floori((q - Vector2(3, -5)).angle() / TAU * 6.0), 6)
		if s % 2 == 0: v.zet(x, y, [R.KLAP, R.BLAUW, R.OKER][s / 2], 1 + (1 if (q - Vector2(5, -6)).length() > 14.0 else 0) + (1 if (q - Vector2(5, -6)).length() > 19.0 else 0))
	v.omlijn(6)
	return v.plaat(Vector2i(45, 66), Spul.licht)
