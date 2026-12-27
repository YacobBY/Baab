# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/bootjes.gd"
## De twee zeilbootjes bij de goudsmid (verhaal 5, hoofdstukje 3), in een eigen vel: spel/beeld/bootjes13.png + .json. Hetzelfde bootje als in bootjes.gd, met wat er nu aan dek ligt.
##   boot/spons#0..3       een emmertje met een grote spons eruit (Chaa)
##   boot/trapje#0..3      een laddertje, dwars over het boord (Djiem)
const LADING13 := ["spons", "trapje"]
const SPONS := [Color("#FFF0AE"), Color("#FBD97C"), Color("#EDBB58"), Color("#CF9549"), Color("#A87343")]

static func bak(uit: String) -> void:
	var platen := {}
	for l: String in LADING13: for k in 4:
		platen["boot/%s#%d" % [l, k]] = boot(l, k, {"laad": func(t: Penseel) -> void: if l == "spons": _emmer13(t), "voor": func(t: Penseel) -> void: if l == "trapje": _ladder13(t)})
	var at := Teken.atlas(platen, 500)
	Teken.bewaar(at[0], uit + "/bootjes13.png")
	load("res://kern/bak.gd")._schrijf(uit + "/bootjes13.json", {"platen": at[1]})

static func _emmer13(t: Penseel) -> void:
	t.vh(_ps([[-10, 17], [-9, 25.6], [-4, 27], [3, 26.4], [9, 27.4], [10, 17]]), SPONS, {"toon": 1})
	for q: Array in [[-6, 23, 1.1], [-1, 20.6, 0.9], [4, 23.6, 1.2], [1, 25, 0.8], [7, 21, 0.9]]: t.ov(_p(q[0], 0)[0], _p(0, q[1])[1], q[2], q[2], SPONS, {"toon": 3, "glad": true, "op": true, "lijn": false})
	t.vh(_ps([[-11, 18.6], [11, 18.6], [9, 6], [-9, 6]]), Palet.BLAUW, {"toon": 2})
	t.st(_ps([[-11.4, 18.4], [11.4, 18.4]]), 2.0, Palet.BLAUW, {"toon": 1})

## Van de achtersteven tot over de boeg: zo zie je de sporten, en blijft het zeil vrij.
static func _ladder13(t: Penseel) -> void:
	for y: float in [17.0, 23.6]: t.st(_ps([[-29, y + 1.4], [25, y - 1.0]]), 2.2, Palet.HOUT, {"toon": 1 if y > 20.0 else 2})
	for i in 7:
		var x := -26.0 + i * 8.0
		t.st(_ps([[x, 17.8 - i * 0.3], [x, 24.2 - i * 0.3]]), 1.9, Palet.HOUT, {"toon": 1, "lijn": false})
