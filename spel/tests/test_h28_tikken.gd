# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken" en "Als het anders loopt" bij hoofdstukje 3 in docs/VERHAAL-6.md.

var zei: Array[String] = []
var klonk: Array[String] = []
var bord := ""                         ## welk bord er naar je toe kwam
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)

## Het hoofdstukje, met dit al af, op het moment dat het verhaal op een tik wacht.
func _bij(af: String) -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	H28Stand.leg_klaar(af)
	h.speel(28)
	await _tot_rust(h)
	_r = h.regie
	return h

## Een tik, en dan een poosje kijken: wat er gezegd wordt, en wat er klinkt.
func _tik(wat: String, beelden_n := 260) -> void:
	zei.clear()
	klonk.clear()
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
	Geluid.begint.disconnect(_klinkt)

func _klinkt_er(wat: String) -> bool: return klonk.any(func(k: String) -> bool: return k.begins_with(wat))

func test_op_de_steiger() -> void:
	var h := await _bij("berg")
	gelijk(_r._wacht["wat"], "kist", "het verhaal wacht op de kist")
	await _tik("ding:sleutel")
	gelijk([bord, zei.slice(-1), _klinkt_er("sleutel_rinkelt")], ["miftaah", ["miftaah_dat_is_een_sleutel"], true], "de sleutel")
	await _tik("ding:zeil")
	gelijk(bord, "nahnoe_hoenaa", "het zeil")
	await _tik("dier:ooievaar")
	waar(_klinkt_er("klepper"), "Qamar klappert: %s" % [klonk])
	gelijk(_r._wacht["wat"], "kist", "en het verhaal wacht nog steeds op de kist")
	await _eind(h)

func test_het_kaartje_van_nabil() -> void:
	var h := await _bij("fataha")
	await _tik("ding:petkaart")
	gelijk([bord, _r.wereld.dier("nabil").houding], ["fataha", "trots"], "fataha! En Nabil staat iets rechter")
	await _tik("ding:kist")
	gelijk(bord, "habl", "op de kist staat touw")
	await _eind(h)

func test_het_oog() -> void:
	var h := await _bij("slap")
	gelijk(_r._wacht["wat"], "touw", "het verhaal wacht op het touw")
	await _tik("ding:oogbord")
	gelijk(bord, "ajn_oog", "het bord van licht")
	await _eind(h)
	h = await _bij("sleep")
	await _tik("dier:walvis", 40)
	gelijk(bord, "", "eerst knipoogt hij alleen")
	await _tik("dier:walvis")
	gelijk([bord, zei.slice(-1)], ["hoet", ["hoet_dat_is_een_walvis"]], "nog een tik, en er staat hoe hij heet")
	await _tik("ding:touw")
	gelijk([bord, _klinkt_er("touw_strak")], ["ma_a", true], "het bordje aan het touw, en een rukje")
	for wie: String in ["speler", "maatje"]: gelijk([_r.wereld.dier(wie).houding, _r.wereld.dier(wie).plaat.contains("zwemvest")], ["zit", true], "%s zit nog in de boot, met zwemvest" % wie)
	await _eind(h)
