# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/_letterdier.gd"
## De trommel met zijn stok (verhaal 7): een ovale rode trommel met een wit vel, en links eraan een houten blok waar de stok rechtop in staat. Van voren is dat de dikke Taa: de trommel is de lus, het blok is de streep, en de stok de stok.
## Hangt Zafir ernaast, dan is het de dikke Dhaa. Het is een ding, maar het zit bij de dieren, want het is een letter: Kijkgat.los(r.wereld, "trommel/rust/0", punt, "dieren").
## (0, 0) = midden onder de voet: 50 breed, 48 hoog. Hij draait niet om.
##   rust · tokA tokB  het vel veert, en er komen boogjes af;  drup  er ligt een druppel op het vel
##   zonder  de stok is eraf;  stok  alleen de stok, op zijn plek;  lichtje  het lichtje van de dikke Dhaa brandt;  drupje  alleen dat lichtje
## Waar de letter ligt staat in de .json bij `rollen` als `letter`, en met zijn lichtje als `letter_dhaa`. Waar een druppel landt (het midden van het vel) staat bij `anker` als `vel`, en waar het lichtje hoort (en Zafir) als `licht`.
const OM := [4.9, 157.0, 168.1, 1.2]
const PUNT := [119.0, 112.0]
const ROOD := Color("#D9604C")
const ROOD_D := Color("#A8403C")
const VEL := Color("#FBEFD3")
const HOUT := Color("#C98F58")
const HOUT_D := Color("#8F5F3C")
const HOUT_L := Color("#E8BC85")
const GEEL := Color("#F6C84E")

func _init() -> void:
	groot = 1.0
	schaal = 0.3
	nul = Vector2(84, 0)

func gegevens() -> Dictionary:
	return {"kleuren": {"b": ROOD, "d": ROOD_D, "e": GEEL, "l": VEL}, "loop": [1.0, 0.4, 1.0], "staat": "twee", "plek": "kade", "rol": {"letter": vak(OM), "letter_dhaa": vak(OM)},
		"eigen": {"rust": {}, "tokA": {"tok": 1}, "tokB": {"tok": 2}, "drup": {"nat": 1}, "zonder": {"zonder": 1}, "stok": {"alleen": "stok"}, "lichtje": {"licht": 1}, "drupje": {"licht": 1, "alleen": "licht"}}, "ook": {"tok": "tokA"}}

func model() -> void:
	_T = Transform3D.IDENTITY
	Zet.zonder_kop(self)
	_punten({"vel": [124, 66, 40], "licht": [PUNT[0], PUNT[1], 40], "tok": [152, 104, 40]})
	_punt["bek"] = _punt["vel"]
	_ruim.assign([_q(118, 170), _q(200, 110)])
	var alleen: String = p.get("alleen", "")
	if alleen == "licht": return
	if alleen == "":
		var t: float = {1: 0.9, 2: -0.4}.get(int(p.get("tok", 0)), 0.0)
		# de voet: een houten blok links, met een gat waar de stok in staat
		_T = Transform3D(Basis(RECHTS, OP, NAAR), _q(56, 15.5, -4))
		_doos(Vector3.ZERO, Vector3(_r(54), _r(17), _r(16)), HOUT, "voet", 1.0)
		_kleur(Vector3(0, _r(13), 0), Vector3(20, _r(5), 20), HOUT_L, "voet")
		_kleur(Vector3(0, -_r(15), 0), Vector3(20, _r(4), 20), HOUT_D, "voet")
		# de trommel: rechtop, een beetje schuin, met een wit vel, twee gele randen en een koord dat heen en weer loopt
		_T = Transform3D(Basis(NAAR, 0.10), _q(125, 44, 4))
		var ro := _r(38)
		var rb := _r(42)
		_bus(Vector3.ZERO, 4.7, ro, rb, ROOD, "ton", 0.4)
		_kleur(Vector3(0, 0, 0), Vector3(20, 20, 20), ROOD, "ton")
		for i in 8:
			var a := TAU * i / 8.0
			var m := a + TAU / 16.0
			var e := a + TAU / 8.0
			var boven := func(h: float) -> Vector3: return Vector3(cos(h) * (rb + 0.1), 3.6, sin(h) * (rb + 0.1))
			var onder := func(h: float) -> Vector3: return Vector3(cos(h) * (ro + 0.2), -3.6, sin(h) * (ro + 0.2))
			_staf(boven.call(a), onder.call(m), 0.34, 0.34, VEL, "koord")
			_staf(onder.call(m), boven.call(e), 0.34, 0.34, VEL, "koord")
		_bus(Vector3(0, 4.2, 0), 0.8, rb + 0.5, rb + 0.5, GEEL, "band", 0.4)
		_bus(Vector3(0, -4.2, 0), 0.8, ro + 0.5, ro + 0.5, GEEL, "bandonder", 0.4)
		_bus(Vector3(0, 5.0 - maxf(t, 0.0) * 0.3, 0), 0.5, rb - 0.3, rb - 0.3, VEL, "vel", 0.3)
		_kleur(Vector3(-0.4, 5.4, -0.4), Vector3(rb * (0.62 + t * 0.2), 2, rb * (0.62 + t * 0.2)), Color("#FFFDF4"), "vel")
		_T = Transform3D.IDENTITY
	if not p.get("zonder", 0):                                    # de stok, met een zachte kop
		_buis([[76, 26, 6.4, 2], [76, 80, 6.4, 2], [74, 132, 6.0, 2]], HOUT_L, "stok", 0.4)
		_ei(75, 145, 15, 16, 3, VEL, "knop")
		_tint(75, 133, 16, 3.4, ROOD, "knop")

const K := {"b": Color("#FFF7DF"), "s": Color("#FFD250"), "S": Color("#FFF3BE"), "t": Color("#E0A02C"), "a": Color("#5FB4D6"), "A": Color("#D9F4FB")}
func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if p.get("licht", 0): _erop(img, z, "licht", ["...t...", ".tsSst.", ".sSSSs.", "tsSSSst", ".sSSSs.", ".tsSst.", "...t..."], K, o, spiegel, Vector2i.ZERO, true)
	if p.get("nat", 0): _erop(img, z, "vel", [".aaaa.", "aAAAaa", ".aaaa."], K, o, spiegel, Vector2i.ZERO, true)
	match int(p.get("tok", 0)):
		1: _erop(img, z, "tok", ["t.......t", ".t..t..t.", "....t...."], K, o, spiegel, Vector2i(-5, 0), true)
		2: _erop(img, z, "tok", ["t...........t", ".t....t....t.", "......t......"], K, o, spiegel, Vector2i(-5, -4), true)

func ankerpunten(_naam: String) -> Dictionary:
	var uit := {}
	for q: Array in [["vel", 124, 66], ["licht", PUNT[0], PUNT[1]], ["stok", 75, 150]]:
		var w := plek(q[1], q[2])
		uit[q[0]] = [0, 1, 2, 3].map(func(_i: int) -> Array: return [roundi(w.x), roundi(w.y)])
	return uit
