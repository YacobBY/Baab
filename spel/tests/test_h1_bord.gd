# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het bord van de poort, in echte tijd.

## Tijdens het schrijven staat het bord klein boven het tekenvlak, en daarna komt het weer naar je toe.
func test_het_bord_maakt_plaats() -> void:
	await _vanaf("alif")
	for q: Array in [["bord_alif", "bord_schrijven"], ["bord_schrijven", "bord_lezen"]]:
		if not await _tot(q[0], "schrijf"): break
		var r: Regie = h.regie
		await _s(0.5)                                         # het tekenvlak schuift nog
		waar(r.bord.scale.x < 0.75 and r.bord.get_global_rect().end.y <= r.vlak.get_global_rect().position.y, "%s: klein, boven het tekenvlak: %s, %s" % [q[0], r.bord.get_global_rect(), r.vlak.get_global_rect()])
		if not await _tot(q[1]): break
		gelijk([r.bord.scale, r.stip.visible], [Vector2.ONE, true], "en daarna groot, met Stip eronder")
	await _eind()

## Zonder microfoon leest het kind zelf, letter voor letter. Dan schrijft het de eerste, en die staat op het bord zoals het hem leerde: los van de rest. En dan
## gaat de poort open.
func test_zelf_lezen_en_de_poort() -> void:
	await _vanaf("alif")
	if await _tot("bord_lezen") and await _wacht(func() -> bool: return "nu_jij" in zinnen, "nu jij"):
		var r: Regie = h.regie
		_vaart(1.0)
		await _tot("bord_lezen", "zelf")
		var begon := tijd
		var licht := []
		await _wacht(func() -> bool:
			for i in 3: if r.bord._letters[i].doel == 1.0 and not i in licht: licht.append(i)
			return r._wacht["soort"] != "zelf", "uitgelezen")
		waar(tijd - begon > 2.0, "drie letters, elk een tel: %.1f" % (tijd - begon))
		gelijk(licht, [0, 1, 2], "ze lichten een voor een op")
		_vaart(SNEL)
		if await _tot("bord_lezen", "schrijf"):
			gelijk([zinnen[-1], r._wacht["wat"]], ["schrijf_de_eerste", "baa"], "de eerste letter")
			gelijk([r.bord._los, r.bord._los_ver], [0, 1.0], "stapt uit het bord")
		# het bord gaat weg, en het kind tikt meteen op de poort: die gaat juist open
		var raak := [0]
		r.wereld.getikt.connect(func(id: String) -> void: if id == "poort": raak[0] += 1)
		await _tot("poort", "", func(_r: Regie) -> void:
			if r._stap != "bord_lezen" or r.bord != null: return
			_vaart(1.0)
			_tik_op("poort"))
		_vaart(SNEL)
		waar(raak[0] > 0 and not "dicht_eerst_het_bord" in zinnen, "Stip zegt niet dat hij dicht is (%d tikken)" % raak[0])
		_tik_op("kruk")                                       # daar wil Stip nog iets over zeggen
		await _tot("kijkje")
		waar(r.gestopt, "maar op het slotscherm is het verhaal uit")
	await _eind()

## Met een microfoon hoort de poort het kind, en dan hoeft het de eerste letter niet nog eens te schrijven. Hoorde het oor alleen een stem, dan zegt Stip niet dat
## hij het woord hoorde.
func test_met_een_stem() -> void:
	for hoort: String in ["goed", "stem"]:
		_met_microfoon(hoort)
		await _vanaf("alif")
		await _tot("kijkje")
		gelijk(["schrijf_de_eerste" in zinnen, "hij_hoorde_je" in zinnen], [false, hoort == "goed"], hoort)
		await _eind()

## Op een tablet is van dichtbij het grootste deel van de poort niet te zien: hij gaat open als het beeld weer gewoon is.
func test_de_poort_op_een_tablet() -> void:
	await _vanaf("alif", Vector2i(540, 720))
	var deel := [0.0]
	await _tot("poort", "", func(r: Regie) -> void:
		if not str(r.wereld.ding("poort").get("naam", "")).ends_with("poort#open"): return
		var poort: Rect2 = r.wereld.ding_vlak("poort")
		deel[0] = poort.intersection(Rect2(Vector2.ZERO, r.paneel.position + Vector2(r.paneel.size.x, 0.0))).get_area() / poort.get_area())
	waar(deel[0] > 0.9, "de open poort is te zien: %.2f" % deel[0])
	await _eind()
