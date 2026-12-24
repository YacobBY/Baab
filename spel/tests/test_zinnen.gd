# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wie zegt welk stukje van een zin (kern/zinnen.gd): de Nederlandse stem de woorden, de Arabische stem de letter.

func test_stukken() -> void:
	gelijk(Zinnen.stukken("Hij heet {Baa}."), [["nl", "Hij heet"], ["ar", "naam_baa", "Baa"]], "een letter aan het eind; de punt is geen eigen stukje")
	gelijk(Zinnen.stukken("{Baab|woord_baab}. Dat is een deur."), [["ar", "woord_baab", "Baab"], ["nl", ". Dat is een deur."]], "een woord vooraan")
	gelijk(Zinnen.stukken("{Baa} en {Noen} zijn hier even smal.").map(func(d: Array) -> String: return d[0]), ["ar", "nl", "ar", "nl"], "twee letters")
	gelijk(Zinnen.stukken("Stip!"), [["nl", "Stip!"]], "een gewone zin")

func test_ballon() -> void:
	gelijk(Zinnen.tekst("hij_heet_baa"), "Hij heet Baa.", "in de ballon staan geen accolades")
	gelijk(Zinnen.tekst("hij_zegt_b"), "Hij zegt: b.", "ook niet bij een klank")
	for id: String in Zinnen.alle(): waar(not "{" in Zinnen.tekst(id) and not "|" in Zinnen.tekst(id) and Zinnen.tekst(id) != "", "%s: %s" % [id, Zinnen.tekst(id)])

func test_opnames() -> void:
	gelijk(Zinnen.delen("stip"), ["nl/stip"], "een gewone zin is een opname")
	gelijk(Zinnen.delen("hij_zegt_b"), ["nl/hij_zegt_b-1", "ar/klank_baa"], "Stip zegt het Nederlands, de letter zijn klank")
	gelijk(Zinnen.delen("baab_dat_is_een_deur"), ["ar/woord_baab", "nl/baab_dat_is_een_deur-1"], "eerst het Arabisch")
	gelijk(Zinnen.woorden_van("nl/hij_zegt_b-1"), "Hij zegt:", "de woorden van een stukje")
	for id: String in Zinnen.alle():                            # elke zin van een hoofdstukje dat er al is heeft een stem voor zijn Nederlandse woorden
		if ResourceLoader.exists("res://verhaal/hoofdstuk%d.gd" % int(Zinnen.van(id).get("vanaf", 1))):
			for d: String in Zinnen.delen(id): waar(not d.begins_with("nl/") or Zinnen.is_er(d), "%s is er" % d)
