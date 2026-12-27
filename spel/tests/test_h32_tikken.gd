# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken", "Waar Stip op wijst" en "Als het anders loopt" bij hoofdstukje 2 in docs/VERHAAL-7.md, in het trapgat.

var zei: Array[String] = []
var klonk: Array[String] = []
var bord := ""                         ## welk bord er naar je toe kwam
var speelde := false                   ## er kwam een spelletje in beeld
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)

## Het hoofdstukje, met alles hiervoor al af, op het moment dat het verhaal op een tik wacht.
func _bij(stuk: String) -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(32)
	Staat.gegevens["gebleven"] = H32Stand.bij(stuk)
	h.speel(32)
	await _tot_rust(h)
	_r = h.regie
	return h

## Een tik, en dan een poosje kijken: wat er gezegd wordt, en wat er klinkt.
func _tik(wat: String, beelden_n := 120) -> void:
	zei.clear()
	klonk.clear()
	Geluid.begint.connect(_klinkt)
	var was := ""
	bord = ""
	speelde = false
	_r._zei_bij.clear()
	waar(_r.wereld.vlakken().has(wat), "op %s kan het kind tikken" % wat)
	if _r.wereld.vlakken().has(wat): _r.wereld.tik(_r.wereld.vlakken()[wat].get_center())
	for i in beelden_n:
		await beelden()
		if _r._spreekt != was and _r._spreekt != "": zei.append(_r._spreekt)
		was = _r._spreekt
		if is_instance_valid(_r.bord): bord = _r.bord.woord
		if is_instance_valid(_r.groot): speelde = true
	Geluid.begint.disconnect(_klinkt)

func _klinkt_er(wat: String) -> bool: return klonk.any(func(k: String) -> bool: return k.begins_with(wat))

func test_terwijl_het_verhaal_op_de_trommel_wacht() -> void:
	var h := await _bij("trommel")
	gelijk(_r._wacht["wat"], "trommel", "het verhaal wacht op de trommel")
	for q: Array in [["ding:raam", ["het_wil_niet_dicht"], "raam_klappert"], ["ding:raambord", ["het_wil_niet_dicht"], "raam_klappert"], ["ding:slak", [], "slak_kijkt"], ["ding:luikje", [], "warm_puf"], ["ding:luikbord", [], "warm_puf"],
			["ding:plas", [], "plets"], ["dier:baba", [], "plets"], ["ding:glas", [], "tik_glas"]]:
		await _tik(q[0])
		gelijk(zei, q[1], q[0])
		waar(_klinkt_er(q[2]), "%s klinkt: %s" % [q[0], klonk])
		waar(not speelde, "%s: nog geen druppels, de dikke Taa is nog niet thuis" % q[0])
		gelijk(_r._wacht["wat"], "trommel", "na %s wacht het verhaal nog steeds op de trommel" % q[0])
	await _eind(h)

## Alles wat Stip noemt telt: de trommel en zijn bordje, het raam en zijn bord, het luikje en zijn bord.
func test_wat_ze_noemt_telt() -> void:
	for q: Array in [["spoor", "raam"], ["spoor", "slak"], ["trommel", "trommel"], ["trommel", "trommelbord"], ["roep", "raam"], ["roep", "raambord"], ["matar", "raam"], ["matar", "raambord"], ["luikje", "luikje"], ["luikje", "luikbord"]]:
		var h := await _bij(q[0])
		var had: int = _r.stappen.size()
		_r.wereld.tik(_r.wereld.vlakken()["ding:" + q[1]].get_center())
		for i in 1500:
			await beelden()
			if _r.is_af(q[0]) or _r._wacht["soort"] in ["schrijf", "roep", "zelf"]: break
		waar(_r.is_af(q[0]) or _r._wacht["soort"] in ["schrijf", "roep", "zelf"], "%s begint met een tik op %s: %s (%d)" % [q[0], q[1], _r.stappen, had])
		await _eind(h)

## Na de les mag het kind druppels vangen zo vaak als het wil, ook met een tik op het glas of de plank; en het verhaal wacht.
func test_nog_eens_vangen() -> void:
	var h := await _bij("roep")
	for ding: String in ["trommel", "glas", "plank", "trommel"]:
		await _tik("ding:" + ding, 40)
		waar(speelde, "%s: de druppels vallen weer" % ding)
		waar(_r.stappen[-1] in ["roep", "druppels"] and not _r.is_af("roep"), "en het verhaal wacht: %s" % [_r.stappen])
		var k: Variant = _r.groot.get_node_or_null("toeter_klaar") if is_instance_valid(_r.groot) else null
		if k != null: k.pressed.emit()
		for i in 60:
			await beelden()
			if not is_instance_valid(_r.groot): break
		waar(not is_instance_valid(_r.groot), "%s: met het vinkje is het weer weg" % ding)
		if _r.is_af("roep") or _r.wachten._raak != null: break
	await _eind(h)

func test_de_borden_lezen_zichzelf_voor() -> void:
	var h := await _bij("luikje")
	await _tik("ding:raambord", 260)
	gelijk(bord, "matar", "het raam")
	await _tik("ding:trommelbord", 260)
	gelijk([bord, zei.back()], ["tabl", "tabl_dat_is_een_trommel"], "de trommel")
	gelijk(_r._wacht["wat"], "luikje", "en het verhaal wacht nog")
	await _eind(h)

## Terug naar de zomer mag. Dan wijst het verhaal naar de trap naar boven, en gaat het daar verder.
func test_terug_naar_de_zomer() -> void:
	var h := await _bij("trommel")
	await _tik("ding:trapaf", 60)
	gelijk([Torentrap.waar(_r), _r._wacht["wat"], _r.wereld.ding("zomerdeur")["naam"]], ["onder", "trapop", "zomerdeur#open"], "beneden is de zomerkamer open, en Stip wijst naar de trap")
	await _tik("ding:zomerbord", 260)
	gelijk(bord, "sajf", "het bord van de zomer leest zichzelf voor")
	waar(not _r.wereld.vlakken().has("ding:trommel"), "op de trommel kun je hier niet tikken")
	_r.wereld.tik(_r.wereld.vlakken()["ding:trapop"].get_center())
	for i in 900:
		await beelden()
		if _r.is_af("trommel"): break
	waar(_r.is_af("trommel") and Torentrap.waar(_r) == "half", "met de trap op gaat het verhaal verder")
	await _eind(h)

## Wat boven gevraagd wordt klinkt beneden niet: daar gaat het over de verkeerde deur. (Een speler hoorde vijftien keer «Daar wil ik in» naast de zomerdeur.) Stip zegt en wijst waar de trap is, er hangt
## een pijl, en doet het kind dan nog niets, dan lopen ze samen omhoog.
func test_beneden_wijst_stip_naar_de_trap() -> void:
	for stuk: String in ["luikje", "trommel", "matar"]:
		var h := await _bij(stuk)
		await _tik("ding:trapaf", 60)
		gelijk([Torentrap.waar(_r), _r._wacht["wat"], _r._hints, _r._vraag], ["onder", "trapop", ["we_moeten_weer_naar_boven", "hint_kijk_op_de_trap"], ""], stuk + ": beneden")
		waar(_r.wereld._pijlen.has("trapop"), stuk + ": er hangt een pijl bij de trap")
		var daar: Array[String] = []
		for i in 9000:                                   # vier keer tien tellen: twee keer zegt ze iets, dan wijst ze, en dan lopen ze
			await beelden()
			if Torentrap.waar(_r) == "half": break
			if _r._spreekt != "" and (daar.is_empty() or daar[-1] != _r._spreekt): daar.append(_r._spreekt)
		var eerst := daar.find("we_moeten_weer_naar_boven")
		waar(eerst >= 0 and eerst < daar.find("hint_kijk_op_de_trap"), "%s: ze zegt eerst dat jullie weer naar boven moeten, en dan waar: %s" % [stuk, daar])
		waar(not ["baba_daar_wil_ik_in", "hint_kijk_bij_baba", "wie_doet_daar_tok", "hint_bij_het_krukje", "hint_waar_de_regen_is"].any(func(id: String) -> bool: return id in daar), "%s: en niets van boven: %s" % [stuk, daar])
		gelijk(Torentrap.waar(_r), "half", stuk + ": en doet het kind niets, dan lopen ze samen omhoog")
		await _eind(h)
	var h := await _bij("luikje")
	await _tik("ding:trapaf", 60)
	await Torentrap.loop(_r, "half")
	await beelden(4)
	gelijk([_r._wacht["wat"], _r._hints[0], _r._vraag], ["luikje", "hint_kijk_bij_baba", "baba_daar_wil_ik_in"], "en boven is alles weer zoals het was")
	await _eind(h)

## Er staat pas iets op het bord van het luikje als het kind het schreef, en daarna heeft Baba het bij zich.
func test_het_lege_bord() -> void:
	for q: Array in [["trommel", false], ["luikje", false], ["droog", true], ["zon", false]]:
		var h := await _begin(2)
		Staat.begin_van(32)
		Staat.gegevens["gebleven"] = H32Stand.bij(q[0])
		h.speel(32)
		for i in 400:
			await beelden()
			if h.regie != null and h.regie.op_plek() and not h._wisselt: break
		var o: Variant = h.regie._opschriften.get("luik")
		gelijk(is_instance_valid(o), q[1], "bij %s" % q[0])
		await _eind(h)
