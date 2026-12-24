# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana.gd"
## Noera, het rustige zusje van Rana: een kleiner poesje, zilvergrijs met donkere strepen, en een gele strik. Alles wat Rana kan, kan zij ook. Ze staat stil: haar staart hangt
## in een boogje achter haar, ze houdt haar kop recht, en alleen het puntje van haar staart gaat heen en weer. Haar zusje is yara.gd.

func _init() -> void:
	super()
	groot = 0.67
	strik = Color("#F7C443")                   # geel, zoals de verf in ui/eigenbord.gd

func gegevens() -> Dictionary:
	var g := super().merged({"kleuren": {"b": Color("#B9B4C0"), "d": Color("#87819A"), "e": Color("#F4C3C6"), "l": Color("#FFFAF3")}, "loop": [1.5, 0.30, 1.4]}, true)
	g["eigen"].merge({"schudA": SCHUDT, "schudB": SCHUDT})
	return g

func houding(naam: String) -> Dictionary:
	var q := super(naam)
	if q["naam"] in ["rust", "knipper", "kwispelA", "kwispelB", "loopA", "loopM", "loopB"]: q["mond"] = 0
	return q

func _stand() -> Dictionary:
	var s := super()
	var naam := str(p["naam"])
	if naam in ["rust", "knipper", "kijk", "praatA", "praatB", "kwispelA", "kwispelB", "blijA", "blijB"]:
		var tz: float = {"kwispelA": -2.4, "kwispelB": 2.4, "blijA": -1.4, "blijB": 1.4}.get(naam, 0.0)
		s["staart"] = [Vector3(-9.2, 10.8, 0), Vector3(-12.4, 9.2, 0.3), Vector3(-13.8, 5.8, 0.6), Vector3(-15.8, 4.2, 0.8 + tz * 0.4), Vector3(-17.9, 6.8 + absf(tz) * 0.5, 0.8 + tz)]
	match naam:
		"kijk":                                                  # alleen haar kop gaat om
			s["scheef"] = 0.04
			s["draai"] = 0.02 if p["achter"] else 0.62
		"praatA": s["scheef"] = 0.05
	return s

## Een witte bles tussen haar ogen, zoals op haar portret.
func _oren() -> void:
	super()
	_kleur(Vector3(5.0, 1.2, 0), Vector3(2.4, 3.0, 0.85), C["l"], "kop")
