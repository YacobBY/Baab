# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Van het eind van verhaal 1 naar het begin van verhaal 2: het kind drukt op verder, en wordt wakker op dezelfde kade. Ook van het beginscherm af komt het hier.

func _ochtend(r: Regie, wat: String) -> void:
	gelijk([r.nummer, r.reis.plek, r.avond], [6, "kade", false], wat + ": het is ochtend op de kade")
	gelijk([r.wereld.dier("speler").houding, r.wereld.dier("maatje").houding], ["slaapt", "slaapt"], wat + ": jullie slapen nog")
	gelijk([r.wereld.ding("poort")["naam"], r.wereld.dier("nabil").plaat, r.wereld.ding("pet")["s"].visible], ["poort#open", "nabil@kruk", false], wat + ": de poort is open, en Nabil zit op zijn kruk met zijn pet op")
	gelijk(r.bootjes.map(func(b: Bootje) -> Array: return [b.letter, b.lading, b.wakker, b.position.y < 115.0]), [["alif", "leeg", true, false], ["baa", "leeg", true, false], ["raa", "bankje", true, true], ["noen", "zusjes", true, true]], wat + ": twee bootjes aan de kade en twee op zee")
	gelijk([Staat.tas, Staat.gegevens["thuis"]], [["kwast", "briefje"], ["baa", "alif", "noen", "raa"]], wat + ": in de tas zitten de kwast en het briefje, en vier letters zijn thuis")
	await _wacht(func() -> bool: return r.wereld.dier("speler").houding == "" and r.wereld.dier("maatje").houding == "" and "zusjes_komen_vandaag" in zinnen, wat + ": Stip is wakker, en zegt wat er vandaag gebeurt")

func test_verder_na_hoofdstuk_5() -> void:
	await _in(5, {"af": ["lucht", "boten", "rana_slaapt", "plof", "nabil", "verf", "bord", "dank", "papiertje", "briefje", "poort"], "plek": "kade", "dieren": {"nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "nabil@kruk"}}})
	await _tot("klaar")
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen"):
		_tik_midden(r._boven.get_node("slot/verder"))
		if await _wacht(func() -> bool: return h.regie != null and h.regie != r and h.regie.paneel != null and not h._wisselt, "hoofdstukje 6"): await _ochtend(h.regie, "na verder")
	await _eind()

func test_vanaf_het_beginscherm() -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true})
	Staat.gegevens.merge({"klaar": [1, 2, 3, 4, 5], "hoofdstuk": 6, "thuis": ["baa", "alif", "noen", "raa"], "tas": ["kwast", "briefje"]}, true)
	gelijk(Staat.waar_verder(), 6, "daar gaat de deur heen")
	h.speel(Staat.waar_verder())
	if await _wacht(func() -> bool: return h.regie != null and h.regie.paneel != null and not h._wisselt, "hoofdstukje 6"): await _ochtend(h.regie, "van de deur")
	await _eind()
