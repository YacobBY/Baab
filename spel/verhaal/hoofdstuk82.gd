# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 82 (de vijfde deur). Wat geschreven is: het kind schrijft Miem ervoor en Waaw voor de laatste letter.
## Wat er gebeurt staat in docs/VERHAAL-17.md (hoofdstukje 2). Het speelt in de leeszaal.

const PLEK := "leeszaal"
const WAT := "maktoeb"
const BIJ_DE_BALIE := ["tik:balie", "tik:baliebord", "dier:leeuw"]

var r: Regie
var w: Wortel

func speel(regie: Regie) -> void:
	r = regie
	w = Wortel.new(r)
	r.plekken = {PLEK: _leeszaal}
	if r.van_voren(): r.zet("leeuw", "leeszaal/leeuw_balie")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("brief", PLEK, BIJ_DE_BALIE, _brief, ["hint_bij_de_balie_van_de_leeuw"]).na("begin").zegt("leeuw_er_ligt_iets_op_de_balie").gloeit().anders_vanzelf(),
	])
	await r.slot()

func _leeszaal() -> void:
	r.sluit("grotetrap", "leeuw_er_ligt_iets_op_de_balie")
	r.grapjes = {}

func _begin() -> void:
	await r.zeg("leeuw_er_ligt_iets_op_de_balie")
	r.kijk_naar("balie")

func _brief() -> void:
	r.hoor("papier")
	if not await w.schrijf_vorm(WAT, [["kijk_de_familie_staat_er_al", "miem_ervoor_en_waaw_voor_de_laatste"]]): return
	if not await w.lees(WAT, true): return
	await r.zeg("maktoeb_wat_geschreven_is")
	if not await w.familie(WAT): return
	r.sluit_bord()
	await r.zeg("leeuw_een_brief_van_wie")
	r.hoor("giechel")
	r.zet("rana", "rana_deur")
	r.houding("rana", "blij")
	await r.zeg("rana_van_mij_ik_schreef_hem_zelf")
	r.houding("rana", "")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["leeuw", "rana"])
