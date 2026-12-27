# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Djiem ligt op elk scherm over zijn bel heen, met een lichtje (de klepel is er dan niet). En staan Chaa en Djiem naast elkaar, dan zijn ze helemaal in beeld, en vliegt er niets voor het lichtje van Chaa.

const BEL := Rect2(62, 110, 144, 156)  ## de scheve bel, met zijn rand (kunstpixels)

func test_djiem_en_zijn_bel() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		_met_microfoon("goed")
		await _in(22, H22Stand.bij("djiem"), maat)
		var r: Regie = h.regie
		var plaat := func() -> Control: return r.wereld.toneel().get_node_or_null("belplaat") if r.op_plek() else null
		if await _wacht(func() -> bool: return "hij_heet_djiem" in zinnen and is_instance_valid(r.figuur), "Djiem hangt er"):
			var hier := Rect2(r.figuur.position + r.figuur.vlak().position * r.figuur.scale, r.figuur.vlak().size * r.figuur.scale)
			var vak: Array = r.kade["bel"]["vak"]
			waar(hier.size.y >= vak[3] * 0.95, "%s: hij is zo groot als de bel: %s bij %s" % [maat, hier.size, vak])
			waar(plaat.call() != null and not plaat.call().klepel, "%s: en heeft maar een lichtje" % maat)
		var paar := []
		await _wacht(func() -> bool:
			if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
			if r._spreekt == "djiem_in_zijn_buik" and r.op_plek(): paar = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is LetterFiguur and not n.is_queued_for_deletion())
			if r._spreekt == "djiem_in_zijn_buik" and paar.size() == 2: for l: LetterFiguur in paar:
				var k := Rect2(l.position + l.ruimte().position * l.scale, l.ruimte().size * l.scale)
				if k.position.x < 0.0 or k.end.x > 270.0: fout("%s: %s staat half buiten beeld: %s" % [maat, l.letter, k])
				if l.letter == "chaa" and BEL.has_point(l.lichtje_plek(0)): fout("%s: het lichtje van Chaa ligt over de bel: %s" % [maat, l.lichtje_plek(0)])
			return r._stap == "brug", "%s: en dan de brug" % maat)
		waar(plaat.call() == null or plaat.call().klepel, "de klepel is terug")
		await _eind()
