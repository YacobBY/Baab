# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De markt aan de haven, midden op de dag en recht van voren gezien (verhaal 3, hoofdstukje 3). Achterin het water met de toren; links de viskraam, rechts de dadelkraam, en ertussen de haan op
## zijn kratten. Zo begint het: alles is dicht. Gaat het open, dan zijn het de losse dingen die veranderen: luiken, zonneschermen, slingers, het doek, de dadels, de kist vis.
## Waar alles staat: maten.gd. De punten die het verhaal nodig heeft: spel/plekken/markt/markt.json (test_markt.gd vergelijkt ze met het beeld).
const Maat := preload("maten.gd")
const Achter := preload("achter.gd")

const NUL := Vector2i(135, Maat.GROND)           ## de pixel van voxel (0, 0, 0)
const MEEUW := Vector2i(70, 192)                 ## hier pikt de meeuw een vis uit de kist

## Een plek op de grond in voxels, van een pixel. Alles hieronder is in pixels opgeschreven: dat leest makkelijker, want de markt is recht van voren.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

## Wie waar staat: [x, y, kijkt], en soms hoe hoog. Iedereen die praat staat vooraan op een rij, en voor de dadelkraam blijft het leeg: daar rolt een pit, en rent Rana weg; achter de kramen loopt alleen Nabil langs, met zijn kist. Op nabil_links en nabil_rechts zie je
## hem niet: daar staat hij achter een kraam, en kan hij verdwijnen.
const STAAN := {
	"speler": [112, 312, 0], "maatje": [70, 312, 0], "grotetrap": [238, 306, 3],
	"viskraam": [104, 312, 2], "dadelkraam": [138, 312, 1], "kratten": [112, 312, 1], "mand": [138, 312, 0],
	"haan": [126, 282, 3, 47],
	"nabil_boot": [100, 184, 0], "nabil_links": [44, 188, 3], "nabil_midden": [135, 188, 3], "nabil_rechts": [226, 188, 3], "nabil_vis": [40, 298, 1], "nabil_dadel": [226, 300, 2],
	"rana_kraam": [225, 264, 0, 29], "rana_dadels": [248, 298, 3],
	"stip_viskraam": [144, 313, 2], "stip_dadelkraam": [96, 313, 1], "stip_kratten": [70, 312, 1], "stip_mand": [96, 313, 0], "stip_grotetrap": [218, 308, 0],
}
## Stip wijst alles van een kraam aan vanaf dezelfde plaats: naast jou, en voor geen bord.
const WIJST := {"viskraambord": "viskraam", "luik": "viskraam", "pan": "viskraam", "viskist": "viskraam", "dadelkraambord": "dadelkraam", "moenier": "dadelkraam", "kraamplankje": "dadelkraam", "doek": "dadelkraam", "masker": "dadelkraam", "dadels": "dadelkraam", "haanbord": "kratten"}
## Tikt het kind op iemand, dan staat het hier met hem te praten.
const BIJ := {"rana_kraam": "dadelkraam", "haan": "speler", "nabil_boot": "speler", "nabil_midden": "speler", "nabil_links": "speler", "nabil_rechts": "speler", "nabil_vis": "speler", "nabil_dadel": "dadelkraam", "rana_dadels": "dadelkraam"}
## En tikt het op een ding waar het verhaal op wacht, dan loopt het hierheen.
const ERBIJ := {"viskraam": "viskraam", "viskraambord": "viskraam", "luik": "viskraam", "pan": "viskraam", "viskist": "viskraam", "scherm_vis": "viskraam",
	"dadelkraam": "dadelkraam", "dadelkraambord": "dadelkraam", "moenier": "dadelkraam", "kraamplankje": "dadelkraam", "doek": "dadelkraam", "masker": "dadelkraam", "dadels": "dadelkraam", "scherm_dadel": "dadelkraam", "kratten": "kratten", "haanbord": "kratten", "mand": "mand"}

## Moenier, als het verhaal niets van hem wil: hij zit, en neemt zo nu en dan een hapje.
const RUST := ["0", "0", "0", "0", "0", "0", "0", "kauwt0", "kauwt1", "kauwt0", "kauwt1", "0", "0", "0", "0", "0", "0", "0", "kijkt", "kijkt", "kijkt"]

static func _waar(q: Variant) -> Array: return _v(STAAN[q][0], STAAN[q][1]) if q is String else _v(q[0], q[1])

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN: staan[n] = _waar(n) + STAAN[n].slice(2)
	for n: String in WIJST: staan["stip_" + n] = staan["stip_" + WIJST[n]]
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	return {
		"naam": "De markt", "gebied": "haven", "geluid": "markt",
		"vloer": [[8, 174], [262, 174], [262, 316], [8, 316]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "bij": bij,
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return not n in ["speler", "nabil_vis"]),
		"uitgangen": [{"id": "grotetrap", "naar": "grotetrap", "vlak": [232, 264, 38, 54], "loop": _v(248, 304), "richting": "rechts", "binnen": _waar("speler")}],
		"grapjes": [
			{"id": "toren", "ding": "toren", "vlak": [8, 4, 38, 88], "geluid": "plop",
				"doet": [{"beeld": "toren#duikt", "ms": 130}, {"beeld": "toren#0", "ms": 1300}, {"beeld": "toren#duikt", "ms": 260}, {"beeld": "toren#schildpad", "ms": 100}]},
			{"id": "viskraambord", "ding": "viskraambord", "vlak": [16, 100, 58, 36], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "dadelkraambord", "ding": "dadelkraambord", "vlak": [196, 100, 58, 36], "geluid": "klop", "doet": [{"schud": 1}]},
			# het luik van de viskraam gaat op een kier: twee ogen, ze knipperen, en weer dicht
			{"id": "luik", "ding": "luik", "vlak": [13, 142, 64, 60], "geluid": "krak",
				"doet": [{"beeld": "luik#kier", "ms": 700}, {"beeld": "luik#knipper", "ms": 130}, {"beeld": "luik#kier", "ms": 600}, {"geluid": "marktluik_dicht"}, {"beeld": "luik#dicht", "ms": 100}]},
			{"id": "pan", "ding": "pan", "vlak": [8, 208, 66, 46], "geluid": "pan_sist", "doet": [{"beeld": "pan#sis0", "ms": 150}, {"beeld": "pan#sis1", "ms": 150}, {"beeld": "pan#sis0", "ms": 150}, {"beeld": "pan#sis1", "ms": 150}, {"beeld": "pan#0", "ms": 100}]},
			# Moenier: tot hij er zit staat dit uit. Zijn naam zegt het verhaal (r.naamdier)
			{"id": "moenier", "ding": "moenier", "vlak": [156, 92, 36, 45], "geluid": "muis_mmm", "doet": [{"beeld": "moenier#kijkt", "ms": 900}, {"geluid": "muis_kauwt"}, {"beeld": "moenier#kauwt0", "ms": 150}, {"beeld": "moenier#kauwt1", "ms": 150}, {"beeld": "moenier#kauwt0", "ms": 150}, {"beeld": "moenier#kauwt1", "ms": 150}, {"beeld": "moenier#0", "ms": 100}]},
			{"id": "doek", "ding": "doek", "vlak": [182, 184, 84, 74], "geluid": "grom", "doet": [{"beeld": "doek#beweegt0", "ms": 160}, {"beeld": "doek#beweegt1", "ms": 160}, {"beeld": "doek#beweegt0", "ms": 160}, {"beeld": "doek#beweegt1", "ms": 160}, {"beeld": "doek#ligt", "ms": 100}]},
			# het zonnescherm van de dadelkraam rolt op en weer uit. Tot het dag is staat dit uit: r.geen_grapje("scherm_dadel")
			{"id": "scherm_dadel", "ding": "scherm_dadel", "vlak": [193, 142, 64, 36], "geluid": "doek", "doet": [{"beeld": "scherm_dadel#half", "ms": 150}, {"beeld": "scherm_dadel#op", "ms": 700}, {"geluid": "zonnescherm"}, {"beeld": "scherm_dadel#half", "ms": 150}, {"beeld": "scherm_dadel#uit", "ms": 100}]},
			{"id": "dana", "ding": "dana", "vlak": [90, 72, 50, 34], "geluid": "dolfijn_kek", "doet": range(6).map(func(i: int) -> Dictionary: return {"beeld": "dana#%d" % i, "ms": 120}) + [{"geluid": "plonsje"}, {"beeld": "dana#weg", "ms": 400}]},
			{"id": "haanbord", "ding": "haanbord", "vlak": [107, 192, 56, 36], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "kratten", "ding": "kratten", "vlak": [104, 234, 56, 46], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 3}]},
			{"id": "mand", "ding": "mand", "vlak": [164, 270, 40, 44], "geluid": "klop", "doet": [{"beeld": "mand#wiebel0", "ms": 120}, {"beeld": "mand#wiebel1", "ms": 120}, {"beeld": "mand#wiebel0", "ms": 120}, {"beeld": "mand", "ms": 100}]},
			{"id": "viskist", "ding": "viskist", "vlak": [13, 162, 64, 38], "geluid": "plonsje", "doet": [{"beeld": "viskist#1", "ms": 110}, {"beeld": "viskist#2", "ms": 110}, {"beeld": "viskist#1", "ms": 110}, {"deeltjes": "druppel", "aantal": 5}, {"beeld": "viskist#0", "ms": 100}]},
			{"id": "huisluiken", "ding": "huisluiken", "vlak": [228, 38, 40, 40], "geluid": "klop", "doet": [{"schud": 1}]}],
		"verstop": [_verstop("bij_de_mand", 222, 304), _verstop("bij_de_pan", 60, 296), _verstop("voor_links", 60, 336), _verstop("voor_rechts", 210, 336)],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Achter.lucht(x, y - BOVEN))
	wolk(70, BOVEN - 40, 46, 5)
	wolk(214, BOVEN - 74, 34, 12)

func bouw() -> void:
	maat(270, 360, NUL)
	for y in range(0, Maat.EINDER + 1): for x in b: punt(x, y, Achter.lucht(x, y))
	wolk(88, 34, 44, 4)
	wolk(150, 60, 30, 9)
	_plak(Achter.teken(_schaduw), 0, 0)
	vooraan("groente", 22, 374)
	vooraan("pot", 258, 385)
	beeldje("niets", "niets")
	# --- ver weg
	_los("glinster", Vector2i(0, Maat.EINDER), _reeks(4), {"ver": true})
	_lus("glinster", range(4), 560)
	_los("windmolens", Vector2i(200, Maat.EINDER - 4), _reeks(6), {"ver": true})
	_lus("windmolens", range(6), 260)
	_los("toren", Maat.TOREN, {"schildpad": {}, "0": {"raam": "leeg"}, "duikt": {"raam": "duikt"}, "knipper": {"raam": "knipper"}}, {"ver": true})
	_lus("toren", ["schildpad", "schildpad", "schildpad", "schildpad", "schildpad", "knipper"], 420)
	_los("zwerm", Maat.TOREN - Vector2i(0, 58), _reeks(8), {"ver": true})
	_lus("zwerm", range(8), 220)
	# Dana de dolfijn, ver weg tussen de kramen: ze springt als het verhaal dat zegt, en als het kind op het water tikt
	_los("dana", Maat.DANA, {"weg": {}}, {"model": "niets", "ver": true})
	for i in 6: beeldje("dana#%d" % i, "dana", {"beeld": i, "maat": 0.67})
	_los("huisluiken", Vector2i(Maat.HUIS.position.x + 22, Maat.KADE), {"dicht": {"stand": 0}, "een": {"stand": 1}, "open": {"stand": 2}}, {"ver": true})
	# --- de twee kramen, van achter naar voren
	for q: Array in [["vis", "viskraam", Maat.VIS], ["dadel", "dadelkraam", Maat.DADEL]]:
		_los(q[1], q[2], {"": {"wie": q[0]}}, {"model": "kraam"})
		_los("luik" if q[0] == "vis" else "luik_dadel", q[2], {"dicht": {"wie": q[0]}, "kier": {"wie": q[0], "stand": "kier"}, "knipper": {"wie": q[0], "stand": "knipper"}, "open": {"wie": q[0], "stand": "open"}}, {"model": "luik", "diep": 1})
		_los("scherm_" + q[0], q[2], {"op": {"wie": q[0]}, "half": {"wie": q[0], "stand": 1}, "uit": {"wie": q[0], "stand": 2}}, {"model": "scherm", "diep": 5})
		_los(q[1] + "bord", q[2], {"": {"wie": q[0]}, "licht": {"wie": q[0], "licht": true}}, {"model": "bord", "diep": 7})
	# op dat van de dadelkraam kwam de eerste nacht al een lichtje terug: het geeft zwak licht. "dadelkraambord" zonder iets erachter is het gewone hout
	for i in 3: beeldje("dadelkraambord#zwak%d" % i, "bord", {"wie": "dadel", "zwak": i})
	_lus("dadelkraambord", ["zwak0", "zwak1", "zwak2", "zwak1"], 620)
	_los("slingers", NUL, {"rol": {}, "waai0": {"stand": 0}, "waai1": {"stand": 1}, "waai2": {"stand": 2}, "waai3": {"stand": 3}}, {"diep": 6, "ms": 260})
	_straks("viskist", Maat.VIS, "viskist", {"0": {}, "1": {"beeld": 1}, "2": {"beeld": 2}}, {"diep": 3})
	_los("dadels", Maat.DADEL, {"": {}}, {"diep": 3})
	_straks("masker", Maat.DADEL, "masker", {"op0": {"op": 58}, "op1": {"op": 26}, "0": {}, "bek1": {"bek": 1}, "bek2": {"bek": 2}, "bek3": {"bek": 3}}, {"diep": 8})
	_los("doek", Maat.DADEL, {"ligt": {}, "beweegt0": {"stand": "beweegt0"}, "beweegt1": {"stand": "beweegt1"}, "glijdt0": {"stand": "glijdt0"}, "glijdt1": {"stand": "glijdt1"}, "glijdt2": {"stand": "glijdt2"}}, {"diep": 9, "ms": 160})
	# Moenier, op zijn plankje aan de paal: hij is er pas als het verhaal hem laat zien. Het plankje hangt er altijd
	_los("kraamplankje", Maat.MOENIER, {"": {}}, {"diep": Maat.DADEL.y - Maat.MOENIER.y + 6})
	_straks("moenier", Maat.MOENIER, "moenier", {"0": {}, "kauwt0": {"stand": "kauwt0"}, "kauwt1": {"stand": "kauwt1"}, "kijkt": {"stand": "kijkt"}}, {"diep": Maat.DADEL.y - Maat.MOENIER.y + 8, "ms": 260})
	for i in RUST.size(): verschoven("moenier#rust%d" % i, "moenier#" + RUST[i], Vector2i.ZERO)
	# --- ervoor
	_los("vuurtje", Maat.VUUR, _reeks(3))
	_lus("vuurtje", [0, 1, 2, 1], 170)
	_los("pan", Maat.VUUR, {"0": {}, "sis0": {"beeld": 1}, "sis1": {"beeld": 2}}, {"diep": 1, "ms": 150})
	_los("kratten", Maat.KRATTEN, {"": {}})
	_los("haanbord", Maat.HAANBORD, {"": {}, "licht": {"licht": true}}, {"diep": Maat.KRATTEN.y - Maat.HAANBORD.y + 1})
	_straks("mand", Maat.MAND, "mand", {"": {}, "wiebel0": {"stand": "wiebel0"}, "wiebel1": {"stand": "wiebel1"}, "kier": {"stand": "kier"}, "krab": {"stand": "krab"}, "krab1": {"stand": "krab1"}})
	_straks("zakdadels", Maat.ZAK, "zakdadels", {"": {}})
	_straks("pit", Maat.DADEL + Vector2i(-18, 0), "pit", {"0": {}, "1": {"beeld": 1}, "2": {"beeld": 2}}, {"diep": 40})
	_straks("meeuw", MEEUW, "meeuw", {"duikt0": {"vlieg": "A"}, "duikt1": {"vlieg": "B"}, "vis0": {"vlieg": "A", "vis": true}, "vis1": {"vlieg": "B", "vis": true}}, {"diep": 200})
	for d in dingen: if ERBIJ.has(d.id): d["loop"] = _waar(ERBIJ[d.id])
	_bezet()

## Waar niemand kan lopen: de kramen, het vuurtje, de kratten, en waar straks de mand staat. De markt is recht van voren, dus een rij kleine blokjes langs de voet.
func _bezet() -> void:
	for q: Array in [[8, 82, 244], [8, 82, 258], [188, 262, 244], [188, 262, 258], [17, 37, 272], [108, 162, 266], [108, 162, 278], [170, 198, 304]]:
		for x in range(q[0], q[1] + 1, 9):
			var w := voxel(x, q[2])
			blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])

## Zachte schaduwen op de grond. De zon staat hoog en rechts: ze zijn kort, en vallen naar links.
func _schaduw(x: int, y: int) -> float:
	for m: Vector2i in [Maat.VIS, Maat.DADEL]:
		if y >= m.y - 34 and y < m.y + 4 and x >= m.x - Maat.HALF - 9 + (m.y - y) / 8 and x < m.x + Maat.HALF: return 0.95 if y < m.y + 2 else 0.6
	if ((Vector2(x + 0.5, y + 0.5) - Vector2(Maat.VUUR) + Vector2(4, 1)) / Vector2(18, 4)).length() < 1.0: return 0.8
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
