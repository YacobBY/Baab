# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De spelletjes op het beginscherm (spelletjes/, schermen/spel, schermen/spelletjes): wanneer ze open gaan, dat elk te spelen is en uit komt, dat het beste onthouden wordt, en dat het verhaal er niets
## van merkt: waar het kind is, wat er in de tas zit en wie er thuis is blijft zoals het was.

func _ver(tot: int) -> void:
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.gegevens["klaar"] = range(1, tot + 1)
	Staat.gegevens["hoofdstuk"] = mini(tot + 1, 35)
	Staat.gegevens["thuis"] = Staat.BEGIN[mini(tot + 1, 35)]["thuis"].duplicate()
	Staat.gegevens["tas"] = Staat.BEGIN[mini(tot + 1, 35)]["tas"].duplicate()
## Een nagedaan oor: de microfoon mag, en `_hoort("goed")` is wat het oor in deze beurt hoorde.
var _was_oor := []
func _oor(mag := true) -> void:
	_was_oor = [Oor.stuur, Oor.met_pagina, Oor._mag, Oor._geen, Oor._antwoord, Oor._model]
	Oor._model = "klaar"
	Oor.stuur = func(_s: String, _g := {}) -> void: pass
	Oor.met_pagina = func() -> bool: return true
	Oor._mag = mag
	Oor._geen = false
func _oor_weg() -> void:
	Oor.stop()
	Oor.stuur = _was_oor[0]
	Oor.met_pagina = _was_oor[1]
	Oor._mag = _was_oor[2]
	Oor._geen = _was_oor[3]
	Oor._antwoord = _was_oor[4]
	Oor._model = _was_oor[5]
func _hoort(hoe: String, wie := "") -> bool:
	if Oor._nr == 0: return false
	Oor._op_bericht("oor.uitslag", {"nr": Oor._nr, "hoe": hoe, "wie": wie})
	return true
func _open() -> Array: return Spelletje.lijst().filter(Spelletje.open)
func _klaar() -> void: Staat.gegevens = Staat.LEEG.duplicate(true)

func test_wanneer_gaat_wat_open() -> void:
	_ver(0)
	gelijk(_open(), [], "wie nog niets kent heeft geen spelletjes")
	_ver(1)
	gelijk(_open(), [], "met twee letters ook niet")
	_ver(2)
	gelijk(_open(), ["lampjes", "roepen"], "na hoofdstukje 2 zijn er twee")
	_ver(5)
	gelijk(_open(), ["lampjes", "memory", "vissen", "roepen", "boot", "borden", "post"], "na verhaal 1 zeven: daar las het kind zijn eerste woorden")
	_ver(6)
	waar("lichtjes" in _open(), "met Taa erbij ook de lichtjes")
	_ver(8)
	waar(not "deurtjes" in _open(), "de deurtjes hebben drie klinkers nodig")
	_ver(9)
	waar("deurtjes" in _open(), "en die kent het kind na hoofdstukje 9")
	_ver(23)
	waar(not "bakkerij" in _open(), "het bakspel leert het kind in hoofdstukje 24: eerder is het er niet")
	_ver(24)
	gelijk(_open().size(), Spelletje.lijst().size() - 1, "en daarna zijn ze er allemaal, op de race na")
	for n: String in ["vissen", "memory"]: Staat.gegevens["geteld"]["spel_" + n] = 1.0
	waar(not "race" in _open(), "twee spelletjes gespeeld is te weinig voor een race")
	Staat.gegevens["geteld"]["spel_boot"] = 1.0
	gelijk(_open().size(), Spelletje.lijst().size(), "met drie wel")
	Staat.gegevens["thuis"] = ["baa", "alif"]                  # het kind doet hoofdstukje 2 over
	for n: String in ["vissen", "memory", "boot"]: Staat.gegevens["geteld"]["spel_" + n] = 1.0
	gelijk(_open().size(), Spelletje.lijst().size(), "wie een oud hoofdstukje overdoet houdt zijn spelletjes")
	_ver(1)
	Staat.stel_in("spelletjes_open", true)
	gelijk(_open().size(), Spelletje.lijst().size() - 1, "een groot mens kan ze allemaal open zetten")
	waar(Spelletje.ken().size() >= 6, "en dan zijn er genoeg letters")
	_klaar()

func test_welk_pakket() -> void:
	_ver(2)
	gelijk(Spelletje.nodig("lampjes"), 2, "de letters van hoofdstukje 1 en 2")
	_ver(24)
	gelijk(Spelletje.nodig("bakkerij"), 24, "de bakkerij hoort bij verhaal 5")
	gelijk(Spelletje.nodig("vissen"), 24, "en de namen van de letters tot daar")
	_ver(35)
	gelijk(Spelletje.nodig("vissen"), 35, "alles")
	_klaar()

func test_elke_opgave_van_de_lichtjes_klopt() -> void:
	_ver(35)
	var alle: Array = load("res://spelletjes/lichtjes.gd").opgaven()
	waar(alle.size() >= 18, "er zijn er %d" % alle.size())
	for t: String in alle:
		var romp := Schrijver.romp(t)
		var boven := Array(Schrijver.puntjes(t)).filter(func(p: Vector2) -> bool: return Schrijver.staat_boven(t, p, romp)).size()
		var onder := Schrijver.puntjes(t).size() - boven
		waar(boven == 0 or onder == 0, "%s heeft zijn lichtjes aan een kant" % t)
		gelijk(Schrijver.letter_van(t, boven, onder), Schrijver.letter(t), "%s is met zijn eigen lichtjes zichzelf" % t)
	_klaar()

func test_het_broodje_en_het_kiesscherm() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(600, 800)]:
		var h: Hoofd = await hoofd(maat)
		_ver(1)
		await h.ga("titel")
		await beelden(4)
		waar(h.scherm.get_node_or_null("spelletjes") == null, "na hoofdstukje 1 is er nog geen broodje")
		_ver(24)
		await h.ga("titel")
		await beelden(4)
		var b := h.scherm.get_node_or_null("spelletjes") as Button
		waar(b != null, "nu wel")
		if b != null:
			waar(b.size.x >= 48 and b.size.y >= 48, "groot genoeg voor een vinger")
			for n: String in ["profiel", "raam21", "deur"]: waar(not b.get_rect().intersects((h.scherm.get_node(n) as Control).get_rect()), "%s: het broodje ligt niet over %s" % [maat, n])
			b.pressed.emit()
			await beelden(8)
		gelijk(h.naam, "spelletjes", "een tik, en het kiesscherm staat er")
		past(h, "het kiesscherm op %s" % maat)
		var kaarten := h.scherm.get_children().filter(func(k: Node) -> bool: return k.name.begins_with("spel_"))
		gelijk(kaarten.size(), Spelletje.lijst().size() + 1, "voor elk spelletje een kaart, en een voor Mijn letters")
		for i in kaarten.size():
			waar(Rect2(Vector2.ZERO, h.scherm.size).encloses(kaarten[i].get_rect()), "%s: kaart %d staat in beeld" % [maat, i])
			for j in i: waar(not kaarten[i].get_rect().intersects(kaarten[j].get_rect()), "kaart %d en %d liggen niet over elkaar" % [i, j])
		h.scherm.terug()
		await beelden(6)
		gelijk(h.naam, "titel", "en terug naar de deur")
		await ruim_op()
	_klaar()

## De eerste keer na het spelen zegt Stip dat er een broodje ligt, en daarna nooit meer. Tikt het kind er meteen op, dan gaat dat gewoon.
func test_stip_wijst_het_broodje() -> void:
	var h: Hoofd = await hoofd()
	_ver(2)
	Staat.nu = 0
	await beelden(4)
	Hoofd.rust = false
	await h.ga("titel")
	for i in 90: await beelden()
	waar(not Staat.heeft("zag_broodje"), "wie de bladzijde net opent hoort niets: er mag nog geen geluid zijn")
	Staat.nu = 2
	await h.ga("titel")
	for i in 200: if not Staat.heeft("zag_broodje"): await beelden()
	waar(Staat.heeft("zag_broodje"), "na het spelen wel")
	gelijk(h.scherm._ballon.visible, true, "Stip zegt het")
	(h.scherm.get_node("spelletjes") as Button).pressed.emit()
	for i in 30: await beelden()
	gelijk(h.naam, "spelletjes", "en terwijl ze praat mag het kind er al op tikken")
	await h.ga("titel")
	for i in 90: await beelden()
	gelijk(h.scherm._ballon.visible, false, "de volgende keer zegt ze het niet meer")
	Hoofd.rust = true
	Staat.nu = 0
	await ruim_op()
	_klaar()

func test_dicht_is_dicht() -> void:
	var h: Hoofd = await hoofd()
	_ver(2)
	await beelden(4)
	await h.ga("spelletjes")
	waar(h.scherm.get_node_or_null("spel_bakkerij") == null, "wat nog ver weg is staat er niet")
	gelijk(h.scherm._kaarten.filter(func(k: Button) -> bool: return not k.is_open()).size(), 3, "drie met een slotje: wat er straks bij komt")
	(h.scherm.get_node("spel_memory") as Button).pressed.emit()
	await beelden(6)
	gelijk(h.naam, "spelletjes", "een spelletje dat dicht is begint niet")
	(h.scherm.get_node("spel_lampjes") as Button).pressed.emit()
	await beelden(8)
	gelijk(h.naam, "spel", "en een dat open is wel")
	await ruim_op()
	_klaar()

func _start(h: Hoofd, spel: String, s := 60.0) -> Scherm:
	if spel == "race": for n: String in ["vissen", "memory", "boot", "post"]: Staat.gegevens["geteld"]["spel_" + n] = 1.0
	await h.ga("spel", {"spel": spel, "s": s})
	var sch := h.scherm
	for i in 600:
		if sch.fase == "speelt": break
		sch._tik_door = true
		await beelden()
	gelijk(sch.fase, "speelt", "%s: na de uitleg en het aftellen begint het" % spel)
	return sch

## Een kind dat het goed doet: een zet.
func _zet(sch: Scherm) -> void:
	var g: Spelletje = sch.spel
	if sch.fase == "wissel": return
	match sch.speelt_nu:
		"vissen": if g.vlakken().has("vis:" + g.doel): g.tik(g.vlakken()["vis:" + g.doel].get_center())
		"memory": for i in g._kaarten.size(): if not g._kaarten[i]["gevonden"]:
			for j in range(i + 1, g._kaarten.size()): if g._kaarten[j]["wie"] == g._kaarten[i]["wie"]:
				g._keer_terug()
				g.tik(g._vak(i).get_center())
				g.tik(g._vak(j).get_center())
			break
		"lichtjes": if not g._bezig and g._lichtjes.is_empty():
			for i in g.stand()["moet"]: g.tik(g.vlakken()["boven" if g.stand()["boven"] else "onder"].get_center())
		"boot": if g.stap == "leg": for i in g._kisten.size(): if g._kisten[i]["stand"] == "ligt" and g._kisten[i]["wie"] == g.stand()["doel"]:
			g.tik(g._kist_vak(i).get_center())
			break
		"roepen": _hoort("goed", g.opname(g.doel))
		"borden": if not g._af_al: g._af({"letter": g.stand()["doel"], "hulp": "pijlen", "lijnen": []})
		"post": if g._vlucht < 0.0: g.tik(g._huis(g._goed).get_center())
		"deurtjes": if g._over <= 0.0: g.tik(g._vak(g.doel).get_center())
		"een_of_de", "zon_maan", "groot_klein", "waar_is_rana", "lees_waar", "spring_rana", "hij_of_zij", "wat_deed", "doe_bord", "familie", "wie_wat_waar", "welk_woord", "wie_deed", "zin_plaatje", "plaatje_zin": if g._over <= 0.0 and g.doel >= 0: g.tik(g._vak(g.doel).get_center())
		"lampjes": g._af({"letter": g.doel, "hulp": "pijlen", "lijnen": []})
		"bakkerij":
			if not g._nu.is_empty() and is_instance_valid(g.deeg): g._af({"letter": g._nu["wat"], "hulp": "pijlen", "lijnen": Schrijver.romp(g._nu["wat"] + "_los")})
			if g.vlak.klaar_vak() >= 0: g.vlak.tik(g.vlak.deur_vlak(g.vlak.klaar_vak()).get_center() * PixelVak.PX)

func test_elk_spelletje_is_te_spelen() -> void:
	_oor()
	for spel: String in Spelletje.lijst():
		var h: Hoofd = await hoofd()
		_ver(24)
		Staat.gegevens["gebleven"] = {"hoofdstuk": 25, "tot": "kade", "tas": ["kwast"], "thuis": ["baa"]}
		var voor := [Staat.gegevens["hoofdstuk"], Staat.gegevens["klaar"].duplicate(), Staat.gegevens["tas"].duplicate(), Staat.gegevens["thuis"].duplicate(), Staat.gegevens["gebleven"].duplicate(true)]
		await beelden(4)
		var sch: Scherm = await _start(h, spel)
		for i in 900:
			_zet(sch)
			await beelden(2)
			if sch.aantal >= 3: break
		waar(sch.aantal >= 3, "%s: er zijn er drie bij (%d)" % [spel, sch.aantal])
		sch.over = 0.01
		for i in 400:
			if sch.fase == "klaar" and sch.get_node_or_null("terug") != null and sch._nog.visible: break
			await beelden()
		gelijk(sch.fase, "klaar", "%s: de tijd is om" % spel)
		gelijk(Spelletje.beste(spel), sch.aantal, "%s: dat is nu het beste" % spel)
		gelijk([Staat.gegevens["hoofdstuk"], Staat.gegevens["klaar"], Staat.gegevens["tas"], Staat.gegevens["thuis"], Staat.gegevens["gebleven"]], voor, "%s: het verhaal merkt er niets van" % spel)
		sch._nog.pressed.emit()
		await beelden(8)
		gelijk([h.naam, h.scherm.naam, h.scherm.aantal], ["spel", spel, 0], "%s: nog een keer" % spel)
		h.terug()
		await beelden(8)
		gelijk(h.naam, "spelletjes", "%s: terug naar het kiesscherm" % spel)
		await ruim_op()
	_oor_weg()
	_klaar()

## De spelletjes van de tweede deur (docs/REEKS.md): elk is te spelen, telt, en laat het verhaal met rust. Een andere kaart dan de goede schudt alleen.
func test_de_spelletjes_van_de_tweede_deur() -> void:
	_oor()
	for spel: String in ["een_of_de", "zon_maan", "groot_klein"]:
		var h: Hoofd = await hoofd()
		_ver(35)
		Staat.gegevens["klaar"] = range(1, 41)
		Staat.deur = 2
		waar(spel in Spelletje.lijst() and Spelletje.open(spel), spel + ": staat open voor wie verhaal 8 uit heeft")
		var voor := [Staat.gegevens["hoofdstuk"], Staat.gegevens["klaar"].duplicate()]
		await beelden(4)
		var sch: Scherm = await _start(h, spel)
		var g: Kiesspel = sch.spel
		waar(g.doel >= 0 and g._kaarten.size() >= 2, "%s: er ligt een opgave (%d kaarten)" % [spel, g._kaarten.size()])
		var mis := (g.doel + 1) % g._kaarten.size()
		g.tik(g._vak(mis).get_center())
		await beelden(3)
		gelijk([sch.aantal, g._kaarten[mis]["schud"] > 0.0], [0, true], spel + ": een andere kaart schudt, en er komt niets bij")
		for i in 900:
			_zet(sch)
			await beelden(2)
			if sch.aantal >= 3: break
		waar(sch.aantal >= 3, "%s: er zijn er drie bij (%d)" % [spel, sch.aantal])
		gelijk([Staat.gegevens["hoofdstuk"], Staat.gegevens["klaar"]], voor, "%s: het verhaal merkt er niets van" % spel)
		h.terug()
		await beelden(8)
		await ruim_op()
	Staat.deur = 1
	_oor_weg()
	_klaar()

## De spelletjes van de derde deur: elk is te spelen, telt, en laat het verhaal met rust. Wat het kind nog niet las komt er niet in.
func test_de_spelletjes_van_de_derde_deur() -> void:
	_oor()
	for spel: String in ["waar_is_rana", "lees_waar", "spring_rana"]:
		var h: Hoofd = await hoofd()
		_ver(35)
		Staat.gegevens["klaar"] = range(1, 56)
		Staat.deur = 3
		waar(spel in Spelletje.lijst() and Spelletje.open(spel), spel + ": staat open voor wie verhaal 11 uit heeft")
		var voor := [Staat.gegevens["hoofdstuk"], Staat.gegevens["klaar"].duplicate()]
		await beelden(4)
		var sch: Scherm = await _start(h, spel)
		var g: Kiesspel = sch.spel
		waar(g.doel >= 0 and g._kaarten.size() >= 2, "%s: er ligt een opgave (%d kaarten)" % [spel, g._kaarten.size()])
		for i in g._kaarten.size(): for j in i: waar(not g._vak(i).intersects(g._vak(j).grow(-6.0)), "%s: kaart %d en %d liggen niet op elkaar" % [spel, i, j])
		for i in g._kaarten.size(): waar(Rect2(Vector2.ZERO, g.size).encloses(g._vak(i)), "%s: kaart %d past in beeld" % [spel, i])
		var mis := (g.doel + 1) % g._kaarten.size()
		g.tik(g._vak(mis).get_center())
		await beelden(3)
		gelijk([sch.aantal, g._kaarten[mis]["schud"] > 0.0], [0, true], spel + ": een andere kaart schudt, en er komt niets bij")
		for i in 900:
			_zet(sch)
			await beelden(2)
			if sch.aantal >= 4: break
		waar(sch.aantal >= 4, "%s: er zijn er vier bij (%d)" % [spel, sch.aantal])
		gelijk([Staat.gegevens["hoofdstuk"], Staat.gegevens["klaar"]], voor, "%s: het verhaal merkt er niets van" % spel)
		h.terug()
		await beelden(8)
		await ruim_op()
	Staat.deur = 1
	_oor_weg()
	_klaar()

## De spelletjes van de vierde deur: elk is te spelen, telt, en laat het verhaal met rust.
func test_de_spelletjes_van_de_vierde_deur() -> void:
	_oor()
	for spel: String in ["hij_of_zij", "wat_deed", "doe_bord"]:
		var h: Hoofd = await hoofd()
		_ver(35)
		Staat.gegevens["klaar"] = range(1, 71)
		Staat.deur = 4
		waar(spel in Spelletje.lijst() and Spelletje.open(spel), spel + ": staat open voor wie verhaal 14 uit heeft")
		var voor := [Staat.gegevens["hoofdstuk"], Staat.gegevens["klaar"].duplicate()]
		await beelden(4)
		var sch: Scherm = await _start(h, spel)
		var g: Kiesspel = sch.spel
		waar(g.doel >= 0 and g._kaarten.size() >= 2, "%s: er ligt een opgave (%d kaarten)" % [spel, g._kaarten.size()])
		for i in g._kaarten.size(): for j in i: waar(not g._vak(i).intersects(g._vak(j).grow(-6.0)), "%s: kaart %d en %d liggen niet op elkaar" % [spel, i, j])
		for i in g._kaarten.size(): waar(Rect2(Vector2.ZERO, g.size).encloses(g._vak(i)), "%s: kaart %d past in beeld" % [spel, i])
		var mis := (g.doel + 1) % g._kaarten.size()
		g.tik(g._vak(mis).get_center())
		await beelden(3)
		gelijk([sch.aantal, g._kaarten[mis]["schud"] > 0.0], [0, true], spel + ": een andere kaart schudt, en er komt niets bij")
		for i in 900:
			_zet(sch)
			await beelden(2)
			if sch.aantal >= 4: break
		waar(sch.aantal >= 4, "%s: er zijn er vier bij (%d)" % [spel, sch.aantal])
		gelijk([Staat.gegevens["hoofdstuk"], Staat.gegevens["klaar"]], voor, "%s: het verhaal merkt er niets van" % spel)
		h.terug()
		await beelden(8)
		await ruim_op()
	Staat.deur = 1
	_oor_weg()
	_klaar()

## Welke doe-woorden er in een spelletje van de vierde deur komen: alleen wat een opname heeft, en wat het kind al las. Elk heeft een plaatje.
func test_de_doe_woorden_van_de_vierde_deur() -> void:
	_ver(35)
	Staat.gegevens["klaar"] = range(1, 69)
	var er := DoeSpel.woorden()
	waar(er.size() >= 4, "na hoofdstukje 68 zijn er genoeg doe-woorden (%d)" % er.size())
	for b: Dictionary in er: waar(b["doet"] in ["opent", "in", "uit"], "%s: dat las het kind al" % b["woord"])
	Staat.gegevens["klaar"] = range(1, 71)
	er = DoeSpel.woorden()
	gelijk(er.size(), 10, "na verhaal 14: vijf doe-woorden, elk met hij en met zij")
	for b: Dictionary in er:
		waar(DoeSpel.DINGEN.has(b["doet"]) and DoeSpel.DINGEN[b["doet"]].all(func(d: String) -> bool: return b["doet"] in DoeBeeld.KAN[d]), "%s: het plaatje weet wat er dan gebeurt" % b["woord"])
		gelijk(Doe.van(b["woord"])[0], b["wie"], "%s: het verhaal en het spelletje zijn het eens over wie het deed" % b["woord"])
		var naast := DoeSpel.anders(er, b, 3)
		gelijk(naast.size(), 3, "%s: drie andere ernaast" % b["woord"])
		waar(naast[0]["doet"] == b["doet"] and naast[0]["wie"] != b["wie"], "%s: hetzelfde doe-woord met de andere staart ligt ernaast" % b["woord"])
	_ver(1)

## De spelletjes van de vijfde deur: elk is te spelen, telt, en laat het verhaal met rust.
func test_de_spelletjes_van_de_vijfde_deur() -> void:
	_oor()
	for spel: String in ["familie", "wie_wat_waar", "welk_woord"]:
		var h: Hoofd = await hoofd()
		_ver(35)
		Staat.gegevens["klaar"] = range(1, 86)
		Staat.deur = 5
		waar(spel in Spelletje.lijst() and Spelletje.open(spel), spel + ": staat open voor wie verhaal 17 uit heeft")
		var voor := [Staat.gegevens["hoofdstuk"], Staat.gegevens["klaar"].duplicate()]
		await beelden(4)
		var sch: Scherm = await _start(h, spel)
		var g: Kiesspel = sch.spel
		waar(g.doel >= 0 and g._kaarten.size() >= 3, "%s: er ligt een opgave (%d kaarten)" % [spel, g._kaarten.size()])
		for i in g._kaarten.size(): for j in i: waar(not g._vak(i).intersects(g._vak(j).grow(-6.0)), "%s: kaart %d en %d liggen niet op elkaar" % [spel, i, j])
		for i in g._kaarten.size(): waar(Rect2(Vector2.ZERO, g.size).encloses(g._vak(i)), "%s: kaart %d past in beeld" % [spel, i])
		var mis := (g.doel + 1) % g._kaarten.size()
		g.tik(g._vak(mis).get_center())
		await beelden(3)
		gelijk([sch.aantal, g._kaarten[mis]["schud"] > 0.0], [0, true], spel + ": een andere kaart schudt, en er komt niets bij")
		for i in 900:
			_zet(sch)
			await beelden(2)
			if sch.aantal >= 4: break
		waar(sch.aantal >= 4, "%s: er zijn er vier bij (%d)" % [spel, sch.aantal])
		gelijk([Staat.gegevens["hoofdstuk"], Staat.gegevens["klaar"]], voor, "%s: het verhaal merkt er niets van" % spel)
		h.terug()
		await beelden(8)
		await ruim_op()
	Staat.deur = 1
	_oor_weg()
	_klaar()

## De families van de vijfde deur: elk woord staat in de woordenlijst, de drie letters staan waar de vorm zegt, en het zijn in elk woord van een familie dezelfde drie.
func test_de_families_van_de_vijfde_deur() -> void:
	var vast := {"wie": {1: "alif"}, "wat": {0: "miem", 3: "waaw"}, "waar": {0: "miem"}}
	for f: String in Wortel.FAMILIES:
		var drie := Wortel.drie(f)
		gelijk(drie.size(), 3, f + ": het doe-woord heeft drie letters")
		var fam: Dictionary = Wortel.FAMILIES[f]
		for vorm: String in fam: for id: String in ([] if vorm == "drie" else fam[vorm] if vorm == "ook" else [fam[vorm]]):
			waar(Woorden.bron()["woorden"].has(id), "%s: %s staat in de woordenlijst" % [f, id])
			if not Woorden.bron()["woorden"].has(id): continue
			var ls: Array = Woorden.woord(id)["letters"].map(func(l: Dictionary) -> String: return str(l["wie"]))
			var plek := Wortel.letters(id)
			gelijk(plek.map(func(i: int) -> String: return ls[i] if i < ls.size() else "?"), drie, "%s: in %s staan de drie letters van de familie" % [f, id])
			gelijk(Wortel.van(id), [f, vorm], "%s: %s weet bij welke familie het hoort" % [f, id])
			if vast.has(vorm):
				gelijk(ls.size(), 3 + vast[vorm].size(), "%s: %s is zo lang als de vorm %s" % [f, id, vorm])
				for i: int in vast[vorm]: gelijk(ls[i] if i < ls.size() else "?", vast[vorm][i], "%s: %s heeft de letter van de vorm %s" % [f, id, vorm])
	_ver(35)
	Staat.gegevens["klaar"] = range(1, 86)
	waar(WortelSpel.woorden().size() >= 20, "na verhaal 17: alle woorden met een opname (%d)" % WortelSpel.woorden().size())
	_ver(1)

## De spelletjes van de zesde deur: elk is te spelen, telt, en laat het verhaal met rust.
func test_de_spelletjes_van_de_zesde_deur() -> void:
	_oor()
	for spel: String in ["wie_deed", "zin_plaatje", "plaatje_zin"]:
		var h: Hoofd = await hoofd()
		_ver(35)
		Staat.gegevens["klaar"] = range(1, 101)
		Staat.deur = 6
		waar(spel in Spelletje.lijst() and Spelletje.open(spel), spel + ": staat open voor wie verhaal 20 uit heeft")
		var voor := [Staat.gegevens["hoofdstuk"], Staat.gegevens["klaar"].duplicate()]
		await beelden(4)
		var sch: Scherm = await _start(h, spel)
		var g: Kiesspel = sch.spel
		waar(g.doel >= 0 and g._kaarten.size() >= 3, "%s: er ligt een opgave (%d kaarten)" % [spel, g._kaarten.size()])
		if g.doel < 0 or g._kaarten.is_empty():
			h.terug()
			await beelden(8)
			await ruim_op()
			continue
		for i in g._kaarten.size(): for j in i: waar(not g._vak(i).intersects(g._vak(j).grow(-6.0)), "%s: kaart %d en %d liggen niet op elkaar" % [spel, i, j])
		for i in g._kaarten.size(): waar(Rect2(Vector2.ZERO, g.size).encloses(g._vak(i)), "%s: kaart %d past in beeld" % [spel, i])
		var mis := (g.doel + 1) % g._kaarten.size()
		g.tik(g._vak(mis).get_center())
		await beelden(3)
		gelijk([sch.aantal, g._kaarten[mis]["schud"] > 0.0], [0, true], spel + ": een andere kaart schudt, en er komt niets bij")
		for i in 900:
			_zet(sch)
			await beelden(2)
			if sch.aantal >= 4: break
		waar(sch.aantal >= 4, "%s: er zijn er vier bij (%d)" % [spel, sch.aantal])
		gelijk([Staat.gegevens["hoofdstuk"], Staat.gegevens["klaar"]], voor, "%s: het verhaal merkt er niets van" % spel)
		h.terug()
		await beelden(8)
		await ruim_op()
	Staat.deur = 1
	_oor_weg()
	_klaar()

## De zinnen van de zesde deur: aan het eind van een zin stop je zonder uitgang, in elke zin van een spelletje staat wie het deed, en het plaatje weet wat er gebeurt.
func test_de_zinnen_van_de_zesde_deur() -> void:
	var zinnen: Array = Woorden.bron()["woorden"].keys().filter(func(id: String) -> bool: return Woorden.bron()["woorden"][id].get("stop", false))
	waar(zinnen.size() >= 12, "er zijn zinnen (%d)" % zinnen.size())
	for id: String in zinnen:
		var w: Dictionary = Woorden.woord(id)
		waar(w["woorden"].size() >= 2, id + ": een zin heeft twee woorden of meer")
		var laatste: Dictionary = w["hokjes"][w["woorden"][-1]["hokjes"][-1]]
		waar(not str(laatste["tekst"])[-1] in "aeiou" or str(laatste["tekst"]).ends_with("aa") or str(laatste["tekst"]).ends_with("ie") or str(laatste["tekst"]).ends_with("oe") and str(laatste["klank"]).ends_with("oeoe"), "%s: het laatste hokje (%s) stopt zonder korte klinker" % [id, laatste["tekst"]])
		waar(str(w["latijn"]).split(" ").size() == w["woorden"].size(), id + ": onder elk woord staat hoe je het zegt")
	for b: Dictionary in ZinSpel.zinnen():
		waar(b["wie"] in ["baba", "rana", "nabil"], "%s: er staat in wie het deed" % b["zin"])
		waar(b["doet"] in DoeBeeld.KAN[b["ding"]], "%s: het plaatje weet wat er gebeurt" % b["zin"])
		waar(Platen.heeft("licht", str(b["wie"])), "%s: er is een plaatje van %s" % [b["zin"], b["wie"]])
	gelijk(Doe.van("thoemma_charadjat")[1], "uit", "het doe-woord hoeft niet vooraan te staan")
	gelijk(Doe.van("fataha_l_baaba"), ["hij", "opent", "deur"], "een zin van de vierde deur is nog wat hij was")
	gelijk(Doe.van("fatahat"), ["zij", "opent", "deur"], "en een los doe-woord ook")

## Welke borden er in een spelletje van de derde deur komen: alleen wat een opname heeft, en wat het kind al las.
func test_de_borden_van_de_derde_deur() -> void:
	_ver(35)
	Staat.gegevens["klaar"] = range(1, 53)
	var er := WaarSpel.borden()
	waar(er.size() >= 4, "na hoofdstukje 52 zijn er genoeg borden (%d)" % er.size())
	for b: Dictionary in er: waar(b["rel"] in ["in", "op", "onder"] and b["ding"] != "deur", "%s: dat las het kind al" % b["zin"])
	Staat.gegevens["klaar"] = range(1, 56)
	er = WaarSpel.borden()
	gelijk(er.size(), 15, "na verhaal 11: alle vijftien")
	for b: Dictionary in er:
		waar(WaarBeeld.DING[b["ding"]].has(b["rel"]), "%s: het plaatje weet waar ze dan zit" % b["zin"])
		var naast := WaarSpel.anders(er, b, 3)
		gelijk(naast.size(), 3, "%s: drie andere ernaast" % b["zin"])
		waar(naast.all(func(x: Dictionary) -> bool: return x["zin"] != b["zin"]), "%s: zelf ligt het er maar een keer" % b["zin"])
	# Twee plekken bij hetzelfde ding liggen ver genoeg uit elkaar om te zien welke het is
	for d: String in WaarBeeld.DING:
		var rels: Array = er.filter(func(b: Dictionary) -> bool: return b["ding"] == d).map(func(b: Dictionary) -> String: return b["rel"])
		for i in rels.size(): for j in i:
			var a: Array = WaarBeeld.DING[d][rels[i]]
			var b: Array = WaarBeeld.DING[d][rels[j]]
			waar(Vector2(a[0], a[1]).distance_to(Vector2(b[0], b[1])) >= 20.0, "%s: %s en %s liggen uit elkaar" % [d, rels[i], rels[j]])
	_ver(1)

## Zon en maan: de zonletters smelten, de maanletters niet. Dat staat in de woordenlijst zelf.
func test_zon_en_maan() -> void:
	var Z: GDScript = load("res://spelletjes/zon_maan.gd")
	for w: String in ["asj_sjamsoe", "an_noeroe", "al_lajloe", "an_naaroe", "ad_daaroe", "as_samaa_oe", "an_nadjmoe", "at_tarieqoe", "ar_radjoeloe"]: waar(Z.smelt(w), w + ": de Laam smelt")
	for w: String in ["al_baaboe", "al_kitaaboe", "al_bajtoe", "al_qamaroe", "al_jawmoe", "al_maa_oe", "al_djabaloe", "al_bahroe", "al_qalboe", "al_waladoe"]: waar(not Z.smelt(w), w + ": de Laam klinkt")

## Wie niets doet, of steeds iets anders kiest: er gaat niets af, er komt niets vast te zitten, en het is gewoon uit als de tijd om is.
func test_niets_doen_en_steeds_iets_anders() -> void:
	_oor()
	for spel: String in Spelletje.lijst():
		var h: Hoofd = await hoofd()
		_ver(24)
		Staat.gegevens["geteld"]["beste_" + spel] = 7.0
		await beelden(4)
		var sch: Scherm = await _start(h, spel, 3.0)
		for i in 600:
			if sch.fase == "klaar": break
			var g: Spelletje = sch.spel                          # in een race is dat elke ronde een ander
			match sch.speelt_nu:
				"vissen": for q: Dictionary in g._vissen: if q["wie"] != g.doel and i % 9 == 0:
					g.tik(g._plek(q) * PixelVak.PX)
					break
				"boot": if g.stap == "leg" and i % 9 == 0: for k in g._kisten.size(): if g._kisten[k]["wie"] != g.stand()["doel"]:
					g.tik(g._kist_vak(k).get_center())
					break
				"roepen": if i % 9 == 0: _hoort("stil")
				"post": if i % 9 == 0: g.tik(g._huis((g._goed + 1) % g._huizen.size()).get_center())
				"deurtjes": if i % 9 == 0: g.tik(g._vak((g.doel + 1 + i / 9 % 3) % 4).get_center())
				"lichtjes": if not g._bezig and g._lichtjes.is_empty(): g.tik(g.vlakken()["onder" if g.stand()["boven"] else "boven"].get_center())
			await beelden()
		gelijk([sch.fase, sch.aantal], ["klaar", 0], "%s: het is uit, en er was er geen" % spel)
		gelijk(Spelletje.beste(spel), 7, "%s: het beste blijft staan" % spel)
		await ruim_op()
	_oor_weg()
	_klaar()

## De boot: elk woord las het kind al in het verhaal, het heeft een plaatje en een opname, en de kisten passen altijd in beeld, ook met de langste woorden en twee kisten die er niet in horen.
func test_de_woorden_van_de_boot() -> void:
	var boot: GDScript = load("res://spelletjes/boot.gd")
	for n: int in [5, 10, 20, 35]:
		_ver(n)
		var ws: Array = boot.woorden()
		waar(ws.size() >= n - 1, "na hoofdstukje %d zijn er %d woorden" % [n, ws.size()])
		for w: String in ws:
			waar(range(1, n + 1).any(func(k: int) -> bool: return w in Staat.LEEST.get(k, [])), "%s las het kind al" % w)
			for l: Dictionary in Woorden.woord(w)["letters"]:
				waar(l["wie"] in Spelletje.ken(), "%s: %s kent het kind" % [w, l["wie"]])
				waar(ResourceLoader.exists("res://stem/ar/%s.ogg" % l["zegt"]), "%s: %s is er" % [w, l["zegt"]])
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(360, 780), Vector2i(600, 800)]:
		var h: Hoofd = await hoofd(maat)
		_ver(35)
		await beelden(4)
		var sch: Scherm = await _start(h, "boot")
		var g: Spelletje = sch.spel
		for n in range(3, 8):
			g._kisten = range(n).map(func(_i: int) -> Dictionary: return {"wie": "baa", "stand": "ligt", "t": 0.0, "schud": 0.0, "komt": 1.0})
			for i in n:
				waar(g.vrij.encloses(g._kist_vak(i)), "%s: kist %d van %d staat in beeld" % [maat, i, n])
				waar(g._kist_vak(i).size.x >= 52.0, "%s: kist %d van %d is groot genoeg (%d)" % [maat, i, n, g._kist_vak(i).size.x])
				waar(not g._kist_vak(i).intersects(g.bord.get_rect()), "en niet over het bord")
				for j in i: waar(not g._kist_vak(i).intersects(g._kist_vak(j)), "kist %d en %d liggen los" % [i, j])
		await ruim_op()
	_klaar()

## Het woord komt pas af als elke letter er ligt, in de volgorde van het woord; een andere kist doet niets.
func test_de_boot_leest_van_rechts_naar_links() -> void:
	var h: Hoofd = await hoofd()
	_ver(5)
	await beelden(4)
	var sch: Scherm = await _start(h, "boot")
	var g: Spelletje = sch.spel
	for i in 100: if g.stap == "komt": await beelden()
	var ls: Array = Woorden.woord(g.woord)["letters"].map(func(l: Dictionary) -> String: return l["wie"])
	for i in ls.size():
		gelijk([g.aan, g.stand()["doel"]], [i, ls[i]], "letter %d is aan de beurt" % i)
		for k in g._kisten.size(): if g._kisten[k]["stand"] == "ligt" and g._kisten[k]["wie"] != ls[i]:
			g.tik(g._kist_vak(k).get_center())
			gelijk(g.aan, i, "een andere letter gaat er niet op")
			break
		_zet(sch)
		await beelden(2)
		if i < ls.size() - 1: gelijk(g.stap, "leg", "en de boot wacht tot het woord af is")
	gelijk(g.stand()["doel"], "", "nu ligt alles er")
	for i in 60: if sch.aantal == 0: await beelden(2)
	gelijk(sch.aantal, 1, "dat is een woord")
	waar(range(ls.size()).all(func(i: int) -> bool: return g.bord.letter_stand(i) == "goud"), "en het hele bord is goud")
	await ruim_op()
	_klaar()

## Bordjes schrijven: letter voor letter, in de vorm van dat woord; is het af, dan komt er een ander bordje. Het plaatje en het bordje passen onder de balk met de tijd.
func test_bordjes_schrijven() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(360, 780), Vector2i(600, 800)]:
		var h: Hoofd = await hoofd(maat)
		_ver(12)
		await beelden(4)
		var sch: Scherm = await _start(h, "borden")
		var g: Spelletje = sch.spel
		waar(g.bord.position.y - g.vrij.position.y >= 84.0, "%s: boven het bordje is plaats voor het plaatje (%d)" % [maat, g.bord.position.y - g.vrij.position.y])
		waar(g.vlak.position.y >= g.bord.get_rect().end.y and g.vrij.grow(1.0).encloses(Rect2(g.vlak.position, g.vlak.size)), "%s: het tekenvlak ligt eronder, en in beeld" % maat)
		waar(g.vlak.size.y >= 220.0, "%s: en is groot genoeg om op te schrijven (%d)" % [maat, g.vlak.size.y])
		var eerst: String = g.woord
		var ls: Array = Woorden.woord(eerst)["letters"].map(func(l: Dictionary) -> String: return l["wie"])
		for i in ls.size():
			gelijk([g.aan, g.vlak.teken], [i, "%s_%s" % [ls[i], Woorden.woord(eerst)["letters"][i]["vorm"]]], "%s: letter %d, in de vorm van dit woord" % [eerst, i])
			g._af({"letter": ls[i], "hulp": "pijlen", "lijnen": []})
			g._af({"letter": ls[i], "hulp": "pijlen", "lijnen": []})      # twee keer hetzelfde telt een keer
			gelijk(sch.aantal, i + 1, "een ster per letter")
			for k in 200: if g._af_al and g.aan <= i: await beelden()
		waar(range(ls.size()).all(func(i: int) -> bool: return g.bord.letter_stand(i) == "goud"), "het hele bordje is goud")
		for k in 400: if g.woord == eerst: await beelden()
		waar(g.woord != eerst and g.aan == 0, "en dan een ander woord: %s na %s" % [g.woord, eerst])
		await ruim_op()
	_klaar()

## De post: steeds andere woorden op de huizen, elk met een ander plaatje, en er is er precies een die bij het pakje hoort. Alles past in beeld, en een ander huis kost niets.
func test_de_post() -> void:
	_ver(35)
	var post: GDScript = load("res://spelletjes/post.gd")
	waar("jad" in post.woorden() and "hoenaa" in post.woorden(), "hand en hier hebben allebei een hand als plaatje")
	waar(not "hoenaa" in post.anderen("jad") and post.anderen("jad").size() > 20, "die komen dus nooit samen")
	for q: Array in [[Vector2i(360, 640), 5], [Vector2i(360, 780), 35], [Vector2i(600, 800), 14]]:
		var h: Hoofd = await hoofd(q[0])
		_ver(q[1])
		await beelden(4)
		var sch: Scherm = await _start(h, "post")
		var g: Spelletje = sch.spel
		for keer in 30:
			g.aantal = keer
			g._nieuw()
			var ws: Array = g._huizen.map(func(p: Dictionary) -> String: return p["woord"])
			var platen := {}
			for w: String in ws: platen[Woorden.woord(w)["plaatje"]] = true
			gelijk(platen.size(), ws.size(), "elk huis een ander plaatje: %s" % [ws])
			gelijk([ws.count(g.doel), ws[g._goed]], [1, g.doel], "een huis is het")
			waar(ws.size() >= 2 and (keer < 8 or q[1] < 10 or ws.size() == 4), "genoeg huizen: %d" % ws.size())
			for i in ws.size():
				waar(g.vrij.encloses(g._huis(i)), "%s: huis %d van %d staat in beeld: %s" % [q, i, ws.size(), g._huis(i)])
				waar(g._bordje(g._huis(i)).size.y >= 44.0, "%s: het bordje is te lezen (%d hoog)" % [q, g._bordje(g._huis(i)).size.y])
				waar(not g._huis(i).intersects(g._pakje()) and not g._huis(i).intersects(g._nabil()), "en niet over Nabil of zijn pakje")
				for j in i: waar(not g._huis(i).intersects(g._huis(j)), "huis %d en %d staan los" % [i, j])
		var was: int = sch.aantal
		g.tik(g._huis((g._goed + 1) % g._huizen.size()).get_center())
		await beelden(30)
		gelijk([sch.aantal, g._vlucht < 0.0], [was, true], "bij een ander huis blijft het pakje bij Nabil")
		await ruim_op()
	_klaar()

## De deurtjes: steeds vier verschillende klanken, van twee letters en twee klinkertekens die het kind kent, en van elk is er een opname.
func test_de_klanken_van_de_deurtjes() -> void:
	var h: Hoofd = await hoofd()
	for n: int in [9, 14, 35]:
		_ver(n)
		await beelden(4)
		var sch: Scherm = await _start(h, "deurtjes")
		var g: Spelletje = sch.spel
		for keer in 40:
			var ks: Array = g.stand()["klanken"]
			var uniek := {}
			for k: String in ks: uniek[k] = true
			gelijk(uniek.size(), 4, "vier verschillende: %s" % [ks])
			for d: Dictionary in g._deuren:
				waar(ResourceLoader.exists("res://stem/ar/%s.ogg" % d["klank"]), "%s is ingesproken" % d["klank"])
				waar(d["letter"] in Spelletje.ken(), "%s kent het kind" % d["letter"])
			for wat: String in ["letter", "teken"]: gelijk(g._deuren.filter(func(d: Dictionary) -> bool: return d[wat] == g._deuren[0][wat]).size(), 2, "twee aan twee (%s)" % wat)
			if keer == 0: for i in 4:
				waar(g.vrij.encloses(g._vak(i)), "deurtje %d staat in beeld" % i)
				for j in i: waar(not g._vak(i).intersects(g._vak(j)), "deurtje %d en %d staan los" % [i, j])
			g._nieuw()
	await ruim_op()
	_klaar()

## Wat een kind lastig vindt komt vaker, en wat het goed kent blijft ook nog komen. Lang niet gezien telt ook.
func test_wat_lastig_is_komt_vaker() -> void:
	_ver(10)
	waar(not Spelletje.geoefend("baa"), "voor de spelletjes weet het spel nog niets")
	for i in 8:
		Spelletje.oefende("baa", true)
		Spelletje.oefende("noen", false)
	waar(Spelletje.kan("baa") > 0.7 and Spelletje.kan("noen") < 0.3, "goed %s, lastig %s" % [Spelletje.kan("baa"), Spelletje.kan("noen")])
	var keer := {"baa": 0, "noen": 0}
	seed(3)
	for i in 600: keer[Spelletje.kies(["baa", "noen"])] += 1
	waar(keer["noen"] > keer["baa"] * 2 and keer["baa"] > 40, "%s" % keer)
	Staat.gegevens["geteld"]["dag_baa"] -= 40.0
	waar(Spelletje.kan("baa") < 0.3, "na veertig dagen is het weer aan de beurt: %s" % Spelletje.kan("baa"))
	gelijk(Spelletje.kies(["baa"], ["baa"]), "baa", "is er maar een, dan die")
	_klaar()

## Roep de bootjes: wat het oor kent is meteen goed; een stem die het niet kent telt de tweede keer altijd; en stil kost niets. Het kiesscherm vraagt eerst om de microfoon.
func test_roep_de_bootjes() -> void:
	_oor()
	var h: Hoofd = await hoofd()
	_ver(5)
	Staat.gegevens["geteld"]["spel_roepen"] = 1.0             # het kent dit al: de eerste twee worden niet voorgezegd
	await beelden(4)
	var sch: Scherm = await _start(h, "roepen")
	var g: Spelletje = sch.spel
	await beelden(3)
	waar(Oor._nr != 0, "het oor is open")
	gelijk(Array(Oor._verwacht), ["naam_" + g.doel], "voor deze letter")
	_hoort("goed", "naam_" + g.doel)
	gelijk(sch.aantal, 1, "gehoord: een bootje binnen")
	for i in 200: if Oor._nr == 0: await beelden()
	_hoort("stem")
	gelijk(sch.aantal, 1, "een stem die het oor niet kent: de letter zegt het voor")
	for i in 400: if Oor._nr == 0: await beelden()
	_hoort("stil")
	gelijk(sch.aantal, 1, "stil: nog een keer voorzeggen")
	for i in 400: if Oor._nr == 0: await beelden()
	_hoort("stem")
	gelijk(sch.aantal, 2, "en dan is elke stem goed")
	waar(g._rij[0] == g.doel and g._rij.size() == 4 and g._rij[0] != g._rij[1], "de volgende ligt klaar")
	for i in 200: if Oor._nr == 0: await beelden()
	h.terug()                                                # midden in het luisteren weg
	await beelden(10)
	gelijk([h.naam, Oor._nr], ["spelletjes", 0], "weg, en het oor is dicht")
	Oor._mag = false
	(h.scherm.get_node("spel_roepen") as Button).pressed.emit()
	await beelden(6)
	gelijk(h.naam, "spelletjes", "eerst de vraag om de microfoon")
	h.scherm._kijk_naar_het_oor(1.0)
	waar(h.scherm._ballon.visible and h.scherm._ballon._tekst.text.replace("\n", " ").contains("naar je luisteren"), "staat die vraag er, dan zegt Stip wat het is: " + h.scherm._ballon._tekst.text)
	Oor._op_bericht("oor.mic", {"stand": "nee", "waarom": "geweigerd"})
	await beelden(6)
	gelijk([h.naam, h.scherm._wil], ["spelletjes", ""], "mag het niet, dan begint het niet, en kan het kind iets anders kiezen")
	(h.scherm.get_node("spel_roepen") as Button).pressed.emit()
	await beelden(3)
	Oor._op_bericht("oor.mic", {"stand": "mag"})
	await beelden(10)
	gelijk(h.naam, "spel", "mag het wel, dan begint het")
	for i in 600:
		if h.scherm.fase == "speelt": break
		h.scherm._tik_door = true
		await beelden()
	await beelden(3)
	Oor._mag = false
	_hoort("geen")
	for i in 60: if h.naam == "spel": await beelden()
	gelijk(h.naam, "spelletjes", "valt de microfoon onderweg weg, dan gaat het terug: het kind roept niet voor niets")
	await ruim_op()
	_oor_weg()
	_klaar()

## Na een paar bootjes staan er ook woorden op de zeilen: korte, die het kind al las, om en om met een letter. Het oor wacht dan op dat woord.
func test_roep_ook_woorden() -> void:
	_oor()
	var h: Hoofd = await hoofd()
	_ver(8)
	Staat.gegevens["geteld"]["spel_roepen"] = 1.0
	await beelden(4)
	var sch: Scherm = await _start(h, "roepen", 500.0)
	var g: Spelletje = sch.spel
	var rij: Array = g._rij.duplicate()
	for i in 24:
		g._erbij()
		rij.append(g._rij[-1])
	var ws := rij.filter(g.is_woord)
	gelijk(rij.slice(0, 6).filter(g.is_woord), [], "eerst alleen letters")
	waar(ws.size() >= 9 and range(1, rij.size()).all(func(i: int) -> bool: return not (g.is_woord(rij[i]) and g.is_woord(rij[i - 1]))), "daarna om en om: %s" % [rij])
	for w: String in ws:
		var id := w.trim_prefix("woord_")
		waar(range(1, 9).any(func(n: int) -> bool: return id in Staat.LEEST.get(n, [])) and Woorden.woord(id)["letters"].size() <= 4, "%s: kort, en al gelezen" % id)
		waar(ResourceLoader.exists("res://stem/ar/%s.ogg" % g.opname(w)), "%s is ingesproken" % w)
	g._rij = ["woord_naab", "baa", "raa", "alif"]
	g.doel = "woord_naab"
	Oor.stop()
	for i in 200: if Oor._nr == 0 or Array(Oor._verwacht) != ["woord_naab"]: await beelden()
	gelijk(Array(Oor._verwacht), ["woord_naab"], "het oor wacht op het woord")
	_hoort("goed", "woord_naab")
	gelijk([sch.aantal, g.doel], [1, "baa"], "gelezen: binnen, en dan een letter")
	await ruim_op()
	_oor_weg()
	_klaar()

## Mijn letters: wie slaapt schrijft het kind wakker, en wie wakker is zegt alleen zijn naam. Na een paar weken slapen ze weer. Het verhaal merkt er niets van.
func test_mijn_letters() -> void:
	for q: Array in [[Vector2i(360, 640), 2], [Vector2i(360, 640), 35], [Vector2i(390, 844), 14], [Vector2i(600, 800), 35]]:
		var h: Hoofd = await hoofd(q[0])
		_ver(q[1])
		await h.ga("titel")
		await beelden(4)
		await h.ga("spelletjes")
		(h.scherm.get_node("spel_mijnletters") as Button).pressed.emit()
		await beelden(8)
		gelijk(h.naam, "mijnletters", "een tik op de kaart")
		var s := h.scherm
		for i in 60: if s._figuren.size() < s._kent.size(): await beelden()
		var n: int = s._kent.size()
		gelijk([s._figuren.size(), s._slapers().size()], [Spelletje.ken().size(), n], "%s: alle letters staan er, en slapen" % [q])
		past(h, "mijn letters op %s" % [q])
		for i in n:
			waar(Rect2(Vector2.ZERO, s.size).encloses(s.vak(i)) and not s.vak(i).grow(-1.0).intersects(s._terug.get_rect()), "%s: letter %d staat in beeld" % [q, i])
			waar(s.vak(i).size.x >= 48.0 and s.vak(i).size.y >= 48.0, "%s: groot genoeg voor een vinger" % [q])
			var f: LetterFiguur = s._figuren[s._kent[i]]
			waar(s.vak(i).grow(8.0).encloses(Rect2(f.position + f.vlak().position, f.vlak().size)), "%s: %s past in zijn vak" % [q, s._kent[i]])
			for j in i: waar(not s.vak(i).grow(-1.0).intersects(s.vak(j)), "%d en %d liggen los" % [i, j])
		await ruim_op()
	var h2: Hoofd = await hoofd()
	_ver(2)
	var voor := [Staat.gegevens["hoofdstuk"], Staat.gegevens["klaar"].duplicate(), Staat.gegevens["thuis"].duplicate(), Staat.gegevens["tas"].duplicate()]
	await beelden(4)
	await h2.ga("mijnletters")
	var s2 := h2.scherm
	await beelden(20)
	var ls: Array = s2._kent.duplicate()
	s2.tik(s2.vak(0).get_center())
	gelijk(s2.schrijft, ls[0], "een tik op een slaper: het kind mag hem schrijven")
	waar(s2.vlak.size.x >= 200.0 and Rect2(Vector2.ZERO, s2.size).encloses(Rect2(s2.vlak.position, s2.vlak.size)), "het tekenvlak past")
	s2.terug()
	await beelden(3)
	gelijk([s2.schrijft, h2.naam, Spelletje.wakker(ls[0])], ["", "mijnletters", false], "terug: hij slaapt gewoon verder")
	for l: String in ls:
		s2.tik(s2.vak(ls.find(l)).get_center())
		s2._geschreven({"letter": l, "hulp": "gleuf", "lijnen": []})
		await beelden(3)
		waar(Spelletje.wakker(l) and not s2._figuren[l].slaapt and s2._figuren[l].goud, "%s is wakker" % l)
	gelijk(s2._slapers(), [], "iedereen is wakker")
	s2.tik(s2.vak(0).get_center())
	gelijk(s2.schrijft, "", "wie wakker is zegt alleen zijn naam")
	gelijk([Staat.gegevens["hoofdstuk"], Staat.gegevens["klaar"], Staat.gegevens["thuis"], Staat.gegevens["tas"]], voor, "het verhaal merkt er niets van")
	await beelden(30)
	Staat.gegevens["geteld"]["dag_" + ls[0]] -= 3.0
	waar(Spelletje.wakker(ls[0]), "na drie dagen is hij nog wakker")
	Staat.gegevens["geteld"]["dag_" + ls[0]] -= 18.0
	waar(not Spelletje.wakker(ls[0]), "na drie weken niet meer")
	h2.terug()
	await beelden(8)
	gelijk(h2.naam, "spelletjes", "terug naar het kiesscherm")
	await ruim_op()
	_klaar()

## Elk spelletje onthoudt wat in een keer goed ging: anders weet Mijn letters er niets van. Zoek de twee niet: daar zegt een paar vinden niet of het kind de letter kent.
func test_elk_spelletje_onthoudt_wat_goed_ging() -> void:
	_oor()
	for spel: String in ["vissen", "lampjes", "roepen", "boot", "borden", "post", "lichtjes", "deurtjes"]:
		var h: Hoofd = await hoofd()
		_ver(10)
		Staat.gegevens["geteld"]["spel_" + spel] = 1.0           # niet de eerste keer: dan wijst het handje, en telt het niet als zelf gevonden
		await beelden(4)
		var sch: Scherm = await _start(h, spel)
		for i in 900:
			_zet(sch)
			await beelden(2)
			if sch.aantal >= 2: break
		var er := Spelletje.ken().filter(Spelletje.geoefend)
		waar(not er.is_empty() and er.all(func(l: String) -> bool: return Spelletje.kan(l) > 0.4), "%s: %s" % [spel, er])
		await ruim_op()
	_oor_weg()
	_klaar()

## De allereerste keer wijst er een handje, twee keer. Daarna moet het kind zelf zoeken, en komt de hulp pas als dat lang duurt.
func test_het_handje_wijst_de_eerste_keer() -> void:
	for spel: String in ["vissen", "boot", "post", "deurtjes", "lichtjes"]:
		for al: bool in [false, true]:
			var h: Hoofd = await hoofd()
			_ver(14)
			if al: Staat.gegevens["geteld"]["spel_" + spel] = 1.0
			await beelden(4)
			var sch: Scherm = await _start(h, spel)
			var g: Spelletje = sch.spel
			gelijk(g.voordoen(), not al, "%s: %s" % [spel, "het kent dit al" if al else "de eerste keer"])
			waar(not g.hulp(0.5, 0, 7.0) and g.hulp(3.0, 0, 7.0) == (not al), "%s: hulp na drie tellen, alleen de eerste keer" % spel)
			waar(not g.zelf(3.0, 0, 7.0) == (not al), "%s: wat het handje wees telt niet als zelf gevonden" % spel)
			for i in 900:
				_zet(sch)
				await beelden(2)
				if sch.aantal >= 2: break
			waar(not g.voordoen(), "%s: na twee keer niet meer" % spel)
			await ruim_op()
	_klaar()

## Zoek de twee: van elke letter liggen er precies twee, en vanaf het tweede tafeltje is er bij een paar een smal, zoals vooraan in een woord.
func test_zoek_de_twee_met_smalle_letters() -> void:
	var h: Hoofd = await hoofd()
	_ver(20)
	await beelden(4)
	var sch: Scherm = await _start(h, "memory")
	var g: Spelletje = sch.spel
	for q: Array in [[0, 0, 0], [6, 1, 2], [12, 3, 6], [30, 3, 6]]:
		for keer in 10:
			g.aantal = q[0]
			g._deel()
			var wie := {}
			for k: Dictionary in g._kaarten: wie[k["wie"]] = wie.get(k["wie"], 0) + 1
			gelijk([wie.size(), wie.values().all(func(n: int) -> bool: return n == 2)], [6, true], "zes keer twee")
			var smal: Array = g._kaarten.filter(func(k: Dictionary) -> bool: return k["teken"].ends_with("_begin"))
			var kan_smal := wie.keys().filter(func(l: String) -> bool: return Schrijver.bron().has(l + "_begin")).size()
			waar(smal.size() >= mini(q[1], kan_smal) and smal.size() <= q[2], "na %d paren zijn er %d smal" % [q[0], smal.size()])
			for k: Dictionary in g._kaarten: gelijk(Schrijver.letter(k["teken"]), k["wie"], "het is die letter")
	await ruim_op()
	_klaar()

## De race: vijf rondes, elk een ander spelletje dat het kind al kent. De sterren tellen door, de zon staat stil tussen twee rondes, en zonder haast is een ronde uit na vier sterren.
func test_de_race() -> void:
	for haast: bool in [true, false]:
		var h: Hoofd = await hoofd()
		_ver(20)
		Staat.stel_in("haast", haast)
		for n: String in ["vissen", "memory", "boot", "post", "deurtjes", "lichtjes", "bakkerij"]: Staat.gegevens["geteld"]["spel_" + n] = 1.0
		await beelden(4)
		for keer in 40:
			var rs := Spelletje.rondes()
			gelijk(rs.size(), 5, "vijf rondes")
			waar(not "bakkerij" in rs and not "race" in rs and not "lampjes" in rs, "alleen wat het kind al speelde, en geen broden: %s" % [rs])
			waar(range(1, 5).all(func(i: int) -> bool: return rs[i] != rs[i - 1]), "nooit twee keer achter elkaar hetzelfde: %s" % [rs])
		var sch: Scherm = await _start(h, "race", 75.0)
		var gezien: Array = [sch.speelt_nu]
		var was_over: float = sch.over
		for i in 4000:
			if sch.fase == "klaar": break
			if sch.fase == "wissel" and sch.over != was_over and gezien[-1] == sch.speelt_nu: fout("de zon liep door")
			if gezien[-1] != sch.speelt_nu:
				gezien.append(sch.speelt_nu)
				waar(sch.get_children().filter(func(k: Node) -> bool: return k is Spelletje and not k.is_queued_for_deletion()).size() == 1, "er staat er maar een")
			_zet(sch)
			if haast and sch.fase == "speelt" and i % 3 == 0: sch.over -= 0.5      # dan duurt deze proef niet zo lang
			was_over = sch.over
			await beelden(2)
		gelijk([sch.fase, gezien.size()], ["klaar", 5], "%s: vijf verschillende rondes, en dan is het uit: %s" % ["met haast" if haast else "zonder haast", gezien])
		gelijk(gezien, sch._rondes, "in de volgorde die vooraf gekozen was")
		waar(sch.aantal >= 5 and Spelletje.beste("race") == sch.aantal, "de sterren tellen door: %d" % sch.aantal)
		await ruim_op()
	_klaar()

func test_zonder_haast() -> void:
	var h: Hoofd = await hoofd()
	_ver(24)
	Staat.stel_in("haast", false)
	await beelden(4)
	var sch: Scherm = await _start(h, "vissen")
	sch.over = 0.001                                         # met haast was het nu meteen uit
	await beelden(20)
	gelijk(sch.fase, "speelt", "zonder haast is er geen tijd")
	waar(sch._vinkje.visible, "maar wel een vinkje")
	sch._vinkje.pressed.emit()
	gelijk(sch.fase, "klaar", "en daarmee is het uit")
	await ruim_op()
	_klaar()

func test_wat_stip_zegt_is_er() -> void:
	for spel: String in Spelletje.ALLE: waar(not Zinnen.van(Spelletje.ALLE[spel]["zin"]).is_empty(), "%s: de uitleg staat bij de zinnen" % spel)
	for id: String in ["spel_kies", "spel_klaar", "spel_beste", "spel_nog_eens", "letters_slapen", "letters_wakker", "kijk_een_broodje"]: waar(not Zinnen.van(id).is_empty(), id)

## Het beste zit in `geteld`: dat paste altijd al in een bewaard spel, en een spel van voor de spelletjes gaat gewoon verder.
func test_een_oud_spel_past() -> void:
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.neem({"versie": 1.0, "hoofdstuk": 12.0, "klaar": [1.0, 2.0, 11.0], "thuis": ["baa", "alif", "noen", "raa"], "geteld": {"schrijf_keer": 4.0, "kan_baa": 0.8, "dag_baa": 20000.0}, "tas": ["kwast"]})
	gelijk(int(Staat.gegevens["hoofdstuk"]), 12, "een spel zonder spelletjes")
	gelijk(Spelletje.beste("vissen"), 0, "heeft nog geen beste")
	waar(Spelletje.onthoud("vissen", 4) and not Spelletje.onthoud("vissen", 3), "alleen meer telt")
	var terug: Dictionary = JSON.parse_string(JSON.stringify(Staat.gegevens))
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.neem(terug)
	gelijk([Spelletje.beste("vissen"), int(Staat.gegevens["geteld"]["schrijf_keer"]), int(Staat.gegevens["hoofdstuk"])], [4, 4, 12], "en alles komt terug uit het bestand")
	_klaar()
