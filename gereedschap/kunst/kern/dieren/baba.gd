# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/poes_rond.gd"
## Baba, de bordenschilder: een rossige poes, wat ouder en rustig. Hij loopt rechtop, zoals een vakman, met een blauw schort voor en verf aan zijn staart, want
## daar schildert hij mee. Kop, oren en staart zijn die van de poes; het lijf, de armen en de benen staan hier.
##   staartwijs              wijst met zijn staart, recht achter zich omhoog
##   schildert (A en B)      zijn kwast in zijn staart
##   lucifer (A, M en B)     doe("lucifer"): hij strijkt er een af, en dan brandt hij
##   theepot                 ogen dicht, de theepot tegen zijn buik; met theepot_loopA/M/B, theepot_praatA en theepot_kijk (een oog open). Samen heet dat baba@theepot
##
##   _stand()    waar heup, borst, kop, handen, voeten en staart zijn in elke houding: hier verander je een houding
##   _schort()   het schort;  _vast() wat hij vasthoudt;  _gezicht() wenkbrauwen, in pixels
const Zet := preload("res://kern/dieren/_zet.gd")

const SCHORT := Color("#6C9AD2")
const SCHORT_D := Color("#4F79B0")
const VERF := [Color("#3F8FC6"), Color("#F6C84E"), Color("#E0675A")]          ## blauw, geel en rood: wat er vandaag aan zijn staart zit
const HOUT := [Color("#D9A468"), Color("#A9744C")]
const POT := [Color("#8ECDB6"), Color("#5FA691"), Color("#F8F1E0")]           ## de theepot: groen, met een lichte band
const THEE := Color("#D9833E")
const GLAS := Color("#CDEBEE")
const MUNT := Color("#6DB86A")
const WIT := Color("#FFFDF6")

func _init() -> void:
	groot = 1.05
	oogkaart = {0: [[".....", ".XXX.", "XXooX", "XXooX", "XXXXX", ".XXX."], ["....", ".XX.", "XXoX", "XXoX", "XXXX", ".XX."]],          # iets kleiner dan die van een kind
		5: [[".....", ".XXX.", "XXooX", "XXooX", "XXXXX", ".XXX."], ["....", "....", "....", "X..X", "XXXX", ".XX."]]}                    # een oog open

func gegevens() -> Dictionary:
	var dicht := {"oog": 3, "oor": "vooruit", "staart": "laag", "doet": "theepot"}
	return {
		"kleuren": {"b": Color("#EBA96C"), "d": Color("#CC824C"), "e": Color("#F5C2AE"), "l": Color("#FDEBD3")},
		"loop": [0.9, 0.42, 1.4],
		"staat": "twee",
		"eigen": {
			"staartwijs": {"oor": "perk"},
			"hap1": {"oog": -1, "oor": "vooruit"}, "hap2": {"oog": 3, "oor": "perk"},
			"schildertA": {"oog": -1, "oor": "vooruit"}, "schildertB": {"oog": -1, "oor": "vooruit"},
			"luciferA": {"oog": -1, "oor": "vooruit"}, "luciferM": {"oog": -1, "oor": "vooruit"}, "luciferB": {"oog": 0, "oor": "perk", "mond": 1},
			"theepot": dicht, "theepot_praatA": dicht.merged({"mond": 3}), "theepot_kijk": dicht.merged({"oog": 5}, true),
			"theepot_loopA": dicht.merged({"stap": 1}), "theepot_loopM": dicht.merged({"zweef": 1}), "theepot_loopB": dicht.merged({"stap": 2}),
		},
		"los": {"raam": {}, "raam_knipper": {"oog": 3, "doet": "raam"}, "raam_praat": {"mond": 3, "oor": "perk", "doet": "raam"}, "raam_schrik": {"mond": 3, "oog": 4, "oor": "perk", "doet": "raam"}},
		"ook": {"schildert": "schildertA", "lucifer": "luciferB",
			"baba@theepot/rust": "theepot", "baba@theepot/knipper": "theepot", "baba@theepot/kijk": "theepot_kijk", "baba@theepot/praat": "theepot_praatA", "baba@theepot/praatA": "theepot_praatA",
			"baba@theepot/praatB": "theepot", "baba@theepot/loopA": "theepot_loopA", "baba@theepot/loopM": "theepot_loopM", "baba@theepot/loopB": "theepot_loopB"},
	}

func model() -> void:
	if p["lig"]:
		super()
		return
	S = _stand()
	_lijf()
	_schort()
	for i in 2: _been(i)
	for i in [2, 3]: _arm(i)
	_staart(S["staart"], S.get("staartdik", 1.45))
	_verf()
	_T = Transform3D.IDENTITY
	_kop(_stelsel(S["kop"], S["knik"], S["draai"], S["scheef"]))
	_vast()
	Zet.om(self, Transform3D(Basis(Vector3.UP, 0.30 if p["achter"] else -0.30), Vector3(0, float(p.get("hop", 0)) * 0.9, 0)))      # een beetje naar je toe: dan zie je zijn schort

# ------------------------------------------------------------------------------ houdingen

## Armen: [elleboog, hand], de eerste is ver weg. Voeten: waar de zool staat. Staart: punten van heup tot puntje.
func _stand() -> Dictionary:
	if p["lig"]: return super()
	var achter: bool = p["achter"]
	var naam := str(p.get("doet", p["naam"]))
	var s := {"soort": "op", "heup": Vector3(-0.8, 7.6, 0), "borst": Vector3(-0.1, 14.8, 0), "rh": 4.0, "rb": 3.5, "kop": Vector3(1.0, 23.4, 0), "knik": 0.0,
		"draai": -0.20 if achter else 0.14, "scheef": 0.0,
		"voet": [Vector3(0.9, 0, -2.7), Vector3(0.9, 0, 2.7)],
		"arm": [[Vector3(1.2, 11.8, -5.0), Vector3(4.8, 10.6, -1.7)], [Vector3(1.2, 11.6, 5.0), Vector3(4.9, 10.2, 1.7)]]}
	var zwaai: float = {"l": -1.0, "r": 1.0}.get(p["staart"], 0.0)
	if achter: s["staart"] = [Vector3(-4.2, 5.8, 0), Vector3(-8.4, 5.4, -1.0), Vector3(-11.8, 9.6, -2.4), Vector3(-11.4, 15.6, -3.4 - zwaai), Vector3(-13.4, 20.4, -5.4 - zwaai * 2.0), Vector3(-15.6, 22.0, -8.6 - zwaai * 2.0)]
	else: s["staart"] = [Vector3(-4.2, 5.8, 0), Vector3(-8.6, 4.8, 0.6), Vector3(-12.6, 8.0, 1.2), Vector3(-12.4 + zwaai * 0.6, 14.0, 1.2), Vector3(-15.2 + zwaai * 1.4, 18.6 + zwaai, 2.0), Vector3(-19.0 + zwaai * 2.4, 19.4 + zwaai * 2.4, 3.0)]
	match naam:
		"kijk":
			s["draai"] = 0.30 if achter else 0.52
			s["scheef"] = 0.13
			s["kop"] += Vector3(-0.2, 0.2, 0.7)
		"blijA", "blijB":
			var k := 1.0 if naam == "blijA" else -1.0
			s["scheef"] = 0.08 * k
			s["kop"] += Vector3(0, 0.2, 0.5 * k)
			s["arm"] = [[Vector3(1.4, 12.0, -5.2), Vector3(4.9, 14.0, -1.4)], [Vector3(1.4, 11.8, 5.2), Vector3(5.0, 13.4, 1.6)]]
		"sip":
			s["borst"] += Vector3(0.5, -0.8, 0)
			s["kop"] = Vector3(2.4, 21.6, 0)
			s["knik"] = 0.20
			s["arm"] = [[Vector3(0.8, 10.4, -4.8), Vector3(1.8, 6.4, -4.4)], [Vector3(0.8, 10.4, 4.8), Vector3(1.8, 6.2, 4.4)]]
		"schrikA":
			s["voet"] = [Vector3(2.6, 0.8, -4.0), Vector3(-0.6, 0, 4.0)]
			s["arm"] = [[Vector3(1.4, 16.4, -7.0), Vector3(2.2, 20.6, -9.6)], [Vector3(1.4, 16.0, 7.0), Vector3(2.2, 20.0, 9.6)]]
			s["knik"] = -0.10
		"schrikB":
			s["voet"] = [Vector3(1.0, 0, -3.4), Vector3(0.4, 0, 3.4)]
			s["arm"] = [[Vector3(2.2, 13.8, -6.6), Vector3(4.4, 18.4, -5.4)], [Vector3(2.2, 13.6, 6.6), Vector3(4.6, 18.0, 5.6)]]
			s["borst"] += Vector3(-0.4, -0.3, 0)
			s["kop"] += Vector3(-0.4, -0.5, 0)
		"juichA":
			s["voet"] = [Vector3(3.2, 0.6, -3.4), Vector3(-1.8, -0.4, 3.0)]
			s["arm"] = [[Vector3(0.8, 18.0, -7.0), Vector3(1.4, 24.2, -9.4)], [Vector3(0.6, 17.8, 7.0), Vector3(0.8, 23.8, 9.6)]]
			s["knik"] = -0.10
		"juichB":
			s["arm"] = [[Vector3(1.0, 16.8, -7.4), Vector3(2.6, 21.6, -11.0)], [Vector3(0.8, 16.6, 7.4), Vector3(2.2, 21.2, 11.0)]]
			s["scheef"] = 0.06
		"praatA":
			s["arm"][1] = [Vector3(2.2, 11.4, 5.8), Vector3(5.6, 14.2, 6.4)]
			s["scheef"] = 0.05
		"wijs": s["arm"][0] = [Vector3(4.4, 14.6, -5.6), Vector3(9.6, 16.2, -8.6)]
		"wuifA": s["arm"][0] = [Vector3(1.8, 14.6, -7.2), Vector3(2.4, 21.4, -9.0)]
		"wuifB": s["arm"][0] = [Vector3(1.8, 14.6, -7.4), Vector3(3.4, 20.4, -12.0)]
		"zit":
			s.merge({"soort": "zit", "heup": Vector3(-1.8, 4.0, 0), "borst": Vector3(-1.0, 11.0, 0), "kop": Vector3(0.4, 19.6, 0),
				"voet": [Vector3(6.6, 0.4, -4.2), Vector3(6.6, 0.4, 4.2)], "arm": [[Vector3(1.6, 8.6, -5.4), Vector3(4.8, 6.6, -3.0)], [Vector3(1.6, 8.4, 5.4), Vector3(4.9, 6.2, 3.0)]],
				"staart": [Vector3(-5.2, 2.4, 0), Vector3(-9.0, 1.7, 4.0), Vector3(-7.6, 1.7, 9.4), Vector3(-2.4, 1.7, 13.0), Vector3(3.4, 1.8, 13.4)]}, true)
		"hap1": s["arm"] = [[Vector3(1.8, 12.0, -5.8), Vector3(5.2, 13.0, -2.8)], [Vector3(1.8, 11.8, 5.8), Vector3(5.4, 12.6, 2.6)]]
		"hap2":
			s["arm"] = [[Vector3(2.4, 13.4, -6.4), Vector3(6.4, 17.0, -3.0)], [Vector3(2.4, 13.2, 6.4), Vector3(6.6, 16.6, 2.8)]]
			s["knik"] = -0.10
		"staartwijs":
			var k := -1.0 if achter else 1.0
			s["staart"] = [Vector3(-4.2, 5.8, 0), Vector3(-8.8, 7.4, k * 1.6), Vector3(-13.0, 11.8, k * 4.4), Vector3(-17.0, 17.0, k * 7.2), Vector3(-20.8, 22.4 if not achter else 26.0, k * 9.8)]
			s["arm"][0] = [Vector3(0.4, 11.2, -6.4), Vector3(2.4, 9.0, -3.8)]
			s["draai"] = -0.10 if achter else 0.30
			s["scheef"] = 0.08
		"schildertA", "schildertB":
			var t := 0.0 if naam == "schildertA" else 1.0
			s["staart"] = [Vector3(-4.2, 5.8, 0), Vector3(-9.0, 4.8, 1.6), Vector3(-13.6, 7.6, 3.6), Vector3(-14.4 + t, 12.8 + t, 5.0), Vector3(-11.6 + t, 15.2 + t, 6.2), Vector3(-10.6 + t, 12.4 + t, 8.4)]
			if achter: s["staart"] = [Vector3(-4.2, 5.8, 0), Vector3(-9.0, 5.6, -1.6), Vector3(-13.4, 10.4, -3.8), Vector3(-13.6 + t, 16.6 + t, -5.8), Vector3(-11.4 + t, 18.8 + t, -7.2), Vector3(-10.6 + t, 15.8 + t, -9.0)]
			s["draai"] = -0.36 if achter else 0.40
		"luciferA": s["arm"] = [[Vector3(1.6, 12.2, -5.2), Vector3(5.0, 13.2, -1.8)], [Vector3(1.6, 11.8, 5.2), Vector3(5.2, 12.4, 1.8)]]
		"luciferM": s["arm"] = [[Vector3(2.0, 13.0, -6.0), Vector3(5.6, 14.6, -4.8)], [Vector3(1.6, 11.8, 5.2), Vector3(5.2, 12.4, 1.8)]]
		"luciferB": s["arm"] = [[Vector3(2.4, 13.8, -6.4), Vector3(5.6, 17.6, -7.8)], [Vector3(1.6, 11.6, 5.2), Vector3(5.0, 11.2, 2.0)]]
		"raam":                                              # in zijn raam: de poten over de vensterbank (de rand ligt op x 3, y 11)
			s["borst"] = Vector3(0.6, 14.6, 0)
			s["kop"] = Vector3(3.6, 22.6, 0)
			s["knik"] = 0.06
			s["arm"] = [[Vector3(3.0, 13.4, -5.6), Vector3(4.8, 10.6, -5.2)], [Vector3(3.0, 13.4, 5.6), Vector3(4.8, 10.6, 5.2)]]
			s["staart"] = [Vector3(-4.2, 5.8, 0), Vector3(-6.0, 4.0, 0), Vector3(-8.0, 3.0, 0), Vector3(-9.0, 2.0, 0), Vector3(-10.0, 2.0, 0)]
		"theepot":
			s["arm"] = [[Vector3(2.2, 11.8, -6.0), Vector3(6.4, 10.4, -4.4)], [Vector3(2.2, 11.6, 6.0), Vector3(6.6, 10.0, 4.4)]]
			s["knik"] = -0.08
			s["borst"] += Vector3(-0.5, 0, 0)
			s["kop"] += Vector3(-0.6, 0, 0)
	if p["staart"] == "laag" and s["soort"] == "op":        # over de vloer: opzij, en van achteren naar je toe
		s["staart"] = [Vector3(-4.0, 5.6, 0), Vector3(-7.4, 3.2, 0.6), Vector3(-10.4, 1.8, 1.4), Vector3(-13.8, 1.8, 1.0), Vector3(-16.6, 3.0, -0.2)] if achter else [Vector3(-4.0, 5.4, 0), Vector3(-7.6, 3.0, 2.6), Vector3(-9.0, 1.7, 6.8), Vector3(-7.4, 1.6, 11.0), Vector3(-8.0, 2.0, 15.0)]
	if naam in ["schrikA", "schrikB"]:
		s["staartdik"] = 2.8 if naam == "schrikA" else 2.5
		var k := -1.0 if achter else 1.0
		s["staart"] = [Vector3(-4.0, 6.2, 0), Vector3(-8.4, 7.0, k * 2.0), Vector3(-11.6, 11.2, k * 4.6), Vector3(-13.0, 16.8, k * 6.6), Vector3(-15.4, 21.6, k * 8.6)]
	var stap := int(p["stap"])                              # lopen: een voet voor, de andere van de grond, en de armen de andere kant op
	if stap > 0:
		var k := 1.0 if stap == 1 else -1.0
		s["voet"] = [Vector3(1.0 + k * 3.3, 0.9 if k < 0.0 else 0.0, -2.4), Vector3(1.0 - k * 3.3, 0.9 if k > 0.0 else 0.0, 2.4)]
		if naam != "theepot": s["arm"] = [[Vector3(0.6 - k * 1.4, 10.8, -5.2), Vector3(2.6 - k * 3.4, 8.0, -4.8)], [Vector3(0.6 + k * 1.4, 10.8, 5.2), Vector3(2.6 + k * 3.4, 8.0, 4.8)]]
	elif p.get("zweef", 0):
		s["voet"] = [Vector3(1.6, 1.6, -2.4), Vector3(0.6, 0, 2.4)]
		for k: String in ["heup", "borst", "kop"]: s[k] += Vector3(0, 0.5, 0)
		if naam != "theepot": s["arm"] = [[Vector3(0.6, 10.6, -5.2), Vector3(2.2, 7.4, -4.8)], [Vector3(0.6, 10.6, 5.2), Vector3(2.2, 7.4, 4.8)]]
	return s

# ------------------------------------------------------------------------------- het lijf

func _lijf() -> void:
	if S.get("soort", "") == "lig":
		super()
		_T = _romp(0.5)
		_kleur(Vector3.ZERO, Vector3(3.4, 13, 13), SCHORT, "lijf")
		_T = Transform3D.IDENTITY
		return
	var h: Vector3 = S["heup"]
	var b: Vector3 = S["borst"]
	var k: Color = C["b"]
	_T = Transform3D.IDENTITY
	_staf(h, (h + b) * 0.5, S["rh"], 3.7, k, "lijf")
	_staf((h + b) * 0.5, b, 3.7, S["rb"], k, "lijf", 1.0)
	_bol(h + Vector3(0.9, 0.6, 0), Vector3(3.9, 4.0, 3.9), k, "lijf", 1.2)                    # een klein buikje
	_staf(b + Vector3(0.4, 1.0, 0), (S["kop"] as Vector3) + Vector3(-0.9, -3.0, 0), 3.2, 2.7, k, "lijf", 1.6)
	_kleur(b + Vector3(3.2, 0.6, 0), Vector3(2.6, 4.6, 2.7), C["l"], "lijf")                  # een lichte bef
	_strepen("op")
	_wijs("rug", b + Vector3(-3.0, 1.0, 0))

func _been(i: int) -> void:
	_T = Transform3D.IDENTITY
	var kant := -1.0 if i == 0 else 1.0
	var voet: Vector3 = S["voet"][i]
	var g := "poot%d" % i
	if S["soort"] == "zit":                                  # benen naar voren: je ziet zijn zolen
		var van_: Vector3 = (S["heup"] as Vector3) + Vector3(1.4, -1.2, kant * 2.2)
		_staf(van_, voet + Vector3(-0.8, 1.7, 0), 2.6, 1.7, C["b"], g)
		_bol(voet + Vector3(0.6, 2.2, 0), Vector3(1.5, 2.3, 1.9), C["l"], g, 0.5)
		return
	var heup: Vector3 = (S["heup"] as Vector3) + Vector3(0.4, -1.4, kant * 2.2)
	_bol(heup, Vector3(3.0, 3.4, 2.3), C["b"], "lijf", 1.2)
	_staf(heup + Vector3(0, -1.0, 0), voet + Vector3(-0.3, 2.0, 0), 2.1, 1.6, C["b"], g)
	_bol(voet + Vector3(0.8, 1.35, 0), Vector3(2.9, 1.45, 1.9), C["l"], g, 0.5)

func _arm(i: int) -> void:
	_T = Transform3D.IDENTITY
	var kant := -1.0 if i == 2 else 1.0
	var arm: Array = S["arm"][i - 2]
	var g := "poot%d" % i
	var schouder: Vector3 = (S["borst"] as Vector3) + Vector3(0.2, 0.9, kant * 2.9)
	_staf(schouder, arm[0], 1.9, 1.6, C["b"], g)
	_staf(arm[0], arm[1], 1.6, 1.45, C["b"], g, 0.5)
	_bol(_hand(i), Vector3(2.0, 1.9, 2.0), C["l"], g, 0.4)

func _hand(i: int) -> Vector3:
	var arm: Array = S["arm"][i - 2]
	return (arm[1] as Vector3) + ((arm[1] as Vector3) - arm[0]).normalized() * 0.5

## Een blauw schort: een lap over zijn buik, een slab, bandjes om zijn hals en om zijn middel, met een strik achter. Er zitten spatten verf op.
func _schort() -> void:
	var h: Vector3 = S["heup"]
	var op := ((S["borst"] as Vector3) - h).normalized()
	var voor := (Vector3.RIGHT - op * op.x).normalized()
	_T = Transform3D(Basis(voor, op, voor.cross(op)), h)
	if S["soort"] == "zit": _blad(Vector3(5.0, -0.6, 0), Vector3(1, -0.16, 0), Vector3(0, 0, 1), Vector3(4.6, 4.7, 1.5), SCHORT, "schort")      # over zijn schoot
	_blad(Vector3(3.5, -0.6, 0), Vector3(0.10, -1, 0), Vector3(0, 0, 1), Vector3(5.0 if S["soort"] == "op" else 3.4, 4.7, 1.5), SCHORT, "schort")
	_blad(Vector3(3.0, 4.8, 0), Vector3(0.10, 1, 0), Vector3(0, 0, 1), Vector3(4.2, 3.3, 1.35), SCHORT, "schort", 1.4)
	for kant: float in [-1.0, 1.0]: _staf(Vector3(3.0, 7.6, kant * 1.9), Vector3(0.6, 10.6, kant * 2.7), 0.7, 0.6, SCHORT_D, "schort")
	_kleur(Vector3(3.6, 2.2, 0), Vector3(2.4, 3.6, 3.0), SCHORT, "lijf")                                     # onder het schort: geen kier waar zijn vacht door schijnt
	_kleur(Vector3(0, 1.9, 0), Vector3(9, 0.7, 9), SCHORT_D, "lijf")
	_kleur(Vector3(4.6, -1.0, 0), Vector3(2.6, 1.9, 2.3), SCHORT.lightened(0.22), "schort")                 # een zak
	for q: Array in [[Vector3(4.6, 6.0, -1.0), 0.8, VERF[1]], [Vector3(4.9, 2.6, 1.6), 0.62, WIT], [Vector3(4.9, -2.6, 2.9), 0.85, VERF[2]], [Vector3(5.0, -3.0, -2.2), 0.7, VERF[1]]]: _kleur(q[0], Vector3(1.8, q[1], q[1]), q[2], "schort")
	for kant: float in [-1.0, 1.0]:                                                                          # de strik op zijn rug
		_bol(Vector3(-4.3, 2.2, kant * 1.5), Vector3(0.9, 1.1, 1.6), SCHORT, "strik", 0.2, Vector3(kant * 0.4, 0, 0))
		_staf(Vector3(-4.2, 1.6, kant * 0.4), Vector3(-4.5, -1.6, kant * 1.5), 0.6, 0.6, SCHORT, "strik")

# ------------------------------------------------------------------- wat hij vasthoudt

func _vast() -> void:
	_T = Transform3D.IDENTITY
	match str(p.get("doet", p["naam"])):
		"hap1", "hap2": _glas((_hand(2) + _hand(3)) * 0.5 + Vector3(0.9, 1.0, 0), 0.0 if p["naam"] == "hap1" else 0.45)
		"schildertA", "schildertB": _kwast()
		"luciferA", "luciferM", "luciferB": _lucifer()
		"theepot": _theepot((_hand(2) + _hand(3)) * 0.5 + Vector3(-0.2, 0.8, 0))

## Een smal glas thee met een blaadje munt, zoals die op zijn theeblad (beeld1/dakspul.gd). Geen brede witte kraag erop: dan is het net een glas bier.
func _glas(m: Vector3, kantel: float) -> void:
	_T = Transform3D(Basis(Vector3.BACK, kantel), m)
	_bus(Vector3(0, 0.4, 0), 2.9, 1.45, 1.85, GLAS, "glas", 0.2)
	_kleur(Vector3(0, 0.0, 0), Vector3(4, 2.0, 4), THEE, "glas")
	_kleur(Vector3(0, 3.3, 0), Vector3(1.4, 0.7, 1.4), THEE, "glas")
	_kleur(Vector3(-0.5, 3.3, -0.5), Vector3(0.95, 0.8, 0.95), MUNT, "glas")
	_T = Transform3D.IDENTITY

## Zijn eigen kwast: het puntje van zijn staart ligt om de steel.
func _kwast() -> void:
	var g: Vector3 = _staartlijn[DEEL - 3]
	var schuin := 0.30 if p["naam"] == "schildertA" else -0.12
	_T = Transform3D(Basis(Vector3.BACK, schuin), g + Vector3(0.2, 0.4, 1.0 if not p["achter"] else -1.0))
	_staf(Vector3(0, -5.4, 0), Vector3(0, 4.6, 0), 0.75, 0.95, HOUT[0], "kwast")
	_staf(Vector3(0, 4.8, 0), Vector3(0, 6.4, 0), 1.3, 1.4, Color("#CFC8D0"), "kwast")
	_staf(Vector3(0, 6.8, 0), Vector3(0, 9.8, 0), 1.7, 0.9, Color("#F3DDB6"), "haar", 0.3)
	_kleur(Vector3(0, 10.2, 0), Vector3(4, 2.4, 4), VERF[0], "haar")
	_T = Transform3D.IDENTITY

func _lucifer() -> void:
	var doos := _hand(3) + Vector3(1.4, 1.3, -0.6)
	_blad(doos, Vector3(0, 0.15, 1), Vector3(0, 1, 0), Vector3(2.9, 2.0, 1.3), Color("#5A89C4"), "doos")      # net zo een als er straks uit het bootje komen: blauw, met een vlam erop
	_kleur(doos, Vector3(3, 1.1, 1.2), Color("#FBD673"), "doos")
	_kleur(doos + Vector3(0, 1.9, 0), Vector3(3, 0.8, 4), Color("#E2C094"), "doos")
	var hand := _hand(2)
	var brandt: bool = p["naam"] == "luciferB"
	var eind := hand + (Vector3(0.6, 4.6, -0.4) if brandt else Vector3(1.6, 1.4, 2.4) if p["naam"] == "luciferA" else Vector3(1.6, 1.4, 1.6))
	_staf(hand + Vector3(0.6, 0.4, 0), eind, 0.55, 0.55, Color("#F1D6AA"), "hout")
	if not brandt: _bol(eind, Vector3(1.0, 1.0, 1.0), Color("#DE6F62"), "hout")
	_wijs("vlam", eind + Vector3(0, 2.4 if brandt else 0.4, 0))

## Een ronde theepot met een tuit en een oor.
func _theepot(m: Vector3) -> void:
	_T = Transform3D(Basis.IDENTITY, m)
	_bol(Vector3.ZERO, Vector3(3.9, 3.5, 4.1), POT[0], "pot")
	_kleur(Vector3(0, 0.2, 0), Vector3(9, 0.8, 9), POT[2], "pot")
	_bol(Vector3(0, 3.4, 0), Vector3(2.2, 0.8, 2.2), POT[1], "pot", 0.2)
	_bol(Vector3(0, 4.7, 0), Vector3(0.9, 0.9, 0.9), POT[2], "pot")
	_staf(Vector3(1.2, -0.2, -3.4), Vector3(2.0, 1.4, -5.8), 1.2, 0.8, POT[0], "tuit", 0.3)
	_staf(Vector3(2.0, 1.4, -5.8), Vector3(2.3, 3.0, -6.6), 0.8, 0.8, POT[0], "tuit", 0.3)
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------- staart en kop

func _staartkleur(i: int) -> Color: return VERF[0] if i >= DEEL - 4 else (C["b"] if i > 14 else super(i))

## Verf: het puntje is blauw, en daaronder zit nog geel en een beetje rood van vanmorgen.
func _verf() -> void:
	_T = Transform3D.IDENTITY
	for q: Array in [[16, Vector3(0.4, 0, 1.2), 1.7, 0], [15, Vector3(-0.4, 1.0, -0.6), 1.3, 1], [14, Vector3(0.6, 0.0, 1.2), 1.2, 1], [11, Vector3(0.2, 0.6, 1.3), 1.0, 2]]:
		_kleur(_staartlijn[q[0]] + q[1], Vector3.ONE * float(q[2]), VERF[q[3]], "staart")

func _staart(l: Array, dik: float) -> void:
	super(l, dik)
	if p["lig"]: _verf()

func _kop(t: Transform3D) -> void:
	super(t)
	_T = t
	for kant: float in [-1.0, 1.0]:                          # vollere wangen dan zijn dochter, met een plukje eraan
		_bol(Vector3(0.8, -2.5, kant * 3.0), Vector3(3.6, 2.8, 3.3), C["b"], "kop", 1.2)
		_staf(Vector3(0.0, -1.4, kant * 5.2), Vector3(-0.8, -3.0, kant * 7.2), 1.3, 0.3, C["b"], "kop", 0.8)
	_bol(Vector3(3.0, -4.3, 0), Vector3(2.4, 1.5, 2.6), C["l"], "kop", 0.8)
	_kleur(Vector3(3.4, -4.6, 0), Vector3(3.6, 2.4, 4.6), C["l"], "kop")

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	var k := {"w": C["l"], "g": Color("#FFEBAA"), "o": Color("#FFAE54")}
	if int(p["mond"]) != 2 and int(p["oog"]) != 4:
		_erop(img, z, "oog", [".www", "w..."], k, o, spiegel, Vector2i(0, -5))
		_erop(img, z, "oog_ver", ["ww.", "..w"], k, o, spiegel, Vector2i(0, -5))
	if p["naam"] == "luciferB": _erop(img, z, "vlam", ["...o...", "...o...", "..oo...", "..ooo..", ".oogoo.", ".ogggo.", ".ogggo.", "..ogo.."], k, o, spiegel, Vector2i(0, -1), true)
	elif p["naam"] == "luciferM": _erop(img, z, "vlam", ["....o....", ".o..g..o.", "..gogog..", "..ogwgo..", "oggwwwggo", "..ogwgo..", "..gogog..", ".o..g..o.", "....o...."], k, o, spiegel, Vector2i.ZERO, true)
