# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 40, het vijfde achter de tweede deur (docs/REEKS.md). Groot en klein: de eerste zin van twee woorden. Wat er gebeurt staat in docs/VERHAAL-8.md (hoofdstukje 5).
## Het speelt op het plein, als het donker wordt. Waar het om gaat: "de deur" met "groot" erachter is een zin, zonder een woord voor "is". En wat het kind leest, gebeurt.

const PLEK := "plein"
const GROOT := "al_baaboe_kabieroen"
const KLEIN := "al_baaboe_saghieroen"
const HUIS := "al_bajtoe_kabieroen"
const NACHT := "al_lajloe"

var r: Regie
var ks: KopStaart

func speel(regie: Regie) -> void:
	r = regie
	ks = KopStaart.new(r)
	r.avond = true
	r.plekken = {PLEK: _plein}
	if r.van_voren(): r.zet("baba", "plein/baba_deur")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("groot", PLEK, ["tik:deur", "tik:deurbord", "dier:baba"], _groot, ["hint_bij_de_deur_van_baba_2"]).na("begin").zegt("lees_maar_wat_er_staat").gloeit().anders_vanzelf(),
		r.taak("klein", PLEK, "vanzelf", _klein).na("groot"),
		r.taak("huis", PLEK, "vanzelf", _huis).na("klein"),
		r.taak("nacht", PLEK, "vanzelf", _nacht).na("huis"),
	])
	await r.slot()

func _plein() -> void:
	r.sluit("kade", "kijk_het_wordt_nacht")
	r.sluit("werkplaats", "kijk_het_wordt_nacht")
	r.grapjes = {"toren": [], "baba": ["baba_nu_past_hij"] if r.is_af("huis") else ["baba_de_deur_past_niet"]}

func _begin() -> void:
	await r.zeg("baba_de_deur_past_niet")
	r.kijk_naar("deur")
	await r.zeg("lees_maar_wat_er_staat")

func _groot() -> void:
	if not await ks.lees(GROOT, 1.9, 1, Color.WHITE, true): return
	await r.zeg(["de_deur_is_groot", "er_staat_geen_is"])
	await r.zeg("baba_te_groot_ja")
	r.sluit_bord()

## Wat het kind leest gebeurt: nu is de deur klein. Te klein.
func _klein() -> void:
	await r.zeg("lees_dit_dan_eens")
	if not await ks.lees(KLEIN, 0.45): return
	await r.zeg("de_deur_is_klein")
	r.houding("baba", "schrik")
	await r.zeg("baba_nu_is_hij_te_klein")
	r.houding("baba", "")
	r.hoor("giechel")
	r.zet("rana", "nabil_opzij")
	await r.zeg("rana_ik_deed_niks_dat_stond_er")
	r.sluit_bord()

func _huis() -> void:
	if not await ks.lees(HUIS, 1.9, 1, Color.WHITE, true): return
	await r.zeg("het_huis_is_groot")
	r.hoor("lantaarn")
	r.houding("baba", "blij")
	await r.zeg("baba_nu_past_hij")
	r.houding("baba", "")
	r.sluit_bord()

func _nacht() -> void:
	if not await ks.lees(NACHT): return
	await r.zeg("kijk_het_wordt_nacht")
	r.sluit_bord()
	await r.groet("baba", "toesbihoena_alaa_chajr")
	await r.zeg("welterusten_tot_de_volgende_deur")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["baba", "rana"])
