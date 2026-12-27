# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/spul19.png + .json: het briefje uit de toren na de nacht van verhaal 6. De middelste letter was al wakker, en nu ook de laatste: het vogeltje. De eerste slaapt nog.
##   briefje_hamza       92 x 68, van dichtbij. Past precies op briefje_waaw (spul2)
##   tas/briefje_hamza   28 x 28, in de tas
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Spullen := preload("res://beeld1/spullen.gd")
const Dakspul := preload("res://beeld1/dakspul.gd")
const Tuinspul := preload("res://beeld1/tuinspul.gd")

const MATEN := {"briefje_hamza": [92, 68], "tas/briefje_hamza": [28, 28]}
const VOGELTJE := [3, 4]               ## deze lijnen van Dakspul.LIJNEN zijn het vogeltje: zijn haakje en zijn streepje

static func briefje_hamza(t: Penseel) -> void:
	Tuinspul.briefje_waaw(t)
	var lijnen := VOGELTJE.map(func(i: int) -> Array: return Dakspul.LIJNEN[i].map(func(q: Array) -> Array: return [13.0 + q[0] * 0.37, 21.0 + q[1] * 0.37]))
	for q: Array in [[8.0, Color("#FFF3BE")], [5.6, Color("#FFE27F")]]: for l: Array in lijnen: t.slinger(l, q[0], [q[1]], {"lijn": false, "glad": true, "op": true})
	for l: Array in lijnen: t.slinger(l, 4.2, Tuinspul.GOUD, {"toon": 2})
	for l: Array in lijnen: t.slinger(l.map(func(q: Array) -> Array: return [q[0] + 0.5, q[1] - 0.7]), 1.2, [Tuinspul.GOUD[0]], {"op": true, "glad": true})

static func tas_briefje_hamza(t: Penseel) -> void:
	Tuinspul.tas_briefje_waaw(t)
	var van := func(i: int, j: int) -> bool: return j >= 0 and j < Spullen.INKT_KLEIN.size() and i >= 0 and i < 4 and j >= 2 and j <= 6 and Spullen.INKT_KLEIN[j][i] == "#"
	for j in range(1, 8): for i in range(-1, 5):
		if van.call(i, j) or i > 3: continue
		if [[1, 0], [-1, 0], [0, 1], [0, -1]].any(func(q: Array) -> bool: return van.call(i + q[0], j + q[1])) and t._haal(4 + i, 9 + j) != null: t._stip(4 + i, 9 + j, Tuinspul.GOUD[1])
	for j in range(2, 7): for i in 4: if van.call(i, j): t._stip(4 + i, 9 + j, Tuinspul.GOUD[3])

static func bak(uit: String) -> void:
	var platen := {}
	var hier = load("res://onderdelen/spul19.gd")
	for n: String in MATEN:
		var t := Penseel.new(MATEN[n][0], MATEN[n][1])
		hier.call(n.replace("/", "_"), t)
		platen[n] = Art.Plaat.new(t.klaar(), -MATEN[n][0] / 2, -MATEN[n][1] / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/spul19.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spul19.json", {"platen": at[1]})
