# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het hutje van de beer op het strand, van binnen en recht van voren gezien (verhaal 4, hoofdstukje 2). Het is er schemerig: door de kieren tussen de planken valt de zon in strepen. Het bed is bijna zo
## breed als het beeld, en op zijn hoge achterkant zit het bord. Erboven een raampje met een luik, met een streng knoflook ernaast; links vooraan een tafeltje met een ijsje; rechts de deur naar het strand.
## Waar alles staat: maten.gd. De punten die het verhaal nodig heeft: spel/plekken/beerhut/beerhut.json (test_beerhut.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const NUL := M.NUL

## Een plek op de grond in voxels, van een pixel.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

## Wie in bed ligt: hij hangt in beeld op rij `py`, en telt mee alsof hij op rij `rij` staat.
static func _op(p: Vector2i, rij: float, kijkt := 0) -> Array: return _v(p.x, rij) + [kijkt, (rij - p.y) / 2.0]
static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

const LAAG := {"bed": 246, "kussen": 247, "uil": 248, "beer": 250, "deken": 252, "erop": 253}      ## de rijen van alles in en op het bed, van achter naar voren

## Wie waar staat: [x, y, kijkt]. Niemand staat lager dan rij 308: dan schuift een staande tablet niet verder dan rij 84, en blijft het luik heel in beeld. Jij en Stip staan rechts van de beer, op en naast het kleed. Voor het bord, het ijsje en het raampje komt nooit iemand.
const STAAN := {
	"speler": [181, 308, 0], "maatje": [235, 308, 3], "beer": [M.BEER.x, M.BEER.y, 0], "beer_op": [120, 296, 0], "deur": [236, 262, 3],
	"stip_bed": [235, 308, 2], "stip_ijsje": [102, 308, 3], "stip_deur": [206, 270, 1],
}
const WIJST := {"bedbord": "bed", "deken": "bed", "raampje": "bed", "knoflook": "bed", "beer": "bed", "sloffen": "bed", "tafeltje": "ijsje"}      ## Stip wijst dat aan vanaf dezelfde plaats
const BIJ := {"beer": "speler", "beer_bed": "speler", "beer_overeind": "speler", "beer_op": "speler"}      ## waar jij staat als je met de beer praat
const ERBIJ := {"bed": "speler", "bedbord": "speler", "deken": "speler", "raampje": "speler", "knoflook": "speler", "sloffen": "speler", "ijsje": "speler", "tafeltje": "speler", "boei": "speler"}

static func _waar(q: String) -> Array: return _v(STAAN[q][0], STAAN[q][1])

func gegevens() -> Dictionary:
	var staan := {"beer_bed": _op(M.BEER_BED, LAAG["beer"]), "beer_overeind": _op(M.BEER_OVEREIND, LAAG["beer"])}
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	for n: String in WIJST: staan["stip_" + n] = staan["stip_" + WIJST[n]]
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	return {
		"naam": "Het hutje van de beer", "gebied": "strand", "binnen": true, "geluid": "zee", "grond": "hout",
		"vloer": [_v(8, 256), _v(264, 256), _v(264, 320), _v(8, 320)],
		"staan": staan, "bij": bij,
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"),
		"uitgangen": [{"id": "strand", "naar": "strand", "vlak": [218, 140, 50, 84], "loop": _v(240, 258), "richting": "achter", "binnen": _waar("speler")}],
		"grapjes": [
			# het bed, het bord en de deken liggen over elkaar heen: de plaat zelf zegt wat je raakt
			{"id": "bed", "ding": "bed", "vlak": [0, 120, 212, 132], "geluid": "krak", "doet": [{"schud": 1}]},
			{"id": "bedbord", "ding": "bedbord", "vlak": [57, 112, 86, 50], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 2}]},
			{"id": "deken", "ding": "deken", "vlak": [4, 166, 204, 76], "geluid": "doek", "doet": [{"beeld": "deken#bobbel2", "ms": 180}, {"beeld": "deken#bobbels", "ms": 160}, {"beeld": "deken#bobbel0", "ms": 180}, {"beeld": "deken#bobbels", "ms": 160}, {"beeld": "deken#bobbel1", "ms": 200}, {"beeld": "deken#bobbels", "ms": 100}]},
			# dit vlak begint hoog op de wand: zo schuift een staande tablet niet verder dan rij 84, en is het luik heel te zien
			{"id": "raampje", "ding": "raampje", "vlak": [150, 60, 56, 68], "geluid": "krak", "doet": [{"beeld": "raampje#kier", "ms": 700}, {"geluid": "klop"}, {"beeld": "raampje#dicht", "ms": 100}]},
			{"id": "knoflook", "ding": "knoflook", "vlak": [210, 84, 38, 50], "geluid": "plop", "doet": [{"beeld": "knoflook#wiebel0", "ms": 150}, {"beeld": "knoflook#wiebel1", "ms": 150}, {"beeld": "knoflook#wiebel0", "ms": 170}, {"beeld": "knoflook#wiebel1", "ms": 190}, {"beeld": "knoflook", "ms": 100}]},
			{"id": "ijsje", "ding": "ijsje", "vlak": [2, 212, 84, 62], "geluid": "klik", "doet": [{"schud": 1}]},
			{"id": "tafeltje", "ding": "tafeltje", "vlak": [2, 278.05, 80, 36], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "sloffen", "ding": "sloffen", "vlak": [194, 230, 40, 36], "geluid": "plop", "doet": [{"beeld": "sloffen#hop1", "ms": 130}, {"beeld": "sloffen", "ms": 90}, {"beeld": "sloffen#hop2", "ms": 130}, {"beeld": "sloffen", "ms": 100}]},
			{"id": "boei", "ding": "boei", "vlak": [15, 88, 36, 36], "geluid": "klop", "doet": [{"beeld": "boei#wiebel0", "ms": 150}, {"beeld": "boei#wiebel1", "ms": 170}, {"beeld": "boei#wiebel0", "ms": 190}, {"beeld": "boei", "ms": 100}]}],
		"verstop": [_verstop("onder_het_bed", 30, 260), _verstop("bij_de_deur", 252, 262), _verstop("voor_links", 34, 326), _verstop("op_het_kleed", 142, 326)],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img: Image = Kamer.teken().klaar(func(x: int, y: int) -> float: return Kamer.licht(x, y - Kamer.BOVEN))
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

func _schilder() -> void:
	var img: Image = Kamer.teken().klaar(func(x: int, y: int) -> float: return Kamer.licht(x, y - Kamer.BOVEN) + Kamer.schaduw(x, y - Kamer.BOVEN))
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + Kamer.BOVEN))
			_laag[y * b + x] = GROND if y >= M.GROND else MUUR

func bouw() -> void:
	maat(270, 360, NUL)
	na_grond(_schilder)
	beeldje("niets", "niets")
	# --- aan de wand
	var ver := {"ver": true}
	_los("boei", M.BOEI, {"": {}, "wiebel0": {"wiebel": -1}, "wiebel1": {"wiebel": 1}}, ver)
	_los("raampje", M.RAAMVOET, {"dicht": {}, "kier": {"stand": "kier"}, "half": {"stand": "half"}, "open": {"stand": "open"}, "ogen0": {"stand": "ogen"}, "ogen1": {"stand": "ogendicht"}, "uilen": {"stand": "uilen"}}, ver)
	_los("knoflook", M.KNOFLOOK, {"": {}, "wiebel0": {"wiebel": -1}, "wiebel1": {"wiebel": 1}, "weg": {"weg": true}}, ver)
	_los("deur", Vector2i(M.DEUR.get_center().x, M.DEUR.end.y), {"dicht": {}, "kier": {"stand": "kier"}, "open": {"stand": "open"}}, ver)
	# --- het bed, van achter naar voren; de beer ligt tussen het kussen en de deken
	_los("bed", M.BEDVOET, {"": {}}, {"rij": LAAG["bed"]})
	_los("bedbord", M.BEDVOET, {"": {}, "licht": {"licht": true}}, {"rij": LAAG["bed"] + 0.5})
	_straks("kussen", M.BEDVOET, "kussen", {"0": {}}, {"rij": LAAG["kussen"]})
	for i in 3:
		var standen := {}
		for s: String in ["kijkt", "knipper", "oehoe", "scheef", "snavel", "vliegt0", "vliegt1", "ver"]: standen[s] = {"nr": i, "stand": s}
		_straks("uil_%d" % i, M.UILEN[i], "uil", standen, {"rij": LAAG["uil"] + i * 0.2, "ms": 130})
	var deken := {}
	for s: String in ["bobbels", "bobbel0", "bobbel1", "bobbel2", "plat", "slaapt0", "slaapt1", "overeind"]: deken[s] = {"stand": s}
	_los("deken", M.BEDVOET, deken, {"rij": LAAG["deken"], "ms": 900})
	_straks("knoflook_bed", M.BEDVOET, "knoflook_bed", {"0": {}}, {"rij": LAAG["erop"]})
	# --- op de vloer
	_los("sloffen", M.SLOFFEN, {"": {}, "hop1": {"hop": 1}, "hop2": {"hop": 2}})
	beeldje("sloffen#weg", "niets")
	_los("tafeltje", Vector2i(M.TAFEL.get_center().x, M.TAFEL.end.y), {"": {}})
	_los("ijsje", M.IJS, {"vol": {}, "gelikt": {"lik": true}, "twee": {"bollen": 2}, "bakje": {"bollen": 0}, "smelt0": {"smelt": 1}, "smelt1": {"smelt": 2}, "leeg": {"smelt": 3, "bollen": 0}, "weg": {"weg": true}}, {"rij": M.TAFEL.end.y + 0.5})
	# --- het licht
	_straks("zonlicht", M.RAAMVOET, "zonlicht", {"kier": {"stand": "kier"}, "open": {}}, {"rij": M.BEER.y + 6})
	_los("stofjes", Vector2i(20, 90), _reeks(6), {"rij": 600})
	_lus("stofjes", range(6), 420)
	for d in dingen: if ERBIJ.has(d.id): d["loop"] = _waar(ERBIJ[d.id])
	_bezet()

## Waar niemand kan lopen: het bed, het tafeltje, en waar de beer zit.
func _bezet() -> void:
	for q: Array in [[4, 196, 252], [4, 82, 296], [92, 146, 284]]:
		for x in range(q[0], q[1] + 1, 9):
			var w := voxel(x, q[2])
			blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])

# ------------------------------------------------------------------ dingen neerzetten

static func _reeks(n: int) -> Dictionary:
	var uit := {}
	for i in n: uit[str(i)] = {"beeld": i}
	return uit

## Een los ding op pixel `px`, met al zijn beeldjes: {naam: instellingen}; het eerste staat er. De platen heten "<id>#<naam>", of "<id>" zonder naam.
## `rij`: sorteer hem alsof hij op die rij staat, in plaats van op zijn voetpunt.
func _los(id_: String, px: Vector2i, beelden: Dictionary, op := {}) -> void:
	var namen: Array = beelden.keys().map(func(n: String) -> String: return id_ if n == "" else id_ + "#" + n)
	for i in namen.size(): beeldje(namen[i], op.get("model", id_), beelden.values()[i])
	var w := voxel(px.x, px.y)
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op["rij"] - px.y if op.has("rij") else 0, "ver": op.get("ver", false), "beeld": [namen[0]], "ms": op.get("ms", 200), "lus": false})

## Laat een ding uit zichzelf bewegen: de beeldjes `rij` om de beurt.
func _lus(id_: String, rij: Array, ms: int) -> void:
	for d in dingen:
		if d.id == id_: d.merge({"beeld": rij.map(func(k: Variant) -> String: return "%s#%s" % [id_, k]), "ms": ms, "lus": true}, true)

## Een ding dat er nog niet is: zijn plek staat klaar, en met r.beeld("<id>", "<id>#...") verschijnt het.
func _straks(id_: String, px: Vector2i, model: String, beelden: Dictionary, op := {}) -> void:
	_los(id_, px, beelden, op.merged({"model": model}))
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
