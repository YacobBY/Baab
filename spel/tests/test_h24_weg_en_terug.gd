# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind gaat midden in hoofdstukje 24 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was, en iemand zegt waar het verhaal was.

const NABIL_IN := {"plek": "bakkerij", "staplek": "nabil_kist", "plaat": "nabil@broodkist"}

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.gegevens["hoofdstuk"] = 24                         # verhaal 1 tot en met 4 zijn uit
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

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er het eerst gezegd wordt, hoe de kist erbij staat, en welke letters goud zijn op het halve bord].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	gelijk([r._stap, zinnen[0] if not zinnen.is_empty() else "", str(r.wereld.ding("kist")["naam"]), _goud("kist")], daarna, wat)
	waar(r.wereld.dieren().has("bakker"), wat + ": de bakker is er nog")

func _goud(bord: String) -> Array:
	var o: Variant = h.regie._opschriften.get(bord)
	return range(o.letters.size()).filter(func(i: int) -> bool: return o.is_wakker(i)) if is_instance_valid(o) else []

func test_tot_het_halve_bord() -> void:
	_met_microfoon("goed")
	await _in(24)
	await _weg_bij("dhaal", "schrijf", ["dhaal", "bakker_er_mist_nog_een_brood", "kist#dicht", [1]])
	await _weg_bij("dhaal", "roep", ["lekker", "ladhiedh_dat_is_lekker", "kist#dicht", [1]])
	waar(Staat.gegevens["broden"].size() == 1, "Dhaal staat er, een keer: %s" % [Staat.gegevens["broden"]])
	await _weg_bij("strooien", "tik", ["strooien", "bakker_strooi_jij_de_lichtjes", "kist#dicht", [1]])
	await _weg_bij("kist", "tik", ["kist", "wie_blaast_daar", "kist#dicht", [1]])
	await _weg_bij("slurf", "tik", ["slurf", "kijk_goed_naar_zijn_slurf", "kist#open", [1]])
	await _weg_bij("faa", "schrijf", ["faa", "kijk_goed_naar_zijn_slurf", "kist#open", [1]])
	await _weg_bij("fie", "schrijf", ["fie", "fluister:fie:kistbord", "kist#open", [1]])
	await _eind()

func test_vanaf_de_olifant() -> void:
	_met_microfoon("goed")
	await _in(24, {"af": ["begin", "dhaal", "lekker", "strooien", "fff", "kist", "pet", "slurf", "faa", "bord", "fie"], "plek": "bakkerij", "thuis": Staat.BEGIN[25]["thuis"], "dicht": {"bakker": []}, "beelden": {"bakkerij/kist": ["kist#open", false], "bakkerij/bakplaat": ["bakplaat#0", false]},
		"dieren": {"bakker": {"plek": "bakkerij", "staplek": "bakker"}, "nabil": NABIL_IN}})
	await _weg_bij("fiel", "schrijf", ["fiel", "dit_bord_is_nog_niet_af", "kist#open", [0, 1]])
	await _weg_bij("moe", "roep", ["moe", "wie_is_dat_roep_hem", "kist#toe", [0, 1, 2]])
	await _weg_bij("slaapt", "schrijf", ["slaapt", "nu_slaapt_hij", "kist#toe", [0, 1, 2]])
	waar(is_instance_valid(h.regie.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is LetterFiguur and n.letter == "marboeta").pop_back()), "Taa ligt nog op tafel te slapen")
	await _weg_bij("vlag", "tik", ["vlag", "bakker_alleen_mijn_brood", "kist#toe", [0, 1, 2]])
	await _weg_bij("naam", "tik", ["naam", "bakker_chaira_zo_heet_ik", "kist#toe", [0, 1, 2]])
	await _weg_bij("avond", "tik", ["avond", "bakker_vanavond_op_de_kade", "kist#toe", [0, 1, 2]])
	gelijk(h.regie.reis.dieren["bakker"]["plaat"], "bakker@vlag", "het vlaggetje zit nog in haar muts")
	await _tot("klaar")
	await _eind()
