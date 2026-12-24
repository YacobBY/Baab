# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Een script waar van alles niet aan klopt (tests/nep/hoofdstuk4.gd). De proeven merken elke fout, en een kind komt er toch uit: hier in echte tijd, met een vinger.

const Nep := preload("res://tests/nep/nepplekken.gd")

func test_een_script_vol_fouten() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk4.gd"}
	Nep.zet_klaar()
	await _in(2)
	verwacht_fout(6)
	var straks := 0.0
	var laatst := Time.get_ticks_msec() + GENOEG
	while h.regie._stap != "klaar" and Time.get_ticks_msec() < laatst:
		await _beeld()
		var r: Regie = h.regie
		if h._wisselt or tijd < straks or r._wacht["soort"] != "tik": continue
		straks = tijd + 2.0
		var wat := str(r._wacht["wat"])
		if r.wereld.vlakken().has(wat if ":" in wat else "ding:" + wat): _tik_op(wat)
	gelijk(h.regie._stap, "klaar", "het kind komt aan het eind; het laatst: %s" % h.regie.stand())
	gelijk(h.regie.reis.klaar, ["een", "twee", "drie", "vier", "vijf", "zes", "zeven", "acht"], "en alles is geweest")
	await _eind()
	Hoofd.boek = {}
	Nep.ruim_op()

## Het beeld staat nog ingezoomd op iets anders: dan gaat het weer gewoon, zodat het kind erbij kan.
func test_nog_ingezoomd() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk2.gd"}
	Nep.zet_klaar()
	await _in(2, {"af": ["nabil", "pet_vinden", "pet", "deur", "ketel", "roep_baa", "bananen", "water", "lucifers"], "plek": "kade", "tas": ["ketel_vol", "lucifers"]})
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r.stand()["wacht"]["wat"] == "uitgang:plein", "de weg"):
		r.zoom("zee")
		await _wacht(func() -> bool: return r.wereld._zoom.x > 1.9, "de zee van dichtbij")
		waar(not r.wachten._te_tikken("uitgang:plein"), "de poort is niet te zien")
		await _wacht(func() -> bool: return r.wachten._te_tikken("uitgang:plein"), "en nu weer wel")
	await _eind()
	Hoofd.boek = {}
	Nep.ruim_op()

## Andersom: een kind dat een minuut lang naar een leeg tekenvlak kijkt, of een groot mens dat een blad leest, zit niet vast. Dat stuk gaat dan niet zomaar verder.
func test_lang_nadenken() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk3.gd"}
	Nep.zet_klaar()
	await _in(2)
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r.wachten.wacht_nu, "het verhaal wacht"):
		var geschreven := [false]
		var vrij_spelen := func() -> void:                      # zoals met de toeter: er ligt een tekenvlak, en het verhaal wacht er niet op
			r.vlak = TekenVlak.new()
			r._boven.add_child(r.vlak)
			r._leg_vlak()
			r.vlak.klaar.connect(func(_u: Dictionary) -> void: geschreven[0] = true)
			r.vlak.vraag("baa", "los", "hoofd")
			await r.tot(func() -> bool: return geschreven[0])
			r.sluit_vlak()
		r.wachten._lijst.append(r.taak("vrij", "kade", "vanzelf", vrij_spelen))
		r.wachten._lijst.append(r.taak("blad", "kade", "vanzelf", func() -> void: await Hoofd.nu.vraag("ouder")).na("vrij"))
		await _wacht(func() -> bool: return r.vlak != null and r.vlak._fase == "schrijft", "het tekenvlak")
		await _s(60.0)
		gelijk([r._stap, is_instance_valid(r.vlak), geschreven[0]], ["vrij", true, false], "na een minuut ligt het er nog")
		while not geschreven[0] and is_instance_valid(r.vlak):
			_schrijf(r.vlak)
			await _beeld()
		await _wacht(func() -> bool: return h.blad() != null, "het blad")
		await _s(60.0)
		gelijk([r._stap, h.blad() != null], ["blad", true], "en het blad ook")
		h.terug()
		await _wacht(func() -> bool: return r.wachten.wacht_nu, "en dan gaat het gewoon verder")
		gelijk([r.is_af("vrij"), r.is_af("blad")], [true, true], "allebei af")
	await _eind()
	Hoofd.boek = {}
	Nep.ruim_op()
