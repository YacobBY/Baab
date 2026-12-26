# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Moenier, de muis die de letter Miem is: zijn rug en zijn kop zijn samen het rondje, en zijn staart hangt recht omlaag. Hij is getekend om de lijn heen die het kind schrijft (letters.gd), dus de
## letter met ogen past er precies overheen: `moenier.vak` in markt.json, en test_moenier.gd meet het na.
## Hij lijkt niet op Stip: grijs, klein, ronde oren naast elkaar, een korte snuit, en een roze staart zonder iets eraan.
##   Muis.moenier({"stand": ""})      "" hij zit met een dadel in zijn poten; "kauwt0" en "kauwt1" hij eet, met een bolle wang; "kijkt" hij kijkt naar jou; "slaapt" hij slaapt, met zijn kop op zijn poten
##                                    hap: wat hij vasthoudt: "dadel", "kruimel" of "" (niets)
##   Muis.plankje({})                 het plankje aan de paal van de dadelkraam
## Voetpunt: waar hij zit, midden op de rand. Alles is op schaal van de markt; in de leeszaal en in de werkplaats zit dezelfde muis.
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Letters := preload("res://plekken/markt/letters.gd")
const R := preload("res://plekken/markt/rijen.gd")

const S := 73.0 / 174.0                       ## kunstpixels per letterhonderdste: samen met zijn staart is hij 73 hoog
const ZIT := Vector2(48, 40)           ## zijn voetpunt op het doek
const NUL := ZIT + Vector2(-18.7, 8.0)      ## waar (0, 0) van de letter ligt
const GRIJS: Array = [Color("#F4F5FA"), Color("#DFE2EC"), Color("#C2C7D6"), Color("#A2A8BC"), Color("#858BA3"), Color("#6C718B"), Color("#565A74"), Color("#44475F"), Color("#34364B"), Color("#272839")]
const ROZE: Array = [Color("#FFE9E6"), Color("#FFD0CF"), Color("#F9B4B8"), Color("#EC969F"), Color("#D47B8A"), Color("#B36377"), Color("#8E4F65"), Color("#6C3E54"), Color("#4F3044"), Color("#392435")]

## Het vak van de letter, vanaf zijn voetpunt.
static func vak() -> Rect2: return Letters.vak("miem_los", S, NUL - ZIT)
static func licht(_x: int, _y: int) -> float: return 0.0

static func moenier(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "")
	var hap: String = p.get("hap", "dadel")
	var v := Vel.new(96, 100)
	var l := Letters.lijn("miem_los", S, NUL)
	var laag := 0
	for i in l.size(): if l[i].y < NUL.y - 20.0 * S: laag = i          # hier begint zijn staart
	var staart: Array = []
	for i in range(maxi(0, laag - 4), l.size()): staart.append([l[i].x, l[i].y])
	v._vorm(Vel._kader(staart).grow(5.0), func(q: Vector2) -> bool:      # dik waar hij begint, en smaller naar zijn punt
		return Vel.tot_lijn(q, staart) <= lerpf(3.3, 2.3, clampf((q.y - staart[0][1]) / (staart[-1][1] - staart[0][1]), 0.0, 1.0)), ROZE, 2, {})
	for i in range(3, staart.size() - 2, 5): v.st([[staart[i][0] - 2.0, staart[i][1]], [staart[i][0] + 1.0, staart[i][1] + 0.4]], 0.8, ROZE, 4, {"kant": false, "lijn": false})
	if stand == "slaapt": _slaapt(v)
	else: _lijf(v, stand, hap)
	v.omlijn(6)
	return v.plaat(Vector2i(ZIT), licht)

static func _lijf(v: Vel, stand: String, hap: String) -> void:
	var m := ZIT + Vector2(-1.0, -13.0)                       # het midden van het rondje
	var knik := Vector2(0, 1) if stand == "kauwt1" else Vector2.ZERO
	# zijn lijf: een bolletje met een donkere rug
	v.ov(m.x - 1.2, m.y + 0.8, 13.8, 12.6, GRIJS, 4)
	v.ov(m.x + 1.6, m.y + 3.4, 9.0, 8.6, GRIJS, 1, {"lijn": false, "kant": false})
	# de oren, naast elkaar
	var k := m + Vector2(5.0, -5.0) + knik
	for q: Array in [[-6.4, -7.6], [3.4, -8.6]]:
		v.ov(k.x + q[0], k.y + q[1], 5.2, 5.2, GRIJS, 4)
		v.ov(k.x + q[0] + 0.2, k.y + q[1] + 0.6, 3.1, 3.1, ROZE, 2, {"lijn": false, "kant": false})
	# de kop, met een korte snuit naar rechts
	v._vorm(Rect2(k - Vector2(10, 10), Vector2(24, 20)), func(q: Vector2) -> bool:
		return ((q - k) / Vector2(9.4, 8.2)).length() <= 1.0 or ((q - k - Vector2(7.4, 2.8)) / Vector2(4.6, 3.8)).length() <= 1.0, GRIJS, 4, {})
	v.ov(k.x + 5.4, k.y + 4.2, 5.6, 3.4, GRIJS, 1, {"lijn": false, "kant": false})
	v.ov(k.x + 11.6, k.y + 1.6, 1.5, 1.4, ROZE, 4, {"lijn": false, "kant": false})
	if stand.begins_with("kauwt"): v.ov(k.x + 3.4, k.y + 4.4, 4.2, 3.4, GRIJS, 2, {"kant": false})
	for q: float in ([4.4] if stand != "kijkt" else [0.2, 7.4]): v.stempel(int(k.x + q) - 1, int(k.y) - 3, ["wkk", "kkk", "kkk", ".k."], {"w": [GRIJS, 0], "k": [GRIJS, 9]})
	# zijn hapje, en de pootjes eromheen
	var h := m + Vector2(8.6, 6.4) + (Vector2(0, -1) if stand == "kauwt0" else Vector2.ZERO)
	if hap == "dadel":
		v.ov(h.x, h.y, 4.4, 3.2, R.DADEL, 2)
		v.zet(int(h.x), int(h.y) - 2, R.DADEL, 0)
	elif hap == "kruimel": v.ov(h.x, h.y - 0.6, 2.4, 2.0, R.OKER, 2)
	for q: Array in [[-3.2, 1.2], [2.6, 2.4]]: v.ov(h.x + q[0], h.y + q[1], 1.9, 1.6, ROZE, 2)
	v.ov(m.x + 3.0, m.y + 12.6, 4.8, 1.9, ROZE, 2)               # zijn achterpoot, plat op de rand

## Opgerold op zijn buik, met zijn kop op zijn poten. Zo is hij laag: hij ligt voor een raam.
static func _slaapt(v: Vel) -> void:
	var m := ZIT + Vector2(-2.0, -8.6)
	v.ov(m.x, m.y, 13.4, 8.6, GRIJS, 4)
	v.ov(m.x - 1.0, m.y - 2.0, 8.0, 4.0, GRIJS, 3, {"lijn": false, "kant": false})
	var k := m + Vector2(8.0, 2.0)
	for q: Array in [[-5.4, -5.4], [2.2, -6.2]]:
		v.ov(k.x + q[0], k.y + q[1], 4.0, 3.8, GRIJS, 4)
		v.ov(k.x + q[0], k.y + q[1] + 0.5, 2.3, 2.1, ROZE, 2, {"lijn": false, "kant": false})
	v._vorm(Rect2(k - Vector2(9, 8), Vector2(22, 16)), func(q: Vector2) -> bool:
		return ((q - k) / Vector2(7.8, 6.2)).length() <= 1.0 or ((q - k - Vector2(6.2, 2.4)) / Vector2(4.2, 3.2)).length() <= 1.0, GRIJS, 4, {})
	v.ov(k.x + 5.0, k.y + 3.6, 4.6, 2.4, GRIJS, 1, {"lijn": false, "kant": false})
	v.ov(k.x + 10.0, k.y + 1.4, 1.4, 1.3, ROZE, 4, {"lijn": false, "kant": false})
	v.st([[k.x + 0.6, k.y - 0.6], [k.x + 2.4, k.y + 0.6], [k.x + 4.2, k.y - 0.6]], 1.0, GRIJS, 9, {"kant": false, "lijn": false})
	v.ov(k.x + 2.0, k.y + 5.8, 3.0, 1.5, ROZE, 2)

## Een plankje met een schoor, aan de linkerpaal van de dadelkraam. Voetpunt: waar Moenier zit.
static func plankje(_p := {}) -> Art.Plaat:
	var v := Vel.new(96, 100)
	var z := ZIT
	v.st([[z.x + 3.0, z.y + 3.0], [z.x + 8.5, z.y + 11.0]], 2.6, R.HOUT, 4)
	v.blok(z.x - 7, z.y, z.x + 10, z.y + 4, R.HOUT, func(_x: int, y: int) -> int: return 1 if y == int(z.y) else 2)
	v.omlijn(6)
	return v.plaat(Vector2i(ZIT), func(_x: int, _y: int) -> float: return 1.0)
