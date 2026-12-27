# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht6.png + .json: de plaatjes van licht van de strandpoort (verhaal 4), 90 x 90, net zo gemaakt als die in licht.gd en licht5.gd. Je vraagt ze gewoon als
## Platen.plaat("licht", "thee").
##   thee        een glas thee met een blaadje munt, en damp
##   grotezon    de zon van sjams: zo groot dat hij niet op het plaatje past, met brede stralen. (De kleine ronde zon, "zon", is die van de markt.) Hang hem half achter het bord
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"thee": [[12, 30, 4], [79, 24, 4], [80, 62, 3], [9, 66, 3], [70, 8, 2], [20, 9, 2]],
	"grotezon": [],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["thee", "grotezon"]
const STIPPEN := {}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

## Een smal theeglas: wijd van boven, een taille, en weer wat breder onderaan; op een schoteltje.
static func thee() -> Array:
	return [_k([[27, 32], [28, 42], [33, 53], [33, 60], [30, 68], [32, 77]]) + _v([[58, 77]]) + _k([[58, 77], [60, 68], [57, 60], [57, 53], [62, 42], [63, 32]]), Licht._boog(45, 32, 18, 3.6, 0, 360),
		_k([[18, 80], [26, 85], [45, 86], [64, 85], [72, 80]]), _v([[18, 80], [72, 80]]),
		_k([[37, 24], [34, 19], [38, 14], [35, 8]]), _k([[46, 23], [43, 17], [48, 11], [45, 4]]), _k([[55, 24], [52, 19], [56, 14], [53, 8]])]
## De thee zelf is helemaal van licht.
static func thee_vol() -> Array:
	return [_k([[31.5, 43], [36.5, 53], [36.5, 60], [33.5, 68], [35, 74]]) + _v([[55, 74]]) + _k([[55, 74], [56.5, 68], [53.5, 60], [53.5, 53], [58.5, 43]])]

## Een zon die bijna het hele plaatje vult: een grote volle schijf, en daaromheen brede stralen, zoals op de poort.
static func grotezon() -> Array:
	var uit: Array = [Licht._boog(45, 45, 27, 27, 0, 360)]
	for i in 16:
		var r := Vector2.from_angle(TAU * i / 16.0)
		if i % 2 == 1: uit.append([Vector2(45, 45) + r * 32.0, Vector2(45, 45) + r * 37.0])
	return uit
static func grotezon_vol() -> Array:
	var uit: Array = [Licht._boog(45, 45, 22, 22, 0, 360)]
	for i in 8:
		var h := TAU * i / 8.0
		uit.append([Vector2(45, 45) + Vector2.from_angle(h - 0.13) * 31.0, Vector2(45, 45) + Vector2.from_angle(h) * 42.0, Vector2(45, 45) + Vector2.from_angle(h + 0.13) * 31.0])
	return uit

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht6.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht6.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht6.json", {"platen": at[1]})
