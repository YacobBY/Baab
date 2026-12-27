# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/spul10.png + .json: wat er voor de bakker (verhaal 5) over het beeld heen komt. Je vraagt het als Platen.plaat("spul", "snuit/ch_0").
##   snuit/ch_rust   Stips snuit heel groot, van voren: haar mond is dicht (dezelfde als snuit/th_rust)
##   snuit/ch_0      zo doe je Chaa: haar mond een stukje open, haar tong plat, en achterin is het donker
##   snuit/ch_1  snuit/ch_2      en ze doet het: golfjes, helemaal achter in haar keel. Om de beurt, dan kriebelt het
## De snuiten zijn 112 bij 104, met het midden op (0, 0). Haar gezicht tekent spul7.gd.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Snuit := preload("res://onderdelen/spul7.gd")

const MATEN := {"snuit/ch_rust": [112, 104], "snuit/ch_0": [112, 104], "snuit/ch_1": [112, 104], "snuit/ch_2": [112, 104]}
const MIDDEN := Vector2(56, 69)
const KEEL := Color("#2C1220")

static func snuit_ch_rust(t: Penseel) -> void: Snuit.snuit_th_rust(t)

## Haar mond een stukje open: twee tanden boven, haar tong plat onderin, en daarachter het gat van haar keel, waar de golfjes komen.
static func _mond(t: Penseel) -> void:
	var glad := {"glad": true, "lijn": false}
	var m := MIDDEN
	t.ov(m.x, m.y, 23.5, 15.0, [Snuit.LIJN], glad)
	t.ov(m.x, m.y, 22.0, 13.5, Snuit.MOND, glad.merged({"toon": 1}))
	t.ov(m.x, m.y - 1.0, 14.5, 8.5, [KEEL], glad)
	t.ov(m.x, m.y + 11.0, 15.5, 5.6, Snuit.TONG, {"toon": 2, "bol": true})
	for i in 2: t.bk(m.x - 8.6 + i * 8.8, m.y - 15.0, m.x - 0.2 + i * 8.8, m.y - 8.0, Snuit.TAND, {"toon": 2, "rond": 2.0})

static func snuit_ch_0(t: Penseel) -> void:
	Snuit._snuit(t)
	_mond(t)

## Twee golfjes, in het donker van haar keel. Ze lopen gelijk op: tegen elkaar in worden het kruisjes.
static func _golfjes(t: Penseel, k: int) -> void:
	for i in 2:
		var l: Array = []
		for j in 9: l.append([MIDDEN.x - 11.0 + j * 2.75, MIDDEN.y - 4.2 + i * 6.2 + sin(j * PI / 4.0 + k * PI) * 1.5])
		t.slinger(l, 3.2, [Snuit.LUCHT[4]], {"glad": true, "lijn": false})
		t.slinger(l, 1.6, [Snuit.LUCHT[0]], {"glad": true, "lijn": false})

static func snuit_ch_1(t: Penseel) -> void:
	snuit_ch_0(t)
	_golfjes(t, 0)
static func snuit_ch_2(t: Penseel) -> void:
	snuit_ch_0(t)
	_golfjes(t, 1)

static func bak(uit: String) -> void:
	var platen := {}
	var hier = load("res://onderdelen/spul10.gd")
	for n: String in MATEN:
		var t := Penseel.new(MATEN[n][0], MATEN[n][1])
		hier.call(n.replace("/", "_"), t)
		platen[n] = Art.Plaat.new(t.klaar(), -MATEN[n][0] / 2, -MATEN[n][1] / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/spul10.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spul10.json", {"platen": at[1]})
