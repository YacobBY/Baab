# SPDX-License-Identifier: GPL-3.0-or-later
extends H32Echt
## Het kind gaat midden in hoofdstukje 32 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was, en iemand zegt waar het verhaal was.

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.gegevens["hoofdstuk"] = 32                         # alles hiervoor is uit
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

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er het eerst gezegd wordt, hoe het raam erbij staat, en in welk pak Baba is].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	gelijk([r._stap, zinnen[0] if not zinnen.is_empty() else "", r.wereld.ding("raamlijst")["naam"], r.reis.dieren.get("baba", {}).get("plaat", "baba")], daarna, wat)

func test_tot_de_druppels() -> void:
	_met_microfoon("goed")
	await _in(32)
	await _weg_bij("spoor", "tik", ["spoor", "sabir_hoe_kom_jij_hier", "raamlijst#openspoor", "baba@dun"])
	await _weg_bij("tik", "roep", ["tik", "tik_dat_is_taa", "raamlijst#openspoor", "baba@dun"])
	await _weg_bij("trommel", "tik", ["trommel", "wie_doet_daar_tok", "raamlijst#openspoor", "baba@dun"])
	await _weg_bij("dik", "schrijf", ["dik", "eerst_de_trommel_dan_de_stok", "raamlijst#openspoor", "baba@dun"])
	waar(not Staat.is_thuis("taa_dik"), "de dikke Taa is nog niet thuis")
	await _eind()

func test_vanaf_de_regen() -> void:
	_met_microfoon("goed")
	await _in(32, H32Stand.bij("matar"))
	await _weg_bij("matar", "schrijf", ["matar", "hint_waar_de_regen_is", "raamlijst#openspoor", "baba@dun"])
	await _weg_bij("luikje", "tik", ["luikje", "baba_daar_wil_ik_in", "raamlijst#dicht", "baba@dun"])
	# midden in het bord: wat er staat, staat er nog, en het gaat verder met de volgende letter
	var r: Regie = h.regie
	if await _tot("qitt", "schrijf"):
		if await _wacht(func() -> bool:
				if r._wacht["soort"] == "schrijf" and r._wacht["wat"] == "qaaf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
				return r._wacht["wat"] == "taa_dik", "Qaaf staat erop"):
			await _dicht_en_open()
			r = h.regie
			if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "schrijven"): gelijk([r._stap, r._wacht["wat"], r.bord.stand()["standen"][0]], ["qitt", "taa_dik", "goud"], "Qaaf staat er nog, en nu de dikke Taa")
	await _tot("droog", "tik")
	await _s(0.4)
	await _dicht_en_open()
	gelijk(h.regie.reis.dieren["baba"]["plaat"], "baba@dun", "ging het kind weg terwijl hij in het luikje zat, dan staat hij er weer voor")
	await _tot("klaar")
	await _eind()
