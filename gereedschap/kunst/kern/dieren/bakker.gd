# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## De bakker van verhaal 5: Chaira, een gans. Druk, trots en doodmoe: een hoge witte muts, een zeegroen schort vol meel, en oogleden die half hangen. Ze werkt 's nachts, en valt overal staand in slaap.
##
## Dit bestand is de gans achter haar toonbank (of achter haar tafel), van voren. (0, 0) = midden op de achterrand van het blad. Wat van haar achter het blad zit is al weg; haar vleugels, en wat ze vasthoudt,
## liggen erop. Helemaal, van vier kanten: bakker@heel.gd. Slapend van opzij, als de letter Chaa: bakker@slaap.gd. Met het vlaggetje in haar muts: bakker@vlag.gd en bakker@vlagheel.gd.
## Een houding is een regel in DOE; wat daar niet staat is als in STIL.
## Maten: x naar je toe, y omhoog, z opzij (+ = links op het beeld). Een maat is 2 beeldpunten breed en 1,4 hoog.

const RECHT := PI / 4.0
const SCHORT := Color("#5FA39B")
const SCHORT_D := Color("#417F7C")
const MEEL := Color("#FFFFFF")
const MUTS := Color("#FFFFFF")
const MUTS_D := Color("#D5DCEA")
const DEEG := Color("#F6DDAE")
const KORST := Color("#DE9A4E")
const KORST_L := Color("#F2C27C")
const HOUT := Color("#D9A468")
const KEEL := Color("#7A3340")
const INKT := Color("#4F3D37")
const VLAG := Color("#FFF6E2")
const OP_HET_BLAD := ["arm1", "arm-1", "pen10", "pen11", "pen12", "pen13", "pen-10", "pen-11", "pen-12", "pen-13", "brood", "deeg", "rol", "lap", "pak", "strik"]      ## dit ligt op het blad, of hangt ervoor

## [elleboog, punt van de vleugel] vanaf haar heupen, voor de vleugel links op het beeld (z = +); aan de andere kant gespiegeld.
const ARM := {
	"blad": [Vector3(3.6, 2.4, 8.6), Vector3(8.6, -2.2, 6.6)],
	"dicht": [Vector3(0.4, 3.4, 8.2), Vector3(0.6, -2.6, 7.6)],
	"voor": [Vector3(2.4, 3.6, 8.0), Vector3(4.6, -1.2, 7.4)],
	"achter": [Vector3(-1.8, 3.6, 8.0), Vector3(-3.6, -1.4, 7.6)],
	"praat": [Vector3(3.2, 5.0, 9.6), Vector3(7.0, 6.6, 11.6)],
	"zij": [Vector3(2.0, 3.0, 10.4), Vector3(5.6, 0.6, 6.4)],
	"wijst": [Vector3(2.6, 7.4, 10.4), Vector3(4.4, 9.4, 16.0)],
	"zwaaitA": [Vector3(1.6, 9.4, 10.6), Vector3(2.4, 16.0, 13.6)],
	"zwaaitB": [Vector3(1.6, 9.0, 10.8), Vector3(2.6, 13.6, 16.0)],
	"juichtA": [Vector3(1.0, 10.0, 11.0), Vector3(1.6, 17.6, 13.4)],
	"juichtB": [Vector3(1.0, 9.0, 11.4), Vector3(1.8, 15.0, 16.0)],
	"schrikt": [Vector3(1.6, 8.0, 11.2), Vector3(3.6, 11.0, 15.4)],
	"klaptA": [Vector3(4.4, 6.4, 9.6), Vector3(9.0, 9.0, 7.0)],
	"klaptB": [Vector3(4.8, 5.6, 8.0), Vector3(10.0, 8.0, 2.2)],
	"rolt": [Vector3(5.0, 3.2, 8.8), Vector3(9.4, -0.6, 7.4)],
	"rolt_uit": [Vector3(6.4, 2.6, 8.6), Vector3(12.6, -0.8, 7.4)],
	"geeft": [Vector3(5.4, 3.6, 7.6), Vector3(11.0, 2.6, 4.2)],
	"zet": [Vector3(6.0, 2.4, 7.6), Vector3(12.0, -1.6, 4.4)],
	"gooit": [Vector3(3.6, 8.0, 9.6), Vector3(5.6, 14.0, 8.4)],
	"strooitA": [Vector3(4.6, 6.0, 9.8), Vector3(9.0, 7.6, 9.6)],
	"strooitB": [Vector3(4.6, 5.4, 9.8), Vector3(9.4, 5.0, 11.4)],
	"schept": [Vector3(3.0, 3.8, 10.0), Vector3(5.4, 1.0, 14.6)],
	"snavel": [Vector3(4.4, 7.0, 8.0), Vector3(8.0, 12.6, 3.4)],
	"trots": [Vector3(0.6, 4.6, 11.2), Vector3(3.8, 1.6, 7.2)],
}
## arm = beide vleugels, of [links op het beeld, rechts]; vast = wat ze vasthoudt; kop = [naar je toe, omhoog]; draai = haar kop opzij (+ = de kant die ze op kijkt); muts: hoe haar muts staat (0 recht, 1 hangt).
## oog: 0 half open (moe), 5 wijd open, -1 omlaag, 1 blij, 2 sip, 3 dicht, 4 schrik;  mond: 0 dicht, 1 lacht, 2 sip, 3 praat, 4 rond
const STIL := {"arm": "blad", "vast": "", "kop": [0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "helt": 0.0, "opzij": 0.0, "bol": 0.0, "mond": 0, "oog": 0, "muts": 0.0}
const DOE := {
	"rust": {}, "knipper": {"oog": 3}, "kijk": {"draai": 0.55, "oog": 5, "kop": [0.0, 1.0]},
	"praatA": {"mond": 3, "oog": 5, "kop": [0.3, 0.9], "knik": -0.08, "arm": ["blad", "praat"]}, "praatB": {"kop": [0.0, -0.3], "oog": 5, "arm": ["blad", "praat"]},
	"blijA": {"mond": 1, "oog": 1, "scheef": 0.09, "arm": "trots", "bol": 0.4}, "blijB": {"mond": 1, "oog": 1, "scheef": -0.09, "arm": "trots", "bol": 0.6, "kop": [0.0, 0.8]},
	"sip": {"mond": 2, "oog": 2, "knik": 0.18, "kop": [0.8, -2.0], "muts": 0.5},
	"schrikA": {"mond": 4, "oog": 4, "arm": "schrikt", "kop": [-0.4, 2.2], "muts": -0.2}, "schrikB": {"mond": 4, "oog": 4, "arm": "schrikt", "kop": [-0.2, 1.2]},
	"juichA": {"mond": 1, "oog": 1, "arm": "juichtA", "kop": [0.0, 1.0]}, "juichB": {"mond": 1, "oog": 1, "arm": "juichtB"},
	"wijs": {"arm": ["blad", "wijst"], "draai": 0.45, "oog": 5}, "wijs_praatA": {"arm": ["blad", "wijst"], "draai": 0.45, "mond": 3, "oog": 5, "kop": [0.3, 0.8]}, "wijs_praatB": {"arm": ["blad", "wijst"], "draai": 0.45, "oog": 5},
	"wuifA": {"arm": ["blad", "zwaaitA"], "mond": 1, "oog": 5}, "wuifB": {"arm": ["blad", "zwaaitB"], "mond": 1, "oog": 5},
	"hap1": {"arm": ["blad", "snavel"], "vast": "bolletje", "mond": 3}, "hap2": {"arm": ["blad", "geeft"], "mond": 0, "oog": 1, "kop": [0.0, 0.5]},
	# moe: haar kop zakt langzaam, en dan slaapt ze, staand
	"gaapt": {"mond": 5, "oog": 3, "arm": ["blad", "snavel"], "knik": -0.16, "kop": [-0.2, 1.4]},
	"dut": {"oog": 0, "knik": 0.16, "kop": [0.8, -1.8], "muts": 0.4}, "slaaptA": {"oog": 3, "knik": 0.26, "kop": [1.4, -3.2], "muts": 0.9}, "slaaptB": {"oog": 3, "knik": 0.23, "kop": [1.2, -2.6], "muts": 0.8, "bol": 0.7},
	"slaapt_praatA": {"oog": 3, "knik": 0.18, "kop": [1.3, -2.6], "muts": 0.9, "mond": 3}, "slaapt_praatB": {"oog": 3, "knik": 0.24, "kop": [1.4, -3.0], "muts": 0.9},
	# haar werk
	"gooitA": {"arm": ["blad", "gooit"], "vast": "op1", "oog": 5, "knik": -0.14, "draai": 0.20}, "gooitB": {"arm": "blad", "vast": "op2", "oog": 5, "knik": -0.18, "mond": 1},      # een bolletje deeg omhoog, en ...
	"vangt": {"arm": "trots", "vast": "op_muts", "oog": 1, "mond": 1, "muts": 0.4},                                                                            # ... ze vangt het met haar muts
	"roltA": {"arm": "rolt", "vast": "rol", "oog": -1, "knik": 0.10}, "roltB": {"arm": "rolt_uit", "vast": "rol", "oog": -1, "knik": 0.14, "helt": 0.10, "kop": [0.4, -0.6]},
	"geeft": {"arm": "geeft", "vast": "brood", "mond": 1, "oog": 5, "helt": 0.04}, "geeft_praatA": {"arm": "geeft", "vast": "brood", "mond": 3, "oog": 5, "helt": 0.04, "kop": [0.3, 0.8]}, "geeft_praatB": {"arm": "geeft", "vast": "brood", "oog": 5, "helt": 0.04},
	"legt": {"arm": "zet", "vast": "brood_laag", "oog": -1, "helt": 0.12, "knik": 0.10},
	"zwartbrood": {"arm": "geeft", "vast": "zwart", "mond": 1, "oog": 5, "helt": 0.04}, "zwartbrood_praatA": {"arm": "geeft", "vast": "zwart", "mond": 3, "oog": 5, "helt": 0.04, "kop": [0.3, 0.8]}, "zwartbrood_praatB": {"arm": "geeft", "vast": "zwart", "oog": 5, "helt": 0.04},
	"pakje": {"arm": "geeft", "vast": "pak", "mond": 1, "oog": 5, "helt": 0.04}, "pakje_praatA": {"arm": "geeft", "vast": "pak", "mond": 3, "oog": 5, "helt": 0.04, "kop": [0.3, 0.8]}, "pakje_praatB": {"arm": "geeft", "vast": "pak", "oog": 5, "helt": 0.04},
	"zetA": {"arm": "geeft", "oog": -1, "helt": 0.06}, "zetB": {"arm": "zet", "oog": -1, "helt": 0.12, "knik": 0.10},      # iets neerzetten dat de plek zelf tekent: haar bord, de bakplaat
	"klaptA": {"arm": "klaptA", "mond": 1, "oog": 1}, "klaptB": {"arm": "klaptB", "mond": 1, "oog": 1, "kop": [0.0, 0.7]},
	"strooitA": {"arm": ["blad", "strooitA"], "vast": "korrels1", "oog": 3, "knik": 0.10, "kop": [0.6, -1.0], "muts": 0.4}, "strooitB": {"arm": ["blad", "strooitB"], "vast": "korrels2", "oog": 3, "knik": 0.16, "kop": [0.8, -1.4], "muts": 0.5},      # met haar ogen dicht
	"veegtA": {"arm": "klaptB", "vast": "lap", "oog": -1, "kop": [0.2, -0.4]}, "veegtB": {"arm": ["klaptA", "klaptB"], "vast": "lap", "oog": -1, "kop": [0.2, -0.2], "opzij": 0.4},
	"trots": {"arm": "trots", "bol": 0.9, "oog": 3, "knik": -0.18, "kop": [-0.4, 1.4]}, "trots_praatA": {"arm": "trots", "bol": 0.9, "oog": 5, "mond": 3, "knik": -0.14, "kop": [-0.2, 1.6]}, "trots_praatB": {"arm": "trots", "bol": 0.7, "oog": 5, "knik": -0.06, "kop": [-0.2, 0.8]},
	# helemaal (bakker@heel.gd)
	"loopA": {"stap": 1, "arm": ["voor", "achter"], "rol": 0.08, "oog": 5}, "loopM": {"stap": 3, "arm": "dicht", "op": 0.7, "oog": 5}, "loopB": {"stap": 2, "arm": ["achter", "voor"], "rol": -0.08, "oog": 5},
}
const ALLEEN_HEEL := ["loopA", "loopM", "loopB"]

var s := {}
var vlaggetje := false             ## in haar muts (bakker@vlag.gd)

func _init() -> void: groot = 0.94

## Staat ze voor de toonbank (bakker@heel.gd)?
func heel() -> bool: return false
func houdingen() -> Array: return DOE.keys().filter(func(h: String) -> bool: return not h in ALLEEN_HEEL)

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#FBF3E2"), "d": Color("#DCD1BC"), "e": Color("#F59A3E"), "l": Color("#FFFCF4"), "t": Color("#EE8B33")},
		"loop": [1.0, 0.50, 1.4], "staat": "twee", "huid": Color("#FBF3E2"), "plek": "kade", "eigen": DOE, "alleen_voor": houdingen(),
	}

func houding(naam: String) -> Dictionary: return {"hx": 0, "hy": 0, "naam": naam}.merged(STIL).merged(DOE.get(naam, {}), true)

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	s = p
	var op: float = s.get("op", 0.0)
	var heup := Vector3(-1.0, (9.6 if heel() else 2.4) + op, 0)
	var yaw := RECHT if not heel() or not s.has("stap") else 0.24
	var ROND := Transform3D(Basis(Vector3.UP, -yaw), Vector3.ZERO)
	if heel(): _poten(ROND, heup)
	var LIJF := ROND * _stelsel(heup + Vector3(0, 0, s["opzij"]), 0.02 + s["helt"], 0.0, s.get("rol", 0.0) + s["opzij"] * 0.05)
	_T = LIJF
	var b: float = s["bol"]
	_bol(Vector3(0, 0.4, 0), Vector3(7.0 + b * 0.4, 6.8 + b * 0.3, 7.8 + b * 0.5), C["b"], "lijf")
	_bol(Vector3(1.4, 4.8, 0), Vector3(4.8 + b * 0.5, 4.8, 5.4 + b * 0.4), C["b"], "lijf", 3.0)
	_bol(Vector3(-6.6, 1.6, 0), Vector3(3.6, 2.4, 3.6), C["b"], "lijf", 3.0)
	for i in [0, -1, 1]:                       # haar staart, voor wie haar van achteren ziet
		var w := Vector3(-1.0, 0.75 - absf(i) * 0.2, i * 0.45).normalized()
		_blad(Vector3(-8.4, 2.4, i * 1.3) + w * 1.6, w, Vector3(0, 0, 1), Vector3(2.8, 1.5, 0.9), C["b"], "staart", 0.4)
	_schort()
	_wijs("rug", Vector3(-5.6, 7.0, 0))
	# haar hals: een rechte zuil, en hij buigt mee met haar kop
	var kop := ROND.affine_inverse() * (LIJF * Vector3(2.4 + s["kop"][0], 18.8 + s["kop"][1], 0))
	var voet := ROND.affine_inverse() * (LIJF * Vector3(1.6, 7.4, 0))
	_T = ROND
	_staf(voet, voet.lerp(kop, 0.45) + Vector3(-0.8, 0, 0), 3.6, 2.5, C["b"], "lijf", 3.0)
	_staf(voet.lerp(kop, 0.45) + Vector3(-0.8, 0, 0), kop + Vector3(-0.8, -0.4, 0), 2.5, 2.5, C["b"], "lijf", 1.0)
	_kop(ROND * _stelsel(kop, float(s["knik"]) + s["helt"] * 0.3, -float(s["draai"]) if not heel() or not s.has("stap") else 0.20, float(s["scheef"])))
	var arm: Variant = s["arm"]
	for i in 2: _arm(LIJF, _armstand(i), 1.0 if i == 0 else -1.0)
	_vast(LIJF)
	for r: Vector3 in [Vector3(0, 44, -12), Vector3(0, 44, 12), Vector3(18, 0, 0)]: _ruim.append(r)

func _armstand(i: int) -> Array:
	var a: String = s["arm"] if s["arm"] is String else s["arm"][i]
	return ARM["dicht" if heel() and a == "blad" else a]

## Een schort met een slabbetje, en meel: op haar borst, en een veeg waar ze haar vleugels afveegt.
func _schort() -> void:
	_kleur(Vector3(7.0, -1.6, 0), Vector3(7.6, 7.4, 7.0), SCHORT, "lijf")
	_kleur(Vector3(6.4, 6.0, 0), Vector3(5.0, 3.6, 4.0), SCHORT, "lijf")
	_kleur(Vector3(0, 1.4, 0), Vector3(20, 0.7, 20), SCHORT_D, "lijf")
	for kant: float in [-1.0, 1.0]: _staf(Vector3(5.2, 8.8, kant * 3.0), Vector3(3.6, 11.6, kant * 1.9), 0.5, 0.5, SCHORT_D, "lijf", 0.0)
	for q: Array in [[6.4, 6.8, -1.2, 1.3, 1.3], [6.4, 5.4, 1.0, 1.0, 1.0], [6.4, 4.8, -2.8, 0.55, 0.55], [6.4, 7.6, 1.8, 0.5, 0.5], [7.4, 3.2, 2.6, 0.55, 0.55], [7.4, 2.8, -1.0, 0.5, 0.5], [7.4, -1.6, 3.2, 0.9, 1.6], [7.4, -1.8, -3.0, 1.3, 1.0], [7.4, 0.0, -4.6, 0.55, 0.55], [7.4, -0.4, 0.8, 0.5, 0.5]]:
		_kleur(Vector3(q[0], q[1], q[2]), Vector3(3.0, q[4], q[3]), MEEL, "lijf")

## Oranje poten met zwemvliezen.
func _poten(t: Transform3D, heup: Vector3) -> void:
	var stap := int(s.get("stap", 0))
	for kant: float in [-1.0, 1.0]:
		var g := "poot%d" % kant
		var x := 0.0
		var y: float = s.get("op", 0.0) * 0.5
		if stap in [1, 2]:
			var voor := (stap == 1) == (kant < 0.0)
			x = 2.8 if voor else -2.2
			if voor: y += 1.0
		elif stap == 3 and kant > 0.0: y += 1.3
		_T = t
		_staf(heup + Vector3(0.2, -4.0, kant * 3.2), Vector3(0.0 + x, 1.6 + y, kant * 3.8), 1.5, 1.25, C["e"], g)
		_bol(Vector3(1.4 + x, 0.9 + y, kant * 4.0), Vector3(2.8, 0.95, 2.3), C["e"], g, 0.5)
		for i in [-1, 0, 1]: _staf(Vector3(1.0 + x, 0.8 + y, kant * 4.0 + i * 0.8), Vector3(4.2 + x - absf(i) * 0.5, 0.7 + y, kant * 4.2 + i * 2.1), 0.9, 0.85, C["e"], g, 0.5)

## Een vleugel is haar arm: een ronde bovenarm, een vlak dat breder wordt, en aan het eind drie veren als vingers.
func _arm(t: Transform3D, a: Array, kant: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := (a[0] as Vector3) * sp
	var h := (a[1] as Vector3) * sp
	var sch := Vector3(0.0, 6.6, 4.6) * sp
	e = e.lerp((sch + h) * 0.5, 0.45)          # een vleugel knikt niet zo scherp als een arm
	var g := "arm%d" % kant
	var r1 := (e - sch).normalized()
	var r := (h - e).normalized()
	var neer := Vector3(-0.35, -1, kant * 0.25)                                       # de kant waar de slagpennen hangen
	if absf(r.y) > 0.75: neer = Vector3(0.1, 0, kant if r.y > 0.0 else -kant * 0.6)
	neer = (neer - r * neer.dot(r)).normalized()
	_blad(sch.lerp(e, 0.5) + neer * 0.6, r1, neer, Vector3(sch.distance_to(e) * 0.5 + 2.0, 3.3, 2.0), C["b"], g)
	_blad(e.lerp(h, 0.42) + neer * 0.5, r, neer, Vector3(e.distance_to(h) * 0.5 + 1.8, 2.7, 1.6), C["b"], g, 2.0)
	for i in 4:                                # slagpennen: een waaier van haar elleboog tot het puntje
		var v: Vector3 = (r * (0.35 + i * 0.55) + neer * (1.1 - i * 0.30)).normalized()
		var m: Vector3 = e.lerp(h, 0.20 + i * 0.24) + neer * (1.5 - i * 0.45)
		_blad(m + v * 2.0, v, r, Vector3(3.3, 1.45, 0.9), C["b"], "pen%d%d" % [kant, i], 0.0)
		_kleur(m + v * 4.6, Vector3.ONE * 2.1, C["d"], "pen%d%d" % [kant, i])
	if kant > 0.0: _wijs("poot", h + r * 1.6)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0, 0.8, 0), Vector3(4.7, 4.5, 5.0), C["b"], "kop")
	_bol(Vector3(0.8, -1.2, 0), Vector3(4.3, 3.1, 5.0), C["b"], "kop", 1.5)
	var open_: float = {1: 0.8, 3: 1.9, 4: 1.5, 5: 3.4}.get(int(s["mond"]), 0.0)
	var onder: Color = (C["e"] as Color).darkened(0.16)
	if open_ > 0.0: _bol(Vector3(4.8, -2.4 - open_ * 0.4, 0), Vector3(2.6, 0.8 + open_ * 0.55, 2.3), KEEL, "keel")
	if open_ > 1.4: _kleur(Vector3(6.6, -3.2 - open_ * 0.5, 0), Vector3(2.4, 0.9, 1.5), TONG, "keel")
	_bol(Vector3(5.0, -2.8 - open_ * 0.95, 0), Vector3(2.9, 0.85, 1.9), onder, "onder")
	_bol(Vector3(5.6, -1.5, 0), Vector3(3.9, 1.35, 2.5), C["e"], "snavel")
	_bol(Vector3(4.2, -0.2, 0), Vector3(2.2, 1.7, 1.7), C["e"], "snavel", 1.2)
	_wijs("neus", Vector3(8.0, -0.2, 0))
	_wijs("bek", Vector3(9.0, -2.0, 0))
	_wijs("oog_ver", Vector3(4.0, 1.6, -2.9))
	_wijs("oog", Vector3(4.0, 1.6, 2.9))
	_wijs("blos", Vector3(3.6, -1.0, 4.0))
	_wijs("blos_ver", Vector3(3.6, -1.0, -4.0))
	_muts(t)

## Een hoge witte muts: een strakke band, een steel en een bol bovenop met plooien. Slaapt ze, dan zakt hij in, naar achteren en opzij.
func _muts(t: Transform3D) -> void:
	var zak: float = s["muts"]
	_T = t * _stelsel(Vector3(-0.8, 4.6, 0), -0.10)
	_bus(Vector3(0, 0.6, 0), 1.3, 4.6, 4.7, SCHORT, "band", 0.4)
	var z := maxf(zak, 0.0)
	var top := Vector3(-1.0 - z * 2.6, 7.6 - z * 3.0 - minf(zak, 0.0) * 4.0, -z * 3.2)
	_staf(Vector3(0, 2.4, 0), top + Vector3(0, -2.6, 0), 4.3, 4.6, MUTS, "muts")
	_bol(top, Vector3(5.6, 3.6 - z * 0.4, 6.4), MUTS, "muts", 1.6)
	for q: Array in [[2.6, 1.0, -4.0, 2.9], [3.4, 1.4, 0.2, 3.1], [2.4, 0.9, 4.0, 2.9], [-3.2, 1.0, 2.6, 3.0], [-3.2, 1.0, -2.8, 3.0]]: _bol(top + Vector3(q[0], q[1], q[2]), Vector3(1, 0.9, 1) * q[3], MUTS, "muts", 0.9)
	for q: float in [-2.7, -0.3, 2.2]:        # de plooien in de steel
		var v0: Vector3 = Vector3(4.6, 3.6, q)
		_kleur(v0.lerp(top + Vector3(4.6, -2.6, q * 1.2), 0.42), Vector3(1.4, 2.5, 0.36), MUTS_D, "muts", Vector3(0, 0, z * 0.3))
	_wijs("muts", top + Vector3(0.4, 4.4, 0))
	if vlaggetje: _vlaggetje(top)

## Het vlaggetje uit het eerste brood: een stokje, en een papiertje dat naar rechts wijst (naar links staat het voor de bol). De letters zet het spel er niet op: daarvoor is het te klein.
func _vlaggetje(top: Vector3) -> void:
	var a := top + Vector3(0.6, 1.0, -2.4)
	var b := a + Vector3(0.0, 8.0, -1.0)
	var w := Vector3(-0.62, 0.10, -0.78)          # schuin naar achteren: zo zie je hem van voren en van achteren
	_staf(a, b, 0.42, 0.42, HOUT, "stokje")
	_blad(b + Vector3(0.0, -2.0, 0.0) + w * 3.9, w, Vector3(0, 1, 0), Vector3(4.4, 2.5, 0.5), VLAG, "vlag")
	for i in 3: _kleur(b + Vector3(0.0, -2.0 + (0.5 if i == 1 else 0.0), 0.0) + w * (2.0 + i * 1.8), Vector3(0.8, 0.55 + 0.3 * (i % 2), 0.8), Color("#C98B2F"), "vlag")
	_ruim.append(_T * (b + Vector3(0, 2, -9)))

# ------------------------------------------------------------------------------ wat ze vastheeft

func _brood(m: Vector3, maat: float, korst: Color, licht: Color) -> void:
	_bol(m, Vector3(3.8, 2.5, 5.2) * maat, korst, "brood")
	for i in [-1, 0, 1]: _kleur(m + Vector3(0.8, 1.6, i * 2.6) * maat, Vector3(2.6, 1.6, 0.55) * maat, licht, "brood", Vector3(0, 0.5, 0))

func _vast(t: Transform3D) -> void:
	_T = t
	var h0 := _armstand(0)[1] as Vector3
	var h1 := (_armstand(1)[1] as Vector3) * Vector3(1, 1, -1)
	var m := (h0 + h1) * 0.5
	match str(s["vast"]):
		"brood": _brood(m + Vector3(2.0, 1.6, 0), 1.0, KORST, KORST_L)
		"brood_laag": _brood(m + Vector3(2.0, 0.6, 0), 1.0, KORST, KORST_L)
		"zwart":
			_brood(m + Vector3(2.0, 1.6, 0), 1.0, Color("#3B3648"), Color("#5B566E"))
			for q: Array in [[3.0, 1.0], [-3.4, 0.2]]: _staf(m + Vector3(4.0, -0.4, q[0]), m + Vector3(4.2, -1.8 - q[1], q[0]), 0.7, 0.85, Color("#2E2A3C"), "brood", 0.4)      # hij drupt
		"pak":
			_doos(m + Vector3(2.0, 2.2, 0), Vector3(3.4, 3.0, 4.4), Color("#F6E2B8"), "pak", 0.5)
			_kleur(m + Vector3(2.0, 2.2, 0), Vector3(12, 12, 0.8), Color("#D9483F"), "pak")
			for k: float in [-1.0, 1.0]: _blad(m + Vector3(2.6, 6.0, k * 1.6), Vector3(0, 0.5, k), Vector3(0, 1, -k * 0.5), Vector3(1.8, 1.1, 0.7), Color("#D9483F"), "strik")
			_bol(m + Vector3(3.0, 5.5, 0), Vector3.ONE * 0.9, Color("#B4342F"), "strik")
		"rol":
			_staf(m + Vector3(1.2, 0.0, -6.0), m + Vector3(1.2, 0.0, 6.0), 1.7, 1.7, HOUT, "rol")
			for k: float in [-1.0, 1.0]: _staf(m + Vector3(1.2, 0.0, k * 6.0), m + Vector3(1.2, 0.0, k * 8.6), 0.8, 0.9, HOUT.darkened(0.18), "rol")
		"bolletje": _bol(h1 + Vector3(1.0, 1.4, 0.6), Vector3.ONE * 1.8, KORST, "brood")
		"op1": _bol(h1 + Vector3(0.6, 4.4, 0.6), Vector3.ONE * 2.1, DEEG, "deeg")
		"op2": _T = Transform3D.IDENTITY; _bol((_punt["muts"] as Vector3) + Vector3(0.0, 5.0, 0.0), Vector3(2.1, 2.3, 2.1), DEEG, "deeg")
		"op_muts": _T = Transform3D.IDENTITY; _bol((_punt["muts"] as Vector3) + Vector3(0.0, 0.4, 0.0), Vector3(2.7, 1.7, 2.7), DEEG, "deeg")
		"korrels1", "korrels2":
			var k := 0.0 if s["vast"] == "korrels1" else 2.2
			for i in 5: _bol(h1 + Vector3(2.4 + (i % 2) * 1.4, -1.6 - k - (i * 2 % 5) * 1.3, (i - 2) * 2.1 + 0.6), Vector3.ONE * 0.8, Color("#FFD35A"), "korrel%d" % i)
		"lap":
			_blad(m + Vector3(3.0, -1.8, 0), Vector3(0.1, -1, 0.1), Vector3(0, 0, 1), Vector3(4.0, 3.8, 0.9), MEEL, "lap", 0.4)
			for i in [-1, 1]: _kleur(m + Vector3(2.4, -1.4, i * 1.9), Vector3(3, 9, 0.45), Color("#E58A4B"), "lap")

# ------------------------------------------------------------------------------ achter het blad

func _kijk(zicht: int) -> Dictionary:
	var z := super(zicht)
	if heel(): return z
	var delen: Array = []
	for v: Dictionary in _vorm: if not v["g"] in delen: delen.append(v["g"])
	for y in range(maxi(0, -int(z["y0"])), z["h"]):
		for x: int in z["b"]:
			var j: int = y * z["b"] + x
			if z["gr"][j] >= 0 and not delen[z["gr"][j]] in OP_HET_BLAD and not (delen[z["gr"][j]] as String).begins_with("korrel"): z["gr"][j] = -1; z["t"][j] = -999.0
	return z

# ------------------------------------------------------------------------------ ogen en neusgaten, in pixels

## 0 = half open: haar oogleden hangen. 5 = open.
const OGEN := {
	0: [".....", "ddddd", "XXXXX", "XXoXX", ".XXX."],
	5: [".XXX.", "XXoXX", "XXoXX", "XXXXX", ".XXX."],
	-1: [".....", "ddddd", "ddddd", "XXXXX", ".XXX."],
	1: [".....", ".XXX.", "XX.XX", "X...X", "....."],
	2: [".dd..", "ddddd", "XXXXX", "XXoXX", ".XXX."],
	3: [".....", ".....", "X...X", "XX.XX", ".XXX."],
	4: ["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."],
}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": INKT, "o": Color.WHITE, "w": Color.WHITE, "d": Color("#D9BFA9"), "n": (C["e"] as Color).darkened(0.42), "p": Color("#F6B8A8"), "k": Color("#C9A893")}
	var q := int(s["oog"])
	for naam: String in ["oog_ver", "oog"]:
		var rijen: Array = OGEN[q]
		if q == 2 and naam == "oog": rijen = rijen.map(func(r: String) -> String: return r.reverse())
		_rij(img, z, naam, rijen, K, o, spiegel)
		if q in [0, 2, 3, -1]: _erop(img, z, naam, [".kkk."], K, o, spiegel, Vector2i(0, 4 if q != 3 else 5))      # een kringetje: ze sliep de hele nacht niet
	if q != 4: for naam: String in ["blos", "blos_ver"]: _erop(img, z, naam, [".pp.", "pppp"], K, o, spiegel)
	_erop(img, z, "neus", ["n..n"], K, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	_bouw(naam)
	var uit := {}
	for k: String in ["bek", "poot", "muts"]:
		var a: Array = []
		for r in 4:
			var q := _naar(_punt[k], 0 if r in [0, 3] or not heel() else 1)
			a.append([roundi(-q.x if r in [2, 3] else q.x), roundi(q.y)])
		uit[k] = a
	return uit
