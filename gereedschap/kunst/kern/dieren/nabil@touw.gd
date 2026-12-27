# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/nabil6.gd"
## Nabil aan het touw van de mand (verhaal 7, hoofdstukje 1 en 3). Het touw loopt van het puntje van zijn slurf recht omhoog, 50 hoog; de plek tekent het verder, naar de katrol. Waar het begint staat bij `anker` als `touw`.
##   hijst (A en B)   hij trekt: slurf hoog, en omlaag;  rust, knipper, kijk, praat, blij  hij houdt het vast;  rolt (A en B)  hij rolt het lange touw van de boot op (een rol aan zijn slurf, en geen touw omhoog)
##   schrik (A en B)  "stop": hij laat bijna los
const DIT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "schrikA", "schrikB", "hijstA", "hijstB", "roltA", "roltB"]
const TOUW := Color("#E3C084")
const TOUW_D := Color("#A97C46")
const TREK := {
	"vast": [[28.5, 20, 7.5], [32.5, 15.8, 7.4], [36.6, 15.4, 7.2], [39.4, 18.6, 7.0], [40.2, 22.6, 6.9]],
	"hoog": [[28.5, 20, 7.5], [32.8, 17.0, 7.4], [36.8, 19.0, 7.2], [39.4, 24.6, 7.0], [40.2, 31.0, 6.9]],
	"laag": [[28.5, 20, 7.5], [32.4, 14.6, 7.4], [36.4, 12.0, 7.2], [39.6, 13.0, 7.0], [40.6, 16.0, 6.9]],
}

func gegevens() -> Dictionary:
	var g := super()
	var e := {}
	for h: String in ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "schrikA", "schrikB"]: e[h] = Gasten.pose_van(h).merged({"slurf": "vast", "hop": 0}, true)
	e["hijstA"] = {"slurf": "hoog", "hy": 2, "oor": "vooruit"}
	e["hijstB"] = {"slurf": "laag", "hy": -2, "hx": -2, "oog": 1, "oor": "dicht", "leun": 0.06}
	e["roltA"] = {"slurf": "pen", "oog": -1}
	e["roltB"] = {"slurf": "pen2", "oog": -1}
	g["eigen"] = e
	g["ook"] = {"hijst": "hijstA", "rolt": "roltA"}
	g["alleen_voor"] = DIT
	return g

func houdingen() -> Array: return DIT
func _slurfstand(naam: String) -> Array: return TREK[naam] if TREK.has(naam) else super(naam)

func model() -> void:
	super()
	var naam := str(p["naam"]).trim_suffix("~")
	var m: Vector3 = _punt["bek"]
	_T = Transform3D.IDENTITY
	_wijs("touw", m)
	if naam.begins_with("rolt"):
		var k := 0.0 if naam.ends_with("A") else 0.5
		for rij in 3: for i in 12:
			var a := TAU * (i + k) / 12.0
			var b := TAU * (i + 1 + k) / 12.0
			_staf(m + Vector3(rij * 0.9 - 0.9, -4.4 + sin(a) * 4.4, cos(a) * 4.0), m + Vector3(rij * 0.9 - 0.9, -4.4 + sin(b) * 4.4, cos(b) * 4.0), 0.75, 0.75, TOUW if (i + rij) % 3 else TOUW_D, "rol", 0.0)
		return
	_staf(m + Vector3(0, -7.0, 0), m + Vector3(0, 33.0, 0), 0.75, 0.75, TOUW, "touw")
	for i in 13: _kleur(m + Vector3(0, -5.6 + i * 3.1, 0), Vector3(3, 0.4, 3), TOUW_D, "touw", Vector3(0.7, 0, 0))

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	_bouw(naam)
	if _punt.has("touw"):
		uit["touw"] = []
		for rot in 4:
			var q := _naar(_punt["touw"], 0)
			uit["touw"].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	return uit
