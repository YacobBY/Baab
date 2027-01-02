# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 68 (de vierde deur). Twee nieuwe doe-woorden: naar binnen en naar buiten. Hij gaat het huis in, zij komt eruit.
## Wat er gebeurt staat in docs/VERHAAL-14.md (hoofdstukje 3). Het speelt op het plein.

const PLEK := "plein"
const IN := "dachala"
const HUIS := "dachala_l_bajta"
const UIT := "charadjat"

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
		r.taak("in", PLEK, ["tik:deur", "tik:deurbord"], _in, ["hint_kijk_bij_de_deur_van_baba"]).na("begin").zegt("twee_nieuwe_doe_woorden").gloeit().anders_vanzelf(),
		r.taak("uit", PLEK, "vanzelf", _uit).na("in"),
	])
	await r.slot()

func _plein() -> void:
	r.sluit("kade", "twee_nieuwe_doe_woorden")
	r.sluit("werkplaats", "twee_nieuwe_doe_woorden")
	r.grapjes = {"toren": []}

func _begin() -> void:
	await r.zeg("twee_nieuwe_doe_woorden")
	r.kijk_naar("deur")

## Eerst het doe-woord alleen; dan met het huis erachter, en het kind zet het streepje.
func _in() -> void:
	if not await d.lees(IN, true): return
	await r.zeg("dachala_hij_ging_naar_binnen")
	r.sluit_bord()
	r.hoor("deur_schuur")
	r.weg("nabil")
	await r.pauze(0.3)
	await r.zeg("waar_ging_hij_in")
	if not await d.schrijf_a(HUIS, true): return
	if not await d.lees(HUIS, true): return
	await r.zeg("dachala_l_bajta_het_huis_in")
	r.sluit_bord()

## Het kind schrijft de Taa: nu zit Rana in het huis, en zij komt naar buiten.
func _uit() -> void:
	await r.zeg("en_wie_komt_er_uit_schrijf")
	if not await d.schrijf_staart(UIT, "huis"): return
	if not await d.lees(UIT, true, "huis", "binnen"): return
	await r.zeg("charadjat_zij_kwam_naar_buiten")
	r.sluit_bord()
	r.hoor("deur_schuur")
	r.zet("rana", "deur")
	r.houding("rana", "blij")
	await r.zeg("rana_nabil_praat_over_boten")
	r.houding("rana", "")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["nabil", "rana"])
