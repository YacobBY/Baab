# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hier telt het kind drie lichtjes. Ze zijn op elk scherm helemaal in beeld, ook als Sjien stuitert van blijdschap; en geen druppel is meer te zien als zijn lichtjes er zijn: anders telt het er zes.

const GROOT := 5.0                     ## kunstpixels: de halve maat van een lichtje, zonder zijn gloed

func test_drie_lichtjes_in_beeld() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		_met_microfoon("goed")
		await _in(16, {"af": ["begin", "pan", "moenier", "schep"], "plek": "strandpoort", "dicht": {"strand": []}, "beelden": {"strandpoort/moenier": ["moenier#0"]},
			"dieren": {"baba": {"plek": "strandpoort", "staplek": "baba", "houding": "zit"}, "nabil": {"plek": "strandpoort", "staplek": "nabil"}}}, maat)
		var r: Regie = h.regie
		var hoogst := [INF, 0, ""]
		await _tot("druppels", "schrijf", func(r_: Regie) -> void:
			if not r_.op_plek() or r_.figuur == null or not is_instance_valid(r_.figuur) or r_.figuur.toont < 0 and r_.figuur.letter != "sjien": return
			var hij: LetterFiguur = r_.figuur
			if hij.toont in [0, 1, 2] or not _beeld_ligt_stil(r_.wereld) or r_._spreekt == "" and r_._wacht["soort"] == "": return      # vliegt hij al naar het tekenvlak, dan telt het niet
			hoogst[1] += 1
			if not str(r_.wereld.ding("steelpan")["naam"]).begins_with("steelpan#leeg"): hoogst[2] = str(r_.wereld.ding("steelpan")["naam"])
			for i in 3: hoogst[0] = minf(hoogst[0], r_.wereld.op_scherm(hij.lichtje_plek(i) + Vector2(0.0, hij._houding()[0] * PixelVak.PX * hij.scale.y - GROOT)).y))
		waar(hoogst[1] > 20 and hoogst[0] >= 0.0, "%s: alle lichtjes blijven in beeld: %.1f onder de rand, in %d beelden" % [maat, hoogst[0], hoogst[1]])
		gelijk(hoogst[2], "", "%s: er dansen geen druppels meer op de pan" % maat)
		await _eind()
