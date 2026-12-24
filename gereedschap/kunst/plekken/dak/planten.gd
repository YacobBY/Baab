# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De planten vooraan op het dak, met de stempels van de voordeur (beeld1/groen.gd): links een pot met roze bloemen, rechts een citroenboompje. Voetpunt: midden onder de pot.
const Art := preload("res://kern/art.gd")
const Doek := preload("res://beeld1/doek.gd")
const Groen := preload("res://beeld1/groen.gd")
const Ruis := preload("res://kern/ruis.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const T := preload("res://beeld1/rijen.gd")

const B := 84
const H := 104
const VOET := Vector2i(42, 98)

## Een ronde pot van terracotta met een brede rand: `half` breed bij de rand, `hoog` tot daar.
static func _pot(d: Doek, half: float, hoog: int) -> void:
	var m := float(VOET.x)
	var top := VOET.y - hoog
	d.vorm(Rect2i(VOET.x - 40, top, 80, hoog + 4), T.POT, func(x: int, y: int) -> bool:
			var u := (x + 0.5 - m) / (half * 0.86 - (y - top) * 0.16)
			return absf(u) < 1.0 and y < VOET.y - u * u * 3.0,
		func(x: int, y: int) -> int:
			var u := (x + 0.5 - m) / half
			return (3 if u < -0.5 else 2 if u < 0.0 else 1 if u < 0.5 else 0) + (1 if y < top + 9 else 0))
	d.vorm(Rect2i(VOET.x - 42, top - 6, 84, 16), T.POT, func(x: int, y: int) -> bool:
			var u := pow((x + 0.5 - m) / half, 2.0)
			return u < 1.0 and y >= top - 1 - 4.0 * sqrt(1.0 - u) and y < top + 3 + 4.0 * sqrt(1.0 - u),
		func(x: int, _y: int) -> int: return 2 if x < m - half * 0.45 else 1 if x < m + half * 0.3 else 0)
	for y in range(top - 5, top + 2):
		for x in range(VOET.x - 40, VOET.x + 40):
			if Vector2((x + 0.5 - m) / (half - 2.4), (y + 0.5 - top + 1.0) / 3.0).length() < 1.0: d.zet(x, y, T.POT, 6 if y < top else 5)

static func _klaar(d: Doek) -> Art.Plaat:
	var img := Spullen._omlijn(d.klaar(func(_x: int, _y: int) -> float: return 0.8))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - VOET.x - 1, r.position.y - VOET.y - 1)

static func bloemen(_p := {}) -> Art.Plaat:
	var d := Doek.new(B, H)
	_pot(d, 19.0, 30)
	var bol := [[42, 58, 23, 15], [28, 62, 14, 11], [57, 61, 15, 12], [44, 47, 14, 11]]
	Groen.bos(d, bol, Groen.BLAD, T.GROEN, {"zaad": 7, "toon": 1, "vol": true})
	Groen.bos(d, bol, Groen.BLOEM, T.BLOEM, {"zaad": 27, "stap": 4.4, "kaal": 0.34, "steil": 2.4, "krimp": 0.05, "hart": [T.CITROEN, -1]})
	for q: Array in [[24, 68, 13, -0.35, 1], [60, 68, 16, 0.22, 3]]: Groen.rank(d, q[0], q[1], q[2], q[3], q[4])
	return _klaar(d)

static func citroen(_p := {}) -> Art.Plaat:
	var d := Doek.new(B, H)
	_pot(d, 15.0, 22)
	for y in range(56, 76):
		for x in range(40, 44): d.zet(x, y, T.POT, 5 if x == 40 else 4 if x < 43 else 2)
	Groen.bos(d, [[42, 46, 19, 16], [31, 52, 12, 11], [54, 52, 12, 11], [44, 36, 13, 11]], Groen.BLAD, T.GROEN, {"zaad": 3, "toon": 1, "vol": true, "kaal": 0.14})
	for q: Array in [[28, 42], [43, 50], [51, 39], [37, 32], [24, 52], [54, 53]]:
		d.stempel(q[0], q[1], [".kkk..", "kaabk.", "aaabbk", "abbbck", "kbbcck", ".kkkk."], {"a": [T.CITROEN, 0], "b": [T.CITROEN, 1], "c": [T.CITROEN, 3], "k": [T.GROEN, 5]})
	return _klaar(d)
