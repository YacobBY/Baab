# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het dak van Baba, recht van voren gezien, in twee lichten: laat in de middag (hoofdstukje 4) en 's nachts (hoofdstukje 5). Van achter naar voren: de lucht, de zee,
## de vuurtoren, de stad, een laag muurtje, en de vloer met alles wat erop staat. De bovenste helft is leeg: daar schrijft het kind in de lucht.
## De punten die het verhaal nodig heeft staan in spel/plekken/dak/dak.json: verschuif je hier iets, kijk die dan ook na (test_dak.gd).
const Lucht := preload("lucht.gd")
const Vloer := preload("vloer.gd")
const Stad := preload("stad.gd")
const Toren := preload("toren.gd")
const Spullen := preload("spullen.gd")
const Nacht4 := preload("nacht4.gd")

const NUL := Vector2i(135, Vloer.VLOER)          ## de pixel van voxel (0, 0, 0): het midden van de vloer, tegen het muurtje
# waar alles staat: het voetpunt, in pixels van het beeld
const TOREN := Vector2i(22, 226)
const SCHOORSTEEN := Vector2i(104, 268)
const HUT := Vector2i(43, 284)
const HUTBORD := Vector2i(24, 292)
const TOETER := Vector2i(196, 276)
const ROEPBORD := Vector2i(235, 272)
const LUIK := Vector2i(236, 294)
const KUSSENS := Vector2i(56, 293)
const THEE := Vector2i(112, 312)
const VERF := {"verfpot_1": [Vector2i(166, 313), "rood"], "verfpot_2": [Vector2i(204, 313), "geel"], "verfpot_3": [Vector2i(242, 313), "blauw"]}
const BAKKER := Vector2i(161, 223)               ## beneden op het plein
const KRAB := Vector2i(84, 304)                  ## naast Stip, voor de hut: daar staat niemand als Rana slaapt
const DANA := Vector2i(181, 202)
const LICHT := ["zwerm", "hutbord#licht", "roepbord#licht", "luik#open", "ster", "stad@avond", "verfpot", "letterlicht", "tuindeur"]      ## wat 's nachts zelf licht geeft, of al nachtkleurig is
const VAL := Vector2(-0.62, 0.95)                ## zo ver valt een schaduw per pixel hoogte: naar links en naar je toe

## Een plek op de vloer in voxels, van een pixel. Alles hieronder is in pixels opgeschreven: dat leest makkelijker, want het dak is recht van voren.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _sta(px: float, py: float, kijkt: int) -> Array: return _v(px, py) + [kijkt]
static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

func gegevens() -> Dictionary:
	return {
		"naam": "Het dak", "gebied": "stad", "geluid": "dak", "avond": true,
		"vloer": [_v(12, 274), _v(258, 274), _v(258, 350), _v(12, 350)],
		# Iedereen staat op een rij voor zijn ding: Rana bij de hut, Stip en jij in het midden, Baba bij het luik.
		"staan": {"speler": _sta(180, 298, 3), "maatje": _sta(122, 296, 0), "rana": _sta(64, 300, 0), "baba": _sta(234, 302, 3),
			"rana_hut": _sta(53, 281, 0), "hut": _sta(100, 298, 2), "toeter": _sta(170, 292, 1), "roepbord": _sta(206, 300, 1), "baba_luik": _sta(236, 288, 3),
			"stip_hut": _sta(94, 292, 2), "stip_toeter": _sta(160, 290, 1), "stip_roepbord": _sta(198, 296, 1), "stip_verfpotten": _sta(136, 302, 0), "stip_nest": _sta(134, 288, 2), "stip_zee": _sta(150, 284, 2),
			# de nacht van verhaal 4: jullie op de matrasjes, Baba bij het bord, en halverwege terug naar het luik
			"speler_bed": _sta(82, 302, 0), "maatje_bed": _sta(130, 301, 0), "baba_bord": _sta(94, 296, 2), "baba_half": _sta(172, 300, 3), "stip_hierbord": _sta(112, 292, 2), "stip_bedden": _sta(164, 300, 2)},
		# hier staat nooit een ander dier tegelijk, of alleen Stip, of (in de hut, en in het trapgat) iemand die er half achter hoort te zitten
		"eigen_zit": ["baba", "rana_hut", "hut", "toeter", "roepbord", "baba_luik", "stip_hut", "stip_toeter", "stip_roepbord", "stip_verfpotten", "stip_nest", "stip_zee", "speler_bed", "maatje_bed", "baba_bord", "baba_half", "stip_hierbord", "stip_bedden"],
		"uitgangen": [{"id": "werkplaats", "naar": "werkplaats", "vlak": [206, 268, 60, 38], "loop": _v(214, 302), "richting": "deur"}],
		"grapjes": [
			# het laken waait los, en gaat weer hangen zoals het hing
			{"id": "hut", "ding": "hut", "vlak": [45, 218, 33, 70], "geluid": "wapper",
				"doet": [{"beeld": "hut#los1", "ms": 130}, {"beeld": "hut#los2", "ms": 130}, {"beeld": "hut#los3", "ms": 130}, {"beeld": "hut#los0", "ms": 130}, {"geluid": "wapper"}, {"beeld": "hut#los1", "ms": 140},
					{"beeld": "hut#los2", "ms": 140}, {"beeld": "hut#los3", "ms": 150}, {"beeld": "hut#los0", "ms": 170}]},
			{"id": "nest", "ding": "nest", "vlak": [84, 190, 40, 60], "geluid": "klop",
				"doet": [{"beeld": "nest#wiebel0", "ms": 150}, {"beeld": "nest#0", "ms": 80}, {"beeld": "nest#wiebel1", "ms": 150}, {"beeld": "nest#0", "ms": 80}, {"beeld": "nest#wiebel0", "ms": 130}, {"beeld": "nest#0", "ms": 70},
					{"beeld": "nest#wiebel1", "ms": 110}, {"beeld": "nest#0", "ms": 100}]},
			# het vlak begint boven het beeld: het toneel schuift op een tablet omhoog tot het midden van het hoogste vlak, en dan blijft de lucht te zien
			{"id": "toren", "ding": "toren", "vlak": [0, -180, 38, 392], "geluid": "plop",
				"doet": [{"beeld": "toren#knipper", "ms": 200}, {"beeld": "toren#duikt", "ms": 130}, {"beeld": "toren#0", "ms": 1300}, {"beeld": "toren#duikt", "ms": 260}, {"beeld": "toren#schildpad", "ms": 100}]},
			# over het muurtje kijken: het plein, heel klein, en de duiven vliegen op
			{"id": "rand", "ding": "pleintje", "vlak": [130, 204, 35, 38], "geluid": "vleugels",
				"doet": range(1, 8).map(func(i: int) -> Dictionary: return {"beeld": "pleintje#vlucht%d" % i, "ms": 170}) + [{"beeld": "pleintje#0", "ms": 100}]},
			# het bordje van de hut wiebelt; geeft het licht, dan leest het zichzelf voor (dat doet het verhaal). De kussens en het blad zijn er pas als het verhaal ze neerzet
			{"id": "hutbord", "ding": "hutbord", "vlak": [2, 238, 38, 54], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "kussens", "ding": "kussens", "geluid": "plof", "doet": [{"schud": 1}, {"deeltjes": "stof"}]},
			{"id": "hierbord", "ding": "hierbord", "vlak": [38, 192, 44, 40], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "bedden", "ding": "bedden", "vlak": [62, 273, 88, 36], "geluid": "plof", "doet": [{"beeld": "bedden#veer1", "ms": 260}, {"beeld": "bedden#veer2", "ms": 320}, {"beeld": "bedden#veer3", "ms": 380}, {"beeld": "bedden", "ms": 100}]},
			{"id": "theeblad", "ding": "theeblad", "geluid": "tinkel", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 4}]},
			{"id": "toeter", "ding": "toeter", "vlak": [170, 208, 34, 56], "geluid": "toeter_pfff", "doet": [{"beeld": "toeter#stoot0", "ms": 240}, {"deeltjes": "stof", "aantal": 3}, {"beeld": "toeter#0", "ms": 160}, {"schud": 1}]},
			{"id": "roepbord", "ding": "roepbord", "vlak": [210, 202, 54, 42], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof"}]},
			# een gekko op het muurtje: hij klimt over de rand, is even weg, en komt terug
			{"id": "gekko", "ding": "gekko", "vlak": [130, 248, 35, 36], "geluid": "klik",
				"doet": [{"beeld": "gekko#loopt0", "schuif": [0, -3], "ms": 90}, {"beeld": "gekko#loopt1", "schuif": [1, -3], "ms": 90}, {"beeld": "gekko#0", "ms": 480}, {"geluid": "klik"}, {"beeld": "gekko#loopt0", "schuif": [0, -4], "ms": 90},
					{"beeld": "gekko#loopt1", "schuif": [1, -5], "ms": 90}, {"beeld": "niets", "ms": 1200}, {"beeld": "gekko#loopt1", "schuif": [-1, 6], "ms": 150}, {"beeld": "gekko#loopt0", "schuif": [-1, 9], "ms": 180}, {"beeld": "gekko#0", "ms": 100}]}],
		"verstop": [_verstop("bij_hut", 92, 290), _verstop("op_het_kleed", 140, 328), _verstop("voor_links", 60, 346), _verstop("voor_rechts", 200, 346)],
	}

## De lucht erboven: nog meer plaats om groot in te schrijven.
func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Lucht.kleur(x, y - BOVEN, avond))
	if avond: for s: Array in Lucht.sterren_boven(BOVEN): punt(s[0], s[1], s[2], s[3])

func bouw() -> void:
	maat(270, 360, NUL)
	later = ["krab", "dana", "torenraam", "torenwand", "stranddeur", "toren#licht", "toren#schim", "toren#lager", "letterlicht/kaaf", "letterlicht/laam", "letterlicht/miem", "letterlicht/sien"]
	zelf_nacht = {"toren#licht": TOREN, "toren#schim": TOREN, "toren#lager": TOREN, "stranddeur": null, "krab": null, "dana": null}
	later4 = ["bedden", "hierbord", "hierglans", "toren#half", "bakkerdeur", "torenraam4", "ranabriefje", "letterlicht/sjien", "letterlicht/thaa", "letterlicht/zaaj", "letterlicht/haa"]      # de nacht van verhaal 4
	zelf_nacht.merge({"toren#half": TOREN, "hierbord": Nacht4.HIER, "bedden": Nacht4.BEDDEN, "hierglans": null, "bakkerdeur": null, "torenraam4": null})
	tint = Vector3(0.31, 0.37, 0.62)                          # 's nachts blauw en stil
	for y in Vloer.VLOER: for x in b: punt(x, y, Lucht.kleur(x, y, avond))
	if avond:
		for s: Array in Lucht.sterren(): punt(s[0], s[1], s[2], s[3])
		for s: Array in Lucht.twinkelaars(): punt(s[0], s[1], Color("#FFF8E4"), 0.4)
	beeldje("niets", "niets")
	# --- ver weg
	_twinkel()
	_los("glinster", Vector2i(0, Lucht.EINDER), _reeks(4), {"ver": true})
	_lus("glinster", range(4), 540)
	_los("toren", TOREN, {"schildpad": {}, "0": {"raam": "leeg"}, "duikt": {"raam": "duikt"}, "knipper": {"raam": "knipper"}}, {"ver": true})
	for s: String in ["licht", "schim0", "schim1", "schim2", "lager"]: beeldje("toren#" + s, "toren", {"raam": s})      # de nacht van verhaal 3
	_lus("toren", ["schildpad", "schildpad", "schildpad", "schildpad", "schildpad", "knipper"], 420)
	_los("zwerm", TOREN - Vector2i(0, Toren.LAMP), _reeks(8), {"ver": true})
	_lus("zwerm", range(8), 220)
	# --- de stad: los, want een bootje vaart erachter langs
	_los("stad", Vector2i(0, 0), {"": {}}, {"diep": -30})
	platen["stad@avond"] = _plaat("stad", {"nacht": true})
	dingen[-1]["avond"] = "stad@avond"
	_los("rook", Vector2i(224, 185), _reeks(4), {"diep": -29})
	_lus("rook", range(4), 380)
	var vlucht := {}
	for i in range(1, 8): vlucht["vlucht%d" % i] = {"vlucht": i, "water": i % 3}
	_los("pleintje", Stad.FONTEIN + Vector2i(0, Lucht.EINDER), {"0": {}, "1": {"water": 1}, "2": {"water": 2}}.merged(vlucht), {"diep": -28})
	_lus("pleintje", [0, 1, 2], 260)
	_straks("tuindeur", Stad.TUINDEUR + Vector2i(0, Lucht.EINDER), "tuindeur", {}, {"diep": -27})      # ver weg, op de heuvel, glimt een tweede deur
	for i in 6: beeldje("tuindeur#%d" % i, "tuindeur", {"beeld": i})
	_straks("stranddeur", Stad.STRANDDEUR + Vector2i(0, Lucht.EINDER), "stranddeur", {}, {"ver": true})      # verhaal 3: en bij het strand een vierde
	for i in 6: beeldje("stranddeur#%d" % i, "stranddeur", {"beeld": i})
	_los("dana", DANA, {"0": {"beeld": 0, "maat": 0.67}, "1": {"beeld": 1, "maat": 0.67}, "2": {"beeld": 2, "maat": 0.67}, "3": {"beeld": 3, "maat": 0.67}, "4": {"beeld": 4, "maat": 0.67}, "5": {"beeld": 5, "maat": 0.67}}, {"ver": true})      # in het laatste beeld springt ze tussen de lantaarns
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"], "avond": "niets"}, true)
	_los("krab", KRAB, {"rust": {"doet": "rust"}, "loopA": {"doet": "loopA"}, "loopB": {"doet": "loopB"}, "knipA": {"doet": "knipA"}})      # die liep mee van de grote trap, met zijn lantaarntje
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
	for n: String in ["torenwand", "torenraam", "torenraam#binnen", "torenraam#gloed"]: beeldje(n, n)      # het raam van dichtbij: spel/plekken/dak/torenraam.gd
	for i in 3: beeldje("torenraam#schim%d" % i, "torenraam#schim", {"beeld": i})
	# --- de nacht van verhaal 4 (nacht4.gd en torenraam4.gd): tot het verhaal het zegt is er niets te zien
	for s: String in ["", "_boven", "_uit", "_schim", "_zwaai0", "_zwaai1", "_laag"]: beeldje("toren#half" + s, "toren#half", {"brandt": s.trim_prefix("_") if s != "" else "half"})
	for i in 8: beeldje("toren#half_zoekt%d" % i, "toren#half", {"brandt": ["boven", "boven", "boven", "uit", "half", "half", "half", "uit"][i]})
	_straks("bakkerdeur", BAKKER, "bakkerdeur", {}, {"diep": -26})
	for i in 6: beeldje("bakkerdeur#%d" % i, "bakkerdeur", {"beeld": i})
	for i in 3: beeldje("torenraam4#%d" % i, "torenraam4", {"open": i * 0.5})
	for q: Array in [["kijkt", "kijkt", 0], ["leest", "leest", 0], ["dicht", "dicht", 0], ["poot1", "leest", 1], ["poot2", "kijkt", 2], ["poot3", "kijkt", 3], ["zwaait0", "lacht", 4], ["zwaait1", "lacht", 5]]: beeldje("torenraam4#" + q[0], "torenraam4#schildpad", {"oog": q[1], "poot": q[2]})
	# --- het dak zelf
	_los("rand", Vector2i(0, Vloer.MUUR), {"": {}}, {"model": "muurtje", "diep": 0})
	_los("schoorsteen", SCHOORSTEEN, {"": {}})
	_los("gekko", Vector2i(148, 263), {"0": {}, "loopt0": {"doet": "loopt0"}, "loopt1": {"doet": "loopt1"}}, {"diep": 1})
	_los("nest", SCHOORSTEEN - Vector2i(0, Spullen.PIJP), {"0": {}, "wiebel0": {"wiebel": -1.0}, "wiebel1": {"wiebel": 1.0}}, {"diep": 6})
	_los("roepbord", ROEPBORD, {"": {}, "licht": {"licht": true}})
	_los("luik", LUIK, {"dicht": {}, "open": {"open": true}}, {"diep": 9})
	_los("toeter", TOETER, {"0": {}, "stoot0": {"stand": 1}, "stoot1": {"stand": 2}})
	_los("leitje", TOETER - Vector2i(0, 14), {"": {}}, {"diep": 13})
	_los("hut_binnen", HUT - Vector2i(0, 4), {"": {}})
	_los("hut", HUT, {"los0": {"stand": "los", "beeld": 0}, "los1": {"stand": "los", "beeld": 1}, "los2": {"stand": "los", "beeld": 2}, "los3": {"stand": "los", "beeld": 3}, "vast": {"stand": "vast"},
		"dicht": {"stand": "dicht"}, "slaapt0": {"stand": "dicht"}, "slaapt1": {"stand": "dicht", "beeld": 1}}, {"model": "laken"})
	_lus("hut", ["los0", "los1", "los2", "los3"], 210)        # in het begin waait het los; staat de hut, dan is het hut#vast
	_los("hutbord", HUTBORD, {"": {}, "licht": {"licht": true}})
	_straks("hierglans", Nacht4.HIER, "hierglans", {"kleur": "geel"}, {"diep": -25})      # over de stad heen, en achter alles wat op het dak staat
	for k: String in Nacht4.KLEUR: beeldje("hierglans#" + k, "hierglans", {"kleur": k})
	_straks("hierbord", Nacht4.HIER, "hierbord", {})
	beeldje("hierbord#licht", "hierbord", {"licht": true})
	_straks("bedden", Nacht4.BEDDEN, "bedden", {}, {"diep": 299 - Vloer.VLOER})      # wie erop ligt zie je voor de kussens
	beeldje("ranabriefje", "ranabriefje")                    # de toeter staat nog in het winkeltje: het ding `toeter` is die nacht dit briefje
	for i in range(1, 4): beeldje("bedden#veer%d" % i, "bedden", {"veer": i})
	# --- vooraan, onder in beeld: op een tablet ligt daar de balk
	_los("bloempol_citroen", Vector2i(16, 374), {"": {}})
	_los("bloempol_dak", Vector2i(252, 376), {"": {}})
	# --- wat er pas staat als het verhaal het neerzet: tot dan is er niets te zien
	_straks("kussens", KUSSENS, "kussens", {})
	_straks("theeblad", THEE, "theeblad", {})
	for n: String in VERF:                                    # die komen alleen 's nachts: ze zijn al nachtkleurig, maar lichter dan de rest, want het kind kiest er een kleur uit
		_straks(n, VERF[n][0], "verfpot", {"kleur": VERF[n][1]})
		dingen[-1]["avond"] = "niets"
		dingen[-1]["vlak"] = [VERF[n][0].x - 17, VERF[n][0].y - 33, 33, 36]      # net zo breed dat ze naast elkaar passen
	for l: String in Stad.MINI: for i in 3: beeldje("letterlicht/%s#%d" % [l, i], "letterlicht", {"wie": l, "beeld": i})      # in de stad: het spel hangt ze op
	_bezet_vloer()
	na_grond(_vloer_erop)
	if not avond:
		var bij := {}                                        # wat in dingen3 komt telt niet mee: die heeft zijn eigen kleuren
		for n: String in platen.keys(): if (later + later4).any(func(q: String) -> bool: return n.begins_with(q)): bij[n] = platen[n]
		for n: String in bij: platen.erase(n)
		_minder_kleuren()
		platen.merge(bij)
	# --- 's nachts geven alleen de twee borden licht
	lichtjes.append([Vector2i(24, 258), 46, Palet.LICHT_D])
	lichtjes.append([Vector2i(236, 229), 62, Palet.LICHT_D])

## Waar iets staat kan niemand lopen: een rij kleine blokjes, want een breed ding ligt schuin op het raster van de vloer.
func _bezet_vloer() -> void:
	for q: Array in [[12, 80, 278], [92, 112, 270], [190, 204, 274], [214, 258, 276], [214, 258, 286], [4, 26, 352], [242, 264, 352]]:
		for x in range(q[0], q[1] + 1, 11):
			var w := voxel(x, q[2])
			blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])

## De vloer, met de lange schaduwen van alles wat er staat. 's Nachts is er geen zon.
func _vloer_erop() -> void:
	var werpt: Array = []
	for id_: String in ["schoorsteen", "nest", "roepbord", "luik", "toeter", "leitje", "hut_binnen", "hut", "hutbord", "bloempol_citroen", "bloempol_dak"]:
		for d in dingen: if d.id == id_: werpt.append([platen[d.plaat if id_ != "hut" else "hut#vast"], pixel(d.x, d.z, d.y)])
	_plak(Vloer.teken(Callable() if avond else _schaduw.bind(werpt)), 0, 0, GROND)

func _schaduw(x: int, y: int, werpt: Array) -> float:
	if y < Vloer.VLOER + (Vloer.VLOER - Vloer.MUUR) * VAL.y: return 1.0
	for w: Array in werpt:
		var hoog: float = (y + 0.5 - w[1].y) / VAL.y
		if hoog < 0.0: continue
		var pl: Art.Plaat = w[0]
		var q := Vector2i(floori(x + 0.5 - VAL.x * hoog - w[1].x - pl.dx), floori(-hoog - pl.dy))
		if q.x >= 0 and q.y >= 0 and q.x < pl.img.get_width() and q.y < pl.img.get_height() and pl.img.get_pixelv(q).a > 0.5: return 1.0
	return 0.0

# ------------------------------------------------------------------ dingen neerzetten

static func _reeks(n: int) -> Dictionary:
	var uit := {}
	for i in n: uit[str(i)] = {"beeld": i}
	return uit

## Een los ding op pixel `px`, met al zijn beeldjes: {naam: instellingen}; het eerste staat er. De platen heten "<id>#<naam>", of "<id>" zonder naam.
## `diep`: sorteer hem alsof hij `diep` rijen voor het muurtje staat, in plaats van op zijn voetpunt.
func _los(id_: String, px: Vector2i, beelden: Dictionary, op := {}) -> void:
	var namen: Array = beelden.keys().map(func(n: String) -> String: return id_ if n == "" else id_ + "#" + n)
	for i in namen.size(): beeldje(namen[i], op.get("model", id_), beelden.values()[i])
	var w := voxel(px.x, px.y)
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op["diep"] - (px.y - NUL.y) if op.has("diep") else 0, "ver": op.get("ver", false), "beeld": [namen[0]], "ms": 200, "lus": false})

## Laat een ding uit zichzelf bewegen: de beeldjes `rij` om de beurt.
func _lus(id_: String, rij: Array, ms: int) -> void:
	for d in dingen:
		if d.id == id_: d.merge({"beeld": rij.map(func(k: Variant) -> String: return "%s#%s" % [id_, k]), "ms": ms, "lus": true}, true)

## Een ding dat er nog niet is: zijn plek staat klaar, en met zet_beeld("<id>", "<id>") verschijnt het.
func _straks(id_: String, px: Vector2i, model: String, p: Dictionary, op := {}) -> void:
	_los(id_, px, {"": p}, {"model": model}.merged(op))
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)

## De sterren die twinkelen. 's Nachts wijst "avond" de ster aan, in plaats van het eerste beeldje; op een ander beeldje is hij even weg. Overdag is er niets te zien.
func _twinkel() -> void:
	beeldje("ster#klein", "ster")
	beeldje("ster#groot", "ster", {"groot": true})
	beeldje("ster#weg", "niets")
	for s: Array in Lucht.twinkelaars():
		var i := dingen.size()
		var rij: Array = range(8 + i % 5).map(func(k: int) -> String: return "ster#weg" if k == 3 + i % 4 else "niets")
		dingen.append({"id": "ster_%d" % i, "plaat": "niets", "avond": "ster#groot" if s[2] else "ster#klein", "x": voxel(s[0], s[1]).x, "z": voxel(s[0], s[1]).y, "y": 0, "d": 0, "ver": true,
			"beeld": rij, "ms": 370 + 53 * (i % 6), "lus": true})

## Alle losse platen samen mogen 256 kleuren hebben (kern/teken.gd). Bijna gelijke tinten worden daarom hier al een, en let dan op de lampen: in het spel brandt 's nachts
## alles wat precies de kleur van een lamp heeft (avond.gdshader, GLOEI), en een citroen of een knijper mag niet toevallig licht geven.
const LAMPEN: Array = [[255, 237, 179], [247, 228, 165], [209, 188, 150], [255, 235, 170], [255, 215, 135], [247, 204, 118], [209, 168, 107], [255, 210, 122], [255, 182, 101], [247, 169, 81],
	[209, 139, 74], [255, 174, 84], [255, 243, 207], [239, 224, 196]]
const HOOGSTENS := 238                 ## zoveel dekkende kleuren; de rest is voor gloed, rook en glinstering

static func _is_lamp(k: Color, ruim := 6) -> bool:
	return LAMPEN.any(func(l: Array) -> bool: return maxi(absi(k.r8 - l[0]), maxi(absi(k.g8 - l[1]), absi(k.b8 - l[2]))) < ruim)

func _minder_kleuren() -> void:
	var tel := {}
	var lamp := {Spullen.BORD: true, Spullen.LEI: true}      # deze blijven precies zoals ze zijn: het lege hout, het leitje, en wat licht geeft
	for n: String in platen:
		var licht := LICHT.any(func(l: String) -> bool: return n.begins_with(l))
		var img: Image = platen[n].img
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a < 1.0: continue
				if licht and _is_lamp(c, 2): lamp[c] = true
				tel[c] = tel.get(c, 0) + 1
	var rij: Array = tel.keys()
	rij.sort_custom(func(a: Color, c: Color) -> bool: return tel[a] > tel[c] if tel[a] != tel[c] else a.to_rgba32() < c.to_rgba32())
	var wordt := {}
	var grens := 20.0
	while true:
		var over: Array = lamp.keys()
		wordt.clear()
		for c: Color in rij:
			if lamp.has(c): continue
			var k := Color8(c.r8, c.g8 - 8, c.b8 - 16) if _is_lamp(c) else c
			var beste := INF
			for q: Color in over:
				if lamp.has(q): continue
				var af := 2.0 * pow(k.r8 - q.r8, 2.0) + 3.0 * pow(k.g8 - q.g8, 2.0) + pow(k.b8 - q.b8, 2.0)
				if af < beste:
					beste = af
					wordt[c] = q
			if beste > grens:
				over.append(k)
				wordt[c] = k
		if over.size() <= HOOGSTENS: break
		grens *= 1.25
	for n: String in platen:
		var licht := LICHT.any(func(l: String) -> bool: return n.begins_with(l))
		var img: Image = platen[n].img
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a == 1.0 and wordt.has(c): img.set_pixel(x, y, wordt[c])
				elif c.a == 1.0 and not licht: img.set_pixel(x, y, Color8(c.r8, c.g8 - 8, c.b8 - 16))      # een ding dat toevallig precies zo geel is als een lamp
