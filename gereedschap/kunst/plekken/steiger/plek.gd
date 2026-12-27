# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De steiger achter de zeepoort, overdag en met nevel, recht van voren gezien (verhaal 6, hoofdstukje 2 en 3). In het midden de kleine boot met haar zeil, op een blok. Links een hoge paal met een leeg plankje,
## rechts het tafeltje van Nabil, en vooraan een mand waar iemand in slaapt. In hoofdstukje 3 ligt de boot in het water, en staat de grote kist er: dat zijn de losse dingen (Steiger.dag_van_het_touw in steiger.gd).
## Waar alles staat: maten.gd. De punten die het verhaal nodig heeft: spel/plekken/steiger/steiger.json (test_steiger.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Achter := preload("achter.gd")
const NUL := M.NUL

## Een plek op de grond in voxels, van een pixel.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

## Wie waar staat: [x, y, kijkt], en soms hoe hoog. In hoofdstukje 3 staan jij en Stip links (speler28, maatje28), want in het midden staat de kist. In de boot: boot_* (de romp ligt over hun poten heen).
const STAAN := {
	"speler": [180, 314, 0], "maatje": [137, 314, 0], "speler28": [26, 314, 0], "maatje28": [74, 316, 0], "kist": [82, 314, 0],
	"qamar": [34, 268, 0], "qamar_honing": [40, 270, 0], "qamar_paal": [M.PAAL.x, M.PLANKJE - 3, 0], "qamar_kist": [66, 268, 0], "qamar_vooraan": [90, 304, 0],
	"nabil": [234, 278, 3, 8], "nabil28": [232, 279, 3], "nabil_boot": [204, 280, 3], "nabil_sleutel": [216, 281, 3],
	"hond_rolt": [88, 308, 0], "hond_mand": [M.MAND.x, M.MAND.y + 1, 0, 19], "hond_nabil": [196, 306, 3], "hond_mand28": [M.MAND28.x, M.MAND28.y + 1, 3, 19],
	"boot_speler": [170, 230, 0], "boot_maatje": [138, 230, 0], "boot_qamar": [66, 214, 0],
	"stip_qamar": [92, 300, 0], "stip_vooraan": [137, 314, 2], "stip_rechts": [137, 314, 0], "stip_kist": [74, 316, 0],
}
## Stip wijst alles aan vanaf haar eigen plaats: in hoofdstukje 2 naast jou in het midden, bij de dingen van hoofdstukje 3 links van de kist.
const WIJST := {"paal": "vooraan", "paalbord": "vooraan", "boot": "vooraan", "zeil": "vooraan", "mast": "vooraan", "mand": "vooraan", "honingpot": "vooraan", "nestkaart": "vooraan", "lijst": "rechts", "schelpenmand": "rechts", "toeter": "rechts", "kistdoek": "rechts", "toren": "rechts", "haak": "rechts",
	"sleutel": "kist", "petkaart": "kist", "touw": "kist", "krijtlijn": "kist", "mand28": "kist", "dana": "kist"}
## Tikt het kind op iemand, dan staat het hier met hem te praten.
const BIJ := {"qamar": "speler", "qamar_honing": "speler", "qamar_paal": "speler", "nabil": "speler", "nabil28": "speler28", "nabil_boot": "speler", "nabil_sleutel": "speler28", "qamar_kist": "speler28", "hond_mand": "speler", "hond_nabil": "speler", "hond_mand28": "speler28", "hond_rolt": "speler"}
## En tikt het op een ding waar het verhaal op wacht, dan loopt het hierheen.
const ERBIJ := {"paal": "speler", "paalbord": "speler", "boot": "speler", "zeil": "speler", "mast": "speler", "mand": "speler", "honingpot": "speler", "nestkaart": "speler", "lijst": "speler", "schelpenmand": "speler", "toeter": "speler", "kistdoek": "speler",
	"kist": "speler28", "sleutel": "speler28", "petkaart": "speler28", "touw": "speler28", "mand28": "speler28"}

static func _waar(q: Variant) -> Array: return _v(STAAN[q][0], STAAN[q][1]) if q is String else _v(q[0], q[1])

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	for n: String in WIJST: staan["stip_" + n] = staan["stip_" + WIJST[n]]
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	var schud := [{"schud": 1}]
	var bonk := func(ding: String, a: String, b_: String, rust: String) -> Array: return [{"beeld": ding + a, "ms": 90}, {"beeld": ding + b_, "ms": 110}, {"beeld": ding + a, "ms": 90}, {"beeld": ding + b_, "ms": 130}, {"beeld": ding + rust, "ms": 100}]
	return {
		"naam": "De steiger", "gebied": "strand", "geluid": "steiger",
		"vloer": [[8, 256], [262, 256], [262, 318], [8, 318]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "bij": bij,
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"),
		"uitgangen": [{"id": "zeepoort", "naar": "zeepoort", "vlak": [214, 98, 56, 106], "loop": _v(200, 260), "richting": "rechts", "binnen": _waar("speler"), "buiten": _v(300, 262), "laat": ["toeter", "sleutel"]}],
		"grapjes": [
			{"id": "toren", "ding": "toren", "vlak": [178, 50, 36, 86], "geluid": "plop",
				"doet": [{"beeld": "toren#duikt", "ms": 130}, {"beeld": "toren#0", "ms": 1300}, {"beeld": "toren#duikt", "ms": 260}, {"beeld": "toren#schildpad", "ms": 100}]},
			{"id": "paalbord", "ding": "paalbord", "vlak": [2, 154, 58, 44], "geluid": "klop", "doet": schud},
			{"id": "paal", "ding": "paal", "vlak": [8, 198, 48, 62], "geluid": "klop", "doet": schud},
			{"id": "nestkaart", "ding": "nestkaart", "vlak": [22, 199, 40, 37], "geluid": "kaart_wappert", "doet": schud},
			{"id": "zeil", "ding": "zeil", "vlak": [70, 74, 108, 74], "geluid": "doek", "doet": schud},
			{"id": "mast", "ding": "mast", "vlak": [82, 66, 96, 130], "geluid": "klop", "doet": schud},
			{"id": "boot", "ding": "boot", "vlak": [60, 186, 134, 70], "geluid": "boot_klopt", "doet": schud},
			{"id": "lijst", "ding": "lijst", "vlak": [198, 246, 44, 37], "geluid": "pen_krast", "doet": bonk.call("lijst", "#krast0", "#krast1", "")},
			{"id": "honingpot", "ding": "honingpot", "vlak": [59, 230, 56, 68], "geluid": "deksel_op", "doet": [{"schud": 1}]},
			{"id": "mand", "ding": "mand", "vlak": [1, 272, 58, 46], "geluid": "mand_zucht", "doet": [{"beeld": "mand#zucht", "ms": 420}, {"beeld": "mand#0", "ms": 160}, {"beeld": "mand#zucht", "ms": 520}, {"beeld": "mand#0", "ms": 100}]},
			{"id": "mand28", "ding": "mand28", "vlak": [207, 268, 62, 50], "geluid": "mand_zucht", "doet": schud},
			{"id": "schelpenmand", "ding": "schelpenmand", "vlak": [221, 284, 48, 36], "geluid": "klik", "doet": [{"beeld": "schelpenmand#wip1", "ms": 140}, {"beeld": "schelpenmand#wip2", "ms": 700}, {"beeld": "schelpenmand#wip1", "ms": 120}, {"beeld": "schelpenmand", "ms": 100}]},
			{"id": "toeter", "ding": "toeter", "vlak": [214, 158, 42, 50], "geluid": "toeter_pfff", "doet": [{"beeld": "toeter#stoot0", "ms": 240}, {"deeltjes": "stof", "aantal": 3}, {"beeld": "toeter#stoot1", "ms": 160}, {"beeld": "toeter#0", "ms": 100}]},
			{"id": "kistdoek", "ding": "kistdoek", "vlak": [139, 212, 68, 53], "geluid": "kist_rommelt", "doet": bonk.call("kistdoek", "#rammel0", "#rammel1", "#0")},
			{"id": "kist", "ding": "kist", "vlak": [113, 240, 90, 72], "geluid": "kist_rommelt", "doet": bonk.call("kist", "#rammel0", "#rammel1", "#dicht")},
			{"id": "sleutel", "ding": "sleutel", "vlak": [211, 96, 58, 91], "geluid": "sleutel_rinkelt", "doet": [{"beeld": "sleutel#links", "ms": 130}, {"beeld": "sleutel#rechts", "ms": 130}, {"beeld": "sleutel#links", "ms": 130}, {"beeld": "sleutel#rechts", "ms": 130}, {"beeld": "sleutel#0", "ms": 100}]},
			{"id": "petkaart", "ding": "petkaart", "vlak": [200, 188, 44, 42], "geluid": "kaart_wappert", "doet": schud},
			{"id": "touw", "ding": "touw", "vlak": [78, 288, 56, 36], "geluid": "touw", "doet": schud},
			{"id": "water", "ding": "dana", "vlak": [170, 148, 42, 50], "geluid": "splasj", "doet": range(6).map(func(i: int) -> Dictionary: return {"beeld": "dana#%d" % i, "ms": 130}) + [{"beeld": "niets", "ms": 100}]}],
		"verstop": [_verstop("bij_de_paal", 66, 262), _verstop("bij_de_ton", 206, 262), _verstop("voor_links", 76, 330), _verstop("voor_midden", 140, 330)],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Achter.lucht(x, y - BOVEN))
	wolk(206, BOVEN - 38, 44, 5)

func bouw() -> void:
	maat(270, 360, NUL)
	for y in range(0, M.EINDER + 1): for x in b: punt(x, y, Achter.lucht(x, y))
	wolk(70, 34, 46, 4)
	wolk(238, 50, 36, 6)
	_plak(Achter.teken(_schaduw), 0, 0)
	vooraan("meerpaal", 36, 392)
	beeldje("niets", "niets")
	# --- het water en wat erboven hangt
	_los("glinster", Vector2i.ZERO, _reeks(4), {"ver": true})
	_lus("glinster", range(4), 560)
	_los("toren", M.TOREN, {"schildpad": {}, "0": {"raam": "leeg"}, "duikt": {"raam": "duikt"}, "knipper": {"raam": "knipper"}}, {"ver": true})
	_lus("toren", ["schildpad", "schildpad", "schildpad", "schildpad", "schildpad", "knipper"], 420)
	_los("zwerm", M.TOREN - Vector2i(0, 58), _reeks(8), {"ver": true})
	_lus("zwerm", range(8), 220)
	_los("nevel", Vector2i.ZERO, _reeks(6), {"ver": true})
	_lus("nevel", [0, 1, 2, 3, 4, 5, 4, 3, 2, 1], 700)
	# --- rechts
	_los("haak", M.HAAK, {"": {}})
	_straks("sleutel", M.HAAK, "sleutel", {"0": {}, "links": {"zwaai": 1}, "rechts": {"zwaai": -1}, "weg": {"weg": true}, "licht": {"weg": true, "licht": true}}, {"diep": 1})
	_los("ton", M.TON, {"": {}})
	_straks("toeter", M.TON, "toeter", {"0": {}, "stoot0": {"stoot": 1}, "stoot1": {"stoot": 2}}, {"diep": 1})
	# --- de boot
	var stand := {}
	for s: String in ["blok", "glijdt0", "glijdt1", "water"]: stand[s] = {"stand": s}
	stand["water_licht"] = {"stand": "water", "licht": true}
	stand["blok_licht"] = {"stand": "blok", "licht": true}
	_los("boot", M.BOOTVOET, stand)
	var doek := {}
	for s: String in ["blok", "glijdt0", "glijdt1", "water"]: doek[s] = {"stand": s, "deel": "zeil"}
	_los("zeil", M.BOOTVOET, doek, {"model": "boot", "diep": -40})
	var mast := {}
	for s: String in ["blok", "glijdt0", "glijdt1", "water"]: mast[s] = {"stand": s, "deel": "achter"}
	_los("mast", M.BOOTVOET, mast, {"model": "boot", "diep": -41})
	_los("blok", M.BLOK, {"": {}}, {"diep": -8})
	_straks("plons", Vector2i(126, 246), "plons", _reeks(4), {"diep": 14, "ms": 120})
	_straks("dana", M.DANA, "dana", _reeks(6), {"ver": true, "ms": 130})
	# --- de paal
	_los("paal", M.PAAL, {"": {}})
	_los("paalbord", M.PAAL, {"": {}, "licht": {"licht": true}}, {"diep": 1})
	_straks("nestkaart", M.PAAL, "nestkaart", {"": {}}, {"diep": 2})
	# --- wat er op de planken staat, van achter naar voren
	_straks("krijtlijn", M.LIJN, "krijtlijn", {"": {}}, {"diep": -56})
	_straks("kistdoek", M.KISTDOEK, "kistdoek", {"0": {}, "rammel0": {"rammel": 1}, "rammel1": {"rammel": 2}})
	_los("tafeltje", Vector2i(M.TAFEL.get_center().x, M.TAFEL.end.y), {"": {}})
	_los("lijst", M.LIJST, {"": {}, "krast0": {"krast": 1}, "krast1": {"krast": 2}}, {"diep": 38, "ms": 150})
	_straks("honingpot", M.POT, "honingpot", {"dicht": {}, "damp": {"stand": "damp"}, "wip": {"stand": "wip"}, "open": {"stand": "open"}, "kaart": {"stand": "open", "kaart": true}})
	_straks("petkaart", Vector2i(M.PETHOUT.get_center().x, M.PETHOUT.end.y), "petkaart", {"": {}, "licht": {"licht": true}}, {"diep": 76})
	var kist := {}
	for s: String in ["dicht", "rammel0", "rammel1", "sleutel", "kier", "open", "leeg"]: kist[s] = {"stand": s}
	kist.merge({"licht": {"licht": true}, "muis": {"stand": "open", "muis": true}, "muis_kauwt0": {"stand": "leeg", "muis": true, "doet": "kauwt0"}, "muis_kauwt1": {"stand": "leeg", "muis": true, "doet": "kauwt1"}, "leeg_muis": {"stand": "leeg", "muis": true}})
	_straks("kist", M.KIST, "kist", kist, {"ms": 260})
	_straks("touw", M.TOUW, "touw", {"rol": {}, "boeg": {"waar": "boeg"}}, {"diep": -2})
	var mand := {}
	for s: String in ["0", "1", "zucht", "om", "leeg"]: mand[s] = {"stand": s}
	mand["licht"] = {"stand": "leeg", "licht": true}
	_los("mand", M.MAND, mand)
	_lus("mand", ["0", "1"], 1100)
	_straks("mand28", M.MAND28, "mand", {"leeg": {"stand": "leeg", "voet": M.MAND28}, "licht": {"stand": "leeg", "voet": M.MAND28, "licht": true}})
	_los("schelpenmand", M.SCHELPEN, {"": {}, "wip1": {"wip": 1}, "wip2": {"wip": 3}})
	for d in dingen: if ERBIJ.has(d.id): d["loop"] = _waar(ERBIJ[d.id])
	_bezet()

## Waar niemand kan lopen: het tafeltje met Nabil, de mand, het krukje, de paal en het blok.
func _bezet() -> void:
	for q: Array in [[204, 262, 272], [204, 262, 290], [8, 54, 304], [70, 106, 290], [24, 38, 258], [92, 172, 258]]:
		for x in range(q[0], q[1] + 1, 9):
			var w := voxel(x, q[2])
			blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])

## Zachte schaduwen op de planken: met die nevel zijn ze flauw.
func _schaduw(x: int, y: int) -> float:
	var p := Vector2(x + 0.5, y + 0.5)
	for q: Array in [[128, 261, 52, 4], [31, 259, 14, 3], [233, 254, 24, 4], [232, 299, 42, 4], [30, 316, 30, 3.4], [87, 298, 22, 3]]: if ((p - Vector2(q[0], q[1])) / Vector2(q[2], q[3])).length() < 1.0: return 0.7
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
