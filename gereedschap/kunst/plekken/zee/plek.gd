# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Op zee (verhaal 6, hoofdstukje 3 en 4, en het laatste beeld van 5): een boot van opzij, met jullie erin. Zoals hij in plek.json staat is het helder, bij de rots: rechts de lage rots met het bord en de
## schapen, en erachter de toren. spel/plekken/zee/zee.gd maakt er open zee van (hoofdstukje 3) of hangt er wolken voor (het begin van 4). Er is geen uitgang: je kunt hier niet weglopen.
## Waar alles ligt: maten.gd. De punten die het verhaal nodig heeft: spel/plekken/zee/zee.json (test_zee.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Achter := preload("achter.gd")
const Boot := preload("boot.gd")
const NUL := M.NUL

static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

## Wie waar staat: [x, y, kijkt], en voor wie hoger staat ook hoe hoog in pixels. In de boot staat iedereen op de bodem: de rand zit ervoor. qamar_nest: op de omloop van de toren.
const STAAN := {"speler": [40, 262, 0], "maatje": [88, 259, 0], "qamar_rand": [142, 260, 3], "qamar_nest": [211, 216, 3, 79], "walvis": [220, 300, 0, -8, 8]}      # de walvis ligt op rij 308; gemeten wordt vanaf 300, anders schuift een kleine tablet de meeuw uit beeld
const ALLES := ["trap", "boot", "mast", "zeil", "vlag", "meeuw", "touw", "oogbord", "nestkaart", "rotsbord", "schapen", "toren", "water", "zee", "haven", "walvis"]      ## bij al deze blijft ieder zitten waar hij zit

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN:
		var q: Array = STAAN[n]
		staan[n] = _v(q[0], q[1]) + [q[2]] + ([q[3] / 2.0] + q.slice(4) if q.size() > 3 else [])
	for n: String in ALLES: staan["stip_" + n] = staan["maatje"]
	var om := func(id_: String, rij: Array, ms: int) -> Array: return rij.map(func(n: String) -> Dictionary: return {"beeld": id_ + n, "ms": ms})
	return {
		"naam": "Op zee", "gebied": "zee", "geluid": "open_zee", "avond": true,
		"vloer": [[28, 257], [140, 257], [140, 268], [28, 268]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "bij": {"walvis": staan["speler"].slice(0, 2), "qamar_rand": staan["speler"].slice(0, 2), "maatje": staan["speler"].slice(0, 2)}, "eigen_zit": staan.keys(), "uitgangen": [], "verstop": [["voor_links", 60, 330], ["voor_midden", 120, 334], ["voor_rechts", 200, 330], ["bij_de_boot", 176, 300]].map(func(q: Array) -> Dictionary: return {"id": q[0], "x": _v(q[1], q[2])[0], "z": _v(q[1], q[2])[1], "y": 0, "achter": ""}),
		"grapjes": [
			{"id": "vlag", "ding": "vlag", "vlak": [80, 104, 66, 32], "geluid": "wapper", "doet": [{"schud": 1}]},
			{"id": "mast", "ding": "mast", "vlak": [68, 108, 32, 150], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "zeil", "ding": "zeil", "vlak": [36, 133, 96, 58], "geluid": "doek", "doet": om.call("zeil", ["#half", "#bol", "#half", "#slap"], 220)},
			{"id": "meeuw", "ding": "meeuw", "vlak": [46, 74, 56, 56], "geluid": "meeuw", "doet": [{"beeld": "meeuw#roept", "ms": 700}, {"beeld": "meeuw#zit", "ms": 100}]},
			{"id": "boot", "ding": "boot", "vlak": [6, 258, 158, 30], "geluid": "klots", "doet": [{"schud": 1}]},
			{"id": "touw", "ding": "touw", "vlak": [106, 246, 78, 56], "geluid": "touw", "doet": [{"schud": 1}]},
			{"id": "nestkaart", "ding": "nestkaart", "vlak": [101, 233, 54, 52], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "oogbord", "ding": "oogbord", "vlak": [176, 170, 64, 48], "geluid": "tinkel", "doet": [{"schud": 1}]},
			{"id": "rotsbord", "ding": "rotsbord", "vlak": [116, 151, 92, 94], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "schapen", "ding": "schapen", "vlak": [118, 198, 86, 42], "geluid": "schaap", "doet": om.call("schapen", ["#kijkt"], 900) + om.call("schapen", ["#graast0", "#graast1", "#graast0"], 260)},
			{"id": "toren", "ding": "toren", "vlak": [200, 72, 70, 144], "geluid": "klop", "doet": om.call("toren", ["#knipper"], 160) + om.call("toren", ["#schildpad"], 500) + om.call("toren", ["#knipper", "#schildpad"], 160)},
			{"id": "trap", "ding": "trots", "vlak": [212, 214, 56, 44], "geluid": "plonsje", "doet": [{"schud": 1}]},
			{"id": "haven", "ding": "haven", "vlak": [0, 74, 78, 58], "geluid": "plop", "doet": [{"schud": 1}]},
			{"id": "zee", "ding": "zee", "vlak": [164, 218, 106, 66], "geluid": "plonsje", "doet": range(4).map(func(i: int) -> Dictionary: return {"beeld": "zee#%d" % i, "ms": 170}) + [{"beeld": "zee#4", "ms": 60}]},
			{"id": "water", "ding": "water", "vlak": [0, 280, 270, 30], "geluid": "plonsje", "doet": range(4).map(func(i: int) -> Dictionary: return {"beeld": "water#%d" % i, "ms": 170}) + [{"beeld": "water#4", "ms": 60}]}],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Achter.lucht(x, y - BOVEN, avond))
	if avond: _sterren(BOVEN)
	else: wolk(196, BOVEN - 44, 44, 5)

func _sterren(schuif: int) -> void:
	for y in b if schuif > 0 else M.EINDER: if y < h: for x in b: if Achter.ster(x, y - schuif) and (Vector2(x, y - schuif) - Achter.MAAN).length() > 38.0: punt(x, y, Color("#E8ECFF") if (x + y) % 3 else Color("#A9B6DE"))

func bouw() -> void:
	maat(270, 360, NUL)
	for y in M.EINDER: for x in b: punt(x, y, Achter.lucht(x, y, avond))
	if avond: _sterren(0)
	else:
		wolk(34, 40, 44, 3)
		wolk(214, 58, 34, 7)
	for y in range(M.EINDER, 360): for x in b: punt(x, y, Achter.zee(x, y, avond))
	beeldje("niets", "niets")
	# --- in de verte
	_straks("haven", M.HAVEN, "haven", {"zwaait0": {}, "zwaait1": {"zwaait": 1}, "kleiner": {"ver": 1}, "ver": {"ver": 2}}, {"ver": true, "ms": 300})
	_straks("torenvoet", M.VOET, "torenvoet", {"0": {}, "1": {"beeld": 1}}, {"ver": true, "ms": 1400})
	# --- rechts
	var droog := {}
	for i in 7: droog["droog%d" % i] = {"droog": i}
	_los("trots", M.TROTS, droog, {"diep": -30})
	_los("toren", M.TOREN, {"schildpad": {}, "knipper": {"raam": "knipper"}, "leeg": {"raam": "leeg"}, "wuift0": {"raam": "wuift0"}, "wuift1": {"raam": "wuift1"}, "wijst": {"raam": "wijst"}, "licht": {"licht": true}, "uit": {"raam": "leeg"}}, {"ms": 260})
	_lus("toren", ["schildpad", "schildpad", "schildpad", "schildpad", "schildpad", "schildpad", "knipper"], 420)
	_los("deurbord", M.TOREN, {"": {}}, {"diep": 1})
	_straks("nestlicht", Vector2i(211, 217), "lichtkrans", {"0": {}, "1": {"beeld": 1}}, {"ms": 420, "op": 102, "diep": -2})
	_los("rots", M.ROTS, {"": {}})
	_los("rotsbord", M.ROTS, {"": {}, "licht": {"licht": true}}, {"diep": 1})
	_los("schapen", M.ROTS, {"graast0": {"doet": "graast0"}, "graast1": {"doet": "graast1"}, "kijkt": {"doet": "kijkt"}, "mee0": {"doet": "mee0"}, "mee1": {"doet": "mee1"}}, {"diep": 2, "ms": 700})
	_lus("schapen", ["graast0", "graast0", "graast1", "graast0", "graast1"], 700)
	for q: Array in [["zee", [216, 236]], ["water", [118, 303]]]:
		var kring := {}
		for i in 4: kring[str(i)] = {"beeld": i}
		_los(q[0], Vector2i(q[1][0], q[1][1]), kring, {"model": "kring", "ver": true})
		beeldje(q[0] + "#4", "niets")
		dingen[-1].merge({"plaat": q[0] + "#4", "beeld": [q[0] + "#4"]} if q[0] == "water" else {"plaat": "niets", "beeld": ["niets"]}, true)      # er is niets te zien, en toch valt er te tikken. zee: alleen midden op zee, want bij de rots ligt daar de trap
	# --- de boot, van achter naar voren
	_los("binnen", M.BOOT, {"": {}}, {"diep": -46})
	_los("mast", M.BOOT, {"": {}}, {"diep": -45})
	_los("zeil", M.BOOT, {"slap": {"bol": 0}, "half": {"bol": 1}, "bol": {"bol": 2}}, {"diep": -44})
	var vlag := {"slap": {"slap": true}}
	for kleur: String in ["grijs", "blauw"]: for i in 4: vlag["%s%d" % [kleur, i]] = {"waait": i, "blauw": kleur == "blauw"}
	_los("vlag", M.BOOT, vlag, {"diep": -43, "ms": 260})
	_los("meeuw", M.BOOT, {"zit": {}, "knipper": {"doet": "knipper"}, "kijkt": {"doet": "kijk"}, "roept": {"doet": "roept"}, "vliegt0": {"doet": "vliegA"}, "vliegt1": {"doet": "vliegB"}}, {"diep": -42, "op": Boot.MAST + 2, "ms": 190})
	_los("boot", M.BOOT, {"stil": {"water": true}, "vaart0": {"water": true, "schuim": 1}, "vaart1": {"water": true, "schuim": 2}}, {"model": "romp", "ms": 260})
	_straks("touw", M.BOOT, "touw", {"slap": {}, "slap_licht": {"licht": true}, "strak0": {"strak": 1, "licht": true}, "strak1": {"strak": 2, "licht": true}, "kaal": {"kaal": true}, "kaalstrak0": {"strak": 1, "kaal": true}, "kaalstrak1": {"strak": 2, "kaal": true}}, {"diep": 14, "ms": 240})
	_straks("nestkaart", M.BOOT, "nestkaart", {"dof": {}, "licht": {"licht": true}}, {"diep": 15})
	_straks("oogbord", Vector2i(208, 194), "oogbord", {"dof": {}, "licht": {"licht": true}}, {"diep": 60})
	for i in 3: beeldje("vlokje#%d" % i, "vlokje", {"soort": i})      # los: zo rollen de wolken weg (zee.gd)
	for d in dingen: d["loop"] = _v(STAAN["speler"][0], STAAN["speler"][1])

# ------------------------------------------------------------------ dingen neerzetten

## Een los ding op pixel `px`, met al zijn beeldjes: {naam: instellingen}; het eerste staat er. De platen heten "<id>#<naam>", of "<id>" zonder naam.
## `diep`: sorteer hem alsof hij zoveel rijen dichterbij staat. `op`: zoveel rijen boven dat punt.
func _los(id_: String, px: Vector2i, beelden: Dictionary, op := {}) -> void:
	var namen: Array = beelden.keys().map(func(n: String) -> String: return id_ if n == "" else id_ + "#" + n)
	for i in namen.size():
		beeldje(namen[i], op.get("model", id_), beelden.values()[i])
		if op.has("op"): platen[namen[i]] = Art.Plaat.new(platen[namen[i]].img, platen[namen[i]].dx, platen[namen[i]].dy - int(op["op"]))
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
