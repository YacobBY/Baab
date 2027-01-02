# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 97 (de zesde deur). Twee zinnen achter elkaar, en een nieuw woord dat het kind zelf schrijft: en toen.
## Wat er gebeurt staat in docs/VERHAAL-20.md (hoofdstukje 2). Het speelt op het plein, bij Nabil.

const PLEK := "plein"
const IN := "dachalat_ranaa_l_bajt"
const TOEN := "thoemma"
const UIT := "thoemma_charadjat"

var r: Regie
var d: Doe

func speel(regie: Regie) -> void:
	r = regie
	d = Doe.new(r)
	r.plekken = {PLEK: _plein}
	if r.van_voren(): r.zet("nabil", "plein/nabil_opzij")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("zag", PLEK, ["dier:nabil", "tik:deur", "tik:deurbord"], _zag, ["hint_kijk_bij_nabil"]).na("begin").zegt("nabil_ik_zag_iets_ik_schreef_het_op").gloeit().anders_vanzelf(),
		r.taak("toen", PLEK, "vanzelf", _toen).na("zag"),
	])
	await r.slot()

func _plein() -> void:
	r.sluit("kade", "nabil_ik_zag_iets_ik_schreef_het_op")
	r.sluit("werkplaats", "nabil_ik_zag_iets_ik_schreef_het_op")
	r.grapjes = {"toren": []}

func _begin() -> void:
	await r.zeg("nabil_ik_zag_iets_ik_schreef_het_op")

func _zag() -> void:
	r.hoor("papier")
	if not await d.lees(IN, true): return
	await r.zeg("dachalat_ranaa_l_bajt_rana_ging_het_huis_in")
	r.sluit_bord()

## Het kind schrijft het nieuwe woord; dan staat het vooraan in de tweede zin.
func _toen() -> void:
	var w: Dictionary = Woorden.woord(TOEN)
	r.toon_bord(TOEN, w["letters"].map(func(_l: Dictionary) -> String: return "gat"))
	await r.pauze(0.5)
	var hulp: Array = w["letters"].map(func(l: Dictionary) -> String: return "hoofd" if Staat.trede(str(l["wie"])) >= 2 else "pijlen")
	if not await r.schrijf_bord(TOEN, {"wie": w["letters"].map(func(_l: Dictionary) -> String: return "kind"), "hulp": hulp, "zinnen": [["er_staat_nog_een_zin_schrijf"]]}): return
	await r.lees(TOEN, true)
	if r.gestopt: return
	await r.zeg("thoemma_dat_is_en_toen")
	r.sluit_bord()
	if not await d.lees(UIT, true, "huis", "binnen", "rana"): return
	await r.zeg("thoemma_charadjat_en_toen_ging_ze_naar_buiten")
	r.sluit_bord()
	await r.zeg("nabil_zonder_vis_ik_keek_goed")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["nabil"])
