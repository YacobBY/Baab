# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een doek voor een groot plaatje recht van voren (de voordeur van de titel). Een pixel onthoudt geen kleur maar een rij kleuren, van vol licht
## naar diepe schaduw, en een toon daarin; het licht komt er pas bij het afmaken bij. Zo wordt een tekening de dichte deur in de schemer en ook
## de open deur in de zon, en blijft het palet klein.
##   var d := Doek.new(270, 600)
##   d.vul(Rect2i(0, 90, 270, 360), MUUR, func(x: int, y: int): return 1)              toon per pixel; null = hier niets
##   d.vorm(Rect2i(8, 400, 36, 50), POT, binnen, 0, {"lijn": 3})                        een vorm met een donkere rand; binnen(x, y) -> bool
##   d.stempel(40, 330, [".a.", "aba"], {"a": [BLAD, 1], "b": [BLAD, 3]})
##   d.kleur(x, y, Color.WHITE)                                                         een vaste kleur, waar het licht niets aan verandert
##   var img := d.klaar(func(x: int, y: int): return 4.2)                               zoveel trappen onder vol licht; mag een breuk zijn

const LEEG := -1

var b: int
var h: int
var _rijen: Array = []                      ## elke rij is een Array[Color]
var _nr := {}                               ## de rij -> haar nummer
var _rij := PackedInt32Array()
var _toon := PackedInt32Array()
var _vast := PackedInt32Array()

func _init(breed: int, hoog: int) -> void:
	b = breed
	h = hoog
	for a: PackedInt32Array in [_rij, _toon, _vast]: a.resize(b * h)
	_rij.fill(LEEG)
	_vast.fill(LEEG)

func _rijnr(rij: Array) -> int:
	if not _nr.has(rij):
		_nr[rij] = _rijen.size()
		_rijen.append(rij)
	return _nr[rij]

func zet(x: int, y: int, rij: Array, toon: int) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	var i := y * b + x
	_rij[i] = _rijnr(rij)
	_toon[i] = toon
	_vast[i] = LEEG

## Maakt wat er al staat lichter (onder nul) of donkerder.
func tint(x: int, y: int, erbij: int) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	_toon[y * b + x] += erbij

func kleur(x: int, y: int, k: Color) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	_vast[y * b + x] = k.to_rgba32()

func vul(waar: Rect2i, rij: Array, f: Callable) -> void:
	for y in range(maxi(0, waar.position.y), mini(h, waar.end.y)):
		for x in range(maxi(0, waar.position.x), mini(b, waar.end.x)):
			var t = f.call(x, y)
			if t != null: zet(x, y, rij, t)

## `toon` is een getal of f(x, y). Opties: lijn (zoveel donkerder is de rand, 3; 0 = geen), licht (de rand boven en rechts, zoveel lichter dan de andere; 1).
func vorm(waar: Rect2i, rij: Array, binnen: Callable, toon = 0, o := {}) -> void:
	var lijn: int = o.get("lijn", 3)
	var licht: int = o.get("licht", 1)
	for y in range(waar.position.y, waar.end.y):
		for x in range(waar.position.x, waar.end.x):
			if not binnen.call(x, y): continue
			var t: int = toon.call(x, y) if toon is Callable else toon
			if lijn > 0:
				if not binnen.call(x - 1, y) or not binnen.call(x, y + 1): t += lijn
				elif not binnen.call(x + 1, y) or not binnen.call(x, y - 1): t += lijn - licht
			zet(x, y, rij, t)

func stempel(x: int, y: int, rijen: Array, letters: Dictionary) -> void:
	for j in rijen.size():
		for i in rijen[j].length():
			var q = letters.get(rijen[j][i])
			if q is Color: kleur(x + i, y + j, q)
			elif q != null: zet(x + i, y + j, q[0], q[1])

## Een breuk wordt een smalle overgang van stippen, zoals in de luchten van plekbouw.gd.
static func trap(t: float, x: int, y: int) -> int:
	var heel := floori(t)
	var rest := t - heel
	if rest > 0.90 and (x + y) % 2 == 0 or rest > 0.80 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2: heel += 1
	return heel

func klaar(licht: Callable) -> Image:
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in b:
			var i := y * b + x
			if _vast[i] != LEEG: img.set_pixel(x, y, Color.hex(_vast[i]))
			elif _rij[i] != LEEG:
				var rij: Array = _rijen[_rij[i]]
				img.set_pixel(x, y, rij[clampi(_toon[i] + trap(licht.call(x, y), x, y), 0, rij.size() - 1)])
	return img
