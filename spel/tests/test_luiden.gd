# SPDX-License-Identifier: GPL-3.0-or-later
extends Broodproef
## Luiden (kern/regie/luiden.gd en ui/luidspel.gd): kort en lang, de berg die het naluidt, een andere letter op de bel, en een kind dat niets doet.

const DT := 0.05

## De bel zonder regie, met een klok die de proef zelf vooruit zet.
func _bel(g: Dictionary = Bergplekken.LUIDEN) -> LuidSpel:
	Hoofd.rust = false
	var s := LuidSpel.van(g)
	boom().root.add_child(s)
	s.set_process(false)
	return s
func _s(s: LuidSpel, tellen: float) -> void: for i in roundi(tellen / DT): s._process(DT)
func _hoort(s: LuidSpel) -> Array:
	var uit := []
	s.klinkt.connect(func(bel: int, lang: bool, wie: String) -> void: uit.append([wie, bel, "lang" if lang else "kort"]))
	return uit

## Loslaten voor de halve tel is kort. Blijven trekken is lang, en die begint terwijl het kind nog trekt; loslaten geeft er geen tweede.
func test_kort_en_lang() -> void:
	var s := _bel()
	var uit := _hoort(s)
	for tel: float in [0.05, 0.2, 0.4]:
		s.druk(0)
		_s(s, tel)
		gelijk(uit.size(), 0, "zolang hij trekt is het nog niet kort")
		s.los()
		gelijk(uit.pop_back(), ["kind", 0, "kort"], "%.2f s is kort" % tel)
		waar(not s.bellen[0]["alif"], "zonder Alif")
	s.druk(0)
	_s(s, 0.65)
	gelijk(uit.pop_back(), ["kind", 0, "lang"], "na een halve tel is het lang, met zijn hand er nog aan")
	waar(s.bellen[0]["alif"] and s.bellen[0]["vast"], "Alif staat op de bel, en die blijft hangen")
	_s(s, 3.0)
	s.los()
	gelijk(uit, [], "loslaten klinkt niet nog eens")
	waar(not s.bellen[0]["alif"], "en Alif springt er weer af")
	s.free()

## Is het twee tellen stil, dan luidt de berg na wat het kind deed: precies zoveel, precies zo kort en zo lang, hoogstens de laatste vier.
func test_de_berg_doet_het_na() -> void:
	for rij: Array in [[0], [1], [0, 1], [1, 1, 0], [0, 0, 1, 0], [1, 0, 0, 1, 0, 0]]:
		var s := _bel()
		var uit := _hoort(s)
		for l: int in rij:
			s.druk(0)
			_s(s, 0.8 if l == 1 else 0.1)
			s.los()
			_s(s, 0.4)
		uit.clear()
		_s(s, 1.2)
		gelijk(uit, [], "%s: eerst is het stil" % [rij])
		_s(s, 7.0)
		gelijk(uit.slice(0, mini(4, rij.size())), rij.slice(-4).map(func(l: int) -> Array: return ["berg", 0, "lang" if l == 1 else "kort"]), "%s: de berg" % [rij])
		s.free()

func test_de_berg_houdt_het_ritme() -> void:
	var uit := LuidSpel.onthoud([{"bel": 0, "lang": false, "t": 0.0}, {"bel": 0, "lang": false, "t": 0.1}, {"bel": 0, "lang": true, "t": 1.0}, {"bel": 0, "lang": false, "t": 9.0}])
	gelijk(uit.map(func(q: Dictionary) -> float: return snappedf(q["t"], 0.01)), [0.0, 0.45, 1.35, 2.85], "niet zo vlug dat je het niet hoort, en niet zo traag dat je het vergeet")

## Daarna begint de berg zelf iets. Doet het kind het precies na, dan vliegen de duiven door de bel; doet het iets anders, dan doet de berg dat na. Fout bestaat niet.
func test_de_berg_begint() -> void:
	for precies: bool in [true, false]:
		var s := _bel()
		var uit := _hoort(s)
		var feest := [0]
		s.feest.connect(func() -> void: feest[0] += 1)
		s.druk(0)
		s.los()
		_s(s, 2.6)
		uit.clear()
		_s(s, 9.0)
		var rij: Array = uit.map(func(q: Array) -> int: return int(q[2] == "lang"))
		waar(rij in LuidSpel.DEUNTJES, "de berg begint zelf: %s" % [uit])
		var doet: Array = rij if precies else [1, 1, 1]
		for l: int in doet:
			s.druk(0)
			_s(s, 0.8 if l == 1 else 0.1)
			s.los()
			_s(s, 0.3)
		uit.clear()
		_s(s, 3.0)
		gelijk(feest[0], int(precies), "de duiven")
		gelijk(uit.is_empty(), precies, "en anders doet de berg het na: %s" % [uit])
		s.free()

## Trekt het kind terwijl de berg nog luidt, dan houdt die op. Na tien tellen niets hangt het touw stil, en begint er niets meer.
func test_het_kind_gaat_voor() -> void:
	var s := _bel()
	var uit := _hoort(s)
	for i in 4:
		s.druk(0)
		s.los()
		_s(s, 0.5)
	_s(s, 2.0)
	waar(not s._berg.is_empty(), "de berg is bezig")
	s.druk(0)
	uit.clear()
	_s(s, 0.3)
	gelijk(uit, [], "en nu niet meer")
	s.los()
	uit.clear()
	_s(s, 1.0)
	gelijk(uit, [], "ook niet als het kind loslaat: wat de berg nog wilde is voorbij")
	_s(s, 30.0)
	waar(not s.doet_iets and s._stil == INF, "alles hangt stil")
	uit.clear()
	_s(s, 30.0)
	gelijk(uit, [], "en blijft stil")
	s.free()

## Praat er iemand, dan wacht de berg.
func test_de_berg_praat_er_niet_doorheen() -> void:
	var s := _bel()
	var uit := _hoort(s)
	var mag := [false]
	s.mag_echo = func() -> bool: return mag[0]
	s.druk(0)
	s.los()
	uit.clear()
	_s(s, 6.0)
	gelijk(uit, [], "Stip praat nog")
	mag[0] = true
	_s(s, 2.6)
	gelijk(uit, [["berg", 0, "kort"]], "en nu mag het")
	s.free()

func test_drie_belletjes() -> void:
	var s := _bel(Bergplekken.BELLETJES)
	gelijk(range(3).map(func(i: int) -> int: return s.welke(s.touw_vlak(i).get_center())), [0, 1, 2], "elk touw zijn eigen belletje")
	var tonen: Array = s.bellen.map(func(b: Dictionary) -> int: return s._halve_tonen(b))
	waar(tonen[0] >= tonen[1] and tonen[1] > tonen[2], "hoe kleiner hoe hoger: %s" % [tonen])
	s.free()

# ------------------------------------------------------------------ met de regie

func _greep(r: Regie) -> Control: return r.bel().greep

func test_op_de_plek() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		var r := await _op("dak", maat)
		r.zet_bel()
		var s: LuidSpel = r.bel().spel
		var v: Rect2 = r.vlakken()["ding:touw"]
		waar(v.size.x >= 48.0 and v.size.y >= 48.0, "%s: breed genoeg om te pakken: %s" % [maat, v])
		var g := _greep(r)
		waar(g._has_point(v.get_center()) and g._has_point(r.wereld.op_scherm(s.bel_vlak(0).get_center())), "het touw, en de bel ook")
		waar(not g._has_point(r.wereld.op_scherm(Vector2(20, 300))), "de rest van de plek blijft te tikken")
		var uit := _hoort(s)
		_tik(g, v.get_center())
		await beelden(2)
		gelijk(uit.slice(0, 1), [["kind", 0, "kort"]], "een tik telt ook")
		r.toon_bord("baab", ["goud", "goud", "goud"])
		waar(not g._has_point(v.get_center()), "hangt er een bord, dan is dat de les")
		await _weg()

## Drie keer luiden, en het verhaal gaat verder; de stem zegt de korte en de lange.
func test_in_het_verhaal() -> void:
	var r := await _op("dak")
	r.zet_bel()
	var af := _start(r.luiden.bind({}))
	await _tot(func() -> bool: return r._wacht["wat"] == "touw", "het verhaal wacht op het touw")
	for i in 3:
		_tik(_greep(r), r.vlakken().get("ding:touw", Rect2(230, 200, 1, 1)).get_center())
		await beelden(2)
	await _tot(func() -> bool: return af[1], "en gaat verder")
	gelijk([af[0], r._wacht["soort"], r.bel().spel.luiken], [true, "", 14], "de stad is wakker")
	waar("stuk_dja" in _gezegd, "de korte klonk: %s" % [_gezegd])
	await _weg()

## Trekt het kind niet, dan trekt Stip een keer, en begint de berg. Het verhaal gaat net zo goed verder, en het touw blijft hangen.
func test_wie_niet_trekt() -> void:
	var r := await _op("dak")
	r.zet_bel()
	var uit := _hoort(r.bel().spel)
	var af := _start(r.luiden.bind({}))
	await _tot(func() -> bool: return af[1], "ook zonder iets te doen")
	gelijk(af[0], true, "verder")
	gelijk(uit[0], ["stip", 0, "lang"], "Stip trok")
	waar(uit.slice(1).any(func(q: Array) -> bool: return q[0] == "berg"), "en de berg begon: %s" % [uit])
	waar(r.bel().hangt() and r.bel().spel.luiken == 14, "het touw hangt er nog, en de stad is wakker")
	await _weg()

## Zegt Stip net iets, dan klinkt de bel, en praat hij er niet doorheen.
func test_niet_door_stip_heen() -> void:
	var r := await _op("dak")
	r.zet_bel()
	r._spreekt = "hint_water"
	_tik(_greep(r), r.vlakken().get("ding:touw", Rect2(230, 200, 1, 1)).get_center())
	gelijk(r._spreekt, "hint_water", "haar zin blijft")
	await _weg()

func test_een_andere_letter() -> void:
	var r := await _op("dak")
	r.zet_bel()
	for l: String in ["baa", "noen", "sien"]:
		waar(Luiden.kan(l) and r.bel().zet_letter(l), l + " kan op de bel")
		gelijk(r.bel().spel.bellen[0]["letter"], l, "en staat erop")
	for l: String in Staat.gegevens["thuis"]: if Luiden.kan(l):
		var duur := [false, true].map(func(lang: bool) -> float: return load("res://stem/ar/%s.ogg" % Luiden.opname(l, lang)).get_length())
		waar(duur[1] >= duur[0] * 1.2, "%s: kort en lang zijn te horen (%s)" % [l, duur])
	waar(Luiden.kan("djiem"), "Djiem hangt er in het verhaal: die moet")
	for l: String in ["alif", "marboeta", ""]: waar(not Luiden.kan(l), "'%s' kan niet: hij helpt met lang maken, slaapt, of is er niet" % l)
	gelijk([Luiden.opname("djiem", false), Luiden.opname("djiem", true)], ["stuk_dja", "stuk_djaa"], "twee opnames: nooit een korte die opgerekt is")
	gelijk([Luiden.opname("taa", false), Luiden.opname("taa", true)], ["bel_ta", "bel_taa"], "en Taa heeft voor de bel een eigen paar")
	for l: String in ["taa", "kaaf", "waaw", "daal", "chaa", "sjien", "haa", "zaaj"]: waar(Luiden.kan(l), "%s mag op de bel: kort en lang zijn te horen" % l)
	r.zet_bel()
	gelijk(r.bel().spel.bellen[0]["letter"], "sien", "kom je terug, dan staat hij er nog")
	await _weg()

## Weglopen, of van plek wisselen: er blijft niets hangen, ook niet met een vinger aan het touw.
func test_weg_met_een_hand_aan_het_touw() -> void:
	var r := await _op("dak")
	r.zet_bel()
	_duw(_greep(r), r.vlakken().get("ding:touw", Rect2(230, 200, 1, 1)).get_center())
	await r.naar("winkeltje")
	await beelden(3)
	waar(not r.bel().hangt(), "de bel bleef op het dak")
	gelijk(r.bel().vlakken(), {}, "en is hier niet te tikken")
	await _weg()

## De berg zegt het laatste Arabisch twee keer na.
func test_de_echo() -> void:
	var r := await _op("dak")
	await _kind(r, r.klank.bind("naam_raa"))
	gelijk(Geluid.laatste_klank, "naam_raa", "dat klonk het laatst")
	var klonk := []
	var hoor := func(id: String) -> void: klonk.append(id)
	Geluid.stem_klaar.connect(hoor)
	await _kind(r, r.berg_zegt_na)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(klonk, ["ar/naam_raa", "ar/naam_raa"], "nog twee keer")
	await _weg()

## Hangt een belletje voor iets waar het verhaal op wacht, dan is de tik voor het verhaal. Anders zit het kind vast.
func test_het_verhaal_gaat_voor() -> void:
	var r := await _op("winkeltje")
	r.zet_bel()
	var p: Vector2 = r.wereld.op_scherm(Vector2(142, 205))
	waar(_greep(r)._has_point(p), "hier hangt een touw")
	var af := _start(r.tik.bind("ijskar"))
	await _tot(func() -> bool: return r.wachten.wacht_nu, "het verhaal wacht")
	var v: Rect2 = r.wereld.vlakken()["ding:ijskar"]
	waar(v.has_point(p) and not _greep(r)._has_point(p), "en nu is de tik voor de kar die erachter staat")
	r.wereld.getikt.emit("ijskar")
	await _tot(func() -> bool: return af[1], "verder")
	waar(_greep(r)._has_point(p), "daarna is het weer het touw")
	await _weg()

## Breekt het kind iets anders af (een vrij spelletje), dan ruimt de regie het glas op. Het touw hoort bij de plek: daar kan het daarna nog steeds aan trekken.
func test_het_touw_blijft_als_er_wordt_opgeruimd() -> void:
	var r := await _op("dak")
	r.zet_bel()
	r._ruim_op()
	await boom().create_timer(1.2).timeout
	waar(is_instance_valid(r.bel().greep) and r.bel().greep.visible, "de greep is er nog")
	waar(r.vlakken().has("ding:touw"), "en het touw is te pakken")
	await _weg()
