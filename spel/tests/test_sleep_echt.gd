# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De sleep in echte tijd, met een echte vinger: sturen, vangen, achteruit duwen, de golf, de staart, tikken, en wegtikken.

var r: Regie

func _op_zee(nr := 28, maat := Vector2i(360, 640)) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	r = load("res://kern/regie.gd").new()
	r.nummer = nr
	h.regie = r
	h.add_child(r)
	Staat.begin_van(nr)
	await r.begin("zee", {"staplek": "speler"})
	Zee.open_zee(r)
	zinnen.clear()
	_vaart(4.0)

func _zee() -> SleepZee: return r._zee_("sleep").zee
func _start(f: Callable) -> Array:
	var uit := [null, false]
	var loop := func() -> void:
		uit[0] = await f.call()
		uit[1] = true
	loop.call()
	return uit
func _scherm(p: Vector2) -> Vector2: return r.wereld.op_scherm(p)
func _schuif(p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = 1
	e.position = _scherm(p)
	_vp.push_input(e, true)

## De eerste haakt vanzelf aan; daarna wacht de walvis op het kind. Legt dat zijn vinger bij een bel, dan zwemt hij erheen.
func test_de_eerste_vanzelf_en_dan_het_kind() -> void:
	await _op_zee()
	var af := _start(r.sleep)
	await _wacht(func() -> bool: return _zee() != null and _zee().rij.size() == 1, "de eerste")
	gelijk(_zee().letters(), ["miem"], "die recht voor hem lag")
	await _s(2.0)
	gelijk([_zee().rij.size(), _zee().zelf], [1, false], "nu is het kind aan de beurt")
	for n in [2, 3]:
		var z := _zee()
		_vinger(1, _scherm(z.in_beeld(z.bellen[z.dichtstbij()]["p"]).clamp(Vector2(12, 200), Vector2(258, 330))), true)
		await _wacht(func() -> bool:
			if z.dichtstbij() >= 0 and z.rij.size() < n: _schuif(z.in_beeld(z.bellen[z.dichtstbij()]["p"]).clamp(Vector2(12, 200), Vector2(258, 330)))
			return z.rij.size() >= n, "nog een: %d" % n)
		_vinger(1, _scherm(Vector2(135, 260)), false)
		await _s(0.8)
	await _wacht(func() -> bool: return af[1], "na de golf gaat het verhaal verder")
	gelijk([af[0], is_instance_valid(r.groot)], [true, false], "klaar")
	waar(zinnen.count("klank_miem") >= 2, "bij het aanhaken en op de golf: %s" % [zinnen])
	await _eind()

## Doet het kind niets, dan zwemt de walvis er zelf langs; vaart het alleen rondjes, dan komen de bellen vanzelf. Het verhaal gaat altijd verder.
func test_niets_doen_en_rondjes_varen() -> void:
	for rondjes: bool in [false, true]:
		await _op_zee()
		_vaart(8.0)
		var af := _start(r.sleep)
		await _wacht(func() -> bool: return _zee() != null, "de zee")
		if rondjes:
			_vinger(1, _scherm(Vector2(150, 270)), true)
			await _wacht(func() -> bool:
				if af[1] or not is_instance_valid(_zee()): return true
				_schuif(_zee().in_beeld(_zee().boot) + Vector2(100, 0) + Vector2.from_angle(tijd * 4.0) * 26.0)
				return af[1], "rondjes")
			_vinger(1, _scherm(Vector2(150, 270)), false)
		await _wacht(func() -> bool: return af[1], "klaar")
		gelijk(af[0], true, "rondjes: %s" % rondjes)
		await _eind()

## Naar links: de boot gaat achteruit, de walvis blijft voor de boeg, en de letters blijven staan zoals ze stonden.
func test_achteruit() -> void:
	await _op_zee()
	_start(r.sleep_vrij)
	await _wacht(func() -> bool: return _zee() != null, "de zee")
	var z := _zee()
	z.bellen.clear()
	for l: String in ["miem", "ajn"]:
		z.leg_bel(l, z.walvis)
		await _wacht(func() -> bool: return z.rij.size() > 0 and z.rij[-1]["letter"] == l and z.rij[-1]["vlieg"] < 0.0, l + " hangt")
	await _s(1.0)
	var was := z.boot.x
	_vinger(1, _scherm(Vector2(20, 270)), true)
	for i in 12:
		await _s(0.1)
		waar(z.walvis.x > z.boot.x + SleepZee.HALF_BOOT and z.rij[1]["p"].x < z.rij[0]["p"].x and z.rij[0]["p"].x < z.boot.x, "walvis, boot, Miem, Ajn: van rechts naar links")
	_vinger(1, _scherm(Vector2(20, 270)), false)
	waar(z.boot.x < was - 30.0, "de boot ging achteruit: van %.0f naar %.0f" % [was, z.boot.x])
	waar(z._duwt or z._dier.naar_links, "en hij kijkt naar de boot")
	await _eind()

## Alles wat het kind doet geeft iets terug: een tik op het water, de walvis, het bootje en een letter. En het vinkje maakt er een eind aan.
func test_tikken_en_het_vinkje() -> void:
	await _op_zee()
	var af := _start(r.sleep_vrij)
	await _wacht(func() -> bool: return _zee() != null, "de zee")
	var z := _zee()
	z.bellen.clear()
	z.leg_bel("ajn", z.walvis)
	await _wacht(func() -> bool: return z.rij.size() == 1 and z.rij[0]["vlieg"] < 0.0, "Ajn hangt")
	await _s(1.5)
	var tikte := []
	z.getikt.connect(func(wat: String, _nr: int) -> void: tikte.append(wat))
	for p: Vector2 in [z.walvis - Vector2(4, 12), z.boot - Vector2(10, 20), z._vak(0).get_center()]:
		_tik(_scherm(z.in_beeld(p)))
		await _s(0.6)
	gelijk(tikte, ["walvis", "boot", "letter"], "ieder doet iets, ook met een duim op de rand")
	await _wacht(func() -> bool: return zinnen.count("klank_ajn") >= 2, "en Ajn zegt zijn klank nog eens")
	_tik(_scherm(Vector2(135, 330)))
	await _s(0.05)
	waar(not z._ringen.is_empty(), "een kringetje")
	_tik_midden(r.groot.get_node("toeter_klaar"))
	await _wacht(func() -> bool: return af[1], "het vinkje")
	gelijk([is_instance_valid(r.groot), r.les()], [false, false], "weg")
	await _eind()

## Vijf letters: de golf, dan de staart, en ze zitten weer in een bel, elk met plaats om zich heen. Bellen gaan opzij voor een volle sleep.
func test_vol_en_weer_los() -> void:
	await _op_zee()
	_start(r.sleep_vrij)
	await _wacht(func() -> bool: return _zee() != null, "de zee")
	var z := _zee()
	z.bellen.clear()
	var riep := []
	z.boven.connect(func(l: String, _n: int) -> void: riep.append(l))
	for l: String in Sleep.LETTERS.slice(0, 5):
		z.leg_bel(l, z.walvis)
		await _wacht(func() -> bool: return z.rij.size() > 0 and z.rij[-1]["letter"] == l and z.rij[-1]["vlieg"] < 0.0, l + " hangt")
	z.leg_bel("alif", z.rij[2]["p"] + Vector2(0, 4))
	await _wacht(func() -> bool: return riep.size() == 5, "de golf")
	gelijk(riep, Sleep.LETTERS.slice(0, 5), "van voren naar achteren")
	waar(not Rect2(z._vak(2)).grow(2.0).has_point(z.bellen[-1]["p"] - Vector2(0, 24)), "de bel ging opzij")
	await _wacht(func() -> bool: return z.bezig == "gooit", "de staart")
	await _wacht(func() -> bool: return z.rij.is_empty() and z.bezig == "", "en ze drijven weer")
	gelijk(z.bellen.size(), 6, "allemaal")
	for i in 6: for k in range(i + 1, 6): waar(z.bellen[i]["p"].distance_to(z.bellen[k]["p"]) > 22.0, "%d en %d niet over elkaar" % [i, k])
	await _eind()

## Uitgespeeld: twintig tellen niets, en het is klaar. En draait het kind zijn toestel, dan blijft alles in beeld.
func test_uitgespeeld_en_draaien() -> void:
	await _op_zee()
	_vaart(8.0)
	var af := _start(r.sleep_vrij)
	await _wacht(func() -> bool: return _zee() != null, "de zee")
	_vp.size = Vector2i(480, 640)
	await _s(1.0)
	var z := _zee()
	waar(z.walvis.y <= z.laagst() and z.walvis.y >= z.hoogst() and _scherm(z.in_beeld(z.walvis)).y < r.paneel.position.y, "de walvis is in beeld")
	await _wacht(func() -> bool: return af[1], "vanzelf klaar")
	await _eind()

## Zolang het kind vaart, naar schelpen luistert of een straal vasthoudt is het verhaal niet blijven steken, ook als er heel lang niemand praat (wachten.gd breekt anders na 25 tellen af).
func test_lang_stil_varen_mag() -> void:
	await _op_zee()
	gelijk(r.wachten._leeft(), false, "er gebeurt niets")
	for q: Array in [[r.sleep, r.sleep_weg], [r.schelpen, r.schelpen_weg]]:
		_start(q[0])
		await _s(3.0)
		await _wacht(func() -> bool: return r._spreekt == "" and not Geluid.praat(), "stil")
		waar(is_instance_valid(r.groot) and r.wachten._leeft(), "hij speelt")
		q[1].call()
		await _wacht(func() -> bool: return r._spreekt == "" and not Geluid.praat(), "stil")
		gelijk(r.wachten._leeft(), false, "en nu niet meer")
	await _eind()

## Na de les mag het kind doorvaren. Een speler wist dat niet: Stip zei niets meer, elke golf telde als spelen, en zo zat hij er ruim twee minuten. Nu zegt ze nog eens dat hij mag sturen, er komen
## geen golven als er niemand stuurt, en na twintig tellen gaat het verhaal verder.
func test_doorvaren_en_niets_doen() -> void:
	await _op_zee()
	_vaart(8.0)
	var af := _start(r.sleep.bind({"door": true, "zinnen": ["jij_mag_sturen"], "hand": ["ze_geven_elkaar_een_hand"]}))
	await _wacht(func() -> bool: return _zee() != null and _zee().rij.size() == 1, "de eerste")
	await _s(0.3)
	_vinger(1, _scherm(Vector2(200, 260)), true)
	await _s(0.2)
	_vinger(1, _scherm(Vector2(200, 260)), false)      # het stuurde een keer, en dan niets meer
	await _wacht(func() -> bool: return r._wacht["wat"] == "toeter_klaar", "het vinkje")
	var zei := zinnen.count("jij_mag_sturen")
	var toen := Time.get_ticks_msec()
	await _wacht(func() -> bool: return zinnen.count("jij_mag_sturen") > zei, "Stip zegt nog eens dat het mag sturen")
	await _wacht(func() -> bool: return af[1], "en het verhaal gaat vanzelf verder")
	var s := (Time.get_ticks_msec() - toen) / 1000.0 * 8.0
	waar(s < 55.0, "binnen een minuut: %.0f s" % s)
	gelijk(zinnen.count("jij_mag_sturen"), zei + 1, "een keer")
	await _eind()
