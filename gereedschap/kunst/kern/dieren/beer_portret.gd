# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van de beer, hoort bij beer.gd: brede wangen, een grote lichte snuit, ronde oren, zware oogleden, en het slaapmasker op zijn voorhoofd.
## Hij heeft drie gevoelens meer dan de anderen: `slaap` (hij praat en snurkt met zijn tong tussen zijn tanden), `th` (dat doet hij voor, met ijs op zijn neus) en `neus` (hij knijpt hem dicht, voor de knoflook).
const Beer := preload("res://kern/dieren/beer.gd")
const TAND := Color("#FFFDF4")

func maten() -> Dictionary:
	return {"oog": [13.0, 54.0, 5.0, 5.8], "mond": [73.0, 8.4], "hoed": [36.0, 18.0], "hals": [83.0, 24.0], "wang": [21.5, 65.0], "lip": 67.5, "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 122, 40, 44, C["b"], {"e": 2.5})
	d.bol(44, 120, 21, 32, C["l"], {"e": 2.4, "plat": 0.3})

func kop(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
		var q: Array = {"perk": [25.0, 30], "hang": [30, 42], "plat": [29, 37]}.get(st, [26.5, 33])
		d.bol(44 + s * q[0], q[1], 10, 10, C["b"], {"rand": 0.35})
		d.bol(44 + s * q[0], q[1] + 1, 5.8, 5.8, C["e"], {"op": true, "plat": 0.3})
	d.bol(44, 52, 28, 23, C["b"], {"e": 2.4, "val": 4})
	d.bol(44, 64, 30.5, 16, C["b"], {"e": 2.3, "plat": 1.2, "val": 3})
	_ogen(m)
	_snuit(44, 69.5, 17, 12, C["l"])
	_neus(44, 62.5, 7.0, 4.7, Color("#5B4038"))
	_mond(m)
	_op_zijn_kop()
	if gevoel == "th": _likje()

func _likje() -> void:
	d.bol(45.5, 59.6, 4.8, 3.0, Beer.IJS[2], {"rand": 0.4})
	d.stip(47, 58.6, 1.2, 0.9, Color.WHITE)

## Het masker: van schrik schiet het omhoog.
func _op_zijn_kop() -> void:
	var y: float = {"schrik": 31.0, "sip": 38.0}.get(gevoel, 36.0)
	d.hoeken([[17, y - 1], [30, y - 4], [58, y - 4], [71, y - 1], [70, y + 3], [58, y + 1], [30, y + 1], [18, y + 3]], Beer.MASKER_D, {"glad": 1, "rand": 0.3})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 9.5, y, 11.5, 7.0, Beer.MASKER, {"e": 2.2, "rand": 0.35, "val": 2 if s < 0 else 0})
	d.bol(44, y - 0.6, 6.0, 4.8, Beer.MASKER, {"op": true})
	for s: float in [-1.0, 1.0]: d.boog(44 + s * 10.0, y - 0.6, 5.0, -2.4, Beer.MASKER_D, 2)

## Zijn ogen zijn nooit helemaal open.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if gevoel in ["neutraal", "th", "neus"] and not dicht: _ooglid(x, y, rx, ry, s, -ry * (0.30 if gevoel == "neutraal" else 0.22), 0.7, (C["b"] as Color).darkened(0.12))

func _mond_zelf(m: Dictionary, laag: float) -> void:
	if gevoel != "th" and not slaapt: return super(m, laag)
	var y: float = m["mond"][0] + laag - 1.0
	var groot_ := 1.0 if gevoel == "th" else 0.62
	for x: float in [43.2, 44.2]: d.lijn(x, m["lip"], x, y, _mondkleur())
	d.boog(44, y, m["mond"][1], -2.6, _mondkleur(), 2)
	if slaapt and mond > 0: d.stip(44, y + 2.4 + mond, 4.0 + mond * 0.6, 2.2 + mond * 1.2, MOND_D)
	d.bol(44, y + 4.6 * groot_ + mond * 1.2, 5.6 * groot_ + 0.6, 4.4 * groot_ + mond * 0.5, TONG, {"rand": 0.5})
	d.lijn(43.5, y + 3.0, 43.5, y + 4.8 * groot_ + mond, TONG.darkened(0.14))
	if gevoel == "th":
		d.hoeken([[37.5, y - 0.6], [50.5, y - 0.6], [49.6, y + 2.6], [38.4, y + 2.6]], TAND, {"op": true})
		d.lijn(43.5, y, 43.5, y + 2, _mondkleur().lerp(TAND, 0.6))
	else: d.hoeken([[40.6, y + 0.6], [47.4, y + 0.6], [47.0, y + 2.2], [41.0, y + 2.2]], TAND, {"op": true})

func _bouw(stukken: Array, zak: float) -> void:
	super(stukken, zak)
	if gevoel == "neus": _dicht()

## Zijn poot knijpt zijn neus dicht.
func _dicht() -> void:
	d.dy = 0.0
	d.hoeken([[8, 97], [14, 82], [33, 68], [41, 75], [30, 97]], C["b"], {"rand": 0.5, "rond": 3.0})
	d.bol(42, 64.5, 9.0, 7.4, C["t"], {"e": 2.4, "rand": 0.6, "val": 1})
	for i in 3: d.lijn(39 + i * 4, 59.0 + absf(i - 1), 39 + i * 4, 62, (C["t"] as Color).darkened(0.28))
