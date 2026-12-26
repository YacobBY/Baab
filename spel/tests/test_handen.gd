# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Letters geven elkaar een hand (kern/regie/handen.gd), in echte tijd: een veeg, een veeg terug, een tik, niets, weg, draaien, rust, en wie links geen hand geeft.

const ALLE := ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"]
var r: Regie

func _toneel(nr := 7, maat := Vector2i(360, 640), al := false) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	Staat.nu = nr
	if al: Staat.gegevens["handen"] = [nr]
	r = load("res://kern/regie.gd").new()
	r.nummer = nr
	h.regie = r
	h.add_child(r)
	await r.begin("kade", {"staplek": "speler"})
	Staat.gegevens["thuis"] = ALLE.duplicate()
	r.paneel.leg()
	zinnen.clear()

func _loop(f: Callable) -> Array:
	var af := [false]
	var l := func() -> void:
		await f.call()
		af[0] = true
	l.call()
	return af

func _puntjes() -> Handen.Puntjes:
	for n: Node in r._boven.get_children(): if n is Handen.Puntjes and not n.is_queued_for_deletion(): return n
	return null

func _sleep(nr: int, p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = nr
	e.position = p
	_vp.push_input(e, true)

## Een vinger van a naar b, in een paar stapjes.
func _veeg(a: Vector2, b: Vector2) -> void:
	_vinger(0, a, true)
	for k in 5: _sleep(0, a.lerp(b, (k + 1) / 5.0))
	_vinger(0, b, false)

func _bord(woord: String, standen: Array) -> Bord:
	r.toon_bord(woord, standen)
	await _s(0.6)
	return r.bord

func test_een_veeg() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(768, 1024)]:
		for heen: bool in [true, false]:
			await _toneel(7, maat)
			var b := await _bord("banaat", ["kaal", "kaal", "goud", "goud"])
			_vaart(1.0)
			var begon := tijd
			var af := _loop(r.geeft_hand.bind(0))
			await _wacht(func() -> bool: return r._wacht["soort"] == "hand", "de puntjes")
			await _s(0.5)
			var g := b.gat_vlak()
			waar(g.size.x >= 30.0, "%s: er past een vinger in het gat: %s" % [maat, g])
			var punt := b.gat_punten()
			waar(punt.all(func(p: Vector2) -> bool: return g.has_point(p)) and punt[0].x > punt[1].x and punt[1].x > punt[2].x, "drie puntjes in het gat, van rechts naar links: %s in %s" % [punt, g])
			waar(Rect2(Vector2.ZERO, h.size).encloses(b.vak(0).merge(b.vak(3))) and b.get_global_rect().encloses(b.vak(0).merge(b.vak(3))), "%s: het woord blijft op het bord" % maat)
			var a := Vector2(g.end.x + 8.0, punt[1].y)
			var z := Vector2(g.position.x - 8.0, punt[1].y)
			_veeg(a if heen else z, z if heen else a)
			await _wacht(func() -> bool: return af[0], "ze houden elkaar vast")
			gelijk([r.handen().laatst, b.open(), r._wacht["soort"], _puntjes() == null or _puntjes()._op > 0.0], ["veeg", -1, "", true], "%s heen %s" % [maat, heen])
			waar(tijd - begon < 3.0, "dan gaat het meteen verder: %.1f" % (tijd - begon))
			gelijk([Staat.hand_gegeven(7), b.vak(0).position.x > b.vak(1).position.x], [true, true], "en het is onthouden")
			_vaart(SNEL)
			await _eind()

## Een tik is geen veeg, en een veeg ergens anders ook niet: dan zwaait zijn arm nog eens. Doet het kind niets, dan gaat het na vier tellen vanzelf.
func test_een_tik_en_niets() -> void:
	for tikt: bool in [true, false]:
		await _toneel()
		var b := await _bord("banaat", ["kaal", "kaal", "goud", "goud"])
		var af := _loop(r.geeft_hand.bind(1))
		await _wacht(func() -> bool: return r._wacht["soort"] == "hand", "de puntjes")
		_vaart(1.0)
		var begon := tijd
		if tikt:
			var m := b.gat_punten()[1]
			_vinger(0, m, true)
			_vinger(0, m, false)
			waar(b._wuif > 0.0 and b.open() == 1, "zijn arm zwaait, en ze staan nog los")
			var hoog := b.get_global_rect().position + Vector2(40, 16)
			_veeg(hoog, hoog + Vector2(60, 0))
			waar(b.open() == 1 and not _puntjes().raak, "naast de puntjes telt niet")
		_vaart(4.0)
		await _wacht(func() -> bool: return af[0], "vanzelf")
		waar(tijd - begon > 3.0 and tijd - begon < 6.0, "na vier tellen: %.1f" % (tijd - begon))
		gelijk([r.handen().laatst, b.open()], ["vanzelf", -1], "tikt %s" % tikt)
		_vaart(SNEL)
		await _eind()

## Links van een letter die niemand vasthoudt komen geen puntjes, en het verhaal wacht er niet. Veegt het kind daar toch, dan schudt hij zijn kop, ook als er niets gevraagd wordt.
func test_geen_hand() -> void:
	for q: Array in [["banaat", 2], ["daar", 0], ["daar", 1], ["noer", 1]]:
		await _toneel()
		var w := Woorden.woord(q[0])
		var b := await _bord(q[0], w["letters"].map(func(_l: Dictionary) -> String: return "goud"))
		var begon := tijd
		await r.geeft_hand(q[1])
		waar(tijd - begon < 0.5, "%s: het wacht nergens op" % q[0])
		gelijk([r.handen().laatst, b.open(), _puntjes()], ["geen", -1, null], "%s %d" % q)
		_vaart(1.0)
		var i: int = q[1]
		var y := b.vak(i).merge(b.vak(i + 1)).get_center().y
		_veeg(Vector2(b.vak(i).get_center().x, y), Vector2(b.vak(i + 1).get_center().x, y))
		waar(b._letters[i].schud > 0.0, "%s %d schudt zijn kop" % q)
		await _s(1.0)
		gelijk([b._letters[i].schud, b.open()], [0.0, -1], "en verder niets")
		_vaart(SNEL)
		await _eind()

## Alle letters: wie een vorm vooraan heeft geeft een hand, en de anderen nooit.
func test_wie_geeft_er_een_hand() -> void:
	await _toneel()
	for wie: String in ALLE:
		gelijk(Plekjes.geeft_hand(wie), not wie in ["alif", "raa", "waaw", "daal"], wie)
	await _eind()

## Draait het kind zijn toestel, dan houden ze elkaar meteen vast. En gaat het weg, dan blijft er niets hangen.
func test_draaien_en_weg() -> void:
	await _toneel()
	var b := await _bord("banaat", ["kaal", "kaal", "goud", "goud"])
	var af := _loop(r.geeft_hand.bind(0))
	await _wacht(func() -> bool: return r._wacht["soort"] == "hand", "de puntjes")
	_vp.size = Vector2i(640, 480)
	_vaart(1.0)
	var begon := tijd
	await _wacht(func() -> bool: return af[0], "gedraaid")
	waar(tijd - begon < 2.0 and b.open() < 0, "ze staan vast: %.1f" % (tijd - begon))
	_vaart(SNEL)
	await _eind()
	await _toneel()
	await _bord("banaat", ["kaal", "kaal", "goud", "goud"])
	af = _loop(r.geeft_hand.bind(0))
	await _wacht(func() -> bool: return r._wacht["soort"] == "hand", "de puntjes")
	h.stop_verhaal()
	await _s(1.0)
	waar(af[0], "weg is weg")
	await _eind()

## Kwam het kind terug nadat het de hand al gaf, dan gaat het vanzelf, met een klik. In de rust-stand ook.
func test_al_gedaan_en_rust() -> void:
	for rust: bool in [false, true]:
		await _toneel(7, Vector2i(360, 640), not rust)
		var b := await _bord("banaat", ["kaal", "kaal", "goud", "goud"])
		Hoofd.rust = rust
		var begon := tijd
		var af := _loop(r.geeft_hand.bind(0))
		await _wacht(func() -> bool: return af[0], "vanzelf")
		waar(tijd - begon < 2.0, "meteen: %.1f" % (tijd - begon))
		gelijk([r.handen().laatst, b.open(), _puntjes()], ["meteen", -1, null], "rust %s" % rust)
		Hoofd.rust = false
		await _eind()

## Een spel van voor de handen er waren: alles wat uit is telt als gedaan. Begint het kind een hoofdstukje van voren af aan, dan komt de hand weer.
func test_een_ouder_spel() -> void:
	await _toneel(1)
	Staat.gegevens.erase("handen")
	Staat.gegevens["klaar"] = [1, 2, 3]
	gelijk([1, 3, 7, 9].map(Staat.hand_gegeven), [true, true, false, false], "wat uit is")
	Staat.begin_van(3)
	gelijk([1, 3, 7].map(Staat.hand_gegeven), [true, false, false], "hoofdstukje 3 nog eens")
	Staat.geef_hand(3)
	Staat.geef_hand(7)
	var json: Dictionary = JSON.parse_string(JSON.stringify(Staat.gegevens))
	Staat.neem(json)
	gelijk([1, 3, 7, 9].map(Staat.hand_gegeven), [true, true, true, false], "en uit een bestand")
	await _eind()

## Onder de hand van het kind: het schrijft Alif, dan geeft Noen hem een hand, en dan pas zegt het bord "naa".
func test_naar_onder_de_hand() -> void:
	await _toneel(3)
	Staat.gegevens["thuis"] = ["baa", "alif", "noen", "raa"]
	var af := _loop(r.schrijf_bord.bind("naar", {"hulp": ["gleuf", "gleuf", "pijlen"], "zinnen": [["noen_smal"], ["noen_geeft_een_hand"], ["alif_geen_hand"]], "hand": [0]}))
	var bij := []
	await _wacht(func() -> bool:
		if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
		if r._wacht["soort"] == "hand" and bij.is_empty():
			bij.append("stuk_naa" in zinnen)
			var g := r.vlak.bord.gat_vlak()
			bij.append(r.vlak.get_global_rect().encloses(g) and g.size.x > 24.0)
		return af[0], "het bord is af")
	gelijk(bij, [false, true], "de hand komt voor naa, en in beeld")
	waar("stuk_naa" in zinnen, "en dan klinkt naa: %s" % [zinnen])
	await _eind()

## Op het bord van de poort staat Alif eerst nog los; en Baa verandert voor je ogen van los naar smal.
func test_zakt_in_het_woord() -> void:
	await _toneel(1)
	var b := await _bord("baab", ["dof", "dof", "dof"])
	var vormen := []
	var af := _loop(r.zakt_in_het_woord.bind("baa", 0, "eerste_maakt_zich_smal"))
	await _wacht(func() -> bool:
		for n: Node in r._boven.get_children(): if n is LetterWissel and not n.is_queued_for_deletion() and (vormen.is_empty() or vormen[-1] != n.vorm): vormen.append(n.vorm)
		return af[0], "hij staat erin")
	gelijk([vormen, b.letter_stand(0), zinnen], [["los", "begin"], "kaal", ["eerste_maakt_zich_smal"]], "eerst los, dan smal")
	await _eind()
