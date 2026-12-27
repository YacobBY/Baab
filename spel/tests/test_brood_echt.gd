# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Luiden en strooien in echte tijd, met een echte vinger op het glas en een duim die er al ligt: kort en lang trekken, een letter naar de bel slepen, en een bolletje uit het potje.

func _sleep(p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = 1
	e.position = p
	_vp.push_input(e, true)

func test_kort_lang_en_een_andere_letter() -> void:
	Hoofd.boek = {22: "res://tests/nep/hoofdstuk22.gd"}
	await _in(22, {}, Vector2i(390, 844))
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r._wacht["wat"] == "touw" and r.vlakken().has("ding:touw"), "de bel hangt er"):
		var s: LuidSpel = r.bel().spel
		var hoorde := []
		s.klinkt.connect(func(_b: int, lang: bool, wie: String) -> void: if wie == "kind": hoorde.append("lang" if lang else "kort"))
		var p: Vector2 = r.vlakken()["ding:touw"].get_center()
		_tik(p)
		await _s(0.3)
		_vinger(1, p, true)
		await _s(0.9)
		_sleep(p + Vector2(90, 60))                          # zijn vinger schuift van het touw af, en laat daar pas los
		await _s(0.4)
		waar(s.bellen[0]["alif"], "zolang hij vasthoudt staat Alif erop")
		_vinger(1, p + Vector2(90, 60), false)
		await _s(0.2)
		gelijk([hoorde, s._hand, s.bellen[0]["alif"]], [["kort", "lang"], -1, false], "een korte en een lange, en los is los")
		# een letter uit het boekje: naar de bel slepen
		await r.boekje_open("raa")
		await _s(0.6)
		var k: Control = r.paneel.vakje("speld/raa")
		_vinger(1, k.get_global_rect().get_center(), true)
		for i in 6:
			_sleep(k.get_global_rect().get_center().lerp(r.wereld.op_scherm(s.bel_vlak(0).get_center()), (i + 1) / 6.0))
			await _s(0.05)
		_vinger(1, r.wereld.op_scherm(s.bel_vlak(0).get_center()), false)
		await _s(0.2)
		gelijk(s.bellen[0]["letter"], "raa", "Raa staat op de bel")
		gelijk(hoorde[-1], "kort", "en die luidt meteen")
	await _wacht(func() -> bool: return "spelen" in r.stappen, "en het verhaal gaat verder")
	await _eind()
	Hoofd.boek = {}

func test_een_bolletje_uit_het_potje() -> void:
	Hoofd.boek = {24: "res://tests/nep/hoofdstuk24.gd"}
	await _in(24, {"af": ["deeg"], "plek": "bakkerij"})
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r.groot is StrooiVlak and r._wacht["wat"] == "bakplaat", "de bakplaat"):
		await _s(0.6)
		var v: StrooiVlak = r.groot
		var werd := []
		v.gebakken.connect(func(w: Array) -> void: werd.append(w))
		var potje := v.global_position + v.potje_vlak().get_center()
		var daar := v.global_position + v.stuk_midden(0) + Vector2(0, -30)
		_leg_duim(DUIM)
		_vinger(1, potje, true)
		for i in 5:
			_sleep(potje.lerp(daar, (i + 1) / 5.0))
			await _s(0.05)
		_vinger(1, daar, false)
		gelijk(range(3).map(v.ballen), [1, 0, 0], "gesleept")
		_tik(v.global_position + v.stuk_midden(2) + Vector2(0, 12))
		gelijk(range(3).map(v.ballen), [1, 0, 1], "en getikt")
		await _s(0.3)
		_tik(v.global_position + v.schep_vlak().get_center())
		await _wacht(func() -> bool: return not werd.is_empty(), "gebakken")
		gelijk(werd, [["zaaj", "daal", "djiem"]], "wie het werd")
	await _wacht(func() -> bool: return "groeit" in r.stappen, "en het verhaal gaat verder")
	await _eind()
	Hoofd.boek = {}

## Weggaan terwijl de berg nog luidt, of terwijl er brood in de oven zit: de plek hangt er dan nog even, en het verhaal is al weg.
func test_weg_middenin() -> void:
	for q: Array in [[22, {}, "touw"], [24, {"af": ["deeg"], "plek": "bakkerij"}, "bakplaat"]]:
		Hoofd.boek = {q[0]: "res://tests/nep/hoofdstuk%d.gd" % q[0]}
		await _in(q[0], q[1])
		var r: Regie = h.regie
		if await _wacht(func() -> bool: return r._wacht["wat"] == q[2], q[2]):
			if q[0] == 22:
				for i in 3:
					r.bel().spel.druk(0)
					r.bel().spel.los()
					await _s(0.4)
				await _s(1.4)
			else:
				r.groot.bak()
				await _s(1.0)
		h.stop_verhaal()
		await _s(9.0)
		await _eind()
	Hoofd.boek = {}

## Een bord gaat dicht, en voor het helemaal weg is, is Stip er al niet meer om terug te zetten: het kind liep weg. Dat gold voor elk bord, in elk verhaal.
func test_weg_terwijl_een_bord_dichtgaat() -> void:
	Hoofd.boek = {22: "res://tests/nep/hoofdstuk22.gd"}
	await _in(22)
	var r: Regie = h.regie
	r.toon_bord("baab", ["goud", "goud", "goud"])
	await _s(0.4)
	r.sluit_bord()
	r.wereld.haal_weg("maatje")                              # een beeld later is ze er niet meer; het bord is dan nog aan het uitgaan
	await _s(1.0)
	await _eind()
	Hoofd.boek = {}

## Loopt het kind weg bij elk van de kleine stukken, en komt het meteen terug, dan gaat het gewoon verder.
func test_weg_en_terug_bij_elk_stuk() -> void:
	const AL := {23: ["goudsmid", "streepje", "helften", "belletjes"], 24: ["bakkerij", "deeg", "strooien", "groeit"], 25: ["kade", "touw", "goud", "strooien", "wie"]}
	for nr: int in AL:
		Hoofd.boek = {nr: "res://tests/nep/hoofdstuk%d.gd" % nr}
		var stappen: Array = AL[nr].slice(1)
		for k in stappen.size():
			await _in(nr, {"af": stappen.slice(0, k), "plek": AL[nr][0]} if k > 0 else {})
			var was: int = h.regie.get_instance_id()
			await _wacht(func() -> bool: return stappen[k] in h.regie.stappen, stappen[k])
			await _s(1.0 + k * 0.9)
			h.stop_verhaal()
			await _s(0.4)
			h.speel(nr)
			await _wacht(func() -> bool: return _ander_verhaal(was), "en weer terug")
			await _s(6.0)
			await _eind()
	Hoofd.boek = {}
