# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/spul11.png + .json: wat er bij de brug (verhaal 5) over het beeld heen komt. Je vraagt het als Platen.plaat("spul", "snuit/dj_0").
##   snuit/dj_rust   Stips snuit heel groot, van voren: haar mond is dicht (dezelfde als snuit/th_rust)
##   snuit/dj_0      zo doe je Djiem: haar lippen naar voren en rond, en het puntje van haar tong omhoog
##   snuit/dj_1  snuit/dj_2      en ze doet het: djing! Om de beurt, dan trilt het
##   tas/broodmand   28 x 28: de mand met brood
## De snuiten zijn 112 bij 104, met het midden op (0, 0). Haar gezicht tekent spul7.gd.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Snuit := preload("res://onderdelen/spul7.gd")
const R := preload("res://plekken/brug/rijen.gd")

const MATEN := {"snuit/dj_rust": [112, 104], "snuit/dj_0": [112, 104], "snuit/dj_1": [112, 104], "snuit/dj_2": [112, 104], "tas/broodmand": [28, 28]}
const LIP: Array = [Color("#F6B9A8"), Color("#EC9C90"), Color("#DB7F7C"), Color("#BC6369"), Color("#964D5A")]

static func snuit_dj_rust(t: Penseel) -> void: Snuit.snuit_th_rust(t)

## Een ronde mond die naar voren steekt: een dikke ring van lippen, en binnenin het puntje van haar tong tegen haar tanden.
static func _mond(t: Penseel, wijd := 0.0) -> void:
	var glad := {"glad": true, "lijn": false}
	var m := Vector2(56, 70)
	t.ov(m.x, m.y + 1.5, 19.0 + wijd, 17.0 + wijd, [Snuit.LIJN], glad)
	t.ov(m.x, m.y, 18.0 + wijd, 16.4 + wijd, LIP, {"toon": 2, "bol": true})
	t.ov(m.x, m.y + 0.5, 11.0 + wijd, 10.0 + wijd, [Snuit.LIJN], glad)
	t.ov(m.x, m.y + 0.5, 10.0 + wijd, 9.0 + wijd, Snuit.MOND, glad.merged({"toon": 2}))
	for i in 2: t.bk(m.x - 6.4 + i * 6.6, m.y - 8.0 - wijd * 0.5, m.x - 0.2 + i * 6.6, m.y - 3.0, Snuit.TAND, {"toon": 2, "rond": 1.6, "op": true})
	t.ov(m.x, m.y + 5.0, 7.0, 6.4, Snuit.TONG, {"toon": 2, "bol": true})
	t.st([[m.x - 13 - wijd, m.y - 8], [m.x - 9 - wijd, m.y - 12]], 2.0, [LIP[0]], glad)

static func snuit_dj_0(t: Penseel) -> void:
	Snuit._snuit(t)
	_mond(t)

## Boogjes geluid, aan allebei de kanten.
static func _klinkt(t: Penseel, k: int) -> void:
	for s: int in [-1, 1]: for i in 2:
		var r := 25.0 + i * 9.0 + k * 3.0
		var l: Array = []
		for j in 7:
			var h := deg_to_rad(-34.0 + j * 68.0 / 6.0)
			l.append([56 + s * cos(h) * r, 70 + sin(h) * r])
		t.slinger(l, 5.2, [Snuit.LUCHT[4]], {"glad": true, "lijn": false})
		t.slinger(l, 2.8, [Snuit.LUCHT[0]], {"glad": true, "lijn": false})

static func snuit_dj_1(t: Penseel) -> void:
	Snuit._snuit(t)
	_mond(t, 1.0)
	_klinkt(t, 0)
static func snuit_dj_2(t: Penseel) -> void:
	Snuit._snuit(t)
	_mond(t)
	_klinkt(t, 1)

static func tas_broodmand(t: Penseel) -> void:
	var riet := {"toon": 2}
	t.slinger([[5, 14], [8, 5], [14, 2.6], [20, 5], [23, 14]], 2.4, R.VLECHT, {"toon": 3})
	for q: Array in [[9, 11.5, 5.4], [18.6, 11.5, 5.4], [14, 9, 5.6]]: t.ov(q[0], q[1], q[2], q[2] * 0.8, R.ROS, {"toon": 2, "bol": true})
	t.vh([[2.6, 13], [25.4, 13], [23, 25], [5, 25]], R.VLECHT, riet)
	for y: float in [16.4, 20.0, 23.4]: t.st([[4.0 + (y - 13) * 0.2, y], [24.0 - (y - 13) * 0.2, y]], 1.2, [R.VLECHT[4]], {"lijn": false, "glad": true})
	for x: float in [9.0, 14.0, 19.0]: t.st([[x, 14], [x + (14 - x) * 0.15, 24]], 1.0, [R.VLECHT[0]], {"lijn": false, "glad": true})
	t.bk(2, 12, 26, 15, R.VLECHT, {"toon": 1, "rond": 1.4})
	t.vh([[15, 12.5], [23, 12.5], [22, 19], [19.6, 17], [17, 19.4]], R.BLAUW, {"toon": 2})

static func bak(uit: String) -> void:
	var platen := {}
	var hier = load("res://onderdelen/spul11.gd")
	for n: String in MATEN:
		var t := Penseel.new(MATEN[n][0], MATEN[n][1])
		hier.call(n.replace("/", "_"), t)
		platen[n] = Art.Plaat.new(t.klaar(), -MATEN[n][0] / 2, -MATEN[n][1] / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/spul11.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spul11.json", {"platen": at[1]})
