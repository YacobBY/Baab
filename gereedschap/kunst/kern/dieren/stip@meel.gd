# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/stip.gd"
## Stip, helemaal wit van het meel (verhaal 5, hoofdstukje 1 en 4). Alleen haar ogen, haar neus, haar oren van binnen en haar gouden stip hebben nog hun eigen kleur. Ze springt en praat zo gewoon verder.
##   niest (A en B)   eerst haar kop achterover, en dan: hatsjie, met een wolkje;  schud (A en B)  ze schudt het eruit. Daarna is ze weer gewoon `stip`
const HEEFT := ["rust", "knipper", "kijk", "kwispelA", "kwispelB", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "wijs", "wuifA", "wuifB", "hupA", "hupB", "hupC", "hupD", "wipA", "wipB", "luistert", "niestA", "niestB", "schudA", "schudB"]
const MEEL := Color("#FBF7F0")
const WOLK := Color("#FFFDF8")

func gegevens() -> Dictionary:
	var g := super()
	var kl: Dictionary = g["kleuren"]
	for q: Array in [["b", 0.84], ["vacht", 0.84], ["d", 0.70], ["oor", 0.70], ["e", 0.40], ["binnen", 0.40], ["l", 0.75], ["licht", 0.75], ["snuit", 0.7], ["t", 0.6], ["poot", 0.6]]: if kl.has(q[0]): kl[q[0]] = (kl[q[0]] as Color).lerp(MEEL, q[1])
	g["huid"] = kl["b"]
	var e: Dictionary = g["eigen"]
	for h: String in e.keys(): if h.begins_with("plank_"): e.erase(h)
	e.merge({"niestA": {"oog": 3, "mond": 3, "oor": "perk"}, "niestB": {"oog": 3, "mond": 1, "oor": "hang"}, "schudA": {"oog": 1, "mond": 1, "oor": "hang"}, "schudB": {"oog": 1, "mond": 1, "oor": "hang"}})
	g["ook"] = {"niest": "niestA", "schud": "schudA", "wip": "wipA"}
	g["alleen_voor"] = ["niestA", "niestB", "schudA", "schudB"]
	return g

func houdingen() -> Array: return HEEFT

func _begin(naam: String) -> Dictionary:
	var s := super(naam)
	match naam:
		"niestA": s.merge({"heup": [-0.6, 7.6], "schuin": -0.06, "knik": -0.42, "kop": [-0.4, 0.4], "been": HOOG}, true)
		"niestB": s.merge({"heup": [-0.8, 5.8], "schuin": 0.34, "knik": 0.40, "kop": [1.0, -1.2], "been": LAAG, "staart": "hoog"}, true)
		"schudA": s.merge({"zij": 0.14, "scheef": 0.34, "knik": 0.06, "staart": "hoog"}, true)
		"schudB": s.merge({"zij": -0.14, "scheef": -0.34, "knik": 0.06, "staart": "hoog"}, true)
	for k: String in ["beenv", "beend"]: s[k] = s["been"] if naam.begins_with("niest") else s[k]
	return s

func _sjaal(m: Vector3) -> void:
	super(m)
	for q: Array in [[2.6, 0.6, 2.4, 1.3], [3.0, -1.8, -0.8, 1.2], [-1.0, 0.8, 3.4, 1.2], [3.2, 0.4, -2.0, 0.9]]: _kleur(m + Vector3(q[0], q[1], q[2]), Vector3.ONE * q[3], MEEL, "sjaal")

func _staat() -> void:
	super()
	var naam := str(p["naam"])
	_T = Transform3D.IDENTITY
	if naam == "niestB":
		var b: Vector3 = _punt["neus"]
		for i in 9: _bol(b + Vector3(2.6 + (i % 3) * 2.1 + i * 0.35, -1.8 + (i * 5 % 4) * 0.9, (i * 7 % 5 - 2) * 1.1), Vector3.ONE * (1.7 - i * 0.10), WOLK, "wolk", 0.8)
	elif naam.begins_with("schud"):
		var k := 1.0 if naam == "schudA" else -1.0
		for i in 16:
			var h := i * TAU / 16.0 + k * 0.2
			if cos(h) < -0.55 and sin(h) > -0.75 and sin(h) < 0.75: continue      # daar hangt haar stip
			var ver := 10.5 + 4.6 * absf(sin(i * 2.3 + k))
			var q := Vector3(cos(h) * ver * 0.72, 11.0 + sin(h) * ver * 0.9, -cos(h) * ver * 0.72)
			if q.y > 1.0: _bol(q, Vector3.ONE * (0.8 + 0.5 * absf(sin(i * 1.7))), WOLK, "vlok%d" % i)
