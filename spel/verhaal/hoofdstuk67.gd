# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 67 (de vierde deur). Zij deed het: met een Taa en een rondje achter het doe-woord. Het kind zet eerst zelf het a-streepje, en schrijft dan de Taa.
## Wat er gebeurt staat in docs/VERHAAL-14.md (hoofdstukje 2). Het speelt in de werkplaats.

const PLEK := "werkplaats"
const KIST := "fataha_s_soendoeqa"
const ZIJ := "fatahat"

var r: Regie
var d: Doe

func speel(regie: Regie) -> void:
	r = regie
	d = Doe.new(r)
	r.plekken = {PLEK: _werkplaats}
	if r.van_voren(): r.zet("rana", "werkplaats/rana")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("kist", PLEK, "tik:ezel", _kist, ["hint_bij_de_ezel_van_baba"]).na("begin").zegt("rana_een_pakje_voor_mij").gloeit().anders_vanzelf(),
		r.taak("zij", PLEK, "vanzelf", _zij).na("kist"),
	])
	await r.slot()

func _werkplaats() -> void:
	r.sluit("plein", "rana_een_pakje_voor_mij")
	r.sluit("dak", "rana_een_pakje_voor_mij")
	r.grapjes = {"toren": []}

func _begin() -> void:
	r.houding("rana", "blij")
	await r.zeg("rana_een_pakje_voor_mij")
	r.houding("rana", "")
	r.kijk_naar("ezel")

## Op het bordje staat Nabil bij de kist: er staat "hij".
func _kist() -> void:
	r.hoor("papier")
	await r.zeg("zet_jij_het_streepje_erop")
	if not await d.schrijf_a(KIST, true): return
	if not await d.lees(KIST, true): return
	await r.zeg(["fataha_s_soendoeqa_de_kist_open", "he_nabil_die_is_al_weg"])
	r.sluit_bord()

## Het kind schrijft de Taa, en dan staat Rana er.
func _zij() -> void:
	await r.zeg("rana_deed_het_er_moet_iets_achter")
	if not await d.schrijf_staart(ZIJ, "kist", [["schrijf_er_een_taa_achter"]]): return
	if not await d.lees(ZIJ, true, "kist"): return
	await r.zeg("fatahat_zij_deed_open")
	r.sluit_bord()
	r.houding("rana", "blij")
	await r.zeg("rana_een_boek_van_de_zee")
	r.houding("rana", "")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["rana"])
