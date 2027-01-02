# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 53, het derde achter de derde deur (docs/REEKS.md). Achter en voor. Wat er gebeurt staat in docs/VERHAAL-11.md (hoofdstukje 3).
## Het speelt op het plein, bij de deur van Baba. Nu zoekt Baba; een klein woord anders, en Rana staat ergens anders.

const PLEK := "plein"
const ACHTER := "chalfa_l_baabi"
const VOOR := "amaama_l_baabi"

var r: Regie
var w: Waar

func speel(regie: Regie) -> void:
	r = regie
	w = Waar.new(r)
	r.plekken = {PLEK: _plein}
	if r.van_voren(): r.zet("baba", "plein/baba_deur")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("achter", PLEK, ["tik:deur", "tik:deurbord", "dier:baba"], _achter, ["hint_bij_de_deur_van_baba_3"]).na("begin").zegt("baba_nu_zoek_ik").gloeit().anders_vanzelf(),
		r.taak("voor", PLEK, "vanzelf", _voor).na("achter"),
	])
	await r.slot()

func _plein() -> void:
	r.sluit("kade", "baba_nu_zoek_ik")
	r.sluit("werkplaats", "baba_nu_zoek_ik")
	r.grapjes = {"toren": [], "baba": ["baba_achter_voor_ik_word_duizelig"] if r.is_af("voor") else ["baba_nu_zoek_ik"]}

func _begin() -> void:
	await r.zeg("baba_nu_zoek_ik")
	r.kijk_naar("deur")

func _achter() -> void:
	if not await w.schrijf_woord(ACHTER, [["weer_een_klein_woord"]]): return
	if not await w.lees(ACHTER, true): return
	await r.zeg("chalfa_l_baabi_achter_de_deur")
	await r.zeg("baba_achter_mijn_eigen_deur")
	r.sluit_bord()

## Baba doet de deur open, en daar staat ze ervoor.
func _voor() -> void:
	r.hoor("deur_schuur")
	await r.pauze(0.4)
	r.hoor("giechel")
	r.zet("rana", "nabil_opzij")
	await r.zeg("kijk_het_kleine_woord_is_anders")
	if not await w.lees(VOOR, true, "achter"): return
	await r.zeg("amaama_l_baabi_voor_de_deur")
	r.sluit_bord()
	await r.zeg("baba_achter_voor_ik_word_duizelig")
	r.houding("rana", "blij")
	await r.zeg("rana_een_klein_woord_en_ik_ben_weg")
	r.houding("rana", "")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["baba", "rana"])
