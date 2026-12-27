# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Boven op de berg, in de ochtend (verhaal 5, hoofdstukje 2), recht van voren. Boven hangt een balk over de hele breedte: links het bord, in het midden de bel, en rechts loopt een touw naar beneden, vrij van de bel.
## Erachter en eronder de hele stad van boven, met de zee en de toren. Vooraan het gras van de top, met plaats voor een hoopje zand.
## Waar alles staat: maten.gd. De punten die het verhaal en het luiden nodig hebben: spel/plekken/berg/berg.json (test_berg.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Achter := preload("achter.gd")
const NUL := M.NUL

## Een plek op de grond in voxels, van een pixel.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

## Wie waar staat: [x, y, kijkt], en soms hoe hoog. Jij staat naast het touw, met het eind op schouderhoogte; de mol komt links omhoog, met zijn hoopje om zich heen (goudsmid@hoopje); Rana kijkt vanaf de rand naar beneden, en roetsjt daar de berg af.
const STAAN := {
	"speler": [172, 313, 2], "maatje": [122, 314, 2],
	"rana": [66, 304, 0], "rana_rand": [40, 278, 2], "goudsmid": [M.HOOP.x, M.HOOP.y, 0], "bij_het_hoopje": [118, 312, 3],
	"stip_touw": [122, 314, 2], "stip_bel": [122, 314, 2], "stip_belbord": [122, 314, 2], "stip_stad": [122, 314, 2], "stip_hoopje": [122, 314, 3],
}
const BIJ := {"rana": "speler", "rana_rand": "maatje", "goudsmid": "maatje"}
const ERBIJ := {"touw": "speler", "bel": "speler", "belbord": "speler", "balk": "speler", "hoopje": "bij_het_hoopje", "deurtjes": "speler"}

static func _waar(q: Variant) -> Array: return _v(STAAN[q][0], STAAN[q][1]) if q is String else _v(q[0], q[1])

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	return {
		"naam": "De berg", "gebied": "strand", "geluid": "berg",
		"vloer": [[8, 276], [262, 276], [262, 318], [8, 318]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "bij": bij,
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"),
		"uitgangen": [{"id": "brug", "naar": "brug", "vlak": [234, 246, 36, 56], "loop": _v(246, 296), "richting": "rechts", "binnen": _waar("speler"), "buiten": _v(300, 290)}],
		"grapjes": [
			{"id": "belbord", "ding": "belbord", "vlak": [13, 108, 76, 44], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "bel", "ding": "bel", "vlak": [94, 106, 64, 66], "geluid": "bel_dof", "doet": [{"beeld": "bel#links", "ms": 170}, {"beeld": "bel#0", "ms": 120}, {"beeld": "bel#rechts", "ms": 170}, {"beeld": "bel#0", "ms": 120}]},
			{"id": "touw", "ding": "touw", "vlak": [194, 108, 40, 165], "geluid": "krak", "doet": [{"beeld": "touw#links", "ms": 160}, {"beeld": "touw#0", "ms": 120}, {"beeld": "touw#rechts", "ms": 160}, {"beeld": "touw#0", "ms": 120}]},
			{"id": "balk", "ding": "balk", "vlak": [194, 82, 40, 36], "geluid": "krak", "doet": [{"schud": 1}]},
			{"id": "stad", "ding": "deurtjes", "vlak": [4, 214, 186, 36], "geluid": "hokje_open", "doet": [{"beeld": "deurtjes#0", "ms": 420}, {"beeld": "deurtjes#1", "ms": 1200}, {"beeld": "deurtjes#0", "ms": 260}, {"beeld": "deurtjes#dicht", "ms": 60}]},
			{"id": "fontein", "ding": "fontein", "vlak": [96, 177, 52, 37], "geluid": "plonsje", "doet": [{"beeld": "fontein#hoog", "ms": 420}, {"beeld": "fontein#0", "ms": 110}, {"beeld": "fontein#hoog", "ms": 420}, {"beeld": "fontein#0", "ms": 60}]},
			{"id": "toren", "ding": "toren", "vlak": [158, 108, 36, 48], "geluid": "plop", "doet": [{"beeld": "toren#duikt", "ms": 130}, {"beeld": "toren#leeg", "ms": 1300}, {"beeld": "toren#duikt", "ms": 260}, {"beeld": "toren#0", "ms": 100}]},
			{"id": "hoopje", "ding": "hoopje", "vlak": [M.HOOP.x - 23, M.HOOP.y - 28, 46, 36], "geluid": "zand_schuift", "doet": [{"deeltjes": "stof", "aantal": 5}, {"schud": 2}, {"schud": 1}]}],
		"verstop": [_verstop("bij_de_steen", 150, 290), _verstop("bij_de_rand", 96, 290), _verstop("voor_links", 76, 330), _verstop("voor_midden", 140, 330)],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Achter.lucht(x, y - BOVEN))
	wolk(70, BOVEN - 40, 46, 5)
	wolk(210, BOVEN - 84, 34, 4)

func bouw() -> void:
	maat(270, 360, NUL)
	for y in range(0, M.EINDER + 1): for x in b: punt(x, y, Achter.lucht(x, y))
	wolk(66, 62, 44, 3)
	wolk(196, 42, 34, 6)
	_plak(Achter.teken(), 0, 0)
	beeldje("niets", "niets")
	# --- in de stad beneden
	_los("deurtjes", Vector2i(0, 0), {"dicht": {"stand": 2}, "0": {}, "1": {"stand": 1}}, {"ver": true})
	_los("fontein", Vector2i(M.FONTEIN), {"0": {}, "1": {"stand": 1}, "hoog": {"stand": 2}}, {"ver": true})
	_lus("fontein", [0, 1], 240)
	_los("toren", M.TOREN, {"0": {}, "duikt": {"raam": "duikt"}, "leeg": {"raam": "leeg"}}, {"ver": true})
	_straks("spoor", Vector2i(0, 0), "spoor", _reeks(6, "tot"), {"ver": true})
	_straks("volk", Vector2i(0, 0), "volk", _reeks(6, "stand"), {"ver": true, "ms": 170})
	_straks("rook", Vector2i(M.PIJP), "rook", _reeks(4, "stand"), {"ver": true, "ms": 260})
	# --- de balk, met wat eraan hangt
	_los("bel", M.HAAK, {"0": {}, "wind0": {"scheef": 2}, "wind1": {"scheef": -2}, "links": {"scheef": 12}, "rechts": {"scheef": -12}}, {"diep": 268 - M.HAAK.y, "ms": 700})
	_lus("bel", ["0", "0", "0", "wind0", "0", "wind1"], 620)
	_los("touw", M.TOUW, {"0": {}, "links": {"waai": -4}, "rechts": {"waai": 4}}, {"diep": 269 - M.TOUW.y})
	_los("balk", Vector2i(135, M.PAALVOET), {"": {}})
	_los("belbord", Vector2i(M.HOUT.get_center().x, M.HOUT.end.y), {"": {}, "licht": {"licht": true}}, {"diep": 270 - M.HOUT.end.y})
	# --- op de top
	_straks("hoopje", M.HOOP, "hoopje", {"0": {}, "schud0": {"schud": 2.5}, "schud1": {"schud": -2.5}, "komt0": {"breed": 28, "hoog": 6}, "komt1": {"breed": 44, "hoog": 11}, "gat": {"gat": true}})
	for d in dingen: if ERBIJ.has(d.id): d["loop"] = _waar(ERBIJ[d.id])

static func _reeks(n: int, wat: String) -> Dictionary:
	var uit := {}
	for i in n: uit[str(i)] = {wat: i}
	return uit

# ------------------------------------------------------------------ dingen neerzetten

## Een los ding op pixel `px`, met al zijn beeldjes: {naam: instellingen}; het eerste staat er. De platen heten "<id>#<naam>", of "<id>" zonder naam.
## `diep`: sorteer hem alsof hij zoveel rijen dichterbij staat. `ver`: hij ligt achter alles.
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
