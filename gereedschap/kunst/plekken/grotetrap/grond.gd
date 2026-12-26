# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het pleintje onder aan de grote trap: warme tegels in perspectief, met sprietjes in de voegen en schaduw onder het blok en de treden.
##   Grond.teken(nacht) -> Image      270 breed en 360 hoog, leeg boven de grond
const Ruis := preload("res://kern/ruis.gd")
const Doek := preload("res://beeld1/doek.gd")
const M := preload("maten.gd")
const T := preload("res://beeld1/rijen.gd")
const R := preload("res://plekken/dak/rijen.gd")

const TOP := 262                       ## een stukje achter de treden langs
const VERTE := 214.0                   ## hier lopen de voegen naartoe

static func _plek(x: float, y: float) -> Vector2:
	var v := (M.VLOER - VERTE) / (y - VERTE)
	return Vector2((x - M.MIDDEN) * v, v)

static func _tegel(x: int, y: int) -> Vector2i:
	var p := _plek(x + 0.5, y + 0.5)
	var rij := floori((1.25 - p.y) / 0.115)
	return Vector2i(floori(p.x / 26.0 + 100.5 + (0.5 if rij % 2 else 0.0)), rij)

static func teken(_nacht: bool) -> Image:
	var d := Doek.new(270, 360)
	for y in range(TOP, 360):
		for x in 270:
			var ik := _tegel(x, y)
			var toon: float = [0.9, 1.2, 1.5, 1.0, 1.3, 1.7][Ruis.heel(ik.x, ik.y, 4) % 6] + (Ruis.vlek(x * 0.9, y * 2.2, 9.0, 5) - 0.5) * 0.8
			if _tegel(x, y + 1).y != ik.y or _tegel(x + 1, y).x != ik.x: toon += 1.5
			elif _tegel(x, y - 1).y != ik.y or _tegel(x - 1, y).x != ik.x: toon -= 0.6
			toon += 1.5 * clampf(1.0 - (y - M.VLOER - 4) / 9.0, 0.0, 1.0)      # tegen het blok aan is het donkerder
			if x < 60: toon += 0.5 * (1.0 - x / 60.0)
			d.zet(x, y, T.VLOER, clampi(Doek.trap(toon, x, y), 0, 9))
	for i in 34:                                                 # sprietjes in de voegen, aan de randen het meest
		var u := Ruis.punt(i, 1, 43)
		var x := int((u * u * 100.0) if i % 2 else 269.0 - u * u * 100.0)
		var y := M.VLOER + 8 + int(Ruis.punt(i, 2, 43) * 54.0)
		for q: Array in [[0, 0], [-1, 1], [2, 1]]: for k in 3 - q[1]: d.zet(x + q[0], y - k, T.GROEN, 2 + (1 if k == 0 else 0) + i % 2)
	return d.klaar(func(_x: int, _y: int) -> float: return 0.0)
