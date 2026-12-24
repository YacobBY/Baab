# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/nabil.gd"
## Nabil met een pakje aan zijn slurf: bruin papier met een touwtje. Zo loopt en praat hij ook. Heeft hij ook het bankje nog op zijn rug, dan is hij nabil@bankje.gd.
##   wiebelt      (A en B) hij wuift met zijn slurf, en het pakje zwaait mee; `wuif` is hetzelfde
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "sip", "schrikA", "schrikB", "wiebeltA", "wiebeltB"]
const PAPIER := Color("#D8AE7E")
const TOUW := Color("#FFF6E4")

## Zijn slurf is een haakje; het pakje hangt aan de bocht.
const DRAAGT := {
	"": [[28.5, 20, 7.5], [32.4, 16.6, 7.4], [36.0, 15.6, 7.2], [39.4, 17.0, 6.8], [41.0, 20.4, 6.4]],
	"praatA": [[28.5, 20, 7.5], [32.8, 17.4, 7.4], [36.8, 17.2, 7.0], [40.2, 19.2, 6.4], [41.2, 22.8, 6.0]],
	"kijk": [[28.5, 20, 7.5], [32.2, 16.6, 8.0], [35.4, 15.6, 8.8], [38.2, 17.0, 10.0], [39.0, 20.4, 10.8]],
	"blijA": [[28.5, 20, 7.5], [33.0, 16.8, 7.2], [37.0, 17.2, 6.6], [39.6, 20.4, 5.8], [39.4, 24.0, 5.4]],
	"blijB": [[28.5, 20, 7.5], [33.0, 16.6, 7.2], [37.2, 16.4, 6.6], [40.4, 18.8, 5.8], [41.0, 22.4, 5.4]],
	"sip": [[28.5, 20, 7.5], [32.0, 15.4, 7.6], [35.2, 12.8, 7.8], [38.4, 12.8, 7.8], [40.4, 15.4, 7.6]],
	"wiebeltA": [[28.5, 20, 7.5], [33.5, 17.2, 7.0], [37.8, 19.4, 6.2], [39.4, 25.0, 5.2], [38.2, 30.6, 4.2]],
	"wiebeltB": [[28.5, 20, 7.5], [33.5, 17.2, 7.0], [38.4, 18.8, 5.6], [41.6, 23.4, 3.6], [43.2, 28.8, 1.4]],
}

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"wiebeltA": {"mond": 1, "oor": "perk"}, "wiebeltB": {"mond": 1, "oor": "vooruit"}}
	g["ook"] = {}
	for h: String in ["A", "B"]: g["ook"]["%s/wuif%s" % [id, h]] = "wiebelt" + h
	g["ook"][id + "/wuif"] = "wiebeltA"
	g["los"] = {}
	g.erase("alleen_voor")
	return g

func houdingen() -> Array: return HEEFT

func _slurfstand(_naam: String) -> Array: return DRAAGT.get(p["naam"], DRAAGT["blijA" if str(p["naam"]).begins_with("schrik") else ""])

func _slurf(K: Transform3D) -> void:
	super(K)
	var q := _slurfstand("")
	var haak: Vector3 = K * Vector3(q[2][0], q[2][1], q[2][2]).lerp(Vector3(q[3][0], q[3][1], q[3][2]), 0.5)
	var zwaai: Vector3 = {"loopA": Vector3(0.8, 0, 0.8), "loopB": Vector3(-0.8, 0, -0.8), "wiebeltA": Vector3(-1.4, 0.2, 0), "wiebeltB": Vector3(1.6, 0.4, 0), "schrikA": Vector3(1.4, 0.6, -1.0)}.get(p["naam"], Vector3.ZERO)
	var m := haak + Vector3(0, -7.0, 0) + zwaai
	m.y = maxf(m.y, 3.3)                                     # laat hij zijn kop hangen, dan staat het pakje op de grond
	_pakje(haak, m)

func _pakje(haak: Vector3, m: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_staf(haak + Vector3(0, 1.4, 0), m + Vector3(0, 3.0, 0), 0.5, 0.5, TOUW, "touw")
	_doos(m, Vector3(3.9, 3.0, 3.7), PAPIER, "pakje", 0.7)
	_kleur(m, Vector3(0.62, 9, 9), TOUW, "pakje")
	_kleur(m, Vector3(9, 9, 0.62), TOUW, "pakje")
	for kant: float in [-1.0, 1.0]: _bol(m + Vector3(kant * 1.1, 3.5, kant * -1.1), Vector3(1.3, 0.7, 0.9), TOUW, "strikje", 0.2, Vector3(0, PI / 4.0, 0))
