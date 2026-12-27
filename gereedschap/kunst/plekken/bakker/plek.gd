# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Voor de bakker (verhaal 5, hoofdstukje 1), recht van voren: een stukje plein van dichtbij. In het midden een breed luik met een toonbank eronder, links een deur, bol en bruin als een brood, met een haak erboven, en
## rechts een laag muurtje met de zee en de toren erachter. Daar staat Nabil, als eerste in de rij. Boven een schoorsteen met rook in ringen.
## Hier is het dag. De nacht, en hoe het langzaam licht wordt, doet het spel: spel/plekken/bakker/dageraad.gd.
## Waar alles staat: maten.gd. De punten die het verhaal nodig heeft: spel/plekken/bakker/bakker.json (test_bakker.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Achter := preload("achter.gd")
const NUL := M.NUL

## Een plek op de grond in voxels, van een pixel.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

## Wie waar staat: [x, y, kijkt], en soms hoe hoog. De bakker staat achter de toonbank met haar vleugels over het blad: ze komt dus net voor de toonbank, en achter wat erop staat, en haar punt is hoog genoeg voor
## de achterrand van het blad (zoals de wasbeer in het winkeltje). Slaapt ze, dan staat ze van opzij op het blad.
const STAAN := {
	"speler": [128, 313, 0], "maatje": [82, 314, 0], "deur": [70, 292, 2],
	"bakker": [M.BAKKER.x, M.GROND + 1.5, 0, (M.GROND + 1.5 - M.BAKKER.y) / 2.0], "bakker_slaapt": [M.SLAAPT.x, M.GROND + 1.5, 0, (M.GROND + 1.5 - M.SLAAPT.y) / 2.0],
	"nabil": [235, 302, 3], "nabil_brood": [206, 290, 3],
	"stip_links": [82, 314, 2], "stip_midden": [82, 314, 1], "stip_rechts": [176, 314, 1], "stip_deur": [100, 306, 2],
}
## Wat links hangt of staat wijst Stip aan vanaf haar eigen plaats, wat rechts staat vanaf de andere kant van jou.
const WIJST := {"luik": "midden", "toonbank": "midden", "streep": "midden", "bakkerbord": "midden", "brood": "midden", "zwartbrood": "midden", "bakker": "midden", "haak": "deur", "schoorsteen": "midden", "meelzak": "rechts", "toren": "rechts", "mand": "links", "nabil": "midden"}
const BIJ := {"bakker": "speler", "bakker_slaapt": "speler", "nabil": "speler", "nabil_brood": "speler"}
## En tikt het op een ding waar het verhaal op wacht, dan loopt het hierheen.
const ERBIJ := {"luik": "speler", "toonbank": "speler", "streep": "speler", "bakkerbord": "speler", "brood": "speler", "zwartbrood": "speler", "meelzak": "speler", "mand": "speler", "deur": "deur", "haak": "deur"}

static func _waar(q: Variant) -> Array: return _v(STAAN[q][0], STAAN[q][1]) if q is String else _v(q[0], q[1])

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	for n: String in WIJST: staan["stip_" + n] = staan["stip_" + WIJST[n]]
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	var schud := [{"schud": 1}]
	var b := M.BORD
	return {
		"naam": "Voor de bakker", "gebied": "stad", "geluid": "bakker",
		"vloer": [[8, 264], [262, 264], [262, 318], [8, 318]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "bij": bij,
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"),
		# de bakkerij is door de bolle deur. Die is in hoofdstukje 21 dicht: dan is een tik erop er een op de deur zelf
		"uitgangen": [{"id": "brug", "naar": "brug", "vlak": [0, 266, 36, 54], "loop": _v(16, 300), "richting": "links", "binnen": _v(62, 306), "buiten": _v(-30, 306)},
			{"id": "bakkerij", "naar": "bakkerij", "vlak": [M.DEUR.position.x, M.DEUR.position.y, M.DEUR.size.x, M.DEUR.size.y], "loop": _v(M.DEUR.get_center().x + 6, 276), "richting": "deur", "binnen": _waar("deur")}],
		"grapjes": [
			{"id": "toren", "ding": "toren", "vlak": [226, 104, 38, 61], "geluid": "plop",
				"doet": [{"beeld": "toren#duikt", "ms": 130}, {"beeld": "toren#0", "ms": 1300}, {"beeld": "toren#duikt", "ms": 260}, {"beeld": "toren#schildpad", "ms": 100}]},
			{"id": "schoorsteen", "ding": "rook", "vlak": [142, 0, 40, 68], "geluid": "rook_plof",
				"doet": [{"beeld": "rook#vlinder0", "ms": 200}, {"beeld": "rook#vlinder1", "ms": 170}, {"beeld": "rook#vlinder2", "ms": 150}, {"beeld": "rook#vlinder3", "ms": 170}, {"beeld": "rook#vlinder4", "ms": 150}, {"beeld": "rook#vlinder5", "ms": 170}, {"beeld": "rook#zwart0", "ms": 100}]},
			{"id": "luik", "ding": "luik", "vlak": [M.OPENING.position.x, M.OPENING.position.y - 28, M.OPENING.size.x, M.TOP - M.OPENING.position.y + 28], "geluid": "klop", "doet": schud},
			{"id": "toonbank", "ding": "toonbank", "vlak": [M.BANK.x, M.TOP, M.BANK.y - M.BANK.x, M.GROND - M.TOP], "geluid": "klop", "doet": schud},
			{"id": "streep", "ding": "streep", "vlak": [M.OPENING.get_center().x - 52, M.GROND + 4, 104, 40], "geluid": "klop", "doet": [{"beeld": "streep#zwak", "ms": 120}, {"beeld": "streep", "ms": 140}, {"beeld": "streep#zwak", "ms": 120}, {"beeld": "streep", "ms": 100}]},
			{"id": "bakkerbord", "ding": "bakkerbord", "vlak": [b.x - 27, b.y - 43, 54, 43], "geluid": "klop", "doet": schud},
			{"id": "zwartbrood", "ding": "zwartbrood", "vlak": [M.BROOD.x - 25, M.BROOD.y - 30, 54, 44], "geluid": "blub", "doet": schud},
			{"id": "brood", "ding": "brood", "vlak": [82, 149, 60, 66], "geluid": "klop", "doet": schud},
			{"id": "meelzak", "ding": "meelzak", "vlak": [M.MEEL.x - 18, M.MEEL.y - 44, 37, 44], "geluid": "meel_pof",
				"doet": [{"beeld": "meelzak#pof1", "ms": 130}, {"beeld": "meelzak#pof2", "ms": 420}, {"beeld": "meelzak", "ms": 100}]},
			{"id": "mand", "ding": "mand", "vlak": [M.MAND.x - 23, M.MAND.y - 42, 46, 43], "geluid": "krak", "doet": schud},
			{"id": "haak", "ding": "haak", "vlak": [12, 88, 54, 62], "geluid": "klop", "doet": schud},
			{"id": "deur", "ding": "deur", "vlak": [M.DEUR.position.x, M.DEUR.position.y, M.DEUR.size.x, M.DEUR.size.y], "geluid": "korst_kraakt",
				"doet": [{"beeld": "deur#kraak0", "ms": 130}, {"beeld": "deur#kraak1", "ms": 130}, {"beeld": "deur#kraak0", "ms": 130}, {"beeld": "deur#dicht", "ms": 100}]}],
		"verstop": [_verstop("bij_de_deur", 74, 270), _verstop("bij_de_toonbank", 150, 270), _verstop("voor_links", 76, 330), _verstop("voor_midden", 140, 330)],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Achter.lucht(x, y - BOVEN))
	wolk(70, BOVEN - 50, 40, 5)

func bouw() -> void:
	maat(270, 360, NUL)
	for y in range(0, M.EINDER + 1): for x in b: punt(x, y, Achter.lucht(x, y))
	wolk(62, 40, 40, 4)
	_plak(Achter.teken(_schaduw), 0, 0)
	vooraan("pot", 12, 389)
	beeldje("niets", "niets")
	# --- ver weg, en boven
	_los("toren", M.TOREN, {"schildpad": {}, "0": {"raam": "leeg"}, "duikt": {"raam": "duikt"}, "knipper": {"raam": "knipper"}}, {"ver": true})
	_lus("toren", ["schildpad", "schildpad", "schildpad", "schildpad", "schildpad", "knipper"], 420)
	_los("zwerm", M.TOREN - Vector2i(0, 58), _reeks(8), {"ver": true})
	_lus("zwerm", range(8), 220)
	_los("schoorsteen", Vector2i(M.PIJP.get_center().x, M.PIJP.end.y), {"": {}}, {"ver": true})
	var rook := {}
	for i in 6: rook["zwart%d" % i] = {"beeld": i}
	for i in 6: rook["wit%d" % i] = {"beeld": i, "kleur": "wit"}
	for i in 6: rook["vlinder%d" % i] = {"vlinder": i}
	for i in 6: rook["wvlinder%d" % i] = {"vlinder": i, "kleur": "wit"}
	_los("rook", Vector2i(M.PIJP.get_center().x, M.PIJP.position.y), rook, {"ver": true})
	_lus("rook", range(6).map(func(i: int) -> String: return "zwart%d" % i), 260)
	# --- achter de toonbank
	_los("binnenplank", Vector2i(M.OPENING.get_center().x, M.ACHTERPLANK), {"zwart": {"wat": "zwart"}, "goud": {}}, {"ver": true})
	_straks("bolletje", M.BOL, "bolletje", {"": {}, "rol1": {"draai": 1}, "rol2": {"draai": 2}, "rol3": {"draai": 3}, "plat": {"plat": true}}, {"diep": 128, "ms": 70})
	verschoven("bolletje#op_haar_kop", "bolletje", M.KOP - M.BOL)
	_los("luik", Vector2i(M.OPENING.get_center().x, M.TOP), {"kier": {}, "klop0": {"stand": "klop0"}, "klop1": {"stand": "klop1"}, "half": {"stand": "half"}, "open": {"stand": "open"}}, {"diep": M.GROND - M.TOP - 2, "ms": 90})
	_los("deur", Vector2i(M.DEUR.get_center().x, M.GROND), {"dicht": {}, "kraak0": {"stand": "kraak0"}, "kraak1": {"stand": "kraak1"}, "kier": {"stand": "kier"}, "open": {"stand": "open"}}, {"ver": true})
	_los("haak", M.HAAK, {"": {}}, {"ver": true})
	_straks("haakbord", M.HANGT, "bakkerbord", {"": {"haak": true}, "licht": {"haak": true, "licht": true}}, {"ver": true})
	_straks("warmte", Vector2i(M.DEUR.get_center().x, M.GROND), "warmte", _reeks(4), {"diep": 8, "ms": 150})
	# --- de toonbank, en wat erop staat
	_los("toonbank", Vector2i((M.BANK.x + M.BANK.y) / 2, M.GROND), {"": {}})
	_los("streep", Vector2i(M.OPENING.get_center().x, M.GROND), {"": {}, "zwak": {"zwak": true}}, {"diep": 1})
	_straks("likstreep", Vector2i(172, 218), "likstreep", {"": {}}, {"diep": M.GROND + 1 - 218})
	_op("meelzak", M.MEEL, {"": {}, "pof1": {"pof": 1}, "pof2": {"pof": 2}})
	_op("bakkerbord", M.BORD, {"": {}, "licht": {"licht": true}}, 1, {}, true)
	_op("zwartbrood", M.BROOD, {"heel": {}, "hap": {"stand": "hap"}, "vinger": {"stand": "vinger"}}, 1, {}, true)
	_op("brood", M.BROOD, {"kaal0": {"damp": 1}, "kaal1": {"damp": 2}, "vlag0": {"vlag": true, "damp": 1}, "vlag1": {"vlag": true, "damp": 2}, "hap": {"vlag": true, "hap": true}}, 2, {"ms": 420}, true)
	_op("toonbankbrood", Vector2i(166, M.RAND), {"": {}}, 3, {}, true)
	_straks("mand", M.MAND, "mand", {"": {}})
	for d in dingen: if ERBIJ.has(d.id): d["loop"] = _waar(ERBIJ[d.id])
	_bezet()

## Waar niemand kan lopen: vlak voor de toonbank, en waar de mand staat.
func _bezet() -> void:
	for x in range(72, 240, 9):
		var w := voxel(x, 263)
		blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])

## Zachte schaduwen op de grond: langs de gevel, en onder de toonbank. De zon komt rechts achter het muurtje op.
func _schaduw(x: int, y: int) -> float:
	if x >= M.BANK.x - 8 and x < M.BANK.y - 4 and y < M.GROND + 9: return 2.2
	if y < M.GROND + 5: return 1.6
	return 0.4

# ------------------------------------------------------------------ dingen neerzetten

## Iets op het blad van de toonbank: `erop` is hoe ver vooraan het daar staat. `straks`: het is er nog niet.
func _op(id_: String, px: Vector2i, beelden: Dictionary, erop := 0, op := {}, straks := false) -> void:
	_los(id_, px, beelden, op.merged({"diep": M.GROND + 3 + erop - px.y}))
	if straks: dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)

static func _reeks(n: int) -> Dictionary:
	var uit := {}
	for i in n: uit[str(i)] = {"beeld": i}
	return uit

## Een los ding op pixel `px`, met al zijn beeldjes: {naam: instellingen}; het eerste staat er. De platen heten "<id>#<naam>", of "<id>" zonder naam.
## `diep`: sorteer hem alsof hij zoveel rijen dichterbij staat.
func _los(id_: String, px: Vector2i, beelden: Dictionary, op := {}) -> void:
	var namen: Array = beelden.keys().map(func(n: String) -> String: return id_ if n == "" else id_ + "#" + n)
	for i in namen.size(): beeldje(namen[i], op.get("model", id_), beelden.values()[i])
	var w := voxel(px.x, px.y)
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op.get("diep", 0), "ver": op.get("ver", false), "beeld": [namen[0]], "ms": op.get("ms", 200), "lus": false})

## Laat een ding uit zichzelf bewegen: de beeldjes `rij` om de beurt.
func _lus(id_: String, rij: Array, ms: int) -> void:
	for d in dingen:
		if d.id == id_: d.merge({"beeld": rij.map(func(k: Variant) -> String: return "%s#%s" % [id_, k]), "ms": ms, "lus": true}, true)

## Een ding dat er nog niet is: zijn plek staat klaar, en met r.beeld("<id>", "<id>#...") verschijnt het.
func _straks(id_: String, px: Vector2i, model: String, beelden: Dictionary, op := {}) -> void:
	_los(id_, px, beelden, op.merged({"model": model}))
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
