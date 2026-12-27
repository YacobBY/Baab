# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## De beer van het strandhutje (verhaal 4): heel groot, heel moe, en heel gehoorzaam. Een pyjamabroek met strepen, een slaapmasker op zijn voorhoofd, en oogleden die nooit helemaal open zijn.
## Zijn bouw komt van Brom, de beer van Leesspel (brom.gd).
##
## Een houding is waar hij is, en wat hij doet: "zit_gaaptA" = op de vloer, en hij gaapt. Waar hij is staat in PLEK, wat hij doet in DOE, welke er samen zijn in SAMEN.
## Voor het spel is elke plek een dier apart, dat vanzelf praat, knippert en kijkt. In dit vel staan beer, beer@vloer en beer@sloffen; de andere hebben een eigen bestand (en vel), dat alleen zegt waar hij is:
##   beer            staat en loopt
##   beer@vloer      zit op de vloer (zijn voetpunt is het midden onder zijn billen)          beer@kussen   zo ook, met een kussen op zijn kop. rust = het hangt over zijn ogen; zakt = nog lager, "Mmmpf."; oog = het gaat omhoog, en er komt een oog onderuit: zo praat en knikt hij ook
##   beer@bed        ligt in bed: zijn kop, een schouder, en een poot over de deken. (0, 0) = midden onder zijn kop, op het matras. rust = hij snurkt, met zijn tong tussen zijn tanden
##   beer@overeind   rechtop in bed. Wat onder de deken zit is weg: (0, 0) = midden op de deken
##   beer@sloffen    staat, met zijn sloffen aan
##   beer@kruk       hangt half op een kruk, naar links; (0, 0) = de zitting, waar zijn billen zijn (tien beeldpunten links van het midden van de kruk). Een been bungelt ernaast
##   beer@krukken    zit goed op twee; (0, 0) = de zitting, midden tussen de twee. Zijn benen steken naar voren, zoals bij een knuffelbeer: het bordje onder de zitting blijft vrij
## Maten: x naar voren, y omhoog, z opzij, zoals bij Brom; aan het eind wordt alles MAAT keer zo groot en een beetje naar je toe gedraaid.
const Zet := preload("res://kern/dieren/_zet.gd")

const MAAT := 1.17
const LUCHT := 14.0                 ## op een kruk hangt er een been onder de zitting: hij wordt zoveel hoger gebouwd (onder de vloer tekent dier_rond.gd niets), en dan weer omlaag gezet
const VAST := ["bed", "kruk", "krukken"]      ## zo zie je hem altijd van dezelfde kant: het kussen en de krukken draaien niet mee

const BROEK := Color("#7FA6D0")
const STREEP := Color("#F6F1E4")
const MASKER := Color("#4FA79A")
const MASKER_D := Color("#33766F")
const SLOF := Color("#D9685C")
const SLOF_L := Color("#F7DDD0")
const KUSSEN := Color("#FBF3E4")
const KUSSEN_S := Color("#A9C7DE")
const BAKJE := Color("#5FB4C0")
const IJS := [Color("#FFF0C9"), Color("#F7A8B4"), Color("#B5DDA8")]      ## twee naast elkaar (rechts en links), en een erop: zoals het ijsje van zijn tafeltje
const TEEN := Color("#F1E7DA")      ## een teen knoflook
const STREEL := Color("#C9A86A")

## draai: zoveel staat hij naar je toe; heup: [vooruit, omhoog, opzij]; hoek: opzij hangen; armen: wat ze doen als er niets anders gevraagd is.
const PLEK := {
	"staat": {"draai": 0.10, "heup": [-0.6, 9.8, 0.0], "arm": "hangt"},
	"sloffen": {"draai": 0.10, "heup": [-0.6, 9.8, 0.0], "arm": "hangt", "sloffen": true},
	"zit": {"draai": 0.55, "heup": [-3.0, 7.4, 0.0], "arm": "schoot"},
	"kussen": {"draai": 0.55, "heup": [-3.0, 7.2, 0.0], "arm": "schoot", "kussen": 1.0},
	"overeind": {"draai": 0.60, "heup": [-1.0, 5.0, 0.0], "arm": "schoot"},
	"kruk": {"draai": 0.68, "heup": [-3.0, 7.6 + LUCHT, 0.0], "hoek": 0.17, "arm": "evenwicht"},
	"krukken": {"draai": 0.68, "heup": [-3.0, 7.0 + LUCHT, 0.0], "arm": "schoot"},
	"bed": {"draai": 0.7854},
}
## [elleboog, hand] vanaf de heup, voor de arm aan jouw kant (z = +); aan de andere kant gespiegeld.
const ARM := {
	"hangt": [Vector3(1.0, 5.4, 10.8), Vector3(3.2, 0.6, 10.8)],
	"slap": [Vector3(0.8, 5.0, 10.4), Vector3(2.4, -0.6, 10.4)],
	"schoot": [Vector3(2.4, 4.4, 10.6), Vector3(8.0, 1.6, 6.6)],
	"evenwicht": [Vector3(0.6, 7.4, 11.8), Vector3(3.4, 4.0, 14.4)],
	"steunt": [Vector3(0.4, 5.6, 11.4), Vector3(3.4, -0.2, 11.2)],
	"wijst": [Vector3(4.2, 9.4, 11.6), Vector3(8.8, 11.0, 16.0)],
	"zwaaitA": [Vector3(1.6, 9.8, 12.8), Vector3(3.0, 16.4, 16.0)],
	"zwaaitB": [Vector3(1.6, 9.8, 12.4), Vector3(3.6, 17.2, 13.0)],
	"juichtA": [Vector3(1.4, 12.4, 12.8), Vector3(2.0, 19.4, 15.4)],
	"juichtB": [Vector3(1.4, 11.4, 13.4), Vector3(2.4, 17.6, 17.2)],
	"schrikt": [Vector3(4.0, 9.4, 11.4), Vector3(8.4, 14.6, 11.6)],
	"neus": [Vector3(8.0, 11.0, 10.4), Vector3(11.8, 18.8, 2.2)],
	"neus_staand": [Vector3(7.6, 9.4, 10.6), Vector3(10.4, 16.6, 5.4)],      # staand kijkt hij meer opzij
	"gaapt": [Vector3(7.4, 9.8, 10.6), Vector3(11.4, 14.0, 4.6)],
	"bakje": [Vector3(6.4, 6.8, 11.0), Vector3(12.0, 8.8, 6.4)],
	"bakje_op": [Vector3(6.4, 6.0, 11.0), Vector3(11.8, 6.4, 4.0)],
	"houdt": [Vector3(4.6, 7.8, 12.0), Vector3(9.6, 9.8, 13.8)],
	"praat": [Vector3(3.2, 6.0, 11.4), Vector3(8.6, 6.0, 11.6)],
	"mee_voor": [Vector3(2.4, 5.4, 10.6), Vector3(5.6, 1.4, 9.8)],
	"mee_achter": [Vector3(-1.4, 5.2, 10.8), Vector3(-2.8, 0.4, 11.0)],
}
## arm = beide armen, of [die aan jouw kant, de andere]; kop = [vooruit, omhoog]; knik = voorover; kijk = zijn kop opzij (+ = naar je toe); scheef; helt = zijn lijf voorover;
## mond: 0 dicht, 1 lacht, 2 sip, 3 praat, 4 gaapt, 5 zijn tong tussen zijn tanden, 6 een puntje tong, 7 hetzelfde met zijn mond open; oog: 0 slaperig, 1 blij, 2 sip, 3 dicht, 4 schrik, 6 bijna dicht, 9 niet te zien
const DOE := {
	"rust": {}, "knipper": {"oog": 3},
	"kijk": {"kijk": -0.30, "kop": [0.0, 0.5], "oor": "perk"},
	"praatA": {"mond": 3, "arm": ["", "praat"], "kop": [0.2, 0.6], "knik": -0.04}, "praatB": {"mond": 0, "arm": ["", "praat"], "kop": [0.0, -0.2], "knik": 0.04},
	"blijA": {"mond": 1, "oog": 1, "oor": "perk", "scheef": 0.07}, "blijB": {"mond": 1, "oog": 1, "oor": "perk", "scheef": -0.07, "kop": [0.0, 0.7]},
	"sip": {"mond": 2, "oog": 2, "oor": "hang", "knik": 0.18, "helt": 0.09, "kop": [0.2, -0.9], "arm": "slap"},
	"schrikA": {"mond": 7, "oog": 4, "oor": "perk", "arm": "schrikt", "helt": -0.10, "knik": -0.10, "kop": [-0.6, 1.4], "masker": 2.0}, "schrikB": {"mond": 7, "oog": 4, "oor": "perk", "arm": "schrikt", "helt": -0.07, "knik": -0.06, "kop": [-0.4, 0.8], "masker": 0.8},
	"juichA": {"mond": 1, "oog": 1, "oor": "perk", "arm": "juichtA", "kop": [0.0, 0.8]}, "juichB": {"mond": 1, "oog": 1, "oor": "perk", "arm": "juichtB"},
	"wijs": {"arm": ["", "wijst"], "oor": "vooruit", "kijk": -0.16},
	"wuifA": {"mond": 1, "arm": ["", "zwaaitA"]}, "wuifB": {"mond": 1, "arm": ["", "zwaaitB"]},
	"hap1": {"mond": 1, "helt": 0.36, "knik": 0.26, "arm": "praat"}, "hap2": {"mond": 3, "oog": 6, "helt": 0.46, "knik": 0.34, "arm": "praat"},
	"slaaptA": {"oog": 3, "mond": 6, "oor": "hang", "knik": 0.40, "helt": 0.12, "scheef": 0.10, "kop": [0.6, -1.6], "arm": "slap"}, "slaaptB": {"oog": 3, "mond": 7, "oor": "hang", "knik": 0.36, "helt": 0.09, "scheef": 0.10, "kop": [0.5, -1.0], "arm": "slap"},
	"loopA": {"stap": 1, "oog": 6, "arm": ["mee_voor", "mee_achter"], "hoek": 0.05}, "loopM": {"stap": 3, "oog": 6, "op": 0.7}, "loopB": {"stap": 2, "oog": 6, "arm": ["mee_achter", "mee_voor"], "hoek": -0.05},
	"gaaptA": {"mond": 4, "oog": 3, "oor": "hang", "knik": -0.34, "kop": [-0.4, 0.6]}, "gaaptB": {"mond": 4, "oog": 3, "oor": "hang", "knik": -0.26, "arm": ["", "gaapt"]},
	"zuchtA": {"oog": 6, "mond": 8, "oor": "hang", "kop": [0.0, 1.2], "knik": -0.12, "op": 0.6}, "zuchtB": {"oog": 3, "mond": 8, "oor": "hang", "kop": [0.6, -1.4], "knik": 0.22, "helt": 0.10, "arm": "slap"},
	"knikA": {"knik": 0.24, "kop": [0.4, -1.0]}, "knikB": {},
	"thA": {"mond": 5, "oog": 6, "ijsneus": true}, "thB": {"mond": 5, "oog": 1, "ijsneus": true, "kop": [0.4, 0.4]},
	"likA": {"mond": 5, "oog": 6, "arm": ["bakje_op", ""], "vast": "ijs", "knik": 0.22, "kop": [0.8, -0.2]}, "likB": {"mond": 1, "oog": 1, "arm": ["bakje", ""], "vast": "ijs", "ijsneus": true},
	"ijs": {"arm": ["bakje", ""], "vast": "ijs"}, "ijs_knipper": {"arm": ["bakje", ""], "vast": "ijs", "oog": 3}, "ijs_praatA": {"mond": 3, "arm": ["bakje", ""], "vast": "ijs", "kop": [0.2, 0.6]}, "ijs_praatB": {"arm": ["bakje", ""], "vast": "ijs", "kop": [0.0, -0.2]},
	"neus": {"mond": 2, "oog": 6, "arm": ["neus", ""], "helt": -0.05, "oor": "hang"}, "neus_praatA": {"mond": 3, "oog": 0, "arm": ["neus", ""], "helt": -0.05, "oor": "hang"}, "neus_praatB": {"mond": 2, "oog": 0, "arm": ["neus", ""], "helt": -0.05, "oor": "hang"},
	"streng": {"arm": ["", "houdt"], "vast": "knoflook", "kijk": -0.10}, "streng_praatA": {"mond": 3, "arm": ["", "houdt"], "vast": "knoflook", "kop": [0.2, 0.6]}, "streng_praatB": {"arm": ["", "houdt"], "vast": "knoflook"},
	"streng_neus": {"mond": 2, "oog": 6, "arm": ["neus", "houdt"], "vast": "knoflook", "oor": "hang"}, "streng_neus_praatA": {"mond": 3, "oog": 6, "arm": ["neus", "houdt"], "vast": "knoflook", "oor": "hang"}, "streng_neus_praatB": {"mond": 2, "oog": 6, "arm": ["neus", "houdt"], "vast": "knoflook", "oor": "hang"},
	"zon": {"oog": 6, "mond": 2, "arm": ["", "gaapt"], "knik": 0.08}, "zon_praatA": {"oog": 6, "mond": 3, "arm": ["", "gaapt"]}, "zon_praatB": {"oog": 6, "mond": 0, "arm": ["", "gaapt"], "knik": 0.05},
	# met het kussen op zijn kop: til = zoveel hoger het zit. Laag zie je alleen zijn snuit
	"onder": {"til": 0.0, "oog": 9}, "zakt": {"til": -2.6, "oog": 9, "mond": 2, "knik": 0.14}, "oog": {"til": 1.9, "oog": 0, "scheefkussen": 0.42, "kijk": -0.10}, "oog_dicht": {"til": 1.9, "oog": 3, "scheefkussen": 0.42, "kijk": -0.10},
	"oog_praatA": {"til": 2.3, "oog": 0, "mond": 3, "scheefkussen": 0.42, "kijk": -0.10}, "oog_praatB": {"til": 1.9, "oog": 0, "scheefkussen": 0.42, "kijk": -0.10},
	"oog_blij": {"til": 2.3, "oog": 1, "mond": 1, "scheefkussen": 0.42, "kijk": -0.10}, "oog_knikA": {"til": 1.4, "oog": 0, "scheefkussen": 0.38, "kijk": -0.10, "knik": 0.22, "kop": [0.4, -1.0]},
	# in bed
	"snurkA": {"oog": 3, "mond": 6}, "snurkB": {"oog": 3, "mond": 7, "adem": 1.0}, "wakker": {"oog": 0}, "wakker_dicht": {"oog": 3}, "wakker_praatA": {"oog": 6, "mond": 3}, "wakker_praatB": {"oog": 6}, "wakker_blij": {"oog": 1, "mond": 1}, "half_praatA": {"oog": 3, "mond": 3}, "half_praatB": {"oog": 3, "mond": 0},
}
## Welke er samen zijn, en hoe ze heten voor een dier dat daar zit: naam = houding. Zonder "=" hetzelfde.
const STAAT := ["rust", "knipper", "kijk", "slaaptA", "slaaptB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "praatA", "praatB", "wijs", "wuifA", "wuifB", "loopA", "loopM", "loopB", "hap1", "hap2", "gaaptA", "gaaptB", "zuchtA", "zuchtB", "knikA", "knikB",
	"neus", "neus_praatA", "neus_praatB", "streng", "streng_praatA", "streng_praatB", "streng_neus", "streng_neus_praatA", "streng_neus_praatB", "zon", "zon_praatA", "zon_praatB"]
const SAMEN := {
	"vloer": ["zit", "rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "gaaptA", "gaaptB", "zuchtA", "zuchtB", "knikA", "knikB", "thA", "thB", "likA", "likB", "ijs", "ijs_knipper", "ijs_praatA", "ijs_praatB", "slaaptA", "slaaptB", "wijs"],
	"kussen": ["kussen", "rust=onder", "knipper=onder", "zakt", "oog", "kijk=oog", "oog_knipper=oog_dicht", "praatA=oog_praatA", "praatB=oog_praatB", "oog_praatA", "oog_praatB", "oog_blij", "blijA=oog_blij", "blijB=oog", "knikA=oog_knikA", "knikB=oog"],
	"bed": ["bed", "rust=snurkA", "snurkA", "snurkB", "slaaptA=snurkA", "slaaptB=snurkB", "knipper=wakker_dicht", "wakker", "wakker_praatA", "wakker_praatB", "blijA=wakker_blij", "blijB=wakker_blij", "praatA=half_praatA", "praatB=half_praatB"],
	"overeind": ["overeind", "rust", "knipper", "kijk", "praatA", "praatB", "sip", "schrikA", "schrikB", "neus", "neus_praatA", "neus_praatB", "gaaptA", "gaaptB", "blijA", "blijB"],
	"sloffen": ["sloffen", "rust", "knipper", "kijk", "praatA", "praatB", "zon", "zon_praatA", "zon_praatB", "gaaptA", "gaaptB", "loopA", "loopM", "loopB"],
	"kruk": ["kruk", "rust", "knipper", "kijk", "praatA", "praatB", "sip"],
	"krukken": ["krukken", "rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "zuchtA", "zuchtB", "thA", "thB", "likA", "likB", "ijs", "ijs_knipper", "ijs_praatA", "ijs_praatB", "slaaptA", "slaaptB", "wijs", "wuifA", "wuifB"],
}

var _plek := {}
var _doe := {}

func _init() -> void: groot = 1.0

## Waar hij is als hij een eigen bestand heeft (beer@bed.gd); "" = dit bestand.
func waar() -> String: return ""

const KLEUREN := {"b": Color("#AB7A55"), "d": Color("#7F5742"), "e": Color("#E3A48E"), "l": Color("#F6E2C4"), "t": Color("#7F5742")}

func gegevens() -> Dictionary:
	var g := {"kleuren": KLEUREN, "loop": [0.80, 0.46, 1.6], "staat": "twee", "plek": "kade"}
	if waar() != "":
		var hier := _samen(waar())
		return g.merged({"eigen": hier, "alleen_voor": hier.keys()})
	var eigen := {}
	var ook := {}
	for h: String in STAAT: eigen[h] = _pose("staat", h)
	for wie: String in ["vloer", "sloffen"]:
		var hier := _samen(wie)
		for h: String in hier:
			var plaat_: String = "zit" if wie == "vloer" and h == "rust" else hier[h]["plek"] + "_" + h
			eigen[plaat_] = hier[h]
			ook["beer@%s/%s" % [wie, h]] = plaat_
			if h.ends_with("A"): ook["beer@%s/%s" % [wie, h.trim_suffix("A")]] = plaat_
	ook["beer@vloer/zit"] = "zit"
	return g.merged({"eigen": eigen, "ook": ook, "alleen_voor": eigen.keys().filter(func(h: String) -> bool: return h.begins_with("zit") or h.contains("_") and not h.begins_with("sloffen"))})

static func _samen(wie: String) -> Dictionary:
	var uit := {}
	for q: String in SAMEN[wie].slice(1): uit[q.get_slice("=", 0)] = _pose(SAMEN[wie][0], q.get_slice("=", 1) if "=" in q else q)
	return uit

func houdingen() -> Array: return gegevens()["eigen"].keys()

static func _pose(plek: String, doet: String) -> Dictionary: return {"plek": plek, "doet": doet, "oog": DOE[doet].get("oog", 0), "mond": DOE[doet].get("mond", 0), "oor": DOE[doet].get("oor", "rust")}

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	_plek = PLEK[p.get("plek", "staat")]
	_doe = DOE[p.get("doet", "rust")]
	if p["plek"] == "bed": _in_bed()
	else: _rechtop()
	Zet.om(self, Transform3D(Basis(Vector3.UP, -float(_plek["draai"])), Vector3.ZERO), MAAT)

func _rechtop() -> void:
	var plek: String = p["plek"]
	var q: Array = _plek["heup"]
	var heup := Vector3(q[0], q[1] + _doe.get("op", 0.0), q[2])
	var hoek: float = float(_plek.get("hoek", 0.0)) + float(_doe.get("hoek", 0.0))
	_benen(heup, plek)
	var LIJF := _stelsel(heup, 0.03 + _doe.get("helt", 0.0), 0.0, hoek)
	_T = LIJF
	_bol(Vector3(0.0, 1.4, 0), Vector3(9.6, 8.8, 10.4), C["b"], "lijf")
	_bol(Vector3(-0.2, 9.2, 0), Vector3(7.0, 6.2, 8.2), C["b"], "lijf", 5.0)
	_kleur(Vector3(8.2, 5.4, 0), Vector3(5.4, 6.4, 6.2), C["l"], "lijf")
	_broek("lijf", Vector3(0, -5.6, 0), Vector3(18, 7.6, 18))
	if plek in ["staat", "sloffen"]: _bol(Vector3(-9.4, 0.4, 0), Vector3(2.3, 2.2, 2.3), C["b"], "staart")
	_wijs("rug", Vector3(-6.4, 10, 0))
	var w: Array = _doe.get("kop", [0.0, 0.0])
	var naar: float = (0.30 if float(_plek["draai"]) < 0.3 else 0.12) + _doe.get("kijk", 0.0)
	var kop := LIJF * Vector3(0.9 + w[0], 14.6 + w[1], 0)
	_kop(_stelsel(kop, _doe.get("knik", 0.0) + _doe.get("helt", 0.0) * 0.5, naar, _doe.get("scheef", 0.0) + hoek * 0.35))
	var arm: Variant = _doe.get("arm", "")
	for i in 2:
		var doet: String = (arm if arm is String else arm[i])
		if doet == "": doet = _plek["arm"]
		if doet == "neus" and float(_plek["draai"]) < 0.3: doet = "neus_staand"
		if plek == "kruk" and doet == "evenwicht" and i == 1: doet = "schoot"
		_arm(LIJF, ARM[doet], 1.0 if i == 0 else -1.0)
	match _doe.get("vast", ""):
		"ijs": _ijsje(LIJF * (ARM[arm[0]][1] as Vector3 + Vector3(2.6, 2.4, -1.6)))
		"knoflook": _knoflook(LIJF * ((ARM["houdt"][1] as Vector3) * Vector3(1, 1, -1) + Vector3(2.0, -1.0, 0)))
	for r: Vector3 in [Vector3(10, 40, -16), Vector3(-16, 40, 10), Vector3(12, 0, 12)]: _ruim.append(r)

## De stof van zijn broek op een stuk van zijn lijf: blauw, met lichte strepen van boven naar beneden.
func _broek(g: String, m: Vector3, r: Vector3) -> void:
	_kleur(m, r, BROEK, g)
	for i in [-2, -1, 0, 1, 2]: _kleur(m + Vector3(0, 0, i * 4.2), Vector3(r.x, r.y - absf(i) * 0.4, 0.62), STREEP, g)

func _benen(heup: Vector3, plek: String) -> void:
	var stap := int(_doe.get("stap", 0))
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		var voet := "voet%d" % kant
		_T = Transform3D.IDENTITY
		if plek == "overeind": continue                                               # onder de deken
		if plek in ["zit", "kussen"]:
			_pijp(heup + Vector3(2.4, -3.2, kant * 5.4), Vector3(10.0, 3.2, kant * 9.2), 4.0, 3.4, g)
			_zool(_stelsel(Vector3(12.6, 3.8, kant * 10.2), 0.0, -kant * 0.12), voet)
			continue
		if plek in ["kruk", "krukken"]:
			var los := plek == "kruk" and kant > 0.0
			if los:
				var knie := heup + Vector3(8.4, -4.6, 7.4)
				_pijp(heup + Vector3(2.0, -3.4, 5.6), knie, 4.0, 3.6, g)
				_pijp(knie, knie + Vector3(0.4, -5.0, 0.6), 3.6, 3.2, g)
				_voet(knie + Vector3(1.6, -8.0, 0.8), voet, -0.25)
			else:
				_pijp(heup + Vector3(2.4, -2.4, kant * 6.0), heup + Vector3(8.2, -0.2, kant * 10.0), 4.0, 3.4, g)
				_zool(_stelsel(heup + Vector3(10.6, 0.8, kant * 10.8), 0.0, -kant * 0.12), voet)
			continue
		var x := 0.0
		var y := float(_doe.get("op", 0.0)) * 0.5
		if stap in [1, 2]:
			var voor := (stap == 1) == (kant < 0.0)
			x = 3.2 if voor else -2.6
			if voor: y += 1.0
		elif stap == 3 and kant > 0.0: y += 1.6
		_pijp(heup + Vector3(0.4, -3.4, kant * 4.4), Vector3(0.8 + x, 4.2 + y, kant * 5.4), 4.6, 4.0, g)
		_voet(Vector3(2.2 + x, 2.0 + y, kant * 5.7), voet, 0.0)

func _pijp(a: Vector3, b: Vector3, ra: float, rb: float, g: String) -> void:
	_staf(a, b, ra, rb, BROEK, g, 1.0)
	var m := (a + b) * 0.5
	for i in [-1, 0, 1]: _kleur(m + Vector3(0, 0, i * 3.6 + 0.6), Vector3(30, 30, 0.62), STREEP, g)

func _voet(m: Vector3, g: String, til: float) -> void:
	_T = _stelsel(m, -til)
	if _plek.has("sloffen"):
		_bol(Vector3(0.6, 0.4, 0), Vector3(5.4, 2.6, 4.0), SLOF, g)
		_bol(Vector3(-1.6, 1.6, 0), Vector3(3.2, 1.6, 3.7), SLOF_L, g + "rand")
		_bol(Vector3(3.4, 2.4, 0), Vector3(1.6, 1.6, 1.6), SLOF_L, g + "pluis")
	else: _bol(Vector3.ZERO, Vector3(4.8, 2.3, 3.7), C["t"], g)
	_T = Transform3D.IDENTITY

## Een voetzool, recht naar voren: een licht kussentje met teentjes.
func _zool(t: Transform3D, g: String) -> void:
	_T = t
	_bol(Vector3.ZERO, Vector3(2.0, 3.9, 3.5), C["t"], g)
	_kleur(Vector3(1.6, -0.7, 0), Vector3(1.8, 1.9, 2.0), C["e"], g)
	for i in 3: _kleur(Vector3(1.4, 2.2 - absf(i - 1) * 0.5, (i - 1) * 1.9), Vector3(1.6, 0.8, 0.8), C["e"], g)
	_T = Transform3D.IDENTITY

func _arm(t: Transform3D, a: Array, kant: float) -> void:
	_T = t
	var spiegel := Vector3(1, 1, kant)
	var s := Vector3(0.4, 10.2, 7.0) * spiegel
	var e := (a[0] as Vector3) * spiegel
	var h := (a[1] as Vector3) * spiegel
	var g := "arm%d" % kant
	_staf(s, e, 3.1, 2.7, C["b"], g)
	_staf(e, h, 2.7, 2.4, C["b"], g, 1.0)
	_bol(h + (h - e).normalized() * 0.6, Vector3.ONE * 2.8, C["t"], g, 0.6)
	if kant > 0.0: _wijs("poot", h + (h - e).normalized() * 2.0)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.4, 4.2, 0), Vector3(6.6, 6.0, 7.6), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(2.0, 2.2, kant * 3.8), Vector3(4.4, 3.5, 4.0), C["b"], "kop", 1.6)
	_bol(Vector3(6.4, 2.0, 0), Vector3(3.6, 3.0, 4.3), C["l"], "kop", 0.8)
	var mond := int(p["mond"])
	if mond in [3, 4, 5, 7]: _bol(Vector3(5.8, -0.2 - (1.4 if mond == 4 else 0.0), 0), Vector3(2.9, 2.2, 3.0), C["l"], "kop", 0.8)
	if not _plek.has("kussen"): for kant: float in [-1.0, 1.0]:
		var m := Vector3(-0.8, 8.9, kant * 6.4)
		match p["oor"]:
			"perk": m = Vector3(-0.6, 9.8, kant * 6.1)
			"hang": m = Vector3(-1.2, 7.6, kant * 7.4)
			"vooruit": m = Vector3(0.4, 9.2, kant * 6.2)
		_bol(m, Vector3(1.8, 2.9, 2.9), C["b"], "oor%d" % kant)
		_kleur(m + Vector3(1.5, -0.2, 0), Vector3(1.6, 1.8, 1.8), C["e"], "oor%d" % kant)
	_wijs("neus", Vector3(9.8, 3.7, 0))
	_wijs("bek", Vector3(9.7, 0.9, 0))
	_wijs("oog_ver", Vector3(6.0, 5.6, -3.7))
	_wijs("oog", Vector3(6.0, 5.6, 3.7))
	if _plek.has("kussen"): _kussen(t)
	else: _masker(t)

## Het slaapmasker, omhoog geschoven op zijn voorhoofd.
func _masker(t: Transform3D) -> void:
	_T = t * _stelsel(Vector3(0.2, 8.0 + _doe.get("masker", 0.0) * 0.7, 0), -0.34)
	_bus(Vector3(0, 0, 0), 0.7, 5.9, 5.3, MASKER_D, "band", 0.4)
	for kant: float in [-1.0, 1.0]: _bol(Vector3(4.6, 0.3, kant * 2.5), Vector3(1.9, 2.0, 2.9), MASKER, "masker", 1.0)
	_wijs("lap_ver", Vector3(6.4, 0.4, -2.6))
	_wijs("lap", Vector3(6.4, 0.4, 2.6))

## Een dik kussen boven op zijn kop, met slappe punten. Laag hangt het over zijn ogen.
func _kussen(t: Transform3D) -> void:
	var til: float = _doe.get("til", 0.0)
	_T = t * _stelsel(Vector3(1.4, 9.4 + til, 0), 0.20 - til * 0.03, 0.0, float(_doe.get("scheefkussen", 0.0)))
	_bol(Vector3(0, 0.4, 0), Vector3(8.4, 3.6, 10.0), KUSSEN, "kussen")
	for a: float in [-1.0, 1.0]: for b: float in [-1.0, 1.0]: _staf(Vector3(a * 4.6, -0.2, b * 6.4), Vector3(a * 7.4, -1.8, b * 10.0), 2.9, 1.3, KUSSEN, "kussen", 3.0)
	for i in [-1, 0, 1]: _kleur(Vector3(0, 0, i * 5.4), Vector3(30, 30, 0.55), KUSSEN_S, "kussen")

# ------------------------------------------------------------------------------ in bed

## Zijn kop ligt schuin op het kussen, met zijn kruin naar rechts. Links ligt zijn schouder, en zijn poot gaat over de deken.
func _in_bed() -> void:
	var adem: float = _doe.get("adem", 0.0)
	_T = Transform3D.IDENTITY
	_bol(Vector3(-3.0, 4.0 + adem * 0.3, 6.4), Vector3(6.0, 6.4 + adem * 0.6, 7.0), C["b"], "lijf")
	_wijs("rug", Vector3(-3.0, 10, 6))
	_kop(_stelsel(Vector3(1.0, 5.6 + adem * 0.25, 2.2), -0.10, 0.0, 0.62))
	_T = Transform3D.IDENTITY
	_staf(Vector3(0.6, 6.4 + adem * 0.4, 9.0), Vector3(5.0, 3.6, 11.6), 3.1, 2.7, C["b"], "arm1")
	_staf(Vector3(5.0, 3.6, 11.6), Vector3(9.0, 2.6, 7.4), 2.7, 2.4, C["b"], "arm1", 1.0)
	_bol(Vector3(9.4, 2.6, 6.8), Vector3.ONE * 2.8, C["t"], "arm1", 0.6)
	for r: Vector3 in [Vector3(0, 24, -12), Vector3(0, 0, 18), Vector3(14, 0, 0)]: _ruim.append(r)

# ------------------------------------------------------------------------------ wat hij vasthoudt

## Het bakje met drie bollen: twee naast elkaar, en een erop.
func _ijsje(m: Vector3) -> void:
	_T = _stelsel(m, 0.0, 0.6 - float(_plek["draai"]) * 0.8)
	_bus(Vector3(0, -1.2, 0), 1.7, 2.4, 3.6, BAKJE, "bakje", 0.4)
	for i in 2: _bol(Vector3(0, 1.6, (i * 2 - 1) * 1.8), Vector3.ONE * 2.2, IJS[i], "bol%d" % i)
	_bol(Vector3(0.2, 4.6, 0), Vector3.ONE * 2.2, IJS[2], "bol2")
	_T = Transform3D.IDENTITY

func _knoflook(m: Vector3) -> void:
	_T = Transform3D(Basis.IDENTITY, m)
	_staf(Vector3(0, 1.0, 0), Vector3(0.4, -10.5, 0), 0.7, 0.7, STREEL, "touw")
	for i in 4:
		var q := Vector3(0.9, -1.8 - i * 2.9, (i % 2 * 2 - 1) * 1.3)
		_bol(q, Vector3(1.9, 1.7, 1.9), TEEN, "teen%d" % i)
		_staf(q, q + Vector3(0, 2.0, 0), 0.9, 0.3, TEEN, "teen%d" % i, 0.8)
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ ogen, neus en mond, in pixels

const OGEN := {                       ## [dichtbij, ver]
	0: [["dddddd", "dddddd", "XXXXXX", "XXXooX", "XXXooX", "XXXXXX", ".XXXX."], ["ddddd", "ddddd", "XXXXX", "XXooX", "XXooX", "XXXXX", ".XXX."]],
	6: [["dddddd", "dddddd", "dddddd", "dddddd", "XXXXXX", "XXXooX", ".XXXX."], ["ddddd", "ddddd", "ddddd", "ddddd", "XXXXX", "XXooX", ".XXX."]],
	1: [["......", ".XXXX.", "XX..XX", "X....X", "......", "......"], [".....", ".XXX.", "XX.XX", "X...X", ".....", "....."]],
	2: [["ddd...", "dddddd", "XXXddd", "XXXooX", "XXXXXX", ".XXXX."], ["..ddd", "ddddd", "dddXX", "XXooX", "XXXXX", ".XXX."]],
	3: [["......", "......", "......", "......", "X....X", "XX..XX", ".XXXX."], [".....", ".....", ".....", ".....", "X...X", "XX.XX", ".XXX."]],
	4: [["..XXXX..", ".XwwwwX.", "XwwwwwwX", "XwwXXwwX", "XwwXXwwX", "XwwwwwwX", ".XwwwwX.", "..XXXX.."], [".XXXX.", "XwwwwX", "XwwwwX", "XwXXwX", "XwXXwX", "XwwwwX", "XwwwwX", ".XXXX."]],
	9: [["."], ["."]],
}
const MOND_RIJ := {
	0: ["m......m", ".mm..mm.", "...mm..."],
	1: ["m......m", "mmmmmmmm", ".mMMMMm.", "..TTTT..", "...mm..."],
	2: ["..mmmm..", ".m....m.", "m......m"],
	3: [".mmmmmm.", "mMMMMMMm", "mMMMMMMm", ".mTTTTm.", "..mmmm.."],
	4: ["..mmmmm..", ".mMMMMMm.", "mMMMMMMMm", "mMMMMMMMm", "mMMMMMMMm", "mMTTTTTMm", ".mTTTTTm.", "..mmmmm.."],
	5: [".mmmmmm.", "mWWWWWWm", "mTTTTTTm", ".TTTTTT.", ".tTTTTt.", "..tttt.."],
	6: ["m......m", ".mmmmmm.", "..TTTT..", "...tt..."],
	7: [".mmmm.", "mMMMMm", "mMMMMm", "mTTTTm", ".mttm."],
	8: [".mmm.", "mMMMm", "mMMMm", ".mmm."],
}

## Als _erop, maar de glans blijft rechtsboven als hij de andere kant op kijkt.
func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var huid: Color = C["b"]
	var K := {"X": Color("#46332E"), "o": Color.WHITE, "w": Color.WHITE, "d": huid.darkened(0.14), "N": Color("#5B4038"), "n": Color("#9A7A6C"), "m": Color("#7A5447"), "M": MOND, "T": TONG, "t": TONG.darkened(0.14), "W": Color("#FFFDF4"),
		"p": Color("#EBA98F"), "L": MASKER_D, "i": IJS[2], "I": Color.WHITE}
	var oog := int(p["oog"])
	var recht := float(_plek["draai"]) > 0.3
	for q: Array in [["oog_ver", 0 if recht else 1], ["oog", 0]]:
		_rij(img, z, q[0], OGEN[oog][q[1]] if not (oog == 2 and recht and q[0] == "oog_ver") else ["...ddd", "dddddd", "dddXXX", "XXXooX", "XXXXXX", ".XXXX."], K, o, spiegel)
	var mond := int(p["mond"])
	_rij(img, z, "bek", MOND_RIJ[mond], K, o, spiegel, Vector2i(0, {4: 2, 5: 2, 1: 1, 3: 1, 7: 1}.get(mond, 0)), mond == 5)
	_rij(img, z, "neus", [".NnnNN.", "NNnNNNN", "NNNNNNN", ".NNNNN.", "..NNN.."], K, o, spiegel)
	if _doe.has("ijsneus"): _rij(img, z, "neus", [".iIi.", "iiiii", ".iii."], K, o, spiegel, Vector2i(1, -2))
	if not _plek.has("kussen"): for naam: String in ["lap_ver", "lap"]: _rij(img, z, naam, ["L...L", ".LLL."], K, o, spiegel)

func plaat(naam: String, rot: int) -> Art.Plaat:
	var plek: String = houding(naam).get("plek", "staat")
	var pl := super(naam, 0 if plek in VAST else rot)
	return pl if not plek in ["kruk", "krukken"] else Art.Plaat.new(pl.img, pl.dx, pl.dy + _laag(plek))

func _laag(plek: String) -> int: return roundi(LUCHT * MAAT * 2.0 * SY) if plek in ["kruk", "krukken"] else 0

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	_bouw(naam)
	var plek: String = p["plek"]
	var om := 1 if plek in VAST else -1
	for k: String in ["bek", "poot"]:
		if not _punt.has(k): continue
		var q := _naar(_punt[k], 0)
		var y := roundi(q.y) + _laag(plek)
		uit[k] = [[roundi(q.x), y], [roundi(q.x), y], [om * roundi(q.x), y], [om * roundi(q.x), y]]
	uit.erase("rug")
	return uit
