# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 51, het eerste achter de derde deur (docs/REEKS.md). In: na een klein woord krijgt het woord erna een i. Wat er gebeurt staat in docs/VERHAAL-11.md (hoofdstukje 1).
## Het speelt in de werkplaats van Baba. Rana verstopt zich; op de ezel staat waar ze is.

const PLEK := "werkplaats"
const VRAAG := "ajna_ranaa"
const HUIS := "fie_l_bajti"
const KIST := "fie_s_soendoeqi"
const EZEL := ["tik:ezel"]

var r: Regie
var w: Waar

func speel(regie: Regie) -> void:
	r = regie
	w = Waar.new(r)
	r.plekken = {PLEK: _werkplaats}
	if r.van_voren(): r.zet("rana", "werkplaats/rana")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("briefje", PLEK, EZEL, _briefje, ["hint_bij_de_ezel_van_baba"]).na("begin").zegt("kijk_de_ezel_daar_staat_iets").gloeit().anders_vanzelf(),
		r.taak("huis", PLEK, "vanzelf", _huis).na("briefje"),
		r.taak("kist", PLEK, "vanzelf", _kist).na("huis"),
	])
	await r.slot()

func _werkplaats() -> void:
	r.sluit("plein", "dus_ze_is_binnen_maar_waar")
	r.sluit("dak", "dus_ze_is_binnen_maar_waar")
	r.grapjes = {"toren": []}

func _begin() -> void:
	r.houding("rana", "blij")
	await r.zeg("rana_verstoppertje_jij_telt")
	r.houding("rana", "")
	await r.zeg("een_twee_drie_ik_kom")
	r.hoor("giechel")
	r.weg("rana")
	await r.pauze(0.5)
	r.kijk_naar("ezel")
	await r.zeg("kijk_de_ezel_daar_staat_iets")

func _briefje() -> void:
	r.hoor("papier")
	r.toon_bord(VRAAG, Woorden.woord(VRAAG)["letters"].map(func(_l: Dictionary) -> String: return "goud"))
	await r.pauze(0.5)
	await r.lees_twee(VRAAG, 0)
	await r.zeg("ajna_ranaa_waar_is_rana")
	r.sluit_bord()

## Het kleine woord kent het kind al. Nieuw is het streepje onder de laatste letter: i.
func _huis() -> void:
	await r.zeg("fie_ken_je_al_in")
	r.sluit_bord()
	await r.pauze(0.2)
	await r.zeg("kijk_naar_het_eind")
	if not await w.schrijf_streepje(HUIS, false, "achter_een_klein_woord_zeg_je_i"): return
	if not await w.lees(HUIS, true): return
	await r.zeg(["fie_l_bajti_in_het_huis", "dus_ze_is_binnen_maar_waar"])
	r.sluit_bord()

func _kist() -> void:
	await r.zeg("zet_jij_het_streepje_eronder")
	if not await w.schrijf_streepje(KIST, true): return
	if not await w.lees(KIST): return
	await r.zeg("fie_s_soendoeqi_in_de_kist")
	r.sluit_bord()
	r.hoor("plop")
	r.zet("rana", "rana_mand")
	r.houding("rana", "blij")
	await r.zeg("rana_gevonden_nog_een_keer")
	r.houding("rana", "")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["rana"])
