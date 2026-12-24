# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Echt
## Het vervolg: weg terwijl Baba op de trap staat, terwijl hij schenkt, terwijl Taa kijkt, en terwijl de zon ondergaat.

func test_terwijl_baba_op_de_trap_staat() -> void:
	await _weg_bij("baba", func(r: Regie) -> bool: return _hangt(r, func(k: Node) -> bool: return k == r.wereld.dier("baba")), "Baba in het trapgat", "thee",
		func(r: Regie) -> void: gelijk([r.wereld.dier("baba"), r.wereld.ding("luik")["naam"]], [null, "luik#dicht"], "hij is weer beneden, en het luik is dicht"))

func test_terwijl_baba_schenkt() -> void:
	await _weg_bij("thee", func(r: Regie) -> bool: return r.wereld.toneel().get_children().any(func(n: Node) -> bool: return n.get("straal") == 1), "Baba schenkt het tweede glas in", "donker",
		func(r: Regie) -> void: gelijk([r.wereld.ding("theeblad")["naam"], r.wereld.dier("baba").houding], ["niets", "kijk"], "het blad staat er nog niet, en Baba heeft een oog open"))

func test_terwijl_taa_kijkt() -> void:
	await _weg_bij("thee", func(r: Regie) -> bool: return _hangt(r, func(k: Node) -> bool: return k is LetterFiguur), "Taa achter het blad", "donker",
		func(r: Regie) -> void: gelijk(r.wereld.dier("baba").plaat, "baba@theepot", "Baba heeft de theepot nog vast"))

func test_terwijl_de_zon_ondergaat() -> void:
	await _weg_bij("donker", func(r: Regie) -> bool: return r.wereld.avond, "het is net donker", "klaar",
		func(r: Regie) -> void: gelijk([r.wereld.avond, r.bootjes.map(func(b: Bootje) -> String: return b.lading)], [false, ["leeg", "leeg"]], "het is weer middag, en de bootjes liggen aan de kade"))

## Wie een andere keer terugkomt ziet alles wat er al af was: beide borden geven licht, de hut staat, en de bootjes liggen aan de kade.
func test_zo_staat_het_dak_erbij() -> void:
	await _vanaf_stuk("baba")
	var r: Regie = h.regie
	gelijk(r._opschriften.keys().map(func(k: String) -> Array: return [k, r._opschriften[k].woord, r._opschriften[k].is_wakker()]), [["roepbord", "baabaa", true], ["hut", "ranaa", true]], "de letters op de borden")
	gelijk(["hut", "kussens", "hutbord", "roepbord"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]), ["hut#vast", "kussens", "hutbord#licht", "roepbord#licht"], "en zo staat alles erbij")
	for i in 2: gelijk(r.bootjes[i].position, Vector2(r.kade["boot"]["lig"][i][0], r.kade["boot"]["lig"][i][1]), "bootje %d ligt aan de kade" % i)
	waar(r.wereld.dier("rana") != null and r.wereld.dier("baba") == null, "Rana is er al, en Baba nog niet")
	await _eind()
