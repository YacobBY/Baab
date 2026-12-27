# SPDX-License-Identifier: GPL-3.0-or-later
extends Zeeproef
## Op zee: telt een tik op precies dat wat Stip noemt, op elk stukje ervan en op alle maten, en staat het helemaal in beeld?
## "Waar Stip op wijst" in VERHAAL-6.md, hoofdstukje 3 en 4: wat ze noemt, de platen die daarbij horen, welke tik telt, en in welk water het gebeurt.
const WIJST := {
	"het touw": [[["touw", "touw#slap"]], ["ding:touw"], "open"],
	"het touw, strak": [[["touw", "touw#strak0"]], ["ding:touw"], "open"],
	"het bord van licht": [[["oogbord", "oogbord#dof"]], ["ding:oogbord"], "open"],
	"het bord op de paal, in de wolken": [[["rotsbord", "rotsbord"], ["rots", "rots"]], ["ding:rotsbord", "dier:ooievaar"], "paal"],
	"het bord op de paal": [[["rotsbord", "rotsbord#licht"]], ["ding:rotsbord"], "rots"],
	"de vlag": [[["vlag", "vlag#grijs0"], ["mast", "mast"]], ["ding:vlag", "ding:mast"], "rots"],
	"de vlag, blauw": [[["vlag", "vlag#blauw2"]], ["ding:vlag"], "rots"],
	"het zeil": [[["zeil", "zeil#slap"]], ["ding:zeil", "ding:mast"], "rots"],
	"het zeil, bol": [[["zeil", "zeil#bol"]], ["ding:zeil", "ding:mast"], "rots"],
	"de meeuw": [[["meeuw", "meeuw#zit"]], ["ding:meeuw"], "rots"],
	"een schaap": [[["schapen", "schapen#graast0"]], ["ding:schapen", "dier:ooievaar"], "rots"],
	"de trap": [[["trots", "trots#droog0"]], ["ding:trap", "ding:toren", "ding:rotsbord"], "rots"],
	"de deur van de toren": [[["toren", "toren#schildpad"], ["deurbord", "deurbord"]], ["ding:toren", "ding:trap"], "rots"],
	"het kaartje": [[["nestkaart", "nestkaart#dof"]], ["ding:nestkaart"], "rots"],
	"de haven": [[["haven", "haven#zwaait0"]], ["ding:haven"], "open"],
}

func _kijk(maat: Vector2i) -> void:
	var r := await _regie(maat)
	var w: Scherm = r.wereld
	w._zoom.x = 1.0
	for wat: String in WIJST:
		match WIJST[wat][2]:
			"open": Zee.open_zee(r)
			"paal": Zee.in_de_wolken(r, "paal")
			"rots": Zee.bij_de_rots(r)
		for id: String in ["touw", "oogbord", "nestkaart"]: w.zet_beeld(id, "niets")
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
				if q[0] == "mast" and absf(p.x - 84.0) > 6.0: continue      # aan de ra hangt het zeil
				var op: Vector2 = w.op_scherm(p)
				if not Rect2(0, 0, maat.x, w._vrij_tot).has_point(op):
					if q[0] != "toren" and p.x < 270.0: buiten += 1      # van de toren valt op een tablet het puntje van het dak weg, en zijn rots loopt het beeld uit
					continue
				if w.dieren().values().any(func(d: Node2D) -> bool: return d.z_index > z and _dekt(d, p)): continue      # daar zit iemand voor
				if w.dingen().values().any(func(d: Dictionary) -> bool: return d["s"].z_index > z and w._raakt_plaat(d["s"], p) and not platen.any(func(a: Array) -> bool: return w.ding(a[0]) == d)): continue      # of er hangt iets voor
				telt += 1
				var raak: String = w._wat(op)
				if raak in WIJST[wat][1]: continue
				mis += 1
				eerste = "%s bij %s" % [raak, p]
		gelijk(buiten, 0, "%s staat helemaal in beeld op %s" % [wat, maat])
		waar(telt > 20 and mis == 0, "%s: elke tik telt op %s: %d van de %d mis, %s" % [wat, maat, mis, telt, eerste])
	r.stop()
	ruim_op()

func test_wat_stip_noemt_op_een_telefoon() -> void: await _kijk(MATEN[0])
func test_wat_stip_noemt_op_een_lange_telefoon() -> void: await _kijk(MATEN[1])
func test_wat_stip_noemt_op_een_kleine_tablet() -> void: await _kijk(MATEN[2])
func test_wat_stip_noemt_op_een_tablet() -> void: await _kijk(MATEN[3])

## Alles is groot genoeg voor een vinger, en in het water om de boot is overal plaats om te tikken.
func test_tikvlakken() -> void:
	for maat in MATEN:
		var r := await _regie(maat)
		var v: Dictionary = r.wereld.vlakken()
		for id: String in ["boot", "mast", "zeil", "vlag", "meeuw", "rotsbord", "schapen", "toren", "trap", "water"]:
			waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
			if v.has("ding:" + id): waar(v["ding:" + id].size.x >= 44.0 and v["ding:" + id].size.y >= 44.0, "%s is groot genoeg op %s: %s" % [id, maat, v["ding:" + id].size])
		for p: Vector2 in [Vector2(20, 306), Vector2(100, 304), Vector2(200, 310)]: gelijk(r.wereld._wat(r.wereld.op_scherm(p)), "ding:water", "het water bij %s op %s" % [p, maat])
		Zee.open_zee(r)
		await beelden(1)
		for p: Vector2 in [Vector2(190, 230), Vector2(250, 260)]: gelijk(r.wereld._wat(r.wereld.op_scherm(p)), "ding:zee", "open zee bij %s op %s" % [p, maat])
		for id: String in ["rotsbord", "schapen", "toren"]: waar(not r.wereld.vlakken().has("ding:" + id), "%s is er midden op zee niet" % id)
		r.stop()
		ruim_op()

## Jullie zitten in de boot: de rand zit voor jullie poten, en niets zit voor jullie gezicht. Jij, Stip en Qamar zijn elk aan te tikken.
func test_in_de_boot() -> void:
	var r := await _regie()
	var w: Scherm = r.wereld
	for id: String in w.dieren():
		var d: Node2D = w.dier(id)
		var vlak: Rect2 = d.vlak()
		waar(d.z_index < w.ding("boot")["s"].z_index and d.z_index > w.ding("binnen")["s"].z_index, "%s zit in de boot" % id)
		var kop := Rect2(vlak.position, Vector2(vlak.size.x, vlak.size.y * 0.6))
		var weg := 0
		for p: Vector2 in _punten("boot", "boot#stil", 2): if kop.has_point(p) and _dekt(d, p): weg += 1
		waar(weg < 6, "de rand van de boot zit niet voor het gezicht van %s: %d" % [id, weg])
		gelijk(w._wat(w.op_scherm(Vector2(vlak.get_center().x, vlak.position.y + vlak.size.y * 0.45))), "dier:" + id, "een tik op %s" % id)
	r.stop()
	ruim_op()

func test_grapjes() -> void:
	var r := await _regie()
	for g: Dictionary in Platen.plek("zee")["grapjes"]:
		await r.wereld.speel_grapje(g["id"])
		gelijk(r.wereld.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
	gelijk([_nu(r, "zeil"), _nu(r, "meeuw"), _nu(r, "toren"), _nu(r, "water")], ["zeil#slap", "meeuw#zit", "toren#schildpad", "water#4"], "alles staat weer zoals het stond")
	r.stop()
	ruim_op()

## De walvis ligt met zijn buik op rij 308, voor de rots en rechts van de boot, en laat het bord op de paal vrij. (Zijn plaat is van een andere bouwer: is die er nog niet, dan slaat dit over.)
func test_de_walvis() -> void:
	if not Platen.heeft("dieren", "walvis/rust/0"): return
	for maat in MATEN:
		var r := await _regie(maat)
		r.zet("walvis", "zee/walvis", {"plaat": "walvis"})
		await beelden(2)
		var w: Scherm = r.wereld
		var d: Node2D = w.dier("walvis")
		var vlak: Rect2 = d.vlak()
		waar(absf(vlak.end.y - 308.0) < 6.0, "hij ligt op het water: %s" % vlak)
		waar(d.z_index > w.ding("boot")["s"].z_index and d.z_index < w.ding("touw")["s"].z_index, "voor de boot, en het touw ligt over hem heen")
		waar(not vlak.intersects(_om(plek["borden"]["rots"])) and w.op_scherm(vlak.end).y <= w._vrij_tot + 1.0, "het bord blijft vrij, en hij is in beeld op %s" % maat)
		gelijk(w._wat(w.op_scherm(vlak.get_center())), "dier:walvis", "een tik op hem op %s" % maat)
		r.stop()
		ruim_op()
