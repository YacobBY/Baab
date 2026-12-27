# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken", "Waar Stip op wijst" en "Als het anders loopt" bij hoofdstukje 4 in docs/VERHAAL-4.md, op het strand.

var zei: Array[String] = []
var klonk: Array[String] = []
var stemmen: Array[String] = []
var bord := ""                         ## welk bord er naar je toe kwam
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)
func _op_stem(id: String) -> void: stemmen.append(id)

## Het hoofdstukje, met dit net af, op het moment dat het verhaal op een tik wacht.
func _bij(stuk: String) -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(19)
	Staat.gegevens["gebleven"] = H19Stand.na(stuk)
	h.speel(19)
	await _tot_rust(h)
	_r = h.regie
	return h

## Een tik, en dan een poosje kijken: wat er gezegd wordt, en wat er klinkt.
func _tik(wat: String, beelden_n := 160) -> void:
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

func test_terwijl_het_verhaal_op_de_hut_wacht() -> void:
	var h := await _bij("puft")
	gelijk(_r._wacht["wat"], "hut", "het verhaal wacht op de hut")
	for q: Array in [["ding:hokje_hij", [], "klop"], ["ding:hokjesbord", ["die_slapen_nog"], "brom"], ["ding:toren", ["daar_kijkt_iemand_naar_zee"], "plop"], ["ding:zee", [], "splasj"], ["ding:krab", [], "klik"]]:
		await _tik(q[0])
		gelijk(zei, q[1], q[0])
		waar(_klinkt_er(q[2]), "%s klinkt: %s" % [q[0], klonk])
		gelijk(_r._wacht["wat"], "hut", "na %s wacht het verhaal nog steeds op de hut" % q[0])
	for ding: String in ["ding:waslijn", "ding:wasbord"]:
		await _tik(ding, 260)
		gelijk(bord, "thiejaab", ding + " leest zichzelf voor")
	await _eind(h)

## De hut puft al voor hij aan de beurt is. En is hij aan de beurt, dan telt een tik op het bord ernaast ook.
func test_de_hut() -> void:
	var h := await _bij("boten")
	gelijk(_r._wacht["wat"], "bootje:zaaj", "het verhaal wacht op de wasmand")
	await _tik("ding:hut")
	waar(_klinkt_er("hut_puft"), "h... h...: %s" % [klonk])
	await _tik("ding:hutbord")
	gelijk(zei, ["die_slapen_nog"], "op het bord slaapt er nog een")
	await _eind(h)
	for ding: String in ["hut", "hutbord"]:
		h = await _bij("puft")
		_r.wereld.tik(_r.wereld.vlakken()["ding:" + ding].get_center())
		for i in 400:
			await beelden()
			if "hut" in _r.stappen: break
		waar("hut" in _r.stappen, "met een tik op %s komt Haa" % ding)
		await _eind(h)

## Na stap 4 springt Rana er nog eens uit, zo vaak als het kind wil, en ze gaat terug naar waar ze stond, met aan wat ze aanhad.
func test_nog_eens_uit_de_hut() -> void:
	for q: Array in [["wieishet", "rana_hokje"], ["teen", "rana_zee"], ["avond", "rana"]]:
		var h := await _bij(q[0])
		for keer in 2:
			await _tik("ding:hut", 200)
			gelijk(zei, ["groet:rana:anaa_hoenaa"], "%s: ik ben hier, keer %d" % [q[0], keer + 1])
			gelijk([_r.reis.dieren["rana"]["staplek"], _r.wereld.dier("rana").plaat, _r.wereld.ding("hut")["naam"]], [q[1], "rana@zwem", "hut#om"], q[0] + ": en alles staat weer zoals het stond")
		await _eind(h)

## Een tik op een hokje telt ook als het verhaal op het bord wacht; en je hoort wie erachter zit.
func test_wie_zit_er_in_het_hokje() -> void:
	for q: Array in [["hokje_hij", true], ["hokje_zij", false], ["hokjesbord", false]]:
		var h := await _bij("zwem")
		await _tik("ding:" + q[0], 60)
		gelijk("baba_bezet" in zei, q[1], "%s: %s" % [q[0], zei])
		if q[0] == "hokje_zij": waar(_klinkt_er("giechel"), "er giechelt iemand: %s" % [klonk])
		waar("vraag" in _r.stappen, "en dan komt het bord: %s" % [_r.stappen])
		await _eind(h)

## Na stap 5 en 6: de deurtjes zeggen wie erin ging, en het bord erboven draait om en om.
func test_de_deurtjes_en_het_bord() -> void:
	var h := await _bij("avond")
	for q: Array in [["hij", "hoewa"], ["zij", "hieja"]]:
		await _tik("ding:hokje_" + q[0])
		gelijk([stemmen, _r.wereld.ding("hokje_" + q[0])["naam"]], [["ar/woord_" + q[1]], "hokje_%s#open" % q[0]], "het deurtje zegt het zelf")
	for woord: String in ["man_hoewa", "hoewa_hirr", "man_hoewa"]:
		await _tik("ding:hokjesbord")
		gelijk([stemmen, _r._opschriften["hokjes"].woord], [["ar/woord_" + woord], woord], "het bord draait om")
	await _eind(h)

## Alles wat nat is telt als Baba bij de zee staat, en Baba zelf ook.
func test_spetteren() -> void:
	for wat: String in ["ding:zee", "dier:baba"]:
		var h := await _bij("teen")
		_r.wereld.tik(_r.wereld.vlakken()[wat].get_center())
		for i in 300:
			await beelden()
			if "spetter" in _r.stappen: break
		waar("spetter" in _r.stappen, "een tik op %s spettert" % wat)
		await _eind(h)

## Roept het kind eerst Zaaj, dan komt de wasmand eerst, en de parasol daarna.
func test_eerst_zaaj() -> void:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(19)
	Staat.gegevens["gebleven"] = H19Stand.na("begin")
	Oor.antwoorden = [{"soort": "goed", "wie": "naam_zaaj"}]
	h.speel(19)
	_r = h.regie
	var rij: Array = []
	for i in 1500:
		await beelden()
		_r = h.regie
		for l: String in ["sjien", "zaaj"]: if _r.is_af(l) and not l in rij: rij.append(l)
		if _r.is_af("boten"): break
	gelijk(rij, ["zaaj", "sjien"], "eerst de was, dan de parasol")
	await _eind(h)

## Kiest het kind eerst Jaa, dan komt Rana er eerst uit, en Baba daarna. En schrijft het iets anders, dan komt dat kijken.
func test_eerst_jaa() -> void:
	var h := await _begin(2)
	oor = "goed"
	Staat.begin_van(19)
	Staat.gegevens["gebleven"] = H19Stand.na("vraag")
	h.speel(19)
	_r = h.regie
	for i in 600:
		await beelden()
		_r = h.regie
		if _r._wacht["soort"] == "schrijf" and is_instance_valid(_r.vlak) and _r.vlak._fase == "schrijft": break
	gelijk(_r.bord.woord, "hoewa", "er hangt een gat")
	_r.vlak.andere.emit("bekend", "miem")
	zei.clear()
	for i in 200:
		await beelden()
		if _r._spreekt != "" and (zei.is_empty() or zei[-1] != _r._spreekt): zei.append(_r._spreekt)
	waar("hoi_miem_kijken" in zei and "bord_wacht_op_waaw_of_jaa" in zei, "Miem komt kijken: %s" % [zei])
	_r.vlak.vraag_letter(1, "hoofd")
	_r.vlak._word("jaa_eind")
	var kwam: Array = []
	for i in 4000:
		await beelden()
		if _r._wacht["soort"] == "schrijf" and is_instance_valid(_r.vlak): _schrijf(_r.vlak)
		for wie: String in ["rana", "baba"]: if _r.wereld.dier(wie) != null and not wie in kwam: kwam.append(wie)
		if _r.is_af("tweede"): break
	gelijk(kwam, ["rana", "baba"], "Rana eerst, en Baba daarna")
	gelijk([_r.is_af("open_hij"), _r.is_af("open_zij")], [true, true], "en allebei de deurtjes zijn open")
	await _eind(h)

## Schrijft het kind in stap 4 de losse Haa, met een rondje, dan is dat goed: hij krijgt zijn tweede rondje terwijl hij in het bord springt.
func test_de_losse_haa_telt() -> void:
	oor = "goed"
	for q: Array in [["haa", "hier_3"], ["om", "kater_2"]]:
		var h := await _begin(2)
		Staat.begin_van(19)
		Staat.gegevens["gebleven"] = H19Stand.na(q[0])
		h.speel(19)
		for i in 900:
			await beelden()
			_r = h.regie
			if _r._wacht["soort"] == "schrijf" and is_instance_valid(_r.vlak) and _r.vlak._fase == "schrijft": break
		waar("haa_los" in _r.vlak.ook or "haa_los" in _r.vlak._mag(), "%s: de losse Haa mag ook" % q[1])
		await _eind(h)

## Het winkeltje is open zolang het verhaal op het kind wacht: alles is er wakker, en de knikkerbaan is van het kind. En het kan ook weer terug.
func test_het_winkeltje() -> void:
	var h := await _bij("puft")
	_r.wereld.tik(_r.wereld.vlakken()["uitgang:winkeltje"].get_center())
	for i in 600:
		await beelden()
		if _r.reis.plek == "winkeltje" and not h._wisselt: break
	await _tot_rust(h)
	gelijk([_r.reis.plek, _r.wereld.dieren().has("wasbeer")], ["winkeltje", true], "de wasbeer staat achter haar toonbank")
	for q: Array in [["ding:winkelbord", "doekkaan"], ["ding:ijskar", "kabier"], ["ding:kruk", "doebb"], ["ding:pot_suiker", "soekkar"], ["ding:pot_kersen", "karaz"]]:
		await _tik(q[0], 320)
		gelijk(bord, q[1], q[0] + " leest zichzelf voor")
	await _tik("dier:wasbeer")
	gelijk(zei, ["groet:wasbeer:marhaban"], "ze groet je")
	await _tik("ding:knikkerbaan", 30)
	waar(is_instance_valid(_r.vlak), "de knikkerbaan komt groot")
	await _r.reis.ga("strand")
	await _tot_rust(h)
	gelijk([_r._wacht["wat"], _r.wereld.ding("hut")["naam"].begins_with("hut#puf")], ["hut", true], "en op het strand puft de hut nog")
	await _eind(h)
