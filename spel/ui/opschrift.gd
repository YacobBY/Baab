# SPDX-License-Identifier: GPL-3.0-or-later
class_name Opschrift
extends Node2D
## De letters op een bord dat in de plek hangt, klein en schuin op de muur. Hangt in het toneel: alle maten zijn kunstpixels.
##   var o := Opschrift.maak("baab", {"midden": [62, 118], "breed": 40, "hoog": 14, "helling": -0.5})      o.brom()      o.wakker()

var woord := ""
var gegevens := {}
var goud := 0.0                        ## 0 = dof, 1 = goud met lichtjes
var _bromt := 0.0
var _t := 0.0

static func maak(woord_: String, gegevens_: Dictionary) -> Opschrift:
	var o := Opschrift.new()
	o.woord = woord_
	o.gegevens = gegevens_
	o.position = Vector2(gegevens_["midden"][0], gegevens_["midden"][1])
	o.z_index = 3000
	return o

func brom() -> void: _bromt = 1.6

func wakker() -> void:
	if Hoofd.rust: goud = 1.0
	else: create_tween().tween_property(self, "goud", 1.0, 0.6)

func dof() -> void:
	if Hoofd.rust: goud = 0.0
	else: create_tween().tween_property(self, "goud", 0.0, 0.35)

func _process(delta: float) -> void:
	_t += delta
	if _bromt > 0.0 or goud > 0.0: queue_redraw()
	_bromt = maxf(0.0, _bromt - delta)
