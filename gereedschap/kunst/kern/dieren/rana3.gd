# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana.gd"
## Wat Rana in verhaal 3 nog meer kan, in een derde vel. Het spel vindt het vanzelf bij `rana`.
##   sjok       (A en B) slaperig, voetje voor voetje, met haar kop laag en haar ogen dicht: loopt ze met houding `sip`, dan sjokt ze
##   koekjes    (A en B) op haar achterpoten, met in elke poot een koekje; zo praat ze ook: koekjes_praatA en koekjes_praatB
##   kruimels   zoals ze gewoon staat, met kruimels op haar neus; en zo praat ze: kruimels_praatA en kruimels_praatB
const HEEFT := ["kruimels", "kruimels_praatA", "kruimels_praatB", "sjokA", "sjokB", "koekjesA", "koekjesB", "koekjes_praatA", "koekjes_praatB"]
const KOEK := [Color("#D69A5C"), Color("#B87A45"), Color("#7B4A33")]

func gegevens() -> Dictionary:
	var g := super()
	var koek := {"oor": "perk", "oog": 1, "mond": 1}
	g["eigen"] = {"sjokA": {"stap": 1, "oor": "vooruit", "staart": "laag", "oog": 3, "mond": 0}, "sjokB": {"stap": 2, "oor": "vooruit", "staart": "laag", "oog": 3, "mond": 0},
		"koekjesA": koek, "koekjesB": koek, "koekjes_praatA": koek.merged({"mond": 3, "oog": 0}, true), "koekjes_praatB": koek.merged({"oog": 0}, true),
		"kruimels": {"oor": "perk", "mond": 0}, "kruimels_praatA": {"oor": "perk", "mond": 3}, "kruimels_praatB": {"oor": "perk", "mond": 1}}
	g["ook"] = {"rana/koekjes": "koekjesA"}
	for h: String in HEEFT: g["ook"]["rana/" + h] = h
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT

func model() -> void:
	super()
	if not str(p["naam"]).begins_with("koekjes"): return
	for i in [2, 3]:                                             # voor elke poot een rond koekje, met brokjes erin
		var m: Vector3 = (S["poot"][i] as Vector3) + (Vector3(1.2, 3.4, -2.0) if i == 2 else Vector3(3.4, 3.2, 5.4))
		_T = Transform3D(Basis(Vector3.UP, 0.5 if i == 3 else -0.5), m)
		_bol(Vector3.ZERO, Vector3(1.1, 3.0, 3.0), KOEK[0], "koek%d" % i, 0.0)
		for q: Array in [[1.2, 1.0], [-1.0, 1.3], [0.2, -0.4], [1.3, -1.3], [-1.3, -1.0]]: _kleur(Vector3(1.0, q[1], q[0]), Vector3(1.0, 0.55, 0.55), KOEK[2], "koek%d" % i)
	_T = Transform3D.IDENTITY

func _stand() -> Dictionary:
	var naam := str(p["naam"])
	if naam.begins_with("sjok"):
		var t := super()
		t["kop"] += Vector3(0.6, 2.8 if naam == "sjokA" else 2.2, 0)      # haar kop is groter dan die van een poes die uitgegroeid is
		t["knik"] = 0.12
		return t
	if not naam.begins_with("koekjes"): return super()
	p["naam"] = "juichB"                                         # zoals ze juicht: op haar achterpoten, haar voorpoten omhoog
	var s := super()
	p["naam"] = naam
	if naam.ends_with("A"):
		s["kop"] += Vector3(0, 0.7, 0)
		s["scheef"] = -0.08
	return s

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	if str(p["naam"]).begins_with("kruimels") and not p["achter"]: _erop(img, z, "neus", ["..K....", "k......", "......K", ".......", "K...k.."], {"k": KOEK[1], "K": KOEK[2]}, o, spiegel, Vector2i(0, 0))
