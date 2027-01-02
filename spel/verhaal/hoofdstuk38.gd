# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 38, het derde achter de tweede deur (docs/REEKS.md). De zon: voor een zonletter smelt de Laam. Wat er gebeurt staat in docs/VERHAAL-8.md (hoofdstukje 3).
## Het speelt op het dak, midden op de dag. Waar het om gaat: het kind hoeft niet te onthouden welke letters het zijn. Staat er een rondje op Laam, dan hoor je hem; staat het er niet,
## dan klinkt de letter erna twee keer (daar staat het dubbel-teken al op).

const PLEK := "dak"
const EEN_ZON := "sjamsoen"
const ZON := "asj_sjamsoe"
const LICHT := "an_noeroe"
const NACHT := "al_lajloe"
const MAAN := "al_qamaroe"

var r: Regie
var ks: KopStaart

func speel(regie: Regie) -> void:
	r = regie
	ks = KopStaart.new(r)
	r.plekken = {PLEK: _dak}
	if r.van_voren(): r.zet("baba", "dak/baba_bord")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("zon", PLEK, "dier:baba", _zon, ["hint_bij_het_bord_van_baba"]).na("begin").zegt("baba_ik_schilder_de_zon").gloeit().anders_vanzelf(),
		r.taak("licht", PLEK, "vanzelf", _licht).na("zon"),
		r.taak("nacht", PLEK, "vanzelf", _nacht).na("licht"),
		r.taak("maan", PLEK, "dier:baba", _maan, ["hint_bij_het_bord_van_baba"]).na("nacht").zegt("bij_de_maan_smelt_hij_niet").anders_vanzelf(),
	])
	await r.slot()

func _dak() -> void:
	r.sluit("werkplaats", "wat_is_het_warm")
	r.grapjes = {"toren": [], "baba": ["baba_geen_rondje_geen_laam"] if r.is_af("maan") else ["baba_ik_schilder_de_zon"]}

func _begin() -> void:
	await r.zeg("wat_is_het_warm")
	r.houding("baba", "schildert")
	await r.zeg("baba_ik_schilder_de_zon")
	r.houding("baba", "")

func _zon() -> void:
	if not await ks.lees(EEN_ZON, 1.0, 1, Color.WHITE, true): return
	await r.zeg(["sjamsoen_een_zon", "daar_is_er_ook_maar_een_van", "dus_alif_en_laam_ervoor"])
	if r.gestopt: return
	r.sluit_bord()
	if not await ks.de(ZON, "", [["kijk_wat_de_zon_doet"], ["de_laam_smelt"]]): return
	await r.zeg("en_sjien_klinkt_twee_keer")
	if not await ks.lees(ZON, 1.0, 1, Color.WHITE, true): return
	await r.zeg("asj_sjamsoe_de_zon")
	r.sluit_bord()

func _licht() -> void:
	if not await ks.de(LICHT, "", [[], ["weer_zo_een_noen_twee_keer"]]): return
	if not await ks.lees(LICHT): return
	await r.zeg("an_noeroe_het_licht")
	r.sluit_bord()

func _nacht() -> void:
	if not await ks.de(NACHT, "", [[], ["twee_keer_laam_de_eerste_stil"]]): return
	if not await ks.lees(NACHT): return
	await r.zeg("al_lajloe_de_nacht")
	r.sluit_bord()

## En de maan: daar staat het rondje op Laam, en je hoort hem.
func _maan() -> void:
	await r.zeg("bij_de_maan_smelt_hij_niet")
	if not await ks.lees(MAAN, 1.0, 1, Color.WHITE, true): return
	r.bord.wijs_letter(1)
	await r.zeg("zie_je_het_rondje")
	if r.gestopt: return
	r.bord.wijs_niets()
	await r.zeg("baba_geen_rondje_geen_laam")
	r.sluit_bord()

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["baba"])
