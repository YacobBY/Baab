# SPDX-License-Identifier: GPL-3.0-or-later
class_name Zweeflicht
extends Node2D
## Een lichtje dat over de plek komt aanvliegen en ergens blijft zweven (voor de bakker: dat van Zaaj, tot hij geschreven is). Alles in kunstpixels van de plek.
##   var z := Zweeflicht.hang(r.wereld.toneel(), Vector2(244, 118))
##   await z.vliegt(Vector2(92, 164), 1.6)      met een boog; daarna blijft hij daar dansen
##   z.weg()                                    hij is geland, of het kind heeft hem

const NAAM := "zweeflicht"
const Z := 3012                          ## net voor de letters op de borden (Opschrift: 3000), en voor het donker van de nacht
const STRAAL := 4

var _p := Vector2.ZERO
var _t := 0.0

static func hier(toneel: Node) -> Zweeflicht: return toneel.get_node_or_null(NAAM)

static func hang(toneel: Node, punt: Vector2) -> Zweeflicht:
	var z := hier(toneel)
	if z == null:
		z = Zweeflicht.new()
		z.name = NAAM
		z.z_as_relative = false
		z.z_index = Z
		toneel.add_child(z)
	z._p = punt
	z.queue_redraw()
	return z

func punt() -> Vector2: return _p

func vliegt(naar: Vector2, s := 1.4) -> void:
	if Hoofd.rust or not is_inside_tree():
		_p = naar
		queue_redraw()
		return
	var van := _p
	var boom := get_tree()
	var t := create_tween()
	t.tween_method(func(u: float) -> void: _p = van.lerp(naar, u) - Vector2(0.0, 34.0 * sin(u * PI)), 0.0, 1.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	while is_instance_valid(self) and is_inside_tree() and t.is_running(): await boom.process_frame

func weg() -> void:
	name = "weg"
	queue_free()

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void: Schrift.teken_lichtje(self, (_p + Vector2(roundf(sin(_t * 1.7) * 1.6), roundf(sin(_t * 2.6) * 1.4))).floor(), STRAAL, _t)
