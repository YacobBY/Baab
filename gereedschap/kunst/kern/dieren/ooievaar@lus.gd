# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/_letterdier.gd"
## Qamar zit op de grond, van opzij, met haar kop in haar nek: dat is Qaaf. Haar hals en haar kop zijn de lus; haar borst, haar buik en de zwarte punt van haar vleugel zijn de diepe kom. Haar snavel ligt over
## haar rug, en haar poten steken recht vooruit: ze is net van de mast gegleden. (0, 0) = de vloer, midden onder haar. Ze kijkt altijd dezelfde kant op.
##   rust, duizel (A en B)   met de twee sterretjes, die draaien;  lus (A en B)  zonder;  kriebel (A en B)  q! q!, met haar snavel open;  sterren (A en B)  alleen de sterretjes
##   In `sterren` en in `rust` hangen ze precies op de plek van de twee lichtjes.
## Waar de letter ligt staat in dieren/ooievaar@lus.json bij `rollen`, als `letter`: [links, boven, breed, hoog] vanaf (0, 0), met zijn lichtjes erbij.
const Q := preload("res://kern/dieren/ooievaar.gd")
const OM := [3.7, 157.0, 153.3, -27.2]          ## de letter met zijn lichtjes en de dikte van zijn lijn
const STER := Color("#FFD250")
const STER_L := Color("#FFF3BE")

func _init() -> void:
	groot = 0.96
	schaal = 0.33
	nul = Vector2(78, -62)

func gegevens() -> Dictionary:
	var g := {"kleuren": Q.new().gegevens()["kleuren"], "loop": [1.0, 0.4, 1.0], "staat": "twee", "plek": "kade", "rol": {"letter": vak(OM)}}
	g["eigen"] = {"rust": {"ster": 1}, "knipper": {"ster": 1, "oog": 3}, "duizelA": {"ster": 2, "oog": 5}, "duizelB": {"ster": 3, "oog": 5}, "praatA": {"ster": 1, "mond": 3}, "praatB": {"ster": 1},
		"lusA": {}, "lusB": {"adem": 1}, "lus_knipper": {"oog": 3}, "lus_praatA": {"mond": 3}, "lus_praatB": {}, "kriebelA": {"oog": 3, "adem": 1}, "kriebelB": {"oog": 4, "mond": 4},
		"sterrenA": {"ster": 1, "alleen": 1}, "sterrenB": {"ster": 4, "alleen": 1}}
	g["ook"] = {"duizel": "duizelA", "lus": "lusA", "kriebel": "kriebelA", "sterren": "sterrenA", "duizel_praatA": "praatA", "duizel_praatB": "praatB"}
	return g

func model() -> void:
	_T = Transform3D.IDENTITY
	_punten({"oog": [104, 82], "oog_ver": [104, 82], "bek": [44, 72], "rug": [60, 30], "gat": [80, 78], "blos": [112, 70], "ster1": [93, 141], "ster2": [136, 141], "s1": [82, 134], "s2": [128, 148], "s3": [104, 148], "s4": [147, 133]})
	if p.get("alleen", 0):
		Zet.zonder_kop(self)
		_ruim.assign([_q(60, 170), _q(170, 120)])
		return
	var a := 2.5 if p.get("adem", 0) else 0.0
	# haar poten, recht vooruit over de vloer
	for i in 2:
		var y := -50.0 + i * 11.0
		_buis([[96, y + 8, 4.2, -4 - i * 4], [128, y + 9 - i * 2, 3.4, -4 - i * 4], [162, y, 3.2, -4 - i * 4]], C["e"], "poot%d" % i, 0.4)
		for j in 3: _buis([[161, y, 3.4, -4 - i * 4], [167 - absf(j - 0.4) * 3, y + 6 + j * 5, 2.8, -4 - i * 4]], C["e"], "poot%d" % i, 0.4)
	# haar rug ligt in de kom, een tint donkerder: zo zie je de bocht
	_buis([[36, 22, 14, -3], [66, 6, 24, -3], [98, 6, 22, -3], [116, 18, 14, -3]], C["d"], "rug", 3.0)
	# de kom: van haar hals langs haar borst en haar buik naar achteren
	_buis([[136, 48, 15, 0], [135, 26, 18 + a * 0.4, 0], [122 + a * 0.4, 4, 19 + a * 0.5, 0], [92, -16, 19 + a * 0.4, 0], [62, -20, 17, 0], [38, -10, 13, 0]], C["b"], "lijf", 3.0)
	# de zwarte punt van haar vleugel, omhoog: het eind van de letter
	for q: Array in [[0, 0.0, 0.0], [1, -9.0, -7.0], [2, 9.0, -9.0]]:
		_buis([[64 + q[1] * 0.3, -14, 10, 5 - q[0]], [40 + q[1] * 0.6, -10, 11, 5 - q[0]], [21 + q[1] * 0.8, 10, 11, 5 - q[0]], [20 + q[1], 38 + q[2] * 0.4, 9.5, 5 - q[0]], [29 + q[1] * 1.1, 68 + q[2], 3, 5 - q[0]]], Q.ZWART if q[0] != 1 else Q.ZWART_L, "pen%d" % q[0], 1.0)
	# haar vleugel, dicht over haar flank
	_buis([[108, 6, 13, 7], [84, -2, 16, 7], [58, -8, 13, 7], [40, -4, 6, 7]], C["b"], "vleugel", 2.0)
	for q: Array in [[86, -8], [66, -12], [74, 0]]: _tint(q[0], q[1], 8, 1.6, C["d"], "vleugel", -0.1)
	# de lus: haar hals omhoog en achterover
	_buis([[136, 34, 15, 2], [142, 58, 11.5, 3], [138, 80, 11, 3], [124, 95, 11.5, 3], [110, 94, 13, 3]], C["b"], "hals", 2.0)
	_buis([[126, 36, 9, 1], [117, 50, 8, 1], [104, 58, 8, 1], [96, 66, 8, 1]], C["b"], "keel", 2.0)      # onder haar snavel door, terug naar haar borst
	_tint(118, 72, 9, 10, C["d"], "hals")
	# haar kop, en haar lange snavel over haar rug
	_ei(103, 82, 20, 17, 8, C["b"], "kop", 0.0, 0.1)
	var o: float = {3: 8.0, 4: 13.0}.get(int(p["mond"]), 0.0)
	if o > 0.0: _buis([[90, 72, 6, 7], [68, 66 - o * 0.2, 4, 7]], Q.KEEL, "bekje")
	_buis([[92, 68, 6.5, 8], [68, 62 - o * 0.5, 5, 8], [42, 58 - o, 2, 8]], Q.ROOD_D, "onder", 0.6)
	_buis([[92, 78, 8.5, 9], [68, 71 + o * 0.2, 6, 9], [36, 62 + o * 0.4, 2, 9]], C["e"], "snavel", 1.0)
	# haar sjaal, onder om haar hals
	_buis([[121, 42, 6.5, 9], [135, 37, 7.5, 11], [150, 40, 6.5, 9]], Q.SJAAL, "sjaal", 0.8)
	_ei(143, 34, 6.5, 6.5, 14, Q.SJAAL_D, "knoop")
	_buis([[144, 30, 4.5, 13], [148, 18, 6, 13], [147, 6, 6.5, 13]], Q.SJAAL, "slip", 0.4)
	_tint(147, 4, 9, 2.4, Color("#FFF6E0"), "slip")
	# het kaartje aan haar poot
	_blad(_q(138, -58, 9), RECHTS, OP, Vector3(_r(10), _r(7.5), 0.6), Q.KAART, "kaart")
	_buis([[134, -40, 2.4, 5], [136, -50, 1.8, 8]], Q.KAART_D, "touwtje")
	_ruim.assign([_q(60, 170), _q(170, 120)])

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Q.INKT, "o": Color.WHITE, "w": Color.WHITE, "r": Q.BLOS, "n": Q.ROOD_D.darkened(0.2), "s": STER, "S": STER_L, "t": STER.darkened(0.30)}
	if not p.get("alleen", 0):
		_erop(img, z, "blos", ["rrr", "rrr"], K, o, spiegel)
		_erop(img, z, "oog", {3: ["X..X", ".XX."], 4: [".XXX.", "XwwwX", "XwXwX", "XwwwX", ".XXX."], 5: [".XXX.", "X...X", "X.XXX", "X.X..", ".XXX."]}.get(int(p["oog"]), [".XX.", "XXoX", "XXXX", ".XX."]), K, o, spiegel)
		_erop(img, z, "gat", ["nn"], K, o, spiegel)
	var groot_ := ["...t...", "...s...", ".ssSss.", "tsSSSst", ".sSSSs.", ".ss.ss.", ".t...t."]
	var klein := ["..s..", ".sSs.", "sSSSs", ".sSs.", "..s.."]
	match int(p.get("ster", 0)):
		1: for n: String in ["ster1", "ster2"]: _erop(img, z, n, groot_, K, o, spiegel, Vector2i.ZERO, true)
		2:
			_erop(img, z, "s1", groot_, K, o, spiegel, Vector2i.ZERO, true)
			_erop(img, z, "s2", klein, K, o, spiegel, Vector2i.ZERO, true)
		3:
			_erop(img, z, "s4", groot_, K, o, spiegel, Vector2i.ZERO, true)
			_erop(img, z, "s3", klein, K, o, spiegel, Vector2i.ZERO, true)
		4: for n: String in ["ster1", "ster2"]: _erop(img, z, n, klein, K, o, spiegel, Vector2i.ZERO, true)
