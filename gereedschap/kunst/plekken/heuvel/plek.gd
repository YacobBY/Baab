# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De heuvel boven de stad, in de ochtend, recht van voren gezien: de muur van de moerbeituin met zijn groene deur, een glazen kas tegen de muur, en rechts het pad naar beneden. Van achter
## naar voren: de lucht, de zee, de vuurtoren en de stad, de rand van de heuvel, de muur met alles wat eraan staat, en de grond met het karretje van de toeter.
## De punten die het verhaal nodig heeft staan in spel/plekken/heuvel/heuvel.json: verschuif je hier iets, kijk die dan ook na (test_heuvel.gd).
const Spul := preload("res://beeld1/tuinspul.gd")
const Lucht := preload("lucht.gd")
const Stadje := preload("stad.gd")
const Muur := preload("muur.gd")
const Grond := preload("grond.gd")

const NUL := Vector2i(135, 262)                  ## de pixel van voxel (0, 0, 0): het midden van de grond, tegen de voet van de muur
# waar alles staat: het voetpunt, in pixels van het beeld
const DEUR := Vector2i(42, NUL.y)
const BORD := Vector2i(42, 186)
const KAS := Vector2i(138, 233)
const TAK := Vector2i(192, 158)
const TOREN := Vector2i(240, 198)
const KAR := Vector2i(202, 318)
const KLEINTJE := Vector2i(93, 159)
static var VOORAAN: Array = _v(140, 316)         ## hier staat jouw dier: voor de zusjes, naast het leitje. Ook als het ergens naar kijkt of met iemand praat
static var BIJ_DE_DEUR: Array = _v(52, 316)      ## en hier als het om de tuindeur gaat, of om de tuinman: eronder, niet ervoor

## Een plek op de vloer in voxels, van een pixel. Alles hieronder is in pixels opgeschreven: dat leest makkelijker, want de muur is recht van voren.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _sta(px: float, py: float, kijkt: int) -> Array: return _v(px, py) + [kijkt]
static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

func gegevens() -> Dictionary:
	return {
		"naam": "De heuvel", "gebied": "stad", "geluid": "heuvel",
		# Niemand komt lager dan rij 320: op een kleine tablet begint daar de balk, en zo blijft bovenin de bes te zien.
		"vloer": [_v(8, 263), _v(262, 263), _v(262, 320), _v(8, 320)],
		# De zusjes staan bij de muur, tegen elkaar aan; jij en Stip ervoor, zo ver dat je alle gezichten ziet. De kant van de deur blijft vrij voor de tuinman.
		# Een vierde getal (hoe hoog iemand staat) zegt ook: hier komt het kind niet lopend. Achter het karretje past alleen Rana. Knijpt ze in de bal, dan staat ze ernaast: haar kop is
		# dan te zien. Wijst Stip de tuindeur aan, dan staat ze eronder, en niet waar jij straks staat
		"staan": {"speler": VOORAAN + [0], "maatje": _sta(98, 316, 0), "kade": _sta(238, 298, 3), "tuin": BIJ_DE_DEUR + [0],
			"kasraam": VOORAAN + [2], "tak": VOORAAN + [2], "tuindeur": BIJ_DE_DEUR + [2], "toeter": VOORAAN + [0],
			"noera_muur": _sta(104, 270, 0), "yara_muur": _sta(130, 270, 0), "rana_muur": _sta(156, 270, 3), "rana_karretje": _sta(225, 316, 3) + [0], "rana_toeter": _sta(240, 300, 3), "rana_deur": _sta(66, 284, 2), "tuinman": _sta(35, 272, 0),
			"stip_kasraam": _sta(98, 316, 1), "stip_tak": _sta(98, 316, 1), "stip_tuindeur": _sta(52, 316, 2), "stip_karretje": _sta(98, 316, 0), "stip_toeter": _sta(246, 302, 3), "stip_kade": _sta(246, 302, 0)},
		"eigen_zit": ["maatje", "tuin", "kasraam", "tak", "tuindeur", "toeter", "noera_muur", "yara_muur", "rana_muur", "rana_karretje", "rana_toeter", "rana_deur", "tuinman", "stip_kasraam", "stip_tak", "stip_tuindeur", "stip_karretje", "stip_toeter", "stip_kade"],
		# wie met een van hen praat blijft vooraan staan: daar bedekt hij niemand
		"bij": {"noera_muur": VOORAAN, "yara_muur": VOORAAN, "rana_muur": VOORAAN, "rana_karretje": VOORAAN, "tuinman": BIJ_DE_DEUR},
		# binnen = zo ver loop je door als je van de kade komt. Halverwege stond je voor het leitje
		"uitgangen": [{"id": "kade", "naar": "kade", "vlak": [234, 206, 36, 62], "loop": _v(244, 282), "richting": "rechts", "binnen": VOORAAN},
			# langs de muur, en dan achter de tuinman langs de deur in (buiten = daar ben je weg): zo loopt er niemand voor zijn glazen thee, en ook niet over zijn hoed
			{"id": "tuin", "naar": "tuin", "vlak": [12, 192, 60, 70], "loop": _v(84, 268), "richting": "achter", "buiten": _v(38, 259)}],
		"grapjes": [
			# het vlak loopt door tot boven in de lucht: het toneel schuift op een tablet omhoog tot het midden van het hoogste vlak, en dan blijven de toren en de bes te zien
			{"id": "toren", "ding": "toren", "vlak": [214, 4, 48, 192], "geluid": "plop",
				"doet": [{"beeld": "toren#duikt", "ms": 130}, {"beeld": "toren#0", "ms": 1300}, {"beeld": "toren#duikt", "ms": 260}, {"beeld": "toren#schildpad", "ms": 100}]},
			{"id": "tuindeur", "ding": "tuindeur", "vlak": [12, 192, 60, 70], "geluid": "poort_dicht",
				"doet": [{"beeld": "tuindeur#rammel", "ms": 90}, {"beeld": "tuindeur#dicht", "ms": 90}, {"beeld": "tuindeur#rammel", "ms": 90}, {"beeld": "tuindeur#dicht", "ms": 200}, {"beeld": "tuindeur#rammel", "ms": 90}, {"beeld": "tuindeur#dicht", "ms": 100}]},
			{"id": "tuindeurbord", "ding": "tuindeurbord", "vlak": [12, 144, 60, 42], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof"}]},
			{"id": "kasraam", "ding": "kasraam", "vlak": [104, 174, 68, 58], "geluid": "klop", "doet": [{"beeld": "kasraam#schaduw0", "ms": 420}, {"beeld": "kasraam#schaduw1", "ms": 420}, {"beeld": "kasraam#schaduw0", "ms": 420}, {"beeld": "kasraam#wit", "ms": 100}]},
			# alleen schudden: zo klopt het ook als de dikke bes er al uit is. Laat het verhaal de bes wiebelen, dan met tak#wiebel en lus
			{"id": "tak", "ding": "tak", "vlak": [114, 92, 64, 54], "geluid": "blaadjes", "doet": [{"schud": 2, "ms": 420}, {"deeltjes": "blad", "aantal": 4}, {"schud": 1}]},
			{"id": "kleintje", "ding": "kleintje", "vlak": [77, 124, 32, 36], "geluid": "plop",
				"doet": [{"beeld": "kleintje#krul0", "ms": 220}, {"beeld": "kleintje#krul1", "ms": 1100}, {"beeld": "kleintje#krul0", "ms": 260}, {"beeld": "kleintje#0", "ms": 100}]},
			{"id": "toeter", "ding": "toeter", "vlak": [176, 224, 52, 92], "geluid": "toeter_pfff", "doet": [{"beeld": "toeter#stoot0", "ms": 240}, {"deeltjes": "stof", "aantal": 3}, {"beeld": "toeter#0", "ms": 160}, {"schud": 1}]}],
		"verstop": [_verstop("bij_de_deur", 84, 292), _verstop("bij_de_kas", 130, 288), _verstop("voor_links", 50, 336), _verstop("voor_midden", 130, 336)],
	}

func bouw() -> void:
	maat(270, 360, NUL)
	_achtergrond()
	beeldje("niets", "niets")
	_los("glinster", Vector2i(Lucht.VAN, Lucht.EINDER), _reeks(4), {"ver": true})
	_lus("glinster", range(4), 560)
	_los("toren", TOREN, {"schildpad": {}, "0": {"raam": "leeg"}, "duikt": {"raam": "duikt"}, "knipper": {"raam": "knipper"}}, {"ver": true})
	_lus("toren", ["schildpad", "schildpad", "schildpad", "schildpad", "schildpad", "knipper"], 420)
	_los("zwerm", TOREN - Vector2i(0, 58), _reeks(8), {"ver": true})
	_lus("zwerm", range(8), 220)
	_los("tuindeur", DEUR, {"dicht": {}, "rammel": {"stand": "rammel"}, "kier": {"stand": "kier"}, "open": {"stand": "open"}}, {"ver": true})
	_los("tuindeurbord", BORD, {"": {}, "licht": {"licht": true}}, {"ver": true})
	_los("kasraam", KAS, {"wit": {}, "schaduw0": {"schaduw": 1}, "schaduw1": {"schaduw": 2}}, {"ver": true, "ms": 900})      # met lus loopt de schaduw rustig heen en weer
	_los("tak", TAK, {"0": {}, "wiebel0": {"wiebel": -1}, "wiebel1": {"wiebel": 1}, "zonder": {"zonder": true}}, {"ver": true, "ms": 260})
	_vlinder()
	_straks_reeks("bes", TAK + Vector2i(-27, -29), {"": {}, "spat0": {"spat": 0}, "spat1": {"spat": 1}, "spat2": {"spat": 2}, "vlek": {"spat": 3}})
	dingen[-1].merge({"ver": false, "d": 200}, true)          # valt hij, dan valt hij voor alles langs
	_straks_reeks("kleintje", KLEINTJE, {"0": {"beeld": "0"}, "krul0": {"beeld": "krul0"}, "krul1": {"beeld": "krul1"}})
	_los("karretje", KAR, {"": {}})
	_los("toeter", KAR + Spul.KAR_TOETER, {"0": {}, "stoot0": {"stand": 1}, "stoot1": {"stand": 2}}, {"d": 18})
	_los("leitje", KAR + Spul.KAR_LEI, {"": {}}, {"d": 8})
	for d in dingen:
		if d.id in ["toren", "kasraam", "tak", "toeter", "kleintje"]: d["loop"] = VOORAAN
		elif d.id in ["tuindeur", "tuindeurbord"]: d["loop"] = BIJ_DE_DEUR
	for x in range(180, 230, 11):                             # door het karretje heen lopen kan niet
		var w := voxel(x, KAR.y - 2)
		blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Lucht.kleur(x, y - BOVEN))
	wolk(196, BOVEN - 34, 46, 5)
	wolk(52, BOVEN - 66, 36, 12)

func _achtergrond() -> void:
	for y in range(0, 214): for x in b: punt(x, y, Lucht.kleur(x, y))
	wolk(66, 74, 56, 4)
	wolk(140, 44, 34, 9)
	wolk(18, 104, 30, 6)
	_plak(Stadje.teken(), 0, Stadje.BOVENRIJ)
	_plak(Muur.teken(), 0, 0)
	_plak(Grond.teken(_schaduw), 0, 0)
	vooraan("pol", 34, 362, {"zaad": 3, "bloemen": 6})
	vooraan("pol", 246, 364, {"zaad": 8, "kant": -1.0, "bloemen": 5})

## Zachte schaduwen op de grond: langs de voet van de muur, en onder het karretje. De zon staat rechts, dus ze vallen naar links.
func _schaduw(x: int, y: int) -> float:
	if x < 197 and y < NUL.y + 3 + (2 if x > 84 and x < 188 else 0) and y >= NUL.y: return 0.8
	var q := Vector2((x + 0.5 - KAR.x + 7) / 39.0, (y + 0.5 - KAR.y + 1) / 5.5)
	return 0.75 if q.length() < 1.0 else 0.0

# ------------------------------------------------------------------ dingen neerzetten

static func _reeks(n: int) -> Dictionary:
	var uit := {}
	for i in n: uit[str(i)] = {"beeld": i}
	return uit

## Een los ding op pixel `px`, met al zijn beeldjes: {naam: instellingen}; het eerste staat er. De platen heten "<id>#<naam>", of "<id>" zonder naam.
## `d`: sorteer hem alsof hij `d` rijen dichterbij staat.
func _los(id_: String, px: Vector2i, beelden: Dictionary, op := {}) -> void:
	var namen: Array = beelden.keys().map(func(n: String) -> String: return id_ if n == "" else id_ + "#" + n)
	for i in namen.size(): beeldje(namen[i], op.get("model", id_), beelden.values()[i])
	var w := voxel(px.x, px.y)
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": [namen[0]], "ms": op.get("ms", 200), "lus": false})

## Het vlindertje fladdert zijn rondje om de jasmijn, en gaat er even op zitten: steeds dezelfde twee beeldjes, een stukje verder.
func _vlinder() -> void:
	_los("vlinder", Vector2i(203, 176), {"0": {}, "1": {"beeld": 1}}, {"ver": true})
	var rij: Array = []
	for i in 26:
		var t := TAU * i / 26.0
		var q := Vector2(sin(t) * 11.0 - 2.0, sin(t * 2.0) * 13.0 - 6.0 + (2.0 if i % 2 else 0.0)).round()
		verschoven("vlinder#v%d" % i, "vlinder#%d" % (i % 2), Vector2i(q))
		rij.append("v%d" % i)
	for i in 10: rij.append("v0" if i % 5 else "z")          # zitten: zijn vleugels gaan af en toe dicht
	verschoven("vlinder#z", "vlinder#1", Vector2i(-2, -6))
	_lus("vlinder", rij, 150)

## Laat een ding uit zichzelf bewegen: de beeldjes `rij` om de beurt.
func _lus(id_: String, rij: Array, ms: int) -> void:
	for d in dingen:
		if d.id == id_: d.merge({"beeld": rij.map(func(k: Variant) -> String: return "%s#%s" % [id_, k]), "ms": ms, "lus": true}, true)

## Een ding dat er nog niet is: zijn plek staat klaar, en met zet_beeld("<id>", "<id>") verschijnt het.
func _straks(id_: String, px: Vector2i, model: String, p: Dictionary) -> void: _straks_reeks(id_, px, {"": p}, model)
func _straks_reeks(id_: String, px: Vector2i, beelden: Dictionary, model := "") -> void:
	_los(id_, px, beelden, {"model": model if model != "" else id_, "ver": true})
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
