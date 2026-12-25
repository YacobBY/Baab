# SPDX-License-Identifier: GPL-3.0-or-later
extends H9proef
## De tabel "Hints" uit VERHAAL-2.md, hoofdstukje 4, en "Als het anders loopt". Een kind dat niets doet hoort ze vanzelf, een voor een, en ten slotte wijst Stip het aan.

## Wat Stip zegt tot ze het aanwijst, als het kind niets doet.
func _stil(r: Regie, hints: Array, vraag: String, waar_: String) -> void:
	await _uitgepraat()
	zinnen.clear()
	await _wacht(func() -> bool: return zinnen.size() > hints.size(), "Stip helpt bij %s" % waar_)
	gelijk(zinnen.slice(0, hints.size() + 1), hints + [vraag], waar_)
	waar(r.wachten.wacht_nu, "en het verhaal wacht nog, bij %s" % waar_)

func test_de_jojos() -> void:
	var r := await _na("wekken")
	await _wacht(func() -> bool: return r._wacht["wat"] == "dier:yara", "het verhaal wacht op Yara")
	await _stil(r, ["hint_bij_de_zusjes", "hint_bij_yaras_hand"], "wie_heeft_twee_onder", "de jojo's")
	await _eind()

func test_het_bordje_van_yara() -> void:
	var r := await _na("wijzer")
	await _wacht(func() -> bool: return r._wacht["wat"] == "dier:yara", "het verhaal wacht op Yara")
	await _stil(r, ["hint_yara_weet_het", "hint_tik_op_de_blauwe_strik"], "nu_yaras_naam", "het bordje van Yara")
	await _eind()

func test_het_pakje() -> void:
	var r := await _na("pakje")
	await _wacht(func() -> bool: return r._wacht["wat"] == "brievenbus", "het verhaal wacht op de brievenbus")
	await _stil(r, ["hint_brievenbus"], "nabil_stop_jij_het_erin", "het pakje")
	await _eind()

## In de tuin zegt ze eerst waar je moet zijn, en dan hoe je er komt.
func test_in_de_tuin() -> void:
	var r := await _na("wekken")
	await _wacht(func() -> bool: return r._wacht["wat"] == "dier:yara", "het verhaal wacht op Yara")
	r.zoom("")
	await _s(0.8)
	_tik_op("uitgang:tuin")
	if await _wacht(func() -> bool: return r.reis.plek == "tuin" and not h._wisselt, "naar de tuin"):
		await _stil(r, ["hint_bij_het_huis", "hint_loop_het_paadje_in"], "hint_bij_het_huis", "in de tuin")
	await _eind()

## Doet het kind bij de pet, bij Yara of bij het pakje niets, dan gebeurt het toch, en mist het niets.
func test_wie_alleen_toekijkt() -> void:
	for q: Array in [["nat", "muurtje", "nabil_post"], ["post", "dier:yara", "yara_je_kent_me_toch"], ["kaartje", "cadeau", "noera_een_lantaarn"]]:
		var r := await _na(q[0])
		await _wacht(func() -> bool: return r._wacht["wat"] == q[1], "na %s wacht het verhaal op %s" % [q[0], q[1]])
		await _wacht(func() -> bool: return q[2] in zinnen, "en %s komt vanzelf" % q[2])
		await _eind()

## Zet het bij Yara de twee lichtjes boven, dan is dat Taa. Die zit er al bij, op de rand: hij zegt hallo, en het bordje wacht nog op Jaa.
func test_twee_lichtjes_boven_is_taa() -> void:
	var r := await _na("wijzer")
	if await _tikt("dier:yara") and await _wacht(func() -> bool: return r._wacht == {"soort": "schrijf", "wat": "jaa"} and r.vlak != null and r.vlak._fase == "schrijft", "het tekenvlak"):
		var v := r.vlak
		await _wacht(func() -> bool: return is_instance_valid(r.bordwerk()._erbij) and r.bordwerk()._erbij is LetterFiguur, "Taa zit op de rand")
		gelijk((r.bordwerk()._erbij as LetterFiguur).letter, "taa", "dat is hij")
		_pen_neer(v, v._punt[0])
		for p in v._punt: _pen_naar(v, p)
		_pen_op(v)
		await _wacht(func() -> bool: return v._romp, "het tandje staat er")
		await _s(0.5)
		var midden := Schrijver.kader(v._romp_lijnen())
		zinnen.clear()
		for x: float in [-0.12, 0.3]:
			_pen_neer(v, Vector2(midden.get_center().x + midden.size.x * x, midden.position.y - 26.0))
			_pen_op(v)
			await _s(0.4)
		await _wacht(func() -> bool: return "bord_wacht_op_jaa" in zinnen, "het bordje wacht nog op Jaa")
		waar("hoi_taa_kijken" in zinnen, "Taa zegt hallo: %s" % [zinnen])
		await _wacht(func() -> bool:
			if is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r.is_af("yara"), "en daarna lukt het gewoon")
	await _eind()

## Komt het kaartje groot in beeld, dan staat in de ballon dat het kind mag lezen, en niet meer wat Nabil daarvoor vroeg.
func test_bij_het_kaartje_mag_het_kind_lezen() -> void:
	_oor = Oor.get_script()
	Oor.set_script(load("res://tests/kind_oor.gd"))
	Oor.antwoorden = []
	Oor.daarna = "wacht"
	var r := await _na("bus")
	await _wacht(func() -> bool: return r._wacht == {"soort": "roep", "wat": "wajaaraa"}, "het kind mag lezen wat er op het kaartje staat")
	waar("nu_jij" in zinnen and r.paneel.tekst() == Zinnen.tekst("nu_jij"), "dat staat er: %s" % r.paneel.tekst())
	await _eind()
