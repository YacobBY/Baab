# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## De schelpen van verhaal 6 (kern/regie/schelpen.gd, ui/schelpvlak.gd): de les gaat altijd verder, welke paren er wanneer zijn, en niets is fout. In echte tijd: test_schelpen_echt.gd.

func _bij_zee(maat := Vector2i(360, 640), nr := 27) -> Regie:
	var h := await hoofd(maat)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = nr
	Staat.begin_van(nr)
	await r.begin("zee", {"staplek": "speler"})
	_gezegd.clear()
	return r

func _spel(r: Regie) -> Schelpen: return r._zee_("schelpen")

## Welke paren er zijn hangt af van wat het kind kent, en het nieuwste paar komt eerst. Mist er een opname, dan doet dat paar niet mee.
func test_welke_paren() -> void:
	for q: Array in [[26, [["haa", "haa"]]], [27, [["haa", "haa_dik"], ["haa_dik", "chaa"]]], [28, [["haa", "haa_dik"], ["haa_dik", "chaa"], ["kaaf", "qaaf"]]]]:
		Staat.begin_opnieuw()
		Staat.begin_van(q[0])
		var al: Array = Schelpen.paren()
		if q[0] == 26: gelijk(al, [], "voor de diepe Haa zijn er nog geen twee die op elkaar lijken")
		else: gelijk(al, q[1], "hoofdstukje %d" % q[0])
	Staat.begin_van(30)
	waar(["raa", "ghajn"] in Schelpen.paren(), "in de nacht ook Raa en Ghajn")
	gelijk(["ajn", "hamza"] in Schelpen.paren(), ResourceLoader.exists("res://stem/ar/klank_hamza.ogg"), "Ajn en het hikje als dat er is")
	for p: Array in Schelpen.PAREN: for l: String in p:
		waar(SchelpVlak.LUCHT.has(l), l + ": je ziet ook hoe de lucht eruit komt")
		waar(Schrijver.bron().has(l + "_los"), l + ": staat in de parel")
	for p: Array in Schelpen.PAREN: waar(SchelpVlak.LUCHT[p[0]] != SchelpVlak.LUCHT[p[1]], "%s: het ziet er anders uit" % [p])
	for g: String in SchelpVlak.GRAPJES: waar(Geluid.bestaat(SchelpVlak.GRAPJES[g]), g + " klinkt")

## Een kind dat niets doet: de golf legt er twee tegen elkaar, er komt een parel, en het verhaal gaat verder. Op elke maat past alles.
func test_de_les_gaat_vanzelf() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		var r := await _bij_zee(maat)
		var af := _start(r.schelpen.bind({"pot": "glas", "blijft": true}))
		await _tot(func() -> bool: return _spel(r).hangt(), "de schelpen")
		var v := _spel(r).vlak
		gelijk(v.schelpen.map(func(s: Dictionary) -> String: return s["wat"]), ["haa", "haa_dik", "haa", "haa_dik"], "twee keer twee")
		for i in 4:
			waar(v.get_global_rect().encloses(v.vlak_van(i)), "%s: schelp %d ligt op het zand" % [maat, i])
			waar(v.vlak_van(i).size.x >= 48.0 and v.vlak_van(i).size.y >= 48.0, "groot genoeg voor een vinger")
			for k in range(i + 1, 4): waar(v.schelpen[i]["p"].distance_to(v.schelpen[k]["p"]) > SchelpVlak.RAAK + 8.0, "%d en %d liggen los" % [i, k])
		waar(Rect2(Vector2.ZERO, r.wereld.size).encloses(v.get_global_rect()), "helemaal in beeld")
		gelijk(r.wereld.dier("maatje").visible, false, "Stip zit nu hier")
		await _tot(func() -> bool: return af[1], "klaar")
		gelijk([af[0], v.in_de_pot.size(), r._wacht["soort"]], [true, 1, ""], "met een parel")
		waar("klank_" + str(v.in_de_pot[0]) in _gezegd, "en die zei zijn klank")
		r.schelpen_weg()
		gelijk([r.groot, r.wereld.dier("maatje").visible], [null, true], "weg, en Stip is er weer")
		await _weg()

## Twee keer slepen en het verhaal gaat verder, wat er ook in zat. Een goed paar gaat niet vlugger: na de eerste mag het kind nog een keer.
func test_twee_keer_slepen() -> void:
	for goed: bool in [true, false]:
		var r := await _bij_zee()
		var af := _start(r.schelpen.bind({"blijft": true}))
		await _tot(func() -> bool: return _spel(r).hangt() and r._wacht["wat"] == "schelp", "de schelpen")
		var v := _spel(r).vlak
		v.stilte = 0.0
		v._tegen(0, 2 if goed else 1)
		var begon := Time.get_ticks_msec()
		while Time.get_ticks_msec() - begon < 1500 and not af[1]:
			v.stilte = 0.0                                   # het kind is nog bezig
			await beelden()
		gelijk([af[1], v.in_de_pot.size()], [false, 1 if goed else 0], "een keer: nog niet verder")
		v.stilte = 0.0
		v._tegen(1, 3 if goed else 2)
		await _tot(func() -> bool: return af[1], "na twee keer wel")
		gelijk([af[0], v.in_de_pot.size()], [true, 2 if goed else 1], "en er ligt altijd een parel in de pot")
		await _weg()

## Een kind dat alleen maar luistert, en nooit iets versleept: na acht keer doet de golf het voor.
func test_alleen_maar_tikken() -> void:
	var r := await _bij_zee()
	Engine.time_scale = 6.0
	var af := _start(r.schelpen)
	await _tot(func() -> bool: return r._wacht["wat"] == "schelp", "de schelpen")
	var v := _spel(r).vlak
	var keer := [0]
	await _tot(func() -> bool:
		if not af[1] and is_instance_valid(v) and v.mag and v.stilte > 1.0:
			v.stilte = 0.0
			keer[0] += 1
			v.luister(keer[0] % 4)
		return af[1], "verder")
	waar(keer[0] >= Schelpen.TIKKEN and keer[0] < 14, "na een keer of acht: %d" % keer[0])
	Engine.time_scale = 1.0
	await _weg()

## Vrij: steeds twee paren en twee grapjes. Zijn de paren gevonden, dan komen er nieuwe, en een volle pot gaat leeg in zee.
func test_vrij() -> void:
	var r := await _bij_zee(Vector2i(360, 640), 30)
	Engine.time_scale = 6.0
	var af := _start(r.schelpen_vrij)
	await _tot(func() -> bool: return _spel(r).hangt(), "de schelpen")
	var v := _spel(r).vlak
	var leeg := [false]
	for ronde in 4:
		await _tot(func() -> bool: return v.schelpen.size() == 6 and not v.een_paar().is_empty(), "ronde %d" % ronde)
		var wat := v.schelpen.map(func(s: Dictionary) -> String: return s["wat"])
		gelijk([wat.slice(0, 2), wat[4] in Schelpen.GRAPJES, wat[5] in Schelpen.GRAPJES, wat[4] != wat[5]], [wat.slice(2, 4), true, true, true], "twee paren en twee grapjes: %s" % [wat])
		for k in 2:
			var q := v.een_paar()
			v._tegen(q[0], q[1])
			waar(v.in_de_pot.size() <= SchelpVlak.VOL, "nooit te vol")
		if v.in_de_pot.size() == 2 and ronde == 3: leeg[0] = true
	waar(leeg[0], "na zes parels is hij een keer geleegd")
	(v.get_node("toeter_klaar") as BaseButton).pressed.emit()
	await _tot(func() -> bool: return af[1], "het vinkje")
	Engine.time_scale = 1.0
	await _weg()

func test_weglopen() -> void:
	for f: String in ["les", "vrij"]:
		var r := await _bij_zee()
		var af := _start(r.schelpen if f == "les" else r.schelpen_vrij)
		await beelden(1)
		Hoofd.nu.stop_verhaal()
		await beelden(20)
		waar(af[1], f + ": klaar")
		ruim_op()

## Het verhaal gaat verder terwijl de schelpen open liggen, en haalt ze weg. Een tel later opent het kind de mand nog eens: dan luisteren ze een keer naar een toestel dat draait, en niet twee keer.
func test_het_verhaal_haalt_ze_weg() -> void:
	var r := await _bij_zee()
	_start(r.schelpen_vrij)
	await _tot(func() -> bool: return _spel(r).hangt(), "de schelpen")
	r._ruim_op()
	await _tot(func() -> bool: return not is_instance_valid(_spel(r).vlak), "weg")
	_start(r.schelpen_vrij)
	await _tot(func() -> bool: return _spel(r).hangt(), "en nog eens")
	gelijk(r.wereld.resized.get_connections().filter(func(q: Dictionary) -> bool: return (q["callable"] as Callable).get_object() == _spel(r)).size(), 1, "een keer")
	Hoofd.nu.stop_verhaal()
	await beelden(20)
	ruim_op()

# ------------------------------------------------------------------ de straal

func test_de_straal() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var r := await _bij_zee(maat, 30)
		r.kade.erase("straal")
		r.zet_straal()
		gelijk(r._zee_("straal").hangt(), false, "zonder straal in de plek is er niets")
		r.kade["straal"] = {"van": [120, 240], "hoog": 130, "bak": [120, 262, 20]}
		gelijk(await _kind(r, r.straal), true, "het verhaal gaat verder")
		var s: Straal = r._zee_("straal")
		waar(s.hangt() and not r.les(), "hij blijft spuiten, en de rest van de plek ook")
		waar(r.vlakken().has("ding:straal") and r.vlakken()["ding:straal"].size.x >= 44.0, "je kunt hem pakken")
		gelijk(s.beeld.top().round(), Vector2(120, 110), "recht omhoog")
		s.beeld.stuur(Vector2(60, 150))
		gelijk(s.beeld.top().round(), Vector2(60, 150), "zijn top gaat naar je vinger")
		s.beeld.stuur(Vector2(60, 300))
		waar(s.beeld.top().y < 240.0, "nooit de grond in")
		waar(s.beeld._weg(s.beeld._duur()).y > 255.0, "en hij komt weer beneden")
		s.beeld.laat_los()
		gelijk(s.beeld.top().round(), Vector2(120, 110), "los: weer recht omhoog")
		r.straal_weg()
		r.kade.erase("straal")
		waar(not s.hangt() and not r.vlakken().has("ding:straal"), "weg")
		gelijk(Geluid._lus_wil, "", "en stil")
		r.kade["straal"] = {"van": [120, 240], "hoog": 130, "bak": [120, 262, 20]}
		r.zet_straal()
		r.zet_straal()
		await beelden(3)
		gelijk(Geluid._lus_wil, "straal", "nog eens neergezet: hij ruist")
		await Hoofd.nu.ga("titel")
		await beelden(3)
		gelijk(Geluid._lus_wil, "", "het kind loopt weg: ergens anders ruist er niets")
		await _weg()
