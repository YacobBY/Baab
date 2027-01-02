# SPDX-License-Identifier: GPL-3.0-or-later
class_name WaarBeeld
extends RefCounted
## Het plaatje van de derde deur (docs/REEKS.md): een ding van licht (een huis, een kist, een bed, een deur), en iemand erin, erop, eronder, erachter, ervoor of erboven. Verandert het
## kleine woord, dan springt die iemand naar zijn nieuwe plek. Het hangt op een bordje onder het bord (kern/regie/waar.gd), of ligt op een kaart van een spelletje (spelletjes/waarspel.gd).
##   var b := WaarBeeld.new()      b.zet("kist", "in")      b.zet("kist", "achter")     b.teken(op, hoog, t)
## Alles in kunstpixels, met het midden van de onderkant op (0, 0). `rel` "" = hij is er (nog) niet.

const LICHT := Color("fff0b0")
const VOL := Color(0.16, 0.13, 0.28, 0.92)   ## het ding is dicht: wat erachter zit zie je niet
const HUP_S := 0.45
const WIE := 26.0                      ## zo groot is zijn hoofd
## Per ding: de lijnen (een rij punten is een lijn), wat dicht is (rechthoeken: x, y, b, h), en waar iemand is bij elk klein woord (het midden van zijn hoofd).
const DING := {
	"kist": {"lijnen": [[[-26, 0], [-26, -30], [26, -30], [26, 0], [-26, 0]], [[-26, -22], [26, -22]], [[-3, -22], [-3, -16], [3, -16], [3, -22]]], "dicht": [[-26, -30, 52, 30]],
		"in": [0, -11], "in_klein": 0.72, "op": [0, -41], "achter": [24, -34], "voor": [-24, -10], "onder": [0, -6], "boven": [0, -66]},
	"bed": {"lijnen": [[[-34, 0], [-34, -34]], [[34, 0], [34, -24]], [[-34, -14], [34, -14]], [[-34, -24], [34, -24]], [[-34, -34], [-22, -34], [-22, -24]], [[-30, -24], [-30, -29], [-12, -29], [-12, -24]]], "dicht": [[-34, -24, 68, 10]],
		"in": [4, -35], "op": [4, -37], "achter": [30, -27], "voor": [-40, -11], "onder": [2, -7], "boven": [0, -66]},
	"huis": {"lijnen": [[[-26, 0], [-26, -32], [0, -52], [26, -32], [26, 0], [-26, 0]], [[-30, -29], [0, -52], [30, -29]], [[-6, 0], [-6, -16], [6, -16], [6, 0]], [[7, -29], [7, -13], [23, -13], [23, -29], [7, -29]]], "dicht": [[-26, -32, 52, 32]],
		"in": [15, -21], "in_klein": 0.56, "op": [-10, -58], "achter": [32, -44], "voor": [-30, -11], "onder": [0, -6], "boven": [8, -80]},
	"deur": {"lijnen": [[[-14, 0], [-14, -56], [14, -56], [14, 0], [-14, 0]], [[8, -28], [10, -28]], [[-10, -50], [10, -50], [10, -36], [-10, -36], [-10, -50]]], "dicht": [[-14, -56, 28, 56]],
		"in": [0, -30], "op": [0, -66], "achter": [16, -30], "voor": [-18, -11], "onder": [0, -6], "boven": [0, -78]}}
const ACHTER := ["in", "achter", "onder"]      ## dan staat het ding ervoor

var ding := "kist"
var wie := "rana"                      ## een plaatje van licht (beeld/licht)
var rel := ""
var _van := Vector2.ZERO
var _sinds := -1.0                     ## wanneer hij ging springen (de tijd van het bord); -1 = hij staat
var _nu := 0.0

func zet(ding_: String, rel_: String, meteen := false) -> void:
	var was := plek() if rel != "" and ding == ding_ else Vector2.INF
	ding = ding_
	rel = rel_
	if rel == "" or meteen or was == Vector2.INF: _sinds = -1.0
	else:
		_van = was
		_sinds = _nu

func _doel() -> Vector2:
	var p: Array = DING[ding].get(rel, [0, -40])
	return Vector2(p[0], p[1])

## Waar zijn hoofd nu is: onderweg met een boog.
func plek() -> Vector2:
	if _sinds < 0.0 or Hoofd.rust: return _doel()
	var e := clampf((_nu - _sinds) / HUP_S, 0.0, 1.0)
	return _van.lerp(_doel(), smoothstep(0.0, 1.0, e)) + Vector2(0, -22.0 * sin(e * PI))
func springt() -> bool: return _sinds >= 0.0 and _nu - _sinds < HUP_S

## `hoog`: zoveel kunstpixels is er boven (0, 0) vrij. Is dat weinig, dan wordt alles kleiner. `laag`: 0 = alles; 1 = het ding, en wie erachter zit; 2 = alleen wie ervoor of erop zit
## (in het verhaal ligt dat boven de plank van Stip: zo blijft ze te zien).
func teken(op: CanvasItem, hoog: float, t: float, midden := Vector2.ZERO, laag := 0) -> void:
	_nu = t
	var s := clampf(hoog / 84.0, 0.45, 1.25)
	var naar := func(p: Vector2) -> Vector2: return midden + p * s
	var hoofd := func() -> void:
		if rel == "" or not Platen.heeft("licht", wie): return
		var q := Platen.plaat("licht", wie)
		var g := WIE * s * (0.8 if rel == "onder" else float(DING[ding].get("in_klein", 1.0)) if rel == "in" and not springt() else 1.0)
		var m: Vector2 = naar.call(plek() + Vector2(0, sin(t * 2.2) * 1.2 if not Hoofd.rust and not springt() else 0.0))
		op.draw_texture_rect(q.tex, Rect2(m - Vector2(g, g) * 0.5, Vector2(g, g)), false)
	var achter: bool = rel in ACHTER and not springt() and not (rel == "in" and DING[ding].has("in_klein"))      # in het huis zie je haar door het raam, in de kist door het hout heen
	if laag == 2:
		if not achter: hoofd.call()
		return
	if achter: hoofd.call()
	for v: Array in DING[ding]["dicht"]: op.draw_rect(Rect2(naar.call(Vector2(v[0], v[1])), Vector2(v[2], v[3]) * s), VOL if not (rel == "onder" and ding != "bed") else Color(VOL, 0.5))
	for l: Array in DING[ding]["lijnen"]:
		var pts := PackedVector2Array()
		for p: Array in l: pts.append(naar.call(Vector2(p[0], p[1])))
		op.draw_polyline(pts, Color(LICHT, 0.28), 4.0 * s)
		op.draw_polyline(pts, LICHT, 1.6 * s)
	if not achter and laag == 0: hoofd.call()
