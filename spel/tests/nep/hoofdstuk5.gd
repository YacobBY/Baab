# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het vrije stuk van hoofdstukje 3 zoals het in docs/VERHAAL.md staat ("Waar alles is", "Als het anders loopt" en "Hints"), op de plekken van de proeven: `nephuis` is de
## werkplaats en `nepplein` het plein. Het bord van het fornuis is hier een tik op het fornuis.

const Nep := preload("nepplekken.gd")
var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	Nep.zet_klaar()
	r.reis.waar_zin = {"kade": "hint_op_de_kade", "nepplein": "hint_op_het_plein", "nephuis": "hint_in_de_werkplaats"}
	r.plekken = {"nephuis": _werkplaats, "nepplein": _plein, "kade": _kade}
	if r.van_voren():
		r.zet("baba", "nephuis/baba", {"plaat": "baba"})
		r.zet("nabil", "kade/nabil_kruk", {"plaat": "olifant"})
	await r.begin("nephuis")
	await r.taken([
		r.taak("fornuis", "nephuis", "tik:wand", _fornuis, ["hint_het_ding_weet_het", "hint_tik_op_het_fornuis"]),
		r.taak("ketel", "nephuis", "tik:fornuis", _ketel, ["hint_bij_het_fornuis", "hint_iets_dat_rammelt"]).na("fornuis"),
		r.taak("water", "nepplein", "tik:fontein", _water, ["hint_op_het_plein", "hint_bij_de_fontein"]).na("ketel"),
		r.taak("lucifers", "kade", "vanzelf", _lucifers, ["hint_op_de_kade", "hint_bootjes_op_zee"]).na("fornuis"),
		r.taak("thee", "nephuis", "dier:baba", _thee, ["hint_in_de_werkplaats", "hint_bij_baba"]).na(["water", "lucifers"])])
	await r.slot()

func _werkplaats() -> void: r.grapjes = {"baba": _baba}
func _plein() -> void: r.grapjes = {"fontein": _fontein}
## Voor het bord van het fornuis licht geeft groet Nabil, en is de zee nog leeg.
func _kade() -> void:
	r.beeld("poort", "poort#open")
	r.grapjes = {"nabil": ["hallo_nabil"]}
	if r.is_af("fornuis"): r.zet_bootje("noen", "lucifers", 0, false)

func _fontein() -> void: if not Staat.heeft("ketel_vol"): r.tussendoor(["waar_doen_we_het_water_in"])
func _baba() -> void:
	if not r.is_af("fornuis"): return
	if r.is_af("water"): r.tussendoor(["baba_water_heb_ik"])
	elif r.is_af("lucifers"): r.tussendoor(["baba_vuur_heb_ik"])
	else: r.tussendoor(["baba_nu_nog_lucifers", "baba_ketel_is_leeg"])

func _fornuis() -> void: await r.zeg(["naar_dat_is_vuur", "baba_nu_nog_lucifers", "baba_ketel_is_leeg"])
func _ketel() -> void:
	r.toon_ding("ketel", false)
	await r.krijg("ketel", "fornuis")
func _water() -> void:
	r.ruil("ketel", "ketel_vol")
	await r.zeg("vol_niet_morsen")
func _lucifers() -> void:
	await r.zeg("nabil_roep_jij_ze")
	await r.nazeggen("noen")
	await r.uitladen(await r.vaart_binnen("noen", 0))
	await r.zeg("nabil_lucifers_voor_baba")
func _thee() -> void:
	await r.geef("lucifers", "baba")
	await r.geef("ketel_vol", "fornuis")
	await r.zeg("baba_vuur_water_thee")
