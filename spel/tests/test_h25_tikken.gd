# SPDX-License-Identifier: GPL-3.0-or-later
extends H25proef
## Rondkijken in de nacht ("Waar je op kunt tikken" in VERHAAL-5.md, hoofdstukje 5).

var hoort: Array[String] = []
func _hoor(naam: String, _db: float) -> void: hoort.append(naam.get_file())

func _leest(r: Regie, ding: String, woord: String) -> void:
	await _uitgepraat()
	stemmen.clear()
	var begon := [tijd - 3.0]
	if await _wacht(func() -> bool:
		if r.bord == null and tijd - begon[0] > 2.5:         # begon Stip net iets te zeggen, dan tikt het kind nog eens
			begon[0] = tijd
			_tik_op(ding)
		return r.bord != null, "%s komt naar je toe" % ding): gelijk(r.bord.woord, woord, "%s leest zijn eigen woord" % ding)
	await _wacht(func() -> bool: return r.bord == null, "en gaat weer weg")
	waar("ar/woord_" + woord in stemmen, "%s: %s" % [ding, stemmen])

## Voor het grote bord wakker is: het slaapt nog. Het blad, het vlaggetje en de poort lezen zichzelf voor, een brood kraakt, en je eigen bord boven de kruk leest zich voor in jouw kleur.
func test_bij_het_grote_bord() -> void:
	Geluid.begint.connect(_hoor)
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var r := await _na("nabil", maat)
		if await _wacht(func() -> bool: return r._wacht["wat"] == "stadsbord", "het verhaal wacht op het grote bord"):
			await _s(1.0)
			for q: Array in [["blad5", "findjaan"], ["vlag5", "chajr"], ["poortbord", "baab"]]: await _leest(r, q[0], q[1])
			await _uitgepraat()
			await _s(0.6)                                    # het bord is weg
			hoort.clear()
			_tik(r.wereld.get_global_transform() * r.wereld.op_scherm(Vector2(206, 212)))      # een van de grote broden
			await _wacht(func() -> bool: return hoort.any(func(n: String) -> bool: return n.begins_with("korst_kraakt")), "er wordt een stuk afgebroken: %s" % [r.wereld._wat(r.wereld.op_scherm(Vector2(206, 212)))])
			await _s(0.6)
			gelijk(r._wacht["wat"], "stadsbord", "%s: het verhaal wacht gewoon" % maat)
		await _eind()
	Geluid.begint.disconnect(_hoor)

## Is de stad wakker, dan leest het grote bord zich voor, en zegt de berg het na: nog twee keer.
func test_de_berg_zegt_het_na() -> void:
	var r := await _na("naam")
	if await _wacht(func() -> bool: return r._wacht["wat"] == "toren5", "het verhaal wacht op de toren"):
		await _leest(r, "stadsbord", "manaara")
		await _wacht(func() -> bool: return stemmen.count("ar/woord_manaara") >= 3, "en de berg zegt het na")
	await _eind()

## Het touw aan de lijn: een tik, en er wipt een lantaarntje.
func test_het_touw() -> void:
	Geluid.begint.connect(_hoor)
	var r := await _na("nabil")
	if await _wacht(func() -> bool: return r._wacht["wat"] == "stadsbord", "het verhaal wacht") and await _uitgepraat():
		await _s(1.0)
		hoort.clear()
		var v: Dictionary = r.vlakken()
		if not v.has("ding:touw"): fout("het touw is niet te pakken: %s" % [v.keys()])
		else: _tik(v["ding:touw"].get_center())
		await _wacht(func() -> bool: return "lampion_wip" in hoort, "er wipt een lantaarntje")
		gelijk(r._wacht["wat"], "stadsbord", "het verhaal wacht gewoon")
	Geluid.begint.disconnect(_hoor)
	await _eind()

## De bakplaat op het karretje, en het bordje dat het kind net schilderde.
func test_het_karretje_en_je_eigen_bordje() -> void:
	var r := await _na("nabil")
	if await _wacht(func() -> bool: return r._wacht["wat"] == "stadsbord", "het verhaal wacht") and await _uitgepraat():
		await _s(1.0)
		_tik_op("karretje5")
		await _wacht(func() -> bool: return is_instance_valid(r.groot), "de bakplaat ligt voor je")
	await _eind()
	r = await _na("donker")
	if await _wacht(func() -> bool: return r._wacht["wat"] == "toren5", "het verhaal wacht op de toren") and await _uitgepraat():
		await _s(1.0)
		await _leest(r, "pakjebord5", "hadieja")
	await _eind()

## Tussen de kopjes door is het laken te zien: een tik daar is ook een tik op het blad.
func test_tussen_de_kopjes() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]: for deel: Vector2 in [Vector2(-0.3, -0.3), Vector2(0.3, 0.3)]:
		var r := await _na("thee", maat)
		if await _wacht(func() -> bool: return r._wacht["wat"] == "blad5", "het verhaal wacht op het blad"):
			await _s(1.0)
			var v: Rect2 = r.wereld.vlakken()["ding:blad5"]
			_tik(r.wereld.get_global_transform() * (v.get_center() + v.size * deel))
			var begon := tijd
			await _wacht(func() -> bool: return "baba_ik_had_niets_anders" in zinnen, "Baba draait het om")
			waar(tijd - begon < 7.0, "%s: meteen: %.1f" % [maat, tijd - begon])
		await _eind()
