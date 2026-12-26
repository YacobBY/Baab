# SPDX-License-Identifier: GPL-3.0-or-later
extends H14proef
## "Waar je op kunt tikken" uit VERHAAL-3.md, hoofdstukje 4: elk ding doet wat er staat, en het verhaal wacht intussen gewoon door.

var gehoord: Array[String] = []
func _hoor(naam: String, _db: float) -> void: gehoord.append(naam)

func _ding(r: Regie, naam: String) -> String: return r.wereld.ding(naam)["naam"]

## Terwijl het verhaal op het briefje wacht kan het kind niet rondkijken (het boek ligt open). Hier wacht het lang genoeg: het verhaal doet zolang niets vanzelf.
func _rustig(stuk: String, wat: String) -> Regie:
	var r := await _na(stuk)
	await _wacht(func() -> bool: return r._wacht["wat"] == wat and r._spreekt == "" and r.wachten._hoofd != null, "na %s wacht het verhaal op %s" % [stuk, wat])
	r.wachten._hoofd.anders = false
	return r

func _tikt_zomaar(ding: String) -> void:
	await _uitgepraat()
	await _s(0.4)
	_tik_op(ding)

func _klonk(wat: String, sinds: int, waarom: String) -> void: await _wacht(func() -> bool: return stemmen.slice(sinds).any(func(q: String) -> bool: return q.trim_suffix(" afgekapt") == wat), waarom)

## Jawm! Nog een tik, en het draait om: lajl. Zoef, en de leeuw slaapt. Nog een tik, of een paar tellen niets: jawm!, en hij schrijft door.
func test_het_bord_boven_het_gordijn() -> void:
	var r := await _rustig("jij", "koektrommel")
	for zelf: bool in [true, false]:
		var n := stemmen.size()
		await _tikt_zomaar("nachtbord")
		await _klonk("ar/woord_jawm", n, "jawm, zegt het bord")
		gelijk(_ding(r, "gordijn"), "gordijn#open", "en verder gebeurt er niets")
		await _tikt_zomaar("nachtbord")
		await _wacht(func() -> bool: return r.wereld.dier("leeuw").houding == "slaapt", "de leeuw slaapt")
		await _klonk("ar/woord_lajl", n, "lajl")
		gelijk([_ding(r, "nachtbord"), _ding(r, "gordijn"), r._opschriften["gordijn"].woord], ["nachtbord#nachtlicht", "gordijn#dicht", "lajl"], "het gordijn is dicht, en er staat nacht")
		n = stemmen.size()
		if zelf: await _tikt_zomaar("nachtbord")
		await _wacht(func() -> bool: return r.wereld.dier("leeuw").houding == "schrijft", "hij schrijft door")
		await _klonk("ar/woord_jawm", n, "het is weer dag")
		gelijk([_ding(r, "nachtbord"), _ding(r, "gordijn"), r._opschriften["gordijn"].woord], ["nachtbord#daglicht", "gordijn#open", "jawm"], "het gordijn is weer open")
	waar(r.wachten.wacht_nu, "het verhaal wacht nog")
	await _eind()

## Is het nacht, en gaat het verhaal verder, dan wordt het eerst weer dag.
func test_het_verhaal_gaat_verder_in_de_nacht() -> void:
	var r := await _rustig("jij", "koektrommel")
	for i in 2: await _tikt_zomaar("nachtbord")
	await _wacht(func() -> bool: return r.wereld.dier("leeuw").houding == "slaapt", "de leeuw slaapt")
	_tik_op("koektrommel")
	await _wacht(func() -> bool: return r.wereld.dier("rana") != null, "Rana springt uit de trommel")
	gelijk([_ding(r, "nachtbord"), _ding(r, "gordijn")], ["nachtbord#daglicht", "gordijn#open"], "en het is weer dag")
	waar(r.wereld.dier("leeuw").houding != "slaapt", "de leeuw is wakker")
	await _eind()

## De ladder, de laarzen, de dadels, en de sok in de toeter.
func test_de_kleine_dingen() -> void:
	var r := await _rustig("jij", "koektrommel")
	Geluid.begint.connect(_hoor)
	for q: Array in [["ladder", "roets", ""], ["laars", "boeken_om", "nl/leeuw_sst"], ["laars_9", "stap_hout", "nl/leeuw_sst"], ["dadelzak", "hap", "nl/leeuw_hier_staat_geen_nee"], ["sok", "sok_eruit", ""]]:
		await _uitgepraat()
		gehoord.clear()
		var n := stemmen.size()
		if q[0] != "ladder": _tik_op(q[0])
		else:                                                # onder aan de ladder: halverwege zit Moenier ervoor
			var l: Rect2 = r.wereld.vlakken()["ding:ladder"]
			_tik(r.wereld.get_global_transform() * Vector2(l.get_center().x, l.position.y + l.size.y * 0.85))
		await _wacht(func() -> bool: return gehoord.any(func(g: String) -> bool: return g.begins_with(q[1])), "%s: %s" % [q[0], q[1]])
		if q[2] != "": await _klonk(q[2], n, "%s: %s" % [q[0], q[2]])
		await _s(3.0)
	Geluid.begint.disconnect(_hoor)
	waar(r.wereld.ding("sok").get("weg", false), "de sok is uit de hoorn")
	waar(r._wacht["wat"] == "koektrommel" and r.wachten.wacht_nu, "en het verhaal wacht nog gewoon op de trommel")
	await _eind()

## Zit de sok erin, dan toetert hij zacht. Is hij eruit, dan stoot hij hard, waaien de manen van de leeuw plat, en gooit die de sok er weer in.
func test_de_toeter_met_en_zonder_sok() -> void:
	var r := await _rustig("jij", "koektrommel")
	for zonder: bool in [false, true]:
		var n := stemmen.size()
		if zonder:
			await _tikt_zomaar("sok")
			await _wacht(func() -> bool: return r.wereld.ding("sok").get("weg", false), "de sok schiet eruit")
			await _s(0.8)
		await _tikt_zomaar("leitje")
		if not await _wacht(func() -> bool: return r.toeter_in_beeld() != null, "de toeter komt"): continue
		gelijk(r.bordwerk()._toeter.zacht, not zonder, "zacht met een sok erin")
		await _s(0.8)                                         # hij staat stil
		var klonk := [0]
		r.bordwerk()._toeter.vlak.klaar.connect(func(_u: Dictionary) -> void: klonk[0] += 1)
		await _wacht(func() -> bool:
			if r.toeter_in_beeld() != null: _schrijf(r.bordwerk()._toeter.vlak)
			return klonk[0] >= 2, "een letter, en een teken erop")
		await _s(1.5)
		_tik_midden(r.toeter_in_beeld().find_child("toeter_klaar", true, false))
		if zonder: await _wacht(func() -> bool: return _ding(r, "sok") == "sok#in" and not r.wereld.ding("sok").get("weg", false), "de leeuw gooit hem er weer in")
		else: await _klonk("nl/leeuw_wat_klinkt_dat_mooi", n, "wat klinkt dat mooi")
	waar(r.wachten.wacht_nu, "het verhaal wacht nog")
	await _eind()

## Het bord van de leeuw leest zichzelf voor. Nog een tik, en het streepje springt los: het kind mag het opnieuw zetten, en zo blijft het dan.
func test_het_bord_van_de_leeuw() -> void:
	kiest = "onder"
	var r := await _rustig("jij", "koektrommel")
	gelijk([Staat.jij(), r._opschriften["balie"].woord], ["anta", "man_anta"], "eerst koos het boven")
	await _tikt_zomaar("baliebord")
	await _wacht(func() -> bool: return is_instance_valid(r.bord) and r.bord.woord == "man_anta", "het bord komt naar je toe")
	await _wacht(func() -> bool: return r.bord == null, "en gaat weer weg")
	await _s(1.0)
	await _tikt_zomaar("baliebord")
	await _wacht(func() -> bool:
		if is_instance_valid(r.vlak): _schrijf(r.vlak)
		return Staat.jij() == "anti", "nu staat het streepje onder")
	await _wacht(func() -> bool: return r.bord == null and r.vlak == null, "en het bord gaat weer weg")
	gelijk(r._opschriften["balie"].woord, "man_anti", "zo staat het ook op zijn bord")
	waar(r.wachten.wacht_nu, "het verhaal wacht nog")
	await _eind()

## Wie er vandaag bij kwam staat in het grote boek, en Alif mag nu vooraan op de toeter.
func test_het_boek_en_de_toeter() -> void:
	var r := await _rustig("leeuw", "koektrommel")
	for w: String in ["diek", "nabiel", "anaa_arnab", "asad"]: waar(w in Boek.bladzijden(), "%s staat in het boek: %s" % [w, Boek.bladzijden()])
	await _tikt_zomaar("boek")
	await _wacht(func() -> bool: return r.boek().is_open(), "het boek gaat open")
	await _uitgepraat()
	await _s(0.6)
	_tik_midden(r.boek().ui._vinkje)
	await _wacht(func() -> bool: return not r.boek().is_open(), "en weer dicht")
	await _s(1.0)
	await _tikt_zomaar("toeter")
	if await _wacht(func() -> bool: return r.toeter_in_beeld() != null, "de toeter komt"):
		waar("vogeltje" in r.bordwerk().kent_tekens() and "alif_los" in [r.vlak._wie + "_los"] + r.vlak.ook if "_wie" in r.vlak else true, "Alif mag erop, met zijn vogeltje")
	r.toeter_weg()
	await _tikt("koektrommel")
	await _wacht(func() -> bool: return r.is_af("koekjes"), "en het verhaal gaat gewoon door")
	await _eind()

## De trommel: eerst rammelt er iets in, en als er niets meer op staat is er een koekje voor wie wil.
func test_de_trommel_na_de_koekjes() -> void:
	var r := await _rustig("jullie", "meeuw")
	Geluid.begint.connect(_hoor)
	await _uitgepraat()
	gehoord.clear()
	var n := stemmen.size()
	_tik_op("koektrommel")
	await _wacht(func() -> bool: return "hap" in gehoord, "een koekje")
	waar(not "ar/woord_laa" in stemmen.slice(n), "en hij zegt niets meer")
	Geluid.begint.disconnect(_hoor)
	await _eind()
