# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/bootjes.gd"
## De laatste vier zeilbootjes, in de nacht van verhaal 7 (hoofdstukje 5), in een eigen vel: spel/beeld/bootjes25.png + .json. Hetzelfde bootje als boot/nacht in bootjes.gd, met zijn lantaarn, en met wat er
## aan dek ligt. Dat ligt in het licht van die lantaarn: het is minder donker dan de boot, anders zie je het van de toren niet.
##   boot/slingers#0..3      een kist die niet dicht wil, vol slingers met vlaggetjes (Saad)
##   boot/trommel#0..3       een trommel met een stok erop; om en om wipt de stok (de dikke Taa)
##   boot/lampionnen#0..3    een stapel lampionnen, en ze branden (Zaa)
##   boot/oma#0..3           oma, met haar sjaal en haar tas; om en om zwaait ze (Daad)
const LADING25 := ["slingers", "trommel", "lampionnen", "oma"]
const ROOD := [Color("#F0927C"), Color("#D9604C"), Color("#B84A42"), Color("#93393C")]
const VEL := [Color("#FFFBEA"), Color("#FBEFD3"), Color("#E5D2B4")]
const GOUD := [Color("#FFE9A0"), Color("#F6C84E"), Color("#D19A3A")]
const OMA := ["gg.........gg..", "gpg.......gpg..", "gggg.....gggg..", "ggggggggggggg..", "ggGggggggggGgg.", "gggXXgggggXXgg.", "gwwXXwwwwwXXwg.", "gwwwwwwnwwwwwg.", ".gwwwwXwXwwwg..", "..ggwwwwwwgg...", ".ppPpppPpppPp..", ".PpppPpppPppp..", "..gppppppppg...", "..gggwwwggBBBB.", "..gggwwwggBbbB.", "..gggwwwggBBBB."]
const POOT := ["ww", "gg", "gg", "gg", "gg"]              ## de poot waar ze mee zwaait
const KL := {"g": Color("#B7B3BC"), "G": Color("#94909E"), "w": Color("#FBF7F2"), "X": Color("#33284A"), "n": Color("#DE8788"), "p": Color("#A8698F"), "P": Color("#E9B7C9"), "B": Color("#C98A58"), "b": Color("#8E5A45")}

static func bak(uit: String) -> void:
	var platen := {}
	for l: String in LADING25: for k in 4: platen["boot/%s#%d" % [l, k]] = _met(l, k)
	var at := Teken.atlas(platen, 500)
	Teken.bewaar(at[0], uit + "/bootjes25.png")
	load("res://kern/bak.gd")._schrijf(uit + "/bootjes25.json", {"platen": at[1]})

static func _met(l: String, k: int) -> Art.Plaat:
	var wat := {"laad": func(t: Penseel) -> void: _lading(t, l, k), "voor": func(t: Penseel) -> void: if l == "slingers": _vlaggetjes(t)}
	var nacht: Art.Plaat = boot("nacht", k)
	var leeg: Art.Plaat = boot("leeg", k)
	var vol: Art.Plaat = boot("leeg", k, wat)
	for y in H: for x in B:                                  # wat er aan dek ligt: overal waar dat scheelt
		var c := vol.img.get_pixel(x, y)
		if c.a < 1.0 or c.is_equal_approx(leeg.img.get_pixel(x, y)): continue
		if c in [Palet.LICHT, Palet.LICHT_D, Palet.VUUR] or l == "lampionnen" and c in LAMP: nacht.img.set_pixel(x, y, c)
		else: nacht.img.set_pixel(x, y, Color(snappedf(c.r * 0.94, 0.04), snappedf(c.g * 0.84, 0.04), snappedf(c.b * 0.76 + 0.03, 0.04)))
	if l == "lampionnen": for q: Array in LAMPIONNEN: _gloed(nacht.img, Vector2(VOET.x + q[0], VOET.y - q[1] - OP[k]))
	return nacht

const LAMP := [Color("#FF9C8C"), Color("#9FE3C0"), Color("#FFC46B"), Color("#E0705F"), Color("#5FB08E"), Color("#E8913F")]
const LAMPIONNEN := [[-9.0, 15.0, 0], [8.5, 15.0, 1], [-0.5, 20.0, 2]]

static func _lading(t: Penseel, l: String, k: int) -> void:
	match l:
		"slingers":
			t.vh(_ps([[-11, 19], [-9, 25.6], [9, 25.6], [11, 19]]), Palet.HOUT, {"toon": 1})      # de kist, met het deksel open
			t.bk(VOET.x - 11, VOET.y - 19, VOET.x + 11, VOET.y - 8, Palet.HOUT, {"toon": 2})
			for i in 5: t.ov(_p(-8.0 + i * 4.0, 0)[0], _p(0, 19.4 + (i % 2) * 1.2)[1], 2.8, 2.2, [Palet.ROZE, Palet.GEEL, Palet.BLAUW, Palet.MINT][i % 4], {"toon": 1, "glad": true})
		"trommel":
			var op := [0.0, 2.6, 3.4, 1.0][k] as float
			t.bk(VOET.x - 10.5, VOET.y - 20, VOET.x + 8.5, VOET.y - 8, ROOD, {"toon": 1})
			for i in 4: t.st(_ps([[-10 + i * 4.8, 19], [-7.6 + i * 4.8, 11]]), 1.1, VEL, {"toon": 1, "glad": true, "lijn": false, "op": true}); t.st(_ps([[-7.6 + i * 4.8, 11], [-5.2 + i * 4.8, 19]]), 1.1, VEL, {"toon": 1, "glad": true, "lijn": false, "op": true})
			t.ov(_p(-1, 0)[0], _p(0, 20.4)[1], 10.2, 3.4, GOUD, {"toon": 1, "glad": true})
			t.ov(_p(-1, 0)[0], _p(0, 21)[1], 8.6, 2.5, VEL, {"toon": 0, "glad": true, "lijn": false})
			t.st(_ps([[1, 21.8 + op * 0.6], [13, 23.4 + op * 0.5]]), 1.8, Palet.HOUT, {"toon": 1, "glad": true})
			t.ov(_p(0.4, 0)[0], _p(0, 21.8 + op * 0.6)[1], 1.9, 1.9, VEL, {"toon": 0, "glad": true})
		"lampionnen":
			for q: Array in LAMPIONNEN:
				var m := _p(q[0], q[1])
				t.ov(m[0], m[1], 5.4, 6.0, [LAMP[q[2]]], {"glad": true})
				t.ov(m[0], m[1], 2.6, 4.4, [Palet.LICHT], {"glad": true, "lijn": false})
				for d: float in [-3.0, 0.0, 3.0]: t.st([[m[0] - 4.4, m[1] + d], [m[0] + 4.4, m[1] + d]], 0.8, [LAMP[q[2] + 3]], {"glad": true, "lijn": false, "op": true})
				for d: float in [-6.6, 5.6]: t.bk(m[0] - 2, m[1] + d, m[0] + 2, m[1] + d + 1.6, Palet.HOUT, {"toon": 4, "glad": true})
		"oma":
			var o := OMA
			for j in o.size(): for i in (o[j] as String).length(): if o[j][i] != ".": for d: Array in [[1, 0], [-1, 0], [0, 1], [0, -1]]: t.stip([[VOET.x - 14 + i + d[0], VOET.y - 26 + j + d[1]]], Color("#4C4258"))
			for j in o.size(): for i in (o[j] as String).length(): if o[j][i] != ".": t.stip([[VOET.x - 14 + i, VOET.y - 26 + j]], KL[o[j][i]])
			var hoog := [0, 6, 7, 3][k] as int                # ze zwaait
			if hoog > 0: for j in POOT.size(): for i in 2:
				t.stip([[VOET.x + i + (1 if j < 2 else 0), VOET.y - 11 - hoog + j]], KL[POOT[j][i]])
				if i == 1: t.stip([[VOET.x + 2 + (1 if j < 2 else 0), VOET.y - 11 - hoog + j]], Color("#4C4258"))

## Een slinger over het boord, van de achtersteven tot de boeg.
static func _vlaggetjes(t: Penseel) -> void:
	for i in 8:
		var x := -21.0 + i * 5.7
		var y := 13.0 - 3.4 * sin((x + 21.0) / 40.0 * PI)
		t.vh(_ps([[x - 2.6, y], [x + 2.6, y], [x, y - 6.0]]), [Palet.GEEL, Palet.ROZE, Palet.BLAUW, Palet.MINT][i % 4], {"toon": 1, "glad": true})
