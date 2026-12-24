# SPDX-License-Identifier: GPL-3.0-or-later
class_name VerreLantaarn
extends Node2D
## Een lantaarn ver weg op zee, 's nachts: een bootje dat de haven nog zoekt. Hij dobbert alle kanten op, rond zijn eigen plek.
##   var l := VerreLantaarn.maak(r.wereld, r.kade["boot"]["ver"][0])      in kunstpixels van de plek; hij hangt zelf in het toneel, achter alles wat dichterbij is
##   l.position                                                           hier is hij nu: daar begint straks zijn bootje
##   l.queue_free()                                                       en dan is hij weg

var thuis := Vector2.ZERO
var _t := randf() * 20.0

static func maak(wereld: Scherm, punt: Array) -> Node2D:
	var l := VerreLantaarn.new()
	l.thuis = Vector2(punt[0], punt[1])
	l.z_index = 2
	wereld.toneel().add_child(l)
	return l

func _ready() -> void: _process(0.0)

func _process(delta: float) -> void:
	_t += delta
	position = (thuis + (Vector2(sin(_t * 0.31) * 7.0 + sin(_t * 0.83) * 2.0, sin(_t * 1.7) * 0.8) if not Hoofd.rust else Vector2.ZERO)).round()
	queue_redraw()

func _draw() -> void:
	var a := 0.8 + 0.2 * sin(_t * 5.0) if not Hoofd.rust else 1.0
	draw_rect(Rect2(-3, -2, 7, 5), Color(1.0, 0.8, 0.4, 0.12 * a))
	draw_rect(Rect2(-2, -3, 5, 7), Color(1.0, 0.8, 0.4, 0.12 * a))
	draw_rect(Rect2(-1, 0, 3, 1), Color(1.0, 0.86, 0.5, a))
	draw_rect(Rect2(0, -1, 1, 3), Color(1.0, 0.86, 0.5, a))
	draw_rect(Rect2(0, 0, 1, 1), Color(1.0, 0.97, 0.84, a))
	draw_rect(Rect2(-1, 4, 3, 1), Color(1.0, 0.8, 0.45, 0.3 * a))
