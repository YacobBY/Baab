# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Helemaal vooraan, onder in beeld: hoog gras met klaprozen en margrieten. Op een tablet en een korte telefoon ligt daar de balk.
##   Voor.pol({"zaad": 3})      Voetpunt: midden onder
const Art := preload("res://kern/art.gd")
const Doek := preload("res://beeld1/doek.gd")
const Ruis := preload("res://kern/ruis.gd")
const T := preload("res://beeld1/rijen.gd")
const R := preload("res://plekken/heuvel/rijen.gd")

const B := 92
const H := 44
const KLAPROOS := [".aab..", "aabbb.", "abkkbb", "bbkkbc", ".bbbcc", "..cc.."]
const MARGRIET := [".a.a.", "aaaaa", ".aha.", "aahab", ".a.b."]

static func pol(p := {}) -> Art.Plaat:
	var zaad: int = p.get("zaad", 1)
	var kant: float = p.get("kant", 1.0)                      # 1 = links hoog en rechts laag, -1 andersom
	var d := Doek.new(B, H)
	var hoog := func(x: float) -> float:
		var u := x / B if kant > 0.0 else 1.0 - x / B
		return 7.0 + 25.0 * pow(maxf(0.0, 1.0 - u), 1.5) + (Ruis.punt(int(x), 1, zaad) - 0.5) * 8.0
	for laag in 3:
		for i in 74:
			var x := Ruis.punt(i, laag + 10, zaad) * B
			var h: float = hoog.call(x) * [1.0, 0.86, 0.62][laag]
			var buigt := (Ruis.punt(i, laag + 20, zaad) - 0.5) * 9.0
			for j in int(h):
				var u := j / h
				var px := roundi(x + buigt * u * u)
				d.zet(px, H - 1 - j, R.GRAS, [6, 4, 3][laag] - (1 if u > 0.62 else 0) + (1 if u < 0.25 else 0))
				if u < 0.5: d.zet(px + 1, H - 1 - j, R.GRAS, [7, 5, 4][laag])
	for i in int(p.get("bloemen", 5)):
		var x := Ruis.punt(i, 3, zaad + 40) * (B - 16.0) * 0.72 + 6.0
		if kant < 0.0: x = B - 8.0 - x
		var y: float = H - minf(H - 7.0, hoog.call(x) * (0.92 + 0.35 * Ruis.punt(i, 4, zaad + 40)) + 3.0)
		for j in range(int(y) + 3, H): if d._rij[j * B + int(x)] == Doek.LEEG or j < y + 6: d.zet(int(x), j, R.GRAS, 5)
		if i % 2 == 0: d.stempel(int(x) - 2, int(y) - 2, KLAPROOS, {"a": [T.DAK, 1], "b": [KLAP, 2], "c": [KLAP, 4], "k": [T.IJZER, 5]})
		else: d.stempel(int(x) - 2, int(y) - 2, MARGRIET, {"a": [T.STEEN, 0], "b": [T.STEEN, 3], "h": [T.CITROEN, 2]})
	return Art.Plaat.new(d.klaar(func(_x: int, _y: int) -> float: return 0.0), -B / 2, -H)

const KLAP: Array = [Color("#FFC9A8"), Color("#FB9C7E"), Color("#EE7361"), Color("#D65552"), Color("#B1434E"), Color("#87384A")]
