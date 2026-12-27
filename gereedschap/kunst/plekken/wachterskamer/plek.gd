# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De kamer van de wachter (verhaal 7, hoofdstukje 3), rond en recht van voren: laat in de middag, met een lage zon door het raam. Links de deur naar de trap, met ervoor de trommel op zijn krukje. Aan de wand de plank,
## de brillendoos aan zijn haakje, en een reuzenschaduw. In het midden het bed, een halve schelp. Rechts het raam met het rolgordijn, waar de mand voor hangt, en vooraan een bobbelig kussen.
## Waar alles staat: maten.gd. De punten die het verhaal nodig heeft: spel/plekken/wachterskamer/wachterskamer.json (test_wachterskamer.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const Raam := preload("raam.gd")
const NUL := M.NUL

## Een plek op de grond in voxels, van een pixel.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

## Wie op het kussen zit of in de mand hangt: hij hangt in beeld op `p`, en telt mee alsof hij op rij `rij` staat.
static func _op(p: Vector2, rij: float, kijkt := 0) -> Array: return _v(p.x, rij) + [kijkt, (rij - p.y) / 2.0]
static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

## Wie waar staat: [x, y, kijkt]. Niemand staat lager dan rij 308: dan schuift een staande tablet niet verder dan rij 84. Voor een bord komt nooit iemand.
const STAAN := {
	"speler": [150, 308, 0], "maatje": [112, 308, 0], "wachter": [186, 290, 3], "wachter_baba": [188, 296, 0], "wachter_raam": [198, 266, 3], "baba_sta": [216, 280, 3], "baba_trommel": [90, 276, 3], "deur": [34, 264, 3],
	"stip_trommel": [106, 306, 3], "stip_raam": [160, 304, 1], "stip_wand": [112, 306, 1], "stip_deur": [104, 300, 2], "stip_baba": [150, 308, 0],
}
const WIJST := {"gordijn": "raam", "slak": "raam", "zafirbord": "raam", "zafir": "raam", "mand": "raam", "bed": "wand", "brillendoos": "wand", "plank": "wand", "snoepdoos": "wand", "schaduw": "wand", "dienblad": "trommel", "kussen": "baba", "wachter": "raam"}      ## Stip wijst dat aan vanaf dezelfde plaats
const BIJ := {"baba": "speler", "baba_sta": "speler", "baba_trommel": "speler", "wachter": "speler", "wachter_baba": "speler", "wachter_raam": "speler", "wachter_mand": "speler", "wachter_bank": "speler"}      ## waar jij staat als je met iemand praat
const RIJ := {"mand": 238, "raam": 239, "gordijn": 240, "bank": 241, "schaduw": 243, "zon": 244, "baba": 308}      ## van achter naar voren

static func _waar(q: String) -> Array: return _v(STAAN[q][0], STAAN[q][1])

func gegevens() -> Dictionary:
	var staan := {"baba": _op(Vector2(M.KUSSEN.x - 2, M.ZITJE), RIJ["baba"], 3), "wachter_mand": _op(Vector2(M.MAND), RIJ["mand"]), "wachter_bank": _op(Vector2(222, 200), 262, 3)}      # wachter_bank: hij is net binnen, op de vensterbank; loopt hij weg, dan springt hij eraf
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	for n: String in WIJST: staan["stip_" + n] = staan["stip_" + WIJST[n]]
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	return {
		"naam": "De kamer van de wachter", "gebied": "stad", "binnen": true, "geluid": "wachterskamer", "grond": "hout",
		"vloer": [_v(8, 262), _v(262, 262), _v(262, 320), _v(8, 320)],
		"staan": staan, "bij": bij, "precies": ["wachter"],
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"),
		"uitgangen": [{"id": "trapgat", "naar": "trapgat", "vlak": [0, 124, 38, 108], "loop": _v(34, 264), "richting": "links", "binnen": _waar("speler")}],
		"grapjes": [
			{"id": "bed", "ding": "bed", "vlak": [74, 190, 108, 70], "geluid": "schelp_wiebelt", "doet": [{"beeld": "bed#links", "ms": 200}, {"beeld": "bed", "ms": 110}, {"beeld": "bed#rechts", "ms": 220}, {"beeld": "bed", "ms": 110}, {"beeld": "bed#half", "ms": 180}, {"beeld": "bed", "ms": 100}]},
			{"id": "plank", "ding": "plank", "vlak": [37, 144, 74, 53], "geluid": "plank_stof", "doet": [{"beeld": "plank#stof1", "ms": 200}, {"beeld": "plank#stof2", "ms": 340}, {"beeld": "plank", "ms": 100}]},
			{"id": "snoepdoos", "ding": "snoepdoos", "vlak": [36, 92, 64, 58], "geluid": "snoepdoos_wip", "doet": [{"beeld": "snoepdoos#kier", "ms": 170}, {"beeld": "snoepdoos", "ms": 130}, {"beeld": "snoepdoos#kier", "ms": 130}, {"beeld": "snoepdoos", "ms": 100}]},
			{"id": "brillendoos", "ding": "brillendoos", "vlak": [107, 94, 74, 65], "geluid": "doos_zwaait", "doet": [{"beeld": "brillendoos#links", "ms": 200}, {"beeld": "brillendoos", "ms": 110}, {"beeld": "brillendoos#rechts", "ms": 200}, {"beeld": "brillendoos", "ms": 100}]},
			{"id": "raam", "ding": "raam", "vlak": [172, 90, 98, 119], "geluid": "meeuw", "doet": range(1, 5).map(func(i: int) -> Dictionary: return {"beeld": "raam#meeuw%d" % i, "ms": 170}) + [{"beeld": "raam", "ms": 100}]},
			# dit vlak begint hoog op de wand: zo schuift een staande tablet niet te ver, en is alles aan de muur heel te zien
			{"id": "gordijn", "ding": "gordijn", "vlak": [182, 32, 88, 123], "geluid": "gordijn_rolt", "doet": [{"schud": 1}]},
			{"id": "trommel", "ding": "trommel", "vlak": [6, 226, 70, 83], "geluid": "trommel_tok", "doet": [{"schud": 1}]},
			{"id": "dienblad", "ding": "dienblad", "vlak": [68, 252, 40, 46], "geluid": "druppel_tik", "doet": [{"beeld": "dienblad#drup1", "ms": 120}, {"beeld": "dienblad#drup2", "ms": 110}, {"beeld": "dienblad#drup3", "ms": 150}, {"beeld": "dienblad", "ms": 100}]},
			{"id": "slak", "ding": "slak", "vlak": [232, 164, 38, 38], "geluid": "slak_in", "doet": [{"beeld": "slak#in", "ms": 1100}, {"beeld": "slak", "ms": 100}]},
			{"id": "zafirbord", "ding": "zafirbord", "vlak": [168, 164, 52, 38], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "kussen", "ding": "kussen", "vlak": [192, 274, 76, 38], "geluid": "kussen_pof", "doet": [{"beeld": "kussen#plat", "ms": 160}, {"beeld": "kussen", "ms": 120}, {"beeld": "kussen#plat", "ms": 110}, {"beeld": "kussen", "ms": 100}]}],
		"verstop": [_verstop("achter_het_bed", 186, 262), _verstop("bij_de_deur", 66, 268), _verstop("voor_links", 84, 326), _verstop("voor_midden", 150, 326)],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img: Image = Kamer.teken().klaar(func(_x: int, _y: int) -> float: return 0.0)
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

func _schilder() -> void:
	var img: Image = Kamer.teken().klaar(func(x: int, y: int) -> float: return Kamer.schaduw(x, y - Kamer.BOVEN))
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + Kamer.BOVEN))
			_laag[y * b + x] = GROND if y >= Kamer.grond(x) else MUUR

func bouw() -> void:
	maat(270, 360, NUL)
	na_grond(_schilder)
	beeldje("niets", "niets")
	# --- aan de wand, en wat er buiten te zien is
	var ver := {"ver": true}
	_los("uitzicht", Raam.VOET, _reeks(4), ver)
	dingen[-1].merge({"beeld": range(4).map(func(i: int) -> String: return "uitzicht#%d" % i), "ms": 620, "lus": true}, true)
	_los("deur", Raam.DEURVOET, {"open": {}, "dicht": {"open": false}}, ver)
	_los("plank", Vector2i(M.PLANK.get_center().x, M.PLANKBORD.end.y), {"": {}, "licht": {"licht": true}, "stof1": {"stof": 1}, "stof2": {"stof": 2}}, ver)
	_los("brillendoos", Vector2i(M.DOOS.get_center().x, M.DOOS.end.y), {"": {}, "licht": {"licht": true}, "links": {"hoek": -7.0}, "rechts": {"hoek": 7.0}, "open": {"stand": "open", "licht": true}, "pof": {"stand": "pof", "licht": true}}, ver)
	_straks("snoepdoos", Vector2i(M.SNOEP.get_center().x, M.SNOEP.end.y), "snoepdoos", {"": {}, "licht": {"licht": true}, "kier": {"stand": "kier"}, "kier_licht": {"stand": "kier", "licht": true}, "open": {"stand": "open", "licht": true}}, ver)
	_straks("slaaplichtjes", M.LICHTJES, "lichtje", {"gaapt": {"stand": "gaapt"}, "0": {}, "1": {"stand": "1"}}, ver.merged({"ms": 900}))
	for i in 5: beeldje("snoepje#%d" % i, "snoepje", {"kleur": i})
	# --- het raam. De mand hangt tussen het uitzicht en het kozijn
	_straks("mand", M.MAND, "mand", {"": {}}, {"rij": RIJ["mand"]})
	_los("raam", Raam.VOET, {"": {}, "meeuw1": {"meeuw": 1}, "meeuw2": {"meeuw": 2}, "meeuw3": {"meeuw": 3}, "meeuw4": {"meeuw": 4}}, {"rij": RIJ["raam"]})
	_los("gordijn", Raam.VOET, {"": {}, "licht": {"licht": true}, "zakt": {"laag": 0.5, "licht": true}, "laag": {"laag": 1.0, "licht": true}}, {"rij": RIJ["gordijn"]})
	_los("slak", M.SLAK, {"": {}, "in": {"stand": "zit_in2"}}, {"rij": RIJ["bank"]})
	_straks("zafirbord", Vector2i(M.ZAFIRBORD.get_center().x, M.ZAFIRBORD.end.y), "zafirbord", {"": {}, "licht": {"licht": true}}, {"rij": RIJ["bank"]})
	_straks("schaduw", M.SCHADUW, "schaduw", _reeks(2), {"rij": RIJ["schaduw"], "ms": 90})
	_los("zonlicht", Vector2i(135, 262), {"": {}}, {"rij": RIJ["zon"]})
	# --- op de vloer
	_los("bed", M.BED, {"": {}, "links": {"hoek": -7.0}, "rechts": {"hoek": 7.0}, "half": {"hoek": -3.0}})
	_los("dienblad", M.BLAD, {"": {}, "drup1": {"drup": 1}, "drup2": {"drup": 2}, "drup3": {"drup": 3}})
	var tr := {"kruk": {}}
	for s: Array in [["", "rust"], ["tok0", "tokA"], ["tok1", "tokB"], ["drup", "drup"]]: tr[s[0]] = {"stand": s[1]}
	for s: Array in [["licht", "rust"], ["licht_tok0", "tokA"], ["licht_tok1", "tokB"], ["kruk_licht", "kruk"]]: tr[s[0]] = {"stand": s[1], "licht": true}
	_los("trommel", M.KRUK, tr)
	_los("kussen", M.KUSSEN, {"": {}, "plat": {"stand": "plat"}, "glijdt": {"stand": "glijdt"}, "doos": {"stand": "doos"}, "kleed": {"stand": "kleed"}})
	for d in dingen: d["loop"] = _waar("speler")
	_bezet()

## Waar niemand kan lopen: het krukje, het dienblad, het bed en het kussen.
func _bezet() -> void:
	for q: Array in [[10, 70, 304], [82, 94, 290], [84, 170, 252], [208, 256, 302]]:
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

## Een ding dat er nog niet is: zijn plek staat klaar, en met r.beeld("<id>", "<id>#...") verschijnt het.
func _straks(id_: String, px: Vector2i, model: String, beelden: Dictionary, op := {}) -> void:
	_los(id_, px, beelden, op.merged({"model": model}))
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
