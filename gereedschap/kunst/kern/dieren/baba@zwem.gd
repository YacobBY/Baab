# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba.gd"
## Baba in zijn zwembroek met strepen, met twee zwembandjes om (verhaal 4, hoofdstukje 4). De broek is die van de waslijn (plekken/strand/waslijn.gd). Zo praat, loopt en zit hij.
##   dicht      hij staat met zijn ogen dicht: hij is al bijna bij de zee        teen      een teen vooruit, en zijn schouders omhoog
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "wijs", "wuifA", "wuifB", "sip", "schrikA", "schrikB", "zit", "dicht", "teen"]
const BROEK := Color("#3F97A2")
const STREEP := Color("#F4F4E6")
const BANDJE := [Color("#F58A5C"), Color("#FFE3A6")]

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"dicht": {"oog": 3, "oor": "vooruit"}, "teen": {"oog": 3, "oor": "hang", "mond": 2}}
	g["ook"] = {}
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT

func _stand() -> Dictionary:
	var s := super()
	if str(p["naam"]) == "teen":
		s["voet"] = [Vector3(5.4, 1.8, -2.6), Vector3(-0.2, 0, 2.7)]
		s["arm"] = [[Vector3(0.6, 14.6, -6.8), Vector3(3.2, 17.0, -8.4)], [Vector3(0.6, 14.4, 6.8), Vector3(3.2, 16.6, 8.4)]]
		s["borst"] += Vector3(-0.8, 0, 0)
		s["kop"] += Vector3(-1.2, -0.6, 0)
	return s

## In plaats van zijn schort.
func _schort() -> void:
	_T = Transform3D.IDENTITY
	var h: Vector3 = S["heup"]
	_bol(h + Vector3(0.3, 0.1, 0), Vector3(4.6, 3.5, 4.6), BROEK, "broek", 0.8)
	for kant: float in [-1.0, 1.0]:
		var voet: Vector3 = S["voet"][0 if kant < 0.0 else 1]
		var van := h + Vector3(0.4, -1.2, kant * 2.2)
		_staf(van, van.lerp(voet + Vector3(0, 1.6, 0), 0.55), 3.1, 3.0, BROEK, "broek", 0.8)
	for i in 5: _kleur(h + Vector3(0, -2.0, -5.0 + i * 2.5), Vector3(12, 12, 0.55), STREEP, "broek")
	_kleur(h + Vector3(0, 3.0, 0), Vector3(9, 0.9, 9), STREEP, "broek")

## De bandjes, om zijn bovenarmen: opgeblazen, met een lichte baan.
func _vast() -> void:
	_T = Transform3D.IDENTITY
	for i in 2:
		var kant := -1.0 if i == 0 else 1.0
		var arm: Array = S["arm"][i]
		var schouder: Vector3 = (S["borst"] as Vector3) + Vector3(0.2, 0.9, kant * 2.9)
		var langs := ((arm[0] as Vector3) - schouder).normalized()
		var m := schouder.lerp(arm[0], 0.72)
		var g := "band%d" % i
		_blad(m, langs, langs.cross(Vector3(0.3, 0.2, 1.0)).normalized(), Vector3(2.1, 3.3, 3.3), BANDJE[0], g, 0.3)
		_T = Transform3D(_vlak(langs, langs.cross(Vector3(0.3, 0.2, 1.0)).normalized()), m)
		_kleur(Vector3.ZERO, Vector3(0.6, 9, 9), BANDJE[1], g)
		_T = Transform3D.IDENTITY
