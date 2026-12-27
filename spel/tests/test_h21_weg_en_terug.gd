# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind gaat midden in hoofdstukje 21 weg, en het spel gaat dicht. Later komt het terug met alles zoals het was, en iemand zegt waar het verhaal was.

## Het spel gaat dicht en weer open: alles wat niet in het bestand staat is weg.
func _dicht_en_open() -> void:
	h.stop_verhaal()
	Staat.gegevens["hoofdstuk"] = 21                         # verhaal 1 tot en met 4 zijn uit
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

## Speelt door tot `stap` op `soort` wacht, en gaat dan weg. Daarna: [welke stap het is, wat er het eerst gezegd wordt, hoe laat het is, en wat er goud is op het bord op de toonbank].
func _weg_bij(stap: String, soort: String, daarna: Array, wie := ["bakker", "nabil"]) -> void:
	var wat := "weg bij %s %s" % [stap, soort]
	if not await _tot(stap, soort): return
	await _s(0.4)
	await _dicht_en_open()
	var r: Regie = h.regie
	await _wacht(func() -> bool: return not zinnen.is_empty(), wat + ": er wordt iets gezegd")
	gelijk([r._stap, zinnen[0] if not zinnen.is_empty() else "", snappedf(Bakkersluik.uur(r), 0.01), _goud("bakker")], daarna, wat)
	var er: Array = r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"])
	er.sort()
	gelijk(er, wie, wat + ": wie er is")

func _goud(bord: String) -> Array:
	var o: Variant = h.regie._opschriften.get(bord)
	return range(3).filter(func(i: int) -> bool: return o.is_wakker(i)) if is_instance_valid(o) else ["geen bord"]

func test_tot_chaa() -> void:
	_met_microfoon("goed")
	await _in(21)
	await _weg_bij("luik", "tik", ["luik", "hint_kijk_bij_het_luik", 0.0, ["geen bord"]], ["nabil"])
	await _weg_bij("vinger", "tik", ["vinger", "nabil_dit_schrijft", 0.12, ["geen bord"]])
	await _weg_bij("inkt", "tik", ["inkt", "bakker_ik_bak_wat_er_staat", 0.28, []])
	await _weg_bij("baa", "roep", ["baa", "een_ken_je_roep_hem", 0.28, []])
	await _weg_bij("zaaj", "roep", ["zaaj", "wie_hoort_bij_zayn", 0.28, [1]])
	await _weg_bij("gans", "tik", ["gans", "er_ligt_iets_op_haar_kop", 0.28, [1]])
	waar(Zweeflicht.hier(h.regie.wereld.toneel()) != null, "het lichtje van Zaaj zweeft nog")
	gelijk(h.regie.wereld.dier("bakker").plaat, "bakker@slaap", "en de bakker slaapt nog")
	await _weg_bij("gans", "roep", ["gans", "er_ligt_iets_op_haar_kop", 0.28, [1]])
	await _weg_bij("gans", "schrijf", ["chaa", "hij_heet_chaa", 0.28, [1]])
	waar(not Staat.is_thuis("chaa"), "Chaa is nog niet thuis")
	await _weg_bij("bord", "tik", ["bord", "nu_het_bord_het_fluistert", 0.28, [1]])
	waar(Staat.is_thuis("chaa"), "en nu wel")
	gelijk(h.regie.wereld.dier("bakker").plaat, "bakker", "en de bakker is wakker")
	await _eind()

func test_vanaf_het_bord() -> void:
	_met_microfoon("goed")
	await _in(21, H21Stand.na("chaa"))
	# midden in het bord: wat er staat, staat er nog, en het gaat verder met de laatste letter
	if await _tot("bord", "tik"):
		_tik_op("bakkerbord")
		var r: Regie = h.regie
		if await _wacht(func() -> bool:
				if r._wacht["soort"] == "schrijf" and r._wacht["wat"] == "chaa" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
				return r._wacht["wat"] == "zaaj", "Chaa staat erop"):
			await _dicht_en_open()
			r = h.regie
			if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "schrijven"):
				gelijk([r._stap, r._wacht["wat"], r.bord.stand()["standen"].slice(0, 2), zinnen[0]], ["brood", "zaaj", ["goud", "goud"], "fluister:choebz:bakkerbord"], "Chaa en Baa staan er nog, en nu Zaaj")
	await _weg_bij("prik", "tik", ["prik", "bakker_er_hoort_een_vlaggetje_in", 0.68, ["geen bord"]])
	gelijk(_goud("haak"), [0, 1, 2], "het bord hangt aan de haak, en is wakker")
	await _weg_bij("vlaggetje", "schrijf", ["vlaggetje", "stuk_cha", 0.68, ["geen bord"]])
	await _weg_bij("goed", "tik", ["goed", "dat_zit_ook_in_goedemorgen", 0.68, ["geen bord"]])
	gelijk(_goud("vlaggetje"), [0, 1, 2], "en op het vlaggetje staat goed")
	await _tot("klaar")
	await _eind()
