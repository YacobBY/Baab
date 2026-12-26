# SPDX-License-Identifier: GPL-3.0-or-later
extends H9proef
## Het kind gaat weg terwijl er van alles beweegt, en komt terug. Het stuk waar het mee bezig was begint opnieuw, alles van daarvoor staat er nog, en het verhaal gaat gewoon verder.

func _ding(r: Regie, naam: String) -> String: return r.wereld.ding(naam)["naam"]

func test_terwijl_de_pet_loopt() -> void:
	_met_microfoon("goed")
	var r := await _weg_en_terug("", func(r_: Regie) -> bool: return not _losse(r_, "nabil/pet").is_empty() and _losse(r_, "nabil/pet")[0].position.x > 10.0, "de pet loopt")
	if r != null:
		gelijk([r._stap, _losse(r, "nabil/pet").size(), _losse(r, "noera/raam").size(), _losse(r, "yara/raam").size()], ["nat", 0, 1, 1], "het begint opnieuw: geen pet, en de zusjes in hun ramen")
		waar(await _tot("wekken"), "en het gaat verder")
	await _eind()

func test_terwijl_nabil_komt() -> void:
	_met_microfoon("goed")
	var r := await _weg_en_terug("nat", func(r_: Regie) -> bool: return r_.wereld.dier("noera") != null, "de zusjes springen uit hun ramen")
	if r != null:
		gelijk([r._stap, r.wereld.dier("nabil"), _ding(r, "bankje"), _ding(r, "kleintje"), _losse(r, "nabil/pet").size(), _losse(r, "noera/raam").size()], ["post", null, "niets", "niets", 1, 1], "zijn pet staat er weer, en de zusjes kijken uit hun ramen")
		gelijk(r.wereld.dier("noera"), null, "en niet ook nog op het gras")
		waar(await _tot("wekken"), "en het gaat verder")
		gelijk(_losse(r, "noera/raam").size(), 0, "nu zijn ze uit hun ramen")
	await _eind()

func test_terwijl_het_bankje_glijdt() -> void:
	_met_microfoon("goed")
	var r := await _weg_en_terug("post", func(r_: Regie) -> bool: return r_.reis.dieren.get("nabil", {}).get("plaat", "") == "nabil@pakje", "het bankje glijdt van zijn rug")
	if r != null:
		gelijk([r._stap, r.wereld.dier("nabil").plaat, _ding(r, "bankje"), _losse(r, "noera/raam").size(), r.wereld.dier("yara") != null], ["nabil", "nabil@bankje", "niets", 0, true], "Nabil heeft het weer op zijn rug, en de zusjes staan nog op het gras")
		waar(await _tot("wekken"), "en het gaat verder")
		gelijk(_ding(r, "bankje"), "bankje", "nu staat het er")
	await _eind()

func test_met_de_grote_eend() -> void:
	_met_microfoon("goed")
	var r := await _weg_en_terug("wekken", func(r_: Regie) -> bool: return not _losse(r_, "yasmin/groot").is_empty(), "Yasmin vult het beeld")
	if r != null:
		gelijk([r._stap, _losse(r, "yasmin/groot").size(), _ding(r, "yasmin"), r.wereld.dier("nabil").plaat, _ding(r, "bankje")], ["hand", 0, "yasmin#jojos", "nabil@pakje", "bankje"], "Yasmin zwemt weer klein rond met de jojo's, en Nabil heeft zijn pakje nog")
		waar(await _tot("wijzer"), "en het gaat verder")
	await _eind()

## Midden in de letter: Jaa staat er weer, en het kind schrijft hem opnieuw. Yara hoeft niet nog eens te vragen hoe hij heet.
func test_terwijl_het_kind_jaa_schrijft() -> void:
	_met_microfoon("goed")
	var r := await _weg_en_terug("wekken", func(r_: Regie) -> bool: return r_._wacht == {"soort": "schrijf", "wat": "jaa"} and r_.vlak != null and r_.vlak._romp, "de romp van Jaa staat er")
	if r != null:
		gelijk([r.is_af("hand"), r._stap], [true, "jaa"], "zijn naam kent het al")
		zinnen.clear()
		waar(await _tot("wijzer"), "en het gaat verder")
		waar(not "yara_hoe_heet_jij" in zinnen and "jaa" in Staat.gegevens["thuis"], "en nu is Jaa thuis: %s" % [zinnen])
	await _eind()

func test_met_het_pakje_in_de_tas() -> void:
	_met_microfoon("goed")
	var r := await _weg_en_terug("baried", func(r_: Regie) -> bool: return r_._wacht["wat"] == "brievenbus", "het pakje zit in de tas")
	if r != null:
		gelijk(["pakje" in Staat.tas, r.wereld.dier("nabil").plaat, _ding(r, "brievenbus"), _ding(r, "yarabord")], [true, "nabil", "brievenbus#open", "yarabord#licht"], "dat zit er nog in, en Nabil heeft het niet meer")
		for b: String in ["wegwijzer", "brievenbus", "yara"]: waar(r._opschriften[b].standen.all(func(s: String) -> bool: return s == "goud"), "op %s is alles goud: %s" % [b, r._opschriften[b].standen])
		waar(await _tot("klaar"), "en het gaat verder")
	await _eind()

## Het pakje ligt bij de zusjes op schoot, en het is nog dicht.
func test_terwijl_het_pakje_wiebelt() -> void:
	_met_microfoon("goed")
	var r := await _weg_en_terug("pakje", func(r_: Regie) -> bool: return r_._wacht["wat"] == "cadeau", "het pakje wiebelt")
	if r != null:
		gelijk(["pakje" in Staat.tas, _ding(r, "cadeau"), _ding(r, "brievenbus")], [false, "cadeau#pakje", "brievenbus#dicht"], "het ligt er nog, en het is nog dicht")
		waar(await _tot("klaar"), "en het gaat verder")
		gelijk(_ding(r, "cadeau"), "cadeau#open", "nu is het open")
	await _eind()

## De borden na elk stuk: na het wekken is overal alleen Jaa nog donker. Onder Raa mist nog zijn streepje.
func test_de_borden_na_het_wekken() -> void:
	var r := await _na("wekken")
	gelijk(["wegwijzer", "brievenbus", "yara"].map(func(b: String) -> Array: return r._opschriften[b].standen), [["dof", "goud"], ["goud", "kaal", "dof", "goud"], ["dof", "dof", "goud", "goud"]], "na het wekken")
	await _eind()
	r = await _na("jaa")
	gelijk(["wegwijzer", "brievenbus", "yara"].map(func(b: String) -> Array: return r._opschriften[b].standen), [["dof", "goud"], ["goud", "kaal", "goud", "goud"], ["dof", "dof", "goud", "goud"]], "Jaa is thuis: alleen op de brievenbus is hij goud")
	await _eind()
