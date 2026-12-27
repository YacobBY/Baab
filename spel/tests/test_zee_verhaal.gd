# SPDX-License-Identifier: GPL-3.0-or-later
extends Zeeproef
## Wat er op zee gebeurt (plekken/zee/zee.gd): uitvaren, varen, de wolken, de schapen, het nest, en de nacht waarin de zee zakt. En dat het kind nooit vast komt te zitten.

func test_uitvaren_en_varen() -> void:
	var r := await _regie()
	Zee.open_zee(r)
	for d: String in ROTS: gelijk(_nu(r, d), "niets", "midden op zee is er geen " + d)
	waar(_nu(r, "torenvoet").begins_with("torenvoet#"), "maar wel de voet van de toren, heel ver weg")
	r.beeld("zee/haven", "haven#zwaait", true)
	await Zee.uitvaren(r)
	gelijk([_nu(r, "haven"), _nu(r, "boot"), Zee.stroom(r).naar], ["haven#ver", "boot#stil", 0.0], "de haven is ver weg, en de boot ligt stil")
	Zee.touw(r, "slap")
	gelijk(_nu(r, "touw"), "touw#slap", "het touw ligt slap")
	Zee.touw(r, "licht")
	gelijk(_nu(r, "touw"), "touw#slap_licht", "en het bordje geeft licht")
	Zee.touw(r, "strak")
	Zee.vaart(r)
	waar(_nu(r, "touw").begins_with("touw#strak") and _nu(r, "boot").begins_with("boot#vaart") and _nu(r, "vlag").begins_with("vlag#grijs") and Zee.stroom(r).naar == Zee.VAART, "de walvis trekt, en ze varen")
	Zee.touw(r, "")
	gelijk(_nu(r, "touw"), "niets", "en het touw is weer weg")
	r.stop()
	ruim_op()

## Het water komt langzaam op gang, en drijft uit als het ophoudt.
func test_de_stroom() -> void:
	var r := await _regie()
	var s := Zee.stroom(r)
	gelijk(s, Zee.stroom(r), "er is er maar een")
	Hoofd.rust = false
	s.naar = 40.0
	s._process(0.5)
	waar(s.nu > 0.0 and s.nu < 40.0, "hij komt op gang: %s" % s.nu)
	for i in 10: s._process(0.5)
	gelijk(s.nu, 40.0, "en dan vaart hij")
	s.naar = 0.0
	for i in 10: s._process(0.5)
	gelijk(s.nu, 0.0, "en hij drijft uit")
	Hoofd.rust = true
	r.stop()
	ruim_op()

func test_de_wolken() -> void:
	var r := await _regie()
	Zee.open_zee(r)
	await Zee.wolken_komen(r)
	var m := Zee.mist(r)
	waar(m.hoe_dicht("ver") == 1.0 and m.hoe_dicht("voor") == 1.0, "alles is grijs")
	Zee.in_de_wolken(r)
	for d: String in ROTS: gelijk(_nu(r, d), "niets", "in het grijs zie je nog geen " + d)
	waar(not r._opschriften.has("deur"), "en ook geen letters van de deur")
	for i in 2:
		var b := Zee.mistboot(r, ["faa", "qaaf"][i], i)
		waar(b.z_index > Zeemist.LAGEN["ver"] and b.z_index < Zeemist.LAGEN["voor"], "het bootje van %s ligt in de wolken" % b.letter)
		waar(Rect2(0, 84, 270, 232).encloses(Rect2(b.zeil() - b.zeil_maat() / 2.0, b.zeil_maat())), "zijn zeil is overal in beeld")
		waar(not Rect2(b.zeil() - b.zeil_maat() / 2.0, b.zeil_maat()).intersects(Rect2(8, 236, 152, 60)), "en ligt niet achter de boot")
		Zee.zwaait(r, b)
		waar(m.is_open(b.zeil()), "na het roepen zie je %s goed" % b.letter)
		waar(not Rect2(148, 225, 122, 85).intersects(Rect2(b.zeil() - b.zeil_maat() / 2.0, b.zeil_maat())), "en ook niet achter de walvis")
	m.zet({"dichtbij": 0.5})
	m._process(0.1)
	gelijk(["ver", "voor", "dichtbij"].map(func(l: String) -> Vector4: return (m._laag[l].material as ShaderMaterial).get_shader_parameter("gaten")[1]).slice(1), [Vector4(184, 178, 44, 1), Vector4.ZERO], "elke laag heeft zijn eigen gaten: de bootjes in de voorste wolken, en niet over de boot")
	await Zee.paal(r)
	waar(r.bootjes.is_empty(), "de bootjes zijn weg: hun letters varen mee, en hier komt de rots")
	gelijk([_nu(r, "rots"), _nu(r, "rotsbord"), _nu(r, "schapen")], ["rots", "rotsbord", "niets"], "de paal is er, en de schapen nog niet")
	waar(m.is_open(_v(plek["borden"]["rots"]["midden"])) and m.hoe_dicht("ver") > 0.8, "het bord is te lezen, en de rest blijft grijs")
	r.opschrift("rots", "ghajm", "alles")
	await Zee.weer_wolken(r)
	gelijk([m.hoe_dicht("dichtbij"), r._opschriften["rots"].modulate.a], [0.0, 1.0], "na drie tellen is het weer zoals het was, met zijn letters")
	await Zee.schapen(r)
	gelijk(_nu(r, "schapen"), "schapen#kijkt", "daar zijn de schapen")
	await Zee.weg_vegen(r)
	for laag: String in Zeemist.LAGEN: gelijk(m.hoe_dicht(laag), 0.0, "geen wolken meer: " + laag)
	waar(_nu(r, "toren") == "toren#schildpad" and _nu(r, "schapen") != "niets" and r._opschriften["deur"].woord == "boerdj", "daar is de toren, met zijn dove bord")
	waar(not m.veeg, "en een vinger veegt niet meer")
	r.stop()
	ruim_op()

## Niemand zei dat je de wolken mag wegvegen (een speler zat er stil naar te kijken). Doet het kind niets, dan zegt Stip het, en nog eens, en pas dan veegt Qamar het voor. Veegt het meteen, dan zegt ze niets.
func test_stip_zegt_dat_je_mag_vegen() -> void:
	for veegt: bool in [false, true]:
		var r := await _regie()
		Zee.in_de_wolken(r, "paal")
		await r.tot(r._vrij, 4.0)
		var zei: Array[String] = []
		var klaar := [false]
		var gaat := func() -> void:
			await Zee.wolken_worden_schapen(r, func() -> void: zei.append("qamar"))
			klaar[0] = true
		gaat.call()
		var was := ""
		var m := Zee.mist(r)
		for i in 4000:
			if klaar[0]: break
			if veegt and m.veeg: m.geveegd += 9.0
			await beelden()
			if r._spreekt != was and r._spreekt != "": zei.append(r._spreekt)
			was = r._spreekt
		waar(klaar[0], "de wolken gaan altijd weg")
		gelijk(zei, [] if veegt else ["veeg_de_wolken_weg", "veeg_de_wolken_weg", "qamar"], "het kind veegt zelf: %s" % veegt)
		waar(_nu(r, "schapen").begins_with("schapen#graast"), "en er staan schapen: " + _nu(r, "schapen"))
		r.stop()
		ruim_op()

## Een vinger maakt een gat, en dat groeit weer dicht. Hij tikt ook gewoon: de mist houdt niets tegen.
func test_een_gat_in_de_wolken() -> void:
	var r := await _regie()
	Zee.in_de_wolken(r)
	var m := Zee.mist(r)
	var punt := Vector2(210, 170)
	waar(not m.is_open(punt), "het is dicht")
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = m.get_global_transform_with_canvas() * punt
	m._input(e)
	m._process(0.4)
	waar(m.is_open(punt), "een vinger maakt een gat")
	for i in 60:
		var n := InputEventMouseMotion.new()
		n.position = m.get_global_transform_with_canvas() * (punt + Vector2(-i * 2.0, 0))
		m._input(n)
	waar(m.geveegd > 90.0 and m._gaten.size() <= Zeemist.MEEST, "vegen telt mee, en het worden er nooit te veel: %s, %d" % [m.geveegd, m._gaten.size()])
	for i in 20: m._process(0.3)
	waar(not m.is_open(punt) and m._gaten.is_empty(), "en het groeit weer dicht")
	for laag: ColorRect in m.get_children(): gelijk(laag.mouse_filter, Control.MOUSE_FILTER_IGNORE, "een tik gaat erdoorheen")
	Zee.veeg(r, false)
	m._input(e)
	waar(m._gaten.is_empty(), "en als het niet mag gebeurt er niets")
	r.stop()
	ruim_op()

func test_bij_de_rots() -> void:
	var r := await _regie()
	Zee.bij_de_rots(r)
	Zee.vlag_blauw(r)
	Zee.vaart(r)
	waar(_nu(r, "vlag").begins_with("vlag#blauw"), "de vlag is blauw, en blijft dat als ze varen")
	Zee.vaart(r, 0.0)
	var zat: Vector2 = r.wereld.ding("meeuw")["s"].position
	await Zee.meeuw_vliegt(r)
	waar(_nu(r, "meeuw").begins_with("meeuw#vliegt") and r.wereld.ding("meeuw")["s"].position == zat + _v(plek["meeuw"]["lucht"]) - _v(plek["meeuw"]["mast"]), "de meeuw hangt in de lucht, achter de vlag")
	await Zee.meeuw_zit(r)
	gelijk([_nu(r, "meeuw"), r.wereld.ding("meeuw")["s"].position], ["meeuw#zit", zat], "en zit weer op de mast")
	Zee.kaartje(r)
	gelijk(_nu(r, "nestkaart"), "nestkaart#dof", "het kaartje van Qamar")
	Zee.kaartje(r, true)
	gelijk(_nu(r, "nestkaart"), "nestkaart#licht", "geeft licht")
	Zee.kaartje(r, null)
	gelijk(_nu(r, "nestkaart"), "niets", "en is weer weg")
	Zee.nestlicht(r)
	waar(_nu(r, "nestlicht").begins_with("nestlicht#"), "het nest gaat aan")
	await Zee.zeil_bol(r)
	gelijk(_nu(r, "zeil"), "zeil#bol", "het zeil staat bol")
	await Zee.schildpad(r)
	gelijk(_nu(r, "toren"), "toren#wijst", "de schildpad wijst naar beneden")
	Zee.bij_de_rots(r)
	gelijk([_nu(r, "toren"), _nu(r, "zeil")], ["toren#wijst", "zeil#bol"], "komt het kind terug, dan staat het er nog zo")
	r.stop()
	ruim_op()

func test_de_nacht() -> void:
	var r := await _regie(MATEN[0], {"avond": true})
	waar(r.wereld.avond, "het is nacht")
	Zee.nacht(r)
	for d: String in ["boot", "binnen", "mast", "zeil", "vlag", "meeuw", "rotsbord"]: gelijk(_nu(r, d), "niets", d + " is thuis")
	for id: String in r.wereld.dieren(): waar(not r.wereld.dier(id).visible, id + " staat niet op het water")
	gelijk([_nu(r, "toren"), _nu(r, "trots")], ["toren#licht", "trots#droog0"], "er brandt een lichtje, en de trap staat onder water")
	await Zee.zakt(r)
	gelijk([_nu(r, "toren"), _nu(r, "trots")], ["toren#uit", "trots#droog6"], "de trap ligt droog, en het lichtje is uit")
	waar(Zee.mist(r).hoe_dicht("ver") > 0.2 and Zee.mist(r).hoe_dicht("ver") < 0.6, "en over het water komt de eerste mist aan")
	r.stop()
	ruim_op()
