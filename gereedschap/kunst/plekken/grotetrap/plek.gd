# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De grote trap, recht van voren gezien, in twee lichten: de ochtend (hoofdstukje 11) en de nacht (15). In het midden een blok met een deur als een boek, aan twee kanten een trap die met een bocht
## het beeld uit loopt, links vooraan de wijzer op zijn paal, rechts vooraan een kar onder een doek. Achter de ene leuning ligt een stukje haven, boven de andere hangt 's nachts de maan.
## Waar alles staat is maten.gd. De punten die het verhaal nodig heeft staan in spel/plekken/grotetrap/grotetrap.json: verschuif je hier iets, kijk die dan ook na (test_grotetrap.gd).
const M := preload("maten.gd")
const Vel := preload("vel.gd")
const Lucht := preload("lucht.gd")
const Stad := preload("stad.gd")
const Trappen := preload("trappen.gd")
const Deur := preload("deur.gd")
const Grond := preload("grond.gd")

const NUL := Vector2i(135, M.VLOER)    ## de pixel van voxel (0, 0, 0)
const HOEK := Vector2i(0, 0)
const KANTEN := ["links", "rechts"]
const YASMIN := Vector2i(191, 187)
const BOOTJES: Array = [Vector2i(195, 171), Vector2i(219, 157), Vector2i(243, 145)]
## Wat 's nachts zelf licht geeft, of al nachtkleurig is: hierop, of met #licht erachter
const LICHT := ["zwerm", "ster", "lantaarn#aan", "krab", "meeuw", "veer", "yasmin#slaapt", "yasmin#kijkt", "bootje_0@avond", "bootje_1@avond", "bootje_2@avond"]

## Een plek op de vloer in voxels, van een pixel. Alles hieronder is in pixels opgeschreven: dat leest makkelijker, want de plek is recht van voren.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _sta(px: float, py: float, kijkt: int) -> Array: return _v(px, py) + [kijkt]
## Ergens hoog: op dit punt van het beeld, en zo ver naar voren alsof het op rij `rij` van de grond staat.
static func _hoog(px: float, py: float, rij: float, kijkt: int) -> Array: return _v(px, rij) + [kijkt, (rij - py) / 2.0]
## Op tree `i` van een trap (0 is de onderste): zo hoog boven de grond.
static func _tree(kant: String, i: int, kijkt: int) -> Array:
	var p := Trappen.tree(kant, i, 95.0 if i > 0 else 88.0)      # dicht bij de leuning: verder naar buiten staat de wijzer ervoor
	var hoog := (i + 1) * Trappen.HOOG
	return _v(p.x, p.y + hoog) + [kijkt, hoog / 2.0]
static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

func gegevens() -> Dictionary:
	var staan := {
		# Stip links, jij in het midden, en wie erbij is rechts. Het leeslint, tussen Stip en jou in, blijft vrij
		"speler": _sta(146, 312, 2), "maatje": _sta(76, 313, 0), "baba": _sta(190, 310, 3), "rana": _sta(192, 312, 3), "rana_kar": _sta(232, 306, 3),
		# in de deur
		"deur": _sta(130, 303, 1), "leeuw": _sta(130, 297, 0),
		# als ze opengaat: jij en Stip opzij, dan is de hele opening te zien, ook twee ogen heel laag
		"speler_opzij": _sta(76, 313, 1), "maatje_opzij": _sta(36, 316, 1),
		# 's nachts, als het kind een trap kiest: samen voor de deur, zodat allebei de trappen te zien zijn
		"speler_nacht": _sta(154, 313, 2), "maatje_nacht": _sta(106, 314, 1),
		# onder aan de trap
		"trap_links": _sta(69, 306, 2), "trap_rechts": _sta(200, 306, 1),
		# waar Stip gaat staan om iets aan te wijzen
		"stip_boekdeur": _sta(80, 306, 1), "stip_kar": _sta(196, 312, 0), "stip_wijzer": _sta(76, 312, 2), "stip_leeslint": _sta(80, 314, 0), "stip_toren": _sta(80, 306, 1), "markt": _sta(34, 322, 0), "stip_markt": _sta(76, 316, 2)}
	# de leeuw als hij nog alleen twee ogen is: in het luikje, en in de open deur, laag, hoger, en zo hoog als hij staat (zijn vel leeuw@ogen; het punt ligt midden tussen zijn ogen)
	for q: Array in [["luikje", M.LUIKJE.get_center().x, M.LUIKJE.get_center().y], ["ogen_laag", 131, 282], ["ogen_midden", 131, 252], ["ogen_hoog", 131, 223]]: staan[q[0]] = _hoog(q[1], q[2], 264, 0)
	for kant: String in KANTEN:
		var om := 2 if kant == "links" else 1
		for i in 3: staan["trap_%s_%d" % [kant, i + 1]] = _tree(kant, i, om)      # de eerste drie treden, om op en af te huppen. Waar ze allemaal zijn staat in grotetrap.json (treden)
		staan["speler_halte_" + kant] = _tree(kant, 3, om)                         # halverwege: daar zit de krab, of de meeuw
		staan["maatje_halte_" + kant] = _tree(kant, 1, om)
	# wijst Stip een ding aan dat bij een ander hoort, dan staat ze daar
	for q: Array in [["boekdeur", ["boekdeurbord", "luikje"]], ["wijzer", ["wijzerbord", "rondbord", "pijl"]]]: for d: String in q[1]: staan["stip_" + d] = staan["stip_" + q[0]]
	staan["stip_trap_links"] = staan["trap_links"]
	staan["stip_trap_rechts"] = staan["trap_rechts"]
	var draai := range(1, 25).map(func(i: int) -> Dictionary: return {"beeld": "pijl#%d" % (i % 8), "ms": 45 + i * i / 5})
	# een trap is geen uitgang: het verhaal brengt je naar het dak (spel/plekken/grotetrap/trap.gd). Een tik erop is voor het verhaal; zolang dat niets zegt klinkt er alleen een stap
	var trappen := KANTEN.map(func(kant: String) -> Dictionary: return {"id": "trap_" + kant, "ding": "trap_" + kant, "vlak": [60, 184, 33, 82] if kant == "links" else [211, 162, 55, 74], "geluid": "stap_steen", "doet": [{"schud": 1}]})
	return {
		"naam": "De grote trap", "gebied": "stad", "geluid": "trap", "avond": true,
		"vloer": [_v(12, 300), _v(262, 300), _v(262, 330), _v(12, 330)],
		"staan": staan,
		"bij": {"leeuw": _v(160, 312)},
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return not n in ["speler", "trap_links"]),
		"uitgangen": [{"id": "leeszaal", "naar": "leeszaal", "vlak": [M.DEUR.position.x, M.DEUR.position.y, M.DEUR.size.x, M.DEUR.size.y], "loop": _v(130, 303), "richting": "deur", "binnen": _v(146, 312)},
			# links onder de wijzer door, de stad in
			{"id": "markt", "naar": "markt", "vlak": [0, 262, 40, 58], "loop": _v(34, 322), "richting": "links", "binnen": _v(146, 312)}],
		"grapjes": trappen + [
			{"id": "leeslint", "ding": "leeslint", "vlak": [90, 282, 38, 37], "geluid": "touw", "doet": [{"beeld": "leeslint#trek", "ms": 320}, {"geluid": "boeken_vallen"}, {"beeld": "leeslint", "ms": 1500}, {"geluid": "sst"}, {"wacht": 500}]},      # achter de deur valt iets om, en dan: sst!
			# de pijl tolt drie keer rond, en gaat steeds langzamer
			{"id": "wijzer", "ding": "pijl", "vlak": [4, 158, 50, 60], "geluid": "wijzer_piept", "doet": draai},
			{"id": "kar", "ding": "kar", "vlak": [210, 240, 58, 74], "geluid": "giechel", "doet": [{"beeld": "kar#beweeg0", "ms": 160}, {"beeld": "kar#doek", "ms": 80}, {"beeld": "kar#beweeg1", "ms": 160}, {"beeld": "kar#doek", "ms": 90}, {"beeld": "kar#beweeg0", "ms": 150}, {"beeld": "kar#doek", "ms": 100}]},
			# het vlak begint boven het beeld: het toneel schuift op een tablet omhoog tot het midden van het hoogste vlak, en dan blijft de lucht te zien
			{"id": "toren", "ding": "toren", "vlak": [115, -166, 40, 306], "geluid": "plop",
				"doet": [{"beeld": "toren#knipper", "ms": 200}, {"beeld": "toren#duikt", "ms": 130}, {"beeld": "toren#0", "ms": 1300}, {"beeld": "toren#duikt", "ms": 260}, {"beeld": "toren#schildpad", "ms": 100}]},
			{"id": "luikje", "ding": "luikje", "vlak": [104, 190, 50, 36], "geluid": "luikje_open", "doet": [{"beeld": "luikje#half", "ms": 420}, {"geluid": "luikje_dicht"}, {"wacht": 260}, {"beeld": "luikje#dicht", "ms": 120}]},
			{"id": "boekdeur", "ding": "boekdeur", "vlak": [97, 230, 76, 48], "geluid": "klop", "doet": [{"schud": 1}, {"wacht": 160}, {"geluid": "klop"}, {"schud": 1}, {"deeltjes": "stof", "aantal": 3}]},
			{"id": "boekdeurbord", "ding": "boekdeurbord", "vlak": [100, 146, 70, 40], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "wijzerbord", "ding": "wijzerbord", "vlak": [4, 222, 52, 35], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "rondbord", "ding": "rondbord", "vlak": [11, 263, 42, 38], "geluid": "klop", "doet": [{"schud": 1}]},
			# wie er 's nachts halverwege wacht: pas als het verhaal ze neerzet
			{"id": "krab", "ding": "krab", "vlak": [212, 172, 44, 40], "geluid": "klik", "doet": [{"beeld": "krab#knipA", "ms": 180}, {"beeld": "krab#rust", "ms": 120}, {"geluid": "klik"}, {"beeld": "krab#knipA", "ms": 180}, {"beeld": "krab#rust", "ms": 100}]},
			{"id": "meeuw", "ding": "meeuw", "vlak": [12, 116, 40, 38], "geluid": "blaadjes", "doet": [{"beeld": "meeuw#1", "ms": 600}, {"beeld": "meeuw#0", "ms": 400}]},
			# de eend zwemt een eindje heen en weer terug. 's Nachts doet het verhaal iets anders
			{"id": "yasmin", "ding": "yasmin", "vlak": [175, 164, 32, 32], "geluid": "eend_kwak", "doet": [{"schuif": [3, 0], "ms": 260}, {"schuif": [3, 0], "ms": 260}, {"wacht": 300}, {"schuif": [-3, 0], "ms": 260}, {"schuif": [-3, 0], "ms": 260}]},
			{"id": "bloemen", "ding": "bloemen", "vlak": [174, 122, 37, 36], "geluid": "blaadjes", "doet": [{"schud": 1}, {"deeltjes": "blad", "aantal": 4}]}],
		"verstop": [_verstop("bij_de_wijzer", 50, 322), _verstop("bij_de_deur", 104, 324), _verstop("in_het_midden", 150, 328), _verstop("bij_de_kar", 206, 326)],
	}

## De lucht erboven.
func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Lucht.kleur(x, y - BOVEN, avond))
	if avond: for s: Array in Lucht.sterren_boven(BOVEN): punt(s[0], s[1], s[2], s[3])

func bouw() -> void:
	maat(270, 360, NUL)
	tint = Vector3(0.31, 0.37, 0.62)                          # 's nachts blauw en stil, net als op het dak
	for y in M.VLOER: for x in b: punt(x, y, Lucht.kleur(x, y, avond))
	if avond:
		for s: Array in Lucht.sterren(): punt(s[0], s[1], s[2], s[3])
		for s: Array in Lucht.twinkelaars(): punt(s[0], s[1], Color("#FFF8E4"), 0.4)
	else:
		wolk(48, 108, 44, 4)
		wolk(94, 74, 30, 9)
		wolk(206, 112, 34, 6)
	var stad := Stad.beeld(avond)
	for y in 360: for x in 270: if stad.get_pixel(x, y).a > 0.0: punt(x, y, stad.get_pixel(x, y))
	beeldje("niets", "niets")
	# --- ver weg
	_twinkel()
	_los("glinster", Vector2i(Lucht.VAN, M.EINDER), _reeks(4), {"ver": true})
	_lus("glinster", range(4), 540)
	_los("toren", M.TOREN, {"schildpad": {}, "0": {"raam": "leeg"}, "duikt": {"raam": "duikt"}, "knipper": {"raam": "knipper"}}, {"ver": true})
	_lus("toren", ["schildpad", "schildpad", "schildpad", "schildpad", "schildpad", "knipper"], 420)
	for n: String in ["toren#schildpad", "toren#0", "toren#duikt", "toren#knipper"]: _achter_het_blok(platen[n], M.TOREN)
	_los("zwerm", M.TOREN - Vector2i(0, 58), _reeks(8), {"ver": true})
	_lus("zwerm", range(8), 220)
	for i in [2, 1, 0]:
		_los("bootje_%d" % i, BOOTJES[i], {"": {"nr": i}}, {"model": "bootje", "ver": true})
		platen["bootje_%d@avond" % i] = _plaat("bootje", {"nr": i, "nacht": true})
		dingen[-1].merge({"avond": "bootje_%d@avond" % i, "deint": 1}, true)
	# --- Yasmin de eend, vlak bij de deur op het water. Overdag met een kurk in haar snavel; 's nachts slaapt ze, en doet ze hooguit even haar kop omhoog
	_los("yasmin", YASMIN, {"zwemt0": {"stand": "zwemt0", "kurk": true}, "zwemt1": {"stand": "zwemt1", "kurk": true}}, {"ver": true})
	_lus("yasmin", ["zwemt0", "zwemt1"], 520)
	beeldje("yasmin#slaapt", "yasmin_nacht", {"stand": "slaapt", "water": true})
	beeldje("yasmin#kijkt", "yasmin_nacht", {"stand": "zwemt0"})
	dingen[-1]["avond"] = "yasmin#slaapt"
	# --- de leuningen: los, want de haven en de maan zitten erachter. Ze heten naar de trap: daar tikt het kind op, en dan gloeien ze. En een lantaarn per tree
	for kant: String in KANTEN:
		_los("trap_" + kant, HOEK, {"": {"kant": kant}}, {"model": "leuning", "diep": -60})
		for i in range(Trappen.AANTAL - 1, -1, -1): _los("lantaarn_%s_%d" % [kant, i], Trappen.lamp(kant, i), {}, {"diep": -58 + (Trappen.AANTAL - i) / 20.0})
	beeldje("lantaarn#uit", "lantaarn")
	beeldje("lantaarn#aan", "lantaarn", {"aan": true})
	# --- de deur
	_los("boekdeur", HOEK, {"dicht": {}, "kier": {"open": 0.25}, "half": {"open": 0.55}, "open": {"open": 1.0}}, {"diep": -36})
	_los("luikje", HOEK, {"dicht": {}, "half": {"open": 0.5}, "open": {"open": 1.0}}, {"diep": -34})
	_los("bloemen", HOEK, {"": {}}, {"diep": -33})
	_los("boekdeurbord", Vector2i(M.BORD[0], M.BORD[1]), {"": {"maat": M.BORD}, "licht": {"maat": M.BORD, "licht": true}}, {"model": "bord", "diep": -32})
	_los("leeslint", HOEK, {"": {}, "trek": {"stand": "trek"}, "wapper0": {"stand": "wapper0"}, "wapper1": {"stand": "wapper1"}, "wapper2": {"stand": "wapper2"}}, {"diep": 2})
	# --- de wijzer
	_los("wijzer", M.WIJZER, {"": {}}, {"model": "paal"})
	_los("ketting", Vector2i(M.WIJZERBORD[0], M.WIJZERBORD[1]), {"": {}}, {"diep": 22.5})
	_los("wijzerbord", Vector2i(M.WIJZERBORD[0], M.WIJZERBORD[1]), {"": {"maat": M.WIJZERBORD}, "licht": {"maat": M.WIJZERBORD, "licht": true}}, {"model": "bord", "diep": 23})
	_straks("rondbord", Vector2i(M.RONDBORD[0], M.RONDBORD[1]), "rondbord", {}, {"diep": 23})
	beeldje("rondbord#licht", "rondbord", {"licht": true})
	_los("pijl", M.PIJL, _reeks(8), {"diep": 23.5})
	_lus("pijl", range(8), 330)
	# --- de kar
	_los("kar", M.KAR, {"doek": {}, "beweeg0": {"stand": "beweeg0"}, "beweeg1": {"stand": "beweeg1"}, "krult0": {"stand": "krult0"}, "krult1": {"stand": "krult1"}, "glijdt0": {"stand": "glijdt0"}, "glijdt1": {"stand": "glijdt1"},
		"open": {"stand": "open"}, "leeg": {"stand": "leeg"}})
	# --- wat er pas is als het verhaal het neerzet
	var tree := Trappen.tree("rechts", 6)
	_straks("krab", Vector2i(tree), "krab", {}, {"diep": tree.y + 7 * Trappen.HOOG - M.VLOER})
	dingen[-1].merge({"avond": "niets", "blijf": true}, true)      # wat alleen 's nachts komt is al nachtkleurig: zie de verfpotten op het dak. En tik je erop, dan blijf je op je tree staan
	for k: String in ["rust", "loopA", "loopB", "knipA"]: beeldje("krab#" + k, "krab", {"doet": k})
	var zit := Trappen.lamp("links", 7) + Vector2i(-6, -6)      # tussen twee lantaarns in, met de maan achter zich
	_straks("meeuw", zit, "meeuw", {}, {"diep": -50})
	dingen[-1].merge({"avond": "niets", "blijf": true}, true)
	for i in 2: beeldje("meeuw#%d" % i, "meeuw", {"beeld": i})
	_straks("veer", zit, "veer", {}, {"diep": 60})
	dingen[-1]["avond"] = "niets"
	for i in 3: beeldje("veer#%d" % i, "veer", {"beeld": i})
	# waar jouw dier gaat staan als je op iets tikt waar het verhaal om vraagt: gewoon vooraan, en niet voor de deur langs. Bij de kar ernaast
	for d in dingen:
		if d.id in ["boekdeur", "luikje", "boekdeurbord", "leeslint", "bloemen", "toren", "wijzer", "pijl", "wijzerbord", "rondbord", "trap_links", "trap_rechts"]: d["loop"] = _v(146, 312)
		elif d.id == "kar": d["loop"] = _v(178, 313)
	na_grond(_grond_erop)
	if not avond: _minder_kleuren()
	# --- 's nachts geeft het bord van de deur licht
	lichtjes.append([Vector2i(M.BORD[0], M.BORD[1]), 66, Palet.LICHT_D])

## De treden, het blok met de deur, en het pleintje: vast, want iedereen loopt ervoor.
func _grond_erop() -> void:
	_plak(Grond.teken(avond), 0, 0, GROND)
	var v := Vel.new(0, 0, 270, 360)
	for kant: String in KANTEN: Trappen.treden(v, kant)
	Deur.blok(v)
	_plak(v.beeld(), 0, 0, GROND)

## Wat achter het blok zit zie je niet.
func _achter_het_blok(pl: Art.Plaat, voet: Vector2i) -> void:
	for y in pl.img.get_height(): if voet.y + pl.dy + y >= M.BLOK.position.y: for x in pl.img.get_width(): pl.img.set_pixel(x, y, Color(0, 0, 0, 0))

## Het ding dat het laatst is neergezet is er nog niet.
func _nog_niet() -> void: dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)

# ------------------------------------------------------------------ dingen neerzetten (zoals plekken/dak/plek.gd)

static func _reeks(n: int) -> Dictionary:
	var uit := {}
	for i in n: uit[str(i)] = {"beeld": i}
	return uit

## Een los ding op pixel `px`, met al zijn beeldjes: {naam: instellingen}; het eerste staat er. De platen heten "<id>#<naam>", of "<id>" zonder naam.
## `diep`: sorteer hem alsof hij `diep` rijen voor de rij VLOER staat, in plaats van op zijn voetpunt.
func _los(id_: String, px: Vector2i, beelden: Dictionary, op := {}) -> void:
	var namen: Array = beelden.keys().map(func(n: String) -> String: return id_ if n == "" else id_ + "#" + n)
	for i in namen.size(): beeldje(namen[i], op.get("model", id_), beelden.values()[i])
	if namen.is_empty(): namen = ["lantaarn#uit"]              # allemaal hetzelfde beeldje
	var w := voxel(px.x, px.y)
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op["diep"] - (px.y - NUL.y) if op.has("diep") else 0, "ver": op.get("ver", false), "beeld": [namen[0]], "ms": 200, "lus": false})

## Laat een ding uit zichzelf bewegen: de beeldjes `rij` om de beurt.
func _lus(id_: String, rij: Array, ms: int) -> void:
	for d in dingen:
		if d.id == id_: d.merge({"beeld": rij.map(func(k: Variant) -> String: return "%s#%s" % [id_, k]), "ms": ms, "lus": true}, true)

## Een ding dat er nog niet is: zijn plek staat klaar, en met zet_beeld("<id>", "<id>") verschijnt het.
func _straks(id_: String, px: Vector2i, model: String, p: Dictionary, op := {}) -> void:
	_los(id_, px, {"": p}, {"model": model}.merged(op))
	_nog_niet()

## De sterren die twinkelen. 's Nachts wijst "avond" de ster aan, in plaats van het eerste beeldje; op een ander beeldje is hij even weg. Overdag is er niets te zien.
func _twinkel() -> void:
	beeldje("ster#klein", "ster")
	beeldje("ster#weg", "niets")
	for s: Array in Lucht.twinkelaars():
		var i := dingen.size()
		var rij: Array = range(8 + i % 5).map(func(k: int) -> String: return "ster#weg" if k == 3 + i % 4 else "niets")
		dingen.append({"id": "ster_%d" % i, "plaat": "niets", "avond": "ster#klein", "x": voxel(s[0], s[1]).x, "z": voxel(s[0], s[1]).y, "y": 0, "d": 0, "ver": true,
			"beeld": rij, "ms": 370 + 53 * (i % 6), "lus": true})

# ------------------------------------------------------------------ de kleuren

## Alle losse platen samen mogen 256 kleuren hebben (kern/teken.gd). Bijna gelijke tinten worden daarom hier al een, en let dan op de lampen: in het spel brandt 's nachts alles wat precies
## de kleur van een lamp heeft (avond.gdshader, GLOEI), en een gele plank mag niet toevallig licht geven. Zo gaat het ook op het dak.
const LAMPEN: Array = [[255, 237, 179], [247, 228, 165], [209, 188, 150], [255, 235, 170], [255, 215, 135], [247, 204, 118], [209, 168, 107], [255, 210, 122], [255, 182, 101], [247, 169, 81],
	[209, 139, 74], [255, 174, 84], [255, 243, 207], [239, 224, 196]]
const HOOGSTENS := 226                 ## zoveel dekkende kleuren; de rest is voor gloed, rook en druppels

static func _is_lamp(k: Color, ruim := 6) -> bool:
	return LAMPEN.any(func(l: Array) -> bool: return maxi(absi(k.r8 - l[0]), maxi(absi(k.g8 - l[1]), absi(k.b8 - l[2]))) < ruim)

static func _geeft_licht(naam: String) -> bool: return naam.ends_with("#licht") or LICHT.any(func(l: String) -> bool: return naam.begins_with(l))

func _minder_kleuren() -> void:
	var tel := {}
	var vast := {Deur.Spullen.BORD: true}                      # deze blijven precies zoals ze zijn: het lege hout, en wat licht geeft
	for n: String in platen:
		var licht := _geeft_licht(n)
		var img: Image = platen[n].img
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a < 1.0: continue
				if licht and _is_lamp(c, 2): vast[c] = true
				tel[c] = tel.get(c, 0) + 1
	var rij: Array = tel.keys()
	rij.sort_custom(func(a: Color, c: Color) -> bool: return tel[a] > tel[c] if tel[a] != tel[c] else a.to_rgba32() < c.to_rgba32())
	if OS.get_environment("BAK_PRAAT") != "": print("kleuren van alle dingen: %d" % rij.size())
	var wordt := {}
	var grens := 8.0
	while true:
		var over: Array = vast.keys()
		wordt.clear()
		for c: Color in rij:
			if vast.has(c): continue
			var k := Color8(c.r8, c.g8 - 8, c.b8 - 16) if _is_lamp(c) else c
			var beste := INF
			for q: Color in over:
				if vast.has(q): continue
				var af := 2.0 * pow(k.r8 - q.r8, 2.0) + 3.0 * pow(k.g8 - q.g8, 2.0) + pow(k.b8 - q.b8, 2.0)
				if af < beste:
					beste = af
					wordt[c] = q
			if beste > grens:
				over.append(k)
				wordt[c] = k
		if over.size() <= HOOGSTENS: break
		grens *= 1.25
	if OS.get_environment("BAK_PRAAT") != "": print("kleuren samengevoegd tot %d, grens %.0f" % [wordt.values().size(), grens])
	for n: String in platen:
		var licht := _geeft_licht(n)
		var img: Image = platen[n].img
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a < 1.0: continue
				if wordt.has(c): img.set_pixel(x, y, wordt[c])
				elif not licht and _is_lamp(c, 2): img.set_pixel(x, y, Color8(c.r8, c.g8 - 8, c.b8 - 16))      # een ding dat toevallig precies zo geel is als een lamp
