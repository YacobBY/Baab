# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba.gd"
## Baba leunt in de deur van de werkplaats en gaapt (verhaal 7, hoofdstukje 5): en dan slaapt hij, staand. De deurpost hoort links van hem (kijkt 0) of rechts (kijkt 3): hij leunt achterover, 8 beeldpunten opzij.
##   rust  hij leunt;  gaapt (A en B)  een grote gaap;  half (_praat)  zijn ogen half dicht;  slaapt (A en B, _praat)  helemaal, en zo praat hij ook;  lacht  zijn ogen dicht, en toch lacht hij
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "gaaptA", "gaaptB", "half", "half_praatA", "half_praatB", "slaaptA", "slaaptB", "slaapt_praatA", "slaapt_praatB", "lacht"]

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"gaaptA": {"oog": 3, "mond": 3, "oor": "hang"}, "gaaptB": {"oog": 3, "mond": 1, "oor": "hang"}, "half": {"oog": 2}, "half_praatA": {"oog": 2, "mond": 3}, "half_praatB": {"oog": 2},
		"slaaptA": {"oog": 3, "oor": "hang"}, "slaaptB": {"oog": 3, "oor": "hang"}, "slaapt_praatA": {"oog": 3, "oor": "hang", "mond": 3}, "slaapt_praatB": {"oog": 3, "oor": "hang"}, "lacht": {"oog": 1, "mond": 1}}
	g["ook"] = {"gaapt": "gaaptA", "slaapt": "slaaptA"}
	g["los"] = {}
	g["alleen_voor"] = HEEFT
	return g

func houdingen() -> Array: return HEEFT

func _stand() -> Dictionary:
	var naam := str(p["naam"])
	if not naam in ["kijk", "praatA", "blijA", "blijB"]: p["doet"] = "rust"
	var s := super()
	p.erase("doet")
	var b: Vector3 = (s["borst"] as Vector3) + Vector3(-1.6, 0, 1.6)
	s["borst"] = b
	s["kop"] += Vector3(-2.6, -0.2, 2.6)
	s["scheef"] += 0.10
	s["voet"] = [Vector3(2.6, 0, -2.4), Vector3(0.6, 0, 1.8)]
	s["arm"] = [[b + Vector3(3.2, -3.4, -4.0), b + Vector3(5.0, -2.2, 0.4)], [b + Vector3(3.0, -3.8, 4.0), b + Vector3(5.4, -3.4, -0.4)]]      # zijn armen over elkaar
	if naam.begins_with("gaapt"):
		s["arm"][0] = [b + Vector3(3.6, 0.6, -5.2), b + Vector3(5.8, 5.4, -2.8)]
		s["knik"] = -0.16 if naam == "gaaptA" else -0.08
	elif naam.begins_with("slaapt") or naam == "lacht":
		s["kop"] += Vector3(1.6, -1.8, 0.4) + (Vector3(0, 0.6, 0) if naam == "slaaptB" else Vector3.ZERO)
		s["knik"] = 0.26
		s["scheef"] = 0.22
	return s
