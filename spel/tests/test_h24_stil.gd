# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind dat in hoofdstukje 24 niets zegt, al is er een microfoon, en een kind zonder microfoon. Het komt er gewoon.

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
		var stappen := await _volgt_de_hints(24)
		gelijk(stappen[-1], "klaar", hoort + ": het komt er gewoon")
		waar(Staat.is_thuis("faa") and 24 in Staat.gegevens["klaar"], hoort + ": Faa is thuis, en hoofdstukje 24 is af")
		gelijk(int(geteld.get("roep_hand", 0)), 1, hoort + ": Taa schrijft het in de lucht")
		gelijk(zei.count("schrijf_de_eerste"), 1, hoort + ": alleen bij chajra schrijft het de eerste letter: op de andere borden schreef het net zelf")
