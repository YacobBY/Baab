# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wat er van hoofdstukje 4 klaargezet wordt tijdens het slot van het vorige (Hoofd.laad_vooruit): elk stuk lukt, en verandert niets aan wat het spel onthoudt.
func test_elk_stuk_lukt_en_verandert_niets() -> void:
	var h := await hoofd()
	var voor := JSON.stringify(Staat.gegevens)
	var stukken: Array = load("res://verhaal/hoofdstuk4.gd").vooruit()
	waar(stukken.size() > 25, "in kleine stukjes: %d" % stukken.size())
	var onder := Control.new()
	onder.size = h.size
	h.add_child(onder)
	for i in stukken.size():
		var had := onder.get_child_count()
		stukken[i].call(onder)
		await beelden(2)
		waar(onder.get_child_count() >= had, "stuk %d haalt niets weg" % i)
	onder.free()
	await beelden(2)
	gelijk([JSON.stringify(Staat.gegevens), h.naam, h.regie, Geluid.mist], [voor, "titel", null, []], "er is niets veranderd, en er loopt nog geen verhaal")
	ruim_op()
