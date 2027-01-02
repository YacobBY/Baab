# SPDX-License-Identifier: GPL-3.0-or-later
class_name HangBeeld
extends Node2D
## Het donkere bordje dat onder een bord hangt, naast de plank van Stip, met een plaatje van licht erop: waar Rana zit (de derde deur, ui/waarbeeld.gd) of wat iemand doet (de vierde,
## ui/doebeeld.gd). Boven het bord is op een telefoon te weinig plaats. Het gaat vanzelf weg met het bord. Er hangen er twee: laag 1 (het bordje en het ding) achter de plank, laag 2
## (wie erop of ervoor zit) ervoor, ook voor Stip: die is waar het om gaat.

var bord: Bord
var beeld: RefCounted                  ## een WaarBeeld, of een DoeBeeld (de vierde deur): iets met teken(op, hoog, t, midden, laag)
var laag := 1
var onder := Callable()
var _t := 0.0
func _ready() -> void: texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
func _process(delta: float) -> void:
	if not is_instance_valid(bord): return queue_free()
	_t += delta
	modulate.a = bord.modulate.a
	queue_redraw()
func _draw() -> void:
	if not is_instance_valid(bord) or bord.scale.x < 0.9: return      # tijdens het schrijven ligt daar het tekenvlak
	var v := bord.get_global_rect()
	var ruim: float = onder.call() - v.end.y - 10.0
	if ruim < 60.0: return
	# Een donker bordje onder het bord, links van Stip: lijnen van licht lees je niet tegen een drukke kamer.
	var lei := Rect2(Vector2(v.position.x + 10.0, v.end.y + 5.0) - global_position, Vector2(minf(v.size.x * 0.5, 210.0), ruim))
	if laag == 1:
		draw_rect(lei.grow(3.0), Color("6b4630"))
		draw_rect(lei, Color("4a4468"))
		draw_rect(lei.grow(3.0), Color("8a6244"), false, 2.0)
	var px := PixelVak.PX * 1.5
	draw_set_transform(Vector2(lei.get_center().x, lei.end.y - 12.0), 0.0, Vector2(px, px))
	beeld.call("teken", self, (lei.size.y - 24.0) / px, _t, Vector2.ZERO, laag)
