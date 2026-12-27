# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/_letterdier.gd"
## Sabir de slak (verhaal 7), klein leven zonder stem: hij zegt alleen "s", dik. Van opzij, op de rand van een richel, is hij de letter Saad: zijn huisje op de steen, zijn lijf diep over de rand, en links komt
## zijn kop weer omhoog. Met een lichtje boven zijn huisje is hij Daad. Hij draait nooit om, en kruipt nooit in beeld.
## (0, 0) = de rand van de richel, op de bovenkant: rechts daarvan rust zijn huisje (24 breed), links en eronder hangt hij vrij (26 opzij, 16 omlaag). De richel tekent de plek.
##   rust (A en B: hij wiegt)   knipper   kijkA kijkB  eerst met zijn ene oog, dan met het andere;  krult  tevreden, met krullen in zijn voelsprieten
##   in1 in2           zijn voelsprieten trekken in, een voor een;  letter  zonder ogen: voor als de letter met ogen op hem ligt (anders kijken er vier)
##   lichtje           Daad: er brandt een lichtje boven zijn huisje;  lichtje_letter  zo ook, zonder ogen;  drup  alleen het lichtje
##   zit (A en B)      gewoon bovenop iets plats, zonder over een rand te hangen: 30 breed. (0, 0) = midden onder hem. Zo is hij geen letter;  zit_in2  met zijn voelsprieten in
## Waar Saad ligt staat in de .json bij `rollen` als `letter`, en Daad (met zijn lichtje) als `letter_daad`: [links, boven, breed, hoog] vanaf (0, 0).
const OM := [-1.2, 87.8, 246.0, -72.9]
const OM_L := [-1.2, 124.9, 246.0, -72.9]
const PUNT := [161.0, 109.0]
const HUIS := Color("#E8925A")
const HUIS_L := Color("#F9C58C")
const HUIS_D := Color("#B8613F")
const LIJF := Color("#F0D79C")
const LIJF_D := Color("#D2AE73")
const ZOOL := Color("#FBEBC4")

func _init() -> void:
	groot = 1.0
	schaal = 0.2
	nul = Vector2(127, 0)

func gegevens() -> Dictionary:
	var g := {"kleuren": {"b": LIJF, "d": LIJF_D, "e": HUIS, "l": ZOOL}, "loop": [1.0, 0.4, 1.0], "staat": "twee", "plek": "kade", "rol": {"letter": vak(OM), "letter_daad": vak(OM_L)}}
	g["eigen"] = {"rust": {}, "rustB": {"wieg": 1.0}, "wiegA": {"wieg": -1.6}, "wiegB": {"wieg": 1.6, "oog": 1}, "knipper": {"oog": 3}, "kijkA": {"blik": -1}, "kijkB": {"blik": 1}, "krult": {"oog": 1, "krul": 1}, "in1": {"uit": [0.25, 1.0]}, "in2": {"uit": [0.2, 0.2], "oog": 3}, "letter": {"oog": 9},
		"lichtje": {"licht": 1}, "lichtje_knipper": {"licht": 1, "oog": 3}, "lichtje_letter": {"licht": 1, "oog": 9}, "drup": {"licht": 1, "alleen": 1},
		"zitA": {"plat": 1}, "zitB": {"plat": 1, "wieg": 1.4}, "zit_knipper": {"plat": 1, "oog": 3}, "zit_in2": {"plat": 1, "uit": [0.2, 0.2], "oog": 3}}
	g["ook"] = {"wieg": "wiegA", "kijk": "kijkA", "zit": "zitA", "blijA": "wiegA", "blijB": "wiegB", "rustA": "rust"}
	return g

func model() -> void:
	_T = Transform3D.IDENTITY
	var plat: bool = p.get("plat", 0)
	_punten({"drup": [PUNT[0], PUNT[1], 40], "rug": [190, 90], "bek": [30, -18, 40]})
	_ruim.assign([_q(PUNT[0], 140), _q(-20, 90)])
	if p.get("alleen", 0):
		Zet.zonder_kop(self)
		return
	var w: float = p.get("wieg", 0.0)
	# zijn huisje: rond, met een spiraal
	_ei(195, 48, 50, 45, 6, HUIS, "huis", 0.0, 0.18)
	_buis([[158, 14, 8, 8], [190, 10, 8, 8], [222, 18, 8, 8], [240, 36, 5, 8]], HUIS_D, "huis", 1.4)
	var spiraal: Array = []
	for i in 27:
		var a := -2.5 + i * 0.52
		var r := 41.0 - i * 1.44
		spiraal.append(Vector2(196 + cos(a) * r * 1.04, 46 + sin(a) * r * 0.96))
	for i in 26:
		var a: Vector2 = spiraal[i]
		var b: Vector2 = spiraal[i + 1]
		_tint((a.x + b.x) * 0.5, (a.y + b.y) * 0.5, a.distance_to(b) * 0.62, 3.2, HUIS_D, "huis", (b - a).angle())
		var m := Vector2(196, 46)
		var l := (a + b) * 0.5
		l = l + (l - m).normalized() * -7.0
		if i < 20: _tint(l.x, l.y, a.distance_to(b) * 0.6, 3.4, HUIS_L, "huis", (b - a).angle())
	var kop := Vector2(24, 12)
	if plat:                                                    # gewoon op zijn voet, met zijn kop links
		_buis([[236, 4, 5, 2], [200, 4, 9, 2], [160, 4, 10, 2], [134, 6, 11, 3], [118, 16, 12, 4], [110, 32, 11, 4]], LIJF, "lijf", 0.9)
		kop = Vector2(108, 42)
	else:
		# zijn lijf: onder zijn huisje uit, met een bobbel over de rand, diep omlaag, en weer omhoog
		_buis([[238, 14, 5, 2], [206, 8, 9, 2], [168, 8, 11, 2], [140, 13, 13, 3], [121, 21, 15, 4], [118, 2, 13, 4], [120, -20, 13, 4], [108, -43, 15, 4], [82, -57, 17, 4], [52, -59, 17, 4], [25, -48, 16, 4], [13, -26, 14, 4], [16, -4, 13, 4], [24, 12, 14, 5]], LIJF, "lijf", 0.9)
		_ei(114, 33, 9, 12, 4, LIJF, "lijf", 2.4)
		_buis([[104, -12, 4, 9], [103, -30, 5, 9], [84, -43, 6, 10], [56, -46, 6, 10], [33, -38, 5, 9], [26, -22, 4, 9]], ZOOL, "zool", 0.8)
		for q: Array in [[118, -44, 3.4], [96, -62, 4.0], [66, -69, 4.0], [36, -62, 3.6], [10, -42, 3.4]]: _tint(q[0], q[1], q[2], q[2], LIJF_D, "lijf")
	_ei(kop.x, kop.y, 17, 16, 6, LIJF, "kop")
	_punten({"wang": [kop.x + 9, kop.y - 5, 40], "mond": [kop.x - 5, kop.y - 5, 40]})
	var uit: Array = p.get("uit", [1.0, 1.0])
	for i in 2:                                                  # zijn voelsprieten, met zijn ogen erbovenop
		var l: float = uit[i]
		var van := kop + Vector2(-7.0 + i * 15.0, 12)
		var top := van + Vector2(-9.0 + i * 15.0 + w * 5.0, 32.0 + i * 4.0) * l
		if p.get("krul", 0): _buis([[van.x, van.y, 4.4, 6], [top.x - 2, top.y - 6, 3.8, 6], [top.x - 13, top.y, 3.6, 6], [top.x - 15, top.y - 13, 3.6, 6], [top.x - 7, top.y - 14, 4.4, 6]], LIJF, "spriet%d" % i, 0.4)
		else:
			_buis([[van.x, van.y, 4.6, 6], [(van.x + top.x) * 0.5 - 2.0 + w, (van.y + top.y) * 0.5, 3.8, 6], [top.x, top.y, 4.0, 6]], LIJF, "spriet%d" % i, 0.4)
			_ei(top.x, top.y, 7.6, 7.6, 8, Color("#FFFDF6"), "bol%d" % i)
		_punten({"oog%d" % i: [top.x, top.y, 40]})
	_wijs("oog", _punt["oog1"])
	_wijs("oog_ver", _punt["oog0"])

const K := {"X": Color("#4A3534"), "o": Color.WHITE, "r": Color("#F2A08A"), "m": Color("#9A6A4C"), "s": Color("#FFD250"), "S": Color("#FFF3BE"), "t": Color("#E0A02C")}
func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if not p.get("alleen", 0):
		var oog := int(p["oog"])
		_erop(img, z, "wang", ["rr", "rr"], K, o, spiegel, Vector2i.ZERO, true)
		_erop(img, z, "mond", ["m..m", ".mm."], K, o, spiegel, Vector2i.ZERO, true)
		var uit: Array = p.get("uit", [1.0, 1.0])
		for i in 2:
			if oog == 9 or p.get("krul", 0): continue
			var dicht: bool = oog in [1, 3] or uit[i] < 0.5 or int(p.get("blik", 0)) == (1 if i == 0 else -1)
			_erop(img, z, "oog%d" % i, ["XXX"] if dicht else ["Xo", "XX"], K, o, spiegel, Vector2i.ZERO, true)
	if p.get("licht", 0): _erop(img, z, "drup", ["...t...", ".tsSst.", ".sSSSs.", "tsSSSst", ".sSSSs.", ".tsSst.", "...t..."], K, o, spiegel, Vector2i.ZERO, true)

func plaat(naam: String, rot: int) -> Art.Plaat:
	var pl := super(naam, rot)
	if houding(naam).get("plat", 0):                              # midden onder hem
		pl.dx = -pl.img.get_width() / 2
		pl.dy = -pl.img.get_height() + 1
	return pl
