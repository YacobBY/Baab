# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/spul13.png + .json: wat er bij de goudsmid (verhaal 5, hoofdstukje 3) over het beeld heen komt, en wat er in de tas gaat. Je vraagt het als Platen.plaat("spul", "snuit/dh_0").
##   snuit/dh_rust              Stips snuit heel groot, van voren: haar mond is dicht (dezelfde als bij Thaa)
##   snuit/dh_0                 zo doe je Dhaal: het puntje van haar tong net tussen haar tanden
##   snuit/dh_1  snuit/dh_2     en ze zoemt: haar tong trilt, en er komen boogjes uit haar keel, naar twee kanten. Bij Thaa is het lucht uit haar mond: daar zijn het strepen
##   tas/spons  tas/goudverf    28 x 28
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Zeven := preload("res://onderdelen/spul7.gd")
const R := preload("res://plekken/goudsmid/rijen.gd")

const MATEN := {"snuit/dh_rust": [112, 104], "snuit/dh_0": [112, 104], "snuit/dh_1": [112, 104], "snuit/dh_2": [112, 104], "tas/spons": [28, 28], "tas/goudverf": [28, 28]}
const ZOEM: Array = [Color("#FFF7D2"), Color("#FFE08A"), Color("#E0A24C")]
const SPONS: Array = [Color("#FFF0AE"), Color("#FBD97C"), Color("#EDBB58"), Color("#CF9549"), Color("#A87343")]

static func snuit_dh_rust(t: Penseel) -> void: Zeven.snuit_th_rust(t)
static func snuit_dh_0(t: Penseel) -> void: Zeven.snuit_th_0(t)

## Aan elke kant drie boogjes, onder haar kin naar opzij: daar zit haar keel. k: 0 of 1, om de beurt, dan trillen ze.
static func _zoemt(t: Penseel, k: int) -> void:
	for s: int in [-1, 1]:
		for i in 3:
			var straal := 19.0 + i * 9.0 + k * 2.5
			var l: Array = []
			for j in 7:
				var h := deg_to_rad(-26.0 + j * 52.0 / 6.0)
				l.append([56.0 + s * straal * cos(h), 89.0 + straal * 0.72 * sin(h) + (1.0 if (i + k) % 2 else -1.0)])
			t.slinger(l, 4.6, [ZOEM[2]], {"glad": true, "lijn": false})
			t.slinger(l, 2.4, [ZOEM[0] if i < 2 else ZOEM[1]], {"glad": true, "lijn": false})
	for s: int in [-1, 1]: t.st([[56 + s * 13.5, 77 + k], [56 + s * 15.5, 81 + k]], 1.6, [Zeven.LIJN], {"glad": true, "lijn": false})      # haar tong trilt

static func snuit_dh_1(t: Penseel) -> void:
	Zeven.snuit_th_0(t)
	_zoemt(t, 0)

static func snuit_dh_2(t: Penseel) -> void:
	Zeven.snuit_th_0(t)
	_zoemt(t, 1)

static func tas_spons(t: Penseel) -> void:
	t.bk(2.6, 7, 25.4, 22, SPONS, {"toon": 1, "rond": 5})
	t.bk(3.4, 17, 24.6, 21.4, SPONS, {"toon": 2, "rond": 4, "op": true, "lijn": false})
	for q: Array in [[7.5, 11, 1.7], [13, 9.6, 1.1], [18.5, 12, 1.9], [12, 14.6, 1.6], [22, 10, 1.0], [7, 17.6, 1.1], [17, 18, 1.4], [22, 16.4, 1.1]]: t.ov(q[0], q[1], q[2], q[2] * 0.9, SPONS, {"toon": 3, "op": true, "lijn": false})

## Een klein potje, met gouden verf over de rand.
static func tas_goudverf(t: Penseel) -> void:
	t.bk(5, 9, 23, 25, R.PAPIER, {"toon": 1, "rond": 3})
	t.bk(7, 14, 21, 21.6, R.OUDGOUD, {"toon": 2, "rond": 1, "lijn": false})
	t.ov(14, 8.6, 9.6, 3.8, R.OUDGOUD, {"toon": 1})
	t.ov(14, 8.8, 6.8, 2.2, R.OUDGOUD, {"toon": 2, "op": true, "lijn": false})
	t.vh([[17.6, 10], [22, 9.4], [21.6, 17], [20, 18.6], [18.4, 17]], R.OUDGOUD, {"toon": 1})
	for i in range(-2, 3):                                     # een sterretje
		t.stip([[8 + i, 5]], Color.WHITE)
		t.stip([[8, 5 + i]], Color.WHITE)

static func bak(uit: String) -> void:
	var platen := {}
	var hier = load("res://onderdelen/spul13.gd")
	for n: String in MATEN:
		var t := Penseel.new(MATEN[n][0], MATEN[n][1])
		hier.call(n.replace("/", "_"), t)
		platen[n] = Art.Plaat.new(t.klaar(), -MATEN[n][0] / 2, -MATEN[n][1] / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/spul13.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spul13.json", {"platen": at[1]})
