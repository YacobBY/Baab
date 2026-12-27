# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De rots onder de toren (verhaal 7, hoofdstukje 1; en in de nacht van 5): een ochtend met zoveel mist dat je de zee alleen hoort, recht van voren. In het midden de hoge deur met haar bord, dicht, met zeewier
## tot halverwege. Rechts de boot, half op het natte zand, met een stuk walvis erachter. Links een plas met de krab. Gaat de deur open, dan zijn het de losse dingen die veranderen.
## Waar alles staat: maten.gd. De punten die het verhaal nodig heeft: spel/plekken/rots/rots.json (test_rots.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Achter := preload("achter.gd")
const Spul := preload("spul.gd")
const NUL := M.NUL

static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

## Wie waar staat: [x, y, kijkt], en soms hoe hoog. In de deur zit de wachter; Nabil staat links van de trap, met zijn touw recht omhoog langs de toren, en rechts van de trap staat de mand.
const STAAN := {
	"speler": [132, 313, 0], "maatje": [86, 314, 0], "deur": [150, 302, 1], "plas": [80, 312, 3],
	"baba": [M.BABA.x, M.BABA.y, 3], "nabil": [M.NABIL.x, M.NABIL.y, 0], "hond": [24, 284, 0], "wachter": [M.WACHTER.x, M.WACHTER.y, 0], "mand": [M.MAND.x, M.MAND.y, 0],
	"hoop": [118, 284, 0], "hoop_speler": [150, 292, 3], "hoop_maatje": [84, 294, 0],
	"stip_deur": [74, 312, 1], "stip_boot": [160, 314, 1], "stip_plas": [82, 314, 2],
}
const WIJST := {"torendeur": "deur", "torenbord": "deur", "zeewier": "deur", "wierplukje": "deur", "lampje": "deur", "mand": "boot", "boot": "boot", "walvis": "boot", "raam_onder": "deur", "raam_boven": "deur", "wierhoop": "boot", "treebord": "deur", "wachter": "deur", "nabil": "plas"}
const BIJ := {"baba": "speler", "nabil": "speler", "wachter": "speler", "mand": "speler", "hond": "plas"}
const ERBIJ := {"torendeur": "deur", "torenbord": "deur", "zeewier": "plas", "wierplukje": "plas", "lampje": "deur", "mand": "deur", "boot": "speler", "walvis": "speler", "raam_onder": "deur", "raam_boven": "deur", "plas": "plas", "wierhoop": "speler", "treebord": "speler"}

static func _waar(q: Variant) -> Array: return _v(STAAN[q][0], STAAN[q][1]) if q is String else _v(q[0], q[1])
static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	for n: String in WIJST: staan["stip_" + n] = staan["stip_" + WIJST[n]]
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	return {
		"naam": "De rots", "gebied": "zee", "geluid": "rots", "avond": true,
		"vloer": [[30, 268], [196, 268], [196, 320], [30, 320]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "bij": bij, "precies": ["wachter"], "eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"),
		"uitgangen": [{"id": "trapgat", "naar": "trapgat", "vlak": [M.HART - M.DEUR, 152, M.DEUR * 2, 88], "loop": _v(M.HART, 270), "richting": "deur", "binnen": _waar("speler"), "laat": ["lampje"]}],
		"grapjes": [
			{"id": "torenbord", "ding": "torenbord", "vlak": [82, 94, 76, 49], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "torendeur", "ding": "torendeur", "vlak": [88, 147, 64, 97], "geluid": "deur_kraakt", "doet": [{"beeld": "torendeur#kraakt0", "ms": 120}, {"beeld": "torendeur#kraakt1", "ms": 120}, {"beeld": "torendeur#kraakt0", "ms": 120}, {"beeld": "torendeur#kraakt1", "ms": 120}, {"beeld": "torendeur#dicht", "ms": 100}]},
			{"id": "zeewier", "ding": "zeewier", "vlak": [47, 200, 38, 52], "geluid": "wier_plets", "doet": [{"beeld": "zeewier#valt0", "ms": 90}, {"beeld": "zeewier#valt1", "ms": 80}, {"beeld": "zeewier#valt2", "ms": 130}, {"beeld": "zeewier#ligt", "ms": 200}]},
			{"id": "wierplukje", "ding": "wierplukje", "vlak": [47, 214, 38, 38], "geluid": "wier_plets", "doet": [{"beeld": "wierplukje#plets", "ms": 160}, {"beeld": "wierplukje#0", "ms": 90}, {"beeld": "wierplukje#plets", "ms": 130}, {"beeld": "wierplukje#0", "ms": 100}]},
			{"id": "plas", "ding": "plas", "vlak": [2, 286, 56, 38], "geluid": "krab_klik", "doet": [{"beeld": "plas#knipA", "ms": 220}, {"beeld": "plas#knipB", "ms": 160}, {"beeld": "plas#knipA", "ms": 220}, {"beeld": "plas#knipB", "ms": 160}, {"beeld": "plas#krab", "ms": 100}]},
			{"id": "walvis", "ding": "walvis", "vlak": [218, 188, 52, 58], "geluid": "walvis_pfff", "doet": [{"beeld": "walvis#blaast1", "ms": 150}, {"beeld": "walvis#blaast2", "ms": 230}, {"beeld": "walvis#blaast3", "ms": 420}, {"deeltjes": "druppel", "aantal": 6}, {"beeld": "walvis#0", "ms": 100}]},
			{"id": "boot", "ding": "boot", "vlak": [196, 248, 74, 56], "geluid": "boot_klopt", "doet": [{"schud": 1}]},
			{"id": "mand", "ding": "mand", "vlak": [155, 223, 52, 46], "geluid": "mand_kraakt", "doet": [{"schud": 1}]},
			{"id": "lampje", "ding": "lampje", "vlak": [130, 216, 36, 36], "geluid": "tinkel", "doet": [{"schud": 1}]},
			{"id": "wierhoop", "ding": "wierhoop", "vlak": [66, 254, 104, 40], "geluid": "wier_plets", "doet": [{"beeld": "wierhoop#plat", "ms": 160}, {"beeld": "wierhoop#0", "ms": 100}]},
			{"id": "treebord", "ding": "treebord", "vlak": [148, 210, 58, 58], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "raam_onder", "ding": "raam_onder", "vlak": [122, 38, 40, 48], "geluid": "plop", "doet": range(1, 4).map(func(i: int) -> Dictionary: return {"beeld": "raam_onder#%d" % i, "ms": 130}) + [{"beeld": "raam_onder#0", "ms": 100}]}],
		"verstop": [_verstop("bij_de_plas", 62, 300), _verstop("voor_de_trap", 120, 290), _verstop("bij_de_boot", 186, 300), _verstop("voor_links", 60, 332), _verstop("voor_midden", 150, 332)],
	}

var _alles: Image = null
func _teken() -> void:
	if _alles != null and _alles.get_meta("nacht") == avond: return
	_alles = Achter.teken(avond)
	_alles.set_meta("nacht", avond)

## In de nacht: wat van steen, hout of zand is krijgt de avondkleur van het spel, en de lucht en de zee hebben hun eigen kleuren al.
func _kleurtje(x: int, y: int) -> Color:
	var k := _alles.get_pixel(x, y + Achter.UP)
	if not avond or Achter.is_ver(x, y): return k
	return Color.hex((_avondkleur(Art.rgb(k), x, y) << 8) | 0xFF)

func bouw_boven() -> void:
	maat(270, BOVEN)
	_teken()
	for y in BOVEN: for x in b: punt(x, y, _kleurtje(x, y - BOVEN))

func bouw() -> void:
	maat(270, 360, NUL)
	if avond: lichtjes.append([Vector2i(M.HART + 6, 212), 58, Palet.LICHT_D])      # de deur staat open, en binnen brandt er weer licht
	_teken()
	for y in 360: for x in b: punt(x, y, _kleurtje(x, y))
	beeldje("niets", "niets")
	# --- in het water en in de muur
	_los("walvis", M.WALVIS, {"0": {}, "1": {"beeld": 1}, "2": {"beeld": 2}, "blaast1": {"blaast": 1}, "blaast2": {"blaast": 2}, "blaast3": {"blaast": 3}}, {"ms": 900})
	_lus("walvis", [0, 1, 2, 1], 900)
	for i in 2: _los(["raam_onder", "raam_boven"][i], M.RAMEN[i], _reeks(4), {"model": "raam", "ver": true})
	# --- de deur
	var standen := {}
	for n: String in ["dicht", "kraakt0", "kraakt1", "wier_valt0", "wier_valt1", "wier_valt2", "kier", "half"]: standen[n] = {"stand": n}
	_los("torendeur", Vector2i(M.HART, M.VOET), standen)
	_straks("opendeur", Vector2i(M.HART, M.VOET), "torendeur", {"0": {"stand": "open"}})      # een eigen ding: er is niets aan te tikken, dus een tik gaat naar wie erin zit, of naar binnen
	_los("torenbord", Vector2i(M.HART, M.VOET), {"": {}, "licht": {"licht": true}}, {"diep": 1})
	var wier := {}
	for n: String in ["hangt0", "hangt1", "valt0", "valt1", "valt2", "ligt"]: wier[n] = {"stand": n}
	_los("zeewier", M.WIER, wier, {"diep": M.STEEN.y - M.WIER.y, "ms": 900})
	_lus("zeewier", ["hangt0", "hangt1"], 900)
	_straks("wierplukje", M.WIER, "zeewier", {"0": {"stand": "ligt"}, "plets": {"stand": "valt2"}}, {"diep": M.STEEN.y - M.WIER.y})
	_straks("lampje", M.LAMPJE, "lampje", {"0": {}, "1": {"beeld": 1}, "bel0": {"bel": true}, "bel1": {"beeld": 1, "bel": true}}, {"diep": 2, "ms": 320})
	# --- de mand en het touw
	_straks("touw", M.TOUW, "touw", {"0": {}}, {"diep": M.NABIL.y - M.TOUW.y - 2})
	_straks("mand", M.MAND, "mand", {"los": {}, "vast": {"touw": true}})
	# --- de boot, van achter naar voren
	_los("binnen", M.BOOT, {"": {}}, {"diep": -46})
	_los("mast", M.BOOT, {"": {}}, {"diep": -45})
	_los("boot", M.BOOT, {"": {}}, {"model": "romp"})
	_los("plas", M.PLAS, {"krab": {}, "knipA": {"krab": "knipA"}, "knipB": {"krab": "knipB"}, "loop": {"krab": "loopA"}, "leeg": {"krab": ""}}, {"diep": -4, "ms": 200})
	# --- hoofdstukje 35
	_straks("treebord", M.TREEBORD, "treebord", {"dof": {}, "licht": {"licht": true}})
	_straks("wierhoop", M.HOOP, "wierhoop", {"0": {}, "plat": {"plat": 1}}, {"diep": -14})
	for d in dingen: if ERBIJ.has(d.id): d["loop"] = _waar(ERBIJ[d.id])
	for q: Array in [[4, 60, 300], [200, 262, 296], [200, 262, 312], [206, 262, 278]]:      # de plas en de boot: daar loop je omheen
		for x in range(q[0], q[1] + 1, 9):
			var w := voxel(x, q[2])
			blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])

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
