# SPDX-License-Identifier: GPL-3.0-or-later
class_name Ovenwenk
extends Node2D
## Het ruitje van de oven in de bakkerij gloeit zacht: hier kun je letterbroden bakken (kern/regie/bakken.gd). Zo ziet een kind dat het kan, als hoofdstukje 24 al eens uit is.
##   Ovenwenk.zet(r, true)      in de functie van de plek, elke keer; false = weg

const NAAM := "ovenwenk"
const Z := 2991                          ## net boven het donker van de avond (Ovenlicht), onder de letters op de borden
const RINGEN := [[34.0, 0.08], [27.0, 0.11], [20.0, 0.15]]      ## kunstpixels, en hoe sterk
const WARM := Color(1.0, 0.86, 0.42)

var _vuur := Vector2(37, 194)
var _t := 0.0

static func zet(r: Regie, ja: bool) -> void:
	if not r.op_plek(): return
	var o: Node = r.wereld.toneel().get_node_or_null(NAAM)
	if not ja and o != null: o.free()
	if not ja or o != null: return
	var w := Ovenwenk.new()
	w.name = NAAM
	w.z_index = Z
	var v: Array = Platen.punten(str(r.wereld.plek.get("id", ""))).get("vuur", [37, 194])
	w._vuur = Vector2(v[0], v[1])
	r.wereld.toneel().add_child(w)

func _process(dt: float) -> void:
	_t += dt
	if not Hoofd.rust: queue_redraw()

## Drie ringen van pixels, die zacht ademen.
func _draw() -> void:
	var adem := 1.0 if Hoofd.rust else 0.72 + 0.28 * sin(_t * 2.6)
	for q: Array in RINGEN:
		var y := -int(q[0])
		while y < int(q[0]):
			var half := roundf(sqrt(q[0] * q[0] - (y + 1.0) * (y + 1.0)) * 0.5) * 2.0
			draw_rect(Rect2(_vuur + Vector2(-half, y), Vector2(half * 2.0, 2.0)), Color(WARM, q[1] * adem))
			y += 2
