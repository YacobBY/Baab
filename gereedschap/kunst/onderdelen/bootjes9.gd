# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/bootjes.gd"
## De twee zeilbootjes van het strand (verhaal 4, hoofdstukje 4), in een eigen vel: spel/beeld/bootjes9.png + .json. Hetzelfde bootje als in bootjes.gd, met wat er nu aan dek ligt.
##   boot/parasol#0..3          een dichte parasol op de achtersteven (Sjien)      boot/parasol_open#0..3     en hij klapt open
##   boot/wasmand#0..3          een grote mand vol was (Zaaj)                      boot/wasmand_leeg#0..3     hij is omgewipt, en leeg
## Maat, voetpunt en deinen zijn als bij de andere. Zayn zit op de rand van de mand: waar dat is staat in strand.json, `boot.mandrand`.
const LADING9 := ["parasol", "parasol_open", "wasmand", "wasmand_leeg"]
const RIET := [Color("#F9E0A9"), Color("#EBC787"), Color("#D6A96D"), Color("#BA8A5C"), Color("#997053"), Color("#7A594B")]
const DONKER := [Color("#6B4B44"), Color("#5A3E3C")]

static func bak(uit: String) -> void:
	var platen := {}
	for l: String in LADING9: for k in 4:
		platen["boot/%s#%d" % [l, k]] = boot(l, k, {"laad": func(t: Penseel) -> void: if l == "wasmand": _mand9(t) elif l == "wasmand_leeg": _leeg9(t), "voor": func(t: Penseel) -> void: if l.begins_with("parasol"): _parasol9(t, l == "parasol_open")})
	var at := Teken.atlas(platen, 500)
	Teken.bewaar(at[0], uit + "/bootjes9.png")
	load("res://kern/bak.gd")._schrijf(uit + "/bootjes9.json", {"platen": at[1]})

## Op de achtersteven, naast het zeil: zo blijft de letter vrij.
static func _parasol9(t: Penseel, open: bool) -> void:
	t.st(_ps([[-19, 12], [-22.5, 37]]), 1.8, Palet.HOUT, {"toon": 3, "glad": true})
	if not open:
		t.vh(_ps([[-22.8, 38], [-20, 33], [-18.6, 20], [-21, 18.6], [-23, 20], [-24.6, 32]]), Palet.ROOD, {"toon": 2})
		t.st(_ps([[-22.4, 36], [-20.8, 20]]), 1.4, DOEK, {"toon": 1, "glad": true, "op": true, "lijn": false})
		t.st(_ps([[-24, 26], [-19, 26]]), 1.4, Palet.GEEL, {"toon": 2, "glad": true, "lijn": false})
		return
	var boog: Array = []
	for i in 13:
		var h := PI * i / 12.0
		boog.append([-22.0 - cos(h) * 10.5, 30.0 + sin(h) * 10.0])
	t.vh(_ps(boog + [[-11.5, 28], [-15, 30], [-18.5, 28], [-22, 30], [-25.5, 28], [-29, 30], [-32.5, 28]]), Palet.ROOD, {"toon": 2})
	for q: Array in [[[-22, 40], [-25.5, 37], [-29, 30], [-25.5, 28.4]], [[-22, 40], [-18.5, 37], [-15.4, 30], [-18.5, 28.4]]]: t.vh(_ps(q), DOEK, {"toon": 1, "glad": true, "op": true, "lijn": false})
	t.ov(_p(-22, 0)[0], _p(0, 41)[1], 1.3, 1.4, Palet.GEEL, {"toon": 2})

static func _vlecht(t: Penseel, waar: Rect2i) -> void: t.verf(waar, func(x: int, y: int, c: Color) -> Color: return RIET[3] if c == RIET[2] and (x + (y / 2) * 2) % 4 < 2 and y % 2 == 0 else c)

## De mand steekt boven het boord uit, met een berg was erin: een blauwe punt, strepen, een sok en een rode strik.
static func _mand9(t: Penseel) -> void:
	t.vh(_ps([[-11.5, 19], [-10, 24], [-5, 26], [-2, 24.6], [0, 20]]), Palet.BLAUW, {"toon": 3})
	t.vh(_ps([[-2.5, 19], [-1, 25], [4, 26.4], [7, 24], [7, 19]]), Palet.MINT, {"toon": 2})
	for x: float in [0.4, 3.6]: t.st(_ps([[x, 26], [x + 0.6, 19]]), 1.2, DOEK, {"toon": 1, "glad": true, "op": true, "lijn": false})
	t.vh(_ps([[6, 19], [7.6, 24.6], [11.4, 23.6], [11.8, 19]]), Palet.ROOD, {"toon": 2})
	t.vh(_ps([[-13.4, 20.6], [13.4, 20.6], [11.6, 7], [-11.6, 7]]), RIET, {"toon": 2})
	_vlecht(t, Rect2i(VOET.x - 14, VOET.y - 20, 28, 14))
	t.bk(VOET.x - 14.4, VOET.y - 21.6, VOET.x + 14.4, VOET.y - 18.6, RIET, {"toon": 1})
	t.vh(_ps([[-8.4, 21], [-5, 21], [-5, 14.6], [-9.6, 14.6], [-9.6, 17], [-8.4, 17.4]]), Palet.GEEL, {"toon": 2})      # een sok hangt over de rand

static func _leeg9(t: Penseel) -> void:
	t.vh(_ps([[-13, 9], [-10, 20.5], [9, 23.5], [12.4, 9]]), RIET, {"toon": 2})
	_vlecht(t, Rect2i(VOET.x - 14, VOET.y - 25, 28, 18))
	t.ov(_p(-10.4, 0)[0], _p(0, 14.6)[1], 4.6, 7.4, RIET, {"toon": 1, "hoek": 12.0})
	t.ov(_p(-10.6, 0)[0], _p(0, 14.6)[1], 3.0, 5.6, DONKER, {"toon": 0, "hoek": 12.0, "glad": true, "lijn": false})
