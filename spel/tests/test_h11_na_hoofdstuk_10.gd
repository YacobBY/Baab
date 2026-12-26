# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Van het eind van verhaal 2 naar het begin van verhaal 3: het kind drukt op verder, en het is ochtend bij de grote trap. Ook van het beginscherm af komt het hier.

const ACHT := ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"]

func _ochtend(r: Regie, wat: String) -> void:
	gelijk([r.nummer, r.reis.plek, r.avond], [11, "grotetrap", false], wat + ": het is ochtend bij de grote trap")
	gelijk([r.wereld.ding("boekdeur")["naam"], r.wereld.ding("luikje")["naam"], r.wereld.ding("kar")["naam"], r.wereld.dier("baba").plaat], ["boekdeur#dicht", "luikje#dicht", "kar#doek", "baba@plank"], wat + ": de deur is dicht, en Baba staat ervoor met zijn plank")
	gelijk([Staat.tas, Staat.gegevens["thuis"]], [["kwast", "briefje"], ACHT], wat + ": in de tas zitten de kwast en het briefje, en acht letters zijn thuis")
	waar(r._opschriften["boekdeur"].waar("kaaf").all(func(i: int) -> bool: return not r._opschriften["boekdeur"].is_wakker(i)), wat + ": het bord slaapt")
	await _wacht(func() -> bool: return "vandaag_zoeken_we_het_boek" in zinnen, wat + ": Stip zegt wat er vandaag gebeurt")

func _klaar_met(tot: int) -> Dictionary: return {"klaar": range(1, tot + 1), "hoofdstuk": tot + 1, "thuis": ACHT.duplicate(), "tas": ["kwast", "briefje"]}

func test_vanaf_het_beginscherm() -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true})
	Staat.gegevens.merge(_klaar_met(10), true)
	gelijk(Staat.waar_verder(), 11, "daar gaat de deur heen")
	h.speel(Staat.waar_verder())
	if await _wacht(func() -> bool: return h.regie != null and h.regie.paneel != null and not h._wisselt, "hoofdstukje 11"): await _ochtend(h.regie, "van de deur")
	await _eind()

## Aan het eind van verhaal 2 staat nu de knop verder, en geen knop terug: er is weer een deur.
func test_verder_na_hoofdstuk_10() -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true})
	Staat.gegevens.merge(_klaar_met(9), true)
	h.speel(10)
	if await _wacht(func() -> bool: return h.regie != null and h.regie.paneel != null and not h._wisselt, "hoofdstukje 10"):
		var r: Regie = h.regie
		r.slot()
		if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen"):
			_tik_midden(r._boven.get_node("slot/verder"))
			if await _wacht(_ander_verhaal.bind(r.get_instance_id()), "hoofdstukje 11"): await _ochtend(h.regie, "na verder")
	await _eind()

## Op het briefje werd aan het eind van verhaal 2 een letter wakker. Die blijft wakker, en speelt het kind een eerder hoofdstukje nog eens, dan slaapt hij daar weer.
func test_waaw_blijft_wakker_op_het_briefje() -> void:
	var was := Staat.nu
	for q: Array in [[6, "tas/briefje"], [10, "tas/briefje"], [11, "tas/briefje_waaw"], [15, "tas/briefje_waaw"]]:
		Staat.nu = q[0]
		gelijk(Paneel.plaat_van("tas/briefje"), q[1], "in hoofdstukje %d" % q[0])
		waar(Platen.heeft("spul", q[1]), "en dat plaatje is er")
	gelijk(Paneel.plaat_van("tas/kwast"), "tas/kwast", "de rest blijft zoals het is")
	Staat.nu = was
