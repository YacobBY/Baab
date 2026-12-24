# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Kinderen die alles door elkaar doen: ze tikken op wat ze zien, lopen heen en weer, zeggen niets of iets anders, en gaan midden in het verhaal weg en komen terug.
## Ze komen er allemaal. Samen zijn het er twintig; de anderen staan in test_h3_zwerven.gd en test_h3_druktemakers.gd, dan draaien ze naast elkaar.

func test_zeven_kinderen() -> void:
	var overal := {}
	var weg := 0
	for z in 7:
		await _zwerf(3, z)
		weg += weg_geweest
		for p: String in bezocht: overal[p] = int(overal.get(p, 0)) + int(bezocht[p])
	waar(weg > 7, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)
	for p: String in ["plein", "werkplaats", "kade"]: waar(int(overal.get(p, 0)) > 10, "en liepen vaak genoeg heen en weer: %s" % overal)
	waar(volgordes.size() >= 3, "water en lucifers kwamen in meer dan een volgorde: %d" % volgordes.size())
	print("%d volgordes, %d keer weg en terug, bezoeken: %s" % [volgordes.size(), weg, overal])
