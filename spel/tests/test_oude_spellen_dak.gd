# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind was midden in hoofdstukje 4 of 5 toen deze uitgave kwam. In die van 24 december 2026, de eerste met heel verhaal 1, stond Alif op het zeil van het bootje met de knijpers, deed
## Baba zelf het luik open, en kwamen Nabil en het briefje zonder dat het kind iets deed. Die uitgave schreef de bestanden in tests/oud/ zelf. Het kind gaat verder waar het was, niets komt
## dubbel, en het speelt het uit.

const H4 := preload("res://verhaal/hoofdstuk4.gd")
const VERDER := {                      ## bestand -> wat er dan nog komt
	"4_bootje": ["nog_een_bootje", "van_wie", "toeter", "toeter_lang", "hutbord", "geheim", "wekken", "roepbord", "klopt", "baba", "thee", "slok", "donker", "klaar"],
	"4_nog_een_bootje": ["van_wie", "toeter", "toeter_lang", "hutbord", "geheim", "wekken", "roepbord", "klopt", "baba", "thee", "slok", "donker", "klaar"],
	"4_roepbord": ["klopt", "baba", "thee", "slok", "donker", "klaar"],
	"4_baba": ["thee", "slok", "donker", "klaar"],
	"4_thee": ["slok", "donker", "klaar"],
	"5_rana_slaapt": ["plof", "nabil", "verf", "bord", "bord_lezen", "dank", "papiertje", "briefje", "poort", "nacht", "klaar"],
	"5_nabil": ["verf", "bord", "bord_lezen", "dank", "papiertje", "briefje", "poort", "nacht", "klaar"],
	"5_dank": ["papiertje", "briefje", "poort", "nacht", "klaar"],
	"5_briefje": ["poort", "nacht", "klaar"]}

func _open(naam: String) -> void:
	DirAccess.copy_absolute(ProjectSettings.globalize_path("res://tests/oud/%s.json" % naam), ProjectSettings.globalize_path(Staat.BESTAND))
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))

func test_midden_in_een_hoofdstukje_op_het_dak() -> void:
	oor = "goed"
	for naam: String in VERDER:
		var h := await _begin(0)
		Oor.daarna = "goed"
		_open(naam)
		var nr := int(naam.left(1))
		gelijk([Hoofd.achter_de_deur(), Staat.gegevens["gebleven"].get("tot", "")], [nr, naam.substr(2)], naam + ": hier was het kind")
		h.speel(nr)
		for i in 300: if h.regie == null or h.regie.paneel == null or h._wisselt or h.regie.stappen.is_empty(): await beelden()
		var r: Regie = h.regie
		if nr == 4:
			var letters: Array = r.bootjes.map(func(b: Bootje) -> String: return b.letter)
			letters.sort()
			gelijk(letters, ["baa", "noen"], naam + ": twee bootjes, en geen van Alif")
			var binnen: Array = r.reis.haven.binnen.keys()
			binnen.sort()
			gelijk(binnen, ["dak/baa"] if naam == "4_bootje" else ["dak/baa", "dak/noen"], naam + ": wie er binnen was is dat nog")
			for b in r.bootjes:
				var hier: Array = r.kade["boot"]["lig" if "dak/" + b.letter in binnen else "wacht"][H4.WACHT[b.letter]]
				gelijk(b.position, Vector2(hier[0], hier[1]), "%s: het bootje van %s ligt op zijn eigen plek" % [naam, b.letter])
		for i in 6000:
			if r._stap == "klaar": break
			if not h._wisselt:
				_kijk_na(r)
				_doe_iets(h, r, 0.0)
			await beelden()
		gelijk(r.stappen, VERDER[naam], naam + ": en zo gaat het verder")
		waar(nr in Staat.gegevens["klaar"], naam + ": het hoofdstukje is uit")
		await _eind(h)
	Staat.begin_opnieuw()
