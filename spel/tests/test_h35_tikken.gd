# SPDX-License-Identifier: GPL-3.0-or-later
extends H35proef
## Rondkijken in de laatste nacht ("Waar je op kunt tikken" in VERHAAL-7.md, hoofdstukje 5): het wiel, het glas, de toren van ver, het zomerraam, de trommel, de onderste tree, het achtste bord, en jouw naam.

var hoort: Array[String] = []
func _hoor(naam: String, _db: float) -> void: hoort.append(naam.get_file())
func _klonk(wat: String) -> bool: return hoort.any(func(n: String) -> bool: return n.begins_with(wat))
func _leeg() -> void:
	hoort.clear()
	zinnen.clear()

func test_de_lamp() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(768, 1024)]:
		var r := await _na("trap", maat)
		if await _wacht_op(r, "leuning"):
			_tik_op("wiel")
			await _wacht(func() -> bool: return r.groot is LampVlak and r.groot.groot, "%s: het wiel is om mee te spelen" % maat)
			await _s(1.0)
			if is_instance_valid(r.groot): r.lampje_weg()
			await _wacht(func() -> bool: return not is_instance_valid(r.groot), "%s: en weer weg" % maat)
			await _s(1.0)
			gelijk([r._wacht["wat"], r.is_af("leuning")], ["leuning", false], "%s: het verhaal wachtte" % maat)
		await _eind()

func test_de_onderste_tree() -> void:
	var r := await _na("grond")
	if await _wacht_op(r, "boot"):
		_leeg()
		_tik_op("treebord")
		await _wacht(func() -> bool: return "baba_heerlijk_grond" in zinnen, "heerlijk, grond")
	await _eind()

func test_de_kade() -> void:
	Geluid.begint.connect(_hoor)
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var r := await _na("dans", maat)
		if await _wacht_op(r, "dier:baba"):
			_leeg()
			_tik_op("trommel7")
			await _wacht(func() -> bool: return _klonk("druppel_trommel"), "%s: tok" % maat)
			await _s(1.0)
			_tik_op("toren7")
			await _wacht(func() -> bool: return _beeld_van("toren7") in ["toren7#1", "toren7#2"] and r.wereld._zoom.z > 1.0, "%s: in het hoogste raam zwaait iemand" % maat)
			await _wacht(func() -> bool: return r.wereld._zoom.z == 1.0 and _beeld_ligt_stil(r.wereld) and not r.bezig() and not r.grapjes.is_empty(), "%s: en weer gewoon" % maat)
			await _s(1.5)
			_leeg()
			_tik_op("toren7")
			await _wacht(func() -> bool: return "ar/woord_dajf" in stemmen, "%s: nog een tik: twee aan de thee, en het bord zegt dajf" % maat)
			await _wacht(func() -> bool: return r.wereld._zoom.z == 1.0, "%s: en weer gewoon" % maat)
			await _s(1.0)
			waar(not r.is_af("naar_huis"), "%s: tot het kind op Baba tikt mag het spelen" % maat)
		await _eind()
	Geluid.begint.disconnect(_hoor)

func test_de_werkplaats() -> void:
	var r := await _na("anaa")
	if await _wacht_op(r, "verfkast"):
		_leeg()
		_tik_op("misbaahbord")
		await _wacht(func() -> bool: return "misbaah_dat_is_een_lamp" in zinnen, "het achtste bord")
		await _uitgepraat()
		await _s(0.5)
		_leeg()
		_tik_op("naambord")
		await _wacht(func() -> bool: return r.groot is EigenNaam, "een tik op jouw naam: verder schrijven")
		gelijk(zinnen, [], "en niemand zegt er iets over")
		if r.groot is EigenNaam: _tik_midden(r.groot.get_node("toeter_klaar"))
		await _wacht(func() -> bool: return not is_instance_valid(r.groot), "klaar")
	await _eind()

## Het belletje van verhaal 5 rinkelt in de maat als Rana of Nabil het kreeg.
func test_het_belletje() -> void:
	Geluid.begint.connect(_hoor)
	for q: Array in [["belletje_rana", true], ["belletje_nabil", true], ["belletje_toren", false], ["", false]]:
		var r := await _na("trommel", Vector2i(360, 640), {q[0]: true} if q[0] != "" else {})
		_leeg()
		await _wacht(func() -> bool: return "ik_ben_heel_groot" in zinnen, "de dans")
		gelijk(_klonk("belletje_klein"), q[1], "belletje: %s" % q[0])
		await _eind()
	Geluid.begint.disconnect(_hoor)

## Elke uitgang is dicht: het verhaal brengt je zelf overal heen.
func test_niemand_loopt_weg() -> void:
	for q: Array in [["deur", "trapgat", "lampdeur"], ["grond", "trapgat", "rots"], ["dans", "plein", "kade"], ["anaa", "plein", "werkplaats"]]:
		var r := await _na(q[0])
		await _wacht(func() -> bool: return r._wacht["soort"] == "tik" and r._vrij(), "%s: het verhaal wacht" % q[0])
		_leeg()
		r.wereld.uitgang.emit(q[1])
		await _wacht(func() -> bool: return "nog_niet_klaar" in zinnen, "%s: we zijn hier nog niet klaar" % q[0])
		gelijk(r.reis.plek, q[2], "%s: je blijft" % q[0])
		await _eind()

## Een kind dat bij de dans maar blijft trommelen wordt er niet uitgehaald, en komt er ook weer uit.
func test_blijven_trommelen() -> void:
	var r := await _na("trommel")
	if await _wacht(func() -> bool: return r.wereld.toneel().has_node("schaduwdans"), "ze dansen"):
		var begon := tijd
		var straks := [0.0]
		await _wacht(func() -> bool:
			if tijd > straks[0]:
				straks[0] = tijd + 1.0
				_tik_op("trommel7")
			return not r.wereld.toneel().has_node("schaduwdans"), "en een keer is het uit")
		waar(tijd - begon > 30.0 and tijd - begon < 115.0, "het danste %.0f tellen" % (tijd - begon))
		await _wacht(func() -> bool: return r.is_af("dans"), "en dan verder")
	await _eind()
