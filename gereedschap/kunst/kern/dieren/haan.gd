# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## De haan: de omroeper van de markt. Trots, luid en precies: borst vooruit, een gouden kraag van veren, een hoge kam, en een staart in de kleuren van alle zonneschermen van de markt.
## Leesspel heeft geen haan: hij is helemaal van hier. Hij staat rechtop op twee dunne poten, en zijn vleugels zijn zijn armen.
##   open (A en B)     hij staat met zijn snavel wijd open; zo staat hij al drie dagen
##   kraai (A, M, B)   doe("kraai", 1500): een diepe teug, omhoog, en dan alles eruit;  kraait (A en B) zolang de stem duurt
##   bord              hij wijst naar het bord onder zijn poten, en kijkt er zelf niet naar;  borst (A en B) zijn borst vooruit, ogen dicht: hij wacht op jou
##   snavel            hij wijst met zijn snavel, op de wijzer
##   slaapt            op een poot, met zijn kop onder zijn vleugel
##   vlieg (A en B)    dier.vlieg_weg(naar, s): in een sprong uit beeld
## Alles wat een houding anders maakt staat in DOE. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.
## Losse platen (op de wijzer, en alleen zijn kop om de deur) maakt onderdelen/figuren3haan.gd; `koers` draait daarvoor het hele dier.
const Zet := preload("res://kern/dieren/_zet.gd")

const INKT := Color("#4F3D37")
const KEEL := Color("#7A3340")
const TONG_ := Color("#EE93A0")
const BLOS := Color("#F0A07C")
## De veren van zijn staart, van de buitenkant naar het midden: de kleuren van de zonneschermen.
const STAART := [Color("#E8644F"), Color("#4FB09A"), Color("#F2BE4E"), Color("#7A5AA6"), Color("#4C86C8")]

func _init() -> void:
	groot = 0.92

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#3C93A4"), "d": Color("#2C6A88"), "e": Color("#F29A38"), "l": Color("#FFF0CC"), "g": Color("#F8CB66"), "o": Color("#E88F45"), "k": Color("#E2504C")},
		"loop": [0.9, 0.36, 1.2],
		"staat": "twee",
		"huid": Color("#F8CB66"),
		"plek": "kade",
		"eigen": {
			"openA": {"oor": "perk"}, "openB": {"oor": "perk"},
			"kraaiA": {"oog": 3}, "kraaiM": {"oog": 3}, "kraaiB": {"oog": 1}, "kraaitA": {"oog": 1}, "kraaitB": {"oog": 1},
			"bord": {}, "bord_praatA": {}, "bord_praatB": {}, "wijs_praatA": {}, "wijs_praatB": {}, "borstA": {"oog": 3}, "borstB": {"oog": 3}, "snavel": {}, "kwispelA": {}, "kwispelB": {},
			"vliegA": {}, "vliegB": {},
		},
		"los": {                                                                              # voor onderdelen/figuren5.gd
			"wijzer": {}, "wijzer_praat": {}, "wijzer_duizelig": {"oog": 5}, "wijst": {}, "wijst_moe": {"oog": 2}, "wijst_moe_praatA": {"oog": 2}, "wijst_moe_praatB": {"oog": 3}, "wijst_knipper": {"oog": 3}, "wijst_praatA": {}, "wijst_praatB": {}, "wijst_slaapA": {"oog": 3}, "wijst_slaapB": {"oog": 3},
			"deur": {}, "deur_knipper": {"oog": 3}, "deur_praatA": {}, "deur_praatB": {}, "deur_schrik": {"oog": 4},
		},
	}

func houding(naam: String) -> Dictionary: return super(naam).merged({"naam": naam}, true)

# ------------------------------------------------------------------------------ houdingen

## op: van de vloer; laag: het lijf zakt; helt: voorover; rol: opzij; bol: zijn borst; kop: [vooruit, omhoog]; knik (voorover), draai (naar de kijker) en scheef van de kop; bek: hoe ver zijn snavel open is; lang: hoe lang hij is;
## dicht en ver: [] = vleugel dicht, anders waar hij heen wijst [vooruit, omhoog, opzij]; til: een dichte vleugel iets los van het lijf; voetd en voetv: [vooruit, omhoog, tenen omhoog];
## staart: [omhoog, opzij, hoe wijd]; kam: 1 rechtop, 0 slap.
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "bol": 0.0, "kop": [0.0, 0.0], "knik": -0.06, "draai": 0.50, "scheef": 0.0, "bek": 0.0, "lang": 1.0, "dicht": [], "ver": [], "til": 0.0,
	"voetd": [0.0, 0.0, 0.0], "voetv": [0.0, 0.0, 0.0], "staart": [0.0, 0.0, 1.0], "kam": 1.0, "stand": "op"}
const HOOG := [-0.35, 1.0, 0.75]
const WIJD := [-0.15, 0.30, 1.0]
const DOE := {
	"kijk": {"kop": [-0.4, 1.0], "draai": 0.80, "scheef": -0.20},
	"kwispelA": {"staart": [0.10, -0.40, 1.1], "rol": 0.03},
	"kwispelB": {"staart": [0.10, 0.40, 1.1], "rol": -0.03},
	"openA": {"bol": 0.5, "kop": [0.2, 0.8], "knik": -0.18, "bek": 3.9},
	"openB": {"bol": 0.9, "kop": [0.2, 1.1], "knik": -0.20, "bek": 3.9, "til": 0.4},
	"kraaiA": {"bol": 1.6, "laag": 0.8, "helt": -0.10, "kop": [-1.6, -0.6], "knik": 0.24, "til": 0.9, "staart": [-0.12, 0.0, 0.9]},
	"kraaiM": {"bol": 1.2, "kop": [0.0, 1.4], "knik": -0.20, "bek": 1.4, "til": 1.0},
	"kraaiB": {"bol": 0.8, "op": 0.5, "kop": [1.6, 4.4], "knik": -0.80, "draai": -0.46, "bek": 4.2, "lang": 1.25, "dicht": [-0.80, -0.10, 0.9], "ver": [-0.80, -0.10, 0.9], "staart": [0.16, 0.0, 1.25]},
	"kraaitA": {"als": "kraaiB"},
	"kraaitB": {"als": "kraaiB", "kop": [1.7, 3.8], "knik": -0.70, "draai": -0.46, "bek": 3.5, "lang": 1.25, "dicht": [-0.80, -0.24, 0.9], "ver": [-0.80, -0.24, 0.9], "staart": [0.12, 0.0, 1.15]},
	"bord": {"bol": 0.5, "kop": [0.0, 0.6], "knik": -0.10, "ver": [0.45, -1.0, 0.80]},
	"bord_praatA": {"als": "bord", "bek": 3.0, "kop": [0.2, 1.0], "knik": -0.16},
	"bord_praatB": {"als": "bord", "bek": 1.0},
	"wijs_praatA": {"als": "wijs", "bek": 3.0, "kop": [0.2, 1.0], "knik": -0.14},
	"wijs_praatB": {"als": "wijs", "bek": 1.0},
	"borstA": {"bol": 2.0, "helt": -0.12, "kop": [-0.8, 1.2], "knik": -0.16, "til": 0.6, "staart": [0.12, 0.0, 1.2]},
	"borstB": {"bol": 2.5, "helt": -0.13, "kop": [-0.8, 1.6], "knik": -0.18, "til": 0.8, "staart": [0.14, 0.0, 1.25]},
	"snavel": {"helt": 0.12, "kop": [4.0, -2.6], "knik": -0.02, "draai": 0.10, "staart": [0.10, 0.0, 1.0]},
	"praatA": {"bol": 0.6, "kop": [0.4, 0.9], "knik": -0.14, "bek": 3.0, "roept": true},
	"praatB": {"bol": 0.3, "kop": [0.2, 0.1], "knik": -0.02, "bek": 1.0, "roept": true},
	"wijs": {"helt": 0.04, "kop": [0.0, 0.6], "ver": [1.0, 0.34, 0.55]},
	"wuifA": {"ver": [0.10, 1.0, 0.85], "rol": 0.04, "scheef": 0.06},
	"wuifB": {"ver": [0.55, 0.75, 0.95], "rol": 0.02},
	"blijA": {"dicht": [-0.35, -0.10, 1.0], "ver": [0.10, 0.10, 1.0], "bek": 0.9, "staart": [0.10, -0.2, 1.15], "scheef": 0.08},
	"blijB": {"op": 1.2, "dicht": [-0.35, 0.30, 1.0], "ver": [0.10, 0.55, 1.0], "bek": 0.9, "staart": [0.14, 0.2, 1.2], "scheef": -0.08, "kop": [0.0, 0.8]},
	"juichA": {"op": 4.0, "dicht": HOOG, "ver": [0.15, 1.0, 0.85], "bek": 2.6, "kop": [0.2, 1.4], "knik": -0.30, "voetd": [-0.6, 0.0, -0.5], "voetv": [0.8, 0.4, -0.5], "staart": [0.10, 0.0, 1.3]},
	"juichB": {"dicht": WIJD, "ver": [0.05, 0.50, 1.0], "bek": 1.4, "knik": -0.14, "kop": [0.0, 0.6], "staart": [0.10, 0.0, 1.2]},
	"schrikA": {"op": 3.2, "helt": -0.16, "kop": [-1.8, 2.4], "dicht": [-0.45, 0.85, 0.8], "ver": [0.20, 0.75, 1.0], "bek": 2.2, "draai": 0.58, "voetd": [1.6, 0.0, 0.5], "voetv": [0.4, 0.8, 0.5], "staart": [0.34, 0.0, 1.5], "kam": 1.35},
	"schrikB": {"helt": -0.12, "kop": [-1.8, 1.6], "dicht": [-0.45, 0.10, 1.0], "ver": [0.20, 0.18, 1.0], "bek": 1.4, "draai": 0.58, "staart": [0.28, 0.0, 1.4], "kam": 1.3, "voetd": [0.6, 0.0, 0.0]},
	"sip": {"laag": 0.6, "helt": 0.10, "kop": [1.8, -2.4], "knik": 0.36, "staart": [-0.95, 0.0, 0.7], "kam": 0.35, "til": -0.2},
	"zit": {"stand": "zit", "kop": [-0.2, 0.0]},
	"hap1": {"helt": 0.40, "kop": [3.8, -6.4], "knik": 0.44, "staart": [0.20, 0.0, 1.0]},
	"hap2": {"helt": 0.62, "kop": [5.6, -12.6], "knik": 0.80, "staart": [0.24, 0.0, 1.0]},
	"loopA": {"rol": 0.07, "kop": [1.4, -0.2], "voetv": [3.2, 0.9, 0.35], "voetd": [-1.8, 0.0, -0.15], "staart": [0.04, -0.15, 1.0]},
	"loopM": {"op": 0.5, "kop": [-0.4, 0.5], "voetd": [0.8, 1.6, -0.3]},
	"loopB": {"rol": -0.07, "kop": [1.4, -0.2], "voetd": [3.2, 0.9, 0.35], "voetv": [-1.8, 0.0, -0.15], "staart": [0.04, 0.15, 1.0]},
	"slaaptA": {"slaapt": true, "oogdicht": true, "bol": 0.6, "laag": 0.3, "voetv": [0.4, 4.2, -0.7], "staart": [-0.34, 0.0, 0.75], "rol": -0.05},
	"slaaptB": {"slaapt": true, "bol": 1.3, "laag": 0.0, "voetv": [0.4, 4.4, -0.7], "staart": [-0.30, 0.0, 0.78], "rol": -0.05},
	# op de wijzer: zijn poten dicht bij elkaar, en zijn kop recht vooruit
	"wijzer": {"smal": true, "draai": 0.0},
	"wijzer_praat": {"smal": true, "draai": 0.0, "bek": 2.8, "bol": 0.5, "kop": [0.2, 0.8], "knik": -0.14},
	"wijzer_duizelig": {"smal": true, "draai": 0.0, "bek": 1.8, "kop": [0.0, 0.2], "knik": -0.08, "scheef": 0.16, "kam": 0.85, "rol": 0.04},
	"wijst": {"smal": true, "helt": 0.14, "kop": [3.6, -1.6], "knik": 0.0, "draai": 0.0, "staart": [0.06, 0.0, 1.0]},
	"wijst_knipper": {"als": "wijst"},
	"wijst_praatA": {"als": "wijst", "bek": 3.0, "kop": [3.8, -1.2], "knik": -0.10},
	"wijst_praatB": {"als": "wijst", "bek": 1.0},
	"wijst_moe": {"als": "wijst", "helt": 0.18, "kop": [3.0, -3.4], "knik": 0.22, "kam": 0.8},
	"wijst_moe_praatA": {"als": "wijst", "helt": 0.18, "kop": [3.0, -3.2], "knik": 0.18, "kam": 0.8, "bek": 1.8},
	"wijst_moe_praatB": {"als": "wijst", "helt": 0.19, "kop": [3.0, -3.8], "knik": 0.28, "kam": 0.75, "bek": 0.8},
	"wijst_slaapA": {"als": "slaaptA", "smal": true}, "wijst_slaapB": {"als": "slaaptB", "smal": true},
	# alleen zijn kop om de deur: hij leunt ver naar voren
	"deur": {"helt": 0.50, "kop": [8.6, -1.0], "knik": -0.10, "draai": 0.50, "scheef": 0.0},
	"deur_knipper": {"als": "deur"},
	"deur_praatA": {"als": "deur", "bek": 3.0, "kop": [8.8, -0.4], "knik": -0.18},
	"deur_praatB": {"als": "deur", "bek": 1.0},
	"deur_schrik": {"als": "deur", "bek": 2.0, "kop": [7.4, 1.2], "kam": 1.3},
	"vliegA": {"op": 5.0, "helt": 0.30, "kop": [2.4, 0.8], "knik": -0.20, "dicht": [-0.45, 0.90, 0.95], "ver": [0.10, 0.90, 1.0], "weg": true, "staart": [-0.60, 0.0, 0.9]},
	"vliegB": {"op": 7.0, "helt": 0.30, "kop": [2.4, 0.8], "knik": -0.20, "dicht": [-0.25, -0.45, 1.0], "ver": [0.10, -0.40, 1.0], "weg": true, "staart": [-0.60, 0.0, 0.9]},
}

static func stand(naam: String) -> Dictionary:
	var s: Dictionary = DOE.get(naam, {})
	if s.has("als"): return STIL.merged(DOE[s["als"]], true).merged(s, true)
	return STIL.merged(s, true)

var s := {}                        ## de stand, zie DOE
var koers := 0.0                   ## het hele dier gedraaid, in radialen (voor op de wijzer); 0 = zoals elk dier
var zijde := 1.0                   ## welke kant van hem je dan ziet: 1 of -1. Daarheen draait hij zijn kop, en daar slaapt hij onder zijn vleugel

func model() -> void:
	s = stand(str(p["naam"]))
	s["draai"] *= zijde
	var zit: bool = s["stand"] == "zit"
	var op: float = s["op"]
	var lijf := _stelsel(Vector3(-0.6, (6.6 if zit else 12.0 - s["laag"]) + op, 0), s["helt"] - 0.20, 0.0, s["rol"])
	_staart(lijf)
	_poten(lijf, zit)
	_romp(lijf)
	var kop: Vector3 = lijf * Vector3(3.0, 9.8, 0) + Vector3(s["kop"][0], s["kop"][1], 0)
	if s.has("slaapt"): _kop_weg(lijf)
	else:
		_kraag(lijf, kop)
		_kop(_stelsel(kop, s["knik"], s["draai"], s["scheef"]))
	for kant: float in [-1.0, 1.0]:
		var w: Array = s["dicht"] if kant > 0.0 else s["ver"]
		if s.has("roept") and kant < 0.0: _vleugel_bij_bek(lijf, kant)
		elif s.has("slaapt") and kant == zijde: _vleugel_over_kop(lijf, kant)
		elif w.is_empty(): _vleugel_dicht(lijf, kant)
		else: _vleugel_open(lijf, kant, Vector3(w[0], w[1], w[2] * kant))
	_T = lijf
	_wijs("rug", Vector3(-3.0, 6.0, 0))
	if zijde < 0.0:                                                                           # het oog aan jouw kant is het grote
		for q: Array in [["oog", "oog_ver"], ["blos", "blos_ver"]]:
			var a: Vector3 = _punt[q[0]]
			_punt[q[0]] = _punt[q[1]]
			_punt[q[1]] = a
	if koers != 0.0: Zet.om(self, Transform3D(Basis(Vector3.UP, koers), Vector3.ZERO))

# ------------------------------------------------------------------------------ lijf en poten

func _romp(t: Transform3D) -> void:
	_T = t
	var b: float = s["bol"]
	_bol(Vector3(-0.8, -0.2, 0), Vector3(6.0, 5.4 + b * 0.3, 5.4 + b * 0.4), C["b"], "lijf")
	_bol(Vector3(2.8, 1.6, 0), Vector3(4.8 + b * 0.5, 5.2 + b * 0.4, 5.0 + b * 0.4), C["b"], "lijf", 3.0)
	_bol(Vector3(-5.2, 2.8, 0), Vector3(3.2, 3.0, 3.1), C["d"], "lijf", 3.0)
	_wijs("speld", Vector3(7.7 + b * 0.5, 0.6, 0.6))

func _poten(t: Transform3D, zit: bool) -> void:
	for kant: float in [-1.0, 1.0]:
		var g := "poot%d" % kant
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var m := Vector3(0.8 + q[0], 0.6 + q[1] + s["op"] * 0.75, kant * 2.5)
		if s.has("weg"): m = t * Vector3(-5.0, -7.0, kant * 2.0)                          # in de lucht hangen ze achter hem aan
		if zit: m = Vector3(4.6, 0.6, kant * 2.4)
		if s.has("smal"): m.z = kant * 1.2
		_T = t
		_bol(Vector3(-0.4, -4.4, kant * 2.5), Vector3(2.5, 2.9, 2.2), C["d"], "lijf", 1.6)
		_T = Transform3D.IDENTITY
		if not zit: _staf(t * Vector3(-0.6, -6.4, kant * 2.5), m, 0.72, 0.62, C["e"], g)
		_T = _stelsel(m, -q[2] + (0.9 if s.has("weg") else 0.0), -0.12 * kant)
		for i in [-1, 0, 1]: _staf(Vector3(0.0, 0.05, i * 0.4), Vector3(3.3 - absf(i) * 0.6, -0.1, i * 1.9), 0.68, 0.50, C["e"], g, 0.3)
		_staf(Vector3(0.0, 0.05, 0), Vector3(-1.8, -0.1, 0), 0.62, 0.48, C["e"], g, 0.3)

# ------------------------------------------------------------------------------ de staart

## Lange veren die omhoog gaan, en dan in een boog naar achteren en omlaag vallen. De bovenste is de langste; elke veer heeft een eigen kleur, en een eigen krul.
const VEREN := [                    ## [kleur, opzij (-1 ver .. 1 dichtbij), hoog, ver naar achteren, hoe diep de punt hangt]
	[4, -0.55, 0.74, 0.78, 0.30], [1, -0.85, 0.90, 0.92, 0.10], [3, -0.10, 1.08, 1.04, 0.42], [2, 0.42, 0.98, 1.00, 0.16], [0, 0.95, 0.84, 0.90, -0.08], [1, 0.72, 0.62, 0.74, -0.20], [4, -0.30, 0.52, 0.66, -0.10]]

func _staart(t: Transform3D) -> void:
	_T = Transform3D.IDENTITY
	var draai := Basis(Vector3.BACK, -float(s["staart"][0]))
	var zij: float = s["staart"][1]
	var wijd: float = s["staart"][2]
	var voet := t * Vector3(-6.4, 3.8, 0)
	for i in VEREN.size():
		var q: Array = VEREN[i]
		var opzij: float = q[1] * 5.4 * wijd + zij * 7.0
		var v0 := voet + Vector3(0, 0, q[1] * 1.5)
		var v1 := voet + draai * Vector3(-0.6, 8.6 * q[2], opzij * 0.30)
		var v2 := voet + draai * Vector3(-7.4 * q[3], 14.6 * q[2], opzij * 0.85)
		var v3 := voet + draai * Vector3(-10.2 * q[3], 12.0 * q[4] + 1.6, opzij * 1.20)
		var was := v0
		for k in 7:
			var nu := v0.bezier_interpolate(v1, v2, v3, (k + 1) / 7.0)
			_staf(was, nu, DIK[k], DIK[k + 1], STAART[q[0]], "staart%d" % i, 0.4)
			was = nu
	_ruim.assign([Vector3(-20, 30, -8), Vector3(-20, 30, 8)])

const DIK := [0.9, 1.15, 1.45, 1.65, 1.75, 1.65, 1.30, 0.55]

# ------------------------------------------------------------------------------ kraag en kop

## De gouden kraag: zijn hals, en een krans van spitse veren die over zijn borst en zijn rug vallen, met oranje punten.
func _kraag(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var schouder := t * Vector3(1.6, 5.4, 0)
	var top := kop + Vector3(-0.6, 0.2, 0)
	var as_ := (top - schouder).normalized()
	_staf(schouder, top, 4.7, 3.7, C["g"], "kraag", 1.0)
	var voor := (Vector3(1, 0, 0) - as_ * as_.x).normalized()
	for rij in 2:
		var n := 10
		for i in n:
			var h := TAU * (i + rij * 0.5) / n
			var uit := voor * cos(h) + Vector3(0, 0, 1) * sin(h)
			var m := schouder.lerp(top, 0.04 + rij * 0.36) + uit * (4.4 - rij * 0.6)
			var w := (-as_ + uit * (0.50 - rij * 0.14) * (1.0 - 0.9 * maxf(uit.y, 0.0))).normalized()        # steekt hij zijn hals vooruit, dan liggen de bovenste plat
			_blad(m + w * 1.0, w, as_.cross(uit), Vector3(2.9, 1.65, 0.9), C["g"], "kraag", 0.5)
			if rij == 0: _kleur(m + w * 3.4, Vector3(1.7, 1.7, 1.7), C["o"], "kraag")

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.0, 3.2, 0), Vector3(4.9, 4.8, 4.9), C["g"], "kop")
	_bol(Vector3(0.9, 1.8, 0), Vector3(4.4, 3.5, 4.6), C["g"], "kop", 1.5)
	_kam(t)
	# de snavel: kort, stevig en een beetje krom. Hoe verder open, hoe groter: van ver moet je zien dat hij roept
	var open_: float = maxf(s["bek"], {1: 0.9, 3: 2.4}.get(int(p["mond"]), 0.0))
	var lang: float = (1.0 + open_ * 0.07) * float(s["lang"])
	var onder: Color = (C["e"] as Color).darkened(0.16)
	_T = t * _stelsel(Vector3(3.9, 2.4 + open_ * 0.14, 0), 0.02 - open_ * 0.12)
	_staf(Vector3(-0.4, 0.2, 0), Vector3(3.3 * lang, -0.6, 0), 2.1, 0.75, C["e"], "snavel", 0.4)
	_bol(Vector3(0.2, 0.6, 0), Vector3(2.1, 1.8, 2.1), C["e"], "snavel", 0.6)
	_wijs("gaatjes", Vector3(1.9, 1.4, 0))
	_wijs("bek", Vector3(2.8, -1.2, 0))
	_T = t * _stelsel(Vector3(3.5, 1.0 - open_ * 0.30, 0), 0.06 + open_ * 0.20)
	_staf(Vector3(-0.2, -0.1, 0), Vector3(2.7 * lang, -0.3, 0), 1.6, 0.70, onder, "onder", 0.4)
	_T = t
	if open_ > 0.5:
		_bol(Vector3(4.1, 1.7 - open_ * 0.10, 0), Vector3(1.6 + open_ * 0.15, 0.5 + open_ * 0.50, 1.95), KEEL, "keel")
		if open_ > 1.6: _bol(Vector3(5.0 + open_ * 0.15, 1.2 - open_ * 0.36, 0), Vector3(1.7, 0.60, 1.15), TONG_, "tong")
	# de lellen: twee rode druppels onder zijn snavel, voor zijn kraag langs. Ze hangen altijd recht naar beneden
	var neer := t.basis.inverse() * Vector3(0, -1, 0)
	for kant: float in [-1.0, 1.0]:
		var van_ := Vector3(4.0 + open_ * 0.12, -0.2 - open_ * 0.42, kant * 1.25)
		_staf(van_, van_ + neer * 2.9 + Vector3(0, 0, kant * 0.15), 0.95, 1.40, C["k"], "lel", 0.4)
	_wijs("kop", Vector3(0, 3.2, 0))
	_wijs("oog_ver", Vector3(3.7, 4.3, -2.6))
	_wijs("oog", Vector3(3.1, 4.3, 3.3))
	_wijs("blos", Vector3(3.0, 1.5, 4.2))
	_wijs("blos_ver", Vector3(3.4, 1.5, -3.8))

## Zijn kam: vier punten van voor naar achter, de hoogste in het midden. Hij staat een beetje van je weg gedraaid: zo zie je ook van voren alle punten. Is hij sip, dan hangt hij om.
func _kam(t: Transform3D) -> void:
	var k: float = s["kam"]
	_T = t * _stelsel(Vector3(-0.1, 7.2, 0), 0.0, -float(s["draai"]) - 0.10, 0.0 if k > 0.6 else 0.9)
	_staf(Vector3(3.2, -0.2, 0), Vector3(-3.6, -0.5, 0), 1.15, 1.25, C["k"], "kam", 0.6)
	for i in 4:
		var x: float = [3.2, 1.2, -1.1, -3.4][i]
		var h: float = [2.3, 3.7, 3.9, 2.6][i] * k
		_staf(Vector3(x, 0.0, 0), Vector3(x + [0.8, 0.3, -0.6, -1.8][i], h, 0), 1.20, 0.80, C["k"], "kam", 0.35)

## Slapen: zijn kop ligt opzij, met zijn snavel onder zijn vleugel. Je ziet zijn kam nog, en twee ogen die dicht zijn.
func _kop_weg(t: Transform3D) -> void:
	_kraag(t, t * Vector3(2.6, 7.6, 0.6 * zijde))
	_kop(t * _stelsel(Vector3(4.0, 4.6, 1.6 * zijde), 0.30, 0.62 * zijde, 0.10 * zijde))

# ------------------------------------------------------------------------------ vleugels

## Dicht langs het lijf: een ronde schouder, en daaronder twee rijen slagpennen.
func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	var g := "vleugel%d" % kant
	var til: float = s["til"]
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * til * 0.30), Vector3(1.4, 2.0, kant * (4.9 + til * 0.5)))
	_blad(Vector3(-5.6, -2.8, 0.0), Vector3(-1, -0.42, -kant * 0.10), Vector3(0, 1, 0), Vector3(4.4, 1.5, 0.8), STAART[0], g + "c")
	_blad(Vector3(-5.4, -1.0, kant * 0.2), Vector3(-1, -0.38, -kant * 0.10), Vector3(0, 1, 0), Vector3(4.6, 1.6, 0.9), STAART[3], g + "b")
	_blad(Vector3(-2.6, -0.4, kant * 0.5), Vector3(-1, -0.34, 0), Vector3(0, 1, kant * 0.12), Vector3(5.0, 3.5, 1.6), C["d"], g)
	for q: Array in [[-0.6, 1.2], [-1.6, -1.0], [-3.6, 0.6], [-4.6, -1.8]]: _kleur(Vector3(q[0], q[1], kant * 1.9), Vector3(1.0, 0.55, 1.4), C["b"], g, Vector3(0, 0, 0.33))      # een paar lichte veertjes

## Open: de arm langs `w`, en vijf slagpennen in een waaier aan het eind.
func _vleugel_open(t: Transform3D, kant: float, w: Vector3) -> void:
	var g := "vleugel%d" % kant
	_T = t
	w = w.normalized()
	var naar := Vector3(-1.0, -0.35 if w.y > 0.7 else 0.10, 0.0)                               # de kant waar de veren heen hangen
	if w.x > 0.6 or w.y < -0.3: naar = Vector3(-0.5, -1, 0)
	naar = (naar - w * naar.dot(w)).normalized()
	var m := Vector3(1.6, 3.4, kant * 4.6)
	for i in [4, 3, 2, 1, 0]:
		var h: float = [0.0, 0.34, 0.70, 1.06, 1.42][i]
		var v := w * cos(h) + naar * sin(h)
		var l: float = [3.9, 4.1, 4.0, 3.7, 3.3][i]
		_blad(m + w * (7.4 - i * 1.2) + v * l * 0.8, v, naar * cos(h) - w * sin(h), Vector3(l, 1.45, 0.8), STAART[[0, 3, 0, 3, 0][i]], g + "v%d" % i, 0.3)
	_blad(m + w * 4.2 + naar * 0.8, w, naar, Vector3(5.6, 3.0, 1.4), C["d"], g)

## Zo roept hij altijd: een vleugel als een hand naast zijn snavel.
func _vleugel_bij_bek(t: Transform3D, kant: float) -> void:
	_vleugel_open(t, kant, Vector3(0.80, 0.86, 0.10 * kant))

## Slapen: de vleugel die je ziet ligt als een deken over zijn snavel.
func _vleugel_over_kop(t: Transform3D, kant: float) -> void:
	_vleugel_open(t, kant, Vector3(0.86, -0.05, 0.42 * kant))

# ------------------------------------------------------------------------------ ogen en snavel, in pixels

const OOG := {                               ## [dichtbij, ver]
	0: [["bbbbb", "XXXoX", "XXXoX", "XXXXX", ".XXX."], ["bbbb", "XXoX", "XXoX", "XXXX", ".XX."]],
	-1: [["hhhhh", ".XXX.", "XXXoX", "XXXXX", ".XXX."], ["hhhh", ".XX.", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "X..X", "X..X", "...."]],
	2: [["ddddd", "ddddd", "XXXoX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	5: [[".XXXX..", "XwwwwX.", "XwXXwX.", "XwXwwX.", "XwXXXX.", "Xwwwww.", ".XXXXX."], [".XXXX.", "XwwwwX", "XwXXwX", "XwXwwX", "XwXXXX", "Xwwwww", ".XXXXX"]],      # duizelig
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}

## Als _erop, maar het plaatje zelf spiegelt niet mee: de glans blijft rechtsboven.
func _zet(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var huid: Color = C["g"]
	var kl := {"X": INKT, "o": Color.WHITE, "w": Color.WHITE, "h": huid, "d": huid.darkened(0.16), "r": BLOS, "n": (C["e"] as Color).darkened(0.40), "b": huid.darkened(0.30)}
	if oog != 4:
		_erop(img, z, "blos", [".rr.", "rrrr", ".rr."], kl, o, spiegel)
		_erop(img, z, "blos_ver", ["rr", "rr"], kl, o, spiegel)
	for q: Array in [["oog_ver", 1], ["oog", 0]]:                                           # een oog aan de achterkant van zijn kop zie je niet
		if (_punt[q[0]] - _punt["kop"] as Vector3).normalized().dot(Vector3.ONE.normalized()) > 0.20: _zet(img, z, q[0], OOG[oog][q[1]], kl, o, spiegel)
	_erop(img, z, "gaatjes", ["n"], kl, o, spiegel)
	kl.merge({"g": Color("#F6C445"), "G": Color("#FFF0B4"), "q": Color("#B9762E"), "R": C["k"], "Q": (C["k"] as Color).darkened(0.25)})
	_zet(img, z, "speld", ["RR.QQ", "RRQQQ", ".gGg.", "ggGgg", "ggggq", ".gqq."], kl, o, spiegel)
