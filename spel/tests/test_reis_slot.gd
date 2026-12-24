# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## Het slot over elke plek die er is, op vier schermen, en met de grootste gast op elke plaats waar iemand kan staan: iedereen blijft te zien, en alles is te raken.

const Nep := preload("res://tests/nep/nepplekken.gd")
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(360, 780), Vector2i(432, 640), Vector2i(480, 640)]

func test_de_letters_staan_voor_niemand() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk3.gd"}
	for maat in MATEN:
		var h := await hoofd(maat)
		h.speel(2)
		await _tot(h, func() -> bool: return h.regie.wachten.wacht_nu)
		Nep.ruim_op()                                        # vanaf hier de echte plekken
		var r: Regie = h.regie
		r.wachten.wacht_nu = false
		for plek: String in Platen.plekken():
			var staan: Array = Platen.plek(plek)["staan"].keys().filter(func(s: String) -> bool: return not s.begins_with("stip_") and not s in ["speler", "maatje"])
			for n in staan.size():
				Staat.gegevens["thuis"] = ["baa", "alif", "noen", "raa"].slice(0, 2 + n % 3)
				Staat.gegevens["tas"] = ["thee", "kwast", "ketel", "pet"].slice(0, n % 5)
				r._stap = ""
				r.reis.dieren.clear()
				r.reis.zet("nabil", "%s/%s" % [plek, staan[n]], {"plaat": "olifant"})
				await r.reis.ga(plek)
				r.slot()
				await _tot(h, func() -> bool: return r._boven.get_node_or_null("slot/verder") != null)
				await beelden(3)
				_kijk(h, "%s, met iemand op %s, %d letters en %d dingen, op %s" % [plek, staan[n], Staat.gegevens["thuis"].size(), Staat.tas.size(), maat])
				r._boven.get_node("slot").free()
		h.stop_verhaal()
		await beelden(2)
		ruim_op()
	Hoofd.boek = {}

func _tot(h: Hoofd, f: Callable) -> void:
	for i in 400:
		await beelden()
		if h.regie.paneel != null and not h._wisselt and f.call(): return
	fout("dat komt niet: %s" % [h.regie.stand()])

func _kijk(h: Hoofd, wat: String) -> void:
	var r: Regie = h.regie
	var slot: Slot = r._boven.get_node("slot")
	var onder := r.paneel.position.y
	var knoppen: Array = ["nogeens", "verder"].map(func(k: String) -> Rect2: return (slot.get_node(k) as Control).get_rect())
	var vakken: Array = slot.letters.map(func(f: LetterFiguur) -> Rect2: return Rect2(f.position + f.vlak().position, f.vlak().size))
	for i in vakken.size():
		var v: Rect2 = vakken[i]
		if not Rect2(0, 0, slot.size.x, onder).encloses(v): fout("%s: letter %d valt buiten beeld: %s" % [wat, i, v])
		for j in i: if v.intersects(vakken[j]): fout("%s: twee letters staan over elkaar" % wat)
		for k: Rect2 in knoppen: if v.intersects(k): fout("%s: een letter staat over een knop" % wat)
		for id: String in r.wereld.dieren():
			var d: Rect2 = r.wereld.dier(id).vlak()
			var top: float = r.wereld.op_scherm(d.position).y
			if top > onder * 0.22 + v.size.y + 20.0 and v.end.y > top: fout("%s: een letter staat voor %s" % [wat, id])
	var ruim: float = r.wereld.size.x * 360.0 / 270.0 - onder      # zoveel van het toneel past er niet in beeld
	for id: String in ["speler", "maatje"]:
		var voet: float = r.wereld.op_scherm(r.wereld.dier(id).voet()).y
		if ruim > 80.0 and voet > knoppen[0].position.y: fout("%s: %s staat achter de knoppen" % [wat, id])
