# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 24: schrijven in het deeg, strooien, en een woord dat groeit, in de bakkerij (docs/BOUW.md, "De spelstukken van verhaal 5").
##   gereedschap/spel/nepbouw.sh tmp/uit-nep22 22   &&   node gereedschap/spel/speel.mjs tmp/uit-nep22 --hoofdstuk 24

const PLEK := "bakkerij"
var r: Regie

static func vooruit() -> Array[Callable]:
	var uit := Reis.vooruit([PLEK], ["bakker"])
	uit.append_array(load("res://kern/regie/strooien.gd").klaar())
	return uit

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)
	r.plekken = {PLEK: _bakkerij}
	r.sluit("bakker", "nog_niet_klaar")
	if r.van_voren(): r.zet("bakker", "bakkerij/bakker")
	await r.begin(PLEK)
	await r.taken([
		r.taak("deeg", PLEK, "vanzelf", _deeg),
		r.taak("strooien", PLEK, "vanzelf", _strooien).na("deeg"),
		r.taak("groeit", PLEK, "vanzelf", _groeit).na("strooien"),
		r.taak("spelen", PLEK, "tik:meelzak", func() -> void: await r.pauze(0.2), []).na("groeit").anders_vanzelf(),
	])
	await r.slot()

func _zinnen(ids: Array) -> Array: return ids.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())

func _bakkerij() -> void:
	load("res://plekken/bakkerij/ovenlicht.gd").zet(r.wereld, 0.0)
	r.opschrift("raam", "ladhiedh", "alles")
	r.opschrift("vlag", "chajr", "alles")
	r.zet_broden()
	r.grapjes = {"bakplaat": r.bakplaat_vrij, "deeglap": r.bak_vrij}

func _deeg() -> void:
	if await r.bak("dhaal", "pijlen", {"zinnen": _zinnen(["dana_schrijf_hem_maar"]), "voor": func() -> void: await Bakkerij.bakt(r)}) == "": return
	await r.meeroepen("dhaal")

func _strooien() -> void:
	r.beeld("bakplaat", "bakplaat#0")
	await r.bakplaat({"zinnen": _zinnen(["bakker_strooi_jij_de_lichtjes", "boven_onder_of_in_zijn_buik"]), "bij": func(nr: int, _wie: String) -> void: if nr == 2: await r.zeg(_zinnen(["bakker_wie_is_dat_nou"]))})

func _groeit() -> void:
	r.toon_bord("fie", ["goud", "goud"])
	if not await r.woord_groeit("fie", "fiel"): return
	if not await r.schrijf_bord("fiel", {"al": 2, "hulp": "pijlen"}): return
	await r.lees("fiel", false)
	r.sluit_bord()
	await Bakkerij.rolt_op(r)
	r.toon_bord("chajr", ["goud", "goud", "goud"])
	if not await r.woord_groeit("chajr", "chajra", {"rolt": true}): return
	await r.lees("chajra", false)
	r.sluit_bord()
