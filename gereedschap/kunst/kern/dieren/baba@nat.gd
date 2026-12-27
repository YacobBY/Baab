# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba@zwem.gd"
## Baba in zijn zwembroek, helemaal nat: zijn vacht is donker en plat, zijn oren hangen, en het druipt. (Dana sprong vlak voor hem.) "O. Het valt mee."
const DRUP := Color("#A9DDEA")

func gegevens() -> Dictionary:
	var g := super()
	g["kleuren"] = {"b": Color("#CF8850"), "d": Color("#AC673B"), "e": Color("#DDA592"), "l": Color("#EAD3B6")}
	for n: String in ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB"]: g["eigen"][n] = Gasten.pose_van(n).merged({"oor": "hang"}, true)
	return g

func _vast() -> void:
	super()
	var b: Vector3 = S["borst"]
	for q: Array in [[1.8, -9.4, 6.6], [3.0, 5.4, 8.6], [-1.0, -4.0, 9.6], [1.4, -14.6, 5.2], [-2.0, -10.6, -8.0], [2.2, -5.0, -9.2]]:
		var m := b + Vector3(q[0], q[1], q[2])
		if m.y > 1.0: _staf(m, m + Vector3(0, 1.5, 0), 0.95, 0.3, DRUP, "drup%d" % int(q[1] * 10.0 + q[2]))
