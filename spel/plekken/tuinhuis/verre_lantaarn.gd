# SPDX-License-Identifier: GPL-3.0-or-later
class_name VerreLantaarn
extends Node2D
## Een lantaarn ver weg op zee, 's nachts: een bootje dat de haven nog zoekt. Hij dobbert alle kanten op, rond zijn eigen plek.
##   var l := VerreLantaarn.maak(r.wereld, r.kade["boot"]["ver"][0])      in kunstpixels van de plek; hij hangt zelf in het toneel, achter alles wat dichterbij is
##   l.position                                                           hier is hij nu: daar begint straks zijn bootje
##   l.queue_free()                                                       en dan is hij weg
##   VerreLantaarn.andere(r.wereld)                                       en tegen de einder de twintig bootjes van alle letters die later komen (zoals Lantaarn.andere op het dak)

var thuis := Vector2.ZERO
var _t := randf() * 20.0

static func maak(wereld: Scherm, punt: Array) -> Node2D:
	var l := VerreLantaarn.new()
	l.thuis = Vector2(punt[0], punt[1])
	l.z_index = 2
	wereld.toneel().add_child(l)
	return l

static func andere(wereld: Scherm) -> Node2D:
	var q := Andere.new()
	q.name = "in_het_donker"
	q.z_index = 2
	wereld.toneel().add_child(q)
	return q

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

## Zo ver weg is een lantaarn nog maar een puntje. Ze liggen net onder de einder, en je ziet ze tussen de zeilen in de haven door: nooit recht boven een zeil, want een lichtje boven Raa is
## een andere letter.
class Andere extends Node2D:
	const WAAR: Array[int] = [46, 52, 73, 77, 97, 101, 121, 125, 145, 149, 170, 176, 183, 189, 195, 201, 221, 224, 244, 247]
	const RIJEN := [143.0, 145.0]
	var _t := 0.0
	var _fel := 0.0
	## Het gaat over hen: een voor een lichten ze op, van het water af waar je begint met lezen, en dan doven ze weer tot puntjes.
	func licht_op() -> void:
		if Hoofd.rust: return
		var t := create_tween()
		t.tween_property(self, "_fel", 2.0, 1.1)
		t.tween_interval(0.9)
		t.tween_property(self, "_fel", 0.0, 1.2)
	func _process(delta: float) -> void:
		if Hoofd.rust: return
		_t += delta
		queue_redraw()
	func waar(i: int) -> Vector2:
		return Vector2(WAAR[i] + sin(_t * (0.23 + 0.04 * (i % 5)) + i * 1.9), RIJEN[(i * 5 / 3) % 2]).round()
	func _draw() -> void:
		for i in WAAR.size():
			var a := (0.62 if i % 3 else 0.85) + 0.15 * sin(_t * 3.1 + i * 2.1)
			draw_rect(Rect2(waar(i), Vector2.ONE), Color(1.0, 0.88, 0.56, a))
			var f := clampf(_fel - 1.0 + float(i) / WAAR.size(), 0.0, 1.0)
			if f > 0.0: for q: Vector2 in [Vector2(-1, 0), Vector2(0, -1)]: draw_rect(Rect2(waar(i) + q, Vector2.ONE - 2.0 * q), Color(1.0, 0.88, 0.56, f))
