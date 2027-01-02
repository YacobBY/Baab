# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 55, het vijfde achter de derde deur (docs/REEKS.md). Wie is daar: drie woorden na elkaar. Wat er gebeurt staat in docs/VERHAAL-11.md (hoofdstukje 5).
## Het speelt in de werkplaats, in het donker. Er klopt iemand: wie is er achter de deur?

const PLEK := "werkplaats"
const WIE := "man"
const ACHTER := "chalfa_l_baabi"

var r: Regie
var w: Waar

func speel(regie: Regie) -> void:
	r = regie
	w = Waar.new(r)
	r.avond = true
	r.plekken = {PLEK: _werkplaats}
	if r.van_voren(): r.zet("baba", "werkplaats/baba")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("wie", PLEK, "tik:ezel", _wie, ["hint_bij_de_ezel_van_baba_3"]).na("begin").zegt("lees_maar_wie_is_daar").gloeit().anders_vanzelf(),
	])
	await r.slot()

func _werkplaats() -> void:
	r.sluit("plein", "er_klopt_iemand")
	r.sluit("dak", "er_klopt_iemand")
	r.grapjes = {"toren": []}

func _begin() -> void:
	await r.zeg("baba_nu_gaan_we_slapen")
	await r.laat_horen("klop", 0.5)
	await r.laat_horen("klop", 0.7)
	await r.zeg("er_klopt_iemand")
	r.kijk_naar("ezel")
	await r.zeg("lees_maar_wie_is_daar")

## Eerst "wie", dan "achter de deur": samen is het een vraag van drie woorden.
func _wie() -> void:
	r.toon_bord(WIE, ["goud", "goud"])
	await r.pauze(0.5)
	await r.lees(WIE, false)
	if r.gestopt: return
	r.sluit_bord()
	w.beeld.wie = "vraagteken"
	if not await w.lees(ACHTER): return
	await r.zeg("man_chalfa_l_baabi_wie_is_er")
	r.sluit_bord()
	r.hoor("deur_schuur")
	r.zet("nabil", "plein")
	await r.loopt("nabil", "rana")
	await r.zeg("nabil_ik_zoek_rana_nog_steeds")
	r.hoor("giechel")
	await r.zeg("rana_ik_lig_al_lang_in_bed")
	await r.groet("baba", "toesbihoena_alaa_chajr")
	await r.zeg("welterusten_tot_de_volgende_keer")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["baba", "nabil"])
