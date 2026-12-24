# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
func test_begint_op_de_titel() -> void:
	var h := await hoofd()
	gelijk(h.naam, "titel", "eerste scherm")
	past(h, "titel")
	ruim_op()
func test_kade_laadt() -> void:
	var h := await hoofd()
	await h.ga("wereld", {"plek": "kade", "speler": "konijn", "maatje": Stipje.PLAAT})
	gelijk(h.naam, "wereld", "scherm")
	for id: String in ["sloep", "meeuw", "krab", "kruk", "stadsbord", "toren", "poort", "paal"]: waar(h.scherm.vlakken().keys().any(func(k: String) -> bool: return k.contains(id)), "te tikken: " + id)
	ruim_op()
func test_woorden() -> void:
	gelijk(Woorden.woord("baab")["latijn"], "baab", "latijn")
	gelijk(Woorden.woord("baab")["hokjes"].size(), 2, "hokjes")

## Het volgende hoofdstukje wordt klaargezet, en intussen is het spel er niet meer (een proef die klaar is, het venster dat dichtgaat): dat geeft geen fout.
func test_weg_tijdens_het_klaarzetten() -> void:
	for rustig: float in [0.0, 0.15]:
		var h := await hoofd()
		Hoofd.rust = false
		h.laad_vooruit.call_deferred(1, rustig)               # zo is de proef steeds net iets eerder aan de beurt dan het klaarzetten, en ruimt hij het spel op voor zijn neus
		await beelden(4)
		ruim_op()
		for i in 20: await beelden()
		await boom().create_timer(0.3).timeout
	Geluid.zwijg()

## De proefspeler springt meteen naar hoofdstukje 5 (speel.mjs --hoofdstuk 5). Gaat zijn kind daar weg voor er iets af is, dan gaat de deur daar weer heen, en niet naar hoofdstukje 1.
func test_de_proefspeler_springt_vooruit() -> void:
	var h := await hoofd()
	h._op_bericht("speel", {"hoofdstuk": 5})
	await beelden(3)
	h.regie.naar_de_deur()
	await beelden(3)
	gelijk([h.naam, Staat.waar_verder()], ["titel", 5], "de deur")
	ruim_op()
