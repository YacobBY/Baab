# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wat er voor hoofdstukje 11 vast klaargezet wordt, tijdens het slot van het vorige. Elk stuk draait een keer, en laat niets achter in wat het spel onthoudt.

func test_elk_stuk_lukt_en_laat_niets_achter() -> void:
	var h := await hoofd()
	var voor := JSON.stringify(Staat.gegevens)
	var onder := Control.new()
	onder.size = h.size
	h.add_child(onder)
	Hoofd.klaar_voor = 11
	for stuk: Callable in load("res://verhaal/hoofdstuk11.gd").vooruit():
		var had := onder.get_child_count()
		stuk.call(onder)
		await beelden(2)
		waar(onder.get_child_count() >= had, "er verdween iets")
	waar(onder.get_child_count() >= 20, "er kwam maar weinig in beeld: %d" % onder.get_child_count())
	for wat: String in ["res://plekken/grotetrap/achter.png", "res://plekken/grotetrap/dingen.png", "res://beeld/dieren/baba@plank.png", "res://beeld/dieren/rana.png", "res://beeld/dieren/leeuw@ogen.png", "res://beeld/dieren/leeuw@deur.png",
			"res://beeld/portretten/baba.png", "res://beeld/portretten/leeuw@ogen.png", "res://beeld/portretten/leeuw.png", "res://beeld/licht3.png"]:
		waar(Platen._texturen.get(wat) != null, "%s staat klaar" % wat)
	for l: String in ["baa", "alif", "kaaf"]: waar(LetterFiguur._gemaakt.keys().any(func(k: String) -> bool: return k.begins_with(l + " ")), l + " staat klaar")
	waar(LetterFiguur._gemaakt.has("kaaf 58.0"), "en Kaaf om uit de kar te komen: %s" % [LetterFiguur._gemaakt.keys()])
	onder.free()
	await beelden(2)
	gelijk(JSON.stringify(Staat.gegevens), voor, "wat het spel onthoudt")
	gelijk(Geluid.mist, [], "geluiden die er niet zijn")
	gelijk(h.regie, null, "er loopt nog geen verhaal")
	ruim_op()
