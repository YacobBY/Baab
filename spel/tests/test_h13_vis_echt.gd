# SPDX-License-Identifier: GPL-3.0-or-later
extends H13Echt
## Hoofdstukje 13 in echte tijd, en dit kind begint bij de pan (h13_echt.gd).
func test_met_de_vis_eerst() -> void:
	vis = true
	await _speel_uit()
