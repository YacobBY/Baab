# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de nacht van verhaal 4 (hoofdstukje 5) in de werkplaats bij komt. Alles staat in een eigen vel: dingen4.
##   winkelbord({"licht": 1})      het bord van het winkeltje, precies waar het al hing (wandbord_8): 1 = het geeft bijna licht, 2 = het geeft licht
##   rivierbord({"licht": 1})      het bord van de rivier. Boven de bedstee hangt nu jouw bord, op haar oude plek: daarom staat zij op de ezel, en daar is ze ook groter: het kind moet zien dat Haa hier een
##                                 rondje boven en een rondje onder heeft. Van binnen 46 bij 34, leeg. Voetpunt: dat van de ezel
##   raam()                        het raam staat wijd open, naar binnen toe, in de nacht
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Kamer := preload("kamer.gd")
const Wand := preload("wand.gd")
const Fornuis := preload("fornuis.gd")
const Spullen := preload("spullen.gd")
const Art := preload("res://kern/art.gd")

const RIVIER := [86, 113, 132, 147]    ## het lege hout: links, boven, rechts, onder

static func _gloei(pl: Art.Plaat, vak: Rect2, licht: int) -> Art.Plaat: return pl if licht == 0 else Fornuis.schijn(pl, vak, -999, 6.0 if licht == 1 else 13.0)

static func winkelbord(p := {}) -> Art.Plaat:
	var q: Array = Wand.BORDEN[8]
	var voet := Vector2(Wand.voetpunt(8))
	return _gloei(Wand.bord({"nr": 8}), Rect2(Vector2(q[0] - 4, q[1] - 6) - voet, Vector2(q[2] - q[0] + 8, q[3] - q[1] + 10)), p.get("licht", 0))

static func rivierbord(p := {}) -> Art.Plaat:
	var l := float(RIVIER[0])
	var t := float(RIVIER[1])
	var r := float(RIVIER[2])
	var o := float(RIVIER[3])
	var v := Vel.new()
	v.blok(l - 5, t - 5, r + 5, o + 5, R.STEEN, 1, {"rond": 4.0})
	var om := [[l - 2.5, t - 2.5], [r + 2.5, t - 2.5], [r + 2.5, o + 2.5], [l - 2.5, o + 2.5], [l - 2.5, t - 2.5]]
	for y in range(int(t) - 5, int(o) + 5): for x in range(int(l) - 5, int(r) + 5):      # het water loopt om het bord heen, zoals op het kleine
		if Vel.tot_lijn(Vector2(x + 0.5, y + 0.5), om) < 2.0: v.zet(x, y, R.BLAUW, 3 if posmod(x + y, 9) > 2 else 1)
	v.omlijn(5)
	for y in range(int(t) - 1, int(o) + 1): for x in range(int(l) - 1, int(r) + 1):
		if x < l or x >= r or y < t or y >= o: v.zet(x, y, R.BORD, 6 if y < t or x >= r else 3)
		else: v.kleur(x, y, Wand.LEEG)
	return _gloei(v.plaat(Spullen.EZEL, Kamer.licht), Rect2(Vector2(l - 5, t - 5) - Vector2(Spullen.EZEL), Vector2(r - l + 10, o - t + 10)), p.get("licht", 0))

## Twee helften die naar binnen openslaan: je ziet ze smal, van opzij. Het gordijn van warme lucht beweegt niet: er is geen gordijn.
static func raam(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var l: int = Wand.GLAS[0]
	var t: int = Wand.GLAS[1]
	var r: int = Wand.GLAS[2]
	var o: int = Wand.GLAS[3]
	v.blok(l - 3, t - 3, r + 3, o + 2, R.DEUR, 3, {"rond": 1.0})
	for y in range(t, o): for x in range(l, r): v.kleur(x, y, Wand._uitzicht_nacht(x - l, y - t))
	v.blok(l - 5, o + 1, r + 5, o + 5, R.STEEN, func(_x: int, y: int) -> int: return 0 if y < o + 3 else 2, {})
	for k: int in [-1, 1]:
		var a := float(l if k < 0 else r)
		var b := a - k * -5.0 if k < 0 else a + 5.0
		b = a + k * 5.0
		v.vh([[a, t], [b, t - 4], [b, o + 4], [a, o]], R.DEUR, 2, {})
		v.vh([[a + k * 1.4, t + 3], [b - k * 1.2, t + 1], [b - k * 1.2, t + 17], [a + k * 1.4, t + 17]], R.BLAUW, 5, {"kant": false, "lijn": false})
		v.vh([[a + k * 1.4, t + 21], [b - k * 1.2, t + 21], [b - k * 1.2, o], [a + k * 1.4, o - 2]], R.BLAUW, 5, {"kant": false, "lijn": false})
	# de bloempot schoof een stukje op
	for q: Array in [[69, 90, 0], [75, 88, 1], [72, 86, 0], [77, 91, 1], [67, 94, 1]]: v.ov(q[0], q[1], 3.2, 2.8, R.GROEN, 3 + q[2])
	for q: Array in [[68, 88], [74, 86], [77, 89], [71, 92]]: v.ov(q[0], q[1], 1.9, 1.9, R.BLOEM, 2)
	v.vh([[67, 94], [78, 94], [77, 102], [69, 102]], R.POT, 2)
	v.blok(66, 93, 79, 96, R.POT, 1)
	v.omlijn(6)
	return v.plaat(Wand.RAAM, Kamer.licht)
