# SPDX-License-Identifier: GPL-3.0-or-later
extends H15proef
## Rondkijken in de nacht ("Waar je op kunt tikken" in VERHAAL-3.md, hoofdstukje 5): de trappen, de letters op de leuningen, het ronde bordje, de haan, de boekdeur, het dak, en de wand van Baba.

var hoort: Array[String] = []

func _hoor(naam: String, _db: float) -> void: hoort.append(naam.get_file())

## Zolang de pijl draait mag het kind overal op tikken. Zo lang het bezig blijft wacht het verhaal.
func test_zolang_de_pijl_draait() -> void:
	Geluid.begint.connect(_hoor)
	var r := await _na("")
	if await _tot("welke_trap", "tik") and await _uitgepraat():
		zinnen.clear()
		_tik_op("wijzer")
		await _wacht(func() -> bool: return "haan_ik_word_duizelig" in zinnen, "de haan wordt duizelig")
		waar("wijzer_piept" in hoort, "en de wijzer piept")
		await _uitgepraat()
		zinnen.clear()
		stemmen.clear()
		_tik_op("rondbord")
		await _wacht(func() -> bool: return "aw_dat_is_of" in zinnen, "aw, dat is: of")
		gelijk(zinnen.filter(func(z: String) -> bool: return z != "woord_aw"), ["au_deed_je_je_pijn", "aw_dat_is_of"], "eerst denkt Stip dat je je pijn deed")
		gelijk(stemmen[0], "ar/woord_aw", "het bordje leest zichzelf voor")
		await _uitgepraat()
		zinnen.clear()
		var hoogst := [0.0]
		_tik_op("trap_links")
		await _wacht(func() -> bool:
			hoogst[0] = maxf(hoogst[0], r.wereld.dier("maatje").hoogte)
			return hoogst[0] >= 15.0, "Stip hupt drie treden op")
		await _wacht(func() -> bool: return "te_donker_eerst_de_wijzer" in zinnen, "te donker")
		await _tot("kies", "schrijf")
		gelijk(r.wereld.dier("maatje").hoogte, 0.0, "en ze staat weer beneden als het kind gaat schrijven")
	Geluid.begint.disconnect(_hoor)
	await _eind()

## Een tik op Miem of op Sien: hij zegt wat hij hier zegt, en de pijl draait naar hem toe. Ook terwijl het tekenvlak open is.
func test_de_letters_op_de_leuning() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(768, 1024)]:
		var r := await _na("", "rechts", maat)
		if await _tot("kies", "schrijf") and await _uitgepraat():
			await _s(1.0)
			var wijzer: Node2D = r.wereld.toneel().get_node("wijzer_met_de_haan")
			for q: Array in [["sien", "stuk_saa", 4], ["miem", "stuk_mie", 0]]:
				var hij: Control = r.wereld.toneel().get_node("leuning_" + q[0])
				var v := Rect2(hij.get_global_transform() * Vector2.ZERO, Vector2.ZERO).expand(hij.get_global_transform() * hij.size)
				waar(minf(v.size.x, v.size.y) >= 47.9, "%s: %s is groot genoeg voor een vinger: %s" % [maat, q[0], v.size])
				waar(not r.vlak.get_global_rect().has_point(v.get_center()) and Rect2(0, 0, maat.x, maat.y).has_point(v.get_center()), "%s: %s zit boven het tekenvlak: %s" % [maat, q[0], v])
				stemmen.clear()
				_tik(v.get_center())
				await _wacht(func() -> bool: return "ar/" + q[1] in stemmen, "%s: %s zegt wat hij hier zegt" % [maat, q[0]])
				gelijk(wijzer.stand, q[2], "%s: en de pijl draait naar hem toe" % maat)
				await _uitgepraat()
			gelijk(r._wacht["soort"], "schrijf", "%s: het verhaal wacht gewoon op zijn letter" % maat)
		await _eind()

## Op de andere trap is het donker: Stip hupt een tree op, en komt terug. De boekdeur snurkt, en het bord van de wijzer leest zich voor.
func test_na_het_kiezen() -> void:
	Geluid.begint.connect(_hoor)
	for kant: String in KANTEN:
		var r := await _na("wijzer", kant)
		if await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "het verhaal wacht op de trap"):
			await _uitgepraat()
			zinnen.clear()
			_tik_op("trap_links" if kant == "rechts" else "trap_rechts")
			await _wacht(func() -> bool: return "daar_is_het_donker" in zinnen, "%s: daar is het donker" % kant)
			await _uitgepraat()
			await _s(1.5)
			gelijk([r.reis.plek, r._wacht["wat"]], ["grotetrap", "trap_" + kant], "%s: en het verhaal wacht op de trap met licht" % kant)
			hoort.clear()
			_tik_op("boekdeur")
			await _wacht(func() -> bool: return "nu_is_het_echt_nacht" in zinnen, "nu is het echt nacht")
			waar("snurk_reus" in hoort, "de leeuw snurkt zo hard als tien toeters")
			await _uitgepraat()
			_tik_op("wijzerbord")
			await _wacht(func() -> bool: return r.bord != null, "het bord van de wijzer komt naar je toe")
			gelijk(r.bord.woord if r.bord != null else "", {"rechts": "jamien", "links": "jasaar"}[kant], "met zijn eigen woord")
			await _wacht(func() -> bool: return r.bord == null, "en gaat weer weg")
		await _eind()
	Geluid.begint.disconnect(_hoor)

func test_op_het_dak() -> void:
	Geluid.begint.connect(_hoor)
	var r := await _na("toren")
	if await _wacht(func() -> bool: return r._wacht["wat"] == "tas:leeuwenbord", "het verhaal wacht op het bord van de leeuw"):
		await _uitgepraat()
		hoort.clear()
		_tik_op("hut")
		await _wacht(func() -> bool: return "snurk" in hoort, "Rana snurkt")
		_tik_op("rand")
		await _wacht(func() -> bool: return "best_hoog" in zinnen, "best hoog")
		await _uitgepraat()
		zinnen.clear()
		r.wereld.uitgang.emit("werkplaats")
		await _wacht(func() -> bool: return "nog_niet_klaar" in zinnen, "we zijn hier nog niet klaar")
		gelijk(r.reis.plek, "dak", "je blijft op het dak")
	Geluid.begint.disconnect(_hoor)
	await _eind()

## Aan de wand zijn twee borden nu helemaal wakker. Bij dat van de winkel slaapt alleen nog een tekentje, en de andere brommen.
func test_de_wand_van_baba() -> void:
	Geluid.begint.connect(_hoor)
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(768, 1024)]:
		var r := await _na("rana", "rechts", maat)
		if await _wacht(func() -> bool: return r._wacht["wat"] == "verfkast", "het verhaal wacht op de kast"):
			await _uitgepraat()
			for q: Array in [["wand_1", "kitaab", ""], ["wand_6", "sarier", "sarier_dat_is_een_bed"], ["wand_8", "", "daar_slaapt_een_tekentje"], ["wand_5", "", "die_slapen_nog"]]:
				zinnen.clear()
				hoort.clear()
				var m: Array = r.kade["borden"][q[0]]["midden"]
				_tik(r.wereld.get_global_transform() * r.wereld.op_scherm(Vector2(m[0], m[1])))
				if q[1] != "":
					await _wacht(func() -> bool: return r.bord != null, "%s: %s komt naar je toe" % [maat, q[1]])
					gelijk(r.bord.woord if r.bord != null else "", q[1], "%s: %s leest zijn eigen woord" % [maat, q[0]])
					await _wacht(func() -> bool: return r.bord == null, "en gaat weer weg")
				if q[2] != "": await _wacht(func() -> bool: return q[2] in zinnen, "%s: %s: %s" % [maat, q[0], q[2]])
				if q[1] == "": waar(hoort.any(func(n: String) -> bool: return n.begins_with("brom")), "%s: %s bromt" % [maat, q[0]])
				await _uitgepraat()
				await _s(0.6)
			gelijk(r._wacht["wat"], "verfkast", "%s: het verhaal wacht gewoon" % maat)
		await _eind()
	Geluid.begint.disconnect(_hoor)

## Is je eigen bord af, dan leest dat zich ook voor, in jouw kleur. En Rana slaapt gewoon door.
func test_je_eigen_bord() -> void:
	Geluid.begint.connect(_hoor)
	var r := await _na("bord")
	if await _wacht(func() -> bool: return r._wacht["wat"] == "verfkast", "het verhaal wacht op het bed"):
		await _uitgepraat()
		stemmen.clear()
		var m: Array = r.kade["borden"]["bed"]["midden"]
		_tik(r.wereld.get_global_transform() * r.wereld.op_scherm(Vector2(m[0], m[1])))
		await _wacht(func() -> bool: return r.bord != null, "het komt naar je toe")
		waar(r.bord != null and r.bord.schrift() is Streken, "met de streken van het kind")
		await _wacht(func() -> bool: return r.bord == null, "en gaat weer weg")
		gelijk(stemmen.back(), "ar/woord_arnab", "arnab")
		await _s(0.6)
		hoort.clear()
		zinnen.clear()
		_tik_op("dier:rana")
		await _wacht(func() -> bool: return "snurk" in hoort, "Rana snurkt")
		gelijk(zinnen, [], "en zegt niets")
	Geluid.begint.disconnect(_hoor)
	await _eind()
