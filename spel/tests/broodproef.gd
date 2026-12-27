# SPDX-License-Identifier: GPL-3.0-or-later
class_name Broodproef
extends Tuinproef
## De basis voor proeven met de spelstukken van verhaal 5: een lege regie op een plek met een bel en een plank voor broden (nep/bergplekken.gd), in de rust-stand.
##   var r := await _op("dak")           alles wat het kind aan het begin van 25 kent
##   _duw(c, p)   _los(c, p)             een vinger op dit punt van een Control, en weer weg      _sleep_naar(c, p)

const Bergplekken := preload("res://tests/nep/bergplekken.gd")

func _op(plek: String, maat := Vector2i(360, 640), nummer := 25) -> Regie:
	Bergplekken.zet_klaar()
	var h := await hoofd(maat)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = nummer
	Staat.begin_van(nummer)
	await r.begin(plek, {"staplek": "speler"})
	r.paneel.leg()
	_gezegd.clear()
	return r


static func _tik_op(p: Vector2, neer: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.pressed = neer
	e.position = p
	return e
func _duw(c: Control, p: Vector2) -> void: c._gui_input(_tik_op(p, true))
func _los(c: Control, p: Vector2) -> void: c._gui_input(_tik_op(p, false))
func _sleep_naar(c: Control, p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.position = p
	c._gui_input(e)
func _tik(c: Control, p: Vector2) -> void:
	_duw(c, p)
	_los(c, p)
