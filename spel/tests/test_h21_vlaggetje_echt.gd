# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het lichtje van het vlaggetje (docs/VERHAAL-5.md, hoofdstukje 1, stap 5): het hangt nergens boven een van de twee waar het kind tussen kiest, wie stil blijft krijgt de twee hints, en wie het boven de laatste letter
## zet leest brood, en mag nog eens.

func _staat_klaar(r: Regie) -> bool: return r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak) and r.vlak.get("elders") != null and not r.vlak.hangen.is_empty()

func test_het_lichtje_zegt_niets() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		_met_microfoon("goed")
		await _in(21, H21Stand.na("prik"), maat)
		var r: Regie = h.regie
		if await _wacht(_staat_klaar.bind(r), "het lichtje hangt klaar"):
			await _s(1.5)
			var v := r.vlak
			var p: Vector2 = v.hangen[0].position
			var tandje: Rect2 = v._vak_van(1)
			var laatste: Rect2 = v._vak_van(2)
			waar(Rect2(Vector2.ZERO, v.size).grow(-20.0).has_point(p), "%s: het is helemaal te zien: %s in %s" % [maat, p, v.size])
			waar(p.x > tandje.end.x + 20.0 and p.x > laatste.end.x + 20.0, "%s: het hangt niet boven het tandje of de laatste letter: %s, %s, %s" % [maat, p, tandje, laatste])
		await _eind()

func test_wie_stil_blijft_krijgt_de_hints() -> void:
	_met_microfoon("goed")
	await _in(21, H21Stand.na("prik"))
	var r: Regie = h.regie
	if await _wacht(_staat_klaar.bind(r), "het lichtje hangt klaar"):
		await _wacht(func() -> bool: return "hint_letters_met_lichtjes_onder" in zinnen, "de tweede hint")
		var van := zinnen.find("waar_hoort_dit_lichtje")
		gelijk(zinnen.slice(van).filter(func(z: String) -> bool: return Zinnen.alle().has(z)), ["waar_hoort_dit_lichtje", "hint_in_je_boekje", "hint_letters_met_lichtjes_onder"], "eerst het boekje, en dan waar")
	await _eind()

func test_brood_op_een_brood() -> void:
	_met_microfoon("goed")
	await _in(21, H21Stand.na("prik"))
	var r: Regie = h.regie
	var las := {}
	for keer in 2:
		if not await _wacht(_staat_klaar.bind(r), "het lichtje hangt klaar"): break
		await _wacht(func() -> bool: return "waar_hoort_dit_lichtje" in zinnen and r._spreekt == "", "en Stip vroeg het")
		await _s(0.6)
		var v := r.vlak
		var hij: Rect2 = v._vak_van(2)
		_tik(v.global_position + Vector2(hij.get_center().x, hij.position.y - 26.0))
		if not await _wacht(func() -> bool:
				if is_instance_valid(r.bord): las[r.bord.woord] = true
				return ["bakker_brood_op_een_brood", "kijk_eens_naar_jaa"][keer] in zinnen, "keer %d: er staat brood" % (keer + 1)): break
	waar(las.has("choebz") and not Staat.heeft("x") and not r.is_af("vlaggetje"), "het vlaggetje zei brood: %s" % [las])
	await _tot("goed")
	waar("chajr" in Staat.woorden(), "en daarna las het kind goed")
	await _eind()
