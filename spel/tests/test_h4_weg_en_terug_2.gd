# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Echt
## Het vervolg: weg terwijl Baba op de trap staat, terwijl hij schenkt, terwijl Taa kijkt, en terwijl de zon ondergaat.

const H4 := preload("res://verhaal/hoofdstuk4.gd")

func test_terwijl_baba_op_de_trap_staat() -> void:
	await _weg_bij("baba", func(r: Regie) -> bool: return _hangt(r, func(k: Node) -> bool: return k == r.wereld.dier("baba")), "Baba in het trapgat", "thee",
		func(r: Regie) -> void: gelijk([r.wereld.dier("baba"), r.wereld.ding("luik")["naam"]], [null, "luik#dicht"], "hij is weer beneden, en het luik is dicht"))

func test_terwijl_baba_schenkt() -> void:
	await _weg_bij("thee", func(r: Regie) -> bool: return r.wereld.toneel().get_children().any(func(n: Node) -> bool: return n.get("straal") == 1), "Baba schenkt het tweede glas in", "slok",
		func(r: Regie) -> void: gelijk([r.wereld.ding("theeblad")["naam"], r.wereld.dier("baba").houding], ["niets", "kijk"], "het blad staat er nog niet, en Baba heeft een oog open"))

func test_terwijl_taa_kijkt() -> void:
	await _weg_bij("thee", func(r: Regie) -> bool: return _hangt(r, func(k: Node) -> bool: return k is LetterFiguur), "Taa achter het blad", "slok",
		func(r: Regie) -> void: gelijk(r.wereld.dier("baba").plaat, "baba@theepot", "Baba heeft de theepot nog vast"))

func test_terwijl_de_zon_ondergaat() -> void:
	await _weg_bij("donker", func(r: Regie) -> bool: return r.wereld.avond, "het is net donker", "klaar",
		func(r: Regie) -> void: gelijk([r.wereld.avond, r.bootjes.map(func(b: Bootje) -> String: return b.lading)], [false, ["leeg", "leeg"]], "het is weer middag, en de bootjes liggen aan de kade"))

## Er is geklopt, en het kind gaat weg voor het het luik opendoet. Dan klopt Baba nog steeds, van dichtbij te zien, en Rana zegt niet dat er niemand weg mag.
func test_terwijl_baba_klopt() -> void:
	await _weg_bij("baba", func(r: Regie) -> bool: return r._wacht == {"soort": "tik", "wat": "luik"} and r._spreekt == "", "het verhaal wacht bij het luik", "thee",
		func(r: Regie) -> void: gelijk([r.wereld._zoom.z, r.wereld.dier("baba"), r.reis.dicht["werkplaats"], r.wereld._gloeit], [2.0, null, [], ["luik"]], "van dichtbij, en het luik gloeit"))

## Het blad staat klaar en Rana riep "Kom!", en dan gaat het kind weg.
func test_voor_het_eerste_slokje() -> void:
	await _weg_bij("slok", func(r: Regie) -> bool: return r._wacht == {"soort": "tik", "wat": "theeblad"} and r._spreekt == "", "het verhaal wacht op een glas thee", "donker",
		func(r: Regie) -> void:
			gelijk([r.wereld._zoom.z, r.wereld.ding("theeblad")["naam"]], [2.0, "theeblad"], "het blad staat er, van dichtbij")
			for wie: String in ["speler", "maatje"]: waar(not r.wereld.dier(wie).vlak().grow(-6.0).intersects(Rect2(100, 290, 26, 20)), "%s staat er niet middenin" % wie))

## Wie een andere keer terugkomt ziet alles wat er al af was: beide borden geven licht, de hut staat, en de bootjes liggen aan de kade.
func test_zo_staat_het_dak_erbij() -> void:
	await _vanaf_stuk("klopt")
	var r: Regie = h.regie
	gelijk(r._opschriften.keys().map(func(k: String) -> Array: return [k, r._opschriften[k].woord, r._opschriften[k].is_wakker()]), [["roepbord", "baabaa", true], ["hut", "ranaa", true]], "de letters op de borden")
	gelijk(["hut", "kussens", "hutbord", "roepbord"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]), ["hut#vast", "kussens", "hutbord#licht", "roepbord#licht"], "en zo staat alles erbij")
	for b in r.bootjes: gelijk(b.position, Vector2(r.kade["boot"]["lig"][H4.WACHT[b.letter]][0], r.kade["boot"]["lig"][H4.WACHT[b.letter]][1]), "het bootje van %s ligt aan de kade" % b.letter)
	gelijk(r.bootjes.size(), 2, "allebei")
	waar(r.wereld.dier("rana") != null and r.wereld.dier("baba") == null, "Rana is er al, en Baba nog niet")
	await _eind()
