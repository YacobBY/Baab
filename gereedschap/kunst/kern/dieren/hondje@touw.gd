# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/hondje.gd"
## Het hondje van Nabil met het eind van het touw in zijn bek (verhaal 7, hoofdstukje 1): het trekt mee. Het touw steekt 14 uit, de kant op die hij op kijkt; waar het verder gaat staat bij `anker` als `touw`.
##   rust  hij houdt het vast, en kwispelt;  trekt (A en B)  achterover, met zijn poten schrap;  zit
const DIT := ["rust", "knipper", "kwispeltA", "kwispeltB", "trektA", "trektB", "zit"]
const TOUW := Color("#E3C084")

func gegevens() -> Dictionary:
	var g := super()
	g["ook"] = {"trekt": "trektA", "kwispelt": "kwispeltA", "blijA": "kwispeltA", "blijB": "kwispeltB", "kijk": "rust"}
	return g

func houdingen() -> Array: return DIT

func houding(naam: String) -> Dictionary:
	var q := super(naam)
	naam_ = naam
	if naam.begins_with("trekt"): q = Gasten.pose_van("sip").merged({"mond": 0, "oog": 1 if naam == "trektA" else 3, "oor": "hang", "hy": -1}, true)
	return q

func model() -> void:
	super()
	var trekt := naam_.begins_with("trekt")
	if trekt: Zet.om(self, Transform3D(Basis(Vector3.BACK, 0.16 if naam_ == "trektA" else 0.24), Vector3(-1.0 if naam_ == "trektA" else -2.6, -0.4, 0)))
	_T = Transform3D.IDENTITY
	var m: Vector3 = _punt["neus"] + Vector3(-1.4, -3.4, 0)
	_staf(m + Vector3(0, 0.2, -4.4), m + Vector3(0, 0, 4.4), 1.05, 1.05, TOUW, "touwtje")
	var eind := m + Vector3(14.0, 5.0 if trekt else -1.0, -8.0)
	var was := m + Vector3(0, 0, -3.6)
	for i in 8:                                                  # het hangt door, tenzij hij trekt
		var u := (i + 1) / 8.0
		var nu := (m + Vector3(0, 0, -3.6)).lerp(eind, u) - Vector3(0, sin(u * PI) * (1.0 if trekt else 5.0), 0)
		_staf(was, nu, 0.95, 0.95, TOUW if i % 2 else Color("#C79E62"), "touwtje", 0.0)
		was = nu
	_wijs("touw", eind)

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	_bouw(naam)
	uit["touw"] = []
	for rot in 4:
		var q := _naar(_punt["touw"], 1 if rot in [1, 2] else 0)
		uit["touw"].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	return uit
