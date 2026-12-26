# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind gaat midden in hoofdstukje 11 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was, en iemand zegt waar het verhaal was.

const TAS := ["kwast", "briefje", "boekje"]

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.gegevens["hoofdstuk"] = 11                         # verhaal 1 en 2 zijn uit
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

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er in de tas zit, wat er het eerst gezegd wordt, en wie er staan].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	gelijk([r._stap, Staat.tas, zinnen[0] if not zinnen.is_empty() else "", r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"])], daarna, wat)
	if stap != "open": gelijk(r.wereld.ding("luikje")["naam"], "luikje#dicht", wat + ": het luikje is dicht")

func _goud() -> Array:
	var o: Opschrift = h.regie._opschriften["boekdeur"]
	return range(4).filter(func(i: int) -> bool: return o.is_wakker(i))

func test_tot_de_kar() -> void:
	_met_microfoon("goed")
	await _in(11)
	await _weg_bij("boekje", "tik", ["boekje", TAS.slice(0, 2), "vandaag_zoeken_we_het_boek", ["baba"]])
	await _weg_bij("baba_klopt", "tik", ["baba_klopt", TAS, "baba_klop_jij_maar", ["baba"]])
	await _weg_bij("klop", "tik", ["klop", TAS, "klop_nog_eens", ["baba"]])
	await _weg_bij("klop", "roep", ["klop", TAS, "klop_nog_eens", ["baba"]])
	await _weg_bij("kar", "tik", ["kar", TAS, "die_kar_krult", []])
	gelijk(_goud(), [2, 3], "Alif en Baa zijn wakker op de deur")
	await _weg_bij("kar", "schrijf", ["kar", TAS, "die_kar_krult", []])
	waar(not Staat.is_thuis("kaaf"), "Kaaf is nog niet thuis: het stuk begint opnieuw")
	waar(str(h.regie.wereld.ding("kar")["naam"]).begins_with("kar#krult") or h.regie.wereld.ding("kar")["naam"] == "kar#beweeg0", "en het doek ligt weer over de kar: %s" % h.regie.wereld.ding("kar")["naam"])
	await _eind()

func test_vanaf_je_boekje() -> void:
	_met_microfoon("goed")
	await _in(11, {"af": ["boekje", "baba_klopt", "klop", "wakker", "timmeren", "kar"], "plek": "grotetrap", "tas": TAS, "thuis": Staat.BEGIN[12]["thuis"], "dieren": {"rana": {"plek": "grotetrap", "staplek": "rana"}}, "beelden": {"grotetrap/kar": ["kar#leeg"]}, "dicht": {"leeszaal": [], "markt": ["straks_eerst_het_boek"]}})
	h.regie.roep.onthoud("baa")
	h.regie.roep.onthoud("alif")
	await _weg_bij("in_je_boekje", "schrijf", ["in_je_boekje", TAS, "nu_in_je_boekje", ["rana"]])
	await _weg_bij("deur", "tik", ["deur", TAS, "nu_de_deur", ["rana"]])
	# midden in het bord: wat er staat, staat er nog, en het gaat verder met de volgende letter
	var r: Regie = h.regie
	if await _wacht(func() -> bool:
			if r._wacht["soort"] == "tik": r.wachten.getikt("tik", "boekdeur")
			if r._wacht["soort"] == "schrijf" and r._wacht["wat"] == "kaaf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r._wacht["wat"] == "taa", "Kaaf staat erop"):
		await _dicht_en_open()
		r = h.regie
		if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "schrijven"):
			gelijk([r._stap, r._wacht["wat"], r.bord.stand()["standen"][0], zinnen[0]], ["bord", "taa", "goud", "fluister:kitaab:boekdeur"], "Kaaf staat er nog, en nu Taa")
			waar(not "kaaf_laat_zijn_krul_thuis" in zinnen, "Kaaf doet het niet nog eens voor")
	await _weg_bij("open", "tik", ["open", TAS, "daar_is_die_muis_weer", ["rana", "leeuw"]])
	gelijk([h.regie.wereld.ding("boekdeurbord")["naam"], _goud()], ["boekdeurbord#licht", [0, 1, 2, 3]], "het bord geeft licht, en alles is wakker")
	await _tot("klaar")
	await _eind()
