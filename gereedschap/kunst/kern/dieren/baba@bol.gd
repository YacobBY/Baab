# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba.gd"
## Baba, net uit het warme luikje (verhaal 7, hoofdstukje 2): droog, en zo rond als een bal, met al zijn haren rechtop. Zijn schort zit als een lapje op zijn buik.
##   pof (A en B)   hij bolt op: eerst half, en dan helemaal;  loop  hij waggelt;  bord · bord_praat (A en B)  hij houdt zijn nieuwe bordje vast (leeg hout; het midden staat bij `anker` als `bord`)
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "loopA", "loopM", "loopB", "pofA", "pofB", "bord", "bord_praatA", "bord_praatB"]

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"pofA": {"oog": 4}, "pofB": {"oog": 4, "mond": 1}, "bord": {"mond": 1, "oor": "perk"}, "bord_praatA": {"mond": 3, "oor": "perk"}, "bord_praatB": {"oor": "perk"}}
	g["ook"] = {"pof": "pofB"}
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT

func _stand() -> Dictionary:
	var s := super()
	var naam := str(p["naam"])
	var r := 0.72 if naam == "pofA" else 1.0
	s["bolr"] = r
	s["heup"] = Vector3(-0.8, 7.6, 0)
	s["kop"] = Vector3(2.4, 20.4 + r * 3.4, 0) + ((s["kop"] as Vector3) - Vector3(1.0, 23.4, 0))
	var b := Vector3(0, 13.0, 0)
	var praat := naam.ends_with("praatA") and not naam.begins_with("bord")
	s["arm"] = [[b + Vector3(2.0, 2.0, -9.0 * r), b + Vector3(3.4, 3.4, -12.6 * r)], [b + Vector3(2.0, 2.0, 9.0 * r), b + Vector3(3.4, 3.0 + (3.0 if praat else 0.0), 12.6 * r)]]
	if naam.begins_with("bord"): s["arm"] = [[b + Vector3(8.6, 0.6, -6.6), b + Vector3(11.4, 0.4, -4.4)], [b + Vector3(8.6, 0.4, 6.6), b + Vector3(11.4, 0.0, 4.4)]]
	s["staart"] = [Vector3(-8.0, 9.0, 0), Vector3(-12.0, 9.4, 0.8), Vector3(-15.4, 12.6, 1.4), Vector3(-15.8, 17.6, 1.4), Vector3(-18.0, 21.6, 2.2)]
	s["staartdik"] = 3.4 * r
	return s

func _lijf() -> void:
	var r: float = S["bolr"]
	_T = Transform3D(Basis.IDENTITY, Vector3(-0.4, 12.6, 0))
	_bol(Vector3.ZERO, Vector3(10.4, 10.2, 10.8) * r, C["b"], "lijf")
	_kleur(Vector3(8.6 * r, 5.0 * r, 0), Vector3(4.6, 5.0, 4.4), C["l"], "lijf")
	for i in 46:                                               # plukjes, de hele bal rond
		var y := 1.0 - 2.0 * (i + 0.5) / 46.0
		var h := i * 2.39996
		var n := Vector3(cos(h) * sqrt(1.0 - y * y), y, sin(h) * sqrt(1.0 - y * y))
		if n.y < -0.8 or (n.x > 0.72 and n.y < 0.5): continue
		_staf(n * 9.4 * r, n * 13.0 * r + Vector3(0, 0.6, 0), 1.7, 0.2, C["b"] if i % 3 else C["d"], "lijf", 1.0)
	_wijs("rug", Vector3(-4.0, 10.0, 0))
	_T = Transform3D.IDENTITY

func _schort() -> void:
	var r: float = S["bolr"]
	_T = Transform3D(Basis.IDENTITY, Vector3(-0.4, 12.6, 0))
	_blad(Vector3(9.6 * r, -2.6, 0), Vector3(-0.28, -1, 0), Vector3(0, 0, 1), Vector3(5.0, 4.8, 1.4), SCHORT, "schort")
	for q: Array in [[Vector3(10.8 * r, 0.6, -1.6), 0.8, VERF[1]], [Vector3(10.8 * r, -4.4, 1.8), 0.8, VERF[2]]]: _kleur(q[0], Vector3(2.4, q[1], q[1]), q[2], "schort")
	_T = Transform3D.IDENTITY

func _kop(t: Transform3D) -> void:
	super(t)
	_T = t
	for i in 12:                                               # en om zijn wangen
		var h := -0.5 + i * 0.38
		for kant: float in [-1.0, 1.0]:
			if i > 8: continue
			_staf(Vector3(-0.6, 3.6 - i * 1.0, kant * (5.0 + sin(i * 0.4) * 0.8)), Vector3(-1.4, 4.6 - i * 1.1 + h * 0.2, kant * 8.6), 1.1, 0.2, C["b"] if i % 2 else C["d"], "kop", 0.8)

func _vast() -> void:
	super()
	if not str(p["naam"]).begins_with("bord"): return
	_T = Transform3D(Basis(Vector3.UP, PI / 4.0 + 0.30) * Basis(Vector3.RIGHT, -0.36), (_hand(2) + _hand(3)) * 0.5 + Vector3(1.6, 1.4, 0))
	_doos(Vector3.ZERO, Vector3(6.6, 4.4, 0.7), HOUT[1], "lijst", 0.6)
	_doos(Vector3(0, 0, 0.5), Vector3(5.6, 3.4, 0.6), HOUT[0], "bordje", 0.4)
	_wijs("bord", Vector3(0, 0, 1.0))
	_T = Transform3D.IDENTITY

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	if naam.begins_with("bord"):
		uit["bord"] = []
		_bouw(naam)
		for rot in 4:
			var q := _naar(_punt["bord"], 1 if rot in [1, 2] else 0)
			uit["bord"].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	return uit
