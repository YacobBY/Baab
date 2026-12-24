# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Stip hupt naar iets toe om het aan te wijzen, en blijft daar staan wijzen, ook als er vlakbij iemand staat.

const Nep := preload("res://tests/nep/nepplekken.gd")

func test_stip_blijft_wijzen() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk2.gd"}
	Nep.zet_klaar()
	await _in(2, {"af": ["roep_baa", "bananen", "nabil", "pet_vinden", "pet", "deur", "ketel", "water", "lucifers"], "plek": "nephuis", "tas": ["ketel_vol", "lucifers"], "dieren": {"baba": {"plek": "nephuis", "staplek": "baba", "plaat": "muis"}}})
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r.wachten.wacht_nu and not r.bezig() and not r.wereld.dier("speler").loopt() and not r.wereld.dier("maatje").loopt(), "het verhaal wacht"):
		var m: Node2D = r.wereld.dier("maatje")
		var daar: Vector2 = r.wereld.staplek("stip_sloep")
		r.wereld.dier("speler").zet_neer(r.wereld.staplek("paal"))      # het kind staat een eindje verderop ...
		r.wereld.dier("baba").zet_neer(daar + Vector2(14, 8))           # ... en Baba vlak naast het plekje waar Stip straks staat
		await _s(1.0)
		r._wijs_aan("sloep")
		if await _wacht(func() -> bool: return m.voxel.distance_to(daar) < 0.5 and not m.loopt(), "Stip staat erbij"):
			await _s(1.4)
			waar(m.voxel.distance_to(daar) < 0.5, "en ze staat er nog: %s, en niet %s" % [daar, m.voxel])
			gelijk(m.beeld(), "wijs", "en wijst")
	await _eind()
	Hoofd.boek = {}
	Nep.ruim_op()
