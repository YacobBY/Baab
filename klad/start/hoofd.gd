# SPDX-License-Identifier: GPL-3.0-or-later
class_name Hoofd
extends Control
## De kleine hoofdscene: een scherm tegelijk, uit schermen/<naam>/<naam>.tscn. Later hoofd.gd van Leesspel (overgangen, bladen, terugknop).
static var nu: Hoofd
static var randen: Array[float] = [0.0, 0.0, 0.0, 0.0]
static var rust := false
const ARABISCH := preload("res://letters/ScheherazadeNew-Regular.ttf")
var scherm: Scherm

func _ready() -> void:
	nu = self
	for f: FontFile in [Stijl.LEES, Stijl.LEES_VET, Stijl.KNOP]: f.fallbacks = [ARABISCH]      # zo kan elk Label en elke Button ook Arabisch
	theme = Stijl.thema()
	ga("titel")

func ga(naam: String, gegevens := {}) -> Scherm:
	var s := (load("res://schermen/%s/%s.tscn" % [naam, naam]) as PackedScene).instantiate() as Scherm
	if scherm != null: scherm.queue_free()
	scherm = s
	add_child(s)
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.begin(gegevens)
	print("[start] scherm ", naam)
	return s

func blad() -> Scherm: return null
