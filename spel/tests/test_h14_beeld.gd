# SPDX-License-Identifier: GPL-3.0-or-later
extends H14proef
## Wat er in hoofdstukje 14 te zien is, op vier schermen: waar het kind op moet tikken staat niemand voor, en het past in beeld.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]

## Het lichtje in de toren: er zit niemand meer voor het raam.
func test_het_lichtje_in_de_toren() -> void:
	for maat in MATEN:
		_met_microfoon("goed")
		var r := await _na("opgeschreven", maat)
		await _tikt("tas:briefje")
		if await _wacht(func() -> bool: return r._spreekt == "wie_woont_daar_toch", "%s: Wie woont daar toch?" % maat):
			gelijk([r.wereld.ding("raam")["naam"], r.wereld.ding("meeuw").get("weg", false), r.boek().is_open()], ["raam#lichtje", true, false], "%s: er brandt een lichtje, en de meeuw zit er niet voor" % maat)
			var raam := _op_scherm(r, r.wereld.vlak_van("raam"))
			waar(_beeld_van(r).encloses(raam), "%s: het raam is helemaal in beeld: %s" % [maat, raam])
		await _eind()

## Bij het rijtje staat het kleine bord boven de grote letter, en die staat niet half achter iemand.
func test_het_rijtje() -> void:
	for maat in MATEN:
		_oor = Oor.get_script()
		Oor.set_script(load("res://tests/kind_oor.gd"))
		Oor.antwoorden = []
		Oor.daarna = "wacht"
		var r := await _na("", maat)
		if await _wacht(func() -> bool:
				if is_instance_valid(r.vlak): _schrijf(r.vlak)
				return r._wacht["soort"] == "roep" and is_instance_valid(r.figuur) and r.figuur.visible, "%s: Sien staat er groot" % maat):
			await _s(1.2)
			var letter := Rect2(r.wereld.op_scherm(r.figuur.position) + r.figuur.vlak().position, r.figuur.vlak().size)
			waar(_beeld_van(r).grow(2.0).encloses(letter), "%s: hij is helemaal te zien: %s" % [maat, letter])
			var bord := Rect2(r.bord.global_position, r.bord.size * r.bord.scale)
			waar(not bord.intersects(letter), "%s: en staat niet over het bord: %s en %s" % [maat, bord, letter])
		Oor.daarna = "goed"
		await _eind()
