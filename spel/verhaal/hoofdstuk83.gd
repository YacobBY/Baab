# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 83 (de vijfde deur). Waar je schrijft: alleen een Miem ervoor. En dan de hele familie achter elkaar.
## Wat er gebeurt staat in docs/VERHAAL-17.md (hoofdstukje 3). Het speelt in de leeszaal.

const PLEK := "leeszaal"
const WAAR := "maktab"
const ALLE := ["kaatib", "maktoeb", "maktab"]
const BIJ_DE_BALIE := ["tik:balie", "tik:baliebord", "dier:leeuw"]

var r: Regie
var w: Wortel

func speel(regie: Regie) -> void:
	r = regie
	w = Wortel.new(r)
	r.plekken = {PLEK: _leeszaal}
	if r.van_voren():
		r.zet("leeuw", "leeszaal/leeuw_balie")
		r.zet("rana", "leeszaal/rana_deur")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("waar", PLEK, BIJ_DE_BALIE, _waar, ["hint_bij_de_balie_van_de_leeuw"]).na("begin").zegt("rana_waar_schreef_de_leeuw").gloeit().anders_vanzelf(),
		r.taak("alle", PLEK, "vanzelf", _alle).na("waar"),
	])
	await r.slot()

func _leeszaal() -> void:
	r.sluit("grotetrap", "rana_waar_schreef_de_leeuw")
	r.grapjes = {}

func _begin() -> void:
	await r.zeg("rana_waar_schreef_de_leeuw")
	r.kijk_naar("balie")

func _waar() -> void:
	if not await w.schrijf_vorm(WAAR, [["alleen_een_miem_ervoor"]]): return
	if not await w.lees(WAAR, true): return
	await r.zeg("maktab_waar_je_schrijft")
	if not await w.familie(WAAR): return
	r.sluit_bord()
	await r.zeg("leeuw_hier_aan_deze_tafel")

## Wie, wat en waar: het kind leest ze alle drie, en elke keer lichten dezelfde drie letters op.
func _alle() -> void:
	await r.zeg("nu_de_hele_familie")
	for woord: String in ALLE:
		if not await w.lees(woord): return
		if not await w.familie(woord): return
		r.sluit_bord()
		await r.pauze(0.2)
	r.houding("leeuw", "blij")
	await r.zeg("leeuw_wie_wat_en_waar")
	r.houding("leeuw", "")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["leeuw", "rana"])
