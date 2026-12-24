# SPDX-License-Identifier: GPL-3.0-or-later
extends H2Zwerver
## Vijf kinderen zonder microfoon die alles door elkaar doen, en drie die alleen doen waar Stip naar wijst.
func test_zonder_microfoon() -> void:
	oor = "geen"
	for z in 5: await _zwerf(2, 40 + z)

func test_wie_doet_wat_stip_aanwijst() -> void:
	for hoe: String in ["goed", "stil", "geen"]:
		oor = hoe
		var stappen := await _volgt_de_hints(2)
		for s: String in ["roep_1", "nabil", "raam", "nest", "wek", "muur", "deur", "pet_vinden", "pet", "baba", "klaar"]: waar(s in stappen, "%s: stap %s" % [hoe, s])
