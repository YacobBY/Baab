# SPDX-License-Identifier: GPL-3.0-or-later
extends H14proef
## De tablet draait midden in hoofdstukje 14: bij het rijtje, bij het streepje, met het boek open, en terwijl het kind schrijft. Even later ligt alles goed, en is te zien waar het op moet tikken.

func test_terwijl_het_kind_sien_schrijft_en_miem_roept() -> void:
	_oor = Oor.get_script()
	Oor.set_script(load("res://tests/kind_oor.gd"))
	Oor.antwoorden = []
	Oor.daarna = "wacht"
	var r := await _na("", RECHTOP)
	if await _wacht(func() -> bool: return r._wacht == {"soort": "schrijf", "wat": "sien"} and r.vlak != null, "het tekenvlak"):
		await _draai("het kind Sien schrijft")
		await _wacht(func() -> bool:
			if is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r._wacht["soort"] == "roep", "en dan mag het roepen")
		await _s(1.0)
		await _draai("het kind Sien roept")
		waar(r.bord.visible and r.bord.get_global_rect().end.y < r.wereld.op_scherm(r.figuur.position).y + r.figuur.vlak().end.y, "het kleine bord staat boven de letter")
	Oor.daarna = "goed"
	Oor.stop()
	await _eind()

func test_terwijl_het_kind_kiest() -> void:
	_met_microfoon("goed")
	kiest = ""
	for maat: Array in [[TELEFOON, HOGER], [RECHTOP, OP_ZIJN_KANT]]:
		var r := await _na("nabil", maat[0])
		if await _tikt("baliebord") and await _wacht(func() -> bool: return is_instance_valid(r.vlak) and H14zwerf.is_het_streepje(r.vlak) and r._wacht["soort"] == "schrijf" and r._spreekt == "", "er gloeien twee plekjes"):
			var v := r.vlak
			await _draai("het kind kiest", maat[1])
			waar(is_same(v, r.vlak) and Rect2(Vector2.ZERO, r.wereld.size).encloses(v.get_rect()), "het vlak is er nog, helemaal in beeld")
			for p: Vector2 in v._waar_het_teken_hoort(): waar(Rect2(Vector2.ZERO, v.size).grow(-10.0).has_point(p), "allebei de plekjes liggen erop: %s in %s" % [p, v.size])
			kiest = "onder"
			await _wacht(func() -> bool:
				if is_instance_valid(r.vlak): _schrijf(r.vlak)
				return Staat.gegevens["jij"] == "anti", "en het kan nog gewoon kiezen")
			kiest = ""
		await _eind()
