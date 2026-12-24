# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/muis_rond.gd"
## Stip, het maatje: een springmuis met grote oren, dikke billen en lange achterpoten, zoals een kangoeroe. Ze staat op haar tenen, met haar hakken omhoog. Aan haar lange
## staart zit een ronde stip, zoals het puntje onder Baa: daar heet ze naar, en die zie je in elke houding.
##   hupA hupB hupC hupD     een sprong: ze zet af, ze zweeft, haar poten komen naar voren, en ze landt. De stip komt er steeds achteraan
##   wipA wipB               een wipje op de plaats: door haar knieen, en op haar tenen
##   luistert                haar ene oor recht omhoog, en een poot achter het andere
##   telt (A en B)           hoog op haar tenen, met een pootje dat meetelt
##   plank_<houding>         zonder staart, voor op haar plank onder een bord: stip@plank. Haar staart hangt daar achter de plank langs naar beneden, en is een eigen plaat:
##                           plank_staart0 tot 4, van naar achteren gezwaaid tot naar voren (2 = hij hangt stil). Zo is haar stip nooit het puntje van een letter op dat bord.
##                           Ook als er een grote letter naast haar staat houdt ze haar staart zo achter haar rug (wereld.gd, _staart_vrij)
##
##   UITERLIJKEN    hoe ze eruitziet: haar kleuren, haar oren, de tekening op haar kop, en de stip
##   RUST en DOET   waar alles is in elke houding: hier verander je een houding
##   _been()        een achterpoot;  _staart() en STAARTEN haar staart, met de stip;  _oren() en _oor() haar oren;  _tekening() waar haar kop licht is;  _gezicht() ogen en neus

const KOEK := Color("#D9A468")

## HOE ZE ERUITZIET. Verander de letter, draai `./keur.sh dier stip`, en ze is het overal: haar portret (stip_portret.gd) leest dezelfde rij.
## Alleen kijken: `STIP=B ./keur.sh dier stip rust luistert`. Een ander proberen in het spel zelf: `STIP=B ./keur.sh dier stip`, en daarna weer zonder STIP, want in het spel
## zit wat er het laatst gebakken is. Welke dat is staat in beeld/dieren/stip.json, en test_stip.gd merkt het als dat niet deze letter is.
const UITERLIJK := "D"
##   vacht; oor: de rand en de achterkant van haar oren; binnen: de binnenkant; licht: haar buik, kin en wangen; poot; blos; neus
##   stip en rand   een lichte stip heeft een donkere rand. Een donkere (`om`) heeft een lichte omlijning in plaats van een donkere: op een lichte vloer zie je alleen de stip, en
##                  in het donker een ringetje
##   oren           lang en breed: de helft. uit: hoe ver opzij. zoom: hoe breed de rand is. vorm: ovaal, of blad (`smal`: hoe breed de top dan is). knak: een ervan valt om
##   gezicht        waar haar kop licht is. hartje: onder en naast haar ogen; bles: haar wangen, en een streep over haar neus; wangen
##   snuit          haar snuit en haar kin, als die nog lichter zijn dan de rest
##   wenkbrauw      een licht stipje boven elk oog; op haar portret doet dat mee met wat ze voelt. streep: een donkere, van haar voorhoofd over haar kop en haar rug
const UITERLIJKEN := {
	# cacaobruin met roomwit, ovale oren met een donkere rand, en een stip als pure chocola
	"A": {"vacht": "#A8785F", "oor": "#7B5140", "binnen": "#F6D3BF", "licht": "#FFF3E2", "poot": "#FBE3CC", "blos": "#F3A596", "neus": "#C8766C", "stip": "#52332B", "rand": "#FFF3E2", "om": true,
		"oren": {"vorm": "ovaal", "lang": 5.0, "breed": 3.8, "uit": 0.70, "zoom": 1.1}, "gezicht": "hartje", "wenkbrauw": true},
	# kaneel met een vleugje roze, oren als blaadjes, en een stip als een bes
	"B": {"vacht": "#C98778", "oor": "#A05F58", "binnen": "#F9BFC0", "licht": "#FFF1E4", "poot": "#FBDFD2", "blos": "#F69AA0", "neus": "#CF6E78", "stip": "#742F42", "rand": "#FFF1E4", "om": true,
		"oren": {"vorm": "blad", "lang": 5.0, "breed": 3.9, "uit": 0.85, "zoom": 1.1, "smal": 0.7}, "gezicht": "bles"},
	# grijspaars, met een streep over haar kop en haar rug, oren die opzij staan, en een stip als inkt
	"C": {"vacht": "#A191AE", "oor": "#7B6A90", "binnen": "#F6B9C4", "licht": "#FFF5EC", "poot": "#F3E4E6", "blos": "#F6AEB0", "neus": "#D98E9F", "stip": "#4F3E5E", "rand": "#FFF5EC", "om": true,
		"oren": {"vorm": "ovaal", "lang": 5.0, "breed": 3.7, "uit": 1.02, "zoom": 1.0}, "gezicht": "wangen", "streep": "#66557E"},
	# pruim met perzik, en een witte snuit. Een oor valt om; luistert ze, dan houdt ze het met haar poot omhoog. De stip is een lichtje, zo geel als haar doek
	"D": {"vacht": "#93657A", "oor": "#6B4558", "binnen": "#FFC9A8", "licht": "#FFE6CF", "snuit": "#FFF6EE", "poot": "#FFE0C6", "blos": "#F79C8E", "neus": "#C9707A", "stip": "#FFDD7A", "rand": "#4A2E3E",
		"oren": {"vorm": "ovaal", "lang": 4.9, "breed": 3.9, "uit": 0.66, "zoom": 1.1, "knak": true}, "gezicht": "hartje", "wenkbrauw": true},
}
static func welk() -> String: return OS.get_environment("STIP") if UITERLIJKEN.has(OS.get_environment("STIP")) else UITERLIJK

## heup [vooruit, omhoog]; schuin: het lijf voorover; zij: opzij; op: van de vloer; kop [vooruit, omhoog], knik, draai (erbij), scheef: van de kop; neig: haar oren achterover.
## arm: [elleboog x y z, hand x y z] vanaf de schouder, z = naar buiten.  been: [knie x y, hak x y, bal van de voet x y, tenen omhoog, naar buiten], vanaf de vloer onder haar.
## Dat geldt voor allebei; armv en armd, beenv en beend is alleen die ver weg of die dichtbij.  staart: een naam uit STAARTEN.  zwiep [x y z]: zo ver is de stip opzij.
const STAAT := [0.4, 5.2, -3.6, 3.8, 0.8, 0.9, 0.0, 0.0]         ## op haar tenen: zo staat ze altijd
const HOOG := [0.4, 6.0, -3.0, 5.0, 0.8, 0.9, 0.0, 0.0]          ## op het puntje van haar tenen
const LAAG := [1.4, 4.2, -3.8, 2.6, 0.8, 0.8, 0.0, 0.0]          ## door haar knieen
const RUST := {"heup": [-0.6, 7.1], "schuin": 0.08, "zij": 0.0, "op": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "neig": 0.30,
	"arm": [0.5, -1.3, 1.6, 2.0, -0.6, 1.5], "been": STAAT, "staart": "s", "zwiep": [0.0, 0.0, 0.0]}
const DOET := {
	"kijk": {"heup": [-0.6, 7.6], "been": HOOG, "knik": -0.10, "draai": -0.12, "scheef": 0.16, "kop": [0.4, 0.0], "armv": [1.6, 0.4, 1.8, 3.2, 2.2, 0.8], "zwiep": [-0.8, -0.8, 0.0]},
	"kwispelA": {"zij": 0.04, "scheef": 0.08, "zwiep": [-0.6, 0.6, 2.4]},
	"kwispelB": {"zij": -0.04, "scheef": -0.08, "op": 0.5, "zwiep": [0.8, -1.4, -1.2]},
	"praatA": {"knik": -0.10, "kop": [0.3, 0.3], "armv": [1.6, 0.0, 2.2, 4.2, 1.8, 3.2], "zwiep": [-0.3, 0.7, 0.0]},
	"praatB": {"knik": 0.04, "armv": [1.6, -0.8, 2.2, 4.2, -0.4, 2.8]},
	"wijs": {"schuin": 0.20, "knik": -0.04, "armv": [2.8, 0.0, 1.8, 7.4, 1.0, 2.8], "zwiep": [-1.0, 1.0, 0.0]},
	"wuifA": {"zij": 0.05, "scheef": 0.12, "knik": -0.05, "armv": [1.6, 1.4, 3.6, 2.8, 5.0, 6.0], "zwiep": [-0.6, -0.4, 0.0]},
	"wuifB": {"zij": 0.05, "scheef": 0.12, "knik": -0.05, "armv": [1.8, 0.8, 3.8, 3.4, 3.0, 7.0], "zwiep": [-1.0, -1.6, 0.0]},
	"blijA": {"knik": -0.12, "arm": [1.2, -0.6, 1.8, 2.2, 1.2, 1.8], "staart": "hoog", "zwiep": [0.0, -1.4, 0.0]},
	"blijB": {"knik": -0.16, "op": 1.6, "arm": [1.4, 0.0, 2.2, 2.8, 1.8, 2.8], "been": [0.4, 4.6, -3.0, 2.6, -0.6, -0.4, -0.7, 0.0], "staart": "hoog"},
	"juichA": {"knik": -0.20, "op": 4.0, "armv": [0.7, 1.4, 3.8, 0.9, 5.2, 7.8], "armd": [0.7, 1.8, 3.8, 0.9, 6.8, 7.6],
		"beenv": [2.0, 5.6, -1.0, 3.6, 2.8, 1.8, 0.3, 0.6], "beend": [0.6, 4.8, -3.6, 3.6, -2.4, 0.2, -0.7, 0.6], "staart": "hoog"},
	"juichB": {"heup": [-0.6, 6.2], "knik": -0.12, "zij": -0.05, "armv": [0.7, 1.0, 3.6, 1.2, 3.6, 7.0], "armd": [0.7, 1.4, 3.8, 1.2, 5.4, 6.8], "been": LAAG, "staart": "hoog", "zwiep": [0.0, -2.0, 0.0]},
	"schrikA": {"schuin": -0.06, "knik": -0.06, "op": 3.0, "armv": [0.6, 0.6, 3.2, 1.4, 2.8, 6.0], "armd": [0.6, 1.4, 3.6, 1.4, 6.4, 6.4],
		"beenv": [1.0, 4.8, -3.0, 3.6, -1.4, 0.4, -0.5, 1.2], "beend": [2.0, 5.4, -1.4, 3.8, 2.4, 1.6, 0.4, 1.2], "staart": "stijf"},
	"schrikB": {"schuin": -0.10, "arm": [1.6, -0.2, 1.2, 3.0, 1.8, 0.4], "beenv": [0.6, 5.0, -3.4, 4.0, 0.2, 0.8, 0.0, 0.8], "beend": [1.2, 5.0, -3.0, 4.0, 1.4, 0.8, 0.0, 0.8], "staart": "stijf"},
	"sip": {"heup": [-0.8, 5.6], "schuin": 0.20, "knik": 0.26, "kop": [0.3, -0.9], "arm": [0.5, -1.8, 0.6, 1.0, -3.4, 0.3], "been": LAAG, "staart": "laag"},
	"sjokA": {"heup": [-0.8, 5.4], "schuin": 0.24, "knik": 0.26, "kop": [0.4, -1.0], "arm": [0.5, -1.8, 0.6, 1.0, -3.4, 0.3],
		"beenv": [2.6, 4.0, -1.6, 2.6, 2.6, 0.8, 0.0, 0.0], "beend": [0.8, 4.0, -4.6, 3.0, -0.8, 0.8, 0.0, 0.0], "staart": "laag"},
	"sjokB": {"heup": [-0.8, 5.2], "schuin": 0.24, "knik": 0.26, "kop": [0.4, -1.2], "arm": [0.5, -1.8, 0.6, 1.0, -3.4, 0.3],
		"beenv": [0.8, 4.0, -4.6, 3.0, -0.8, 0.8, 0.0, 0.0], "beend": [2.6, 4.0, -1.6, 2.6, 2.6, 0.8, 0.0, 0.0], "staart": "laag"},
	"zit": {"heup": [-1.6, 4.6], "schuin": 0.02, "arm": [0.9, -1.4, 1.6, 2.4, -1.0, 1.4], "been": [1.8, 3.4, 0.4, 1.0, 4.6, 1.2, 0.8, 0.4], "staart": "zit"},
	"hap1": {"knik": 0.10, "arm": [1.8, -0.2, 1.2, 3.8, 1.0, -1.4]},
	"hap2": {"kop": [0.2, 0.3], "arm": [1.8, 0.2, 1.2, 3.8, 1.8, -1.4], "zwiep": [0.0, 1.0, 0.0]},
	# de sprong
	"hupA": {"heup": [0.6, 7.6], "schuin": 0.32, "knik": -0.06, "neig": 0.42, "arm": [-0.4, -1.4, 1.4, 0.4, -2.4, 1.2], "been": [0.8, 4.8, -2.6, 3.6, -2.0, 0.9, -0.4, 0.0], "staart": "na1"},
	"hupB": {"heup": [0.6, 7.6], "schuin": 0.32, "knik": -0.04, "neig": 0.46, "arm": [0.4, -1.4, 1.4, 1.8, -1.8, 1.0],
		"beenv": [-0.4, 4.4, -4.0, 2.2, -7.0, -0.6, -0.5, 0.0], "beend": [-0.6, 4.8, -4.6, 3.8, -8.4, 1.2, -0.5, 0.0], "staart": "na2"},
	"hupC": {"heup": [-0.4, 7.2], "schuin": 0.14, "knik": 0.02, "neig": 0.22, "arm": [1.0, -0.8, 1.6, 2.8, 0.0, 1.4],
		"beenv": [2.4, 5.8, 1.0, 3.4, 5.2, 2.2, 0.4, 0.0], "beend": [2.2, 5.4, 0.6, 3.0, 4.8, 1.7, 0.4, 0.0], "staart": "na3"},
	"hupD": {"heup": [-0.6, 5.4], "schuin": 0.24, "knik": 0.06, "neig": 0.26, "been": LAAG, "staart": "na4"},
	"wipA": {"heup": [-0.7, 5.9], "schuin": 0.16, "been": LAAG, "zwiep": [0.0, 1.6, 0.0]},
	"wipB": {"heup": [-0.5, 7.8], "schuin": 0.04, "knik": -0.06, "arm": [0.6, -1.0, 1.8, 1.8, -0.8, 2.0], "been": HOOG, "zwiep": [0.0, -2.2, 0.0]},
	# luisteren en tellen
	"luistert": {"heup": [-0.6, 7.4], "knik": -0.04, "scheef": 0.13, "draai": -0.04, "armd": [-1.6, 3.2, 5.8, -3.4, 8.6, 6.9], "been": HOOG, "staart": "opzij"},
	"teltA": {"heup": [-0.5, 7.9], "schuin": 0.06, "knik": -0.10, "scheef": -0.05, "armv": [2.0, 1.6, 3.2, 3.8, 5.6, 5.4], "been": HOOG, "staart": "hoog", "zwiep": [0.0, -1.0, 0.0]},
	"teltB": {"heup": [-0.5, 7.5], "schuin": 0.08, "knik": 0.05, "scheef": 0.05, "armv": [1.8, 0.4, 3.2, 3.6, 2.4, 6.0], "been": HOOG, "staart": "hoog", "zwiep": [0.4, -2.4, 0.0]},
}
## Lopen is springen. Wie niet weet dat zij vier beeldjes heeft (hupA tot hupD) krijgt er drie: ze gaat omhoog, ze komt neer, en ze gaat weer omhoog.
const LOOPT := {"loopA": "hupB", "loopM": "hupC", "loopB": "hupA"}

## De staart, vanaf haar heup, zoals je hem van voren ziet: van haar billen tot de stip. Van achteren komt hij aan dezelfde kant omhoog (`_staart`). De stip blijft vrij van haar
## oren: die staan ver opzij.
const STAARTEN := {
	"s": [Vector3(-2.6, -1.2, 0), Vector3(-5.2, -4.8, 1.0), Vector3(-8.2, -6.0, 2.4), Vector3(-10.0, -4.4, 3.4), Vector3(-9.3, -1.2, 3.8)],
	"hoog": [Vector3(-2.6, -2.0, 0), Vector3(-5.8, -4.2, 0.8), Vector3(-10.2, -4.0, 2.2), Vector3(-13.0, -0.6, 3.6), Vector3(-14.2, 3.2, 4.4)],
	"stijf": [Vector3(-2.6, -2.0, 0), Vector3(-6.0, -3.4, 1.0), Vector3(-9.8, -2.4, 2.4), Vector3(-13.0, 0.0, 3.8), Vector3(-15.8, 2.6, 5.0)],
	"opzij": [Vector3(-2.6, -1.6, 0), Vector3(-5.0, -4.6, 1.2), Vector3(-8.0, -6.0, 3.0), Vector3(-10.8, -5.2, 4.4), Vector3(-11.6, -2.4, 4.8)],
	"laag": [Vector3(-2.6, -1.8, 0), Vector3(-4.4, -5.0, 3.4), Vector3(-5.4, -9.0, 5.8), Vector3(-7.4, -9.0, 7.8), Vector3(-9.4, -9.0, 8.2)],
	"zit": [Vector3(-2.6, -2.0, 0.6), Vector3(-3.8, -9.0, 3.8), Vector3(-5.8, -9.0, 6.4), Vector3(-8.0, -3.4, 7.8), Vector3(-7.8, 0.2, 7.6)],
	"na1": [Vector3(-2.6, -1.2, 0), Vector3(-6.2, -4.4, 0.8), Vector3(-10.0, -6.8, 2.0), Vector3(-13.4, -6.4, 3.0), Vector3(-16.2, -4.4, 3.6)],
	"na2": [Vector3(-2.6, -0.8, 0), Vector3(-6.4, -0.6, 0.8), Vector3(-10.4, -1.0, 1.8), Vector3(-13.6, -2.8, 2.8), Vector3(-15.6, -5.6, 3.4)],
	"na3": [Vector3(-2.6, -0.8, 0), Vector3(-6.6, -1.2, 0.8), Vector3(-10.4, 0.2, 2.0), Vector3(-13.0, 3.0, 3.2), Vector3(-14.4, 6.6, 4.0)],
	"na4": [Vector3(-2.6, -0.8, 0), Vector3(-6.0, -2.0, 1.0), Vector3(-9.2, 0.2, 2.4), Vector3(-11.4, 4.0, 3.8), Vector3(-13.8, 6.4, 4.8)],
}
const OP_DE_VLOER := ["laag", "zit"]
## Wat ze op haar plank doet, en hoe haar staart daar hangt: van haar heup, een eind onder haar voeten door. Zwaait hij, dan zwaait de stip het verst.
const OP_DE_PLANK := ["rust", "knipper", "wijs", "luistert", "hupA", "hupB", "hupC", "hupD", "wipA", "wipB", "kijk", "praatA", "praatB", "blijA", "blijB", "juichA", "juichB"]
const OP_DE_RUG := ["rust", "wijs", "luistert", "wipA", "wipB", "kijk", "blijA", "blijB", "juichA", "juichB"]      ## en deze ook van achteren: zo staat ze te kijken als het kind in de lucht schrijft
## Hij is zo lang dat de stip ook midden in een sprong niet boven de plank uitkomt (test_stip_letters.gd).
const HANGT := [Vector3(-2.6, -1.4, 0), Vector3(-5.4, -4.6, 0.8), Vector3(-6.2, -11.0, 1.2), Vector3(-5.8, -18.4, 1.4), Vector3(-4.6, -25.6, 1.4)]
const ZWAAI := [-7.0, -3.4, 0.0, 3.0, 6.0]
const ONDER_DE_VLOER := 26.0           ## onder de vloer tekent dier_rond.gd niets: zoveel hoger wordt hij getekend, en daarna weer teruggezet
const OREN_OP := ["kijk", "luistert", "schrikA", "schrikB", "juichA", "hupB", "hupC"]      ## valt een van haar oren om (`knak`), dan staat het hier toch rechtop: ze let op, of ze is in de lucht
const GEBAAR := ["wijs", "kijk", "praatA", "praatB", "wuifA", "wuifB", "teltA", "teltB"]

var U := {}                                   ## hoe ze eruitziet: een rij uit UITERLIJKEN

func gegevens() -> Dictionary:
	U = UITERLIJKEN[welk()]
	var kl := {}
	for k: String in U: if U[k] is String and (U[k] as String).begins_with("#"): kl[k] = Color(U[k])
	kl.merge({"b": kl["vacht"], "d": kl["oor"], "e": kl["binnen"], "l": kl["licht"], "t": kl["poot"]})
	var eigen := {
		"hupA": {}, "hupB": {}, "hupC": {"oor": "perk"}, "hupD": {}, "wipA": {}, "wipB": {"oor": "perk"},
		"luistert": {"oor": "recht"}, "teltA": {"oor": "perk", "mond": 1}, "teltB": {"oor": "perk"},
		"hap1": {"oor": "vooruit", "oog": -1}, "hap2": {"oor": "perk", "oog": 1, "mond": 1},
	}
	for h: String in ["kwispelA", "kwispelB", "sjokA", "sjokB"]: eigen[h] = Gasten.POSE_EXTRA[h]      # dragen, sjouwen en aan de vloer ruiken doet ze in het verhaal nooit
	var ook := {"telt": "teltA", "wip": "wipA"}
	for h: String in OP_DE_PLANK:
		eigen["plank_" + h] = eigen.get(h, Gasten.pose_van(h))
		ook["stip@plank/" + h] = "plank_" + h
	for h: String in ["praat", "blij", "juich"]: ook["stip@plank/" + h] = "plank_%sA" % h
	for i in ZWAAI.size():
		eigen["plank_staart%d" % i] = {}
		ook["stip@plank/staart%d" % i] = "plank_staart%d" % i
	return {"kleuren": kl, "loop": [1.45, 0.93, 12.0], "ogen": "groot", "staat": "twee", "huid": kl["vacht"], "eigen": eigen, "ook": ook, "rol": {"uiterlijk": welk(), "stip": U["stip"], "rand": U["rand"]},
		"alleen_voor": eigen.keys().filter(func(h: String) -> bool: return h.begins_with("plank_") and not h.trim_prefix("plank_") in OP_DE_RUG),
		"kleding": [["halsdoek", {"kl": Kostuum.GEEL}]]}      # alleen voor haar portret; hier tekent _sjaal() hem

func houding(naam: String) -> Dictionary: return super(naam).merged({"naam": naam})

func _begin(naam: String) -> Dictionary:
	var kaal := naam.trim_prefix("plank_")
	var s := RUST.merged(DOET.get(LOOPT.get(kaal, kaal), {}), true)
	if kaal != naam: s["staart"] = "geen"
	for k: String in ["armv", "armd", "beenv", "beend"]: if not s.has(k): s[k] = s[k.left(-1)]
	if achter and naam in GEBAAR: s.merge({"armv": s["armd"], "armd": s["armv"]}, true)      # de arm die beweegt is altijd aan de kant waar haar staart niet is
	return s

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	if p["naam"].begins_with("plank_staart"): _alleen_de_staart(ZWAAI[int(p["naam"])])
	else: super()

## De staart zoals hij van de plank hangt, zonder haar: in het spel zit die er achter. (Ogen en een kop horen erbij, voor het bakken: die zitten in de stip en zie je niet.)
func _alleen_de_staart(zwaai: float) -> void:
	var l: Array = HANGT.duplicate()
	for i in l.size():
		var f := float(i) / (l.size() - 1)
		l[i] = Vector3(RUST["heup"][0], RUST["heup"][1] + ONDER_DE_VLOER, 0) + l[i] + Vector3(zwaai * f * f, minf(zwaai, 0.0) * f * f * 0.25, -zwaai * f * f * 0.4)
	_met_stip(l)
	_bol(l[-1], Vector3.ONE * 0.1, C["b"], "kop")
	for punt: String in ["oog", "oog_ver", "bek", "rug"]: _wijs(punt, l[-1])

func _staat() -> void:
	var s := doet
	var heup := Vector3(s["heup"][0], s["heup"][1] + s["op"], 0)
	for i in 2: _been(i, heup)
	_staart(heup)
	var LIJF := _stelsel(heup, float(s["schuin"]), 0.0, s["zij"])
	_T = LIJF
	_romp()
	_sjaal(Vector3(0.6, 2.4, 0))
	var midden := Vector3.ZERO                    # tussen haar handen
	for kant: float in [-1.0, 1.0]:
		var a: Array = s["armv" if kant < 0.0 else "armd"]
		var schouder := Vector3(0.7, 0.9, kant * 2.3)
		_arm(schouder, _v(a, 0, kant), _v(a, 3, kant), "arm%d" % kant)
		midden += (schouder + _v(a, 3, kant)) * 0.5
	if p["naam"] in ["hap1", "hap2"]: _bol(midden + Vector3(0.7, 0.4, 0), Vector3(1.0, 1.5 if p["naam"] == "hap1" else 1.1, 1.5), KOEK, "koek")
	_wijs("rug", Vector3(-3.0, 2.6, 0))
	_wijs("bek", Vector3(4.6, -1.0, 0))           # wat ze draagt houdt ze in haar pootjes
	_kop(_kopstand(LIJF * Vector3(0.6 + s["kop"][0], 6.6 + s["kop"][1], 0)))
	_T = LIJF

## Hoe haar kop knikt en draait staat in STIL en DOE in muis_rond.gd; in een houding die daar niet is zegt DOET het. Hij schuift alleen hele beeldpunten op: dan is haar gezicht overal
## even scherp. En hij blijft recht, hoe schuin haar lijf ook staat.
func _kopstand(waar: Vector3) -> Transform3D:
	var naam: String = p["naam"].trim_prefix("plank_")
	var m := STIL.merged(DOE.get(naam, {}) if not LOOPT.has(naam) else {}, true)
	if not DOE.has(naam) or LOOPT.has(naam): for k: String in ["knik", "draai", "scheef"]: m[k] = doet[k]
	var t := _stelsel(Vector3(m["heup"][0], m["heup"][1] + m["op"], 0), m["schuin"], 0.0, m["zij"]) \
		* _stelsel(Vector3(0.5 + m["kop"][0], 9.8 + m["kop"][1], 0), m["knik"], (0.52 + m["draai"]) * (1.0 if not achter else -1.0), m["scheef"] - m["zij"])
	var af := waar - t.origin
	var x := roundf(af.x * SX) / SX
	t.origin += Vector3(x, (x - roundf((af.x - 2.0 * af.y) * SY) / SY) * 0.5, 0)
	return t

func _romp() -> void:
	_bol(Vector3(0.6, -1.4, 0), Vector3(3.4, 3.2, 3.1), C["b"], "lijf")
	_bol(Vector3(0.6, 1.2, 0), Vector3(2.5, 2.5, 2.6), C["b"], "lijf", 2.0)
	_kleur(Vector3(3.6, -2.0, 0.3), Vector3(3.0, 4.2, 2.8), C["l"], "lijf")
	if U.has("streep"): _kleur(Vector3(-4.0, 0, 0), Vector3(4.0, 9.0, 1.1), C["streep"], "lijf")

## Een achterpoot: een dikke bil, de knie naar voren, de hak omhoog naar achteren, en dan een lange lichte voet op zijn tenen.
func _been(i: int, heup: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var kant := -1.0 if i == 0 else 1.0
	var q: Array = doet["beenv"] if i == 0 else doet["beend"]
	var op := Vector3(0, doet["op"], 0)
	var uit := float(q[7])
	var g := "been%d" % int(kant)
	var bil := heup + Vector3(-0.6, -0.4, kant * 2.2)
	var knie := op + Vector3(q[0], q[1], kant * (2.8 + uit * 0.4))
	var hak := op + Vector3(q[2], q[3], kant * (2.5 + uit * 0.6))
	if achter and i == 0 and doet["op"] + q[5] < 1.1: hak = Vector3(hak.x + 0.4, minf(hak.y - 0.8, 2.4), hak.z - 0.4)      # van achteren: lager, dan zie je ook haar andere voet
	var bal := op + Vector3(q[4], q[5], kant * (2.4 + uit))
	_bol(bil, Vector3(2.4, 2.5, 1.6), C["b"], g)
	_staf(bil, knie, 1.7, 1.1, C["b"], g, 0.8)
	var enkel := hak.lerp(bal, 0.3) if not achter else hak      # van voren loopt haar vacht door tot over haar hak
	_staf(knie, hak, 1.0, 0.75 if not achter else 0.5, C["b"], g, 0.4)
	_staf(hak, enkel, 0.75, 0.8, C["b"], g, 0.0)
	_staf(enkel, bal, 0.8, 0.85, C["poot"], g, 0.0)
	_T = _stelsel(bal, -float(q[6]), 0.12 * kant)
	_bol(Vector3(0.7, 0, 0), Vector3(1.9, 0.85, 1.25), C["poot"], g)
	_T = Transform3D.IDENTITY

func _staart(heup: Vector3) -> void:
	var naam: String = doet["staart"]
	if naam == "geen": return
	var l: Array = STAARTEN[naam].duplicate()
	var n := l.size() - 1
	for i in l.size():
		var f := float(i) / n
		var q: Vector3 = heup + l[i] + _v(doet["zwiep"]) * f * f
		if achter: q = Vector3(q.x, q.y - (0.0 if naam in OP_DE_VLOER else (q.x + q.z) * lerpf(0.4, 1.0, smoothstep(0.0, 0.6, f))), -q.z)      # hij begint laag op haar rug, en loopt dan net als van voren
		l[i] = Vector3(q.x, maxf(q.y, 0.6 if i < n else 2.4), q.z)      # de stip ligt op de vloer, en zakt er niet door
	_met_stip(l, 1.25 if naam == "stijf" else 1.0)

## De staart door de punten van `l`, met aan het eind de stip. Die is op het plaatje in elke houding precies even rond, elf beeldpunten breed met zijn omlijning erbij; alleen als
## ze schrikt is hij groter.
func _met_stip(l: Array, maat := 1.0) -> void:
	_T = Transform3D.IDENTITY
	var m := _op_een_beeldpunt(l[-1])
	l[-1] = m
	var n := l.size() - 1
	var vorig: Vector3 = l[0]
	for i in 14:
		var t := (i + 1) / 14.0 * n
		var a := mini(int(t), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], t - a)
		_staf(vorig, w, 0.5, 0.5, C["b"], "staart", 0.2)
		if w.distance_to(m) < 2.2 * maat: break             # hij houdt op waar de stip begint, anders loopt hij eroverheen
		vorig = w
	_wijs("stip", m)
	var rond := Vector3(1.0, 1.155, 1.0) * maat          # een bol is op het plaatje iets breder dan hoog
	_bol(m, rond * 2.12, C["stip"] if U.get("om", false) else C["rand"], "stip", 0.0, _kijklijn())
	if not U.get("om", false): _kleur(m, Vector3(9.0, rond.y * 1.65, rond.z * 1.65), C["stip"], "stip", _kijklijn())

## De draaiing die x laat wijzen waar de kijker staat: wat zo ligt is op het plaatje rond.
func _kijklijn() -> Vector3:
	var x := Vector3(-1.0 if achter else 1.0, 1.0, 1.0).normalized()
	var z := x.cross(Vector3.UP).normalized()
	return Basis(x, z.cross(x), z).get_euler()

## Schuift een punt zo ver op dat het op het plaatje midden op een beeldpunt valt: dan is de stip in elke houding even rond.
func _op_een_beeldpunt(m: Vector3) -> Vector3:
	var kant := -1.0 if achter else 1.0
	var px := Vector2((m.x - m.z * kant) * SX, (m.x * kant + m.z - 2.0 * m.y) * SY)
	var af := (px.floor() + Vector2(0.5, 0.5) - px) / Vector2(SX, SY)
	return m + Vector3(af.x, (af.x * kant - af.y) * 0.5, 0)

func _arm(s: Vector3, e: Vector3, h: Vector3, g: String) -> void:
	e += s
	h += s
	_staf(s, e, 0.95, 0.8, C["b"], g)
	_staf(e, h, 0.8, 0.7, C["b"], g, 0.4)
	_bol(h, Vector3(0.95, 0.95, 0.95), C["poot"], g)

func _sjaal(m: Vector3) -> void:
	_bol(m, Vector3(3.6, 1.5, 3.9), GEEL, "sjaal", 0.0, Vector3(0, 0, -0.12))
	_blad(m + Vector3(2.9, -1.0, 0), Vector3(0.22, -1, 0), Vector3(0, 0, 1), Vector3(2.2, 2.5, 0.7), GEEL, "sjaal", 0.8)
	if achter:
		for kant: float in [-1.0, 1.0]: _blad(m + Vector3(-3.3, -1.0, kant * 1.1), Vector3(-0.3, -1, kant * 0.5), Vector3(0, 0, 1), Vector3(1.7, 0.9, 0.5), GEEL, "sjaal", 0.4)

# -------------------------------------------------------------------------------- de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3.ZERO, Vector3(4.9, 4.5, 5.4), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.4, -1.6, kant * 2.6), Vector3(3.2, 2.5, 3.0), C["b"], "kop", 1.2)
	_bol(Vector3(4.0, -1.9, 0), Vector3(1.9, 1.5, 2.2), C.get("snuit", C["l"]), "kop", 0.6)
	if p["mond"] == 3: _bol(Vector3(3.6, -3.0, 0), Vector3(1.7, 1.2, 1.7), C.get("snuit", C["l"]), "kop", 0.6)
	_tekening()
	for q in [[0.9, 0.9, 0.35], [0.1, -0.7, -0.5]]: _blad(Vector3(q[0], 5.2, q[1]), Vector3(-0.35, 1, q[2]), Vector3(0, 0, 1), Vector3(1.9, 0.9, 0.7), C["b"], "kuif")
	_oren()
	_wijs("neus", Vector3(5.8, -1.0, 0))
	_wijs("mond", Vector3(5.5, -2.5, 0))
	_wijs("oog_ver", Vector3(4.3, 0.9, -2.7 if int(p["oog"]) != 4 else -2.2))
	_wijs("oog", Vector3(4.3, 0.9, 2.7))
	_wijs("blos_ver", Vector3(3.6, -1.5, -4.0))
	_wijs("blos", Vector3(3.6, -1.5, 4.0))

## Waar haar gezicht licht is.
func _tekening() -> void:
	for kant: float in [-1.0, 1.0]:
		match U["gezicht"]:
			"hartje":
				_kleur(Vector3(4.0, -0.5, kant * 2.7), Vector3(3.4, 3.2, 2.45), C["l"], "kop")
				_kleur(Vector3(3.6, -2.6, kant * 2.4), Vector3(3.4, 2.1, 2.9), C["l"], "kop")
			"bles":
				_kleur(Vector3(3.6, -2.2, kant * 3.2), Vector3(3.4, 2.5, 2.9), C["l"], "kop")
				_kleur(Vector3(4.0, 2.4, 0), Vector3(3.0, 3.4, 0.75), C["l"], "kop")
			"wangen": _kleur(Vector3(3.8, -2.0, kant * 3.4), Vector3(3.4, 3.3, 2.9), C["l"], "kop")
	if U.has("streep"):
		_kleur(Vector3(-0.8, 4.4, 0), Vector3(6.5, 4.0, 1.0), C["streep"], "kop")
		_kleur(Vector3(-5.0, 0, 0), Vector3(5.0, 6.0, 1.1), C["streep"], "kop")
		_kleur(Vector3(0, 6, 0), Vector3(9, 9, 1.4), C["streep"], "kuif")

func _oren() -> void:
	var o: Dictionary = U["oren"]
	for kant: float in [-1.0, 1.0]:
		var uit: float = o["uit"]
		var lang: float = o["lang"]
		var neig := float(doet["neig"])
		var naam: String = p["naam"].trim_prefix("plank_")
		var om: bool = o.get("knak", false) and kant > 0.0 and p["oor"] != "hang" and not LOOPT.get(naam, naam) in OREN_OP
		match p["oor"]:
			"perk": uit -= 0.14
			"vooruit": neig = 0.05
			"hang": uit = 1.95
			"recht": uit = 0.62 if kant > 0.0 else 0.10          # de ene recht omhoog, en achter de andere zit haar poot
		if int(p["oog"]) == 4: uit += 0.12
		if achter: neig = -0.30
		var hoek := Vector3(kant * uit, 0, neig)
		_oor(Vector3(-0.6, 2.7, kant * 3.3), hoek, kant, om)

## Een oor, vanaf zijn wortel. `om`: het valt halverwege naar voren.
func _oor(wortel: Vector3, hoek: Vector3, kant: float, om: bool) -> void:
	var o: Dictionary = U["oren"]
	var g := "oor%d" % kant
	var naar := Basis.from_euler(hoek)
	var lang: float = o["lang"]
	var breed: float = o["breed"]
	var zoom: float = o["zoom"]
	var m := wortel + naar * Vector3(0, lang * 0.86, 0)
	if om:
		_bol(m - naar * Vector3(0, lang * 0.22, 0), Vector3(0.95, lang * 0.78, breed), C["oor"], g, 0.0, hoek)
		_kleur(m + naar * Vector3(1.0, -lang * 0.26, 0), Vector3(1.0, lang * 0.78 - zoom, breed - zoom), C["binnen"], g, hoek)
		var langs := naar * Vector3(0.55, -0.83, kant * 0.15)
		_blad(m + naar * Vector3(0.4, lang * 0.44, 0) + langs * lang * 0.27, langs, naar * Vector3(0, 0, 1), Vector3(lang * 0.36, breed * 0.86, 0.7), (C["oor"] as Color).lerp(C["b"], 0.5), "om")
	elif o["vorm"] == "blad":
		var smal: float = breed * float(o["smal"])
		_bol(m - naar * Vector3(0, lang * 0.18, 0), Vector3(0.95, lang * 0.82, breed), C["oor"], g, 0.0, hoek)
		_bol(m + naar * Vector3(0, lang * 0.40, 0), Vector3(0.9, lang * 0.60, smal), C["oor"], g, 1.8, hoek)
		_kleur(m + naar * Vector3(1.0, -lang * 0.20, 0), Vector3(1.0, lang * 0.82 - zoom, breed - zoom), C["binnen"], g, hoek)
		_kleur(m + naar * Vector3(1.0, lang * 0.34, 0), Vector3(1.0, lang * 0.60 - zoom, smal - zoom), C["binnen"], g, hoek)
	else:
		_bol(m, Vector3(0.95, lang, breed), C["oor"], g, 0.0, hoek)
		_kleur(m + naar * Vector3(1.0, -0.25, 0), Vector3(1.0, lang - zoom, breed - zoom), C["binnen"], g, hoek)

## Ze slaapt opgerold, met haar staart om zich heen en de stip bij haar neus.
func _ligt() -> void:
	var adem := 0.5 if p.get("adem", 0) else 0.0
	_T = _stelsel(Vector3(-2.4, 0, 0))
	_bol(Vector3(-1.4, 3.6 + adem * 0.5, 0), Vector3(4.5, 3.9 + adem, 4.3), C["b"], "lijf")
	_wijs("rug", Vector3(-1, 6, 0))
	_wijs("bek", Vector3(8, 2, 0))
	_bol(Vector3(1.4, 3.0, 0), Vector3(1.5, 3.4, 4.8), GEEL, "sjaal")
	_bol(Vector3(-2.0, 2.6 + adem * 0.3, 3.0), Vector3(3.0, 2.6, 1.8), C["b"], "been1")
	_bol(Vector3(1.6, 0.9, 4.6), Vector3(2.6, 0.8, 1.2), C["poot"], "voet")
	var l: Array = [Vector3(-7.2, 1.2, 1.0), Vector3(-7.4, 0.9, 5.0), Vector3(-3.0, 0.9, 7.6), Vector3(2.4, 0.9, 8.4), Vector3(6.4, 1.7, 7.4)]
	_met_stip(l)
	_T = Transform3D.IDENTITY
	_kop(_stelsel(Vector3(2.6, 4.6 + adem * 0.3, 0), 0.24, 0.52 if not achter else -0.52, 0.10))

# ------------------------------------------------------------- het gezicht, in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if p["naam"].begins_with("plank_staart"): return
	var K := {"n": C["neus"], "N": (C["neus"] as Color).darkened(0.16), "m": MOND, "t": TONG, "w": Color("#FFFDF6"), "l": (C["neus"] as Color).lerp(Color("#5E4650"), 0.55), "p": C["blos"], "s": C["l"]}
	_ogen_erop(img, z, o, spiegel)
	_erop(img, z, "blos", ["ppp", "ppp"], K, o, spiegel)
	_erop(img, z, "blos_ver", ["pp", "pp"], K, o, spiegel)
	if U.get("wenkbrauw", false):
		_erop(img, z, "oog", ["ss"], K, o, spiegel, Vector2i(0, -5))
		_erop(img, z, "oog_ver", ["ss"], K, o, spiegel, Vector2i(0, -5))
	_erop(img, z, "neus", ["nnn", ".N."], K, o, spiegel)
	_erop(img, z, "mond", {1: ["mwwm", ".tt."], 2: [".ll.", "l..l"], 3: ["mwwm", "mttm", ".tt."], 4: [".mm.", "mmmm", "mttm", ".tt."]}.get(int(p["mond"]) if int(p["oog"]) != 4 else 4, ["l..l", ".ll."]), K, o, spiegel)

## Waar haar stip is in elke houding, in kunstpixels vanaf haar voet: het spel laat hem daar glinsteren, en de proeven kijken of hij van de letters af blijft. Komt in stip.json, bij `anker`.
var _bij_de_stip := {}
func ankerpunten(naam: String) -> Dictionary: return {"stip": _bij_de_stip[naam]} if _bij_de_stip.has(naam) else {}

## De omlijning is overal donker. Is haar stip donker, dan is die eromheen licht: zo zie je hem ook in het donker.
func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	if not _punt.has("stip"): return pl
	var q := _naar(_punt["stip"], zicht)
	var m := Vector2(-q.x if spiegel else q.x, q.y)
	if p["naam"].begins_with("plank_staart"):
		pl.dy += roundi(ONDER_DE_VLOER * 2.0 * SY)
		m.y += roundi(ONDER_DE_VLOER * 2.0 * SY)
	var kant := [[0, 3], [1, 2]][zicht][int(spiegel)] as int
	var hier: Array = _bij_de_stip.get_or_add(p["naam"], [null, null, null, null])
	hier[kant] = [floori(m.x), floori(m.y)]
	if not U.get("om", false): return pl
	m -= Vector2(pl.dx, pl.dy)
	var om := {}
	for l: float in [1.0, 0.6, 0.2, 0.0, -0.5, -1.0]: om[Art._donker(Art.rgb(_toon(C["stip"], l)), Art.P_OMLIJN)] = true
	for y in pl.img.get_height():
		for x in pl.img.get_width():
			if Vector2(x + 0.5, y + 0.5).distance_to(m) > 8.0: continue
			var k: Color = pl.img.get_pixel(x, y)
			if k.a > 0.5 and om.has(Art.rgb(k)): pl.img.set_pixel(x, y, C["rand"])
	return pl
