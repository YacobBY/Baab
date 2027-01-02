# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 52, het tweede achter de derde deur (docs/REEKS.md). Op en onder: een nieuw klein woord, dat het kind zelf schrijft. Wat er gebeurt staat in docs/VERHAAL-11.md (hoofdstukje 2).

const PLEK := "werkplaats"
const OP := "alaa_s_sarieri"
const ONDER := "tahta_s_sarieri"

var r: Regie
var w: Waar

func speel(regie: Regie) -> void:
	r = regie
	w = Waar.new(r)
	r.plekken = {PLEK: _werkplaats}
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("op", PLEK, "tik:ezel", _op, ["hint_bij_de_ezel_van_baba_2"]).na("begin").zegt("ze_is_weer_weg").gloeit().anders_vanzelf(),
		r.taak("onder", PLEK, "vanzelf", _onder).na("op"),
	])
	await r.slot()

func _werkplaats() -> void:
	r.sluit("plein", "ze_is_weer_weg")
	r.sluit("dak", "ze_is_weer_weg")
	r.grapjes = {"toren": []}

func _begin() -> void:
	r.hoor("giechel")
	await r.pauze(0.5)
	r.kijk_naar("ezel")
	await r.zeg("ze_is_weer_weg")

func _op() -> void:
	r.hoor("papier")
	if not await w.lees(OP, true): return
	await r.zeg(["alaa_s_sarieri_op_het_bed", "daar_ligt_alleen_een_kussen"])
	r.sluit_bord()

## Het kind schrijft het kleine woord, en Rana rolt onder het bed vandaan.
func _onder() -> void:
	if not await w.schrijf_woord(ONDER, [["een_nieuw_klein_woord_schrijf"]], "op"): return
	if not await w.lees(ONDER, true, "op"): return
	await r.zeg("tahta_s_sarieri_onder_het_bed")
	r.sluit_bord()
	r.hoor("plop")
	r.zet("rana", "rana_kast")
	r.houding("rana", "blij")
	await r.zeg("rana_daar_kijkt_nooit_iemand")
	r.houding("rana", "")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["rana"])
