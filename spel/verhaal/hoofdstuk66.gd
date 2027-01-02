# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 66, het eerste achter de vierde deur (docs/REEKS.md). Een doe-woord: wat het kind leest, gebeurt. En waar het mee gebeurt krijgt een a aan het eind.
## Wat er gebeurt staat in docs/VERHAAL-14.md (hoofdstukje 1). Het speelt op het plein, bij de deur van Baba.

const PLEK := "plein"
const DOE := "fataha"
const DEUR := "fataha_l_baaba"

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
		r.taak("doe", PLEK, ["tik:deur", "tik:deurbord"], _doe, ["hint_kijk_bij_de_deur_van_baba"]).na("begin").zegt("de_deur_is_dicht_kijk_het_bord").gloeit().anders_vanzelf(),
		r.taak("deur", PLEK, "vanzelf", _deur).na("doe"),
	])
	await r.slot()

func _plein() -> void:
	r.sluit("kade", "de_deur_is_dicht_kijk_het_bord")
	r.sluit("werkplaats", "de_deur_is_dicht_kijk_het_bord")
	r.grapjes = {"toren": [], "nabil": ["nabil_ik_met_een_pakje"] if r.is_af("deur") else ["nabil_een_pakje_voor_rana"]}

func _begin() -> void:
	await r.zeg("nabil_een_pakje_voor_rana")
	r.kijk_naar("deur")
	await r.zeg("de_deur_is_dicht_kijk_het_bord")

## Het doe-woord alleen: het kind leest het, en op het bordje doet Nabil de deur open.
func _doe() -> void:
	d.toon(DOE, ["goud", "goud", "goud"], "deur")
	await r.pauze(0.5)
	await r.zeg("een_doe_woord_lees_het")
	if not await d.lees(DOE, true, "deur"): return
	await r.zeg("fataha_dat_is_hij_deed_open")
	r.sluit_bord()

## En nu met erachter wat hij opendeed. Het streepje op de laatste letter zakt er vanzelf op.
func _deur() -> void:
	await r.zeg("wat_deed_hij_open")
	if not await d.schrijf_a(DEUR, false, "daar_gebeurt_het_mee_zeg_a"): return
	if not await d.lees(DEUR, true): return
	await r.zeg("fataha_l_baaba_de_deur_open")
	r.sluit_bord()
	r.hoor("deur_schuur")
	await r.pauze(0.3)
	r.zet("baba", "baba_deur")
	await r.zeg("baba_wie_doet_mijn_deur_open")
	r.houding("nabil", "blij")
	await r.zeg("nabil_ik_met_een_pakje")
	r.houding("nabil", "")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["nabil", "baba"])
