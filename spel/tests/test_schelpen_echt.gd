# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De schelpen en de straal in echte tijd, met een echte vinger: tikken, slepen, de slappe lach, een parel, en een straal die meebuigt.

var r: Regie

func _bij_zee(nr := 27) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true})
	r = load("res://kern/regie.gd").new()
	r.nummer = nr
	h.regie = r
	h.add_child(r)
	Staat.begin_van(nr)
	await r.begin("zee", {"staplek": "speler"})
	zinnen.clear()
	_vaart(4.0)

func _vlak() -> SchelpVlak: return r._zee_("schelpen").vlak
func _start(f: Callable) -> Array:
	var uit := [null, false]
	var loop := func() -> void:
		uit[0] = await f.call()
		uit[1] = true
	loop.call()
	return uit
func _waar(i: int) -> Vector2: return _vlak().vlak_van(i).get_center()
func _sleep(van: Vector2, naar: Vector2) -> void:
	_vinger(1, van, true)
	for k in 12:
		var e := InputEventScreenDrag.new()
		e.index = 1
		e.position = van.lerp(naar, (k + 1) / 12.0)
		_vp.push_input(e, true)
		await _s(0.03)
	_vinger(1, naar, false)
func _wie(wat: String, niet := -1) -> int:
	for i in _vlak().schelpen.size(): if _vlak().schelpen[i]["wat"] == wat and i != niet and not _vlak().schelpen[i]["af"]: return i
	return -1

func test_luisteren_en_leggen() -> void:
	await _bij_zee()
	var af := _start(r.schelpen.bind({"blijft": true}))
	await _wacht(func() -> bool: return r._wacht["wat"] == "schelp", "de golf spoelde ze aan")
	var v := _vlak()
	gelijk(v.schelpen.size(), 4, "vier")
	_tik(_waar(_wie("haa")))
	await _wacht(func() -> bool: return "klank_haa" in zinnen, "een tik: hij fluistert")
	waar(v._wolkjes.size() > 6, "en je ziet lucht")
	await _s(1.6)
	waar(v.schelpen.all(func(s: Dictionary) -> bool: return s["open"] < 0.1), "daarna is hij weer dicht")
	gelijk(v.keer, 0, "luisteren telt nergens voor")
	await _sleep(_waar(_wie("haa")), _waar(_wie("haa_dik")))
	await _wacht(func() -> bool: return v.schelpen.any(func(s: Dictionary) -> bool: return s["lacht"] > 0.0), "twee andere: de slappe lach")
	waar(zinnen.count("klank_haa") >= 2 and zinnen.count("klank_haa_dik") >= 1, "ze fluisterden om de beurt: %s" % [zinnen])
	gelijk([v.keer, v.in_de_pot.size(), af[1]], [1, 0, false], "ze liggen gewoon naast elkaar")
	await _wacht(func() -> bool: return not v.bezig(), "uitgelachen")
	var a := _wie("haa")
	await _sleep(_waar(a), _waar(_wie("haa", a)))
	await _wacht(func() -> bool: return v.in_de_pot == ["haa"], "twee dezelfde: een parel in de pot")
	await _wacht(func() -> bool: return af[1], "na twee keer gaat het verhaal verder")
	gelijk(af[0], true, "klaar")
	r.schelpen_weg()
	await _eind()

## Pakt het kind er een terwijl er twee fluisteren, dan houden die op. Sleept het een schelp zomaar ergens heen, dan blijft hij daar, en zegt hij wat erin zit.
func test_ertussendoor() -> void:
	await _bij_zee()
	_start(r.schelpen_vrij)
	await _wacht(func() -> bool: return _vlak() != null and _vlak().schelpen.size() == 6 and not _vlak().bezig(), "zes")
	var v := _vlak()
	var a: int = v.schelpen.find_custom(func(s: Dictionary) -> bool: return s["wat"] in Schelpen.GRAPJES)
	_tik(_waar(a))
	await _s(0.3)
	waar(v.schelpen[a]["open"] > 0.1 and v._straks.size() > 0, "een grapje")
	_vinger(1, _waar((a + 1) % 6), true)
	await _s(0.1)
	gelijk(v._straks.size(), 0, "een andere schelp vast: het vorige houdt op")
	_vinger(1, _waar((a + 1) % 6), false)
	await _s(1.5)
	var p := v.global_position + Vector2(v.size.x * 0.5, v.size.y * 0.76)
	for i in v.schelpen.size(): v.schelpen[i]["p"] = [Vector2(35, 50), Vector2(110, 50), Vector2(190, 50), Vector2(35, 120), Vector2(110, 120), Vector2(200, 110)][i]
	await _sleep(_waar(4), p)
	waar(v.schelpen[4]["p"].distance_to((p - v.global_position) / PixelVak.PX) < 24.0, "hij blijft waar je hem loslaat")
	_tik_midden(v.get_node("toeter_klaar"))
	await _wacht(func() -> bool: return not is_instance_valid(r.groot), "het vinkje")
	await _eind()

## Een kind dat meteen weer sleept, elke keer dezelfde twee: na twee keer gaat het verhaal toch verder.
func test_maar_door_blijven_slepen() -> void:
	await _bij_zee()
	var af := _start(r.schelpen.bind({"blijft": true}))
	await _wacht(func() -> bool: return r._wacht["wat"] == "schelp", "de golf spoelde ze aan")
	var a := _wie("haa")
	var b := _wie("haa_dik")
	for k in 14:
		if af[1]: break
		await _sleep(_waar(a), _waar(b))
		await _s(0.5)
	gelijk([af[0], af[1]], [true, true], "klaar, met %d keer slepen" % _vlak().keer)
	await _eind()

func test_de_straal_buigt_mee() -> void:
	await _bij_zee(30)
	r.kade["straal"] = {"van": [120, 240], "hoog": 130, "bak": [120, 262, 20]}
	var nat := [0]
	var af := _start(r.straal.bind({"bij": func(_p: Vector2) -> void: nat[0] += 1}))
	await _wacht(func() -> bool: return r._wacht["wat"] == "straal", "hij spuit")
	var b: StraalBeeld = r._zee_("straal").beeld
	_vinger(1, r.wereld.op_scherm(Vector2(120, 160)), true)
	for k in 30:
		var e := InputEventScreenDrag.new()
		e.index = 1
		e.position = r.wereld.op_scherm(Vector2(120 + 80 * sin(k * 0.9), 150))
		_vp.push_input(e, true)
		await _s(0.12)
	waar(absf(b.top().x - 120.0) > 8.0 or b.regenboog > 0.0, "hij gaat mee")
	waar(b.regenboog > 0.1, "en als je zwaait staat er een regenboog in")
	waar(nat[0] > 3, "de plek hoort waar het water neerkomt")
	gelijk(af[1], false, "zolang het kind stuurt wacht het verhaal")
	_vinger(1, r.wereld.op_scherm(Vector2(120, 150)), false)
	await _wacht(func() -> bool: return af[1], "los: het verhaal gaat verder")
	await _s(2.0)
	waar(absf(b.top().x - 120.0) < 6.0, "en hij plenst weer recht omhoog")
	await _eind()

## Een kind dat helemaal niets doet hoort eerst Stip, en dan pas komt de golf.
func test_eerst_stip_en_dan_de_golf() -> void:
	await _bij_zee()
	var af := _start(r.schelpen.bind({"hints": ["hint_een_bij_je_oor"], "blijft": true}))
	await _wacht(func() -> bool: return "hint_een_bij_je_oor" in zinnen, "Stip zegt waar je kunt luisteren")
	waar(not af[1] and r._zee_("schelpen").vlak.in_de_pot.is_empty(), "en er is nog niets vanzelf gegaan")
	await _wacht(func() -> bool: return af[1], "en dan de golf")
	gelijk(r._zee_("schelpen").vlak.in_de_pot.size(), 1, "met een parel")
	r.schelpen_weg()
	await _eind()
