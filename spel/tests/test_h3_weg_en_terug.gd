# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind gaat midden in hoofdstukje 3 weg, en het spel gaat dicht. Later komt het terug op de goede plek, met alles zoals het was, en iemand zegt waar het verhaal was.

const VIER := ["baa", "alif", "noen", "raa"]

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.bewaart = true
	Staat.bewaar()
	Staat.bewaart = false
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	Staat.gegevens["vlaggen"] = {"kent_stip": true, "weet_van_stip": true}
	await _s(1.0)
	zinnen.clear()
	h.speel(Staat.waar_verder())
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt and h.regie._stap != "", "het spel gaat verder")

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, waar, wat er in de tas zit, en wat er het eerst gezegd wordt].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	gelijk([r._stap, r.reis.plek, Staat.tas, zinnen[0] if not zinnen.is_empty() else ""], daarna, wat)
	for id: String in ["speler", "maatje"]: waar(r.wereld.dier(id) != null, "%s: %s is er" % [wat, id])

func test_tot_het_bord() -> void:
	await _in(3)
	await _weg_bij("wand", "schrijf", ["wand", "werkplaats", ["thee", "kwast"], "baba_honderd_borden"])
	gelijk(h.regie.wereld.dier("baba").houding, "staartwijs", "Baba wijst weer")
	await _weg_bij("leuning", "tik", ["leuning", "werkplaats", ["thee", "kwast"], "hint_achterin"])
	waar(h.regie.wereld.dier("rana").hoogte > 0.0 and h.regie.wereld.ding("verfkast")["naam"] == "verfkast#leeg", "Rana zit boven, en de kast is leeg")
	await _weg_bij("raa_gieten", "schrijf", ["leuning", "werkplaats", ["thee", "kwast"], "hint_achterin"])
	waar(not Staat.is_thuis("raa"), "Raa is nog niet thuis: het stuk begint opnieuw")
	await _weg_bij("raa", "", ["raa", "werkplaats", ["thee", "kwast"], "roep_zijn_naam"])
	waar(Staat.is_thuis("raa"), "nu wel")
	await _weg_bij("fluistert", "tik", ["fluistert", "werkplaats", ["thee", "kwast"], "het_fluistert"])
	await _eind()

## Midden in het bord: wat het kind schreef staat er nog, en het gaat verder met de volgende letter. Zijn ze er alle drie, dan gaat het lezen.
func test_midden_in_het_bord() -> void:
	await _in(3, {"af": ["binnen", "wand", "rana", "leuning", "raa", "ding", "fluistert"], "plek": "werkplaats", "thuis": VIER, "dieren": {"baba": {"plek": "werkplaats", "staplek": "baba"}}})
	var r: Regie = h.regie
	if await _tot("fornuis", "schrijf") and await _wacht(func() -> bool:
			if r._wacht["soort"] == "schrijf" and r._wacht["wat"] == "noen" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r._wacht["wat"] == "alif", "Noen staat erop"):
		await _dicht_en_open()
		r = h.regie
		if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "schrijven"):
			gelijk([r._wacht["wat"], r.bord.stand()["standen"][0], zinnen[0]], ["alif", "goud", "bord_van_dit_ding"], "Noen staat er nog, en nu Alif")
		if await _tot("fornuis_lezen"):
			await _dicht_en_open()
			r = h.regie
			if await _wacht(func() -> bool: return r._stap == "fornuis_lezen", "lezen"):
				gelijk(r.bord.stand()["standen"], ["goud", "goud", "goud"], "alle drie de letters staan er nog, en het kind mag meteen lezen")
				gelijk(r.bord._thee.keys(), [1, 2], "met een glas thee voor Alif en Raa")
				waar(r.vlak == null, "en zonder tekenvlak")
	await _eind()

func test_bij_het_halen() -> void:
	await _in(3, {"af": ["binnen", "wand", "rana", "leuning", "raa", "ding", "fluistert", "fornuis"], "plek": "werkplaats", "thuis": VIER, "dieren": {"baba": {"plek": "werkplaats", "staplek": "baba"}, "rana": {"plek": "werkplaats", "staplek": "rana_trap"}, "nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "nabil@kruk"}}})
	gelijk(h.regie.wereld.ding("fornuisbord")["naam"], "fornuisbord#licht", "na het bord van het fornuis: dat geeft licht")
	await _weg_bij("lijstje", "", ["lijstje", "werkplaats", ["thee", "kwast"], "baba_nu_nog_lucifers"])
	await _weg_bij("ketel", "tik", ["ketel", "werkplaats", ["thee", "kwast"], "hint_bij_het_fornuis"])
	await _weg_bij("water", "tik", ["water", "werkplaats", ["thee", "kwast", "ketel"], "hint_op_het_plein"])
	waar(not h.regie.wereld.ding("ketel")["s"].visible, "de ketel staat niet meer op het fornuis")
	await _weg_bij("lucifers", "zelf", ["lucifers", "kade", ["thee", "kwast", "ketel_vol"], "groet:nabil:marhaban"])
	gelijk(h.regie.bootjes.map(func(b: Bootje) -> Array: return [b.letter, b.lading, b.doek]), [["noen", "lucifers", false], ["raa", "laarzen", false]], "de bootjes wachten weer op zee")
	await _weg_bij("laarzen", "", ["laarzen", "kade", ["thee", "kwast", "ketel_vol", "lucifers"], "daar_wacht_er_nog_een"])
	gelijk(h.regie.bootjes.map(func(b: Bootje) -> String: return b.lading), ["leeg", "laarzen"], "de lucifers zijn al van boord")
	await _weg_bij("thee", "tik", ["thee", "kade", ["thee", "kwast", "ketel_vol", "lucifers"], "hint_in_de_werkplaats"])
	await _weg_bij("dak", "", ["dak", "werkplaats", ["kwast"], "groet:rana:hajjaa"])
	gelijk([h.regie.wereld.ding("fornuis")["naam"].begins_with("fornuis#aan"), h.regie.wereld.ding("ketel")["s"].visible], [true, true], "het vuur brandt nog, met de ketel erop")
	await _tot("klaar")
	await _eind()
