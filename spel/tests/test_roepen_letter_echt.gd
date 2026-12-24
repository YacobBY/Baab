# SPDX-License-Identifier: GPL-3.0-or-later
extends Letterproef
## Op het plein, en als het verhaal jullie er precies achter zette (zie letterproef.gd).

func test_op_het_plein() -> void: await _bij(2, H2Kind.stand("wek"), ["baa", "alif", "noen"], "alif", "deur")

## Het verhaal zette jullie er precies achter: dan doen jullie een stap opzij, en staan daarna naast elkaar, in beeld.
func test_een_stap_opzij() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		_oor = Oor.get_script()
		Oor.set_script(load("res://tests/kind_oor.gd"))
		await _in(2, H2Kind.stand("wek"), maat)
		var r: Regie = h.regie
		if await _tot_letter(r, "baa"): await _roept("baa")
		if await _tot_letter(r, "alif"):
			await _s(1.5)
			var hier: Vector2 = Platen.van_plek(r.wereld.plek, r.wereld._groots.get_center())
			for id: String in ["speler", "maatje"]: r.wereld.dier(id).zet_neer(r.wereld.dichtbij(hier + (Vector2(8, -8) if id == "maatje" else Vector2.ZERO)))
			waar(_achter_de_letter(r, "speler") > MAG, "%s: eerst zit het konijn er half achter" % maat)
			r.wereld._groots_s = 0.0
			await _staan(r)
			await _keur(r, "%s, opzij" % maat, 0.5)
			var beeld := Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y)
			for id: String in ["speler", "maatje"]: waar(beeld.has_point(r.wereld.op_scherm(r.wereld.dier(id).vlak().get_center())), "%s: %s is in beeld" % [maat, id])
			waar(r.wereld.dier("speler").voet().distance_to(r.wereld.dier("maatje").voet()) > 24.0, "%s: ze staan naast elkaar" % maat)
		await _eind()
