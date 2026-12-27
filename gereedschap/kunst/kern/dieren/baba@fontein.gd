# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba.gd"
## Baba, kletsnat onder de fontein (verhaal 6, hoofdstukje 5): zijn vacht en zijn schort zijn donker, zijn oren hangen, en het druipt. Hij heeft zijn ketel in zijn poten, en die is vol. "Nat. Maar wel genoeg voor thee."
##   zit       op de rand van de fontein; ook zitpraat, zitblij, zitkijk en zitknipper (A en B). Bij `kijk` kijkt hij in zijn ketel
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "loopA", "loopM", "loopB", "zit", "zitknipperA", "zitknipperB", "zitkijkA", "zitkijkB", "zitpraatA", "zitpraatB", "zitblijA", "zitblijB"]
const DRUP := Color("#A9DDEA")
const KETEL := [Color("#E38B5B"), Color("#B9623F"), Color("#F7C29A")]

func gegevens() -> Dictionary:
	var g := super()
	g["kleuren"] = {"b": Color("#CF8850"), "d": Color("#AC673B"), "e": Color("#DDA592"), "l": Color("#EAD3B6")}
	g["eigen"] = {}
	for h: String in HEEFT:
		var d := _doet(h)
		var q := Gasten.pose_van(d)
		g["eigen"][h] = q.merged({"oor": "hang"}, true) if not h.begins_with("zit") else Gasten.pose_van("zit").merged({"mond": q["mond"], "oog": q["oog"], "oor": "hang"}, true)
		if d == "kijk": g["eigen"][h].merge({"oog": -1, "oor": "vooruit"}, true)
	g["ook"] = {"zit_praatA": "zitpraatA", "zit_praatB": "zitpraatB", "zit_knipper": "zitknipperA"}
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT
static func _doet(h: String) -> String: return {"zitknipperA": "knipper", "zitkijkA": "kijk", "zitkijkB": "kijk", "zitknipperB": "rust", "zit": "rust"}.get(h, h.trim_prefix("zit"))

func _stand() -> Dictionary:
	var naam := str(p["naam"])
	p["doet"] = "zit" if naam.begins_with("zit") else naam
	var s := super()
	p.erase("doet")
	var b: Vector3 = s["borst"]
	if _met_ketel(): s["arm"] = [[b + Vector3(2.2, -3.4, -6.0), b + Vector3(6.4, -4.4, -4.4)], [b + Vector3(2.2, -3.6, 6.0), b + Vector3(6.6, -4.8, 4.4)]]
	if _doet(naam) == "kijk": s.merge({"knik": 0.22, "scheef": 0.0, "draai": 0.14 if not p["achter"] else -0.20, "kop": b + Vector3(1.8, 7.8, 0)}, true)
	if naam.begins_with("zit"): s["staart"] = [Vector3(-5.2, 4.0, 0), Vector3(-7.6, 1.4, 2.0), Vector3(-8.8, 1.0, 5.0), Vector3(-8.0, 1.0, 8.0), Vector3(-8.6, 1.4, 11.0)]
	return s

func _schort() -> void:
	super()
	for v: Dictionary in _vorm: if (v["g"] as String) in ["schort", "strik"]: v["k"] = (v["k"] as Color).darkened(0.20)

func _met_ketel() -> bool: return true

func _vast() -> void:
	if _met_ketel(): _ketel()
	_druipen()

func _ketel() -> void:
	_T = Transform3D(Basis.IDENTITY, (_hand(2) + _hand(3)) * 0.5 + Vector3(0.0, 0.6, 0))
	_bol(Vector3.ZERO, Vector3(4.0, 3.3, 4.2), KETEL[0], "ketel")
	_kleur(Vector3(1.6, 0.8, 1.0), Vector3(3.4, 0.8, 1.6), KETEL[2], "ketel")
	_bus(Vector3(0, 3.0, 0), 0.6, 2.6, 2.6, KETEL[1], "rand", 0.3)
	_bus(Vector3(0, 3.6, 0), 0.25, 2.0, 2.0, DRUP, "water", 0.2)
	_staf(Vector3(1.2, 0.0, -3.4), Vector3(2.2, 2.4, -6.2), 1.1, 0.75, KETEL[0], "tuit", 0.3)
	for i in 6:                                              # het hengsel
		var a := PI * i / 6.0
		var c := PI * (i + 1) / 6.0
		_staf(Vector3(0, 3.0 + sin(a) * 4.2, -cos(a) * 2.8), Vector3(0, 3.0 + sin(c) * 4.2, -cos(c) * 2.8), 0.5, 0.5, KETEL[1], "hengsel")
	_T = Transform3D.IDENTITY

func _druipen() -> void:
	_T = Transform3D.IDENTITY
	var b: Vector3 = S["borst"]
	var k := 0.8 if str(p["naam"]).ends_with("B") else 0.0
	for q: Array in [[1.8, -8.0, 7.0], [3.0, 5.4, 8.6], [-1.0, -3.0, 9.6], [-2.0, -8.6, -8.0], [2.2, -4.0, -9.2], [-1.0, 13.0, 7.6], [1.0, 12.0, -8.4]]:
		var m := b + Vector3(q[0], q[1] - k, q[2])
		if m.y > 1.0: _staf(m, m + Vector3(0, 1.5, 0), 0.95, 0.3, DRUP, "drup%d" % int(q[1] * 10.0 + q[2]))
