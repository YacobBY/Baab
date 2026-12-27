# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het beginscherm als er meer hoofdstukjes zijn: vijf raampjes, en de deur gaat naar waar het kind was. En van hoofdstukje 1 naar 2.

const Nep := preload("res://tests/nep/nepplekken.gd")
const ZONDER_VERHAAL_2 := {6: NOG_NIET, 7: NOG_NIET, 8: NOG_NIET, 9: NOG_NIET, 10: NOG_NIET}      ## hier gaat het om verhaal 1, welke hoofdstukjes van verhaal 2 er ook al zijn

func _deur(gegevens: Dictionary, maat := Vector2i(360, 640)) -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk2.gd", 3: "res://tests/nep/hoofdstuk3.gd", 4: "res://tests/nep/nog_niet.gd", 5: "res://tests/nep/nog_niet.gd"}.merged(ZONDER_VERHAAL_2)      # 4 en 5 zijn er hier niet, welke er in het spel ook al zijn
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

## Zolang er geluid van het gratis abonnement van ElevenLabs in het spel zit, moet hun naam in de titel staan (stem/ar/HERKOMST.md): op het beginscherm, leesbaar en binnen beeld. En zo ook Fish Audio.
func test_wie_de_arabische_stem_maakte() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(360, 780), Vector2i(390, 844), Vector2i(768, 1024)]:
		await _deur({}, maat)
		var l := h.scherm.get_node_or_null("stem_van") as Label
		waar(l != null and l.visible and "elevenlabs.io" in l.text, "elevenlabs.io staat op het beginscherm (%s)" % [maat])
		if l != null: waar(Rect2(Vector2.ZERO, h.scherm.size).encloses(l.get_rect()), "en binnen beeld (%s): %s" % [maat, l.get_rect()])
		if l != null:
			waar("Built with Fish Audio" in l.text.split("\n"), "en Built with Fish Audio, precies zo (%s): dat vraagt de licentie van de stem van verhaal 4" % [maat])
			waar(l.get_minimum_size().x <= l.size.x and l.get_minimum_size().y <= l.size.y, "het past in zijn vak (%s): %s in %s" % [maat, l.get_minimum_size(), l.size])
			waar(not l.get_rect().intersects((h.scherm.get_node("groot") as Control).get_rect()), "en ligt niet over het knopje voor grote mensen (%s)" % [maat])
			for d: Node2D in [h.scherm._jij, h.scherm._stip]:
				var v := Rect2(d.position + Vector2(-36, -70), Vector2(72, 70))      # je dier en Stip staan op de stoep
				waar(not Rect2(l.position + Vector2((l.size.x - l.get_minimum_size().x) * 0.5, 0), l.get_minimum_size()).intersects(v), "en niet over wie er op de stoep staat (%s): %s en %s" % [maat, l.get_rect(), v])
		await _klaar()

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
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk2.gd", 3: "res://tests/nep/hoofdstuk3.gd", 4: "res://tests/nep/hoofdstuk4.gd", 5: "res://tests/nep/hoofdstuk5.gd"}.merged(ZONDER_VERHAAL_2)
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
		waar(k.get_index() < h.scherm.get_node("mic").get_index() and k.get_index() > h.scherm._bord.get_index(), "raampje %d hangt aan de muur: niet voor het plaatje van de microfoon" % nr)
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

# ------------------------------------------------------------------ het tweede verhaal

const NOG_NIET := "res://tests/nep/nog_niet.gd"
## Alles van verhaal 1, en van verhaal 2 deze hoofdstukjes: een nagemaakt.
func _twee(gegevens: Dictionary, er: Array, maat := Vector2i(360, 640)) -> void:
	await _deur(gegevens, maat)
	Hoofd.boek = {}
	for nr in range(6, 11): Hoofd.boek[nr] = "res://tests/nep/hoofdstuk6.gd" if nr in er else NOG_NIET
	h.ga("titel")
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")

func _raampjes() -> Array: return h.scherm.get_children().filter(func(k: Node) -> bool: return k.name.begins_with("raam")).map(func(k: Node) -> String: return "%s %s" % [k.name, k.hoe()])
func _staat_op_de_deur() -> Array: return [h.scherm._bord.woord, h.scherm._bordje.woord if h.scherm._bordje != null else ""]

## Is verhaal 1 uit, dan staat het volgende op de deur, met zijn eigen raampjes. Aan de muur hangt een klein bordje van het eerste: een tik, en ze ruilen.
func test_twee_verhalen() -> void:
	await _twee({"klaar": [1, 2, 3, 4], "hoofdstuk": 5}, [6, 7])
	gelijk(_staat_op_de_deur(), ["baab", ""], "nog bezig met verhaal 1: er is maar een bord")
	await _klaar()
	await _twee({"klaar": [1, 2, 3, 4, 5], "hoofdstuk": 6}, [6, 7])
	gelijk(_staat_op_de_deur(), ["toet", "baab"], "verhaal 1 is uit")
	var rij := _raampjes()
	rij.sort()
	gelijk(rij, ["raam10 dicht", "raam6 nu", "raam7 dicht", "raam8 dicht", "raam9 dicht"], "vijf raampjes van verhaal 2")
	gelijk(Hoofd.achter_de_deur(), 6, "en de deur gaat naar 6")
	var knop: Control = h.scherm.get_node("ander_verhaal")
	waar(knop.size.x >= 48.0 and knop.size.y >= 48.0, "het bordje is groot genoeg voor een vinger: %s" % knop.size)
	waar(knop.get_index() > h.scherm.get_node("deur").get_index(), "het ligt boven op de deur, waar die er een randje onder zit")
	for ander: String in ["groot", "muisdeur"] + _raampjes().map(func(r: String) -> String: return r.get_slice(" ", 0)): waar(not knop.get_global_rect().intersects(h.scherm.get_node(ander).get_global_rect()), "en ligt niet over %s" % ander)
	_tik_midden(knop)
	await _s(0.5)
	gelijk(_staat_op_de_deur(), ["baab", "toet"], "ze ruilen van plaats")
	gelijk(_raampjes().map(func(r: String) -> String: return r.get_slice(" ", 1)), ["open", "open", "open", "open", "open"], "en de raampjes zijn die van verhaal 1: %s" % [_raampjes()])
	_tik_midden(h.scherm.get_node("deur"))
	await _speelt(1, "alles van verhaal 1 is uit: dan begint die deur vooraan")
	await _klaar()

## Midden in verhaal 1, terwijl het kind ook al aan het tweede begon: de deur gaat naar waar het was, en van allebei onthoudt het spel het.
func test_heen_en_weer_tussen_twee_verhalen() -> void:
	await _twee({"klaar": [1, 2, 3, 4, 5], "hoofdstuk": 6, "gebleven": {"hoofdstuk": 3, "tot": "ketel"}}, [6])
	gelijk([_staat_op_de_deur(), Hoofd.achter_de_deur(), Hoofd.achter_de_deur(2)], [["baab", "toet"], 3, 6], "het is nu in verhaal 1")
	_tik_midden(h.scherm.get_node("ander_verhaal"))
	await _s(0.5)
	_tik_midden(h.scherm.get_node("deur"))
	await _speelt(6, "de deur van het andere verhaal")
	await _klaar()

## Mag de microfoon nog niet, dan komt het grote plaatje van Stip: daar steekt het bordje niet half onderuit.
func test_het_bordje_en_de_microfoon() -> void:
	await _twee({"klaar": [1, 2, 3, 4, 5], "hoofdstuk": 6}, [6])
	Staat.gegevens["vlaggen"].erase("zonder_mic")
	var echt: Script = Oor.get_script()
	Oor.set_script(load("res://tests/nep_oor.gd"))
	Oor.nu = "vraagt"
	var s: Scherm = h.scherm
	waar(s._bordje.visible and s.get_node("ander_verhaal").visible, "eerst hangt het er")
	s._vraag_de_microfoon()
	gelijk([s._mic.visible, s._bordje.visible, s.get_node("ander_verhaal").visible], [true, false, false], "naast het plaatje niet")
	s._keus = "verder"
	await _s(0.5)
	Oor.set_script(echt)
	await _klaar()

## Van een uitgave waar verhaal 2 nog niet in zit merkt niemand iets.
func test_verhaal_2_is_er_nog_niet() -> void:
	await _twee({"klaar": [1, 2, 3, 4, 5], "hoofdstuk": 6}, [])
	gelijk([_staat_op_de_deur(), Hoofd.verhaal_nu(), Hoofd.achter_de_deur()], [["baab", ""], 1, 1], "de deur is die van verhaal 1, en begint weer vooraan")
	await _klaar()

## Is het laatste hoofdstukje een keer uit, dan brandt hier voortaan de lamp van de toren (hoofdstukje 35). Daarvoor niet.
func test_de_lamp_van_de_toren() -> void:
	for q: Array in [[[], false], [[1, 34], false], [[35], true]]:
		await _twee({"klaar": q[0], "hoofdstuk": 35}, range(6, 36))
		h.scherm.queue_redraw()
		await _s(0.3)
		gelijk(h.scherm.lamp_brandt(), q[1], "na %s" % [q[0]])
		await _klaar()
