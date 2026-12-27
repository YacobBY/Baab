# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/konijn_rond.gd"
## Jij, met de spons in je poot (verhaal 5, hoofdstukje 3): om het streepje van het bord en het zand van de bril te vegen. Verder is het hetzelfde konijn als beeld/dieren/konijn.
##   veegt (A en B)   hoog, langs een bord of een bril: op je achterpoten, met schuim aan de spons
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wijs", "juichA", "juichB", "loopA", "loopM", "loopB", "zit", "veegtA", "veegtB"]
const SPONS := Color("#F7CB55")
const SPONS_D := Color("#D79A35")
const SCHUIM := Color("#F4FBFF")

func gegevens() -> Dictionary: return {"kleuren": load("res://kern/gasten.gd").palet("konijn", ""), "loop": [1.3, 0.2, 3.8], "staat": "twee", "eigen": {}, "ook": {"veegt": "veegtA"}, "plek": "kade"}
func houdingen() -> Array: return HEEFT

func houding(naam: String) -> Dictionary:
	var q := super(naam)
	if naam_.begins_with("veegt"): q = Gasten.pose_van("wijs", "konijn").merged({"hy": 1}, true)
	return q

func _arm(i: int, borst: Vector3, Y: Vector3, k: Color) -> void:
	var rechts := i == (1 if achter else 0)                    # de spons zit in de poot die je ziet uitsteken
	if rechts and naam_.begins_with("veegt"):
		var z := -1.0 if i == 0 else 1.0
		h_["hand"][i] = [borst + Vector3(4.6, 2.4, z * 5.2), borst + (Vector3(9.6, 8.6, z * 5.4) if naam_ == "veegtA" else Vector3(10.8, 4.0, z * 3.0))]
	super(i, borst, Y, k)
	if not rechts: return
	var h: Vector3 = h_["hand"][i][1]
	var r := (h - (h_["hand"][i][0] as Vector3)).normalized()
	var m := h + r * 2.6 + Vector3(0.4, 0.6 if h.y < 3.0 else 0.2, 0)
	m.y = maxf(m.y, 2.6)
	_doos(m, Vector3(2.0, 1.9, 2.9), SPONS, "spons", 0.9)
	for q: Array in [[1.6, 0.9, 1.2], [1.6, -0.6, -1.0], [0.4, 1.8, -0.6], [1.6, 0.6, -1.8], [-0.4, 1.6, 1.6]]: _kleur(m + Vector3(q[0], q[1], q[2]), Vector3(0.8, 0.55, 0.55), SPONS_D, "spons")
	if naam_.begins_with("veegt"): for q: Array in [[1.8, 1.6, -2.2, 1.3], [2.2, -1.2, 1.8, 1.1], [2.4, 0.6, 2.6, 0.9]]: _bol(m + Vector3(q[0], q[1], q[2]), Vector3.ONE * q[3], SCHUIM, "schuim", 0.4)
