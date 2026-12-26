# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/spul4.png + .json: wat er uit de leeszaal (verhaal 3) in de tas komt, en wat er over het beeld heen vliegt. Je vraagt het als Platen.plaat("spul", "tas/deksel").
##   tas/deksel        28 x 28: het deksel van de koektrommel. Er staat nee op, in goud
##   tas/leeuwenbord   28 x 28: het bord van de leeuw, met het vraagteken: het andere woord is op deze maat niet te lezen
##   koekje  dadel  belletje      klein, het midden op (0, 0): wat de leeuw uitdeelt, en zijn ronde mondje als het naar het leitje zweeft
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const R := preload("res://plekken/leeszaal/rijen.gd")

const MATEN := {"tas/deksel": [28, 28], "tas/leeuwenbord": [28, 28], "koekje": [14, 14], "dadel": [14, 12], "belletje": [18, 20]}
const LETTER: Array = [Color("#FFF6C4"), Color("#FFE07A"), Color("#F7B93C"), Color("#DB8E2C"), Color("#A9652B")]      ## een letter die wakker is
const BORD := Color("#4A3634")
## Laam en Alif, elk in een streek (spel/kern/letters.json, laamalif_los: x naar rechts, y omhoog, in letterhonderdsten).
const LAAMALIF := [[[117, 166], [113, 132], [112, 106], [109, 78], [97, 52], [67, 17], [53, 14]], [[13, 160], [24, 138], [53, 117], [80, 82], [106, 42], [100, 20]]]

static func _letter(t: Penseel, m: Vector2, s: float, dik: float) -> void:
	for ronde: int in 2:                                       # eerst een donker randje, dan het goud
		for l: Array in LAAMALIF:
			var p := l.map(func(q: Array) -> Array: return [m.x + (q[0] - 65.0) * s, m.y - (q[1] - 90.0) * s + (0.8 if ronde == 0 else 0.0)])
			t.st(p, dik, [LETTER[4]] if ronde == 0 else [LETTER[1]], {"glad": true, "lijn": false})

static func tas_deksel(t: Penseel) -> void:
	t.ov(14, 4.0, 3.0, 2.6, R.GOUD, {"toon": 2, "bol": true})
	t.bk(2.4, 6.6, 25.6, 25.4, R.ROOD, {"toon": 3, "rond": 3.4})
	t.ov(14, 7.4, 11.4, 2.4, R.ROOD, {"toon": 2, "lijn": false})
	t.bk(21.4, 9.6, 23.0, 22.4, R.ROOD, {"toon": 1, "op": true, "glad": true, "lijn": false})
	t.bk(2.6, 22.8, 25.4, 24.2, R.GOUD, {"toon": 3, "op": true, "glad": true, "lijn": false})
	t.bk(6.6, 8.8, 20.4, 22.0, [BORD], {"glad": true})
	_letter(t, Vector2(13.6, 15.4), 0.072, 1.7)

static func tas_leeuwenbord(t: Penseel) -> void:
	for x: float in [7.6, 18.2]: t.bk(x, 1.6, x + 2.4, 6.0, R.GOUD, {"toon": 2})
	t.bk(1.6, 5.4, 26.4, 24.6, R.LAK, {"toon": 4, "rond": 2.0})
	t.bk(4.4, 8.2, 23.6, 21.8, [BORD], {"glad": true})
	for q: Array in [[2.6, 6.4], [24.0, 6.4], [2.6, 22.2], [24.0, 22.2]]: t.bk(q[0], q[1], q[0] + 1.4, q[1] + 1.4, R.GOUD, {"toon": 1, "glad": true, "lijn": false})
	# het Arabische vraagteken: het kijkt de andere kant op dan dat van ons
	for ronde: int in 2:
		var o := 0.8 if ronde == 0 else 0.0
		t.st([[16.8, 12.4 + o], [15.6, 10.4 + o], [13.2, 10.0 + o], [11.4, 11.8 + o], [11.8, 13.8 + o], [13.6, 15.2 + o], [13.8, 16.4 + o]], 1.8, [LETTER[4]] if ronde == 0 else [LETTER[1]], {"glad": true, "lijn": false})
		t.ov(13.8, 19.2 + o, 1.2, 1.2, [LETTER[4]] if ronde == 0 else [LETTER[1]], {"glad": true, "lijn": false})

static func koekje(t: Penseel) -> void:
	t.ov(7, 7, 5.6, 5.2, R.KAFT, {"toon": 2, "bol": true})
	for q: Array in [[4.6, 5.4], [8.4, 4.4], [9.6, 8.2], [6.2, 9.2]]: t.ov(q[0], q[1], 1.1, 1.0, R.NOOT, {"toon": 6, "glad": true, "lijn": false})

static func dadel(t: Penseel) -> void:
	t.ov(7, 6.4, 5.2, 3.4, R.KERS, {"toon": 4, "bol": true, "hoek": -18})
	t.st([[3.6, 7.6], [2.2, 8.6]], 1.4, R.HOUT, {"toon": 2, "glad": true})

## Het mondje van de leeuw als hij sst zegt: rond, met een gat erin. Het wordt het rondje boven de letter.
static func belletje(t: Penseel) -> void:
	t.ring(9, 10, 6.4, 7.4, 2.4, LETTER, {"toon": 1})
	t.ring(9, 10, 6.0, 7.0, 0.9, [LETTER[0]], {"van": -80, "tot": 20, "op": true, "glad": true, "lijn": false})

static func bak(uit: String) -> void:
	var platen := {}
	var hier = load("res://onderdelen/spul4.gd")
	for n: String in MATEN:
		var t := Penseel.new(MATEN[n][0], MATEN[n][1])
		hier.call(n.replace("/", "_"), t)
		platen[n] = Art.Plaat.new(t.klaar(), -MATEN[n][0] / 2, -MATEN[n][1] / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/spul4.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spul4.json", {"platen": at[1]})
