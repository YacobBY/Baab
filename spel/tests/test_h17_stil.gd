# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind dat in hoofdstukje 17 niets zegt, al is er een microfoon, en een kind zonder microfoon. Het komt er gewoon. Waaw en Miem zijn samen een rijtje: daar schrijft het er een van.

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
		var stappen := await _volgt_de_hints(17)
		gelijk(stappen[-1], "klaar", hoort + ": het komt er gewoon")
		waar(Staat.is_thuis("thaa") and 17 in Staat.gegevens["klaar"], hoort + ": Thaa is thuis, en hoofdstukje 17 is af")
		gelijk(int(geteld.get("roep_hand", 0)), 1, hoort + ": van Waaw en Miem schrijft het er maar een")
		gelijk("beer_jij_bent_ook_moe" in zei, hoort == "stil", hoort + ": wie niets zegt is ook moe; zonder microfoon weet de beer dat niet, en zegt hij er niets van")
		gelijk(zei.count("schrijf_de_eerste"), 1, hoort + ": alleen bij het eerste bord schrijft het de eerste letter: op de andere schreef het net zelf")
