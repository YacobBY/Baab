# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## De letterplanten zelf (ui/letterplant.gd), en hoe ze in de tuin staan: past elke letter van elk kind op zijn stokje, en slapen en wakker worden ze zoals de letters op een bord?

const ACHT := ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"]

## Vijfentwintig kinderhanden per letter, op elk stokje dat er is. Hij hangt links naast zijn stokje, raakt zijn buur en de aarde niet, en het aantal bloemen klopt altijd.
func test_elke_letter_past_op_elk_stokje() -> void:
	var r := await _tuin()
	for l: String in ACHT:
		var t := l + "_los"
		var boven := not Schrijver.puntjes(t).is_empty() and Schrijver.is_boven(Schrijver.puntjes(t)[0], Schrijver.romp(t))
		for zaad in 25:
			var hand := KinderHand.new(zaad)
			var lijnen: Array = LetterPlant.gewoon(l) if zaad == 0 else hand.teken(t)
			var p := LetterPlant.van(l, lijnen, r.kade["planten"]["1"])
			var voet := Vector2(r.kade["planten"]["1"]["voet"][0], r.kade["planten"]["1"]["voet"][1])
			var mag := Rect2(voet - Vector2(37, 45), Vector2(41, 45))
			if not mag.encloses(p.vlak()): fout("%s, kind %d: %s steekt uit %s" % [l, zaad, p.vlak(), mag])
			gelijk(p._bloem.size(), Schrijver.puntjes(t).size(), "%s, kind %d: bloemen" % [l, zaad])
			var stam := PackedVector2Array(p._stam.map(func(q: Vector2i) -> Vector2: return Vector2(q)))
			for b: Vector2 in p._bloem:
				if Schrijver.is_boven(b, [stam]) != boven: fout("%s, kind %d: een bloem staat aan de verkeerde kant" % [l, zaad])
				if b.distance_to(TekenLicht.dichtst(b, stam)) < 4.5: fout("%s, kind %d: een bloem zit tegen de stengel" % [l, zaad])
			if p._bloem.size() == 2 and p._bloem[0].distance_to(p._bloem[1]) < 8.0: fout("%s, kind %d: twee bloemen lijken er een" % [l, zaad])
			if p._bloem.is_empty(): waar(p._blad.size() > 1, "%s, kind %d: blaadjes" % [l, zaad])
			p.free()
	await _weg()

## Wat het kind schreef komt precies zo terug, ook na het bewaren.
func test_bewaard_en_weer_terug() -> void:
	var r := await _tuin()
	await _kind(r, r.groei.bind("2", "baa", "hoofd", {}))
	var was: Array = r.tuinwerk().plant("2")._stam.duplicate()
	Staat.gegevens = JSON.parse_string(JSON.stringify(Staat.gegevens))
	r.zet_planten()
	await beelden(2)
	var nu: Array = r.tuinwerk().plant("2")._stam
	gelijk([nu.size() > was.size() - 3, nu[0], nu[-1]], [true, was[0], was[-1]], "dezelfde stengel")
	gelijk(r.borden().size(), 1, "en de oude is weg")
	await _weg()

## Hoofdstukje 7 overgeslagen: dan staan de vier er toch. Wat het kind wel zelf schreef blijft van hem. En rommel in het bestand doet niets.
func test_wat_er_al_staat() -> void:
	var r := await _tuin()
	r.zet_planten()
	gelijk(r.borden(), [], "er is nog niets gezaaid")
	Staat.gegevens["planten"] = {"1": {"wie": "raa", "lijnen": LetterPlant.gewoon("raa").map(EigenBord._schrijf)}, "3": {"wie": "zoiets", "lijnen": []}, "4": 7, "los": {"wie": "alif", "lijnen": LetterPlant.gewoon("alif").map(EigenBord._schrijf)}}
	r.zet_planten({"standaard": true})
	gelijk(["1", "2", "3", "4", "los"].map(func(nr: String) -> String: return r.tuinwerk().plant(nr).letter), ["raa", "baa", "taa", "waaw", "alif"], "vier, en die ene erbij")
	await _weg()

## Ze slapen, en het kind roept ze een voor een wakker, net als letters op een bord. Dat onthoudt het spel. Die ene op het losse stokje wordt wakker met r.wakker.
func test_slapen_en_wakker_worden() -> void:
	var r := await _tuin(Vector2i(360, 640), 8)
	Staat.gegevens["planten"] = {"los": {"wie": "alif", "lijnen": LetterPlant.gewoon("alif").map(EigenBord._schrijf)}}
	var slaapt := func() -> Array: return ["1", "2", "3", "4", "los"].filter(func(nr: String) -> bool: return r.tuinwerk().plant(nr).slaapt)
	r.zet_planten({"slaapt": true, "standaard": true})
	gelijk(slaapt.call(), ["1", "2", "3", "4", "los"], "iedereen slaapt")
	await _kind(r, r.wek.bind(["noen", "baa"]))
	gelijk(slaapt.call(), ["3", "4", "los"], "Noen en Baa zijn wakker")
	r.zet_planten({"slaapt": true, "standaard": true})
	await beelden(2)
	gelijk(slaapt.call(), ["3", "4", "los"], "en dat zijn ze nog als het kind terugkomt")
	await _kind(r, r.wek.bind(["waaw", "taa"]))
	r.wakker("plant_los")
	gelijk(slaapt.call(), [], "en dan iedereen")
	r.brom()
	await _weg()

## Wakker geroepen in een vorig hoofdstukje telt niet: in dit hoofdstukje slapen ze weer.
func test_wakker_uit_een_vorig_hoofdstukje_telt_niet() -> void:
	var r := await _tuin(Vector2i(360, 640), 8)
	Staat.gegevens["wakker"] = {"tuin": {"taa": 7}}
	r.zet_planten({"slaapt": true, "standaard": true})
	waar(r.tuinwerk().plant("3").slaapt, "Taa slaapt")
	await _weg()

## Een tik op een plant die wakker is: hij zegt zijn naam en zijn klank, elke keer. Slaapt hij, dan zegt hij niets.
func test_een_tik_op_een_plant() -> void:
	var r := await _tuin()
	r.zet_planten({"standaard": true})
	for keer in 2:
		_gezegd.clear()
		r.wereld.getikt.emit("stok_2")
		await _tot(func() -> bool: return "klank_baa" in _gezegd and r._spreekt == "", "Baa zegt wie hij is, keer %d" % (keer + 1))
		gelijk(_gezegd, ["naam_baa", "klank_baa"], "zijn naam en zijn klank")
	r.tuinwerk().plant("2")._zet([0], "dof", 0.0)
	_gezegd.clear()
	r.wereld.getikt.emit("stok_2")
	await beelden(10)
	gelijk(_gezegd, [], "wie slaapt zegt niets")
	await _weg()

## Terwijl het kind mag roepen helpt een tik op de plant die aan de beurt is, net als een tik op Stip: de letter zegt zacht zijn naam. Een andere plant wiebelt alleen.
func test_een_tik_op_een_plant_helpt_bij_het_roepen() -> void:
	var echt: Script = Oor.get_script()
	Oor.set_script(load("res://tests/kind_oor.gd"))
	Oor.antwoorden = ["wacht", "wacht", "goed"]
	Oor.daarna = "goed"
	Oor.mag = true
	var r := await _tuin(Vector2i(360, 640), 8)
	r.zet_planten({"slaapt": true, "standaard": true})
	var uit := _start(r.wek.bind(["noen"]))
	await _tot(func() -> bool: return Oor.nu == "luistert", "het oor luistert")
	_gezegd.clear()
	r.wereld.getikt.emit("stok_2")
	await beelden(8)
	gelijk([_gezegd, Oor.nu], [[], "luistert"], "Baa is niet aan de beurt")
	r.wereld.getikt.emit("stok_1")
	await _tot(func() -> bool: return "naam_noen" in _gezegd, "Noen zegt zacht zijn naam")
	Oor.antwoorden = ["goed"]
	Oor.stop()
	await _tot(func() -> bool: return uit[1], "en dan roept het kind hem")
	waar(not r.tuinwerk().plant("1").slaapt, "wakker")
	gelijk(r.wereld.getikt.get_connections().filter(func(c: Dictionary) -> bool: return c["callable"].get_method() == "_op_plant").size(), 0, "en daarna luistert er niemand meer mee")
	await _weg()
	Oor.set_script(echt)

## Wie voor een plant staat, staat ervoor: de plant hangt niet boven alles, zoals de letters op een muur.
func test_een_dier_staat_voor_de_plant() -> void:
	var r := await _tuin()
	r.zet_planten({"standaard": true})
	r.zet("tuinman", "tuinman_strook")
	await beelden(2)
	waar(r.tuinwerk().plant("1").z_index < r.wereld.dier("tuinman").z_index, "de tuinman valt ervoor")
	waar(r.tuinwerk().plant("1").z_index > r.wereld.ding("stok_1")["s"].z_index, "en hij hangt voor zijn stokje")
	await _weg()
