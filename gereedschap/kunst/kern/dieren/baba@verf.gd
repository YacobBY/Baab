# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba.gd"
## Baba met een houten blad en drie verfpotten: rood, geel en blauw. Zijn ogen zijn dicht, want misschien is het hier wel hoog. Zo loopt en praat hij, net als met de theepot
## (baba@theepot); bij `kijk` doet hij een oog open.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "sip"]
const POTTEN := [Color("#EC6A52"), Color("#F7C443"), Color("#4F93DC")]          ## zoals de verf in ui/eigenbord.gd
const BLIK := [Color("#EDE6E2"), Color("#B9B0BA")]

func gegevens() -> Dictionary:
	var g := super()
	var dicht := {"oog": 3, "oor": "vooruit", "staart": "laag", "doet": "theepot"}
	g["eigen"] = {"rust": dicht, "knipper": dicht, "kijk": dicht.merged({"oog": 5}, true), "praatA": dicht.merged({"mond": 3}), "praatB": dicht, "blijA": dicht.merged({"oog": 1, "mond": 1}, true), "blijB": dicht.merged({"oog": 1, "mond": 1, "hy": 1}, true),
		"loopA": dicht.merged({"stap": 1}), "loopM": dicht.merged({"zweef": 1}), "loopB": dicht.merged({"stap": 2}), "sip": dicht.merged({"mond": 2, "oor": "hang"}, true)}
	g["ook"] = {}
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT

func _vast() -> void:
	var m := (_hand(2) + _hand(3)) * 0.5 + Vector3(1.6, 1.5, 0)
	_T = Transform3D(Basis.IDENTITY, m)
	for x: float in [-2.2, 0.0, 2.2]: _staf(Vector3(x, 0, -7.4), Vector3(x, 0, 7.4), 0.95, 0.95, HOUT[0], "blad", 0.5)      # het blad: een plank met opstaande randjes
	for z: float in [-8.0, 8.0]: _staf(Vector3(-2.2, 0.6, z), Vector3(2.2, 0.6, z), 1.0, 1.0, HOUT[1], "rand%d" % int(z))
	for i in 3:
		var q := Vector3(0.2, 2.9, (i - 1) * 4.8)
		_bus(q, 2.0, 2.0, 2.05, BLIK[0], "pot%d" % i, 0.3)
		_kleur(q + Vector3(0, -0.5, 0), Vector3(4, 0.8, 4), POTTEN[i], "pot%d" % i)
		_kleur(q + Vector3(0, 2.0, 0), Vector3(1.6, 0.7, 1.6), POTTEN[i], "pot%d" % i)
		_staf(q + Vector3(1.9, 1.4, 0.4), q + Vector3(2.0, 0.0, 0.4), 0.5, 0.45, POTTEN[i], "pot%d" % i, 0.2)          # een druppel over de rand
	_T = Transform3D.IDENTITY
