# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba@dicht.gd"
## Baba met de wachter op zijn rug (verhaal 7, hoofdstukje 4 en 5): anders duurt het tot morgen. Baba heeft zijn ogen dicht, tenzij hij `kijk` (een oog) of `wijd` doet. De wachter kijkt over zijn schouder, met zijn bril op zijn neus.
##   praat (A en B) is Baba, wachter_praat (A en B) is de wachter: r.laat_praten("wachter", ...) en dan dier.houding = "wachter_praatA" om de beurt met "rust";  loopt
const Wachter := preload("res://kern/dieren/wachter@bril.gd")
const HIER := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "loopA", "loopM", "loopB", "oog_praatA", "oog_praatB", "wijd", "wijd_knipper", "wijd_praatA", "wijd_praatB", "wachter_praatA", "wachter_praatB"]
var _w: RefCounted = null

func gegevens() -> Dictionary:
	var g := super()
	for h: String in g["eigen"].keys(): if not h in HIER: g["eigen"].erase(h)
	for h: String in ["wachter_praatA", "wachter_praatB"]: g["eigen"][h] = g["eigen"]["rust"].duplicate()
	g["ook"] = {"wachter_praat": "wachter_praatA", "kijk_praatA": "oog_praatA", "kijk_praatB": "oog_praatB", "kijk_knipper": "rust"}
	return g

func houdingen() -> Array: return HIER

func _stand() -> Dictionary:
	var s := super()
	s["borst"] += Vector3(1.4, -0.8, 0)                        # hij staat een beetje voorover
	s["kop"] += Vector3(3.0, -1.4, 0)
	var b: Vector3 = s["borst"]
	s["arm"] = [[b + Vector3(-0.4, -3.4, -5.4), b + Vector3(-1.6, -7.0, -5.0)], [b + Vector3(-0.4, -3.6, 5.4), b + Vector3(-1.6, -7.2, 5.0)]]
	return s

func model() -> void:
	super()
	var naam := str(p["naam"])
	if _w == null:
		_w = Wachter.new()
		_w.id = "wachter"
		_w.geg = _w.gegevens()
		_w.C = _w.geg["kleuren"]
	_w.groot = groot
	var h: String = {"wachter_praatA": "praatA", "wachter_praatB": "praatB", "wijd": "blijA", "blijA": "blijA", "blijB": "blijB", "knipper": "knipper"}.get(naam, "rust")
	_w._kas = ["", {}]
	_w.stuk = {"kop": [7.4, 9.4, 3.6], "draai": 0.2, "scheef": 0.06, "hel": 0.10, "soort": "op", "voetv": [5.4, 5.0], "voetd": [5.4, 5.0], "ver": [[4.0, -2.0, -2.0], [8.4, -3.0, -0.6]], "dicht": [[4.0, -2.4, 1.6], [8.2, -3.8, 0.2]]}
	_w._bouw(h)
	var hop := 0.5 if naam in ["loopM", "blijB"] else 0.0
	Zet.om(_w, Transform3D(Basis(Vector3.UP, 0.02), Vector3(-7.4, 9.4 + hop, -1.4)), 0.94)
	for v: Dictionary in _w._vorm: _vorm.append(v.merged({"g": "w_" + str(v["g"])}, true))
	for v: Array in _w._vlek: _vlek.append([v[0], v[1], v[2], "w_" + str(v[3])])

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	_w._gezicht(img, z, o, spiegel)
