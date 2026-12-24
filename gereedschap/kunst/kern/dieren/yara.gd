# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana.gd"
## Yara, het drukke zusje van Rana: een kleiner poesje, crème met een rossige vlek van Rana en een grijze van Noera, en een blauwe strik. Alles wat Rana kan, kan zij ook. Ze staat
## nooit stil: een pootje omhoog, haar kop scheef, haar staart recht overeind, en kwispelen is bij haar hupsen van de ene poot op de andere. Haar zusje is noera.gd.
##   jojo      (A en B) ze zit, met een poot vooruit, en daaronder gaan twee blauwe jojo's op en neer
const ORANJE := Color("#F0AC6C")
const GRIJS := Color("#A39CB2")
const JOJO := {"b": Color("#4F93DC"), "d": Color("#2F66AD"), "l": Color("#A9D3F7"), "w": Color("#FFFFFF"), "t": Color("#8C6B66")}

func _init() -> void:
	super()
	groot = 0.67
	strik = Color("#4F93DC")                   # blauw, zoals de verf in ui/eigenbord.gd
	trek = ["blos", "effen"]

func gegevens() -> Dictionary:
	var g := super().merged({"kleuren": {"b": Color("#FFF0DC"), "d": Color("#E3A065"), "e": Color("#F7C3BC"), "l": Color("#FFFDF8")}, "loop": [1.5, 0.30, 4.0]}, true)
	g["eigen"].merge({"schudA": SCHUDT, "schudB": SCHUDT, "jojoA": {"zit": 1, "poot": 1, "oor": "perk", "mond": 0}, "jojoB": {"zit": 1, "poot": 1, "oor": "perk", "mond": 1, "hy": 1}})
	g["alleen_voor"] = ["jojoA", "jojoB"]
	return g

func houding(naam: String) -> Dictionary:
	var q := super(naam)
	if q["naam"] in ["rust", "knipper"]: q.merge({"oor": "perk", "mond": 1 if q["naam"] == "rust" else 0}, true)
	return q

func _stand() -> Dictionary:
	var s := super()
	var naam := str(p["naam"])
	var op := [Vector3(-9.4, 11.4, 0), Vector3(-12.4, 13.0, 0), Vector3(-13.0, 17.4, 0), Vector3(-11.8, 21.4, 0), Vector3(-13.6, 24.8, 0)]      # recht overeind, met een haakje
	match naam:
		"rust", "knipper", "praatB":
			s["poot"][3] = Vector3(8.4, 3.0, 2.8)
			s["knie"][3] = Vector3(7.6, 6.8, 2.6)
			s["scheef"] = 0.13
			s["kop"] += Vector3(0, 0.4, 0)
			s["staart"] = op
		"praatA":
			s["poot"][2] = Vector3(8.4, 4.4, -2.8)
			s["knie"][2] = Vector3(7.6, 7.4, -2.6)
			s["scheef"] = -0.10
			s["kop"] += Vector3(0.2, 0.8, 0)
			s["staart"] = op.map(func(q: Vector3) -> Vector3: return q + Vector3(0, 0, (q.y - 11.0) * -0.2))
		"kwispelA", "kwispelB":                                  # hups, van de ene poot op de andere
			var i := 2 if naam == "kwispelA" else 3
			var kant := -1.0 if i == 2 else 1.0
			s["poot"][i] = Vector3(8.2, 4.6, kant * 3.0)
			s["knie"][i] = Vector3(7.6, 7.4, kant * 2.8)
			s["scheef"] = 0.16 * kant
			s["kop"] += Vector3(0, 0.8, kant * 0.6)
			s["staart"] = op.map(func(q: Vector3) -> Vector3: return q + Vector3(0, 0, (q.y - 11.0) * -0.35 * kant))
		"kijk":
			s["scheef"] = 0.22
			s["draai"] = 0.0 if p["achter"] else 0.56
			s["kop"] += Vector3(0, 1.0, 0)
			s["staart"] = op
		"jojoA", "jojoB":
			s["poot"][2] = Vector3(12.8, 16.8 if naam == "jojoB" else 15.8, -8.8)
			s["knie"][2] = Vector3(7.0, 12.4, -6.2)
			s["los"] = [2]
			s["scheef"] = -0.10
			s["knik"] = 0.06
	return s

# ------------------------------------------------------------------ vlekken in plaats van strepen

func _staartkleur(i: int) -> Color: return C["l"] if i >= DEEL - 4 else ORANJE if i > 4 else C["b"]

func _strepen(soort: String) -> void:
	var h: Vector3 = S["heup"]
	var b: Vector3 = S["borst"]
	_T = Transform3D.IDENTITY
	match soort:
		"vier":
			_kleur(h + Vector3(0.2, 2.6, 1.6), Vector3(4.6, 3.8, 4.0), ORANJE, "lijf")
			_kleur(b + Vector3(-1.8, 3.2, -0.6), Vector3(2.8, 2.2, 3.6), GRIJS, "lijf")
		"zit":
			_kleur(h + Vector3(-1.0, 3.6, 2.4), Vector3(4.4, 4.0, 3.6), ORANJE, "lijf")
			_kleur(Vector3(-4.2, 5.4, 5.2), Vector3(4.2, 3.0, 2.8), ORANJE, "bil1")
			_kleur(b + Vector3(-3.0, 1.0, 0.0), Vector3(2.2, 3.0, 3.6), GRIJS, "lijf")
		_:
			_kleur(h + Vector3(-1.4, 2.0, 2.0), Vector3(3.8, 4.0, 3.6), ORANJE, "lijf")
			_kleur(b + Vector3(-2.2, 1.4, -0.4), Vector3(2.6, 3.0, 3.6), GRIJS, "lijf")

## Een rossig oor met een vlek tot over haar oog, en een grijs oor onder haar strik.
func _oren() -> void:
	super()
	_kleur(Vector3(2.4, 3.6, -4.0), Vector3(4.4, 4.2, 3.0), ORANJE, "kop")
	_kleur(Vector3(-1.2, 4.0, 4.6), Vector3(3.8, 3.4, 2.8), GRIJS, "kop")
	for kant: float in [-1.0, 1.0]:
		var hart: Array = _vlek.filter(func(q: Array) -> bool: return q[3] == "oor%d" % kant)
		for q: Array in hart: _vlek.erase(q)
		_kleur(Vector3(0, 6, kant * 5), Vector3(20, 20, 20), ORANJE if kant < 0.0 else GRIJS, "oor%d" % kant)
		_vlek.append_array(hart)                             # het roze hart blijft erbovenop

# ------------------------------------------------------------------ de jojo's

func model() -> void:
	super()
	if not str(p["naam"]).begins_with("jojo"): return
	_T = Transform3D.IDENTITY
	var hand: Vector3 = S["poot"][2]
	_wijs("jojo", hand + Vector3(0.6, -1.4, 0))
	_ruim.assign([hand + Vector3(2, -13, 2), hand + Vector3(6, -10, -6)])

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	if not str(p["naam"]).begins_with("jojo"): return
	var laag := 15 if p["naam"] == "jojoA" else 6
	for x: int in [-4, 3]:
		_erop(img, z, "jojo", range(laag).map(func(_i: int) -> String: return "t"), JOJO, o, spiegel, Vector2i(x, laag / 2), true)
		_erop(img, z, "jojo", [".ddd.", "dllbd", "dlwbd", "dbbbd", ".ddd."], JOJO, o, spiegel, Vector2i(x, laag + 2), true)
