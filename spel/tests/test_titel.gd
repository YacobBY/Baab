# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het beginscherm als er meer hoofdstukjes zijn: vijf raampjes, en de deur gaat naar waar het kind was. En van hoofdstukje 1 naar 2.

const Nep := preload("res://tests/nep/nepplekken.gd")

func _deur(gegevens: Dictionary, maat := Vector2i(360, 640)) -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk2.gd", 3: "res://tests/nep/hoofdstuk3.gd", 4: "res://tests/nep/nog_niet.gd", 5: "res://tests/nep/nog_niet.gd"}      # 4 en 5 zijn er hier niet, welke er in het spel ook al zijn
	await _begin({"kent_stip": true, "weet_van_stip": true, "zonder_mic": true, "zag_film": true}, maat)
	Staat.gegevens.merge(gegevens, true)
	h.ga("titel")
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")

func _klaar() -> void:
	await _eind()
	Hoofd.boek = {}
	Nep.ruim_op()

func _speelt(nr: int, wat: String) -> void:
	if await _wacht(func() -> bool: return h.regie != null and h.regie.paneel != null and not h._wisselt, wat): gelijk(h.regie.nummer, nr, wat)

## Waar de deur heen gaat.
func test_de_deur() -> void:
	for q: Array in [
			[{}, 1, "de eerste keer"],
			[{"klaar": [1], "hoofdstuk": 2}, 2, "1 is uit"],
			[{"klaar": [1, 2], "hoofdstuk": 3, "gebleven": {"hoofdstuk": 1, "tot": "baa"}}, 1, "midden in 1, dat het nog eens speelt"],
			[{"klaar": [1, 2, 3], "hoofdstuk": 4}, 1, "alles wat er is is uit: weer vooraan"]]:
		await _deur(q[0])
		_tik_midden(h.scherm.get_node("deur"))
		await _speelt(q[1], q[2])
		await _klaar()

## Het hele verhaal is uit: dan begint de deur weer vooraan, en alle raampjes van de hoofdstukjes die er zijn staan open.
func test_alles_uit() -> void:
	await _deur({"klaar": [1, 2, 3, 4, 5], "hoofdstuk": 6})
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk2.gd", 3: "res://tests/nep/hoofdstuk3.gd", 4: "res://tests/nep/hoofdstuk4.gd", 5: "res://tests/nep/hoofdstuk5.gd"}
	h.ga("titel")
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
	gelijk(range(1, 6).map(func(nr: int) -> bool: return Hoofd.is_er(nr)), [true, true, true, true, true], "alle vijf zijn er")
	gelijk(range(1, 6).map(func(nr: int) -> String: return h.scherm.get_node("raam%d" % nr).hoe()).count("dicht"), 0, "geen raampje is dicht")
	gelijk(Hoofd.achter_de_deur(), 1, "en de deur gaat weer naar het begin")
	await _klaar()

## Een raampje is open (uit), aan (dit is nu aan de beurt) of dicht. Je mag ze allemaal kiezen als het hoofdstukje er is; anders: "Die komt later."
func test_de_raampjes() -> void:
	await _deur({"klaar": [1], "hoofdstuk": 2})
	gelijk(range(1, 6).map(func(nr: int) -> String: return h.scherm.get_node("raam%d" % nr).hoe()), ["open", "nu", "dicht", "dicht", "dicht"], "zo staan ze erbij")
	for nr in range(1, 6):
		var k: Control = h.scherm.get_node("raam%d" % nr)
		waar(k.size.x >= 47.9 and k.size.y >= 47.9, "raampje %d is groot genoeg: %s" % [nr, k.size])
		for b in range(1, nr): waar(not k.get_global_rect().grow(-1.0).intersects(h.scherm.get_node("raam%d" % b).get_global_rect()), "raampje %d en %d liggen niet over elkaar" % [b, nr])
	_tik_midden(h.scherm.get_node("raam5"))
	await _wacht(func() -> bool: return "nl/die_komt_later" in stemmen, "5 is er nog niet")
	gelijk(h.regie, null, "en dan blijft het hier")
	_tik_midden(h.scherm.get_node("raam3"))
	await _speelt(3, "een raampje verder mag ook")
	gelijk(Staat.gegevens["thuis"], ["baa", "alif", "noen"], "met de letters die daar bij horen")
	await _klaar()

func test_geen_raampjes_de_eerste_keer() -> void:
	await _deur({})
	waar(h.scherm.get_node_or_null("raam1") == null, "eerst alleen de deur")
	await _klaar()

## Hoofdstukje 1 is uit: vanaf de blik door de poort gaat `verder` meteen naar 2, met de tas zoals hij was.
func test_van_1_naar_2() -> void:
	await _deur({"klaar": [1], "hoofdstuk": 2, "thuis": ["baa", "alif"], "tas": ["pet", "verf", "thee"]})
	h.ga("kijkje", {"zin": "wie_staat_daar", "straks": ""})
	if await _wacht(func() -> bool: return h.naam == "kijkje" and h.scherm.get_node_or_null("verder") != null, "de knoppen"):
		_tik_midden(h.scherm.get_node("verder"))
		await _speelt(2, "door naar 2")
		gelijk(Staat.tas, ["verf", "thee", "pet"], "de pet die het vond gaat mee")
	await _klaar()
