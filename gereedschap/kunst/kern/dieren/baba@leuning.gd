# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba.gd"
## Baba op zijn billen van de lange leuning af (verhaal 7, hoofdstukje 5), met zijn ogen wijd open. kijkt 0 = omlaag naar rechts, 3 = omlaag naar links. (0, 0) = de leuning, onder zijn billen. Hij draait niet verder om.
##   rust  hij zit bovenaan, klaar om te gaan (praten kan);  roetsj (A en B, _praat)  daar gaat hij. Schuif het dier zelf langs de leuning.   konijn@leuning en stip@leuning gaan net zo
const HEEFT := ["rust", "knipper", "praatA", "praatB", "roetsjA", "roetsjB", "roetsj_praatA", "roetsj_praatB"]

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"roetsjA": {"oog": 4, "mond": 3, "oor": "vooruit"}, "roetsjB": {"oog": 0, "mond": 1, "oor": "vooruit"}, "roetsj_praatA": {"oog": 0, "mond": 3, "oor": "vooruit"}, "roetsj_praatB": {"oog": 0, "mond": 1, "oor": "vooruit"}}
	g["ook"] = {"roetsj": "roetsjA"}
	g["los"] = {}
	g["alleen_voor"] = HEEFT
	return g

func houdingen() -> Array: return HEEFT

func _stand() -> Dictionary:
	var s := super()
	var gaat := str(p["naam"]).begins_with("roetsj")
	var k := 1.0 if str(p["naam"]).ends_with("A") else 0.0
	s["soort"] = "zit"
	s["heup"] = Vector3(-2.0, 4.0, 0)
	s["borst"] = Vector3(-4.0, 10.8, 0) if gaat else Vector3(-1.4, 11.0, 0)
	s["kop"] = Vector3(-3.6, 19.4 + k * 0.5, 0) if gaat else Vector3(0.0, 19.6, 0)
	s["knik"] = -0.08 if gaat else 0.0
	s["voet"] = [Vector3(7.6, 2.0 + k, -3.4), Vector3(8.0, 1.2 - k * 0.6, 3.4)] if gaat else [Vector3(5.6, 0.0, -3.4), Vector3(5.8, 0.0, 3.4)]
	var b: Vector3 = s["borst"]
	s["arm"] = [[b + Vector3(1.0, 3.0, -6.0), b + Vector3(0.0, 9.4 + k, -8.8)], [b + Vector3(1.0, 2.8, 6.0), b + Vector3(-0.6, 8.6 - k, 9.2)]] if gaat else [[b + Vector3(2.0, -3.4, -4.8), b + Vector3(3.8, -7.0, -4.4)], [b + Vector3(2.0, -3.6, 4.8), b + Vector3(3.8, -7.2, 4.4)]]
	s["staart"] = [Vector3(-5.4, 4.0, 0), Vector3(-9.0, 6.6, 0), Vector3(-11.4, 11.4, k * 1.4), Vector3(-15.0, 15.0, k * -1.6), Vector3(-18.6, 16.6 + k * 2.0, 0)] if gaat else [Vector3(-5.2, 4.4, 0), Vector3(-8.6, 4.0, 1.4), Vector3(-10.4, 7.0, 2.6), Vector3(-10.0, 11.4, 3.2), Vector3(-12.2, 14.4, 4.0)]
	return s
