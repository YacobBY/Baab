# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## Qamar, de ooievaar (verhaal 6), een zij: lang, wit en een beetje waardig. Een blauwe reissjaal om haar hals, zwarte slagpennen, een lange rode snavel, en aan een van haar rode poten een kaartje.
## Ze is helemaal van hier. Van opzij, met haar kop in haar nek, is ze de letter Qaaf: dat is ooievaar@lus.gd. In haar nest: ooievaar@nest.gd.
##   klepper (A en B)   klep-klep: haar kop helemaal achterover, en haar snavel open en dicht
##   kriebel (A en B)   q! q!: haar kop schiet naar voren, met haar ogen dicht
##   honing · slik (A en B)   haar snavel diep in de honingpot (de pot zit in het plaatje); en dan gaat er een bobbel door haar hals
##   een_poot           zo staat ze op een paal; ze praat en klappert zo ook. Dan zonder kaartje: dat hangt op de steiger aan een lang touwtje naast de paal, en tekent de plek
##   zit                op de rand van de boot; ze praat, klappert en gooit zo ook
##   veegt (A en B)     met haar vleugel over een bord, een sjaal van wolk
##   gooit (A en B)     ze gooit iets weg (het touw; dat tekent de plek);  kaartje  ze steekt haar poot uit met het kaartje eraan (`anker` "kaart"), en kijkt zelf niet
##   durft_niet         een vleugel voor haar ogen
##   schudt (A en B)    ze schudt de regen uit haar veren
##   vliegt (A en B)    haar vleugels wijd, haar hals recht vooruit en haar poten erachteraan (dier.vlieg_weg kent het ook als vlieg);  landt  vlak boven de grond, haar poten vooruit
## Alles wat een houding anders maakt staat in DOE. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is anderhalve kunstpixel.
const Zet := preload("res://kern/dieren/_zet.gd")

const INKT := Color("#4F3D37")
const ZWART := Color("#4A4658")
const ZWART_L := Color("#6A6680")
const ROOD := Color("#E8604A")
const ROOD_D := Color("#C24A40")
const SJAAL := Color("#4C86C8")
const SJAAL_D := Color("#36659F")
const KEEL := Color("#8C3A44")
const BLOS := Color("#F6B8A8")
const KAART := Color("#FFF3C8")
const KAART_D := Color("#C99A5B")
const POT := Color("#D98F5A")
const POT_D := Color("#B06B40")
const HONING := Color("#F6BE45")
const DRUPPEL := Color("#A4DAE8")

func _init() -> void:
	groot = 0.96

func gegevens() -> Dictionary:
	var eigen := {"kriebelA": {"oog": 3}, "kriebelB": {"oog": 4}, "honing": {"oog": 3}, "slikA": {"oog": 3}, "slikB": {"oog": 3}, "klepperA": {"oog": 1}, "klepperB": {"oog": 1}, "durft_niet": {"oog": 3}, "schudtA": {"oog": 1}, "schudtB": {"oog": 1},
		"een_poot_knipper": {"oog": 3}, "zit_knipper": {"oog": 3}, "kaartje_knipper": {"oog": 3}, "landt": {"oog": 0}}
	for h: String in ["een_poot", "een_poot_praatA", "een_poot_praatB", "een_poot_klepperA", "een_poot_klepperB", "veegtA", "veegtB", "gooitA", "gooitB", "kaartje", "kaartje_praatA", "kaartje_praatB", "wijs_praatA", "wijs_praatB",
		"zit_praatA", "zit_praatB", "zit_klepperA", "zit_klepperB", "zit_gooitA", "zit_gooitB", "vliegtA", "vliegtB"]: eigen[h] = eigen.get(h, {})
	return {
		"kleuren": {"b": Color("#FAF7F1"), "d": Color("#DDD8DA"), "e": ROOD, "l": Color("#FFFDF8")},
		"loop": [1.0, 0.40, 1.0], "staat": "twee", "huid": Color("#FAF7F1"), "plek": "kade", "eigen": eigen,
		"ook": {"vliegA": "vliegtA", "vliegB": "vliegtB", "kwispelA": "schudtA", "kwispelB": "schudtB", "klepper": "klepperA", "kriebel": "kriebelA", "zitpraatA": "zit_praatA", "zitpraatB": "zit_praatB", "zitklepperA": "zit_klepperA", "zitklepperB": "zit_klepperB", "zitknipperA": "zit_knipper"},
	}

func houding(naam: String) -> Dictionary: return super(naam).merged({"naam": naam}, true)

# ------------------------------------------------------------------------------ houdingen

## laag: het lijf zakt; op: van de vloer; helt: voorover; kop: waar haar kop is vanaf haar schouder [vooruit, omhoog, opzij]; bocht: hoe diep de S in haar hals is; knik (+ = snavel omlaag), draai en scheef van de kop;
## bek: hoe ver haar snavel open is; dicht en ver: [] = vleugel dicht, anders waar hij heen wijst [vooruit, omhoog, opzij]; voetd en voetv: [vooruit, omhoog]; bobbel: 0..1 waar er iets door haar hals gaat.
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "kop": [3.4, 14.6, 0.0], "bocht": 1.0, "knik": 0.10, "draai": 0.16, "scheef": 0.0, "bek": 0.0, "dicht": [], "ver": [], "voetd": [0.0, 0.0], "voetv": [0.0, 0.0], "stand": "op", "bobbel": -1.0, "til": 0.0}
const DOE := {
	"kijk": {"kop": [2.6, 15.2, 0.8], "draai": 0.62, "scheef": -0.14, "knik": 0.02},
	"praatA": {"bek": 1.9, "kop": [3.6, 15.0, 0.0], "knik": -0.06},
	"praatB": {"bek": 0.7, "kop": [3.4, 14.5, 0.0], "knik": 0.08},
	"wijs": {"ver": [1.0, 0.25, 0.7], "kop": [2.8, 15.0, 0.0], "draai": 0.30},
	"wijs_praatA": {"als": "wijs", "bek": 1.9, "knik": -0.04}, "wijs_praatB": {"als": "wijs", "bek": 0.7},
	"wuifA": {"ver": [0.10, 1.0, 0.85], "scheef": 0.06}, "wuifB": {"ver": [0.45, 0.65, 0.95], "scheef": -0.04},
	"blijA": {"kop": [2.8, 15.4, 0.0], "bek": 0.8, "knik": -0.14, "til": 0.8, "scheef": 0.10}, "blijB": {"kop": [3.2, 16.0, 0.0], "bek": 0.8, "knik": -0.18, "til": 1.4, "scheef": -0.08, "op": 0.8},
	"juichA": {"op": 3.0, "kop": [2.4, 14.4, 0.0], "bek": 1.8, "knik": -0.5, "dicht": [-0.25, 1.0, 0.9], "ver": [0.10, 1.0, 0.9], "voetd": [-0.6, 0.0], "voetv": [0.8, 0.4]}, "juichB": {"kop": [2.8, 13.4, 0.0], "bek": 0.8, "knik": -0.2, "dicht": [-0.2, 0.35, 1.0], "ver": [0.10, 0.45, 1.0]},
	"schrikA": {"op": 2.0, "helt": -0.14, "kop": [0.6, 15.0, 0.0], "bocht": 0.2, "knik": -0.04, "bek": 1.4, "dicht": [-0.4, 0.7, 0.9], "ver": [0.1, 0.7, 1.0], "voetd": [1.4, 0.0], "voetv": [0.2, 0.6]}, "schrikB": {"helt": -0.10, "kop": [0.8, 14.4, 0.0], "bocht": 0.2, "bek": 0.9, "dicht": [-0.4, 0.1, 0.9], "ver": [0.1, 0.1, 1.0]},
	"sip": {"laag": 0.8, "kop": [5.4, 7.4, 0.0], "bocht": 1.5, "knik": 0.62},
	"zit": {"stand": "zit", "kop": [3.2, 12.0, 0.0]}, "zit_knipper": {"als": "zit"}, "zit_praatA": {"als": "zit", "bek": 1.9, "kop": [3.4, 12.6, 0.0], "knik": -0.06}, "zit_praatB": {"als": "zit", "bek": 0.7},
	"zit_klepperA": {"als": "klepperA", "stand": "zit"}, "zit_klepperB": {"als": "klepperB", "stand": "zit"}, "zit_gooitA": {"als": "gooitA", "stand": "zit"}, "zit_gooitB": {"als": "gooitB", "stand": "zit"},
	"hap1": {"helt": 0.30, "kop": [8.4, 0.6, 0.0], "bocht": 0.8, "knik": 0.9}, "hap2": {"helt": 0.44, "kop": [8.8, -4.4, 0.0], "bocht": 0.6, "knik": 1.1, "bek": 0.8},
	"honing": {"helt": 0.40, "kop": [9.0, -2.6, 0.0], "bocht": 0.6, "knik": 1.34, "pot": true},
	"slikA": {"kop": [2.0, 14.6, 0.0], "bocht": 0.2, "knik": -1.20, "bobbel": 0.72}, "slikB": {"kop": [2.2, 14.2, 0.0], "bocht": 0.2, "knik": -1.10, "bobbel": 0.30},
	"loopA": {"voetd": [-2.4, 0.0], "voetv": [3.2, 0.8], "kop": [4.6, 14.2, 0.0]}, "loopM": {"op": 0.4, "voetd": [0.6, 3.2], "kop": [2.6, 14.9, 0.0]}, "loopB": {"voetd": [3.2, 0.8], "voetv": [-2.4, 0.0], "kop": [4.6, 14.2, 0.0]},
	"slaaptA": {"stand": "een", "kop": [2.6, 7.4, 0.0], "bocht": 1.8, "knik": 0.86, "til": 0.4}, "slaaptB": {"stand": "een", "kop": [2.6, 7.9, 0.0], "bocht": 1.8, "knik": 0.84, "til": 0.9},
	"klepperA": {"kop": [-4.6, 9.6, 0.0], "bocht": -1.7, "knik": -2.45, "bek": 2.2, "til": 0.6}, "klepperB": {"kop": [-4.4, 9.9, 0.0], "bocht": -1.7, "knik": -2.40, "bek": 0.0, "til": 0.6},
	"kriebelA": {"kop": [1.2, 12.0, 0.0], "bocht": 1.6, "knik": 0.10, "til": 0.6}, "kriebelB": {"helt": 0.12, "kop": [7.6, 9.6, 0.0], "bocht": 0.4, "knik": 0.16, "bek": 2.8, "til": 1.2},
	"een_poot": {"stand": "een"}, "een_poot_knipper": {"stand": "een"}, "een_poot_praatA": {"stand": "een", "bek": 1.9, "kop": [3.6, 15.0, 0.0], "knik": -0.06}, "een_poot_praatB": {"stand": "een", "bek": 0.7},
	"een_poot_klepperA": {"als": "klepperA", "stand": "een"}, "een_poot_klepperB": {"als": "klepperB", "stand": "een"},
	"veegtA": {"ver": [0.75, 0.95, 0.45], "kop": [1.8, 14.8, 0.0], "draai": 0.40}, "veegtB": {"ver": [1.0, 0.05, 0.75], "kop": [2.8, 14.2, 0.0], "draai": 0.40, "helt": 0.06},
	"gooitA": {"helt": -0.10, "kop": [1.0, 13.0, 0.0], "ver": [-0.35, 0.8, 0.9]}, "gooitB": {"helt": 0.16, "kop": [5.4, 11.8, 0.0], "ver": [1.0, 0.35, 0.5], "bek": 1.0},
	"kaartje": {"stand": "kaart", "helt": -0.06, "kop": [0.2, 14.8, 1.0], "draai": 1.0, "knik": -0.10}, "kaartje_knipper": {"als": "kaartje"}, "kaartje_praatA": {"als": "kaartje", "bek": 1.9, "knik": -0.18}, "kaartje_praatB": {"als": "kaartje", "bek": 0.7},
	"durft_niet": {"kop": [2.4, 10.4, 0.0], "bocht": 1.4, "knik": 0.30, "voor": true, "laag": 0.4},
	"schudtA": {"rol": 0.10, "kop": [3.0, 12.2, 1.6], "scheef": 0.40, "til": 2.0, "nat": 1.0}, "schudtB": {"rol": -0.10, "kop": [3.0, 12.2, -1.6], "scheef": -0.40, "til": 2.0, "nat": -1.0},
	"vliegtA": {"stand": "lucht", "op": 6.0, "helt": 0.42, "kop": [9.6, 4.8, 0.0], "bocht": 0.2, "knik": 0.02, "draai": 0.0, "dicht": [-0.22, 0.75, 1.0], "ver": [-0.22, 0.75, 1.0]}, "vliegtB": {"stand": "lucht", "op": 7.0, "helt": 0.42, "kop": [9.6, 4.8, 0.0], "bocht": 0.2, "knik": 0.02, "draai": 0.0, "dicht": [-0.12, -0.28, 1.0], "ver": [-0.12, -0.28, 1.0]},
	"landt": {"stand": "landt", "op": 3.0, "helt": -0.30, "kop": [5.6, 10.4, 0.0], "bocht": 0.3, "knik": 0.30, "dicht": [-0.25, 0.60, 1.0], "ver": [0.0, 0.60, 1.0]},
}

static func stand(naam: String) -> Dictionary:
	var q: Dictionary = DOE.get(naam, {})
	if q.has("als"): return STIL.merged(DOE[q["als"]], true).merged(q, true)
	return STIL.merged(q, true)

var s := {}

## Wie van haar erft kan een houding hier nog veranderen.
func _stand_van(naam: String) -> Dictionary: return stand(naam)

func model() -> void:
	s = _stand_van(str(p["naam"]))
	var hoog: float = {"zit": 7.2, "lucht": 17.0, "landt": 17.0}.get(s["stand"], 20.4) - float(s["laag"]) + float(s["op"])
	var lijf := _stelsel(Vector3(-0.8, hoog, 0), float(s["helt"]) - 0.30, 0.0, s["rol"])
	_poten(lijf)
	_romp(lijf)
	var schouder: Vector3 = lijf * Vector3(5.6, 1.8, 0)
	var kop: Vector3 = schouder + Vector3(s["kop"][0], s["kop"][1], s["kop"][2])
	_hals(schouder, kop)
	_kop(_stelsel(kop, s["knik"], s["draai"], s["scheef"]))
	for kant: float in [-1.0, 1.0]:
		var w: Array = s["dicht"] if kant > 0.0 else s["ver"]
		if s.has("voor") and kant < 0.0: _vleugel_voor(lijf, kop)
		elif w.is_empty(): _vleugel_dicht(lijf, kant)
		else: _vleugel_open(lijf, kant, Vector3(w[0], w[1], w[2] * kant))
	_T = lijf
	_wijs("rug", Vector3(-2.0, 5.0, 0))
	if not _punt.has("kaart"): _wijs("kaart", Vector3(0, -8.0, -2.0))
	_T = Transform3D.IDENTITY
	if s.has("pot"): _pot(kop)
	if s.has("nat"): _druppels(s["nat"])

# ------------------------------------------------------------------------------ lijf, hals en poten

func _romp(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0, 0, 0), Vector3(7.4, 4.9, 4.7), C["b"], "lijf")
	_bol(Vector3(3.6, 0.6, 0), Vector3(4.6, 4.6, 4.4), C["b"], "lijf", 3.0)
	_blad(Vector3(-8.0, 0.4, 0), Vector3(-1, -0.05, 0), Vector3(0, 0, 1), Vector3(3.6, 2.6, 1.3), C["b"], "lijf", 2.0)

## Haar lange hals, in een S. Is `bocht` kleiner dan nul, dan gaat hij achterover.
func _hals(a: Vector3, b: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var k: float = s["bocht"]
	var v1 := a + Vector3(4.6 * k, 3.4, 0)
	var v2 := b + Vector3(-4.4 * k, -4.0, 0)
	if k < 0.0:
		v1 = a + Vector3(4.6, 7.0, 0)
		v2 = b + Vector3(6.4, 5.0, 0)
	if str(s["stand"]) == "lucht":
		v1 = a.lerp(b, 0.33)
		v2 = a.lerp(b, 0.66)
	var was := a
	for i in 8:
		var t := (i + 1) / 8.0
		var nu := a.bezier_interpolate(v1, v2, b, t)
		_staf(was, nu, lerpf(4.0, 2.15, sqrt(t - 0.125)), lerpf(4.0, 2.15, sqrt(t)), C["b"], "lijf" if i < 2 else "hals", 1.6)
		was = nu
	var bo: float = s["bobbel"]
	if bo >= 0.0: _bol(a.bezier_interpolate(v1, v2, b, bo) + Vector3(1.4, 0, 0), Vector3(2.5, 2.2, 2.3), C["b"], "hals", 1.0)
	# haar sjaal: een ring onder aan haar hals, en twee slippen
	var m := a.bezier_interpolate(v1, v2, b, 0.34)
	var as_ := (a.bezier_interpolate(v1, v2, b, 0.44) - a.bezier_interpolate(v1, v2, b, 0.24)).normalized()
	var x := (Vector3(1, 0, 0) - as_ * as_.x).normalized()
	var z := as_.cross(x)
	for i in 10:
		var h := TAU * i / 10.0
		var h2 := TAU * (i + 1) / 10.0
		_staf(m + (x * cos(h) + z * sin(h)) * 2.5, m + (x * cos(h2) + z * sin(h2)) * 2.5, 1.25, 1.25, SJAAL, "sjaal", 0.6)
	var knoop := m + x * 2.9 + Vector3(0.2, -0.4, 1.5)
	_bol(knoop, Vector3(1.3, 1.3, 1.3), SJAAL_D, "knoop")
	var waait: Vector3 = Vector3(-4.6, 1.6, 0.6) if str(s["stand"]) == "lucht" else Vector3(0.6, -4.4, 0.4)
	_staf(knoop, knoop + waait, 0.9, 1.35, SJAAL, "slip", 0.3)
	_kleur(knoop + waait * 0.92, Vector3(1.8, 0.5, 1.8), Color("#FFF6E0"), "slip")

func _poot(heup: Vector3, knie: Vector3, voet: Vector3, tenen: float, g: String, kant: float) -> void:
	_T = Transform3D.IDENTITY
	_staf(heup, knie, 0.80, 0.56, ROOD, g)
	_bol(knie, Vector3(0.85, 0.85, 0.85), ROOD_D, g, 0.4)
	_staf(knie, voet, 0.56, 0.52, ROOD, g)
	_T = _stelsel(voet, tenen, -0.10 * kant)
	for i in [-1, 0, 1]: _staf(Vector3(0, 0.05, i * 0.3), Vector3(3.2 - absf(i) * 0.5, -0.1, i * 1.7), 0.62, 0.45, ROOD, g, 0.3)
	_staf(Vector3(0, 0.05, 0), Vector3(-1.4, -0.1, 0), 0.55, 0.42, ROOD, g, 0.3)
	_T = Transform3D.IDENTITY

func _poten(t: Transform3D) -> void:
	var st: String = s["stand"]
	for kant: float in [-1.0, 1.0]:
		var g := "poot%d" % kant
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var heup: Vector3 = t * Vector3(-0.4, -3.4, kant * 2.2)
		var voet := Vector3(-0.2 + q[0], 0.6 + q[1] + s["op"] * 0.6, kant * 2.0)
		var knie := heup.lerp(voet, 0.46) + Vector3(-0.7 + (1.4 if q[1] > 1.0 else 0.0), 0, 0)
		var tenen := 0.0
		if st == "zit":                                                          # op de rand: haar poten hangen eroverheen
			knie = heup + Vector3(7.0, -0.6, kant * 0.6)
			voet = Vector3(8.0, 0.8, kant * 3.0)
			knie = Vector3(6.0, 5.2, kant * 2.6)
		elif st in ["een", "kaart"] and kant < 0.0:
			if st == "een":
				knie = heup + Vector3(4.2, -4.2, -0.4)
				voet = heup + Vector3(-0.8, -6.6, 0.2)
				tenen = 1.1
			else:
				knie = heup + Vector3(5.4, -1.6, -1.6)
				voet = heup + Vector3(12.0, 0.4, -4.4)
				tenen = -0.7
		elif st in ["een", "kaart"]:
			voet.z = 0.3
			knie.z = 0.9
		elif st == "lucht":
			knie = t * Vector3(-8.0, -2.4, kant * 1.4)
			voet = t * Vector3(-15.0, -1.8, kant * 1.0)
			tenen = 2.9
		elif st == "landt":
			knie = heup + Vector3(4.0, -5.0, kant * 0.6)
			voet = heup + Vector3(8.0, -10.0, kant * 1.0)
			tenen = -0.6
		_bol(heup + Vector3(0, 0.4, 0), Vector3(2.0, 2.4, 1.7), C["b"], "lijf", 1.6)
		_poot(heup, knie, voet, tenen, g, kant)
		if kant < 0.0 and st != "een": _kaartje(knie.lerp(voet, 0.72 if st == "kaart" else 0.22), st == "kaart")

## Het kaartje van haar nest, met een touwtje aan haar poot. Steekt ze haar poot uit, dan hangt het los en is het groter.
func _kaartje(m: Vector3, los: bool) -> void:
	var r := Vector3(1, 0, -1).normalized()
	var maat := Vector2(5.4, 4.6) if los else Vector2(1.7, 1.3)
	_bol(m, Vector3(1.0, 0.7, 1.0), KAART_D, "touwtje")
	var k := m + Vector3(0.7, -maat.y - (1.4 if los else 0.4), 0.7) + r * (0.0 if los else 1.0)
	if los: _staf(m, k + Vector3(0, maat.y, 0), 0.4, 0.4, KAART_D, "touwtje")
	_T = Transform3D(Basis(Vector3.UP, PI / 4.0) * Basis(Vector3.RIGHT, -0.5), k)      # een beetje achterover: dan vangt het licht
	_doos(Vector3.ZERO, Vector3(maat.x, maat.y, 0.5), KAART, "kaart", 0.5)
	_wijs("kaart", Vector3.ZERO)
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.2, 1.2, 0), Vector3(3.9, 3.5, 3.6), C["b"], "kop")
	_bol(Vector3(1.6, 0.6, 0), Vector3(3.0, 2.6, 3.0), C["b"], "kop", 1.4)
	_blad(Vector3(-3.4, 1.0, 0), Vector3(-1, -0.35, 0), Vector3(0, 0, 1), Vector3(2.2, 1.7, 1.0), C["b"], "kop", 1.0)
	var o: float = maxf(s["bek"], {1: 0.8, 3: 1.9}.get(int(p["mond"]), 0.0))
	_T = t * _stelsel(Vector3(3.6, 1.0, 0), 0.06 - o * 0.06)
	_staf(Vector3(-0.6, 0.0, 0), Vector3(5.0, -0.2, 0), 1.75, 1.15, ROOD, "snavel", 0.4)
	_staf(Vector3(5.0, -0.2, 0), Vector3(11.4, -0.5, 0), 1.15, 0.42, ROOD, "snavel", 0.4)
	_wijs("gat", Vector3(2.6, 0.9, 0.6))
	_wijs("bek", Vector3(8.0, -0.8, 0))
	_T = t * _stelsel(Vector3(3.4, 0.0, 0), 0.05 + o * 0.12)
	_staf(Vector3(-0.4, -0.1, 0), Vector3(4.6, 0.0, 0), 1.35, 0.95, ROOD_D, "onder", 0.4)
	_staf(Vector3(4.6, 0.0, 0), Vector3(10.4, 0.0, 0), 0.95, 0.36, ROOD_D, "onder", 0.4)
	_T = t
	if o > 0.5: _bol(Vector3(4.4, 0.3 - o * 0.1, 0), Vector3(1.8, 0.4 + o * 0.4, 1.2), KEEL, "keel")
	_wijs("kop", Vector3(0, 1.2, 0))
	_wijs("oog_ver", Vector3(2.7, 2.2, -2.5))
	_wijs("oog", Vector3(2.0, 2.2, 3.0))
	_wijs("blos", Vector3(1.4, 0.0, 3.5))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ vleugels

## Dicht: wit tot over haar rug, en daaronder steken de zwarte slagpennen tot voorbij haar staart.
func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	var g := "vleugel%d" % kant
	var til: float = s["til"]
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * til * 0.16), Vector3(0.6, 0.8, kant * (4.1 + til * 0.4)))
	for i in 3: _blad(Vector3(-7.0 - i * 0.9, -1.8 + i * 1.3, kant * (0.0 + i * 0.1)), Vector3(-1, 0.02 - i * 0.05, -kant * 0.24), Vector3(0, 1, 0), Vector3(5.2, 1.25, 0.8), ZWART if i != 1 else ZWART_L, g + "p%d" % i)
	_blad(Vector3(-1.8, 0.6, kant * 0.5), Vector3(-1, -0.10, -kant * 0.08), Vector3(0, 1, kant * 0.12), Vector3(6.2, 3.7, 1.4), C["b"], g)
	for q: Array in [[-2.4, -1.4], [-4.4, -0.4], [-0.4, -1.8]]: _kleur(Vector3(q[0], q[1], kant * 1.7), Vector3(1.4, 0.45, 1.4), C["d"], g, Vector3(0, 0, 0.12))

## Open: een lange witte arm langs `w`, en daaraan een waaier van zwarte slagpennen.
func _vleugel_open(t: Transform3D, kant: float, w: Vector3) -> void:
	var g := "vleugel%d" % kant
	_T = t
	var wijd: bool = str(s["stand"]) in ["lucht", "landt"]
	var l := 1.45 if wijd else 1.0
	w = w.normalized()
	var naar := Vector3(-1.0, -0.12 if w.y > 0.7 else 0.05, 0.0)
	if w.x > 0.6 or w.y < -0.3: naar = Vector3(-0.35, -1, 0)
	if wijd: naar = Vector3(-1, -0.15, 0)
	naar = (naar - w * naar.dot(w)).normalized()
	var m := Vector3(2.2, 2.2, kant * 3.8)
	for i in [6, 5, 4, 3, 2, 1, 0]:
		var h: float = 0.05 + i * 0.27
		var v := w * cos(h) + naar * sin(h)
		var ver: float = maxf(7.6 - i * 1.25, 0.6) * l
		_blad(m + w * ver + v * 3.6 * l, v, naar * cos(h) - w * sin(h), Vector3((4.6 - i * 0.12) * l, 1.35, 0.6), ZWART if i % 2 == 0 else ZWART_L, g + "v%d" % i, 0.3)
	_blad(m + w * 4.4 * l + naar * 0.9, w, naar, Vector3(5.8 * l, 2.9, 1.2), C["b"], g)
	_T = Transform3D.IDENTITY

## Ze durft niet te kijken: haar vleugel als een hand voor haar ogen.
func _vleugel_voor(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var a: Vector3 = t * Vector3(3.4, 2.2, -4.0)
	var b := kop + Vector3(6.0, -6.4, -0.6)
	_staf(a, b, 2.0, 1.8, C["b"], "arm", 1.0)
	for i in 4:                                    # vier lange veren, een beetje uit elkaar: ze gluurt er niet tussendoor
		var u := i - 1.5
		var r := Vector3(-1, 0, 1).normalized()
		var top := kop + Vector3(3.6, 5.0 - absf(u) * 0.8, 3.6) + r * u * 2.3
		var v := (top - b).normalized()
		_blad(b.lerp(top, 0.62), v, r, Vector3(5.6, 1.55, 0.7), C["b"] if i % 2 else C["d"], "veer%d" % i)
		_kleur(top + v * 0.2, Vector3(2.0, 1.7, 2.0), ZWART, "veer%d" % i)

# ------------------------------------------------------------------------------ erbij

## De honingpot op de vloer, onder haar snavel.
func _pot(kop: Vector3) -> void:
	var m := Vector3(kop.x + 2.6, 0, 0)
	_T = Transform3D(Basis.IDENTITY, m)
	_bus(Vector3(0, 1.2, 0), 1.2, 3.4, 4.2, POT, "pot", 0.8)
	_bol(Vector3(0, 3.8, 0), Vector3(4.6, 3.6, 4.6), POT, "pot", 0.8)
	_bus(Vector3(0, 7.2, 0), 0.9, 3.4, 3.7, POT_D, "potrand", 0.6)
	_bus(Vector3(0, 8.0, 0), 0.25, 2.6, 2.6, HONING, "honing", 0.2)
	_kleur(Vector3(2.6, 5.0, 2.6), Vector3(1.4, 2.4, 1.4), HONING, "pot")
	_T = Transform3D.IDENTITY

func _druppels(k: float) -> void:
	for i in 18:
		var h := i * TAU / 18.0 + k * 0.17
		var ver := 11.0 + 5.0 * absf(sin(i * 2.3 + k))
		var q := Vector3(cos(h) * ver * 0.70, 22.0 + sin(h) * ver * 1.1, -cos(h) * ver * 0.70)
		if absf(cos(h)) < 0.35: continue
		_bol(q, Vector3(0.7, 1.1, 0.7), DRUPPEL, "druppel%d" % i)

# ------------------------------------------------------------------------------ ogen, in pixels

const OOG := {                               ## [dichtbij, ver]
	0: [[".XX.", "XXoX", "XXXX", ".XX."], [".XX", "XoX", "XXX", ".X."]],
	1: [["....", ".XX.", "X..X", "...."], ["...", ".X.", "X.X", "..."]],
	3: [["....", "....", "X..X", ".XX."], ["...", "...", "X.X", ".X."]],
	4: [[".XXX.", "XwwwX", "XwXwX", "XwwwX", ".XXX."], [".XX.", "XwwX", "XXwX", "XwwX", ".XX."]],
	2: [["dddd", "XXoX", "XXXX", ".XX."], ["ddd", "XoX", "XXX", ".X."]],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog: int = int(p["oog"]) if OOG.has(int(p["oog"])) else 0
	var kl := {"X": INKT, "o": Color.WHITE, "w": Color.WHITE, "d": C["d"], "r": BLOS, "n": ROOD_D.darkened(0.2)}
	_erop(img, z, "blos", ["rrr", "rrr"], kl, o, spiegel)
	for q: Array in [["oog_ver", 1], ["oog", 0]]:
		if (_punt[q[0]] - _punt["kop"] as Vector3).normalized().dot(Vector3.ONE.normalized()) <= 0.12: continue
		var rijen: Array = OOG[oog][q[1]]
		if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
		_erop(img, z, q[0], rijen, kl, o, spiegel)
	_erop(img, z, "gat", ["nn"], kl, o, spiegel)

## Waar het kaartje aan haar poot hangt, in elke houding: `kaart`, per kant.
func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	_bouw(naam)
	uit["kaart"] = []
	for r in 4:
		var q := _naar(_punt["kaart"], 0 if r in [0, 3] else 1)
		uit["kaart"].append([roundi(-q.x if r in [2, 3] else q.x), roundi(q.y)])
	return uit
