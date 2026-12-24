# SPDX-License-Identifier: GPL-3.0-or-later
extends H2Kind
## Een kind dat niets zegt. Dan doet de hand het: per rijtje een letter, en bij het woord de eerste.
func test_wie_niets_zegt_schrijft() -> void:
	var u := await _speel_2("stil")
	gelijk(u["telt"]["schrijf_keer"], 6.0, "een letter bij de bootjes, een bij het wekken, en de eerste letter van het woord erbij")
	gelijk(u["telt"].get("lees_hand", 0.0), 1.0, "het woord doet de hand")
	gelijk(u["zei"].count("schrijf_in_de_lucht"), 2, "twee keer schrijft het in de lucht")
	gelijk([u["tas"], u["klaar"]], [["thee", "kwast"], [2]], "en het heeft hetzelfde als wie wel roept")
	var luisterde: Array = u["vroeg"].filter(func(q: Array) -> bool: return q == ["woord_baab"])
	gelijk(luisterde.size(), 1, "wie al vaker stil bleef krijgt bij het woord nog een korte kans")

func test_alleen_stil_bij_het_woord() -> void:
	var r := await _bij("deur", ["pet"])
	Oor.daarna = "stil"
	oor = "stil"
	await _speel_door(func() -> bool: return r.is_af("deur"))
	gelijk(Oor.gevraagd.count(["woord_baab"]), 3, "eerst de namen, dan de stukjes, en elke keer mag het weer")
	waar("schrijf_de_eerste" in zei, "dan schrijft het de eerste letter")
	await _klaar()
