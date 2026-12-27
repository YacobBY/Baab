# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/_letterdier.gd"
## De bakker slaapt, staand op haar toonbank en van opzij: dat is Chaa. Haar snavel en haar kop zijn de streep bovenaan, haar hals gaat terug, en haar borst, haar buik en haar staart zijn de grote bocht.
## Haar muts hangt slap achterover. Het bolletje deeg op haar kop is het lichtje. (0, 0) = onder haar poten, op de toonbank. Ze kijkt altijd naar links.
##   slaapt (A en B)   nog zonder bolletje;  bol (A en B)  met het bolletje op haar kop;  ach: ze doet een oog open, en praat ("Ach!");  bolletje  alleen het bolletje, op zijn plek
## Waar de letter ligt staat in dieren/bakker@slaap.json bij `rollen`, als `letter`: [links, boven, breed, hoog] vanaf (0, 0), met zijn lichtje erbij.
const Bakker := preload("res://kern/dieren/bakker.gd")
const OM := [3.0, 116.0, 157.0, -108.0]          ## de letter met zijn lichtje en de dikte van zijn lijn

func _init() -> void:
	groot = 0.94
	schaal = 0.285
	nul = Vector2(84, -128)

func gegevens() -> Dictionary:
	var g := {"kleuren": Bakker.new().gegevens()["kleuren"], "loop": [1.0, 0.50, 1.4], "staat": "twee", "plek": "kade", "rol": {"letter": vak(OM)}}
	g["eigen"] = {"rust": {"oog": 3}, "slaaptA": {"oog": 3}, "slaaptB": {"oog": 3, "adem": 1}, "bolA": {"oog": 3, "bol": 1}, "bolB": {"oog": 3, "bol": 1, "adem": 1}, "praatA": {"oog": 3, "bol": 1, "mond": 3}, "praatB": {"oog": 3, "bol": 1, "adem": 1},
		"achA": {"oog": 5, "bol": 1, "mond": 3}, "achB": {"oog": 5, "bol": 1}, "bolletje": {"alleen": 1}}
	g["ook"] = {"bol": "bolA", "ach": "achA", "knipper": "rust", "bol_praatA": "praatA", "bol_praatB": "praatB", "ach_praatA": "achA", "ach_praatB": "achB"}
	return g

const DONKER := Color("#CDBD9F")

func model() -> void:
	_T = Transform3D.IDENTITY
	_punten({"oog": [75, 63], "oog_ver": [75, 63], "bek": [6, 50], "rug": [110, 0], "gat": [33, 60], "blos": [80, 44]})
	if p.get("bol", 0) or p.get("alleen", 0): _ei(88, 105, 15, 13, 26, Bakker.DEEG, "deeg", 0.0, 0.06)
	if p.get("alleen", 0):
		Zet.zonder_kop(self)
		return
	var a := 3.0 if p.get("adem", 0) else 0.0
	# haar poten: een staat, en ervoor nog een
	for i in 2:
		var x := 72.0 + i * 24.0
		_buis([[x + 2, -92, 7, -3 + i * 3], [x, -120, 6, -3 + i * 3]], C["e"], "poot%d" % i)
		_buis([[x + 6, -122, 6, -3 + i * 3], [x - 8, -123, 6.5, -3 + i * 3], [x - 20, -124, 5, -3 + i * 3]], C["e"], "poot%d" % i)
	# haar rug ligt in de kom, en is donkerder: zo zie je de bocht
	_buis([[46, -18, 24, -3], [74, -36, 34, -3], [106, -54, 26, -3], [134, -72, 12, -3]], DONKER.lerp(C["b"], 0.35), "rug", 3.0)
	# de letter: van achter haar kop, langs haar hals, haar borst en haar buik tot het puntje van haar staart
	_buis([[96, 52, 20, 0], [109, 44, 16, 0], [88, 36, 16, 0], [60, 28, 18, 0], [28, 4, 19, 0], [17 - a, -28, 20 + a * 0.5, 0], [26 - a * 0.6, -66, 20 + a * 0.5, 0], [58, -90, 18, 0], [98, -95, 15, 0], [132, -88, 11, 0], [156, -78, 6, 0], [166, -70, 2, 0]], C["b"], "lijf", 3.0)
	_buis([[128, -84, 9, -1], [150, -68, 7, -1], [160, -56, 2, -1]], C["b"], "pluim", 1.0)
	# haar schort: een strook langs haar borst, en het bandje om haar rug
	for q: Array in [[12, -16, 23, 22], [8, -34, 27, 24], [10, -52, 28, 24], [20, -68, 28, 22], [34, -82, 27, 20], [50, -92, 22, 16]]: _tint(q[0], q[1], q[2], q[3], Bakker.SCHORT, "lijf")
	_buis([[34, -40, 3, 6], [66, -44, 3, 9], [98, -36, 3, 6]], Bakker.SCHORT_D, "band", 0.2)
	for q: Array in [[9, -20, 6, 7], [14, -46, 8, 7], [4, -36, 3, 3], [26, -72, 8, 6], [26, -10, 3, 3], [44, -88, 4, 3], [28, -30, 3, 3]]: _tint(q[0], q[1], q[2], q[3], Bakker.MEEL, "lijf")
	# haar vleugel, dicht, met drie slagpennen naar achteren
	for i in 3: _buis([[78 + i * 8, -52 - i * 9, 9, 6 - i], [116 + i * 3, -58 - i * 9, 7.5, 6 - i], [142 - i * 4, -58 - i * 9, 2, 6 - i]], C["d"] if i else DONKER, "pen%d" % i, 1.0)
	_ei(80, -42, 34, 18, 7, C["d"], "vleugel", 0.0, -0.28)
	# haar kop, en haar snavel naar voren
	var o := 9.0 if int(p["mond"]) == 3 else 0.0
	_ei(78, 58, 29, 24, 3, C["b"], "kop")
	_ei(60, 50, 19, 16, 3, C["b"], "kop", 2.0)
	if o > 0.0: _buis([[48, 44, 7, 3], [22, 41, 5, 3]], Bakker.KEEL, "keel")
	_buis([[50, 43 - o * 0.6, 8, 4], [30, 42 - o, 6.5, 4], [12, 44 - o, 4, 4]], (C["e"] as Color).darkened(0.16), "onder", 1.0)
	_buis([[52, 56, 13, 5], [34, 54, 10, 5], [16, 51, 8, 5], [6, 50, 6.5, 5]], C["e"], "snavel", 2.0)
	# de muts: de band schuin over haar achterhoofd, en de rest hangt slap achterover
	_buis([[62, 82, 6, 5], [84, 85, 7, 6], [106, 78, 6, 5]], Bakker.SCHORT, "band2", 1.0)
	_buis([[92, 88, 12, 1], [116, 92, 16, 1], [138, 80, 19, 1]], Bakker.MUTS, "muts", 3.0)
	for q: Array in [[130, 98, 13], [150, 90, 13], [157, 74, 12], [143, 62, 12], [126, 74, 12]]: _ei(q[0], q[1], q[2], q[2], 2, Bakker.MUTS, "muts", 2.0)
	for q: Array in [[112, 92, 0.1], [122, 82, -0.35], [134, 74, -0.6]]: _tint(q[0], q[1], 8, 1.4, Bakker.MUTS_D, "muts", q[2])

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if p.get("alleen", 0): return
	var K := {"X": Bakker.INKT, "o": Color.WHITE, "d": Color("#D9BFA9"), "k": Color("#C9A893"), "n": (C["e"] as Color).darkened(0.42), "p": Color("#F6B8A8")}
	_erop(img, z, "oog", ["X....X", "XX..XX", ".XXXX."] if int(p["oog"]) == 3 else ["ddddd", "XXXXX", "XoXXX", "XXXXX", ".XXX."], K, o, spiegel)
	_erop(img, z, "gat", ["nn"], K, o, spiegel)
	_erop(img, z, "blos", [".ppp", "pppp"], K, o, spiegel)
