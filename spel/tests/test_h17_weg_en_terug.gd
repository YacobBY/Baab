# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind gaat midden in hoofdstukje 17 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was, en iemand zegt waar het verhaal was.

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.gegevens["hoofdstuk"] = 17                         # de vorige zijn uit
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

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er het eerst gezegd wordt, waar de beer is, en wat er op zijn bed staat].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	gelijk([r._stap, zinnen[0] if not zinnen.is_empty() else "", r.reis.dieren["beer"]["plaat"], r._opschriften["bed"].woord], daarna, wat)
	gelijk(r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"]), ["beer"], wat + ": de beer is er nog")

func test_tot_thaa() -> void:
	_met_microfoon("goed")
	await _in(17)
	await _weg_bij("begin", "roep", ["begin", "hier_zuchtte_iemand", "beer@kussen", "boem"])
	await _weg_bij("wek", "roep", ["wek", "roep_je_letters_wakker", "beer@kussen", "boem"])
	await _weg_bij("boem", "roep", ["boem", "nu_jij", "beer@kussen", "boem"])
	await _weg_bij("uilen", "tik", ["uilen", "boem_dat_zijn_uilen", "beer@kussen", "boem"])
	await _weg_bij("sjien", "schrijf", ["sjien", "schrijf_sjien_dan_stil", "beer@vloer", "boem"])
	await _weg_bij("ijsje", "tik", ["ijsje", "wat_doet_zijn_tong", "beer@vloer", "boem"])
	await _weg_bij("ijsje", "roep", ["ijsje", "wat_doet_zijn_tong", "beer@vloer", "boem"])
	await _weg_bij("ijsje", "schrijf", ["thaa", "met_drie_lichtjes_thaa", "beer@vloer", "boem"])
	waar(not Staat.is_thuis("thaa"), "Thaa is nog niet thuis")
	await _weg_bij("thaa", "schrijf", ["thaa", "met_drie_lichtjes_thaa", "beer@vloer", "boem"])
	await _weg_bij("thoem", "schrijf", ["thoem", "beer_ze_zitten_er_nog", "beer@vloer", "boem"])
	waar(Staat.is_thuis("thaa"), "en nu wel")
	waar(Beerhut.er_zijn_uilen(h.regie), "en de uilen zitten er weer")
	await _weg_bij("thoem", "roep", ["thoem", "nu_jij", "beer@vloer", "thoem"])
	await _eind()

func test_vanaf_de_knoflook() -> void:
	_met_microfoon("goed")
	await _in(17, {"af": ["begin", "wek", "boem", "uilen", "sjien", "lik", "ijsje", "thaa", "thoem_0"], "plek": "beerhut", "thuis": Staat.BEGIN[18]["thuis"], "dieren": {"beer": {"plek": "beerhut", "staplek": "beer", "plaat": "beer@vloer"}},
		"beelden": {"beerhut/bedbord": ["bedbord#licht"], "beerhut/deken": ["deken#plat"], "beerhut/uil_0": ["uil_0#kijkt"], "beerhut/uil_1": ["uil_1#kijkt"], "beerhut/uil_2": ["uil_2#kijkt"], "beerhut/ijsje": ["ijsje#gelikt"]}})
	await _weg_bij("knoflook", "tik", ["knoflook", "beer_dan_hoort_dat_erin", "beer@vloer", "thoem"])
	await _weg_bij("bed", "schrijf", ["bed", "stuk_na", "beer@overeind", "nawm"])
	gelijk(["knoflook", "knoflook_bed", "raampje"].map(func(d: String) -> String: return h.regie.wereld.ding(d)["naam"]), ["knoflook", "niets", "raampje#dicht"], "de streng hangt weer aan zijn spijker, en de uilen zijn weg")
	await _weg_bij("bed", "roep", ["slaap", "nu_jij", "beer@overeind", "nawm"])
	await _weg_bij("bakje", "tik", ["bakje", "wij_halen_een_nieuw_ijsje", "beer@bed", "nawm"])
	gelijk(h.regie.wereld.ding("ijsje")["naam"], "ijsje#leeg", "zijn bakje is leeg")
	await _tot("klaar")
	await _eind()
