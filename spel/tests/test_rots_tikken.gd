# SPDX-License-Identifier: GPL-3.0-or-later
extends Rotsproef
## Op de rots: telt een tik op precies dat wat Stip noemt, op elk stukje ervan en op alle maten, en staat het helemaal in beeld?
## "Waar Stip op wijst" in VERHAAL-7.md, hoofdstukje 1 (en het bordje van 5): wat ze noemt, de platen die daarbij horen, en welke tik telt.
const WIJST := {
	"de deur": [[["torendeur", "torendeur#dicht"], ["torenbord", "torenbord"]], ["ding:torendeur", "ding:torenbord"]],
	"de mand": [[["mand", "mand#los"]], ["ding:mand"]],
	"het lampje": [[["lampje", "lampje#0"]], ["ding:lampje"]],
	"het lampje met het belletje": [[["lampje", "lampje#bel0"]], ["ding:lampje"]],
	"het bordje op de tree": [[["treebord", "treebord#dof"]], ["ding:treebord"]],
	"het zeewier": [[["zeewier", "zeewier#hangt0"]], ["ding:zeewier"]],
	"het zeewier op de steen": [[["wierplukje", "wierplukje#0"]], ["ding:wierplukje"]],
	"de krab": [[["plas", "plas#krab"]], ["ding:plas"]],
}

func _kijk(maat: Vector2i) -> void:
	var r := await _regie(maat)
	var w: Scherm = r.wereld
	w._zoom.x = 1.0
	for wat: String in WIJST:
		for id: String in ["mand", "lampje", "treebord", "wierplukje"]: w.zet_beeld(id, "niets")
		if wat == "het zeewier op de steen": w.zet_beeld("zeewier", "niets")
		var platen: Array = WIJST[wat][0]
		for q: Array in platen: w.zet_beeld(q[0], q[1])
		await beelden(1)
		var mis := 0
		var buiten := 0
		var telt := 0
		var eerste := ""
		for q: Array in platen:
			var z: int = w.ding(q[0])["s"].z_index
			for p: Vector2 in _punten(q[0], q[1], 2):
				if q[0] == "torendeur" and absf(p.x - 120.0) > 31.0: continue      # wat er na het vallen naast de deur ligt
				var op: Vector2 = w.op_scherm(p)
				if not Rect2(0, 0, maat.x, w._vrij_tot).has_point(op):
					buiten += 1
					continue
				if w.dieren().values().any(func(d: Node2D) -> bool: return d.z_index > z and _dekt(d, p)): continue      # daar zit iemand voor
				if w.dingen().values().any(func(d: Dictionary) -> bool: return d["s"].z_index > z and w._raakt_plaat(d["s"], p) and not platen.any(func(a: Array) -> bool: return w.ding(a[0]) == d)): continue      # of er ligt iets voor
				telt += 1
				var raak: String = w._wat(op)
				if raak in WIJST[wat][1]: continue
				mis += 1
				eerste = "%s bij %s" % [raak, p]
		gelijk(buiten, 0, "%s staat helemaal in beeld op %s" % [wat, maat])
		waar(telt > 20 and mis == 0, "%s: elke tik telt op %s: %d van de %d mis, %s" % [wat, maat, mis, telt, eerste])
	# de twee bootjes in de mist: het hele zeil en het licht in de mast, en er hangt niets voor
	for nr in 2:
		var b := Rots.mistboot(r, ["qaaf", "djiem"][nr], nr)
		var plaat: Platen.Plaat = b._plaat()
		var vak := Rect2(b.position + plaat.schuif * b.maat, plaat.maat() * b.maat)
		for hoek: Vector2 in [vak.position, vak.end]: waar(Rect2(0, 0, maat.x, w._vrij_tot).has_point(w.op_scherm(hoek)), "het bootje van %s is helemaal in beeld op %s: %s" % [b.letter, maat, w.op_scherm(hoek)])
		var zeil := Rect2(b.zeil() - b.zeil_maat() / 2.0, b.zeil_maat()).expand(b.position + _v(plek["lantaarn"]) * b.maat)
		waar(not zeil.intersects(Rect2(52, 0, 136, 240)), "het zeil van %s hangt niet voor de toren" % b.letter)
		for id: String in ["mast", "walvis", "boot", "raam_onder"]: waar(not _punten(id, w.ding(id)["naam"], 2).any(func(p: Vector2) -> bool: return zeil.has_point(p)), "%s hangt niet voor het zeil van %s" % [id, b.letter])
		waar(not w.dieren().values().any(func(d: Node2D) -> bool: return d.vlak().intersects(zeil)), "en er zit niemand voor het zeil van %s" % b.letter)
	r.stop()
	ruim_op()

func test_wat_stip_noemt_op_een_telefoon() -> void: await _kijk(MATEN[0])
func test_wat_stip_noemt_op_een_lange_telefoon() -> void: await _kijk(MATEN[1])
func test_wat_stip_noemt_op_een_kleine_tablet() -> void: await _kijk(MATEN[2])
func test_wat_stip_noemt_op_een_tablet() -> void: await _kijk(MATEN[3])

## Alles is groot genoeg voor een vinger. (Op een tablet valt het onderste raam half weg: dat noemt niemand.)
func test_tikvlakken() -> void:
	for maat in MATEN:
		var r := await _regie(maat)
		for q: Array in [["mand", "mand#los"], ["lampje", "lampje#0"]]: r.wereld.zet_beeld(q[0], q[1])
		await beelden(1)
		var v: Dictionary = r.wereld.vlakken()
		for id: String in ["torendeur", "torenbord", "zeewier", "plas", "walvis", "boot", "mand", "lampje"]:
			waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
			if v.has("ding:" + id): waar(v["ding:" + id].size.x >= 48.0 and v["ding:" + id].size.y >= 48.0, "%s is groot genoeg op %s: %s" % [id, maat, v["ding:" + id].size])
		gelijk(r.wereld._wat(r.wereld.op_scherm(Vector2(262, 200))), "ding:walvis", "de rug van de walvis op %s" % maat)
		gelijk(r.wereld._wat(r.wereld.op_scherm(Vector2(234, 246))), "dier:baba", "en Baba, op %s" % maat)
		await _met_iedereen(r)
		for q: Array in [["wachter", Vector2(116, 200)], ["wachter", Vector2(118, 216)], ["wachter", Vector2(122, 208)], ["nabil", Vector2(48, 246)], ["hond", Vector2(22, 274)]]: gelijk(r.wereld._wat(r.wereld.op_scherm(q[1])), "dier:" + q[0], "een tik op %s op %s" % [q[0], maat])
		# elk stukje van de wachter telt, ook zijn bril, en ook nu hij voor een open deur zit (het lampje en de tree voor hem niet)
		var w: Scherm = r.wereld
		var d: Node2D = w.dier("wachter")
		var mis: Array = []
		for y in range(int(d.vlak().position.y), int(d.vlak().end.y), 3): for x in range(int(d.vlak().position.x), int(d.vlak().end.x), 3):
			var p := Vector2(x + 0.5, y + 0.5)
			if not _dekt(d, p) or w.dieren().values().any(func(e: Node2D) -> bool: return e != d and e.z_index > d.z_index and _dekt(e, p)) or w.dingen().values().any(func(e: Dictionary) -> bool: return e["s"].z_index > d.z_index and w._raakt_plaat(e["s"], p)): continue
			if w._wat(w.op_scherm(p)) != "dier:wachter": mis.append([p, w._wat(w.op_scherm(p))])
		gelijk(mis, [], "elk stukje van de wachter telt op %s" % maat)
		r.stop()
		ruim_op()

func test_grapjes() -> void:
	var r := await _regie()
	for q: Array in [["mand", "mand#los"], ["lampje", "lampje#0"], ["wierhoop", "wierhoop#0"], ["treebord", "treebord#dof"]]: r.wereld.zet_beeld(q[0], q[1])
	for g: Dictionary in Platen.plek("rots")["grapjes"]:
		await r.wereld.speel_grapje(g["id"])
		gelijk(r.wereld.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
	gelijk([_nu(r, "torendeur"), _nu(r, "plas"), _nu(r, "walvis"), _nu(r, "raam_onder")], ["torendeur#dicht", "plas#krab", "walvis#0", "raam_onder#0"], "alles staat weer zoals het stond")
	gelijk([_nu(r, "zeewier"), _nu(r, "wierplukje")], ["niets", "wierplukje#0"], "en het zeewier ligt op de steen")
	waar(not r.wereld.vlakken().has("ding:zeewier") and r.wereld.vlakken().has("ding:wierplukje"), "en daar valt er weer op te tikken")
	gelijk(r.reis.beelden["rots/wierplukje"][0], "wierplukje#0", "de reis onthoudt het")
	r.stop()
	ruim_op()
