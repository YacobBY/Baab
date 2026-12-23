# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het beginscherm.  (Plaatsvervanger.)
func begin(_g: Dictionary) -> void:
	var b := Button.new()
	b.name = "deur"
	b.text = "بَاب"
	b.pressed.connect(func() -> void: Hoofd.nu.speel(1))
	add_child(b)
	b.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
