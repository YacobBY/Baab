# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wat er voor hoofdstukje 33 vast klaargezet wordt, tijdens het slot van het vorige. Elk stuk draait een keer, en laat niets achter in wat het spel onthoudt.

func test_elk_stuk_lukt_en_laat_niets_achter() -> void:
	var h := await hoofd()
	var voor := JSON.stringify(Staat.gegevens)
	var onder := Control.new()
	onder.size = h.size
	h.add_child(onder)
	Hoofd.klaar_voor = 33
	for stuk: Callable in load("res://verhaal/hoofdstuk33.gd").vooruit():
		var had := onder.get_child_count()
		stuk.call(onder)
		await beelden(2)
		waar(onder.get_child_count() >= had, "er verdween iets")
	waar(onder.get_child_count() >= 12, "er kwam maar weinig in beeld: %d" % onder.get_child_count())
	for wat: String in ["res://plekken/wachterskamer/achter.png", "res://plekken/wachterskamer/dingen.png", "res://plekken/trapgat/dingen.png", "res://beeld/dieren/wachter.png", "res://beeld/dieren/wachter@bril.png", "res://beeld/dieren/baba@trommel.png", "res://beeld/dieren/stip@snoep.png", "res://beeld/licht23.png", "res://beeld/spul20.png"]:
		waar(Platen._texturen.get(wat) != null, "%s staat klaar" % wat)
	waar(LetterFiguur._gemaakt.has("dhaa_dik 62.0"), "Zaa staat klaar, om van de trommel te komen: %s" % [LetterFiguur._gemaakt.keys()])
	onder.free()
	await beelden(2)
	gelijk(JSON.stringify(Staat.gegevens), voor, "wat het spel onthoudt")
	gelijk(Geluid.mist, [], "geluiden die er niet zijn")
	gelijk(h.regie, null, "er loopt nog geen verhaal")
	ruim_op()
