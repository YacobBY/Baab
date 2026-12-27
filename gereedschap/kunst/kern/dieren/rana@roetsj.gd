# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana.gd"
## Rana op haar buik de berg af (verhaal 5, hoofdstukje 2): haar poten vooruit, haar staart als een vlag, en zand dat achter haar opstuift. kijkt 0 = omlaag naar rechts, 3 = omlaag naar links. (0, 0) = midden onder haar buik.
##   rust  ze ligt boven, klaar om te gaan;  roetsj (A en B)  daar gaat ze, zo praat ze ook. Beweeg haar zelf langs het pad: r.wereld.dier("rana") schuiven, of Kijkgat.los met "rana@roetsj/roetsjA/0" uit `dieren`
const HEEFT := ["rust", "knipper", "praatA", "praatB", "roetsjA", "roetsjB", "roetsj_praatA", "roetsj_praatB"]
const ZAND := Color("#E6C88F")

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"roetsjA": {"oor": "wind", "mond": 3, "oog": 1}, "roetsjB": {"oor": "wind", "mond": 3, "oog": 1}, "roetsj_praatA": {"mond": 3, "oog": 0}, "roetsj_praatB": {"mond": 1, "oog": 0}}
	g["ook"] = {"roetsj": "roetsjA"}
	g["los"] = {}
	g["alleen_voor"] = HEEFT
	return g

func houdingen() -> Array: return HEEFT
func _gaat() -> bool: return str(p["naam"]).begins_with("roetsj")

func _stand() -> Dictionary:
	var s := super()
	var k := 1.0 if str(p["naam"]).trim_suffix("~").ends_with("A") else 0.0
	s["soort"] = "plat"
	s["heup"] = Vector3(-6.0, 4.4, 0)
	s["borst"] = Vector3(4.0, 4.6, 0)
	s["kop"] = Vector3(9.4, 10.6 + k * 0.5, 0)
	s["knik"] = -0.10
	s["poot"] = {0: Vector3(-14.0, 1.6 + k, -4.0), 1: Vector3(-13.4, 1.6, 4.0), 2: Vector3(15.6, 2.0 + k * 0.6, -4.6), 3: Vector3(14.8, 1.8, 5.0)}
	s["knie"] = {0: Vector3(-10.0, 3.0, -3.8), 1: Vector3(-9.6, 2.8, 3.8), 2: Vector3(10.4, 3.4, -4.4), 3: Vector3(9.8, 3.2, 4.6)}
	s["los"] = [0, 1, 2, 3]
	s["staart"] = [Vector3(-9.0, 6.0, 0), Vector3(-12.0, 9.0, 0), Vector3(-13.6, 13.4, k * 1.2), Vector3(-17.0, 16.0, k * -1.4), Vector3(-20.4, 15.4 + k * 2.4, k * -1.0)]
	return s

func model() -> void:
	super()
	if not _gaat(): return
	_T = Transform3D.IDENTITY
	var k := 0.0 if str(p["naam"]).ends_with("A") else 1.0
	for i in 7:
		var u := float(i) / 6.0
		_bol(Vector3(-13.0 - i * 1.7 - k, 1.6 + (i * 3 + int(k) * 2) % 5 * 0.9 * u, (i * 5 % 7 - 3) * 1.3), Vector3.ONE * (1.9 - u * 1.0), ZAND, "stof%d" % i)
