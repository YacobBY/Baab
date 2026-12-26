# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## De leeuw van het grote boek (verhaal 3): reusachtig, en heel zacht. Een gebreid vest, een strikje, een leesbrilletje laag op zijn neus, en kruimels in zijn manen.
## De kleuren en de krans van lokken komen van de leeuw van Leesspel. Hij loopt nergens: je ziet hem altijd recht van voren, en hij draait alleen zijn kop.
##
## Dit bestand is de leeuw achter zijn balie. (0, 0) = midden op de achterrand van het blad. Wat van hem achter die rand zit is al weg; zijn poten (en zijn kop, als hij slaapt)
## liggen op het blad. Op het grote boek slaapt hij net zo: dan is (0, 0) het midden van de achterrand van het boek. In de deur: leeuw@deur.gd. Alleen zijn ogen: leeuw@ogen.gd.
##
##   _stand()    waar kop, armen en lijf zijn in elke houding: hier verander je een houding
##   _manen()    de lokken;  _kop() oren, gezicht en snuit;  _vast() wat hij in zijn poot heeft;  _gezicht() ogen, neus, mond, bril en kruimels, in pixels
## Maten: x naar je toe, y omhoog vanaf het blad, z naar links op het beeld. Een maat is 2,1 beeldpunt breed en 1,5 hoog.
const Zet := preload("res://kern/dieren/_zet.gd")

const VEST := Color("#4E9CA0")
const VEST_D := Color("#34747D")
const HEMD := Color("#FBF4E6")
const STRIK := Color("#E8AE46")
const GOUD := Color("#F2B63A")             ## zijn ogen: die herken je in het donker
const PEN := Color("#C9584E")
const PAPIER := Color("#FFF9EA")
const RECHT := PI / 4.0                    ## zoveel gedraaid kijkt hij recht naar ons

const ACHTER_DE_RAND := ["lijf", "strik", "knoop"]      ## dit zit achter de balie: onder rij 0 is het weg

var _kant := 1.0                           ## 1 = hij kijkt naar rechts op het beeld, -1 = naar links
var _naam := ""
var _lijf := Transform3D(Basis(Vector3.UP, -RECHT), Vector3.ZERO)
var _gezien := {}                          ## wat er in een houding te zien is: praten en knipperen veranderen alleen pixels
var _verweg := false                       ## hij staat verder weg (leeuw@deur): dan zijn ook zijn neus en zijn bril kleiner

func gegevens() -> Dictionary:
	var eigen := {
		"slaaptA": {"oog": 3, "oor": "hang"}, "slaaptB": {"oog": 3, "oor": "hang", "mond": 5}, "hap1": {"mond": 1}, "hap2": {"oog": 1, "mond": 3},
		"sst": {"mond": 6}, "sst_praatA": {"mond": 6}, "sst_praatB": {"mond": 7},
		"wijs_praatA": {"mond": 3, "oor": "vooruit"}, "wijs_praatB": {"oor": "vooruit"}, "wijs_op": {"oor": "vooruit"}, "wijs_op_praatA": {"mond": 3, "oor": "vooruit"}, "wijs_op_praatB": {"oor": "vooruit"},
		"waaitA": {"mond": 6, "oog": 3, "oor": "plat"}, "waaitB": {"mond": 6, "oog": 3, "oor": "plat"},
		"schrijftA": {"oog": -1}, "schrijftB": {"oog": -1}, "schrijft_praatA": {"oog": -1, "mond": 3}, "schrijft_praatB": {"oog": -1},
		"gaaptA": {"mond": 4, "oog": 3, "oor": "hang"}, "gaaptB": {"mond": 5, "oog": 3, "oor": "hang"},
		"buigt": {}, "buigt_praatA": {"mond": 3}, "buigt_praatB": {}, "buigt_blij": {"oog": 1, "mond": 1, "oor": "perk"}, "buigt_blij_praatA": {"oog": 1, "mond": 3, "oor": "perk"}, "buigt_blij_praatB": {"oog": 1, "mond": 1, "oor": "perk"}, "tiktA": {}, "tiktB": {}, "pen": {}, "pen_praatA": {"mond": 3}, "pen_praatB": {},
		"om": {"oor": "perk"}, "duikt": {"oog": 4, "oor": "plat"}, "slaapt_oog": {"oog": 5}, "in_trommel": {"oog": -1}, "in_trommel_praatA": {"oog": -1, "mond": 3}, "in_trommel_praatB": {"oog": -1, "mond": 2},
		"ik": {"oor": "perk"}, "ik_praatA": {"mond": 3, "oor": "perk"}, "ik_praatB": {"oor": "perk"}, "denkt": {"oog": 6}, "denkt_praatA": {"oog": 6, "mond": 3}, "denkt_praatB": {"oog": 6},
		"bladertA": {"oog": -1}, "bladertB": {"oog": -1}, "geeft": {"mond": 1}, "geeft_praatA": {"mond": 3}, "geeft_praatB": {"mond": 1}, "dadelA": {"mond": 1}, "dadelB": {"oog": 1, "mond": 3},
		"geeft_dadel": {"mond": 1}, "geeft_dadel_praatA": {"mond": 3}, "geeft_dadel_praatB": {"mond": 1}, "reikt": {}, "reikt_koek": {"mond": 1}, "reikt_praatA": {"mond": 3}, "reikt_praatB": {},
		"sip_praatA": {"oog": 2, "oor": "hang", "mond": 5}, "sip_praatB": {"oog": 2, "oor": "hang", "mond": 2},
		"kaartje": {"mond": 1}, "kaartje_praatA": {"mond": 3}, "kaartje_praatB": {"mond": 1},
		"gooitA": {"mond": 1}, "gooitB": {"mond": 1, "oor": "perk"},
		"blij_praatA": {"oog": 1, "mond": 3, "oor": "perk"}, "blij_praatB": {"oog": 1, "mond": 1, "oor": "perk"},
	}
	return {
		"kleuren": {"b": Color("#F3C678"), "d": Color("#DDA557"), "e": Color("#F2AFA0"), "l": Color("#FFF1D8"), "t": Color("#FFF1D8"),
			"m": Color("#B9683F"), "m2": Color("#A2563A"), "m3": Color("#CC8150")},
		"loop": [1.0, 0.42, 1.0],
		"staat": "twee",
		"plek": "tuinhuis",
		"eigen": eigen,
		"alleen_voor": houdingen_van(eigen),
	}

## Wat hij kan. Lopen niet: vraagt iemand dat, dan staat hij gewoon.
const GEWOON := ["rust", "knipper", "kijk", "slaaptA", "slaaptB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "praatA", "praatB", "wijs", "wuifA", "wuifB", "hap1", "hap2"]

func houdingen_van(eigen: Dictionary) -> Array: return GEWOON + eigen.keys().filter(func(h: String) -> bool: return not h in GEWOON)
func houdingen() -> Array: return houdingen_van(geg.get("eigen", {}))

# ------------------------------------------------------------------ het beeld

func plaat(naam: String, rot: int) -> Art.Plaat:
	_kant = 1.0 if rot in [0, 1] else -1.0
	_naam = naam
	var sleutel := naam + str(_kant)
	if _kas[0] != sleutel:
		_kas[0] = ""
		_bouw(naam)
		_kas[0] = sleutel
	p = houding(naam)
	var vorm := str(_vorm.map(func(w: Dictionary) -> Array: return w.values()).hash()) + str(_vlek.hash())
	if not _gezien.has(vorm): _gezien[vorm] = _snij(_kijk(0))
	return _teken(_gezien[vorm], 0, false)

## Hoe elk nummer in z["gr"] heet: dezelfde volgorde als in _kijk van dier_rond.gd.
func _delen() -> Array:
	var uit: Array = []
	for v: Dictionary in _vorm: if not v["g"] in uit: uit.append(v["g"])
	return uit

## De balie zit ervoor: van zijn lijf blijft alleen over wat boven de rand uitsteekt. Duikt hij weg, dan geldt dat voor alles behalve zijn poten.
func _snij(z: Dictionary) -> Dictionary:
	var delen := _delen()
	for y in range(maxi(0, -int(z["y0"])), z["h"]):
		for x: int in z["b"]:
			var j: int = y * z["b"] + x
			if z["gr"][j] < 0: continue
			var deel: String = delen[z["gr"][j]]
			if _achter_de_rand(deel): z["gr"][j] = -1; z["t"][j] = -999.0
	return z

func _achter_de_rand(deel: String) -> bool:
	if _naam.begins_with("duikt"): return not deel.begins_with("poot")
	return deel in ACHTER_DE_RAND

func ankerpunten(naam: String) -> Dictionary:
	plaat(naam, 0)
	var uit := {}
	for k: String in ["bek", "poot", "oog", "oog_ver", "kaart"]:
		if not _punt.has(k): continue
		var q := _naar(_punt[k], 0)
		uit[k] = [[roundi(q.x), roundi(q.y)], [roundi(q.x), roundi(q.y)], [-roundi(q.x), roundi(q.y)], [-roundi(q.x), roundi(q.y)]]
	return uit

func model() -> void:
	var s := _stand()
	_romp(s)
	for i in 2: _arm(s, i)
	_kop(s)
	_vast(s)
	_wijs("rug", _lijf * Vector3(-8, 20, 0))
	for q: Vector3 in [Vector3(0, 66, -31), Vector3(0, 0, 31), Vector3(16, 0, 0)]: _ruim.append(_lijf * q)

# ------------------------------------------------------------------ houdingen

## Armen: [elleboog, hand, waar zijn tenen heen wijzen]; 0 is die rechts op het beeld, 1 die links. kop = het midden van zijn kop, knik = voorover, draai = opzij (+ = de kant die hij op kijkt),
## scheef = zijn kop schuin, wind = zijn manen waaien plat, pluis = hoe bol ze staan, zak = zoveel lager zit zijn lijf, rug = zo hoog komt zijn rug erachter uit, groter = zijn kop is dichterbij.
func _stand() -> Dictionary:
	var stam := _naam.trim_suffix("_praatA").trim_suffix("_praatB")
	var s := {"kop": Vector3(0, 40, 0), "vinger": 0, "knik": -0.46, "draai": 0.10, "scheef": 0.0, "wind": 0.0, "pluis": 1.0, "zak": 0.0, "rug": 0.0, "groter": 1.0,
		"arm": [[Vector3(0.0, 5.0, -15.4), Vector3(8.2, 2.8, -10.4), Vector3(1, 0, 0.22)], [Vector3(0.0, 5.0, 15.4), Vector3(8.2, 2.8, 10.4), Vector3(1, 0, -0.22)]]}
	match stam:
		"kijk": s["draai"] = 0.44; s["kop"] += Vector3(0, 0, -1.0)
		"praatA": s["kop"].y += 0.7; s["knik"] = -0.50
		"praatB": s["kop"].y -= 0.3
		"blijA", "blij": s["kop"].y += 1.0; s["scheef"] = 0.07; s["pluis"] = 1.02
		"blijB": s["scheef"] = -0.07; s["pluis"] = 1.02
		"sip": s["kop"].y -= 3.0; s["knik"] = -0.24; s["pluis"] = 0.96
		"schrikA", "schrikB":
			var hoog := stam == "schrikA"
			s["pluis"] = 1.10 if hoog else 1.05
			s["kop"].y += 2.2 if hoog else 0.8
			s["arm"] = [[Vector3(4, 11, -20), Vector3(10, 21 + int(hoog) * 2, -19), Vector3(0.5, 1, 0)], [Vector3(4, 11, 20), Vector3(10, 21 + int(hoog) * 2, 19), Vector3(0.5, 1, 0)]]
		"juichA": s["arm"] = [[Vector3(2, 18, -22), Vector3(3, 34, -23), Vector3(0.4, 1, -0.1)], [Vector3(2, 18, 22), Vector3(3, 34, 23), Vector3(0.4, 1, 0.1)]]; s["kop"].y += 1.4; s["pluis"] = 1.04
		"juichB": s["arm"] = [[Vector3(2, 17, -22), Vector3(4, 31, -25), Vector3(0.4, 1, -0.3)], [Vector3(2, 17, 22), Vector3(4, 31, 25), Vector3(0.4, 1, 0.3)]]; s["pluis"] = 1.02
		"wijs": s["arm"][0] = [Vector3(1, 21, -22), Vector3(6, 41.5, -31), Vector3(0.3, -0.05, -1)]; s["draai"] = 0.36      # over de koektrommel heen
		"wijs_op": s["arm"][0] = [Vector3(1, 21, -22), Vector3(3, 41, -25), Vector3(0.1, 1, -0.5)]; s["draai"] = 0.36; s["knik"] = -0.62
		"ik": s["arm"][1] = [Vector3(5, 9, 18.4), Vector3(9.6, 15.0, 7.6), Vector3(0.1, 0.35, -1)]; s["pluis"] = 1.02      # wie, ik? Zijn poot op zijn borst
		"denkt": s["arm"][1] = [Vector3(9, 14, 19), Vector3(16.0, 27.4, 6.6), Vector3(0.0, 1, -0.3)]; s["draai"] = 0.20; s["knik"] = -0.52; s["scheef"] = 0.06
		"geeft", "geeft_dadel": s["arm"][0] = [Vector3(8, 8, -16.6), Vector3(17.0, 7.0, -8.0), Vector3(1, 0.1, 0.1)]; s["knik"] = -0.36; s["draai"] = 0.0      # hier, voor jou
		"bladertA", "bladertB":                                                               # hij veegt een bladzijde om, zoals in het grote boek: van links naar rechts
			var ver := stam == "bladertB"
			s["arm"][0] = [Vector3(3, 15, -22), Vector3(12, 27, -30), Vector3(0.6, 0.1, -1)] if ver else [Vector3(9, 12, -19), Vector3(17, 21, -6), Vector3(0.8, 0.3, 0.8)]
			s["draai"] = 0.40 if ver else 0.26
			s["knik"] = -0.30
		"reikt", "reikt_koek": s["arm"][0] = [Vector3(1, 21, -21), Vector3(7, 38, -27.6), Vector3(0.4, -0.75, -0.5)]; s["draai"] = 0.40; s["knik"] = -0.40; s["scheef"] = -0.04      # naar de trommel
		"wuifA": s["arm"][0] = [Vector3(4, 14, -23), Vector3(6, 29, -23), Vector3(0.4, 1, 0.1)]
		"wuifB": s["arm"][0] = [Vector3(4, 14, -24), Vector3(6, 27, -31), Vector3(0.4, 1, -0.5)]
		"sst": s["arm"][1] = [Vector3(9, 15, 19), Vector3(16.4, 30.0, 6.6), Vector3(0.0, 1, -0.34)]; s["knik"] = -0.42; s["draai"] = 0.06; s["vinger"] = 1
		"waaitA", "waaitB":                                                       # een windvlaag van de kant die hij op kijkt
			s["wind"] = 1.0 if stam == "waaitA" else 0.86
			s["knik"] = -0.50
			s["draai"] = -0.06
			s["scheef"] = -0.13
			s["kop"] += Vector3(-1.0, 0.4, 2.4)
		"schrijftA", "schrijftB", "schrijft":
			s["knik"] = -0.12
			s["kop"] += Vector3(3.0, -3.0, 1.0)
			s["draai"] = -0.10
			s["arm"][1] = [Vector3(2.0, 6.4, 16.6), Vector3(5.6, 6.2, 10.4 if stam != "schrijftB" else 5.6), Vector3(1, -0.35, -0.5)]
			s["arm"][0] = [Vector3(0.0, 5.0, -15.4), Vector3(9.4, 2.8, -9.4), Vector3(1, 0, 0.45)]
		"pen": s["arm"][1] = [Vector3(5.0, 9.0, 19.0), Vector3(11.0, 18.0, 17.0), Vector3(0.5, 1, -0.3)]
		"gaaptA": s["knik"] = -0.78; s["kop"].y += 1.2; s["pluis"] = 1.03
		"gaaptB": s["knik"] = -0.62; s["arm"][1] = [Vector3(9, 15, 19), Vector3(16.6, 28.5, 5.6), Vector3(0.1, 1, -0.5)]
		"buigt", "buigt_blij", "tiktA", "tiktB":                                                      # tot zijn neus bijna tegen de jouwe zit
			s["kop"] = Vector3(12.6, 25.6, 0)
			s["knik"] = -0.34
			s["draai"] = 0.0
			s["groter"] = 1.10
			s["zak"] = 3.0
			s["rug"] = 1.0
			s["arm"] = [[Vector3(2.0, 5.4, -19.0), Vector3(8.4, 2.8, -17.4), Vector3(1, 0, 0.1)], [Vector3(2.0, 5.4, 19.0), Vector3(8.4, 2.8, 17.4), Vector3(1, 0, -0.1)]]
			if stam.begins_with("tikt"): s["arm"][1] = [Vector3(6.0, 6.4, 20.0), Vector3(17.0, 6.4 if stam == "tiktA" else 8.8, 14.6), Vector3(1, -0.6, -0.4)]
		"om": s["draai"] = 1.62; s["knik"] = -0.20; s["kop"] += Vector3(-2, 1, -1)
		"duikt":
			s["kop"] = Vector3(-1.0, 2.6, 0)
			s["zak"] = 30.0
			s["knik"] = -0.42
			s["arm"] = [[Vector3(-3, -3, -16), Vector3(1.4, 1.0, -15.0), Vector3(1, 0.1, 0)], [Vector3(-3, -3, 16), Vector3(1.4, 1.0, 15.0), Vector3(1, 0.1, 0)]]
		"in_trommel": s["kop"] = Vector3(7.0, 33.0, -9.0); s["knik"] = 0.06; s["draai"] = 0.40; s["arm"][0] = [Vector3(2, 7, -20), Vector3(9, 5.0, -21), Vector3(0.8, 0, -0.4)]
		"kaartje": s["arm"] = [[Vector3(5, 9, -19.0), Vector3(13.4, 12.6, -12.6), Vector3(0.4, 0.9, 0.5)], [Vector3(5, 9, 19.0), Vector3(13.4, 12.6, 12.6), Vector3(0.4, 0.9, -0.5)]]
		"gooitA": s["arm"][0] = [Vector3(2, 17, -22), Vector3(-1, 32, -22), Vector3(0.0, 1, 0.3)]; s["scheef"] = -0.06; s["draai"] = 0.34
		"gooitB": s["arm"][0] = [Vector3(6, 15, -23), Vector3(10, 25, -31), Vector3(0.4, 0.5, -1)]; s["scheef"] = 0.08; s["draai"] = 0.42; s["kop"] += Vector3(1.0, 0, -2.0)
		"hap1", "dadelA": s["arm"][1] = [Vector3(8, 12, 19), Vector3(15.4, 21, 8.0), Vector3(0.3, 1, -0.4)]; s["knik"] = -0.30
		"hap2", "dadelB": s["arm"][1] = [Vector3(9, 15, 19), Vector3(17, 30.5, 5.4), Vector3(0.2, 1, -0.4)]; s["knik"] = -0.40
		"slaaptA", "slaaptB", "slaapt_oog":
			var uit := stam == "slaaptB"
			s["kop"] = Vector3(7.6, 11.4 + (0.5 if uit else 0.0), 1.0)
			s["knik"] = -0.30
			s["draai"] = 0.10
			s["scheef"] = 0.34
			s["pluis"] = 0.98
			s["zak"] = 7.0
			s["rug"] = 1.10 if uit else 1.0
			s["arm"] = [[Vector3(2.0, 4.6, -22.0), Vector3(12.6, 2.8, -20.0), Vector3(1, 0, 0.2)], [Vector3(2.0, 4.6, 21.0), Vector3(12.0, 2.8, 21.0), Vector3(1, 0, -0.2)]]
	return s

## Kijkt hij de andere kant op, dan staat ook zijn arm aan de andere kant. Maar zijn pen houdt hij altijd in dezelfde poot.
func _om() -> float: return _kant if not (_naam.begins_with("schrijft") or _naam.begins_with("pen") or _naam.begins_with("tikt")) else 1.0
func _z(q: Vector3) -> Vector3: return _lijf * (q * Vector3(1, 1, _om()))

# ------------------------------------------------------------------ lijf en armen

func _romp(s: Dictionary) -> void:
	_T = _lijf
	var y: float = -s["zak"]
	_bol(Vector3(-7, 5 + y, 0), Vector3(9.5, 17, 15.0), VEST, "lijf")
	_staf(Vector3(-6, 15.0 + y, -9.0), Vector3(-6, 15.0 + y, 9.0), 6.6, 6.6, VEST, "lijf", 4.0)
	if s["rug"] > 0.0: _bol(Vector3(-13, 9.0, 0), Vector3(11, 12.5 * s["rug"], 17.0), VEST, "lijf", 4.0)
	_kleur(Vector3(3, 14 + y, 0), Vector3(9, 13, 4.4), HEMD, "lijf")
	for kant: float in [-1.0, 1.0]: _staf(Vector3(1.6, 20 + y, kant * 7.0), Vector3(3.6, 6 + y, kant * 2.2), 1.5, 1.4, VEST_D, "lijf", 0.6)      # de rand van het vest, langs het hemd
	for kant: float in [-1.0, 1.0]: _staf(Vector3(5.0, 14.2 + y, kant * 1.0), Vector3(4.4, 14.4 + y, kant * 4.8), 1.1, 2.5, STRIK, "strik")
	_bol(Vector3(5.6, 14.2 + y, 0), Vector3(1.6, 1.9, 1.7), STRIK.darkened(0.16), "knoop")
	for i in 3: _wijs("knoopje%d" % i, Vector3(3.4 - i * 0.4, 6.4 - i * 5.2 + y, 4.6 - i * 0.9))

func _arm(s: Dictionary, i: int) -> void:
	_T = Transform3D.IDENTITY
	var kant := -1.0 if i == 0 else 1.0
	var a: Array = s["arm"][i]
	var sch := _z(Vector3(-5, 14.0 - s["zak"], kant * 12.0))
	var el := _z(a[0])
	var hand := _z(a[1])
	var g := "arm%d" % i
	var r := (hand - el).normalized()
	_staf(sch, el, 5.4, 4.7, VEST, g)
	_staf(el, hand - r * 2.2, 4.7, 3.8, VEST, g, 0.5)
	_staf(hand - r * 2.4, hand - r * 1.0, 4.2, 4.2, VEST_D, g)
	var d := "poot%d" % i
	var naar := (_lijf.basis * ((a[2] as Vector3) * Vector3(1, 1, _om()))).normalized()
	_bol(hand + naar * 1.4, Vector3(4.2, 3.8, 4.2), C["b"], d)
	var dwars := naar.cross(Vector3(1, 1, 1).normalized()).normalized()                      # tenen naast elkaar, zoals je ze ziet
	for t: float in [-1.0, 0.0, 1.0]: _bol(hand + naar * (4.2 - absf(t) * 0.9) + dwars * t * 2.5, Vector3.ONE * 1.8, C["l"], d, 0.6)
	if i == 1: _wijs("poot", hand + naar * 2.0)
	if i == 1 and s["vinger"] == 1: _staf(hand + naar * 3.6, hand + naar * 9.6, 1.9, 1.7, C["b"], "vinger")      # een teen omhoog, voor zijn lippen

# ------------------------------------------------------------------ de kop

func _kop(s: Dictionary) -> void:
	var k: Vector3 = s["kop"]
	var t := Transform3D(Basis(Vector3.UP, -(RECHT - float(s["draai"]) * _om())) * Basis(Vector3.BACK, -float(s["knik"])) * Basis(Vector3.RIGHT, float(s["scheef"]) * _om()), _z(k))
	var sinds := Zet.merk(self)
	_manen(t, s)
	_T = t
	for kant: float in [-1.0, 1.0]:
		var m: Vector3 = {"perk": Vector3(1.0, 15.2, 9.4), "hang": Vector3(0.4, 10.6, 13.0), "plat": Vector3(-1.6, 11.4, 11.4), "vooruit": Vector3(2.4, 13.6, 10.0)}.get(p["oor"], Vector3(0.8, 13.4, 10.6))
		m.z = m.z * kant + float(s["wind"]) * 2.0 * _om()
		var g := "oor%d" % kant
		_bol(m, Vector3(1.8, 4.6, 4.2), C["b"], g)
		_kleur(m + Vector3(1.6, -0.3, 0), Vector3(1.9, 3.0, 2.7), C["e"], g)
	_bol(Vector3(0.0, 0, 0), Vector3(8.4, 11.4, 10.9), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(2.4, -4.4, kant * 5.4), Vector3(5.4, 5.6, 4.8), C["b"], "kop", 2.0)
	_bol(Vector3(5.6, 0.6, 0), Vector3(4.0, 5.4, 3.0), C["b"], "kop", 1.6)
	var kin: float = {1: 0.5, 3: 1.2, 4: 3.4, 5: 2.0, 6: -0.2}.get(int(p["mond"]), 0.0)
	_bol(Vector3(6.8, -7.9 - kin, 0), Vector3(3.2, 2.8, 3.6), C["l"], "kop", 0.6)
	for kant: float in [-1.0, 1.0]: _bol(Vector3(7.8, -5.0, kant * 2.8), Vector3(3.5, 3.4, 4.1), C["l"], "kop", 0.5)
	_wijs("neus", Vector3(11.4, -2.2, 0))
	_wijs("bek", Vector3(11.0, -6.6 - kin * 0.4, 0))
	_wijs("bril", Vector3(10.6, 0.2, 0))
	for kant: float in [-1.0, 1.0]:                                                        # altijd: oog = dat rechts op het beeld, oog_ver = dat links
		var ver := "" if kant < 0.0 else "_ver"
		_wijs("oog" + ver, Vector3(8.2, 4.2, kant * 5.1))
		_wijs("blos" + ver, Vector3(6.4, -4.2, kant * 8.2))
	_ruim.append(t * Vector3(0, 24, 0))
	_T = Transform3D.IDENTITY
	if s["groter"] != 1.0: Zet.om(self, Transform3D.IDENTITY, s["groter"], sinds, t.origin)

const KRUIMELS := {"kruim0": Vector3(3.4, 11.6, 11.4), "kruim1": Vector3(1.6, -9.6, 13.2), "kruim2": Vector3(1.6, -13.6, -8.4), "kruim3": Vector3(-1.0, 0.6, -14.6), "kruim4": Vector3(0.6, 15.8, -2.4), "kruim5": Vector3(-0.8, 4.2, 14.8)}

## De manen: een ronde bol erachter, en twee kransen van lokken eromheen. Met wind van opzij liggen ze plat, en wapperen ze allemaal dezelfde kant op.
func _manen(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var f: float = s["pluis"]
	var w: float = s["wind"]
	var lij := Vector3(-0.35, 0.16, _om()).normalized()                                    # waar de wind heen waait
	var plat := 0.0 if w == 0.0 else 1.0
	_bol(Vector3(-6.5, 0.4, plat * 2.6 * _om()), Vector3(7.4, lerpf(17.2 * f, 13.0, plat), lerpf(15.2 * f, 11.6, plat)), C["m2"], "manen")
	var kransen := [[-3.6, 10.6, 11.6, 15.6, 17.4, 5.0, 3.1, 13, 0.5, "m"], [0.2, 8.6, 9.6, 12.0, 13.4, 4.0, 2.6, 12, 0.0, "m3"]]
	if absf(s["draai"]) > 1.0: kransen += [[-8.0, 7.0, 7.6, 12.0, 13.2, 5.4, 3.4, 10, 0.25, "m3"], [-11.6, 3.0, 3.4, 6.6, 7.4, 5.0, 3.4, 7, 0.0, "m"], [-13.4, 0.0, 0.0, 1.6, 1.6, 4.4, 3.6, 3, 0.5, "m3"]]      # van achteren
	for krans: Array in kransen:
		for i: int in krans[7]:
			var a: float = TAU * (i + krans[8]) / krans[7]
			var b: float = a + 0.10
			var bol: float = 1.0 + 0.05 * sin(i * 2.4)
			var wortel := Vector3(krans[0], 0.4 + cos(a) * krans[2] * f, sin(a) * krans[1] * f)
			var punt := Vector3(krans[0] - 0.6, 0.4 + cos(b) * krans[4] * f * bol, sin(b) * krans[3] * f * bol)
			if w > 0.0:
				var op := (punt - wortel).normalized()
				var zij := op.dot(lij)                                                  # 1 = aan de kant waar het heen waait
				var golf := Vector3(0, sin(i * 1.9 + w * 9.0) * 1.7, 0)
				wortel = wortel.lerp(Vector3(krans[0] - 1.0, wortel.y, wortel.z), 1.0) - lij * maxf(0.0, -zij) * -2.4
				punt = wortel + op.lerp(lij, 0.62 + 0.24 * w).normalized() * (9.0 + 6.5 * maxf(0.0, zij)) * w + golf
				punt.x = minf(punt.x, krans[0])
			_staf(wortel, punt, krans[5] * (1.0 - 0.16 * plat), krans[6] * (1.0 - 0.36 * plat), C[krans[9]], "lok%d%s" % [i, krans[9]])
	if w == 0.0:
		_staf(Vector3(4.2, 12.4, 2.4), Vector3(7.4, 9.0, -1.8), 2.9, 1.6, C["m3"], "kuif")      # een kuifje op zijn voorhoofd
		_staf(Vector3(4.4, 12.6, -2.2), Vector3(7.0, 10.0, -4.6), 2.5, 1.3, C["m"], "kuif2")
	else:
		_staf(Vector3(4.4, 11.6, -3.0 * _om()), Vector3(4.0, 12.8, 4.6 * _om()), 2.6, 1.4, C["m3"], "kuif")
		_staf(Vector3(4.0, 11.8, 1.6 * _om()), Vector3(1.6, 13.4, 9.6 * _om()), 2.4, 1.1, C["m"], "kuif2")
	for naam: String in KRUIMELS: _wijs(naam, (KRUIMELS[naam] as Vector3) * Vector3(1, f, f))

# ------------------------------------------------------------------ wat hij vastheeft

func _vast(s: Dictionary) -> void:
	_T = _lijf
	var stam := _naam.trim_suffix("_praatA").trim_suffix("_praatB")
	var hand: Vector3 = (s["arm"][1][1] as Vector3) * Vector3(1, 1, _om())
	if stam.begins_with("schrijft"):
		_doos(Vector3(6.4, 0.2, 0.6), Vector3(4.4, 0.3, 9.4), PAPIER, "papier", 0.2)
		_pen(hand + Vector3(4.6, -5.4, -4.4), hand + Vector3(1.0, 9.6, 4.6))
	elif stam == "pen": _pen(hand + Vector3(4.6, 13.0, -4.4), hand + Vector3(4.6, -5.0, 3.4))
	elif stam.begins_with("tikt"): _pen(hand + Vector3(9.4, -3.4, -5.4), hand + Vector3(-2.6, 8.6, 4.0))
	elif stam == "kaartje":
		_doos(Vector3(14.6, 16.0, 0), Vector3(0.5, 6.0, 11.6), PAPIER, "kaart", 0.3, Vector3(0, 0, 0.42))
		_wijs("kaart", Vector3(15.2, 16.0, 0))
	elif stam == "gooitA":
		var ver: Vector3 = (s["arm"][0][1] as Vector3) * Vector3(1, 1, _om())
		_staf(ver + Vector3(2.0, 3.0, 0), ver + Vector3(2.0, 10.0, 0.4 * _om()), 2.1, 2.1, HEMD, "sok")
		_staf(ver + Vector3(2.0, 10.6, 0.4 * _om()), ver + Vector3(2.0, 12.0, 4.4 * _om()), 2.2, 2.0, PEN, "sok", 0.6)
		for h: float in [5.0, 8.0]: _kleur(ver + Vector3(2.0, h, 0), Vector3(6, 0.8, 6), PEN, "sok")
	elif stam in ["dadelA", "dadelB", "geeft_dadel"]:
		var dadel := hand + Vector3(2.6, 5.4, -2.0 * _om()) if stam != "geeft_dadel" else (s["arm"][0][1] as Vector3) * Vector3(1, 1, _om()) + Vector3(5.0, 3.4, 1.0 * _om())
		_staf(dadel + Vector3(0, -0.9, 1.0), dadel + Vector3(0, 0.9, -1.0), 1.9, 1.8, Color("#8A4B2C"), "koek")
		_kleur(dadel + Vector3(1.4, 1.2, -0.5), Vector3(1.2, 0.8, 0.8), Color("#C98A58"), "koek")
	elif stam in ["hap1", "hap2", "reikt_koek", "geeft"]:
		var koek := hand + Vector3(1.8, 6.4, -2.6 * _om())
		if not stam.begins_with("hap"): koek = (s["arm"][0][1] as Vector3) * Vector3(1, 1, _om()) + (Vector3(4.6, 4.0, 1.0 * _om()) if stam == "geeft" else Vector3(4.4, -5.4, -2.4 * _om()))
		_bol(koek, Vector3(1.5, 3.5, 3.2), Color("#D69A55"), "koek", 0.0, Vector3(0, 0, 0.5))
		for q: Vector3 in [Vector3(1.0, 1.4, -1.0), Vector3(1.0, -1.0, 1.0), Vector3(1.0, 0.9, 1.7), Vector3(1.0, -0.9, -1.3)]: _kleur(koek + q, Vector3(1.8, 0.7, 0.65), Color("#7A4A34"), "koek")

## Een pen: de punt, en het andere eind.
func _pen(punt: Vector3, eind: Vector3) -> void:
	var r := (eind - punt).normalized()
	_staf(punt, punt + r * 2.6, 0.35, 0.9, Color("#6B5560"), "punt")
	_staf(punt + r * 2.8, eind, 1.05, 0.95, PEN, "pen")

# ------------------------------------------------------------------ ogen, neus, mond, bril en kruimels, in pixels

const OGEN := {
	0: ["..ddddd..", ".dXXXXXd.", ".XiXXXiX.", "XiXXXooiX", "XiXXXooiX", "XiXXXXXiX", ".XiXXXiX.", "..XXXXX.."],
	-1: ["..ddddd..", ".ddddddd.", "ddddddddd", "dXXXXXXXd", "XiXXXooiX", "XiXXXXXiX", ".XiXXXiX.", "..XXXXX.."],
	1: [".........", ".........", "..XXXXX..", ".XX...XX.", "XX.....XX", "X.......X", ".........", "........."],
	2: ["..ddddd..", ".ddddddd.", "ddXXXXXdd", ".XiXXXiX.", "XiXXXooiX", "XiXoXXXiX", ".XiXXXiX.", "..XXXXX.."],
	3: [".........", ".........", ".........", ".........", "X.......X", "XX.....XX", ".XXXXXXX.", "........."],
	4: ["..XXXXX..", ".XiiiiiX.", "XiiiiiiiX", "XiiXXoiiX", "XiiXXXiiX", "XiiXXXiiX", "XiiiiiiiX", ".XiiiiiX.", "..XXXXX.."],
	6: ["..ddddd..", ".XXXXXXX.", "XiXXXXooX", "XiXXXXooX", "XiiXXXXiX", "XiiiiiiiX", ".XiiiiiX.", "..XXXXX.."],
	8: ["..ddddd..", ".dXXXXXd.", ".XiiiXXX.", "XiiiXXooX", "XiiiXXooX", "XiiiXXXXX", ".XiiiXXX.", "..XXXXX.."],
}
const MONDEN := {
	0: [".....m.....", "m...m.m...m", ".mmm...mmm."],
	1: [".....m.....", "m...m.m...m", ".mmmMMMmmm.", "...mTTTm...", "....mmm...."],
	2: ["....m....", "..mmmmm..", ".m.....m."],
	3: [".....m.....", ".mmmmmmmmm.", ".mMMMMMMMm.", "..mMTTTMm..", "...mTTTm...", "....mmm...."],
	4: ["....m....", "..mmmmm..", ".mMMMMMm.", "mMMMMMMMm", "mMMMMMMMm", "mMMMMMMMm", "mMMTTTMMm", ".mTTTTTm.", "..mmmmm.."],
	5: ["....m....", "..mmmmm..", ".mMMMMMm.", ".mMMMMMm.", ".mMTTTMm.", "..mTTTm..", "...mmm..."],
	6: [".mmmm.", "mMMMMm", "mMMMMm", "mMMMMm", ".mmmm."],
	7: ["..mm..", ".mMMm.", ".mMMm.", "..mm.."],
}
const NEUSJE := ["..nnNNN..", ".NnnNNNN.", ".NNNNNNN.", "..NNNNN..", "...NNN..."]
## Een halve maan voor elk oog, met een bruggetje over zijn neus: g = het glas (daar blijft zijn vacht onder te zien).
const BRIL := [".RRRRRRRRRRR...RRRRRRRRRRR.", "RRgggwwgggRRRRRRRgggwwgggRR", ".RggwwggggR.....RggwwggggR.", ".RggggggggR.....RggggggggR.", "..RggggggR.......RggggggR..", "...RRRRRR.........RRRRRR..."]
const NEUSJE_VER := [".nnNNN.", "NNNNNNN", ".NNNNN.", "..NNN.."]
const BRIL_VER := [".RRRRRRRRR...RRRRRRRRR.", "RRggwwgggRRRRRggwwgggRR", ".RgwwggggR...RgwwggggR.", "..RggggggR...RggggggR..", "...RRRRRR.....RRRRRR..."]
const KRUIMEL := [["kk", "kK"], ["kkk", ".kK"], ["kk", ".K"], [".k", "kK"], ["kk", ".K"], ["k", "K"]]

func _gezicht(img: Image, z: Dictionary, o: Vector2i, _spiegel: bool) -> void:
	var K := {"X": Color("#4F3A34"), "i": GOUD, "o": Color.WHITE, "w": Color.WHITE, "d": C["d"], "m": Color("#8E5445"), "M": MOND, "T": TONG, "N": Color("#8A5247"), "n": Color("#B98A7F"),
		"p": Color("#F0A98F"), "r": C["m2"], "k": Color("#FFE9BC"), "K": Color("#D9A25B"), "S": STRIK, "s": STRIK.darkened(0.30)}
	var oog := int(p["oog"])
	if oog == 0 and (_naam in ["kijk", "om"] or _naam.begins_with("wijs") or _naam.begins_with("reikt")): oog = 8
	for naam: String in ["oog", "oog_ver"]:
		var links := naam == "oog_ver"
		var rijen: Array = OGEN.get(oog if oog != 5 else 0 if links != (_kant < 0.0) else 3, OGEN[0])         # 5 = er gaat een oog open
		if oog in [6, 8] and _kant < 0.0: rijen = rijen.map(func(rij: String) -> String: return rij.reverse())
		_erop(img, z, naam, rijen, K, o, false)
		var hoger: int = {4: -8, 2: -6, 1: -6, 3: -4, -1: -6}.get(oog, -7)
		var wenk := [".rrrr..", "rrrrrr."] if oog != 2 and oog != 4 else ["....rrr", ".rrrrr."]
		_erop(img, z, naam, wenk if links else wenk.map(func(rij: String) -> String: return rij.reverse()), K, o, false, Vector2i(0, hoger))
	if oog != 4: for naam: String in ["blos", "blos_ver"]: _erop(img, z, naam, [".pppp.", "pppppp", ".pppp."], K, o, false)
	_erop(img, z, "bek", MONDEN.get(int(p["mond"]), MONDEN[0]), K, o, false, Vector2i(0, {4: 3, 5: 2, 3: 1, 1: 1}.get(int(p["mond"]), 0)))
	_erop(img, z, "neus", NEUSJE if not _verweg else NEUSJE_VER, K, o, false)
	_bril(img, z, o)
	var delen := _delen()
	for i in 3: _knoopje(img, z, "knoopje%d" % i, K, o, delen)
	for i in KRUIMEL.size(): _kruimel(img, z, "kruim%d" % i, KRUIMEL[i], K, o, delen)
	if _naam.begins_with("waait"):                                                            # en er waaien er een paar uit zijn manen
		for q: Array in [[-50, -86, 0], [-57, -62, 1], [-46, -40, 0], [-54, -31, 2], [-41, -99, 2]]:
			var naar := Vector2i(roundi((q[0] - (5 if _naam == "waaitB" else 0)) * _kant), q[1] - (2 if _naam == "waaitB" else 0)) - o
			for j in KRUIMEL[q[2]].size(): for i in (KRUIMEL[q[2]][j] as String).length():
				var hier := naar + Vector2i(i, j)
				if KRUIMEL[q[2]][j][i] != "." and Rect2i(Vector2i.ZERO, img.get_size()).has_point(hier) and img.get_pixelv(hier).a == 0.0: img.set_pixelv(hier, K[KRUIMEL[q[2]][j][i]])

## Een knoopje van zijn vest: alleen waar je het vest ziet, niet over een poot of een pen.
func _knoopje(img: Image, z: Dictionary, naam: String, K: Dictionary, o: Vector2i, delen: Array) -> void:
	var m := _pix(naam, z, o, false)
	for j in 3:
		for i in 3:
			var q := m + Vector2i(i - 1, j - 1)
			if q.x < 2 or q.y < 2 or q.x - 2 >= z["b"] or q.y - 2 >= z["h"]: continue
			var g: int = z["gr"][(q.y - 2) * z["b"] + q.x - 2]
			if g >= 0 and delen[g] == "lijf": img.set_pixelv(q, K[["SSs", "SsS", "sSs"][j][i]])

## Een kruimel: alleen op zijn manen, nooit op zijn oor of in de lucht.
func _kruimel(img: Image, z: Dictionary, naam: String, rijen: Array, K: Dictionary, o: Vector2i, delen: Array) -> void:
	var m := _pix(naam, z, o, false)
	for j in rijen.size():
		for i in (rijen[j] as String).length():
			var q := m + Vector2i(i, j)
			if rijen[j][i] == "." or q.x < 2 or q.y < 2 or q.x - 2 >= z["b"] or q.y - 2 >= z["h"]: continue
			var g: int = z["gr"][(q.y - 2) * z["b"] + q.x - 2]
			if g >= 0 and (str(delen[g]).begins_with("lok") or delen[g] == "manen"): img.set_pixelv(q, K[rijen[j][i]])

## De bril: door het glas zie je zijn vacht.
func _bril(img: Image, z: Dictionary, o: Vector2i) -> void:
	var m := _pix("bril", z, o, false)
	var diep := _naar(_punt["bril"], 0).z
	var bril := BRIL if not _verweg else BRIL_VER
	for j in bril.size():
		var rij: String = bril[j]
		for i in rij.length():
			if rij[i] == ".": continue
			var u := i - rij.length() / 2
			var q := m + Vector2i(u, j - bril.size() / 2 + roundi(u * _scheef()))
			if q.x < 2 or q.y < 2 or q.x - 2 >= z["b"] or q.y - 2 >= z["h"]: continue
			var w: int = (q.y - 2) * z["b"] + q.x - 2
			if z["gr"][w] < 0 or z["gr"][w] != z["kopgroep"] or z["t"][w] > diep + 1.0: continue
			img.set_pixelv(q, Color("#5B3B45") if rij[i] == "R" else img.get_pixelv(q).lerp(Color("#E8F6FA"), 0.85 if rij[i] == "w" else 0.42))

## Hoe schuin zijn bril op het beeld staat: net zo schuin als zijn ogen.
func _scheef() -> float:
	var a := _naar(_punt["oog_ver"], 0)
	var b := _naar(_punt["oog"], 0)
	return clampf((b.y - a.y) / maxf(b.x - a.x, 6.0), -0.6, 0.6)
