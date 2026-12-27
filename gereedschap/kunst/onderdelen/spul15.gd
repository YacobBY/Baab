# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/spul15.png + .json: wat er van de zeepoort (verhaal 6) in de tas gaat. Je vraagt het als Platen.plaat("spul", "tas/honingpot").
##   tas/honingpot   28 x 28: het aarden potje van Nabil, vol honing, met zijn deksel er scheef op
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const R := preload("res://plekken/zeepoort/rijen.gd")

const MATEN := {"tas/honingpot": [28, 28]}

static func tas_honingpot(t: Penseel) -> void:
	t.ov(14, 17.4, 10.6, 8.8, R.KLEI, {"toon": 3, "bol": true})
	t.bk(6, 8, 22, 12, R.KLEI, {"toon": 2, "rond": 1})
	t.ov(14, 8.4, 6.8, 1.8, R.HONING, {"toon": 1})
	t.st([[9, 9], [9, 14.6]], 2.8, R.HONING, {"toon": 2})
	t.st([[17.6, 9], [17.6, 12]], 2.4, R.HONING, {"toon": 2})
	t.vh([[8, 6.6], [10, 3.4], [20, 1.8], [23, 4.4]], R.KLEI, {"toon": 1})
	t.ov(14.6, 1.9, 2.0, 1.5, R.KLEI, {"toon": 2})

static func bak(uit: String) -> void:
	var platen := {}
	var hier = load("res://onderdelen/spul15.gd")
	for n: String in MATEN:
		var t := Penseel.new(MATEN[n][0], MATEN[n][1])
		hier.call(n.replace("/", "_"), t)
		platen[n] = Art.Plaat.new(t.klaar(), -MATEN[n][0] / 2, -MATEN[n][1] / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/spul15.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spul15.json", {"platen": at[1]})
