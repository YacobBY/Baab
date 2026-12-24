# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De tuin achter de tuindeur (verhaal 2, hoofdstukje 7 en verder), overdag en recht van voren gezien. Rechts de deur, open; achterin langs de muur vier stokjes achter een hekje; in het
## midden het bloembed met zijn bord; en links de oude moerbeiboom, met daarachter een muur van klimop waar later een paadje in blijkt te zitten.
## Waar alles staat: maten.gd. De punten die het verhaal nodig heeft: spel/plekken/tuin/tuin.json (test_tuin.gd vergelijkt ze met het beeld).
const Maat := preload("maten.gd")
const Achter := preload("achter.gd")

const NUL := Vector2i(135, Maat.GROND)           ## de pixel van voxel (0, 0, 0)

## Een plek op de grond in voxels, van een pixel. Alles hieronder is in pixels opgeschreven: dat leest makkelijker, want de tuin is recht van voren.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _sta(px: float, py: float, kijkt: int) -> Array: return _v(px, py) + [kijkt]
static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

## Iedereen staat vooraan op een rij, onder het bed en de borden langs. Wie iets doet met de planten, de boom of de ton staat ernaast en niet ervoor.
const STAAN := {
	"speler": [94, 304, 0], "maatje": [152, 312, 0], "heuvel": [214, 226, 3], "tuinhuis": [66, 268, 2],
	"strook": [206, 302, 2], "bed": [53, 304, 1], "boom": [116, 302, 2], "regenton": [64, 306, 2],
	"tuinman_strook": [245, 212, 3], "tuinman_bed": [242, 302, 2], "tuinman_giet": [215, 299, 2], "tuinman_ton": [66, 294, 3], "tuinman_boom": [70, 302, 2], "tuinman_klimop": [134, 298, 2], "tuinman_kruiwagen": [242, 300, 3],
	"noera_bed": [141, 298, 3], "yara_bed": [166, 300, 3], "rana_bed": [201, 298, 3], "noera_boom": [160, 299, 2], "yara_boom": [190, 301, 2],
	"stip_strook": [101, 313, 1], "stip_bloembed": [101, 313, 1], "stip_moerbeiboom": [26, 314, 1], "stip_regenton": [58, 313, 2], "stip_klimop": [56, 306, 1], "stip_tuinhuis": [56, 306, 1],
	"stip_heuvel": [200, 304, 1], "stip_kruiwagen": [202, 306, 1],
}
## Tikt het kind op iemand, dan staat het hier met hem te praten: ernaast, en voor geen bord en geen bloem met een strik.
const BIJ := {"tuinman_strook": "strook", "tuinman_bed": [198, 312], "tuinman_giet": "bed", "tuinman_ton": "boom", "tuinman_boom": "boom", "tuinman_klimop": [180, 308], "tuinman_kruiwagen": [194, 308], "noera_bed": "bed", "yara_bed": "bed", "rana_bed": "bed", "noera_boom": "boom", "yara_boom": "boom"}
## En tikt het op een ding waar het verhaal op wacht, dan loopt het hierheen.
const ERBIJ := {"stok_1": "strook", "stok_2": "strook", "stok_3": "strook", "stok_4": "strook", "glas": "strook", "stok_los": [186, 304], "bloembed": "bed", "bloembedbord": "bed", "strik_rood": "bed", "strik_geel": "bed", "strik_blauw": "bed",
	"moerbeiboom": "boom", "boombord": "boom", "regenton": "regenton", "klimop": [96, 298], "kruiwagen": [204, 302]}

static func _waar(q: Variant) -> Array: return _v(STAAN[q][0], STAAN[q][1]) if q is String else _v(q[0], q[1])

func gegevens() -> Dictionary:
	var staan := {}
	for n: String in STAAN: staan[n] = _sta(STAAN[n][0], STAAN[n][1], STAAN[n][2])
	var bij := {}
	for n: String in BIJ: bij[n] = _waar(BIJ[n])
	return {
		"naam": "De tuin", "gebied": "heuvel", "geluid": "tuin",
		"vloer": [[40, 252], [84, 252], [90, 288], [184, 288], [190, 206], [262, 200], [262, 320], [10, 320], [10, 312], [40, 300]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "bij": bij,
		"eigen_zit": staan.keys().filter(func(n: String) -> bool: return not n in ["speler", "maatje", "tuinman_bed"]),
		# binnen: zo ver loop je door als je hier binnenkomt. Halverwege zou je voor de plant op het losse stokje blijven staan, of voor het paadje
		"uitgangen": [
			{"id": "heuvel", "naar": "heuvel", "vlak": [224, 130, 38, 66], "loop": _v(236, 212), "richting": "deur", "binnen": _waar("speler")},
			{"id": "tuinhuis", "naar": "tuinhuis", "vlak": [48, 206, 34, 46], "loop": _v(64, 258), "richting": "achter", "binnen": _waar("speler")}],
		"grapjes": [
			{"id": "toren", "ding": "toren", "vlak": [126, -160, 40, 284], "geluid": "tinkel", "doet": [{"schud": 1}, {"deeltjes": "ster", "aantal": 4}]},
			# de boom schudt. Het gele blad dat dan valt is een eigen ding, geel_blad: dat laat het verhaal vallen (`valt` in tuin.json), zolang hij dorst heeft
			{"id": "moerbeiboom", "ding": "moerbeiboom", "vlak": [0, 98, 58, 84], "geluid": "blaadjes", "doet": [{"schud": 1}, {"geluid": "blad"}, {"schud": 1}]},
			# geen eigen beeldjes: is het paadje open, dan zou het tijdens het geritsel even dicht zijn
			{"id": "klimop", "ding": "klimop", "vlak": [50, 206, 32, 44], "geluid": "blaadjes", "doet": [{"schud": 1}, {"geluid": "blad"}, {"schud": 1}]},
			# twee ogen boven het water, kwaak kwaak, een sprong, en plons
			{"id": "regenton", "ding": "regenton", "vlak": [2, 262, 34, 44], "geluid": "blub",
				"doet": [{"beeld": "regenton#kikker0", "ms": 450}, {"geluid": "kikker"}, {"wacht": 850}, {"geluid": "plop"}, {"beeld": "regenton#kikker1", "ms": 160}, {"beeld": "regenton#kikker2", "ms": 380}, {"beeld": "regenton#kikker1", "ms": 140}, {"geluid": "plonsje"}, {"deeltjes": "druppel", "aantal": 6}, {"beeld": "regenton#0", "ms": 100}]},
			{"id": "kruiwagen", "ding": "kruiwagen", "vlak": [225, 212, 43, 40], "geluid": "klop", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 3}]},
			{"id": "glas", "ding": "glas", "vlak": [205, 169, 32, 32], "geluid": "hap", "doet": [{"beeld": "glas#leeg", "ms": 1500}, {"geluid": "thee_schenk"}, {"wacht": 700}, {"beeld": "glas#vol", "ms": 100}]},
			{"id": "strik_rood", "ding": "strik_rood", "vlak": _om(Maat.KOPPEN["rood"]), "geluid": "giechel", "doet": _duik("rood")},
			{"id": "strik_geel", "ding": "strik_geel", "vlak": _om(Maat.KOPPEN["geel"]), "geluid": "giechel", "doet": _duik("geel")},
			{"id": "strik_blauw", "ding": "strik_blauw", "vlak": _om(Maat.KOPPEN["blauw"]), "geluid": "giechel", "doet": _duik("blauw")},
			{"id": "kleintje", "ding": "kleintje", "vlak": [95, 164, 32, 32], "geluid": "plop", "doet": [{"beeld": "kleintje#krul0", "ms": 220}, {"beeld": "kleintje#krul1", "ms": 1100}, {"beeld": "kleintje#krul0", "ms": 260}, {"beeld": "kleintje#0", "ms": 100}]},
			# hier luistert het verhaal naar: ze schudden alleen even
			{"id": "bloembed", "ding": "bloembed", "vlak": [88, 240, 93, 44], "geluid": "blad", "doet": [{"schud": 1}]},
			{"id": "bloembedbord", "ding": "bloembedbord", "vlak": [113, 200, 46, 32], "geluid": "klop", "doet": [{"schud": 1}]},
			{"id": "boombord", "ding": "boombord", "vlak": [2, 204, 44, 43], "geluid": "klop", "doet": [{"schud": 1}]},
			_stok("1"), _stok("2"), _stok("3"), _stok("4"), _stok("los")],
		"verstop": [_verstop("bij_ton", 58, 312), _verstop("bij_bed", 150, 300), _verstop("voor_links", 60, 340), _verstop("voor_rechts", 210, 340)],
	}

## Het tikvlak om een bloem met een strik.
static func _om(x: int) -> Array: return [x - 16, 236, 32, 32]
## Een stokje, met de plaats voor zijn plant erbij: die hangt links aan zijn stokje.
static func _stok(nr: String) -> Dictionary:
	var v := Maat.STOK_LOS if nr == "los" else Vector2i(Maat.STOK[nr], Maat.VOET)
	return {"id": "stok_" + nr, "ding": "stok_" + nr, "vlak": [v.x - 34, v.y - 45, 33, 58], "geluid": "blad", "doet": [{"schud": 1}]}

static func _duik(kleur: String) -> Array:
	return [{"beeld": "strik_%s#duikt0" % kleur, "ms": 120}, {"beeld": "strik_%s#duikt1" % kleur, "ms": 1100}, {"beeld": "strik_%s#duikt0" % kleur, "ms": 160}, {"beeld": "strik_%s#0" % kleur, "ms": 100}]

func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht([Color("#5B9FDB"), Color("#68AAE1"), Color("#75B4E6"), Color("#81BDEA"), Palet.LUCHT["dag"][0]], BOVEN)

func bouw() -> void:
	maat(270, 360, NUL)
	lucht("dag", Maat.MUUR + 6)
	for y in range(Maat.MUUR + 6, h): for x in b: punt(x, y, Palet.LUCHT["dag"][6])
	for w: Array in [[196, 66, 40, 4], [92, 52, 34, 9], [150, 88, 26, 2]]: wolk(w[0], w[1], w[2], w[3])
	na_grond(_achter)
	beeldje("niets", "niets")
	# --- ver weg, en achterin
	_los("toren", Maat.TOREN, {"": {}}, {"ver": true})
	_los("zwerm", Maat.TOREN - Vector2i(0, 58), _reeks(8), {"ver": true})
	_lus("zwerm", range(8), 220)
	_los("hekje", Maat.HEK, {"": {}})
	for n: String in Maat.STOK: _los("stok_" + n, Vector2i(Maat.STOK[n], Maat.VOET), {"": {}}, {"model": "stok", "diep": Maat.HEK.y - NUL.y + 1})
	_los("glas", Maat.GLAS, {"vol": {}, "damp0": {"damp": 1}, "damp1": {"damp": 2}, "damp2": {"damp": 3}, "leeg": {"leeg": true}}, {"diep": Maat.HEK.y - NUL.y + 2})
	_lus("glas", ["vol", "damp0", "damp1", "damp2", "vol", "vol"], 420)      # hij is nog heet
	_straks("kleintje", Maat.KLEINTJE, "kleintje", {"beeld": "0"}, {"diep": Maat.HEK.y - NUL.y + 2})
	for k: String in ["0", "1", "krul0", "krul1"]: beeldje("kleintje#" + k, "kleintje", {"beeld": k})
	# --- links: de klimop, de boom, de ton
	_los("klimop", Maat.KLIMOP, {"dicht": {"stand": "dicht"}, "ritselt": {"stand": "ritselt"}, "tilt": {"stand": "tilt"}, "paadje": {"stand": "paadje"}})
	_lus("klimop", range(30).map(func(i: int) -> String: return "ritselt" if i in [20, 22, 23] else "dicht"), 280)      # af en toe ritselt er iets: wat zit daar achter?
	_los("moerbeiboom", Maat.BOOM, {"dorst": {"stand": 0}, "1": {"stand": 1}, "2": {"stand": 2}, "3": {"stand": 3}, "vol": {"stand": 4}})
	_los("boombord", Maat.BOOMBORD, {"": {}, "licht": {"licht": true}})
	_los("regenton", Maat.REGENTON, {"0": {}, "1": {"water": 1}, "2": {"water": 2}, "kikker0": {"kikker": 1}, "kikker1": {"kikker": 2}, "kikker2": {"kikker": 3}})
	_lus("regenton", [0, 1, 2, 1], 620)                                       # het water beweegt een beetje
	# --- het midden: het bed, van achter naar voren: het bord, de bloemen, de koppen (die hangt het verhaal erin), de rand, en wat de zusjes erbij halen
	_los("bloembedbord", Maat.BEDBORD, {"": {}, "licht": {"licht": true}})
	_los("bloembed", Maat.BED, {"slap": {"stand": "slap"}, "fris": {"stand": "fris"}}, {"diep": Maat.BEDBORD.y - NUL.y + 2})
	for k: String in Maat.KOPPEN: _los("strik_" + k, Vector2i(Maat.KOPPEN[k], Maat.KOPVOET), {"0": {"kleur": k}, "duikt0": {"kleur": k, "duikt": 1}, "duikt1": {"kleur": k, "duikt": 2}}, {"model": "strik", "diep": Maat.KOPVOET - NUL.y})
	_los("bedrand", Maat.BED, {"": {}}, {"diep": Maat.KOPVOET - NUL.y + 6})
	_straks("bedspul", Maat.BED, "bedspul", {"wat": 1}, {"diep": Maat.KOPVOET - NUL.y + 8})
	for i in 3: beeldje("bedspul#" + ["kussen", "deken", "thee"][i], "bedspul", {"wat": i + 1})
	_los("stok_los", Maat.STOK_LOS, {"": {"los": true}}, {"model": "stok", "diep": Maat.STOK_LOS.y - NUL.y})
	_los("kruiwagen", Maat.KRUIWAGEN, {"vol": {"vol": true}, "leeg": {}})
	_vlinder()
	# --- wat er valt als het verhaal dat zegt: een geel blad uit de boom, een blaadje van een bloem
	for q: Array in [["geel_blad", Maat.GEEL_BLAD, "geel"], ["bloemblad", Maat.BLOEMBLAD, "roze"]]:
		_straks(q[0], q[1], "valblad", {"soort": q[2]}, {"diep": 110})
		for i in 3: beeldje("%s#%d" % [q[0], i], "valblad", {"soort": q[2], "beeld": i})
	_bezet()

## Een blauwe vlinder: hij zit een poos stil op een sprietje, en vliegt dan een rondje. Elke stand is dezelfde plaat op een andere plaats, dus dat kost bijna niets.
## Blauw, en niet geel of wit: een licht stipje in de lucht zou op een lichtje lijken.
func _vlinder() -> void:
	const N := 26
	beeldje("vlinder#open", "vlinder")
	beeldje("vlinder#dicht", "vlinder", {"dicht": true})
	var rij: Array = []
	for i in 34: rij.append("vlinder#open" if i % 5 in [1, 2] else "vlinder#dicht")
	for i in N:
		var t := i / float(N) * TAU
		var naam := "vlinder#vliegt%d" % i
		verschoven(naam, "vlinder#open" if i % 2 else "vlinder#dicht", Vector2i(roundi(-15.0 * sin(t) - 5.0 * sin(2.0 * t)), roundi(-11.0 * (1.0 - cos(t)) - 2.0 * sin(t * 5.0))))
		rij.append(naam)
	var w := voxel(Maat.VLINDER.x, Maat.VLINDER.y)
	dingen.append({"id": "vlinder", "plaat": "vlinder#open", "x": w.x, "z": w.y, "y": 0, "d": 8, "ver": false, "beeld": rij, "ms": 190, "lus": true})

## De muur, de grond, en de schaduw van alles wat erop staat: de zon staat hoog, dus hij valt kort, naar links en een beetje naar je toe.
const VAL := Vector2(-0.50, 0.30)                ## zo ver, per pixel hoogte
const WERPT := {"hekje": "", "klimop": "#dicht", "moerbeiboom": "#vol", "boombord": "", "regenton": "#0", "bloembedbord": "", "bedrand": "", "stok_los": "", "kruiwagen": "#leeg"}

func _achter() -> void:
	var werpt: Array = []
	for d in dingen: if WERPT.has(d.id): werpt.append([platen[d.id + WERPT[d.id]], pixel(d.x, d.z, d.y)])
	_plak(Achter.teken(_schaduw.bind(werpt)), 0, 0, GROND)

func _schaduw(x: int, y: int, werpt: Array) -> float:
	if y < Maat.GROND: return 0.0
	for w: Array in werpt:
		var hoog: float = (y + 0.5 - w[1].y) / VAL.y
		if hoog < 0.0: continue
		var pl: Art.Plaat = w[0]
		var q := Vector2i(floori(x + 0.5 - VAL.x * hoog - w[1].x - pl.dx), floori(-hoog - pl.dy))
		if q.x >= 0 and q.y >= 0 and q.x < pl.img.get_width() and q.y < pl.img.get_height() and pl.img.get_pixelv(q).a > 0.5: return 1.0
	return 0.0

## Waar iets staat kan niemand lopen: een rij kleine blokjes, want een breed ding ligt schuin op het raster van de vloer.
func _bezet() -> void:
	for q: Array in [[92, 180, 282], [92, 180, 272], [92, 180, 262], [92, 180, 252], [92, 180, 242], [92, 180, 232], [92, 180, 222], [92, 180, 212], [228, 268, 250], [8, 32, 298]]:
		for x in range(q[0], q[1] + 1, 11):
			var w := voxel(x, q[2])
			blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])

# ------------------------------------------------------------------ dingen neerzetten (zoals op het dak)

static func _reeks(n: int) -> Dictionary:
	var uit := {}
	for i in n: uit[str(i)] = {"beeld": i}
	return uit

## Een los ding op pixel `px`, met al zijn beeldjes: {naam: instellingen}; het eerste staat er. De platen heten "<id>#<naam>", of "<id>" zonder naam.
## `diep`: sorteer hem alsof zijn voet `diep` rijen onder de muur staat, in plaats van op zijn voetpunt.
func _los(id_: String, px: Vector2i, beelden: Dictionary, op := {}) -> void:
	var namen: Array = beelden.keys().map(func(n: String) -> String: return id_ if n == "" else id_ + "#" + n)
	for i in namen.size(): beeldje(namen[i], op.get("model", id_), beelden.values()[i])
	var w := voxel(px.x, px.y)
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op["diep"] - (px.y - NUL.y) if op.has("diep") else 0, "ver": op.get("ver", false), "beeld": [namen[0]], "ms": 200, "lus": false})
	if ERBIJ.has(id_): dingen[-1]["loop"] = _waar(ERBIJ[id_])

## Laat een ding uit zichzelf bewegen: de beeldjes `rij` om de beurt.
func _lus(id_: String, rij: Array, ms: int) -> void:
	for d in dingen:
		if d.id == id_: d.merge({"beeld": rij.map(func(k: Variant) -> String: return "%s#%s" % [id_, k]), "ms": ms, "lus": true}, true)

## Een ding dat er nog niet is: zijn plek staat klaar, en met zet_beeld verschijnt het.
func _straks(id_: String, px: Vector2i, model: String, p: Dictionary, op := {}) -> void:
	_los(id_, px, {"": p}, {"model": model}.merged(op))
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
