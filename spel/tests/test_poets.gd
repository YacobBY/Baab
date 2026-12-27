# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## Waar spelers op vastliepen die het spel niet kenden (27 december 2026): een overgeslagen tandje, een vinger die net naast de pijl landt, een stuk dat al weg was voor je het kon doen, een
## lichtje waar je alleen op tikt, en Stip die iets nog eens zei dat niet meer klopte.

func _vlak(maat := Vector2(344, 352)) -> TekenVlak:
	var v := TekenVlak.new()
	v.size = maat
	v.kent = PackedStringArray(["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa"])
	_vp.add_child(v)
	return v
func _na(v: TekenVlak, s: float) -> void: for i in int(s * 20.0): v._process(0.05)
func _haal(v: TekenVlak, l: PackedVector2Array) -> void:
	_pen_neer(v, l[0])
	for p in l: _pen_naar(v, p)
	_pen_op(v)
func _recht(a: Vector2, b: Vector2) -> PackedVector2Array: return Schrijver.verdeel(PackedVector2Array([a, b]), 12)

## Een vinger landt een vingertop naast de pijl, en gaat de goede kant op: het licht loopt mee. Verder weg nog niet, en verderop in de streek ook niet.
func test_naast_de_pijl_beginnen() -> void:
	await hoofd()
	for t: String in ["baa_los", "alif_los", "sjien_los", "waaw_los", "thaa_los", "raa_los"]: for kant: float in [-1.0, 1.0]:
		var v := _vlak()
		v.vraag(Schrijver.letter(t), "los", "gleuf")
		var dwars: Vector2 = v._langs[0].orthogonal() * kant
		var van := v._punt[0] + dwars * 40.0
		_haal(v, _recht(van, van + v._langs[0] * 30.0))
		waar(v._raak[0] == 1, "%s, 40 naast de pijl (%s): er loopt licht mee" % [t, kant])
		waar(v._raak.count(1) < v._raak.size() * 0.45, "%s (%s): en niet de halve letter" % [t, kant])
		v.vraag(Schrijver.letter(t), "los", "gleuf")
		_haal(v, _recht(v._punt[0] + dwars * 60.0, v._punt[0] + dwars * 60.0 + v._langs[0] * 14.0))
		gelijk(v._raak[0], 0, "%s, 60 ernaast (%s): dat is te ver" % [t, kant])
		v.free()
	ruim_op()

## Het kind snijdt een tandje af: dan loopt het licht door met zijn vinger, en het tandje blijft leeg. Begint het daarna bij de pijl, dan loopt dat tandje vol, welke kant het ook op gaat.
func test_een_overgeslagen_tandje() -> void:
	await hoofd()
	var v := _vlak()
	v.vraag("baa", "los", "gleuf")
	var n := v._punt.size()
	var na := ceili(45.0 / (Schrijver.FIJN * v._schaal))      # verder van het gat dan een vinger breed is
	var gat := ceili(40.0 / (Schrijver.FIJN * v._schaal))
	for i in n: if i < n / 3 or i > n / 3 + gat and i < n / 3 + gat + na: v._vul(i)      # licht, een gat, en weer licht
	var o := v.beurt()
	gelijk(o, Vector2i(n / 3, n / 3 + gat), "er is een gat met licht aan allebei de kanten")
	_haal(v, v._punt.slice(n / 3 + gat + na - 1))
	gelijk([v._raak[-1], v.beurt()], [1, o], "wie verder gaat waar het licht ophield schrijft gewoon door, en het gat blijft over")
	waar(not v._romp, "de letter is nog niet af")
	_haal(v, _recht(v._punt[o.y], v._punt[o.x]))
	waar(v._romp, "en ook tegen de streek in loopt het gat vol")
	v.free()
	ruim_op()

## Zo ging het met Baa met het dubbel-teken: het tandje was bijna dicht, en vijf keer begon de speler precies bij de pijl, en ging dan naar beneden in plaats van eroverheen.
func test_bij_de_pijl_en_dan_naar_beneden() -> void:
	await hoofd()
	var v := _vlak()
	v.vraag("sjien", "los", "gleuf")
	var top := 0
	for i in range(8, v._punt.size() / 2): if v._langs[i - 1].y < 0.0 and v._langs[i].y >= 0.0 and top == 0: top = i
	waar(top > 0, "Sjien heeft een tandje")
	var half := ceili(22.0 / (Schrijver.FIJN * v._schaal))
	for i in top + half * 2: if i < top - half or i > top + half: v._vul(i)
	var o := v.beurt()
	_haal(v, _recht(v._punt[o.x], v._punt[o.x] + Vector2(-24, 30)))
	waar(v.beurt().x > o.y, "wie bij de pijl begint komt altijd verder")
	v.free()
	ruim_op()

## En wie achteraan begint krijgt nog steeds geen licht mee: zo leert de hand de goede kant.
func test_achteraan_beginnen_helpt_niet() -> void:
	await hoofd()
	for t: String in ["waaw_los", "sjien_los", "baa_los", "miem_los"]:
		var v := _vlak()
		v.vraag(Schrijver.letter(t), "los", "gleuf")
		var om := v._punt.duplicate()
		om.reverse()
		_haal(v, om)
		waar(v._raak.count(1) <= 1, t + ": tegen de streek in loopt er geen licht mee")
		v.free()
	ruim_op()

## Na vier tellen zegt Stip dat er nog een stukje mist. Dan gloeit het nog lang genoeg om het te doen.
func test_het_stuk_blijft_gloeien() -> void:
	await hoofd()
	for hulp: String in ["pijlen", "hoofd"]:
		var v := _vlak()
		v.vraag("baa", "los", hulp)
		_haal(v, v._punt.slice(0, int(v._punt.size() * 0.66)))
		_na(v, 14.0)
		gelijk([v._mist.size(), v._lijnen.size()], [1, 1], hulp + ": na veertien tellen gloeit het nog")
		_haal(v, v._mist[0])
		_na(v, 0.6)
		waar(v._romp, hulp + ": en wie het dan doet heeft zijn letter")
		v.free()
	ruim_op()

## Laat het kind halverwege los, of trekt het na wat er gloeit, dan zijn het twee halen en een letter. Waar je ook losliet: het is nooit een Kaaf (een kar met een krul).
func test_twee_halen_zijn_een_letter() -> void:
	await hoofd()
	for t: String in ["baa_los", "taa_los", "thaa_los", "noen_los", "sien_los", "sjien_los", "jaa_los", "raa_los", "daal_los", "waaw_los", "laam_los", "baa_begin", "sien_begin"]:
		var heel: PackedVector2Array = Schrijver.romp(t)[0]
		for d: float in [0.3, 0.4, 0.5, 0.6, 0.7, 0.8]:
			var n := int(heel.size() * d)
			var een := heel.slice(0, n)
			var twee := heel.slice(n + 4)
			if twee.size() < 4: continue
			var om := een.duplicate()
			om.reverse()
			for lijnen: Array in [[een, twee], [twee, een], [om, twee], [twee, om]]:
				waar(Schrijver.oordeel(t, lijnen)["letter"] != "kaaf", "%s, losgelaten op %s: geen Kaaf" % [t, d])
	for t: String in ["baa_los", "noen_los", "daal_los"]: gelijk(Schrijver.oordeel(t, Schrijver.romp("kaaf_los"))["letter"], "kaaf", t + " gevraagd, en het is echt een Kaaf")
	ruim_op()

## De diepe Haa in het midden in twee halen, zoals op het zeil: tot de punt, en dan een eind verderop verder. Is dat stukje klein, dan is hij af. Is het groter, dan gloeit precies dat, en niet een
## stuk dat er al staat. Eerst was de tweede haal een lichtje, en deed een kind er een halve minuut over.
func test_de_diepe_haa_in_twee_halen() -> void:
	await hoofd()
	for t: String in ["haa_dik_midden", "chaa_midden", "djiem_midden"]:
		var heel: PackedVector2Array = Schrijver.romp(t)[0]
		var punt := 0
		for i in heel.size() * 6 / 10: if heel[i].x < heel[punt].x: punt = i
		var een := heel.slice(0, punt + 1)
		for over: int in [0, 12, 20, 26, 30, 34, 36]:
			var u := Schrijver.oordeel(t, [een, heel.slice(punt + 1 + over)])
			waar(u["romp"], "%s, %d punten overgeslagen: dat is hem (%s)" % [t, over, u["soort"]])
		for over: int in [40, 44]:
			var rest := heel.slice(punt + 1 + over)
			var u := Schrijver.oordeel(t, [een, rest])
			waar(u["soort"] == "stuk" and u["mist"].size() == 1, "%s, %d overgeslagen: er mist een stuk, en maar een (%s)" % [t, over, u["mist"].size()])
			if not u["mist"].is_empty(): waar(Schrijver.kader(u["mist"]).get_center().distance_to(heel[punt + 1 + over / 2 + 12]) < 30.0, "en dat gloeit waar het hoort: %s" % Schrijver.kader(u["mist"]))
	waar(not Schrijver.oordeel("sien_midden", [Schrijver.romp("baa_midden")[0]])["romp"], "een tandje te weinig is nog steeds geen Sien")
	ruim_op()

## Tikt het kind alleen op het lichtje dat rondzweeft, dan gloeit het boven en onder de letter. Er is nog niets gekozen, en welke van de twee hoort verklapt het niet.
func test_tikken_op_het_lichtje() -> void:
	await hoofd()
	var v := _vlak()
	v.gaatje = false
	v.vraag("noen", "los", "gleuf")
	_haal(v, v._punt)
	v.laat_zweven(v.global_position + Vector2(170, 30))
	var hij := v._zwever
	var tikte := [0]
	v.tikt_op_lichtje.connect(func() -> void: tikte[0] += 1)
	_pen_neer(v, hij.position)
	_pen_op(v)
	waar(v._kan_hier > 0.0, "er gloeit waar het heen kan")
	var p := v._waar_het_kan()
	waar(v._boven(p[0]) and not v._boven(p[1]), "boven, en onder")
	gelijk([v._lichtjes.size(), v._zwever == hij, tikte[0]], [0, true, 1], "en het lichtje zweeft er nog")
	_na(v, TekenVlak.KAN_HIER_S + 0.2)
	gelijk(v._kan_hier, 0.0, "dan is het weer weg")
	v.free()
	ruim_op()

## Wat Stip nog eens zegt is haar vraag, en nooit iets dat niet meer klopt.
func test_stip_herhaalt_haar_vraag() -> void:
	var r := await _toneel()
	r._laatste = "schrijf_in_de_lucht"
	for id: String in ["nog_een_stukje_kijk_daar", "hoi_raa_kijken", "nog_twee_lichtjes", "stip"]:
		await r.zeg_nu([id])
		gelijk(r._laatste, "schrijf_in_de_lucht", id + " is geen vraag")
	for id: String in Zinnen.alle(): if id.begins_with("hoi_") and (id.ends_with("_kijken") or "_nog_" in id): waar(Regie._is_opmerking(id), id)
	for wat: String in Schrijver.NOG: for id: String in Schrijver.NOG[wat]: waar(Regie._is_opmerking(id), id)
	r.vraag_erbij(["en_zijn_lichtje"])
	await r.zeg("en_zijn_lichtje")
	gelijk([r._laatste, r._vraag_ervoor], ["en_zijn_lichtje", "schrijf_in_de_lucht"], "nu vraagt ze naar zijn lichtje")
	r.vlak = TekenVlak.new()
	r._boven.add_child(r.vlak)
	r.vlak.size = Vector2(344, 352)
	r.vlak.vraag("baa", "los", "pijlen")
	r.herhaal()
	gelijk(r._laatste, "schrijf_in_de_lucht", "maar is de letter weggewaaid, dan vraagt ze weer om de letter")
	await _weg()

## Loopt er in de gleuf geen licht mee, dan zegt Stip waar je begint. Daarna is haar vraag nog dezelfde.
func test_stip_zegt_waar_je_begint() -> void:
	var r := await _toneel()
	var bezig := [0]
	await _kind(r, r.schrijf.bind("waaw", "los", "gleuf", ["schrijf_in_de_lucht"]), func(_r: Regie, v: TekenVlak) -> bool:
		if v._fase != "schrijft" or v._pen or r._spreekt != "": return true
		bezig[0] += 1
		if bezig[0] == 1:
			var om := v._punt.duplicate()
			om.reverse()
			_haal(v, om)
		elif Regie.PIJL in _gezegd: _haal(v, v._punt)
		return true)
	gelijk([_gezegd.count(Regie.PIJL), r._laatste], [1, "schrijf_in_de_lucht"], "%s" % [_gezegd])
	await _weg()

# ------------------------------------------------------------------ de tweede ronde: hoofdstukje 21, 22 en 24

func _krabbel(v: TekenVlak) -> void: _haal(v, PackedVector2Array([Vector2(60, 60), Vector2(300, 90), Vector2(80, 130), Vector2(290, 170), Vector2(70, 210)]))

## Sien stond er voor twee derde, en de speler begon vijf keer precies bij de pijl, en ging dan terug over het licht. Nu gloeit de rest meteen, en zegt Stip waar; en na drie keer loopt
## het licht zo ver als zijn vinger ging. Zo komt wie bij de pijl begint er altijd.
func test_verkeerd_om_vanaf_de_pijl() -> void:
	await hoofd()
	for q: Array in [["sien_los", 0.6], ["baa_los", 0.4], ["waaw_los", 0.4], ["faa_los", 0.4], ["chaa_los", 0.4]]:
		var t: String = q[0]
		var v := _vlak()
		v.vraag(Schrijver.letter(t), "los", "gleuf")
		_haal(v, v._punt.slice(0, int(v._punt.size() * q[1])))
		var zei := []
		v.niets.connect(func() -> void: zei.append("niets"))
		v.nog.connect(func(wat: String, _n: int) -> void: zei.append(wat))
		var terug := func() -> void:
			var o := v.beurt()
			var om := v._punt.slice(maxi(0, o.x - 12), o.x + 1)
			om.reverse()
			_haal(v, om)
		var was := v.beurt()
		terug.call()
		_na(v, 1.0)
		gelijk([zei, v._mist.size(), v.beurt()], [["stukje"], 1, was], t + ": het begon bij de pijl, dus «Begin bij de groene pijl» helpt niet: meteen gloeit de rest")
		terug.call()
		_na(v, 0.2)
		gelijk([v._mist.size(), v.beurt()], [1, was], t + ": de tweede keer ook")
		terug.call()
		waar(v._romp or v.beurt().x > was.x + 6, t + ": de derde keer loopt het licht verder: %s" % [v.beurt()])
		var keer := 0
		while not v._romp and v._fase == "schrijft" and keer < 60:
			keer += 1
			terug.call()
		waar(v._romp or v._fase != "schrijft", t + ": en zo komt hij af")
		v.free()
	ruim_op()

## Wie er zomaar in tikt of ergens anders krabbelt krijgt geen letter cadeau.
func test_krabbelen_helpt_niet() -> void:
	await hoofd()
	var v := _vlak()
	v.vraag("alif", "los", "gleuf")
	for i in 8:
		_pen_neer(v, v._punt[0])
		_pen_op(v)
		_haal(v, _recht(Vector2(20, 330), Vector2(70, 300)))
	gelijk(v._raak.count(1), 0, "er loopt geen licht")
	var om := v._punt.slice(0, 12)
	om.reverse()
	_haal(v, om)
	gelijk(v._raak.count(1), 0, "ook niet als het daarna een keer verkeerd om naar de pijl toe schrijft")
	v.free()
	ruim_op()

## Laam achteraan komt van zijn buur omhoog, en gaat langs dezelfde weg terug. Laat het kind bovenaan los, dan staat de pijl waar het donker begint, en niet weer bovenaan op het licht.
func test_laam_mag_boven_los() -> void:
	await hoofd()
	for t: String in ["laam_eind", "laam_midden"]:
		var v := _vlak()
		v.vraag("laam", Schrijver.vorm(t), "gleuf")
		var top := 0
		for i in v._punt.size(): if v._punt[i].y < v._punt[top].y: top = i
		_haal(v, v._punt.slice(0, top + 1))
		var o := v.beurt()
		waar(o.x > top + 8 and v._punt[o.x].y > v._punt[top].y + 60.0, "%s: de pijl staat onderaan: %s, boven is %d" % [t, o, top])
		_haal(v, v._punt.slice(o.x))
		waar(v._romp or v._fase != "schrijft", t + ": en van daar schrijft het hem af")
		v.free()
	ruim_op()

## Van Taa gloeide het laatste stukje, en de speler tikte daarop. Dat werd een lichtje, en er stond een Noen.
func test_tikken_op_wat_gloeit() -> void:
	await hoofd()
	for hulp: String in ["pijlen", "hoofd"]: for t: String in ["taa", "noen", "baa"]:
		var v := _vlak()
		v.vraag(t, "los", hulp)
		var wie := []
		v.andere.connect(func(_s: String, l: String) -> void: wie.append(l))
		_haal(v, v._punt.slice(0, int(v._punt.size() * 0.72)))
		_na(v, 2.5)
		var m: Array = v._mist.duplicate(true)
		gelijk(m.size(), 1, "%s, %s: er gloeit een stuk" % [t, hulp])
		if m.size() != 1: continue
		var p: PackedVector2Array = m[0]
		_pen_neer(v, p[p.size() / 2])
		_pen_op(v)
		_na(v, 3.0)
		gelijk([wie, v._mist, v._lichtjes.size(), v._lijnen.size()], [[], m, 0, 1], "%s, %s: het gloeit nog, en er is geen lichtje" % [t, hulp])
		_haal(v, p)
		_na(v, 0.6)
		waar(v._romp, "%s, %s: en wie het dan schrijft heeft zijn romp" % [t, hulp])
		v.free()
	ruim_op()

## Is het kind de vorm kwijt, dan komt de hulp ook zonder dat het iets schrijft: door op Stip te tikken, of door te wachten. En waait er een haal weg, dan doet het vuurvliegje het meteen voor.
func test_wie_de_vorm_kwijt_is() -> void:
	await hoofd()
	var v := _vlak()
	v.vraag("sien", "los", "pijlen")
	v.vraagt_hulp()
	gelijk(v.hulp, "pijlen", "een tik op Stip: het vuurvliegje doet het voor")
	v.vraagt_hulp()
	gelijk(v.hulp, "gleuf", "nog een tik: daar is de gleuf")
	v.vraag("sien", "los", "hoofd")
	for i in 2: v.vraagt_hulp()
	gelijk(v.hulp, "hoofd", "uit het hoofd licht hij eerst twee keer op")
	v.vraagt_hulp()
	gelijk(v.hulp, "pijlen", "en dan komen de pijlen")
	v.vraag("sien", "los", "pijlen")
	_na(v, TekenVlak.GLEUF_NA - 1.0)
	gelijk(v.hulp, "pijlen", "nog even wachten")
	_na(v, 1.5)
	gelijk(v.hulp, "gleuf", "en dan komt de gleuf vanzelf")
	v.vraag("sien", "los", "pijlen")
	_krabbel(v)
	_na(v, 2.2)
	gelijk([v._lijnen.size(), v.hulp], [0, "pijlen"], "de krabbel waaide weg")
	waar(v.stilte() < 1.0, "en voor de regie begint de stilte dan opnieuw: %.1f" % v.stilte())
	_na(v, TekenVlak.NOG_EENS_VOOR)
	Hoofd.rust = false
	var vliegt := v._vliegje()
	Hoofd.rust = true
	waar(vliegt != Vector2.INF, "en een paar tellen later doet het vuurvliegje het voor")
	v.free()
	ruim_op()

# ------------------------------------------------------------------ de derde ronde: hoofdstukje 26, 28 en 29

## De diepe Haa in het midden: de streek gaat naar de punt, en over zijn kop weer terug. Laat het kind op de punt los, dan stond de pijl daar, midden op het licht, en ging een speler zeven keer
## van de punt recht naar het donker. Nu staat de pijl waar het donker begint, en is die ene haal genoeg.
func test_de_pijl_ligt_niet_op_het_licht() -> void:
	await hoofd()
	for t: String in ["haa_dik_midden", "chaa_midden", "djiem_midden", "laam_eind"]:
		var v := _vlak()
		v.vraag(Schrijver.letter(t), "midden" if t.ends_with("midden") else "eind", "gleuf")
		var keer := 0
		for i in range(4, v._punt.size() - 4): if keer == 0 and v._langs[i - 3].dot(v._langs[i + 3]) < -0.4: keer = i
		waar(keer > 0, t + " keert om")
		_haal(v, v._punt.slice(0, keer + 1))
		var o := v.beurt()
		if o.x < 0: continue
		var licht := 0
		for j in o.x: if v._punt[j].distance_to(v._punt[o.x]) < 0.6 * v._dik and v._langs[j].dot(v._langs[o.x]) < -0.5: licht += 1
		gelijk(licht, 0, "%s: de pijl (%d van %d) staat niet op zijn eigen heenweg" % [t, o.x, v._punt.size()])
		_haal(v, v._punt.slice(o.x))
		waar(v._romp or v._fase != "schrijft", t + ": van daar schrijft het hem af")
		v.free()
	ruim_op()

## Faa stond er, op een kiertje boven in zijn lus na, en het kind tikte op het gat van zijn lichtje. De eerste keer gloeit het kiertje. Tikt het dan nog eens, dan is het genoeg: de rest vult zich, en
## het lichtje komt. Is er nog een groot stuk leeg, dan niet, en
## een tik ergens anders ook niet.
func test_een_tik_op_het_gat_van_het_lichtje() -> void:
	await hoofd()
	for t: String in ["faa", "noen", "djiem", "qaaf"]:
		var v := _vlak()
		v.kent.append_array(["faa", "djiem", "qaaf"])
		v.vraag(t, "los", "gleuf")
		var n := v._punt.size()
		for i in n: if i < n / 5 or i > n / 5 + ceili(40.0 / (Schrijver.FIJN * v._schaal)): v._vul(i)
		waar(v.beurt().x > 0, t + ": er is een kiertje open")
		var wou := v.beurt()
		_haal(v, PackedVector2Array([Vector2(12, 12), Vector2(13, 12)]))
		gelijk([v._romp, v.beurt()], [false, wou], t + ": een tik in de hoek is niets")
		v._vast = 0
		_haal(v, PackedVector2Array([v._gaten[0] + Vector2(3, 2), v._gaten[0] + Vector2(4, 2)]))
		_na(v, 0.2)
		gelijk([v._romp, v._lichtjes.size(), v._mist.size()], [false, 0, 1], t + ": een tik op het gat, en het kiertje gloeit")
		_haal(v, PackedVector2Array([v._gaten[0] + Vector2(3, 2), v._gaten[0] + Vector2(4, 2)]))
		gelijk([v._romp, v._lichtjes.size()], [true, 1], t + ": nog een tik, en het lichtje komt")
		v.vraag(t, "los", "gleuf")
		for i in n * 6 / 10: v._vul(i)
		for keer in 3: _haal(v, PackedVector2Array([v._gaten[0], v._gaten[0] + Vector2(1, 0)]))
		gelijk([v._romp, v._lichtjes.size()], [false, 0], t + ": staat hij er nog maar half, dan komt er geen lichtje")
		v.free()
	ruim_op()

## Het kind schreef Faa, en trekt hem nog een keer over, een beetje ernaast. Dat blijft niet staan, en een tik op de goede plek is daarna gewoon goed. Een krul in een kar blijft wel staan: dan is
## het een Kaaf.
func test_nog_eens_over_de_letter() -> void:
	await hoofd()
	for hulp: String in ["pijlen", "hoofd"]: for t: String in ["faa", "noen", "djiem", "taa", "baa"]: for opzij: Vector2 in [Vector2(9, 7), Vector2(-8, 10)]:
		var v := _vlak()
		v.kent.append_array(["faa", "djiem"])
		v.vraag(t, "los", hulp)
		var zei := []
		v.andere.connect(func(s: String, l: String) -> void: zei.append(s + " " + l))
		v.klaar.connect(func(u: Dictionary) -> void: zei.append("klaar " + u["letter"]))
		_haal(v, v._punt)
		_na(v, 0.8)
		waar(v._romp, "%s, %s: de romp staat er" % [t, hulp])
		for keer in 2:
			_haal(v, Transform2D(0.0, opzij) * v._punt)
			_na(v, 0.5)
		gelijk([v._lijnen.size(), v._romp], [1, true], "%s, %s: wat eroverheen kwam waait weg" % [t, hulp])
		for g: Vector2 in v._gaten.duplicate(): _haal(v, PackedVector2Array([g, g + Vector2(1, 0)]))
		_na(v, 3.0)
		gelijk(zei, ["klaar " + t], "%s, %s: en zijn lichtje ligt goed" % [t, hulp])
		v.free()
	var k := _vlak()
	k.vraag("baa", "los", "pijlen")
	k.ook = ["kaaf_los"]
	var kaaf := Schrijver.romp("kaaf_los")
	for l: PackedVector2Array in kaaf: _haal(k, k._op_vlak() * l)
	gelijk(k._lijnen.size(), 2, "een kar en een krul zijn twee halen")
	k.free()
	ruim_op()

## De trommel met de stok (verhaal 7) heeft twee streken, en het kind mag met allebei beginnen. Ook daar komt wie bij de pijl begint altijd verder, en telt een tik op het gat van Zaa pas als de stok er staat.
func test_de_trommel_met_de_stok() -> void:
	await hoofd()
	for l: String in ["taa_dik", "dhaa_dik"]: for vorm: String in ["los", "begin", "midden", "eind"]: for eerst: int in [0, 1]:
		var t := "%s_%s, eerst streek %d" % [l, vorm, eerst]
		var v := _vlak()
		v.kent.append_array(["taa_dik", "dhaa_dik"])
		v.vraag(l, vorm, "gleuf")
		var stok := v._streek.find(1)
		var rij: Array = [v._punt.slice(0, stok), v._punt.slice(stok)]
		if l == "dhaa_dik":
			for i in stok: v._vul(i)
			for keer in 3: _haal(v, PackedVector2Array([v._gaten[0], v._gaten[0] + Vector2(1, 0)]))
			waar(not v._romp and v._raak[stok] == 0, t + ": zonder stok komt er nog geen lichtje")
			v.vraag(l, vorm, "gleuf")
		var eerste: PackedVector2Array = rij[eerst]
		_haal(v, eerste.slice(0, eerste.size() / 2))
		waar(v._raak.has(1), t + ": er loopt licht")
		var keer := 0
		while not v._romp and v._fase == "schrijft" and keer < 60:      # steeds bij de pijl, en dan de verkeerde kant op
			keer += 1
			var o := v.beurt()
			_haal(v, _recht(v._punt[o.x], v._punt[o.x] - v._langs[o.x] * 34.0))
		waar(v._romp or v._fase != "schrijft", "%s: zo komt hij ook af (%d keer)" % [t, keer])
		v.vraag(l, vorm, "gleuf")
		for k: int in [eerst, 1 - eerst]: _haal(v, rij[k])
		waar(v._romp or v._fase != "schrijft", t + ": twee nette halen, en hij is er")
		v.free()
	ruim_op()

## De diepe Haa en Djiem springen uit je tas en gaan naast het bord zitten. Ze zaten op dezelfde plek: een kind dat de diepe Haa zocht zag alleen Djiem.
func test_de_twee_letters_bij_het_gat() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(768, 1024)]:
		var r := await _toneel(maat)
		Staat.gegevens["thuis"] = Staat.BEGIN[28]["thuis"].duplicate()
		r.paneel.leg()
		var gat := r.tuinwerk("gat")
		var zag := [null]
		await _kind(r, r.vul_het_gat.bind("habl", 0, {"ook": {"djiem": "djabal"}, "hulp": "hoofd", "kaal": [1], "meteen": true}), func(_r: Regie, v: TekenVlak) -> bool:
			if zag[0] != null: return false
			if gat._bij_het_gat.size() < 2: return true
			zag[0] = gat._bij_het_gat.keys().map(func(l: String) -> Rect2: return Rect2(gat._bij_het_gat[l].position + gat._bij_het_gat[l].vlak().position, gat._bij_het_gat[l].vlak().size))
			waar(Rect2(Vector2.ZERO, maat).grow(1.0).encloses(zag[0][0]) and Rect2(Vector2.ZERO, maat).grow(1.0).encloses(zag[0][1]), "%s: ze staan allebei in beeld: %s" % [maat, zag[0]])
			return v == null)
		waar(zag[0] != null and not zag[0][0].intersects(zag[0][1]), "%s: en niet over elkaar heen: %s" % [maat, zag[0]])
		await _weg()

## «Schrijf hem maar in de lucht», en de letter staat op een bord van de plek, laag in beeld. Dat bord schuift omhoog: anders ligt het tekenvlak over de letter die het kind moet schrijven.
func test_het_bord_blijft_te_zien() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(360, 779), Vector2i(768, 1024)]:
		var r := await _toneel(maat)
		r.wereld.van_dichtbij(2.0, 135.0, 60.0)
		await beelden(3)
		var midden := Vector2(135, 200)
		var hier := func() -> Rect2: return Rect2(r.wereld.op_scherm(midden) - Vector2(60, 24), Vector2(120, 48))
		var was: Rect2 = hier.call()
		var toen := [null]
		await _kind(r, r.roepen.bind("baa", was), func(_r: Regie, v: TekenVlak) -> bool:
			if toen[0] == null and v._fase == "schrijft": toen[0] = [hier.call(), v.global_position.y, r.roep._vak_erbij()]
			return false)
		if toen[0] == null: fout("%s: er kwam geen tekenvlak" % maat)
		else:
			waar(toen[0][0].end.y <= toen[0][1] + 1.0, "%s: het bord hangt boven het tekenvlak: %s, %s" % [maat, toen[0][0], toen[0][1]])
			waar(toen[0][2].position.distance_to(toen[0][0].position) < 2.0, "%s: en daar springt de letter heen: %s" % [maat, toen[0][2]])
		waar(hier.call().position.distance_to(was.position) < 1.0, "%s: daarna hangt het weer waar het hing" % maat)
		await _weg()

## «Kijk eens op je tas»: de letters daar huppen, allemaal. «Kijk eens in je boekje»: het boekje.
func test_wat_ze_wijst_hupt() -> void:
	var r := await _toneel()
	Hoofd.rust = false
	var groot := func(wat: String) -> float: return r.paneel.vakje(wat).groei
	for q: Array in [["hint_op_je_tas", Paneel._op_de_tas().map(func(l: String) -> String: return "speld/" + l)]]:
		var zag := {}
		r.zeg_nu([q[0]])
		for i in 60:
			await beelden()
			for wat: String in q[1]: if groot.call(wat) > 1.1: zag[wat] = true
		gelijk(zag.size(), q[1].size(), "%s: ze huppen allemaal: %s" % [q[0], zag.keys()])
	Hoofd.rust = true
	await _weg()

# ------------------------------------------------------------------ de vierde ronde: hoofdstukje 31, 32, 34 en 35

## De Qaaf van hoofdstukje 31, zoals de speler hem achterliet: vol, op een krulletje aan zijn staart na.
func _qaaf() -> TekenVlak:
	var v := _vlak()
	v.kent.append("qaaf")
	v.vraag("qaaf", "los", "gleuf")
	_haal(v, v._punt.slice(0, int(v._punt.size() * 0.82)))
	return v

## Dertien keer tikte en veegde hij bij de gaten van de lichtjes, en een keer op de pijl. Een tik op de pijl, of op wat er nog mist, is genoeg.
func test_een_tik_op_het_restje() -> void:
	await hoofd()
	for waar_: String in ["pijl", "midden", "eind"]:
		var v := _qaaf()
		var o := v.beurt()
		waar(o.x > 0 and not v._romp, "er mist nog een krulletje")
		_na(v, 0.5)
		var p: Vector2 = {"pijl": v._punt[o.x] + v._langs[o.x] * 8.0, "midden": v._punt[(o.x + o.y) / 2], "eind": v._punt[o.y]}[waar_]
		_haal(v, PackedVector2Array([p, p + Vector2(1, 1)]))
		_na(v, 0.2)
		gelijk([v._romp, v._lichtjes.size()], [true, 0], waar_ + ": een tik, en hij is vol. Nu zijn lichtjes")
		v.free()
	var half := _vlak()
	half.vraag("qaaf", "los", "gleuf")
	_haal(half, half._punt.slice(0, half._punt.size() / 2))
	var b := half.beurt()
	for i in 4: _haal(half, PackedVector2Array([half._punt[b.x], half._punt[b.x] + Vector2(1, 1)]))
	_na(half, 20.0)
	gelijk([half._romp, half.beurt()], [false, b], "staat hij er nog maar half, dan schrijft het kind zelf verder")
	half.free()
	ruim_op()

## Lukt het drie keer niet, of gloeit het al tien tellen, dan maakt het vuurvliegje het af: ook met beeld, en niet in een klap.
func test_het_vuurvliegje_maakt_het_af() -> void:
	await hoofd()
	for rust: bool in [true, false]: for hoe: String in ["wacht", "naast"]:
		var wat := "%s, %s" % [hoe, "rust" if rust else "beeld"]
		var v := _qaaf()
		Hoofd.rust = rust
		if hoe == "naast": for i in 3:
			_haal(v, PackedVector2Array([v._gaten[0], v._gaten[0] + Vector2(1, 1)]))
			_na(v, 0.3)
			gelijk(v._romp, false, "%s: na %d keer nog niet" % [wat, i + 1])
		else:
			_na(v, TekenVlak.BIJNA_NA + TekenVlak.RESTJE_S - 0.5)
			gelijk(v._romp, false, wat + ": eerst mag het kind het zelf")
		var tussen := false
		for i in 80:
			_na(v, 0.05)
			if v._af_s >= 0.0 and v._vliegje() != Vector2.INF and v._vliegje().distance_to(v._punt[maxi(0, v.beurt().x - 1)]) < 8.0: tussen = true
		gelijk(v._raak.count(0), 0, wat + ": er blijft geen kiertje open")
		gelijk([v._romp, tussen], [true, not rust], wat + ": dan is hij vol, en het licht liep achter het vuurvliegje aan")
		Hoofd.rust = true
		v.free()
	var v := _qaaf()
	Hoofd.rust = false
	_na(v, TekenVlak.BIJNA_NA + TekenVlak.RESTJE_S + 0.8)
	waar(v._af_s > -INF, "het vuurvliegje is bezig")
	_haal(v, v._punt.slice(v.beurt().x))
	waar(v._romp and v._af_s == -INF, "en doet het kind het dan toch zelf, dan houdt het vuurvliegje op")
	Hoofd.rust = true
	v.free()
	var k := _vlak()
	k.vraag("baa", "los", "gleuf")
	k.rustig = true
	_haal(k, k._punt.slice(0, int(k._punt.size() * 0.85)))
	_na(k, 25.0)
	gelijk(k._romp, false, "speelt het kind zomaar, dan komt er niemand helpen")
	k.free()
	ruim_op()

## Al zijn vegen en tikken zoals ze in het logboek staan, op een even groot vlak. Na de vierde stond de Qaaf er, op het krulletje na; eerst was hij na alle negentien nog niet af.
const Q31 := [
	[[235, 425], [255, 450], [265, 475], [262, 500], [240, 515], [200, 515], [165, 505], [140, 485], [125, 455], [135, 425], [160, 410]],
	[[243, 445], [262, 470], [268, 495], [258, 512], [230, 518], [195, 512], [160, 500], [138, 478], [128, 450], [135, 425], [155, 412], [175, 410]],
	[[240, 440]],
	[[250, 452], [262, 470], [268, 495], [258, 512], [230, 518], [195, 512], [160, 500], [138, 478], [128, 450], [135, 425], [155, 412], [175, 410]],
	[[128, 485], [145, 508], [180, 518], [220, 516], [252, 498], [268, 465], [262, 430], [240, 400], [218, 388], [205, 400], [210, 425]],
	[[210, 350]],
	[[210, 340], [218, 350], [210, 360], [202, 350], [210, 340]],
	[[255, 340], [263, 350], [255, 360], [247, 350], [255, 340]],
	[[255, 350]],
	[[128, 485], [145, 508], [180, 518], [220, 516], [252, 498], [268, 465], [262, 430], [240, 400], [218, 388], [205, 400], [210, 425]],
	[[210, 340], [218, 350], [210, 360], [202, 350], [210, 340]],
	[[198, 350], [200, 342], [206, 336], [214, 334], [222, 338], [226, 346], [224, 354], [218, 360], [210, 362], [202, 358], [198, 350]],
	[[243, 350], [245, 342], [251, 336], [259, 334], [267, 338], [271, 346], [269, 354], [263, 360], [255, 362], [247, 358], [243, 350]],
	[[133, 484]],
	[[198, 350], [200, 342], [206, 336], [214, 334], [222, 338], [226, 346], [224, 354], [218, 360], [210, 362], [202, 358], [198, 350]],
	[[243, 350], [245, 342], [251, 336], [259, 334], [267, 338], [271, 346], [269, 354], [263, 360], [255, 362], [247, 358], [243, 350]],
	[[140, 430], [128, 455], [126, 480], [140, 505], [170, 518], [220, 516], [255, 495], [268, 460], [255, 420], [228, 392], [210, 400]],
	[[232, 350]],
	[[140, 430], [160, 405], [180, 382], [198, 362], [210, 350], [232, 350], [255, 350]]]
func test_de_vegen_van_die_speler() -> void:
	await hoofd()
	var v := _vlak(Vector2(324, 238))                          # zo groot, en op (33, 312), lag het tekenvlak op zijn foto's
	v.stijl = "nacht"
	v.kent.append("qaaf")
	v.vraag("qaaf", "los", "gleuf")
	var n := 0
	for h: Array in Q31:
		n += 1
		_haal(v, PackedVector2Array(h.map(func(p: Array) -> Vector2: return Vector2(p[0], p[1]) - Vector2(33, 312))))
		_na(v, 7.0)
		if v._romp: break
	waar(v._romp and n <= 8, "na %d halen is zijn Qaaf vol: %s, %d van %d" % [n, v.beurt(), v._raak.count(1), v._raak.size()])
	v.free()
	ruim_op()

## De gaten van de lichtjes zijn dof tot de romp er staat.
func test_de_gaten_zijn_eerst_dof() -> void:
	await hoofd()
	var v := _qaaf()
	var ziet := func() -> float: return v._letter.material.get_shader_parameter("gaten")
	gelijk(ziet.call(), TekenVlak.GAT_DOF, "eerst zijn letter")
	_haal(v, v._punt.slice(v.beurt().x))
	gelijk([v._romp, ziet.call()], [true, 1.0], "en dan zijn lichtjes")
	v.free()
	ruim_op()

## In het woord gloeide er met de pijlen nog een stuk, en de speler tikte erop. De eerste keer doet het vuurvliegje het voor; nog een tik, en het staat er.
func test_nog_een_tik_op_wat_gloeit() -> void:
	await hoofd()
	for hulp: String in ["pijlen", "hoofd"]: for t: String in ["taa", "noen", "baa"]:
		var v := _vlak()
		v.vraag(t, "los", hulp)
		_haal(v, v._punt.slice(0, int(v._punt.size() * 0.76)))
		_na(v, 2.5)
		if v._mist.size() != 1:
			fout("%s, %s: er gloeit geen stuk" % [t, hulp])
			continue
		var m: PackedVector2Array = v._mist[0]
		for i in 2:
			gelijk(v._romp, false, "%s, %s: nog niet na %d" % [t, hulp, i])
			_haal(v, PackedVector2Array([m[m.size() / 2], m[m.size() / 2] + Vector2(1, 0)]))
			_na(v, 0.7)
		gelijk([v._romp, v._lichtjes.size()], [true, 0], "%s, %s: en dan zijn lichtjes" % [t, hulp])
		v.free()
	ruim_op()

## Drie spelers begonnen precies bij de pijl, en gingen de andere kant op. «Begin bij de groene pijl» helpt dan niet: Stip zegt dat ze naar het vuurvliegje moeten kijken. In hoofdstukje 1 is die zin er nog niet.
func test_wel_bij_de_pijl_begonnen() -> void:
	for q: Array in [[9, true, "kijk_naar_het_lichtje"], [9, false, "begin_groene_pijl"], [1, true, "begin_groene_pijl"]]:
		var r := await _toneel()
		r.nummer = q[0]
		var keer := [0]
		await _kind(r, r.schrijf.bind("saad", "los", "gleuf", ["schrijf_in_de_lucht"]), func(_r: Regie, v: TekenVlak) -> bool:
			if v._fase != "schrijft" or v._pen or r._spreekt != "": return true
			keer[0] += 1
			if keer[0] > 1: return false
			var p := v._punt[0] if q[1] else v._punt[v._punt.size() - 1]
			_haal(v, _recht(p, p - v._langs[0] * 60.0))
			return true)
		waar(q[2] in _gezegd and not ("begin_groene_pijl" if q[2] != "begin_groene_pijl" else "kijk_naar_het_lichtje") in _gezegd, "%s: %s" % [q, _gezegd])
		gelijk(r._laatste, "schrijf_in_de_lucht", "en haar vraag blijft wat hij was")
		await _weg()

## Schreef het kind een letter met pijlen helemaal, en komt de gleuf voor er iemand naar keek (het tikte meteen op Stip), dan is de gleuf al vol. Hij is dan gewoon af: anders gebeurt er nooit meer iets.
func test_de_gleuf_komt_over_een_hele_letter() -> void:
	await hoofd()
	for teken: String in ["dhaal", "baa", "saad"]:
		var v := _vlak()
		v.vraag(teken, "los", "pijlen")
		_haal(v, v._punt)
		waar(not v._romp and v.beurt().x < 0, teken + ": alles staat er, en er keek nog niemand naar")
		v._help()
		gelijk(v.hulp, "gleuf", teken + ": en daar is de gleuf")
		_na(v, 1.0)
		waar(v._romp or v._fase != "schrijft", teken + ": hij is af")
		v.free()
	ruim_op()
