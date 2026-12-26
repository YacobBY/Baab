# SPDX-License-Identifier: GPL-3.0-or-later
class_name Lantaarn
extends Node2D
## Een bootje dat in de nacht zo ver weg is dat je alleen zijn lantaarn nog ziet: een stipje licht dat ronddobbert, met zijn glans op het water. Zo eindigt hoofdstukje 4, en zo begint 5:
## waar ze dobberen staat een keer, in dak.json (`boot.ver`), dus tussen die twee verspringt er niets.
##   Lantaarn.maak(r.wereld, r.kade, "baa")      die van Baa
##   Lantaarn.andere(r.wereld)                   en tegen de einder de vierentwintig bootjes van alle letters die later komen; Lantaarn.andere(r.wereld, 16) in verhaal 3
##   Lantaarn.haven(r.wereld, r.kade)            de bootjes die al thuis zijn: hun lantaarns, achter de huizen (`boot.thuis`). Een letter zie je er niet op
## Alles in kunstpixels van het dak. Het licht is zoals het is, ook in de nacht: geef het geen tint.

const VER := 0.16                      ## zo klein is een zeilbootje (`maat`) als het een lantaarn wordt, of andersom

var thuis := Vector2.ZERO
var _t := randf() * 20.0

static func maak(wereld: Scherm, dak: Dictionary, letter: String) -> Lantaarn:
	var q := Lantaarn.new()
	q.thuis = Vector2(dak["boot"]["ver"][letter][0], dak["boot"]["ver"][letter][1])
	q.z_index = 2
	wereld.toneel().add_child(q)
	return q

static func haven(wereld: Scherm, dak: Dictionary) -> Node2D:
	var q := Haven_.new()
	q.waar = dak["boot"]["thuis"]
	q.z_index = 2
	wereld.toneel().add_child(q)
	return q

static func andere(wereld: Scherm, aantal := 24) -> Node2D:
	var q := Andere.new()
	q.aantal = aantal
	q.z_index = 2
	wereld.toneel().add_child(q)
	return q

func _ready() -> void: _process(0.0)
func _process(delta: float) -> void:
	_t += delta
	position = (thuis + Vector2(sin(_t * 0.31) * 7.0 + sin(_t * 0.83) * 2.0, sin(_t * 1.7) * 0.8)).round()
	queue_redraw()
func _draw() -> void:
	var a := 0.8 + 0.2 * sin(_t * 5.0)
	draw_rect(Rect2(-3, -2, 7, 5), Color(1.0, 0.8, 0.4, 0.12 * a))
	draw_rect(Rect2(-2, -3, 5, 7), Color(1.0, 0.8, 0.4, 0.12 * a))
	draw_rect(Rect2(-1, 0, 3, 1), Color(1.0, 0.86, 0.5, a))
	draw_rect(Rect2(0, -1, 1, 3), Color(1.0, 0.86, 0.5, a))
	draw_rect(Rect2(0, 0, 1, 1), Color(1.0, 0.97, 0.84, a))
	draw_rect(Rect2(-1, 4, 3, 1), Color(1.0, 0.8, 0.45, 0.3 * a))

## Zo ver weg is een lantaarn nog maar een puntje. Ze liggen in twee rijen, en elk drijft een andere kant op.
class Andere extends Node2D:
	var aantal := 24
	const VAN := 32.0                  ## daar begint de zee, naast de toren ...
	const TOT := 203.0                 ## ... en daar houdt ze op, bij de heuvel
	const RIJEN := [191.0, 194.0]
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func waar(i: int) -> Vector2:
		var x := VAN + (TOT - VAN) * (i + 0.5) / aantal + 3.0 * sin(i * 2.4) + 4.0 * sin(_t * (0.13 + 0.02 * (i % 5)) + i * 1.9)
		return Vector2(x, RIJEN[(i * 5 / 3) % 2]).round()
	func _draw() -> void:
		for i in aantal:
			var a := (0.62 if i % 3 else 0.85) + 0.15 * sin(_t * 3.1 + i * 2.1)
			draw_rect(Rect2(waar(i), Vector2.ONE), Color(1.0, 0.88, 0.56, a))
			if waar(i).y > RIJEN[0]: draw_rect(Rect2(waar(i) + Vector2(0, 2), Vector2.ONE), Color(1.0, 0.82, 0.48, 0.22 * a))

## Ze liggen stil in de haven: een masttopje licht, en elk gaat zacht op en neer.
class Haven_ extends Node2D:
	var waar: Array = []
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		for i in waar.size():
			var p := Vector2(waar[i][0], waar[i][1] + roundf(sin(_t * 0.9 + i * 2.2) * 0.6))
			var a := 0.85 + 0.15 * sin(_t * 2.6 + i * 1.7)
			draw_rect(Rect2(p + Vector2(0, 2), Vector2(1, 8)), Color(0.42, 0.38, 0.54))      # een mast, die achter de huizen verdwijnt, en eronder een donker bootje
			draw_rect(Rect2(p + Vector2(-3, 10), Vector2(7, 1)), Color(0.16, 0.14, 0.30))
			draw_rect(Rect2(p + Vector2(-2, 11), Vector2(5, 1)), Color(0.16, 0.14, 0.30))
			draw_rect(Rect2(p - Vector2(2, 2), Vector2(5, 5)), Color(1.0, 0.8, 0.4, 0.16 * a))
			draw_rect(Rect2(p - Vector2(1, 0), Vector2(3, 1)), Color(1.0, 0.86, 0.5, a))
			draw_rect(Rect2(p - Vector2(0, 1), Vector2(1, 3)), Color(1.0, 0.95, 0.76, a))
