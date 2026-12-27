# SPDX-License-Identifier: GPL-3.0-or-later
class_name IjsBol
extends Node2D
## De bovenste bol ijs valt terug in het bakje, en waar hij landt gaat zijn lichtje aan (docs/VERHAAL-4.md, hoofdstukje 2, stap 3). Maten in kunstpixels van de plek.
##   await IjsBol.val(r, punt)      hij valt naar dit punt, en is dan weg. Zijn kleuren zijn die van de groene bol op het tafeltje (rijen.gd, PISTACHE)

const VAL_S := 0.5
const HOOG := 58.0                     ## zo ver erboven begint hij
const RIJEN := [5, 9, 11, 13, 13, 15, 15, 15, 15, 15, 15, 13, 13, 11, 9, 5]      ## zo breed is elke rij van de bol
const RAND := Color("55806f")
const DONKER := Color("a3d396")
const GEWOON := Color("c5e7ac")
const LICHT := Color("e2f5cb")
const GLANS := Color("f8ffea")

static func val(r: Regie, punt: Vector2) -> void:
	if not r.op_plek() or Hoofd.rust: return
	var bol := IjsBol.new()
	bol.z_index = 4052                                       # net voor een letter met ogen
	r.wereld.toneel().add_child(bol)
	var t := bol.create_tween()
	t.tween_method(func(d: float) -> void: bol.position = (punt - Vector2(0.0, HOOG * (1.0 - d * d))).round(), 0.0, 1.0, VAL_S)
	await r.tot(func() -> bool: return not t.is_running(), 2.0)
	if is_instance_valid(bol): bol.queue_free()

func _draw() -> void:
	for i in RIJEN.size():
		var b: int = RIJEN[i] + 2
		var y := i - 8
		draw_rect(Rect2(-(b >> 1), y, b, 1), RAND)
		if i == 0 or i == RIJEN.size() - 1: continue
		b -= 2
		draw_rect(Rect2(-(b >> 1), y, b, 1), DONKER if i > 11 else GEWOON)
		if i < 13: draw_rect(Rect2(-(b >> 1) + 3, y, b - 4, 1), LICHT if i > 1 else GEWOON)
	for q: Array in [[0, -6, 5], [-1, -5, 7], [-2, -4, 8], [-1, -3, 7], [0, -2, 4]]: draw_rect(Rect2(q[0], q[1], q[2], 1), GLANS)
