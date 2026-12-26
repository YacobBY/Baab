# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/bootjes.gd"
## De twee zeilbootjes die op de markt van verhaal 3 aankomen, in een eigen vel: spel/beeld/bootjes5.png + .json. Hetzelfde bootje als in bootjes.gd, met wat er nu aan dek ligt.
##   boot/viskist#0..3     de blauwe kist die drupt: Nabil neemt hem op zijn rug (dieren/nabil@kist), en later staat hij open op de toonbank van de viskraam
##   boot/mand#0..3        de dichte mand met zijn halve bordje, die naast de haan blijft staan
## Maat, voetpunt en deinen zijn als bij de andere. Het spel vraagt gewoon Platen.plaat("bootjes", "boot/mand#0") en vindt ze hier.
const LADING5 := ["viskist", "mand"]
const KIST := [Color("#CFE6F7"), Color("#A3CCEC"), Color("#77ACDC"), Color("#568CC6"), Color("#4471AC")]      ## de tinten van plekken/markt/rijen.gd (BLAUW en RIET)
const RIET := [Color("#F9E0A9"), Color("#EBC787"), Color("#D6A96D"), Color("#BA8A5C"), Color("#997053"), Color("#7A594B")]
const BORDJE := Color("#5F473D")

static func bak(uit: String) -> void:
	var platen := {}
	for l: String in LADING5: for k in 4: platen["boot/%s#%d" % [l, k]] = boot(l, k, {"laad": func(t: Penseel) -> void: _kist5(t, k) if l == "viskist" else _mand5(t)})
	var at := Teken.atlas(platen, 500)
	Teken.bewaar(at[0], uit + "/bootjes5.png")
	load("res://kern/bak.gd")._schrijf(uit + "/bootjes5.json", {"platen": at[1]})

static func _kist5(t: Penseel, k: int) -> void:
	var blok := func(x0: float, y0: float, x1: float, y1: float, rij: Array, o := {}) -> void: t.bk(VOET.x + x0, VOET.y - y1, VOET.x + x1, VOET.y - y0, rij, o)
	blok.call(-12.0, 8, 12.0, 21.4, KIST, {"toon": 2})
	for y: float in [17.0, 13.0]: blok.call(-11.0, y, 11.0, y + 1.0, KIST, {"toon": 4, "glad": true, "op": true, "lijn": false})
	for x: float in [-11.0, 8.4]: blok.call(x, 8, x + 2.6, 21.0, KIST, {"toon": 3, "lijn": false})
	blok.call(-13.4, 21.0, 13.4, 24.4, KIST, {"toon": 1})
	for q: Array in [[-5, 0], [3, 2], [9, 1]]:                  # druppels langs de kant, elk beeldje een stukje lager
		var y := 19 - (k + int(q[1])) % 4 * 2
		t.stip([_p(q[0], y), _p(q[0], y - 1)], Color("#E8F8FC"))

static func _mand5(t: Penseel) -> void:
	t.vh(_ps([[-11.4, 21.0], [11.4, 21.0], [12.6, 14.0], [10.6, 7.0], [-10.6, 7.0], [-12.6, 14.0]]), RIET, {"toon": 2})
	t.verf(Rect2i(VOET.x - 14, VOET.y - 24, 28, 18), func(x: int, y: int, c: Color) -> Color: return RIET[3] if c == RIET[2] and (x + (y / 2) * 2) % 4 < 2 and y % 2 == 0 else c)
	t.vh(_ps([[-13.6, 20.6], [-9.6, 24.4], [0, 25.8], [9.6, 24.4], [13.6, 20.6]]), RIET, {"toon": 1})
	t.ov(_p(0, 0)[0], _p(0, 26.4)[1], 2.2, 1.6, RIET, {"toon": 3})
	t.vh(_ps([[-5.4, 18.4], [8.0, 18.4], [8.0, 10.4], [-5.0, 10.4], [-6.6, 13.0], [-4.4, 14.6], [-6.4, 16.6]]), Palet.HOUT, {"toon": 1})
	t.vh(_ps([[-3.4, 17.0], [6.6, 17.0], [6.6, 11.8], [-3.2, 11.8], [-2.6, 14.4]]), [BORDJE], {"toon": 0, "glad": true, "lijn": false})
