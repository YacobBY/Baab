# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Echt
## Het kind gaat weg terwijl er van alles beweegt, en komt terug. Het stuk waar het mee bezig was begint opnieuw, alles van daarvoor staat er nog, en het verhaal gaat gewoon verder.

func test_terwijl_de_slurf_er_is() -> void:
	await _weg_bij("nog_een_bootje", func(r: Regie) -> bool: return _hangt(r, func(k: Node) -> bool: return k is Kijkgat.Stuk and k.naam == "nabil/slurf_kussens"), "de slurf van Nabil", "van_wie",
		func(r: Regie) -> void:
			gelijk([r.wereld.ding("hut")["naam"], r.reis.haven.binnen.keys()], ["hut#vast", ["dak/baa"]], "de hut staat, en Baa is binnen; Noen nog niet")
			waar(r.wereld.dier("rana") != null, "Rana staat er weer"))

func test_terwijl_rana_duikt() -> void:
	await _weg_bij("nog_een_bootje", func(r: Regie) -> bool: return r.wereld.dier("rana") != null and not r.wereld.dier("rana")._zat.is_empty(), "Rana in de lucht", "van_wie")

func test_met_de_toeter() -> void:
	await _weg_bij("toeter", func(r: Regie) -> bool: return r._wacht["soort"] == "schrijf", "het streepje op de toeter", "toeter_lang",
		func(r: Regie) -> void: gelijk([r.bordwerk()._toeter, r.leg_anders.is_valid()], [null, false], "de toeter is weg, tot het kind er weer op tikt"))

## Halverwege het bord van de hut: wat er al op staat staat er nog.
func test_halverwege_het_bord() -> void:
	await _weg_bij("hutbord", func(r: Regie) -> bool: return r.is_af("hutbord_0") and r._wacht == {"soort": "schrijf", "wat": "noen"}, "Raa staat erop", "geheim",
		func(r: Regie) -> void: gelijk([r.is_af("hutbord_0"), r.is_af("hutbord_1"), r.is_af("hutbord")], [true, false, false], "Raa is bewaard"))
	gelijk(Staat.gegevens["geschreven"].get("raa", {}).get("pijlen", 0), 1, "en die schreef het kind niet nog eens")

## Het hele bord is geschreven, en dan gaat het kind weg, nog voor het lezen. Terug staat het woord er, met alle glazen thee. Er hoeft niets meer geschreven: Stip vraagt om te lezen.
## Eerst ging het oor open met een lege ballon, en vroeg niemand iets.
func test_na_het_hele_bord() -> void:
	_met_microfoon("goed")
	var g := Hoofdstuk4Proef.tot("hutbord")
	for i in 3: g["af"].append("hutbord_%d" % i)
	g["tot"] = "hutbord_2"
	await _in(4, g)
	var r: Regie = h.regie
	if await _tot("hutbord", "tik"):
		zinnen.clear()
		var schreef := [false]
		var ballon := [""]
		await _tot("geheim", "", func(_r: Regie) -> void:
			schreef[0] = schreef[0] or r._wacht["soort"] == "schrijf"
			if r._wacht == {"soort": "roep", "wat": "ranaa"} and ballon[0] == "": ballon[0] = r.paneel.tekst())
		waar(not schreef[0], "het hoeft niets nog eens te schrijven")
		gelijk(ballon[0], Zinnen.tekst("die_ken_je_allemaal"), "en Stip vraagt om te lezen")
		waar(r.is_af("hutbord"), "het bord hangt er")
	await _eind()

func test_terwijl_de_letters_wakker_worden() -> void:
	await _weg_bij("wekken", func(r: Regie) -> bool: return r._opschriften["roepbord"].is_wakker(0), "Baa is wakker", "roepbord",
		func(r: Regie) -> void: gelijk(r._opschriften["roepbord"].standen, ["goud", "dof", "goud", "dof"], "Baa is dat nog"))
