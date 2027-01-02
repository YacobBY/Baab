# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 81, het eerste achter de vijfde deur (docs/REEKS.md). Drie letters zijn een familie: hij schreef, een boek, en wie schrijft.
## Wat er gebeurt staat in docs/VERHAAL-17.md (hoofdstukje 1). Het speelt in de leeszaal, bij de leeuw.

const PLEK := "leeszaal"
const DEED := "kataba"
const BOEK := "kitaab"
const WIE := "kaatib"
const BIJ_HET_BOEK := ["tik:boek", "tik:tafel", "dier:leeuw"]

var r: Regie
var w: Wortel

func speel(regie: Regie) -> void:
	r = regie
	w = Wortel.new(r)
	r.plekken = {PLEK: _leeszaal}
	if r.van_voren(): r.zet("leeuw", "leeszaal/leeuw_boek", {"houding": "schrijft"})
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("schreef", PLEK, BIJ_HET_BOEK, _schreef, ["hint_bij_het_grote_boek_van_de_leeuw"]).na("begin").zegt("wat_schrijft_hij_tik_op_het_boek").gloeit().anders_vanzelf(),
		r.taak("wie", PLEK, "vanzelf", _wie).na("schreef"),
	])
	await r.slot()

func _leeszaal() -> void:
	r.sluit("grotetrap", "wat_schrijft_hij_tik_op_het_boek")
	r.houding("leeuw", "schrijft")
	r.grapjes = {}

func _begin() -> void:
	await r.zeg("leeuw_ik_schrijf_net_iets_op")
	r.kijk_naar("boek")
	await r.zeg("wat_schrijft_hij_tik_op_het_boek")

## Hij schreef, en een boek: dezelfde drie letters lichten op.
func _schreef() -> void:
	r.hoor("papier")
	if not await w.lees(DEED, true): return
	await r.zeg("kataba_hij_schreef")
	if not await w.familie(DEED): return
	r.sluit_bord()
	if not await w.lees(BOEK): return
	await r.zeg("kitaab_een_boek_zie_je_het")
	if not await w.familie(BOEK): return
	await r.zeg("dezelfde_drie_letters_een_familie")
	r.sluit_bord()
	await r.zeg("leeuw_de_familie_van_schrijven")

## Het kind zet de Alif erin: wie schrijft.
func _wie() -> void:
	if not await w.schrijf_vorm(WIE, [["zet_een_alif_na_de_eerste"]]): return
	if not await w.lees(WIE, true): return
	await r.zeg("kaatib_wie_schrijft")
	r.sluit_bord()
	r.houding("leeuw", "pen")
	await r.zeg("leeuw_dat_ben_ik_ik_schrijf_alles_op")
	r.houding("leeuw", "schrijft")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["leeuw"])
