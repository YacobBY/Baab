# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
func test_zonder_microfoon() -> void:
	var h := await hoofd()
	h.speel(1)
	var stappen := await _speel(h)
	for s: String in ["film_nacht", "opening", "sloep", "baa_gieten", "bootje_baa", "paal", "alif_gieten", "bootje_alif", "bord", "bord_schrijven", "bord_lezen", "poort"]: waar(s in stappen, "stap " + s)
	waar(Staat.is_thuis("baa") and Staat.is_thuis("alif"), "beide letters thuis")
	waar(Staat.heeft("verf") and Staat.heeft("thee"), "verf en thee in de tas")
	waar(1 in Staat.gegevens["klaar"], "hoofdstukje 1 is af")
	ruim_op()
