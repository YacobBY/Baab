# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De werkplaats van Baba, de bordenschilder: de plek van het derde hoofdstukje. Rechts de deur naar het plein, met het zonlicht dat naar binnen valt; links het fornuis; en
## achterin de trap naar het dak, met de ronde leuning (de letter Raa). De achterwand is plat: zo staan de letters op de borden recht voor je.
## Alles is getekend op de plek waar het in de kamer staat (vel.gd), dus punten hieronder zijn gewoon pixels van het beeld; _op() maakt er voxels van.
##   kamer.gd    de wanden, de vloer, het kleed en het licht         trap.gd      de trap en de leuning
##   wand.gd     de acht borden, het raam, en de plank met oude borden      fornuis.gd   het fornuis, zijn bord en de ketel
##   spullen.gd  de ezel, de verfkast, de verfpotten, de mand, en de werktafel vooraan
## De punten die het verhaal nodig heeft staan in spel/plekken/werkplaats/werkplaats.json: verschuif je hier iets, kijk die dan ook na (test_werkplaats.gd).
const Kamer := preload("kamer.gd")
const Wand := preload("wand.gd")
const Trap := preload("trap.gd")
const Fornuis := preload("fornuis.gd")
const Spullen := preload("spullen.gd")
const Bed := preload("bed.gd")
const Nacht4 := preload("nacht4.gd")
const Nacht7 := preload("nacht7.gd")
const MOENIER := Vector2i(66, 104)
const VERF := {"verfpot_1": [Vector2i(66, 246), "rood"], "verfpot_2": [Vector2i(104, 250), "geel"], "verfpot_3": [Vector2i(142, 246), "blauw"]}      ## op het kleed: het kind kiest er een

func gegevens() -> Dictionary:
	return {
		"naam": "De werkplaats", "gebied": "dorp", "binnen": true, "geluid": "binnen", "avond": true,
		"vloer": [[236, 182], [252, 180], [262, 190], [250, 205], [226, 212], [222, 224], [224, 242], [212, 260], [46, 260], [26, 248], [28, 222], [54, 205], [132, 204], [150, 201], [226, 200]].map(func(q: Array) -> Array: return _op(q[0], q[1]).slice(0, 2)),
		# Niemand staat lager dan rij 249: op een kleine tablet ligt daar de balk met Stip en de tas.
		"staan": {"speler": _op(150, 244, 3), "maatje": _op(94, 248, 0), "baba": _op(70, 213, 0), "rana": _op(196, 214, 3),
			"plein": _op(222, 207, 3), "dak": _op(206, 204, 1), "fornuis": _op(108, 228, 2), "baba_fornuis": _op(66, 208, 2), "leuning": _op(178, 240, 2), "ezel": _op(154, 222, 2),
			"rana_kast": _op(120, 206, 0), "rana_trap": _op(207, 162, 3) + [21, 0],
			# de nacht van verhaal 3: voor de bedstee, en Baba ernaast
			"bed": _op(176, 216, 1), "bed_maatje": _op(136, 212, 2), "baba_bed": _op(214, 226, 3), "rana_mand": _op(246, 231, 3) + [9, 0],
			"baba7": _op(204, 236, 3), "stip_naambord": _op(94, 246, 2), "stip_misbaahbord": _op(150, 226, 2),      # de laatste nacht
			"baba_wand": _op(44, 222, 0), "stip_rivierbord": _op(150, 226, 2), "stip_winkelbord": _op(130, 208, 2),      # de nacht van verhaal 4: Baba naast de ezel, voor geen bord
			"stip_verfkast": _op(130, 208, 2), "stip_bedbord": _op(130, 208, 2), "stip_verfpot_1": _op(38, 226, 2), "stip_verfpot_2": _op(38, 226, 2), "stip_verfpot_3": _op(164, 244, 0),
			"stip_fornuis": _op(38, 238, 1), "stip_ketel": _op(38, 234, 1), "stip_leuning": _op(116, 213, 1), "stip_ezel": _op(116, 213, 2), "stip_plein": _op(224, 206, 1), "stip_dak": _op(224, 206, 1)},
		# alleen Baba, Rana en de speler (elk op zijn eigen plek) en Stip staan hier, en nooit twee tegelijk bij elkaar
		"eigen_zit": ["plein", "dak", "fornuis", "baba_fornuis", "leuning", "ezel", "rana_kast", "rana_trap", "bed", "bed_maatje", "baba_bed", "rana_mand", "baba7", "stip_naambord", "stip_misbaahbord", "baba_wand", "stip_rivierbord", "stip_winkelbord", "stip_verfkast", "stip_bedbord", "stip_verfpot_1", "stip_verfpot_2", "stip_verfpot_3", "stip_fornuis", "stip_ketel", "stip_leuning", "stip_ezel", "stip_plein", "stip_dak"],
		"uitgangen": [
			{"id": "plein", "naar": "plein", "vlak": [235, 100, 35, 78], "loop": _op(244, 188).slice(0, 2), "richting": "deur"},
			{"id": "dak", "naar": "dak", "vlak": [196, 62, 33, 126], "loop": _op(206, 204).slice(0, 2), "richting": "achter"}],
		# Het spel maakt elk tikvlak aan elke kant 2 pixels ruimer: hier zitten er dus 4 tussen twee vlakken, en is 32 breed genoeg.
		"grapjes": [
			{"id": "fornuis", "ding": "fornuis", "vlak": [0, 150, 47, 48], "geluid": "klop", "doet": [{"schud": 1}, {"geluid": "poef"}, {"deeltjes": "stof"}]},
			{"id": "fornuisbord", "ding": "fornuisbord", "vlak": [13, 60, 35, 44], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof"}]},
			# hij is leeg, en wipt van zijn ene kant op zijn andere
			{"id": "ketel", "ding": "ketel", "vlak": [8, 109, 40, 37], "geluid": "ketel_rammel",
				"doet": [{"beeld": "ketel#rammel0", "ms": 90}, {"beeld": "ketel#rammel1", "ms": 90}, {"beeld": "ketel#rammel0", "ms": 90}, {"beeld": "ketel#rammel1", "ms": 110}, {"beeld": "ketel#0", "ms": 260}, {"beeld": "ketel#rammel1", "ms": 90}, {"beeld": "ketel#rammel0", "ms": 110}, {"beeld": "ketel#0", "ms": 100}]},
			{"id": "moenier", "ding": "moenier", "vlak": [50, 86, 32, 22], "geluid": "muis_mmm", "doet": [{"schud": 1}]},
			{"id": "raam", "ding": "raam", "vlak": [53, 46, 32, 56], "geluid": "vleugels",
				"doet": [{"beeld": "raam#land0", "ms": 130}, {"beeld": "raam#land1", "ms": 130}, {"beeld": "raam#zit", "ms": 520}, {"beeld": "raam#kijkt", "ms": 620}, {"geluid": "meeuw"}, {"beeld": "raam#roept", "ms": 520}, {"beeld": "raam#zit", "ms": 420}, {"geluid": "vleugels"}, {"beeld": "raam#land1", "ms": 130}, {"beeld": "raam#land0", "ms": 130}, {"beeld": "raam#0", "ms": 100}]},
			# een bel, en dan een vlek op de vloer die langzaam weer verdwijnt
			{"id": "verfpotten", "ding": "verfpotten", "vlak": [53, 108, 32, 60], "geluid": "blub",
				"doet": _blub("geel"), "derde": _blub("blauw") + [{"geluid": "blub"}] + _blub("rood")},
			# de letters brommen (dat doet het verhaal), en de oude bordjes op de plank rammelen mee. Het vlak begint boven het beeld: zo schuift een tablet de borden niet weg
			{"id": "wand", "ding": "wand", "vlak": [38, -92, 192, 200], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof"}]},
			# verhaal 4: het bord van de rivier op de ezel, en dat van het winkeltje
			{"id": "rivierbord", "ding": "rivierbord", "vlak": [80, 107, 58, 46], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "winkelbord", "ding": "winkelbord", "vlak": [183, 17, 47, 40], "geluid": "klop", "doet": [{"schud": 1}]},
			# de laatste nacht: het bord voor je eigen naam, onder arnab, en het achtste bord dat wakker werd
			{"id": "naambord", "ding": "naambord", "vlak": [111, 108, 70, 34], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "misbaahbord", "ding": "misbaahbord", "vlak": [81, 68, 56, 36], "geluid": "klop", "doet": [{"schud": 1}]},
			# het grote bord draait om: aan de achterkant liep iemand met verf aan haar pootjes
			{"id": "ezel", "ding": "ezel", "vlak": [90, 112, 40, 82], "geluid": "krak",
				"doet": [{"beeld": "ezel#draai", "ms": 130}, {"beeld": "ezel#achter", "ms": 1300}, {"geluid": "krak"}, {"beeld": "ezel#draai", "ms": 130}, {"beeld": "ezel", "ms": 100}]},
			# wie giechelt daar? Het deurtje gaat op een kier, en gauw weer dicht
			{"id": "verfkast", "ding": "verfkast", "vlak": [136, 108, 42, 58], "geluid": "giechel",
				"doet": [{"schud": 1}, {"beeld": "verfkast#kier", "ms": 900}, {"geluid": "klop"}, {"beeld": "verfkast#dicht", "ms": 100}]},
			{"id": "mand", "ding": "mand", "vlak": [228, 194, 42, 38], "geluid": "plop",
				"doet": [{"beeld": "mand#puntje", "ms": 200}, {"beeld": "mand#staart0", "ms": 260}, {"beeld": "mand#staart1", "ms": 220}, {"beeld": "mand#staart0", "ms": 220}, {"beeld": "mand#staart1", "ms": 260}, {"beeld": "mand#staart2", "ms": 420}, {"geluid": "zwiep"}, {"beeld": "mand#puntje", "ms": 110}, {"beeld": "mand#0", "ms": 100}]},
			{"id": "leuning", "ding": "leuning", "vlak": [135, 100, 60, 71], "geluid": "tinkel", "doet": [{"schud": 1}, {"deeltjes": "ster"}]}],
		"verstop": [
			_verstop("bij_mand", 226, 244, "mand"), _verstop("bij_fornuis", 52, 212, ""), _verstop("bij_ezel", 88, 206, ""), _verstop("op_de_tree", 146, 190, ""), _verstop("op_het_kleed", 190, 252, "")],
	}

## Een punt van de vloer, in pixels van het beeld, als staplek: [x, z, kijkt].
static func _op(px: float, py: float, kijkt := 0) -> Array:
	var s := py - Kamer.O.y
	var d := (px - Kamer.O.x) * 0.5
	return [snappedf((s + d) * 0.5, 0.5), snappedf((s - d) * 0.5, 0.5), kijkt]

static func _verstop(id_: String, px: float, py: float, achter: String) -> Dictionary: return {"id": id_, "x": _op(px, py)[0], "z": _op(px, py)[1], "y": 0, "achter": achter}

static func _blub(kleur: String) -> Array:
	return [{"beeld": "verfpotten#%s_blub0" % kleur, "ms": 200}, {"beeld": "verfpotten#%s_blub1" % kleur, "ms": 320}, {"geluid": "plop"}, {"beeld": "verfpotten#%s_spat0" % kleur, "ms": 170}, {"beeld": "verfpotten#%s_spat1" % kleur, "ms": 900},
		{"beeld": "verfpotten#%s_spat2" % kleur, "ms": 480}, {"beeld": "verfpotten#%s_spat3" % kleur, "ms": 480}, {"beeld": "verfpotten#0", "ms": 100}]

func bouw() -> void:
	maat(270, 360, Kamer.O)
	later = ["bed", "verfpot_", "niets", "raam#nacht", "fornuis#gloeit", "moenier"]
	zelf_nacht = {"bedstee": Bed.KAST, "bedbord": null, "raam#nacht": Wand.RAAM, "fornuis#gloeit": Fornuis.VOET, "moenier": MOENIER}
	later4 = ["winkelbord", "rivierbord", "raam#open"]      # de nacht van verhaal 4
	zelf_nacht.merge({"winkelbord": Wand.voetpunt(8), "rivierbord": Spullen.EZEL, "raam#open": Wand.RAAM})
	later7 = ["naambord7", "misbaahbord7", "raam7", "havenzicht7", "havenlijst7", "plankje7"]      # de laatste nacht, die van verhaal 7
	zelf_nacht.merge({"naambord7": Nacht7.NAAMVOET, "misbaahbord7": Wand.voetpunt(5), "raam7": Wand.RAAM})
	Kamer.nacht = avond
	tint = Vector3(0.40, 0.42, 0.62)                         # 's nachts (verhaal 3): stil en blauw, met een warme hoek bij het fornuis
	lichtjes.append([Vector2i(24, 170), 74, Palet.VUUR])
	lichtjes.append([Vector2i(159, 139), 44, Palet.LICHT_D])
	na_grond(_schilder)
	# --- aan de wanden
	_los("trap", Trap.VOET, {"": {}, "open": {"open": true}}, {"ver": true})
	_los("wand", Wand.PLANK, {"": {}}, {"ver": true})
	for nr: int in Wand.BORDEN: _los("wandbord_%d" % nr, Wand.voetpunt(nr), {"": {"nr": nr}}, {"ver": true, "model": "wandbord"})
	_los("raam", Wand.RAAM, _reeks(8).merged({"land0": {"vogel": "land0"}, "land1": {"vogel": "land1"}, "zit": {"vogel": "zit"}, "kijkt": {"vogel": "kijkt"}, "roept": {"vogel": "roept"}}), {"ver": true})
	_lus("raam", range(8), 900)
	_los("fornuisbord", Fornuis.BORDVOET, {"": {}, "licht": {"licht": true}}, {"ver": true})
	_los("verfkast", Spullen.KAST, {"dicht": {"stand": "dicht"}, "kier": {"stand": "kier"}, "open": {"stand": "open"}, "leeg": {"stand": "leeg"}}, {"ver": true})
	# verhaal 3: Baba schuurde hem, en nu is het je bed. r.beeld("verfkast", "bedstee#dicht"); het bord en de potten zijn er pas als het verhaal ze neerzet
	for s: String in ["dicht", "licht", "kier", "open"]: beeldje("bedstee#" + s, "bedstee", {"stand": s})
	beeldje("raam#nacht", "raam", {"nacht": true})
	for i in 2: beeldje("fornuis#gloeit%d" % i, "fornuis", {"na": true, "beeld": i})
	beeldje("niets", "niets")
	_straks("bedbord", Bed.BORDVOET, "bedbord", {"": {}, "licht": {"licht": true}}, {"ver": true, "d": 30})
	_straks("winkelbord", Wand.voetpunt(8), "winkelbord", {"": {}, "bijna": {"licht": 1}, "licht": {"licht": 2}}, {"ver": true, "d": 6})
	_straks("rivierbord", Spullen.EZEL, "rivierbord", {"": {}, "bijna": {"licht": 1}, "licht": {"licht": 2}}, {"d": 1})
	beeldje("raam#open", "raam#open")
	_straks("naambord", Nacht7.NAAMVOET, "naambord7", {"7": {}, "7#licht": {"licht": true}}, {"ver": true, "d": 32})
	_straks("misbaahbord", Wand.voetpunt(5), "misbaahbord7", {"7": {}, "7#bijna": {"licht": 1}, "7#licht": {"licht": 2}}, {"ver": true, "d": 6})
	for i in 4: beeldje("raam7#%d" % i, "raam7", {"licht": i})
	for n: String in ["havenzicht7", "havenlijst7", "plankje7"]: beeldje(n, n)      # van dichtbij: spel/plekken/werkplaats/havenraam.gd
	beeldje("plankje7#licht", "plankje7", {"licht": true})
	_straks("moenier", MOENIER, "moenier", {"slaapt": {"stand": "slaapt"}}, {"ver": true, "d": 8})      # in de nacht van verhaal 3 slaapt hij op de vensterbank, vlak bij het warme fornuis
	for n: String in VERF: _straks(n, VERF[n][0], "verfpot", {"": {"kleur": VERF[n][1]}})
	for n: String in ["bed", "bedhout", "beddek", "bedlamp", "bedveer"]: beeldje(n, n)      # van dichtbij: spel/plekken/werkplaats/bed.gd zet het in elkaar
	beeldje("bedlamp#1", "bedlamp", {"beeld": 1})
	var potten := {"0": {}, "blub": {"doet": "blub1", "kleur": 1}}
	for i in 3:
		for doet: String in ["blub0", "blub1", "spat0", "spat1", "spat2", "spat3"]: potten["%s_%s" % [["rood", "geel", "blauw"][i], doet]] = {"doet": doet, "kleur": i}
	_los("verfpotten", Spullen.POTTEN, potten, {"ver": true})
	# --- wat ervoor staat
	_los("fornuis", Fornuis.VOET, {"uit": {}, "aan0": {"aan": true, "beeld": 0}, "aan1": {"aan": true, "beeld": 1}})
	_los("ketel", Fornuis.KETEL, {"0": {}, "rammel": {"doet": "rammel0"}, "rammel0": {"doet": "rammel0"}, "rammel1": {"doet": "rammel1"}, "fluit": {"doet": "fluit0"}, "fluit0": {"doet": "fluit0"}, "fluit1": {"doet": "fluit1"}}, {"d": 54})
	_los("ezel", Spullen.EZEL, {"": {}, "draai": {"stand": "draai"}, "achter": {"stand": "achter"}})
	_los("leuning", Trap.LEUNINGVOET, {"": {}})
	_los("mand", Spullen.MAND, {"0": {}, "staart": {"doet": "staart0"}, "staart0": {"doet": "staart0"}, "staart1": {"doet": "staart1"}, "staart2": {"doet": "staart2"}, "puntje": {"doet": "puntje"}})
	# --- wat er uit zichzelf beweegt: er borrelt een pot, en om de beurt kijkt er iemand uit de kast en steekt er een puntje van een staart uit de mand
	_lus("verfpotten", [0, 0, 0, 0, 0, "geel_blub0", 0, 0, 0, 0, 0, 0, 0, "rood_blub0", 0, 0, 0, 0], 460)
	_lus("verfkast", RUST.slice(0, 6).map(func(_i: int) -> String: return "dicht") + ["kier", "kier"] + RUST.map(func(_i: int) -> String: return "dicht"), 460)
	_lus("mand", RUST.map(func(_i: int) -> int: return 0) + [0, 0, "puntje", "puntje", 0, 0, 0, 0], 460)
	_los("glans_stof", Kamer.STOF, _reeks(8), {"ver": false, "d": 900})
	_lus("glans_stof", range(8), 380)
	for q: Array in [[7, 190, 48, 197], [226, 214, 268, 231]]:      # hier loop je omheen
		var a := _op((q[0] + q[2]) * 0.5, (q[1] + q[3]) * 0.5)
		blok.append([a[0] - 6, a[1] - 6, a[0] + 6, a[1] + 6])
	vooraan("werktafel", 0, 360)

const RUST := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]       ## tien beeldjes lang gebeurt er niets

## De wand loopt door tot aan de zoldering.
func bouw_boven() -> void:
	maat(270, BOVEN)
	Kamer.nacht = avond
	tint = Vector3(0.40, 0.42, 0.62)
	var img: Image = Kamer.teken_boven(BOVEN).klaar(func(x: int, y: int) -> float: return Kamer.licht(x, y - BOVEN))
	for y in h: for x in b:
		_kl[y * b + x] = Art.rgb(img.get_pixel(x, y))
		_laag[y * b + x] = MUUR                               # anders is het lucht, en wordt het hier 's nachts niet donker
	if avond: _maak_avond()

## De hele kamer is een schilderij: het gaat over de vloer en de muren heen, met het licht erin.
func _schilder() -> void:
	var img: Image = Kamer.teken().klaar(Kamer.licht)
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y))
			_laag[y * b + x] = GROND if y >= Kamer.voet(x + 0.5) else MUUR

# ------------------------------------------------------------------ dingen neerzetten

static func _reeks(n: int) -> Dictionary:
	var uit := {}
	for i in n: uit[str(i)] = {"beeld": i}
	return uit

## Een los ding op pixel `px`, met al zijn beeldjes: {naam: instellingen}; het eerste staat er. De platen heten "<id>#<naam>", of "<id>" zonder naam.
func _los(id_: String, px: Vector2i, beelden: Dictionary, op := {}) -> void:
	var namen: Array = beelden.keys().map(func(n: String) -> String: return id_ if n == "" else id_ + n if n.begins_with("7") and op.get("model", "").ends_with("7") else id_ + "#" + n)
	for i in namen.size(): beeldje(namen[i], op.get("model", id_), beelden.values()[i])
	var w := voxel(px.x, px.y)
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": [namen[0]], "ms": 200, "lus": false})

## Een ding dat er nog niet is: zijn plek staat klaar, en met r.beeld("<id>", "<id>") verschijnt het. 's Nachts is het zo licht als het getekend is.
func _straks(id_: String, px: Vector2i, model: String, beelden: Dictionary, op := {}) -> void:
	_los(id_, px, beelden, {"model": model}.merged(op))
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"], "avond": "niets"}, true)
	if model == "verfpot": dingen[-1]["vlak"] = [px.x - 17, px.y - 33, 34, 36]

## Laat een ding uit zichzelf bewegen: de beeldjes `rij` om de beurt.
func _lus(id_: String, rij: Array, ms: int) -> void:
	for d in dingen:
		if d.id == id_: d.merge({"beeld": rij.map(func(k: Variant) -> String: return "%s#%s" % [id_, k]), "ms": ms, "lus": true}, true)
