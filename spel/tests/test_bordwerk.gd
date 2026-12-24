# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## Schrijven in het verhaal (kern/regie/bordwerk.gd): een heel bord, de deur van Baba, de lucht, en je eigen bord. In de rust-stand, dus zonder wachten.

func _klank(uit: Array) -> Array: return uit.filter(func(z: String) -> bool: return z.begins_with("klank_") or z.begins_with("stuk_") or z.begins_with("naam_"))

# ------------------------------------------------------------------ een heel bord

## Het bord van het fornuis: het streepje springt vanzelf mee, elke letter zegt zijn klank, en Alif en Raa krijgen een glas thee.
func test_het_bord_van_het_fornuis() -> void:
	var r := await _toneel()
	var na: Array[int] = []
	var hulpen: Array[String] = []
	var af: Variant = await _kind(r, r.schrijf_bord.bind("naar", {"hulp": ["gleuf", "gleuf", "pijlen"], "zinnen": [["noen_smal"], ["noen_geeft_een_hand"], ["alif_geen_hand", "hij_morst_niet_graag"]],
		"na": func(i: int) -> void:
			na.append(i)
			hulpen.append(r.vlak.hulp)}))
	gelijk([af, na, hulpen], [true, [0, 1, 2], ["gleuf", "gleuf", "pijlen"]], "drie letters, met hun eigen hulp")
	gelijk(r.bord.stand(), {"woord": "naar", "standen": ["goud", "goud", "goud"], "praat": false}, "het bord is af")
	gelijk([r.vlak, r.bord.scale, r.stip.visible], [null, Vector2.ONE, true], "en hangt er weer groot, met Stip eronder")
	gelijk(r.bord._thee.keys(), [1, 2], "twee theedrinkers")
	gelijk(_klank(_gezegd), ["klank_noen", "klank_alif", "klank_raa"], "elke letter zegt zijn klank")
	for z: String in ["noen_smal", "en_zijn_lichtje", "stip", "noen_geeft_een_hand", "alif_geen_hand"]: waar(z in _gezegd, z + " klinkt: %s" % [_gezegd])
	gelijk([Staat.gegevens["geschreven"]["noen"]["gleuf"], Staat.gegevens["geschreven"]["raa"]["pijlen"], Staat.gegevens["geschreven"].has("streepje")], [1, 1, false], "wat het kind schreef is onthouden")
	await _weg()

## De hut: nu schrijft het kind het a-streepje zelf, na de letter. Dan zegt het bord wat er staat: ra, na, en met Alif erbij naa.
func test_het_bord_van_de_hut() -> void:
	var r := await _toneel()
	var tekens: Array[String] = []
	var kijk := func(_r: Regie, v: TekenVlak) -> bool:
		if tekens.is_empty() or tekens[-1] != v.teken: tekens.append(v.teken)
		return false
	await _kind(r, r.schrijf_bord.bind("ranaa", {"hulp": "pijlen", "streepje": "pijlen"}), kijk)
	gelijk(tekens, ["raa_los", "streepje_boven", "noen_begin", "streepje_boven", "alif_eind"], "na elke letter zijn streepje")
	gelijk(_klank(_gezegd), ["stuk_ra", "stuk_na", "stuk_naa"], "ra, na, naa")
	gelijk([r.bord.stand()["standen"], Staat.gegevens["geschreven"]["streepje"]["pijlen"]], [["goud", "goud", "goud"], 2], "af, en het streepje telt ook")
	gelijk(r.bord._thee.keys(), [0, 2], "Raa vooraan drinkt ook thee")
	await _weg()

## Een kind zet bij het a-streepje ook een stip: ervoor, erna, of twee tegelijk. Er hoort daar geen lichtje, dus dan is het streepje gewoon goed.
func test_een_stip_bij_het_streepje() -> void:
	for wat: String in ["stip erna", "stip ervoor", "twee streepjes", "twee stippen"]:
		for verf: String in ["", "blauw"]:
			var r := await _toneel()
			var keer := [0]
			var af: Variant = await _kind(r, r.schrijf_bord.bind("ranaa", {"hulp": "pijlen", "streepje": "pijlen"} if verf == "" else {"hulp": "hoofd", "streepje": "hoofd", "kwast": verf, "eigen": "nabil"}), func(_r: Regie, v: TekenVlak) -> bool:
				if v.teken != "streepje_boven": return false
				if v._fase != "schrijft" or v._romp or not v._lijnen.is_empty(): return true
				keer[0] += 1
				var midden: Vector2 = Schrijver.kader([v._punt]).get_center()
				var stip := func(p: Vector2) -> void:
					_pen_neer(v, p)
					_pen_op(v)
				var streep := func(op: Vector2) -> void:
					_pen_neer(v, v._punt[0] + op)
					for p in v._punt: _pen_naar(v, p + op)
					_pen_op(v)
				if wat == "stip ervoor": stip.call(midden + Vector2(70, -30))
				streep.call(Vector2.ZERO)
				if wat == "twee streepjes": streep.call(Vector2(0, -34))
				if wat in ["stip erna", "twee stippen"]: stip.call(midden + Vector2(-70, -30))
				if wat == "twee stippen": stip.call(midden + Vector2(70, -30))
				return true)
			gelijk([af, r.bord.stand()["standen"] if r.bord != null else []], [true, ["goud", "goud", "goud"]], "%s %s: het bord komt af" % [wat, verf])
			gelijk(keer[0], 2, "%s %s: en het streepje hoeft maar een keer" % [wat, verf])
			await _weg()

## Wie halverwege wegging gaat verder bij de letter die nog moet. Wie er al stond heeft zijn glas thee nog, op het kleine bord en onder de hand.
func test_verder_waar_het_kind_was() -> void:
	for q: Array in [["naar", 2, "raa_los", ["goud", "goud", "weg"], [1]], ["ranaa", 1, "noen_begin", ["goud", "weg", "dof"], [0]]]:
		var r := await _toneel()
		var gevraagd := {}
		var thee := {}
		await _kind(r, r.schrijf_bord.bind(q[0], {"al": q[1]}), func(r_: Regie, v: TekenVlak) -> bool:
			if gevraagd.is_empty(): thee.merge({"klein": r_.bord._thee.keys(), "onder de hand": v.bord._thee.keys()})
			if not gevraagd.has(v.teken): gevraagd[v.teken] = v.bord.stand()["standen"]
			return false)
		gelijk([gevraagd.keys()[0], gevraagd.values()[0]], [q[2], q[3]], "%s: hier gaat het verder" % q[0])
		gelijk(thee, {"klein": q[4], "onder de hand": q[4]}, "%s: met het glas thee van wie er al stond" % q[0])
		await _weg()

## Schreef het kind alles al, dan hangt het bord er meteen, klaar om te lezen: er komt geen tekenvlak meer.
func test_alles_stond_er_al() -> void:
	var r := await _toneel()
	var schreef := [0]
	var af: Variant = await _kind(r, r.schrijf_bord.bind("ranaa", {"al": 3}), func(_r: Regie, _v: TekenVlak) -> bool:
		schreef[0] += 1
		return false)
	gelijk([af, schreef[0], r.vlak], [true, 0, null], "er is niets meer te schrijven")
	gelijk([r.bord.stand(), r.bord._thee.keys(), r.stip.visible], [{"woord": "ranaa", "standen": ["goud", "goud", "goud"], "praat": false}, [0, 2], true], "het hele woord, met de thee van Raa en Alif, en Stip eronder")
	await _weg()

## Stopt het verhaal midden in een letter, dan houdt alles op, en blijft er niets hangen dat nog iets wil.
func test_stoppen_midden_in_een_letter() -> void:
	var r := await _toneel()
	var uit := []
	var doe := func() -> void: uit.append(await r.schrijf_bord("naar"))
	doe.call()
	for i in 40: await beelden()
	waar(r.vlak != null and r.vlak.stand()["fase"] == "schrijft", "het kind mag schrijven")
	_pen_neer(r.vlak, r.vlak._punt[0])
	Hoofd.nu.stop_verhaal()
	await beelden(4)
	gelijk(uit, [false], "het bord weet dat het niet af is")
	ruim_op()

# ------------------------------------------------------------------ de deur van Baba

## Drie keer boven, en dan onder. Elke keer leest het bord "naab" voor, en zegt het script wat er bij hoort. Het tandje hoeft maar een keer.
func test_de_deur_van_baba() -> void:
	var r := await _toneel()
	r.toon_bord("naab", ["goud", "goud", "goud"])
	var gehad := []
	var tandjes := [0]
	var standen := []
	var zet := func(r_: Regie, v: TekenVlak) -> bool:
		if v._fase != "schrijft" or v._pen: return true
		if not v._romp:
			tandjes[0] += 1
			_schrijf(v)
		elif v._lichtjes.is_empty():
			standen.append([v.gaatje, v.wenk, r_.bordwerk()._erbij != null])
			for i in 3: waar(Rect2(Vector2.ZERO, v.bord.size).encloses(v.bord.vlak_van(i)), "het hele woord is te zien, ook letter %d: %s op %s" % [i, v.bord.vlak_van(i), v.bord.size])
			var p: Vector2 = v._gaten[0] if gehad.size() == 3 else v._op_vlak() * Vector2(26.0, -118.0)
			_pen_neer(v, p)
			_pen_op(v)
		return true
	var keer: Variant = await _kind(r, r.kies_puntje.bind("baab", 0, {"anders": {"noen": "naab"}, "zinnen": ["hier_hoort_baa", "even_smal", "kijk_naar_het_lichtje"], "zeg": func(wie: String, nr: int) -> void:
		gehad.append([wie, nr, r.bord.woord, r.bord.stand()["standen"]])
		await r.zeg(["nabil_ja_slagtand", "hoi_noen"])}), zet)
	gelijk(keer, 3, "drie keer Noen")
	gelijk(gehad, [["noen", 1, "naab", ["goud", "goud", "goud"]], ["noen", 2, "naab", ["goud", "goud", "goud"]], ["noen", 3, "naab", ["goud", "goud", "goud"]]], "en dan staat er slagtand")
	gelijk(tandjes[0], 1, "het tandje schrijft het kind maar een keer")
	gelijk(standen, [[false, false, false], [false, false, false], [false, false, true], [false, true, true]], "nooit een gaatje; na twee keer kijkt Baa mee, na drie keer gloeit er een plekje")
	gelijk([r.bord.woord, r.bord.stand()["standen"], r.vlak, r.bordwerk()._erbij], ["baab", ["goud", "goud", "goud"], null, null], "en dan is het een deur")
	gelijk(_gezegd.count("nabil_ja_slagtand"), 3, "het script zegt elke keer zijn zinnen")
	gelijk(_gezegd.count("stip"), 1, "Stip zegt pas haar naam als het lichtje goed ligt")
	gelijk(Staat.gegevens["geschreven"]["baa"]["gleuf"], 1, "Baa telt een keer; Noen niet")
	waar(not Staat.gegevens["geschreven"].has("noen"), "die schreef het kind niet")
	await _weg()

# ------------------------------------------------------------------ in de lucht

## Schrijft het kind in de lucht heel klein, dan klinkt "Schrijf groot!", van wie het verhaal wil; en anders vraagt Stip het nog eens. Op een bord zegt niemand dat.
func test_te_klein_in_de_lucht() -> void:
	for q: Array in [["lucht", ["baba_schrijf_groot"], "baba_schrijf_groot"], ["lucht", [], "zwaai_met_de_letter"], ["muur", ["baba_schrijf_groot"], ""]]:
		var r := await _toneel(Vector2i(360, 640), {"avond": true})
		var klein := [0]
		var wie: Variant = await _kind(r, r.schrijf_een_van.bind(["alif", "raa"], "hoofd", q[0], ["zwaai_met_de_letter"], ["en_zijn_lichtje"], q[1]), func(_r: Regie, v: TekenVlak) -> bool:
			if v._fase != "schrijft" or not v._lijnen.is_empty(): return true
			if klein[0] > 0: return false
			klein[0] += 1
			_gezegd.clear()
			var zet := Transform2D(0.0, Vector2.ONE * v._schaal * 0.2, 0.0, Vector2(200, 120))
			_pen_neer(v, zet * Schrijver.romp("alif_los")[0][0])
			for p in Schrijver.romp("alif_los")[0]: _pen_naar(v, zet * p)
			_pen_op(v)
			return true)
		gelijk([wie, klein[0]], ["alif", 1], "%s: en dan schrijft het kind hem groot" % q[0])
		gelijk(_gezegd.filter(func(z: String) -> bool: return z in ["baba_schrijf_groot", "zwaai_met_de_letter"]), [q[2]] if q[2] != "" else [], "%s %s: wat er klinkt" % [q[0], q[1]])
		await _weg()

## Stip vraagt Baa, en het kind schrijft Noen: dat is ook goed. Het vlak beslaat de hele plek, en de letter komt in de bovenste helft.
func test_in_de_lucht() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(540, 720)]:
		var r := await _toneel(maat, {"avond": true})
		var wie: Variant = await _kind(r, r.schrijf_een_van.bind(["baa", "noen", "raa", "alif"], "hoofd", "lucht", ["eerst_baa"]), func(_r: Regie, v: TekenVlak) -> bool:
			if v._fase != "schrijft" or not v._lijnen.is_empty(): return true
			gelijk([v.position, v.size.x, v.size.y, v.sluier], [Vector2.ZERO, float(maat.x), r.paneel.position.y, 0.0], "het hele beeld tot aan de balk, en 's nachts geen schemer")
			waar(v.binnen.size.y > 250.0 and v.binnen.end.y < v.size.y * 0.75, "de letter komt bovenin: %s" % v.binnen)
			waar(v.binnen.encloses(Schrijver.kader([v._punt])), "en past daar")
			var zet := v._op_vlak()
			for l: PackedVector2Array in Schrijver.romp("noen_los"):
				_pen_neer(v, zet * l[0])
				for p in l: _pen_naar(v, zet * p)
				_pen_op(v)
			_pen_neer(v, zet * Schrijver.puntjes("noen_los")[0])
			_pen_op(v)
			return true)
		gelijk(wie, "noen", "Noen dus")
		gelijk([Staat.trede("noen"), Staat.trede("baa")], [2, 0], "die kent het nu uit het hoofd")
		waar(r.vlak != null and r.vlak.stand()["fase"] == "af", "de letter blijft staan tot het verhaal verdergaat")
		var vlak := r.vlak
		wie = await _kind(r, r.schrijf_een_van.bind(["alif"], "pijlen"))
		gelijk([wie, r.vlak == vlak], ["alif", true], "en de volgende komt in dezelfde lucht")
		r.sluit_vlak()
		await beelden(2)
		waar(not r.leg_anders.is_valid(), "daarna legt de regie het beeld weer zelf")
		await _weg()

## Een heel bord, en het kind doet eerst iets anders: het schrijft Alif op de plek van Noen, en dan een tandje met een lichtje eronder (dat is Baa), en met twee (dat
## is Jaa, die komt later).
func test_een_andere_letter_op_een_heel_bord() -> void:
	var r := await _toneel()
	var deed := [0]
	var streek := func(v: TekenVlak, t: String, puntjes: Array) -> void:
		for l: PackedVector2Array in Schrijver.romp(t) + puntjes.map(func(p: Vector2) -> PackedVector2Array: return PackedVector2Array([p])):
			_pen_neer(v, v._op_vlak() * l[0])
			for p in l: _pen_naar(v, v._op_vlak() * p)
			_pen_op(v)
	var af: Variant = await _kind(r, r.schrijf_bord.bind("naar", {"hulp": "pijlen"}), func(_r: Regie, v: TekenVlak) -> bool:
		if v._i != 0 or deed[0] >= 3: return false
		if v._fase != "schrijft" or v._pen or not v._lijnen.is_empty() or r._spreekt != "": return true
		deed[0] += 1
		match int(deed[0]):
			1: streek.call(v, "alif_los", [])
			2: streek.call(v, "noen_begin", [Vector2(20, 60)])
			3: streek.call(v, "noen_begin", [Vector2(0, 60), Vector2(45, 60)])
		return true)
	gelijk([af, deed[0]], [true, 3], "en het komt er altijd")
	for z: String in ["naam_alif", "hoi_alif_kijken", "bord_wacht_op_noen", "naam_baa", "hoi_baa_kijken", "naam_jaa", "die_komt_later"]: waar(z in _gezegd, "%s: %s" % [z, _gezegd])
	gelijk(r.bord.stand()["standen"], ["goud", "goud", "goud"], "het bord is af")
	await _weg()

## Een letter die het kind kent maar die hier niet gevraagd is komt kijken. Er is geen bord dat op iemand wacht: Stip vraagt het nog eens.
func test_een_andere_letter_in_de_lucht() -> void:
	var r := await _toneel()
	for waar_: String in ["lucht", "muur"]:
		_gezegd.clear()
		var deed := [false]
		await _kind(r, r.schrijf_een_van.bind(["alif"], "pijlen", waar_, ["zwaai_met_de_letter"]), func(_r: Regie, v: TekenVlak) -> bool:
			if deed[0]: return "hoi_raa_kijken" in _gezegd and _gezegd[-1] != "zwaai_met_de_letter"
			if v._fase != "schrijft" or v._pen: return true
			deed[0] = true
			_pen_neer(v, v._op_vlak() * Schrijver.romp("raa_los")[0][0])
			for p in Schrijver.romp("raa_los")[0]: _pen_naar(v, v._op_vlak() * p)
			_pen_op(v)
			return true)
		var na := _gezegd.slice(_gezegd.find("naam_raa"))
		gelijk(na.slice(0, 3), ["naam_raa", "hoi_raa_kijken", "zwaai_met_de_letter"], "%s: %s" % [waar_, _gezegd])
		waar(not "bord_wacht_op_alif" in _gezegd, "en niet: dit bord wacht op Alif")
		r.sluit_vlak()
		await beelden(2)
	await _weg()

## Op een bord ook, en daar zegt Stip op wie het wacht. Het kind mag het gewoon nog eens proberen.
func test_een_andere_letter_op_een_bord() -> void:
	var r := await _toneel()
	var deed := [false]
	var af: Variant = await _kind(r, r.schrijf_bord.bind("naar", {"al": 2, "hulp": "pijlen"}), func(_r: Regie, v: TekenVlak) -> bool:
		if deed[0]: return not "bord_wacht_op_raa" in _gezegd
		if v._fase != "schrijft" or v._pen: return true
		deed[0] = true
		_pen_neer(v, v._op_vlak() * Vector2(-40.0, -130.0))
		for i in 21: _pen_naar(v, v._op_vlak() * Vector2(-40.0, -130.0 + 7.0 * i))
		_pen_op(v)
		return true)
	gelijk(_gezegd.slice(_gezegd.find("naam_alif")).slice(0, 3), ["naam_alif", "hoi_alif_kijken", "bord_wacht_op_raa"], "Alif komt kijken: %s" % [_gezegd])
	gelijk([af, r.bord.stand()["standen"]], [true, ["goud", "goud", "goud"]], "en daarna komt Raa er gewoon")
	await _weg()

func test_overdag_is_er_schemer() -> void:
	var r := await _toneel()
	await _kind(r, r.schrijf_een_van.bind(["alif"], "pijlen", "lucht"))
	waar(r.vlak.sluier > 0.3, "anders zie je het licht niet")
	await _kind(r, r.schrijf_een_van.bind(["noen"], "pijlen", "muur"))
	gelijk([r.vlak.stijl, r.vlak.vlak, r.leg_anders.is_valid()], ["muur", true, false], "op de muur is het een gewoon tekenvlak")
	await _weg()

func test_de_lucht_blijft_langer_staan_dan_het_verhaal() -> void:
	var r := await _toneel()
	r.schrijf_een_van(["alif"], "pijlen", "lucht")
	await beelden(3)
	var v: TekenVlak = r.vlak
	r.stop()
	await beelden(3)
	r.free()                                                 # dat doet de regie zelf ook, een paar tellen na het stoppen
	Hoofd.nu.regie = null
	v.free()                                                 # een motorfout zou deze proef rood maken
	waar(not is_instance_valid(v), "het tekenvlak is weg")
	ruim_op()

# ------------------------------------------------------------------ je eigen bord

func test_je_eigen_bord() -> void:
	gelijk([1, 2, 3].map(EigenBord.pot), ["rood", "geel", "blauw"], "zo staan de potten op het dak (gereedschap/kunst/plekken/dak)")
	var r := await _toneel()
	await _kind(r, r.schrijf_bord.bind("naab", {"hulp": "hoofd", "streepje": "hoofd", "kwast": "rood", "eigen": "nabil", "plaatje": "slagtand"}))
	gelijk([EigenBord.is_er("nabil"), EigenBord.woord("nabil"), Staat.gegevens["eigen_borden"]["nabil"]["kleur"]], [true, "naab", "rood"], "bewaard")
	waar(r.bord.schrift() is Streken and r.bord.stand()["standen"] == ["goud", "goud", "goud"], "het bord dat er hangt is dat van het kind")
	gelijk(r.bord._thee, {}, "zonder thee: hier staat alleen wat het kind schreef")
	gelijk(Staat.trede("streepje"), 2, "ook het streepje uit het hoofd")
	var hoe: Variant = await _kind(r, r.lees.bind("naab", false))
	gelijk([hoe, r.bord.schrift() is Streken], ["hand", true], "en het is te lezen als elk ander bord")
	r.sluit_bord()
	r.toon_eigen_bord("nabil")
	gelijk([r.bord.woord, r.bord.schrift() is Streken], ["naab", true], "later staat het er weer")
	r.eigen_bord("nabil", "poort")
	waar(r.wereld.toneel().get_children().any(func(n: Node) -> bool: return n is EigenBord), "en klein in de plek")
	await _weg()

## Naast het kleine bord staat een plaatje van licht. Draait het toestel, dan hangt het bord ergens anders, en gaat het plaatje mee: helemaal in beeld, en niet over het bord.
func test_het_plaatje_ernaast_draait_mee() -> void:
	var r := await _toneel()
	var maten: Array[Vector2i] = [Vector2i(540, 720), Vector2i(360, 779), Vector2i(480, 640), Vector2i(360, 640)]
	var gezien := []
	await _kind(r, r.schrijf_bord.bind("naab", {"hulp": "hoofd", "streepje": "hoofd", "kwast": "rood", "eigen": "nabil", "plaatje": "slagtand"}), func(r_: Regie, _v: TekenVlak) -> bool:
		var s: Sprite2D = r_.bordwerk()._erbij
		if s == null or gezien.size() >= maten.size(): return false
		if _vp.size != maten[gezien.size()]:
			_vp.size = maten[gezien.size()]
			return true
		var bord := r_.bord.get_global_transform() * Rect2(Vector2.ZERO, r_.bord.size)
		var hij := Rect2(s.position - s.texture.get_size() * s.scale * 0.5, s.texture.get_size() * s.scale)
		gezien.append(Rect2(Vector2.ZERO, _vp.size).grow(1.0).encloses(hij) and hij.position.x >= bord.end.x - 6.0)
		if not gezien[-1]: fout("op %s hangt het bord op %s, en het plaatje op %s" % [_vp.size, bord, hij])
		return true)
	gelijk(gezien, [true, true, true, true], "op elke maat")
	await _weg()

# ------------------------------------------------------------------ hulp

## Het kind tikt op het speldje van de letter die het schrijven moet: die licht even op. Bij de deur springt hij uit de tas. Een ander speldje doet dat niet.
func test_een_speldje_helpt() -> void:
	var r := await _toneel()
	var gezien := {}
	for hulp: String in ["hoofd", "pijlen"]:                 # uit het hoofd, en ook als hij de pijlen al ziet
		gezien.clear()
		await _kind(r, r.schrijf_een_van.bind(["noen"], hulp, "lucht"), func(r_: Regie, v: TekenVlak) -> bool:
			if v._fase != "schrijft" or gezien.has("noen"): return false
			for l: String in ["baa", "noen"]:
				r_.paneel.getikt.emit("speldje:" + l)
				gezien[l] = v._op_s > 0.0
			return true)
		gelijk(gezien, {"baa": false, "noen": true}, "%s: alleen Noen laat zich zien" % hulp)
		r.sluit_vlak()
	gezien.clear()
	await _kind(r, r.kies_puntje.bind("baab", 0, {"anders": {"noen": "naab"}, "zeg": func(_w: String, _k: int) -> void: pass}), func(r_: Regie, _v: TekenVlak) -> bool:
		if not gezien.has("baa"):
			r_.paneel.getikt.emit("speldje:baa")
			gezien["baa"] = r_.bordwerk()._erbij is LetterFiguur
		return false)
	gelijk([gezien, r.bordwerk()._erbij], [{"baa": true}, null], "bij de deur komt Baa naast het bord staan, en daarna gaat hij weer")
	gelijk(r.paneel.getikt.get_connections().size(), 1, "en er luistert daarna niemand meer naar de tas dan de regie zelf")
	await _weg()

## Een tik op het kleine bord terwijl het kind schrijft: het fluistert zijn woord nog eens, in stukjes.
func test_het_bord_fluistert() -> void:
	var r := await _toneel()
	var luistert := [0]
	var tik := func(p: Vector2) -> void:
		var e := InputEventScreenTouch.new()
		e.pressed = true
		e.position = p
		r.bord._gui_input(e)
	await _kind(r, r.schrijf_bord.bind("naar", {"hulp": "gleuf"}), func(r_: Regie, v: TekenVlak) -> bool:
		if luistert[0] == 0:
			if v._fase != "schrijft" or r_._spreekt != "": return true
			_gezegd.clear()
			tik.call(Vector2(20, 20))
		luistert[0] += 1
		return luistert[0] < 40)                                 # zolang luistert het kind
	gelijk(_gezegd.slice(0, 2), ["stuk_naa", "klank_raa"], "naa... r")
	luistert[0] = 0
	await _kind(r, r.schrijf_bord.bind("naar", {"hulp": "gleuf", "al": 2}), func(r_: Regie, v: TekenVlak) -> bool:
		if luistert[0] == 0:
			if v._fase != "schrijft" or r_._spreekt != "": return true
			_gezegd.clear()
			tik.call(r_.bord._vlak(0).get_center())
		luistert[0] += 1
		return luistert[0] < 40)
	waar(not "stuk_naa" in _gezegd, "op een letter die er al staat: dan zegt het bord wie dat is, en fluistert het niet: %s" % [_gezegd])
	waar(not r.bord.getikt.is_connected(r.bordwerk()._op_het_kleine_bord), "en als het af is leest het bord weer gewoon")
	await _weg()

## Noen heeft een ei: Stip mag er iets anders bij zeggen dan "En zijn lichtje?".
func test_een_eigen_zin_bij_het_lichtje() -> void:
	var r := await _toneel()
	await _kind(r, r.schrijf_een_van.bind(["noen"], "gleuf", "hout", ["giet_hem_vol_nest"], ["en_zijn_ei"]))
	waar("en_zijn_ei" in _gezegd and not "en_zijn_lichtje" in _gezegd, "%s" % [_gezegd])
	gelijk(r.vlak.stijl, "hout", "op het gewone hout")
	await r.thuis("noen")
	gelijk(r.vlak, null, "en hij gaat naar de tas zoals elke letter")
	await _weg()

## De letter valt uiteen, en op elk punt landt een lichtje, een voor een.
func test_lichtjes_over_de_stad() -> void:
	var r := await _toneel(Vector2i(360, 640), {"avond": true})
	await _kind(r, r.schrijf_een_van.bind(["baa"], "hoofd", "lucht"))
	var geland: Array[int] = []
	for toren: bool in [false, true]:
		geland.clear()
		await r.strooi([[40, 200], [90, 210], [150, 190], [220, 205]], toren, func(nr: int) -> void: geland.append(nr))
		gelijk(geland, [0, 1, 2, 3], "uit de toren: %s" % toren)
	gelijk(r.vlak, null, "de lucht is weer leeg")
	await _weg()

## Wat er vooraf klaargezet wordt lukt, en laat niets achter in wat het spel onthoudt.
func test_vooruit() -> void:
	var h := await hoofd()
	var voor := JSON.stringify(Staat.gegevens)
	var onder := Control.new()
	onder.size = h.size
	h.add_child(onder)
	for stuk: Callable in Bordwerk.vooruit(["naar", "kwast", "toeter"]):
		stuk.call(onder)
		await beelden(2)
	gelijk([onder.get_child_count(), JSON.stringify(Staat.gegevens) == voor], [3, true], "drie stukken")
	onder.free()
	ruim_op()

## Wie de rode pot kiest schildert ook met rood: de kleuren staan in de volgorde van de potten op het dak.
func test_de_kleur_van_elke_pot() -> void:
	for nr in [1, 2, 3]:
		var q := Platen.ding("dak", "verfpot_%d" % nr)
		var img := q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
		var tel := {}
		for y in img.get_height(): for x in img.get_width(): for k: String in EigenBord.KLEUR:
			var c := img.get_pixel(x, y)
			if c.a == 1.0 and c.s > 0.4 and absf(fposmod(c.h - EigenBord.KLEUR[k]["vol"].h + 0.5, 1.0) - 0.5) < 0.045: tel[k] = tel.get(k, 0) + 1
		gelijk(tel.keys().filter(func(k: String) -> bool: return tel[k] == tel.values().max()), [EigenBord.pot(nr)], "verfpot_%d: %s" % [nr, tel])

## Het kind schrijft in de lucht en gaat weg. Ook als het verhaal al is opgeruimd voor de lucht verdwijnt gaat er niets mis.
func test_weg_uit_de_lucht() -> void:
	var r := await _toneel(Vector2i(360, 640), {"avond": true})
	r.schrijf_een_van(["baa"], "hoofd", "lucht")
	await beelden(3)
	Hoofd.nu.stop_verhaal()
	r.free()
	await beelden(2)
	ruim_op()
