# SPDX-License-Identifier: GPL-3.0-or-later
class_name Plank
extends Node2D
## De plank aan twee touwen waar Stip op loopt als ze onder een bord staat: zo werken bordenschilders ook. (0, 0) = het midden van de bovenkant.
##   var p := Plank.new()      p.zet(312.0, 70.0)      breed, en hoe lang de touwen zijn
##   p.stip = stip             haar staart hangt achter de plank langs naar beneden: haar gouden stip is dan nooit het puntje van een letter op het bord erboven

var breed := 300.0
var touw := 70.0
var stip: Stipje

func zet(breed_: float, touw_: float) -> void:
	breed = breed_
	touw = touw_
	queue_redraw()

func _process(_delta: float) -> void: if is_instance_valid(stip): queue_redraw()

func _draw() -> void:
	const TOUW := [Color("e7d3a4"), Color("b98f5a")]
	var px := PixelVak.PX
	if is_instance_valid(stip): stip.teken_staart(self)      # eerst: hij hangt erachter
	var half := roundf(breed * 0.5 / px)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(px, px))
	for x: float in [-half + 10.0, half - 12.0]:
		for y in ceili(touw / px): draw_rect(Rect2(x + float(y / 2 % 2), -y - 1.0, 1, 1), TOUW[y / 2 % 2])
		for y in ceili(touw / px): draw_rect(Rect2(x + 1.0 - float(y / 2 % 2), -y - 1.0, 1, 1), TOUW[1])
	for r: Array in [[Rect2(-half, 0, half * 2.0, 7), "om"], [Rect2(-half + 1.0, 1, half * 2.0 - 2.0, 5), "lijst"], [Rect2(-half + 1.0, 1, half * 2.0 - 2.0, 1), "lijst_licht"], [Rect2(-half + 1.0, 5, half * 2.0 - 2.0, 1), "lijst_donker"]]:
		draw_rect(r[0], Bord.HOUT[r[1]])
	for x: float in [-half + 10.0, half - 12.0]:                         # de knoop, om de plank heen
		draw_rect(Rect2(x - 1.0, -2, 4, 9), Bord.HOUT["om"])
		draw_rect(Rect2(x, -1, 2, 7), TOUW[0])
