# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 100 (de zesde deur), het eind van verhaal 20. Alle zinnen op een blad, achter elkaar voorgelezen: een stukje tekst. En dan de laatste zin, die zegt wie het deed.
## Wat er gebeurt staat in docs/VERHAAL-20.md (hoofdstukje 5). Het speelt 's avonds in de werkplaats.

const PLEK := "werkplaats"
const BLAD := ["dachalat_ranaa_l_bajt", "thoemma_charadjat", "dachala_nabiel", "thoemma_charadj", "achadha_baabaa_s_samak", "thoemma_akala_s_samak"]
const LAATSTE := "fataha_baabaa_l_baab"

var r: Regie
var d: Doe
var t: Tekst

func speel(regie: Regie) -> void:
	r = regie
	d = Doe.new(r)
	t = Tekst.new(r)
	r.avond = true
	r.plekken = {PLEK: _werkplaats}
	if r.van_voren(): r.zet("baba", "werkplaats/baba")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("alles", PLEK, "tik:ezel", _alles, ["hint_bij_de_ezel_van_baba_3"]).na("begin").zegt("nu_lezen_we_alles_achter_elkaar").gloeit().anders_vanzelf(),
		r.taak("laatste", PLEK, "vanzelf", _laatste).na("alles"),
	])
	await r.slot()

func _werkplaats() -> void:
	r.sluit("plein", "nu_lezen_we_alles_achter_elkaar")
	r.sluit("dak", "nu_lezen_we_alles_achter_elkaar")
	r.grapjes = {"toren": []}

func _begin() -> void:
	await r.zeg("nu_lezen_we_alles_achter_elkaar")
	r.kijk_naar("ezel")

## Het blad: zes zinnen, en de stem leest ze een voor een.
func _alles() -> void:
	if not await t.lees_voor(BLAD): return
	await r.zeg("een_zin_mist_nog_de_laatste")

func _laatste() -> void:
	if not await d.lees(LAATSTE, true): return
	await r.zeg("fataha_baabaa_l_baab_baba_deed_zelf_de_deur_open")
	r.sluit_bord()
	r.houding("baba", "blij")
	await r.zeg("baba_o_ja_ik_had_trek")
	r.houding("baba", "")
	r.hoor("giechel")
	r.zet("rana", "rana_trap")
	r.houding("rana", "blij")
	await r.zeg("rana_dus_jij_at_je_eigen_vis_op")
	r.houding("rana", "")
	await r.zeg("wie_leest_weet_het_welterusten")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["baba", "rana"])
