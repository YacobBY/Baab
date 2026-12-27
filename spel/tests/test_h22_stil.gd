# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind dat in hoofdstukje 22 niets zegt, al is er een microfoon, en een kind zonder microfoon. Het komt er gewoon. Sien en Raa zijn samen een rijtje: daar schrijft het er een van. En het luiden heeft geen stem nodig.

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
		var stappen := await _volgt_de_hints(22)
		gelijk(stappen[-1], "klaar", hoort + ": het komt er gewoon")
		waar(Staat.is_thuis("djiem") and 22 in Staat.gegevens["klaar"], hoort + ": Djiem is thuis, en hoofdstukje 22 is af")
		gelijk(int(geteld.get("roep_hand", 0)), 1, hoort + ": van Sien en Raa schrijft het er maar een")
		gelijk(zei.count("schrijf_de_eerste"), 1, hoort + ": alleen bij djabal, want op de andere borden schreef het kind net zelf")
