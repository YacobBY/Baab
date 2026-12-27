# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/walvis.gd"
## Dezelfde walvis van ver, voor de sleep (kern/regie/sleep.gd): een bult met zijn oog en zijn grijns, en erachter zijn staart. Maten in kunstpixels: x naar rechts, y omhoog, (0, 0) = de waterlijn, midden onder hem.
## onderdelen/figuren18.gd maakt er losse platen van: walvis/ver#0..3, walvis/ver_duik#0..2, walvis/staart#0..3 en walvis/ver_blij#0.
func _init() -> void:
	groot = 1.0
	schaal = 0.9
	spil = Vector2(0, -6)
	nul = Vector2.ZERO

func gegevens() -> Dictionary:
	var g := {"kleuren": {"b": BLAUW, "d": BLAUW_D, "e": LIP, "l": BUIK}, "loop": [1.0, 0.4, 1.0], "staat": "twee", "plek": "kade"}
	g["eigen"] = {"zwem0": {"diep": 0.0, "st": 0.0}, "zwem1": {"diep": 1.0, "st": 0.30, "golf": 1}, "zwem2": {"diep": 0.0, "st": 0.50}, "zwem3": {"diep": -1.0, "st": 0.20, "golf": 1}, "blij": {"oog": 1, "diep": -2.0, "st": 0.5},
		"duik0": {"diep": 6.0, "st": 0.7, "neus": -0.22}, "duik1": {"diep": 14.0, "st": 1.0, "neus": -0.34, "golf": 1, "oog": 3}, "duik2": {"diep": 24.0, "st": 1.25, "golf": 1, "oog": 3},
		"staart0": {"st": 0.5, "los": 1}, "staart1": {"st": 1.2, "los": 1.4, "golf": 1}, "staart2": {"st": 1.6, "los": 1.7}, "staart3": {"st": 0.7, "los": 1.5, "golf": 1, "spat": 1}}
	return g

func model() -> void:
	_T = Transform3D.IDENTITY
	kant_ = 0.0
	var los := float(p.get("los", 0.0))
	var d := float(p.get("diep", 0.0))
	_punten({"oog": [6, 17 - d, 40], "oog_ver": [6, 17 - d, 40], "bek": [16, 6 - d], "rug": [-8, 24 - d]})
	_staartje(-24.0 if los == 0.0 else 0.0, float(p.get("st", 0.0)), maxf(los, 1.0), los > 0.0)
	if los > 0.0:
		Zet.zonder_kop(self)
		return
	kant_ = float(p.get("neus", 0.0))
	_plat(4, 2 - d, 23, 26, 12, 0, BLAUW, "kop")
	_plat(15, 1 - d, 17, 18, 12, 0, BLAUW, "kop", 8.0)
	_plat(-12, -8 - d, 22, 24, 10, -1, BLAUW, "kop", 8.0)
	_streep([[-10, 18 - d], [-4, 22.5 - d], [1, 25 - d]], 1.2, BLAUW.lightened(0.24), "kop")
	_buis([[13, 10.0 - d, 0.8, 9], [11, 6.6 - d, 1.7, 9], [13.4, 3.4 - d, 2.1, 9], [19, 1.6 - d, 2.4, 9], [26, 2.8 - d, 2.2, 9], [31, 6.0 - d, 1.6, 9]], LIP, "lip", 1.0)
	_plat(17, -9 - d, 17, 9, 10, 2, BUIK, "keel")
	_buis([[-10, -1 - d, 2.4, 10], [-15, -5 - d, 3.4, 10], [-18, -10 - d, 2.8, 10]], BLAUW_D, "vin", 1.0)

## Zijn staart: een steel uit het water, met twee brede bladen. `st` = hoe hoog hij komt.
func _staartje(x: float, st: float, maat: float, alleen_: bool) -> void:
	var h := (5.0 + st * 11.0) * maat
	var knik := (st - 0.6) * 5.0 * maat
	_buis([[x + 3 * maat, -9, 4.6 * maat, -5], [x, h * 0.4, 3.6 * maat, -5], [x - 1.5 * maat + knik * 0.4, h, 2.4 * maat, -5]], BLAUW, "steel", 1.0)
	var m := Vector2(x - 1.5 * maat + knik * 0.4, h)
	for s: float in [-1.0, 1.0]:
		var r := Vector2(s, 0.42 + (0.15 if alleen_ else 0.0)).normalized()
		_buis([[m.x, m.y - 0.6 * maat, 2.6 * maat, -4], [m.x + r.x * 5.0 * maat, m.y + r.y * 4.6 * maat, 3.1 * maat, -4], [m.x + r.x * 11.0 * maat, m.y + r.y * 9.0 * maat, 0.7, -4]], BLAUW if s > 0.0 else BLAUW_D, "blad%d" % s, 0.6)
	if p.get("spat", 0): for q: Array in [[-17, 10, 1.5], [-13, 17, 1.1], [16, 12, 1.5], [20, 19, 1.1], [9, 30, 1.1], [-7, 31, 1.3], [24, 7, 1.0]]: _ei(q[0], q[1], q[2], q[2] * 1.3, 0, WATER, "spat%d" % int(q[0]))

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if p.get("los", 0): return
	var K := {"X": Color("#22304F"), "w": Color("#FDFEFF"), "r": Color("#8E8FBE"), "p": BLAUW.lightened(0.20)}
	_erop(img, z, "oog", {3: [".......", "X.....X", ".XXXXX."], 1: [".XXXXX.", "XX...XX"]}.get(int(p["oog"]), [".pwwwp.", "pwXXXwp", "wXXwXXw", "wXXXXXw", "wXXXXXw", "pwXXXwp", ".pwwwp."]), K, o, spiegel, Vector2i.ZERO, true)
	_erop(img, z, "oog", ["rrr"], K, o, spiegel, Vector2i(4, 5), true)

func ankerpunten(_naam: String) -> Dictionary: return {}
