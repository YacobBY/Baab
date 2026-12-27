# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 22: luiden op de berg, en de berg die terugpraat (docs/BOUW.md, "De spelstukken van verhaal 5").
##   gereedschap/spel/nepbouw.sh tmp/uit-nep22 22   &&   node gereedschap/spel/speel.mjs tmp/uit-nep22 --hoofdstuk 22

const PLEK := "berg"
var r: Regie

static func vooruit() -> Array[Callable]:
	var uit := Reis.vooruit([PLEK], ["rana"])
	uit.append_array(load("res://kern/regie/luiden.gd").klaar(["djiem"]))
	return uit

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)
	r.plekken = {PLEK: _berg}
	r.sluit("brug", "nog_niet_klaar")
	if r.van_voren(): r.zet("rana", "berg/rana")
	await r.begin(PLEK)
	await r.taken([
		r.taak("naam", PLEK, "vanzelf", _naam),
		r.taak("bel", PLEK, "vanzelf", _bel).na("naam"),
		r.taak("spelen", PLEK, "tik:belbord", func() -> void: await r.pauze(0.2), []).na("bel").anders_vanzelf(),
	])
	await r.slot()

func _zinnen(ids: Array) -> Array: return ids.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())

func _berg() -> void:
	r.opschrift("bel", "djaras", "alles")
	r.grapjes = {"stad": r.berg_zegt_na}
	if r.is_af("naam"): Bergtop.luidt(r, {"wakker": r.is_af("bel")})      # pas na de les: daarvoor is de bel nog stil

func _naam() -> void:
	await r.klank("naam_raa")
	await r.echo("naam_raa")

func _bel() -> void:
	Bergtop.luidt(r)
	if await r.luiden({"zinnen": _zinnen(["trek_kort_en_dan_lang"])}): Bergtop.wakker(r)
