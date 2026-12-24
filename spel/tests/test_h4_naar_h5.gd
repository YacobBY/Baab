# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Echt
## Van het eind van hoofdstukje 4 naar het begin van 5: de zee is dezelfde. Eerst lagen er vier zeilbootjes dichtbij, en een tik later vier lantaarns heel ver weg.

## Wat er op zee te zien is: {lantaarns: waar ze dobberen, puntjes: tegen de einder, boten: hoeveel}.
func _op_zee(r: Regie) -> Dictionary:
	var uit := {"lantaarns": [], "puntjes": 0, "boten": 0}
	for n: Node in r.wereld.toneel().get_children():
		if n.is_queued_for_deletion() or n is CanvasItem and not (n as CanvasItem).visible: continue
		if n is Lantaarn: uit["lantaarns"].append(n.thuis)
		elif n is Lantaarn.Andere: uit["puntjes"] += 1
		elif n is Bootje: uit["boten"] += 1
	uit["lantaarns"].sort()
	return uit

## Het verhaal houdt op terwijl de bootjes nog wegvaren. Dan vraagt niemand nog iets aan een verhaal dat er niet meer is: in de browser stond het beeld daarna stil.
func test_het_verhaal_stopt_en_ze_varen_nog() -> void:
	await _vanaf_stuk("donker")
	await _wacht(func() -> bool: return h.regie.bootjes.any(func(b: Bootje) -> bool: return b.maat < 0.5), "ze varen weg")
	h.stop_verhaal()
	await _s(8.0)
	await _eind()

func test_de_zee_blijft_de_zee() -> void:
	await _vanaf_stuk("donker")
	var r: Regie = h.regie
	var eerst: Array = r.bootjes.map(func(b: Bootje) -> String: return b.letter)
	eerst.sort()
	gelijk([eerst, _op_zee(r)["lantaarns"]], [["baa", "noen"], []], "overdag liggen er twee bootjes, en brandt er niets")
	var maten := {}                                          # hoe groot ze waren, en waar het laatst
	_vaart(4.0)
	await _tot("klaar", "", func(_r: Regie) -> void:
		for b in r.bootjes: if is_instance_valid(b) and not b.is_queued_for_deletion(): maten.get_or_add(b.letter, []).append([b.maat, b.position]))
	_vaart(SNEL)
	for l: String in maten:
		var rij: Array = maten[l].map(func(q: Array) -> float: return q[0])
		var ver: Array = r.kade["boot"]["ver"][l]
		waar(rij[-1] < 0.25 and range(1, rij.size()).all(func(i: int) -> bool: return rij[i] <= rij[i - 1] + 0.001), "het bootje van %s wordt steeds kleiner: %.2f ... %.2f" % [l, rij[0], rij[-1]])
		waar(maten[l][-1][1].distance_to(Vector2(ver[0], ver[1])) < 14.0, "en waar je het het laatst zag brandt nu zijn lantaarn: %s, en %s" % [maten[l][-1][1], ver])
	var vier := _op_zee(r)
	gelijk([vier["lantaarns"].size(), vier["puntjes"], vier["boten"]], [4, 1, 0], "aan het eind van 4: vier lantaarns, de puntjes tegen de einder, en geen zeil meer")
	h.speel(5)
	await _wacht(func() -> bool: return h.regie.paneel != null and h.regie.nummer == 5 and not h._wisselt, "hoofdstukje 5")
	gelijk(_op_zee(h.regie), vier, "en zo begint 5")
	await _eind()
