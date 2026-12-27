# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het plein: de plek van hoofdstukje 2. Het is het plein dat je aan het eind van hoofdstukje 1 door de poort zag. Links het huis van Baba, met de deur, het raam en
## op de schoorsteen het nest (de letter Noen); rechts de bakker en de poort terug naar de kade; ervoor de fontein.
## De punten die het verhaal nodig heeft staan in spel/plekken/plein/plein.json: verschuif je hier iets, kijk die dan ook na (test_plein.gd).
const Huizen := preload("huizen.gd")
const Plat := preload("plat.gd")
const Textuur := preload("texturen.gd")

const EINDER := 101                     ## de rij waar de zee ophoudt
const BABA := Vector2i(4, 9)            ## de hoek van het huis van Baba, in voxels
const BAKKER := Vector2i(8, -2)         ## de hoek van de bakker; de poort staat in dezelfde muur
const TOREN := Vector2i(238, 98)       ## de toren, ver weg: zijn voetpunt in pixels
const BRON := Textuur.FONTEIN

## De avond van verhaal 6 (hoofdstukje 5): paars, met licht achter de ramen. avond.png is er alleen voor dat hoofdstukje, en wat er los bij komt staat in dingen6 (avond6.gd). Overdag verandert er geen beeldpunt.
const PAARS := [Color("#4A4B8E"), Color("#5F589E"), Color("#7A68AB"), Color("#9A7AB4"), Color("#BE8CB4"), Color("#DEA0AC"), Color("#F4B9A2"), Color("#FFD2A0")]
const HOGER_PAARS := [Color("#33366F"), Color("#393C78"), Color("#404282"), Color("#454788")]
const ZES := ["fontein6", "kurk6", "ketel6", "kier6", "streep6", "chaira6", "poot6"]

func gegevens() -> Dictionary:
	return {
		"naam": "Het plein", "gebied": "stad", "geluid": "plein", "avond": true,
		"vloer": [[10, 6], [15, 3], [77, 3], [131, 57], [68, 120], [10, 62]],
		# Niemand staat lager dan rij 256: op een tablet ligt daar de balk met Stip en de tas, en het beeld schuift omhoog tot iedereen erboven staat. Zo blijft
		# bovenin het hele ei te zien. Voor het bankje staat er een punt dat verder naar achteren en lager ligt, en op het scherm op dezelfde plaats: anders telt het als lage plek.
		"staan": {
			"speler": [62, 37, 3], "maatje": [48, 51, 0], "kade": [73, 8, 1], "deur": [26, 45, 2], "nest": [46, 38, 2], "fontein": [40, 25, 0],
			# Nabil staat voor de deur met zijn rug naar ons, zijn slurf tot net onder het puntje van Baa, en later opzij, voor de steeg. Baba komt van zijn stoep (twee
			# voxels hoog) en staat er dan vlak voor: zo blijven ook zijn oren onder de letters. Stip zit op het bankje.
			"nabil_deur": [26, 48, 2], "nabil_opzij": [24, 14, 3], "baba_deur": [10, 47, 0], "baba_binnen": [6, 45, 0, 2],
			# Stip wijst uit de steeg: daar staat ze vrij van Nabil voor de deur, en van jou, of je nu net binnenkomt of net met hem praatte
			"stip_deur": [16, 12, 3], "stip_nest": [16, 12, 2], "stip_werkplaats": [16, 12, 3], "stip_fontein": [31, 19, 0], "stip_kade": [66, 6, 1], "stip_bankje": [28, 68, 0, 2],
			# verhaal 6, in de avond: Baba zit op de rand van de fontein, zijn poten naar ons toe. Jij en Stip ervoor, naast haar bord
			"baba6": [56.0, 34.0, 0, 8], "speler6": [45.75, 53.25, 3], "maatje6": [35.25, 60.75, 0], "stip_fontein6": [35.25, 60.75, 0]},
		# hier staan nooit twee dieren tegelijk (Nabil is weg als jij voor de deur staat), of alleen Stip komt er
		"eigen_zit": ["deur", "nest", "fontein", "nabil_deur", "nabil_opzij", "baba_deur", "baba_binnen", "stip_deur", "stip_nest", "stip_fontein", "stip_kade", "stip_werkplaats", "stip_bankje", "baba6", "speler6", "maatje6", "stip_fontein6"],
		# Waar jij staat als je praat met wie daar staat. Bij Nabil opzij is dat waar je straks ook met Baba praat: hij gaat weg, de deur gaat open, en je staat al goed.
		# Zo ver uit elkaar als de wereld wil (_bezet in wereld.gd): anders schuift iedereen daarna nog een stap opzij.
		"bij": {"nabil_deur": [46, 38], "nabil_opzij": [31, 45], "baba_deur": [31, 45], "baba6": [45.75, 53.25]},
		# Het looppunt ligt een paar stappen voor de drempel: wie binnenkomt begint 48 pixels daarachter, en dat is dan precies in de opening.
		"uitgangen": [
			{"id": "kade", "naar": "kade", "vlak": [230, 162, 40, 60], "loop": [79, 14], "richting": "achter"},
			{"id": "werkplaats", "naar": "werkplaats", "vlak": [12, 166, 40, 46], "loop": [29, 57], "richting": "achter"}],
		# de wereld maakt elk tikvlak rondom twee pixels ruimer: laat er dus vier tussen
		"grapjes": [
			# het vlak begint boven het beeld: het toneel schuift op een tablet omhoog tot het midden van het hoogste vlak, en dan blijft het ei te zien
			{"id": "nest", "ding": "nest", "vlak": [34, -44, 50, 120], "geluid": "krak",
				"doet": [{"beeld": "nest#wiebel0", "ms": 170}, {"beeld": "nest#0", "ms": 80}, {"beeld": "nest#wiebel1", "ms": 170}, {"beeld": "nest#0", "ms": 80}, {"beeld": "nest#wiebel0", "ms": 130}, {"beeld": "nest#0", "ms": 120}]},
			{"id": "was", "ding": "was", "vlak": [0, 80, 35, 34], "geluid": "wapper",
				"doet": [{"beeld": "was#waai0", "ms": 130}, {"beeld": "was#waai1", "ms": 130}, {"beeld": "was#waai0", "ms": 120}, {"beeld": "was#waai1", "ms": 140}, {"beeld": "was#waai0", "ms": 120}, {"beeld": "was#waai1", "ms": 140},
					{"beeld": "was#waai0", "ms": 130}, {"beeld": "was#waai1", "ms": 170}, {"beeld": "was#2", "ms": 220}]},
			{"id": "deurbord", "ding": "deurbord", "vlak": [2, 120, 56, 40], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof"}]},
			{"id": "raambord", "ding": "raambord", "vlak": [64, 92, 42, 32], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof"}]},
			# achter het glas zwiept een staart: er kan iemand niet naar buiten. Staat het raam open, zet dit dan uit met r.geen_grapje("raam")
			{"id": "raam", "ding": "raam", "vlak": [64, 130, 42, 34], "geluid": "zwiep",
				"doet": [{"beeld": "raam#staart0", "ms": 260}, {"beeld": "raam#staart1", "ms": 240}, {"beeld": "raam#staart0", "ms": 240}, {"beeld": "raam#staart1", "ms": 260}, {"beeld": "raam#dicht", "ms": 80}]},
			{"id": "bakkerbord", "ding": "bakkerbord", "vlak": [162, 101, 47, 33], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof"}]},
			# er snurkt iemand: hij ademt in, het is even stil, en dan klapperen de latten. Net zo lang als het geluid
			{"id": "bakkerluik", "ding": "bakkerluik", "vlak": [162, 140, 47, 38], "geluid": "snurk",
				"doet": [{"beeld": "bakkerluik#adem", "ms": 960}, {"beeld": "bakkerluik#0", "ms": 220}, {"beeld": "bakkerluik#adem", "ms": 130}, {"beeld": "bakkerluik#0", "ms": 80}, {"beeld": "bakkerluik#adem", "ms": 130}, {"beeld": "bakkerluik#0", "ms": 80},
					{"beeld": "bakkerluik#adem", "ms": 130}, {"beeld": "bakkerluik#0", "ms": 200}]},
			{"id": "fontein", "ding": "fontein", "vlak": [164, 186, 58, 36], "geluid": "fontein_spuit",
				"doet": [{"beeld": "fontein#spuit0", "ms": 150}, {"beeld": "fontein#spuit", "ms": 470}, {"deeltjes": "druppel"}, {"beeld": "fontein#spuit1", "ms": 160}, {"beeld": "fontein#spuit", "ms": 390}, {"beeld": "fontein#spuit1", "ms": 210}, {"beeld": "fontein#spuit0", "ms": 170}]},
			{"id": "fonteinbord", "ding": "fonteinbord", "vlak": [190, 228, 38, 36], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof"}]},
			{"id": "bankje", "ding": "bankje", "vlak": [2, 220, 56, 50], "geluid": "klop", "doet": [{"schud": 1}]}],
		"verstop": [
			{"id": "bij_bankje", "x": 50, "z": 76, "y": 0, "achter": ""},
			{"id": "in_steeg", "x": 17, "z": 13, "y": 0, "achter": ""},
			{"id": "bij_bakker", "x": 36, "z": 10, "y": 0, "achter": ""},
			{"id": "bij_poort", "x": 80, "z": 20, "y": 0, "achter": ""}],
	}

## De lucht erboven.
func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht([Color("#5B9FDB"), Color("#68AAE1"), Color("#75B4E6"), Color("#81BDEA"), Palet.LUCHT["dag"][0]], BOVEN, {"avond": HOGER_PAARS + [PAARS[0]]})
	wolk(66, BOVEN - 30, 40, 6)
	wolk(228, BOVEN - 60, 32, 2)

func bouw() -> void:
	maat(270, 360, Vector2i(113, 157))
	lucht("dag", EINDER + 2, {"avond": PAARS})
	tint = Vector3(0.62, 0.60, 0.84)                          # alleen voor avond.png: paars, en nog niet donker
	wolk(154, 32, 34, 4)
	wolk(196, 47, 22, 7)
	verte("eigen/zee_ver", 134, 134 - EINDER)
	grond("zand", 130)
	vlak(vak(0, -6, 400, 400), "eigen/plein")
	vlak(vak(-60, -40, 40, 0), "eigen/plein")
	# --- ver weg
	# de toren en zijn lichtjes geven antwoord als je erop tikt: dat doet de wereld bij alles waarvan de plaat zo heet (LOS in wereld.gd)
	_los("toren", TOREN, {"": {"achter": 17.5}}, {"als": "lens_toren", "model": "toren_ver"})
	_los("zwerm", TOREN - Vector2i(0, Plat.LAMP), _reeks(8), {"als": "lampjes", "d": 60})
	_lus("zwerm", range(8), 220)
	zet("huisje", -12, -20, {"p": {"b": 11, "h": 10, "k": Palet.WITHOUT[0]}, "los": false})
	zet("cipres", -1, -1, {"p": {"zaad": 2}, "los": false})
	# --- het huis van Baba
	zet("huis_baba", BABA.x, BABA.y, {"los": false, "blok": false})
	_los("was", pixel(-5, 27, 53), {"0": {"beeld": 0}, "1": {"beeld": 1}, "2": {"beeld": 2}, "3": {"beeld": 3}, "waai0": {"wapper": 1}, "waai1": {"wapper": 2}}, {"ver": true})
	_lus("was", range(4), 340)
	_los("nest", pixel(BABA.x + Huizen.PIJP.y, BABA.y + Huizen.PIJP.x, Huizen.HOOG + Huizen.PIJPHOOG) + Vector2i(0, 3), {"0": {}, "wiebel0": {"wiebel": -1.0}, "wiebel1": {"wiebel": 1.0}}, {"ver": true})
	_los("raam", _aan(0, 0), {"dicht": {"stand": "dicht"}, "open": {"stand": "open"}, "staart0": {"stand": "staart0"}, "staart1": {"stand": "staart1"}}, {"ver": true})
	# de open deur staat voor het raam langs: hij komt dus na het raam
	blok.append([BABA.x + 1, BABA.y + Huizen.DEUR.x - 2, BABA.x + 18, BABA.y + Huizen.DEUR.x])      # daar loopt niemand: de deur draait er open
	_los("deur", _aan(0, 0), {"dicht": {"stand": "dicht"}, "kier": {"stand": "kier"}, "open": {"stand": "open"}}, {"ver": true})
	# het enige bord dat al licht geeft: zwak, en het gaat zacht op en neer. "deurbord" zonder iets erachter is het donkere hout
	var zwak := {}
	for i in 3: zwak["zwak%d" % i] = {"breed": 28, "hoog": 12, "gloed": [0.28, 0.38, 0.5][i], "buur": 1}
	_los("deurbord", _aan(23, 29), zwak.merged(_bord(28, 12, false, 0, 1)), {"ver": true, "model": "bord"})
	_lus("deurbord", ["zwak0", "zwak1", "zwak2", "zwak1"], 620)
	_los("raambord", _aan(2, 30), _bord(19, 10, false, 0, -1), {"ver": true, "model": "bord"})
	# --- de bakker, en de poort
	if not avond: _poortschaduw()
	zet("bakker", BAKKER.x, BAKKER.y, {"los": false, "blok": false})
	zet("poorthuis", BAKKER.x, BAKKER.y, {"los": false, "blok": false})
	_los("bakkerluik", pixel(BAKKER.x, BAKKER.y), {"0": {"stand": "0"}, "adem": {"stand": "adem"}, "open": {"stand": "open"}, "zwaai0": {"stand": "zwaai0"}, "zwaai1": {"stand": "zwaai1"}}, {"ver": true})
	_los("bakkerbord", pixel(BAKKER.x + 17, BAKKER.y + 1, 29), _bord(22, 10, true), {"ver": true, "model": "bord"})
	# --- op het plein
	if not avond: na_grond(_bladschaduw)
	else:
		var warm := Color("#FFC46E")
		for q: Array in [[_aan(11, 20), 34], [pixel(BAKKER.x + 28, BAKKER.y + 3, 12), 40]]: lichtjes.append([q[0], q[1], warm])
	ding("fontein", "fontein", BRON.x, BRON.y, 4, {"ms": 150})
	for i in 3: beeldje("fontein#spuit%s" % ["0", "", "1"][i], "fontein", {"beeld": i, "spuit": i + 1})
	for r: Array in [[10, 5], [8, 8], [5, 10]]: blok.append([int(BRON.x) - r[0], int(BRON.y) - r[1], int(BRON.x) + r[0] + 1, int(BRON.y) + r[1] + 1])
	# haar bord staat aan de zonkant: jij, Stip en Nabil staan aan de andere kant. Het ligt voor wie er vlak voor staat: dat ziet de wereld als een slechte plek
	# om stil te staan, en zo blijven de letters te lezen
	_los("fonteinbord", pixel(BRON.x + 11, BRON.y - 6, 0), _bord(17, 10, false, 1), {"d": 32, "model": "bord"})
	blok.append([int(BRON.x) + 10, int(BRON.y) - 6, int(BRON.x) + 12, int(BRON.y) + 11])
	_avond6()
	ding("bankje", "bankje", 28, 64)
	zet("bloempol_plein", 48, 3)
	vooraan("tak", 270, 360)

# ------------------------------------------------------------------ niet te veel kleuren

## Een plaat kan maar 256 kleuren hebben. Zijn het er meer, dan gaan hier de kleuren op die maar een paar pixels hebben, in de kleur die er het meest op lijkt:
## zo blijven de lucht en de stenen precies zoals ze zijn. tel = {kleur: hoeveel pixels}; geeft {kleur die weggaat: de kleur ervoor in de plaats}.
static func _minder(tel: Dictionary) -> Dictionary:
	var rij: Array = tel.keys()
	rij.sort_custom(func(p: int, q: int) -> bool: return tel[p] > tel[q] if tel[p] != tel[q] else p < q)
	var naar := {}
	while rij.size() > 240:
		var c: int = rij.pop_back()
		var beste := INF
		for k: int in rij:
			var d := Vector3((c >> 16 & 255) - (k >> 16 & 255), (c >> 8 & 255) - (k >> 8 & 255), (c & 255) - (k & 255)).length()
			if d < beste:
				beste = d
				naar[c] = k
	for c: int in naar: while naar.has(naar[c]): naar[c] = naar[naar[c]]
	return naar

## De losse dingen van die avond. De fontein, het luik en het raam krijgen er alleen een beeldje bij; de rest is er pas als het verhaal het neerzet (pleinavond.gd).
func _avond6() -> void:
	later6 = ZES
	beeldje("fontein6#droog", "fontein6", {})
	for i in 2:
		beeldje("fontein6#gorgel%d" % i, "fontein6", {"gorgel": i + 1})
		beeldje("fontein6#druppel%d" % i, "fontein6", {"gorgel": i + 1, "open": true})
	beeldje("fontein6#open", "fontein6", {"open": true})
	for i in 4: beeldje("fontein6#vol%d" % i, "fontein6", {"vol": i})
	for w: String in ["raam", "raam_open", "luik", "luik_open"]: beeldje("kier6#" + w, "kier6", {"wie": w})
	beeldje("kurk6#weg", "niets", {})
	_straks("streep6", pixel(BAKKER.x + 28, BAKKER.y + 2), {"": {}, "breed": {"ver": 1.0}}, {"ver": true})
	_straks("ketel6", Vector2i(130, 256), {"": {}, "vol": {"vol": true}})
	_straks("kurk6", pixel(BRON.x, BRON.y, 22), {"": {}}, {"d": 90})
	_straks("chaira6", Vector2i(182, 173), {"0": {}, "1": {"beeld": 1}}, {"ver": true})
	for w: String in POTEN: _straks("poot6_" + w, POTEN[w], {"0": {"wie": w}, "1": {"wie": w, "beeld": 1}}, {"model": "poot6", "naam": "poot6_" + w, "ver": true})

const POTEN := {"raam": Vector2i(90, 146), "luik": Vector2i(178, 163), "deur": Vector2i(33, 194), "dak": Vector2i(224, 107)}

func _straks(id_: String, px: Vector2i, beelden: Dictionary, op := {}) -> void:
	_los(id_, px, beelden, op)
	dingen[-1].merge({"plaat": "kurk6#weg", "beeld": ["kurk6#weg"]}, true)

## Er valt licht op alles wat los staat, maar daar zorgt het spel zelf voor: zo komt er in het vel van overdag niets bij.
func is_licht(_r: Rect2i) -> bool: return false

func maak_af() -> Image:
	super()
	var tel := {}
	for c in _kl: tel[c] = tel.get(c, 0) + 1
	var naar := _minder(tel)
	for i in _kl.size(): _kl[i] = naar.get(_kl[i], _kl[i])
	return _naar_image()

## Hetzelfde voor de losse platen; wat half doorzichtig is (licht om een bord) blijft zoals het is.
func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	var zes := {}                                           # dat komt in een eigen vel, met zijn eigen kleuren
	for n: String in platen.keys(): if ZES.any(func(q: String) -> bool: return n.begins_with(q)):
		zes[n] = platen[n]
		platen.erase(n)
	var tel := {}
	var data := {}
	for n: String in platen:
		data[n] = platen[n].img.get_data().to_int32_array()
		for c in data[n]: if c >> 24 & 255 == 255: tel[c & 0xFFFFFF] = tel.get(c & 0xFFFFFF, 0) + 1
	var naar := _minder(tel)
	for n: String in platen:
		var px: PackedInt32Array = data[n]
		for i in px.size(): if px[i] >> 24 & 255 == 255: px[i] = naar.get(px[i] & 0xFFFFFF, px[i] & 0xFFFFFF) | 0xFF << 24
		platen[n] = Art.Plaat.new(Image.create_from_data(platen[n].img.get_width(), platen[n].img.get_height(), false, Image.FORMAT_RGBA8, px.to_byte_array()), platen[n].dx, platen[n].dy)
	platen.merge(zes)

# ------------------------------------------------------------------ licht en schaduw

## De muur met de poort is een tekening en maakt dus zelf geen schaduw op de stenen. Door de poort heen valt de zon: daar ligt een boog van licht.
func _poortschaduw() -> void:
	for q: Dictionary in Huizen.poortmuur():
		var x := roundi(BAKKER.x + q["x"] + SCHADUW_X * (q["y"] + 1.0))
		var z := roundi(BAKKER.y + SCHADUW_Z * (q["y"] + 1.0))
		if _in(x, z): _sch[_i(x, z)] = 1

## Linksonder valt de schaduw van een boom die je niet ziet: takken met smalle blaadjes.
func _bladschaduw() -> void:
	var blad: Array = []                                               # [midden, richting]
	for tak: Array in [[Vector2(-14, 350), Vector2(52, 308)], [Vector2(-8, 374), Vector2(84, 338)], [Vector2(-20, 326), Vector2(20, 299)]]:
		var r: Vector2 = tak[1] - tak[0]
		var n := int(r.length() / 6.5)
		for i in n + 1:
			var kant := 1.0 if i % 2 else -1.0
			var a := r.angle() + kant * (0.75 + 0.3 * Ruis.punt(i, int(r.x), 3))
			blad.append([tak[0] + r * i / n + Vector2.from_angle(a) * 6.0, a, 6.4 + 2.0 * Ruis.punt(i, int(r.y), 5)])
			blad.append([tak[0] + r * (i + 0.5) / n, r.angle(), 4.0])
	for y in range(270, h):
		for x in 120:
			var i := y * b + x
			if _laag[i] != GROND or _sch[_cel[i]] == 1: continue
			for q: Array in blad:
				var d: Vector2 = (Vector2(x, y) - q[0]).rotated(-q[1])
				if absf(d.x) > q[2] or Vector2(d.x / q[2], d.y / (2.6 if q[2] > 5.0 else 1.0)).length() > 1.0: continue
				_kl[i] = Art._donker(_kl[i], SCHADUW)
				break

# ------------------------------------------------------------------ dingen neerzetten

## Een punt op de muur van Baba: zoveel voxels van zijn hoek, en zoveel omhoog. In pixels, een voxel voor de muur.
func _aan(langs: float, op: float) -> Vector2i: return pixel(BABA.x + 1 if op > 0 else BABA.x, BABA.y + langs, op)

static func _bord(breed: int, hoog: int, rechts: bool, poot := 0, buur := 0) -> Dictionary:
	var p := {"breed": breed, "hoog": hoog, "rechts": rechts, "poot": poot, "buur": buur}
	return {"": p, "licht": p.merged({"gloed": 1.0})}

static func _reeks(n: int) -> Dictionary:
	var uit := {}
	for i in n: uit[str(i)] = {"beeld": i}
	return uit

## Een los ding op pixel `px`, met al zijn beeldjes: {naam: instellingen}; het eerste staat er. De platen heten "<id>#<naam>", of "<id>" zonder naam; met `als`
## heten ze anders dan het ding.
func _los(id_: String, px: Vector2i, beelden: Dictionary, op := {}) -> void:
	var als: String = op.get("als", id_)
	var namen: Array = beelden.keys().map(func(n: String) -> String: return als if n == "" else als + "#" + n)
	for i in namen.size(): beeldje(namen[i], op.get("model", id_), beelden.values()[i])
	var w := voxel(px.x, px.y)
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": [namen[0]], "ms": 200, "lus": false})

## Laat een ding uit zichzelf bewegen: de beeldjes `rij` om de beurt.
func _lus(id_: String, rij: Array, ms: int) -> void:
	for d in dingen:
		if d.id == id_: d.merge({"beeld": rij.map(func(k: Variant) -> String: return "%s#%s" % [d.plaat.get_slice("#", 0), k]), "ms": ms, "lus": true}, true)
