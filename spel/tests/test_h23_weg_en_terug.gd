# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind gaat midden in hoofdstukje 23 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was, en iemand zegt waar het verhaal was.

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.gegevens["hoofdstuk"] = 23                         # alles ervoor is uit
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

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, en wat er het eerst gezegd wordt].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	gelijk([r._stap, zinnen[0] if not zinnen.is_empty() else ""], daarna, wat)

func _dingen(namen: Array) -> Array: return namen.map(func(d: String) -> String: return h.regie.wereld.ding(d)["naam"])

func test_tot_het_bord() -> void:
	_met_microfoon("goed")
	await _in(23)
	await _weg_bij("winkel", "tik", ["winkel", "hallo_is_er_iemand"])
	await _weg_bij("spons", "roep", ["spons", "een_bootje_is_dichtbij"])
	await _weg_bij("trapje", "schrijf", ["trapje", "de_andere_is_ver"])
	gelijk([Staat.tas.has("spons"), h.regie.bootjes.filter(func(b: Variant) -> bool: return is_instance_valid(b)).size()], [true, 1], "de spons is van jou, en alleen Djiem wacht nog")
	await _weg_bij("dana", "tik", ["dana", "dana_heeft_zij_hem"])
	gelijk(_dingen(["trapje", "lepel", "bal"]), ["trapje", "lepel#ligt", "bal#weg"], "het laddertje staat er, de lepel ligt er nog, en de bal is weg")
	await _weg_bij("dana", "schrijf", ["dhaal", "met_een_lichtje_dhaal"])
	waar(not Staat.is_thuis("dhaal"), "Dhaal is nog niet thuis")
	await _weg_bij("bord", "roep", ["bord", "nu_is_het_bord_wakker"])
	gelijk([Staat.is_thuis("dhaal"), _dingen(["bal", "losstreepje"])], [true, ["bal", "losstreepje"]], "en nu wel; de bal ligt op tafel, en het streepje hangt er nog")
	await _eind()

func test_vanaf_het_streepje() -> void:
	_met_microfoon("goed")
	await _in(23, {"af": ["begin", "winkel", "spons", "trapje", "plons", "dana", "dhaal", "bord"], "plek": "goudsmid", "tas": Staat.BEGIN[23]["tas"] + ["spons"], "thuis": Staat.BEGIN[24]["thuis"], "beelden": {"goudsmid/trapje": ["trapje"], "goudsmid/dana": ["dana#weg"]}})
	await _weg_bij("streepje", "roep", ["streepje", "fluister:dhahab:goudbord"])
	await _weg_bij("kaartje", "tik", ["kaartje", "goudsmid_aan_alles_een_kaartje"])
	gelijk([_dingen(["losstreepje", "goudbord", "gat"]), h.regie.wereld.dier("goudsmid") != null], [["niets", "goudbord#licht", "gat#open"], true], "het streepje blijft weg, en de goudsmid staat er")
	await _weg_bij("kaartje", "schrijf", ["kaartje", "goudsmid_aan_alles_een_kaartje"])
	await _weg_bij("goud", "roep", ["goud", "maar_wat_is_dit_dan"])
	await _weg_bij("bril", "tik", ["bril", "mag_jouw_bril_schoon"])
	await _weg_bij("wat", "roep", ["wat", "dat_past_schuif_maar"])
	await _weg_bij("potje", "tik", ["potje", "goudsmid_bewaar_het"])
	gelijk([_dingen(["watbord", "gat", "potje"]), "goudverf" in Staat.tas], [["watbord#licht", "gat#kleed", "potje"], false], "het bord hangt er, het gat is dicht, en het potje staat klaar")
	await _tot("klaar")
	gelijk(Staat.tas, Staat.BEGIN[24]["tas"], "met het potje in de tas")
	await _eind()
