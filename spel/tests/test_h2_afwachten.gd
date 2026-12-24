# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Een kind dat niets doet: Stip zegt eerst waar, dan bij wie, en dan loopt ze erheen en wijst. Zo komt het bij Nabil, en bij het nest.
func test_een_kind_dat_afwacht() -> void:
	for q: Array in [["nabil", ["hint_bij_de_deur", "hint_grijze_rug", "nabil_de_bootjes"], ""], ["nest", ["hint_omhoog", "hint_schoorsteen", "wie_heeft_er_een_boven"], "stip_nest"]]:
		await _in(2, H2Kind.stand(q[0]))
		var r: Regie = h.regie
		await _wacht(func() -> bool: return r.wachten.wacht_nu and r.wachten._los == null and not r.bezig() and r._tussendoor.is_empty(), "het verhaal wacht")
		zinnen.clear()
		await _wacht(func() -> bool: return zinnen.size() >= 3, "drie hints vanzelf")
		gelijk(zinnen.slice(0, 3), q[1], "bij " + q[0])
		if q[2] != "":
			await _wacht(func() -> bool: return not r.wereld.dier("maatje").loopt(), "Stip is er")
			gelijk(r.wereld.dier("maatje").voxel, r.wereld.staplek(q[2]), "en ze staat waar ze het aanwijst")
		await _eind()
