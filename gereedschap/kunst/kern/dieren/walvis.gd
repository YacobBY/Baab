# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/_letterdier.gd"
## De walvis (verhaal 6), zonder stem: heel groot en heel voorzichtig. Je ziet altijd maar een stuk van hem: wat onder water zit is al weg, met een randje schuim. Van opzij, zijn neus altijd naar rechts.
## Zijn oog met de plooi eromheen, en de lijn van zijn grote mond eronder, zijn samen de letter Ajn. (0, 0) = de waterlijn, midden onder hem.
##   dicht · bult (A en B, dobbert)   alleen zijn bult: met zijn oog dicht, en open;  bult_knipper
##   rust (= kop)      zijn kop uit het water: dat is Ajn;  knipoog  het kneepje in zijn keel: oog dicht;  kijk  hij kijkt naar de boot, links van hem;  blij (A en B);  wijd  zijn oog heel groot
##   letter            zonder oog en zonder plooi: voor als de letter met ogen op hem ligt (anders kijken er drie);  letter_druppel  zo ook, met de druppel
##   gorgel (A en B)   zijn kop achterover, en belletjes in zijn mond;  spuit (A en B)  de druppel vliegt omhoog;  druppel (A en B)  Ajn met de druppel waar het lichtje van Ghajn hoort;  drup  alleen de druppel
##   touw · trekt (A en B)   met het touw in zijn mond; waar het naar de boot gaat staat in de .json bij `anker` als `touw`
## Waar Ajn ligt staat bij `rollen` als `letter`, en Ghajn (met zijn lichtje) als `letter_ghajn`: [links, boven, breed, hoog] vanaf (0, 0).
const OM := [4.9, 108.8, 163.2, -107.6]
const OM_G := [4.9, 153.3, 163.2, -107.6]
const PLOOI := [[88, 95], [66, 97], [45, 92], [31, 76], [28, 58], [38, 47], [52, 43], [74, 48], [95, 56]]
const MOND_ := [[64, 38], [50, 27], [38, 14], [26, 0], [20, -17], [18, -36], [21, -55], [29, -70], [42, -81], [59, -89], [78, -93], [96, -94], [114, -93], [132, -90], [150, -85], [172, -75], [196, -58]]
const BLAUW := Color("#476FA6")
const BLAUW_D := Color("#2E4A79")
const LIP := Color("#7FA6CB")
const BUIK := Color("#C6DCE8")
const LIJN := Color("#263B63")
const SCHUIM := Color("#F4FBFF")
const WATER := Color("#A9DBEA")
const KEEL := Color("#8A4256")
const TOUW := Color("#E3C084")
const TOUW_D := Color("#A97C46")
const LUCHT := 34                 ## kunstpixels dat hij lager ligt als alleen zijn bult eruit steekt

var kant_ := 0.0                  ## hoe ver zijn kop achterover ligt, in radialen
var spil := Vector2(20, -110)     ## en daaromheen

func _init() -> void:
	groot = 1.0
	schaal = 0.36
	nul = Vector2(70, -125)

func gegevens() -> Dictionary:
	var g := {"kleuren": {"b": BLAUW, "d": BLAUW_D, "e": LIP, "l": BUIK}, "loop": [1.0, 0.4, 1.0], "staat": "twee", "plek": "kade", "rol": {"letter": vak(OM), "letter_ghajn": vak(OM_G)}}
	g["eigen"] = {"rust": {}, "knipper": {"oog": 3}, "knipoog": {"oog": 3, "knijp": 1}, "kijk": {"oog": 6}, "blijA": {"oog": 1}, "blijB": {"oog": 1, "kantel": 0.05}, "wijd": {"oog": 4},
		"dicht": {"oog": 3, "zak": 1}, "bultA": {"oog": 6, "zak": 1}, "bultB": {"oog": 6, "zak": 1, "golf": 1}, "bult_knipper": {"oog": 3, "zak": 1},
		"letter": {"oog": 9}, "letter_druppel": {"oog": 9, "druppel": 1},
		"gorgelA": {"oog": 3, "kantel": 0.34, "open": 26, "bel": 1}, "gorgelB": {"oog": 3, "kantel": 0.30, "open": 32, "bel": 2, "golf": 1},
		"spuitA": {"oog": 4, "straal": 1}, "spuitB": {"oog": 4, "straal": 2, "golf": 1}, "druppelA": {"druppel": 1}, "druppelB": {"druppel": 1, "golf": 1}, "druppel_knipper": {"druppel": 1, "oog": 3}, "drup": {"druppel": 1, "alleen": 1},
		"touw": {"touw": 1}, "touw_knipper": {"touw": 1, "oog": 3}, "trektA": {"touw": 1, "kantel": -0.03, "vaart": 1}, "trektB": {"touw": 1, "kantel": 0.02, "vaart": 1, "golf": 1}}
	g["ook"] = {"kop": "rust", "blij": "blijA", "bult": "bultA", "gorgel": "gorgelA", "spuit": "spuitA", "druppel": "druppelA", "trekt": "trektA"}
	return g

# ------------------------------------------------------------------ vormen die met zijn kop mee kantelen

func _k(x: float, y: float) -> Vector2: return spil + (Vector2(x, y) - spil).rotated(kant_)
func _q(x: float, y: float, d := 0.0) -> Vector3:
	var q := _k(x, y)
	return super(q.x, q.y, d)

## Een platte ronde vorm: halve breedte, halve hoogte en halve dikte.
func _plat(x: float, y: float, rx: float, ry: float, dik: float, d: float, k: Color, g: String, vloei := 0.0, scheef := 0.0) -> void:
	var h := scheef + kant_
	_blad(_q(x, y, d), RECHTS * cos(h) + OP * sin(h), OP * cos(h) - RECHTS * sin(h), Vector3(_r(rx), _r(ry), _r(dik)), k, g, vloei)
	_vorm[-1]["straal"] += vloei * 0.8        # overal waar hij overloopt wordt gerekend: anders komt er een rechte hap uit

func _streep(pt: Array, dik: float, k: Color, g: String) -> void:
	for i in pt.size() - 1:
		var a := Vector2(pt[i][0], pt[i][1])
		var b := Vector2(pt[i + 1][0], pt[i + 1][1])
		_tint((a.x + b.x) * 0.5, (a.y + b.y) * 0.5, a.distance_to(b) * 0.66 + dik * 0.3, dik, k, g, (b - a).angle() + kant_)

func model() -> void:
	_T = Transform3D.IDENTITY
	kant_ = 0.0
	_punten({"drup": [55, 138, 40], "straal": [55, 118, 40]})
	kant_ = float(p.get("kantel", 0.0))
	_punten({"oog": [66, 69, 60], "oog_ver": [66, 69, 60], "bek": [110, -90, 60], "rug": [0, 60], "wang": [62, 22, 60], "bel": [206, -26, 60]})
	_ruim.assign([_q(55, 190), _q(-90, -100), _q(230, -100)])
	if p.get("alleen", 0):
		Zet.zonder_kop(self)
		_ruim.assign([_q(30, 160), _q(80, 110)])
		return
	# zijn lijf: een grote gladde bult, links loopt zijn rug het water in, rechts zijn neus
	_plat(58, -40, 118, 158, 44, 0, BLAUW, "kop")
	_plat(128, -42, 78, 92, 40, 0, BLAUW, "kop", 22.0)
	_plat(-2, -90, 86, 112, 36, -4, BLAUW, "kop", 22.0)
	_plat(20, -170, 90, 60, 36, -4, BLAUW, "kop", 20.0)
	# een lichte glans op zijn kop, en een paar vlekjes
	_streep([[-20, 62], [0, 88], [26, 104]], 5.0, BLAUW.lightened(0.24), "kop")
	for q: Array in [[118, 66, 5], [134, 52, 4], [128, 80, 3], [150, 30, 4], [-22, 10, 5], [-34, -14, 4], [-14, -8, 3]]: _tint(q[0], q[1], q[2], q[2], BLAUW.lightened(0.16), "kop")
	# zijn onderlip en zijn keel: licht, met plooien; ze gaan om zijn mond heen
	var open_ := float(p.get("open", 0.0))
	var lip: Array = []
	for i in MOND_.size():
		var u := i / float(MOND_.size() - 1)
		var a := Vector2(MOND_[maxi(i - 1, 0)][0], MOND_[maxi(i - 1, 0)][1])
		var b := Vector2(MOND_[mini(i + 1, MOND_.size() - 1)][0], MOND_[mini(i + 1, MOND_.size() - 1)][1])
		var n := (b - a).normalized().rotated(-PI / 2.0)
		var dik := lerpf(3.0, 17.0, minf(u * 2.6, 1.0)) * (1.0 if u < 0.9 else 0.8)
		var m := Vector2(MOND_[i][0], MOND_[i][1]) + n * dik * 0.92 - Vector2(0, open_ * smoothstep(0.35, 1.0, u))
		if i % 2 == 0 or i == MOND_.size() - 1: lip.append([m.x, m.y, dik, 15.0])
	if open_ > 0.0:
		_buis([[60, -96, 10, 13], [100, -100 - open_ * 0.35, 12 + open_ * 0.2, 13], [150, -92 - open_ * 0.5, 14 + open_ * 0.4, 13], [186, -70 - open_ * 0.6, 12 + open_ * 0.4, 13]], KEEL, "bekje", 2.0)
		_buis([[120, -98 - open_ * 0.8, 9, 15], [160, -90 - open_ * 0.9, 9, 15], [190, -72 - open_ * 0.9, 8, 15]], WATER, "slok", 2.0)
	_plat(92, -156 - open_ * 0.6, 96, 46, 38, 6, BUIK, "keel", 0.0, 0.08)
	_buis(lip, LIP, "lip", 4.0)
	for i in 5: _streep([[70 + i * 26, -112 + i * 3], [66 + i * 27, -126 + i * 2], [64 + i * 28, -142]], 2.0, LIP, "keel")
	# de lijn van zijn mond en de plooi om zijn oog: samen Ajn
	if int(p["oog"]) != 9:
		_streep(MOND_, 3.0, LIJN, "kop")
		_tint(66, 69, 27, 24, BLAUW.lightened(0.20), "kop", 0.1)
		_streep(PLOOI, 3.0 if not p.get("knijp", 0) else 4.2, BLAUW_D, "kop")
	else: _streep(MOND_, 2.0, BLAUW_D, "kop")
	# zijn borstvin, half in het water
	_buis([[-10, -88, 9, 17], [-34, -104, 14, 17], [-52, -126, 12, 17]], BLAUW_D, "vin", 2.0)
	if p.get("touw", 0):
		_buis([[106, -92, 8.5, 20], [100, -93, 5.5, 20], [84, -96, 6, 21], [48, -96, 6, 22], [14, -84, 6, 21], [-20, -82, 6, 20], [-52, -86, 6, 20]], TOUW, "touw", 0.4)
		for i in 11: _tint(114 - i * 16, -90 + (3 if i > 6 else -4 if i in [2, 3, 4] else 0), 2.0, 9, TOUW_D, "touw", 0.6)

# ------------------------------------------------------------------ het oog, het water en de druppel, in pixels

const OGEN_ := {
	0: ["...XXXXXX...", ".XXwwwwwwXX.", ".XwwXXXXwwX.", "XwwXXXXXXwwX", "XwXXooXXXXwX", "XwXXooXXXXwX", "XwXXXXXXXXwX", "XwwXXXXoXwwX", ".XwwXXXXwwX.", ".XXwwwwwwXX.", "...XXXXXX..."],
	6: ["...XXXXXX...", ".XXwwwwwwXX.", ".XwXXXXwwwX.", "XwXXXXXXwwwX", "XXXooXXXXwwX", "XXXooXXXXwwX", "XXXXXXXXXwwX", "XwXXXXoXwwwX", ".XwXXXXwwwX.", ".XXwwwwwwXX.", "...XXXXXX..."],
	4: ["....XXXXXX....", "..XXwwwwwwXX..", ".XwwwwwwwwwwX.", ".XwwwXXXXwwwX.", "XwwwXXXXXXwwwX", "XwwXXooXXXXwwX", "XwwXXooXXXXwwX", "XwwXXXXXXXXwwX", "XwwwXXXXoXwwwX", ".XwwwXXXXwwwX.", ".XwwwwwwwwwwX.", "..XXwwwwwwXX..", "....XXXXXX...."],
	3: ["............", "XX........XX", ".XX......XX.", "..XXXXXXXX..", "...X.XX.X..."],
	1: ["...XXXXXX...", "..XXXXXXXX..", ".XX......XX.", "XX........XX"],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#22304F"), "w": Color("#FDFEFF"), "o": Color.WHITE, "r": Color("#8E8FBE"), "a": Color("#5FB4D6"), "A": Color("#D9F4FB"), "B": Color("#FFFFFF"), "g": Color("#FFE58A")}
	if not p.get("alleen", 0) and int(p["oog"]) != 9:
		_erop(img, z, "oog", OGEN_.get(int(p["oog"]), OGEN_[0]), K, o, spiegel, Vector2i.ZERO, true)
		_erop(img, z, "wang", [".rrrr.", "rrrrrr", ".rrrr."], K, o, spiegel, Vector2i(7, -2), true)
	if p.get("druppel", 0): _erop(img, z, "drup", ["....a....", "...aAa...", "...aAa...", "..aAAAa..", ".aABBAAa.", ".aABgAAa.", ".aAAAAAa.", "..aAAAa..", "...aaa..."], K, o, spiegel, Vector2i.ZERO, true)
	match int(p.get("straal", 0)):
		1: _erop(img, z, "straal", [".a.......a.", "aAa.....aAa", ".a..aAa..a.", "...aABAa...", "....aBa....", "....aBa....", "....aBa....", "...aABAa..."], K, o, spiegel, Vector2i(0, -5), true)
		2: _erop(img, z, "straal", ["..a..a..a..", ".aAaaAaaAa.", "..a.aBa.a..", "a..aABAa..a", "...aABAa...", "....aBa....", "....aBa....", "....aBa....", "....aBa....", "...aABAa..."], K, o, spiegel, Vector2i(0, -6), true)
	match int(p.get("bel", 0)):
		1: _erop(img, z, "bel", ["......aa...", ".....aBAa..", "aa...aAAa..", "aBa...aa...", "aa..aa.....", "...aBAa.aa.", "...aAAa.aBa", "....aa..aa."], K, o, spiegel, Vector2i.ZERO, true)
		2: _erop(img, z, "bel", ["..aa.......", ".aBAa...aa.", ".aAAa..aBAa", "..aa...aAAa", "....aa..aa.", "aa.aBa.....", "aBa.aa..aa.", "aa......aa."], K, o, spiegel, Vector2i(1, -2), true)

## Wat onder water zit gaat weg, en er komt schuim langs hem.
func plaat(naam: String, _rot: int) -> Art.Plaat:
	var pl := super(naam, 0)
	var q := houding(naam)
	if q.get("alleen", 0): return pl
	var dy: int = pl.dy + (LUCHT if q.get("zak", 0) else 0)
	var hoog := -dy                                       # zoveel rijen boven water
	var b := pl.img.get_width()
	var uit := Image.create_empty(b + 12, hoog + 5, false, Image.FORMAT_RGBA8)
	uit.blit_rect(pl.img, Rect2i(0, 0, b, hoog), Vector2i(6, 0))
	var van := b + 12
	var tot := 0
	for x in b + 12: if uit.get_pixel(x, hoog - 1).a > 0.5: van = mini(van, x); tot = maxi(tot, x)
	var golf := int(q.get("golf", 0))
	var vaart := int(q.get("vaart", 0))
	for x in range(van - 5, tot + 6):
		var rand := x < van or x > tot
		var h := sin((x + golf * 5) * 0.55) + sin((x - golf * 7) * 0.23)
		var top := hoog - (2 if h > 0.7 else 1 if h > -0.6 else 0) + (1 if rand else 0) - (roundi(4.0 * smoothstep(tot - 16.0, float(tot), float(x))) if vaart and not rand else 0)
		var onder := hoog + (2 if h > 0.2 else 1) - (1 if rand else 0)
		for y in range(maxi(top, 0), mini(onder + 1, hoog + 5)):
			if x >= 0 and x < b + 12: uit.set_pixel(x, y, SCHUIM if y < onder else WATER)
	var r := uit.get_used_rect()
	return Art.Plaat.new(uit.get_region(r), pl.dx - 6 + r.position.x, dy + r.position.y)

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	kant_ = float(houding(naam).get("kantel", 0.0))
	var q := _k(-52, -86)
	var w := plek(q.x, q.y)
	uit["touw"] = [0, 1, 2, 3].map(func(_i: int) -> Array: return [roundi(w.x), roundi(w.y)])
	return uit
