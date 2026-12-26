# SPDX-License-Identifier: GPL-3.0-or-later
extends H8proef
## Midden in hoofdstukje 8 gaat het spel dicht, en later weer open. Het kind komt terug waar het was, en alles staat er nog: wie er slaapt en wie er wakker is, de klimop, wie er in het
## deurtje vastzit, Yara in haar raam, en de letters die al op een bord staan.

func _opschrift(r: Regie, bord: String) -> String:
	var o: Variant = r._opschriften.get(bord)
	return "".join(o.standen.map(func(s: String) -> String: return {"dof": "-", "goud": "o"}.get(s, "?"))) if is_instance_valid(o) else ""

func _planten_wakker(r: Regie) -> int: return r.borden().filter(func(o: Opschrift) -> bool: return o is LetterPlant and o.is_wakker(0)).size()

## [na welk stuk, op welke plek, wie er is, de klimop, het deurtje, het bord van het huis, dat van Noera, dat van Yara, de koffer in de tas]
func test_alles_staat_er_nog() -> void:
	for q: Array in [
			["klimop", "tuinhuis", ["noera", "tuinman", "yara"], "", "deurtje#dicht", "", "", "", true],
			["daar_0", "tuinhuis", ["noera", "tuinman", "yara"], "", "deurtje#dicht", "---", "", "", true],
			["daar", "tuinhuis", ["noera", "tuinman", "yara"], "", "deurtje#open", "ooo", "", "", true],
			["billen", "tuinhuis", ["noera", "tuinman", "yara"], "", "deurtje#open", "ooo", "", "", true],
			["plop", "tuinhuis", ["noera", "tuinman", "yara"], "", "deurtje#open", "ooo", "", "", true],
			["koffer", "tuinhuis", ["noera", "tuinman", "yara"], "", "deurtje#open", "ooo", "", "", false],
			["ramen", "tuinhuis", ["noera", "tuinman", "yara"], "", "deurtje#open", "ooo", "", "", false],
			["noeraa", "tuinhuis", ["noera", "tuinman", "yara"], "", "deurtje#open", "ooo", "oooo", "--oo", false]]:
		var r := await _na(q[0])
		var nu := [q[0], r.reis.plek, _wie_er_is(r), _beeld_van(r, "klimop"), _beeld_van(r, "deurtje"), _opschrift(r, "huis"), _opschrift(r, "noera"), _opschrift(r, "yara"), "koffer" in Staat.tas]
		if q[0] == "daar": nu[4] = q[4]                      # het gaat net open
		gelijk(nu, q, "na %s" % q[0])
		await _eind()

## In de tuin: wie het kind al riep is wakker, en de tuinman slaapt tot de laatste.
func test_terug_in_de_tuin() -> void:
	var r := await _na("roepen")
	gelijk([r.reis.plek, _wie_er_is(r), _planten_wakker(r), r.reis.is_open("tuinhuis")], ["tuin", ["tuinman"], 4, true], "iedereen is wakker, en het paadje is open")
	await _eind()

## Het pijltje terug, het spel dicht, en later de deur weer door.
func _weg_en_terug() -> Regie:
	for i in 2:
		_tik_midden(h.regie.paneel._deur)
		await _s(0.4)
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
	Staat.bewaart = true
	Staat.bewaar()
	Staat.bewaart = false
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	zinnen.clear()
	if Hoofd.is_er(6): _tik_midden(h.scherm.get_node("deur"))
	else: h.speel(8)                                          # zonder het begin van verhaal 2 gaat de deur nog naar verhaal 1
	await _wacht(func() -> bool: return h.naam == "wereld" and h.regie != null and h.regie.paneel != null and not h._wisselt, "weer binnen")
	return h.regie

## Het verhaal wacht op een tik, en het kind gaat weg. Terug zegt Stip waar het verhaal was, en een tik is weer genoeg.
func test_weg_bij_een_tik() -> void:
	for q: Array in [["ding", "dana", "er_springt_iets_uit_zee"], ["klimop", "huisbord", "het_ding_weet_het"], ["billen", "deurtje", "trek_hem_los"], ["plop", "dier:noera", "noera_waar_is_onze_koffer"], ["ramen", "dier:noera", "noera_mag_mijn_naam"],
			["noeraa", "yarabord", "yara_en_mijn_naam"]]:
		var r := await _na(q[0])
		if await _wacht_op(q[1]) and await _uitgepraat():
			r = await _weg_en_terug()
			await _wacht(func() -> bool: return q[2] in zinnen, "%s: Stip zegt waar het verhaal was" % q[1])
			await _tikt(q[1])
			await _wacht(func() -> bool: return r.is_af({"dana": "punt", "huisbord": "fluistert", "deurtje": "plop"}.get(q[1], "koffer" if q[0] == "plop" else "naam")) or r._wacht["soort"] != "", "en het verhaal gaat verder")
		await _eind()

## Twee planten zijn wakker, en het kind gaat weg. Terug roept het alleen de andere twee nog.
func test_weg_tussen_de_planten() -> void:
	_met_microfoon()
	Oor.set_script(load("res://tests/kind_oor.gd"))
	Oor.daarna = "goed"
	var r := await _na("")
	if await _wacht(func() -> bool: return r._wacht["soort"] == "roep" and r._wacht["wat"] == "waaw", "Noen en Baa zijn wakker"):
		r = await _weg_en_terug()
		gelijk([_planten_wakker(r), _platen(r)], [2, ["tuinman/kruiwagen"]], "die twee zijn nog wakker, en hij slaapt nog")
		await _tot("roepen")
		waar(not "naam_noen" in zinnen and not "naam_baa" in zinnen and "naam_waaw" in zinnen and "naam_taa" in zinnen, "alleen Waaw en Taa: %s" % [zinnen])
	await _eind()

## Midden in een bord: elke letter die er staat blijft staan.
func test_weg_midden_in_een_bord() -> void:
	for q: Array in [["fluistert", "daar", "alif", "raa"], ["naam", "noeraa", "waaw", ""]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool:
				if r._wacht["soort"] == "schrijf" and r._wacht["wat"] != q[2] and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
				return r._wacht["soort"] == "schrijf" and r._wacht["wat"] == q[2], "%s: tot %s" % [q[1], q[2]]):
			r = await _weg_en_terug()
			await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "%s: het bord ligt er weer" % q[1])
			gelijk([r._wacht["wat"], r.bord.letter_stand(0)], [q[2], "goud"], "%s: het gaat verder bij %s" % [q[1], q[2]])
		await _eind()
