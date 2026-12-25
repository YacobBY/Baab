# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Een bord met een gat waar twee letters passen (r.vul_het_gat), en een letter die van plaats wisselt (r.wissel_letter): vuur of licht, in kern/regie/tuinwerk.gd.

const HOE := {"ook": {"alif": "naar"}, "hulp": "hoofd", "zinnen": ["vuur_of_licht"], "plaatjes": {"waaw": "lantaarn", "alif": "vlam"}, "anders": "bord_wacht_op_vuur_of_licht"}
const GOUD := ["goud", "goud", "goud"]

func _nacht(maat := Vector2i(360, 640)) -> Regie:
	var r := await _tuin(maat, 10)
	Staat.gegevens["thuis"] = Staat.BEGIN[10]["thuis"].duplicate()
	r.paneel.leg()
	return r

## Het kind schrijft een voor een deze letters, los of in hun vorm.
func _schrijft(tekens: Array) -> Callable:
	var nr := [0]
	return func(_r: Regie, v: TekenVlak) -> bool:
		if not _mag(v) or not v._lijnen.is_empty() or Hoofd.nu.regie._spreekt != "": return true
		if nr[0] >= tekens.size(): return true
		_streek(v, tekens[nr[0]])
		nr[0] += 1
		return true

func test_licht_of_vuur() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844)]:
		for q: Array in [["waaw_eind", "waaw", "noer"], ["waaw_los", "waaw", "noer"], ["alif_eind", "alif", "naar"], ["alif_los", "alif", "naar"]]:
			var r := await _nacht(maat)
			var af: Variant = await _kind(r, r.vul_het_gat.bind("noer", 1, HOE), _schrijft([q[0]]))
			gelijk([af, r.bord.woord, r.bord.stand()["standen"], r.vlak, r.bord.scale], [q[1], q[2], GOUD, null, Vector2.ONE], "%s: het bord staat er groot, met zijn klinkerteken" % q[0])
			gelijk([r.tuinwerk("gat")._los, r.tuinwerk("gat")._plaatjes], [[], {}], "en er hangt niets meer los")
			gelijk(Staat.gegevens["geschreven"].get(q[1], {}).get("hoofd", 0), 1, "%s telt" % q[1])
			waar("vuur_of_licht" in _gezegd, "%s" % [_gezegd])
			await _weg()

## Het bord dat naar je toe komt verklapt niet wie er in het gat past: daar is het hout leeg, ook in het eerste beeld. Eerst stond er even de vorm van Waaw.
func test_het_bord_verklapt_niets() -> void:
	var r := await _nacht()
	var gezien := {}
	_start(r.vul_het_gat.bind("noer", 1, HOE))
	await _tot(func() -> bool:
		if r.bord != null and is_instance_valid(r.bord): gezien[r.bord.letter_stand(1)] = true
		return _mag(r.vlak), "het vlak")
	gelijk(gezien.keys(), ["weg"], "op de plek van het gat")
	await _weg()

## Wie voor het gat staat is er helemaal, met zijn lichtje, en van wie erna komt zie je het begin. En het gat blijft groot genoeg om in te schrijven.
func test_je_ziet_waar_het_gat_tussen_zit() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(360, 780), Vector2i(390, 844), Vector2i(480, 640), Vector2i(600, 800), Vector2i(768, 1024)]:
		var r := await _nacht(maat)
		_start(r.vul_het_gat.bind("noer", 1, HOE))
		if await _tot(func() -> bool: return _mag(r.vlak), "het vlak"):
			var hout := Rect2(r.vlak.bord.position, r.vlak.bord.size)
			var voor: Rect2 = r.vlak.bord.vlak_van(0)
			var erna: Rect2 = r.vlak.bord.vlak_van(2)
			waar(hout.encloses(voor), "%s: Noen staat er helemaal: %s op %s" % [maat, voor, hout])
			waar(hout.intersection(erna).size.x > erna.size.x * 0.5, "%s: van Raa zie je het begin: %s op %s" % [maat, erna, hout])
			waar(r.vlak.bord.schaal() * 100.0 > 100.0, "%s: Alif is groot genoeg: %.0f" % [maat, r.vlak.bord.schaal() * 100.0])
		await _weg()

## Wie de volgende geen hand geeft krijgt een glas thee. Dat staat naast zijn eigen kop, en niet links van de plaats die het gat had.
func test_het_glas_staat_naast_zijn_kop() -> void:
	for teken: String in ["alif_eind", "waaw_eind"]:
		var r := await _nacht()
		var uit := _start(r.vul_het_gat.bind("noer", 1, HOE))
		if await _tot(func() -> bool: return _mag(r.vlak), "het vlak"):
			var b: Array = [r.vlak.bord]
			var waar_ := [INF]
			_streek(r.vlak, teken)
			await _tot(func() -> bool:
				if is_instance_valid(b[0]) and b[0]._thee.has(1): waar_[0] = b[0]._glas_plek(1).x - b[0]._nul.x - Streken.van_woord(Woorden.woord(b[0].woord)).letters[1]["vlak"].position.x * b[0]._maat
				return uit[1], "het glas")
			waar(absf(waar_[0]) < 45.0, "%s: zo ver van zijn letter staat het: %.0f kunstpixels" % [teken, waar_[0]])
		await _weg()

## De twee plaatjes hangen boven het tekenvlak, groot genoeg om op te tikken, en nergens overheen. Een tik, en het fluistert zijn woord.
func test_de_plaatjes_fluisteren() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		var r := await _nacht(maat)
		var uit := _start(r.vul_het_gat.bind("noer", 1, HOE))
		await _tot(func() -> bool: return _mag(r.vlak) and r._spreekt == "" and not r.tuinwerk("gat")._plaatjes.is_empty(), "het vlak")
		var klein := r.bord.get_global_transform() * Rect2(Vector2.ZERO, r.bord.size)
		for l: String in ["waaw", "alif"]:
			var p: Control = r.tuinwerk("gat")._plaatjes[l]
			var hier := p.get_global_rect()
			waar(hier.size.x >= 48.0 and hier.size.y >= 48.0, "%s %s: %s is groot genoeg" % [maat, l, hier])
			waar(Rect2(Vector2.ZERO, maat).grow(1.0).encloses(hier), "%s %s: %s is helemaal in beeld" % [maat, l, hier])
			waar(not hier.grow(-3.0).intersects(klein), "%s %s: %s hangt niet voor het bord %s" % [maat, l, hier, klein])
			waar(hier.position.y + hier.size.y * 0.5 < r.vlak.position.y, "%s %s: boven het tekenvlak" % [maat, l])
			_gezegd.clear()
			p.getikt.emit()
			var klank := "stuk_noeoe" if l == "waaw" else "stuk_naa"
			await _tot(func() -> bool: return "klank_raa" in _gezegd and r._spreekt == "", "het fluistert")
			gelijk(_gezegd, [klank, "klank_raa"], l)
		waar(r.tuinwerk("gat")._plaatjes["alif"].position.x < r.tuinwerk("gat")._plaatjes["waaw"].position.x, "de vlam links, de lantaarn rechts")
		_streek(r.vlak, "waaw_eind")
		await _tot(func() -> bool: return uit[1], "klaar")
		await _weg()

## Zet het kind er een lichtje bij dat er niet hoort, dan zegt Stip dat het nog een plekje zoekt, en wacht het bord gewoon door.
func test_een_lichtje_dat_er_niet_hoort() -> void:
	var r := await _nacht()
	var uit := _start(r.vul_het_gat.bind("noer", 1, HOE))
	await _tot(func() -> bool: return _mag(r.vlak) and r._spreekt == "", "het vlak")
	r.vlak.andere.emit("zoekt", "")
	await _tot(func() -> bool: return "lichtje_zoekt" in _gezegd and r._spreekt == "", "Stip zegt het")
	waar(not uit[1], "en het bord wacht nog")
	_streek(r.vlak, "waaw_eind")
	await _tot(func() -> bool: return uit[1], "klaar")
	await _weg()

## Vuur was er al: Alif zit op de rand, aan het eind van het woord, en telt niet meer. Schrijft het kind hem weer, dan zegt hij hallo, en wacht het bord nog.
func test_alif_op_de_rand() -> void:
	var r := await _nacht()
	gelijk(await _kind(r, r.vul_het_gat.bind("noer", 1, HOE), _schrijft(["alif_los"])), "alif", "eerst vuur")
	_gezegd.clear()
	var zag := [[]]
	var schrijf := _schrijft(["alif_los", "baa_los", "waaw_eind"])
	var af: Variant = await _kind(r, r.vul_het_gat.bind("noer", 1, HOE.merged({"zinnen": ["en_nu_nog_licht"], "rand": "alif"}, true)), func(r_: Regie, v: TekenVlak) -> bool:
		var t: TuinGat = r_.tuinwerk("gat")
		if t._bij_het_gat.has("alif") and is_instance_valid(t._bij_het_gat["alif"]): zag[0] = [t._bij_het_gat["alif"].position.x < v.get_global_rect().get_center().x - 90.0, t._plaatjes.keys()]
		return schrijf.call(r_, v))
	gelijk([af, r.bord.woord], ["waaw", "noer"], "en dan licht")
	gelijk(zag[0], [true, ["waaw"]], "Alif zit links, en alleen de lantaarn hangt er nog")
	for z: String in ["en_nu_nog_licht", "hoi_alif_kijken", "hoi_baa_kijken"]: waar(z in _gezegd, "%s: %s" % [z, _gezegd])
	gelijk(_gezegd.count("bord_wacht_op_vuur_of_licht"), 2, "bij allebei zegt Stip waar het bord op wacht")
	await _weg()

func test_stoppen_middenin() -> void:
	var r := await _nacht()
	var uit := _start(r.vul_het_gat.bind("noer", 1, HOE))
	await _tot(func() -> bool: return _mag(r.vlak), "het vlak")
	Hoofd.nu.stop_verhaal()
	await beelden(6)
	gelijk(uit, ["", true], "gestopt")
	ruim_op()

## Alif springt even op de plek van Waaw, het bord zegt "naar", en dan weer terug.
func test_wisselen_en_terug() -> void:
	var r := await _nacht()
	await _kind(r, r.vul_het_gat.bind("noer", 1, HOE), _schrijft(["waaw_eind"]))
	for w: String in ["naar", "noer"]:
		await _kind(r, r.wissel_letter.bind(w, 1))
		gelijk([r.bord.woord, r.bord.stand()["standen"], r.bord.scale], [w, GOUD, Vector2.ONE], "nu staat er " + w)
	r.sluit_bord()
	await beelden(2)
	await _kind(r, r.wissel_letter.bind("naar", 1))
	gelijk([r.bord.woord, r.bord.stand()["standen"]], ["naar", GOUD], "ook als er geen bord hing")
	await _weg()
