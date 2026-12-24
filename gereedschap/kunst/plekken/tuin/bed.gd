# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het grote bloembed, in lagen, want de zusjes zitten ertussen. Van achter naar voren: het bord op twee poten, de bloemen, drie bloemen met een strik (later hangt het verhaal daar drie
## koppen), de rand met blaadjes en keien, en wat de zusjes erbij halen: een kussen, een deken en thee.
##   Bed.bed({"stand": "slap"})      slap: ze hebben dorst · fris: ze staan overeind
##   Bed.strik({"kleur": "rood", "duikt": 1})      rood geel blauw; duikt: 0 hij staat er, 1 hij zakt, 2 je ziet nog net een topje
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Groen := preload("res://beeld1/groen.gd")
const Ruis := preload("res://kern/ruis.gd")
const Dakspullen := preload("res://plekken/dak/spullen.gd")
const Spul := preload("res://plekken/tuin/spul.gd")
const Hek := preload("res://plekken/tuin/hek.gd")
const R := preload("res://plekken/tuin/rijen.gd")
const Licht := preload("res://plekken/tuin/licht.gd")
const Maat := preload("res://plekken/tuin/maten.gd")

const MX := Maat.BED.x                 ## het midden van het bed
const ONDER := Maat.BED.y              ## en zijn voorkant

# ------------------------------------------------------------------ het bord

static func bord(p := {}) -> Art.Plaat:
	var t := Penseel.new(56, 58)
	for x: int in [12, 40]:
		t.bk(x, 28, x + 4, 54, R.HOUT, {"toon": 4})
		t.bk(x + 2, 28, x + 4, 54, R.HOUT, {"toon": 3, "op": true, "glad": true})
	t.vh([[3.6, 5], [52, 4], [53, 9], [52.4, 34], [47, 35], [4, 34.6], [3, 29]], R.HOUT, {"toon": 2})
	Dakspullen._nerf(t, Rect2i(0, 0, 56, 36), R.HOUT, 9, 27)
	t.bk(7, 7, 49, 32, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(8, 8, 49, 32, [Dakspullen.BORD], {"lijn": false, "glad": true})
	return Licht.bord(t, Vector2i(28, 53), Rect2i(7, 7, 42, 25), p.get("licht", false))

# ------------------------------------------------------------------ de bloemen

const TULP := ["a..a.a", "aabaab", "aabbab", "abbbbc", "abbbbc", ".bbbc.", "..cc.."]
const DAHLIA := ["..aaa...", ".aabaab.", "aababbab", "abbabbab", "ababbabc", ".bbabbc.", "..bccc.."]
const KNOP := [".aa.", "aabb", "abbc", ".bc."]
const ASTER := ["..a.a.b..", ".aaabab..", "a.abbba.b", "aabhhbab.", ".abhhbbbb", "bbbhhbbc.", ".b.bbb.bc", "..bcbcb..", "..b.c.c.."]
const SOORT := {"tulp": TULP, "dahlia": DAHLIA, "knop": KNOP, "aster": ASTER}
## [x, zoveel achter de voorkant, hoog, soort, rij]: van achter naar voren. In het midden blijven ze laag, want daarboven hangt het bord.
const BLOEMEN := [
	[-46, 27, 46, "dahlia", "BLOEM"], [-37, 29, 55, "tulp", "KORAAL"], [-28, 28, 47, "aster", "LILA"], [30, 28, 48, "tulp", "KORAAL"], [38, 29, 56, "dahlia", "BLOEM"], [45, 27, 45, "aster", "LILA"],
	[-19, 27, 21, "knop", "BLOEM"], [-9, 28, 19, "tulp", "LILA"], [2, 27, 21, "dahlia", "KORAAL"], [12, 28, 19, "tulp", "BLOEM"], [21, 27, 22, "knop", "LILA"],
	[-42, 20, 30, "tulp", "LILA"], [-32, 21, 34, "dahlia", "KORAAL"], [33, 21, 33, "tulp", "BLOEM"], [43, 20, 29, "dahlia", "KORAAL"], [-23, 18, 18, "aster", "BLOEM"], [25, 18, 19, "dahlia", "LILA"],
	[-13, 17, 13, "dahlia", "LILA"], [-3, 16, 12, "knop", "KORAAL"], [7, 17, 13, "aster", "BLOEM"], [17, 16, 13, "tulp", "KORAAL"], [-38, 13, 17, "knop", "BLOEM"], [38, 13, 17, "knop", "LILA"],
]
const RIJEN := {"BLOEM": R.BLOEM, "KORAAL": R.KORAAL, "LILA": R.LILA}

static func bed(p := {}) -> Art.Plaat:
	var fris: bool = p.get("stand", "slap") == "fris"
	var v := Vel.new(270, 300)
	v.ov(MX, ONDER - 18, 52, 19, R.AARDE if fris else R.DROOG, func(x: int, y: int) -> int:
		var kluit := Ruis.punt(x / 3, y / 2, 91)
		var barst := not fris and Ruis.vlek(x * 1.4, y * 2.4, 5.0, 92) > 0.47 and Ruis.vlek(x * 1.4, y * 2.4, 5.0, 92) < 0.53
		return (3 if fris else 2) + (4 if barst else 1 if kluit < 0.2 else -1 if kluit > 0.86 else 0))
	if fris: _struik(v)
	for i in BLOEMEN.size(): _bloem(v, MX + BLOEMEN[i][0], ONDER - BLOEMEN[i][1], BLOEMEN[i][2], SOORT[BLOEMEN[i][3]], RIJEN[BLOEMEN[i][4]], i + 1, fris)
	v.omlijn(6)
	return v.plaat(Maat.BED, Licht.op)

## Een dichte bos blad tussen de stelen: na het water is er bijna geen aarde meer te zien.
static func _struik(v: Vel) -> void:
	Groen.bos(v, [[MX - 38, ONDER - 26, 15, 19], [MX - 24, ONDER - 22, 13, 13], [MX, ONDER - 21, 30, 11], [MX + 24, ONDER - 22, 13, 13], [MX + 38, ONDER - 26, 14, 19]], Groen.BLAD, R.GROEN, {"zaad": 93, "toon": 2, "vol": true})

static func _bloem(v: Vel, x: float, y: float, hoog: float, vorm: Array, rij: Array, zaad: int, fris: bool) -> void:
	var opzij := -1.0 if Ruis.punt(zaad, 1, 95) < 0.5 else 1.0
	var zwier := 0.6 + 1.8 * Ruis.punt(zaad, 2, 95)
	var steel: Array
	if fris: steel = [[x, y], [x + opzij * zwier, y - hoog * 0.45], [x - opzij * 0.8, y - hoog + 3.0]]
	else: steel = [[x, y], [x + opzij * 1.0, y - hoog * 0.40], [x + opzij * 4.0, y - hoog * 0.55], [x + opzij * 8.0, y - hoog * 0.50], [x + opzij * 9.6, y - hoog * 0.34]]
	v.slinger(steel, 1.6 if fris else 1.9, R.GROEN if fris else R.DOR, 3 if fris else 4, {"kant": false})
	if fris and hoog > 26.0: for k in 4:                                      # blaadjes langs een lange steel
		var hier := y - hoog * (0.42 + 0.13 * k)
		var naar := 1.0 if k % 2 else -1.0
		v.vh([[x, hier + 1.0], [x + naar * 3.0, hier - 2.6], [x + naar * 6.0, hier - 3.0], [x + naar * 3.6, hier + 0.8]], R.GROEN, 2 if naar > 0.0 else 3, {"lijn": false})
	for k in 2:                                                               # twee lange bladeren: omhoog en een beetje om, of slap opzij
		var kant := opzij if k == 0 else -opzij
		var lang := (hoog * (0.40 if fris else 0.42) + 3.0) * (0.7 + 0.6 * Ruis.punt(zaad, 3 + k, 95))
		var uit := (3.0 + 3.6 * Ruis.punt(zaad, 5 + k, 95)) * kant
		var b: Array = [[x, y], [x + uit * 0.5, y - lang * 0.7], [x + uit, y - lang], [x + uit * 1.7, y - lang * 0.86]] if fris else [[x, y - 1], [x + kant * 5.0, y - lang * 0.55], [x + kant * 10.0, y - 1.0]]
		v.slinger(b, 2.6, R.GROEN if fris else R.DOR, (1 if kant > 0.0 else 3) + int(not fris), {"kant": false})
	var top: Array = steel[-1]
	var b := (vorm[0] as String).length()
	var h := vorm.size()
	var rijen: Array = vorm if fris else vorm.duplicate()
	if not fris: rijen.reverse()                                              # hij hangt met zijn kop naar beneden
	var t := 1 if fris else 3
	v.stempel(roundi(top[0] - b / 2.0), roundi(top[1] - h + 2.0) if fris else roundi(top[1] - 1.0), rijen, {"a": [rij, t - 1], "b": [rij, t + 1], "c": [rij, t + 3], "h": [R.PAARS, 3 if fris else 4]})

# ------------------------------------------------------------------ de bloemen met een strik

const VACHT := {"rood": R.ROS, "geel": R.KEI, "blauw": R.WIT}                 ## wie goed kijkt ziet achter de bloem twee puntjes van oren
const HART := {"rood": R.WIT, "geel": R.LILA, "blauw": R.BLOEM}
const LINT := {"rood": R.KORAAL, "geel": R.CITROEN, "blauw": R.BLAUW}
const PIOEN := ["....aaa.....", "..aababbaa..", ".abbabaabba.", "aabaabbbabba", "abbbabcbbabb", "abababbcbabc", "aabbcbbabbbc", ".bbbbcabbcc.", ".cbbbbbbbcc.", "..ccbbbccc..", "....ccc....."]

static func strik(p := {}) -> Art.Plaat:
	var kleur: String = p.get("kleur", "rood")
	var v := Vel.new(270, 300)
	var x: float = Maat.KOPPEN[kleur]
	var y: float = Maat.KOPVOET + [0.0, 11.0, 20.0][p.get("duikt", 0)]
	for kant: float in [-1.0, 1.0]:                                           # twee puntjes, half achter de bloem
		v.vh([[x + kant * 2.0, y - 22], [x + kant * 8.4, y - 31], [x + kant * 10.0, y - 20], [x + kant * 6.0, y - 16]], VACHT[kleur], 2 if kant > 0.0 else 3)
		v.vh([[x + kant * 5.0, y - 22], [x + kant * 8.0, y - 28], [x + kant * 8.6, y - 21]], R.BLOEM, 3, {"lijn": false, "kant": false})
	v.slinger([[x, y], [x + 0.8, y - 10], [x - 0.4, y - 22]], 2.4, R.GROEN, 4)
	for kant: float in [-1.0, 1.0]: v.vh([[x, y], [x + kant * 3.4, y - 7.0], [x + kant * 11.0, y - 5.4], [x + kant * 15.4, y - 1.0], [x + kant * 9.0, y + 1.0]], R.GROEN, 3 if kant > 0.0 else 4)
	# de strik, net onder de bloem
	for kant: float in [-1.0, 1.0]:
		v.vh([[x, y - 15], [x + kant * 8.4, y - 19.8], [x + kant * 9.6, y - 14.6], [x + kant * 8.0, y - 10.0]], LINT[kleur], 2 if kant > 0.0 else 3)
		v.vh([[x, y - 14], [x + kant * 5.0, y - 5.4], [x + kant * 1.8, y - 6.0]], LINT[kleur], 3 if kant > 0.0 else 4)
	v.blok(x - 2.2, y - 17.4, x + 2.2, y - 12.2, LINT[kleur], 1, {"rond": 1.0})
	v.stempel(int(x) - 6, int(y) - 29, PIOEN, {"a": [HART[kleur], 0 if kleur != "geel" else 1], "b": [HART[kleur], 2 if kleur != "rood" else 1], "c": [HART[kleur], 4 if kleur != "rood" else 3]})
	v.omlijn(6)
	for r in range(Maat.KOPVOET + 1, 300): for k in range(int(x) - 18, int(x) + 19): v.wis(k, r)      # wat achter de rand zakt
	return v.plaat(Vector2i(int(x), Maat.KOPVOET), Licht.op)

# ------------------------------------------------------------------ de rand

## Keien om de voorkant, en daarachter een rij lage blaadjes: daar komen de koppen achter vandaan.
static func rand(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	for i in 27:
		var u := (i + 0.5) / 27.0 * 2.0 - 1.0
		var x := MX + u * 50.0
		var y := ONDER - 8.0 - 12.0 * u * u
		for k in 3:
			var kant := (k - 1) * 3.2 + (Ruis.punt(i, k, 96) - 0.5) * 2.0
			v.vh([[x - 1.4, y + 2], [x + kant - 1.0, y - 5.0 - 2.0 * Ruis.punt(i, k, 97)], [x + kant + 1.4, y - 3.6], [x + 1.6, y + 2]], R.GRAS if (i + k) % 3 else R.GROEN, 3 + (k + i) % 2, {"lijn": false})
	for i in 13:
		var u := (i + 0.5) / 13.0 * 2.0 - 1.0
		var x := MX + u * 49.0
		var y := ONDER - 3.4 - 13.0 * u * u
		v.ov(x, y, 5.0 + 0.8 * Ruis.punt(i, 1, 98), 4.0 + 0.7 * Ruis.punt(i, 2, 98), R.KEI, [1, 2, 1, 2, 3][Ruis.heel(i, 3, 98) % 5], {"bol": true})
	v.omlijn(6)
	return v.plaat(Maat.BED, Licht.op)

# ------------------------------------------------------------------ wat de zusjes erbij halen

## wat: 1 het kussen onder hun kin · 2 en de deken over de rand · 3 en drie glazen thee, leeg
static func spul(p := {}) -> Art.Plaat:
	var wat: int = p.get("wat", 1)
	var v := Vel.new(270, 300)
	if wat > 1:
		Spul.deken(v, [[MX - 46, ONDER - 18], [MX + 46, ONDER - 18], [MX + 49, ONDER + 1], [MX + 22, ONDER + 4], [MX - 6, ONDER + 3], [MX - 30, ONDER + 4], [MX - 50, ONDER]])
		for x in range(MX - 48, MX + 48, 3): v.zet(x, ONDER + 4 - int(absf(x - MX) > 34.0), R.KORAAL, 3)      # franje
	Spul.kussen(v, Rect2(MX - 45, ONDER - 20, 90, 12))
	v.omlijn(6)
	var pl := v.plaat(Maat.BED, Licht.op)
	if wat < 3: return pl
	var t := Penseel.new(110, 60)
	t.plak(pl.img, 55 + pl.dx, 50 + pl.dy)
	for x: int in Maat.KOPPEN.values(): Hek.thee(t, 55 + x - MX, 50.0, false)
	return Licht.plaat(t.klaar(false), Vector2i(55, 50))
