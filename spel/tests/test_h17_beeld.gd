# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hier telt het kind drie lichtjes. Ze zijn op elk scherm helemaal in beeld, ook als Thaa stuitert van blijdschap; er ligt dan geen bol meer in het bakje, en er kijkt geen uil met gele ogen: anders telt
## het er meer. En Sjien op het bed komt nooit voor het bord: een stip is daar een lichtje.

const GROOT := 5.0                     ## kunstpixels: de halve maat van een lichtje, zonder zijn gloed
const AF := ["begin", "wek", "boem", "uilen"]
const STAAT := {"af": AF, "plek": "beerhut", "dieren": {"beer": {"plek": "beerhut", "staplek": "beer", "plaat": "beer@vloer"}}, "beelden": {"beerhut/bedbord": ["bedbord#licht"], "beerhut/deken": ["deken#plat"], "beerhut/uil_0": ["uil_0#kijkt"], "beerhut/uil_1": ["uil_1#kijkt"], "beerhut/uil_2": ["uil_2#kijkt"]}}

func test_drie_lichtjes_in_beeld() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		_met_microfoon("goed")
		await _in(17, STAAT, maat)
		var r: Regie = h.regie
		var hoogst := [INF, 0, "", INF]
		await _tot("ijsje", "schrijf", func(r_: Regie) -> void:
			if not r_.op_plek() or r_.figuur == null or not is_instance_valid(r_.figuur) or not r_.figuur.letter in ["thaa", "sjien"] or not _beeld_ligt_stil(r_.wereld): return
			var hij: LetterFiguur = r_.figuur
			var top := INF
			for i in 3: top = minf(top, hij.lichtje_plek(i).y + hij._houding()[0] * PixelVak.PX * hij.scale.y - GROOT)
			if hij.letter == "sjien":
				if hij.position.distance_to(load("res://verhaal/hoofdstuk17.gd").OP_DE_RAND) < 1.0: hoogst[3] = minf(hoogst[3], top)
				return
			if hij.toont == 2 or r_._spreekt == "" and r_._wacht["soort"] == "": return      # de derde is er nog niet, of hij vliegt al naar het tekenvlak
			hoogst[1] += 1
			if not str(r_.wereld.ding("ijsje")["naam"]).begins_with("ijsje#bakje") or Beerhut.er_zijn_uilen(r_): hoogst[2] = str(r_.wereld.ding("ijsje")["naam"])
			hoogst[0] = minf(hoogst[0], r_.wereld.op_scherm(Vector2(0.0, top)).y))
		waar(hoogst[1] > 20 and hoogst[0] >= 0.0, "%s: alle lichtjes blijven in beeld: %.1f onder de rand, in %d beelden" % [maat, hoogst[0], hoogst[1]])
		gelijk(hoogst[2], "", "%s: er liggen geen bollen meer in het bakje, en de uilen zijn ondergedoken" % maat)
		waar(hoogst[3] < INF and hoogst[3] >= 162.0, "%s: Sjien blijft onder het bord van het bed: %.1f" % [maat, hoogst[3]])
		await _eind()
