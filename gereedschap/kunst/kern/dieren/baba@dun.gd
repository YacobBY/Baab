# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba@fontein.gd"
## Baba na die golf door het raam (verhaal 7, hoofdstukje 2): drijfnat, en twee keer zo dun. Dezelfde natte Baba als baba@druipt, met zijn vacht tegen zijn lijf geplakt; alleen zijn kop is nog zo groot als anders.
##   schudt (A en B)   hij schudt een poot uit
const DUN := 0.54
func _met_ketel() -> bool: return false

func gegevens() -> Dictionary:
	var g := super()
	for h: String in ["schudtA", "schudtB"]: g["eigen"][h] = Gasten.pose_van("rust").merged({"oor": "hang", "oog": 1}, true)
	g["ook"]["schudt"] = "schudtA"
	return g

func houdingen() -> Array: return HEEFT + ["schudtA", "schudtB"]

func _stand() -> Dictionary:
	var s := super()
	var b: Vector3 = s["borst"]
	if not str(p["naam"]).begins_with("loop"): s["arm"] = [[b + Vector3(0.8, -2.8, -4.2), b + Vector3(1.8, -7.2, -5.2)], [b + Vector3(0.8, -3.0, 4.2), b + Vector3(1.8, -7.4, 5.2)]]
	if str(p["naam"]).begins_with("schudt"): s["arm"][0] = [b + Vector3(3.6, -0.6, -4.8), b + (Vector3(7.8, 1.8, -7.4) if str(p["naam"]).ends_with("A") else Vector3(8.2, -1.6, -6.0))]
	s["staartdik"] = 0.8
	return s

func model() -> void:
	super()
	for v: Dictionary in _vorm:
		var g := str(v["g"])
		if g.begins_with("poot") or g in ["lijf", "schort", "strik"]:
			for k: String in ["ra", "rb"]: if v.has(k): v[k] *= DUN
			if v.has("r"): v["r"] = (v["r"] as Vector3) * Vector3(DUN, 0.96, DUN) if g == "lijf" else (v["r"] as Vector3) * (DUN + 0.16)
