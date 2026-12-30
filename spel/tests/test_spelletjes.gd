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
func _open() -> Array: return Spelletje.ALLE.keys().filter(Spelletje.open)
func _klaar() -> void: Staat.gegevens = Staat.LEEG.duplicate(true)

func test_wanneer_gaat_wat_open() -> void:
	_ver(0)
	gelijk(_open(), [], "wie nog niets kent heeft geen spelletjes")
	_ver(1)
	gelijk(_open(), [], "met twee letters ook niet")
	_ver(2)
	gelijk(_open(), ["lampjes"], "na hoofdstukje 2 is er het eerste")
	_ver(5)
	gelijk(_open(), ["lampjes", "memory", "vissen"], "na verhaal 1 drie")
	_ver(6)
	waar("lichtjes" in _open(), "met Taa erbij ook de lichtjes")
	_ver(23)
	waar(not "bakkerij" in _open(), "het bakspel leert het kind in hoofdstukje 24: eerder is het er niet")
	_ver(24)
	gelijk(_open().size(), 5, "en daarna zijn ze er allemaal")
	Staat.gegevens["thuis"] = ["baa", "alif"]                  # het kind doet hoofdstukje 2 over
	gelijk(_open().size(), 5, "wie een oud hoofdstukje overdoet houdt zijn spelletjes")
	_ver(1)
	Staat.stel_in("spelletjes_open", true)
	gelijk(_open().size(), 5, "een groot mens kan ze allemaal open zetten")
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
		gelijk(kaarten.size(), 5, "vijf kaarten")
		for i in kaarten.size():
			waar(Rect2(Vector2.ZERO, h.scherm.size).encloses(kaarten[i].get_rect()), "%s: kaart %d staat in beeld" % [maat, i])
			for j in i: waar(not kaarten[i].get_rect().intersects(kaarten[j].get_rect()), "kaart %d en %d liggen niet over elkaar" % [i, j])
		h.scherm.terug()
		await beelden(6)
		gelijk(h.naam, "titel", "en terug naar de deur")
		await ruim_op()
	_klaar()

func test_dicht_is_dicht() -> void:
	var h: Hoofd = await hoofd()
	_ver(2)
	await beelden(4)
	await h.ga("spelletjes")
	(h.scherm.get_node("spel_bakkerij") as Button).pressed.emit()
	await beelden(6)
	gelijk(h.naam, "spelletjes", "een spelletje dat dicht is begint niet")
	(h.scherm.get_node("spel_lampjes") as Button).pressed.emit()
	await beelden(8)
	gelijk(h.naam, "spel", "en een dat open is wel")
	await ruim_op()
	_klaar()

func _start(h: Hoofd, spel: String, s := 60.0) -> Scherm:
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
	match sch.naam:
		"vissen": if g.vlakken().has("vis:" + g.doel): g.tik(g.vlakken()["vis:" + g.doel].get_center())
		"memory": for i in g._kaarten.size(): if not g._kaarten[i]["gevonden"]:
			for j in range(i + 1, g._kaarten.size()): if g._kaarten[j]["wie"] == g._kaarten[i]["wie"]:
				g._keer_terug()
				g.tik(g._vak(i).get_center())
				g.tik(g._vak(j).get_center())
			break
		"lichtjes": if not g._bezig and g._lichtjes.is_empty():
			for i in g.stand()["moet"]: g.tik(g.vlakken()["boven" if g.stand()["boven"] else "onder"].get_center())
		"lampjes": g._af({"letter": g.doel, "hulp": "pijlen", "lijnen": []})
		"bakkerij":
			if not g._nu.is_empty() and is_instance_valid(g.deeg): g._af({"letter": g._nu["wat"], "hulp": "pijlen", "lijnen": Schrijver.romp(g._nu["wat"] + "_los")})
			if g.vlak.klaar_vak() >= 0: g.vlak.tik(g.vlak.deur_vlak(g.vlak.klaar_vak()).get_center() * PixelVak.PX)

func test_elk_spelletje_is_te_spelen() -> void:
	for spel: String in Spelletje.ALLE:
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
	_klaar()

## Wie niets doet, of steeds iets anders kiest: er gaat niets af, er komt niets vast te zitten, en het is gewoon uit als de tijd om is.
func test_niets_doen_en_steeds_iets_anders() -> void:
	for spel: String in Spelletje.ALLE:
		var h: Hoofd = await hoofd()
		_ver(24)
		Staat.gegevens["geteld"]["beste_" + spel] = 7.0
		await beelden(4)
		var sch: Scherm = await _start(h, spel, 3.0)
		var g: Spelletje = sch.spel
		for i in 600:
			if sch.fase == "klaar": break
			match spel:
				"vissen": for q: Dictionary in g._vissen: if q["wie"] != g.doel and i % 9 == 0:
					g.tik(g._plek(q) * PixelVak.PX)
					break
				"lichtjes": if not g._bezig and g._lichtjes.is_empty(): g.tik(g.vlakken()["onder" if g.stand()["boven"] else "boven"].get_center())
			await beelden()
		gelijk([sch.fase, sch.aantal], ["klaar", 0], "%s: het is uit, en er was er geen" % spel)
		gelijk(Spelletje.beste(spel), 7, "%s: het beste blijft staan" % spel)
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
	for id: String in ["spel_kies", "spel_klaar", "spel_beste", "spel_nog_eens"]: waar(not Zinnen.van(id).is_empty(), id)

## Het beste zit in `geteld`: dat paste altijd al in een bewaard spel, en een spel van voor de spelletjes gaat gewoon verder.
func test_een_oud_spel_past() -> void:
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.neem({"versie": 1.0, "hoofdstuk": 12.0, "klaar": [1.0, 2.0, 11.0], "thuis": ["baa", "alif", "noen", "raa"], "geteld": {"schrijf_keer": 4.0}, "tas": ["kwast"]})
	gelijk(int(Staat.gegevens["hoofdstuk"]), 12, "een spel zonder spelletjes")
	gelijk(Spelletje.beste("vissen"), 0, "heeft nog geen beste")
	waar(Spelletje.onthoud("vissen", 4) and not Spelletje.onthoud("vissen", 3), "alleen meer telt")
	var terug: Dictionary = JSON.parse_string(JSON.stringify(Staat.gegevens))
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.neem(terug)
	gelijk([Spelletje.beste("vissen"), int(Staat.gegevens["geteld"]["schrijf_keer"]), int(Staat.gegevens["hoofdstuk"])], [4, 4, 12], "en alles komt terug uit het bestand")
	_klaar()
