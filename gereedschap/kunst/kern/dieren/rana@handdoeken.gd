# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana.gd"
## Rana met een stapel handdoeken in haar armen: een blauwe, een witte, een gele en een groene. Ze loopt op haar achterpoten, en kijkt er net overheen. Zo praat, kijkt en zit ze ook.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "sip", "zit"]
const DOEKEN := [Color("#6FA3DC"), Color("#FFF6E8"), Color("#F6CF72"), Color("#8ECDB6")]      ## van onder naar boven
const SCHEEF := [Vector2(0.0, 0.0), Vector2(0.5, -0.7), Vector2(-0.3, 0.6), Vector2(0.4, -0.2)]      ## en niet netjes op elkaar

func houdingen() -> Array: return HEEFT

func _stand() -> Dictionary:
	var s := super()
	var naam := str(p["naam"])
	var zit: bool = p["zit"]
	s.erase("rug")
	s["soort"] = "zit" if zit else "op"
	s["heup"] = Vector3(-4.6, 4.8, 0) if zit else Vector3(-2.4, 6.8, 0)
	s["borst"] = Vector3(-1.6, 11.8, 0) if zit else Vector3(-1.4, 13.2, 0)
	s["rh"] = 4.4
	s["rb"] = 3.6
	s["kop"] = (s["borst"] as Vector3) + Vector3(0.8 + hx * 0.3, 8.4 + hy * 0.4, 0)
	s["knik"] = -0.10 if naam in ["praatA", "blijB"] else 0.24 if naam == "sip" else -0.02
	s["scheef"] = {"kijk": 0.16, "blijA": 0.10, "blijB": -0.08}.get(naam, 0.05)
	if naam == "kijk": s["draai"] = -0.05 if p["achter"] else 0.55
	var kant := 1.0 if naam == "loopA" else -1.0 if naam == "loopB" else 0.0
	if zit: s["poot"] = {0: Vector3(1.6, 0, -4.2), 1: Vector3(1.6, 0, 4.2)}
	else: s["poot"] = {0: Vector3(1.0 + kant * 2.8, 1.0 if kant < 0.0 else 0.0, -2.6), 1: Vector3(1.0 - kant * 2.8, 1.0 if kant > 0.0 else 0.0, 2.6)}
	if p.get("zweef", 0): s["poot"][0].y = 1.2
	s["knie"] = {}
	var m := _stapel(s)
	for i in 2:                                          # haar armen om de stapel heen, haar pootjes eronder
		var z := -1.0 if i == 0 else 1.0
		s["knie"][2 + i] = (s["borst"] as Vector3) + Vector3(2.6, -2.6, z * 4.8)
		s["poot"][2 + i] = m + Vector3(1.6, 0.0, z * 4.4)
	s["los"] = [2, 3]
	if naam.begins_with("loop"): s["staart"] = [Vector3(-6.0, 6.4, 0), Vector3(-10.0, 6.6, 0.4), Vector3(-13.0, 10.0, kant * 1.4), Vector3(-13.6, 14.6, kant * 2.0), Vector3(-16.0, 18.0, kant * 2.6)]
	elif not zit:
		var tz: float = {"l": -1.4, "r": 1.4}.get(p["staart"], 0.0)
		s["staart"] = [Vector3(-6.0, 6.0, 0), Vector3(-9.8, 4.6, 0.6), Vector3(-13.0, 6.6, 1.0 + tz), Vector3(-13.0, 11.6, 1.0 + tz * 1.6), Vector3(-15.4, 15.6, 1.4 + tz * 2.0)]
	return s

## Waar de onderste handdoek ligt.
func _stapel(s: Dictionary) -> Vector3: return (s["borst"] as Vector3) + Vector3(6.8, -4.2, 0)

func _kleed() -> void:
	super()
	_T = Transform3D(Basis(Vector3.BACK, -0.06), _stapel(S))
	for i in DOEKEN.size():
		var m := Vector3(SCHEEF[i].x, 0.8 + i * 2.5, SCHEEF[i].y)
		var kl: Color = DOEKEN[i]
		_doos(m, Vector3(3.5, 1.25, 4.7), kl, "doek%d" % i, 1.1)
		_kleur(m + Vector3(0, -1.2, 0), Vector3(9, 0.55, 9), kl.darkened(0.20), "doek%d" % i)                                        # de vouw
		for z: float in [-3.0, 3.0]: _kleur(m + Vector3(0, 0, z), Vector3(9, 9, 0.42), Color.WHITE if i != 1 else DOEKEN[0], "doek%d" % i)      # streepjes bij de rand
	var top := Vector3(SCHEEF[3].x + 3.4, 0.8 + 3 * 2.5 - 1.6, 1.2)                                                                    # een punt hangt over de stapel
	_doos(top, Vector3(0.55, 2.6, 1.9), DOEKEN[3], "punt", 0.5)
	_kleur(top + Vector3(0, -1.5, 0), Vector3(9, 0.42, 9), Color.WHITE, "punt")
	_T = Transform3D.IDENTITY
