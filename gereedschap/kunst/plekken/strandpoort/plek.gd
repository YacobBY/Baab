# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De strandpoort, op de heetste ochtend van het jaar en recht van voren gezien (verhaal 4, hoofdstukje 1). In het midden een gele poort als een halve zon, dicht, met een bord erboven. Rechts Baba op zijn
## krukje, met zijn tafeltje: de steelpan op een vuurtje, de theepot, en eronder een emmer water. Links een streepje schaduw, en daar staat Nabil. Gaat de poort open, dan zijn het de losse dingen die veranderen.
## Waar alles staat: maten.gd. De punten die het verhaal nodig heeft: spel/plekken/strandpoort/strandpoort.json (test_strandpoort.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Achter := preload("achter.gd")
const NUL := M.NUL

## Een plek op de grond in voxels, van een pixel.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

## Wie waar staat: [x, y, kijkt], en soms hoe hoog. Jij en Stip staan vooraan, links van de emmer; Baba zit achter zijn tafeltje, Nabil staat in zijn streepje schaduw. Voor de poort en voor wat er op het
## tafeltje staat komt nooit iemand.
const STAAN := {
	"speler": [122, 313, 0], "maatje": [82, 314, 0], "poort": [106, 306, 1], "emmer": [84, 313, 0],
	"baba": [M.BABA.x, M.BABA.y, 3, 8], "nabil": [M.NABIL.x, M.NABIL.y, 0], "nabil_poort": [72, 270, 1], "nabil_open": [64, 276, 0],
	"stip_poort": [66, 314, 1], "stip_tafel": [82, 314, 0], "stip_emmer": [133, 314, 0], "stip_nabil": [96, 308, 2], "stip_zand": [119, 260, 0],
}
## Stip wijst alles bij Baba aan vanaf dezelfde plaats: naast jou.
const WIJST := {"steelpan": "tafel", "theepot": "tafel", "glas": "tafel", "parasol": "tafel", "strandpoort": "poort", "poortbord": "poort", "moenier": "poort"}
## Tikt het kind op iemand, dan staat het hier met hem te praten.
const BIJ := {"baba": "speler", "nabil": "speler", "nabil_poort": "speler", "nabil_open": "speler"}
## En tikt het op een ding waar het verhaal op wacht, dan loopt het hierheen.
const ERBIJ := {"strandpoort": "poort", "poortbord": "poort", "moenier": "poort", "steelpan": "speler", "theepot": "speler", "glas": "speler", "parasol": "speler", "emmer": "emmer"}

static func _waar(q: Variant) -> Array: return _v(STAAN[q][0], STAAN[q][1]) if q is String else _v(q[0], q[1])

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	for n: String in WIJST: staan["stip_" + n] = staan["stip_" + WIJST[n]]
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	return {
		"naam": "De strandpoort", "gebied": "strand", "geluid": "zee",
		"vloer": [[8, 254], [262, 254], [262, 318], [8, 318]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "bij": bij,
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"),
		"uitgangen": [{"id": "strand", "naar": "strand", "vlak": [M.HART - M.HALF, 152, M.HALF * 2, 98], "loop": _v(M.HART, 262), "richting": "deur", "binnen": _waar("speler")}],
		"grapjes": [
			{"id": "toren", "ding": "toren", "vlak": [8, 66, 38, 68], "geluid": "plop",
				"doet": [{"beeld": "toren#duikt", "ms": 130}, {"beeld": "toren#0", "ms": 1300}, {"beeld": "toren#duikt", "ms": 260}, {"beeld": "toren#schildpad", "ms": 100}]},
			{"id": "poortbord", "ding": "poortbord", "vlak": [83, 98, 72, 41], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "strandpoort", "ding": "strandpoort", "vlak": [80, 144.5, 78, 105.5], "geluid": "klop", "doet": [{"beeld": "strandpoort#rammel0", "ms": 90}, {"beeld": "strandpoort#rammel1", "ms": 90}, {"beeld": "strandpoort#rammel0", "ms": 90}, {"beeld": "strandpoort#rammel1", "ms": 90}, {"beeld": "strandpoort#dicht", "ms": 100}]},
			{"id": "moenier", "ding": "moenier", "vlak": [161, 100, 36, 39.5], "geluid": "muis_mmm", "doet": [{"beeld": "moenier#kijkt", "ms": 900}, {"geluid": "muis_kauwt"}, {"beeld": "moenier#kauwt0", "ms": 150}, {"beeld": "moenier#kauwt1", "ms": 150}, {"beeld": "moenier#kauwt0", "ms": 150}, {"beeld": "moenier#kauwt1", "ms": 150}, {"beeld": "moenier#0", "ms": 100}]},
			{"id": "parasol", "ding": "parasol", "vlak": [210, 154, 52, 38], "geluid": "doek", "doet": range(1, 8).map(func(i: int) -> Dictionary: return {"beeld": "parasol#draait%d" % (i % 4), "ms": 90 + i * 14}) + [{"beeld": "parasol", "ms": 100}]},
			{"id": "steelpan", "ding": "steelpan", "vlak": [145, 196, 62, 77], "geluid": "pan_sist", "doet": [{"beeld": "steelpan#sis0", "ms": 150}, {"beeld": "steelpan#sis1", "ms": 150}, {"beeld": "steelpan#sis0", "ms": 150}, {"beeld": "steelpan#sis1", "ms": 150}, {"beeld": "steelpan#leeg", "ms": 100}]},
			{"id": "theepot", "ding": "theepot", "vlak": [204, 230, 63, 46], "geluid": "klop", "doet": [{"beeld": "theepot#wip", "ms": 110}, {"beeld": "theepot#leeg", "ms": 90}, {"beeld": "theepot#wip", "ms": 110}, {"beeld": "theepot#leeg", "ms": 100}]},
			{"id": "glas", "ding": "glas", "vlak": [223, 280, 38, 37], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "emmer", "ding": "emmer", "vlak": [151, 279, 40, 38], "geluid": "plonsje", "doet": [{"beeld": "emmer#golf", "ms": 160}, {"beeld": "emmer", "ms": 130}, {"beeld": "emmer#golf", "ms": 160}, {"deeltjes": "druppel", "aantal": 4}, {"beeld": "emmer", "ms": 100}]},
			{"id": "strandparasol_1", "ding": "strandparasol_1", "vlak": [201, 98, 36, 40], "geluid": "doek", "doet": [{"schud": 1}]}],
		"verstop": [_verstop("bij_de_poort", 176, 262), _verstop("bij_de_muur", 76, 262), _verstop("voor_links", 76, 330), _verstop("voor_midden", 140, 330)],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Achter.lucht(x, y - BOVEN))
	wolk(66, BOVEN - 46, 40, 5)

func bouw() -> void:
	maat(270, 360, NUL)
	for y in range(0, M.EINDER + 1): for x in b: punt(x, y, Achter.lucht(x, y))
	wolk(108, 40, 38, 4)
	_plak(Achter.teken(_schaduw), 0, 0)
	vooraan("strandtas", 34, 384)
	vooraan("pot", 258, 389)
	beeldje("niets", "niets")
	# --- achter de muur: wat daar staat zit achter een uitsnede van de muur (muurrand)
	_los("glinster", Vector2i(0, M.EINDER), _reeks(4), {"ver": true})
	_lus("glinster", range(4), 520)
	_los("toren", M.TOREN, {"schildpad": {}, "0": {"raam": "leeg"}, "duikt": {"raam": "duikt"}, "knipper": {"raam": "knipper"}}, {"ver": true})
	_lus("toren", ["schildpad", "schildpad", "schildpad", "schildpad", "schildpad", "knipper"], 420)
	_los("zwerm", M.TOREN - Vector2i(0, 58), _reeks(8), {"ver": true})
	_lus("zwerm", range(8), 220)
	for i in 3:
		var q := {"nr": i}
		_los("strandparasol_%d" % i, M.PARASOLS[i], {"dicht": q, "half": q.merged({"stand": "half"}), "open": q.merged({"stand": "open"}), "wiebel0": q.merged({"stand": "open", "wiebel": -1}), "wiebel1": q.merged({"stand": "open", "wiebel": 1})}, {"model": "strandparasol", "ver": true, "ms": 140})
	# --- de poort
	_los("strandpoort", Vector2i(M.HART, M.GROND), {"dicht": {}, "rammel0": {"stand": "rammel0"}, "rammel1": {"stand": "rammel1"}, "kier": {"stand": "kier"}, "half": {"stand": "half"}, "open": {"stand": "open"}})
	_los("poortbord", Vector2i(M.HART, M.GROND), {"": {}, "licht": {"licht": true}}, {"diep": 1})
	_straks("zonlicht", Vector2i(M.HART, M.GROND + 1), "zonlicht", {"0": {}}, {"diep": -2})
	_los("moenier", M.MOENIER, {"zit": {"staart": false}, "zit_kauwt0": {"staart": false, "stand": "kauwt0"}, "zit_kauwt1": {"staart": false, "stand": "kauwt1"}, "0": {}, "kauwt0": {"stand": "kauwt0"}, "kauwt1": {"stand": "kauwt1"}, "kijkt": {"stand": "kijkt"}}, {"diep": M.GROND - M.MOENIER.y + 2, "ms": 260})
	# --- Baba en zijn spullen, van achter naar voren
	_los("parasol", M.PARASOL, {"": {}, "draait0": {}, "draait1": {"draai": 1}, "draait2": {"draai": 2}, "draait3": {"draai": 3}, "weg": {"weg": true}}, {"ms": 90})
	_los("krukje", M.BABA, {"": {}}, {"diep": -1})
	_los("tafeltje", Vector2i(M.TAFEL.get_center().x, M.TAFEL.end.y), {"": {}})
	_los("vuurtje", M.PAN, _reeks(3), {"diep": 28})
	_lus("vuurtje", [0, 1, 2, 1], 170)
	_los("steelpan", M.PAN, {"leeg": {}, "sis0": {"damp": 1}, "sis1": {"damp": 2}, "dans0": {"druppels": 1}, "dans1": {"druppels": 2}, "dans2": {"druppels": 3}, "dans3": {"druppels": 4}, "druppels": {"druppels": 5},
		"vol": {"water": true}, "kookt0": {"water": true, "borrel": 1, "damp": 1}, "kookt1": {"water": true, "borrel": 2, "damp": 2}}, {"diep": 29, "ms": 170})
	_los("theepot", M.POT, {"leeg": {}, "wip": {"wip": 3}, "op": {"hoog": 34}, "schenkt0": {"hoog": 66, "straal": 1, "glas": 0.4}, "schenkt1": {"hoog": 66, "straal": 2, "glas": 0.8}, "vol": {"glas": 1.0}}, {"diep": 29, "ms": 140})
	_straks("glas", M.JOUWGLAS, "glas", {"vol0": {"damp": 1}, "vol1": {"damp": 2}, "leeg": {"vol": 0.0}}, {"ms": 420})
	_los("emmer", M.EMMER, {"": {}, "golf": {"golf": 1}, "zonder": {"lepel": false}, "zonder_golf": {"lepel": false, "golf": 1}})
	_straks("lepel", M.EMMER + Vector2i(4, -26), "lepel", {"0": {}, "giet1": {"giet": 1}, "giet2": {"giet": 2}, "giet3": {"giet": 3}, "leeg": {"leeg": true}}, {"diep": 60})
	# --- het streepje schaduw, over Nabil heen
	_los("schaduw", M.SCHADUW, {"": {}}, {"diep": 2})
	for d in dingen: if ERBIJ.has(d.id): d["loop"] = _waar(ERBIJ[d.id])
	_bezet()

## Waar niemand kan lopen: het tafeltje, de emmer, het krukje vooraan, en Baba zelf.
func _bezet() -> void:
	for q: Array in [[152, 262, 284], [152, 262, 298], [205, 262, 270], [158, 184, 310], [228, 256, 312]]:
		for x in range(q[0], q[1] + 1, 9):
			var w := voxel(x, q[2])
			blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])

## Zachte schaduwen op de grond. De zon staat rechts achter ons: ze vallen naar links.
func _schaduw(x: int, y: int) -> float:
	if y >= M.GROND and y < M.GROND + 7 - (3 if absi(x - M.HART) < M.HALF else 0): return 0.9      # langs de voet van de muur
	if y >= M.MUUR + 4 and y < M.MUUR + 7: return 0.5
	var p := Vector2(x + 0.5, y + 0.5)
	if ((p - Vector2(221, 270)) / Vector2(27, 6)).length() < 1.0: return 0.8                          # van de parasol: maar een plasje
	if ((p - Vector2(198, 300)) / Vector2(56, 4)).length() < 1.0: return 0.7                          # onder het tafeltje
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
