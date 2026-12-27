# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hier leert het kind dat Daal met een lichtje Dhaal is. Dat lichtje is op elk scherm helemaal in beeld, ook als hij stuitert; en er is er altijd maar een te zien: hangt de gouden bal er, dan is
## er nog geen lichtje. Ook Dana zelf blijft te zien, want haar rug is de letter.

const GROOT := 5.0                     ## kunstpixels: de halve maat van een lichtje, zonder zijn gloed

func test_een_lichtje_in_beeld() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		_met_microfoon("goed")
		await _in(23, {"af": ["begin", "winkel", "spons", "trapje", "plons"], "plek": "goudsmid", "tas": Staat.BEGIN[23]["tas"] + ["spons"], "beelden": {"goudsmid/dana": ["dana#kop"], "goudsmid/bal": ["bal#weg"], "goudsmid/trapje": ["trapje"], "goudsmid/lepel": ["lepel#ligt"]}}, maat)
		var zag := {"keer": 0, "hoogst": INF, "bal": "", "dana": INF}
		var letters: Array = []
		await _tot("dana", "schrijf", func(r: Regie) -> void:
			if not r.op_plek() or not is_instance_valid(r.figuur): return
			var hij: LetterFiguur = r.figuur
			var nu := [hij.letter, hij.toont]
			if letters.is_empty() or letters[-1] != nu: letters.append(nu)
			if str(r.wereld.ding("danabal")["naam"]) != "niets": zag["bal"] = str(r.wereld.ding("danabal")["naam"])
			if hij.letter != "dhaal" or hij.toont == 0 or not _beeld_ligt_stil(r.wereld) or r._spreekt == "" and r._wacht["soort"] == "": return
			zag["keer"] += 1
			zag["hoogst"] = minf(zag["hoogst"], r.wereld.op_scherm(hij.lichtje_plek(0) + Vector2(0.0, hij._houding()[0] * PixelVak.PX * hij.scale.y - GROOT)).y)
			zag["dana"] = minf(zag["dana"], r.paneel.position.y - r.wereld.op_scherm(Vector2(40, 213)).y))
		waar(zag["keer"] > 20 and zag["hoogst"] >= 0.0, "%s: het lichtje blijft in beeld: %.1f onder de rand, in %d beelden" % [maat, zag["hoogst"], zag["keer"]])
		waar(zag["dana"] >= -2.0, "%s: en Dana ook: %.1f boven de balk" % [maat, zag["dana"]])
		gelijk(letters, [["daal", -1], ["dhaal", 0], ["dhaal", -1]], "%s: eerst Daal, en dan komt er een lichtje bij" % maat)
		gelijk(zag["bal"], "", "%s: er hangt geen tweede bal" % maat)
		print("%s: lichtje %.0f, Dana %.0f" % [maat, zag["hoogst"], zag["dana"]])
		await _eind()
