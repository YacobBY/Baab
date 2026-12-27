# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De zeepoort, op een koude stille ochtend en recht van voren gezien (verhaal 6, hoofdstukje 1). In het midden een lage, brede poort van groen hout, onder in de muur van de haven: dicht, met een grote koperen
## haak op allebei de deuren, en een bord erboven. Rechts Baba op zijn krukje, met een glas thee. Links de kar van Nabil. Onder de poort door klotst het water. Gaat de poort open, dan zie je de steiger, met iets op
## een blok onder een doek.
## Waar alles staat: maten.gd. De punten die het verhaal nodig heeft: spel/plekken/zeepoort/zeepoort.json (test_zeepoort.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Achter := preload("achter.gd")
const NUL := M.NUL

## Een plek op de grond in voxels, van een pixel.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

## Wie waar staat: [x, y, kijkt], en soms hoe hoog. Jij en Stip staan vooraan, tussen de kar en Baba. Voor de haak, het bordje op de pot en de poort komt nooit iemand.
## nabil: naast zijn kar, voor de poort langs; nabil_opzij: waar Baba zat, als die naar huis is. rana: op de steiger, in de open poort, naast de boot.
## schelpen: hier sta jij als er schelpen liggen, en Stip op stip_schelpen: dan ligt er niemand voor een schelp.
const STAAN := {
	"speler": [108, 313, 0], "maatje": [68, 314, 0], "poort": [104, 308, 1], "schelpen": [58, 313, 0], "pot": [112, 312, 2],
	"baba": [M.BABA.x, M.BABA.y, 3, 8], "baba_haak": [190, 258, 3], "baba_weg": [244, 300, 1], "nabil": [133, 274, 2], "nabil_opzij": [222, 276, 2], "nabil_komt": [40, 300, 0], "rana": [96, 238, 0],
	"stip_poort": [68, 314, 1], "stip_baba": [168, 314, 0], "stip_kar": [146, 314, 2], "stip_schelpen": [226, 314, 2], "stip_zeil": [166, 312, 2],
}
const WIJST := {"zeepoort": "poort", "poortbord": "poort", "haak": "poort", "theeglas": "baba", "toren": "baba", "honingpot": "kar", "kar": "kar", "boot": "zeil", "schelpen": "baba", "nabil": "kar", "pot": "kar"}
const BIJ := {"baba": "speler", "nabil": "speler", "nabil_opzij": "speler", "rana": "speler"}
const ERBIJ := {"zeepoort": "poort", "poortbord": "poort", "haak": "poort", "theeglas": "speler", "honingpot": "pot", "kar": "pot", "boot": "speler", "schelpen": "speler", "toren": "speler"}

static func _waar(q: Variant) -> Array: return _v(STAAN[q][0], STAAN[q][1]) if q is String else _v(q[0], q[1])

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	for n: String in WIJST: staan["stip_" + n] = staan["stip_" + WIJST[n]]
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	return {
		"naam": "De zeepoort", "gebied": "water", "geluid": "zeepoort",
		"vloer": [[8, 244], [262, 244], [262, 318], [8, 318]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "bij": bij,
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"),
		"uitgangen": [{"id": "steiger", "naar": "steiger", "vlak": [M.HART - M.HALF, 148, M.HALF * 2, 92], "loop": _v(M.HART, 256), "richting": "deur", "binnen": _waar("speler")}],
		"grapjes": [
			{"id": "toren", "ding": "toren", "vlak": [214, 50, 48, 88], "geluid": "plop",
				"doet": [{"beeld": "toren#zwaait0", "ms": 240}, {"beeld": "toren#zwaait1", "ms": 240}, {"beeld": "toren#zwaait0", "ms": 240}, {"beeld": "toren#zwaait1", "ms": 240}, {"beeld": "toren#zwaait0", "ms": 260}, {"beeld": "toren#schildpad", "ms": 100}]},
			{"id": "poortbord", "ding": "poortbord", "vlak": [102, 97, 76, 43], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof"}]},
			# de haak ligt op de poort: raak je hem, dan is het de haak, en ernaast is het hout van de poort
			{"id": "haak", "ding": "haak", "vlak": [104, 156, 74, 74], "geluid": "haak_tik", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 3}]},
			{"id": "zeepoort", "ding": "zeepoort", "vlak": [M.HART - M.HALF, 146, M.HALF * 2, 94], "geluid": "klop", "doet": [{"beeld": "zeepoort#rammel0", "ms": 90}, {"beeld": "zeepoort#rammel1", "ms": 90}, {"geluid": "plonsje"}, {"beeld": "zeepoort#rammel0", "ms": 90}, {"beeld": "zeepoort#rammel1", "ms": 90}, {"beeld": "zeepoort#dicht", "ms": 100}]},
			{"id": "theeglas", "ding": "theeglas", "vlak": [235, 218, 35, 54], "geluid": "glazen", "doet": [{"hop": 3}, {"hop": 1}]},
			{"id": "kar", "ding": "kar", "vlak": [0, 40, 100, 248], "geluid": "kar_kraakt", "doet": [{"schud": 1}, {"deeltjes": "stof"}, {"schud": 1}]},
			{"id": "honingpot", "ding": "honingpot", "vlak": [40, 210, 50, 50], "geluid": "deksel_op", "doet": [{"beeld": "honingpot#wip0", "ms": 120}, {"beeld": "honingpot#dicht", "ms": 90}, {"beeld": "honingpot#wip1", "ms": 120}, {"beeld": "honingpot#dicht", "ms": 90}, {"beeld": "honingpot#wip0", "ms": 120}, {"beeld": "honingpot#dicht", "ms": 100}]},
			{"id": "moenier", "ding": "moenier", "vlak": [6, 262, 42, 42], "geluid": "muis_mmm", "doet": [{"beeld": "moenier#kijkt", "ms": 900}, {"geluid": "muis_kauwt"}, {"beeld": "moenier#kauwt0", "ms": 150}, {"beeld": "moenier#kauwt1", "ms": 150}, {"beeld": "moenier#kauwt0", "ms": 150}, {"beeld": "moenier#kauwt1", "ms": 150}, {"beeld": "moenier#0", "ms": 100}]},
			{"id": "schelpen", "ding": "schelpen", "vlak": [149, 245, 55, 34], "geluid": "klik", "doet": [{"beeld": "schelpen#wip", "ms": 130}, {"beeld": "schelpen", "ms": 90}, {"beeld": "schelpen#wip", "ms": 130}, {"beeld": "schelpen", "ms": 100}]},
			{"id": "boot", "ding": "boot", "vlak": [102, 148, 92, 82], "geluid": "klop", "doet": [{"schud": 1}]}],
		"verstop": [_verstop("bij_de_poort", 196, 284), _verstop("voor_links", 30, 330), _verstop("voor_midden", 140, 330), _verstop("voor_rechts", 220, 334)],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Achter.lucht(x, y - BOVEN))

func bouw() -> void:
	maat(270, 360, NUL)
	for y in range(0, M.EINDER + 1): for x in b: punt(x, y, Achter.lucht(x, y))
	_plak(Achter.teken(_schaduw), 0, 0)
	vooraan("touw", 30, 384)
	vooraan("boei", 246, 390)
	beeldje("niets", "niets")
	# --- boven de muur: wat daar staat zit achter een uitsnede van de muur (muurrand)
	_los("glinster", Vector2i(0, M.EINDER), _reeks(4), {"ver": true})
	_lus("glinster", range(4), 700)
	_los("toren", M.TOREN, {"schildpad": {}, "0": {"raam": "leeg"}, "duikt": {"raam": "duikt"}, "knipper": {"raam": "knipper"}, "zwaait0": {"raam": "zwaait0"}, "zwaait1": {"raam": "zwaait1"}}, {"ver": true})
	_lus("toren", ["schildpad", "schildpad", "schildpad", "schildpad", "schildpad", "knipper"], 420)
	_los("zwerm", M.TOREN - Vector2i(0, 58), _reeks(8), {"ver": true})
	_lus("zwerm", range(8), 260)
	# --- de poort, met de haak
	_los("zeepoort", Vector2i(M.HART, M.GROND), {"dicht": {}, "rammel0": {"stand": "rammel0"}, "rammel1": {"stand": "rammel1"}, "kier": {"stand": "kier"}, "half": {"stand": "half"}, "open": {"stand": "open"}, "leeg": {"stand": "leeg"}}, {"diep": -14})
	_straks("boot", M.BOOT, "boot", {"boot": {"stand": "boot"}, "hijs0": {"stand": "hijs0"}, "hijs1": {"stand": "hijs1"}, "zeil": {"stand": "gehesen"}, "licht": {"stand": "licht"}}, {"diep": 0, "ms": 160})
	_los("haak", Vector2i(M.HART, M.GROND), {"dof": {}, "glimt": {"stand": "glimt"}, "blinkt": {"stand": "blinkt"}, "los0": {"stand": "los0"}, "los1": {"stand": "los1"}}, {"diep": -12})
	_straks("adem", Vector2i(122, 196), "adem", {"klein": {"maat": 0}, "midden": {"maat": 1}, "groot": {"maat": 2}}, {"diep": 30})
	_los("poortbord", Vector2i(M.HART, M.GROND), {"": {}, "licht": {"licht": true}}, {"diep": -11})
	_straks("zonlicht", Vector2i(M.HART, M.GROND + 1), "zonlicht", {"0": {}}, {"ver": true})
	var golf := {}
	for i in 4: golf["golf%d" % i] = {"beeld": i, "hoog": 1.0}
	_los("plas", M.PLAS, _reeks(4).merged(golf), {"ver": true})
	_lus("plas", range(4), 520)
	# --- links de kar
	_los("kar", M.KAR, {"leeg": {}, "palm": {"palmen": 1}, "schud": {"palmen": 1, "schud": 1}, "palm2": {"palmen": 2}, "schud2": {"palmen": 2, "schud": 1}})
	_straks("honingpot", M.POT, "honingpot", {"dicht": {}, "wip0": {"stand": "wip0"}, "wip1": {"stand": "wip1"}, "open": {"stand": "open"}, "vol": {"stand": "vol"}, "licht": {"licht": true}, "openlicht": {"stand": "open", "licht": true}, "vollicht": {"stand": "vol", "licht": true}}, {"diep": M.KAR.y - M.POT.y + 2, "ms": 130})
	_straks("dadel", M.DADEL, "dadel", {"0": {}}, {"diep": 4})
	_straks("moenier", M.MOENIER, "moenier", {"0": {}, "kauwt0": {"stand": "kauwt0"}, "kauwt1": {"stand": "kauwt1"}, "kijkt": {"stand": "kijkt"}}, {"diep": 3, "ms": 260})
	_straks("schelpen", Vector2i(140, 272), "schelpen", {"": {}, "wip": {"wip": 1}}, {"diep": 2})
	# --- rechts Baba
	_los("krukje", M.BABA, {"": {}}, {"diep": -1})
	_los("theeglas", M.GLAS, {"vol0": {"damp": 1}, "vol1": {"damp": 2}, "leeg": {"vol": 0.0}, "parel": {"vol": 0.0, "parel": true}})
	_lus("theeglas", ["vol0", "vol1"], 460)
	_straks("schaduw", Vector2i(148, 176), "schaduw", {"0": {}}, {"diep": 90})
	for d in dingen: if ERBIJ.has(d.id): d["loop"] = _waar(ERBIJ[d.id])
	_bezet()

## Waar niemand kan lopen: het water, de kar, het krukje, het kistje.
func _bezet() -> void:
	for q: Array in [[4, 92, 262], [4, 92, 276], [200, 264, 262], [240, 264, 270]]:
		for x in range(q[0], q[1] + 1, 9):
			var w := voxel(x, q[2])
			blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])

## Zachte schaduwen op de grond. Er is nog geen zon: alleen vlak onder wat er staat.
func _schaduw(x: int, y: int) -> float:
	if y >= M.GROND and y < M.GROND + 5: return 0.8                                                  # langs de voet van de muur
	if y >= M.MUUR + 4 and y < M.MUUR + 7: return 0.5
	var p := Vector2(x + 0.5, y + 0.5)
	if ((p - Vector2(211, 272)) / Vector2(22, 4)).length() < 1.0: return 0.7
	if ((p - Vector2(254, 271)) / Vector2(19, 3)).length() < 1.0: return 0.7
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
