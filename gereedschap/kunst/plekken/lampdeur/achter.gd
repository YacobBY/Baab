# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De muur en de vloer bij de deur van de lamp, en de laatste trap die er in het eerste beeld voor hangt.
##   Achter.teken() -> Vel     270 bij 480: de bovenste 120 rijen zijn wat er op een lange telefoon nog boven het beeld zit
##   laatste_trap()            het hele eerste beeld in een plaat, ook die 120 rijen: de treden van rechts naar links omhoog, het donker in
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Toren := preload("res://plekken/trapgat/toren.gd")
const Wand := preload("res://plekken/trapgat/maten.gd")
const M := preload("res://plekken/lampdeur/maten.gd")
const R := preload("res://plekken/lampdeur/rijen.gd")
const BOVEN := 120

## Het licht komt van boven, door het ronde raam.
static func licht(x: int, y: int) -> float: return 0.6 + 1.7 * clampf((Vector2(x, y) - Vector2(M.RAAM)).length() / 230.0 - 0.25, 0.0, 1.0)
static func los(x: int, y: int) -> float: return floorf(licht(x, y) * 2.0) / 2.0 - 0.5

static func teken() -> Vel:
	var d := Vel.new(270, 360 + BOVEN)
	for y in range(-BOVEN, 360): for x in 270:
		if y < 62.0 - 14.0 * pow((x - 135.0) / 150.0, 2.0): _nok(d, x, y)
		elif y < Wand.vloer(x) + 6: Toren.muur(d, x, y, BOVEN)
		else: Toren.vloer(d, x, y, BOVEN)
	for x in 270:
		var rand := int(62.0 - 14.0 * pow((x - 135.0) / 150.0, 2.0))
		for i in 8: d.zet(x, rand - 4 + i + BOVEN, R.HOUT, 5 if i in [0, 7] else 2 if i == 1 else 3 + (1 if posmod(x, 37) == 0 else 0))      # een houten ring onder de nok
		for i in 6: if i < 3 or (x + i) % 2 == 0: d.tint(x, rand + 4 + i + BOVEN, 2)
		for i in 5: d.zet(x, int(Wand.vloer(x)) + i + BOVEN, R.TOREN, 5 if i == 0 else 7 if i == 4 else 6)
	return d

## De top van de toren van binnen: balken die naar een punt lopen. Er hangt niets meer.
static func _nok(d: Vel, x: int, y: int) -> void:
	var p := Vector2(x + 0.5 - 135.0, y + 190.0)
	var a := atan2(p.x, p.y) * 15.0 + 20.5
	var in_a := absf(a - floorf(a) - 0.5)
	var balk := in_a < 4.6 / maxf(20.0, p.y) * 5.0
	d.zet(x, y + BOVEN, R.HOUT if balk else R.TOREN, (4 if a - floorf(a) > 0.5 else 5) if balk else 7 + (1 if posmod(y, 15) == 0 else 0))

static func donker(x: int, y: int) -> float: return 1.0 + 1.8 * clampf((Vector2(x, y) - Vector2(200, 230)).length() / 260.0, 0.0, 1.0)

static func laatste_trap(_p := {}) -> Art.Plaat:
	var d := Vel.new(270, 360 + BOVEN)
	for y in range(-BOVEN, 360): for x in 270:
		if y < Wand.vloer(x) + 6: Toren.muur(d, x, y, BOVEN)
		else: Toren.vloer(d, x, y, BOVEN)
	var q := M.VOETTREE
	for i in M.TREDEN:                                               # van rechts onder naar links boven; elke tree staat voor de vorige
		var x1 := q.x - i * M.TREE.x
		var top := q.y - (i + 1) * M.TREE.y
		for y in range(maxi(-BOVEN, top), 268): for x in range(0, x1):
			if y < top + 5: d.zet(x, y + BOVEN, R.TOREN, 0 if y < top + 2 else 1)
			elif x > x1 - 3 and y < top + M.TREE.y + 5: d.zet(x, y + BOVEN, R.TOREN, 2)
			else: d.zet(x, y + BOVEN, R.TOREN, 6 if y == top + 5 or posmod(y - top, 17) == 0 or posmod(x + i * 9, 24) == 0 else 4)
	for x in range(0, q.x + 3): for i in 5: d.zet(x, 264 + i + BOVEN, R.TOREN, 7)
	var img := d.klaar(donker)
	return Art.Plaat.new(img, -135, -480)      # voetpunt: onder in het midden van het beeld
