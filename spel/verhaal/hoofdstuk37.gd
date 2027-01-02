# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 37, het tweede achter de tweede deur (docs/REEKS.md). De deur: Alif en Laam ervoor. Wat er gebeurt staat in docs/VERHAAL-8.md (hoofdstukje 2).
## Het speelt op het plein, voor de deur van Baba. Waar het om gaat: met اَلْ ervoor is het die ene, en van de twee krullen blijft er een over.

const PLEK := "plein"
const EEN := "baaboen"
const DEUR := "al_baaboe"
const BOEK := "al_kitaaboe"
const EEN_MAAN := "qamaroen"
const MAAN := "al_qamaroe"
const DIE_ENE := Color(1.0, 0.9, 0.55)   ## die ene is van goud

var r: Regie
var ks: KopStaart

func speel(regie: Regie) -> void:
	r = regie
	ks = KopStaart.new(r)
	r.plekken = {PLEK: _plein}
	if r.van_voren():
		r.zet("baba", "plein/baba_deur")
		r.zet("nabil", "plein/nabil_opzij")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("deur", PLEK, ["tik:deur", "tik:deurbord", "dier:baba"], _deur, ["hint_bij_de_deur_van_baba"]).na("begin").zegt("hoe_schrijf_je_de_deur").gloeit().anders_vanzelf(),
		r.taak("boek", PLEK, "vanzelf", _boek).na("deur"),
		r.taak("maan", PLEK, "dier:nabil", _maan, ["hint_bij_de_deur_van_baba"]).na("boek").zegt("qamaroen_een_maan").anders_vanzelf(),
		r.taak("rana", PLEK, "vanzelf", _rana).na("maan"),
	])
	await r.slot()

func _plein() -> void:
	r.sluit("kade", "dat_lees_je_zo")
	r.sluit("werkplaats", "dat_lees_je_zo")
	r.grapjes = {"toren": [], "baba": ["baba_ik_wilde_mijn_deur"], "nabil": ["nabil_een_de_is_dat_anders"]}

func _begin() -> void:
	await r.zeg("baba_drie_deuren_geen_de_mijne")
	r.kijk_naar("deur")
	await r.zeg("hoe_schrijf_je_de_deur")

## Het bord met "een deur". Alif en Laam gaan vooraan staan, en een van de twee krullen waait weg.
func _deur() -> void:
	r.toon_bord(EEN, Woorden.woord(EEN)["letters"].map(func(_l: Dictionary) -> String: return "goud"))
	await r.pauze(0.8)
	await r.zeg("alif_en_laam_gaan_vooraan")
	if r.gestopt: return
	r.sluit_bord()
	r.hoor("wapper")
	await r.pauze(0.35)
	if not await ks.de(DEUR, "", [["he_een_krul_waait_weg", "schrijf_ze_ervoor"], []]): return
	await r.zeg("met_al_is_een_krul_genoeg")
	if not await ks.lees(DEUR, 1.0, 1, DIE_ENE, true): return
	await r.zeg("al_baaboe_de_deur_die_ene")
	r.hoor("lantaarn")
	r.houding("baba", "blij")
	await r.zeg("baba_ja_dat_is_hem")
	r.houding("baba", "")
	r.sluit_bord()

func _boek() -> void:
	if not await ks.de(BOEK): return
	if not await ks.lees(BOEK, 1.0, 1, DIE_ENE): return
	await r.zeg("al_kitaaboe_het_boek")
	await r.zeg("baba_mijn_grote_boek")
	r.sluit_bord()

## Een maan? Daar is er maar een van. Dus: de maan.
func _maan() -> void:
	if not await ks.lees(EEN_MAAN, 1.0, 1, Color.WHITE, true): return
	await r.zeg("qamaroen_een_maan")
	r.houding("nabil", "wuif")
	await r.zeg("nabil_een_maan_er_is_er_maar_een")
	r.houding("nabil", "")
	r.sluit_bord()
	await r.zeg("dan_is_het_de_maan")
	if not await ks.de(MAAN): return
	if not await ks.lees(MAAN, 1.0, 1, DIE_ENE): return
	await r.zeg("al_qamaroe_de_maan")
	r.sluit_bord()

func _rana() -> void:
	await r.loopt("nabil", "kade")                          # hoogstens twee dieren naast jou en Stip
	r.weg("nabil")
	r.hoor("giechel")
	await r.pauze(0.4)
	r.zet("rana", "deur")
	await r.zeg("rana_kiekeboe_achter_de_deur")
	await r.zeg("baba_rana_uit_de_deur")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["nabil", "baba", "rana"])
