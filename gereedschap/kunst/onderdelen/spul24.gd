# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/spul24.png + .json: het briefje uit de toren als het raadsel af is (verhaal 7, hoofdstukje 4). Ook de eerste letter is nu wakker, en hij heeft zijn lichtje: Daad.
##   briefje_daad       92 x 68, van dichtbij. Past precies op briefje_hamza (spul19)
##   tas/briefje_daad   28 x 28, in de tas
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Spullen := preload("res://beeld1/spullen.gd")
const Dakspul := preload("res://beeld1/dakspul.gd")
const Tuinspul := preload("res://beeld1/tuinspul.gd")
const Vorig := preload("res://onderdelen/spul19.gd")

const MATEN := {"briefje_daad": [92, 68], "tas/briefje_daad": [28, 28]}
const ROMP := [0, 1]                   ## deze lijnen van Dakspul.LIJNEN zijn zijn lus en zijn tandje
const LICHTJE := Vector2(67.0, 14.0)

static func briefje_daad(t: Penseel) -> void:
	Vorig.briefje_hamza(t)
	var lijnen := ROMP.map(func(i: int) -> Array: return Dakspul.LIJNEN[i].map(func(q: Array) -> Array: return [13.0 + q[0] * 0.37, 21.0 + q[1] * 0.37]))
	for q: Array in [[8.0, Color("#FFF3BE")], [5.6, Color("#FFE27F")]]:
		for l: Array in lijnen: t.slinger(l, q[0], [q[1]], {"lijn": false, "glad": true, "op": true})
		t.ov(LICHTJE.x, LICHTJE.y, q[0] * 0.5 + 1.4, q[0] * 0.5 + 1.4, [q[1]], {"lijn": false, "glad": true, "op": true})
	for l: Array in lijnen: t.slinger(l, 4.2, Tuinspul.GOUD, {"toon": 2})
	for l: Array in lijnen: t.slinger(l.map(func(q: Array) -> Array: return [q[0] + 0.5, q[1] - 0.7]), 1.2, [Tuinspul.GOUD[0]], {"op": true, "glad": true})
	t.ov(LICHTJE.x, LICHTJE.y, 2.9, 2.9, Tuinspul.GOUD, {"toon": 1})
	# waar hij Waaw een hand geeft gaan ze in elkaar over
	t.slinger([[42.0, 35.06], [48.0, 35.06]], 2.6, [Tuinspul.GOUD[1]], {"op": true, "glad": true, "lijn": false})

static func tas_briefje_daad(t: Penseel) -> void:
	Vorig.tas_briefje_hamza(t)
	var van := func(i: int, j: int) -> bool: return j >= 0 and j < Spullen.INKT_KLEIN.size() and i > 9 and i < 20 and Spullen.INKT_KLEIN[j][i] == "#"
	for j in range(-1, 9): for i in range(9, 21):
		if van.call(i, j): continue
		if [[1, 0], [-1, 0], [0, 1], [0, -1]].any(func(q: Array) -> bool: return van.call(i + q[0], j + q[1])) and t._haal(4 + i, 9 + j) != null and i > 9: t._stip(4 + i, 9 + j, Tuinspul.GOUD[1])
	for j in range(0, 9): for i in range(10, 20): if van.call(i, j): t._stip(4 + i, 9 + j, Tuinspul.GOUD[3])
	for q: Array in [[19, 6], [20, 6], [19, 7], [20, 7]]: t._stip(q[0], q[1], Tuinspul.GOUD[2])

static func bak(uit: String) -> void:
	var platen := {}
	var hier = load("res://onderdelen/spul24.gd")
	for n: String in MATEN:
		var t := Penseel.new(MATEN[n][0], MATEN[n][1])
		hier.call(n.replace("/", "_"), t)
		platen[n] = Art.Plaat.new(t.klaar(), -MATEN[n][0] / 2, -MATEN[n][1] / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/spul24.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spul24.json", {"platen": at[1]})
