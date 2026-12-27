# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/_letterdier.gd"
## Nabil in de broodkist, van opzij (verhaal 5, hoofdstukje 4): dat is Faa. Je ziet alleen wat er boven de rand uitkomt. Zijn oog is het gaatje in de letter, zijn kop de lus eromheen, en zijn slurf ligt plat over
## de voorrand van de kist en krult aan het eind omhoog. Zijn pet is het lichtje: die zweeft los boven hem (het ding `pet` van de bakkerij). (0, 0) = midden op de voorrand van de kist.
##   blaast (A en B)   zijn wang bol, met een sliertje wind uit het puntje van zijn slurf;  broodje  hij blaast over een broodje op het puntje van zijn slurf
##   pet_<houding>     zijn pet staat op zijn kop, zodat Faa nog geen lichtje heeft: rust, knipper en praat
## Waar de letter ligt staat in dieren/nabil@broodkist.json bij `rollen`, als `letter`: [links, boven, breed, hoog] vanaf (0, 0), met zijn lichtje erbij.
const Nabil := preload("res://kern/dieren/nabil.gd")
const OM := [6.0, 180.0, 208.0, 2.0]
const KORST := Color("#DE9A4E")
const WIND := Color("#F4FBFF")

func _init() -> void:
	groot = 0.94
	schaal = 0.335
	nul = Vector2(120, 1)

func gegevens() -> Dictionary:
	var g := {"kleuren": Nabil.new().gegevens()["kleuren"], "loop": [0.95, 0.56, 1.5], "staat": "twee", "plek": "kade", "rol": {"letter": vak(OM)}}
	var e := {"rust": {}, "knipper": {"oog": 3}, "kijk": {"oog": 0, "oor": 1}, "praatA": {"mond": 3, "oor": 1}, "praatB": {}, "blijA": {"mond": 1, "oog": 1, "oor": 1}, "blijB": {"mond": 1, "oog": 1}, "schrikA": {"oog": 4, "oor": 1, "mond": 3}, "schrikB": {"oog": 4, "mond": 3},
		"blaastA": {"wang": 1, "oog": 3, "wind": 1}, "blaastB": {"wang": 1, "oog": 3, "wind": 2, "oor": 1}, "broodjeA": {"wang": 1, "oog": 1, "brood": 1, "wind": 1}, "broodjeB": {"wang": 0, "oog": 0, "brood": 1, "oor": 1}, "broodje_praatA": {"mond": 3, "brood": 1, "oor": 1}, "broodje_praatB": {"brood": 1}}
	for h: String in ["rust", "knipper", "praatA", "praatB"]: e["pet_" + h] = e[h].merged({"pet": 1})
	g["eigen"] = e
	g["ook"] = {"blaast": "blaastA", "broodje": "broodjeA", "pet": "pet_rust", "blaast_praatA": "praatA", "blaast_praatB": "praatB"}
	return g

func model() -> void:
	_T = Transform3D.IDENTITY
	var b: Color = C["b"]
	var licht: Color = b.lerp(C["l"], 0.45)
	_punten({"oog": [178, 99, 24], "oog_ver": [178, 99, 24], "bek": [22, 84], "rug": [215, 90], "mond": [150, 58, 24], "blos": [160, 76, 24]})
	# zijn schouder, half achter de rand
	_ei(206, 18, 32, 44, -14, b, "lijf")
	# zijn oor, erachter en een beetje naar buiten
	var o := 6.0 if p.get("oor", 0) else 0.0
	_ei(212 + o * 0.5, 90 + o, 25 + o * 0.4, 45, -4, b.lerp(C["d"], 0.65), "oor", 0.0, -0.10)
	_tint(217 + o * 0.5, 88 + o, 15, 33, C["e"], "oor", -0.10)
	# zijn kop: een ronde bol, met zijn oog in het midden van de lus
	_ei(180, 96, 43, 43, 0, b, "kop")
	_ei(172, 70, 38, 30, 0, b, "kop", 3.0)
	if p.get("wang", 0): _ei(158, 64, 26, 22, 14, b, "kop", 2.0)
	var open_: float = {1: 5.0, 3: 12.0}.get(int(p["mond"]), 0.0)
	if open_ > 0.0:
		_ei(172, 40 - open_ * 0.5, 17, 9 + open_ * 0.6, 14, MOND, "mond")
		if open_ > 6.0: _tint(168, 24, 11, 6, TONG, "mond")
	_buis([[186, 40 - open_ * 0.5, 11, 12], [170, 28 - open_, 10, 16], [156, 24 - open_, 7, 14]], C["l"], "kaak", 1.0)
	# zijn slagtand
	_buis([[146, 54, 6, 22], [134, 46, 5, 24], [122, 47, 3, 25]], C["t"], "tand", 0.5)
	# zijn slurf: van zijn voorhoofd omlaag, plat over de rand naar links, en aan het eind omhoog
	_buis([[158, 82, 24, 0], [144, 56, 22, 2], [132, 42, 20, 4]], b, "kop", 4.0)
	_buis([[140, 50, 19, 3], [122, 30, 18.5, 10], [92, 20, 16.5, 12], [62, 17, 14.5, 12], [34, 23, 13, 12], [19, 44, 11.5, 12], [22, 70, 10, 12], [29, 84, 9.5, 12]], licht, "slurf", 2.0)
	for q: Array in [[92, 20, 1.45], [76, 18, 1.5], [60, 17, 1.6], [44, 20, 2.0], [28, 30, 2.5], [20, 46, 3.0], [21, 62, 3.3]]: _tint(q[0], q[1], 26, 1.7, b.lerp(C["d"], 0.6), "slurf", q[2])
	if p.get("brood", 0): _ei(36, 104, 20, 14, 14, KORST, "brood"); _tint(34, 108, 10, 3, Color("#F2C27C"), "brood", 0.2)
	match int(p.get("wind", 0)):
		1: _buis([[40, 108, 2.4, 12], [52, 128, 2.6, 12], [48, 146, 1.4, 12]], WIND, "wind")
		2:
			_buis([[34, 104, 2.4, 12], [38, 128, 2.6, 12], [54, 142, 1.4, 12]], WIND, "wind")
			_buis([[22, 104, 2.0, 12], [16, 122, 2.2, 12], [22, 136, 1.2, 12]], WIND, "wind2")
	if p.get("pet", 0): _pet()

## Zijn pet van opzij, met de klep naar links.
func _pet() -> void:
	_buis([[146, 134, 7, 4], [128, 128, 5, 4], [118, 124, 3, 4]], Nabil.PET[2], "klep", 1.0)
	_ei(182, 146, 40, 18, 4, Nabil.PET[0], "bol")
	_buis([[146, 135, 7.5, 6], [180, 139, 8, 8], [216, 133, 7, 6]], Nabil.PET[1], "band", 1.0)
	_ei(150, 142, 5, 7, 16, Nabil.GOUDDRAAD, "speld")

## Onder de rand van de kist is hij al weggesneden; alleen zijn slurf hangt er een klein stukje overheen.
func _kijk(zicht: int) -> Dictionary:
	var z := super(zicht)
	var delen: Array = []
	for v: Dictionary in _vorm: if not v["g"] in delen: delen.append(v["g"])
	var rij := roundi(_naar(_q(nul.x, nul.y), 0).y) - int(z["y0"])
	for y in range(maxi(0, rij), z["h"]):
		for x: int in z["b"]:
			var j: int = y * z["b"] + x
			if z["gr"][j] >= 0 and (delen[z["gr"][j]] != "slurf" or y >= rij + 4): z["gr"][j] = -1; z["t"][j] = -999.0
	return z

const OOG_ := {0: [".XXX.", "XXXoX", "XXXoX", "XXXXX", "XXXXX", ".XXX."], 1: [".....", ".XXX.", "XX.XX", "X...X", ".....", "....."], 3: [".....", ".....", ".....", "X...X", "XX.XX", ".XXX."], 4: ["..XXX..", ".XwwwX.", "XwwwwwX", "XwXXwwX", "XwXXwwX", ".XwwwX.", "..XXX.."]}
func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#3E3348"), "o": Color.WHITE, "w": Color.WHITE, "p": C["b"].lerp(Color("#F0A6B4"), 0.6)}
	_erop(img, z, "blos", [".pppp.", "pppppp", ".pppp."], K, o, spiegel, Vector2i(3, 0))
	_erop(img, z, "oog", OOG_[int(p["oog"])], K, o, spiegel)
