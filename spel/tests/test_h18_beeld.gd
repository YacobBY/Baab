# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Raa wordt Zaaj: op elk scherm staat hij helemaal in beeld, met zijn lichtje en met Zayn erop. En de letters op de potten staan ook helemaal in beeld.

func test_zaaj_in_beeld() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		_met_microfoon("goed")
		await _in(18, H18Stand.bij("bij"), maat)
		var beeld := [INF, INF, -INF, 0]
		await _tot("bij", "schrijf", func(r_: Regie) -> void:
			if not r_.op_plek() or not is_instance_valid(r_.figuur) or r_.figuur.letter != "zaaj" or not _beeld_ligt_stil(r_.wereld) or r_._spreekt == "" and r_._wacht["soort"] == "": return
			var hij: LetterFiguur = r_.figuur
			var boven: Vector2 = r_.wereld.op_scherm(hij.lichtje_plek(0) + Vector2(0.0, hij._houding()[0] * PixelVak.PX * hij.scale.y - 6.0))
			var bij: Vector2 = r_.wereld.op_scherm(hij.lichtje_plek(0) - Vector2(0.0, 15.0))      # zo hoog komt Zayn erboven uit
			beeld[0] = minf(beeld[0], minf(boven.y, bij.y))
			beeld[1] = minf(beeld[1], r_.wereld.op_scherm(hij.position + hij.vlak().position * hij.scale).x)
			beeld[2] = maxf(beeld[2], r_.wereld.op_scherm(hij.position + hij.vlak().end * hij.scale).x - r_.wereld.size.x)
			beeld[3] += 1)
		waar(beeld[3] > 20 and beeld[0] >= 0.0 and beeld[1] >= 0.0 and beeld[2] <= 0.0, "%s: Zaaj, zijn lichtje en Zayn blijven in beeld: %s" % [maat, beeld])
		await _eind()
