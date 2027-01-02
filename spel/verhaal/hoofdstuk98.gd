# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 98 (de zesde deur). Een naam aan het eind van een zin: midden in een zin heeft hij zijn uitgang, aan het eind stop je zonder.
## Wat er gebeurt staat in docs/VERHAAL-20.md (hoofdstukje 3). Het speelt op het plein, bij Rana.

const PLEK := "plein"
const IN := "dachala_nabiel"
const UIT := "thoemma_charadj"

var r: Regie
var d: Doe

func speel(regie: Regie) -> void:
	r = regie
	d = Doe.new(r)
	r.plekken = {PLEK: _plein}
	if r.van_voren(): r.zet("rana", "plein/fontein")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("naam", PLEK, ["dier:rana", "tik:fontein", "tik:fonteinbord"], _naam, ["hint_bij_rana_op_het_plein"]).na("begin").zegt("rana_ik_was_het_niet_ik_zag_nabil").gloeit().anders_vanzelf(),
		r.taak("toen", PLEK, "vanzelf", _toen).na("naam"),
	])
	await r.slot()

func _plein() -> void:
	r.sluit("kade", "rana_ik_was_het_niet_ik_zag_nabil")
	r.sluit("werkplaats", "rana_ik_was_het_niet_ik_zag_nabil")
	r.grapjes = {"toren": []}

func _begin() -> void:
	r.houding("rana", "schrik")
	await r.zeg("rana_ik_was_het_niet_ik_zag_nabil")
	r.houding("rana", "")

func _naam() -> void:
	r.hoor("papier")
	var n: int = Woorden.woord(IN)["letters"].size()
	d.toon(IN, range(n).map(func(_i: int) -> String: return "goud"))
	await r.pauze(0.5)
	await r.zeg_met_licht("zijn_naam_staat_aan_het_eind", r.bord, n - 1)
	await r.zeg("nabieloen_maar_hier_stop_je")
	if not await d.lees(IN, true): return
	await r.zeg("dachala_nabiel_hij_ging_naar_binnen")
	r.sluit_bord()

func _toen() -> void:
	if not await d.lees(UIT, false, "huis", "binnen", "nabil"): return
	await r.zeg("thoemma_charadj_en_toen_ging_hij_naar_buiten")
	r.sluit_bord()
	r.zet("nabil", "nabil_opzij")
	await r.zeg("nabil_ik_bracht_alleen_een_pakje")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["rana", "nabil"])
