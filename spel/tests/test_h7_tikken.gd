# SPDX-License-Identifier: GPL-3.0-or-later
extends H7proef
## De tabellen van hoofdstukje 7 uit VERHAAL-2.md: waar je op kunt tikken, en wat er gebeurt als het kind iets anders doet.

func _naam(ding: String) -> String: return str(h.regie.wereld.ding(ding)["naam"])

## Tikt, en geeft wat er daarna gezegd wordt.
func _zegt_bij(wat: String) -> Array:
	zinnen.clear()
	_tik_op(wat)
	await _s(3.5)
	await _uitgepraat()
	return zinnen.duplicate()

## Voor stap 3: de strikken giechelen en duiken weg, de tuinman schenkt thee, in de kruiwagen ligt een deken, de boom moet wachten, en in de ton woont een kikker.
func test_voor_er_iets_groeit() -> void:
	var r := await _na("zoek")
	if await _wacht(func() -> bool: return r._wacht["wat"] == "regenton" or _schrijft(r), "de gieter is leeg") and await _uitgepraat():
		gelijk(await _zegt_bij("glas"), ["tuinman_nog_een_glaasje"], "jouw thee")
		gelijk(await _zegt_bij("kruiwagen"), ["slaapt_hier_iemand"], "de kruiwagen")
		gelijk(await _zegt_bij("moerbeiboom"), ["tuinman_eerst_de_bloemen"], "de boom")
		waar(r.is_af("zoek") and not r.is_af("noen"), "het verhaal wacht gewoon op water")
		_tik_op("strik_rood")
		await _wacht(func() -> bool: return _naam("strik_rood").begins_with("strik_rood#duikt"), "de strik duikt weg")
		_tik_op("bloembedbord")
		await _wacht(func() -> bool: return _naam("strik_geel").begins_with("strik_geel#duikt"), "een tik op het bord: er giechelt iemand")
		await _s(2.0)
		_tik_op("klimop")
		await _s(0.5)
		_tik_op("regenton")
		await _wacht(func() -> bool: return _naam("regenton").begins_with("regenton#kikker"), "er springt een kikker uit de ton")
		await _wacht(func() -> bool: return "vol_niet_morsen" in zinnen, "en dan is de gieter vol")
	await _eind()

func _schrijft(r: Regie) -> bool:
	if r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak): _schrijf(r.vlak)
	return false

## Na stap 3: een plant wiebelt en zegt wie hij is, en op het losse stokje groeit wat het kind schrijft. Steeds in de plaats van de vorige.
func test_de_planten_en_het_losse_stokje() -> void:
	var r := await _na("dorst")
	if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "bloembed"}, "het verhaal wacht op de bloemen") and await _uitgepraat():
		for q: Array in [["stok_1", "noen"], ["stok_2", "baa"], ["stok_3", "taa"], ["stok_4", "waaw"]]: gelijk(await _zegt_bij(q[0]), ["naam_" + q[1], "klank_" + q[1]], "de plant op %s" % q[0])
		for letter: String in ["alif", "raa"]:
			_tik_op("stok_los")
			if not await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "een leeg bordje"): break
			_schrijf_zomaar(r.vlak, letter)
			await _wacht(func() -> bool: return Staat.gegevens["planten"].get("los", {}).get("wie", "") == letter, "%s groeit" % letter)
			await _wacht(func() -> bool: return r.vlak == null and r._spreekt == "" and is_instance_valid(r._opschriften.get("plant_los")) and not r._opschriften["plant_los"].groeit(), "en is volgroeid")
		gelijk(Staat.gegevens["planten"]["los"]["wie"], "raa", "alleen de laatste blijft staan")
		waar(not r.is_af("ruilen"), "en het verhaal wacht gewoon op de bloemen")
	await _eind()

## Het kind schrijft deze letter, uit het hoofd.
func _schrijf_zomaar(v: TekenVlak, letter: String) -> void:
	var romp := Schrijver.romp(letter + "_los")
	var schaal := minf(v.size.x, v.size.y) / 230.0
	var zet := Transform2D(0.0, Vector2.ONE * schaal, 0.0, v.size * 0.5 - Schrijver.kader(romp).get_center() * schaal)
	for lijn: PackedVector2Array in romp:
		_pen_neer(v, zet * lijn[0])
		for p in lijn: _pen_naar(v, zet * p)
		_pen_op(v)

## Schrijft het kind op een stokje een andere letter die het kent, dan groeit die ook en zegt zijn naam. Daarna waait het bordje leeg, en vraagt het vlak het nog eens.
func test_een_andere_letter_op_het_bordje() -> void:
	var r := await _na("noen")
	if await _tot("baa", "schrijf"):
		gelijk(r.paneel.tekst(), Zinnen.tekst("tuinman_en_deze"), "de tuinman vraagt wie het wordt, en niet wie hij wil: zijn naam komt van het kind")
		_schrijf_zomaar(r.vlak, "raa")
		await _wacht(func() -> bool: return "naam_raa" in zinnen, "Raa groeit, en zegt zijn naam")
		await _wacht(func() -> bool: return r._wacht == {"soort": "schrijf", "wat": "baa"} and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "en dan wacht het bordje weer op Baa")
		waar(not Staat.gegevens["planten"].has("2"), "er is nog niets bewaard")
		await _tot("taa")
		gelijk(Staat.gegevens["planten"]["2"]["wie"], "baa", "aan het eind staat Baa er")
	await _eind()

## Een bord dat licht geeft leest zichzelf voor, ook terwijl het verhaal op een strik wacht.
func test_het_bord_leest_zich_voor() -> void:
	var r := await _na("banaat")
	if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "strik_rood"} and r._spreekt == "", "het verhaal wacht op een strik"):
		_tik_op("bloembedbord")
		await _wacht(func() -> bool: return is_instance_valid(r.bord) and r.bord.woord == "banaat", "het bord komt naar je toe")
		await _wacht(func() -> bool: return "ar/naam_noen" in stemmen, "en leest zichzelf voor")
		waar(not r.is_af("koppen"), "het verhaal wacht intussen")
		await _wacht(func() -> bool: return r.is_af("koppen"), "en gaat daarna verder")
	await _eind()

## Vrij spelen kan alleen als het verhaal wacht: midden in de plons komt er geen tekenvlak overheen.
func test_niet_spelen_als_er_iets_gebeurt() -> void:
	_met_microfoon("goed")
	var r := await _na("ruilen")
	await _tikt("dier:tuinman")
	if await _wacht(func() -> bool: return r._spreekt == "tuinman_daar_waren_ze", "daar waren ze"):
		for ding: String in ["stok_los", "bloembed"]:
			_tik_op(ding)
			await _s(0.6)
			gelijk([r.vlak, r.bord], [null, null], "een tik op %s: er ligt niets voor" % ding)
		if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "moerbeiboom"}, "het verhaal wacht op de boom") and await _uitgepraat():
			_tik_op("stok_los")
			await _wacht(func() -> bool: return is_instance_valid(r.vlak), "en nu mag het wel")
	await _eind()

## Wil het kind weg, dan zegt Stip dat jullie hier nog niet klaar zijn.
func test_wie_weg_wil() -> void:
	var r := await _na("dorst")
	if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "bloembed"}, "het verhaal wacht op de bloemen") and await _uitgepraat():
		_tik(r.wereld.op_scherm(Vector2(243, 150)))
		await _wacht(func() -> bool: return "nog_niet_klaar" in zinnen, "door de poort kan het niet")
	await _eind()

## Is het bloembed fris, dan mag het kind de lichtjes nog eens ruilen, zo vaak als het wil. Bij meisjes klimmen de zusjes er weer in, bij planten komt het water.
func test_nog_eens_ruilen() -> void:
	var r := await _na("kriebel")
	if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "moerbeiboom"}, "het verhaal wacht op de boom") and await _uitgepraat():
		for q: Array in [[false, "banaat", 0], [true, "nabaat", 2], [false, "banaat", 0]]:
			await _s(1.0)
			_tik_op("bloembedbord" if q[0] else "bloembed")
			if not await _kies_kant(q[0]): break
			await _wacht(func() -> bool: return r.vlak == null and r.bord == null and r._spreekt == "", "het kind koos")
			await _s(2.5)
			gelijk([r._opschriften["bloembed"].woord, ["noera", "yara"].filter(func(id: String) -> bool: return r.wereld.dier(id) != null).size()], q.slice(1), "boven = planten, onder = meisjes")
		_tik_op("moerbeiboom")                               # het verhaal gaat verder terwijl de zusjes nog in het bed zitten: dan klimmen ze eruit
		await _tot("boom", "schrijf")
		gelijk([r._opschriften["bloembed"].woord, r.wereld.dier("noera") != null, r.wereld.dier("yara") != null], ["nabaat", true, true], "en het bed is weer een bloembed")
	await _eind()
