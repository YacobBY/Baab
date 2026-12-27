# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het strand, laat in de middag en recht van voren gezien (verhaal 4, hoofdstukje 4). Links twee kleedhokjes met een bord erop dat kan draaien, in het midden de hut van handdoeken (haar ingang is de letter
## Haa), rechts de waslijn en het bord van de hut; en daarachter over de hele breedte de zee. Dit is het strand achter de poort van de strandpoort: dezelfde zee, hetzelfde zand, dezelfde toren.
## Waar alles staat: maten.gd. De punten die het verhaal nodig heeft: spel/plekken/strand/strand.json (test_strand.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Achter := preload("achter.gd")
const Hokjes := preload("hokjes.gd")
const NUL := M.NUL

## Een plek op de grond in voxels, van een pixel.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

## Wie waar staat: [x, y, kijkt]. Jij en Stip staan vooraan. baba_hokje en rana_hokje: in hun open deurtje. baba_zee en rana_zee: met hun tenen in het water, achter de omgevallen hut.
const STAAN := {
	"speler": [126, 313, 0], "maatje": [80, 314, 0], "hut": [188, 306, 2], "hokjes": [112, 304, 2], "waslijn": [196, 304, 1], "zee": [186, 300, 2],
	"rana_hut": [171, 270, 0], "rana": [188, 294, 3], "baba": [226, 304, 3], "baba_hokje": [29, 256, 0], "rana_hokje": [81, 256, 0], "baba_voor": [40, 292, 0],
	"rana_zee": [197, 199, 3], "baba_zee": [123, 200, 0], "baba_droog": [123, 212, 1],
	"stip_hut": [96, 304, 1], "stip_hokjes": [124, 310, 2], "stip_waslijn": [172, 304, 1], "stip_zee": [96, 304, 1], "stip_toren": [86, 308, 1],
}
const WIJST := {"hutbord": "hut", "hokje_hij": "hokjes", "hokje_zij": "hokjes", "hokjesbord": "hokjes", "wasbord": "waslijn", "dana_ver": "zee"}
const BIJ := {"rana_hut": "hokjes", "rana": "speler", "baba": "speler", "baba_hokje": "hokjes", "rana_hokje": "speler", "baba_zee": "speler", "rana_zee": "speler"}
const ERBIJ := {"hut": "speler", "hutbord": "hut", "hokje_hij": "hokjes", "hokje_zij": "hokjes", "hokjesbord": "hokjes", "waslijn": "waslijn", "wasbord": "waslijn", "krab": "hokjes"}

static func _waar(q: Variant) -> Array: return _v(STAAN[q][0], STAAN[q][1]) if q is String else _v(q[0], q[1])

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	for n: String in WIJST: staan["stip_" + n] = staan["stip_" + WIJST[n]]
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	var om := func(id_: String, tweede: String, rust: String) -> Array:      # heen en weer tussen twee beeldjes, en dan zoals het stond
		return [0, 1, 2, 3].map(func(i: int) -> Dictionary: return {"beeld": id_ + "#" + (tweede if i % 2 == 0 else rust), "ms": 130})
	return {
		"naam": "Het strand", "gebied": "strand", "geluid": "zee",
		"vloer": [[8, 256], [106, 256], [106, 199], [204, 199], [204, 262], [262, 262], [262, 318], [8, 318]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "bij": bij,
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"),
		# drie buren op dezelfde plaats, zoals op de kade: een hoofdstukje kent er steeds maar een
		"uitgangen": ["winkeltje", "strandpoort", "beerhut"].map(func(naar: String) -> Dictionary: return {"id": naar, "naar": naar, "vlak": [214, 268, 56, 52], "loop": _v(258, 306), "richting": "rechts", "binnen": _waar("speler")}),
		"grapjes": [
			{"id": "toren", "ding": "toren", "vlak": [102, 58, 36, 60], "geluid": "plop", "doet": [{"beeld": "toren#duikt", "ms": 130}, {"beeld": "toren#0", "ms": 1300}, {"beeld": "toren#duikt", "ms": 260}, {"beeld": "toren#schildpad", "ms": 100}]},
			{"id": "hokjesbord", "ding": "hokjesbord", "vlak": [16, 100, 78, 42], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "hokje_hij", "ding": "hokje_hij", "vlak": [5, 146, 48, 107], "geluid": "klop", "doet": om.call("hokje_hij", "rammel", "dicht")},
			{"id": "hokje_zij", "ding": "hokje_zij", "vlak": [57, 146, 47, 107], "geluid": "klop", "doet": om.call("hokje_zij", "rammel", "dicht")},
			{"id": "hut", "ding": "hut", "vlak": [108, 156, 91, 107], "geluid": "doek", "doet": [{"beeld": "hut#puf0", "ms": 260}, {"beeld": "hut#puf1", "ms": 320}, {"beeld": "hut#puf0", "ms": 260}, {"beeld": "hut#0", "ms": 240}, {"beeld": "hut#puf0", "ms": 240}, {"beeld": "hut#puf1", "ms": 320}, {"beeld": "hut#0", "ms": 100}]},
			{"id": "waslijn", "ding": "waslijn", "vlak": [202, 112, 67, 40], "geluid": "wapper", "doet": [{"schud": 1}]},
			{"id": "wasbord", "ding": "wasbord", "vlak": [203, 156, 66, 43], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "hutbord", "ding": "hutbord", "vlak": [203, 203, 66, 59], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "krab", "ding": "krab", "vlak": [2, 264, 42, 40], "geluid": "klik", "doet": [{"beeld": "krab#op1", "ms": 160}, {"beeld": "krab#op2", "ms": 1100}, {"beeld": "krab#op1", "ms": 160}, {"beeld": "krab#rust", "ms": 100}]},
			{"id": "zee", "ding": "dana_ver", "altijd": true, "vlak": [142, 104, 54, 42], "geluid": "splasj", "doet": range(6).map(func(i: int) -> Dictionary: return {"beeld": "dana_ver#%d" % i, "ms": 130}) + [{"beeld": "niets", "ms": 100}]}],
		"verstop": [_verstop("bij_de_hokjes", 56, 262), _verstop("bij_het_bord", 212, 270), _verstop("voor_links", 76, 330), _verstop("voor_midden", 140, 330)],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Achter.lucht(x, y - BOVEN))
	wolk(66, BOVEN - 40, 40, 5)

func bouw() -> void:
	maat(270, 360, NUL)
	for y in range(0, M.EINDER + 1): for x in b: punt(x, y, Achter.lucht(x, y))
	wolk(52, 44, 44, 3)
	wolk(176, 30, 30, 7)
	_plak(Achter.teken(_schaduw), 0, 0)
	vooraan("emmertje", 40, 380)
	vooraan("gras", 246, 384)
	beeldje("niets", "niets")
	# --- de zee
	_los("glinster", Vector2i(0, M.EINDER), _reeks(4), {"ver": true})
	_lus("glinster", range(4), 520)
	_los("toren", M.TOREN, {"schildpad": {}, "0": {"raam": "leeg"}, "duikt": {"raam": "duikt"}, "knipper": {"raam": "knipper"}, "licht": {"fel": 1}, "licht_knipper": {"fel": 1, "raam": "knipper"}}, {"ver": true})
	_lus("toren", ["schildpad", "schildpad", "schildpad", "schildpad", "schildpad", "knipper"], 420)
	var spring := {}
	for i in 6: spring[str(i)] = {"beeld": i, "maat": 1.05}
	_straks("dana", M.DANA, "dana", spring, {"diep": 9, "ms": 130})
	var ver := {}
	for i in 6: ver[str(i)] = {"beeld": i, "maat": 0.85}
	_straks("dana_ver", M.DANA_VER, "dana", ver, {"ver": true, "ms": 130})
	_los("branding", Vector2i(0, M.KUST), _reeks(4), {"diep": 4})
	_lus("branding", [0, 1, 2, 3], 480)
	# --- links
	for wie: String in ["hij", "zij"]:
		var q := {"wie": wie}
		_los("hokje_" + wie, M.HOKJES[wie], {"dicht": q, "rammel": q.merged({"stand": "rammel"}), "poten0": q.merged({"poten": 1}), "poten1": q.merged({"poten": 2}), "kier": q.merged({"stand": "kier"}), "half": q.merged({"stand": "half"}), "open": q.merged({"stand": "open"})},
			{"model": "hokje", "ms": 420})
	_los("hokjesbord", Hokjes.BORDVOET, {"": {}, "licht": {"licht": true}, "draai1": {"draai": 1}, "draai2": {"draai": 2}, "draai3": {"draai": 3}}, {"diep": 1})
	# --- in het midden
	_los("hut", M.HUT, {"0": {}, "puf0": {"puf": 1}, "puf1": {"puf": 2}, "ogen": {"ogen": 1}, "ogen_dicht": {"ogen": 2}, "valt0": {"valt": 1}, "valt1": {"valt": 2}, "om": {"valt": 3}, "om_wiebel0": {"valt": 4}, "om_wiebel1": {"valt": 5}}, {"ms": 420})
	# --- rechts
	var lijn := {"leeg": {}}
	for w: String in ["vol", "zonder"]: for i in 4: lijn["%s%d" % [w, i]] = {"was": w, "waait": i}
	_los("waslijn", M.LIJNVOET, lijn, {"ms": 380})
	for w: String in ["schort", "strik", "sokken", "zwembroek", "badpak"]: beeldje("was/" + w, "was", {"wat": w})      # los: zo vliegt het uit de mand (strand.gd)
	_los("wasbord", M.LIJNVOET, {"": {}, "licht": {"licht": true}}, {"diep": 1})
	_los("hutbord", M.HUTBORDVOET, {"": {}, "licht": {"licht": true}})
	_los("krab", M.KRAB, {"rust": {}, "op1": {"op": 1}, "op2": {"op": 2}})
	for d in dingen: if ERBIJ.has(d.id): d["loop"] = _waar(ERBIJ[d.id])
	_bezet()

## Waar niemand kan lopen: de hokjes, de hut, de palen en de krab. Tussen de hokjes en de hut loop je naar de zee.
func _bezet() -> void:
	for q: Array in [[6, 92, 250], [128, 182, 254], [234, 240, 262], [12, 32, 296]]:
		for x in range(q[0], q[1] + 1, 9):
			var w := voxel(x, q[2])
			blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])

## Zachte schaduwen op het zand. De zon staat laag en rechts achter ons: ze zijn lang, en vallen naar links.
func _schaduw(x: int, y: int) -> float:
	var p := Vector2(x + 0.5, y + 0.5)
	for q: Array in [[44, 254, 62, 5], [138, 264, 60, 6], [224, 263, 22, 3], [206, 199, 14, 2.4], [252, 200, 16, 2.4]]:
		if ((p - Vector2(q[0], q[1])) / Vector2(q[2], q[3])).length() < 1.0 + 0.10 * (Ruis.vlek(x * 1.0, y * 2.0, 6.0, 3) - 0.5): return 0.9
	return 0.0

# ------------------------------------------------------------------ dingen neerzetten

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
