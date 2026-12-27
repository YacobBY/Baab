# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 25: het belletje aan de lijn met lantaarntjes, gouden verf, strooien op het karretje, en voor wie het pakje is, op de kade in de nacht (docs/BOUW.md, "De spelstukken van verhaal 5").
##   gereedschap/spel/nepbouw.sh tmp/uit-nep22 22   &&   node gereedschap/spel/speel.mjs tmp/uit-nep22 --hoofdstuk 25

const PLEK := "kade"
const Kadenacht5 := preload("res://plekken/kade/kadenacht5.gd")
var r: Regie

static func vooruit() -> Array[Callable]:
	var uit := Reis.vooruit([PLEK], ["bakker", "baba"])
	uit.append_array(load("res://kern/regie/luiden.gd").klaar(["djiem"]))
	uit.append_array(load("res://kern/regie/strooien.gd").klaar())
	return uit

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)
	r.plekken = {PLEK: _kade}
	r.sluit("plein", "nog_niet_klaar")
	r.sluit("heuvel", "nog_niet_klaar")
	await r.begin(PLEK, {"avond": true, "staplek": "speler5"})
	await r.taken([
		r.taak("touw", PLEK, "vanzelf", _touw),
		r.taak("goud", PLEK, "vanzelf", _goud).na("touw"),
		r.taak("strooien", PLEK, "vanzelf", _strooien).na("goud"),
		r.taak("wie", PLEK, "vanzelf", _wie).na("strooien"),
		r.taak("spelen", PLEK, "tik:stadsbord", func() -> void: await r.pauze(0.2), []).na("wie").anders_vanzelf(),
	])
	await r.slot()

func _zinnen(ids: Array) -> Array: return ids.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())

func _kade() -> void:
	Kadenacht5.zet(r)
	r.opschrift("poort", "baab", "alles")
	r.opschrift("stad", "manaara", "alles" if r.is_af("goud") else [0, 1, 2, 3])
	r.opschrift("vlag", "chajr", "alles")
	r.zet_broden()
	Kadenacht5.luidt(r)
	r.grapjes = {"karretje5": r.bakplaat_vrij}

func _touw() -> void: await r.luiden({"zinnen": _zinnen(["trek_kort_en_dan_lang"])})

func _goud() -> void:
	if not await r.schrijf_bord("manaara", {"al": 4, "hulp": "pijlen", "verf": "goud"}): return
	await r.lees("manaara", false)
	r.sluit_bord()
	await Kadenacht5.naam_van_de_stad(r)
	r.opschrift("stad", "manaara", "alles")

func _strooien() -> void: await r.bakplaat({"zinnen": _zinnen(["bakker_strooi_jij_de_lichtjes"])})

func _wie() -> void:
	Kadenacht5.pakje(r)
	r.zet("bakker", "kade/bakker5_pakje", {"plaat": "bakker@vlag"})
	r.zet("baba", "kade/baba5")
	Kadenacht5.lantaarns(r)
	await r.voor_wie({"toren": "tik:toren5", "rana": "tik:wielamp5_rana", "nabil": "tik:wielamp5_nabil"})
	r.weg("bakker")
	r.weg("baba")
	Kadenacht5.lantaarns(r, false)
	Kadenacht5.pakje(r, "weg")
	Kadenacht5.luidt(r)
