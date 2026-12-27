# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/nabil.gd"
## Nabil met een lantaarn in zijn slurf (verhaal 5, hoofdstukje 5): hij houdt hem omhoog bij het grote bord. Zo loopt en praat hij ook. Bij `hoog` gaat hij nog wat verder omhoog. De gloed maakt het spel:
## waar het vlammetje is staat in de .json bij `anker` als `vlam`, per kant.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "hoog", "hoog_praatA", "hoog_praatB", "achter_om"]
const IJZER := Color("#4C4560")
const GLOED := Color("#FFD768")
const VLAM := Color("#FFF6C8")

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"hoog": {"hy": 2, "oor": "perk"}, "hoog_praatA": {"hy": 3, "oor": "perk", "mond": 3}, "hoog_praatB": {"hy": 2, "oor": "perk"}, "achter_om": {}}
	g["ook"] = {}
	g["los"] = {}
	g.erase("alleen_voor")
	return g

func houdingen() -> Array: return HEEFT

func houding(naam: String) -> Dictionary:
	var q := super(naam)
	q["slurf"] = "houdthoog" if naam.trim_suffix("~").begins_with("hoog") else "houdt"
	return q

func _slurfstand(naam: String) -> Array:
	match naam:
		"houdt": return [[28.5, 20, 7.5], [33.5, 16.5, 7.0], [38.5, 17.5, 6.2], [42.0, 22.0, 5.2], [44.0, 27.4, 4.4], [46.6, 28.6, 3.8]]
		"houdthoog": return [[28.5, 20, 7.5], [33.5, 17.0, 7.0], [38.0, 20.0, 6.2], [40.4, 26.5, 5.2], [42.0, 33.5, 4.4], [44.6, 35.4, 3.8]]
	return super(naam)

func _slurf(K: Transform3D) -> void:
	super(K)
	var zwaai: float = {"loopA": 0.16, "loopB": -0.16, "praatA": 0.05, "blijA": 0.10, "blijB": -0.10}.get(str(p["naam"]), 0.0)
	_T = Transform3D(Basis(Vector3(1, 0, 1).normalized(), zwaai), _punt["bek"] + Vector3(0.4, 0.2, -0.4))
	for q: Array in [[Vector3(0, 0, 0), Vector3(1.4, -2.2, -1.4)], [Vector3(1.4, -2.2, -1.4), Vector3(1.4, -4.0, -1.4)], [Vector3(0, 0, 0), Vector3(-1.4, -2.2, 1.4)], [Vector3(-1.4, -2.2, 1.4), Vector3(-1.4, -4.0, 1.4)]]: _staf(q[0], q[1], 0.5, 0.5, IJZER, "beugel", 0.3)
	_bus(Vector3(0, -4.4, 0), 0.8, 2.5, 1.5, IJZER, "kap", 0.4)
	_bus(Vector3(0, -7.6, 0), 2.6, 2.1, 2.1, GLOED, "glas", 0.4)
	_kleur(Vector3(0, -7.8, 0), Vector3(4.0, 1.7, 1.2), VLAM, "glas", Vector3(0, PI / 4.0, 0))
	_bus(Vector3(0, -10.4, 0), 0.7, 2.6, 2.6, IJZER, "voet", 0.3)
	_wijs("vlam", Vector3(0, -7.6, 0))
	_T = Transform3D.IDENTITY

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	_bouw(naam)
	uit["vlam"] = []
	for r in 4:
		var q := _naar(_punt["vlam"], 0 if r in [0, 3] else 1)
		uit["vlam"].append([roundi(-q.x if r in [2, 3] else q.x), roundi(q.y)])
	return uit
