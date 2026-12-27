# SPDX-License-Identifier: GPL-3.0-or-later
extends Broodproef
## Strooien en schrijven in het deeg (kern/regie/strooien.gd, ui/strooivlak.gd, ui/deegbrood.gd): wie het wordt, wat er naast wat ligt, en elk soort kind.

func _vlak(r: Regie) -> StrooiVlak: return r.groot as StrooiVlak if is_instance_valid(r.groot) and r.groot is StrooiVlak and not r.groot.is_queued_for_deletion() else null

func _los_vlak(maat := Vector2(344, 352)) -> StrooiVlak:
	Hoofd.rust = true
	var v := StrooiVlak.new()
	v.size = maat
	v.kent = Staat.BEGIN[25]["thuis"] + ["marboeta"]
	boom().root.add_child(v)
	return v

## De tabel uit docs/VERHAAL-5.md, met een nagemaakte hand die de bolletjes er steeds een stuk naast laat vallen.
func test_wie_het_wordt() -> void:
	const TABEL := {"kop": ["slaapt", "chaa", "", "", "djiem", ""], "sprong": ["daal", "dhaal", "", "", "", ""], "glijbaan": ["raa", "zaaj", "", "", "", ""], "boot": ["slaapt", "", "taa", "thaa", "baa", ""],
		"hobbels": ["sien", "", "", "sjien", "", ""], "rondje": ["haa", "", "marboeta", "", "", ""], "slurf": ["slaapt", "faa", "qaaf", "", "", ""]}
	var lot := RandomNumberGenerator.new()
	lot.seed = 4
	for vorm: String in TABEL:
		var k := Schrijver.kader(Schrijver.romp(StrooiVlak.VORM[vorm] + "_los"))
		var laag := k.size.y * (0.12 if vorm == "kop" else 0.5)      # in zijn buik; bij de anderen eronder
		for s: float in [0.6, 0.85, 1.3]: for keer in 12:
			var gooi := func(n: int, y: float) -> Array: return range(n).map(func(i: int) -> Vector2: return Vector2((i - (n - 1) * 0.5) * 24.0 + lot.randf_range(-9, 9), y + lot.randf_range(-7, 7)) * s)
			var boven := -k.size.y * 0.5 - 24.0
			var onder: float = laag if vorm == "kop" else k.size.y * 0.5 + 24.0
			for n in 4: gelijk(StrooiVlak.wie_wordt(vorm, gooi.call(n, boven), s), TABEL[vorm][n], "%s, %d boven" % [vorm, n])
			gelijk(StrooiVlak.wie_wordt(vorm, gooi.call(1, onder), s), TABEL[vorm][4], "%s, een eronder" % vorm)
			gelijk(StrooiVlak.wie_wordt(vorm, gooi.call(1, onder) + gooi.call(1, boven), s), TABEL[vorm][5], "%s, een boven en een eronder" % vorm)

## Vlak onder de bovenste streep van de kop is ook in zijn buik: hier vroeg niemand om Chaa, dus telt wat er ligt.
func test_vlak_onder_de_streep() -> void:
	var streep := -Schrijver.kader(Schrijver.romp("chaa_los")).size.y * 0.5      # hier loopt hij
	for x: float in [-30.0, 0.0, 30.0]: for erbij: Array in [[-6.0, "chaa"], [10.0, "djiem"]]: gelijk(StrooiVlak.wie_wordt("kop", [Vector2(x, streep + erbij[0])], 1.0), erbij[1], "%d van de streep" % erbij[0])

## Elke plaat mag gezien worden: naast elkaar staat er met geen enkel lichtje iets naars. De slurf en het rondje komen pas na hun eigen les.
func test_wat_er_op_de_plaat_ligt() -> void:
	for nr: int in [24, 25]:
		Staat.begin_van(nr)
		var vormen := Strooien.vormen()
		gelijk(["slurf" in vormen, "rondje" in vormen], [nr == 25, nr == 25], "hoofdstukje %d" % nr)
		var vorige := []
		var gezien := {}
		for i in 200:
			var p := Strooien.kies(vorige)
			gelijk(p.size(), 3, "drie stukken deeg")
			for k in 2: waar(p[k + 1] in Woorden.deeg(p[k])["naast"], "%s mag naast %s" % [p[k + 1], p[k]])
			for v: String in p:
				waar(v in vormen, v + " mag al")
				gezien[v] = true
			vorige = p
		gelijk(gezien.size(), vormen.size(), "elke vorm komt een keer")
	for k in 2: waar(Strooien.EERSTE[k + 1] in Woorden.deeg(Strooien.EERSTE[k])["naast"], "de eerste plaat ook")

## Slepen uit het potje, tikken op het deeg, een bolletje eraf tikken, en er een verleggen. Hoogstens drie op een stuk.
func test_bolletjes() -> void:
	for maat: Vector2 in [Vector2(344, 352), Vector2(344, 270), Vector2(440, 330), Vector2(560, 560)]:
		var v := _los_vlak(maat)
		v.leg(["glijbaan", "sprong", "kop"])
		await beelden()
		_duw(v, v.potje_vlak().get_center())
		_sleep_naar(v, v.stuk_midden(0) + Vector2(0, -20))
		_los(v, v.stuk_midden(0) + Vector2(0, -20))
		gelijk(range(3).map(v.ballen), [1, 0, 0], "%s: gesleept naar het rechter stuk" % maat)
		_tik(v, v.stuk_midden(2) + Vector2(0, -40))
		gelijk(range(3).map(v.ballen), [1, 0, 1], "een tik erbij")
		_tik(v, v.stuk_midden(2) + v._stukken[2]["ballen"][0])
		gelijk(range(3).map(v.ballen), [1, 0, 0], "een tik erop, en hij rolt terug")
		_duw(v, v.stuk_midden(0) + v._stukken[0]["ballen"][0])
		_sleep_naar(v, v.stuk_midden(1))
		_los(v, v.stuk_midden(1))
		gelijk(range(3).map(v.ballen), [0, 1, 0], "verlegd naar zijn buurman")
		for i in 6: v.strooi(v.stuk_midden(1) + Vector2(0, -50))
		gelijk(v.ballen(1), 3, "drie is genoeg")
		var p: Array = v._stukken[1]["ballen"]
		for a in 3: for b in a: waar(p[a].distance_to(p[b]) > 11.0, "ze liggen naast elkaar, zo zie je hoeveel het er zijn: %s" % [p])
		_duw(v, v.potje_vlak().get_center())
		_sleep_naar(v, Vector2(20, 20))
		_los(v, Vector2(20, 20))
		gelijk(v.hoeveel(), 3, "naast de plaat: terug in het potje")
		for r: Rect2 in [v.potje_vlak(), v.schep_vlak(), v.oven_vlak()]: waar(r.size.x >= 48.0 and r.size.y >= 44.0 and Rect2(Vector2.ZERO, v.size).encloses(r), "%s: %s past, en is groot genoeg" % [maat, r])
		for i in 3: waar(v._vak(i).size.x >= 48.0 and v.plaat_vlak().encloses(Rect2(v.stuk_midden(i) - v._stukken[i]["deeg"].vlak().size * 0.5, v._stukken[i]["deeg"].vlak().size)), "het deeg ligt op de plaat")
		v.free()
	Hoofd.rust = false

## De schep, de oven, of een duw omhoog: de plaat gaat de oven in. Alles springt eruit, van rechts naar links, en wat geen letter is wordt een grappig broodje.
func test_bakken() -> void:
	for hoe: String in ["schep", "oven", "duw"]:
		var v := _los_vlak()
		var riep := []
		var uit := [[]]
		v.zegt = func(wie: String, _b: Node2D) -> void: riep.append(wie)
		v.gebakken.connect(func(w: Array) -> void: uit[0] = w)
		v.leg(["glijbaan", "sprong", "kop"])
		v.strooi(v.stuk_midden(0) + Vector2(0, -55))
		for x: int in [-10, 10]: v.strooi(v.stuk_midden(1) + Vector2(x, -55))
		if hoe == "duw":
			_duw(v, v.plaat_vlak().get_center() + Vector2(0, 40))
			_sleep_naar(v, v.plaat_vlak().get_center() - Vector2(0, 40))
		else: _tik(v, (v.schep_vlak() if hoe == "schep" else v.oven_vlak()).get_center())
		await beelden(4)
		gelijk([riep, uit[0]], [["zaaj", "krab", "slaapt"], ["zaaj", "krab", "slaapt"]], hoe)
		gelijk(v._plank.size(), 3, "en ze staan op de plank")
		v.leg(["hobbels", "boot", "kop"])
		v.bak()
		await beelden(4)
		gelijk(v._plank.map(func(b: Node2D) -> String: return b.get_meta("wie")), ["sien", "slaapt", "slaapt"], "de nieuwste blijven")
		for b: DeegBrood in v._plank:
			var om := Rect2(b.position - b.vlak().size * b.scale * 0.5, b.vlak().size * b.scale)
			waar(om.position.x > v.oven_vlak().end.x and om.end.x < v.size.x and om.position.y > 0.0 and om.end.y <= v.plank_y() + 1.0, "ze staan er helemaal op: %s" % om)
		v.free()
	Hoofd.rust = false

## Een letter die het kind nog niet kent: die slaapt nog.
func test_een_letter_van_later() -> void:
	var v := _los_vlak()
	var riep := []
	v.zegt = func(wie: String, _b: Node2D) -> void: riep.append(wie)
	v.leg(["slurf"])
	for x: int in [-12, 12]: v.strooi(v.stuk_midden(0) + Vector2(x, -60))
	v.bak()
	await beelden(3)
	gelijk(riep, ["later"], "Qaaf komt in verhaal 6")
	v.free()
	Hoofd.rust = false

func test_elk_broodje_heeft_een_vorm() -> void:
	Hoofd.rust = true
	for g: String in DeegBrood.GRAPPEN: for n in 3:
		var b := DeegBrood.grap(g, n + 1, 60.0)
		gelijk(b._punten.size(), n + 1, "%s met %d lichtjes" % [g, n + 1])
		waar(b.vlak().size.x > 40.0 and b.vlak().size.x < 90.0, "%s is ongeveer zo groot als een letter: %s" % [g, b.vlak()])
		for a in n + 1: for c in a: waar(b._punten[a].distance_to(b._punten[c]) > 5.0, "de lichtjes liggen los van elkaar")
		b.free()
	Hoofd.rust = false

# ------------------------------------------------------------------ met de regie

func test_in_het_verhaal() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var r := await _op("winkeltje", maat, 24)
		var telt := []
		var af := _start(r.bakplaat.bind({"bij": func(nr: int, wie: String) -> void: telt.append([nr, wie])}))
		await _tot(func() -> bool: return _vlak(r) != null and r._wacht["wat"] == "bakplaat", "de bakplaat ligt er")
		waar(r.les() and Rect2(Vector2.ZERO, r.wereld.size).encloses(_vlak(r).get_global_rect()), "helemaal in beeld")
		_vlak(r).strooi(_vlak(r).stuk_midden(2) + Vector2(0, 14))
		_vlak(r).strooi(_vlak(r).stuk_midden(1) + Vector2(0, -56))
		await _tot(func() -> bool: return r._wacht["wat"] == "schep", "en nu de schep")
		_vlak(r).bak()
		await _tot(func() -> bool: return telt.size() == 3, "drie broden")
		gelijk(telt, [[1, "raa"], [2, "dhaal"], [3, "djiem"]], "wie het werd")
		waar("naam_djiem" in _gezegd and "klank_djiem" in _gezegd, "hij zegt wie hij is: %s" % [_gezegd])
		await _tot(func() -> bool: return _vlak(r) != null and _vlak(r).has_node("toeter_klaar"), "en nu mag het zo lang het wil")
		(_vlak(r).get_node("toeter_klaar") as BaseButton).pressed.emit()
		await _tot(func() -> bool: return af[1], "het vinkje: verder")
		gelijk([af[0], r.groot, r._wacht["soort"]], [true, null, ""], "en de plaat is weg")
		await _weg()

## Strooit het kind niets, dan doet de bakker het, met haar ogen dicht. Er komt een krab uit, en het verhaal gaat verder.
func test_wie_niets_doet() -> void:
	var r := await _op("winkeltje", Vector2i(360, 640), 24)
	var telt := []
	var af := _start(r.bakplaat.bind({"bij": func(_nr: int, wie: String) -> void: telt.append(wie)}))
	await _tot(func() -> bool: return af[1], "vanzelf", 3000)
	gelijk([af[0], telt], [true, ["raa", "daal", "krab"]], "de bakker strooide")
	await _weg()

func test_vrij() -> void:
	var r := await _op("winkeltje")
	var af := _start(r.bakplaat_vrij)
	for i in 3:
		await _tot(func() -> bool: return _vlak(r) != null and _vlak(r)._fase == "strooit" and _vlak(r).gebakken_platen == i, "een nieuwe plaat")
		_vlak(r).strooi(_vlak(r).stuk_midden(i) + Vector2(0, -55))
		_vlak(r).bak()
	await _tot(func() -> bool: return af[1], "doet het niets meer, dan is het weg", 3000)
	gelijk([r.groot, r._wacht["soort"]], [null, ""], "en niemand wacht")
	af = _start(r.bakplaat_vrij)
	await _tot(func() -> bool: return _vlak(r) != null, "en het mag meteen weer")
	Hoofd.nu.stop_verhaal()
	await beelden(3)
	waar(af[1] or r.gestopt, "weglopen mag")
	ruim_op()

## Schrijven in het deeg, met de nagemaakte kinderhand: het brood heeft de vorm van het kind, en staat voor het raam.
func test_schrijven_in_het_deeg() -> void:
	for hulp: String in ["gleuf", "pijlen", "hoofd"]:
		var r := await _op("winkeltje", Vector2i(360, 640), 24)
		gelijk(await _kind(r, r.bak.bind("dhaal", hulp, {})), "dhaal", hulp)
		var b: Array = Strooien._bewaard()
		gelijk([b.size(), b[0]["wie"], b[0]["lijnen"].size() >= 2], [1, "dhaal", true], "bewaard, met de streken van het kind")
		gelijk(r.groot, null, "en alles is weer dicht")
		await _weg()

## Er staan er vier. Een nieuwe komt op de plaats van de oudste, en er ligt een rond broodje tussen elke twee.
func test_vier_voor_het_raam() -> void:
	var r := await _op("winkeltje")
	for l: String in ["baa", "chaa", "sien", "faa", "zaaj", "djiem"]: r.oven()._bewaar_brood(l, [])
	gelijk(Strooien._bewaard().map(func(q: Dictionary) -> String: return q["wie"]), ["zaaj", "djiem", "sien", "faa"], "de oudste maken plaats")
	r.zet_broden()
	var staat: Array = r.oven()._voor_het_raam.filter(func(n: Node) -> bool: return n is DeegBrood)
	gelijk([staat.size(), r.oven()._voor_het_raam.filter(func(n: Node) -> bool: return n is Sprite2D).size()], [4, 3], "vier letters, en drie ronde ertussen")
	for i in 4:
		var om := Rect2(staat[i].position - staat[i].vlak().size * staat[i].scale * 0.5, staat[i].vlak().size * staat[i].scale)
		waar(absf(om.end.y - Bergplekken.BRODEN[i][1]) < 1.5 and om.size.y <= Bergplekken.BRODEN[i][2] + 0.5, "hij staat op de plank: %s" % om)
	Staat.gegevens["broden"] = [{"wie": "bestaatniet", "lijnen": []}, "rommel", {"wie": "baa"}]
	r.zet_broden()
	gelijk(Strooien._bewaard(), [], "wat niet klopt telt niet mee")
	await _weg()

func test_deeg_vrij() -> void:
	var r := await _op("winkeltje")
	var af := _start(r.bak_vrij)
	await _tot(func() -> bool: return r.vlak != null and _mag(r.vlak), "een lege lap")
	await _tot(func() -> bool: return "schrijf_er_een_letter_op" in _gezegd, "en Stip zegt wat het kind ermee kan")
	_streek(r.vlak, "chaa_los")
	await _tot(func() -> bool: return af[1], "gebakken", 3000)
	gelijk(Strooien._bewaard().map(func(q: Dictionary) -> String: return q["wie"]), ["chaa"], "elke letter die het kind kent")
	await _weg()

## Een speler die het spel niet kende tikte op het potje, en er gebeurde niets. Nu wipt er een bolletje uit, tot boven het deeg, en het rolt terug: er ligt nog niets.
func test_een_tik_op_het_potje() -> void:
	await hoofd()
	var v := StrooiVlak.new()
	v.size = Vector2(344, 352)
	_vp.add_child(v)
	v.leg(Strooien.EERSTE)
	Hoofd.rust = false
	v._neer(v.potje_vlak().get_center())
	v._op(v.potje_vlak().get_center())
	gelijk([v._los.size(), v.hoeveel()], [2, 0], "heen en terug, en er ligt niets op het deeg")
	waar(v.plaat_vlak().has_point(v._los[0]["naar"]), "het komt tot boven de plaat")
	Hoofd.rust = true
	v.free()
	ruim_op()
