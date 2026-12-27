# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana@handdoeken.gd"
## Rana bij de mast (verhaal 6, hoofdstukje 1): op haar achterpoten, met een touw in haar poten dat recht omhoog gaat. Zo hijst ze het zeil. Zet haar vlak naast de mast; het touw hangt voor haar, en is 44 hoog.
##   hijst (A en B)   trekken: hoog pakken, en omlaag;  klaar  ze houdt het vast, en kijkt omhoog;  praten kan ook
const TOUW := Color("#E3C084")
const TOUW_D := Color("#A97C46")

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"hijstA": {"oor": "vooruit"}, "hijstB": {"oor": "vooruit", "oog": 1, "mond": 1}, "klaar": {"oor": "perk", "mond": 1}}
	g["ook"] = {"hijst": "hijstA"}
	g["los"] = {}
	return g

func houdingen() -> Array: return ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "hijstA", "hijstB", "klaar"]

func _stand() -> Dictionary:
	var s := super()
	var naam := str(p["naam"])
	var b: Vector3 = s["borst"]
	var hoog: float = {"hijstA": 9.6, "hijstB": -1.4, "klaar": 4.0}.get(naam, 2.0)
	if naam == "hijstB":
		s["heup"] += Vector3(-0.8, -1.4, 0)
		s["borst"] += Vector3(-1.2, -1.6, 0)
		s["kop"] += Vector3(-1.4, -1.6, 0)
		b = s["borst"]
	if naam in ["hijstA", "klaar"]: s["knik"] = -0.20
	var x := 7.6
	s["poot"][2] = Vector3(x, b.y + hoog + 3.4, -5.2)
	s["poot"][3] = Vector3(x + 0.4, b.y + hoog, -4.0)
	s["knie"][2] = b + Vector3(3.4, hoog * 0.4 - 0.6, -5.0)
	s["knie"][3] = b + Vector3(3.0, hoog * 0.3 - 1.4, 5.0)
	return s

func _kleed() -> void:
	super()
	_vorm = _vorm.filter(func(v: Dictionary) -> bool: return not str(v["g"]).begins_with("doek") and v["g"] != "punt")
	_vlek = _vlek.filter(func(v: Array) -> bool: return not str(v[3]).begins_with("doek") and v[3] != "punt")
	_T = Transform3D.IDENTITY
	_staf(Vector3(8.8, 3.0, -5.4), Vector3(8.8, 41.0, -5.4), 0.75, 0.75, TOUW, "touw")
	for i in 12: _kleur(Vector3(8.8, 4.4 + i * 3.1, -5.4), Vector3(3, 0.4, 3), TOUW_D, "touw", Vector3(0.7, 0, 0))
	for i in 3: _staf(Vector3(8.8 - i * 1.4, 1.0, -4.6 + i * 1.0), Vector3(9.2 - i * 2.6, 0.9, -2.4 + i * 0.8), 0.8, 0.8, TOUW, "touw", 0.4)
