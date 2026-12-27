# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind gaat midden in hoofdstukje 16 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was, en iemand zegt waar het verhaal was.

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.gegevens["hoofdstuk"] = 16                         # verhaal 1, 2 en 3 zijn uit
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

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er het eerst gezegd wordt, hoe de pan erbij staat, en wat er goud is op het bord van de poort].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	gelijk([r._stap, zinnen[0] if not zinnen.is_empty() else "", str(r.wereld.ding("steelpan")["naam"]).rstrip("0123456789"), _goud("poort")], daarna, wat)
	gelijk(r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"]), ["baba", "nabil"], wat + ": Baba en Nabil zijn er nog")
	gelijk(r.wereld.dier("baba").houding, "zit", wat + ": en Baba zit")

func _goud(bord: String) -> Array:
	var o: Opschrift = h.regie._opschriften[bord]
	return range(3).filter(func(i: int) -> bool: return o.is_wakker(i))

func test_tot_de_thee() -> void:
	_met_microfoon("goed")
	await _in(16)
	await _weg_bij("pan", "tik", ["pan", "hoor_je_die_pan", "steelpan#leeg", []])
	await _weg_bij("pan", "roep", ["pan", "hoor_je_die_pan", "steelpan#leeg", []])
	await _weg_bij("moenier", "roep", ["moenier", "wie_hoort_bij_moenier", "steelpan#leeg", [2]])
	await _weg_bij("druppels", "tik", ["druppels", "baba_schep_jij_water", "steelpan#leeg", [1, 2]])
	await _weg_bij("druppels", "roep", ["druppels", "baba_schep_jij_water", "steelpan#leeg", [1, 2]])
	await _weg_bij("druppels", "schrijf", ["sjien", "met_drie_lichtjes_sjien", "steelpan#leeg", [1, 2]])
	waar(not Staat.is_thuis("sjien"), "Sjien is nog niet thuis")
	await _weg_bij("sjien", "schrijf", ["sjien", "met_drie_lichtjes_sjien", "steelpan#leeg", [1, 2]])
	await _weg_bij("pot", "tik", ["pot", "tik_op_de_pot", "steelpan#kookt", [1, 2]])
	waar(Staat.is_thuis("sjien"), "en nu wel")
	await _eind()

func test_vanaf_de_thee() -> void:
	_met_microfoon("goed")
	await _in(16, {"af": ["begin", "pan", "moenier", "schep", "druppels", "sjien", "water"], "plek": "strandpoort", "thuis": Staat.BEGIN[17]["thuis"], "dicht": {"strand": []}, "beelden": {"strandpoort/steelpan": ["steelpan#kookt", true], "strandpoort/moenier": ["moenier#0"]},
		"dieren": {"baba": {"plek": "strandpoort", "staplek": "baba", "houding": "zit"}, "nabil": {"plek": "strandpoort", "staplek": "nabil"}}})
	# midden in het bord: wat er staat, staat er nog, en het gaat verder met de volgende letter
	var r: Regie = h.regie
	if await _tot("pot", "tik"):
		_tik_op("theepot")
		if await _wacht(func() -> bool:
				if r._wacht["soort"] == "schrijf" and r._wacht["wat"] == "sjien" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
				return r._wacht["wat"] == "jaa", "Sjien staat erop, en Alif sprong erbij"):
			await _dicht_en_open()
			r = h.regie
			if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "schrijven"):
				gelijk([r._stap, r._wacht["wat"], r.bord.stand()["standen"].slice(0, 2), zinnen[0]], ["thee", "jaa", ["goud", "goud"], "fluister:sjaaj:theepot"], "Sjien en Alif staan er nog, en nu Jaa")
	await _weg_bij("schenk", "tik", ["schenk", "groet:baba:jaa_salaam", "steelpan#kookt", [1, 2]])
	gelijk(_goud("theepot"), [0, 1, 2], "de theepot is wakker")
	await _weg_bij("poort", "tik", ["poort", "dan_zetten_wij_het_erop", "steelpan#kookt", [1, 2]])
	gelijk(h.regie.reis.dieren["nabil"]["staplek"], "nabil_poort", "Nabil staat nog met zijn neus tegen de poort")
	await _weg_bij("zon", "schrijf", ["zon", "fluister:sjams:strandpoort", "steelpan#kookt", [1, 2]])
	await _weg_bij("hoed", "tik", ["hoed", "nabil_dan_wil_ik_een_hoed", "steelpan#kookt", [0, 1, 2]])
	gelijk([h.regie.wereld.ding("strandpoort")["naam"], h.regie.wereld.ding("poortbord")["naam"], h.regie.wereld.ding("strandparasol_1")["naam"]], ["strandpoort#open", "poortbord#licht", "strandparasol_1#open"], "de poort is open, haar bord geeft licht, en de parasols staan open")
	await _tot("klaar")
	await _eind()
