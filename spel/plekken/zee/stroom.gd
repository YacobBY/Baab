# SPDX-License-Identifier: GPL-3.0-or-later
class_name Zeestroom
extends Sprite2D
## De boot vaart: zij blijft staan, en het water schuift langs. Het is de zee van de achtergrond zelf, van de einder tot onderaan. zee.gd maakt hem.
##   s.naar = 40.0           zoveel kunstpixels per tel, vooraan; onder nul = achteruit. Hij komt langzaam op gang, en drijft uit

const EINDER := 128
const TREK := 26.0                     ## kunstpixels per tel, per tel

var naar := 0.0
var nu := 0.0
var _weg := 0.0

static func leg(w: Scherm) -> Zeestroom:
	var s := Zeestroom.new()
	s.name = "zeestroom"
	s.texture = Platen.beeld("zee", "avond") if w.avond else Platen.beeld("zee")
	s.centered = false
	s.region_enabled = false
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var m := ShaderMaterial.new()
	m.shader = preload("res://plekken/zee/stroom.gdshader")
	m.set_shader_parameter("rijen", 360.0 - EINDER)
	s.material = m
	w.toneel().add_child(s)
	w.toneel().move_child(s, 2)                              # vlak voor de achtergrond, achter alles wat ver weg is
	return s

func _process(delta: float) -> void:
	if Hoofd.rust: return
	nu = move_toward(nu, naar, TREK * delta)
	if nu == 0.0: return
	_weg = fposmod(_weg + nu * delta, 270.0 * 100.0)
	(material as ShaderMaterial).set_shader_parameter("weg", _weg)
