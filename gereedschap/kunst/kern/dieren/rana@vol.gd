# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana.gd"
## Rana tussen de dadels, op de markt van verhaal 3: haar wangen bol, haar poten over de rand van de bak, en het masker van de luipaard op haar kop geschoven. Ze zit recht van voren.
## Ze hoort achter de toonbank, en komt daar niet vandaan: r.zet("rana", "markt/rana_kraam", {"plaat": "rana@vol"}). Rent ze weg, dan is ze weer gewoon `rana`.
##   hap      (1 en 2) ze stopt er nog een in, en kauwt
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "hap1", "hap2"]
const GEEL := Color("#F6C766")
const VLEK := Color("#7A4A40")
const GAT := Color("#3E2C38")

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {}
	g["ook"] = {}
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT

func model() -> void:
	super()
	Zet.om(self, Transform3D(Basis(Vector3.UP, 0.34 - PI / 4.0), Vector3.ZERO))      # recht van voren

func _stand() -> Dictionary:
	var s := super()
	_zittend(s)
	s["poot"][2] = Vector3(8.6, 8.8, -5.6)                       # haar poten over de rand
	s["poot"][3] = Vector3(7.4, 8.8, 5.0)
	s["knie"][2] = Vector3(4.6, 9.4, -6.0)
	s["knie"][3] = Vector3(3.8, 9.4, 5.4)
	s["los"] = [2, 3]
	s["knik"] = {"praatA": -0.05, "blijA": -0.04, "blijB": 0.04, "hap1": 0.12, "hap2": 0.02, "sip": 0.18}.get(p["naam"], 0.0)
	s["scheef"] = {"kijk": 0.15, "blijA": 0.08, "blijB": -0.08, "hap2": 0.06}.get(p["naam"], 0.0)
	return s

func _kop(t: Transform3D) -> void:
	super(t)
	var bol: float = 0.5 if p["naam"] == "praatA" else 1.0        # praat ze, dan zijn ze even wat platter
	_T = t
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.6, -2.9, kant * (4.4 + bol * 0.9)), Vector3(3.2 + bol * 0.6, 2.8 + bol * 0.9, 3.0 + bol * 1.0), C["b"], "kop", 1.0)
	_masker(t)

## Het masker staat schuin op haar voorhoofd en kijkt omhoog.
func _masker(t: Transform3D) -> void:
	_T = t * _stelsel(Vector3(1.6, 9.0, -1.9), -0.62, 0.0, -0.16)      # een stukje van haar strik af, en scheef
	for kant: float in [-1.0, 1.0]:
		_bol(Vector3(-0.4, 4.0, kant * 4.4), Vector3(1.2, 2.0, 2.0), GEEL, "masker")
		_kleur(Vector3(0.6, 4.0, kant * 4.4), Vector3(1.6, 1.0, 1.0), VLEK, "masker")
	_bol(Vector3(0, 0, 0), Vector3(1.7, 4.6, 6.2), GEEL, "masker")
	_kleur(Vector3(1.2, -2.0, 0), Vector3(2.0, 2.2, 3.3), C["l"], "masker")
	for kant: float in [-1.0, 1.0]:
		_kleur(Vector3(1.2, 0.8, kant * 2.4), Vector3(2.0, 1.25, 1.15), GAT, "masker")
		_kleur(Vector3(1.0, 3.0, kant * 1.9), Vector3(2.0, 0.7, 0.8), VLEK, "masker")
		_kleur(Vector3(0.8, 0.2, kant * 5.0), Vector3(2.0, 0.8, 0.7), VLEK, "masker")
	_kleur(Vector3(1.2, -1.0, 0), Vector3(2.0, 0.6, 0.9), VLEK, "masker")
	_T = Transform3D.IDENTITY
