# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De winkel van de goudsmid (verhaal 5, hoofdstukje 3), midden op de dag en recht van voren. Rechts de winkel, open aan de voorkant: een tafel en een plank vol dingen die glimmen, met aan elk een kaartje, en erboven
## het bord. Links het water, met een trapje, plaats voor twee bootjes en voor Dana dichtbij. Vooraan de stenen, met het gat waar de goudsmid uit komt en het spoor van zijn hoopjes.
## Waar alles staat: maten.gd. De punten die het verhaal nodig heeft: spel/plekken/goudsmid/goudsmid.json (test_goudsmid.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Achter := preload("achter.gd")
const NUL := M.NUL

## Een plek op de grond in voxels, van een pixel.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

## Wie waar staat: [x, y, kijkt], en soms hoe hoog. De goudsmid staat op zijn gat, en daar loopt niemand.
const STAAN := {
	"speler": [150, 313, 0], "maatje": [106, 314, 0], "tafel": [160, 313, 1], "water": [116, 313, 2],
	"goudsmid": [M.GAT.x, M.GAT.y + 5, 3], "goudsmid_zand": [M.GAT.x, M.GAT.y, 3], "goudsmid_hoopje": [M.HOOPJE.x, M.HOOPJE.y - 9, 3], "stip_tafel": [106, 314, 1], "stip_water": [106, 314, 2], "stip_goudsmid": [106, 314, 1], "stip_ladder": [106, 314, 1], "stip_gat": [186, 312, 0],
}
const WIJST := {"goudbord": "tafel", "losstreepje": "tafel", "kaart": "tafel", "lepels": "tafel", "knopen": "tafel", "kroontje": "tafel", "bal": "tafel", "lamp": "tafel", "toeter": "tafel", "belletjes": "tafel",
	"dana": "water", "danabal": "water", "krab": "water", "watbord": "water", "trapje": "ladder", "hoopje": "gat"}
const BIJ := {"goudsmid": "speler", "goudsmid_zand": "speler", "goudsmid_hoopje": "speler"}
## En tikt het op een ding waar het verhaal op wacht, dan loopt het hierheen.
const ERBIJ := {"goudbord": "speler", "losstreepje": "speler", "kaart": "speler", "lepels": "speler", "knopen": "speler", "kroontje": "speler", "lamp": "speler", "bal": "speler", "toeter": "speler", "belletjes": "speler",
	"dana": "speler", "danabal": "speler", "krab": "speler", "watbord": "speler", "trapje": "speler", "hoopje": "speler", "potje": "speler"}

static func _waar(q: Variant) -> Array: return _v(STAAN[q][0], STAAN[q][1]) if q is String else _v(q[0], q[1])

## Een tik op een ding dat glimt: het glimt, en zijn kaartje draait om. Daar staat het ook.
static func _draait(id_: String, vlak: Array, geluid := "goud_glim") -> Dictionary:
	return {"id": id_, "ding": id_, "vlak": vlak, "geluid": geluid, "doet": [{"beeld": id_ + "#glim", "ms": 260}, {"geluid": "kaartje_om"}, {"beeld": id_ + "#half", "ms": 90}, {"beeld": id_ + "#om", "ms": 900}, {"beeld": id_ + "#half", "ms": 90}, {"beeld": id_, "ms": 100}]}

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	for n: String in WIJST: staan["stip_" + n] = staan["stip_" + WIJST[n]]
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	var schud := [{"schud": 1}]
	return {
		"naam": "De winkel van de goudsmid", "gebied": "strand", "geluid": "goudsmid",
		"vloer": [[8, 272], [262, 272], [262, 318], [8, 318]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "bij": bij,
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"),
		"uitgangen": [],
		"grapjes": [
			{"id": "toren", "ding": "toren", "vlak": [50, 66, 32, 58], "geluid": "plop", "doet": [{"beeld": "toren#duikt", "ms": 130}, {"beeld": "toren#0", "ms": 1300}, {"beeld": "toren#duikt", "ms": 260}, {"beeld": "toren#schildpad", "ms": 100}]},
			{"id": "goudbord", "ding": "goudbord", "vlak": [121, 93.5, 78, 45], "geluid": "klop", "doet": schud},
			_draait("lepels", [96, 142.9, 32.8, 34], "lepel_tinkt"),
			_draait("knopen", [133, 142.9, 33, 34]),
			_draait("kroontje", [170.2, 142.9, 33, 34]),
			{"id": "klok", "ding": "klok", "vlak": [220, 143, 33, 34], "geluid": "klok_tik", "doet": schud},
			{"id": "lamp", "ding": "lamp", "vlak": [95.5, 184.5, 32.5, 38], "geluid": "lamp_flakkert", "doet": [{"beeld": "lamp#flakkert", "ms": 200}, {"beeld": "lamp#1", "ms": 120}, {"beeld": "lamp#flakkert", "ms": 160}, {"beeld": "lamp#2", "ms": 120}, {"beeld": "lamp#0", "ms": 100}]},
			{"id": "bal", "ding": "bal", "vlak": [132.2, 191, 32.6, 32.2], "geluid": "goud_glim", "doet": [{"deeltjes": "ster", "aantal": 4}, {"schud": 1}]},
			{"id": "kaart", "ding": "kaart", "vlak": [99, 227.3, 96, 36], "geluid": "kaartje_om", "doet": schud},
			{"id": "toeter", "ding": "toeter", "vlak": [169.2, 181.2, 32.6, 42], "geluid": "toeter_pfff", "doet": [{"beeld": "toeter#stoot0", "ms": 200}, {"beeld": "toeter#zie", "ms": 1200}, {"beeld": "toeter#0", "ms": 100}]},
			{"id": "belletjes", "ding": "belletjes", "vlak": [207.6, 183, 60, 40], "geluid": "belletjes", "doet": [{"beeld": "belletjes#zwaai0", "ms": 130}, {"beeld": "belletjes#zwaai1", "ms": 130}, {"beeld": "belletjes#zwaai0", "ms": 130}, {"beeld": "belletjes#zwaai1", "ms": 130}, {"beeld": "belletjes", "ms": 100}]},
			{"id": "hoopje", "ding": "hoopje", "vlak": [218, 277, 47, 36], "geluid": "zand_op", "doet": [{"beeld": "hoopje#neus0", "ms": 180}, {"beeld": "hoopje#neus1", "ms": 900}, {"beeld": "hoopje#neus0", "ms": 160}, {"geluid": "zand_op"}, {"beeld": "hoopje#0", "ms": 100}]},
			{"id": "krab", "ding": "krab", "vlak": [58, 228.5, 33, 33], "geluid": "klik", "doet": [{"beeld": "krab#klik0", "ms": 150}, {"beeld": "krab#klik1", "ms": 150}, {"beeld": "krab#klik0", "ms": 150}, {"beeld": "krab#rust", "ms": 100}]},
			{"id": "dana", "ding": "dana", "vlak": [2, 134, 82, 90], "geluid": "dolfijn_kek", "doet": range(6).map(func(i: int) -> Dictionary: return {"beeld": "dana#%d" % i, "ms": 130}) + [{"geluid": "plonsje"}, {"beeld": "dana#weg", "ms": 100}]},
			{"id": "watbord", "ding": "watbord", "vlak": [2, 268, 75, 36], "geluid": "klop", "doet": schud}],
		"verstop": [_verstop("bij_het_kaartje", 150, 276), _verstop("bij_het_water", 96, 280), _verstop("voor_links", 76, 330), _verstop("voor_midden", 150, 330)],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Achter.lucht(x, y - BOVEN))
	wolk(196, BOVEN - 34, 44, 5)
	wolk(56, BOVEN - 74, 34, 4)

func bouw() -> void:
	maat(270, 360, NUL)
	for y in range(0, M.EINDER + 1): for x in b: punt(x, y, Achter.lucht(x, y))
	wolk(32, 40, 34, 4)
	wolk(204, 26, 40, 5)
	_plak(Achter.teken(_schaduw), 0, 0)
	vooraan("kist", 40, 384)
	vooraan("plant", 258, 392)
	beeldje("niets", "niets")
	# --- het water
	_los("glinster", Vector2i(0, M.EINDER), _reeks(4), {"ver": true})
	_lus("glinster", range(4), 520)
	_los("toren", M.TOREN, {"schildpad": {}, "0": {"raam": "leeg"}, "duikt": {"raam": "duikt"}, "knipper": {"raam": "knipper"}}, {"ver": true})
	_lus("toren", ["schildpad", "schildpad", "schildpad", "schildpad", "schildpad", "knipper"], 420)
	_straks("pet", Vector2i(286, 46), "pet", {"0": {}, "1": {"draai": 1}}, {"ver": true, "ms": 160})
	_straks("dana", M.DANA, "dana_springt", {}, {"diep": 6, "ms": 130})
	beeldje("dana#weg", "niets")
	for i in 6:
		beeldje("dana#%d" % i, "dana_springt", {"beeld": i})
		beeldje("dana#vangt%d" % i, "dana_vangt", {"beeld": i})
	for q: Array in [["hangt", 0], ["half", 16], ["kop", 34], ["plons", 80]]: beeldje("dana#" + q[0], "dana_hangt", {"zakt": q[1]})
	_straks("danabal", M.DANABAL, "danabal", {"0": {}, "licht0": {"licht": 1}, "licht1": {"licht": 2}}, {"diep": 80, "ms": 260})
	# --- de winkel: het bord, en wat er op de plank staat
	_los("goudbord", Vector2i(M.BORD.get_center().x, M.BORD.end.y), {"": {}, "licht": {"licht": true}}, {"diep": 1})
	_straks("losstreepje", M.STREEPJE, "losstreepje", {"": {}, "wiebel0": {"wiebel": -1}, "wiebel1": {"wiebel": 1}, "los0": {"los": 1}, "los1": {"los": 2}, "los2": {"los": 3}}, {"diep": 60, "ms": 200})
	_los("klok", M.KLOK, _reeks(3), {})
	_lus("klok", [0, 1, 2, 1], 500)
	var kaartje := {"": {}, "glim": {"stand": "glim"}, "half": {"stand": "half"}, "om": {"stand": "om"}}
	_los("lepels", M.LEPELS, kaartje, {"diep": 2})
	_los("knopen", M.KNOPEN, kaartje, {"diep": 2})
	_los("kroontje", M.KROON, kaartje, {"diep": 2})
	# --- de tafel, en wat erop staat
	_los("tafel", Vector2i(180, M.TAFELVOET), {"": {}})
	_op("lamp", M.LAMP, {"0": {}, "1": {"vlam": 1}, "2": {"vlam": 2}, "flakkert": {"flakkert": true}})
	_lus("lamp", [0, 1, 0, 2], 260)
	_op("bal", M.BAL, {"": {}, "glim": {"stand": "glim"}, "weg": {"weg": true}})
	_op("toeter", M.TOETER, {"0": {}, "stoot0": {"stand": 1}, "stoot1": {"stand": 2}, "zie": {"zie": true, "glim": true}, "om": {"kaart": "om"}}, 1)
	_op("rekje", M.REK, {"": {}})
	_op("belletjes", M.REK, {"": {}, "zwaai0": {"zwaai": 1}, "zwaai1": {"zwaai": -1}, "om": {"stand": "om"}}, 1)
	_los("kaart", Vector2i(M.KAART.get_center().x, M.KAART.end.y), {"dof": {"stand": "dof"}, "": {}, "half": {"stand": "half"}, "licht": {"stand": "licht"}}, {"diep": 3})
	_straks("trapje", M.LADDER, "trapje", {"": {}})
	# --- op de grond
	_straks("gat", M.GAT, "gat", {"0": {"stand": 0}, "1": {"stand": 1}, "2": {"stand": 2}, "open": {}, "kleed": {"stand": "kleed"}}, {"diep": -8, "ms": 110})
	_los("hoopje", M.HOOPJE, {"0": {}, "neus0": {"neus": 1}, "neus1": {"neus": 2}, "schud0": {"breed": 1}, "schud1": {"breed": -1}}, {"ms": 120})
	_straks("potje", M.POTJE, "potje", {"": {}, "glim": {"stand": "glim"}})
	_straks("lepel", M.LEPEL, "lepel", {"ligt": {}, "draai1": {"draai": 1}, "draai2": {"draai": 2}, "draai3": {"draai": 3}})
	_straks("rolbal", M.BAL, "rolbal", {"0": {}, "1": {"draai": 1}, "2": {"draai": 2}, "3": {"draai": 3}}, {"diep": 60, "ms": 80})
	_straks("krab", M.KRAB, "krab", {"rust": {}, "klik0": {"doet": "knipA"}, "klik1": {"doet": "knipB"}, "bordje": {"bordje": true}, "bordje_knip": {"bordje": true, "doet": "knipA"}})
	_straks("watbord", M.WAT, "watbord", {"maa": {"links": false}, "dhaa": {"rechts": false}, "los": {"open": 4}, "bijna": {"open": 2}, "heel": {}, "licht": {"licht": true}})
	for d in dingen: if ERBIJ.has(d.id): d["loop"] = _waar(ERBIJ[d.id])
	_bezet()

## Waar niemand kan lopen: vlak voor de tafel, op het gat, en waar het bordje ligt.
func _bezet() -> void:
	for q: Array in [[96, 262, 270], [204, 252, 288], [204, 252, 296], [10, 70, 300], [226, 256, 309]]:
		for x in range(q[0], q[1] + 1, 9):
			var w := voxel(x, q[2])
			blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])

## De winkel geeft een strook schaduw op de stenen, onder het zonnescherm; daarbuiten schijnt de zon.
func _schaduw(x: int, y: int) -> float:
	var p := Vector2(x + 0.5, y + 0.5)
	if x > M.KANT - (y - M.KADE) / 2 and y < 276.0 + 2.0 * sin(x * 0.3): return 1.8
	if ((p - Vector2(M.WAT.x, M.WAT.y)) / Vector2(36, 3)).length() < 1.0: return 0.0
	return 0.2

# ------------------------------------------------------------------ dingen neerzetten

## Iets op het tafelblad: `erop` is hoe ver vooraan het daar staat.
func _op(id_: String, px: Vector2i, beelden: Dictionary, erop := 0, op := {}) -> void: _los(id_, px, beelden, op.merged({"diep": M.TAFELVOET + 2 + erop - px.y}))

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
	dingen.append({"id": id_, "plaat": namen[0] if not namen.is_empty() else "niets", "x": w.x, "z": w.y, "y": 0, "d": op.get("diep", 0), "ver": op.get("ver", false), "beeld": [namen[0] if not namen.is_empty() else "niets"], "ms": op.get("ms", 200), "lus": false})

## Laat een ding uit zichzelf bewegen: de beeldjes `rij` om de beurt.
func _lus(id_: String, rij: Array, ms: int) -> void:
	for d in dingen:
		if d.id == id_: d.merge({"beeld": rij.map(func(k: Variant) -> String: return "%s#%s" % [id_, k]), "ms": ms, "lus": true}, true)

## Een ding dat er nog niet is: zijn plek staat klaar, en met r.beeld("<id>", "<id>#...") verschijnt het.
func _straks(id_: String, px: Vector2i, model: String, beelden: Dictionary, op := {}) -> void:
	_los(id_, px, beelden, op.merged({"model": model}))
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
