# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind gaat midden in hoofdstukje 34 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was: de streep, de haakjes, Stip met haar bordje; en iemand zegt waar het verhaal was.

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
	Stipje.bordje_om = false
	await _s(1.0)
	zinnen.clear()
	h.speel(34)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt and h.regie._stap != "", "het spel gaat verder")

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er het eerst gezegd wordt, welk beeld het is, welke letters er hangen, en of Stip haar bordje om heeft].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	var hangt: Array = r._opschriften.keys()
	hangt.sort()
	var om := Stipje.bordje_om
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	gelijk([r._stap, zinnen[0] if not zinnen.is_empty() else "", Lampdeur.waar(r), hangt, om], daarna, wat)

func test_op_de_trap() -> void:
	_met_microfoon("goed")
	await _in(34)
	await _weg_bij("donker", "schrijf", ["donker", "zafir_geeft_licht", "trap", [], false])
	await _weg_bij("lijn", "schrijf", ["lijn", "wachter_er_loopt_iets_mee", "trap", ["lijn"], false])
	await _weg_bij("pijl", "roep", ["pijl", "nu_jij", "trap", ["lijn", "pijl"], false])
	await _eind()

func test_bij_de_deur() -> void:
	_met_microfoon("goed")
	await _in(34, H34Zwerver.gebleven("wie"))
	await _weg_bij("noeqta", "schrijf", ["noeqta", "fluister:noeqta:", "deur", ["haak_0", "haak_1", "lamp"], false])
	await _weg_bij("deur", "roep", ["deur", "dicht_er_mist_een_letter", "deur", ["haak_0", "haak_1", "lamp"], true])
	await _weg_bij("daad", "schrijf", ["daad", "dit_is_saad", "deur", ["haak_0", "haak_1", "lamp"], true])
	await _weg_bij("daad", "tik", ["daad", "dit_is_saad", "deur", ["haak_0", "haak_1", "lamp"], true])
	waar(not Staat.is_thuis("daad"), "Daad is nog niet thuis")
	await _tot("klaar")
	waar(Staat.is_thuis("daad"), "en nu wel")
	await _eind()
