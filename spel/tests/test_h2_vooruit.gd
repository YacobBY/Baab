# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wat er klaargezet wordt terwijl het slot van hoofdstukje 1 er staat, of terwijl het spel laadt: elk stuk lukt, je merkt er niets van, en het laat niets achter.
func test_elk_stuk_lukt_en_laat_niets_achter() -> void:
	var h := await hoofd()
	var voor := JSON.stringify(Staat.gegevens)
	var onder := Control.new()
	onder.size = h.size
	h.add_child(onder)
	var plek := Staat.plek
	for stuk: Callable in load("res://verhaal/hoofdstuk2.gd").vooruit():
		stuk.call(onder)
		await beelden(2)
	waar(onder.get_child_count() >= 14, "er hing maar weinig klaar: %d" % onder.get_child_count())
	onder.free()
	Staat.plek = plek
	await beelden(2)
	gelijk(JSON.stringify(Staat.gegevens), voor, "wat het spel onthoudt")
	gelijk([h.naam, h.regie, Geluid.mist], ["titel", null, []], "het beginscherm staat er nog, er loopt geen verhaal, en alle geluiden zijn er")
	ruim_op()
