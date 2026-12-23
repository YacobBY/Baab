# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
func test_begint_op_de_titel() -> void:
	var h := await hoofd()
	gelijk(h.naam, "titel", "eerste scherm")
	past(h, "titel")
	ruim_op()
func test_kade_laadt() -> void:
	var h := await hoofd()
	await h.ga("wereld", {"plek": "kade", "speler": "konijn", "maatje": "muis"})
	gelijk(h.naam, "wereld", "scherm")
	for id: String in ["sloep", "meeuw", "krab", "kruk", "stadsbord", "toren", "poort", "paal"]: waar(h.scherm.vlakken().keys().any(func(k: String) -> bool: return k.contains(id)), "te tikken: " + id)
	ruim_op()
func test_woorden() -> void:
	gelijk(Woorden.woord("baab")["latijn"], "baab", "latijn")
	gelijk(Woorden.woord("baab")["hokjes"].size(), 2, "hokjes")
