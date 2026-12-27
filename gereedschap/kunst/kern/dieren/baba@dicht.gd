# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba.gd"
## Baba met zijn ogen stijf dicht, omdat het hoog is (verhaal 7, hoofdstukje 1 en 4). Hij staat, loopt, zit en praat zo; een poot steekt naar voren, op jouw schouder. Zet hem dus vlak achter het kind.
##   kijk · oog_praat (A en B)    een oog open;  wijd · wijd_praat (A en B)  allebei zijn ogen open, en groot: "O. Wat is het hier mooi.";  zit  in de boot of op een kussen, ook zitpraat, zitkijk en zitblij (A en B)
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "schrikA", "schrikB", "loopA", "loopM", "loopB", "oog_praatA", "oog_praatB", "wijd", "wijd_knipper", "wijd_praatA", "wijd_praatB", "zit", "zitknipperA", "zitpraatA", "zitpraatB", "zitkijkA", "zitkijkB", "zitblijA", "zitblijB"]

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {}
	for h: String in HEEFT:
		var d := _doet(h)
		var q: Dictionary = Gasten.pose_van("zit" if h.begins_with("zit") else d if not d in ["wijd", "oog"] else "rust").merged({"oog": 3, "oor": "vooruit", "mond": 3 if h.ends_with("praatA") else 0}, true)
		if d == "kijk" or h.begins_with("oog"): q["oog"] = 5
		if h.begins_with("wijd") and h != "wijd_knipper": q.merge({"oog": 4, "oor": "perk"}, true)
		if d in ["schrikA", "schrikB"]: q["mond"] = 0
		if d in ["blijA", "blijB"]: q["mond"] = 1
		g["eigen"][h] = q
	g["ook"] = {"zit_praatA": "zitpraatA", "zit_praatB": "zitpraatB", "zit_knipper": "zitknipperA", "zitknipperB": "zit", "kijk_praatA": "oog_praatA", "kijk_praatB": "oog_praatB", "kijk_knipper": "rust"}
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT
static func _doet(h: String) -> String: return {"zitknipperA": "rust", "zit": "rust", "zitkijkA": "kijk", "zitkijkB": "kijk", "wijd_knipper": "rust"}.get(h, h.trim_prefix("zit").get_slice("_", 0))

func _stand() -> Dictionary:
	var naam := str(p["naam"])
	p["doet"] = "zit" if naam.begins_with("zit") else "rust" if not _doet(naam) in ["blijA", "blijB", "schrikA", "schrikB"] else naam
	var s := super()
	p.erase("doet")
	var b: Vector3 = s["borst"]
	if not naam.begins_with("zit") and not _doet(naam) in ["blijA", "blijB", "schrikA", "schrikB", "wijd"]: s["arm"][0] = [b + Vector3(4.2, -1.4, -4.6), b + Vector3(9.4, -1.0, -3.4)]
	if naam.contains("praatA"): s["scheef"] = 0.05
	if _doet(naam) == "kijk" or naam.begins_with("oog"): s["scheef"] = 0.10
	if naam.begins_with("zitblij"): s["scheef"] = 0.09 if naam.ends_with("A") else -0.07
	if _doet(naam) == "wijd":
		s["knik"] = -0.10
		s["kop"] += Vector3(-0.2, 0.4, 0)
	if _met_vest() and naam.begins_with("zit"): s["arm"] = [[b + Vector3(2.2, -3.2, -5.4), b + Vector3(6.0, -5.6, -4.6)], [b + Vector3(2.2, -3.4, 5.4), b + Vector3(6.2, -6.0, 4.6)]]
	return s

func _met_vest() -> bool: return false
