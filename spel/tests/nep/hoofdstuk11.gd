# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 11, met alleen het boek en je boekje (kern/regie/boek.gd). Het is geen verhaal: het roept alles een keer aan, met woorden uit verhaal 1 en 2, in de werkplaats.
## Zo is het boek nu al te spelen, en wie een hoofdstukje schrijft ziet hier hoe een aanroep eruitziet.
##   gereedschap/spel/nepbouw.sh tmp/uit-nep11 11   &&   node gereedschap/spel/speel.mjs tmp/uit-nep11 --hoofdstuk 11
## Het grote boek ligt hier op de schildersezel; op de mand kan het kind bladeren zo lang het wil.

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)       # in het echt gebeurt dat in het slot van het vorige hoofdstukje
	r.plekken = {"werkplaats": _werkplaats}
	if r.van_voren(): r.zet("baba", "werkplaats/baba")
	await r.begin("werkplaats")
	await r.taken([
		r.taak("boekje", "werkplaats", "vanzelf", _boekje),
		r.taak("licht", "werkplaats", "tik:ezel", _licht, ["hint_tik_op_het_ding"]).na("boekje"),
		r.taak("naam", "werkplaats", "tik:ezel", _naam, ["hint_tik_op_het_ding"]).na("licht"),
		r.taak("erin", "werkplaats", "tik:ezel", _erin, ["hint_tik_op_het_ding"]).na("naam"),
		r.taak("papier", "werkplaats", "tik:ezel", _papier, ["hint_tik_op_het_ding"]).na("erin"),
		r.taak("bord", "werkplaats", "tik:ezel", _bord, ["hint_tik_op_het_ding"]).na("papier")])
	await r.slot()

func _werkplaats() -> void:
	r.grapjes["mand"] = r.boek_vrij.bind("mand")

## Baba geeft het boekje, en alle letters van je tas gaan erin.
func _boekje() -> void:
	await r.krijg_boekje("baba")
	await r.boekje_open("taa")
	await r.pauze(1.0)
	r.boekje_dicht()

## Het boek valt open bij een bladzijde die slaapt, en het kind roept haar letters wakker. Dan ritselen de andere bladzijden mee.
func _licht() -> void:
	if not await r.boek_open("noer", {"slaapt": true, "van": "ezel"}): return
	if not await r.boek_wek(["noen", "waaw", "raa"]): return
	await r.boek_ritselt()
	r.boek_weg()

## Alleen de laatste letter gloeit. Het kind roept hem, en het hele woord wordt goud. Dan slaat de bladzijde om, en het kind leest zelf.
func _naam() -> void:
	if not await r.boek_open("daar", {"gloeit": 2, "van": "ezel"}): return
	if await r.boek_roep() == "" or not await r.boek_naar("naar"): return
	if await r.lees("naar", false) == "": return
	r.boek_weg()

## Een lege bladzijde: daar komt iemand in. En dan een stukje terug, om nog eens voor te lezen.
func _erin() -> void:
	if not await r.boek_open("ranaa", {"leeg": true, "van": "ezel"}): return
	if not await r.boek_vul() or not await r.boek_naar("baabaa", {"terug": true}): return
	await r.boek_zeg()
	r.boek_weg()

## In je eigen boekje, in je eigen handschrift.
func _papier() -> void:
	if not await r.schrijf_in_boekje("waaw", "pijlen", ["schrijf_er_een_letter_op"]): return
	r.boekje_dicht()
	await r.roepen("waaw")

## Een gewoon bord: de letter die er hoort springt uit je boekje.
func _bord() -> void:
	if not await r.schrijf_bord("jad", {"wie": ["tas", "er"]}): return
	await r.lees("jad", false)
	r.sluit_bord()

static func vooruit() -> Array[Callable]:
	var stukken: Array[Callable] = Reis.vooruit(["werkplaats"], ["baba"]) + load("res://kern/regie/boek.gd").vooruit(["noer", "daar", "naar", "ranaa", "baabaa"])
	return stukken + Roepen.vooruit(["noen", "waaw", "raa"]) + load("res://kern/regie/bordwerk.gd").vooruit(["jad"])
