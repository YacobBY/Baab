# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind was midden in hoofdstukje 2 of 3 toen deze uitgave kwam. In die van 24 december 2026, de eerste met heel verhaal 1, vloog het raam vanzelf open, kwam Baba zelf naar buiten en stopte hij
## de kwast in je tas, en sprong Rana vanzelf uit de kast. Die uitgave schreef de bestanden in tests/oud/ zelf. Het kind gaat verder waar het was, krijgt niets dubbel, en speelt het uit.

const VERDER := {                      ## bestand -> wat er dan nog komt
	"2_nabil": ["raam", "fluister", "nest", "wek", "muur", "deur", "pet_vinden", "pet", "baba", "kwast", "verf", "klaar"],
	"2_raam": ["fluister", "nest", "wek", "muur", "deur", "pet_vinden", "pet", "baba", "kwast", "verf", "klaar"],
	"2_pet": ["baba", "kwast", "verf", "klaar"],
	"2_baba": ["verf", "klaar"],
	"3_wand": ["eerst_thee", "rana", "rana_kast", "leuning", "raa_gieten", "raa", "ding", "fluistert", "fornuis", "fornuis_lezen", "lijstje", "ketel", "water", "lucifers", "laarzen", "thee", "dak", "klaar"],
	"3_rana": ["leuning", "raa_gieten", "raa", "ding", "fluistert", "fornuis", "fornuis_lezen", "lijstje", "ketel", "water", "lucifers", "laarzen", "thee", "dak", "klaar"],
	"3_ketel": ["water", "lucifers", "laarzen", "thee", "dak", "klaar"],
	"3_thee": ["dak", "klaar"]}

func test_midden_in_een_hoofdstukje_in_de_stad() -> void:
	oor = "goed"
	for naam: String in VERDER:
		var h := await _begin(0)
		Oor.daarna = "goed"
		DirAccess.copy_absolute(ProjectSettings.globalize_path("res://tests/oud/%s.json" % naam), ProjectSettings.globalize_path(Staat.BESTAND))
		Staat.gegevens = Staat.LEEG.duplicate(true)
		Staat.laad()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
		var nr := int(naam.left(1))
		gelijk([Hoofd.achter_de_deur(), Staat.gegevens["gebleven"].get("tot", "")], [nr, naam.substr(2)], naam + ": hier was het kind")
		h.speel(nr)
		for i in 300: if h.regie == null or h.regie.paneel == null or h._wisselt or h.regie.stappen.is_empty(): await beelden()
		var r: Regie = h.regie
		var kwasten := [0]
		for i in 6000:
			if r._stap == "klaar": break
			if not h._wisselt:
				_kijk_na(r)
				_doe_iets(h, r, 0.0)
				kwasten[0] = maxi(kwasten[0], Staat.tas.count("kwast"))
			await beelden()
		gelijk(r.stappen, VERDER[naam], naam + ": en zo gaat het verder")
		gelijk([kwasten[0], Staat.tas.count("kwast")], [1, 1], naam + ": het kind heeft precies een kwast")
		waar(nr in Staat.gegevens["klaar"], naam + ": het hoofdstukje is uit")
		await _eind(h)
	Staat.begin_opnieuw()
