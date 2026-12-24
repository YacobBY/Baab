# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wat er voor hoofdstukje 6 vast klaargezet wordt, tijdens het slot van het vorige. Elk stuk draait een keer, en laat niets achter in wat het spel onthoudt.

func test_elk_stuk_lukt_en_laat_niets_achter() -> void:
	var h := await hoofd()
	var voor := JSON.stringify(Staat.gegevens)
	var onder := Control.new()
	onder.size = h.size
	h.add_child(onder)
	Hoofd.klaar_voor = 6
	for stuk: Callable in load("res://verhaal/hoofdstuk6.gd").vooruit():
		var had := onder.get_child_count()
		stuk.call(onder)
		await beelden(2)
		waar(onder.get_child_count() >= had, "er verdween iets")
	waar(onder.get_child_count() >= 25, "er kwam maar weinig in beeld: %d" % onder.get_child_count())
	for wat: String in ["res://plekken/kade/achter.png", "res://plekken/heuvel/achter.png", "res://plekken/heuvel/dingen.png", "res://beeld/dieren/noera.png", "res://beeld/dieren/yara.png", "res://beeld/dieren/rana.png",
			"res://beeld/dieren/tuinman.png", "res://beeld/dieren/tuinman@thee.png", "res://beeld/portretten/tuinman.png", "res://beeld/bootjes2.png", "res://beeld/spul2.png", "res://beeld/licht2.png"]:
		waar(Platen._texturen.get(wat) != null, "%s staat klaar" % wat)
	for l: String in ["baa", "alif", "noen", "raa", "taa", "waaw"]: waar(LetterFiguur._gemaakt.keys().any(func(k: String) -> bool: return k.begins_with(l + " ")), l + " staat klaar om te zwaaien")
	waar(LetterFiguur._gemaakt.has("waaw 42.0"), "en Waaw om uit de bes te komen: %s" % [LetterFiguur._gemaakt.keys()])
	onder.free()
	await beelden(2)
	gelijk(JSON.stringify(Staat.gegevens), voor, "wat het spel onthoudt")
	gelijk(Geluid.mist, [], "geluiden die er niet zijn")
	gelijk(h.regie, null, "er loopt nog geen verhaal")
	ruim_op()
