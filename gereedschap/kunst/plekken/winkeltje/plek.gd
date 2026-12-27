# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het winkeltje op het strand (verhaal 4, hoofdstukje 3), recht van voren, in de schaduw van een doek. Over de hele breedte een toonbank, met de wasbeer erachter. Erop, van links naar rechts: de emmer met sop, de
## ijskar met haar bord, de toeter, en de knikkerbaan tegen de muur. Erachter vijf potten op een plank, erboven het bord van het winkeltje, en rechtsboven een raam: daar zie je het strand. Vooraan links de krukken
## van de beer; rechts blijft plaats voor het grote ijsje.
## Waar alles staat: maten.gd. De punten die het verhaal nodig heeft: spel/plekken/winkeltje/winkeltje.json (test_winkeltje.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Achter := preload("achter.gd")
const Baan := preload("baan.gd")
const NUL := M.NUL

## Een plek op de grond in voxels, van een pixel.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

## Wie waar staat: [x, y, kijkt], en soms hoe hoog. De wasbeer staat achter de toonbank met haar poten over het blad: ze komt dus net voor de toonbank, en achter wat erop staat, en haar punt is hoog genoeg voor de bovenrand (zoals de leeuw achter zijn balie). De beer zit op een kruk of op twee: (0, 0) van zijn plaat is de zitting.
const STAAN := {
	"speler": [158, 313, 0], "maatje": [112, 314, 0], "grootijs": [138, 313, 0],
	"wasbeer": [M.WASBEER.x, M.GROND + 1.5, 0, (M.GROND + 1.5 - M.WASBEER.y) / 2.0], "beer": [54, 281, 0], "beer_twee": [45, 281, 0],
	"zayn": [249.6, 142.4, 0, 0, 130], "zayn_zit": [249.6, 139.4, 0, 0, 130],      # hij hangt voor de goot, en zit op het lichtje van Zaaj
	"stip_links": [112, 314, 2], "stip_rechts": [212, 313, 1], "stip_kruk": [M.KRUK.x, M.KRUK.y + 1, 0, M.ZIT / 2.0], "stip_beer": [112, 314, 3], "stip_grootijs": [184, 315, 0],
}
## Wat links hangt of staat wijst Stip aan vanaf haar eigen plaats, wat rechts staat vanaf de andere kant van jou.
const WIJST := {"ijskar": "links", "winkelbord": "links", "pot_kersen": "links", "pot_olijven": "links", "pot_suiker": "links", "voor_banaan": "links", "voor_amandel": "links", "emmer": "links", "wasbeer": "links",
	"knikkerbaan": "rechts", "toeter": "rechts", "raam": "rechts", "leitje": "links"}
const BIJ := {"wasbeer": "speler", "beer": "speler", "beer_twee": "speler"}
## En tikt het op een ding waar het verhaal op wacht, dan loopt het hierheen.
const ERBIJ := {"ijskar": "speler", "winkelbord": "speler", "knikkerbaan": "speler", "toeter": "speler", "pot_kersen": "speler", "pot_olijven": "speler", "pot_suiker": "speler", "pot_banaan": "speler", "pot_amandel": "speler",
	"voor_banaan": "speler", "voor_amandel": "speler", "emmer": "speler", "kruk": "speler", "leitje": "speler", "grootijs": "grootijs", "jouwijs": "speler"}

static func _waar(q: Variant) -> Array: return _v(STAAN[q][0], STAAN[q][1]) if q is String else _v(q[0], q[1])

static func _potgrap(wat: String) -> Dictionary:
	var q: Array = M.POTTEN[wat]
	var doet := [{"beeld": "pot_%s#op" % wat, "ms": 260}, {"beeld": "pot_" + wat, "ms": 110}, {"beeld": "pot_%s#op" % wat, "ms": 160}, {"beeld": "pot_" + wat, "ms": 100}]
	return {"id": "pot_" + wat, "ding": "pot_" + wat, "vlak": [q[0] - q[1] / 2 + 0.5, 127.6, q[1] - 1, 36], "geluid": "klop", "doet": doet}

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	for n: String in WIJST: staan["stip_" + n] = staan["stip_" + WIJST[n]]
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	var schud := [{"schud": 1}]
	return {
		"naam": "Het winkeltje", "gebied": "strand", "geluid": "zee",
		"vloer": [[8, 268], [262, 268], [262, 318], [8, 318]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "bij": bij,
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"),
		"uitgangen": [{"id": "strand", "naar": "strand", "vlak": [M.RAAM.position.x, M.RAAM.position.y, M.RAAM.size.x, M.RAAM.size.y], "loop": _v(248, 300), "richting": "achter", "binnen": _waar("speler"), "buiten": _v(300, 300)}],
		"grapjes": [
			{"id": "winkelbord", "ding": "winkelbord", "vlak": [75, 82, 76, 41.5], "geluid": "klop", "doet": schud},
			_potgrap("kersen"), _potgrap("olijven"), _potgrap("suiker"), _potgrap("banaan"), _potgrap("amandel"),
			{"id": "voor_banaan", "ding": "voor_banaan", "vlak": [M.VOOR["banaan"].x - 19, 186, 38, 38], "geluid": "klop", "doet": schud},
			{"id": "voor_amandel", "ding": "voor_amandel", "vlak": [M.VOOR["amandel"].x - 19, 186, 38, 38], "geluid": "klop", "doet": schud},
			{"id": "emmer", "ding": "emmer", "vlak": [8, 184, 37, 38], "geluid": "blub", "doet": [{"beeld": "emmer#golf", "ms": 160}, {"beeld": "emmer", "ms": 130}, {"beeld": "emmer#golf", "ms": 160}, {"beeld": "emmer", "ms": 100}]},
			{"id": "ijskar", "ding": "ijskar", "vlak": [98, 167.7, 66, 54], "geluid": "deksel_op", "doet": [{"beeld": "ijskar#kier0", "ms": 220}, {"beeld": "ijskar#kier1", "ms": 220}, {"beeld": "ijskar#kier0", "ms": 220}, {"beeld": "ijskar#dicht", "ms": 100}]},
			{"id": "toeter", "ding": "toeter", "vlak": [168, 171, 39, 50], "geluid": "toeter_pfff", "doet": [{"beeld": "toeter#stoot0", "ms": 240}, {"deeltjes": "stof", "aantal": 3}, {"beeld": "toeter#0", "ms": 160}, {"schud": 1}]},
			{"id": "knikkerbaan", "ding": "knikkerbaan", "vlak": [211, 133, 57, 90], "geluid": "klop", "doet": schud},
			{"id": "kruk", "ding": "kruk", "vlak": [M.KRUK.x - 18, 277, 36, 38], "geluid": "brom", "doet": schud},
			{"id": "grootijs", "ding": "grootijs", "vlak": [M.GROOT.x - 35, 235, 70, 83], "geluid": "slok", "doet": schud}],
		"verstop": [_verstop("bij_de_kruk", 98, 290), _verstop("bij_de_toonbank", 176, 276), _verstop("voor_links", 76, 330), _verstop("voor_midden", 140, 330)],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Achter.lucht(x, y - BOVEN))
	wolk(196, BOVEN - 40, 46, 5)
	wolk(60, BOVEN - 78, 34, 4)

func bouw() -> void:
	maat(270, 360, NUL)
	for y in range(0, M.FRANJE + 9): for x in b: punt(x, y, Achter.lucht(x, y))
	wolk(70, 24, 30, 4)
	_plak(Achter.teken(_schaduw), 0, 0)
	vooraan("strandemmer", 38, 384)
	vooraan("plant", 258, 389)
	beeldje("niets", "niets")
	# --- achter de toonbank
	_los("winkelbord", Vector2i(M.BORD.get_center().x, M.BORD.end.y), {"": {}, "licht": {"licht": true}}, {"diep": 1})
	for wat: String in M.POTTEN: _los("pot_" + wat, Vector2i(M.POTTEN[wat][0], M.SCHAP), {"": {"wat": wat}, "op": {"wat": wat, "op": 5}}, {"model": "pot"})
	_los("toonbank", Vector2i(135, M.GROND), {"": {}})
	_los("blink", Vector2i(135, M.GROND), _reeks(4), {"diep": 1})
	_lus("blink", [0, 1, 2, 3, 3, 3, 3, 3], 240)
	# --- op de toonbank. Alles staat op rij BLAD, en komt voor de toonbank zelf
	_op("emmer", M.EMMER, {"": {}, "golf": {"golf": 2}})
	_op("ijskar", M.KAR, {"dicht": {}, "kier0": {"deksel": 1, "damp": 1}, "kier1": {"deksel": 1, "damp": 2}, "open0": {"deksel": 2, "damp": 1}, "open1": {"deksel": 2, "damp": 2}}, 0, {"ms": 420})
	_op("ijskarbord", M.KAR, {"": {}, "licht": {"licht": true}}, 1)
	_op("toetervoet", M.TOETER, {"": {}})
	_op("toeter", M.TOETER, {"0": {}, "stoot0": {"stand": 1}, "stoot1": {"stand": 2}}, 1)
	_op("knikkerbaan", Baan.VOET, {"": {}, "gat": {"gat": true}, "glad": {"goot": false}})
	_op("zaynbord", Baan.VOET, {"": {}}, 1, {}, true)
	_op("knikker", Vector2i(Baan.lijn()[0]), {"": {}, "rolt0": {}, "rolt1": {"draai": 1}, "rolt2": {"draai": 2}, "rolt3": {"draai": 3}}, 2, {"ms": 70})
	verschoven("knikker#erin", "knikker", Vector2i(Baan.gat()) - Vector2i(Baan.lijn()[0]))      # hij ligt in het gaatje
	_op("knikkerpan", M.PAN, {"": {}, "in": {"in": true}}, 3)
	for wat: String in M.VOOR:
		_op("voor_" + wat, M.VOOR[wat], {"": {"wat": wat}}, 6, {"model": "pot"})
		dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
	var rolt := {}
	for w: String in ["kers", "olijf"]:
		for i in 4: rolt["%s%d" % [w, i]] = {"wat": w, "draai": i}
		rolt[w + "_schoon"] = {"wat": w, "schoon": true}
	_op("rolt", Vector2i(84, 224), rolt, 8, {"ms": 80}, true)
	_op("zeepbel", Vector2i(26, 186), {"0": {}, "plop": {"plop": true}}, 60, {}, true)
	_straks("leitje", Vector2i(M.LEITJE.get_center().x, M.LEITJE.end.y), "leitje", {"nat": {}, "": {"nat": false}}, {"diep": 12})
	# --- voor de toonbank
	_los("krukken", M.STAPEL, {"twee": {}, "een": {"over": 1}})
	_los("kruk", M.KRUK, {"": {}})
	_straks("kruk2", M.KRUK2, "kruk", {"": {"bord": false}}, {"diep": -1})
	_straks("grootijs", M.GROOT, "grootijs", {"komt0": {"komt": 1}, "komt1": {"komt": 2}, "komt2": {"komt": 3}, "staat": {}, "gelikt": {"hap": 1}, "gelikt2": {"hap": 2}, "leeg": {"hap": 3}})
	_straks("jouwijs", M.JOUW, "jouwijs", {"banaan": {"smaak": "banaan"}, "amandel": {"smaak": "amandel"}, "leeg": {}})
	# --- twintig kleine ijsjes: overal waar er een kan staan. Het laatste staat op jouw hoofd
	for k in 4: for op_ in [1, 2]: beeldje("ijsje#%d%s" % [k, "_dubbel" if op_ == 2 else ""], "ijsje", {"kleur": k, "op": op_})
	for i in M.IJSJES.size():
		var q: Array = M.IJSJES[i]
		var w := voxel(q[0], q[1])
		dingen.append({"id": "ijsje_%d" % i, "plaat": "niets", "x": w.x, "z": w.y, "y": 0, "d": q[2], "ver": false, "beeld": ["niets"], "ms": 200, "lus": false})
	for d in dingen: if ERBIJ.has(d.id): d["loop"] = _waar(ERBIJ[d.id])
	_bezet()

## Waar niemand kan lopen: vlak voor de toonbank, en waar de krukken staan.
func _bezet() -> void:
	for q: Array in [[8, 262, 270], [14, 74, 296], [14, 74, 310]]:
		for x in range(q[0], q[1] + 1, 9):
			var w := voxel(x, q[2])
			blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])

## De vloer ligt in de schaduw van het doek; vooraan schijnt de zon, met een geschulpte rand.
func _schaduw(x: int, y: int) -> float:
	if y < M.GROND + 5: return 3.0
	var f := absf(fposmod(x / 34.0 + 0.2, 1.0) - 0.5)
	if y < 316.0 + 5.0 * sqrt(maxf(0.0, 1.0 - 4.0 * f * f)): return 1.7
	return 0.2

# ------------------------------------------------------------------ dingen neerzetten

## Iets op het blad van de toonbank: `erop` is hoe ver vooraan het daar staat. `straks`: het is er nog niet.
func _op(id_: String, px: Vector2i, beelden: Dictionary, erop := 0, op := {}, straks := false) -> void:
	_los(id_, px, beelden, op.merged({"diep": M.GROND + 2 + erop - px.y}))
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
