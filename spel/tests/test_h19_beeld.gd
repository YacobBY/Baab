# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind roept de naam van Haa: dan zweeft hij helemaal in beeld boven de hut, met zijn ogen, op elk scherm. En de hut zelf ook: zo zie je dat hij de ingang is.

func test_haa_is_te_zien() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		_met_microfoon("goed")
		await _in(19, H19Stand.na("puft"), maat)
		var r: Regie = h.regie
		var zag := [0, INF, INF]
		await _tot("hut", "schrijf", func(r_: Regie) -> void:
			if not r_.op_plek() or not is_instance_valid(r_.figuur) or not _beeld_ligt_stil(r_.wereld) or not r_._spreekt in ["hij_heet_haa", "blaas_op_je_hand", "roep_zijn_naam"]: return
			var q := Rect2(r_.figuur.position + r_.figuur.ruimte().position * r_.figuur.scale, r_.figuur.ruimte().size * r_.figuur.scale)
			var hut := Rect2(112, 164, 86, 98)
			zag[0] += 1
			zag[1] = minf(zag[1], minf(r_.wereld.op_scherm(q.position).y, r_.wereld.op_scherm(q.position).x))
			zag[2] = minf(zag[2], r_.paneel.position.y - r_.wereld.op_scherm(hut.end).y))
		waar(zag[0] > 5 and zag[1] >= 0.0 and zag[2] >= 0.0, "%s: Haa en de hut zijn helemaal te zien: %s" % [maat, zag])
		await _eind()

## Na de zee staan jij en Stip op het zand, en niet midden in het water, ook als het kind de zee en de toren aantikt.
func test_je_blijft_op_het_zand() -> void:
	_met_microfoon("goed")
	await _in(19, H19Stand.na("teen"))
	var r: Regie = h.regie
	var verst := [INF]
	await _tot("klaar", "", func(r_: Regie) -> void: if r_.op_plek() and r_.wereld.dier("speler") != null: verst[0] = minf(verst[0], r_.wereld.dier("speler").voet().y))
	waar(verst[0] > 250.0, "je dier liep niet de zee in: %s" % [verst])
	for wie: String in ["speler", "maatje"]: waar(r.wereld.dier(wie).voet().y > 250.0, "%s staat vooraan: %s" % [wie, r.wereld.dier(wie).voet()])
	for wie: String in ["speler", "maatje", "baba", "rana"]: waar(r.wereld.toneel().has_node("ijsje_" + wie), "%s heeft een ijsje" % wie)
	gelijk(r.wereld.ding("toren")["naam"], "toren#licht", "het lichtje in de toren brandt, met het schildpadje ervoor")
	await _eind()
