# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Stip hupt naar iets toe om het aan te wijzen, en blijft daar staan wijzen, ook als er vlakbij iemand staat.

const Nep := preload("res://tests/nep/nepplekken.gd")

func test_stip_blijft_wijzen() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk2.gd"}
	Nep.zet_klaar()
	await _in(2, {"af": ["roep_baa", "bananen", "nabil", "pet_vinden", "pet", "deur", "ketel", "water", "lucifers"], "plek": "nephuis", "tas": ["ketel_vol", "lucifers"], "dieren": {"baba": {"plek": "nephuis", "staplek": "baba", "plaat": "muis"}}})
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r.wachten.wacht_nu and not r.bezig() and not r.wereld.dier("speler").loopt() and not r.wereld.dier("maatje").loopt(), "het verhaal wacht"):
		var m: Node2D = r.wereld.dier("maatje")
		var daar: Vector2 = r.wereld.staplek("stip_sloep")
		r.wereld.dier("speler").zet_neer(r.wereld.staplek("paal"))      # het kind staat een eindje verderop ...
		r.wereld.dier("baba").zet_neer(daar + Vector2(14, 8))           # ... en Baba vlak naast het plekje waar Stip straks staat
		await _s(1.0)
		r._wijs_aan("sloep")
		if await _wacht(func() -> bool: return m.voxel.distance_to(daar) < 0.5 and not m.loopt(), "Stip staat erbij"):
			await _s(1.4)
			waar(m.voxel.distance_to(daar) < 0.5, "en ze staat er nog: %s, en niet %s" % [daar, m.voxel])
			gelijk(m.beeld(), "wijs", "en wijst")
	await _eind()
	Hoofd.boek = {}
	Nep.ruim_op()

## Het kind is op het plein, en het verhaal wacht op een tik op de fontein.
func _bij_de_fontein(plek := "nepplein") -> Regie:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk2.gd"}
	Nep.zet_klaar()
	await _in(2, {"af": ["roep_baa", "bananen", "nabil", "pet_vinden", "pet", "deur", "ketel", "lucifers"], "plek": plek, "tas": ["ketel", "lucifers"], "dieren": {"baba": {"plek": "nephuis", "staplek": "baba", "plaat": "muis"}, "nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "olifant"}},
		"beelden": {"nepplein/deur": ["poort#open", false]}, "dicht": {}})
	var r: Regie = h.regie
	await _wacht(func() -> bool: return r.wachten.wacht_nu and not zinnen.is_empty() and not r.bezig() and r._tussendoor.is_empty(), "het verhaal wacht")
	zinnen.clear()
	return r

func _dicht() -> void:
	await _eind()
	Hoofd.boek = {}
	Nep.ruim_op()

## Een tik die er alleen is om een lang stuk te breken (.anders_vanzelf()): doet het kind niets, dan zegt Stip eerst alles, wijst ze het aan, en dan gebeurt het vanzelf. Een gewone tik wacht op het kind,
## hoe lang het ook duurt. En is het kind ergens anders, dan gebeurt er hier niets buiten zijn beeld.
func test_anders_gaat_het_vanzelf() -> void:
	for q: Array in [["nepplein", true], ["nepplein", false], ["kade", true]]:
		var r := await _bij_de_fontein(q[0])
		for t: Wachten.Taak in r.wachten._lijst: if t.naam == "water" and q[1]: t.anders_vanzelf()
		var hints: Array = r._hints.duplicate()
		if q == ["nepplein", true]:
			await _wacht(func() -> bool: return r.is_af("water"), "het gebeurt vanzelf")
			gelijk(zinnen.slice(0, 3), hints + [hints[-1]], "eerst alle hints, en dan wijst ze het aan")
		else:
			await _s(90.0)
			gelijk([r.is_af("water"), r.wachten.wacht_nu, r.reis.plek], [false, true, q[0]], "%s: het verhaal wacht nog op het kind" % [q])
			waar(zinnen.size() >= 5, "en Stip helpt nog steeds: %d keer" % zinnen.size())
		await _dicht()

## Er is iets af, en het verhaal zegt meteen waar het nu verder kan (wijs_verder). Blijft het kind daarna stil, dan komt de volgende trede, en niet nog eens dezelfde.
func test_waar_het_verder_kan() -> void:
	var r := await _bij_de_fontein()
	var hints: Array = r._hints.duplicate()
	gelijk(r.wachten.wijs_verder(), hints.slice(0, 1), "de eerste hint van wat er nu te doen is")
	await _wacht(func() -> bool: return not zinnen.is_empty(), "Stip helpt verder")
	gelijk(zinnen[0], hints[1], "met de volgende")
	await _dicht()
