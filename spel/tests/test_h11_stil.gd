# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind dat in hoofdstukje 11 niets zegt, al is er een microfoon, en een kind zonder microfoon. Het komt er gewoon. Baa en Alif zijn samen een rijtje: daar schrijft het er een van.

var geteld := {}
var zei: Array[String] = []
var _was := ""

func _eind(h: Hoofd) -> void:
	geteld = Staat.gegevens["geteld"].duplicate()
	await super(h)

func _kijk_na(r: Regie) -> void:
	super(r)
	if r._spreekt != _was and r._spreekt != "": zei.append(r._spreekt)
	_was = r._spreekt

func test_wie_niets_zegt_schrijft() -> void:
	for hoort: String in ["stil", "geen"]:
		oor = hoort
		zei.clear()
		var stappen := await _volgt_de_hints(11)
		gelijk(stappen[-1], "klaar", hoort + ": het komt er gewoon")
		print(hoort, geteld)
		waar(Staat.is_thuis("kaaf") and 11 in Staat.gegevens["klaar"], hoort + ": Kaaf is thuis, en hoofdstukje 11 is af")
		gelijk(int(geteld.get("roep_hand", 0)), 1, hoort + ": van Baa en Alif schrijft het er maar een")
		waar("leeuw_zo_stil" in zei and not "leeuw_dat_wil_ik_opschrijven" in zei, hoort + ": de leeuw houdt van stil")
		waar(not "schrijf_de_eerste" in zei, hoort + ": op het bord schreef het kind net zelf, dus dat hoeft niet nog eens")
