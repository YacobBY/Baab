# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 70 (de vierde deur), het eind van verhaal 14. Wie deed de deur open? De staart van het doe-woord zegt het.
## Wat er gebeurt staat in docs/VERHAAL-14.md (hoofdstukje 5). Het speelt 's nachts in de werkplaats.

const PLEK := "werkplaats"
const WIE := "man_fataha"
const UIT := "charadja"
const ZIJ := "fatahat"

var r: Regie
var d: Doe

func speel(regie: Regie) -> void:
	r = regie
	d = Doe.new(r)
	r.avond = true
	r.plekken = {PLEK: _werkplaats}
	if r.van_voren(): r.zet("baba", "werkplaats/baba")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("wie", PLEK, "tik:ezel", _wie, ["hint_bij_de_ezel_van_baba_3"]).na("begin").zegt("baba_de_deur_staat_open").gloeit().anders_vanzelf(),
		r.taak("zij", PLEK, "vanzelf", _zij).na("wie"),
	])
	await r.slot()

func _werkplaats() -> void:
	r.sluit("plein", "baba_de_deur_staat_open")
	r.sluit("dak", "baba_de_deur_staat_open")
	r.grapjes = {"toren": []}

func _begin() -> void:
	await r.zeg("baba_de_deur_staat_open")
	r.kijk_naar("ezel")

## De vraag, en dan wie het niet was: Nabil ging naar buiten.
func _wie() -> void:
	r.hoor("papier")
	r.toon_bord(WIE, Woorden.woord(WIE)["letters"].map(func(_l: Dictionary) -> String: return "goud"))
	await r.pauze(0.5)
	await r.lees_twee(WIE, -1)
	if r.gestopt: return
	await r.zeg("man_fataha_wie_deed_er_open")
	r.sluit_bord()
	await r.zeg("nabiel_was_het_niet_die_ging_naar_buiten")
	if not await d.lees(UIT, true, "huis"): return
	await r.zeg("charadja_hij_ging_naar_buiten")
	r.sluit_bord()

## Het laatste bord: er staat een Taa achter. Zij deed het.
func _zij() -> void:
	d.toon(ZIJ, Woorden.woord(ZIJ)["letters"].map(func(_l: Dictionary) -> String: return "goud"), "deur")
	await r.pauze(0.5)
	await r.zeg_met_licht("kijk_er_staat_een_taa_achter", r.bord, Woorden.woord(ZIJ)["letters"].size() - 1)
	if not await d.lees(ZIJ, false, "deur"): return
	await r.zeg("fatahat_zij_deed_het")
	r.sluit_bord()
	r.hoor("giechel")
	r.zet("rana", "rana_trap")
	r.houding("rana", "blij")
	await r.zeg("rana_de_maan_wilde_kijken")
	r.houding("rana", "")
	await r.zeg("baba_de_maan_mag_blijven")
	await r.zeg("welterusten_morgen_doen_we_meer")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["baba", "rana"])
