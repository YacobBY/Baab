# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje voor de proeven, met de zinnen van hoofdstukje 1. Er zit van alles in wat er in een echt hoofdstukje kan gebeuren: drie plekken, een deur
## die eerst dicht is, dingen halen in elke volgorde, iets geven, een dier dat naar een andere plek loopt, een losse taak, schrijven, lezen, en een bootje.
## Zo ziet een hoofdstukje met meer plekken eruit; lees het mee met kern/regie/reis.gd en wachten.gd.

const Nep := preload("nepplekken.gd")
var r: Regie
var gedaan: Array[String] = []         ## voor de proeven: welke stukken echt gespeeld zijn, in volgorde

func speel(regie: Regie) -> void:
	r = regie
	Nep.zet_klaar()
	r.plekken = {"kade": _kade, "nepplein": _plein, "nephuis": _huis}
	if r.van_voren():
		r.zet("nabil", "nepplein/nabil_deur", {"plaat": "olifant"})
		r.zet("baba", "nephuis/baba", {"plaat": "muis"})
		r.sluit("nephuis", "dicht_eerst_het_bord")
	await r.begin("kade")
	await r.taken([
		r.taak("roep_baa", "kade", "vanzelf", _roep_baa).los(),
		r.taak("bananen", "kade", "vanzelf", _bananen).na("roep_baa").hoeft_niet(),
		r.taak("nabil", "nepplein", "dier:nabil", _nabil, ["hint_op_het_plein", "hint_midden_kade"]).zegt("wie_staat_daar"),
		r.taak("pet_vinden", "kade", "tik:kruk", _kruk, ["hint_op_de_kade", "hint_meeuw"]).na("nabil").tenzij(func() -> bool: return Staat.heeft("pet") or r.is_af("pet")),
		r.taak("pet", "nepplein", "geef:pet>nabil", _pet, ["hint_blauwe_boot"]).na("pet_vinden"),
		r.taak("deur", "nepplein", "vanzelf", _deur).na("pet"),
		r.taak("ketel", "nephuis", "tik:fornuis", _ketel, ["hint_water"]).na("deur").gloeit(),
		r.taak("water", "nepplein", "tik:fontein", _water, ["hint_op_het_plein", "hint_midden_kade"]).na("ketel"),
		r.taak("lucifers", "kade", "vanzelf", _lucifers, ["hint_op_de_kade"]).na("deur"),
		r.taak("thee", "nephuis", "dier:baba", _thee, ["hint_meeuw"]).na(["water", "lucifers"]),
	])
	await r.slot()

# ------------------------------------------------------------------ de plekken

func _kade() -> void:
	r.grapjes = {"kruk": _kruk, "toren": ["de_lamp_is_uit"], "nabil": ["kruk_van_nabil"]}
	if Staat.heeft("pet") or r.is_af("pet"): r.wereld.ding("pet")["s"].hide()
	r.beeld("poort", "poort#open")
	r.opschrift("poort", "baab")
	r.zet_bootje("baa", "bananen", 0)

func _plein() -> void:
	r.grapjes = {"fontein": func() -> void: if r.is_af("deur") and not Staat.heeft("ketel_vol"): r.tussendoor(["hint_water"]), "stadsbord": ["zo_heet_de_stad"]}
	r.opschrift("stad", "manaara")

func _huis() -> void:
	r.grapjes = {"baba": _baba, "toren": ["de_lamp_is_uit"]}

# ------------------------------------------------------------------ wat er gebeurt

func _roep_baa() -> void:
	await r.zeg("kijk_op_zee")
	await r.nazeggen("baa")

func _bananen() -> void:
	gedaan.append("bananen")
	await r.uitladen(await r.vaart_binnen("baa", 0))
	await r.zeg("klein_is_niet_niks")

func _nabil() -> void:
	gedaan.append("nabil")
	r.houding("nabil", "wuif")
	await r.zeg("wie_staat_daar")
	r.houding("nabil", "")

## Ook als het verhaal er niet om vraagt: wie de pet ziet neemt hem mee.
var _pet_gezien := false
func _kruk() -> void:
	if Staat.heeft("pet") or r.is_af("pet") or _pet_gezien: return r.tussendoor(["kruk_van_nabil"])
	_pet_gezien = true
	r.tussendoor(["he_zijn_pet"])
	r.wereld.ding("pet")["s"].hide()
	await r.krijg("pet", "kruk")
	_pet_gezien = false

func _pet() -> void:
	gedaan.append("pet")
	await r.geef("pet", "nabil")
	await r.zeg("he_zijn_pet")

func _deur() -> void:
	gedaan.append("deur")
	r.zeg("zo_heet_de_stad")
	await r.tik("stadsbord", ["hint_water"], "zo_heet_de_stad")      # hier kan het kind ook weglopen, en later terugkomen
	await r.zeg("nu_het_bord")
	r.toon_bord("baab", ["gat", "goud", "goud"])
	await r.bord_klein(true)
	await r.schrijf("baa", "los", "pijlen")
	await r.spring_in_het_bord(0)
	await r.lees("baab", false)
	r.sluit_bord()
	await r.loopt("nabil", "kade")
	r.zet("nabil", "kade/nabil_kruk")
	r.beeld("deur", "poort#open")
	r.open("nephuis")
	r.hoor("poort_open")
	await r.zeg("baab_dat_is_een_deur")

func _ketel() -> void:
	gedaan.append("ketel")
	r.toon_ding("ketel", false)
	await r.krijg("ketel", "fornuis")

func _water() -> void:
	gedaan.append("water")
	r.ruil("ketel", "ketel_vol")
	await r.zeg("stip")

func _lucifers() -> void:
	gedaan.append("lucifers")
	r.zoom("zee")
	await r.nazeggen("alif")
	r.zoom("")
	await r.krijg("lucifers", "sloep")

func _baba() -> void: r.tussendoor(["thee_baba"] if Staat.heeft("ketel_vol") else ["hint_water"])

func _thee() -> void:
	gedaan.append("thee")
	await r.geef("lucifers", "baba")
	await r.geef("ketel_vol", "baba")
	await r.zeg("thee_baba")

static func vooruit() -> Array[Callable]:
	Nep.zet_klaar()
	return Reis.vooruit(["kade", "nepplein", "nephuis"], ["olifant"])
