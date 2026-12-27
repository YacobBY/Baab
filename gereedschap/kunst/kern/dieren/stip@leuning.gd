# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/stip@bordje.gd"
## Stip van de lange leuning af (verhaal 7, hoofdstukje 5), achter jou en Baba aan, met haar bordje om en haar staart omhoog. kijkt 0 = omlaag naar rechts, 3 = omlaag naar links; (0, 0) = de leuning, onder haar billen.
const DIT := ["rust", "knipper", "praatA", "praatB", "roetsjA", "roetsjB", "roetsj_praatA", "roetsj_praatB"]

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"roetsjA": {"oog": 0, "mond": 3, "oor": "perk"}, "roetsjB": {"oog": 1, "mond": 1, "oor": "perk"}, "roetsj_praatA": {"oog": 0, "mond": 3, "oor": "perk"}, "roetsj_praatB": {"oog": 0, "mond": 1, "oor": "perk"}}
	g["ook"] = {"roetsj": "roetsjA"}
	g["alleen_voor"] = DIT
	return g

func houdingen() -> Array: return DIT

func _begin(naam: String) -> Dictionary:
	var s := super("zit")
	if naam.begins_with("roetsj"):
		var k := 1.0 if naam.ends_with("A") else 0.0
		s.merge({"schuin": -0.16, "knik": -0.06, "neig": 0.62, "armv": [0.7, 1.4, 3.8, 0.9, 5.2 + k, 7.0], "armd": [0.7, 1.8, 3.8, 0.9, 6.4 - k, 6.8], "staart": "hoog", "zwiep": [0.0, 2.0 * k, 0.0]}, true)
		for q: String in ["beenv", "beend"]: s[q] = [2.6, 4.2, 2.2, 2.4, 6.2, 2.8 + (k if q == "beenv" else -k * 0.6), 0.9, 0.4]
	return s
