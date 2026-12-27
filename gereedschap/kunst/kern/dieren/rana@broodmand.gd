# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana.gd"
## Rana in de broodmand (verhaal 5, hoofdstukje 2), recht van voren, met haar poten over de rand. De mand zit in het plaatje. (0, 0) = de vloer, midden onder de mand.
##   hap (1 en 2)      ze knabbelt aan de korst in haar poot;  staart (A en B)  het deksel is dicht, en haar staart steekt eruit;  dicht  alleen de mand;  leeg  open, en ze is eruit
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "schrikA", "schrikB", "hap1", "hap2", "staartA", "staartB", "dicht", "leeg"]
const RIET := Color("#DDB071")
const RIET_D := Color("#B07F47")
const DOEK := Color("#F4F0E6")
const RUIT := Color("#7DB0D8")
const KORST := Color("#DE9A4E")
const KRUIM := Color("#F6DDAE")
const HOOG := 8.6

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"staartA": {}, "staartB": {}, "dicht": {}, "leeg": {}}
	g["ook"] = {"staart": "staartA"}
	g["los"] = {}
	g["alleen_voor"] = HEEFT
	return g

func houdingen() -> Array: return HEEFT
func _zonder() -> bool: return str(p["naam"]).trim_suffix("~") in ["staartA", "staartB", "dicht", "leeg"]

func model() -> void:
	if _zonder():
		var naam := str(p["naam"])
		if naam.begins_with("staart"):
			var k := 1.0 if naam == "staartA" else -1.0
			S = _stand()
			_staart([Vector3(2.0, 8.0, -2.0), Vector3(4.6, 12.0, -4.6), Vector3(5.4 + k, 16.0, -5.4 - k), Vector3(4.0 + k * 1.6, 19.6, -4.0 - k * 1.6), Vector3(6.0 + k * 2.0, 22.4, -6.0 - k * 2.0)], 1.6)
		Zet.zonder_kop(self)
	else:
		super()
		Zet.om(self, Transform3D(Basis(Vector3.UP, 0.34 - PI / 4.0), Vector3(-0.6, 2.4, -0.6)))
		_vorm = _vorm.filter(func(v: Dictionary) -> bool: return not (v["g"] as String) in ["poot0", "poot1", "bil1", "staart"])
	_mandje()

func _stand() -> Dictionary:
	var s := super()
	if _zonder(): return s
	_zittend(s)
	var naam := str(p["naam"])
	s["poot"][2] = Vector3(8.8, 8.0, -5.8)
	s["poot"][3] = Vector3(7.6, 8.0, 5.4)
	s["knie"][2] = Vector3(4.8, 8.8, -6.2)
	s["knie"][3] = Vector3(4.0, 8.8, 5.8)
	if naam in ["rust", "knipper", "kijk", "praatA", "praatB", "hap1", "hap2"]:       # een poot met een korst
		s["poot"][3] = Vector3(9.4, 11.0, 5.2) if not naam in ["hap1", "hap2"] else Vector3(9.6, 14.2, 2.2 if naam == "hap2" else 3.0)
		s["knie"][3] = Vector3(5.2, 9.2, 6.8)
	if naam.begins_with("schrik"):
		s["poot"][2] = Vector3(6.4, 18.0, -9.4); s["knie"][2] = Vector3(4.0, 12.6, -8.0)
		s["poot"][3] = Vector3(5.4, 18.0, 9.0); s["knie"][3] = Vector3(3.2, 12.6, 7.6)
	s["los"] = [2, 3]
	s["knik"] = {"praatA": -0.06, "blijA": -0.04, "blijB": 0.04, "hap1": 0.10, "hap2": 0.02}.get(naam, 0.0)
	s["scheef"] = {"kijk": 0.15, "blijA": 0.08, "blijB": -0.08, "hap2": 0.06}.get(naam, 0.0)
	return s

func _kleed() -> void:
	super()
	var naam := str(p["naam"])
	if not naam in ["rust", "knipper", "kijk", "praatA", "praatB", "hap1", "hap2"]: return
	var m: Vector3 = (S["poot"][3] as Vector3) + Vector3(1.6, 1.8, -0.6)
	_bol(m, Vector3(2.0, 1.7, 2.9), KORST, "korst")
	_kleur(m + Vector3(0.6, 0.4, -2.2), Vector3(3.0, 1.5, 1.4), KRUIM, "korst")

## Een ronde mand van riet, met een geruite doek over de rand. Het deksel ligt erop, of leunt erachter.
func _mandje() -> void:
	_T = Transform3D.IDENTITY
	var dicht: bool = str(p["naam"]).begins_with("staart") or p["naam"] == "dicht"
	_bus(Vector3(0, HOOG * 0.5, 0), HOOG * 0.5, 7.4, 9.0, RIET, "mand", 1.2)
	for y: float in [1.6, 3.8, 6.0]: _kleur(Vector3(0, y, 0), Vector3(20, 0.42, 20), RIET_D, "mand")
	for i in 14:
		var h := TAU * i / 14.0
		_kleur(Vector3(cos(h) * 8.6, 3.6 + (i % 2) * 2.2 - 1.1, sin(h) * 8.6), Vector3(1.4, 0.9, 1.4), RIET_D.lerp(RIET, 0.4), "mand")
	if not dicht:                            # de rand is een ring: erbinnen zie je haar, of de donkere bodem
		for i in 20:
			var a := TAU * i / 20.0
			var b := TAU * (i + 1) / 20.0
			_staf(Vector3(cos(a) * 8.8, HOOG, sin(a) * 8.8), Vector3(cos(b) * 8.8, HOOG, sin(b) * 8.8), 1.1, 1.1, RIET_D if i % 2 else RIET, "rand", 0.2)
		_kleur(Vector3(0, HOOG + 0.2, 0), Vector3(7.8, 1.6, 7.8), Color("#7A5433"), "mand")
		_doos(Vector3(6.7, HOOG - 2.0, 6.7), Vector3(3.2, 3.0, 0.7), DOEK, "doek", 0.5, Vector3(0, PI / 4.0, 0))      # de punt van een doek over de rand
		_T = Transform3D(Basis(Vector3.UP, PI / 4.0), Vector3(6.7, HOOG - 2.0, 6.7))
		for u: float in [-1.6, 1.6]: _kleur(Vector3(u, 0, 0), Vector3(0.5, 9, 9), RUIT, "doek")
		_kleur(Vector3(0, 0.4, 0), Vector3(9, 0.55, 9), RUIT, "doek")
		_T = Transform3D(Basis(Vector3(1, 0, -1).normalized(), -1.05), Vector3(-7.4, 9.0, -7.4))
		_bus(Vector3.ZERO, 0.8, 8.4, 8.0, RIET, "deksel", 0.6)
	else:
		_T = Transform3D(Basis(Vector3(1, 0, 1).normalized(), 0.16 if str(p["naam"]).begins_with("staart") else 0.0), Vector3(0, HOOG + (1.4 if str(p["naam"]).begins_with("staart") else 0.6), 0))
		_bus(Vector3.ZERO, 0.9, 9.4, 8.6, RIET, "deksel", 0.7)
		_kleur(Vector3(0, 0, 0), Vector3(20, 0.34, 20), RIET_D, "deksel")
		_bol(Vector3(0, 1.8, 0), Vector3(1.6, 1.2, 1.6), RIET_D, "knop")
	_T = Transform3D.IDENTITY

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void: if not _zonder(): super(img, z, o, spiegel)
