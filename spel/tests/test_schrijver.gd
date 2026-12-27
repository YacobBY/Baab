# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De streken, het oordeel (kern/schrijver.gd) en het tekenvlak (ui/tekenvlak.gd). De metingen hebben vaste lotingen: ze worden rood als iemand het oordeel
## strenger of slordiger maakt. De getallen staan bij elke meting.

const LETTERS := ["alif_los", "alif_eind", "baa_los", "baa_begin", "noen_los", "noen_begin", "raa_los", "streepje_boven", "taa_los", "thaa_los", "zaaj_los", "taa_begin", "thaa_begin", "jaa_begin",
	"baa_midden", "noen_midden", "taa_midden", "thaa_midden", "jaa_midden", "raa_eind", "waaw_los", "waaw_eind", "daal_los", "daal_eind", "dhaal_los", "jaa_los", "jaa_eind", "krul_boven", "istreepje_onder"]
## De letters van verhaal 3 en 4 kent het kind hier nog niet: die staan in test_schrijver_3.gd en test_schrijver_4.gd.
const LATER := ["kaaf", "laam", "laamalif", "miem", "sien", "haa"]
## Vormen die in dit spel (nog) geen letter zijn, uit de hand getekend: ajn, sien, saad, miem, haa; een zeven, een kruis en een plus.
const VREEMD := ["75,90 35,95 25,65 60,50 | 15,20 10,-30 50,-55 90,-45", "150,55 140,10 125,50 | 112,10 98,50 | 95,-10 50,-35 8,-10 8,30", "90,20 130,60 165,40 150,5 90,5 | 85,25 | 80,-30 45,-38 8,-10 8,30",
	"60,40 40,62 18,42 40,22 60,40 | 40,22 18,15 12,-60", "50,80 90,40 50,5 12,35 50,80", "10,120 80,120 | 30,0", "0,100 | 100,0 / 0,0 | 100,100", "50,100 | 50,0 / 0,50 | 100,50"]

func _deel(goed: int, van: int) -> float: return 100.0 * goed / maxi(van, 1)
static func _oordeel(teken: String, lijnen: Array) -> Dictionary: return Schrijver.oordeel(teken, lijnen, Transform2D(), [], LATER)
func _broer(a: String, b: String) -> bool: return Schrijver.familie(a) == Schrijver.familie(b) and a != b

# ------------------------------------------------------------------ de streken

func test_wat_verhaal_1_en_2_nodig_hebben() -> void:
	gelijk(Schrijver.tekens().filter(func(t: String) -> bool: return t in LETTERS).size(), LETTERS.size(), "aantal")
	for t: String in LETTERS: waar(Schrijver.bron().has(t), "geen streken voor " + t)
	for q: Array in [["alif_los", 0, ""], ["raa_los", 0, ""], ["baa_los", 1, "onder"], ["noen_los", 1, "boven"], ["taa_los", 2, "boven"], ["thaa_los", 3, "boven"], ["zaaj_los", 1, "boven"], ["baa_begin", 1, "onder"], ["noen_begin", 1, "boven"], ["jaa_begin", 2, "onder"],
			["baa_midden", 1, "onder"], ["noen_midden", 1, "boven"], ["taa_midden", 2, "boven"], ["jaa_midden", 2, "onder"], ["raa_eind", 0, ""], ["waaw_los", 0, ""], ["waaw_eind", 0, ""], ["daal_los", 0, ""], ["daal_eind", 0, ""], ["dhaal_los", 1, "boven"], ["jaa_los", 2, "onder"], ["jaa_eind", 2, "onder"]]:
		var p := Schrijver.puntjes(q[0])
		gelijk(p.size(), q[1], "puntjes van " + q[0])
		for x in p: gelijk("boven" if Schrijver.is_boven(x, Schrijver.romp(q[0])) else "onder", q[2], "plek van " + q[0])

## Zoals op school: van rechts naar links, de losse Alif omlaag en de vaste omhoog, en puntjes van rechts naar links.
func test_schrijfrichting() -> void:
	for t: String in LETTERS:
		var l := Schrijver.romp(t)[0]
		if t != "alif_los": waar(l[0].x > l[-1].x + 10.0, t + " gaat van rechts naar links")
	waar(Schrijver.romp("alif_los")[0][0].y < Schrijver.romp("alif_los")[0][-1].y - 100.0, "Alif los: van boven naar beneden")
	waar(Schrijver.romp("alif_eind")[0][0].y > Schrijver.romp("alif_eind")[0][-1].y + 100.0, "Alif achteraan: van onder naar boven")
	for t: String in ["taa_los", "thaa_los", "jaa_begin"]: waar(Schrijver.puntjes(t)[0].x > Schrijver.puntjes(t)[1].x, "eerst het rechter puntje van " + t)

## De streken lopen midden door de letter die het kind leest, en elk puntje ligt in zijn eigen puntje.
func test_de_streken_liggen_over_het_lettertype() -> void:
	var ts := TextServerManager.get_primary_interface()
	var rid: RID = Hoofd.ARABISCH.get_rids()[0]
	var alif := 0.0
	for t: String in ["alif_los", "baa_los", "noen_los", "raa_los"]:
		var c: Dictionary = ts.font_get_glyph_contours(rid, 1024, ts.font_get_glyph_index(rid, 1024, str({"alif": "ا", "baa": "ب", "noen": "ن", "raa": "ر"}[Schrijver.letter(t)]).unicode_at(0), 0))
		var vlakken := []
		var van := 0
		for tot: int in c["contours"]:
			vlakken.append(PackedVector2Array(Array(c["points"]).slice(van, tot + 1).map(func(p: Vector3) -> Vector2: return Vector2(p.x, p.y))))
			van = tot + 1
		if alif == 0.0: alif = absf(Schrijver.kader(vlakken).position.y)
		var maat := alif / 150.0
		var ernaast := 0
		var punten := Schrijver.romp(t)[0]
		punten.append_array(Schrijver.puntjes(t))
		for p in punten: if not vlakken.any(func(v: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(p * maat, v)): ernaast += 1
		waar(ernaast <= 1, "%s: %d van %d punten buiten de letter" % [t, ernaast, punten.size()])

# ------------------------------------------------------------------ het oordeel, gemeten met de nagemaakte kinderhand

## Gemeten, over drie lotingen van 1176: 98,6 tot 99,3 %.
func test_een_kinderhand_wordt_goedgekeurd() -> void:
	var h := KinderHand.new(11)
	var goed := 0
	var van := 0
	var mis := ""
	for t: String in LETTERS: for soort: String in ["", ""] + KinderHand.SOORTEN: for i in 3:
		van += 1
		var u := _oordeel(t, h.teken(t, soort))
		if u["soort"] == "goed": goed += 1
		else: mis += " %s(%s: %s %s)" % [t, soort, u["soort"], u["letter"]]
	print("      een kinderhand: %.1f %% van %d goedgekeurd" % [_deel(goed, van), van])
	waar(_deel(goed, van) >= 97.0, "goede goedgekeurd: %.1f %%, niet:%s" % [_deel(goed, van), mis])

## Anderhalf keer zo slordig, en van alles door elkaar: dan lukt het ook meestal de eerste keer. Gemeten: 87 tot 90 %.
func test_een_slordige_hand_ook() -> void:
	var h := KinderHand.new(12)
	h.slof = 1.5
	var goed := 0
	for t: String in LETTERS: for i in 12: goed += int(_oordeel(t, h.teken(t))["soort"] == "goed")
	waar(_deel(goed, LETTERS.size() * 12) >= 83.0, "slordige goedgekeurd: %.1f %%" % _deel(goed, LETTERS.size() * 12))

## Zelfde romp, andere puntjes: dat is een andere letter, en het oordeel weet welke. Gemeten, over drie lotingen van 392: 0 % goedgekeurd, 97 tot 99 % herkend.
func test_een_broertje_is_een_ander() -> void:
	var h := KinderHand.new(13)
	var goed := 0
	var herkend := 0
	var van := 0
	for t: String in LETTERS: for b: String in LETTERS: if _broer(t, b): for i in 9:
		var u := _oordeel(t, h.teken(b))
		van += 1
		goed += int(u["soort"] == "goed")
		herkend += int(u["soort"] == "ander" and u["letter"] == Schrijver.letter(b))
	print("      een broertje: %.1f %% van %d goedgekeurd, %.1f %% herkend" % [_deel(goed, van), van, _deel(herkend, van)])
	waar(_deel(goed, van) <= 1.0, "broertjes goedgekeurd: %.1f %%" % _deel(goed, van))
	waar(_deel(herkend, van) >= 94.0, "broertjes herkend: %.1f %%" % _deel(herkend, van))

## Een andere romp, of een vorm die hier geen letter is, ook als de puntjes kloppen. Bij de letters van hoofdstukje 1 nooit; bij de rest gemeten 3 van 456: een
## haak die op Alif achteraan lijkt, een Taa waarvan de twee puntjes in elkaar liepen toen er een Noen gevraagd was, en een Waaw als tandje.
func test_een_heel_andere_letter_nooit() -> void:
	var h := KinderHand.new(14)
	var fout_ := ""
	var van := 0
	for t: String in LETTERS:
		for b: String in LETTERS:
			if Schrijver.letter(t) == Schrijver.letter(b) or _broer(t, b) or Schrijver.vorm(t) != Schrijver.vorm(b): continue
			for i in 6:
				van += 1
				if _oordeel(t, h.teken(b))["soort"] == "goed": fout_ += " %s als %s" % [b, t]
		for v: String in VREEMD: for i in 2:
			van += 1
			if _oordeel(t, h.hand(Schrijver.lees(v), Schrijver.puntjes(t)))["soort"] == "goed": fout_ += " %s als %s" % [v.left(12), t]
	print("      een heel andere letter: %d van %d goedgekeurd:%s" % [fout_.count(" als "), van, fout_])
	for teken_: String in ["baa_los", "alif_los"]: waar(not fout_.contains("als " + teken_), "een heel andere letter als %s goedgekeurd:%s" % [teken_, fout_])
	waar(fout_.count(" als ") * 100 <= van, "een heel andere letter: hoogstens een op de honderd, het zijn er %d van %d:%s" % [fout_.count(" als "), van, fout_])

## Gekrabbel en een halve letter. Gemeten: 0 van 882, en 4 van 252.
func test_gekrabbel_en_een_halve_letter() -> void:
	var h := KinderHand.new(15)
	for i in 60: waar(_oordeel(LETTERS[i % LETTERS.size()], h.krabbel())["soort"] != "goed", "gekrabbel %d" % i)
	var stuk := 0
	var heel := 0
	for t: String in ["baa_los", "noen_los", "taa_los"]: for i in 20:
		var u := _oordeel(t, h.half(t))
		heel += int(u["soort"] == "goed")
		stuk += int(u["soort"] == "stuk")
	waar(heel <= 2 and stuk >= 45, "van 60 halve letters zijn er %d goedgekeurd, en van %d weet hij wat er mist" % [heel, stuk])
	var l := Schrijver.romp("baa_los")[0]
	var u := _oordeel("baa_los", [l.slice(0, l.size() * 2 / 3)])
	gelijk(u["soort"], "stuk", "twee derde van Baa")
	if u["soort"] == "stuk": waar(Schrijver.kader(u["mist"]).get_center().distance_to(Schrijver.kader([l.slice(l.size() * 2 / 3)]).get_center()) < 15.0, "het goede stuk gloeit")
	gelijk(_oordeel("baa_los", [])["soort"], "leeg", "niets")
	gelijk(_oordeel("baa_los", [PackedVector2Array([Vector2(3, 3)])])["soort"], "leeg", "een tik")

# ------------------------------------------------------------------ de puntjes

## De tabel uit VERHAAL.md, "Zo gaat een andere letter".
func test_de_tabel() -> void:
	for rij: Array in [["baa_begin", "baa", "noen", "taa", "jaa", "thaa", "wacht"], ["baa_los", "baa", "zoekt", "taa", "zoekt", "thaa", "wacht"], ["noen_los", "zoekt", "noen", "zoekt", "zoekt", "zoekt", "wacht"], ["raa_los", "zoekt", "zaaj", "zoekt", "zoekt", "zoekt", "raa"]]:
		var k := Schrijver.kader(Schrijver.romp(rij[0]))
		var m := k.get_center().x
		for i in 6:
			var y: float = k.end.y + 34.0 if i in [0, 3] else k.position.y - 24.0
			var p: Array = [[Vector2(m, y)], [Vector2(m, y)], [Vector2(m + 14, y), Vector2(m - 14, y)], [Vector2(m + 14, y), Vector2(m - 14, y)], [Vector2(m + 14, y), Vector2(m - 14, y), Vector2(m, y - 24)], []][i]
			var u := _oordeel(rij[0], Schrijver.romp(rij[0]) + p.map(func(q: Vector2) -> PackedVector2Array: return PackedVector2Array([q])))
			var kreeg: String = u["letter"] if u["soort"] in ["goed", "ander"] else u["soort"]
			gelijk(kreeg, rij[i + 1], "%s met %s" % [rij[0], ["een onder", "een boven", "twee boven", "twee onder", "drie boven", "geen"][i]])
			gelijk(u["soort"] == "goed", rij[i + 1] == Schrijver.letter(rij[0]), "alleen de gevraagde letter is goed")

## Ruim in waar het staat, streng in hoeveel het er zijn.
func test_puntjes_tellen() -> void:
	var streep := func(lang: float) -> PackedVector2Array: return PackedVector2Array([Vector2(100 + lang * 0.5, -84), Vector2(100, -84), Vector2(100 - lang * 0.5, -84)])
	for q: Array in [["een streepje van drie keer zo lang als dik zijn er twee", [streep.call(24.0)], 2], ["korter is het een uitgesmeerd puntje", [streep.call(16.0)], 1], ["twee tikjes op dezelfde plek zijn er een", [PackedVector2Array([Vector2(100, 38)]), PackedVector2Array([Vector2(103, 40)])], 1],
			["een rondje is er een", [Schrijver.lees("105,-35 100,-28 95,-35 100,-42 105,-35")[0]], 1], ["een hand onderaan het glas telt niet", [PackedVector2Array([Vector2(60, 130)])], 0]]:
		gelijk(Schrijver.splits("baa_los", Schrijver.romp("baa_los") + q[1])["puntjes"].size(), q[2], q[0])
	var pijl := PackedVector2Array([Schrijver.romp("baa_los")[0][0] + Vector2(9, -14)])
	gelijk(Schrijver.splits("baa_los", [pijl] + Schrijver.romp("baa_los"))["puntjes"].size(), 0, "eerst even op de pijl tikken is geen puntje")
	for x: float in [30.0, 100.0, 170.0]: gelijk(_oordeel("baa_los", Schrijver.romp("baa_los") + [PackedVector2Array([Vector2(x, 34)])])["soort"], "goed", "overal eronder is goed: %d" % x)

# ------------------------------------------------------------------ het vlak

var _zei := []

func _vlak(letter: String, vorm: String, hulp: String, maat := Vector2(344, 352)) -> TekenVlak:
	var v := TekenVlak.new()
	v.size = maat
	v.kent = PackedStringArray(["alif"])
	_vp.add_child(v)
	_zei.clear()
	v.romp_af.connect(func() -> void: _zei.append("romp"))
	v.lichtje_geland.connect(func(nr: int) -> void: _zei.append("lichtje %d" % nr))
	v.andere.connect(func(soort: String, wie: String) -> void: _zei.append((soort + " " + wie).strip_edges()))
	v.klaar.connect(func(u: Dictionary) -> void: _zei.append("klaar %s %s %d" % [u["letter"], u["hulp"], u["keer"]]))
	v.vraag(letter, vorm, hulp)
	return v

## Een vinger langs deze lijnen, in letterhonderdsten.
func _schrijf(v: TekenVlak, lijnen: Array) -> void:
	for l: PackedVector2Array in lijnen:
		var neer := InputEventScreenTouch.new()
		neer.index = 2
		neer.pressed = true
		neer.position = v._op_vlak() * l[0]
		v._gui_input(neer)
		for p in l: v._sleep(v._op_vlak() * p)
		v._op()
func _tik(v: TekenVlak, p: Vector2) -> void: _schrijf(v, [PackedVector2Array([p])])
func _wacht(v: TekenVlak, s: float) -> void: for i in int(s * 20.0): v._process(0.05)

func test_gleuf() -> void:
	await hoofd()
	var v := _vlak("alif", "los", "gleuf")
	_schrijf(v, Schrijver.romp("alif_los"))
	_wacht(v, 0.1)
	gelijk(_zei, ["klaar alif gleuf 1"], "Alif heeft geen lichtje")
	v.free()
	v = _vlak("baa", "los", "gleuf")
	_schrijf(v, Schrijver.romp("baa_los"))
	_wacht(v, 20.0)
	gelijk(_zei, ["romp"], "eerst de romp, en dan wacht hij op het lichtje")
	_tik(v, Vector2(40, 44))
	_wacht(v, 0.1)
	gelijk(_zei, ["romp", "lichtje 0", "klaar baa gleuf 1"], "ergens eronder is goed")
	v.free()
	v = _vlak("thaa", "los", "gleuf")
	_schrijf(v, Schrijver.romp("thaa_los"))
	for p in Schrijver.puntjes("thaa_los"): _tik(v, p)
	_wacht(v, 0.1)
	gelijk(_zei, ["romp", "lichtje 0", "lichtje 1", "lichtje 2", "klaar thaa gleuf 1"], "drie lichtjes")
	v.free()
	ruim_op()

## Alleen tikken vult niets, en van de andere kant of halverwege beginnen ook niet: dan doet het vuurvliegje het meteen voor. Van de pijl af loopt het licht mee,
## ook als de vinger zo snel gaat dat er maar een paar punten binnenkomen.
func test_gleuf_van_de_pijl_af() -> void:
	await hoofd()
	for letter: String in ["alif", "baa"]:
		var v := _vlak(letter, "los", "gleuf")
		v.niets.connect(func() -> void: _zei.append("niets"))
		var l := Schrijver.romp(letter + "_los")[0]
		var om := l.duplicate()
		om.reverse()
		for i in 30: _tik(v, l[mini(i * 4, l.size() - 1)])
		gelijk([v._raak.count(1), v.beurt().x, _zei.count("niets"), _zei.size()], [0, 0, 30, 30], letter + ": tikken is geen schrijven")
		waar(v._stil >= TekenVlak.GIDS_NA["gleuf"], "het vuurvliegje doet het voor")
		_zei.clear()
		_schrijf(v, [om.slice(0, om.size() * 3 / 5)])
		gelijk([v._raak.count(1), _zei], [0, ["niets"]], letter + ": van de andere kant")
		_zei.clear()
		_schrijf(v, [l.slice(l.size() / 2)])
		gelijk([v._raak.count(1), _zei], [0, ["niets"]], letter + ": halverwege begonnen")
		_zei.clear()
		_schrijf(v, [om.slice(-om.size() / 8)])
		gelijk([v._raak.count(1), _zei], [0, ["niets"]], letter + ": bij de pijl, maar de verkeerde kant op")
		_zei.clear()
		_schrijf(v, [Schrijver.verdeel(l, 9)])
		_wacht(v, 0.1)
		gelijk(_zei, ["klaar alif gleuf 1"] if letter == "alif" else ["romp"], letter + ": snel, van de pijl af")
		v.free()
	ruim_op()

## Eerst krabbelen en dan netjes volmaken is goed: een haal zonder licht telt niet mee. En een hand die in het vlak ligt en wat schuift houdt de vinger niet tegen.
func test_gleuf_na_gekrabbel_en_met_een_hand() -> void:
	await hoofd()
	var v := _vlak("baa", "los", "gleuf")
	var kras := PackedVector2Array()
	for i in 90: kras.append(Vector2(60, -110) + Vector2.from_angle(i * 0.5) * 28.0)
	for keer in 3: _schrijf(v, [kras])
	gelijk([v._lijnen.size(), v.stand()["keer"]], [0, 1], "gekrabbel ernaast blijft niet hangen")
	_schrijf(v, Schrijver.romp("baa_los"))
	gelijk(_zei, ["romp"], "en daarna staat de letter er gewoon")
	v.free()
	v = _vlak("baa", "los", "gleuf")
	var raak := func(nr: int, p: Vector2, neer: bool) -> void:
		var e := InputEventScreenTouch.new()
		e.index = nr
		e.position = p
		e.pressed = neer
		if neer: v._gui_input(e)
		else: v._input(e)
	raak.call(0, Vector2(250, 330), true)
	for x in 6: v._sleep(Vector2(250 + x * 6, 330))                       # de hand schuift, en er loopt geen licht mee
	var l := Schrijver.romp("baa_los")[0]
	raak.call(1, v._op_vlak() * l[0], true)
	gelijk(v._vinger, 1, "de vinger neemt het over")
	for p in l: v._sleep(v._op_vlak() * p)
	raak.call(1, v._op_vlak() * l[-1], false)
	gelijk(_zei, ["romp"], "en schrijft de letter")
	v.free()
	ruim_op()

func test_gleuf_puntje_op_een_andere_plek() -> void:
	await hoofd()
	var v := _vlak("baa", "los", "gleuf")
	var klonk: Array[String] = []
	var hoor := func(naam: String, _db: float) -> void: klonk.append(naam)
	Geluid.begint.connect(hoor)
	_schrijf(v, Schrijver.romp("baa_los"))
	_tik(v, Vector2(100, -60))
	_wacht(v, 0.5)
	Geluid.begint.disconnect(hoor)
	gelijk(_zei, ["romp", "lichtje 0", "zoekt"], "het landt, en zweeft weer op")
	gelijk([klonk.has("lichtje_op"), klonk.has("blaadjes")], [true, false], "dat klinkt als een vraag, en niet alsof er iets mis is: %s" % [klonk])
	gelijk([v.stand()["romp"], v.stand()["lichtjes"]], [true, 0], "de romp blijft staan")
	_tik(v, Vector2(100, -60))
	_wacht(v, 0.5)
	gelijk(_zei.slice(3), ["lichtje 0", "zoekt", "lichtje 0", "klaar baa gleuf 1"], "de tweede keer hupt het naar de goede plek")
	v.free()
	v = _vlak("baa", "begin", "gleuf")
	_schrijf(v, Schrijver.romp("baa_begin"))
	_tik(v, Schrijver.puntjes("noen_begin")[0])
	_wacht(v, 0.5)
	gelijk(_zei, ["romp", "lichtje 0", "later noen"], "op het tandje is een lichtje boven Noen")
	v.free()
	ruim_op()

## Een gleuf inkleuren mag; wild kliederen over alles heen niet, en dan staat er meteen weer een lege gleuf.
func test_gleuf_inkleuren_en_kliederen() -> void:
	await hoofd()
	var v := _vlak("baa", "los", "gleuf")
	var l := Schrijver.verdeel(Schrijver.romp("baa_los")[0], 60)
	var z := PackedVector2Array()
	for i in range(1, 60): z.append(l[i] + (l[i] - l[i - 1]).orthogonal().normalized() * (10.0 if i % 2 == 0 else -10.0))
	_schrijf(v, [z])
	gelijk(_zei, ["romp"], "inkleuren")
	v.vraag("alif", "los", "gleuf")
	z.clear()
	for i in 40: z.append(Vector2(-60.0 if i % 2 == 0 else 100.0, -150.0 + i * 4.0))
	for i in 30: z.append(Vector2(i * 1.5, -145.0 if i % 2 == 0 else 0.0))
	_schrijf(v, [z])
	gelijk([_zei, v.stand()["fase"], v.stand()["keer"], v.beurt().x], [["romp"], "schrijft", 2, 0], "kliederen")
	v.free()
	ruim_op()

func test_pijlen_en_uit_het_hoofd() -> void:
	await hoofd()
	for hulp: String in ["pijlen", "hoofd"]:
		var v := _vlak("alif", "los", hulp)
		_schrijf(v, Schrijver.romp("alif_los"))
		_wacht(v, 0.6)
		gelijk(_zei, ["klaar alif %s 1" % hulp], "Alif")
		v.vraag("baa", "los", hulp)
		_zei.clear()
		_schrijf(v, Schrijver.romp("baa_los"))
		_wacht(v, 0.6)
		gelijk(_zei, ["romp"], "de romp")
		_tik(v, Vector2(92, 40))
		_wacht(v, 0.1)
		gelijk(_zei, ["romp", "lichtje 0", "klaar baa %s 1" % hulp], "en het lichtje")
		v.free()
	ruim_op()

## In twee stukken, van de verkeerde kant, met een trillende hand, het puntje eerst, en heel klein in een hoek: allemaal goed.
func test_pijlen_zoals_het_kind_het_doet() -> void:
	await hoofd()
	var l := Schrijver.romp("baa_los")[0]
	var punt := PackedVector2Array([Vector2(95, 38)])
	var om := l.duplicate()
	om.reverse()
	var tril := KinderHand.new(4)
	tril.soort = "wiebel"
	for q: Array in [["in twee stukken", [l.slice(0, 40), l.slice(39), punt]], ["van de verkeerde kant", [om, punt]], ["met een trillende hand", tril.hand([l], punt)], ["het puntje eerst", [punt, l]], ["klein, in een hoek", [Transform2D(0.0, Vector2(0.5, 0.5), 0.0, Vector2(-10, -40)) * l, PackedVector2Array([Vector2(38, -20)])]]]:
		var v := _vlak("baa", "los", "pijlen")
		_schrijf(v, q[1])
		_wacht(v, 2.0)
		gelijk(_zei, ["lichtje 0", "klaar baa pijlen 1"], q[0])
		v.free()
	ruim_op()

func test_pijlen_een_andere_letter() -> void:
	await hoofd()
	var boven := func(n: int) -> Array: return Array(Schrijver.puntjes(["", "", "taa_los", "thaa_los"][n])).map(func(p: Vector2) -> PackedVector2Array: return PackedVector2Array([p]))
	for q: Array in [["twee boven", Schrijver.romp("baa_los") + boven.call(2), "later taa"], ["drie boven", Schrijver.romp("baa_los") + boven.call(3), "later thaa"], ["Alif", [PackedVector2Array([Vector2(90, -120), Vector2(92, -50), Vector2(91, 20)])], "bekend alif"]]:
		var v := _vlak("baa", "los", "pijlen")
		_schrijf(v, q[1])
		_wacht(v, 2.2)
		gelijk(_zei[-1], q[2], q[0])
		gelijk([v.stand()["lijnen"], v.stand()["lichtjes"], v.stand()["keer"], v.stand()["fase"]], [0, 0, 2, "schrijft"], "en het vlak is weer leeg")
		v.free()
	var v := _vlak("baa", "los", "pijlen")
	_schrijf(v, Schrijver.romp("baa_los") + [PackedVector2Array([Vector2(100, -60)])])
	_wacht(v, 2.0)
	gelijk([_zei, v.stand()["romp"]], [["lichtje 0", "zoekt"], true], "een boven bestaat niet: alleen het lichtje gaat weer weg")
	_tik(v, Vector2(100, -60))
	_wacht(v, 2.0)
	gelijk(_zei.slice(2), ["lichtje 0", "zoekt", "lichtje 0", "klaar baa pijlen 1"], "de tweede keer hupt het zelf")
	v.free()
	ruim_op()

## Na twee keer niets komt de hulp een trede terug, en `klaar` zegt waar het mee lukte.
func test_de_hulp_komt_terug() -> void:
	await hoofd()
	var v := _vlak("baa", "los", "hoofd")
	var h := KinderHand.new(3)
	for hulp: String in ["hoofd", "hoofd", "pijlen", "pijlen"]:
		gelijk(v.hulp, hulp, "waar het kind mee schrijft")
		_schrijf(v, h.krabbel())
		_wacht(v, 2.2)
	gelijk([v.hulp, v.stand()["lijnen"]], ["gleuf", 0], "nu staat de letter er")
	_schrijf(v, Schrijver.romp("baa_los") + [PackedVector2Array([Schrijver.puntjes("baa_los")[0]])])
	_wacht(v, 0.1)
	gelijk(_zei, ["romp", "lichtje 0", "klaar baa gleuf 5"], "en dan lukt het")
	v.free()
	v = _vlak("baa", "los", "hoofd")
	_wacht(v, 6.5)
	waar(v._schim > 0.0 and v.hulp == "hoofd", "na zes tellen licht de letter op")
	_wacht(v, 3.0)
	waar(v._schim == 0.0 and v.hulp == "hoofd", "en gaat hij weer uit")
	_wacht(v, 3.0)
	gelijk(v.hulp, "pijlen", "na twaalf tellen komen de pijlen")
	v.free()
	ruim_op()

## Een halve letter: het stuk dat mist gloeit, en dat mag er gewoon bij. Of het kind begint ernaast opnieuw.
func test_het_stuk_dat_mist() -> void:
	await hoofd()
	var l := Schrijver.romp("baa_los")[0]
	for tweede: Array in [[l.slice(50)], [Transform2D(0.0, Vector2(0.55, 0.55), 0.0, Vector2(60, -70)) * l]]:
		var v := _vlak("baa", "los", "pijlen")
		_schrijf(v, [l.slice(0, 52)])
		_wacht(v, 1.0)
		gelijk(v._vanaf, 0, "wie nog bezig is ziet niets")
		_wacht(v, 1.0)
		gelijk([v._vanaf, v.stand()["keer"], _zei], [1, 1, []], "er gloeit een stuk, en niemand zegt iets")
		_schrijf(v, tweede)
		_wacht(v, 0.6)
		gelijk(_zei, ["romp"], "en nu staat de romp er")
		v.free()
	ruim_op()

## De tablet draait midden in een letter: wat er stond staat er nog, en het kind maakt hem gewoon af.
func test_draaien_tijdens_het_schrijven() -> void:
	await hoofd()
	var l := Schrijver.romp("baa_los")[0]
	for hulp: String in ["gleuf", "pijlen"]:
		var v := _vlak("baa", "los", hulp)
		_schrijf(v, [l.slice(0, l.size() / 2)])
		var half := v._raak.count(1)
		v.size = Vector2(520, 400)
		waar(half > 10 and v._raak.count(1) == half and v.stand()["lijnen"] == 1, hulp + ": de halve letter staat er nog")
		waar(Schrijver.kader(v._lijnen).get_center().distance_to(v._op_vlak() * Schrijver.kader([l.slice(0, l.size() / 2)]).get_center()) < 3.0, hulp + ": op zijn plek")
		_schrijf(v, [l.slice(l.size() / 2 - 2)])
		_wacht(v, 0.6)
		gelijk(_zei, ["romp"], hulp + ": en hij is af te maken")
		v.size = Vector2(344, 352)
		waar(v.stand()["romp"], hulp + ": de romp blijft staan, nu met het lichtje te gaan")
		_tik(v, Vector2(92, 40))
		_wacht(v, 0.2)
		gelijk(_zei.slice(-1), ["klaar baa %s 1" % hulp], hulp + ": klaar")
		v.free()
	ruim_op()

## Het licht dat al in de gleuf stond is er na het draaien nog. In de rust-stand loopt alles meteen vol, dus dit gaat op de klok.
func test_draaien_en_het_licht_blijft() -> void:
	await hoofd()
	var v := _vlak("baa", "los", "gleuf")
	Hoofd.rust = false
	var l := Schrijver.romp("baa_los")[0]
	_schrijf(v, [l.slice(0, l.size() / 2)])
	_wacht(v, 1.0)
	v.size = Vector2(520, 400)
	_wacht(v, 1.0)
	var staat := range(v._raak.size()).filter(func(i: int) -> bool: return v._raak[i] == 1)
	waar(staat.size() > 10 and staat.all(func(i: int) -> bool: return v._peil[i] == 1.0), "waar de vinger was staat het licht nog hoog")
	v.free()
	ruim_op()

## Een hand die al op het glas lag telt niet: de vinger die erna komt schrijft.
## Er gloeit een stuk, en er gebeurt niets meer: dan waait de lijn weg en mag het kind opnieuw. Doet het dat nog eens, dan komt de gleuf.
func test_een_halve_letter_wacht_niet_eeuwig() -> void:
	await hoofd()
	var v := _vlak("baa", "los", "pijlen")
	var l := Schrijver.romp("baa_los")[0]
	_schrijf(v, [l.slice(0, l.size() * 2 / 3)])
	_wacht(v, 4.0)
	gelijk([v._wenk.visible, v.stand()["lijnen"], v.stand()["keer"]], [true, 1, 1], "het stuk dat mist gloeit")
	_wacht(v, TekenVlak.WENK_NA)
	gelijk([v._wenk.visible, v.stand()["lijnen"], v.stand()["keer"], v.stand()["hulp"]], [false, 0, 2, "pijlen"], "en na een tijdje begint het weer leeg")
	_schrijf(v, [l.slice(0, l.size() * 2 / 3)])
	_wacht(v, TekenVlak.WENK_NA + 4.0)
	gelijk([v.stand()["lijnen"], v.stand()["hulp"]], [0, "gleuf"], "de tweede keer komt er meer hulp")
	v.free()
	ruim_op()

## Een kind dat bij het stuk dat gloeit steeds hetzelfde doet zit niet vast: na een paar keer waait het weg, en daarna komt er meer hulp.
func test_een_stuk_dat_blijft_missen() -> void:
	await hoofd()
	for t: String in ["baa_los", "waaw_eind"]:
		var v := _vlak(Schrijver.letter(t), Schrijver.vorm(t), "pijlen")
		var l := Schrijver.romp(t)[0]
		var n := 0
		while v.stand()["hulp"] != "gleuf" and n < 20:
			n += 1
			_schrijf(v, [l.slice(0, l.size() * 2 / 3)])
			_wacht(v, 2.5)
		waar(n < 12, "%s: na %d keer is er meer hulp: %s" % [t, n, v.stand()])
		v.free()
	ruim_op()

## Het begint met een streep dwars door het begin, zoals speel.mjs --mis: daarna schrijft het de letter gewoon.
func test_eerst_een_streep_dwars() -> void:
	await hoofd()
	for t: String in LETTERS: for hulp: String in ["pijlen", "hoofd"]:
		var v := _vlak(Schrijver.letter(t), Schrijver.vorm(t), hulp)
		var n := 0
		var s := 0.0
		while v.stand()["fase"] != "af" and n < 80:
			n += 1
			if v.zet().is_empty():
				_wacht(v, 0.3)
				s += 0.3
				continue
			var h := _haal(v)
			if n == 1:
				var dwars := (h[1] - h[0]).normalized().orthogonal() * 24.0
				_schrijf(v, [PackedVector2Array([h[0] - dwars, h[0] + dwars])])
				_wacht(v, 2.5)
				s += 2.5
				continue
			_schrijf(v, [h])
			_wacht(v, 0.15)
			s += 0.15
		waar(v.stand()["fase"] == "af" and s < 25.0, "%s, %s: klaar na %.0f tellen: %s" % [t, hulp, s, v.stand()])
		v.free()
	ruim_op()

## "Stip!" hoort bij een lichtje dat goed ligt, en niet bij een dat zo weer opzweeft.
func test_klopt_wat_er_ligt() -> void:
	await hoofd()
	for rij: Array in [["baa", [Vector2(100, 34)], true], ["baa", [Vector2(100, -60)], false], ["taa", [Vector2(100, -60)], true], ["taa", [Vector2(100, 34)], false], ["baa", [Vector2(100, 34), Vector2(60, 34)], false]]:
		var v := _vlak(rij[0], "los", "pijlen")
		_schrijf(v, Schrijver.romp(rij[0] + "_los"))
		_wacht(v, 0.5)
		for p: Vector2 in rij[1]: v._roep(v._op_vlak() * p)
		gelijk(v.klopt(), rij[2], "%s met %s" % [rij[0], rij[1]])
		v.free()
	ruim_op()

func test_een_hand_op_het_glas() -> void:
	await hoofd()
	var v := _vlak("alif", "los", "pijlen")
	var raak := func(i: int, p: Vector2, neer: bool) -> void:
		var e := InputEventScreenTouch.new()
		e.index = i
		e.position = p
		e.pressed = neer
		if neer: v._gui_input(e)
		else: v._input(e)
	raak.call(0, Vector2(20, 340), true)
	var l: PackedVector2Array = v._op_vlak() * Schrijver.romp("alif_los")[0]
	raak.call(1, l[0], true)
	for p in l:
		var e := InputEventScreenDrag.new()
		e.index = 1
		e.position = p
		v._input(e)
	raak.call(0, Vector2(20, 340), false)
	gelijk(v.stand()["lijnen"], 1, "alleen de vinger schrijft")
	raak.call(1, l[-1], false)
	_wacht(v, 0.6)
	gelijk(_zei, ["klaar alif pijlen 1"], "en Alif is af")
	v.free()
	ruim_op()

## Zo speelt de proefspeler mee: met zet() en vlakken(), ook voor de puntjes.
func test_zet_schrijft_elke_letter() -> void:
	await hoofd()
	for t: String in LETTERS: for hulp: String in ["gleuf", "pijlen", "hoofd", "gleuf dwars"]:
		var v := _vlak(Schrijver.letter(t), Schrijver.vorm(t), hulp.get_slice(" ", 0))
		if hulp == "gleuf dwars":                                          # eerst een streep dwars door het begin
			hulp = "gleuf"
			var r := Schrijver.romp(t)[0]
			var dwars := (r[2] - r[0]).normalized().orthogonal() * 24.0
			_schrijf(v, [PackedVector2Array([r[1] - dwars, r[1] + dwars])])
		var n := 0
		while v.stand()["fase"] != "af" and n < 40:
			n += 1
			if v.zet().is_empty():
				_wacht(v, 0.3)
				continue
			gelijk(v.zet(), {"sleep": ["pen_van", "pen_naar"]}, "een haal")
			_schrijf(v, [_haal(v)])
		gelijk(_zei.slice(-1), ["klaar %s %s 1" % [Schrijver.letter(t), hulp]], "%s, %s, in %d halen: %s" % [t, hulp, n, v.stand()])
		v.free()
	ruim_op()

## De haal die de proefspeler nu trekt, zoals speel.mjs dat doet: van pen_van langs pen_1, pen_2 ... naar pen_naar.
func _haal(v: TekenVlak) -> PackedVector2Array:
	var w := v.vlakken()
	var uit := PackedVector2Array([w["pen_van"].get_center()])
	for n in range(1, w.size() - 1): uit.append(w["pen_%d" % n].get_center())
	uit.append(w["pen_naar"].get_center())
	return v._op_vlak().affine_inverse() * uit

## Ook op een klein tekenvlak (in de lucht, onder de zeilen). Houdt een haal daar te vroeg op, dan gloeit het stuk dat mist, en dat trekt de proefspeler na: hij begint niet opnieuw.
func test_zet_op_een_klein_vlak() -> void:
	await hoofd()
	for t: String in ["alif_los", "baa_los", "noen_los", "raa_los", "taa_los", "waaw_los", "daal_los", "jaa_los"]: for maat: Vector2 in [Vector2(300, 200), Vector2(300, 220), Vector2(320, 260), Vector2(380, 330)]:
		var v := _vlak(Schrijver.letter(t), "los", "pijlen", maat)
		var n := 0
		var s := 0.0
		while v.stand()["fase"] != "af" and n < 60:
			n += 1
			if v.zet().is_empty():
				_wacht(v, 0.3)
				s += 0.3
				continue
			_schrijf(v, [_haal(v)])
			_wacht(v, 0.15)
			s += 0.15
		gelijk(_zei.slice(-1), ["klaar %s pijlen 1" % Schrijver.letter(t)], "%s op %s: %s" % [t, maat, v.stand()])
		waar(s < 8.0, "%s op %s duurt niet lang: %.1f tellen" % [t, maat, s])
		v.free()
	ruim_op()

func test_wat_klaar_geeft_en_springen() -> void:
	await hoofd()
	var v := _vlak("baa", "los", "pijlen")
	var uit := []
	v.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	_schrijf(v, Schrijver.romp("baa_los") + [PackedVector2Array([Vector2(92, 40)])])
	_wacht(v, 2.0)
	gelijk(uit.size(), 1, "een keer klaar")
	if not uit.is_empty():
		gelijk([uit[0]["vorm"], uit[0]["lijnen"].size(), uit[0]["lijnen"][1].size()], ["los", 2, 1], "de romp en het puntje")
		waar(uit[0]["lijnen"][0][0].distance_to(Schrijver.romp("baa_los")[0][0]) < 1.0, "in letterhonderdsten")
	await v.spring(Rect2(10, 20, 60, 40))
	waar(not v._groep.visible, "hij is weg")
	v.vraag("alif")
	waar(v._groep.visible and v.stand()["fase"] == "schrijft", "en er kan een nieuwe")
	v.free()
	ruim_op()

## Zonder rust: het lichtje begint waar het vandaan komt, en is er binnen een seconde. Een tweede puntje kan nog, tot een tel na het laatste lichtje.
func test_het_lichtje_vliegt() -> void:
	await hoofd()
	Hoofd.rust = false
	var v := _vlak("baa", "los", "pijlen")
	v.vandaan = Vector2(30, -90)
	_schrijf(v, Schrijver.romp("baa_los"))
	_wacht(v, 0.6)
	_tik(v, Vector2(100, 38))
	var l := v._lichtjes[0]
	v.lichtje_geland.connect(func(_nr: int) -> void: waar(v._inkt.visible, "de lijn blijft staan als het lichtje landt, ook dat ene beeld"))
	waar(l.position.distance_to(Vector2(30, -90)) < 1.0, "het begint bij de toren")
	var s := 0.0
	while not l.ligt() and s < 3.0:
		s += 0.05
		l._process(0.05)
		v._process(0.05)
	waar(s < 1.0 and _zei == ["romp", "lichtje 0"], "geland in %.2f s: %s" % [s, _zei])
	waar(l.position.distance_to(v._op_vlak() * Vector2(100, 38)) < 1.0, "op het puntje")
	_wacht(v, 1.0)
	gelijk([v.stand()["fase"], _zei.size()], ["schrijft", 2], "er kan nog een lichtje bij")
	_wacht(v, 0.4)
	gelijk(v.stand()["fase"], "goud", "en dan telt hij, en wordt hij goud")
	_wacht(v, 2.2)
	gelijk(_zei[-1], "klaar baa pijlen 1", "klaar")
	v.vraag("alif", "los", "gleuf")
	_schrijf(v, Schrijver.romp("alif_los"))
	_wacht(v, 0.2)
	gelijk(v.stand()["fase"], "goud", "Alif wordt goud")
	_zei.clear()
	v.vraag("alif", "los", "gleuf")
	await beelden(10)
	_wacht(v, 1.0)
	gelijk([v._letter.material.get_shader_parameter("goud"), v.stand()["fase"], _zei], [-20.0, "schrijft", []], "een nieuwe vraag mag ook midden in het goud: dan houdt de vorige op")
	v.doe_voor()
	waar(v._vliegje().distance_to(v._punt[0]) < 1.0, "een tik op Stip: het vuurvliegje doet het meteen voor")
	v.vraag("alif", "los", "hoofd")
	v.doe_voor()
	_wacht(v, 0.2)
	waar(v._schim > 0.0, "of de letter licht op")
	v.free()
	ruim_op()

func test_plaat() -> void:
	for t: String in LETTERS: for hoog: float in [40.0, 90.0]:
		var met := TekenVlak.plaat(t, hoog).get_image()
		var zonder := TekenVlak.plaat(t, hoog, false).get_image()
		gelijk(met.get_size(), zonder.get_size(), "even groot")
		var stukken := [0, 0]
		for i in 2: stukken[i] = _losse_stukken([met, zonder][i])
		gelijk(stukken[1], 1, "%s zonder lichtjes is een stuk" % t)
		if Schrijver.puntjes(t).size() < 2: gelijk(stukken[0], 1 + Schrijver.puntjes(t).size(), "%s: elk lichtje ligt los" % t)

## Hoeveel losse vlekken staan er in dit plaatje?
func _losse_stukken(b: Image) -> int:
	var gezien := {}
	var n := 0
	for y in b.get_height(): for x in b.get_width():
		if gezien.has(Vector2i(x, y)) or b.get_pixel(x, y).a == 0.0: continue
		n += 1
		var rij := [Vector2i(x, y)]
		gezien[rij[0]] = true
		while not rij.is_empty():
			var p: Vector2i = rij.pop_back()
			for dx in range(-1, 2): for dy in range(-1, 2):
				var q := p + Vector2i(dx, dy)
				if not gezien.has(q) and Rect2i(Vector2i.ZERO, b.get_size()).has_point(q) and b.get_pixelv(q).a > 0.0:
					gezien[q] = true
					rij.append(q)
	return n
