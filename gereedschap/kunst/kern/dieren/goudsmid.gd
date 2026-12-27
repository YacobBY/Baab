# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/mol.gd"
## De goudsmid van verhaal 5: een oude, beleefde mol die haast heeft en verdwaald is. Een rond gouden brilletje, witte wenkbrauwen, en een leren schort met stiksels en een zak.
## Zijn lijf en zijn graafpoten komen van de mol van Leesspel (mol.gd); de helm is weg. Hier is zijn bril schoon, en zijn zijn ogen groot: hij kijkt voor het eerst.
## Vol zand: goudsmid@zand.gd. Half uit een hoopje: goudsmid@hoopje.gd. Op zijn krukje: goudsmid@kruk.gd.
##   voelt (A en B)     hij tast voor zich uit;  buigt  een kleine buiging;  geeft  hij houdt je het potje gouden verf voor
##   knijpt             hij knijpt met zijn oogjes;  wat (A en B)  "maadhaa?!": grote ogen, poten omhoog
##   gooit (A en B)     hij gooit de gouden bal met een boog weg (bij gooitB is hij uit zijn poot)
##   plank              hij staat half omgedraaid: aan zijn rug hangt een stukje plank. Waar het midden daarvan is staat in de .json bij `anker` als `plank`
const LEER := Color("#CC8A48")
const LEER_D := Color("#96592A")
const STIK := Color("#F0C98C")
const MONTUUR := Color("#E0A32E")
const MONTUUR_D := Color("#A8711E")
const ZAND := Color("#E6C88F")
const ZAND_D := Color("#CBA466")
const WIT := Color("#FFFDF6")
const GOUD := Color("#F6C23E")
const HOUT := Color("#C99763")
const HAAR := Color("#F1ECEA")
const PRAAT := ["praatA", "praatB"]

var zand := false                  ## zijn bril zit vol zand

func _init() -> void: groot = 0.95

func gegevens() -> Dictionary:
	var g := super()
	g["kleuren"] = {"b": Color("#7C6A6A"), "d": Color("#5D4C50"), "e": Color("#F29AA6"), "l": Color("#BBA59C"), "t": Color("#F2A9AE"), "n": Color("#FFE9E2")}
	g["loop"] = [0.85, 0.32, 1.4]
	g["plek"] = "kade"
	g["eigen"] = {
		"voeltA": _h({"doet": "voelt", "k": 0}), "voeltB": _h({"doet": "voelt", "k": 1, "hx": 1}), "voelt_praatA": _h({"doet": "voelt", "k": 0, "mond": 3, "hy": 1}), "voelt_praatB": _h({"doet": "voelt", "k": 1}),
		"buigt": _h({"doet": "knikt", "k": 1, "hy": -3, "buig": 1}), "knijpt": _h({"knijp": 1, "hx": 1}), "knijpt_praatA": _h({"knijp": 1, "hx": 1, "hy": 1, "mond": 3}), "knijpt_praatB": _h({"knijp": 1, "hx": 1}),
		"geeft": _h({"doet": "geeft", "k": 0, "pot": 1, "mond": 1}), "geeft_praatA": _h({"doet": "geeft", "k": 0, "pot": 1, "mond": 3, "hy": 1}), "geeft_praatB": _h({"doet": "geeft", "k": 0, "pot": 1}),
		"watA": _h({"oog": 4, "mond": 3, "hy": 2}), "watB": _h({"oog": 4, "mond": 3, "hy": 0}),
		"gooitA": _h({"poot": 2, "bal": 1, "mond": 1}), "gooitB": _h({"poot": 1, "mond": 1, "hy": 1}),
		"plank": _h({"plank": 1}), "plank_praatA": _h({"plank": 1, "mond": 3, "hy": 1}), "plank_praatB": _h({"plank": 1}),
	}
	g["ook"] = {"wat": "watA", "gooit": "gooitA"}
	g["alleen_voor"] = ["voeltA", "voeltB", "voelt_praatA", "voelt_praatB", "knijpt", "knijpt_praatA", "knijpt_praatB", "geeft", "geeft_praatA", "geeft_praatB", "watA", "watB", "gooitA", "gooitB", "plank", "plank_praatA", "plank_praatB"]
	return g

func houdingen() -> Array: return Array(HOUDINGEN) + (geg["eigen"] as Dictionary).keys()

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	if _punt.has("plank"):
		var q := _naar(_punt["plank"], 0)
		uit["plank"] = [[roundi(q.x), roundi(q.y)], [roundi(q.x), roundi(q.y)], [-roundi(q.x), roundi(q.y)], [-roundi(q.x), roundi(q.y)]]
	return uit

func _staat() -> void:
	super()
	var kopT := _T
	if p.get("pot", 0): _pot(_punt["bek"] + Vector3(-0.6, -0.6, 0))
	if p.get("bal", 0):
		_T = Transform3D.IDENTITY
		_bol(Vector3(3.4, 17.6 + 5.2, -10.6), Vector3.ONE * 2.5, GOUD, "bal")
	if p.get("plank", 0): _plank()
	_T = kopT

## Zijn schort: van zijn borst tot zijn knieen, met een zak voor zijn poetsdoek, een riem om zijn middel en een lus om zijn hals.
func _romp() -> void:
	super()
	_kleur(Vector3(3.6, 5.4, 0), Vector3(3.6, 3.2, 3.2), LEER, "lijf")
	_kleur(Vector3(3.6, 0.0, 0), Vector3(4.6, 4.4, 5.0), LEER, "lijf")
	_kleur(Vector3(0, 2.5, 0), Vector3(12, 0.55, 12), LEER_D, "lijf")
	_kleur(Vector3(5.0, 0.0, 1.5), Vector3(3.0, 1.5, 1.6), LEER_D, "lijf")
	_kleur(Vector3(5.0, 0.4, 1.5), Vector3(3.2, 1.3, 1.2), LEER, "lijf")
	for q: Array in [[5.6, -2.4, -2.4], [5.6, -2.8, -0.8], [5.6, -2.8, 0.8], [5.6, -2.4, 2.4], [4.4, 7.6, -1.0], [4.4, 7.6, 1.0]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(2.0, 0.34, 0.5), STIK, "lijf")

## Een langere snuit dan de mol van Leesspel, met een dikke neus: anders verdwijnt hij onder zijn bril.
func _kop(t: Transform3D) -> void:
	super(t)
	_vorm = _vorm.filter(func(v: Dictionary) -> bool: return v["g"] != "neus")
	_staf(Vector3(4.0, 0.6, 0), Vector3(9.2, 0.8, 0), 2.9, 1.9, C["l"], "kop", 1.6)
	_bol(Vector3(10.6, 1.7, 0), Vector3(1.8, 1.7, 2.0), C["e"], "neus")
	_wijs("oog_ver", Vector3(4.6, 5.0, -3.3))
	_wijs("oog", Vector3(4.6, 5.0, 3.3))
	_wijs("glans", Vector3(11.4, 3.0, 0.2))
	_wijs("mond", Vector3(6.6, -1.5, 2.8))

## Zijn poten hangen wat wijder, zodat je zijn schort ziet.
func _arm(s: Vector3, h: Vector3, g: String, doet_ := "") -> void:
	if doet_ == "" and absf(h.z) > 3.5 and h.y < 6.2 and h.x < 6.0: h = Vector3(2.6, 2.6 if h.z > 0.0 else 3.4, signf(h.z) * 7.0)
	super(s, h, g, doet_)

func _helm() -> void:
	# in plaats van een helm: een kruintje, en twee witte wenkbrauwen die boven zijn bril uitsteken
	for i in [-1, 0, 1]: _staf(Vector3(-1.4, 0.6, i * 0.9), Vector3(-2.6 - absf(i) * 0.3, 3.4 - absf(i) * 0.8, i * 2.0), 0.9, 0.35, HAAR, "kruin", 0.3)
	_T = _T * _stelsel(Vector3(0.8, -7.2, 0), 0.16)
	_wijs("kop", Vector3(0, 8.0, 0))

## Het potje gouden verf, klein genoeg voor twee graafpoten.
func _pot(m: Vector3) -> void:
	_T = Transform3D(Basis.IDENTITY, m)
	_bus(Vector3.ZERO, 1.9, 2.1, 2.3, Color("#F7F0E2"), "pot", 0.5)
	_bus(Vector3(0, 2.1, 0), 0.5, 2.2, 2.2, GOUD, "verf", 0.3)
	_kleur(Vector3(0, 0, 0), Vector3(6, 0.6, 6), MONTUUR, "pot")
	_ruim.append(m + Vector3(4, 4, 0))

## Het stukje plank aan de band van zijn schort: het steekt achter zijn rug uit, aan de kant die je ziet.
func _plank() -> void:
	_T = _stelsel(Vector3(-5.6, 9.4, 4.6), 0.0, 0.0, 0.10)
	var plat := _vlak(Vector3(1, 0, -1), Vector3(0, 1, 0))
	_T = _T * Transform3D(plat, Vector3.ZERO)
	_doos(Vector3.ZERO, Vector3(6.4, 4.6, 0.9), HOUT, "plank", 0.4)
	for y: float in [-1.6, 1.6]: _kleur(Vector3(0, y, 0), Vector3(9, 0.35, 4), HOUT.darkened(0.16), "plank")
	_wijs("plank", Vector3(0, 0, 1.0))
	_ruim.append(_T * Vector3(-8, 6, 0)); _ruim.append(_T * Vector3(-8, -6, 0))

# ------------------------------------------------------------------ zijn bril en zijn ogen, in pixels

const GLAS := {      ## [dichtbij, ver]: het montuur, en daarbinnen g
	"bril": ["..mmmmm..", ".mgggggm.", "mgggggggm", "mgggggggm", "mgggggggm", "mgggggggm", "mgggggggm", ".mgggggm.", "..mmmmm.."],
	"ver": ["..mmmm..", ".mggggm.", "mggggggm", "mggggggm", "mggggggm", "mggggggm", "mggggggm", ".mggggm.", "..mmmm.."],
}
## Wat erachter zit: 7 breed en 7 hoog, recht in het glas.
const KIJK := {
	0: [".......", "..XXX..", ".XXXoX.", ".XXXXX.", ".XXXXX.", "..XXX..", "......."],
	-1: [".......", ".......", "..XXX..", ".XXXXX.", ".XXoXX.", "..XXX..", "......."],
	1: [".......", ".......", "..XXX..", ".X...X.", "X.....X", ".......", "......."],
	2: [".......", ".......", ".XXXXX.", ".XXXoX.", "..XXX..", ".......", "......."],
	3: [".......", ".......", ".......", "X.....X", ".X...X.", "..XXX..", "......."],
	4: ["..XXX..", ".XooXX.", "XXooXXX", "XXXXXXX", "XXXXXoX", ".XXXXX.", "..XXX.."],
	9: [".......", ".......", ".......", ".XXXXX.", ".......", ".......", "......."],      # hij knijpt
}
## Vol zand: je ziet niets van zijn ogen, het zand ligt in een golf achter het glas.
const VOL := ["s.s....", "ssssss.", "sSsssss", "ssssSss", "Ssssssz", "sszsSsz", "zszszsz"]

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#2E222B"), "o": WIT, "w": WIT, "m": MONTUUR, "M": MONTUUR_D, "g": Color("#E9F4F2"), "s": ZAND, "S": ZAND.lightened(0.35), "z": ZAND_D, "r": MOND, "t": TONG, "k": Color("#5A3E42"), "h": HAAR, "p": Color("#E8A6A8"), "l": Color("#FFD9DC")}
	var q := int(p["oog"])
	if p.get("knijp", 0): q = 9
	for naam: String in ["oog_ver", "oog"]:
		var ver := naam == "oog_ver"
		var glas: Array = GLAS["ver" if ver else "bril"]
		_erop(img, z, naam, glas, K, o, spiegel, Vector2i.ZERO, true)
		var in_: Array = VOL if zand else KIJK[q]
		if ver: in_ = in_.map(func(r: String) -> String: return r.substr(1, 6))
		if spiegel and not zand: in_ = in_.map(func(r: String) -> String: return r.reverse())
		# alleen binnen het glas
		var uit: Array = []
		for j in in_.size():
			var rij := ""
			for i in (in_[j] as String).length(): rij += in_[j][i] if (glas[j + 1] as String)[i + 1] == "g" else "."
			uit.append(rij)
		_erop(img, z, naam, uit, K, o, spiegel, Vector2i.ZERO, true)
		var zak := 1 if q == 2 else (-2 if q == 4 else (1 if q == 9 else 0))
		var brauw: Array = [".hhhh", "hhhh."] if not ver else ["hhh.", ".hhh"]
		_erop(img, z, naam, brauw, K, o, spiegel, Vector2i(-1 if not ver else 1, -6 + zak), true)
	var a := _pix("oog_ver", z, o, spiegel)                      # het bruggetje
	var b := _pix("oog", z, o, spiegel)
	var naar := signi(b.x - a.x)
	for x in range(a.x + naar * 4, b.x - naar * 3, naar):
		var u := Vector2i(x, roundi(lerpf(a.y, b.y, float(x - a.x) / (b.x - a.x))) - 1)
		if img.get_pixelv(u).a > 0.5 and img.get_pixelv(u) != MONTUUR: img.set_pixelv(u, MONTUUR_D)
	_erop(img, z, "glans", ["l"], K, o, spiegel)
	_erop(img, z, "mond", {1: ["k..k", ".kk."], 2: [".kk.", "k..k"], 3: ["rrrr", "rttr", ".rr."]}.get(int(p["mond"]), ["k..", ".kk"]), K, o, spiegel)
