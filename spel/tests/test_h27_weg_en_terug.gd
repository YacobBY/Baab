# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind gaat midden in hoofdstukje 27 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was, en iemand zegt waar het verhaal was.

func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.gegevens["hoofdstuk"] = 27
	Staat.bewaart = true
	Staat.bewaar()
	Staat.bewaart = false
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	Staat.gegevens["vlaggen"].merge({"kent_stip": true, "weet_van_stip": true}, true)
	await _s(1.0)
	zinnen.clear()
	h.speel(Staat.waar_verder())
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt and h.regie._stap != "", "het spel gaat verder")

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er het eerst gezegd wordt, waar Qamar staat, hoe de boot ligt].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	gelijk([r._stap, zinnen[0] if not zinnen.is_empty() else "", r.reis.dieren.get("ooievaar", {}).get("staplek", ""), r.wereld.ding("boot")["naam"]], daarna, wat)
	waar(r.wereld.dier("nabil") != null, wat + ": Nabil is er nog")

func test_tot_de_paal() -> void:
	_met_microfoon("goed")
	await _in(27)
	await _weg_bij("vogel", "tik", ["vogel", "een_ooievaar_gaat_het", "qamar", "boot#blok"])
	await _weg_bij("nek", "tik", ["nek", "kijk_eens_naar_haar_nek", "qamar", "boot#blok"])
	await _weg_bij("nek", "schrijf", ["qaaf", "hij_heet_qaaf", "qamar", "boot#blok"])
	waar(not Staat.is_thuis("qaaf"), "Qaaf is nog niet thuis")
	await _weg_bij("honing", "tik", ["honing", "honing_helpt", "qamar", "boot#blok"])
	waar(Staat.is_thuis("qaaf"), "en nu wel")
	await _weg_bij("honing", "schrijf", ["honing", "honing_helpt", "qamar", "boot#blok"])
	waar("honingpot" in Staat.tas, "en de honing zit weer in de tas")
	await _weg_bij("kaartje", "tik", ["kaartje", "qamar_er_mist_iets", "qamar_honing", "boot#blok"])
	await _eind()

func test_vanaf_de_paal() -> void:
	_met_microfoon("goed")
	await _in(27, H27Zwerver.gebleven("kaartje"))
	await _weg_bij("paal", "schrijf", ["paal", "nabil_daar_mag_je_zitten", "qamar_honing", "boot#blok"])
	await _weg_bij("druppels", "tik", ["druppels", "qamar_ik_heet_qamar", "qamar_paal", "boot#blok"])
	await _weg_bij("boot", "tik", ["boot", "nabil_nergens_een_boot", "qamar_paal", "boot#blok"])
	await _weg_bij("mand", "schrijf", ["mand", "hint_kijk_bij_de_mand", "qamar_paal", "boot#water_licht"])
	waar(h.regie.wereld.dier("hond") != null, "het hondje is er nog")
	await _weg_bij("kist", "tik", ["kist", "nabil_iemand_moet_trekken", "qamar_vooraan", "boot#water_licht"])
	gelijk(h.regie.wereld.ding("mand")["naam"], "mand#licht", "en op de mand staat wat het kind schreef")
	await _tot("klaar")
	await _eind()
