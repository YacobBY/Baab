# SPDX-License-Identifier: GPL-3.0-or-later
extends H10proef
## Rondkijken in de nacht, terwijl het verhaal op het kind wacht ("Waar je op kunt tikken" in VERHAAL-2.md, hoofdstukje 5): de lantaarn, de luiken, de toeter, de toren, en elk bord dat licht geeft.

func _bij_de_potten(maat := Vector2i(360, 640)) -> Regie:
	var r := await _na("welterusten", maat)
	await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "Baba vraagt een kleur")
	await _uitgepraat()
	zinnen.clear()
	stemmen.clear()
	return r

func test_de_borden_lezen_zich_voor() -> void:
	var r := await _bij_de_potten()
	for q: Array in [["lantaarn", "noer", "naam_noen"], ["huisbord", "daar", "naam_daal"], ["noerabord", "noeraa", "naam_noen"], ["yarabord", "jaaraa", "naam_jaa"], ["wegwijzer", "jad", "naam_jaa"], ["brievenbus", "baried", "naam_baa"], ["huisbord", "daar", "naam_daal"]]:
		stemmen.clear()
		_tik_op(q[0])
		await _wacht(func() -> bool: return r.bord != null, "%s komt naar je toe" % q[0])
		gelijk(r.bord.woord if r.bord != null else "", q[1], "%s: zijn eigen woord" % q[0])
		await _wacht(func() -> bool: return r.bord == null, "en gaat weer weg")
		gelijk([stemmen.find("ar/" + q[2]), stemmen.back()], [0, "ar/woord_" + q[1]], "%s leest zich voor: %s" % [q[0], stemmen])
		gelijk(r._wacht["soort"], "tik", "Baba wacht gewoon")
		await _s(0.5)                                         # het grote bord is dan ook echt weg
	await _eind()

## Is je eigen bord af, dan leest dat zich ook voor, in jouw kleur.
func test_je_eigen_bord() -> void:
	var r := await _na("meisjes")
	await _wacht(func() -> bool: return r._wacht["wat"] == "tas:briefje", "het verhaal wacht op het briefje")
	await _uitgepraat()
	stemmen.clear()
	_tik_op("bankjebord")
	await _wacht(func() -> bool: return r.bord != null, "het komt naar je toe")
	waar(r.bord != null and r.bord.schrift() is Streken, "met de streken van het kind")
	await _wacht(func() -> bool: return r.bord == null, "en gaat weer weg")
	gelijk(stemmen.back(), "ar/woord_banaat", "banaat")
	gelijk(r._wacht["wat"], "tas:briefje", "het verhaal wacht gewoon")
	await _eind()

## Achter de luiken slapen er drie, en ze snurken om de beurt. En de toeter is van het kind, maar heel zacht.
func test_iedereen_slaapt() -> void:
	var r := await _bij_de_potten()
	var hoort: Array[String] = []
	var hoor := func(naam: String, _db: float) -> void: hoort.append(naam.get_file())
	Geluid.begint.connect(hoor)
	for i in 3:
		_tik_op("luiken")
		await _s(2.4)
	gelijk(hoort.count("snurk"), 3, "elke tik een snurk: %s" % [hoort])
	gelijk([zinnen, r.wereld.ding("luiken")["naam"]], [[], "luiken#dicht"], "de luiken blijven dicht, en niemand zegt iets")
	_tik_op("toeter")
	if await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "een leeg leitje"):
		waar(r.bordwerk()._toeter.zacht, "'s nachts zacht")
		gelijk(r.bordwerk().kent_tekens(), ["streepje", "krul", "istreepje"], "met alle drie de tekens")
		_tik_midden(r.bordwerk()._toeter.get_node("toeter_klaar"))
		await _wacht(func() -> bool: return r.bordwerk()._toeter == null and r.vlak == null, "een tik op het vinkje, en hij is weg")
		await _wacht(func() -> bool: return hoort.count("snurk") == 4, "en ze slapen gewoon door")
	Geluid.begint.disconnect(hoor)
	await _s(0.5)                                             # de toeter is dan ook echt weg
	_tik_op("verfpot_2")
	await _wacht(func() -> bool: return r.is_af("verf"), "geel")
	await _eind()

## Het paadje naar de tuin is dicht, en Baba komt ook tevoorschijn als het kind op zijn oren tikt in plaats van op de toeter.
func test_het_paadje_en_de_oren_van_baba() -> void:
	var r := await _na("rie")
	await _wacht(func() -> bool: return r._wacht["wat"] == "toeter", "het verhaal wacht op de toeter")
	await _uitgepraat()
	zinnen.clear()
	r.wereld.uitgang.emit("tuin")
	await _wacht(func() -> bool: return "nog_niet_klaar" in zinnen, "we zijn hier nog niet klaar")
	await _uitgepraat()
	gelijk(r.reis.plek, "tuinhuis", "je blijft bij het tuinhuis")
	var begon := tijd
	r.wereld.dier_getikt.emit("baba")
	await _wacht(func() -> bool: return "baba_daar_is_mijn_toeter" in zinnen, "O. Daar is mijn toeter.")
	waar(tijd - begon < 8.0, "meteen, en niet pas als het vanzelf gaat: na %.1f tellen" % (tijd - begon))
	await _eind()

## Loopt het kind van het bankje af om iets te bekijken, dan zitten jullie er weer op als het beeld naar het deurtje zakt: daar staat dus niemand voor.
func test_weer_op_het_bankje() -> void:
	_met_microfoon("goed")
	var r := await _na("meisjes")
	await _wacht(func() -> bool: return r._wacht["wat"] == "tas:briefje", "het verhaal wacht op het briefje")
	await _uitgepraat()
	_tik_op("huisbord")
	await _wacht(func() -> bool: return r.wereld.dier("speler").hoogte <= 0.0, "je springt van het bankje")
	await _wacht(func() -> bool: return r.bord != null, "het bord komt naar je toe")
	await _wacht(func() -> bool: return r.bord == null, "en gaat weer weg")
	await _tikt("tas:briefje")
	await _tot("daar")
	gelijk(["speler", "maatje"].map(func(id: String) -> Array: return [r.wereld.dier(id).houding, r.wereld.dier(id).hoogte > 0.0]), [["zit", true], ["zit", true]], "jullie zitten er weer")
	await _eind()

## Ook wie er staat geeft antwoord. Om vuur vroeg Yara; Rana zegt wie ze is. Wie op een dicht luik tikt klopt aan, en hangen de zusjes uit het raam, dan giechelen ze.
func test_wie_er_staat_zegt_iets() -> void:
	var hoort: Array[String] = []
	var hoor := func(naam: String, _db: float) -> void: hoort.append(naam.get_file())
	Geluid.begint.connect(hoor)
	var r := await _na("lantaarn")
	await _wacht(func() -> bool: return r._wacht["wat"] == "kring", "het verhaal wacht op het vuurtje")
	await _uitgepraat()
	zinnen.clear()
	r.wereld.dier_getikt.emit("rana")
	await _wacht(func() -> bool: return "groet:rana:anaa_ranaa" in zinnen, "ik ben Rana")
	await _uitgepraat()
	_tik_op("luiken")
	await _wacht(func() -> bool: return "klop" in hoort, "klop klop")
	r.wereld.dier_getikt.emit("yara")
	await _wacht(func() -> bool: return "tuinman_vuur_komt_eraan" in zinnen, "een tik op Yara, en haar vuurtje komt")
	await _eind()
	r = await _na("gapen")
	await _wacht(func() -> bool: return r._wacht["wat"] == "kring", "de zusjes hangen uit het raam")
	await _uitgepraat()
	hoort.clear()
	_tik_op("luiken")
	await _wacht(func() -> bool: return hoort.any(func(n: String) -> bool: return n.begins_with("giechel")), "en ze giechelen: %s" % [hoort])
	Geluid.begint.disconnect(hoor)
	await _eind()

## Mocht Baba van Yara weer op het bankje, dan zegt hij bij een tik niet nog eens dat hij opstaat, maar welterusten. Ook als het spel intussen dicht was.
func test_baba_zegt_welterusten() -> void:
	for stuk: String in ["bord", "meisjes"]:
		var r := await _na(stuk)
		await _wacht(func() -> bool: return r._wacht["wat"] == "tas:briefje", "het verhaal wacht op het briefje")
		await _uitgepraat()
		zinnen.clear()
		r.wereld.dier_getikt.emit("baba")
		await _wacht(func() -> bool: return not zinnen.is_empty(), "Baba zegt iets")
		gelijk(zinnen[0], "groet:baba:toesbihoena_alaa_chajr", "na %s: welterusten" % stuk)
		await _eind()

## Er staat licht. Stip zegt het en iedereen kijkt naar de lantaarn; praat Noera dan, dan draaien jullie weer om naar het bankje en het kind.
func test_jullie_kijken_naar_wie_er_praat() -> void:
	_met_microfoon("goed")
	var r := await _na("wens")
	if await _tot("gat", "schrijf") and await _uitgepraat():
		await _wacht(func() -> bool:
			if is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r._spreekt == "noer_dat_is_licht", "licht")
		waar(r.wereld.dier("speler").kijkt in [1, 2], "eerst naar de lantaarn")
		await _wacht(func() -> bool: return r._spreekt == "noera_lijkt_op_noera", "Noera zegt iets")
		await beelden(3)
		waar(["speler", "maatje", "tuinman"].all(func(id: String) -> bool: return r.wereld.dier(id).kijkt in [0, 3]), "en dan niet meer: %s" % [["speler", "maatje", "tuinman"].map(func(id: String) -> int: return r.wereld.dier(id).kijkt)])
	await _eind()

## Komt er iemand vlak langs jullie als het kind tikt, dan blijven jij en Stip staan: ze staan al goed. Anders zoeken ze een omweg naar hun eigen plek, en springen ze heen en weer.
func test_jullie_blijven_staan_als_er_iemand_langs_loopt() -> void:
	var r := await _na("rie")
	if await _wacht(func() -> bool: return r._wacht["wat"] == "toeter", "het verhaal wacht op de toeter"):
		await _uitgepraat()
		var jij: Node2D = r.wereld.dier("speler")
		var hier: Vector2 = jij.voet()
		r.wereld.dier("baba").zet_neer(jij.voxel + Vector2(6, -6))
		_tik_op("toeter")
		var verst := 0.0
		for i in 90:
			await beelden()
			verst = maxf(verst, jij.voet().distance_to(hier))
		waar(verst < 2.0, "je blijft waar je bent, en niet %.0f verderop" % verst)
	await _eind()

## Het bootje van Waaw ligt in de haven te wippen, zo dichtbij dat een vinger het raakt. Een tik, en het toetert; er antwoordt een koe. Doet het kind niets, dan toetert het vanzelf.
func test_het_bootje_van_waaw() -> void:
	var hoort: Array[String] = []
	var hoor := func(naam: String, _db: float) -> void: hoort.append(naam.get_file())
	Geluid.begint.connect(hoor)
	for q: Array in [[Vector2i(360, 640), true], [Vector2i(390, 844), true], [Vector2i(480, 640), true], [Vector2i(768, 1024), false]]:
		_met_microfoon("goed")
		var r := await _na("lucht_taa", q[0])
		if await _tot("lucht_waaw", "schrijf"):
			_schrijf(r.vlak)
			if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "bootje:waaw"} and _beeld_ligt_stil(r.wereld), "%s: zijn bootje wacht" % q[0]):
				var knop: Rect2 = r.vlakken()["bootje:waaw"]
				waar(minf(knop.size.x, knop.size.y) >= 48.0, "%s: groot genoeg voor een vinger: %s" % [q[0], knop.size])
				waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).encloses(knop), "%s: en helemaal in beeld: %s" % [q[0], knop])
				var begon := tijd
				hoort.clear()
				if q[1]: _tik(r.wereld.get_global_transform() * knop.get_center())
				await _wacht(func() -> bool: return "toeter_lang" in hoort, "het toetert")
				waar(tijd - begon < 2.0 if q[1] else tijd - begon > 2.0 and tijd - begon < 8.0, "%s: na %.1f tellen" % [q[0], tijd - begon])
				await _wacht(func() -> bool: return "koe" in hoort, "en ver weg antwoordt er een")
			if await _tot("lucht_daal", "schrijf"): waar(r.wereld._zoom.x < 1.01, "%s: bij de volgende letter is het beeld weer gewoon" % q[0])
		await _eind()
	Geluid.begint.disconnect(hoor)

## Net op tijd springt Dana voor het bootje van Daal langs: in het licht van de maan, van dichtbij, en voor de zeilen, want erachter zie je haar niet. Dan pas gaat het de hoek om.
func test_dana_springt_ervoor_langs() -> void:
	var r := await _na("lucht_waaw")
	if await _tot("lucht_daal", "schrijf"):
		_schrijf(r.vlak)
		var d: Dictionary = r.wereld.ding("dana")
		if await _wacht(func() -> bool: return d["bezig"], "ze springt"):
			_vaart(1.0)
			await _wacht(func() -> bool: return d["naam"] in ["dana#2", "dana#3"], "ze is uit het water")
			var plaat := Platen.ding("tuinhuis", str(d["naam"]) + "@avond")
			waar((d["s"].texture as AtlasTexture).region == plaat.tex.region, "in het licht van de maan")
			waar(r.wereld._zoom.z > 1.5, "van dichtbij")
			waar(r.bootjes.all(func(b: Variant) -> bool: return not is_instance_valid(b) or b.z_index < d["s"].z_index), "en voor alle zeilen")
			var lig: Array = r.punten["boot"]["lig"][2]
			waar(r.bootjes.any(func(b: Variant) -> bool: return is_instance_valid(b) and b.letter == "daal" and b.position.distance_to(Vector2(lig[0], lig[1])) > 4.0), "zijn bootje ligt nog niet op zijn plek")
			_vaart(SNEL)
	await _eind()

## Daal wacht niet tot hij geroepen is: hij ligt al voor de kade als het kind hem mag roepen. Bij Jaa jojoot Yara mee, en daarna zit ze weer gewoon.
func test_daal_en_jaa_komen_binnen() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var lag := []
		_met_microfoon("goed", func() -> void:
			if h.regie._wacht["wat"] == "daal" and lag.is_empty(): lag.append(h.regie.bootjes.any(func(b: Variant) -> bool: return is_instance_valid(b) and b.letter == "daal")))
		var r := await _na("lucht_waaw", maat)
		if await _tot("lucht_daal", "schrijf"):
			_schrijf(r.vlak)
			await _tot("lucht_jaa", "schrijf")
			gelijk(lag, [true], "zijn bootje vaart al")
			var lig: Array = r.punten["boot"]["lig"][2]
			waar(r.bootjes.any(func(b: Variant) -> bool: return is_instance_valid(b) and b.letter == "daal" and b.position.is_equal_approx(Vector2(lig[0], lig[1]))), "en ligt nu op zijn plek")
			if await _wacht(func() -> bool:
					if r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak): _schrijf(r.vlak)
					return r.wereld.dier("yara").houding == "jojo", "Yara jojoot mee"):
				await _wacht(func() -> bool: return r.wereld._zoom.z > 1.0 and _beeld_ligt_stil(r.wereld), "van dichtbij")
				var v: Rect2 = r.wereld.dier("yara").vlak()
				waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).grow(4.0).encloses(Rect2(r.wereld.op_scherm(v.position), Vector2.ZERO).expand(r.wereld.op_scherm(v.end))), "%s: en dat zie je" % maat)
			await _wacht(func() -> bool: return "acht_bootjes_binnen" in zinnen, "acht bootjes")
			gelijk(r.wereld._zoom.z, 1.0, "%s: het beeld is weer gewoon" % maat)
			await _wacht(func() -> bool: return r.wereld.dier("yara").houding == "zit", "en Yara zit weer")
		await _eind()
