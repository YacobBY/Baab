# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het tuinhuis op de heuvel, recht van voren gezien, in twee lichten: overdag (hoofdstukje 8 en 9) en 's nachts (hoofdstukje 10). Van achter naar voren: de lucht, de zee met de haven,
## de vuurtoren, de stad, het huis met zijn borden aan de dakrand, en de grond ervoor. Eerst hangt er klimop over alles heen, en steekt alleen de nok van het puntdak eruit.
## De punten die het verhaal nodig heeft staan in spel/plekken/tuinhuis/tuinhuis.json: verschuif je hier iets, kijk die dan ook na (test_tuinhuis.gd).
const Lucht := preload("lucht.gd")
const Stad := preload("stad.gd")
const Huis := preload("huis.gd")
const Klimop := preload("klimop.gd")
const Spul := preload("spul.gd")
const Grond := preload("grond.gd")

const VLOER := 292                     ## hier begint de grond
const NUL := Vector2i(135, VLOER)      ## de pixel van voxel (0, 0, 0)
const HOEK := Vector2i(0, 0)
# waar alles staat: het voetpunt, in pixels van het beeld
const TOREN := Vector2i(20, 180)
const PAAL := Vector2i(22, 297)
const WEGWIJZER := Vector2i(15, 203)
const BRIEVENBUS := Vector2i(22, 238)
const LANTAARN := Vector2i(102, 184)
const BANKJE := Vector2i(182, 308)
const KARRETJE := Vector2i(246, 326)
const TOETER := Vector2i(250, 309)
const LEITJE := Vector2i(226, 320)
const KOFFER := Vector2i(103, 300)
const CADEAU := Vector2i(160, 322)
const KRING := Vector2i(108, 325)
const VERF := {"verfpot_1": [Vector2i(127, 326), "rood"], "verfpot_2": [Vector2i(164, 326), "geel"], "verfpot_3": [Vector2i(201, 326), "blauw"]}
const PLAS := Vector2i(178, 315)         ## een plas voor het bankje: daar gooide de tuinman zijn gieter leeg. Rij 308 tot 322
const YASMIN := Vector2i(166, 314)       ## en daarin zwemt Yasmin, links: zo zit er rechts van haar plaats voor het pakje
const KLEINTJE := Vector2i(38, Klimop.MUUR)
const ROOK := Vector2i(233, 177)
const TRAPDEUR := Vector2i(216, 196)
const DANA := Vector2i(111, 163)       ## midden onder haar boog, op de waterlijn
const ZEEVLAK := [46, 126, 110, 46]    ## een tik op de zee is voor haar
const LETTERS := ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"]
## Wat 's nachts zelf licht geeft, of al nachtkleurig is: hierop, of met #licht erachter
const LICHT := ["zwerm", "letterlicht", "trapdeur", "verfpot", "ster", "stad@avond", "lantaarn#aan", "kring#vuur"]

## Een plek op de vloer in voxels, van een pixel. Alles hieronder is in pixels opgeschreven: dat leest makkelijker, want de plek is recht van voren.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _sta(px: float, py: float, kijkt: int) -> Array: return _v(px, py) + [kijkt]
## Zittend op het bankje: zo hoog, en zo veel naar voren dat hij voor de leuning zit.
static func _zit(px: float, kijkt := 0) -> Array: return _v(px, BANKJE.y + 2) + [kijkt, Spul.ZITTING / 2.0, 4]
static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

func gegevens() -> Dictionary:
	var staan := {
		# wie waar staat overdag. Stip en jij vooraan bij het deurtje, de zusjes ernaast, en Nabil of de tuinman bij het paadje
		"speler": _sta(80, 314, 0), "maatje": _sta(40, 315, 0), "tuin": _sta(230, 304, 3),
		"noera_huis": _sta(119, 313, 0), "yara_huis": _sta(150, 314, 0), "tuinman_huis": _sta(196, 313, 3), "tuinman_deur": _sta(84, 302, 2),
		"nabil": _sta(198, 317, 3), "nabil_huis": _sta(88, 316, 2), "rana_tuin": _sta(208, 314, 3), "baba": _sta(204, 314, 3),
		"noera_deur": _sta(64, 296, 0), "yara_deur": _sta(64, 296, 0), "rana_deur": _sta(64, 296, 0),
		# hoofdstukje 8, als het deurtje opengaat: de zusjes een stap opzij, zodat je het deurtje ziet, en de tuinman tussen de ramen. Op `tuinman_giet` valt het water van zijn gieter op het bord van het huis
		"noera_opzij": _sta(144, 313, 0), "yara_opzij": _sta(175, 314, 0), "tuinman_opzij": _sta(222, 313, 3), "tuinman_raam": _sta(190, 313, 3), "tuinman_giet": _sta(112, 307, 2),
		# op het bankje
		"noera_bankje": _zit(178), "yara_bankje": _zit(210, 3), "rana_bankje": _zit(145), "baba_bankje": _zit(145), "speler_bankje": _zit(180), "maatje_bankje": _zit(212, 3),
		# naast de kring, aan de kant van het muurtje. Brandt het vuurtje, dan staan jullie en de tuinman nog iets anders: dat staat in hoofdstuk10.gd (STAAN)
		"speler_kring": _sta(62, 315, 0), "maatje_kring": _sta(26, 316, 0),
		# en als Nabil bij de brievenbus staat (nabil_huis)
		"speler_brievenbus": _sta(142, 316, 2), "maatje_brievenbus": _sta(36, 316, 0),
		# waar Stip gaat staan om iets aan te wijzen
		"stip_punt": _sta(150, 306, 1), "stip_dana": _sta(150, 306, 1), "stip_huis": _sta(100, 304, 2), "stip_paal": _sta(64, 306, 2), "stip_lantaarn": _sta(126, 304, 2), "stip_bankje": _sta(120, 310, 1), "stip_verfpotten": _sta(108, 312, 0),
		"stip_tuin": _sta(204, 306, 0)}
	# wijst Stip een ding aan dat bij een ander hoort, dan staat ze daar
	for q: Array in [["huis", ["huisbord", "deurtje"]], ["paal", ["wegwijzer", "wegwijzerbord", "brievenbus", "brievenbusbord"]], ["bankje", ["noerabord", "yarabord", "bankjebord"]], ["lantaarn", ["lantaarnbord"]],
			["verfpotten", ["verfpot_1", "verfpot_2", "verfpot_3"]]]:
		for d: String in q[1]: staan["stip_" + d] = staan["stip_" + q[0]]
	return {
		"naam": "Het tuinhuis", "gebied": "heuvel", "geluid": "heuvel", "avond": true,
		"vloer": [_v(12, 294), _v(262, 294), _v(262, 330), _v(12, 330)],
		"staan": staan,
		"bij": {"noera_opzij": _v(100, 316), "yara_deur": _v(100, 316)},      # praat je met wie daar staat, dan sta je naast het deurtje, en niet ervoor
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return not n in ["speler", "nabil"]),
		"uitgangen": [{"id": "tuin", "naar": "tuin", "vlak": [235, 214, 35, 44], "loop": _v(250, 299), "richting": "rechts", "binnen": _v(74, 314)}],      # wie binnenkomt loopt door tot voor het huis, en blijft niet halverwege voor de tuinman staan
		"grapjes": [
			{"id": "klimop", "ding": "klimop", "vlak": [0, 182, 231, 108], "geluid": "blaadjes", "doet": [{"beeld": "klimop#ritselt", "ms": 110}, {"beeld": "klimop#dicht", "ms": 90}, {"beeld": "klimop#ritselt", "ms": 110}, {"deeltjes": "blad"}, {"beeld": "klimop#dicht", "ms": 100}]},
			# Dana springt als je op de zee tikt. Het vlak is van de hele zee, en is er pas als zij er is
			{"id": "dana", "ding": "dana", "vlak": ZEEVLAK, "geluid": "dolfijn_kek", "doet": range(6).map(func(i: int) -> Dictionary: return {"beeld": "dana#%d" % i, "ms": 130}) + [{"beeld": "dana#weg", "ms": 60}]},
			# het hele huis: uit de schoorsteen komt een wolkje. Wat erop zit (een bord, het deurtje) wint, want dat zie je onder je vinger
			{"id": "huis", "ding": "wolkje", "vlak": [48, 158, 184, 132], "geluid": "plop", "doet": range(4).map(func(i: int) -> Dictionary: return {"beeld": "rook#%d" % i, "ms": 240}) + [{"beeld": "rook#weg", "ms": 60}]},
			{"id": "deurtje", "ding": "deurtje", "vlak": [48, 252, 34, 40], "geluid": "klop", "doet": [{"schud": 1}, {"wacht": 160}, {"geluid": "klop"}, {"schud": 1}]},
			{"id": "luiken", "ding": "luiken", "vlak": [110, 250, 112, 33], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 3}]},
			{"id": "wegwijzer", "ding": "wegwijzer", "vlak": [0, 182, 44, 35], "geluid": "klop", "doet": [{"beeld": "wegwijzer#wiebel0", "ms": 150}, {"beeld": "wegwijzer#0", "ms": 80}, {"beeld": "wegwijzer#wiebel1", "ms": 150}, {"beeld": "wegwijzer#0", "ms": 80}, {"beeld": "wegwijzer#wiebel0", "ms": 130}, {"beeld": "wegwijzer#0", "ms": 80}]},
			{"id": "brievenbus", "ding": "brievenbus", "vlak": [0, 221, 41, 44], "geluid": "klep", "doet": [{"beeld": "brievenbus#klap", "ms": 120}, {"beeld": "brievenbus#dicht", "ms": 90}, {"beeld": "brievenbus#klap", "ms": 130}, {"beeld": "brievenbus#dicht", "ms": 90}]},
			# het vlak begint boven het beeld: het toneel schuift op een tablet omhoog tot het midden van het hoogste vlak, en dan blijft de lucht te zien
			{"id": "toren", "ding": "toren", "vlak": [0, -170, 40, 348], "geluid": "plop",
				"doet": [{"beeld": "toren#knipper", "ms": 200}, {"beeld": "toren#duikt", "ms": 130}, {"beeld": "toren#0", "ms": 1300}, {"beeld": "toren#duikt", "ms": 260}, {"beeld": "toren#schildpad", "ms": 100}]},
			# wat er pas later staat
			{"id": "bankje", "ding": "bankje", "vlak": [170, 287, 32, 32], "geluid": "klop", "doet": [{"schud": 1}]},
			# de plas ligt half onder het bankje, en Yasmin zwemt erin: wat je onder je vinger ziet wint. Van het bankje zelf telt daarom alleen het stuk tussen de twee zusjes
			{"id": "plas", "ding": "plas", "vlak": [152, 288, 52, 36], "geluid": "druppel", "doet": [{"beeld": "plas#1", "ms": 160}, {"beeld": "plas#2", "ms": 200}, {"beeld": "plas#0", "ms": 60}]},
			{"id": "yasmin", "ding": "yasmin", "geluid": "eend_kwak", "doet": [{"beeld": "yasmin#trappelt0", "ms": 110}, {"deeltjes": "druppel", "aantal": 4}, {"beeld": "yasmin#trappelt1", "ms": 110}, {"beeld": "yasmin#trappelt0", "ms": 110}, {"beeld": "yasmin#trappelt1", "ms": 110}, {"beeld": "yasmin#trappelt0", "ms": 110}, {"beeld": "yasmin#trappelt1", "ms": 110}]},
			{"id": "toeter", "ding": "toeter", "vlak": [226, 262, 44, 42], "geluid": "toeter_pfff", "doet": [{"beeld": "toeter#stoot0", "ms": 240}, {"deeltjes": "stof", "aantal": 3}, {"beeld": "toeter#0", "ms": 160}, {"schud": 1}]},
			{"id": "lantaarn", "ding": "lantaarn", "vlak": [86, 176, 33, 70], "geluid": "tinkel", "doet": [{"schud": 1}]},
			{"id": "kleintje", "ding": "kleintje", "vlak": [6, 270, 38, 34], "geluid": "plop", "doet": [{"beeld": "kleintje#1", "ms": 140}, {"beeld": "kleintje#krul0", "ms": 160}, {"beeld": "kleintje#krul1", "ms": 900}, {"beeld": "kleintje#krul0", "ms": 160}, {"beeld": "kleintje#0", "ms": 100}]},
			# een bord dat licht geeft leest zichzelf voor bij een tik; dat doet het verhaal
			{"id": "huisbord", "ding": "huisbord", "vlak": [48, 212, 34, 34], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "noerabord", "ding": "noerabord", "vlak": [123, 211, 35, 35], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "bankjebord", "ding": "bankjebord", "vlak": [162, 210, 33, 36], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "yarabord", "ding": "yarabord", "vlak": [199, 208, 32, 38], "geluid": "klop", "doet": [{"schud": 1}]}],
		"verstop": [_verstop("bij_het_muurtje", 30, 316), _verstop("bij_de_deur", 80, 322), _verstop("in_het_midden", 150, 326), _verstop("bij_het_paadje", 226, 328)],
	}

## De lucht erboven: nog meer plaats om groot in te schrijven.
func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Lucht.kleur(x, y - BOVEN, avond))
	if avond: for s: Array in Lucht.sterren_boven(BOVEN): punt(s[0], s[1], s[2], s[3])

func bouw() -> void:
	maat(270, 360, NUL)
	tint = Vector3(0.31, 0.37, 0.62)                          # 's nachts blauw en stil, net als op het dak
	for y in VLOER: for x in b: punt(x, y, Lucht.kleur(x, y, avond))
	if avond:
		for s: Array in Lucht.sterren(): punt(s[0], s[1], s[2], s[3])
		for s: Array in Lucht.twinkelaars(): punt(s[0], s[1], Color("#FFF8E4"), 0.4)
	beeldje("niets", "niets")
	# --- ver weg
	_twinkel()
	_los("glinster", Vector2i(0, Lucht.EINDER), _reeks(4), {"ver": true})
	_lus("glinster", range(4), 540)
	_los("toren", TOREN, {"schildpad": {}, "0": {"raam": "leeg"}, "duikt": {"raam": "duikt"}, "knipper": {"raam": "knipper"}, "luikje": {"raam": "luikje"}}, {"ver": true})
	_lus("toren", ["schildpad", "schildpad", "schildpad", "schildpad", "schildpad", "knipper"], 420)
	_los("zwerm", TOREN - Vector2i(0, 58), _reeks(8), {"ver": true})
	_lus("zwerm", range(8), 220)
	# --- Dana, de dolfijn: klein, ver weg op zee, en een keer groot. Zolang het kind haar niet kent is er niets te zien
	_straks("dana", DANA, "niets", {}, {"diep": 166 - VLOER})      # voor een bootje dat nog vaart, en achter wie er al ligt
	dingen[-1]["vlak"] = ZEEVLAK
	beeldje("dana#weg", "niets")
	for i in 6:
		beeldje("dana#%d" % i, "dana_springt", {"beeld": i})
		beeldje("dana#%d@avond" % i, "dana_springt", {"beeld": i, "nacht": true})
	for q: Array in [["hangt", 0], ["half", 16], ["kop", 34], ["plons", 80]]: beeldje("dana#" + q[0], "dana_hangt", {"zakt": q[1]})      # zo komt ze uit het water, en zo valt ze terug
	# --- de stad: los, want een bootje vaart erachter langs
	_los("stad", HOEK, {"": {}}, {"diep": -60})
	platen["stad@avond"] = _plaat("stad", {"nacht": true})
	dingen[-1]["avond"] = "stad@avond"
	_straks("trapdeur", TRAPDEUR, "trapdeur", {}, {"diep": -50})
	for i in 6: beeldje("trapdeur#%d" % i, "trapdeur", {"beeld": i})
	# --- het huis
	_los("haag", HOEK, {"": {}}, {"diep": -44})
	_los("huis", HOEK, {"0": {}, "nat": {"nat": true}}, {"diep": -40})
	_los("rook", ROOK, _reeks(4), {"diep": -39})
	beeldje("rook", "rook")
	_nog_niet()
	beeldje("rook#weg", "niets")
	dingen.append(dingen[-1].merged({"id": "wolkje", "plaat": "rook#weg", "beeld": ["rook#weg"]}, true))      # het wolkje bij een tik op het huis. Met "niets" was daar niet te tikken
	_los("deurtje", HOEK, {"dicht": {}, "open": {"open": true}}, {"diep": -37})
	_los("luiken", HOEK, {"dicht": {}, "open": {"open": true}}, {"diep": -30})
	for q: Array in [["huisbord", "huis"], ["noerabord", "noera"], ["yarabord", "yara"]]: _bord(q[0], q[1], false)
	for q: Array in [["bankjebord", "bankje"], ["lantaarnbord", "lantaarn"]]: _bord(q[0], q[1], true)
	_los("lantaarn", LANTAARN, {"uit": {}, "aan0": {"aan": true}, "aan1": {"aan": true, "zwaai": 1.0}, "aan3": {"aan": true, "zwaai": -1.0}}, {"diep": -28})
	for n: String in ["lantaarn#aan", "lantaarn#aan2"]: verschoven(n, "lantaarn#aan0", Vector2i.ZERO)
	_nog_niet()
	# --- bij het muurtje: een paal, met de wegwijzer en de brievenbus
	_los("muurtje", HOEK, {"": {}}, {"diep": -26})
	_straks("kleintje", KLEINTJE, "kleintje", {"beeld": "0"}, {"diep": -25})
	for k: String in ["0", "1", "krul0", "krul1"]: beeldje("kleintje#" + k, "kleintje", {"beeld": k})
	_los("paal", PAAL, {"": {}}, {"diep": -22})
	_los("wegwijzer", WEGWIJZER, {"0": {}, "wiebel0": {"wiebel": -1.0}, "wiebel1": {"wiebel": 1.0}}, {"diep": -20})
	_los("brievenbus", BRIEVENBUS, {"dicht": {}, "klap": {"stand": "klap"}, "open": {"stand": "open"}}, {"diep": -20})
	for q: Array in [["wegwijzerbord", "wegwijzer"], ["brievenbusbord", "brievenbus"]]: _bord(q[0], q[1], false, -19)
	# --- de klimop, over alles heen, met de nok van het puntdak eruit
	_los("klimop", HOEK, {"dicht": {}, "valt0": {"stand": "valt0"}, "valt1": {"stand": "valt1"}, "valt2": {"stand": "valt2"}}, {"diep": -10})
	verschoven("klimop#ritselt", "klimop#dicht", Vector2i(1, 0))
	_los("punt", HOEK, {"0": {}}, {"diep": -9})
	dingen[-1]["vlak"] = [Huis.VAK.position.x, Huis.VAK.position.y, Huis.VAK.size.x, Huis.VAK.size.y]
	# --- wat er pas staat als het verhaal het neerzet: tot dan is er niets te zien
	_straks("bankje", BANKJE, "bankje", {}, {"diep": BANKJE.y - VLOER - 2})
	_straks("plas", PLAS, "plas", {}, {"diep": BANKJE.y - VLOER - 1})      # op de grond: achter ieders voeten die ervoor staan
	for i in 3: beeldje("plas#%d" % i, "plas", {"beeld": i})
	_straks("yasmin", YASMIN, "yasmin", {}, {"diep": YASMIN.y - VLOER + 2})
	platen["yasmin#slaapt@avond"] = _plaat("yasmin", {"stand": "slaapt", "nacht": true})
	dingen[-1]["vlak"] = [YASMIN.x - 18, YASMIN.y - 27, 36, 34]
	dingen[-1]["ms"] = 700                                   # zo langzaam deint ze
	for k: String in ["zwemt0", "zwemt1", "trappelt0", "trappelt1", "slaapt", "duikt", "jojos", "jojo"]: beeldje("yasmin#" + k, "yasmin", {"stand": k})
	_straks("koffer", KOFFER, "koffer", {})
	_straks("cadeau", CADEAU, "cadeau", {})
	beeldje("cadeau#pakje", "cadeau")
	beeldje("cadeau#open", "cadeau", {"open": true})
	_straks("kring", KRING, "kring", {})
	beeldje("kring#leeg", "kring")
	beeldje("kring#as", "kring", {"stand": "as"})
	for i in 4: beeldje("kring#vuur%d" % i, "kring", {"stand": "vuur", "beeld": i})
	for n: String in VERF:                                    # die komen alleen 's nachts, en zijn al nachtkleurig: zie het dak
		_straks(n, VERF[n][0], "verfpot", {"kleur": VERF[n][1]})
		dingen[-1]["avond"] = "niets"
		dingen[-1]["vlak"] = [VERF[n][0].x - 17, VERF[n][0].y - 34, 33, 36]
	_straks("karretje", KARRETJE, "karretje", {})
	_los("toeter", TOETER, {"0": {}, "stoot0": {"stand": 1}, "stoot1": {"stand": 2}}, {"diep": KARRETJE.y - VLOER - 1})
	_nog_niet()
	_straks("leitje", LEITJE, "leitje", {}, {"diep": KARRETJE.y - VLOER + 1})
	for l: String in LETTERS: for i in 3: beeldje("letterlicht/%s#%d" % [l, i], "letterlicht", {"wie": l, "beeld": i})      # in de stad: het spel hangt ze op
	na_grond(_grond_erop)
	if not avond: _minder_kleuren()
	# --- 's nachts geven de borden licht
	for q: Array in [["huis", 34], ["noera", 42], ["yara", 36]]: lichtjes.append([Vector2i(Huis.BORDEN[q[0]][0], Huis.BORDEN[q[0]][1]), q[1], Palet.LICHT_D])

func _grond_erop() -> void: _plak(Grond.teken(avond), 0, 0, GROND)

## Een bord aan de dakrand of aan de paal: leeg hout, en een dat licht geeft. `straks`: het hangt er pas als het verhaal dat zegt.
func _bord(id_: String, wie: String, straks: bool, diep := -29) -> void:
	_los(id_, Vector2i(Huis.BORDEN[wie][0], Huis.BORDEN[wie][1]), {"": {"wie": wie}, "licht": {"wie": wie, "licht": true}}, {"model": "bord", "diep": diep})
	if straks: _nog_niet()

## Het ding dat het laatst is neergezet is er nog niet.
func _nog_niet() -> void: dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)

# ------------------------------------------------------------------ dingen neerzetten (zoals plekken/dak/plek.gd)

static func _reeks(n: int) -> Dictionary:
	var uit := {}
	for i in n: uit[str(i)] = {"beeld": i}
	return uit

## Een los ding op pixel `px`, met al zijn beeldjes: {naam: instellingen}; het eerste staat er. De platen heten "<id>#<naam>", of "<id>" zonder naam.
## `diep`: sorteer hem alsof hij `diep` rijen voor de rij VLOER staat, in plaats van op zijn voetpunt.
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
	_nog_niet()

## De sterren die twinkelen. 's Nachts wijst "avond" de ster aan, in plaats van het eerste beeldje; op een ander beeldje is hij even weg. Overdag is er niets te zien.
func _twinkel() -> void:
	beeldje("ster#klein", "ster")
	beeldje("ster#weg", "niets")
	for s: Array in Lucht.twinkelaars():
		var i := dingen.size()
		var rij: Array = range(8 + i % 5).map(func(k: int) -> String: return "ster#weg" if k == 3 + i % 4 else "niets")
		dingen.append({"id": "ster_%d" % i, "plaat": "niets", "avond": "ster#klein", "x": voxel(s[0], s[1]).x, "z": voxel(s[0], s[1]).y, "y": 0, "d": 0, "ver": true,
			"beeld": rij, "ms": 370 + 53 * (i % 6), "lus": true})

# ------------------------------------------------------------------ de kleuren

## Alle losse platen samen mogen 256 kleuren hebben (kern/teken.gd). Bijna gelijke tinten worden daarom hier al een, en let dan op de lampen: in het spel brandt 's nachts alles wat precies
## de kleur van een lamp heeft (avond.gdshader, GLOEI), en een gele plank mag niet toevallig licht geven. Zo gaat het ook op het dak.
const LAMPEN: Array = [[255, 237, 179], [247, 228, 165], [209, 188, 150], [255, 235, 170], [255, 215, 135], [247, 204, 118], [209, 168, 107], [255, 210, 122], [255, 182, 101], [247, 169, 81],
	[209, 139, 74], [255, 174, 84], [255, 243, 207], [239, 224, 196]]
const HOOGSTENS := 224                 ## zoveel dekkende kleuren; de rest is voor gloed, rook en druppels

static func _is_lamp(k: Color, ruim := 6) -> bool:
	return LAMPEN.any(func(l: Array) -> bool: return maxi(absi(k.r8 - l[0]), maxi(absi(k.g8 - l[1]), absi(k.b8 - l[2]))) < ruim)

static func _geeft_licht(naam: String) -> bool: return naam.ends_with("#licht") or LICHT.any(func(l: String) -> bool: return naam.begins_with(l))

func _minder_kleuren() -> void:
	var tel := {}
	var vast := {Huis.Dak.BORD: true, Huis.Dak.LEI: true}      # deze blijven precies zoals ze zijn: het lege hout, het leitje, en wat licht geeft
	for n: String in platen:
		var licht := _geeft_licht(n)
		var img: Image = platen[n].img
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a < 1.0: continue
				if licht and _is_lamp(c, 2): vast[c] = true
				tel[c] = tel.get(c, 0) + 1
	var rij: Array = tel.keys()
	rij.sort_custom(func(a: Color, c: Color) -> bool: return tel[a] > tel[c] if tel[a] != tel[c] else a.to_rgba32() < c.to_rgba32())
	if OS.get_environment("BAK_PRAAT") != "": print("kleuren van alle dingen: %d" % rij.size())
	var wordt := {}
	var grens := 8.0
	while true:
		var over: Array = vast.keys()
		wordt.clear()
		for c: Color in rij:
			if vast.has(c): continue
			var k := Color8(c.r8, c.g8 - 8, c.b8 - 16) if _is_lamp(c) else c
			var beste := INF
			for q: Color in over:
				if vast.has(q): continue
				var af := 2.0 * pow(k.r8 - q.r8, 2.0) + 3.0 * pow(k.g8 - q.g8, 2.0) + pow(k.b8 - q.b8, 2.0)
				if af < beste:
					beste = af
					wordt[c] = q
			if beste > grens:
				over.append(k)
				wordt[c] = k
		if over.size() <= HOOGSTENS: break
		grens *= 1.25
	if OS.get_environment("BAK_PRAAT") != "": print("kleuren samengevoegd tot %d, grens %.0f" % [wordt.values().size(), grens])
	for n: String in platen:
		var licht := _geeft_licht(n)
		var img: Image = platen[n].img
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a < 1.0: continue
				if wordt.has(c): img.set_pixel(x, y, wordt[c])
				elif not licht and _is_lamp(c, 2): img.set_pixel(x, y, Color8(c.r8, c.g8 - 8, c.b8 - 16))      # een ding dat toevallig precies zo geel is als een lamp
