# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 85 (de vijfde deur), het eind van verhaal 17. Het kind maakt zelf een woord uit een familie die het kent: open. En de deur gaat open.
## Wat er gebeurt staat in docs/VERHAAL-17.md (hoofdstukje 5). Het speelt op het plein, bij de deur van Baba.

const PLEK := "plein"
const DEED := "fataha"
const WAT := "maftoeh"
const SLEUTEL := "miftaah"

var r: Regie
var w: Wortel

func speel(regie: Regie) -> void:
	r = regie
	w = Wortel.new(r)
	r.plekken = {PLEK: _plein}
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("open", PLEK, ["tik:deur", "tik:deurbord"], _open, ["hint_kijk_bij_de_deur_van_baba"]).na("begin").zegt("ken_je_deze_familie_nog").gloeit().anders_vanzelf(),
		r.taak("sleutel", PLEK, "vanzelf", _sleutel).na("open"),
	])
	await r.slot()

func _plein() -> void:
	r.sluit("kade", "ken_je_deze_familie_nog")
	r.sluit("werkplaats", "ken_je_deze_familie_nog")
	r.grapjes = {"toren": []}

func _begin() -> void:
	await r.zeg("ken_je_deze_familie_nog")
	r.kijk_naar("deur")

## Hij deed open; en wat opengedaan is, is open. Het kind kent de vorm al: niemand zegt meer welke letters.
func _open() -> void:
	if not await w.lees(DEED): return
	if not await w.familie(DEED): return
	r.sluit_bord()
	await r.zeg("wat_opengedaan_is_maak_het_woord")
	if not await w.schrijf_vorm(WAT): return
	if not await w.lees(WAT, true): return
	await r.zeg("maftoeh_open")
	if not await w.familie(WAT): return
	r.sluit_bord()
	r.hoor("deur_schuur")
	await r.pauze(0.3)
	r.zet("baba", "baba_deur")
	r.houding("baba", "blij")
	await r.zeg("baba_de_deur_is_open_kom_binnen")
	r.houding("baba", "")

func _sleutel() -> void:
	await r.zeg("nog_een_van_de_familie")
	if not await w.lees(SLEUTEL): return
	await r.zeg("miftaah_daar_doe_je_mee_open")
	if not await w.familie(SLEUTEL): return
	r.sluit_bord()
	await r.zeg("baba_wie_de_familie_kent")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["baba"])
