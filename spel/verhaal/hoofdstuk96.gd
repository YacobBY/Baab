# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 96, het eerste achter de zesde deur (docs/REEKS.md). Een zin van drie woorden op een bord, en aan het eind van een zin stop je.
## Wat er gebeurt staat in docs/VERHAAL-20.md (hoofdstukje 1). Het speelt in de werkplaats.

const PLEK := "werkplaats"
const VRAAG := "man_fataha_l_baab"

var r: Regie
var d: Doe

func speel(regie: Regie) -> void:
	r = regie
	d = Doe.new(r)
	r.plekken = {PLEK: _werkplaats}
	if r.van_voren(): r.zet("baba", "werkplaats/baba")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("vraag", PLEK, "tik:ezel", _vraag, ["hint_bij_de_ezel_van_baba"]).na("begin").zegt("daar_moet_iemand_iets_van_weten").gloeit().anders_vanzelf(),
	])
	await r.slot()

func _werkplaats() -> void:
	r.sluit("plein", "daar_moet_iemand_iets_van_weten")
	r.sluit("dak", "daar_moet_iemand_iets_van_weten")
	r.grapjes = {"toren": []}

func _begin() -> void:
	r.houding("baba", "schrik")
	await r.zeg("baba_mijn_vis_is_weg")
	r.houding("baba", "")
	await r.zeg("daar_moet_iemand_iets_van_weten")
	r.kijk_naar("ezel")

## De vraag: drie woorden. Op het bordje eronder staat een vraagteken bij de deur: niemand weet nog wie.
func _vraag() -> void:
	r.hoor("papier")
	var n: int = Woorden.woord(VRAAG)["letters"].size()
	d.toon(VRAAG, range(n).map(func(_i: int) -> String: return "goud"), "deur", "", "vraagteken")
	await r.pauze(0.5)
	await r.zeg("drie_woorden_een_hele_zin")
	await r.zeg_met_licht("kijk_naar_het_eind_daar_stop_je", r.bord, n - 1)
	await r.zeg("het_laatste_streepje_zeg_je_niet")
	if not await d.lees(VRAAG, true, "deur", "", "vraagteken"): return
	await r.zeg("man_fataha_l_baab_wie_deed_de_deur_open")
	r.sluit_bord()
	await r.zeg("baba_dat_wil_ik_weten")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["baba"])
