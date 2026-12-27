# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind gaat midden in hoofdstukje 18 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was, en iemand zegt waar het verhaal was.

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.gegevens["hoofdstuk"] = 18                         # wat ervoor kwam is uit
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

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er het eerst gezegd wordt, hoe de knikkerbaan en het grote ijs erbij staan, en of de beer er is].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	gelijk([r._stap, zinnen[0] if not zinnen.is_empty() else "", r.wereld.ding("knikkerbaan")["naam"], r.wereld.ding("grootijs")["naam"], r.wereld.dieren().keys().filter(func(w: String) -> bool: return w == "beer")], daarna, wat)

func test_tot_de_ijskar() -> void:
	_met_microfoon("goed")
	await _in(18)
	await _weg_bij("thaa", "schrijf", ["thaa", "wasbeer_schrijf_maar_op", "knikkerbaan", "niets", []])
	await _weg_bij("raa", "tik", ["raa", "wasbeer_knikkerbaan_is_stuk", "knikkerbaan", "niets", []])
	waar(not "ijsbakje" in Staat.tas, "het bakje is van de wasbeer")
	await _weg_bij("raa", "roep", ["raa", "wasbeer_knikkerbaan_is_stuk", "knikkerbaan", "niets", []])
	await _weg_bij("bij", "schrijf", ["zaaj", "met_een_lichtje_zaaj", "knikkerbaan", "niets", []])
	waar(not Staat.is_thuis("zaaj"), "Zaaj is nog niet thuis")
	await _weg_bij("kathier", "tik", ["kathier", "die_letters_ken_je_allemaal", "knikkerbaan#gat", "niets", []])
	waar(Staat.is_thuis("zaaj"), "en nu wel")
	await _eind()

func test_vanaf_de_ijskar() -> void:
	_met_microfoon("goed")
	await _in(18, H18Stand.bij("kabier"))
	await _weg_bij("kabier", "schrijf", ["kabier", "stuk_ka", "knikkerbaan#gat", "niets", []])
	await _weg_bij("kruk", "tik", ["kruk", "wasbeer_op_elke_kruk", "knikkerbaan#gat", "grootijs#staat", ["beer"]])
	await _weg_bij("doebb", "roep", ["doebb", "nu_jij", "knikkerbaan#gat", "grootijs#staat", ["beer"]])
	waar(h.regie._opschriften["kruk"].is_wakker(), "het bordje van de kruk is al goud")
	await _weg_bij("smaak", "tik", ["smaak", "banaan_of_amandel", "knikkerbaan#gat", "grootijs#gelikt2", ["beer"]])
	# midden in het kaartje: Miem staat er, en het gaat verder met Zaaj
	var r: Regie = h.regie
	if await _tot("smaak", "tik"):
		_tik_op("voor_banaan")
		if await _wacht(func() -> bool:
				if r._wacht["soort"] == "schrijf" and r._wacht["wat"] == "miem" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
				return r._wacht["wat"] == "zaaj", "Miem staat erop"):
			await _dicht_en_open()
			r = h.regie
			if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "schrijven"): gelijk([r._stap, r._wacht["wat"], r.bord.woord], ["kaartje", "zaaj", "mawz"], "Miem staat er nog, en nu Zaaj")
	await _tot("klaar")
	await _eind()
