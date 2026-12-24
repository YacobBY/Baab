# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een klein nagemaakt hoofdstukje, met alles van praten en roepen achter elkaar: Nabil praat en groet, drie letters wekken, een letter die het kind net schreef, een letter alleen,
## een ding dat fluistert, en twee bootjes. Voor test_roepen_stukje.gd. Je kunt het ook in een browser spelen: leg het in een kopie van het spel neer als
## verhaal/hoofdstuk1.gd, en draai daar bouw.sh en speel.mjs.

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	await r.begin("kade", {"staplek": "midden"}, _zet_klaar)
	r.stap("praten")
	await r.zeg(["dat_is_nabil", "groet:nabil:marhaban", "hallo_nabil", "nabil_kan_niet_weg"])
	r.stap("wekken")
	await r.zeg("roep_ze_wakker")
	await r.wek(["baa", "alif"])
	r.stap("schrijven")
	await r.schrijf("noen", "los", "pijlen", ["noen_schrijf_je_groot"])
	await r.wek(["noen"], true)
	r.af("wakker")
	r.stap("alleen")
	await r.zeg("wie_staat_erop")
	await r.roepen("raa")
	r.stap("fluisteren")
	await r.fluister("naar", "sloep")
	r.stap("bootjes")
	await r.zeg("roep_eerst_de_bootjes")
	var over := ["alif", "raa"]
	while not over.is_empty() and not r.gestopt:
		var l: String = await r.roep_bootjes(over)
		over.erase(l)
		await RoepPlek.vaart(r, l, over.size())
	await r.groet("nabil", "sjoekran")
	await r.zeg("dank_je_zegt_hij")
	r.klaar()
	r.stop()

func _zet_klaar() -> void:
	Staat.gegevens["thuis"] = RoepPlek.LETTERS.duplicate()
	Staat.veranderd.emit()
	RoepPlek.zet(r)

static func vooruit() -> Array[Callable]:
	var punten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/kade/kade.json"))
	return Roepen.vooruit(["baa", "alif", "noen"], punten, [["poort", "baab"]])
