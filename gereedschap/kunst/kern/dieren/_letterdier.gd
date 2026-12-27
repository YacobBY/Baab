# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## Een dier dat van opzij een letter is, in de wereld: de bakker die staand slaapt is Chaa (bakker@slaap.gd), Nabil in de broodkist is Faa (nabil@broodkist.gd).
## Alles staat in een vlak recht naar wie kijkt, en de maten zijn die van de streek in spel/kern/letters.json: x naar rechts, y omhoog, in letterhonderdsten. Zo ligt de letter er vanzelf overheen.
## Wie hiervan erft zet in _init() `schaal` (kunstpixels per letterhonderdste) en `nul` (het punt van de letter dat op (0, 0) komt), en bouwt in model() met _buis en _rond.
## Yasmin, de eend (_yasmin.gd), was de eerste die zo gemaakt is.
const Zet := preload("res://kern/dieren/_zet.gd")
const RECHTS := Vector3(0.70711, 0.0, -0.70711)          ## over het beeld naar rechts ...
const OP := Vector3(-0.40825, 0.81650, -0.40825)         ## ... omhoog ...
const NAAR := Vector3(0.57735, 0.57735, 0.57735)         ## ... en naar wie kijkt
const VER := Vector3(0, 90, 0)                           ## alles een eind boven de vloer: daaronder tekent dier_rond.gd niets
const DIK := 10.5                                        ## halve dikte van de letter met ogen (ui/letterfiguur.gd)

var schaal := 0.3
var nul := Vector2.ZERO
var s := {}

func houding(naam: String) -> Dictionary: return {"hx": 0, "hy": 0, "naam": naam, "mond": 0, "oog": 0}.merged(geg["eigen"].get(naam, {}), true)
func houdingen() -> Array: return geg["eigen"].keys()

func _q(x: float, y: float, d := 0.0) -> Vector3: return VER + RECHTS * (x * schaal / (SX * sqrt(2.0))) + OP * (y * schaal / (SY * sqrt(6.0))) + NAAR * d
func _r(r: float) -> float: return r * schaal / (SX * sqrt(2.0))

## Een vloeiende buis door de punten [x, y, straal, dichterbij].
func _buis(pt: Array, k: Color, g: String, vloei := 0.5) -> void:
	var n := pt.size() - 1
	var vorig: Array = pt[0]
	for i in n * 4:
		var t := (i + 1) / 4.0
		var a := mini(int(t), n - 1)
		var w: Array = []
		for j in 4: w.append(cubic_interpolate(pt[a][j], pt[a + 1][j], pt[maxi(a - 1, 0)][j], pt[mini(a + 2, n)][j], t - a))
		_staf(_q(vorig[0], vorig[1], vorig[3]), _q(w[0], w[1], w[3]), _r(maxf(vorig[2], 0.4)), _r(maxf(w[2], 0.4)), k, g, vloei)
		vorig = w

## Een ei in het vlak: midden, halve breedte, halve hoogte, dichterbij; `scheef` draait hem (+ = linksom).
func _ei(x: float, y: float, rx: float, ry: float, d: float, k: Color, g: String, vloei := 0.0, scheef := 0.0) -> void:
	_blad(_q(x, y, d), RECHTS * cos(scheef) + OP * sin(scheef), OP * cos(scheef) - RECHTS * sin(scheef), Vector3(_r(rx), _r(ry), _r(minf(rx, ry))), k, g, vloei)

## Kleurt een ei in het vlak op groep g.
func _tint(x: float, y: float, rx: float, ry: float, k: Color, g: String, scheef := 0.0) -> void:
	_vlek.append([Transform3D(_vlak(RECHTS * cos(scheef) + OP * sin(scheef), OP * cos(scheef) - RECHTS * sin(scheef)), _q(x, y)).affine_inverse(), Vector3(_r(rx), _r(ry), 40.0), k, g])

func _punten(l: Dictionary) -> void: for n: String in l: _punt[n] = _q(l[n][0], l[n][1], l[n][2] if l[n].size() > 2 else 12.0)

## Hij draait niet om: elke kant is dezelfde plaat.
func plaat(naam: String, _rot: int) -> Art.Plaat:
	var pl := super(naam, 0)
	var o := _naar(_q(nul.x, nul.y), 0)
	return Art.Plaat.new(pl.img, pl.dx - roundi(o.x), pl.dy - roundi(o.y))

## Een punt van de letter, in kunstpixels vanaf (0, 0).
func plek(x: float, y: float) -> Vector2: return Vector2(x - nul.x, nul.y - y) * schaal
func ankerpunten(naam: String) -> Dictionary:
	_bouw(naam)
	var o := _naar(_q(nul.x, nul.y), 0)
	var b := _naar(_punt["bek"], 0) - o
	return {"bek": [0, 1, 2, 3].map(func(_i: int) -> Array: return [roundi(b.x), roundi(b.y)])}

## Het vak waar de letter ligt, met de dikte van zijn lijn: [links, boven, breed, hoog] vanaf (0, 0). `om` = de letter in letterhonderdsten [links, boven, rechts, onder].
func vak(om: Array) -> Array:
	var a := plek(om[0], om[1])
	var b := plek(om[2], om[3])
	return [snappedf(a.x, 0.1), snappedf(a.y, 0.1), snappedf(b.x - a.x, 0.1), snappedf(b.y - a.y, 0.1)]
