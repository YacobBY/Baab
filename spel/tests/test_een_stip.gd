# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Echt
## Gaat een leesbord dicht, dan gaat Stip met haar plank mee, en pas daarna staat ze weer op de plek zelf. Eerst zag je haar 0,2 tel lang twee keer.

## Hoeveel keer Stip nu te zien is: van dichtbij op haar plank, en klein op de plek.
func _stippen(r: Regie) -> int:
	var uit := int(r.wereld.dier("maatje") != null and r.wereld.dier("maatje").visible)
	for n: Node in r._boven.get_children(): uit += int(n is Stipje and not n.is_queued_for_deletion() and n.is_visible_in_tree() and n.modulate.a > 0.02)
	return uit

## Kijkt van een halve tel voor het bord dichtgaat tot een halve tel erna, op gewone snelheid: het gaat om een paar beelden.
func _bord_gaat_dicht(wat: String) -> void:
	var r: Regie = h.regie
	if not await _wacht(func() -> bool: return r.bord != null, "%s: het bord komt" % wat): return
	var meest := [0, 0]
	var dicht := [-1.0]
	_vaart(2.0)
	await _wacht(func() -> bool:
		if h._wisselt or not r.op_plek(): return true
		if r.bord == null and dicht[0] < 0.0: dicht[0] = tijd
		meest[0] = maxi(meest[0], _stippen(r))
		meest[1] += int(dicht[0] >= 0.0 and tijd - dicht[0] < 0.2)
		if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
		return dicht[0] >= 0.0 and tijd - dicht[0] > 0.5, "%s: het bord gaat dicht" % wat)
	waar(meest[1] >= 3, "%s: er waren beelden terwijl het bord wegging: %d" % [wat, meest[1]])
	gelijk(meest[0], 1, "%s: Stip is er nooit twee keer" % wat)
	if r.op_plek(): gelijk(_stippen(r), 1, "%s: en daarna staat ze weer op de plek" % wat)
	_vaart(SNEL)

func test_de_poort_van_hoofdstukje_1() -> void:
	_met_microfoon("goed")
	await _vanaf("alif")
	if await _tot("bord_lezen"): await _bord_gaat_dicht("de poort")
	await _eind()

func test_het_bord_van_de_hut_en_het_roepbord() -> void:
	for stuk: String in ["hutbord", "roepbord"]:
		_met_microfoon("goed")
		await _vanaf_stuk(stuk)
		if stuk == "roepbord" or await _tot("hutbord", "roep"): await _bord_gaat_dicht(stuk)
		await _eind()

## Tikt het kind op een bord dat licht geeft, dan leest het zich voor, en gaat het ook zo weer dicht. Tikt het intussen op wat het verhaal vraagt, dan is het bord meteen weg, en Stip
## is er toch.
func test_een_bord_dat_zich_voorleest() -> void:
	await _vanaf_stuk("wekken")
	if await _tot("wekken", "tik") and await _wacht(func() -> bool: return not h.regie.bezig(), "het is stil"):
		_tik_op("hutbord")
		await _bord_gaat_dicht("het bordje van de hut")
		await _s(1.0)
		_tik_op("hutbord")
		if await _wacht(func() -> bool: return h.regie.bord != null, "nog eens"):
			h.regie.sluit_bord()
			h.regie.toon_bord("baabaa", ["goud", "goud", "goud", "goud"])      # er komt meteen een ander bord
			await _s(0.6)
			gelijk(_stippen(h.regie), 1, "dan staat ze daar op haar plank, en niet ook nog op de plek")
			h.regie.sluit_bord()
			await _s(0.5)
			gelijk([_stippen(h.regie), h.regie.wereld.dier("maatje").visible], [1, true], "en dan staat ze weer op de plek")
	await _eind()
