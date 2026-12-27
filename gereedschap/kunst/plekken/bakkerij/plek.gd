# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De bakkerij van binnen, recht van voren (verhaal 5, hoofdstukje 4): het eind van de middag, met het warme licht van het vuur. Links de oven met de schep, in het midden de tafel met de bakker erachter, rechts
## vooraan de broodkist, en daarachter de deur naar het plein. Voor het raam een plank voor vier broden, met een bord erboven.
## Waar alles staat: maten.gd. De punten die het verhaal nodig heeft: spel/plekken/bakkerij/bakkerij.json (test_bakkerij.gd vergelijkt ze met het beeld).
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const Oven := preload("oven.gd")
const Raam := preload("raam.gd")
const NUL := M.NUL

## Een plek op de grond in voxels, van een pixel.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

## Wie in de kist zit of achter de tafel staat: hij hangt in beeld op `p`, en telt mee alsof hij op rij `rij` staat.
static func _op(p: Vector2, rij: float, kijkt := 0) -> Array: return _v(p.x, rij) + [kijkt, (rij - p.y) / 2.0]
static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

## Wie waar staat: [x, y, kijkt]. Niemand staat lager dan rij 308: dan schuift een staande tablet niet verder dan rij 84. Voor het bord, het vuur en de kist komt nooit iemand.
const STAAN := {
	"speler": [152, 308, 1], "maatje": [104, 308, 0], "bakker_voor": [66, 300, 0], "deur": [232, 262, 3],
	"stip_oven": [66, 296, 2], "stip_tafel": [104, 306, 1], "stip_kist": [172, 306, 0], "stip_deur": [200, 272, 1],
}
const WIJST := {"schep": "oven", "raambord": "tafel", "raam": "tafel", "deeglap": "tafel", "bakplaat": "tafel", "vlagbrood": "tafel", "meelzak": "oven", "kistbord": "kist", "nabil": "kist", "slurf": "kist", "broden": "tafel"}      ## Stip wijst dat aan vanaf dezelfde plaats
const BIJ := {"bakker": "speler", "nabil_kist": "speler", "nabil": "speler", "bakker_voor": "speler"}      ## waar jij staat als je met iemand praat
const ERBIJ := ["oven", "schep", "deeglap", "bakplaat", "vlagbrood", "raam", "raambord", "kist", "kistbord", "meelzak", "pet", "tafel"]
const RIJ := {"tafel": 268, "optafel": 270, "kist": 296, "nabil": 297, "kistbord": 298, "pet": 299}      ## van achter naar voren

static func _waar(q: String) -> Array: return _v(STAAN[q][0], STAAN[q][1])

func gegevens() -> Dictionary:
	var staan := {"bakker": _op(M.BAKKER, RIJ["tafel"] + 0.5), "nabil_kist": _op(Vector2(M.KIST.get_center().x, M.KIST.position.y), RIJ["nabil"]), "nabil": _op(Vector2(226, 250), 262, 3)}      # haar vleugels liggen op het blad; zijn slurf hangt over de rand
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	for n: String in WIJST: staan["stip_" + n] = staan["stip_" + WIJST[n]]
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	return {
		"naam": "De bakkerij", "gebied": "stad", "binnen": true, "geluid": "bakkerij", "grond": "steen",
		"vloer": [_v(8, 262), _v(262, 262), _v(262, 320), _v(8, 320)],
		"staan": staan, "bij": bij,
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return n != "speler"),
		"uitgangen": [{"id": "bakker", "naar": "bakker", "vlak": [226, 118, 44, 92], "loop": _v(236, 262), "richting": "achter", "binnen": _waar("speler")}],
		"grapjes": [
			{"id": "oven", "ding": "oven", "vlak": [0, 126, 64, 132], "geluid": "vuur_gloeit", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 3}]},
			{"id": "schep", "ding": "schep", "vlak": [48, 134, 38, 128], "geluid": "klop", "doet": [{"schud": 1}]},
			# dit vlak begint hoog op de wand: zo schuift een staande tablet niet te ver, en is het bord heel te zien
			{"id": "raambord", "ding": "raambord", "vlak": [106, 50, 92, 70], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "raam", "ding": "raam", "vlak": [75, 121, 150, 38], "geluid": "klik", "doet": [{"schud": 1}]},
			{"id": "deeglap", "ding": "deeglap", "vlak": [82, 222, 50, 38], "geluid": "deeg_rolt", "doet": [{"beeld": "deeglap#rolt1", "ms": 150}, {"beeld": "deeglap#rolt2", "ms": 190}, {"beeld": "deeglap#rolt1", "ms": 150}, {"beeld": "deeglap", "ms": 130}, {"beeld": "deeglap#rolt1", "ms": 150}, {"beeld": "deeglap#rolt2", "ms": 190}, {"beeld": "deeglap", "ms": 100}]},
			{"id": "bakplaat", "ding": "bakplaat", "vlak": [130, 212, 58, 48], "geluid": "bakplaat", "doet": [{"schud": 1}]},
			{"id": "vlagbrood", "ding": "vlagbrood", "vlak": [133, 168, 60, 59], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 2}]},
			{"id": "rolbrood", "ding": "rolbrood", "vlak": [106, 212, 80, 46], "geluid": "marboeta_snurkt", "doet": [{"wacht": 100}]},      # en Taa, die ernaast slaapt
			# het deksel wipt op, en er kijkt iemand
			{"id": "kist", "ding": "kist", "vlak": [189, 232, 81, 82], "geluid": "kist_wipt", "doet": [{"beeld": "kist#wip0", "ms": 120}, {"beeld": "kist#wip1", "ms": 260}, {"beeld": "kist#wip0", "ms": 100}, {"beeld": "kist#dicht", "ms": 140}, {"beeld": "kist#wip0", "ms": 120}, {"beeld": "kist#dicht", "ms": 100}]},
			{"id": "kistbord", "ding": "kistbord", "vlak": [196, 273, 68, 37], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "meelzak", "ding": "meelzak", "vlak": [4, 262, 48, 48], "geluid": "meel_pof", "doet": [{"beeld": "meelzak#pof0", "ms": 160}, {"beeld": "meelzak#pof1", "ms": 260}, {"beeld": "meelzak#pof2", "ms": 320}, {"beeld": "meelzak", "ms": 100}]}],
		"verstop": [_verstop("achter_de_zak", 52, 296), _verstop("bij_de_deur", 254, 272), _verstop("voor_links", 34, 326), _verstop("voor_midden", 130, 326)],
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
	_los("raam", Raam.VOET, {"dag": {}, "avond": {"stand": "avond"}}, ver)
	_los("raambord", Vector2i(M.BORD.get_center().x, M.BORD.end.y), {"": {}, "licht": {"licht": true}}, ver)
	_los("deur", Raam.DEURVOET, {"dicht": {}, "open": {"open": true}, "avond": {"avond": true}, "avondopen": {"avond": true, "open": true}}, ver)
	var vuur := {}
	for s: String in ["dicht", "open", "na"]: for k in (2 if s == "na" else 4): vuur["%s%d" % [s, k]] = {"stand": s, "beeld": k}
	for s: String in ["rauw", "dik", "bruin"]: vuur[s] = {"stand": s, "beeld": 1}
	_los("oven", Oven.VOET, vuur, ver)
	_lus("oven", ["dicht0", "dicht1", "dicht2", "dicht3"], 190)
	_straks("ovenbrood", Oven.VOET, "ovenbrood", {"0": {}, "1": {"beeld": 1}}, ver)
	_los("schep", M.SCHEP, {"0": {}, "weg": {"weg": true}})
	# --- de tafel, en wat erop staat. De bakker staat ertussen: achter het blad, met haar vleugels erop
	_los("tafel", Vector2i(M.TAFEL.get_center().x, M.TAFELVOET), {"": {}}, {"rij": RIJ["tafel"]})
	_los("vlagbrood", M.BROOD, {"": {}, "licht": {"licht": true}, "kaal": {"kaal": true}, "doek": {"doek": true}}, {"rij": RIJ["optafel"]})
	_los("deeglap", M.LAP, {"": {}, "rolt0": {"rol": 0}, "rolt1": {"rol": 1}, "rolt2": {"rol": 2}, "rolt3": {"rol": 3}, "weg": {"weg": true}}, {"rij": RIJ["optafel"] + 0.5})
	_straks("bakplaat", Vector2i(M.PLAAT.get_center().x, M.PLAAT.end.y), "bakplaat", {"0": {}, "leeg": {"leeg": true}}, {"rij": RIJ["optafel"] + 0.5})
	_straks("rolbrood", M.ROL, "rolbrood", {"sliert": {}, "half": {"stand": 1}, "rond": {"stand": 2}}, {"rij": RIJ["optafel"] + 1.0})
	# --- vooraan
	_los("meelzak", M.ZAK, {"": {}, "pof0": {"pof": 1}, "pof1": {"pof": 2}, "pof2": {"pof": 3}})
	var kist := Vector2i(M.KIST.get_center().x, M.KIST.end.y)
	_los("kist", kist, {"dicht": {}, "toe": {"stand": "toe"}, "wip0": {"stand": "wip0"}, "wip1": {"stand": "wip1"}, "open": {"stand": "open"}, "vol": {"stand": "vol"}}, {"rij": RIJ["kist"]})
	beeldje("kist#weg", "niets")
	_los("kistbord", kist, {"": {}, "licht": {"licht": true}, "heel": {"heel": true}, "heellicht": {"heel": true, "licht": true}}, {"rij": RIJ["kistbord"]})
	beeldje("kistbord#weg", "niets")
	_straks("pet", M.PET, "pet", _reeks(4), {"rij": RIJ["pet"], "ms": 170})
	for d in dingen: if d.id in ERBIJ: d["loop"] = _waar("speler")
	_bezet()

## Waar niemand kan lopen: voor de oven, de tafel, de zak en de kist.
func _bezet() -> void:
	for q: Array in [[4, 76, 262], [86, 184, 270], [86, 184, 280], [12, 44, 302], [196, 262, 306]]:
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
