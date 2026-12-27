# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind gaat midden in hoofdstukje 22 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was, en iemand zegt waar het verhaal was.

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.gegevens["hoofdstuk"] = 22                         # wat ervoor kwam is uit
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

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er het eerst gezegd wordt, waar het kind is, en wie er staat].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	gelijk([r._stap, zinnen[0] if not zinnen.is_empty() else "", r.reis.plek, r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"])], daarna, wat)

func _goud(bord: String) -> Array:
	var o: Opschrift = h.regie._opschriften[bord]
	return range(3).filter(func(i: int) -> bool: return o.is_wakker(i))

func test_bij_de_brug() -> void:
	_met_microfoon("goed")
	await _in(22)
	await _weg_bij("mand", "tik", ["mand", "groet:rana:anaa_hoenaa", "brug", ["rana"]])
	waar(not "broodmand" in Staat.tas, "de mand staat op de grond")
	await _weg_bij("chaa", "schrijf", ["chaa", "die_kop_ken_je", "brug", ["rana"]])
	gelijk(_goud("brug"), [1, 2], "Sien en Raa zijn wakker")
	await _weg_bij("bel", "tik", ["bel", "kijk_eens_naar_de_bel", "brug", ["rana"]])
	await _weg_bij("bel", "schrijf", ["djiem", "hij_heet_djiem", "brug", ["rana"]])
	waar(not Staat.is_thuis("djiem"), "Djiem is nog niet thuis")
	await _weg_bij("brug", "tik", ["brug", "nu_weet_je_wie_hier_slaapt", "brug", ["rana"]])
	waar(Staat.is_thuis("djiem"), "en nu wel")
	await _weg_bij("djisr", "schrijf", ["djisr", "fluister:djisr:brug", "brug", ["rana"]])
	await _eind()

func test_over_de_brug() -> void:
	_met_microfoon("goed")
	await _in(22, H22Stand.bij("over"))
	await _weg_bij("hoop", "roep", ["hoop", "rana_ik_sta_op_de_berg", "brug", ["rana"]])
	var r: Regie = h.regie
	waar(r.wereld.dier("speler").voet().y < 246.0, "jij staat nog aan de overkant van het water: %s" % r.wereld.dier("speler").voet())
	gelijk([r.wereld.ding("brug")["naam"], _goud("brug")], ["brug#neer", [0, 1, 2]], "de brug ligt")
	await _weg_bij("pad", "tik", ["pad", "dit_is_een_hoopje", "brug", ["rana"]])
	await _eind()

func test_op_de_berg() -> void:
	_met_microfoon("goed")
	await _in(22, H22Stand.bij("djaras"))
	await _weg_bij("djaras", "schrijf", ["djaras", "fluister:djaras:bel", "berg", ["rana"]])
	# midden in het bord: wat er staat, staat er nog
	var r: Regie = h.regie
	if await _wacht(func() -> bool:
			if r._wacht["soort"] == "schrijf" and r._wacht["wat"] == "djiem" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r._wacht["wat"] == "sien", "Djiem staat erop"):
		await _dicht_en_open()
		r = h.regie
		if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "schrijven"):
			gelijk([r._wacht["wat"], r.bord.stand()["standen"].slice(0, 2)], ["sien", ["goud", "goud"]], "Djiem en Raa staan er nog, en nu Sien")
	await _weg_bij("touw", "tik", ["touw", "trek_maar_aan_het_touw", "berg", ["rana"]])
	waar(h.regie.bel().hangt(), "de bel is los")
	await _weg_bij("mol", "tik", ["mol", "goudsmid_is_dit_mijn_winkel", "berg", ["goudsmid"]])
	await _weg_bij("spoor", "tik", ["spoor", "waarom_gaat_hij_steeds_weg", "berg", []])
	await _tot("klaar")
	await _eind()
