# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 69 (de vierde deur). Pakken en eten: hij pakte het brood, en zij at het op.
## Wat er gebeurt staat in docs/VERHAAL-14.md (hoofdstukje 4). Het speelt in de werkplaats.

const PLEK := "werkplaats"
const PAKT := "achadha_l_choebza"
const EET := "akalat"

var r: Regie
var d: Doe

func speel(regie: Regie) -> void:
	r = regie
	d = Doe.new(r)
	r.plekken = {PLEK: _werkplaats}
	if r.van_voren(): r.zet("nabil", "werkplaats/baba")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("pakt", PLEK, "tik:ezel", _pakt, ["hint_bij_de_ezel_van_baba_2"]).na("begin").zegt("nabil_vers_brood_op_tafel").gloeit().anders_vanzelf(),
		r.taak("eet", PLEK, "vanzelf", _eet).na("pakt"),
	])
	await r.slot()

func _werkplaats() -> void:
	r.sluit("plein", "nabil_vers_brood_op_tafel")
	r.sluit("dak", "nabil_vers_brood_op_tafel")
	r.grapjes = {"toren": []}

func _begin() -> void:
	r.houding("nabil", "blij")
	await r.zeg("nabil_vers_brood_op_tafel")
	r.houding("nabil", "")
	r.kijk_naar("ezel")

func _pakt() -> void:
	r.hoor("papier")
	if not await d.schrijf_a(PAKT, true): return
	if not await d.lees(PAKT, true): return
	await r.zeg(["achadha_l_choebza_hij_pakte_het_brood", "nabil_voor_onderweg"])
	r.sluit_bord()

## Op het bordje heeft Nabil het brood nog. Het kind schrijft de Taa: nu heeft Rana het, en zij eet het op.
func _eet() -> void:
	await r.zeg("en_toen_schrijf_de_taa")
	if not await d.schrijf_staart(EET, "brood", [], "heeft"): return
	if not await d.lees(EET, true, "brood", "heeft"): return
	await r.zeg("akalat_zij_at_het_op")
	r.sluit_bord()
	r.hoor("giechel")
	r.zet("rana", "rana_mand")
	await r.zeg("nabil_dat_was_mijn_brood")
	r.houding("rana", "blij")
	await r.zeg(["rana_het_was_lekker", "rana_er_is_nog_meer"])
	r.houding("rana", "")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["nabil", "rana"])
