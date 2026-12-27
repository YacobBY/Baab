# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana.gd"
## Rana boven op een hoopje zand: haar eigen berg (verhaal 5, hoofdstukje 2). Het hoopje zit in het plaatje, want het schuift weg met haar erop. (0, 0) = de vloer, midden onder het hoopje.
##   trots   op haar billen, met haar neus in de lucht;  schuift (A en B)  het hoopje schudt, en ze wiebelt: schuif ondertussen het dier zelf opzij
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "juichA", "juichB", "wijs", "schrikA", "schrikB", "trots", "trots_praatA", "trots_praatB", "schuiftA", "schuiftB", "schuift_praatA", "schuift_praatB"]
const ZAND := Color("#E6C88F")
const ZAND_D := Color("#CBA466")
const TOP := 8.0

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"trots": {"zit": 1, "oog": 1, "oor": "perk", "hy": 1}, "trots_praatA": {"zit": 1, "mond": 3, "oor": "perk", "hy": 1}, "trots_praatB": {"zit": 1, "oor": "perk"},
		"schuiftA": {"oor": "schrik", "oog": 4, "mond": 3, "staart": "r"}, "schuiftB": {"oor": "schrik", "oog": 4, "mond": 3, "staart": "l"}, "schuift_praatA": {"oor": "schrik", "oog": 4, "mond": 3, "staart": "r"}, "schuift_praatB": {"oor": "schrik", "oog": 4, "mond": 0, "staart": "l"}}
	g["ook"] = {"schuift": "schuiftA"}
	g["los"] = {}
	g["alleen_voor"] = HEEFT
	return g

func houdingen() -> Array: return HEEFT

func _stand() -> Dictionary:
	var s := super()
	if s.get("soort", "vier") == "vier":              # haar pootjes dicht bij elkaar op de top
		for i in 4: s["poot"][i].x *= 0.72
		s["heup"].x *= 0.86
		s["borst"].x *= 0.86
	return s

func model() -> void:
	super()
	var naam := str(p["naam"]).trim_suffix("~")
	var k: float = {"A": 1.0, "B": -1.0}.get(naam.right(1), 0.0) if naam.begins_with("schuift") else 0.0
	Zet.om(self, Transform3D(Basis(Vector3(1, 0, 1).normalized(), k * 0.12), Vector3(1.0, TOP - 1.4, 1.0)))
	_T = Transform3D(Basis(Vector3(1, 0, 1).normalized(), k * 0.05), Vector3(-0.5, 0, -0.5))
	_bol(Vector3(0, -1.0, 0), Vector3(12.4, TOP + 1.6, 12.0), ZAND, "hoop")
	for q: Array in [[8.6, 0.2, -4.6, 4.8, 3.2], [2.0, 0.2, 9.6, 5.0, 3.0], [8.2, 0.2, 6.4, 4.6, 2.8], [-8.0, 0.4, 5.0, 4.6, 3.6]]: _bol(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[3]), ZAND, "hoop", 2.4)
	for q: Array in [[8.8, 4.0, 3.0], [10.4, 2.0, -1.0], [4.0, 4.6, 8.6], [11.0, 1.4, 4.0], [6.6, 4.8, 5.6], [8.6, 4.0, -4.0], [0.4, 4.2, 10.0]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(1.1, 0.8, 1.1), ZAND_D, "hoop")
	for q: Array in [[14.6 + absf(k), 0.7, 6.0, 1.3], [6.0, 0.6, 14.8 + absf(k), 1.1], [15.0, 0.5, -1.4, 0.9]]: _bol(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[3] * 0.8, q[3]), ZAND, "kluit%d" % int(q[2]))
	_T = Transform3D.IDENTITY
