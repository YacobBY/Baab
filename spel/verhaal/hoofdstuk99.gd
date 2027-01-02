# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 99 (de zesde deur). Het boekje van Baba: hij schreef zelf op wat hij deed. Twee zinnen van drie woorden.
## Wat er gebeurt staat in docs/VERHAAL-20.md (hoofdstukje 4). Het speelt in de werkplaats.

const PLEK := "werkplaats"
const PAKTE := "achadha_baabaa_s_samak"
const AT := "thoemma_akala_s_samak"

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
		r.taak("pakte", PLEK, "tik:ezel", _pakte, ["hint_bij_de_ezel_van_baba_2"]).na("begin").zegt("kijk_het_boekje_van_baba_ligt_open").gloeit().anders_vanzelf(),
		r.taak("at", PLEK, "vanzelf", _at).na("pakte"),
	])
	await r.slot()

func _werkplaats() -> void:
	r.sluit("plein", "kijk_het_boekje_van_baba_ligt_open")
	r.sluit("dak", "kijk_het_boekje_van_baba_ligt_open")
	r.grapjes = {"toren": []}

func _begin() -> void:
	r.kijk_naar("ezel")
	await r.zeg("kijk_het_boekje_van_baba_ligt_open")

func _pakte() -> void:
	r.hoor("papier")
	if not await d.lees(PAKTE, true): return
	await r.zeg("achadha_baabaa_s_samak_baba_pakte_de_vis")
	r.sluit_bord()

func _at() -> void:
	if not await d.lees(AT, true, "vis", "heeft", "baba"): return
	await r.zeg("thoemma_akala_s_samak_en_toen_at_hij_hem_op")
	r.sluit_bord()
	r.houding("baba", "schrik")
	await r.zeg("baba_ik_midden_in_de_nacht")
	r.houding("baba", "")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["baba"])
