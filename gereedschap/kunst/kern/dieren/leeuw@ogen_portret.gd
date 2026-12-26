# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Wie er praat weet je nog niet: naast de ballon staat het luikje van de boekdeur, met twee gouden ogen erachter. Hoort bij leeuw@ogen.gd; is de leeuw te zien, neem dan zijn eigen portret.
## Er is geen mond: praat hij, dan gaan zijn oogleden op en neer.
const O := preload("res://kern/dieren/leeuw@ogen.gd")

const LEER := Color("#A5694A")
const LEER_D := Color("#7C4A38")
const LIJST := Color("#8A5440")
const KOPER := Color("#E3B25A")
const DONKER := Color("#2B2440")

func maten() -> Dictionary: return {"oog": [13.0, 48.0, 8.4, 8.4], "mond": [70.0, 7.0], "hoed": [38.0, 20.0], "hals": [82.0, 21.0], "wang": [17.0, 62.5]}

func lijf() -> void:
	d.dy = 0.0
	d.hoeken([[8, 11], [80, 11], [84, 15], [84, 97], [4, 97], [4, 15]], LEER, {"rond": 5.0, "rand": 0.4})
	for x in range(20, 70, 6): for y: int in [19, 88]: d.lijn(x, y, x + 2, y, LEER_D)       # een stiksel, zoals op een kaft
	for q: Array in [[11, 19], [77, 19], [11, 88], [77, 88]]: d.bol(q[0], q[1], 2.6, 2.6, KOPER, {"rand": 0.5})
	d.hoeken([[9, 28], [79, 28], [79, 69], [9, 69]], LIJST, {"rond": 3.0, "rand": 0.5, "val": 1})
	d.hoeken([[13, 32], [75, 32], [75, 65], [13, 65]], DONKER, {"toon": Doek.VLAK})
	for x in range(13, 75): d.px(x, 32, DONKER.darkened(0.35))
	d.hoeken([[9, 69], [79, 69], [79, 75], [9, 75]], LIJST.lightened(0.10), {"rond": 2.0, "rand": 0.5, "val": 2})
	d.bol(44, 72, 5.0, 1.9, KOPER, {"rand": 0.5})                                          # het knopje van het schuifje

func kop(m: Dictionary) -> void: for s: float in [-1.0, 1.0]: _oog(44 + s * m["oog"][0], m["oog"][1], m["oog"][2], m["oog"][3], s)
func _wenkbrauwen(_q: Array) -> void: pass
func _poot() -> void: pass

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	y = roundf(y - d.dy)
	if gevoel in ["blij", "lacht"] and (dicht or gevoel == "lacht" and mond == 0):
		d.boog(x, y + 3, rx, 6.0, O.GOUD, 2)
		return
	if dicht:
		d.boog(x, y + 1, rx, -3.0, O.GOUD_D, 2)
		return
	var g := {"schrik": 1.4, "sip": -0.6}.get(gevoel, 0.0) as float
	d.stip(x, y, rx + g, ry + g, O.GOUD_D)
	d.stip(x, y, rx + g - 1.0, ry + g - 1.0, O.GOUD)
	d.stip(x + 1.5, y - 2.5, rx * 0.5, ry * 0.5, O.GOUD_L)
	var kijkt: Vector2 = {"denkt": Vector2(2.6, -2.6), "sip": Vector2(0, 2.0), "blij": Vector2(0, 0.6)}.get(gevoel, Vector2(0, 0.6))
	var p: float = rx * (0.40 if gevoel == "schrik" else 0.62)
	d.stip(x + kijkt.x, y + kijkt.y, p, p * 1.06, O.PUPIL)
	d.stip(x + kijkt.x + p * 0.4, y + kijkt.y - p * 0.42, 1.9, 1.9, GLANS)
	if gevoel != "schrik": d.stip(x + kijkt.x - p * 0.45, y + kijkt.y + p * 0.5, 1.0, 1.0, GLANS)
	var zak: float = [0.16, 0.36, 0.08][mond] if gevoel != "schrik" else [0.0, 0.16, 0.0][mond]
	if gevoel == "sip": zak += 0.14
	_ooglid(x, y, rx + g, ry + g, s, -(ry + g) * (1.0 - zak * 2.0), 1.6 if gevoel == "sip" else -0.6 if gevoel == "denkt" else 0.0, DONKER.lightened(0.10))
	if gevoel == "blij": d.boog(x, y + ry + 0.8, rx, 3.0, DONKER, 3)                        # zijn wangen gaan omhoog

func _mond(_m: Dictionary) -> void: pass
