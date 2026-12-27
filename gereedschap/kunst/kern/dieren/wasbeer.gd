# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## De wasbeer van het winkeltje (verhaal 4): netjes en vlug. Ze wast alles, ook wat daar niet tegen kan. Een geel schort, een gele band met een knoop tussen haar oren, en in elke poot een doek.
## Haar kop en haar geringde staart komen van Tinus, de stationschef van Leesspel (tinus.gd).
##
## Dit bestand is de wasbeer achter haar toonbank, van voren. (0, 0) = midden op de bovenkant van het blad. Wat van haar achter het blad zit is al weg; haar poten, en wat ze vasthoudt, liggen erop.
## Helemaal, voor de toonbank langs: wasbeer@heel.gd. Een houding is een regel in DOE; wat daar niet staat is als in STIL.
## Maten: x naar je toe, y omhoog, z opzij (+ = links op het beeld). Een maat is 2,1 beeldpunt breed en 1,5 hoog.

const RECHT := PI / 4.0
const GEEL := Color("#F7CF5C")
const GEEL_D := Color("#D9A53C")
const STIPPEL := Color("#FFF8E2")
const DOEK := Color("#F3F7FA")
const DOEK_S := Color("#7DB9D3")
const SCHUIM := Color("#F4FBFF")
const BAKJE := Color("#8CC9D6")
const BOL := Color("#F7A8B4")
const KAN := Color("#8FB7DE")
const STAAL := Color("#CBD6DE")
const OP_HET_BLAD := ["hand1", "hand-1", "doek", "doek2", "bakje", "bol", "schep", "kan", "straal", "arm1", "arm-1"]      ## dit ligt op het blad, of hangt ervoor

## [elleboog, hand] vanaf haar heupen, voor de arm links op het beeld (z = +); aan de andere kant gespiegeld.
const ARM := {
	"blad": [Vector3(3.2, 0.6, 7.6), Vector3(8.6, -3.4, 5.4)],
	"blad_in": [Vector3(3.4, 0.2, 8.4), Vector3(9.6, -3.4, 2.4)],
	"blad_uit": [Vector3(2.6, 0.6, 8.4), Vector3(8.0, -3.4, 8.8)],
	"hangt": [Vector3(0.8, 4.0, 8.4), Vector3(2.4, -0.8, 8.8)],
	"voor": [Vector3(1.4, 4.0, 8.2), Vector3(4.0, 0.0, 8.0)],
	"achter": [Vector3(-1.2, 4.0, 8.2), Vector3(-2.4, -0.4, 8.4)],
	"praat": [Vector3(3.4, 3.8, 9.2), Vector3(8.0, 5.0, 10.2)],
	"wijst": [Vector3(3.0, 7.4, 10.0), Vector3(5.0, 9.0, 14.6)],
	"zwaaitA": [Vector3(2.0, 8.4, 10.6), Vector3(3.0, 14.2, 13.4)],
	"zwaaitB": [Vector3(2.0, 8.4, 10.4), Vector3(3.4, 15.0, 10.8)],
	"juichtA": [Vector3(1.4, 10.0, 10.8), Vector3(2.0, 16.4, 12.6)],
	"juichtB": [Vector3(1.4, 9.2, 11.2), Vector3(2.4, 15.0, 14.0)],
	"schrikt": [Vector3(3.6, 7.6, 9.6), Vector3(7.4, 11.6, 9.6)],
	"oorA": [Vector3(3.0, 11.0, 11.6), Vector3(3.0, 18.4, 9.6)],
	"oorB": [Vector3(3.0, 11.6, 11.8), Vector3(3.0, 20.0, 8.2)],
	"klaptA": [Vector3(5.0, 4.2, 8.8), Vector3(9.4, 7.0, 3.6)],
	"klaptB": [Vector3(5.0, 4.2, 8.4), Vector3(9.8, 7.2, 1.3)],
	"schuift": [Vector3(7.0, 0.6, 7.0), Vector3(14.0, -3.2, 4.0)],
	"telt": [Vector3(6.0, 2.8, 8.0), Vector3(12.6, 0.4, 2.6)],
	"geeft": [Vector3(6.0, 3.0, 8.0), Vector3(12.4, 3.4, 4.6)],
	"zetA": [Vector3(5.0, 3.4, 9.0), Vector3(10.0, 2.4, 8.4)],
	"zetB": [Vector3(5.0, 1.8, 9.6), Vector3(10.6, -2.2, 11.4)],
	"schept": [Vector3(3.6, 3.4, 10.0), Vector3(7.0, -1.0, 13.6)],
	"schept_op": [Vector3(3.6, 5.4, 10.2), Vector3(7.4, 7.4, 13.0)],
	"veegtA": [Vector3(3.0, 7.0, 10.2), Vector3(6.0, 9.6, 14.6)],
	"veegtB": [Vector3(3.0, 5.6, 10.2), Vector3(7.0, 4.0, 14.6)],
	"schenkt": [Vector3(5.0, 6.6, 9.4), Vector3(9.4, 9.4, 7.4)],
	"duwt": [Vector3(4.6, 6.0, 7.6), Vector3(9.8, 4.4, 5.4)],
	"hap": [Vector3(6.6, 7.6, 8.4), Vector3(9.8, 11.6, 3.0)],
}
## arm = beide armen, of [links op het beeld, rechts]; vast = wat ze in haar poten heeft; draai = haar kop opzij (+ = de kant die ze op kijkt); schuim = op haar oren.
## mond: 0 dicht, 1 lacht, 2 sip, 3 praat, 4 rond;  oog: 0 open, -1 omlaag, 1 blij, 2 sip, 3 dicht, 4 schrik
const STIL := {"arm": "blad", "vast": "doeken", "kop": [0.0, 0.0], "knik": -0.04, "draai": 0.0, "scheef": 0.0, "helt": 0.0, "opzij": 0.0, "oor": "rust", "mond": 0, "oog": 0, "schuim": false}
const DOE := {
	"rust": {}, "knipper": {"oog": 3}, "kijk": {"draai": 0.40, "oor": "perk"},
	"praatA": {"mond": 3, "kop": [0.2, 0.6], "knik": -0.08}, "praatB": {"kop": [0.0, -0.2]},
	"blijA": {"mond": 1, "oog": 1, "oor": "perk", "scheef": 0.07}, "blijB": {"mond": 1, "oog": 1, "oor": "perk", "scheef": -0.07, "kop": [0.0, 0.6]},
	"sip": {"mond": 2, "oog": 2, "oor": "hang", "knik": 0.16, "kop": [0.4, -1.4]},
	"schrikA": {"mond": 4, "oog": 4, "oor": "perk", "arm": "schrikt", "vast": "", "kop": [-0.4, 1.2]}, "schrikB": {"mond": 4, "oog": 4, "oor": "perk", "arm": "schrikt", "vast": "", "kop": [-0.2, 0.5]},
	"juichA": {"mond": 1, "oog": 1, "oor": "perk", "arm": "juichtA", "vast": "", "kop": [0.0, 0.8]}, "juichB": {"mond": 1, "oog": 1, "oor": "perk", "arm": "juichtB", "vast": ""},
	"wijs": {"arm": ["blad", "wijst"], "vast": "doek", "draai": 0.30}, "wijs_praatA": {"arm": ["blad", "wijst"], "vast": "doek", "draai": 0.30, "mond": 3, "kop": [0.2, 0.6]}, "wijs_praatB": {"arm": ["blad", "wijst"], "vast": "doek", "draai": 0.30},
	"wuifA": {"arm": ["blad", "zwaaitA"], "vast": "doek", "mond": 1}, "wuifB": {"arm": ["blad", "zwaaitB"], "vast": "doek", "mond": 1},
	"hap1": {"arm": ["blad", "geeft"], "vast": "ijs2", "mond": 1}, "hap2": {"arm": ["blad", "hap"], "vast": "ijs2", "mond": 3, "oog": 1},
	"slaaptA": {"oog": 3, "oor": "hang", "knik": 0.30, "kop": [0.6, -2.0]}, "slaaptB": {"oog": 3, "oor": "hang", "knik": 0.26, "kop": [0.5, -1.5]},
	# wassen en poetsen
	"poetstA": {"arm": ["blad_uit", "blad_in"], "oog": -1, "opzij": 0.8, "knik": 0.10, "scheef": 0.04}, "poetstB": {"arm": ["blad_in", "blad_uit"], "oog": -1, "opzij": -0.8, "knik": 0.10, "scheef": -0.04},
	"poetst_praatA": {"arm": ["blad_uit", "blad_in"], "mond": 3, "opzij": 0.8}, "poetst_praatB": {"arm": ["blad_in", "blad_uit"], "opzij": -0.8},
	"orenA": {"arm": "oorA", "vast": "", "schuim": true, "oog": 1, "mond": 1, "scheef": 0.07}, "orenB": {"arm": "oorB", "vast": "", "schuim": true, "oog": 1, "mond": 1, "scheef": -0.07},
	"oren_praatA": {"arm": "oorA", "vast": "", "schuim": true, "oog": 3, "mond": 3, "scheef": 0.05}, "oren_praatB": {"arm": "oorB", "vast": "", "schuim": true, "oog": 3, "scheef": -0.05},
	"schuim": {"schuim": true}, "schuim_knipper": {"schuim": true, "oog": 3}, "schuim_praatA": {"schuim": true, "mond": 3, "kop": [0.2, 0.6]}, "schuim_praatB": {"schuim": true},
	"veegtA": {"arm": ["blad", "veegtA"], "vast": "veegt", "draai": 0.40}, "veegtB": {"arm": ["blad", "veegtB"], "vast": "veegt", "draai": 0.40, "oog": -1},
	# het winkeltje
	"schuift": {"arm": "schuift", "vast": "", "helt": 0.12, "mond": 1, "kop": [0.6, -0.6]}, "schuift_praatA": {"arm": "schuift", "vast": "", "helt": 0.12, "mond": 3, "kop": [0.6, 0.0]}, "schuift_praatB": {"arm": "schuift", "vast": "", "helt": 0.12, "kop": [0.6, -0.6]},
	"teltA": {"arm": ["telt", "blad"], "vast": "", "oog": -1, "helt": 0.08, "knik": 0.18, "kop": [0.8, -0.8]}, "teltB": {"arm": ["schuift", "blad"], "vast": "", "oog": -1, "helt": 0.08, "knik": 0.24, "kop": [0.8, -1.4], "mond": 3},
	"klaptA": {"arm": "klaptA", "vast": "", "mond": 1, "oog": 1, "oor": "perk"}, "klaptB": {"arm": "klaptB", "vast": "", "mond": 1, "oog": 1, "oor": "perk", "kop": [0.0, 0.6]},
	"deeltA": {"arm": ["blad", "zetA"], "vast": "ijs", "draai": 0.22, "mond": 1}, "deeltB": {"arm": ["blad", "zetB"], "vast": "ijs", "draai": 0.26, "oog": -1, "opzij": -0.6},
	"scheptA": {"arm": ["blad", "schept"], "vast": "schep", "draai": 0.40, "oog": -1, "opzij": -0.8, "knik": 0.14}, "scheptB": {"arm": ["blad", "schept_op"], "vast": "schep_vol", "draai": 0.36, "mond": 1},
	"schenktA": {"arm": ["schenkt", "blad_in"], "vast": "kan", "oog": -1, "knik": 0.10}, "schenktB": {"arm": ["schenkt", "blad_in"], "vast": "kan_uit", "oog": -1, "knik": 0.12},
	"geeft": {"arm": ["geeft", "blad"], "vast": "bakje", "mond": 1, "helt": 0.06}, "geeft_praatA": {"arm": ["geeft", "blad"], "vast": "bakje", "mond": 3, "helt": 0.06, "kop": [0.2, 0.6]}, "geeft_praatB": {"arm": ["geeft", "blad"], "vast": "bakje", "helt": 0.06},
	"geeft_ijs": {"arm": ["geeft", "blad"], "vast": "ijs1", "mond": 1, "oor": "perk", "helt": 0.06}, "geeft_ijs_praatA": {"arm": ["geeft", "blad"], "vast": "ijs1", "mond": 3, "helt": 0.06, "kop": [0.2, 0.6]}, "geeft_ijs_praatB": {"arm": ["geeft", "blad"], "vast": "ijs1", "mond": 1, "helt": 0.06},
	# voor de toonbank langs (wasbeer@heel.gd)
	"loopA": {"stap": 1, "arm": ["voor", "achter"], "vast": "", "rol": 0.05}, "loopM": {"stap": 3, "arm": "hangt", "vast": "", "op": 0.7}, "loopB": {"stap": 2, "arm": ["achter", "voor"], "vast": "", "rol": -0.05},
	"duwtA": {"stap": 1, "arm": "duwt", "vast": "", "helt": 0.34, "oog": 0, "mond": 1}, "duwtB": {"stap": 2, "arm": "duwt", "vast": "", "helt": 0.38, "oog": 3},
}
const ALLEEN_HEEL := ["loopA", "loopM", "loopB", "duwtA", "duwtB"]

var s := {}

func _init() -> void: groot = 0.94

## Staat ze voor de toonbank (wasbeer@heel.gd)?
func heel() -> bool: return false
func houdingen() -> Array: return DOE.keys().filter(func(h: String) -> bool: return not h in ALLEEN_HEEL)

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#B3A8A4"), "d": Color("#6E5F66"), "e": Color("#8E7E83"), "l": Color("#F6EEE4"), "t": Color("#7F7075"), "s": Color("#D8CCC3")},
		"loop": [1.25, 0.40, 1.8], "staat": "twee", "huid": Color("#6E5F66"), "plek": "kade", "eigen": DOE, "alleen_voor": houdingen(),
	}

func houding(naam: String) -> Dictionary: return {"hx": 0, "hy": 0, "naam": naam}.merged(STIL).merged(DOE.get(naam, {}), true)

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	s = p
	var op: float = s.get("op", 0.0)
	var heup := Vector3(-1.0, (7.2 if heel() else 5.0) + op, 0)
	var yaw := RECHT if not heel() or not s.has("stap") else 0.30
	var ROND := Transform3D(Basis(Vector3.UP, -yaw), Vector3.ZERO)
	if heel(): _benen(ROND, heup)
	_staart(ROND, heup)
	var LIJF := ROND * _stelsel(heup + Vector3(0, 0, s["opzij"]), 0.03 + s["helt"], 0.0, s.get("rol", 0.0) + s["opzij"] * 0.05)
	_T = LIJF
	_bol(Vector3(0, 0.6, 0), Vector3(7.0, 6.6, 7.8), C["b"], "lijf")
	_bol(Vector3(0, 7.0, 0), Vector3(5.2, 5.0, 6.2), C["b"], "lijf", 4.0)
	_schort()
	_wijs("rug", Vector3(-5.0, 8.6, 0))
	_kop(ROND * _stelsel(ROND.affine_inverse() * (LIJF * Vector3(0.8 + s["kop"][0], 11.0 + s["kop"][1], 0)), float(s["knik"]) + s["helt"] * 0.3, -float(s["draai"]) if not heel() or not s.has("stap") else 0.20, float(s["scheef"])))
	var arm: Variant = s["arm"]
	for i in 2: _arm(LIJF, ARM[arm if arm is String else arm[i]] if not heel() or not (arm is String and arm == "blad" or arm is Array and arm[i].begins_with("blad")) else ARM["hangt"], 1.0 if i == 0 else -1.0)
	_vast(LIJF, arm)
	for r: Vector3 in [Vector3(0, 34, -12), Vector3(0, 34, 12), Vector3(16, 0, 0)]: _ruim.append(r)

## Het schort: een slabbetje, een bandje om haar middel, en stippen.
func _schort() -> void:
	_kleur(Vector3(7.0, -1.0, 0), Vector3(7.4, 7.4, 6.8), GEEL, "lijf")
	_kleur(Vector3(6.0, 6.6, 0), Vector3(5.0, 4.0, 3.8), GEEL, "lijf")
	_kleur(Vector3(0, 2.6, 0), Vector3(20, 0.7, 20), GEEL_D, "lijf")
	for q: Array in [[5.2, 6.6, -1.6], [5.2, 5.0, 1.4], [6.8, 0.2, -3.4], [6.8, 0.0, 3.2], [7.0, -0.8, 0.0], [6.2, -3.4, -1.8], [6.2, -3.4, 1.9]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(3.0, 0.62, 0.62), STIPPEL, "lijf")

func _benen(t: Transform3D, heup: Vector3) -> void:
	var stap := int(s.get("stap", 0))
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		var x := 0.0
		var y: float = s.get("op", 0.0) * 0.5
		if stap in [1, 2]:
			var voor := (stap == 1) == (kant < 0.0)
			x = 2.8 if voor else -2.2
			if voor: y += 1.0
		elif stap == 3 and kant > 0.0: y += 1.3
		_T = t
		_staf(heup + Vector3(0.3, -2.6, kant * 3.6), Vector3(0.0 + x, 2.4 + y, kant * 4.5), 3.5, 2.7, C["b"], g)
		_bol(Vector3(1.4 + x, 1.7 + y, kant * 4.8), Vector3(3.9, 1.9, 2.9), C["t"], g, 0.6)

func _arm(t: Transform3D, a: Array, kant: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := (a[0] as Vector3) * sp
	var h := (a[1] as Vector3) * sp
	var r := (h - e).normalized()
	_staf(Vector3(0.4, 8.4, 5.0) * sp, e, 2.5, 2.2, C["b"], "arm%d" % kant)
	_staf(e, h - r * 1.0, 2.2, 1.9, C["d"], "arm%d" % kant, 0.8)
	_bol(h + r * 0.4, Vector3.ONE * 2.2, C["t"], "hand%d" % kant, 0.3)
	if kant > 0.0: _wijs("poot", h + r * 1.6)

## Een dikke staart met ringen, die achter haar schouder omhoog krult.
func _staart(t: Transform3D, heup: Vector3) -> void:
	_T = t
	var l: Array = [Vector3(-5.0, -1.0, 1.0), Vector3(-7.0, 0.0, 6.0), Vector3(-7.4, 5.0, 10.0), Vector3(-7.2, 10.4, 11.0), Vector3(-7.0, 15.0, 9.4)]
	if s["mond"] == 2: l = [Vector3(-5.0, -1.0, 1.0), Vector3(-7.0, -2.0, 6.0), Vector3(-7.4, 0.0, 9.6), Vector3(-7.2, 3.4, 11.0), Vector3(-7.0, 6.6, 11.0)]
	elif s["naam"] in ["kijk", "blijB", "praatA", "poetstB", "klaptB", "loopB", "duwtB"]: l[4] = Vector3(-7.0, 15.4, 11.0)
	var n := l.size() - 1
	var vorig: Vector3 = l[0]
	for i in 18:
		var u := (i + 1) / 18.0 * n
		var a := mini(int(u), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], u - a)
		_staf(heup + vorig, heup + w, _dik(i / 18.0), _dik((i + 1) / 18.0), C["d"] if i % 4 < 2 else C["s"], "staart", 0.3)
		vorig = w

static func _dik(t: float) -> float: return 1.8 + 1.5 * sin(minf(t * 1.25, 1.0) * PI * 0.56) - 1.6 * smoothstep(0.78, 1.0, t)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.2, 4.6, 0), Vector3(6.2, 5.8, 7.4), C["b"], "kop")
	for kant: float in [-1.0, 1.0]:
		_bol(Vector3(1.8, 2.4, kant * 3.8), Vector3(4.3, 3.4, 4.0), C["b"], "kop", 1.6)
		_staf(Vector3(0.6, 2.4, kant * 5.6), Vector3(-0.8, 0.8, kant * 9.0), 2.6, 0.6, C["l"], "kop", 1.6)
	_bol(Vector3(6.4, 1.9, 0), Vector3(3.6, 2.6, 3.5), C["l"], "kop", 0.8)
	if s["mond"] in [3, 4]: _bol(Vector3(5.8, 0.0, 0), Vector3(2.8, 2.0, 2.5), C["l"], "kop", 0.8)
	_kleur(Vector3(6.0, 3.4, 0), Vector3(6.6, 5.7, 10.0), C["l"], "kop")
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(5.0, 4.7, kant * 4.2), Vector3(5.0, 2.7, 4.3), C["d"], "kop", Vector3(kant * 0.42, 0, 0))
	_kleur(Vector3(5.4, 7.2, 0), Vector3(4.4, 3.4, 1.2), C["e"], "kop")
	_kleur(Vector3(8.4, 1.4, 0), Vector3(3.4, 2.5, 3.6), C["l"], "kop")
	for kant: float in [-1.0, 1.0]:
		var m: Vector3 = {"perk": Vector3(-0.4, 10.0, 6.4), "hang": Vector3(-1.0, 7.2, 7.8)}.get(s["oor"], Vector3(-0.6, 9.0, 6.6))
		m.z *= kant
		var g := "oor%d" % kant
		_bol(m, Vector3(1.7, 3.0, 3.0), C["l"], g)
		_kleur(m + Vector3(-1.4, 0, 0), Vector3(2.0, 2.5, 2.5), C["b"], g)
		_kleur(m + Vector3(1.6, -0.2, 0), Vector3(1.7, 2.0, 2.0), C["d"], g)
		if s["schuim"]:
			for q: Vector3 in [Vector3(0.8, 2.0, -0.6), Vector3(0.6, 2.4, 1.6), Vector3(1.6, 0.6, 1.9), Vector3(1.8, 0.2, -0.8), Vector3(1.0, 3.6, 0.6)]: _bol(m + q * Vector3(1, 1, kant), Vector3.ONE * (1.9 - absf(q.y - 2.0) * 0.25), SCHUIM, "schuim%d" % kant, 0.5)
	# de band, met een knoop bovenop
	_T = t * _stelsel(Vector3(0.4, 8.7, 0), -0.10)
	_bus(Vector3(0, -0.2, 0), 0.8, 5.7, 5.2, GEEL, "band", 0.7)
	for q: float in [-3.4, 0.0, 3.4]: _kleur(Vector3(5.2 - absf(q) * 0.3, 0.1, q), Vector3(1.6, 0.6, 0.6), STIPPEL, "band")
	for kant: float in [-1.0, 1.0]: _staf(Vector3(3.6, 1.5, kant * 0.5), Vector3(3.2, 3.9, kant * 3.0), 0.9, 1.4, GEEL, "punt%d" % kant)
	_bol(Vector3(4.0, 1.4, 0), Vector3(1.4, 1.3, 1.4), GEEL_D, "knoop")
	_T = t
	_wijs("neus", Vector3(9.8, 3.0, 0))
	_wijs("bek", Vector3(9.6, 0.5, 0))
	_wijs("oog_ver", Vector3(5.8, 5.4, -3.6))
	_wijs("oog", Vector3(5.8, 5.4, 3.6))
	_wijs("blos", Vector3(5.6, 1.6, 5.4))
	_wijs("blos_ver", Vector3(5.6, 1.6, -5.4))

# ------------------------------------------------------------------------------ wat ze vastheeft

func _vast(t: Transform3D, arm: Variant) -> void:
	_T = t
	var hand := func(i: int) -> Vector3: return (ARM[arm if arm is String else arm[i]][1] as Vector3) * Vector3(1, 1, 1 if i == 0 else -1)
	if heel(): return
	var wat: String = s["vast"]
	match wat:
		"doeken":
			_doek(hand.call(0), "doek")
			_doek(hand.call(1), "doek2")
		"doek": _doek(hand.call(0), "doek")
		"veegt":
			_doek(hand.call(0), "doek")
			_doekje(hand.call(1) + Vector3(1.6, 0, -0.6), "doek2")
		"ijs": _bakje(hand.call(1) + Vector3(1.8, 1.0, -0.6), 0.62, 1)
		"ijs2": _bakje(hand.call(1) + Vector3(1.8, 0.4, 0.4), 0.7, 1)
		"bakje": _bakje(hand.call(0) + Vector3(2.0, 1.6, -0.8), 1.0, 0)
		"ijs1": _bakje(hand.call(0) + Vector3(2.0, 1.6, -0.8), 1.0, 1)
		"schep", "schep_vol":
			var h: Vector3 = hand.call(1)
			_staf(h + Vector3(0.6, -0.4, 0.4), h + Vector3(1.4, 2.6, -2.2) if wat == "schep_vol" else h + Vector3(1.2, -2.4, -2.4), 0.8, 0.8, STAAL, "schep")
			_bol(h + (Vector3(1.6, 3.6, -3.2) if wat == "schep_vol" else Vector3(1.4, -3.4, -3.4)), Vector3(2.2, 1.8, 2.2), STAAL, "schep", 0.5)
			if wat == "schep_vol": _bol(h + Vector3(1.8, 4.8, -3.3), Vector3.ONE * 2.2, BOL, "bol")
		"kan", "kan_uit": _kan(hand.call(0), wat == "kan_uit")

## Een doek onder haar poot, op het blad.
func _doek(h: Vector3, g: String) -> void:
	_bol(h + Vector3(1.0, -1.7, 0), Vector3(3.4, 0.8, 3.7), DOEK, g)
	for q: Vector3 in [Vector3(4.0, -1.9, 2.4), Vector3(4.2, -1.9, -2.0), Vector3(-0.4, -1.9, 3.8), Vector3(-0.4, -1.9, -3.8)]: _bol(h + q, Vector3(1.4, 0.6, 1.4), DOEK, g, 1.6)
	for i in [-1, 1]: _kleur(h + Vector3(1.0, -1.6, i * 2.2), Vector3(9, 3, 0.45), DOEK_S, g)

## En een die ze ergens tegenaan houdt.
func _doekje(h: Vector3, g: String) -> void:
	_bol(h + Vector3(0.2, -1.4, 0), Vector3(1.2, 3.6, 3.0), DOEK, g)
	for i in [-1, 1]: _kleur(h + Vector3(0.2, -1.4, i * 1.6), Vector3(3, 9, 0.45), DOEK_S, g)

func _bakje(m: Vector3, maat: float, bollen: int) -> void:
	_bus(m, 1.8 * maat, 2.2 * maat, 3.6 * maat, BAKJE, "bakje", 0.4)
	if bollen > 0: _bol(m + Vector3(0, 2.9, 0) * maat, Vector3.ONE * 3.0 * maat, BOL, "bol")
	else: _kleur(m + Vector3(0, 1.9, 0), Vector3(2.9, 0.7, 2.9), (BAKJE as Color).darkened(0.25), "bakje")

func _kan(h: Vector3, uit: bool) -> void:
	var was := _T
	_T = was * Transform3D(Basis(Vector3.RIGHT, -1.0 if uit else -0.35), h + Vector3(2.0, 0.6, -2.6))
	_bus(Vector3(0, 0, 0), 2.8, 2.8, 2.3, KAN, "kan", 0.7)
	_kleur(Vector3(0, 0.2, 0), Vector3(9, 0.6, 9), STIPPEL, "kan")
	_staf(Vector3(0, 1.8, -2.0), Vector3(0, 2.8, -3.6), 0.9, 0.7, KAN, "kan", 0.8)
	_T = was
	if uit: _staf(h + Vector3(2.0, -0.4, -7.0), h + Vector3(2.0, -10.0, -7.6), 0.7, 0.6, Color("#BFE6F2"), "straal")

# ------------------------------------------------------------------------------ achter het blad

func _kijk(zicht: int) -> Dictionary:
	var z := super(zicht)
	if heel(): return z
	var delen: Array = []
	for v: Dictionary in _vorm: if not v["g"] in delen: delen.append(v["g"])
	for y in range(maxi(0, -int(z["y0"])), z["h"]):
		for x: int in z["b"]:
			var j: int = y * z["b"] + x
			if z["gr"][j] >= 0 and not delen[z["gr"][j]] in OP_HET_BLAD: z["gr"][j] = -1; z["t"][j] = -999.0
	return z

# Wat onder y 0 komt tekent dier_rond.gd niet: haar poten rusten er precies op.

# ------------------------------------------------------------------------------ ogen, neus en mond, in pixels

const OGEN := {
	0: ["..rrr..", ".rXXXr.", "rXXooXr", "rXXooXr", "rXXXXXr", "rXoXXXr", ".rXXXr.", "..rrr.."],
	-1: [".......", "..rrr..", ".rrrrr.", "rXXXXXr", "rXXooXr", "rXXXXXr", ".rXXXr.", "..rrr.."],
	1: [".......", "..ccc..", ".cc.cc.", "cc...cc", "c.....c", ".......", ".......", "......."],
	2: [".......", ".rrr...", "rrrrrr.", "rXXXrrr", "rXXooXr", "rXXXXXr", ".rXXXr.", "..rrr.."],
	3: [".......", ".......", ".......", "c.....c", "cc...cc", ".ccccc.", ".......", "......."],
	4: ["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", "XwwwwwX", ".XwwwX.", "..XXX.."],
}
const MOND_RIJ := {
	0: ["l....l", ".llll."], 1: ["m.....m", "mmmmmmm", ".mTTTm.", "..mmm.."], 2: [".lll.", "l...l"],
	3: [".mmmmm.", ".mMMMm.", ".mTTTm.", "..mmm.."], 4: [".mm.", "mMMm", "mMMm", ".mm."],
}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"r": Color("#C9BAB8"), "c": C["l"], "X": Color("#2F2327"), "o": Color.WHITE, "w": Color.WHITE, "N": Color("#4A3B3F"), "n": Color("#8C7B7F"), "l": Color("#7C5E60"), "m": Color("#7C5E60"), "M": MOND, "T": TONG, "p": Color("#F0B4B4")}
	for naam: String in ["oog_ver", "oog"]:
		var rijen: Array = OGEN[int(s["oog"])]
		if int(s["oog"]) == 2 and naam == "oog_ver": rijen = rijen.map(func(r: String) -> String: return r.reverse())
		_rij(img, z, naam, rijen, K, o, spiegel)
		if s["oog"] in [0, -1]:                                                              # twee wimpers aan de buitenkant
			var buiten := 1 if naam == "oog_ver" else -1
			var bw: Array = ["c..", ".c.", "..."] if buiten < 0 else ["..c", ".c.", "..."]
			_erop(img, z, naam, bw, K, o, spiegel, Vector2i(buiten * 4, -3 if s["oog"] == 0 else -1))
	if s["oog"] != 4: for naam: String in ["blos", "blos_ver"]: _erop(img, z, naam, [".pp.", "pppp"], K, o, spiegel)
	_rij(img, z, "bek", MOND_RIJ[int(s["mond"])], K, o, spiegel, Vector2i(0, 1 if s["mond"] in [1, 3] else 0))
	_rij(img, z, "neus", [".NnN.", "NnNNN", "NNNNN", ".NNN."], K, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	_bouw(naam)
	var uit := {}
	for k: String in ["bek", "poot"]:
		var q := _naar(_punt[k], 0)
		uit[k] = [[roundi(q.x), roundi(q.y)], [roundi(q.x), roundi(q.y)], [-roundi(q.x), roundi(q.y)], [-roundi(q.x), roundi(q.y)]]
	return uit
