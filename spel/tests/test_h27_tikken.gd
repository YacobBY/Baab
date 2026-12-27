# SPDX-License-Identifier: GPL-3.0-or-later
extends H27Zwerver
## De tabellen "Waar je op kunt tikken", "Waar Stip op wijst" en "Als het anders loopt" bij hoofdstukje 2 in docs/VERHAAL-6.md, op de steiger.

var zei: Array[String] = []
var klonk: Array[String] = []
var bord := ""                         ## welk bord er naar je toe kwam
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)

## Het hoofdstukje, met dit al af, op het moment dat het verhaal op een tik wacht.
func _bij(tot: String) -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(27)
	Staat.gegevens["gebleven"] = gebleven(tot)
	h.speel(27)
	await _tot_rust(h)
	_r = h.regie
	return h

## Een tik, en dan een poosje kijken: wat er gezegd wordt, en wat er klinkt.
func _tik(wat: String, beelden_n := 120) -> void:
	zei.clear()
	klonk.clear()
	bord = ""
	Geluid.begint.connect(_klinkt)
	var was := ""
	_r._zei_bij.clear()
	waar(_r.wereld.vlakken().has(wat), "op %s kan het kind tikken: %s" % [wat, _r.wereld.vlakken().keys()])
	if _r.wereld.vlakken().has(wat): _r.wereld.tik(_r.wereld.vlakken()[wat].get_center())
	for i in beelden_n:
		await beelden()
		if _r._spreekt != was and _r._spreekt != "": zei.append(_r._spreekt)
		was = _r._spreekt
		if is_instance_valid(_r.bord): bord = _r.bord.woord
		if _r.naambord.hangt(): bord = _r.naambord.bordje.woord
	Geluid.begint.disconnect(_klinkt)

## Een bord in de plek leest zichzelf voor, en gaat weer weg.
func _leest(wat: String, woord: String) -> void:
	await _tik(wat, 60)
	gelijk(bord, woord, wat)
	for i in 1500:
		if _r.bord == null or not is_instance_valid(_r.bord): break
		await beelden()

func _klinkt_er(wat: String) -> bool: return klonk.any(func(k: String) -> bool: return k.begins_with(wat))

func test_voor_ze_een_plekje_heeft() -> void:
	var h := await _bij("vogel")
	gelijk(_r._wacht["wat"], "dier:ooievaar", "het verhaal wacht op de ooievaar")
	for q: Array in [["ding:paalbord", ["daar_woont_nog_niemand"], "brom"], ["ding:mand", [], "mand_zucht"], ["ding:lijst", [], "pen_krast"], ["uitgang:zeepoort", ["wacht_eerst_een_plekje"], ""]]:
		await _tik(q[0])
		gelijk(zei, q[1], q[0])
		waar(q[2] == "" or _klinkt_er(q[2]), "%s klinkt: %s" % [q[0], klonk])
		gelijk(_r._wacht["wat"], "dier:ooievaar", "na %s wacht het verhaal nog steeds" % q[0])
	gelijk(_r.wereld.dier("nabil").houding, "schrijft", "en Nabil schrijft weer verder")
	await _eind(h)

## Is Qaaf thuis, dan wonen Kaaf en Qaaf in de schelpen, en die twee komen het eerst.
func test_de_schelpen() -> void:
	var h := await _bij("qaaf")
	_r.wereld.tik(_r.wereld.vlakken()["ding:schelpenmand"].get_center())
	for i in 200:
		await beelden()
		if _r.groot is SchelpVlak: break
	waar(_r.groot is SchelpVlak, "de schelpen liggen er")
	gelijk(Schelpen.paren()[-1], ["kaaf", "qaaf"], "met Kaaf en Qaaf voorop")
	await _eind(h)

## Na stap 5: ze klappert, en bij nog een tik hangt haar naam ernaast. En op het kaartje aan haar poot staan twee letters.
func test_qamar_op_haar_paal() -> void:
	var h := await _bij("druppels")
	gelijk(_r._wacht["wat"], "boot", "het verhaal wacht op de boot")
	await _tik("dier:ooievaar", 60)
	waar(_klinkt_er("klepper") and bord == "", "klep-klep-klep: %s" % [klonk])
	await _tik("dier:ooievaar", 30)
	for i in 3000:
		await beelden()
		if _r.naambord.hangt(): bord = _r.naambord.bordje.woord
		if _r._spreekt != "" and not _r._spreekt in zei: zei.append(_r._spreekt)
		if "dat_betekent_ook_maan" in zei and _r._spreekt == "" and not _r.naambord.hangt(): break
	gelijk(bord, "qamar", "en dan haar naam")
	waar("dat_betekent_ook_maan" in zei, "en Stip zegt wat dat nog meer is: %s" % [zei])
	await _tik("ding:nestkaart")
	gelijk(zei, ["qamar_dat_is_van_mijn_nest"], "het kaartje")
	await _leest("ding:paalbord", "laqlaq")
	gelijk(_r._wacht["wat"], "boot", "en het verhaal wacht nog")
	await _eind(h)

## De mast, het zeil, de romp en het bordje: allemaal de boot.
func test_alles_van_de_boot_telt() -> void:
	for ding: String in ["boot", "mast", "zeil"]:
		var h := await _bij("druppels")
		_r.wereld.tik(_r.wereld.vlakken()["ding:" + ding].get_center())
		for i in 400:
			await beelden()
			if "boot" in _r.stappen: break
		waar("boot" in _r.stappen, "met een tik op %s fluistert de boot: %s" % [ding, _r.stappen])
		await _eind(h)

## Na stap 7: het hondje blaft of kwispelt, en met een tik op het bordje van de mand mag het kind nog eens kiezen.
func test_nog_eens_kiezen() -> void:
	var h := await _bij("zeil")
	gelijk(_r._wacht["wat"], "kistdoek", "het verhaal wacht op de kist")
	await _tik("dier:hond", 40)
	waar(_klinkt_er("hond_blaft"), "het hondje blaft: %s" % [klonk])
	for q: Array in [["ding:zeil", "nahnoe_hoenaa"], ["ding:boot", "qaarib"]]: await _leest(q[0], q[1])
	_r.wereld.tik(_r.wereld.op_scherm(Vector2(31, 300)))
	for i in 1500:
		await beelden()
		if _r._wacht["soort"] == "schrijf": break
	gelijk(_r._wacht["wat"], "kaaf", "eerst stond er qalb, en nu komt Kaaf het eerst")
	await _eind(h)
