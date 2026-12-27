# SPDX-License-Identifier: GPL-3.0-or-later
extends H14proef
## De tabel "Hints" uit VERHAAL-3.md, hoofdstukje 4, en "Als het anders loopt". Een kind dat niets doet hoort ze vanzelf, een voor een, en ten slotte wijst Stip het aan.

func test_het_briefje() -> void:
	var r := await _na("opgeschreven")
	await _wacht(func() -> bool: return r._wacht["wat"] == "tas:briefje", "het verhaal wacht op het briefje")
	await _uitgepraat()
	zinnen.clear()
	await _wacht(func() -> bool: return zinnen.size() > 2, "Stip helpt")
	gelijk(zinnen.slice(0, 3), ["hint_op_je_tas", "hint_daar_gloeit_iets", "er_gloeit_iets"], "eerst waar, dan wat, en dan wijst ze het aan")
	waar(r.wachten.wacht_nu, "en het verhaal wacht nog")
	await _eind()

## Alif schrijft het kind uit het hoofd. Een tik op Stip zegt waar het kan spieken, de tweede waar het op kan tikken: dan ligt je boekje open, en laat Alif zich even groot zien.
func test_een_letter_uit_het_hoofd() -> void:
	for vanzelf: bool in [false, true]:
		var r := await _na("jij")
		await _tikt("koektrommel")
		await _wacht(func() -> bool: return r._wacht == {"soort": "schrijf", "wat": "alif"} and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "zijn eigen bord")
		await _uitgepraat()
		zinnen.clear()
		for hint: String in ["hint_in_je_boekje", "hint_tik_op_de_letter"]:
			if not vanzelf: _tik_midden(r.paneel._ballon)
			await _wacht(func() -> bool: return hint in zinnen, "%s, %s" % [hint, "vanzelf" if vanzelf else "na een tik op Stip"])
			await _uitgepraat()
		waar(zinnen.find("hint_in_je_boekje") < zinnen.find("hint_tik_op_de_letter"), "eerst waar, dan wat: %s" % [zinnen])
		waar(r.paneel.boekje_is_open(), "het boekje ligt open")
		r.vlak._schim = 0.0
		r.paneel.getikt.emit("speldje:alif")
		await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r.vlak._schim > 0.5 or r.bordwerk()._erbij != null, "Alif staat even groot op het vlak, of komt zelf kijken")
		waar(await _tot("konijn"), "en dan schrijft het hem gewoon")
		await _eind()

## Overal waar er een tik kan maar niet hoeft, gaat het na een paar tellen vanzelf verder, en mist het kind niets.
func test_wie_alleen_toekijkt() -> void:
	for q: Array in [["diek", "meeuw", "ze_blijft_zitten"], ["vogeltje", "dier:nabil", "nabil_nabil_nu_staat_het_er"], ["nabil", "baliebord", "anta_aan_een_jongen"], ["jij", "koektrommel", "anaa_dat_is_ik"], ["ik", "boek", "anaaarnab_een_konijn"],
		["konijn", "boek", "leeuw_nu_sta_jij_erin"], ["jouw_bladzijde", "boek", "leeuw_hoera"], ["leeuw", "koektrommel", "leeuw_jij_dat_is_er_een"], ["jullie", "meeuw", "leeuw_precies_op"]]:
		_met_microfoon("goed")
		var r := await _na(q[0])
		await _wacht(func() -> bool: return r._wacht["wat"] == q[1], "na %s wacht het verhaal op %s" % [q[0], q[1]])
		var begon := tijd
		await _wacht(func() -> bool: return r._wacht["wat"] != q[1], "%s: het gaat vanzelf verder" % q[1])
		waar(tijd - begon > 2.0 and tijd - begon < 9.0, "%s: na een paar tellen: %.1f" % [q[1], tijd - begon])
		await _wacht(func() -> bool: return q[2] in zinnen, "en %s komt vanzelf" % q[2])
		await _eind()

## Schrijft het kind iets anders dan een streepje, dan waait dat weg, en mag het gewoon nog eens.
func test_iets_anders_dan_een_streepje() -> void:
	var r := await _na("nabil")
	await _tikt("baliebord")
	if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and r.vlak != null and r.vlak._fase == "schrijft" and r._spreekt == "", "het streepje mag erbij"):
		var v := r.vlak
		var midden: Vector2 = (v._waar_het_teken_hoort()[0] + v._waar_het_teken_hoort()[1]) * 0.5
		_pen_neer(v, midden)
		for i in 20: _pen_naar(v, midden + Vector2(26.0, 0.0).rotated(i * 0.33) * (1.0 + i * 0.05))
		_pen_op(v)
		await _s(1.5)
		waar(is_instance_valid(v) and r._wacht["soort"] == "schrijf", "het vlak wacht nog")
		gelijk(Staat.gegevens["jij"], "", "er is nog niets gekozen")
		kiest = "onder"
		await _wacht(func() -> bool:
			if is_instance_valid(r.vlak): _schrijf(r.vlak)
			return Staat.gegevens["jij"] == "anti", "en daarna lukt het gewoon")
	await _eind()
