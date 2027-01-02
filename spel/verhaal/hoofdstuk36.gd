# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 36, het eerste achter de tweede deur (docs/REEKS.md). Een deur: de twee krullen van -oen. Wat er gebeurt staat in docs/VERHAAL-8.md (hoofdstukje 1).
## Het speelt helemaal op de kade, 's ochtends. Alles gaat na elkaar; na elke taak kan een kind stoppen.
## Waar het om gaat: een woord dat het kind al kent krijgt twee krullen, en dan is het "een": zomaar een. Elke keer komt er dus een andere uit de kist.

const PLEK := "kade"
const DEUR := "baaboen"
const BOEK := "kitaaboen"
const HUIS := "bajtoen"
const KLEIN := 0.5                     ## zo groot is de deur voor een muis, naast een gewone
const GROOT := 1.9

var r: Regie
var ks: KopStaart

func speel(regie: Regie) -> void:
	r = regie
	ks = KopStaart.new(r)
	r.plekken = {PLEK: _kade}
	if r.van_voren():
		r.zet("nabil", "kade/nabil_kruk", {"plaat": "nabil@kruk"})
		r.beeld("kade/poort", "poort#open")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("kist", PLEK, "tik:kist", _kist, ["hint_bij_de_kist_op_de_kade"]).na("begin").zegt("wat_zit_erin_tik").gloeit().anders_vanzelf(),
		r.taak("nog_een", PLEK, "vanzelf", _nog_een).na("kist"),
		r.taak("boek", PLEK, "tik:kist", _boek, ["hint_bij_de_kist_op_de_kade"]).na("nog_een").zegt("nabil_nog_een_kist").gloeit().anders_vanzelf(),
		r.taak("huis", PLEK, "vanzelf", _huis).na("boek"),
		r.taak("baba", PLEK, "vanzelf", _baba).na("huis"),
	])
	await r.slot()

func _kade() -> void:
	r.sluit("plein", "dat_lees_je_zo")
	r.sluit("heuvel", "dat_lees_je_zo")
	r.grapjes = {"toren": [], "nabil": ["nabil_een_deur_dat_staat_er"] if r.is_af("kist") else ["nabil_een_kist_voor_baba"]}

# ------------------------------------------------------------------ 1: de kist

func _begin() -> void:
	await r.zeg("d2_de_lamp_brandt_weer")
	r.houding("nabil", "wuif")
	await r.zeg("nabil_een_kist_voor_baba")
	r.houding("nabil", "")
	r.kijk_naar("kist")
	await r.zeg("wat_zit_erin_tik")

## Op de kist staat een woord dat het kind al kent. Dan zakken de twee krullen erop, en komt er een deur uit: een heel kleine.
func _kist() -> void:
	r.hoor("klop")
	await r.pauze(0.3)
	r.toon_bord("baab", ["goud", "goud", "goud"])
	await r.zeg("dit_woord_ken_je_al")
	if not await ks.lees("baab"): return
	r.sluit_bord()
	await r.zeg("kijk_er_komt_iets_bij")
	if not await ks.een(DEUR, false, "", "een_krul_is_oe_twee_oen"): return
	if not await ks.lees(DEUR, KLEIN, 1, Color.WHITE, true): return
	await r.zeg("baaboen_een_deur_zomaar")
	r.houding("nabil", "wuif")
	await r.zeg("nabil_een_deur_dat_staat_er")
	r.houding("nabil", "")
	await r.zeg("wat_een_kleintje_voor_een_muis")
	r.sluit_bord()

# ------------------------------------------------------------------ 2: nog een, en nu schrijft het kind de krullen zelf

func _nog_een() -> void:
	await r.zeg("schrijf_jij_de_twee_krullen")
	if not await ks.een(DEUR, true, "gleuf"): return
	if not await ks.lees(DEUR, GROOT): return
	await r.zeg("nabil_deze_is_erg_groot")
	await r.zeg("zomaar_een_weet_je_nooit")
	r.sluit_bord()

# ------------------------------------------------------------------ 3 en 4: een boek en een huis

func _boek() -> void:
	r.hoor("klop")
	if not await ks.een(BOEK, true, "pijlen"): return
	if not await ks.lees(BOEK, GROOT): return
	await r.zeg("kitaaboen_een_boek")
	await r.zeg("nabil_een_kookboek_voor_olifanten")
	r.sluit_bord()

func _huis() -> void:
	if not await ks.een(HUIS, true, "pijlen"): return
	if not await ks.lees(HUIS, KLEIN): return
	await r.zeg("bajtoen_een_huis")
	await r.zeg("nabil_een_huis_voor_een_vogel")
	r.sluit_bord()

# ------------------------------------------------------------------ 5: Baba wilde niet zomaar een deur

func _baba() -> void:
	r.zet("baba", "poort")
	await r.loopt("baba", "baba6")
	await r.zeg(["baba_ik_wilde_geen_deur", "baba_ik_wilde_mijn_deur"])
	await r.zeg("nabil_een_de_is_dat_anders")
	await r.zeg("dat_lees_je_zo")

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["nabil", "baba"])
