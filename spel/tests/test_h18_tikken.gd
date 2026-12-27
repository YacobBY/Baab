# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken", "Waar Stip op wijst" en "Als het anders loopt" bij hoofdstukje 3 in docs/VERHAAL-4.md, bij het winkeltje.

var zei: Array[String] = []
var klonk: Array[String] = []
var stemmen: Array[String] = []
var bord := ""                         ## welk bord er naar je toe kwam
var geplankt := false                  ## de knikkerbaan kwam groot in beeld
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)
func _op_stem(id: String) -> void: stemmen.append(id)

## Het hoofdstukje, op het moment dat het hier op een tik wacht.
func _bij(stap: String) -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(18)
	Staat.gegevens["gebleven"] = H18Stand.bij(stap)
	h.speel(18)
	await _tot_rust(h)
	_r = h.regie
	return h

func _tik(wat: Variant, beelden_n := 150) -> void:
	zei.clear()
	klonk.clear()
	stemmen.clear()
	Geluid.begint.connect(_klinkt)
	Geluid.stem_klaar.connect(_op_stem)
	var was := ""
	bord = ""
	geplankt = false
	_r._zei_bij.clear()
	if wat is Vector2: _r.wereld.tik(_r.wereld.op_scherm(wat))
	else:
		waar(_r.wereld.vlakken().has(wat), "op %s kan het kind tikken" % wat)
		if _r.wereld.vlakken().has(wat): _r.wereld.tik(_r.wereld.vlakken()[wat].get_center())
	for i in beelden_n:
		await beelden()
		if _r._spreekt != was and _r._spreekt != "": zei.append(_r._spreekt)
		was = _r._spreekt
		if is_instance_valid(_r.bord): bord = _r.bord.woord
		elif _r.naambord.hangt(): bord = _r.naambord.bordje.woord
		geplankt = geplankt or _r.vlak is KnikkerVlak
	Geluid.begint.disconnect(_klinkt)
	Geluid.stem_klaar.disconnect(_op_stem)

func _klinkt_er(wat: String) -> bool: return klonk.any(func(k: String) -> bool: return k.begins_with(wat))

## Voor er iets gebeurd is: de potten lezen zichzelf voor, en waar een tekentje slaapt bromt het.
func test_aan_het_begin() -> void:
	var h := await _bij("raa")
	gelijk(_r._wacht["wat"], "knikkerbaan", "het verhaal wacht op de knikkerbaan")
	for q: Array in [["ding:pot_kersen", "karaz", "pit_rolt"], ["ding:pot_olijven", "zajtoen", "pit_rolt"]]:
		await _tik(q[0], 400)
		waar(bord == q[1] and _klinkt_er(q[2]), "%s leest zichzelf voor, en er rolt iets uit: %s %s" % [q[0], bord, klonk])
	for q: Array in [["ding:pot_suiker", []], ["ding:winkelbord", ["daar_slaapt_een_tekentje"]], ["ding:kruk", []]]:
		await _tik(q[0])
		gelijk([zei, bord], [q[1], ""], q[0])
		waar(_klinkt_er("brom"), "%s bromt: %s" % [q[0], klonk])
	await _tik("ding:emmer")
	waar(_klinkt_er("blub"), "er stijgt een zeepbel op: %s" % [klonk])
	await _tik("ding:toeter")
	waar(_klinkt_er("toeter_pfff") and not is_instance_valid(_r.vlak), "de toeter is nog niet van het kind: %s" % [klonk])
	gelijk([_r._wacht["wat"], _r.wachten.wacht_nu], ["knikkerbaan", true], "en het verhaal wacht nog")
	await _eind(h)

## Na stap 3 is de knikkerbaan van het kind, en Zayn zegt wie hij is. Nog een tik op hem, en zijn naam staat erbij.
func test_na_zaaj() -> void:
	var h := await _bij("kathier")
	gelijk(_r._wacht["wat"], "ijskar", "het verhaal wacht op de ijskar")
	await _tik(Vector2(240, 190), 40)
	waar(geplankt, "de knikkerbaan komt groot in beeld")
	_r.vlak.get_node("toeter_klaar").pressed.emit()
	await beelden(20)
	waar(not is_instance_valid(_r.vlak), "met het vinkje is hij weer weg")
	gelijk(_r.paneel.tekst(), Zinnen.tekst("die_letters_ken_je_allemaal"), "en in de ballon staat weer wat het verhaal vroeg")
	await _tik(Vector2(249, 138))
	gelijk([zei, _klinkt_er("bij_zoemt"), geplankt], [["zayn"], true, false], "een tik op Zayn")
	_r._spreekt = ""
	await _tik(Vector2(249, 138), 200)
	gelijk(bord, "zajn", "nog een tik, en zijn naam staat naast hem")
	gelijk(_r._wacht["wat"], "ijskar", "en het verhaal wacht nog")
	await _eind(h)

## Na stap 4 mag het kind op de ijskar nog eens kiezen, en na stap 5 leest alles waar een tekentje sliep zichzelf voor.
func test_na_het_dubbel_teken() -> void:
	var h := await _bij("lik")
	gelijk(_r._wacht["wat"], "grootijs", "het verhaal wacht op het grote ijs")
	await _tik("ding:pot_suiker", 500)
	gelijk([bord, zei.slice(-2)], ["soekkar", ["soekkar_suiker", "wasbeer_toen_was_hij_weg"]], "de suikerpot")
	await _tik("ding:winkelbord", 300)
	gelijk(bord, "doekkaan", "het bord van het winkeltje")
	await _tik("ding:kruk", 300)
	gelijk(bord, "doebb", "de kruk")
	await _tik("ding:toeter", 40)
	waar(_r.bordwerk().toeter_in_beeld() != null, "de toeter is van het kind")
	_r.toeter_weg()
	await beelden(20)
	await _tik("ding:ijskar", 60)
	waar(is_instance_valid(_r.vlak) and bord == "kabier", "de ijskar: het kind kiest nog eens (%s)" % bord)
	gelijk(_r._wacht["wat"], "grootijs", "en het verhaal wacht nog")
	await _eind(h)

## "Waar Stip op wijst": een tik op alles wat ze noemt telt.
func test_alles_wat_ze_noemt_telt() -> void:
	for q: Array in [["raa", Vector2(249, 158), "de knikker"], ["raa", Vector2(225, 200), "de goot"], ["raa", Vector2(260, 210), "de plank"], ["kathier", Vector2(132, 197), "het bord van de kar"], ["kathier", Vector2(132, 178), "het deksel"],
			["kruk", Vector2(64, 298), "het bordje"], ["kruk", Vector2(54, 240), "de beer"], ["smaak", Vector2(111, 205), "de banaan"], ["smaak", Vector2(155, 205), "de amandel"], ["smaak", Vector2(111, 172), "Miem"], ["smaak", Vector2(155, 172), "Laam"]]:
		var h := await _bij(q[0])
		_r.wereld.tik(_r.wereld.op_scherm(q[1]))
		var telt := false
		for i in 200:
			telt = telt or not _r.wachten.wacht_nu or _r.wachten._raak != null
			if telt: break
			await beelden()
		waar(telt, "bij %s telt een tik op %s" % [q[0], q[2]])
		await _eind(h)

## Kiest het kind bij de ijskar eerst drie lichtjes, dan staat er weer *veel*, en komen er nog twintig ijsjes.
func test_nog_meer_ijsjes() -> void:
	var h := await _bij("kathier")
	_r.wereld.tik(_r.wereld.vlakken()["ding:ijskar"].get_center())
	var keer := 0
	var dubbel := false
	for i in 4000:
		await beelden()
		if _r._wacht["soort"] == "schrijf" and is_instance_valid(_r.vlak):
			if keer == 0 and _r.vlak.get("hangen") != null:
				keer += 1
				_r.vlak.klaar.emit({"letter": "thaa", "hulp": "gleuf"})
			else: _schrijf(_r.vlak)
		dubbel = dubbel or str(_r.wereld.ding("ijsje_0")["naam"]).ends_with("_dubbel")
		if _r.is_af("kabier"): break
	waar(dubbel and "wasbeer_nog_meer" in _alles_gezegd(), "er kwamen er twintig bij: %s" % dubbel)
	gelijk([_r.is_af("kabier"), _r.wereld.ding("grootijs")["naam"], _r.wereld.ding("ijsje_0")["naam"]], [true, "grootijs#staat", "niets"], "en dan toch groot")
	await _eind(h)

var _gezegd: Array[String] = []
func _alles_gezegd() -> Array[String]: return _gezegd
func _begin(zaad: int) -> Hoofd:
	_gezegd.clear()
	if not Geluid.stem_klaar.is_connected(_onthoud): Geluid.stem_klaar.connect(_onthoud)
	return await super(zaad)
func _eind(h: Hoofd) -> void:
	if Geluid.stem_klaar.is_connected(_onthoud): Geluid.stem_klaar.disconnect(_onthoud)
	await super(h)
func _onthoud(id: String) -> void: _gezegd.append(id.trim_prefix("nl/").get_slice("-", 0))
