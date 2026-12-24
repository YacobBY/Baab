# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wat er voor hoofdstukje 3 vast klaargezet wordt, tijdens het slot van het vorige. Elk stuk draait een keer, en laat niets achter in wat het spel onthoudt.

func test_elk_stuk_lukt_en_laat_niets_achter() -> void:
	var h := await hoofd()
	var voor := JSON.stringify(Staat.gegevens)
	var onder := Control.new()
	onder.size = h.size
	h.add_child(onder)
	var stukken: Array = load("res://verhaal/hoofdstuk3.gd").vooruit()
	for stuk: Callable in stukken:
		var had := onder.get_child_count()
		stuk.call(onder)
		await beelden(2)
		waar(onder.get_child_count() >= had, "er verdween iets")
	waar(onder.get_child_count() >= 30, "er kwam maar weinig in beeld: %d" % onder.get_child_count())
	for wat: String in ["res://plekken/werkplaats/achter.png", "res://plekken/plein/achter.png", "res://plekken/kade/achter.png", "res://beeld/dieren/baba.png", "res://beeld/dieren/rana.png", "res://beeld/dieren/nabil.png", "res://beeld/portretten/rana.png"]:
		waar(Platen._texturen.get(wat) != null, "%s staat klaar" % wat)
	for l: String in ["baa", "alif", "noen", "raa"]:
		waar(LetterFiguur._gemaakt.has("%s %s" % [l, Roepen.LETTER]), l + " staat klaar om te roepen")
		waar(LetterFiguur._gemaakt.has("%s %s" % [l, Slot.HOOG]), l + " staat klaar om te zwaaien")
	onder.free()
	await beelden(2)
	gelijk(JSON.stringify(Staat.gegevens), voor, "wat het spel onthoudt")
	gelijk(Geluid.mist, [], "geluiden die er niet zijn")
	gelijk(h.regie, null, "er loopt nog geen verhaal")
	ruim_op()
