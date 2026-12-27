# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken" en "Waar Stip op wijst" bij hoofdstukje 4 in docs/VERHAAL-7.md, bij de trap en bij de deur.

var zei: Array[String] = []
var klonk: Array[String] = []
var bord := ""                         ## welk bord er naar je toe kwam
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)

func _bij(tot: String) -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(34)
	Staat.gegevens["gebleven"] = H34Zwerver.gebleven(tot)
	h.speel(34)
	await _tot_rust(h)
	_r = h.regie
	return h

## Een tik, en dan een poosje kijken: wat er gezegd wordt, en wat er klinkt.
func _tik(wat: String, beelden_n := 120, waar_ := Vector2(0.5, 0.5)) -> void:
	zei.clear()
	klonk.clear()
	Geluid.begint.connect(_klinkt)
	var was := ""
	bord = ""
	_r._zei_bij.clear()
	waar(_r.wereld.vlakken().has(wat), "op %s kan het kind tikken" % wat)
	if _r.wereld.vlakken().has(wat): _r.wereld.tik(_r.wereld.vlakken()[wat].position + _r.wereld.vlakken()[wat].size * waar_)
	for i in beelden_n:
		await beelden()
		if _r._spreekt != was and _r._spreekt != "": zei.append(_r._spreekt)
		was = _r._spreekt
		if is_instance_valid(_r.bord): bord = _r.bord.woord
	Geluid.begint.disconnect(_klinkt)

func _klinkt_er(wat: String) -> bool: return klonk.any(func(k: String) -> bool: return k.begins_with(wat))

func test_bij_de_deur() -> void:
	var h := await _bij("boven")
	gelijk(_r._wacht["wat"], "krijtmuur", "het verhaal wacht op de muur")
	await _tik("ding:lampdeur", 120, Vector2(0.2, 0.8))      # Sabir zit midden op de deur
	waar("dicht_er_mist_een_letter" in zei and _klinkt_er("koper_bonk"), "bonk. Dicht. Er mist een letter: %s %s" % [zei, klonk])
	await _tik("ding:lampbord")
	waar(_klinkt_er("brom"), "het bord bromt: %s" % [klonk])
	await _tik("ding:slak")
	waar(_klinkt_er("slak"), "Sabir kijkt: %s" % [klonk])
	_r.praten.laatste["baba"] = "baba_zo_durf_ik_wel"        # zo is het als het kind net boven is
	await _tik("dier:baba")
	gelijk(zei, [], "Baba zegt hier niet nog eens iets over de lijn van beneden")
	await _tik("ding:rondraam")
	gelijk(_r._wacht["wat"], "krijtmuur", "en het verhaal wacht nog steeds")
	await _eind(h)

func test_de_haakjes() -> void:
	var h := await _bij("noeqta")
	gelijk(_r._wacht["wat"], "lampdeur", "het verhaal wacht op de deur")
	for q: Array in [["haak_0", "arnab"], ["haak_1", "qitt"], ["haak_2", "noeqta"]]:
		await _tik("ding:" + q[0], 200)
		gelijk(bord, q[1], "%s leest zichzelf voor" % q[0])
	await _tik("ding:krijtmuur")
	waar(_klinkt_er("krijt_brokkelt"), "een woord brokkelt af: %s" % [klonk])
	gelijk([_r._wacht["wat"], PratendPortret.portret("stip")], ["lampdeur", "stip@bordje"], "het verhaal wacht nog, en Stip heeft haar bordje om")
	await _eind(h)

## Wat Stip noemt: elke tik daarop telt.
func test_wat_ze_noemt_telt() -> void:
	for q: Array in [["pijl", "trap", "treden"], ["pijl", "trap", "pijl"], ["pijl", "trap", "lijn"], ["haken", "haakje", "haak_0"], ["haken", "haakje", "haak_2"], ["noeqta", "deur", "lampdeur"], ["noeqta", "deur", "lampbord"], ["noeqta", "deur", "slak"]]:
		var h := await _bij(q[0])
		_r.wereld.tik(_r.wereld.vlakken()["ding:" + q[2]].get_center())
		for i in 900:
			await beelden()
			if q[1] in _r.stappen: break
		waar(q[1] in _r.stappen, "een tik op %s telt bij %s" % [q[2], q[1]])
		await _eind(h)
	await beelden()

## In het donker hangen er nog geen letters.
func test_eerst_is_het_donker() -> void:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(34)
	h.speel(34)
	for i in 40: await beelden()
	_r = h.regie
	if not _r.is_af("donker"): gelijk(_r._opschriften.keys(), [], "nog geen letters")
	await _eind(h)

## Wie na het bordje in een oud hoofdstukje gaat spelen ziet Stip weer zonder.
func test_in_een_oud_hoofdstukje_niet() -> void:
	var h := await _bij("noeqta")
	waar(Stipje.bordje_om, "hier heeft ze het om")
	h.speel(3)
	for i in 30: await beelden()
	waar(not Stipje.bordje_om and PratendPortret.portret("stip") == "stip", "en in hoofdstukje 3 niet")
	await _eind(h)
