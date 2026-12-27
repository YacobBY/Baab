# SPDX-License-Identifier: GPL-3.0-or-later
extends H33Echt
## Het kind gaat midden in hoofdstukje 33 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was, en iemand zegt waar het verhaal was.

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.gegevens["hoofdstuk"] = 33                         # verhaal 1 tot en met 6 zijn uit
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

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er het eerst gezegd wordt, welke letters goud zijn op de plank, hoe de wachter erbij staat, en Baba].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	var o: Opschrift = r._opschriften["plank"]
	var d := r.reis.dieren
	gelijk([r._stap, zinnen[0] if not zinnen.is_empty() else "", range(3).filter(func(i: int) -> bool: return o.is_wakker(i)), d["wachter"]["plaat"], d["baba"]["staplek"]], daarna, wat)

func test_tot_de_bril() -> void:
	_met_microfoon("goed")
	await _in(33)
	await _weg_bij("tok", "schrijf", ["tok", "trommel_jij", [], "wachter@mand", "baba"])
	await _weg_bij("raam", "tik", ["raam", "wat_is_dat_bij_het_raam", [], "wachter", "baba"])
	gelijk([h.regie.wereld.ding("trommel")["naam"], str(h.regie.wereld.ding("schaduw")["naam"]).get_slice("#", 0)], ["trommel#licht", "schaduw"], "de trommel is wakker, en de schaduw is er")
	await _weg_bij("dun", "roep", ["dun", "hij_zoemt_net_als_dhaal", [], "wachter", "baba"])
	await _weg_bij("thuis", "schrijf", ["thuis", "eerst_de_trommel_dan_de_stok", [], "wachter", "baba"])
	waar(not Staat.is_thuis("dhaa_dik"), "Zaa is nog niet thuis")
	await _weg_bij("doos", "schrijf", ["doos", "hint_kijk_naast_het_bed", [], "wachter", "baba"])
	waar(Staat.is_thuis("dhaa_dik"), "en nu wel")
	await _eind()

func test_vanaf_de_bril() -> void:
	_met_microfoon("goed")
	await _met(tot("bril"))
	await _weg_bij("ajn", "roep", ["ajn", "wachter_waar_is_mijn_snoepdoos", [], "wachter@bril", "baba"])
	await _weg_bij("op", "schrijf", ["op", "dit_is_jaa_lichtjes_slapen", [0, 1], "wachter@bril", "baba"])
	await _weg_bij("halwaa", "schrijf", ["halwaa", "weer_zo_eentje", [0, 1, 2], "wachter@bril", "baba_sta"])
	gelijk(["snoepdoos", "kussen", "brillendoos"].map(func(d: String) -> String: return h.regie.wereld.ding(d)["naam"]), ["snoepdoos", "kussen#kleed", "brillendoos#open"], "de snoepdoos staat op de plank")
	await _tot("klaar")
	await _eind()
