# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De leeszaal onder de grote trap: de plek van hoofdstukje 12 en 14. Recht van voren gezien. Links de balie van de leeuw, met zijn bord en de koektrommel; in het midden het grote boek,
## met erboven het raam, het gordijn en het bord met twee kanten; rechts de deur naar de trap. Overal boeken, met laarzen ertussen.
##   maten.gd    waar alles staat        zaal.gd    de wand, de vloer en het licht        kast.gd    de boeken en de laarzen
##   raam.gd     raam, luiken, gordijn, nachtbord      boek.gd    het boek en de tafel     balie.gd   de balie, de trommel      spul.gd    lampen, ladder, deur, sok
## Dit is een beeld. Het licht (donker, aan, middag) legt spel/plekken/leeszaal/zaallicht.gd eroverheen.
## De punten die het verhaal nodig heeft staan in spel/plekken/leeszaal/leeszaal.json: verschuif je hier iets, kijk die dan ook na (test_leeszaal.gd).
const M := preload("maten.gd")
const Zaal := preload("zaal.gd")

const NUL := Vector2i(135, M.VLOER)       ## de pixel van voxel (0, 0, 0)

## Een plek op de vloer in voxels, van een pixel. Alles hieronder is in pixels opgeschreven.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _sta(px: float, py: float, kijkt: int) -> Array: return _v(px, py) + [kijkt]
## Wie ergens achter of bovenop staat: hij hangt in beeld op rij `py`, en telt mee alsof hij op rij `rij` staat.
static func _op(px: float, py: float, rij: float, kijkt := 0) -> Array: return _v(px, rij) + [kijkt, (rij - py) / 2.0]
static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

func gegevens() -> Dictionary:
	var staan := {
		# jij en Stip vooraan op het kleed, tussen de balie en het boek
		"speler": _sta(136, 314, 0), "maatje": _sta(78, 316, 0),
		"grotetrap": _sta(243, 250, 3),
		# de leeuw: achter zijn balie, en later met zijn kop op het boek. Zijn voetpunt is het midden van de achterrand van het blad, of van het open boek
		"leeuw_balie": _op(42, M.BALIE[1], 270), "leeuw_boek": _op(164, 206, 264),
		# Rana met haar kar bij de deur, en als ze naar de trommel sluipt; Nabil voor de balie
		"rana_kar": _sta(250, 286, 3), "rana_trommel": _sta(114, 292, 2), "rana_deur": _sta(244, 252, 3),
		"nabil_balie": _sta(134, 300, 3), "nabil_deur": _sta(232, 262, 3),
		# staat er iemand voor de balie, dan staan jij en Stip ernaast
		"speler_opzij": _sta(194, 316, 3), "maatje_opzij": _sta(243, 316, 3),
		# waar Stip gaat staan om iets aan te wijzen, zonder dat ze ervoor staat
		"stip_boek": _sta(232, 292, 3), "stip_balie": _sta(118, 304, 2), "stip_trommel": _sta(118, 304, 2), "stip_gordijn": _sta(232, 262, 3), "stip_laars": _sta(118, 304, 2),
		"stip_deur": _sta(244, 288, 1), "stip_raam": _sta(232, 262, 3), "stip_toeter": _sta(180, 306, 1), "stip_ladder": _sta(236, 244, 3)}
	for q: Array in [["balie", ["baliebord", "leeuw", "dadelzak"]], ["trommel", ["koektrommel"]], ["gordijn", ["nachtbord", "luiken"]], ["laars", ["boeken"]], ["deur", ["grotetrap"]], ["toeter", ["sok", "karretje", "leitje"]]]:
		for d: String in q[1]: staan["stip_" + d] = staan["stip_" + q[0]]
	return {
		"naam": "De leeszaal", "gebied": "stad", "binnen": true, "geluid": "leeszaal", "grond": "hout",
		"vloer": [_v(120, 284), _v(222, 284), _v(222, 232), _v(262, 232), _v(262, 330), _v(12, 330), _v(12, 284)],
		"staan": staan,
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return not n in ["speler", "maatje", "grotetrap"]),
		"uitgangen": [{"id": "grotetrap", "naar": "grotetrap", "vlak": [228, 150, 42, 74], "loop": _v(245, 238), "richting": "achter", "binnen": _v(214, 300)}],
		"grapjes": [
			# het grote boek: een tik, en er dwarrelt stof uit. Bladeren doet het verhaal (kern/regie/boek.gd)
			{"id": "boek", "ding": "boek", "vlak": [122, 206, 96, 56], "geluid": "plof", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 5}]},
			# de laars wiebelt. Dat hij omvalt, en de boeken ernaast ook, zijn twee dingen tegelijk: Zaaldingen.laars(r), in spel/plekken/leeszaal/zaaldingen.gd
			{"id": "laars", "ding": "laars", "vlak": [86, 126, 40, 38], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 2}]},
			{"id": "moenier", "ding": "moenier", "vlak": [189, 98, 34, 36], "geluid": "muis_mmm", "doet": [{"beeld": "moenier#kijkt", "ms": 900}, {"geluid": "muis_kauwt"}, {"beeld": "moenier#kauwt0", "ms": 150}, {"beeld": "moenier#kauwt1", "ms": 150}, {"beeld": "moenier#kauwt0", "ms": 150}, {"beeld": "moenier#kauwt1", "ms": 150}, {"beeld": "moenier#0", "ms": 100}]},
			{"id": "ladder", "ding": "ladder", "vlak": [191, 160, 32, 42], "geluid": "krak", "doet": [{"schud": 1}, {"geluid": "roets"}, {"deeltjes": "stof", "aantal": 2}]},
			# het deksel wipt op: alleen een kruimel
			{"id": "koektrommel", "ding": "koektrommel", "vlak": [84, 172, 34, 50], "geluid": "deksel_op", "doet": [{"beeld": "koektrommel#wipt", "ms": 520}, {"deeltjes": "kruimel", "aantal": 2}, {"geluid": "deksel_dicht"}, {"beeld": "koektrommel#0", "ms": 100}]},
			{"id": "gordijn", "ding": "gordijn", "vlak": [132, 144, 54, 58], "geluid": "doek", "doet": [{"beeld": "gordijn#wiebel0", "ms": 150}, {"beeld": "gordijn#open", "ms": 100}, {"beeld": "gordijn#wiebel1", "ms": 150}, {"beeld": "gordijn#open", "ms": 100}]},
			{"id": "nachtbord", "ding": "nachtbord", "vlak": [142, 62, 44, 76], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 3}]},
			{"id": "baliebord", "ding": "baliebord", "vlak": [12, 226, 82, 46], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 3}]},
			{"id": "lamp", "ding": "lamp_1", "vlak": [26, 58, 36, 62], "geluid": "tinkel", "doet": [{"schud": 1}, {"deeltjes": "ster", "aantal": 2}]},
			# wat er pas later staat
			{"id": "toeter", "ding": "toeter", "vlak": [222, 230, 48, 58], "geluid": "toeter_pfff", "doet": [{"beeld": "toeter#stoot0", "ms": 240}, {"deeltjes": "stof", "aantal": 3}, {"beeld": "toeter#0", "ms": 160}, {"schud": 1}]},
			{"id": "meeuw", "ding": "meeuw", "vlak": [136, 164, 40, 36], "geluid": "klop", "doet": [{"beeld": "meeuw#tikt", "ms": 110}, {"beeld": "meeuw#vis", "ms": 150}, {"geluid": "klop"}, {"beeld": "meeuw#tikt", "ms": 110}, {"beeld": "meeuw#vis", "ms": 100}]},
			{"id": "krab", "ding": "krab", "vlak": [160, 270, 36, 36], "geluid": "klik", "doet": [{"beeld": "krab#doet0", "ms": 160}, {"beeld": "krab#doet1", "ms": 120}, {"geluid": "klik"}, {"beeld": "krab#doet0", "ms": 160}, {"beeld": "krab#zit", "ms": 100}]},
			{"id": "kikker", "ding": "kikker", "vlak": [16, 278, 36, 34], "geluid": "kikker", "doet": [{"beeld": "kikker#doet0", "ms": 500}, {"beeld": "kikker#zit", "ms": 100}]},
			# plop, de sok schiet uit de hoorn. Dat doet het verhaal; hier wiebelt hij alleen
			{"id": "sok", "ding": "sok", "vlak": [194, 230, 34, 36], "geluid": "plop", "doet": [{"schud": 1}]},
			{"id": "dadelzak", "ding": "dadelzak", "vlak": [0, 186, 34, 36], "geluid": "plop", "doet": [{"schud": 1}, {"deeltjes": "kruimel", "aantal": 2}]}],
		"verstop": [_verstop("bij_de_balie", 40, 292), _verstop("bij_de_deur", 252, 262), _verstop("voor_het_boek", 164, 292), _verstop("voor_links", 34, 326), _verstop("op_het_kleed", 200, 322)],
	}

func bouw() -> void:
	maat(270, 360, NUL)
	na_grond(_schilder)
	beeldje("niets", "niets")
	var ver := {"ver": true}
	# --- aan de wand, van achter naar voren
	_los("raam", Vector2i(164, 202), {"0": {}, "lichtje": {"stand": "lichtje"}, "open": {"stand": "open"}}, ver)
	_los("luiken", Vector2i(164, 202), {"dicht": {}, "half": {"open": 1}, "open": {"open": 2}}, ver)
	_los("laarzen", Vector2i(135, 214), {"0": {}}, ver)
	verschoven("laarzen#wip", "laarzen#0", Vector2i(0, -2))
	_los("boeken", M.BOEKEN, {"0": {}, "val1": {"val": 1}, "val2": {"val": 2}, "val3": {"val": 3}, "om": {"val": 4}}, ver)
	_los("laars", M.LAARS, {"0": {}, "schuin": {"stand": "schuin"}, "om": {"stand": "om"}}, ver)
	_los("deur", Vector2i(245, 214), {"open": {}, "dicht": {"stand": "dicht"}, "luik": {"stand": "luik"}, "klem": {"stand": "klem"}}, ver)
	_los("ladder", M.LADDER, {"": {}}, ver)
	_straks("moenier", M.MOENIER, {"0": {}, "kauwt0": {"stand": "kauwt0"}, "kauwt1": {"stand": "kauwt1"}, "kijkt": {"stand": "kijkt"}}, ver)
	_los("gordijn", Vector2i(164, 202), {"open": {}, "wiebel0": {"wieg": 1.0}, "wiebel1": {"wieg": -1.0}, "val0": {"dicht": 0.42}, "val1": {"dicht": 0.8}, "dicht": {"dicht": 1.0}, "kier": {"dicht": 1.0, "kier": true}}, ver)
	_los("nachtbord", Vector2i(164, 134), {"nacht": {}, "draai0": {"draai": 1}, "draai1": {"draai": 2}, "draai2": {"draai": 1, "kant": "dag"}, "dag": {"kant": "dag"}, "nachtlicht": {"licht": true}, "daglicht": {"kant": "dag", "licht": true}}, ver)
	for i in M.LAMPEN.size(): _los("lamp_%d" % (i + 1), M.LAMPEN[i], {"uit": {"nr": i}, "aan": {"nr": i, "aan": true}}, {"ver": true, "model": "lamp"})
	# --- wat op de vloer staat
	_los("balie", Vector2i(0, 273), {"": {}}, {"rij": 262})
	_los("baliebord", Vector2i(53, 267), {"": {}, "licht": {"licht": true}}, {"rij": 263})
	_los("koektrommel", M.TROMMEL, {"0": {}, "wipt": {"stand": "wipt"}, "zonder": {"stand": "zonder"}, "koekjes": {"stand": "koekjes"}, "om": {"stand": "om"}, "licht": {"licht": true}}, {"rij": 272})
	for i in 2: verschoven("koektrommel#rammelt%d" % i, "koektrommel#0", Vector2i(1 - i * 2, 0))
	_straks("deksel", M.TROMMEL, {"": {}}, {"rij": 273})
	_straks("dadelzak", M.ZAK, {"": {}}, {"rij": 273})
	_los("tafel", M.TAFEL, {"": {}}, {"rij": 262})
	_los("boek", M.BOEK, {"dicht": {}, "los": {"stand": "los"}, "gaat0": {"stand": "gaat0"}, "gaat1": {"stand": "gaat1"}, "open": {"stand": "open"}, "goud": {"stand": "goud"}, "leeg": {"stand": "leeg"},
		"slaat0": {"stand": "slaat0"}, "slaat1": {"stand": "slaat1"}, "slaat2": {"stand": "slaat2"}}, {"rij": 263})
	_straks("karretje", M.KAR, {"": {}})
	_straks("toeter", M.KAR + Vector2i(4, -17), {"0": {}, "stoot0": {"stand": 1}, "stoot1": {"stand": 2}}, {"rij": M.KAR.y - 1})
	_straks("leitje", M.KAR + Vector2i(-20, -6), {"": {}}, {"rij": M.KAR.y + 1})
	# klein leven, in hoofdstukje 14: de meeuw op de vensterbank, en wie er met haar door het luikje kwam
	_straks("meeuw", M.VOGEL, {"zit": {"doet": "rust"}, "knipper": {"doet": "knipper"}, "kijkt": {"doet": "kijk"}, "roept": {"doet": "roept"}, "vlieg0": {"doet": "vliegA"}, "vlieg1": {"doet": "vliegB"}, "glijdt": {"doet": "glijdt"}, "vis": {"doet": "vis"}, "tikt": {"doet": "tikt"}}, {"ver": true})
	for w: String in M.KLEIN: _straks(w, M.KLEIN[w], {"zit": {"wie": w}, "doet0": {"wie": w, "doet": "knipA" if w == "krab" else "kwaak"}, "doet1": {"wie": w, "doet": "knipB" if w == "krab" else "rust"}, "loopt0": {"wie": w, "doet": "loopA" if w == "krab" else "hurkt"}, "loopt1": {"wie": w, "doet": "loopB" if w == "krab" else "sprong"}}, {"model": "beestje"})
	_straks("sok", M.KAR + Vector2i(4 - 18, -17 - 54), {"in": {}, "vliegt": {"stand": "vliegt"}, "ligt": {"stand": "ligt"}}, {"rij": M.KAR.y + 2})
	_los("glans_stof", Vector2i(210, 306), _reeks(8), {"rij": 900})
	_lus("glans_stof", range(8), 380)
	for q: Array in [[24, 262, 88], [140, 262, 48]]: _blok(q[0], q[1], q[2])

## Tussen deze kolommen kun je niet lopen, op rij `py`.
func _blok(px: float, py: float, breed: float) -> void:
	for x in range(int(px), int(px + breed) + 1, 11):
		var w := voxel(x, py)
		blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img: Image = Zaal.teken().klaar(func(x: int, y: int) -> float: return Zaal.licht(x, y - M.BOVEN))
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

func _schilder() -> void:
	var img: Image = Zaal.teken().klaar(func(x: int, y: int) -> float: return Zaal.licht(x, y - M.BOVEN))
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + M.BOVEN))
			_laag[y * b + x] = GROND if y >= M.VLOER else MUUR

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
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op["rij"] - px.y if op.has("rij") else 0, "ver": op.get("ver", false), "beeld": [namen[0]], "ms": 200, "lus": false})

## Laat een ding uit zichzelf bewegen: de beeldjes `rij` om de beurt.
func _lus(id_: String, rij: Array, ms: int) -> void:
	for d in dingen:
		if d.id == id_: d.merge({"beeld": rij.map(func(k: Variant) -> String: return "%s#%s" % [id_, k]), "ms": ms, "lus": true}, true)

## Een ding dat er nog niet is: zijn plek staat klaar, en met zet_beeld("<id>", "<id>") verschijnt het.
func _straks(id_: String, px: Vector2i, beelden: Dictionary, op := {}) -> void:
	_los(id_, px, beelden, op)
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
