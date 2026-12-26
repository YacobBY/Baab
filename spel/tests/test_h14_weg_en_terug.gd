# SPDX-License-Identifier: GPL-3.0-or-later
extends H14proef
## Het kind gaat weg terwijl er van alles beweegt, en komt terug. Het stuk waar het mee bezig was begint opnieuw, alles van daarvoor staat er nog, en het verhaal gaat gewoon verder.

func _ding(r: Regie, naam: String) -> String: return r.wereld.ding(naam)["naam"]

func test_met_de_haan_om_de_deur() -> void:
	_met_microfoon("goed")
	var r := await _weg_en_terug("man", func(r_: Regie) -> bool: return r_.boek().is_open(), "zijn bladzijde ligt open")
	if r != null:
		gelijk([r._stap, _losse(r, "haan/deur").size()], ["diek", 1], "de haan kijkt nog om de deur")
		waar(await _tot("vogeltje", "tik"), "en het gaat verder")
		gelijk(_losse(r, "haan/deur").size(), 0, "dan is hij weg")
	await _eind()

func test_terwijl_nabil_er_is() -> void:
	_met_microfoon("goed")
	var r := await _weg_en_terug("vogeltje", func(r_: Regie) -> bool: return r_._wacht["wat"] == "dier:nabil", "Nabil krijgt zijn kaartje")
	if r != null:
		gelijk([r._stap, r.wereld.dier("nabil"), _ding(r, "deur"), r._opschriften["balie"].standen], ["nabil", null, "deur#open", ["goud", "goud", "goud", "goud", "goud"]], "hij komt weer binnen, en het bord van de leeuw is af")
		waar(await _tot("jij"), "en het gaat verder")
		gelijk([r.wereld.dier("nabil"), _ding(r, "deur")], [null, "deur#dicht"], "Nabil deed de deur achter zich dicht")
	await _eind()

## Midden in de vraag: er is nog niets gekozen, en het streepje mag gewoon weer.
func test_terwijl_het_kind_kiest() -> void:
	_met_microfoon("goed")
	kiest = ""
	var r := await _weg_en_terug("nabil", func(r_: Regie) -> bool: return is_instance_valid(r_.vlak) and H14zwerf.is_het_streepje(r_.vlak) and r_._wacht["soort"] == "schrijf", "er gloeien twee plekjes")
	if r != null:
		gelijk([r._stap, Staat.gegevens["jij"]], ["jij", ""], "er is nog niets gekozen")
		kiest = "onder"
		waar(await _tot("ik"), "en het gaat verder")
		gelijk([Staat.jij(), r._opschriften["balie"].woord], ["anti", "man_anti"], "nu wel, en zo staat het op het bord")
	await _eind()

## Koos het kind al, en gaat het daarna weg, dan staat het er bij het terugkomen nog zo, en vraagt de leeuw het niet nog eens.
func test_na_het_kiezen() -> void:
	_met_microfoon("goed")
	kiest = "onder"
	var r := await _weg_en_terug("nabil", func(r_: Regie) -> bool: return r_._spreekt == "groet:leeuw:man_anti", "de leeuw vraagt: man anti?")
	if r != null:
		zinnen.clear()
		waar(await _tot("ik"), "en het gaat verder")
		gelijk([Staat.jij(), "leeuw_jongen_of_meisje" in zinnen, r._opschriften["balie"].woord], ["anti", false, "man_anti"], "het blijft zoals het kind het koos")
	await _eind()

func test_met_rana_en_de_koekjes() -> void:
	_met_microfoon("goed")
	var r := await _weg_en_terug("ik", func(r_: Regie) -> bool: return is_instance_valid(r_.bord) and r_.bord.woord == "anaa_arnab", "jouw bord hangt er")
	if r != null:
		gelijk([r._stap, r.wereld.dier("rana") != null, _ding(r, "koektrommel"), r._opschriften.has("trommel")], ["konijn", true, "koektrommel#koekjes", false], "Rana is er nog, en de trommel is open")
		waar(await _tot("jouw_bladzijde"), "en het gaat verder")
	await _eind()

## Ging het weg terwijl er nacht boven het gordijn stond, dan is het weer dag.
func test_in_de_nacht() -> void:
	_met_microfoon("goed")
	var r := await _na("jij")
	await _wacht(func() -> bool: return r._wacht["wat"] == "koektrommel" and r._spreekt == "" and r.wachten._hoofd != null, "de trommel rammelt")
	r.wachten._hoofd.anders = false
	for i in 2:
		_tik_op("nachtbord")
		await _s(1.5)
	await _wacht(func() -> bool: return _ding(r, "gordijn") == "gordijn#dicht", "het is nacht")
	for i in 2: h.terug()
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
	await _s(2.0)
	h.speel(14)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt and h.regie._stap != "", "terug")
	r = h.regie
	gelijk([_ding(r, "gordijn"), _ding(r, "nachtbord"), r._opschriften["gordijn"].woord, r.wereld.dier("leeuw").houding != "slaapt"], ["gordijn#open", "nachtbord#daglicht", "jawm", true], "en het is weer dag")
	waar(await _tot("konijn"), "en het gaat verder")
	await _eind()

func test_met_het_boek_open_bij_het_briefje() -> void:
	_met_microfoon("goed")
	var r := await _weg_en_terug("opgeschreven", func(r_: Regie) -> bool: return r_._wacht["wat"] == "tas:briefje", "het briefje gloeit")
	if r != null:
		gelijk([r._stap, r._opschriften["balie"].woord, "leeuwenbord" in Staat.tas], ["briefje", "man_anta", false], "het bord van de leeuw hangt er nog")
		waar(await _tot("klaar"), "en het gaat verder")
		waar("leeuwenbord" in Staat.tas, "nu zit het in de tas")
	await _eind()
