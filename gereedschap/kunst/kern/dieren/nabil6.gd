# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/nabil.gd"
## Wat Nabil in verhaal 6 nog meer kan, in een eigen vel: het spel vindt het vanzelf bij `nabil`. Praten kan in elke houding waar _praatA bij staat.
##   schrijft (A en B, _praat)   met een pen in zijn slurf, op iets dat voor hem op tafel ligt (dat tekent de plek);  likt  hij likt aan zijn pen;  ernstig  hij kijkt je heel ernstig aan, met zijn pen omhoog
##   bang (A en B, _praat)       achter zijn lijn van krijt: achterover, en hij gluurt om zijn oor heen
##   sleutel (A en B, _praat)    hij draait een sleutel om, met zijn ogen stijf dicht (de sleutel zit in zijn slurf);  krak  hij zit om, en hij durft nog niet te kijken
##   duwt (A en B)               zijn kop omlaag en zijn slurf vooruit: hij geeft de boot een zet
##   trots (_praat)              iets rechter dan anders, met zijn ogen dicht van plezier
const HEEFT := ["schrijftA", "schrijftB", "schrijft_praatA", "schrijft_praatB", "likt", "ernstig", "bangA", "bangB", "bang_praatA", "bang_praatB", "sleutelA", "sleutelB", "sleutel_praatA", "sleutel_praatB", "krak", "duwtA", "duwtB", "trots", "trots_praatA", "trots_praatB"]
const PEN := [Color("#F6C84E"), Color("#4F3D37"), Color("#E0675A")]
const KOPER := Color("#D98F4A")
const KOPER_L := Color("#F6C07A")
const STANDEN := {
	"pen": [[28.5, 20, 7.5], [33, 16.4, 7.6], [37.4, 15.6, 8.0], [40.6, 17.6, 8.6], [43.0, 18.2, 9.4], [44.4, 16.6, 10.2]],
	"pen2": [[28.5, 20, 7.5], [33, 16.4, 7.4], [37.8, 15.6, 7.0], [41.6, 17.4, 6.8], [44.2, 17.8, 7.0], [45.6, 16.2, 7.4]],
	"penhoog": [[28.5, 20, 7.5], [33.5, 16.6, 8.0], [38.0, 17.6, 9.0], [40.4, 22.0, 10.0], [41.6, 26.4, 10.6]],
	"slot": [[28.5, 20, 7.5], [33, 15.6, 7.2], [37.6, 12.8, 6.8], [42.4, 12.4, 6.4], [46.2, 13.2, 6.2]],
	"duw": [[28.5, 20, 7.5], [32.8, 15.8, 7.4], [37.6, 13.4, 7.3], [42.6, 13.2, 7.2], [47.0, 14.6, 7.1]],
}

func gegevens() -> Dictionary:
	var g := super()
	var pen := {"slurf": "pen", "vast": "pen"}
	var slot := {"slurf": "slot", "vast": "sleutel", "oog": 3, "oor": "hang"}
	var bang := {"oor": "gluur", "hx": -2, "hy": -1, "staart": "laag", "slurf": "links", "leun": 0.10, "oog": 4}
	g["eigen"] = {"schrijftA": pen.merged({"oog": -1}), "schrijftB": pen.merged({"oog": -1, "slurf": "pen2"}, true), "schrijft_praatA": pen.merged({"mond": 3, "oor": "perk", "hy": 1}), "schrijft_praatB": pen, "likt": {"slurf": "hap1", "vast": "pen", "mond": 1, "oog": 3}, "ernstig": {"slurf": "penhoog", "vast": "pen", "oog": 2, "hy": 1},
		"bangA": bang, "bangB": bang.merged({"hy": 0, "hx": -3}, true), "bang_praatA": bang.merged({"mond": 3, "slurf": "praat"}, true), "bang_praatB": bang.merged({"slurf": "rust"}, true),
		"sleutelA": slot, "sleutelB": slot.merged({"draai": 1.2, "hy": -1}), "sleutel_praatA": slot.merged({"mond": 3, "hy": 1}), "sleutel_praatB": slot, "krak": slot.merged({"draai": 1.57, "hx": -2, "oor": "dicht"}, true),
		"duwtA": {"slurf": "duw", "hx": 1, "hy": -2, "oor": "vooruit", "leun": -0.05}, "duwtB": {"slurf": "duw", "hx": 3, "hy": -3, "oor": "vooruit", "oog": 1, "leun": -0.10},
		"trots": {"hy": 3, "oor": "perk", "oog": 1, "slurf": "rust"}, "trots_praatA": {"hy": 4, "oor": "perk", "oog": 1, "mond": 3, "slurf": "praat"}, "trots_praatB": {"hy": 3, "oor": "perk", "oog": 1, "slurf": "rust"}}
	g["ook"] = {"schrijft": "schrijftA", "bang": "bangA", "sleutel": "sleutelA", "duwt": "duwtA"}
	for h: String in HEEFT + ["schrijft", "bang", "sleutel", "duwt"]: g["ook"]["nabil/" + h] = g["ook"].get(h, h)
	g["los"] = {}
	g["alleen_voor"] = HEEFT.filter(func(h: String) -> bool: return not h.begins_with("sleutel") and not h.begins_with("duwt") and h != "krak")
	return g

func houdingen() -> Array: return HEEFT

func houding(naam: String) -> Dictionary:
	var q := super(naam)
	q["slurf"] = geg["eigen"].get(naam.trim_suffix("~"), {}).get("slurf", q["slurf"])
	return q

func _slurfstand(naam: String) -> Array: return STANDEN[naam] if STANDEN.has(naam) else super(naam)

func model() -> void:
	super()
	var l := float(p.get("leun", 0.0))
	if l != 0.0:                                              # zijn hele lijf leunt achterover, of juist naar voren; zijn benen blijven staan
		var benen := _vorm.filter(func(v: Dictionary) -> bool: return str(v["g"]).begins_with("been"))
		var rest := _vorm.filter(func(v: Dictionary) -> bool: return not str(v["g"]).begins_with("been"))
		var teen := {}
		for n: String in _punt: if n.begins_with("teen"): teen[n] = _punt[n]
		_vorm = rest
		Zet.om(self, Transform3D(Basis(Vector3.BACK, l), Vector3(-l * 6.0, 0, 0)), 1.0)
		_punt.merge(teen, true)
		_vorm.append_array(benen)
	if p.has("vast"): _vasthouden(self, str(p["vast"]), _punt["bek"], float(p.get("draai", 0.0)))

## Wat er in het puntje van zijn slurf zit: een gele pen met een punt naar beneden, of een koperen sleutel die vooruit steekt.
static func _vasthouden(d: Object, wat: String, m: Vector3, draai := 0.0) -> void:
	d._T = Transform3D(Basis.IDENTITY, m)
	if wat == "pen":
		var r := Vector3(0.10, -1.0, 0.16).normalized()
		d._staf(r * -4.0, r * 2.6, 0.95, 0.95, PEN[0], "pen")
		d._staf(r * 2.6, r * 4.6, 0.95, 0.25, PEN[1], "penpunt")
		d._bol(r * -4.4, Vector3.ONE * 1.1, PEN[2], "gum")
	elif wat == "sleutel":
		d._T = Transform3D(Basis(Vector3.RIGHT, draai), m + Vector3(1.0, 0.2, 0))
		for i in 8:
			var a := TAU * i / 8.0
			var b := TAU * (i + 1) / 8.0
			d._staf(Vector3(0.4 + cos(a) * 2.7, sin(a) * 2.7, 0), Vector3(0.4 + cos(b) * 2.7, sin(b) * 2.7, 0), 0.9, 0.9, KOPER, "sleutel", 0.3)
		d._staf(Vector3(2.4, 0, 0), Vector3(10.0, 0, 0), 0.9, 0.9, KOPER_L, "sleutel", 0.3)
		for x: float in [7.0, 9.4]: d._staf(Vector3(x, 0, 0), Vector3(x, -3.0, 0), 0.85, 0.85, KOPER, "sleutel", 0.3)
	d._T = Transform3D.IDENTITY
