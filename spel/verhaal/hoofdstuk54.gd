# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 54, het vierde achter de derde deur (docs/REEKS.md). Daar, op en boven. Wat er gebeurt staat in docs/VERHAAL-11.md (hoofdstukje 4).
## Het speelt op het dak. Rana zit op het huis, en de maan hangt erboven: wie ergens op zit raakt het aan.

const PLEK := "dak"
const DAAR := "hoenaaka"
const OP := "alaa_l_bajti"
const BOVEN := "fawqa_l_bajti"

var r: Regie
var w: Waar

func speel(regie: Regie) -> void:
	r = regie
	w = Waar.new(r)
	r.plekken = {PLEK: _dak}
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("daar", PLEK, ["tik:hut", "tik:hutbord"], _daar, ["hint_bij_de_hut_op_het_dak"]).na("begin").zegt("ik_zie_haar_nergens").gloeit().anders_vanzelf(),
		r.taak("op", PLEK, "vanzelf", _op).na("daar"),
		r.taak("boven", PLEK, "vanzelf", _boven).na("op"),
	])
	await r.slot()

func _dak() -> void:
	r.sluit("werkplaats", "ik_zie_haar_nergens")
	r.grapjes = {"toren": []}

func _begin() -> void:
	await r.zeg("ik_zie_haar_nergens")
	r.hoor("giechel")
	r.kijk_naar("hut")

func _daar() -> void:
	r.toon_bord(DAAR, Woorden.woord(DAAR)["letters"].map(func(_l: Dictionary) -> String: return "goud"))
	await r.pauze(0.5)
	await r.lees(DAAR, true)
	await r.zeg("hoenaaka_daar")
	r.sluit_bord()

func _op() -> void:
	if not await w.lees(OP, true): return
	await r.zeg("alaa_l_bajti_op_het_huis")
	r.sluit_bord()
	r.zet("rana", "rana_hut")
	r.houding("rana", "blij")
	await r.zeg("rana_ik_zit_op_het_dak")
	r.houding("rana", "")

## De maan hangt boven het huis: zij raakt het niet.
func _boven() -> void:
	await r.zeg("en_wat_hangt_daar")
	w.beeld.wie = "maan"
	if not await w.lees(BOVEN, true): return
	await r.zeg(["fawqa_l_bajti_boven_het_huis", "de_maan_raakt_het_dak_niet"])
	r.sluit_bord()

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["rana"])
