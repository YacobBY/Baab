# SPDX-License-Identifier: GPL-3.0-or-later
extends H9proef
## "Waar je op kunt tikken" uit VERHAAL-2.md, hoofdstukje 4: elk ding doet wat er staat, en het verhaal wacht intussen gewoon door.

func _tikt_zomaar(ding: String) -> void:
	await _uitgepraat()
	await _s(0.4)
	_tik_op(ding)

## Stip vraagt iets, en je ziet het van dichtbij. Doet het kind niet meteen iets, dan is het hele huis weer te zien, en mag het rondkijken.
func _weer_gewoon(r: Regie) -> void:
	waar(r.wereld._zoom.z > 1.0, "eerst is het beeld van dichtbij")
	await _wacht(func() -> bool: return r.wereld._zoom.z == 1.0, "en dan weer gewoon")
	await _s(0.8)

## Tot nu klonk er (vanaf hier) ...
func _klonk(wat: String, sinds: int, waarom: String) -> void: await _wacht(func() -> bool: return stemmen.slice(sinds).any(func(q: String) -> bool: return q.trim_suffix(" afgekapt") == wat), waarom)

## Het tuinhuis: er valt een druppel op de neus van Stip. De wegwijzer slaapt nog: de letters brommen. De brievenbus klappert, en de toeter doet pfff.
func test_voor_de_borden_wakker_zijn() -> void:
	var r := await _na("wekken")
	var gehoord: Array[String] = []
	var hoor := func(naam: String, _db: float) -> void: gehoord.append(naam)
	Geluid.begint.connect(hoor)
	await _wacht(func() -> bool: return r._wacht["wat"] == "yasmin", "het verhaal wacht op Yasmin")
	await _weer_gewoon(r)
	for q: Array in [["huis", "druppel"], ["wegwijzer", "brom"], ["brievenbus", "klep"], ["toeter", "toeter_pfff"], ["yarabord", "brom"]]:
		await _uitgepraat()
		gehoord.clear()
		if q[0] == "huis": _tik(r.wereld.get_global_transform() * r.wereld.op_scherm(Vector2(174, 246)))      # op de muur, tussen twee borden in
		else: _tik_op(q[0])
		await _wacht(func() -> bool: return gehoord.any(func(g: String) -> bool: return g.begins_with(q[1])), "%s: %s" % q)
		await _s(1.5)
	Geluid.begint.disconnect(hoor)
	waar(r._wacht["wat"] == "yasmin" and r.wachten.wacht_nu, "en het verhaal wacht nog gewoon op Yasmin")
	await _eind()

## De zusjes zijn nog binnen. Klop, klop: "Wie is daar?" En een tik op de luiken: ze duiken weg, en daar zijn ze weer.
func test_de_zusjes_zijn_binnen() -> void:
	var r := await _na("nat")
	await _wacht(func() -> bool: return r._wacht["wat"] == "muurtje", "daar wipt een pet")
	await _weer_gewoon(r)
	var n := stemmen.size()
	await _tikt_zomaar("deurtje")
	await _klonk("nl/yara_wie_is_daar", n, "Wie is daar?")
	await _wacht(func() -> bool: return r.paneel.tekst() == "daar", "Daar! zegt het bord")
	await _uitgepraat()
	await _tikt_zomaar("luiken")
	await _wacht(func() -> bool: return _losse(r, "yara/raam").all(func(k: Kijkgat.Stuk) -> bool: return not k.visible), "weg zijn ze")
	await _wacht(func() -> bool: return _losse(r, "yara/raam").size() == 1 and _losse(r, "yara/raam")[0].visible and _losse(r, "noera/raam")[0].visible, "en daar zijn ze weer")
	waar(r._wacht["wat"] == "muurtje" or r.is_af("post") or r._stap == "post", "en het verhaal gaat gewoon door")
	await _eind()

## Het bankje: Stip gaat erop zitten, veert weer op, en loopt terug naar haar plek.
func test_stip_op_het_bankje() -> void:
	var r := await _na("wekken")
	await _wacht(func() -> bool: return r._wacht["wat"] == "yasmin", "het verhaal wacht op Yasmin")
	await _weer_gewoon(r)
	await _tikt_zomaar("bankje")
	await _wacht(func() -> bool: return r.wereld.dier("maatje").houding == "zit" and r.wereld.dier("maatje").hoogte > 0.0, "ze zit op de leuning")
	await _wacht(func() -> bool: return r.wereld.dier("maatje").houding == "" and r.wereld.dier("maatje").hoogte == 0.0 and r.wereld.dier("maatje").voxel.distance_to(r.wereld.staplek("maatje_kring")) < 1.0, "en ze staat weer op haar plek")
	await _eind()

## Een bord dat licht geeft leest zichzelf voor; de wegwijzer wiebelt eerst met zijn vinger.
func test_borden_lezen_voor() -> void:
	var r := await _na("wijzer")
	await _wacht(func() -> bool: return r._wacht["wat"] == "dier:yara", "het verhaal wacht op Yara")
	await _weer_gewoon(r)
	for q: Array in [["huisbord", "daar"], ["noerabord", "noeraa"], ["wegwijzer", "jad"]]:
		await _s(1.0)
		await _tikt_zomaar(q[0])
		await _wacht(func() -> bool: return r.bord != null and is_instance_valid(r.bord) and r.bord.woord == q[1], "het bord %s komt groot in beeld" % q[1])
		await _wacht(func() -> bool: return r.bord == null, "en gaat weer weg")
	waar(r.wachten.wacht_nu, "het verhaal wacht nog")
	await _eind()

## Na de toeter is hij van het kind, met drie tekens: a, oe en i.
func test_de_toeter_met_drie_tekens() -> void:
	var r := await _na("pakje")
	await _wacht(func() -> bool: return r._wacht["wat"] == "brievenbus", "het verhaal wacht op de brievenbus")
	await _weer_gewoon(r)
	await _tikt_zomaar("toeter")
	if await _wacht(func() -> bool: return r.toeter_in_beeld() != null, "de toeter komt groot in beeld"):
		gelijk(r.bordwerk().kent_tekens(), ["streepje", "krul", "istreepje"], "het kent er nu drie")
		var v: TekenVlak = r.bordwerk()._toeter.vlak
		await _s(0.6)
		_schrijf(v)
		await _wacht(func() -> bool:
			if r.toeter_in_beeld() != null: _schrijf(v)
			return r.toeter_in_beeld() != null and not r.bordwerk()._toeter.keus.is_empty(), "na de letter kiest het kind een teken")
		gelijk(r.bordwerk()._toeter.keus, ["streepje", "krul", "istreepje"], "uit alle drie")
		r.toeter_weg()
	await _tikt("brievenbus")
	waar(await _wacht(func() -> bool: return r.is_af("bus"), "het pakje gaat er toch in"), "")
	await _eind()

## Jij en Stip staan al bij de brievenbus. Tikt het kind erop, dan loop je niet eerst nog ergens anders heen: voor Stip langs, en weer terug.
func test_je_staat_er_al() -> void:
	var r := await _na("pakje")
	await _wacht(func() -> bool: return r._wacht["wat"] == "brievenbus", "het verhaal wacht op de brievenbus")
	await _uitgepraat()
	await _s(0.8)
	var hier: Vector2 = r.wereld.dier("speler").voxel
	var verst := [0.0]
	_vaart(2.0)
	_tik_op("brievenbus")
	await _wacht(func() -> bool:
		verst[0] = maxf(verst[0], r.wereld.dier("speler").voxel.distance_to(hier))
		return r.wereld.ding("brievenbus")["naam"] == "brievenbus#dicht", "het pakje gaat erin")
	_vaart(SNEL)
	waar(verst[0] < 1.0, "je bleef staan: hoogstens %.1f ver" % verst[0])
	await _eind()

## Een tik op het pakje in de tas is ook goed: dan gaat het in de brievenbus.
func test_het_pakje_in_de_tas() -> void:
	var r := await _na("pakje")
	await _wacht(func() -> bool: return r._wacht["wat"] == "brievenbus", "het verhaal wacht op de brievenbus")
	await _uitgepraat()
	r._op_paneel("tas:pakje")
	await _wacht(func() -> bool: return r.is_af("bus"), "het gaat erin, en komt er bij de zusjes weer uit")
	waar(not "pakje" in Staat.tas, "het zit niet meer in de tas")
	await _eind()

## In de tuin is het ook laat. De planten zijn wakker, de tuinman slaapt weer, en bij een tik schiet hij even overeind.
func test_in_de_tuin() -> void:
	var r := await _na("wekken")
	await _wacht(func() -> bool: return r._wacht["wat"] == "yasmin", "het verhaal wacht op Yasmin")
	await _weer_gewoon(r)
	_tik_op("uitgang:tuin")
	if await _wacht(func() -> bool: return r.reis.plek == "tuin" and not h._wisselt, "naar de tuin"):
		await _s(2.5)
		gelijk(Avondzon._hier(r.wereld).hoe, 0.4, "het is hier net zo laat")
		gelijk(["plant_1", "plant_2", "plant_3", "plant_4"].map(func(p: String) -> String: return r._opschriften[p].letter if not r._opschriften[p].slaapt else "slaapt"), ["noen", "baa", "taa", "waaw"], "de vier planten zijn wakker, ook voor wie hoofdstukje 7 oversloeg")
		gelijk(_losse(r, "tuinman/kruiwagen").size(), 1, "de tuinman ligt in zijn kruiwagen")
		var n := stemmen.size()
		await _tikt_zomaar("kruiwagen")
		await _wacht(func() -> bool: return not _losse(r, "tuinman/kruiwagen#schrik").is_empty(), "hij schiet overeind")
		await _klonk("nl/tuinman_ik_sliep_niet", n, "Ik sliep niet!")
		await _wacht(func() -> bool: return _losse(r, "tuinman/kruiwagen#schrik").is_empty() and not _losse(r, "tuinman/kruiwagen").is_empty(), "en slaapt weer")
		await _tikt_zomaar("boombord")
		await _wacht(func() -> bool: return r.bord != null and is_instance_valid(r.bord) and r.bord.woord == "toet", "het bord van de boom leest zichzelf voor")
		await _wacht(func() -> bool: return r.bord == null, "en gaat weer weg")
		await _tikt_zomaar("moerbeiboom")
		await _wacht(func() -> bool: return r.wereld.toneel().get_children().any(func(k: Node) -> bool: return k.get_script() != null and k.get("KLEUR") is Array and k is Node2D and "n" in k), "een paarse tong")
		zinnen.clear()
		_tik_op("uitgang:heuvel")
		await _wacht(func() -> bool: return "nog_niet_klaar" in zinnen, "de poort uit mag niet")
		await _uitgepraat()
		_tik_op("uitgang:tuinhuis")
		await _wacht(func() -> bool: return r.reis.plek == "tuinhuis" and not h._wisselt, "en weer terug")
		gelijk(r.wereld._zoom.z, 1.0, "wie uit de tuin komt ziet het hele huis")
		await _wacht(func() -> bool: return r.wereld.dier("speler").voxel.distance_to(r.wereld.staplek("speler_kring")) < 1.5, "jij staat weer op je plek")
		gelijk([r.wereld.dier("nabil") != null, r.wereld.ding("yasmin")["naam"]], [true, "yasmin#jojos"], "Nabil bleef bij het huis, en Yasmin heeft de jojo's nog")
	await _eind()

## Na de lange toeter wipt de slurf van Nabil: een tik, en hij toetert terug. Doet het kind niets, dan toetert hij na een paar tellen vanzelf.
func test_nabil_toetert_terug() -> void:
	var gehoord: Array[String] = []
	var hoor := func(naam: String, _db: float) -> void: gehoord.append(naam)
	Geluid.begint.connect(hoor)
	for tikt: bool in [true, false]:
		_met_microfoon("goed")
		var r := await _na("yara")
		if await _tot("toeter", "tik"):
			gelijk([r._wacht["wat"], r.toeter_in_beeld()], ["dier:nabil", null], "de toeter is weg, en Nabil wil ook")
			var begon := tijd
			gehoord.clear()
			if tikt:
				await _s(0.6)
				_tik_op("dier:nabil")
			await _wacht(func() -> bool: return "slurf" in gehoord, "hij toetert terug")
			waar(tijd - begon < 3.0 if tikt else tijd - begon > 3.5 and tijd - begon < 8.0, "na %.1f tellen" % (tijd - begon))
			await _wacht(func() -> bool: return "nabil_rie_niet_op_het_pakje" in zinnen, "en dan kijkt hij op het pakje")
		await _eind()
	Geluid.begint.disconnect(hoor)
