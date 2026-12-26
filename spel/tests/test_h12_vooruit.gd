# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wat er van hoofdstukje 12 alvast klaargezet wordt, tijdens het slot van het vorige: elk stuk lukt, en het laat niets achter.

func test_elk_stuk_lukt_en_laat_niets_achter() -> void:
	var h := await hoofd()
	var voor := JSON.stringify(Staat.gegevens)
	var onder := Control.new()
	onder.size = h.size
	h.add_child(onder)
	Geluid.mist.clear()
	for stuk: Callable in load("res://verhaal/hoofdstuk12.gd").vooruit():
		var had := onder.get_child_count()
		stuk.call(onder)
		await beelden(2)
		waar(onder.get_child_count() >= had, "er verdween iets")
	waar(onder.get_child_count() >= 20, "er hing maar weinig klaar: %d" % onder.get_child_count())
	onder.free()
	await beelden(2)
	gelijk(JSON.stringify(Staat.gegevens), voor, "wat het spel onthoudt")
	gelijk(Geluid._plek_laag, "", "de leeszaal klinkt nog niet")
	gelijk(Geluid.mist, [], "geluiden die er niet zijn")
	gelijk(h.regie, null, "er loopt nog geen verhaal")
	ruim_op()
