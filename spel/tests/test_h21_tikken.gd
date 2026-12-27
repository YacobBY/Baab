# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken", "Waar Stip op wijst" en "Als het anders loopt" bij hoofdstukje 1 in docs/VERHAAL-5.md, voor de bakker.

var zei: Array[String] = []
var klonk: Array[String] = []
var stemmen: Array[String] = []
var bord := ""                         ## welk bord er naar je toe kwam
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)
func _op_stem(id: String) -> void: stemmen.append(id)

## Het hoofdstukje, tot en met dit stuk af, op het moment dat het verhaal op een tik wacht.
func _bij(stuk: String) -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(21)
	Staat.gegevens["gebleven"] = H21Stand.na(stuk)
	h.speel(21)
	await _tot_rust(h)
	_r = h.regie
	return h

## Een tik, en dan een poosje kijken: wat er gezegd wordt, en wat er klinkt.
func _tik(wat: String, beelden_n := 120) -> void:
	zei.clear()
	klonk.clear()
	stemmen.clear()
	Geluid.begint.connect(_klinkt)
	Geluid.stem_klaar.connect(_op_stem)
	var was := ""
	bord = ""
	_r._zei_bij.clear()
	waar(_r.wereld.vlakken().has(wat), "op %s kan het kind tikken" % wat)
	if _r.wereld.vlakken().has(wat): _r.wereld.tik(_r.wereld.vlakken()[wat].get_center())
	for i in beelden_n:
		await beelden()
		if _r._spreekt != was and _r._spreekt != "": zei.append(_r._spreekt)
		was = _r._spreekt
		if is_instance_valid(_r.bord): bord = _r.bord.woord
	Geluid.begint.disconnect(_klinkt)
	Geluid.stem_klaar.disconnect(_op_stem)

func _klinkt_er(wat: String) -> bool: return klonk.any(func(k: String) -> bool: return k.begins_with(wat))

func _langs(wat: String, rij: Array) -> void:
	gelijk(_r._wacht["wat"], wat, "het verhaal wacht op %s" % wat)
	for q: Array in rij:
		await _tik(q[0], q[3] if q.size() > 3 else 120)
		gelijk(zei, q[1], q[0])
		waar(q[2] == "" or _klinkt_er(q[2]), "%s klinkt: %s" % [q[0], klonk])
		gelijk(_r._wacht["wat"], wat, "na %s wacht het verhaal nog steeds op %s" % [q[0], wat])

## In de nacht, en het luik is nog dicht.
func test_terwijl_het_luik_nog_dicht_is() -> void:
	var h := await _bij("begin")
	await _langs("luik", [["ding:deur", ["dicht_eerst_het_bord"], "korst_kraakt"], ["ding:haak", ["hier_hoort_een_bord"], "klop"], ["ding:schoorsteen", [], "rook_plof"], ["ding:meelzak", [], "nies", 260], ["ding:toren", ["dat_raam_is_leeg"], "plop"]])
	gelijk([_r.wereld.dier("maatje").plaat, _r.wereld.ding("deur")["naam"], _r.wereld.ding("rook")["naam"].rstrip("0123456789"), _r.wereld.ding("meelzak")["naam"]], ["stip", "deur#dicht", "rook#zwart", "meelzak"], "en alles staat weer zoals het stond")
	await _eind(h)

## Een tik op het luik, de toonbank of de streep licht: dan klopt het.
func test_het_luik() -> void:
	for ding: String in ["luik", "toonbank", "streep"]:
		var h := await _bij("begin")
		_r.wereld.tik(_r.wereld.vlakken()["ding:" + ding].get_center())
		for i in 600:
			await beelden()
			if "luik" in _r.stappen: break
		waar("luik" in _r.stappen, "met een tik op %s gaat het open: %s" % [ding, _r.stappen])
		await _eind(h)

## Slaapt de bakker, dan telt elk stukje van haar: ook haar staart, haar muts en het bolletje, en wat eromheen zit.
func test_de_hele_gans_telt() -> void:
	for af: Vector2 in [Vector2(0, -30), Vector2(-24, -56), Vector2(22, -12), Vector2(12, -66), Vector2(1, -70), Vector2(-4, -2)]:
		var h := await _bij("slaap")
		gelijk(_r._wacht["wat"], "dier:bakker", "het verhaal wacht op de bakker")
		_r.wereld.tik(_r.wereld.dier("bakker").voet() + af)
		for i in 600:
			await beelden()
			if "gans" in _r.stappen: break
		waar("gans" in _r.stappen, "een tik %s van haar poten: %s" % [af, _r.stappen])
		await _eind(h)

## Na de hap steekt Nabil zijn tong nog eens uit; en het bord zegt nog steeds inkt, tot Chaa er is.
func test_tussen_inkt_en_chaa() -> void:
	var h := await _bij("slaap")
	await _langs("dier:bakker", [["dier:nabil", [], "slurf"], ["ding:bakkerbord", ["woord_hibr"], ""], ["ding:haak", ["hier_hoort_een_bord"], "klop"]])
	await _eind(h)

## Het bord: op de toonbank telt ook.
func test_het_bord_telt_met_zijn_rand() -> void:
	for ding: String in ["bakkerbord", "toonbank"]:
		var h := await _bij("chaa")
		_r.wereld.tik(_r.wereld.vlakken()["ding:" + ding].get_center() if ding == "toonbank" else _r.wereld.vlakken()["ding:bakkerbord"].position + Vector2(3, 3))
		for i in 1500:
			await beelden()
			if "brood" in _r.stappen: break
		waar("brood" in _r.stappen, "met een tik op %s komt het bord: %s" % [ding, _r.stappen])
		await _eind(h)

## Is er weer brood, dan is de rook wit, leest het bord aan de haak zichzelf voor, gaat de deur niet meer dicht, en telt het vlaggetje.
func test_als_er_weer_brood_is() -> void:
	var h := await _bij("deur")
	await _langs("brood", [["ding:schoorsteen", [], "rook_plof"], ["ding:deur", ["nog_niet_klaar"], ""]])
	gelijk([_r.wereld.ding("rook")["naam"].rstrip("0123456789"), _r.wereld.ding("deur")["naam"]], ["rook#wit", "deur#open"], "witte rook, en de deur staat open")
	await _tik("ding:haak", 260)
	gelijk(bord, "choebz", "het bord aan de haak")
	await _eind(h)

## Aan het eind leest het vlaggetje zichzelf voor.
func test_het_vlaggetje_leest_voor() -> void:
	var h := await _bij("dag")
	gelijk(_r._wacht["wat"], "mand", "het verhaal wacht op de mand")
	await _tik("ding:brood", 260)
	gelijk(bord, "chajr", "het vlaggetje")
	await _eind(h)

## Tikt het kind op de bakker voor ze slaapt, dan vangt ze een bolletje deeg met haar muts. Het verhaal blijft wachten.
func test_het_bolletje_en_de_muts() -> void:
	var h := await _bij("luik")
	gelijk(_r._wacht["wat"], "zwartbrood", "er ligt een zwart brood")
	await _tik("dier:bakker")
	waar(_klinkt_er("zwiep") and _klinkt_er("plop"), "omhoog, en gevangen: %s" % [klonk])
	await _eind(h)

## Roept het kind eerst Zaaj, dan komt Zayn eerst, met het lichtje, en vraagt Stip daarna de andere. En Zaaj wordt nooit goud terwijl Chaa nog slaapt.
func test_eerst_zaaj() -> void:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(21)
	Staat.gegevens["gebleven"] = H21Stand.na("inkt")
	Oor.antwoorden = [{"soort": "goed", "wie": "naam_zaaj"}]
	h.speel(21)
	while h.regie.paneel == null: await beelden()
	_r = h.regie
	var goud: Array = []
	var vroeg := 0
	var was := ""
	for i in 2500:
		await beelden()
		var o: Variant = _r._opschriften.get("bakker")
		if is_instance_valid(o): for k in 3: if o.is_wakker(k) and not k in goud: goud.append(k)
		if _r._spreekt == "een_ken_je_roep_hem" and was != _r._spreekt: vroeg += 1
		was = _r._spreekt
		if _r.is_af("slaap"): break
	gelijk([goud, vroeg, "zaaj" in _r.stappen, Zweeflicht.hier(_r.wereld.toneel()) != null], [[1], 2, false, true], "alleen Baa wordt goud, ze vraagt hem nog eens, en het lichtje van Zaaj zweeft")
	await _eind(h)
