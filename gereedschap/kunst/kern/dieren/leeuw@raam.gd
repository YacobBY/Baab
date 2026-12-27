# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/leeuw.gd"
## Alleen de kop van de leeuw, achter het raam van de werkplaats (verhaal 7, hoofdstukje 5): zijn manen vullen het. (0, 0) = midden op de vensterbank; wat eronder zit is al weg. Recht van voren.
##   rust · knipper · kijk · praat · blij (A en B, en blij_praat)  ;  knikt (A en B);  zakt1 · zakt2  en dan is hij weg
const RAAM := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "blij_praatA", "blij_praatB", "knikA", "knikB", "zakt1", "zakt2"]

func _init() -> void:
	groot = 0.84
	_verweg = true

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"blij_praatA": g["eigen"]["blij_praatA"], "blij_praatB": g["eigen"]["blij_praatB"], "knikA": {"oog": 1}, "knikB": {"oog": 3}, "zakt1": {"oog": 1}, "zakt2": {"oog": 1}}
	g["ook"] = {"knik": "knikA", "knikt": "knikA", "kijk_praatA": "praatA", "kijk_praatB": "praatB"}
	g["alleen_voor"] = RAAM
	return g

func houdingen_van(_eigen: Dictionary) -> Array: return RAAM
func houdingen() -> Array: return RAAM
func _achter_de_rand(_deel: String) -> bool: return true

func _stand() -> Dictionary:
	var s := super()
	_lijf = Transform3D(Basis(Vector3.UP, -RECHT), Vector3(0, {"zakt1": -38.0, "zakt2": -54.0}.get(_naam, -21.0), 0))
	if _naam == "knikB": s["knik"] += 0.24; s["kop"] += Vector3(0, -1.6, 0)
	return s
