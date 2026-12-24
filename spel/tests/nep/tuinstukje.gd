# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een klein nagemaakt hoofdstukje met alleen de spelstukken van kern/regie/tuinwerk.gd, allemaal in de tuin: voor proeven in echte tijd, en met kinderen die weggaan en door elkaar
## tikken (test_tuinwerk_echt.gd en test_tuinwerk_weg.gd). Hoe de stukken in een verhaal passen staat in hoofdstuk6.gd hiernaast.

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)       # in het echt gebeurt dat in het slot van het vorige hoofdstukje; de proefspeler springt er zo in
	r.plekken = {"tuin": _tuin}
	if r.van_voren(): r.zet("tuinman", "tuin/tuinman_strook", {"plaat": "tuinman@gieter"})
	await r.begin("tuin")
	await r.taken([
		r.taak("vegen", "tuin", "tik:regenton", _vegen, ["hint_regenton"]),
		r.taak("groeien", "tuin", "tik:stok_1", _groeien, ["hint_bij_de_tuinmuur"]).na("vegen"),
		r.taak("ruilen", "tuin", "tik:bloembed", _ruilen, ["hint_tik_op_de_bloemen"]).na("groeien"),
		r.taak("gat", "tuin", "tik:klimop", _gat, ["hint_groene_muur"]).na("ruilen"),
		r.taak("stap", "tuin", "tik:klimop", _stap, ["hint_groene_muur"]).na("gat")])
	await r.slot()

func _tuin() -> void:
	r.zet_planten({"slaapt": r.is_af("ruilen") and not r.is_af("gat")})
	if r.is_af("vegen"): r.grapjes["moerbeiboom"] = r.veeg_vrij
	if r.is_af("groeien"): r.grapjes["stok_los"] = r.groei_vrij
	if r.is_af("ruilen"): r.grapjes["bloembed"] = r.ruil_lichtjes.bind("nabaat", "banaat", {"vrij": true})

func _vegen() -> void:
	if not await r.veeg("taa", {"zinnen": ["begin_groene_pijl"], "romp": ["een_theeblad"], "af": ["stip_stip_twee_glazen"]}): return
	await r.nazeggen("taa")
	await r.ruit_poot()
	await r.thuis("taa")
	r.grapjes["moerbeiboom"] = r.veeg_vrij

func _groeien() -> void:
	if await r.groei("1", "noen", "hoofd", {"zinnen": ["schrijf_er_een_letter_op"], "giet": "tuinman"}) == "": return
	r.grapjes["stok_los"] = r.groei_vrij
	r.nat_scherm(1.0)
	r.druipt("tuinman", 1.0)

func _ruilen() -> void:
	if await r.ruil_lichtjes("nabaat", "banaat", {"zinnen": ["een_boven_een_onder"], "helpt": "noen"}) < 0: return
	r.sluit_bord()
	r.grapjes["bloembed"] = r.ruil_lichtjes.bind("nabaat", "banaat", {"vrij": true})

func _gat() -> void:
	var hoe := {"ook": {"alif": "naar"}, "zinnen": ["vuur_of_licht"], "plaatjes": {"waaw": "lantaarn", "alif": "vlam"}, "anders": "bord_wacht_op_vuur_of_licht"}
	var wie: String = await r.vul_het_gat("noer", 1, hoe)
	if wie == "alif": wie = await r.vul_het_gat("noer", 1, hoe.merged({"rand": "alif"}))
	if wie == "": return
	await r.wissel_letter("naar", 1)
	r.sluit_bord()

func _stap() -> void:
	if not await r.stap_in_het_woord("jad", {"wie": ["tas", "er"], "zinnen": [["jaa_maakt_zich_smal"], ["jaa_geeft_daal_een_hand"]]}): return
	await r.zeg_woord()
	r.sluit_bord()

static func vooruit() -> Array[Callable]: return load("res://kern/regie/tuinwerk.gd").vooruit(["veeg:taa", "planten:noen,baa,taa,waaw", "ruil:nabaat:banaat", "gat:noer:naar", "stap:jad"])
