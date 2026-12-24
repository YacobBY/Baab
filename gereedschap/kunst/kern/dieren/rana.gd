# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/poes_rond.gd"
## Rana, de dochter van Baba: een klein vlug poesje met een rode strik bij haar oor. Ze heeft zijn kop, zijn strepen en bijna zijn kleur, maar ze loopt op vier
## poten, haar kop is groot voor haar lijf, en ze staat nooit lang stil.
##   springt     een grote sprong, helemaal gestrekt
##   glijdt      zittend van een leuning, met haar poten in de lucht
##   duikt       met haar kop vooruit de kussens in
##   gaapt       ze zit, en gaapt heel groot
##   kwispel     (A en B) haar staart gaat heen en weer: dat doet ze ook uit zichzelf, als ze even niets te doen heeft
##   schud       (A en B) ze schudt het water uit haar vacht. Alleen in verhaal 2: bij Rana in een tweede vel (rana2.gd), bij haar zusjes gewoon in dat van hen
const Zet := preload("res://kern/dieren/_zet.gd")

const STRIK := Color("#E2574F")
const KUSSEN := Color("#F3A9BA")
const SCHUDT := {"oor": "hang", "mond": 1, "oog": 1}
const WATER := Color("#A4DAE8")
const KOP := 1.16                  ## zoveel keer groter dan de kop van een poes die uitgegroeid is

var strik := STRIK                 ## de kleur van de strik: haar zusjes hebben een andere

func _init() -> void:
	groot = 0.74
	trek = ["blos"]

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#F3BA80"), "d": Color("#DB9759"), "e": Color("#F7C6B8"), "l": Color("#FFF3E2")},
		"loop": [1.5, 0.30, 2.6],
		"staat": "twee",
		"eigen": {
			"springt": {"oor": "vooruit", "mond": 3, "oog": 0, "staart": "r"},
			"glijdt": {"oor": "vooruit", "mond": 3, "oog": 1},
			"duikt": {"oor": "vooruit", "mond": 1, "oog": 1},
			"gaapt": {"zit": 1, "oor": "vooruit", "mond": 3, "oog": 3},
			"kwispelA": Gasten.POSE_EXTRA["kwispelA"], "kwispelB": Gasten.POSE_EXTRA["kwispelB"],
		},
		"los": {"oren": {"oor": "perk"}, "kopje": {"oor": "perk", "mond": 1, "oog": 1}, "staartje": {}, "staartje_om": {}, "droomt": {"lig": 1, "oog": 3, "oor": "hang"}, "droomt_adem": {"lig": 1, "oog": 3, "oor": "hang", "adem": 1},
			"bed": {}, "bed_knipper": {"oog": 3}, "bed_praat": {"oor": "perk", "mond": 3}, "bed_nat": {"oor": "hang", "oog": 1, "mond": 3},      # voor onderdelen/figuren2.gd: tussen de bloemen ...
			"raam": {}, "raam_knipper": {"oog": 3}, "raam_praat": {"oor": "perk", "mond": 3}, "raam_slaap": {"oog": 2}, "raam_droom": {"oog": 3, "oor": "hang"}, "raam_slaap_praat": {"oog": 2, "mond": 3}},      # ... en in een raam
	}

func model() -> void:
	var naam := str(p["naam"])
	if naam.begins_with("staartje"):              # alleen haar staart
		S = _stand()
		_staart(S["staart"], 1.6)
		Zet.zonder_kop(self)
		return
	super()
	if naam in ["oren", "kopje"] or naam.begins_with("bed") or naam.begins_with("raam"): Zet.om(self, Transform3D(Basis(Vector3.UP, 0.34 - PI / 4.0), Vector3.ZERO))      # recht van voren
	elif naam.begins_with("droomt"): _kussen()
	elif naam.begins_with("schud"): _druppels(1.0 if naam == "schudA" else -1.0)

## Druppels die alle kanten op vliegen, van voren en van achteren gezien nooit voor haar gezicht langs: dan lijken het tranen.
func _druppels(k: float) -> void:
	_T = Transform3D.IDENTITY
	for i in 30:
		var hoek := i * TAU * 0.38 + (0.0 if k > 0.0 else 0.5)
		var ver := 13.0 + 7.0 * absf(sin(i * 2.3 + k))
		var q := Vector3(cos(hoek) * ver, 13.0 + 11.0 * sin(i * 1.7 + k * 0.8), sin(hoek) * ver)
		var vrij := true
		for v: Vector3 in [q, Vector3(q.z, q.y, -q.x)]:
			var x := v.x - v.z
			var y := (v.x + v.z) * 0.5 - v.y
			if absf(x - 1.0) < 17.0 and y > -31.0 and y < 3.0: vrij = false
		if vrij: _bol(q, Vector3(0.8, 1.2, 0.8), WATER, "druppel%d" % i)

## Ze ligt op een groot kussen, voor in de hut.
func _kussen() -> void:
	Zet.om(self, Transform3D(Basis.IDENTITY, Vector3(0, 2.7, 0)))
	_T = Transform3D(Basis.IDENTITY, Vector3(1.4, 1.5, 1.4))
	_bol(Vector3.ZERO, Vector3(16.4, 2.5, 13.8), KUSSEN, "kussen")
	_kleur(Vector3(0, -0.4, 0), Vector3(30, 0.5, 30), KUSSEN.darkened(0.16), "kussen")
	_T = Transform3D.IDENTITY

func _stand() -> Dictionary:
	var s := super()
	if str(p["naam"]).begins_with("raam"):                      # haar poten over de vensterbank, onder haar kin
		s["poot"][2] = Vector3(12.6, 11.4, -6.4)
		s["poot"][3] = Vector3(9.4, 11.4, 4.8)
		s["knie"][2] = Vector3(8.6, 11.6, -5.6)
		s["knie"][3] = Vector3(7.0, 11.6, 4.4)
		s["los"] = [2, 3]
	match str(p["naam"]):
		"kijk":                                                 # nieuwsgierig, met haar kop scheef
			s["scheef"] = 0.17
			s["draai"] = -0.05 if p["achter"] else 0.50
		"gaapt": s.merge({"knik": -0.24, "scheef": 0.06}, true)
		"schudA", "schudB":                                     # breed op haar pootjes, haar kop de ene kant op en haar staart de andere
			var k := 1.0 if p["naam"] == "schudA" else -1.0
			s["scheef"] = 0.34 * k
			s["knik"] = 0.10
			s["kop"] += Vector3(-0.4, -1.4, 1.5 * k)
			for i in 4: s["poot"][i].z *= 1.5
			s["staart"] = [Vector3(-9.4, 11.0, 0), Vector3(-12.4, 11.8, -1.6 * k), Vector3(-14.4, 14.4, -4.4 * k), Vector3(-14.0, 18.0, -6.6 * k), Vector3(-16.0, 20.6, -8.6 * k)]
		"hap1", "hap2": s["kop"] += Vector3(0.4, 1.0 if p["naam"] == "hap1" else 2.6, 0)      # haar kop is groter: anders zakt haar kin door de vloer
		"kopje":                                                # haar poten naast haar kop, op wat er voor haar ligt
			s["poot"][2] = Vector3(9.8, 9.6, -7.4)
			s["poot"][3] = Vector3(14.0, 9.6, -1.6) + Vector3(-7.4, 0, 7.4)
			s["knie"][2] = Vector3(7.0, 9.0, -6.0)
			s["knie"][3] = Vector3(6.0, 9.0, 5.0)
			s["los"] = [2, 3]
		"staartje", "staartje_om":                              # uit de mand: van (0, 0, 0) omhoog
			var k := 1.0 if str(p["naam"]) == "staartje" else -1.0
			s["staart"] = [Vector3(0, -1.0, 0), Vector3(-0.6 * k, 4.6, 0.6 * k), Vector3(-1.8 * k, 9.4, 1.8 * k), Vector3(0.4 * k, 14.0, -0.4 * k), Vector3(3.2 * k, 17.6, -3.2 * k)]
		"springt":
			s["heup"] = Vector3(-6.0, 11.0, 0)
			s["borst"] = Vector3(4.2, 13.6, 0)
			s["kop"] = Vector3(8.4, 20.2, 0)
			s["knik"] = -0.10
			s["poot"] = {0: Vector3(-14.4, 8.0, -2.8), 1: Vector3(-13.6, 6.6, 3.0), 2: Vector3(14.4, 13.6, -3.4), 3: Vector3(13.6, 12.0, 3.2)}
			s["knie"] = {0: Vector3(-10.4, 8.6, -2.8), 1: Vector3(-9.8, 7.6, 3.0), 2: Vector3(9.4, 11.6, -3.2), 3: Vector3(8.8, 10.4, 3.0)}
			s["los"] = [0, 1, 2, 3]
			s["staart"] = [Vector3(-9.0, 12.6, 0), Vector3(-12.4, 14.6, 0), Vector3(-15.0, 18.4, 0), Vector3(-18.6, 20.6, 0), Vector3(-21.6, 19.6, 0)]
		"glijdt":
			_zittend(s)
			s["soort"] = "op"
			s["heup"] = Vector3(-3.4, 4.8, 0)
			s["borst"] = Vector3(-3.0, 11.8, 0)
			s["kop"] = Vector3(-1.2, 19.4, 0)
			s["knik"] = -0.10
			s["poot"] = {0: Vector3(7.6, 5.4, -4.0), 1: Vector3(8.0, 4.6, 4.0), 2: Vector3(0.2, 20.0, -9.8), 3: Vector3(-0.4, 19.6, 10.0)}
			s["knie"] = {0: Vector3(2.2, 5.0, -3.6), 1: Vector3(2.4, 4.6, 3.8), 2: Vector3(-0.8, 14.0, -7.4), 3: Vector3(-1.0, 13.8, 7.4)}
			s["los"] = [0, 1, 2, 3]
			s["staart"] = [Vector3(-6.4, 4.6, 0), Vector3(-10.0, 5.6, 0.4), Vector3(-12.4, 9.4, 1.0), Vector3(-12.8, 14.0, 1.0), Vector3(-15.4, 17.0, 1.4)]
		"duikt":
			s["heup"] = Vector3(-4.6, 17.0, 0)
			s["borst"] = Vector3(3.4, 10.4, 0)
			s["kop"] = Vector3(7.4, 9.4, 0)
			s["knik"] = 0.55
			s["poot"] = {0: Vector3(-12.8, 21.6, -3.6), 1: Vector3(-12.0, 19.8, 3.8), 2: Vector3(13.4, 2.6, -3.6), 3: Vector3(12.6, 1.6, 3.4)}
			s["knie"] = {0: Vector3(-8.6, 18.4, -3.2), 1: Vector3(-8.0, 17.0, 3.4), 2: Vector3(8.6, 5.4, -3.6), 3: Vector3(8.0, 4.6, 3.4)}
			s["los"] = [0, 1, 2, 3]
			s["staart"] = [Vector3(-7.0, 19.6, 0), Vector3(-8.0, 23.4, 0), Vector3(-6.6, 27.4, 0.4), Vector3(-8.2, 31.0, 0.8), Vector3(-11.0, 33.2, 0.8)]
	return s

func _strepen(soort: String) -> void:
	super(soort)
	if soort == "lig" or p["naam"] == "duikt":               # opgerold of schuin omlaag schampen de strepen haar rug: dan moeten ze er ruimer omheen
		for i in range(_vlek.size() - 3, _vlek.size()): _vlek[i][1] *= Vector3(1, 1.7, 1.4)

func _kop(t: Transform3D) -> void:
	var m := Zet.merk(self)
	super(t)
	_T = t
	var kijker := t.basis.inverse() * (Vector3(-1, 1, 1) if p["achter"] else Vector3.ONE)      # de kant van wie kijkt: daar komt de strik een stukje heen, dan steekt het oor erachter uit
	_strik(Vector3(-0.2, 5.0, 2.7) + kijker * 2.6, t.basis.inverse() * Vector3(1, 0.36, 1.0 if p["achter"] else -1.0).normalized(), kijker.normalized())
	Zet.om(self, Transform3D.IDENTITY, KOP, m, t.origin + Vector3(-0.8, -3.6, 0))

## Een rode strik bij haar oor: aan elke kant een lus die naar buiten breder wordt, en een knoop. `opzij` is altijd dwars voor wie kijkt.
func _strik(m: Vector3, opzij: Vector3, kijker: Vector3) -> void:
	var op := kijker.cross(opzij).normalized()
	for kant: float in [-1.0, 1.0]:
		for hoog: float in [-1.0, 1.0]: _staf(m + opzij * kant * 0.8, m + opzij * kant * 2.8 + op * hoog * 1.1, 0.7, 1.25, strik, "strik", 0.5)
		_kleur(m + opzij * kant * 1.9 + kijker, Vector3(1.3, 0.55, 1.3), strik.darkened(0.2), "strik")
	_bol(m + kijker * 0.7, Vector3(1.15, 1.25, 1.15), strik.darkened(0.14), "knoop")

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	if str(p["naam"]) == "gaapt": _erop(img, z, "bek", [".mmmm.", "mmmmmm", "mmmmmm", "mttttm", "mttttm", ".tttt."], {"m": MOND, "t": TONG_K}, o, spiegel, Vector2i(0, 1))
