# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba.gd"
## Oma (verhaal 7, hoofdstukje 5), de oma van Rana, Noera en Yara: een oude grijze poes op twee poten, met een pruimkleurige sjaal om, een klein brilletje, en een tas aan haar arm. Ze zegt niets, en heeft dus geen portret.
##   gewoon staan, lopen, zwaaien (wuif), blij, kijken;  zit, zitwuif, zitblij, zitkijk (A en B);  thee (A en B)  ze zit, met een kopje in haar poten: zo zit ze in het zomerraam
##   Heel klein, voor in haar bootje: figuren oma/bootje#0 en #1 (beeld/figuren20). Als silhouet in het raam: raam/thee#0
const HEEFT := ["rust", "knipper", "kijk", "blijA", "blijB", "wuifA", "wuifB", "loopA", "loopM", "loopB", "praatA", "praatB", "zit", "zitknipperA", "zitkijkA", "zitkijkB", "zitblijA", "zitblijB", "zitwuifA", "zitwuifB", "theeA", "theeB"]
const SJAAL := Color("#A8698F")
const SJAAL_D := Color("#7E4A6C")
const SJAAL_L := Color("#E9B7C9")
const TASJE := Color("#C98A58")
const TASJE_D := Color("#8E5A45")

func _init() -> void:
	super()
	groot = 0.98

func gegevens() -> Dictionary:
	var g := super()
	g["kleuren"] = {"b": Color("#B7B3BC"), "d": Color("#8F8A9C"), "e": Color("#EFC3C4"), "l": Color("#FBF7F2")}
	g["loop"] = [0.7, 0.34, 1.0]
	g["eigen"] = {}
	for h: String in HEEFT:
		var d := _doet(h)
		var q := Gasten.pose_van(d)
		if h.begins_with("zit"): q = Gasten.pose_van("zit").merged({"mond": q["mond"], "oog": q["oog"], "oor": q["oor"]}, true)
		elif h.begins_with("thee"): q = Gasten.pose_van("zit").merged({"oog": 0 if h == "theeA" else 1, "oor": "perk"}, true)
		g["eigen"][h] = q
	g["ook"] = {"thee": "theeA", "zit_knipper": "zitknipperA", "zitknipperB": "zit"}
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT
static func _doet(h: String) -> String: return {"zitknipperA": "knipper", "zit": "rust", "zitkijkA": "kijk", "zitkijkB": "kijk", "theeA": "rust", "theeB": "rust"}.get(h, h.trim_prefix("zit"))

func _stand() -> Dictionary:
	var naam := str(p["naam"])
	var zit := naam.begins_with("zit") or naam.begins_with("thee")
	p["doet"] = "zit" if zit else naam
	var s := super()
	p.erase("doet")
	if not zit:
		s["kop"] += Vector3(0.8, -1.0, 0)                          # een beetje krom
		s["borst"] += Vector3(0.6, -0.6, 0)
	var b: Vector3 = s["borst"]
	s["arm"][1] = [b + Vector3(2.4, -3.2, 5.4), b + Vector3(5.2, -2.4, 3.2)]      # hier hangt haar tas aan
	match naam:
		"zitwuifA": s["arm"][0] = [b + Vector3(1.8, 0.2, -7.0), b + Vector3(2.4, 7.0, -8.8)]
		"zitwuifB": s["arm"][0] = [b + Vector3(1.8, 0.2, -7.0), b + Vector3(3.4, 6.0, -11.6)]
		"zitkijkA", "zitkijkB": s.merge({"draai": 0.30 if p["achter"] else 0.52, "scheef": 0.13}, true)
		"zitblijA": s["scheef"] = 0.09
		"zitblijB": s["scheef"] = -0.07
		"theeA": s["arm"] = [[b + Vector3(2.4, -3.0, -5.4), b + Vector3(6.4, -1.4, -2.2)], [b + Vector3(2.4, -3.2, 5.4), b + Vector3(6.6, -1.8, 2.2)]]
		"theeB":
			s["arm"] = [[b + Vector3(2.6, -1.4, -5.4), b + Vector3(6.6, 3.4, -2.2)], [b + Vector3(2.6, -1.6, 5.4), b + Vector3(6.8, 3.0, 2.2)]]
			s["knik"] = -0.04
	s["staart"] = [Vector3(-4.2, 5.4, 0), Vector3(-7.6, 3.6, 1.0), Vector3(-10.6, 4.6, 1.8), Vector3(-11.6, 8.6, 2.0), Vector3(-9.8, 11.4, 2.2)] if not zit else s["staart"]
	return s

func _staartkleur(i: int) -> Color: return C["l"] if i >= DEEL - 3 else C["d"] if i in [4, 5, 9, 10, 13, 14] else C["b"]
func _verf() -> void: pass

## Geen schort, maar een sjaal: om haar schouders, met een punt op haar rug en een knoop van voren.
func _schort() -> void:
	var b: Vector3 = S["borst"]
	_T = Transform3D(Basis.IDENTITY, b)
	_bol(Vector3(0.1, 0.2, 0), Vector3(4.7, 3.7, 5.2), SJAAL, "sjaal", 0.6)
	_blad(Vector3(-2.8, -3.2, 0), Vector3(-0.18, -1, 0), Vector3(0, 0, 1), Vector3(4.6, 4.4, 1.3), SJAAL, "sjaal", 1.2)
	_kleur(Vector3(0, -2.9, 0), Vector3(20, 0.5, 20), SJAAL_L, "sjaal")
	_kleur(Vector3(0, -1.6, 0), Vector3(20, 0.3, 20), SJAAL_D, "sjaal")
	for kant: float in [-1.0, 1.0]: _staf(Vector3(4.0, -1.0, 0.2), Vector3(4.9, -5.4, kant * 1.7), 1.0, 0.7, SJAAL, "slip%d" % kant)
	_bol(Vector3(4.4, -0.8, 0), Vector3(1.2, 1.3, 1.4), SJAAL_D, "knoop")
	_T = Transform3D.IDENTITY

func _vast() -> void:
	_T = Transform3D.IDENTITY
	if str(p["naam"]).begins_with("thee"):
		var m := (_hand(2) + _hand(3)) * 0.5 + Vector3(0.9, 1.0, 0)
		_bus(m, 1.6, 1.5, 2.2, WIT, "kop_", 0.4)
		_bus(m + Vector3(0, 1.6, 0), 0.2, 1.8, 1.8, THEE, "thee_", 0.1)
		return
	# haar tas, aan haar arm
	var e: Vector3 = (S["arm"][1][0] as Vector3).lerp(S["arm"][1][1], 0.45)
	_doos(e + Vector3(0.4, -7.0, 1.4), Vector3(2.8, 2.6, 1.7), TASJE, "tas", 1.0)
	_kleur(e + Vector3(0.4, -5.2, 1.4), Vector3(4, 1.0, 4), TASJE_D, "tas")
	_bol(e + Vector3(1.6, -6.2, 3.0), Vector3(0.7, 0.7, 0.7), Color("#F6C84E"), "slot")
	for q: float in [-1.0, 1.0]: _staf(e + Vector3(0.4 + q * 2.0, -4.6, 1.4), e + Vector3(0.2, 0.4, 0.6), 0.5, 0.5, TASJE_D, "hengsel")

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	var k := {"b": Color("#8A5A4A")}                                # een brilletje, laag op haar neus
	_erop(img, z, "oog", ["b....b", "b....b", ".bbbb."], k, o, spiegel, Vector2i(0, 2))
	_erop(img, z, "oog_ver", ["b...b", "b...b", ".bbb."], k, o, spiegel, Vector2i(0, 2))
	_erop(img, z, "neus", ["bbbb"], k, o, spiegel, Vector2i(0, -3))
