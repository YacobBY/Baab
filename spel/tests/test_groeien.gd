# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Wat je schrijft, groeit (r.groei en r.groei_vrij in kern/regie/tuinwerk.gd): een letter op het bordje van een stokje, water, en dan een plant.

func _oor(antwoorden: Array, daarna := "goed", mag := true) -> Script:
	var echt: Script = Oor.get_script()
	Oor.set_script(load("res://tests/kind_oor.gd"))
	Oor.antwoorden = antwoorden
	Oor.daarna = daarna
	Oor.mag = mag
	return echt

## De vier zaadjes, met de hulp uit het verhaal: elk groeit, met zoveel bloemen als hij lichtjes heeft, en is bewaard.
func test_de_vier_zaadjes() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844)]:
		var r := await _tuin(maat)
		r.zet("tuinman", "tuinman_strook")
		for q: Array in [["1", "noen", "hoofd", 1], ["2", "baa", "hoofd", 1], ["3", "taa", "pijlen", 2], ["4", "waaw", "pijlen", 0]]:
			_gezegd.clear()
			gelijk(await _kind(r, r.groei.bind(q[0], q[1], q[2], {"giet": "tuinman"})), q[1], "op stokje %s" % q[0])
			var p: LetterPlant = r.tuinwerk().plant(q[0])
			waar(p != null and p.staat and not p.slaapt, "er staat een plant")
			gelijk([p.letter, p._bloem.size()], [q[1], q[3]], "met zoveel bloemen als hij lichtjes heeft")
			waar(p._blad.size() > 0, "en blaadjes")
			gelijk([r.vlak, r.les(), r._opschriften["plant_" + q[0]]], [null, false, p], "het vlak is dicht, en hij telt mee bij de borden")
			gelijk([Staat.gegevens["planten"][q[0]]["wie"], Staat.gegevens["geschreven"][q[1]][q[2]]], [q[1], 1], "bewaard, en onthouden hoe hij geschreven werd")
			waar("naam_" + str(q[1]) in _gezegd, "hij roept zichzelf: %s" % [_gezegd])
		gelijk(r.borden().size(), 4, "vier planten")
		await _weg()

## `voor` is de lege gieter: het kind moet dan op de regenton kunnen tikken, dus het vlak is dicht, en op het bordje staat de letter al. Pas daarna roept het hem, en komt er water.
func test_eerst_het_bordje_dan_de_gieter_dan_groeit_hij() -> void:
	var r := await _tuin()
	var bij := []
	var af: Variant = await _kind(r, r.groei.bind("1", "noen", "hoofd", {"zinnen": ["schrijf_er_een_letter_op"], "voor": func() -> void:
		var p: LetterPlant = r.tuinwerk().plant("1")
		bij.append([r.vlak, r.les(), p.letter, p.staat, "naam_noen" in _gezegd])
		await r.zeg("tuinman_gieter_is_leeg")}))
	gelijk(af, "noen", "klaar")
	gelijk(bij, [[null, false, "noen", false, false]], "het vlak is dicht, er is alleen nog een bordje, en niemand zei zijn naam")
	waar(_gezegd.find("tuinman_gieter_is_leeg") < _gezegd.find("naam_noen"), "%s" % [_gezegd])
	await _weg()

## Het kind schrijft Alif, en dan pas Noen. Alif groeit ook, en zegt zijn naam; dan waait het bordje leeg. Bewaard wordt alleen wat er blijft staan.
func test_een_andere_letter_groeit_ook() -> void:
	var r := await _tuin()
	var kwam: Array[String] = []
	r.wereld.toneel().child_entered_tree.connect(func(n: Node) -> void: if n is LetterPlant: kwam.append((n as LetterPlant).letter))
	var stond := []
	var deed := [0]
	var af: Variant = await _kind(r, r.groei.bind("1", "noen", "hoofd", {}), func(_r: Regie, v: TekenVlak) -> bool:
		if not _mag(v) or not v._lijnen.is_empty(): return true
		var p: LetterPlant = r.tuinwerk().plant("1")
		stond.append(p.letter if p != null else "leeg")
		deed[0] += 1
		_streek(v, "alif_los" if deed[0] == 1 else "noen_los")
		return true)
	gelijk([af, deed[0], stond], ["noen", 2, ["leeg", "leeg"]], "de tweede keer is het bordje weer leeg")
	gelijk(kwam, ["alif", "noen"], "Alif groeide ook echt, en kwam niet alleen kijken")
	waar(_gezegd.find("naam_alif") >= 0 and _gezegd.find("naam_alif") < _gezegd.find("naam_noen"), "Alif zei zijn naam: %s" % [_gezegd])
	gelijk([Staat.gegevens["planten"].size(), Staat.gegevens["planten"]["1"]["wie"], r.borden().size()], [1, "noen", 1], "en alleen Noen blijft")
	await _weg()

## Een letter die het kind nog niet kent groeit niet: die komt later.
func test_een_letter_van_later() -> void:
	var r := await _tuin()
	var deed := [false]
	await _kind(r, r.groei.bind("1", "noen", "hoofd", {}), func(_r: Regie, v: TekenVlak) -> bool:
		if deed[0]: return not "die_komt_later" in _gezegd
		if not _mag(v) or not v._lijnen.is_empty(): return true
		deed[0] = true
		_streek(v, "thaa_los")
		return true)
	waar(not "naam_noen" in _gezegd.slice(0, _gezegd.find("die_komt_later")), "eerst zegt Stip dat hij later komt: %s" % [_gezegd])
	gelijk(Staat.gegevens["planten"]["1"]["wie"], "noen", "en dan komt Noen gewoon")
	await _weg()

## Elk soort kind: het roept, het blijft stil, het oor kent zijn stem niet, of er is geen microfoon.
func test_elk_soort_kind() -> void:
	for daarna: String in ["goed", "stil", "stem", "geen"]:
		var echt := _oor([], daarna if daarna != "geen" else "stil", daarna != "geen")
		var r := await _tuin()
		gelijk(await _kind(r, r.groei.bind("3", "taa", "pijlen", {})), "taa", daarna)
		gelijk(r.tuinwerk().plant("3")._bloem.size(), 2, daarna + ": met twee bloemen")
		await _weg()
		Oor.set_script(echt)

func test_stoppen_middenin() -> void:
	for wanneer: String in ["schrijft", "roept"]:
		var r := await _tuin()
		var uit := _start(r.groei.bind("1", "noen", "hoofd", {}))
		await _tot(func() -> bool: return _mag(r.vlak), "het vlak")
		if wanneer == "roept":
			_streek(r.vlak, "noen_los")
			await _tot(func() -> bool: return r.vlak == null, "het is geschreven")
		Hoofd.nu.stop_verhaal()
		await beelden(6)
		gelijk(uit, ["", true], wanneer)
		waar(not Staat.gegevens.get("planten", {}).has("1"), "niets bewaard")
		ruim_op()

# ------------------------------------------------------------------ zomaar planten

## Op het lege stokje mag elke letter die het kind kent, zo vaak als het wil. Een nieuwe komt in de plaats van de vorige. Het verhaal wacht gewoon door.
func test_het_lege_stokje() -> void:
	var r := await _tuin()
	r.zet_planten()
	r.grapjes["stok_los"] = r.groei_vrij
	var verhaal := _start(r.tik.bind("regenton", ["hint_regenton"]))
	await beelden(2)
	for l: String in ["raa", "baa"]:
		r.wereld.getikt.emit("stok_los")
		await _tot(func() -> bool: return _mag(r.vlak), "het vlak voor " + l)
		waar(r.vlak.has_node("toeter_klaar"), "met een vinkje om weer weg te gaan")
		_streek(r.vlak, l + "_los")
		await _tot(func() -> bool: return r.vlak == null and r.tuinwerk().plant("los") != null and r.tuinwerk().plant("los").letter == l and r._spreekt == "", l + " groeit")
		gelijk([Staat.gegevens["planten"]["los"]["wie"], r.borden().size()], [l, 1], "en is bewaard")
	waar(not verhaal[1], "het verhaal wacht nog")
	r.wereld.getikt.emit("stok_los")
	await _tot(func() -> bool: return _mag(r.vlak), "het vlak")
	r.wereld.getikt.emit("regenton")
	await beelden(4)
	gelijk([verhaal[0], r.vlak, r.tuinwerk().plant("los").letter], ["regenton", null, "baa"], "gaat het verhaal verder, dan is het vlak weg, en staat de vorige plant er nog")
	await _weg()

## Groeit hij, dan komt het beeld dichterbij: de hele plant is te zien, met zijn stokje en zijn bordje, op elk toestel en bij elk stokje.
func test_van_dichtbij_is_de_hele_plant_te_zien() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(360, 779), Vector2i(600, 800)]:
		var r := await _tuin(maat)
		r.zet_planten({"standaard": true})
		for nr: String in ["1", "2", "3", "4"]:
			var p: LetterPlant = r.tuinwerk().plant(nr)
			r.tuinwerk()._kom_dichtbij(p.vlak().get_center())
			await beelden(3)
			var g: Dictionary = r.kade["planten"][nr]["bordje"]
			var heel := p.vlak().merge(Rect2(g["midden"][0] - g["breed"] * 0.5, g["midden"][1] - g["hoog"] * 0.5, g["breed"], g["hoog"]))
			var hier := Rect2(r.wereld.op_scherm(heel.position), Vector2.ZERO).expand(r.wereld.op_scherm(heel.end))
			waar(Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y).grow(1.0).encloses(hier), "%s, stokje %s: %s boven de balk (%.0f)" % [maat, nr, hier, r.paneel.position.y])
			waar(r.wereld.op_scherm(Vector2(0, -r.wereld._meer)).y < 1.0, "%s, stokje %s: en boven is er nergens niets" % [maat, nr])
			r.zoom("")
			await beelden(3)
		await _weg()
