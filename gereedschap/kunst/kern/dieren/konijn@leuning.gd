# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/konijn_rond.gd"
## Jij, van de lange leuning af (verhaal 7, hoofdstukje 5): rechtop op je billen, met je poten in de lucht en je oren in de wind. kijkt 0 = omlaag naar rechts, 3 = omlaag naar links; (0, 0) = de leuning, onder je billen.
##   rust  je zit bovenaan;  roetsj (A en B)  daar ga je. Schuif het dier zelf langs de leuning
const Zet := preload("res://kern/dieren/_zet.gd")
const HEEFT := ["rust", "knipper", "roetsjA", "roetsjB"]

func gegevens() -> Dictionary: return {"kleuren": load("res://kern/gasten.gd").palet("konijn", ""), "loop": [1.3, 0.2, 3.8], "staat": "twee", "eigen": {}, "plek": "kade", "alleen_voor": HEEFT,
	"ook": {"roetsj": "roetsjA", "roetsj_praatA": "roetsjA", "roetsj_praatB": "roetsjB", "praatA": "rust", "praatB": "rust"}}
func houdingen() -> Array: return HEEFT

func houding(naam: String) -> Dictionary:
	var kort := naam.trim_suffix("/")
	var q := super("zit").merged({"oog": 3 if kort == "knipper" else 0}, true)
	naam_ = kort
	if kort.begins_with("roetsj"): q.merge({"oor": "wind", "mond": 3 if kort.ends_with("A") else 1}, true)
	return q

func _arm(i: int, borst: Vector3, Y: Vector3, k: Color) -> void:
	if naam_.begins_with("roetsj"):
		var kant := -1.0 if i == 0 else 1.0
		var hop := 1.0 if naam_.ends_with("A") == (i == 0) else -0.6
		h_["hand"][i] = [borst + Vector3(0.6, 1.4, kant * 6.6), borst + Vector3(1.0, 7.4 + hop, kant * 8.8)]
	super(i, borst, Y, k)

func model() -> void:
	super()
	if naam_.begins_with("roetsj"): Zet.om(self, Transform3D(Basis(Vector3.BACK, 0.20 if naam_.ends_with("A") else 0.14), Vector3(0.6, 0.6, 0)))
