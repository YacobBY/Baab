# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Van de blik door de poort naar hoofdstukje 2: het kind drukt op verder, en staat weer op de kade. De poort is open, en de bootjes liggen weer op zee.
func test_verder_na_de_poort() -> void:
	for pet: bool in [true, false]:
		await _begin({"kent_stip": true, "weet_van_stip": true})
		Staat.gegevens.merge({"thuis": ["baa", "alif"], "tas": ["verf", "thee"] + (["pet"] if pet else []), "klaar": [1], "hoofdstuk": 2}, true)
		h.ga("kijkje", {"zin": "wie_staat_daar", "straks": ""})
		if await _wacht(func() -> bool: return h.naam == "kijkje" and h.scherm.get_node_or_null("verder") != null, "de knoppen"):
			_tik_midden(h.scherm.get_node("verder"))
			await _wacht(func() -> bool: return h.regie != null and h.regie.paneel != null and not h._wisselt, "hoofdstukje 2")
			var r: Regie = h.regie
			await _wacht(func() -> bool: return "roep_eerst_de_bootjes" in zinnen, "Stip vraagt om de bootjes")
			gelijk([r.nummer, r.reis.plek, zinnen.slice(0, 2)], [2, "kade", ["poort_is_open", "roep_eerst_de_bootjes"]], "Stip zegt waar het verhaal was")
			gelijk([Staat.tas, r.wereld.ding("pet")["s"].visible], [["verf", "thee"] + (["pet"] if pet else []), not pet], "wie de pet al vond heeft hem nog; anders ligt hij op de kruk")
			gelijk([str(r.wereld.ding("poort")["naam"]), r.bootjes.map(func(b: Bootje) -> Array: return [b.letter, b.lading, b.doek, b.position.y < 125.0])], ["poort#open", [["baa", "bananen", true, true], ["alif", "kist", true, true]]], "de poort is open, en op zee wachten twee bootjes")
		await _eind()
