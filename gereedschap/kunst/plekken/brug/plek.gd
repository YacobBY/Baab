# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De brug, vroeg in de ochtend (verhaal 5, hoofdstukje 2), recht van voren. Vooraan het eind van de stad, dan een smal en diep water, en aan de overkant een berg met een bel erop, heel klein. De brug staat rechtop
## aan zijn kettingen: je kijkt tegen de onderkant. Zijn bord hangt ervoor, aan de balk van de poort, en blijft daar hangen als de brug ligt. Zoals hij in plek.json staat is de brug omhoog.
## Waar alles staat: maten.gd. De punten die het verhaal nodig heeft: spel/plekken/brug/brug.json (test_brug.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Achter := preload("achter.gd")
const NUL := M.NUL

## Een plek op de grond in voxels, van een pixel.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

## Wie waar staat: [x, y, kijkt], en soms hoe hoog. Vooraan jij en Stip; `over` is aan de overkant, tussen de palen; Rana staat met haar hoopje, en in haar mand: die zitten in haar plaatje (rana@hoopje, rana@broodmand).
const STAAN := {
	"speler": [142, 313, 2], "maatje": [94, 314, 2], "rand": [164, 300, 2],
	"rana_mand": [M.MAND.x, M.MAND.y + 1, 0], "rana": [68, 306, 0], "rana_brug": [175, 262, 0], "rana_hoop": [M.HOOP.x, M.HOOP.y, 0], "rana_hoop_opzij": [M.HOOP.x - 14, M.HOOP.y, 0],
	"over": [152, 236, 1], "over_maatje": [196, 235, 1],
	"stip_brug": [112, 312, 2], "stip_verrebel": [112, 312, 2], "stip_water": [112, 312, 2], "stip_mand": [80, 314, 1], "stip_over": [196, 235, 1],
}
const WIJST := {"brugbord": "brug", "brugpoort": "brug", "berg": "verrebel", "broodmand": "mand", "hoopje_0": "over", "hoopje_1": "over", "hoopje_2": "over", "hoopbord": "over", "padbord": "over"}
const BIJ := {"rana": "maatje", "rana_mand": "maatje", "rana_hoop": "over", "rana_hoop_opzij": "over", "rana_brug": "rand"}
const ERBIJ := {"brug": "rand", "brugbord": "rand", "verrebel": "speler", "berg": "speler", "broodmand": "maatje", "paal": "speler", "vis": "speler", "hoopje_0": "over", "hoopje_1": "over", "hoopje_2": "over", "hoopbord": "over", "padbord": "over"}

static func _waar(q: Variant) -> Array: return _v(STAAN[q][0], STAAN[q][1]) if q is String else _v(q[0], q[1])

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	for n: String in WIJST: staan["stip_" + n] = staan["stip_" + WIJST[n]]
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	var schud := [{"schud": 1}]
	var hoopje := func(i: int) -> Dictionary:
		var m: Vector2i = ([M.HOOP] + M.HOOPJES)[i]
		return {"id": "hoopje_%d" % i, "ding": "hoopje_%d" % i, "vlak": [m.x - 22, m.y - 27, 44, 36], "geluid": "zand_schuift", "doet": [{"beeld": "hoopje_%d#schud0" % i, "ms": 120}, {"beeld": "hoopje_%d#schud1" % i, "ms": 120}, {"beeld": "hoopje_%d#schud0" % i, "ms": 120}, {"schuif": [-4, 0], "ms": 260}, {"beeld": "hoopje_%d#0" % i, "schuif": [4, 0], "ms": 420}]}
	return {
		"naam": "De brug", "gebied": "strand", "geluid": "brug",
		"vloer": [[8, 218], [262, 218], [262, 238], [214, 238], [214, 290], [262, 290], [262, 318], [8, 318], [8, 290], [136, 290], [136, 238], [8, 238]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "bij": bij,
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"),
		"uitgangen": [
			{"id": "berg", "naar": "berg", "vlak": [82, 134, 36, 48], "loop": _v(M.PADVOET.x + 2, 222), "richting": "achter", "binnen": _waar("over"), "buiten": _v(100, 196)},
			{"id": "bakker", "naar": "bakker", "vlak": [222, 268, 48, 50], "loop": _v(238, 312), "richting": "rechts", "binnen": _waar("speler"), "buiten": _v(300, 314)}],
		"grapjes": [
			{"id": "verrebel", "ding": "verrebel", "vlak": [52, 66, 52, 66], "geluid": "bel_dof", "doet": [{"beeld": "verrebel#links", "ms": 170}, {"beeld": "verrebel#0", "ms": 110}, {"beeld": "verrebel#rechts", "ms": 170}, {"beeld": "verrebel#0", "ms": 110}, {"beeld": "verrebel#links", "ms": 140}, {"beeld": "verrebel#0", "ms": 100}]},
			{"id": "berg", "ding": "berg", "vlak": [2, 134, 80, 48], "geluid": "wind_berg", "doet": [{"beeld": "berg#echo0", "ms": 200}, {"beeld": "berg#echo1", "ms": 200}, {"beeld": "berg#echo2", "ms": 220}, {"beeld": "berg#0", "ms": 60}]},
			{"id": "brugbord", "ding": "brugbord", "vlak": [118, 116, 114, 52], "geluid": "klop", "doet": schud},
			{"id": "brug", "ding": "brug", "vlak": [118, 168, 114, 70], "geluid": "kettingen", "doet": [{"beeld": "brug#rammel0", "ms": 100}, {"beeld": "brug#rammel1", "ms": 100}, {"beeld": "brug#rammel0", "ms": 100}, {"beeld": "brug#rammel1", "ms": 110}, {"beeld": "brug#op", "ms": 90}]},
			{"id": "water", "ding": "vis", "vlak": [6, 246, 116, 37], "geluid": "plonsje", "doet": [{"beeld": "vis#0", "ms": 170}, {"beeld": "vis#1", "ms": 900}, {"beeld": "vis#2", "ms": 160}, {"beeld": "vis#1", "ms": 520}, {"beeld": "vis#3", "ms": 170}, {"geluid": "plonsje"}, {"beeld": "vis#4", "ms": 260}, {"beeld": "vis#stil", "ms": 1}]},
			{"id": "broodmand", "ding": "broodmand", "vlak": [8, 279, 44, 38], "geluid": "mand_kraakt", "doet": [{"beeld": "broodmand#kraakt", "ms": 160}, {"beeld": "broodmand#staart", "ms": 700}, {"beeld": "broodmand#kraakt", "ms": 160}, {"beeld": "broodmand#dicht", "ms": 100}]},
			{"id": "paal", "ding": "paal", "vlak": [234, 200, 36, 62], "geluid": "tinkel", "doet": [{"beeld": "paal#uit", "ms": 220}, {"beeld": "paal", "ms": 160}, {"beeld": "paal#uit", "ms": 120}, {"beeld": "paal", "ms": 100}]},
			hoopje.call(0), hoopje.call(1), hoopje.call(2),
			{"id": "hoopbord", "ding": "hoopbord", "vlak": [52, 180, 58, 40], "geluid": "klop", "doet": schud},
			{"id": "padbord", "ding": "padbord", "vlak": [60, 180, 60, 48], "geluid": "klop", "doet": schud}],
		"verstop": [_verstop("bij_de_poort", 206, 296), _verstop("bij_het_water", 40, 296), _verstop("voor_links", 76, 330), _verstop("voor_midden", 140, 330)],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Achter.lucht(x, y - BOVEN))
	wolk(196, BOVEN - 44, 46, 5)
	wolk(60, BOVEN - 82, 34, 4)

func bouw() -> void:
	maat(270, 360, NUL)
	for y in range(0, M.VOET + 2): for x in b: punt(x, y, Achter.lucht(x, y))
	wolk(200, 58, 40, 3)
	wolk(34, 40, 28, 6)
	_plak(Achter.teken(), 0, 0)
	beeldje("niets", "niets")
	# --- ver weg
	var ringen := {"0": {}}
	_los("verrebel", M.TOP, {"0": {}, "links": {"scheef": 20}, "rechts": {"scheef": -20}}, {"ver": true})
	_los("berg", M.TOP, ringen, {"ver": true, "model": "echo"})
	for i in 3: beeldje("berg#echo%d" % i, "echo", {"stand": i + 1})
	_los("mist", Vector2i(0, 172), {"0": {}, "1": {"stand": 1}, "2": {"stand": 2}, "3": {"stand": 3}}, {"ver": true})
	_lus("mist", [0, 1, 2, 3, 2, 1], 900)
	_los("watermist", Vector2i(0, 236), {"0": {"laag": "water"}, "1": {"laag": "water", "stand": 1}, "2": {"laag": "water", "stand": 2}, "3": {"laag": "water", "stand": 3}}, {"ver": true, "model": "mist"})
	_lus("watermist", [3, 2, 1, 0, 1, 2], 1100)
	_los("vis", M.VIS, {"stil": {"stand": 5}, "0": {"stand": 0}, "1": {}, "2": {"stand": 2}, "3": {"stand": 3}, "4": {"stand": 4}}, {"diep": -20})
	# --- de brug
	_los("brug", Vector2i(M.HART, M.SCHARNIER), {"op": {}, "rammel0": {"schud": 3}, "rammel1": {"schud": -3}, "zakt0": {"hoek": 24}, "zakt1": {"hoek": 46}, "zakt2": {"hoek": 74}, "neer": {"hoek": 90}, "veer": {"hoek": 90, "veer": 3}}, {"diep": -4})
	_los("brugpoort", Vector2i(M.HART, M.OEVER), {"": {}}, {"diep": -2})
	_los("brugbord", Vector2i(M.HART, M.HOUT.end.y), {"": {}, "licht": {"licht": true}}, {"diep": M.OEVER - 1 - M.HOUT.end.y})
	_los("kloof", Vector2i(M.HART, 262), {"": {}}, {"model": "niets", "diep": -30})      # zolang de brug omhoog staat kan niemand hier lopen
	var w := voxel(M.HART, 262)
	dingen[-1]["blok"] = [w.x - 11.5, w.y - 11.5, w.x + 11.5, w.y + 11.5]
	# --- de overkant
	_straks("hoopje_0", M.HOOP, "hoop", {"0": {}, "schud0": {"schud": 2.5}, "schud1": {"schud": -2.5}, "komt0": {"breed": 26, "hoog": 7}, "komt1": {"breed": 36, "hoog": 14}})
	for n: String in ["0", "schud0", "schud1"]: verschoven("hoopje_0#opzij" + ("" if n == "0" else "_" + n), "hoopje_0#" + n, Vector2i(-14, 0))
	for i in 2: _straks("hoopje_%d" % (i + 1), M.HOOPJES[i], "hoop", {"0": {"breed": 32 - i * 2, "hoog": 14}, "schud0": {"breed": 32 - i * 2, "hoog": 14, "schud": 2.5}, "schud1": {"breed": 32 - i * 2, "hoog": 14, "schud": -2.5}, "komt0": {"breed": 20, "hoog": 5}, "komt1": {"breed": 27, "hoog": 10}})
	_straks("hoopbord", Vector2i(M.HOOPBORD.get_center().x, M.HOOP.y + 2), "hoopbord", {"": {}})
	_straks("padbord", Vector2i(M.PADBORD.get_center().x, M.HOOP.y), "padbord", {"": {}, "licht": {"licht": true}}, {"diep": -14})
	# --- het eind van de stad
	_los("paal", M.PAAL, {"": {}, "uit": {"aan": false}})
	_los("broodmand", M.MAND, {"dicht": {}, "kraakt": {"deksel": 1}, "staart": {"deksel": 1, "staart": true}, "open": {"deksel": 2}, "leeg": {"deksel": 2, "brood": false}})
	# --- de bel van dichtbij (plekken/brug/belplaat.gd tekent ze)
	beeldje("grootachter", "grootachter")
	for i in 4: beeldje("grootbel#%d" % i, "grootbel", {"stand": i})
	beeldje("klepel", "klepel")
	for d in dingen: if ERBIJ.has(d.id): d["loop"] = _waar(ERBIJ[d.id])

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
