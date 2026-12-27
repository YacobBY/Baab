# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind dat in hoofdstukje 27 niets zegt, al is er een microfoon, en een kind zonder microfoon. Het komt er gewoon.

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
		var stappen := await _volgt_de_hints(27)
		gelijk(stappen[-1], "klaar", hoort + ": het komt er gewoon")
		waar(Staat.is_thuis("qaaf") and 27 in Staat.gegevens["klaar"], hoort + ": Qaaf is thuis, en hoofdstukje 27 is af")
		waar(not "schrijf_de_eerste" in zei, hoort + ": op allebei de borden schreef het kind net zelf, dus dat hoeft niet nog eens")
