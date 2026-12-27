# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/wachter.gd"
## De wachter in de mand waarmee Nabil hem ophijst (verhaal 7, hoofdstukje 1 tot en met 3), recht van voren. De mand en het touw erboven zitten in het plaatje; het touw is 26 hoog, en de plek tekent het verder.
## (0, 0) = midden onder de mand: schuif het hele dier omhoog en omlaag.
##   schild            alleen zijn schild steekt eruit: hij zit binnen;  gluur  zijn kop tot aan zijn ogen
##   rust              zijn kop en een poot over de rand; praten, knipperen, kijken en zwaaien (wuif) kan zo ook;  leeg  alleen de mand;  nat (A en B, _praat)  het druipt
##   klem (A en B)     hij hangt er half uit, met een poot op de vensterbank links van hem
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wuifA", "wuifB", "schrikA", "schrikB", "schild", "gluur", "nat", "nat_praatA", "nat_praatB", "klemA", "klemB", "klem_praatA", "klem_praatB", "leeg"]
const RIET := [Color("#E3B878"), Color("#BE8C50"), Color("#F5D8A2"), Color("#8F6638")]
const TOUW := Color("#E3C084")
const DRUP := Color("#A9DDEA")

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"schild": {}, "gluur": {}, "nat": {"oog": 0}, "nat_praatA": {"mond": 3}, "nat_praatB": {}, "klemA": {"oog": 4}, "klemB": {"oog": 0}, "klem_praatA": {"mond": 3}, "klem_praatB": {}, "leeg": {}}
	g["ook"] = {"klem": "klemA"}
	return g

func houdingen() -> Array: return HEEFT

func _stand_van(naam: String) -> Dictionary:
	var q := stand(naam)
	q["soort"] = "zit"
	q["hel"] = 0.0
	if naam.begins_with("klem"):
		q.merge({"kop": [7.4, 9.0, 3.4], "scheef": 0.16, "dicht": [[3.4, -1.0, 4.6], [6.4, -2.4, 9.0]], "ver": [[3.0, -2.0, -2.0], [6.0, -3.2, -1.4]], "draai": 0.5}, true)
		if naam == "klemB": q["kop"] = [7.0, 9.6, 3.0]
	elif not naam in ["wuifA", "wuifB", "schrikA", "schrikB", "blijA", "blijB"]:
		q["dicht"] = [[3.0, -2.6, 2.4], [6.2, -2.2, 1.4]]
		q["ver"] = [[3.0, -2.6, -2.4], [6.2, -2.2, -1.4]]
	return q

func model() -> void:
	var naam := str(p["naam"])
	if naam == "leeg": Zet.zonder_kop(self)
	else:
		super()
		if naam == "schild":
			_vorm = _vorm.filter(func(v: Dictionary) -> bool: return str(v["g"]) in ["schild", "rand", "plaat"])
			var om := Basis(Vector3.BACK, -1.38)
			Zet.om(self, Transform3D(om, Vector3(0, 10.6, 0) - om * Vector3(-4.2, 9.8, -1.4)))
			_T = Transform3D(Basis.IDENTITY, Vector3(0, -40, 0))
			_bol(Vector3.ZERO, Vector3.ONE * 0.1, C["b"], "kop")
		else:
			_vorm = _vorm.filter(func(v: Dictionary) -> bool: return not str(v["g"]).begins_with("been") and not str(v["g"]).begins_with("nagelbeen") and v["g"] != "staart" and (naam != "gluur" or not str(v["g"]).contains("arm")))
			Zet.om(self, Transform3D(Basis(Vector3.UP, -0.44), Vector3(-1.0, 2.4 if naam != "gluur" else -10.4, 0)))
	_mand()
	if naam.begins_with("nat"): _nat(0.0 if naam.ends_with("B") else 1.0)

## Een ronde gevlochten mand, zo groot als een bad, met touwen links, rechts en achter hem naar een knoop erboven.
func _mand() -> void:
	_T = Transform3D.IDENTITY
	_bus(Vector3(0, 5.2, 0), 5.0, 8.6, 10.6, RIET[0], "mand", 1.2)
	for i in 4: _kleur(Vector3(0, 1.8 + i * 2.6, 0), Vector3(20, 0.42, 20), RIET[1], "mand")
	for rij in 4: for i in 14:
		var a := TAU * (i + (rij % 2) * 0.5) / 14.0
		var r := 8.9 + rij * 0.6
		_kleur(Vector3(cos(a) * r, 3.1 + rij * 2.6, sin(a) * r), Vector3(0.9, 0.9, 0.9), RIET[2], "mand")
	for i in 20:
		var a := TAU * i / 20.0
		var b := TAU * (i + 1) / 20.0
		_staf(Vector3(cos(a) * 10.4, 10.2, sin(a) * 10.4), Vector3(cos(b) * 10.4, 10.2, sin(b) * 10.4), 1.25, 1.25, RIET[2] if i % 2 else RIET[0], "boord", 0.2)
	var top := Vector3(0, 41, 0)
	for a: float in [-0.72, 2.29, 3.93]: _staf(Vector3(cos(a) * 10.4, 10.4, sin(a) * 10.4), top, 0.55, 0.55, TOUW, "touw%d" % int(a * 10.0))
	_bol(top, Vector3(1.5, 1.7, 1.5), TOUW, "knoop")
	_staf(top, top + Vector3(0, 9, 0), 0.75, 0.75, TOUW, "knoop")

func _nat(k: float) -> void:
	_T = Transform3D.IDENTITY
	for q: Array in [[7.0, 25.0, 7.6], [9.6, 18.0, -3.4], [1.0, 22.0, 11.0], [11.6, 9.0, 3.0], [6.0, 6.0, 10.4]]:
		var m := Vector3(q[0], q[1] - k * 1.4, q[2])
		_staf(m, m + Vector3(0, 1.6, 0), 0.95, 0.3, DRUP, "drup%d" % int(q[1]))

func ankerpunten(naam: String) -> Dictionary:
	for n: String in ["bek", "rug", "bord"]: if not _punt.has(n): _punt[n] = Vector3.ZERO
	return {} if naam in ["leeg", "schild"] else super(naam)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if not str(p["naam"]) in ["leeg", "schild"]: super(img, z, o, spiegel)
