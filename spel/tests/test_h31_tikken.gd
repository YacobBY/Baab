# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken" en "Waar Stip op wijst" bij hoofdstukje 1 in docs/VERHAAL-7.md, op de rots en in het trapgat.

var zei: Array[String] = []
var klonk: Array[String] = []
var bord := ""                         ## welk bord er naar je toe kwam
var slak: Array[String] = []           ## alle beeldjes die Sabir liet zien
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)
func _klinkt_er(wat: String) -> bool: return klonk.any(func(k: String) -> bool: return k.begins_with(wat))

## Het hoofdstukje, met dit al af, op het moment dat het verhaal op een tik wacht.
func _bij(af: Array) -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(31)
	Staat.gegevens["gebleven"] = {"hoofdstuk": 31, "tot": af[-1]}.merged(H31Echt.zo_staat_het(af))
	h.speel(31)
	await _tot_rust(h)
	_r = h.regie
	return h

## Een tik, en dan een poosje kijken: wat er gezegd wordt, en wat er klinkt.
func _tik(wat: String, beelden_n := 120) -> void:
	zei.clear()
	klonk.clear()
	slak.clear()
	Geluid.begint.connect(_klinkt)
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
		if _r.reis.plek == "trapgat":
			var naam := str(_r.wereld.ding("slak").get("naam", ""))
			if not naam in slak: slak.append(naam)
	Geluid.begint.disconnect(_klinkt)

func test_op_de_rots() -> void:
	var h := await _bij(H31Echt.TOT_DE_DEUR)
	gelijk(_r._wacht["wat"], "torendeur", "het verhaal wacht op de deur")
	for q: Array in [["ding:zeewier", "wier_plets"], ["ding:plas", "krab_klik"], ["ding:walvis", "walvis_pfff"], ["dier:hond", "touw_trek"]]:
		await _tik(q[0])
		gelijk(zei, [], "bij %s zegt niemand iets" % q[0])
		waar(_klinkt_er(q[1]), "%s klinkt: %s" % [q[0], klonk])
		gelijk(_r._wacht["wat"], "torendeur", "na %s wacht het verhaal nog steeds" % q[0])
	gelijk(_r.wereld.ding("wierplukje")["naam"], "wierplukje#0", "het zeewier ligt op de steen")
	await _eind(h)

## De kop van de wachter: hij krabt zich, en het verhaal wacht nog.
func test_de_wachter() -> void:
	var h := await _bij(H31Echt.TOT_DE_MAND)
	gelijk(_r._wacht["wat"], "dier:wachter", "het verhaal wacht op zijn poot")
	await _tik("dier:wachter", 60)
	await _tot_rust(h)
	gelijk(_r._wacht["wat"], "mand", "en dan op de mand")
	await _tik("dier:wachter")
	gelijk(zei, ["wachter_er_kriebelt_iets"], "er kriebelt iets")
	gelijk(_r._wacht["wat"], "mand", "en het verhaal wacht nog op de mand")
	await _eind(h)

func test_sabir_en_het_trapgat() -> void:
	var h := await _bij(H31Echt.TOT_DE_ZOMER)
	gelijk(_r._wacht["wat"], "zomerdeur", "het verhaal wacht op de deur van de zomer")
	await _tik("ding:slak")
	gelijk(zei, ["sabir"], "Stip zegt hoe hij heet")
	await _tik("ding:slak", 300)
	gelijk(bord, "saabir", "nog een tik, en zijn bordje leest zichzelf voor")
	waar(_r._opschriften.has("sabir"), "en het hangt naast hem")
	await _tik("ding:sabirbord", 300)
	gelijk(bord, "saabir", "en een tik op het bordje ook")
	await _tik("ding:trapgat", 6)
	waar(_r.groot is GatVlak, "het trapgat van dichtbij: %s" % [_r.groot])
	gelijk(_r._wacht["wat"] != "", true, "en het verhaal wacht nog")
	await _eind(h)

func test_de_zomer() -> void:
	var h := await _bij(H31Echt.TOT_BOVEN)
	gelijk(_r._wacht["wat"], "trapop", "het verhaal wacht op de trap")
	await _tik("ding:zomerdeur", 300)
	gelijk(bord, "sajf", "het bord van de zomer leest zichzelf voor")
	waar(_klinkt_er("warm_puf"), "en er waait warme lucht uit: %s" % [klonk])
	await _eind(h)

## Een tik telt op alles wat Stip noemde.
func test_waar_stip_op_wijst() -> void:
	for q: Array in [[H31Echt.TOT_DE_DEUR, ["torendeur", "torenbord"], "deur"], [H31Echt.TOT_DE_SLAK, ["slak"], "slak"], [H31Echt.TOT_DE_ZOMER, ["zomerdeur", "zomerbord"], "zomer"]]:
		for ding: String in q[1]:
			var h := await _bij(q[0])
			_r.wereld.tik(_r.wereld.vlakken()["ding:" + ding].get_center())
			for i in 1500:
				await beelden()
				if q[2] in _r.stappen: break
			waar(q[2] in _r.stappen, "met een tik op %s begint %s: %s" % [ding, q[2], _r.stappen])
			await _eind(h)
