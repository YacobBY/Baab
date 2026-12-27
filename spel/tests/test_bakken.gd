# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Letterbroden bakken (kern/regie/bakken.gd, ui/bakvlak.gd): wie er komt en wat hij wil, dat een ronde altijd uit komt (netjes, zonder iets te doen, met alleen tikken, zonder haast), en dat een tik op de
## oven de letter laat staan. In echte tijd, met een vinger op het glas: test_bakken_echt.gd.

const ZES := [["beer", "baa"], ["noera", "daal"], ["goudsmid", "noen"], ["baba", "raa"], ["yara", "sien"], ["wasbeer", "choebz", true]]

func _in_de_winkel(maat := Vector2i(360, 640)) -> Regie:
	var h := await hoofd(maat)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 24
	Staat.begin_van(24)
	await r.begin("bakkerij", {"staplek": "speler"})
	_gezegd.clear()
	return r

func _spel(r: Regie) -> Bakken: return r._zee_("bakken")

## Speelt door tot `af` waar is. `doe(r, v)` is wat dit kind elk beeld doet. false = het hangt.
func _speel_door(r: Regie, af: Array, doe: Callable, hoogstens := 16000) -> bool:
	var vorig := ""
	for i in hoogstens:
		if af[1]: return true
		if r._spreekt != "" and r._spreekt != vorig: _gezegd.append(r._spreekt)
		vorig = r._spreekt
		if _spel(r).hangt(): doe.call(r, _spel(r).vlak)
		await beelden()
	fout("het hangt: %s" % [r.stand()])
	return false

func _start(f: Callable) -> Array:
	var uit := [null, false]
	var loop := func() -> void:
		uit[0] = await f.call()
		uit[1] = true
	loop.call()
	return uit

## Een kind dat schrijft wat er gevraagd wordt, op tijd op de oven tikt, en na de ronde op het vinkje.
func _netjes(r: Regie, v: BakVlak) -> void:
	if v.klaar_vak() >= 0: v.tik(v.deur_vlak(v.klaar_vak()).get_center() * PixelVak.PX)
	if is_instance_valid(r.vlak) and r._wacht["soort"] == "schrijf": _schrijf(r.vlak)
	if r._wacht["wat"] == "bakken_klaar" and not v.eind.is_empty(): _spel(r)._klaar = true

func test_een_ronde() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		var r := await _in_de_winkel(maat)
		var geleverd: Array = []
		var af := _start(r.bakken.bind({"bestellingen": ZES}))
		_spel(r).vlak.bezorgd.connect(func(b: Dictionary) -> void: geleverd.append(b["klant"]["wat"]))
		await _speel_door(r, af, _netjes)
		gelijk(geleverd, ZES.map(func(q: Array) -> String: return q[1]), "%s: elke klant kreeg wat hij wilde, op volgorde" % maat)
		waar(Staat.heeft("bakken_ronde") and Staat.heeft("bakken_bel"), "de ronde is uit, en het kind kent de bel")
		for id: String in ["bakker_pas_jij_op_de_winkel", "hoor_je_de_bel", "een_heel_woord", "bakker_alles_verkocht", "bakker_deze_is_voor_jou"]: waar(id in _gezegd, "%s: %s werd gezegd" % [maat, id])
		waar(not "oei_een_donkere" in _gezegd, "er werd niets donker")
		gelijk([r.groot, r.vlak, r._wacht["soort"]], [null, null, ""], "en alles is weer weg")
		await _weg()

## Een kind dat niets doet: Stip schrijft de letters en haalt de broden eruit. En een kind dat alleen maar tikt, overal: ook dat komt aan het eind.
func test_niets_en_alleen_tikken() -> void:
	for hoe: String in ["niets", "tikt", "zonder haast"]:
		var r := await _in_de_winkel()
		if hoe != "niets": Staat.vlag("bakken_bel")
		if hoe == "zonder haast": Staat.stel_in("haast", false)
		var lot := RandomNumberGenerator.new()
		lot.seed = 5
		var geleverd: Array = []
		var af := _start(r.bakken.bind({"bestellingen": ZES}))
		_spel(r).vlak.bezorgd.connect(func(b: Dictionary) -> void: geleverd.append(b["klant"]["wat"]))
		await _speel_door(r, af, func(_r: Regie, v: BakVlak) -> void:
			if hoe != "tikt" or lot.randf() > 0.2: return
			var p := Vector2(lot.randf() * v.size.x, lot.randf() * v.size.y)
			if is_instance_valid(r.vlak) and v.lap_vlak().has_point(p) and r.vlak._fase == "schrijft" and not r.vlak._pen: _tikje(r.vlak, p - v.lap_vlak().position)
			elif v.eind.is_empty(): v.tik(p))
		geleverd.sort()
		var alles := ZES.map(func(q: Array) -> String: return q[1])
		alles.sort()
		gelijk(geleverd, alles, "%s: iedereen kreeg zijn brood" % hoe)
		if hoe == "zonder haast": waar(not "oei_een_donkere" in _gezegd, "er werd niets donker")
		await _weg()

## Wie er komt: letters die thuis zijn, nooit twee naast elkaar die op elkaar lijken, en nooit een dier dat er niet is. Wat het kind weinig schreef gaat voor.
func test_wat_ze_willen() -> void:
	Hoofd.rust = false                                       # anders wordt er niet geschud
	for nr: int in [24, 25, 30, 35]:
		Staat.begin_opnieuw()
		Staat.begin_van(nr)
		for keer in 30:
			var b := Bakken.bestellingen()
			gelijk(b.size(), Bakken.RONDE, "zes klanten")
			for i in b.size():
				waar(Platen.dier(b[i][0], "rust", 3) != null, b[i][0] + " is getekend")
				if b[i].size() > 2:
					gelijk(i, b.size() - 1, "een woord komt als laatste")
					continue
				waar(Staat.is_thuis(b[i][1]), b[i][1] + " is thuis")
				if i > 0: waar(not Bakken._lijken(b[i][1], b[i - 1][1]), "%s naast %s" % [b[i][1], b[i - 1][1]])
	Staat.begin_van(24)
	for l: String in Staat.gegevens["thuis"]: if l != "miem": Staat.schreef(l, "hoofd")
	gelijk(Bakken.letters(1), ["miem"], "wat het nog niet schreef gaat voor")
	gelijk(Bakken.woord(), "choebz", "brood gaat voor")
	Hoofd.rust = true
	Staat.begin_van(3)
	gelijk(Bakken.woord(), "", "in het begin is er nog geen woord")

## Op elke maat past alles: de oven en het deeg zitten elkaar nooit in de weg, en alles is groot genoeg voor een vinger. Ook met twee ovens.
func test_het_past() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		for vakken in [1, 2]:
			var r := await _in_de_winkel(maat)
			_start(r.bakken.bind({"bestellingen": ZES, "opening": false, "vakken": vakken}))
			var v := _spel(r).vlak
			await _tot(func() -> bool: return v.klanten.size() == 2 and v.staat(v.klanten[1]) and is_instance_valid(r.vlak), "%s: twee klanten, en deeg" % maat)
			var vlak := v.get_global_rect()
			gelijk(v.ovens.size(), vakken, "zoveel ovens")
			for wat: String in v.vlakken():
				if wat == "bak:deeg": continue
				var q: Rect2 = v.vlakken()[wat]
				waar(vlak.encloses(q), "%s, %d: %s is helemaal te zien: %s" % [maat, vakken, wat, q])
				waar(q.size.x >= 48.0 and q.size.y >= 48.0, "%s, %d: %s is groot genoeg: %s" % [maat, vakken, wat, q.size])
				waar(not q.intersects(r.vlak.get_global_rect()), "%s, %d: %s ligt niet over het deeg" % [maat, vakken, wat])
			waar(r.vlak.size.x > 330.0 and r.vlak.size.y > 215.0, "%s: genoeg deeg om in te schrijven: %s" % [maat, r.vlak.size])
			waar(not v.vlakken()["bak:klant0"].intersects(v.vlakken()["bak:klant1"]), "de bordjes hangen los van elkaar")
			await _weg()

## Het vinkje, weglopen, en zomaar spelen vanuit de bakkerij: daarna is alles weer zoals het was.
func test_eruit() -> void:
	for hoe: String in ["vinkje", "deur"]:
		var r := await _in_de_winkel()
		var af := _start(r.bakken.bind({"bestellingen": ZES, "opening": false}))
		await _tot(func() -> bool: return is_instance_valid(r.vlak), "er ligt deeg")
		if hoe == "vinkje":
			(_spel(r).vlak.get_node("bakken_klaar") as Button).pressed.emit()
			await _tot(func() -> bool: return af[1], "het houdt op")
			gelijk([af[0], r.groot, r.vlak, r._wacht["soort"]], [true, null, null, ""], "alles is weg")
		await _weg()

func test_de_tweede_ronde_heeft_twee_ovens() -> void:
	var r := await _in_de_winkel()
	var af := _start(r.bakken.bind({"bestellingen": ZES.slice(0, 1), "opening": false}))
	var nog := [false]
	await _speel_door(r, af, func(_r: Regie, v: BakVlak) -> void:
		if not nog[0] and not v.eind.is_empty() and r._wacht["wat"] == "bakken_klaar":
			nog[0] = true
			v.tik(v._eind_vlak("bal").get_center() * PixelVak.PX)
			return
		if nog[0] and v.eind.is_empty() and not v.klanten.is_empty():
			gelijk(v.ovens.size(), 2, "twee ovens")
			_spel(r)._klaar = true
		else: _netjes(r, v))
	waar(nog[0], "er kwam een tweede ronde")
	await _weg()

## Een Control rekent zijn maat terug uit zijn randen, en dan scheelt het soms een honderdduizendste. Zet de winkel het deeg daarom elk beeld opnieuw neer, dan begint de letter ook elk beeld opnieuw,
## en komt er geen haal in. (Dat gebeurde in de browser.)
func test_het_deeg_ligt_stil() -> void:
	var r := await _in_de_winkel()
	_start(r.bakken.bind({"bestellingen": ZES, "opening": false}))
	await _tot(func() -> bool: return is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "er ligt deeg")
	var v := r.vlak
	v.size.x += 0.1
	v._neer(v._punt[0], 0)
	v._sleep(v._punt[mini(12, v._punt.size() - 1)])
	await beelden(3)
	waar(v._pen and v._lijnen.size() == 1, "de haal van het kind is er nog")
	await _weg()

## Een kind dat in de gleuf ook een streep dwars door de letter trekt krijgt een woord dat te lezen is: die streep staat niet op het brood.
func test_een_losse_streep_komt_niet_op_het_brood() -> void:
	var w := Woorden.woord("choebz")
	var s := Streken.leeg(w, {})
	for i: int in w["letters"].size():
		var teken := "%s_%s" % [w["letters"][i]["wie"], w["letters"][i]["vorm"]]
		var streep := PackedVector2Array([s.van_letter(i) * Vector2(-120, -160), s.van_letter(i) * Vector2(160, 140)])
		s.zet(i, [streep] + Array(Schrijver.romp(teken)).map(func(l: PackedVector2Array) -> PackedVector2Array: return s.van_letter(i) * l))
		Bakken.netjes(s, i, teken)
		waar(not s.lijnen[i].any(func(l: PackedVector2Array) -> bool: return streep[0] in l), "letter %d: zonder de streep" % i)
		gelijk(s.lijnen[i].size(), Schrijver.romp(teken).size(), "letter %d: zoveel streken als hij heeft" % i)
		gelijk(s.letters[i]["lichtjes"].size(), Schrijver.puntjes(teken).size(), "letter %d: en zijn lichtjes" % i)
	var netjes_ := BakBeeld.woord(s)
	waar(Schrijver.kader(netjes_["romp"]).size.y < 260.0, "het woord vult het brood: %s" % Schrijver.kader(netjes_["romp"]))
