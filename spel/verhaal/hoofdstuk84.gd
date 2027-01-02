# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 84 (de vijfde deur). Nog een familie: spelen. Dezelfde vormen, een ander woord.
## Wat er gebeurt staat in docs/VERHAAL-17.md (hoofdstukje 4). Het speelt op het plein.

const PLEK := "plein"
const DEED := "la_iba"
const WIE := "laa_ib"
const WAAR := "mal_ab"
const BIJ_DE_FONTEIN := ["tik:fontein", "tik:fonteinbord", "dier:rana"]

var r: Regie
var w: Wortel

func speel(regie: Regie) -> void:
	r = regie
	w = Wortel.new(r)
	r.plekken = {PLEK: _plein}
	if r.van_voren(): r.zet("rana", "plein/fontein")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("speelde", PLEK, BIJ_DE_FONTEIN, _speelde, ["hint_bij_de_fontein_op_het_plein"]).na("begin").zegt("spelen_heeft_ook_een_familie").gloeit().anders_vanzelf(),
		r.taak("wie", PLEK, "vanzelf", _wie).na("speelde"),
		r.taak("waar", PLEK, "vanzelf", _waar).na("wie"),
	])
	await r.slot()

func _plein() -> void:
	r.sluit("kade", "spelen_heeft_ook_een_familie")
	r.sluit("werkplaats", "spelen_heeft_ook_een_familie")
	r.grapjes = {"toren": []}

func _begin() -> void:
	r.houding("rana", "blij")
	await r.zeg("rana_ik_ga_spelen_doe_je_mee")
	r.houding("rana", "")
	await r.zeg("spelen_heeft_ook_een_familie")
	r.kijk_naar("fontein")

func _speelde() -> void:
	if not await w.lees(DEED, true): return
	await r.zeg("la_iba_hij_speelde")
	if not await w.familie(DEED): return
	r.sluit_bord()

func _wie() -> void:
	if not await w.schrijf_vorm(WIE, [["wie_speelt_zet_de_alif_erin"]]): return
	if not await w.lees(WIE, true): return
	await r.zeg("laa_ib_wie_speelt")
	r.sluit_bord()
	r.houding("rana", "blij")
	await r.zeg("rana_een_speler_dat_ben_ik")
	r.houding("rana", "")

func _waar() -> void:
	if not await w.schrijf_vorm(WAAR, [["en_waar_speel_je"]]): return
	if not await w.lees(WAAR, true): return
	await r.zeg("mal_ab_waar_je_speelt")
	if not await w.familie(WAAR): return
	r.sluit_bord()
	r.houding("rana", "blij")
	await r.zeg("rana_het_hele_plein_is_van_mij")
	r.houding("rana", "")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["rana"])
