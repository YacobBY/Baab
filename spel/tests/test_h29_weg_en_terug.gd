# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind gaat midden in hoofdstukje 29 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was: de wolken, de rots, de vlag en Qamar; en iemand zegt waar het verhaal was.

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
	await _s(1.0)
	zinnen.clear()
	h.speel(29)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt and h.regie._stap != "", "het spel gaat verder")

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er het eerst gezegd wordt, hoe dicht de wolken zijn, hoe de rots en de vlag erbij staan, en waar Qamar is].
func _weg_bij(stap: String, soort: String, daarna: Array) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	var dicht: float = Zee.mist(r).hoe_dicht("ver")          # meteen: het eerste stuk verandert het zo weer
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	gelijk([r._stap, zinnen[0] if not zinnen.is_empty() else "", dicht, str(r.wereld.ding("rots")["naam"]), str(r.wereld.ding("vlag")["naam"]).rstrip("0123456789"), r.reis.dieren["ooievaar"]["staplek"]], daarna, wat)
	for id: String in ["speler", "maatje"]: gelijk(r.wereld.dier(id).houding, "zit", "%s: %s zit in de boot" % [wat, id])

func test_in_de_wolken() -> void:
	_met_microfoon("goed")
	await _in(29)
	await _weg_bij("grijs", "roep", ["grijs", "alles_is_grijs", 1.0, "niets", "vlag#slap", "qamar_rand"])
	await _weg_bij("varen", "tik", ["varen", "vaar_er_maar_naartoe", 1.0, "niets", "vlag#slap", "qamar_rand"])
	await _weg_bij("oog", "schrijf", ["oog", "waar_is_onze_walvis", 0.92, "rots", "vlag#slap", "qamar_rand"])
	await _weg_bij("gorgel", "tik", ["gorgel", "hij_gorgelt", 0.92, "rots", "vlag#slap", "qamar_rand"])
	await _weg_bij("gorgel", "schrijf", ["ghajn", "een_lichtje_erboven_ghajn", 0.92, "rots", "vlag#slap", "qamar_rand"])
	waar(not Staat.is_thuis("ghajn"), "Ghajn is nog niet thuis")
	await _weg_bij("wolk", "schrijf", ["wolk", "fluister:ghajm:rotsbord", 0.92, "rots", "vlag#slap", "qamar_rand"])
	waar(Staat.is_thuis("ghajn"), "en nu wel")
	await _eind()

func test_bij_de_rots() -> void:
	_met_microfoon("goed")
	await _in(29, H29Zwerver.gebleven("wolk"))
	await _weg_bij("schaap", "schrijf", ["schaap", "zei_die_wolk_iets", 0.92, "rots", "vlag#slap", "qamar_rand"])
	await _weg_bij("meeuw", "tik", ["meeuw", "daar_mist_nog_iets_de_meeuw", 0.0, "rots", "vlag#grijs", "qamar_rand"])
	await _weg_bij("lucht", "schrijf", ["lucht", "fluister:samaa:vlag", 0.0, "rots", "vlag#grijs", "qamar_rand"])
	await _weg_bij("nest", "schrijf", ["nest", "qamar_daar_helemaal_boven", 0.0, "rots", "vlag#blauw", "qamar_rand"])
	await _weg_bij("dag", "tik", ["dag", "de_trap_staat_onder_water", 0.0, "rots", "vlag#blauw", "qamar_nest"])
	gelijk([h.regie.wereld.ding("zeil")["naam"], h.regie._opschriften["vlag"].woord], ["zeil#bol", "samaa"], "het zeil staat bol, en op de vlag staat de lucht")
	await _tot("klaar")
	await _eind()
