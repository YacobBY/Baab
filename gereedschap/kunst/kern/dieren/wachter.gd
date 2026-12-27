# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## De wachter van de lamp (verhaal 7), een hij: de oude schildpad die het kind al zeven verhalen in de toren ziet duiken en zwaaien, nu helemaal, en van dichtbij. Hetzelfde groen, hetzelfde bolle bruine schild
## met grote ronde platen, dezelfde witte wenkbrauwen, plooien en vlekjes als achter zijn raam (plekken/dak/torenraam4.gd). Hij staat op zijn achterpoten, krom van het jarenlang trappen lopen. Zijn bril staat op zijn kop.
##   poot              op een tree gezeten, met een voorpoot in de lucht: zo tref je hem aan;  zit  dezelfde plek, poot neer
##   tree (A en B)     een achterpoot op de volgende tree, en dan heel lang niets
##   krabt (A en B)    "er kriebelt iets": zijn bril schuift
##   schuift           hij zet zijn bril recht (met `wachter@bril`)
##   geeft             een leeg bordje in zijn poot, naar jou toe: het midden staat bij `anker` als `bord`
##   krijt (A en B)    hij schrijft op de muur;  olie (A en B)  hij giet olie uit zijn kannetje;  strijkt (A en B)  een lucifer, en een vlammetje;  draait (A en B)  aan het wiel van de lamp
##   verlegen          zijn kop half in zijn schild;  snoept (A en B)  een snoepje in allebei zijn wangen;  trots
##   glim              een lichtje springt over zijn bril: doe("glim", 300)
## Praten kan in elke houding die een `_praatA` heeft. Zittend zoekt dier.doe("wuif") vanzelf zitwuifA.
## Wat een houding anders maakt staat in DOE. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet).
const Zet := preload("res://kern/dieren/_zet.gd")

const GROEN := Color("#A9D17E")
const GROEN_D := Color("#6FA06A")
const BUIK := Color("#E4E9B4")
const SCHILD := Color("#A9774F")
const PLAAT := Color("#D8A874")
const PLAAT_L := Color("#EDC592")
const RAND := Color("#E2B988")
const NAGEL := Color("#FFFDF2")
const WIT := Color("#FFFDF6")
const BRIL := Color("#C99A3C")
const GLAS := Color("#CDEAF2")
const HOUT := [Color("#D9A468"), Color("#A9744C"), Color("#F3DDB2")]
const KOPER := [Color("#E0975A"), Color("#B96A3E"), Color("#F9CB98")]

func _init() -> void: groot = 1.0

## kop: waar zijn kop is vanaf zijn schouder [vooruit, omhoog, opzij]; hel: hoe krom hij staat; arm: ver en dichtbij, elk [elleboog, hand] vanaf zijn schouder; voet: ver en dichtbij.
const STIL := {"kop": [6.0, 11.4, 0.0], "knik": 0.04, "draai": 0.10, "scheef": 0.0, "hel": 0.16, "zak": 0.0, "soort": "op",
	"ver": [[1.6, -3.6, -2.6], [4.2, -6.6, -1.6]], "dicht": [[1.6, -3.8, 2.8], [4.4, -7.0, 1.8]], "voetv": [1.0, 0.0], "voetd": [1.0, 0.0], "in": 0.0}
const DOE := {
	"kijk": {"draai": 0.52, "scheef": 0.12, "kop": [5.6, 11.6, 0.8]},
	"praatA": {"kop": [6.2, 11.8, 0.0], "dicht": [[3.0, -3.0, 3.6], [6.8, -2.0, 4.2]]}, "praatB": {"dicht": [[2.6, -3.4, 3.4], [6.2, -3.6, 3.8]]},
	"blijA": {"scheef": 0.09, "kop": [5.8, 12.0, 0.3], "ver": [[3.0, -3.0, -2.6], [5.8, -1.8, 0.4]], "dicht": [[3.0, -3.2, 2.8], [6.0, -2.2, 0.8]]}, "blijB": {"scheef": -0.07, "kop": [5.8, 12.4, -0.3], "ver": [[3.0, -3.0, -2.6], [5.8, -2.4, 0.4]], "dicht": [[3.0, -3.2, 2.8], [6.0, -2.8, 0.8]]},
	"sip": {"kop": [7.4, 6.6, 0.0], "knik": 0.30, "hel": 0.26, "ver": [[1.0, -4.2, -2.4], [2.0, -8.2, -2.2]], "dicht": [[1.0, -4.4, 2.4], [2.0, -8.6, 2.2]]},
	"schrikA": {"kop": [3.4, 6.4, 0.0], "hel": 0.02, "in": 1.0, "ver": [[2.0, 1.0, -4.4], [3.6, 5.0, -6.4]], "dicht": [[2.0, 1.0, 4.4], [3.6, 5.0, 6.4]]}, "schrikB": {"kop": [3.8, 7.4, 0.0], "hel": 0.06, "in": 0.7, "ver": [[2.4, -0.6, -4.2], [4.6, 2.8, -5.0]], "dicht": [[2.4, -0.6, 4.2], [4.6, 2.8, 5.0]]},
	"juichA": {"kop": [4.8, 12.4, 0.0], "hel": 0.0, "knik": -0.10, "ver": [[1.4, 2.4, -4.8], [2.0, 9.2, -6.4]], "dicht": [[1.4, 2.4, 4.8], [2.0, 9.2, 6.4]]}, "juichB": {"kop": [5.0, 11.8, 0.0], "hel": 0.06, "ver": [[2.0, 1.4, -5.0], [3.6, 7.0, -7.6]], "dicht": [[2.0, 1.4, 5.0], [3.6, 7.0, 7.6]]},
	"wijs": {"ver": [[4.4, -1.0, -4.0], [10.0, 0.6, -6.0]], "draai": 0.0},
	"wuifA": {"ver": [[3.0, 1.0, -5.2], [4.0, 9.0, -6.6]], "scheef": 0.05}, "wuifB": {"ver": [[3.0, 1.0, -5.4], [5.0, 7.6, -10.2]], "scheef": -0.03},
	"loopA": {"voetv": [4.0, 0.9], "voetd": [-2.0, 0.0], "ver": [[0.6, -3.8, -2.6], [1.0, -7.4, -2.4]], "dicht": [[2.6, -3.8, 2.8], [6.0, -6.4, 2.4]], "kop": [6.8, 10.8, 0.0]}, "loopM": {"voetv": [1.4, 1.6], "voetd": [0.8, 0.0], "kop": [6.0, 11.6, 0.0]}, "loopB": {"voetv": [-2.0, 0.0], "voetd": [4.0, 0.9], "ver": [[2.6, -3.8, -2.6], [6.0, -6.4, -2.0]], "dicht": [[0.6, -3.8, 2.8], [1.0, -7.4, 2.6]], "kop": [6.8, 10.8, 0.0]},
	"hap1": {"ver": [[3.6, -2.6, -2.4], [8.2, 2.0, 0.0]], "dicht": [[3.6, -2.8, 2.6], [8.4, 1.6, 1.2]]}, "hap2": {"ver": [[3.6, -2.0, -2.4], [8.8, 5.2, 0.0]], "dicht": [[3.6, -2.2, 2.6], [9.0, 4.8, 1.2]], "knik": -0.06},
	"slaaptA": {"soort": "zit", "kop": [5.6, 5.4, 0.0], "knik": 0.42, "hel": 0.24}, "slaaptB": {"soort": "zit", "kop": [5.6, 6.0, 0.0], "knik": 0.38, "hel": 0.22},
	"zit": {"soort": "zit", "hel": 0.06},
	"poot": {"soort": "zit", "hel": 0.06, "ver": [[4.0, 0.6, -3.8], [8.4, 5.8, -4.8]]},
	"treeA": {"voetv": [5.0, 5.4], "ver": [[3.0, -3.0, -2.8], [6.4, -4.2, -2.6]], "hel": 0.26, "kop": [6.8, 10.6, 0.0]}, "treeB": {"voetv": [5.0, 5.4], "ver": [[3.0, -2.8, -2.8], [6.4, -3.8, -2.6]], "hel": 0.24, "kop": [6.4, 11.2, 0.0], "zak": -0.4},
	"krabtA": {"ver": [[3.6, 2.0, -5.2], [6.4, 13.4, -4.2]], "scheef": -0.10, "knik": 0.10, "schuif": 0.9}, "krabtB": {"ver": [[3.6, 2.0, -5.4], [5.0, 14.2, -4.6]], "scheef": -0.14, "knik": 0.10, "schuif": -0.7},
	"schuift": {"dicht": [[4.4, 0.6, 5.0], [9.4, 10.2, 4.6]], "scheef": 0.04, "draai": 0.24},
	"geeft": {"ver": [[4.0, -2.6, -2.8], [9.0, -1.6, -1.6]], "dicht": [[4.0, -2.8, 3.0], [9.0, -2.0, 2.4]], "heeft": "bord", "draai": 0.24},
	"krijtA": {"ver": [[4.2, 1.0, -4.0], [9.2, 7.4, -4.4]], "heeft": "krijt", "draai": 0.0}, "krijtB": {"ver": [[4.2, 0.0, -4.0], [10.0, 3.6, -5.2]], "heeft": "krijt", "draai": 0.0},
	"olieA": {"ver": [[4.0, -1.0, -3.6], [9.2, 2.0, -3.6]], "heeft": "kan", "kantel": 0.0, "draai": 0.0}, "olieB": {"ver": [[4.0, -0.4, -3.6], [9.2, 3.4, -3.6]], "heeft": "kan", "kantel": 0.62, "draai": 0.0, "knik": 0.14},
	"strijktA": {"ver": [[3.8, -2.0, -2.6], [7.6, -0.8, -0.6]], "dicht": [[3.8, -2.4, 2.8], [7.6, -2.2, 1.6]], "heeft": "lucifer", "knik": 0.14}, "strijktB": {"ver": [[4.0, 0.0, -4.2], [8.8, 4.0, -5.0]], "dicht": [[3.0, -3.0, 2.8], [6.2, -4.4, 2.0]], "heeft": "vlam"},
	"draaitA": {"ver": [[4.4, 0.0, -3.6], [9.4, 4.6, -3.0]], "dicht": [[4.0, -2.6, 3.6], [9.2, -2.6, 3.0]], "hel": 0.20}, "draaitB": {"ver": [[4.4, -1.4, -3.6], [9.8, 0.2, -3.0]], "dicht": [[4.0, -3.6, 3.6], [7.4, -6.4, 3.0]], "hel": 0.30, "kop": [6.8, 10.2, 0.0]},
	"verlegen": {"kop": [3.6, 6.2, 0.0], "in": 1.0, "knik": 0.16, "ver": [[2.6, -3.0, -2.4], [5.4, -3.4, 0.6]], "dicht": [[2.6, -3.2, 2.6], [5.6, -4.0, 0.6]]},
	"snoeptA": {"scheef": 0.05, "bol": 1.0}, "snoeptB": {"scheef": -0.04, "bol": 1.35, "kop": [6.0, 11.0, 0.0]},
	"trots": {"hel": -0.04, "kop": [4.6, 13.0, 0.0], "knik": -0.10, "ver": [[1.8, -3.0, -3.8], [3.8, -3.2, -1.4]], "dicht": [[1.8, -3.2, 3.8], [4.0, -3.6, 1.4]]},
}
## Hierin kan hij ook praten: dan krijgt de stand een open mond en een kleine knik.
const PRAAT := ["poot", "zit", "geeft", "verlegen", "trots", "krabt", "schuift"]
const ZIT := ["knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wuifA", "wuifB", "wijs", "schrikA", "schrikB", "hapA", "hapB"]

func gegevens() -> Dictionary:
	var e := {"poot": {}, "treeA": {}, "treeB": {"oog": 3}, "krabtA": {"oog": 3}, "krabtB": {"oog": 1}, "schuift": {}, "geeft": {"mond": 1}, "krijtA": {}, "krijtB": {"oog": -1}, "olieA": {}, "olieB": {"oog": -1}, "strijktA": {"oog": -1}, "strijktB": {"mond": 1},
		"draaitA": {}, "draaitB": {"oog": 3}, "verlegen": {"oog": -1}, "verlegen_knipper": {"oog": 3}, "snoeptA": {"oog": 1}, "snoeptB": {"oog": 1}, "trots": {"oog": 1, "mond": 1}, "glim": {"glim": 1}, "poot_knipper": {"oog": 3}, "zit": {}}
	for h: String in PRAAT:
		e[h + "_praatA"] = {"mond": 3}
		e[h + "_praatB"] = {}
	for h: String in ZIT:
		var d: String = {"hapA": "hap1", "hapB": "hap2"}.get(h, h)
		var q := Gasten.pose_van(d)
		e["zit" + h + ("A" if h in ["knipper", "kijk", "wijs"] else "")] = {"mond": q["mond"], "oog": q["oog"]}
	return {"kleuren": {"b": GROEN, "d": GROEN_D, "e": RAND, "l": BUIK}, "loop": [0.6, 0.30, 0.5], "staat": "twee", "huid": GROEN, "plek": "kade", "eigen": e,
		"ook": {"tree": "treeA", "krabt": "krabtA", "krijt": "krijtA", "olie": "olieA", "strijkt": "strijktA", "draait": "draaitA", "snoept": "snoeptA", "zit_knipper": "zitknipperA", "zitkijkB": "zit", "zitknipperB": "zit", "zitwijsB": "zit"}}

func houding(naam: String) -> Dictionary: return super(naam).merged({"naam": naam}, true)

static func stand(naam: String) -> Dictionary:
	var s := STIL.duplicate(true)
	if DOE.has(naam): return s.merged(DOE[naam], true)
	if naam.ends_with("knipper") and naam != "zitknipperA": return stand(naam.trim_suffix("_knipper")) if naam.contains("_") else s
	if naam.contains("_praat"):
		var a := naam.ends_with("A")
		var kort := naam.get_slice("_praat", 0)
		var q := stand(kort if DOE.has(kort) else kort + "A")
		q["kop"] = [q["kop"][0] + (0.2 if a else 0.0), q["kop"][1] + (0.5 if a else 0.0), q["kop"][2]]
		return q
	if naam.begins_with("zit"):
		var d := naam.trim_prefix("zit")
		d = {"hapA": "hap1", "hapB": "hap2", "knipperA": "", "kijkA": "kijk", "wijsA": "wijs"}.get(d, d)
		return s.merged(DOE.get(d, {}), true).merged(DOE["zit"], true)
	return s

var s := {}

func _bril_op_neus() -> bool: return false
var stuk := {}                    ## wat een ander (baba@wachter) nog aan zijn stand verandert
func _stand_van(naam: String) -> Dictionary: return stand(naam).merged(stuk, true)

func model() -> void:
	s = _stand_van(str(p["naam"]))
	var zit: bool = s["soort"] == "zit"
	var heup := Vector3(-1.0, (4.6 if zit else 8.2) - float(s["zak"]), 0)
	var lijf := _stelsel(heup, float(s["hel"]))
	_romp(lijf)
	for kant: float in [-1.0, 1.0]: _been(lijf, kant, zit)
	var schouder: Vector3 = lijf * Vector3(1.6, 9.4, 0)
	var kop: Vector3 = schouder + Vector3(s["kop"][0], s["kop"][1], s["kop"][2])
	_hals(schouder, kop)
	for kant: float in [-1.0, 1.0]: _arm(schouder, kant, s["dicht"] if kant > 0.0 else s["ver"])
	_kop(_stelsel(kop, s["knik"], s["draai"], s["scheef"]))
	_T = lijf
	_wijs("rug", Vector3(-6.0, 8.0, 0))
	_T = Transform3D.IDENTITY
	if s.has("heeft"): _heeft(schouder)
	else: _wijs("bord", schouder + Vector3(9, -2, 0))
	Zet.om(self, Transform3D(Basis(Vector3.UP, -0.34), Vector3.ZERO))      # een beetje naar je toe: dan zie je zijn buik en zijn schild

# ------------------------------------------------------------------------------ schild en lijf

const PLATEN := [[0.0, 0.0], [1.02, 0.52], [1.02, 1.57], [1.02, 2.62], [1.02, 3.67], [1.02, 4.71], [1.02, 5.76]]      ## een in het midden, zes eromheen: [hoe ver van het midden, welke kant]

## Zijn schild staat op zijn rug: een halve bol naar achteren, met een lichte rand en grote ronde platen.
func _romp(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.6, 4.4, 0), Vector3(4.6, 6.6, 5.4), C["b"], "lijf")
	_bol(Vector3(1.7, 4.2, 0), Vector3(4.4, 6.0, 4.6), C["l"], "buik")
	for i in 3: _kleur(Vector3(5.0, 1.6 + i * 2.5, 0), Vector3(3.0, 0.34, 5.0), Color("#BFC98E"), "buik")
	var m := Vector3(-3.4, 5.2, 0)
	_bol(m, Vector3(6.6, 8.6, 7.9), SCHILD, "schild")
	for i in 22:
		var a := TAU * i / 22.0
		var b := TAU * (i + 1) / 22.0
		_staf(Vector3(m.x + 1.6, m.y + sin(a) * 8.4, cos(a) * 7.7), Vector3(m.x + 1.6, m.y + sin(b) * 8.4, cos(b) * 7.7), 1.15, 1.15, RAND if i % 4 else Color("#CC9E6E"), "rand", 0.3)
	for q: Array in PLATEN:
		var n := Vector3(-cos(q[0]), sin(q[0]) * sin(q[1]), sin(q[0]) * cos(q[1]))
		var w := m + Vector3(n.x * 6.4, n.y * 8.3, n.z * 7.6)
		var langs := n.cross(Vector3(0.1, 1, 0.2)).normalized()
		_blad(w, langs, n.cross(langs), Vector3(3.5, 3.5, 1.0), PLAAT, "plaat", 0.0)
		_kleur(w + n * 0.4 + Vector3(0.2, 0.7, 0.3), Vector3(1.9, 1.7, 1.9), PLAAT_L, "plaat")
	_staf(Vector3(-5.6, -2.6, 0), Vector3(-9.4, -4.0, 0.6), 1.3, 0.4, C["b"], "staart", 0.0)

func _been(t: Transform3D, kant: float, zit: bool) -> void:
	var g := "been%d" % kant
	_T = Transform3D.IDENTITY
	var heup: Vector3 = t * Vector3(0.8, -0.4, kant * 3.0)
	if zit:                                                    # benen naar voren: je ziet zijn zolen
		var voet := Vector3(8.0, 1.6, kant * 4.2)
		_staf(heup, voet, 2.7, 2.2, C["b"], g)
		_bol(voet + Vector3(0.9, 0.6, 0), Vector3(1.6, 2.6, 2.3), C["l"], g, 0.5)
		for i in 3: _bol(voet + Vector3(1.4, 2.9, (i - 1) * 1.4), Vector3.ONE * 0.66, NAGEL, "nagel" + g)
		return
	var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
	var voet := Vector3(q[0], q[1], kant * 3.4)
	_staf(heup, voet + Vector3(-0.2, 2.0, 0), 2.9, 2.3, C["b"], g)
	_bol(voet + Vector3(0.7, 1.3, 0), Vector3(3.0, 1.5, 2.4), C["b"], g, 0.6)
	for i in 3: _bol(voet + Vector3(3.2 - absf(i - 1) * 0.5, 0.9, (i - 1) * 1.4), Vector3.ONE * 0.70, NAGEL, "nagel" + g)

func _hand(schouder: Vector3, kant: float) -> Vector3:
	var a: Array = s["dicht"] if kant > 0.0 else s["ver"]
	return schouder + Vector3(a[1][0], a[1][1], a[1][2] + kant * 3.6)

func _arm(schouder: Vector3, kant: float, a: Array) -> void:
	_T = Transform3D.IDENTITY
	var g := "arm%d" % kant
	var van := schouder + Vector3(0.4, -1.4, kant * 3.8)
	var elle := schouder + Vector3(a[0][0], a[0][1], a[0][2] + kant * 2.4)
	var hand := _hand(schouder, kant)
	_staf(van, elle, 2.0, 1.75, C["b"], g)
	_staf(elle, hand, 1.75, 1.55, C["b"], g, 0.6)
	_bol(hand, Vector3(2.0, 1.9, 2.0), C["b"], g, 0.5)
	var r := (hand - elle).normalized()
	var d := r.cross(Vector3(0.6, 0.2, 0.7)).normalized()
	for i in 3: _bol(hand + r * 1.9 + d * (i - 1) * 1.45, Vector3.ONE * 0.72, NAGEL, "nagel" + g)

# ------------------------------------------------------------------------------ hals en kop

func _hals(a: Vector3, b: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var van := a + Vector3(0.4, -0.6, 0)
	var v1 := van + Vector3(5.0, 1.4, 0)
	var v2 := b + Vector3(-1.6, -5.4, 0)
	var was := van
	for i in 9:
		var t := (i + 1) / 9.0
		var nu := van.bezier_interpolate(v1, v2, b + Vector3(-0.8, -1.4, 0), t)
		_staf(was, nu, lerpf(3.3, 2.5, t - 0.11), lerpf(3.3, 2.5, t), C["b"], "hals", 0.8)
		if i > 0 and i < 8 and i % 2 == 1:                       # een plooi
			var r := (nu - was).normalized()
			_vlek.append([Transform3D(_vlak(r, Vector3(0, 0, 1)), nu).affine_inverse(), Vector3(0.36, 5, 5), C["d"], "hals"])
		was = nu

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.2, 1.0, 0), Vector3(4.7, 4.3, 4.6), C["b"], "kop")
	_bol(Vector3(2.9, -0.7, 0), Vector3(3.6, 2.7, 3.5), C["b"], "kop", 1.6)
	var bol: float = s.get("bol", 0.0)
	for kant: float in [-1.0, 1.0]: _bol(Vector3(2.0, -1.4, kant * 2.9), Vector3(2.2, 1.9, 1.7) * (1.0 + bol * 0.36), C["b"], "kop", 1.0)
	_bol(Vector3(3.4, -2.2, 0), Vector3(3.0, 1.5, 2.8), C["l"], "kop", 0.9)
	for q: Array in [[-1.2, 5.0, 1.2], [0.8, 5.2, -0.6], [-1.8, 4.4, -2.0], [-3.4, 3.2, 1.6]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(0.9, 1.4, 0.9), C["d"], "kop")      # vlekjes op zijn kruin
	_wijs("oog_ver", Vector3(4.0, 1.5, -2.7))
	_wijs("oog", Vector3(3.3, 1.5, 3.3))
	_wijs("bek", Vector3(6.2, -1.8, 0))
	_wijs("gat", Vector3(6.4, 0.2, 0.2))
	_wijs("mond", Vector3(6.0, -1.8, 0.9))
	_wijs("wang", Vector3(3.2, -0.7, 4.2))
	for kant: float in [-1.0, 1.0]:                             # grote witte wenkbrauwen
		var hoog: float = 0.8 if int(p["oog"]) == 4 else 0.3 if int(p["mond"]) == 3 else 0.0
		_staf(Vector3(3.7, 4.7 + hoog, kant * 1.7), Vector3(2.3, 3.5 + hoog * 0.4, kant * 4.5), 0.85, 0.62, WIT, "brauw%d" % kant)
	_bril(t)

## Zijn bril: twee ronde glazen met een brugje en pootjes. Boven op zijn kop, of op zijn neus.
func _bril(t: Transform3D) -> void:
	var neus := _bril_op_neus()
	var schuif: float = s.get("schuif", 0.0)
	_T = t * (_stelsel(Vector3(5.0, 1.4, 0), 0.0) if neus else _stelsel(Vector3(0.6, 6.3, 0), -0.72, 0.0, schuif * 0.22))
	if neus:
		_wijs("glas_ver", Vector3(0, 0, -2.5))
		_wijs("glas", Vector3(-0.8, 0, 3.1))
	for kant: float in [-1.0, 1.0]:
		if neus: continue                                         # op zijn neus zijn het pixels: anders zie je zijn ogen niet
		var m := Vector3(0.0, 0.4, kant * 2.35)
		_blad(m, Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(1.9, 1.9, 0.4), GLAS, "glas%d" % kant)
		for i in 12:
			var a := TAU * i / 12.0
			var b := TAU * (i + 1) / 12.0
			_staf(m + Vector3(0, sin(a) * 2.1, cos(a) * 2.1), m + Vector3(0, sin(b) * 2.1, cos(b) * 2.1), 0.40, 0.40, BRIL, "bril")
		_staf(m + Vector3(0, 0, kant * 2.1), Vector3(-4.0, -1.6, kant * 4.2), 0.36, 0.34, BRIL, "bril")
	if not neus: _wijs("glans", Vector3(0.6, 1.0, 1.8))

# ------------------------------------------------------------------------------ wat hij vasthoudt

func _heeft(schouder: Vector3) -> void:
	var h := _hand(schouder, -1.0)
	var h2 := _hand(schouder, 1.0)
	_wijs("bord", h)
	match str(s["heeft"]):
		"bord":
			var m := (h + h2) * 0.5 + Vector3(1.8, 1.6, 0)
			_T = Transform3D(Basis(Vector3.UP, PI / 4.0 + 0.34) * Basis(Vector3.RIGHT, -0.45), m)
			_doos(Vector3.ZERO, Vector3(6.4, 4.4, 0.7), HOUT[1], "lijst", 0.6)
			_doos(Vector3(0, 0, 0.5), Vector3(5.4, 3.4, 0.6), HOUT[2], "bord", 0.4)
			_wijs("bord", Vector3(0, 0, 1.0))
		"krijt": _staf(h + Vector3(0.8, 0.8, 0), h + Vector3(3.2, 2.0, -0.4), 0.7, 0.6, WIT, "krijt")
		"lucifer", "vlam":
			var vlam: bool = s["heeft"] == "vlam"
			if not vlam: _doos(h2 + Vector3(1.0, 1.8, 0), Vector3(2.2, 1.4, 1.6), Color("#5A89C4"), "doos", 0.4)
			else: _doos(h2 + Vector3(1.0, 1.6, 0), Vector3(2.2, 1.4, 1.6), Color("#5A89C4"), "doos", 0.4)
			var e := h + (Vector3(1.4, 4.2, 0) if vlam else Vector3(1.0, 1.6, 2.0))
			_staf(h, e, 0.55, 0.5, HOUT[2], "hout")
			_wijs("vlam", e + Vector3(0, 1.8, 0))
		"kan":
			_T = Transform3D(Basis(Vector3.BACK, -float(s["kantel"])), h + Vector3(1.6, -0.6, 0))
			_bus(Vector3(0.4, -1.4, 0), 2.6, 3.4, 2.2, KOPER[0], "kan", 0.7)
			_bol(Vector3(0.4, 1.6, 0), Vector3(1.4, 1.0, 1.4), KOPER[1], "kan", 0.3)
			_staf(Vector3(3.0, -2.2, 0), Vector3(8.4, 2.4, 0), 0.9, 0.55, KOPER[0], "tuit")
			_kleur(Vector3(2.0, -1.0, 1.6), Vector3(1.2, 2.0, 1.4), KOPER[2], "kan")
			for i in 5:
				var a := PI * i / 5.0
				var b := PI * (i + 1) / 5.0
				_staf(Vector3(0.4 - cos(a) * 2.6, 1.0 + sin(a) * 3.2, 0), Vector3(0.4 - cos(b) * 2.6, 1.0 + sin(b) * 3.2, 0), 0.55, 0.55, KOPER[1], "oor")
			_wijs("tuit", Vector3(8.8, 2.6, 0))
	_T = Transform3D.IDENTITY

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	var extra: Array = {"geeft": ["bord"], "geeft_praatA": ["bord"], "geeft_praatB": ["bord"], "olieB": ["tuit"], "strijktB": ["vlam"]}.get(naam, [])
	for n: String in extra:
		uit[n] = []
		for rot in 4:
			var q := _naar(_punt[n], 1 if rot in [1, 2] else 0)
			uit[n].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	return uit

# ------------------------------------------------------------------------------ in pixels

const K := {"X": Color("#33284A"), "o": Color.WHITE, "w": Color("#FFFDF2"), "g": Color("#5E8F5C"), "n": Color("#4D7161"), "e": Color("#3A5A4A"), "m": Color("#7A3547"), "t": Color("#EE93A0"), "r": Color("#EDB49A"), "b": BRIL, "B": Color("#9C7024"), "l": Color("#E6F6FA"), "V": Color("#FFF6C8"), "v": Color("#FFC24E"), "O": Color("#F28A3C")}
const OOG_BRIL := {0: [[".XX.", "XXoX", "XXXX", ".XX."], [".XX", "XoX", "XXX", ".XX"]], -1: [["....", "XXXX", "XoXX", ".XX."], ["...", "XXX", "oXX", ".XX"]], 4: [["XX.", "XoX", "XXX"], ["XX", "oX", "XX"]]}
const OOG_ := {
	0: [[".wXX.", "wXXoX", "wXXXX", "wXXXX", ".wXX."], [".XX.", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [["....", "gggg", "XXXX", "XoXX", ".XX."], ["...", "ggg", "XXX", "oXX", ".XX"]],
	3: [["....", "....", "X..X", "XXXX", "...."], ["...", "...", "X.X", "XXX", "..."]],
	1: [["....", ".XX.", "X..X", "....", "...."], ["...", ".XX", "X.X", "...", "..."]],
	4: [[".www.", "wwXww", "wXXXw", "wwXww", ".www."], [".ww.", "wXXw", "wXXw", "wwww", ".ww."]],
	2: [["....", "gggg", "XoXX", ".XX.", "...."], ["...", "ggg", "XoX", ".XX", "..."]],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var ogen: Array = OOG_.get(int(p["oog"]), OOG_[0])
	_erop(img, z, "wang", [".rr.", "rrrr"], K, o, spiegel, Vector2i(0, 1))
	if _bril_op_neus():
		var dicht := int(p["oog"]) in [1, 3]
		var kl := K if not dicht else K.merged({"l": Color("#C6DDB4")}, true)
		_erop(img, z, "oog_ver", [".BBBBB.", "BlllllB", "BlllllB", "BlllllB", "BlllllB", "BlllllB", ".BBBBB."], kl, o, spiegel, Vector2i(1, 0), true)
		_erop(img, z, "oog", ["..BBBBB..", ".BlllllB.", "BlllllllB", "BlllllllB", "BlllllllB", ".BlllllB.", "..BBBBB.."], kl, o, spiegel, Vector2i.ZERO, true)
		if not dicht: ogen = OOG_BRIL.get(int(p["oog"]), OOG_BRIL[0])
	_erop(img, z, "oog", ogen[0], K, o, spiegel)
	_erop(img, z, "oog_ver", ogen[1], K, o, spiegel)
	_erop(img, z, "gat", ["n.n"], K, o, spiegel)
	var mo := int(p["mond"])
	if int(p["oog"]) == 4: _erop(img, z, "mond", [".mm.", "mmmm", ".mm."], K, o, spiegel)
	elif mo == 3: _erop(img, z, "mond", ["n....n", ".mmmm.", ".mttm.", "..mm.."], K, o, spiegel, Vector2i(0, 1))
	elif mo == 1: _erop(img, z, "mond", ["n....n", ".mmmm.", "..tt.."], K, o, spiegel)
	elif mo == 2: _erop(img, z, "mond", [".nnn.", "n...n"], K, o, spiegel)
	else: _erop(img, z, "mond", ["e.....e", ".eeeee."], K, o, spiegel)
	if p.get("glim", 0) and _punt.has("glans"): _erop(img, z, "glans", ["...o...", "...o...", "..ooo..", "ooooooo", "..ooo..", "...o...", "...o..."], K, o, spiegel, Vector2i.ZERO, true)
	if s.get("heeft", "") == "vlam": _erop(img, z, "vlam", ["..O..", "..O..", ".OvO.", ".vVv.", ".vVv.", "..v.."], K, o, spiegel, Vector2i(0, -1), true)
