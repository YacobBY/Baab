# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
func begin(_g: Dictionary) -> void:
	var rij := VBoxContainer.new()
	add_child(rij)
	rij.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	rij.grow_horizontal = Control.GROW_DIRECTION_BOTH
	rij.grow_vertical = Control.GROW_DIRECTION_BOTH
	rij.add_theme_constant_override("separation", 16)
	for q: Array in [["schrijf", "باء\nSchrijf de baa"], ["wereld", "بَيْت\nLoop rond"]]:
		var b := Button.new()
		b.name = q[0]
		b.text = q[1]
		b.pressed.connect(func() -> void: Hoofd.nu.ga(q[0], {"plek": "vijver", "speler": "hond", "maatje": "muis"} if q[0] == "wereld" else {}))
		rij.add_child(b)
