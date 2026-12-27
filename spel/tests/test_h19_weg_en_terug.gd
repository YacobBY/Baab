# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind gaat midden in hoofdstukje 19 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was, en iemand zegt waar het verhaal was.

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.gegevens["hoofdstuk"] = 19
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

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er het eerst gezegd wordt, hoe de hut erbij staat, en wie er zijn].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	gelijk([r._stap, zinnen[0] if not zinnen.is_empty() else "", str(r.wereld.ding("hut")["naam"]).rstrip("0123456789"), r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"])], daarna, wat)
	gelijk(is_instance_valid(h.regie.wereld), true, wat)

func test_tot_en_met_haa() -> void:
	_met_microfoon("goed")
	await _in(19)
	await _weg_bij("boten", "roep", ["boten", "letters_van_vandaag", "hut#", []])
	await _weg_bij("mand", "tik", ["mand", "de_was", "hut#", []])
	await _weg_bij("kleren", "schrijf", ["kleren", "fluister:thiejaab:wasbord", "hut#", []])
	await _weg_bij("hut", "tik", ["hut", "wie_puft_daar", "hut#puf", []])
	await _weg_bij("hut", "schrijf", ["haa", "hij_heet_haa", "hut#", []])
	waar(not Staat.is_thuis("haa"), "Haa is nog niet thuis")
	await _weg_bij("hier", "schrijf", ["hier", "een_hand_dan_twee_rondjes", "hut#", []])
	waar(Staat.is_thuis("haa"), "en nu wel")
	await _weg_bij("rana", "tik", ["rana", "hint_bij_de_handdoeken", "hut#ogen", []])
	await _eind()

func test_vanaf_de_hokjes() -> void:
	_met_microfoon("goed")
	await _in(19, H19Stand.na("rana"))
	await _weg_bij("vraag", "tik", ["vraag", "dat_vroeg_baba_ook_al", "hut#om", []])
	await _weg_bij("eerste", "schrijf", ["eerste", "waaw_of_jaa", "hut#om", []])
	await _weg_bij("eerste", "roep", ["eerste", "nu_jij", "hut#om", []])
	await _weg_bij("tweede", "schrijf", ["tweede", "daar_wacht_er_nog_een", "hut#om", ["baba"]])
	await _weg_bij("om", "tik", ["om", "rana_dan_moet_het_er_staan", "hut#om", ["baba", "rana"]])
	await _weg_bij("kater", "schrijf", ["kater", "naam_haa", "hut#om", ["baba", "rana"]])
	await _weg_bij("spetter", "tik", ["spetter", "baba_een_teen", "hut#om", ["baba", "rana"]])
	await _weg_bij("toren", "tik", ["toren", "daar_kijkt_iemand_naar_zee", "hut#om", ["baba", "rana"]])
	gelijk(h.regie.wereld.dier("baba").plaat, "baba@nat", "Baba is nog nat")
	waar(Avondzon._hier(h.regie.wereld) != null, "en de zon staat laag")
	await _tot("klaar")
	await _eind()
