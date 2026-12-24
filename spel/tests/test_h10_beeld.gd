# SPDX-License-Identifier: GPL-3.0-or-later
extends H10proef
## Wat het kind ziet in de nacht, op een telefoon en een tablet: niemand staat voor het raam met de zusjes of voor een bord, de potten staan er helemaal op, en in het laatste beeld zie je het luikje in
## de toren, alle acht de bootjes en de derde deur.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(540, 720)]

func _hier(r: Regie, px: Rect2) -> Rect2:
	var a: Vector2 = r.wereld.op_scherm(px.position)
	return Rect2(a, r.wereld.op_scherm(px.end) - a)

func _te_zien(r: Regie, px: Rect2, wat: String) -> void:
	var v := _hier(r, px)
	waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).grow(1.0).encloses(v), "%s is helemaal te zien: %s" % [wat, v])

func _bordvak(r: Regie, b: String) -> Rect2:
	var q: Dictionary = r.kade["borden"][b]
	return Rect2(q["midden"][0] - q["breed"] * 0.5, q["midden"][1] - q["hoog"] * 0.5, q["breed"], q["hoog"])

## Wie er staat bedekt geen bord, en de koppen in het raam zijn vrij.
func test_niemand_staat_ervoor() -> void:
	for maat in MATEN: for q: Array in [["wens", ""], ["gapen", "raam"], ["vuur_uit", "raam"], ["luiken", ""], ["baba", "raam"], ["welterusten", ""], ["meisjes", ""]]:
		var r := await _na(q[0], maat)
		await _wacht(func() -> bool: return r._wacht["soort"] in ["tik", "schrijf"] or r._spreekt == "baba_welterusten_zeggen", "het verhaal wacht")
		await _s(1.2)
		var wie: Dictionary = r.wereld.dieren()
		for id: String in wie:
			var v: Rect2 = wie[id].vlak().grow(-4.0)
			for b: String in ["huis", "lantaarn", "noera", "yara", "bankje"]: waar(not v.intersects(_bordvak(r, b)), "%s, na '%s': %s staat voor het bord %s" % [maat, q[0], id, b])
			if q[1] == "raam" and id != "baba": waar(not v.intersects(Rect2(114, 256, 50, 24)), "%s, na '%s': %s staat voor de zusjes" % [maat, q[0], id])
		if q[0] == "welterusten": for p: String in ["verfpot_1", "verfpot_2", "verfpot_3"]:
			var pot: Rect2 = r.wereld.vlakken()["ding:" + p]
			waar(pot.end.y <= r.paneel.position.y + 1.0, "%s: %s staat er helemaal op: %s, en de balk begint op %s" % [maat, p, pot, r.paneel.position.y])
		await _eind()

## Het laatste beeld van dichtbij: eerst het raampje in de toren, dan de derde deur in de stad. En daarna jullie drie, met je bord en alle bootjes.
func test_het_laatste_beeld() -> void:
	for maat in MATEN:
		var r := await _na("daar", maat)
		await _wacht(func() -> bool: return r.wereld.ding("toren")["naam"] == "toren#luikje", "het luikje gaat dicht")
		_te_zien(r, Rect2(r.kade["toren"]["raam"][0] - 6, r.kade["toren"]["raam"][1] - 8, 12, 12), "%s: het raampje" % maat)
		await _wacht(func() -> bool: return str(r.wereld.ding("trapdeur")["naam"]).begins_with("trapdeur"), "de derde deur")
		_te_zien(r, Rect2(211, 184, 10, 12), "%s: de derde deur" % maat)
		await _tot("klaar")
		await _s(0.8)
		for id: String in ["baba", "speler", "maatje"]: _te_zien(r, r.wereld.dier(id).vlak(), "%s: %s" % [maat, id])
		for b: Bootje in r.bootjes: if is_instance_valid(b): _te_zien(r, Rect2(b.zeil() - Vector2(6, 6), Vector2(12, 12)), "%s: het zeil van %s" % [maat, b.letter])
		_te_zien(r, _bordvak(r, "bankje"), "%s: je eigen bord" % maat)
		await _eind()
