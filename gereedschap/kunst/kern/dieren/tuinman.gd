# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das.gd"
## De tuinman: een oude das met een strohoed, een linnen hemd en een groen schort. Rechtop, een beetje krom, traag en precies. Zijn kop komt van de das (das.gd).
## Op zijn schort zit een lapje waar zijn naam hoort. Er staat niets op.
##   giet (A en B)     uit de gieter in zijn poot
##   buigt             over de aarde, met zijn neus er bijna in
##   schort            hij kijkt op zijn schort: er staat niets op
##   hap               een glas thee
## Met iets in zijn poten, terwijl hij loopt en praat: tuinman@thee.gd en tuinman@gieter.gd. Die erven van hem, zeggen in `met` wat het is, en in HEEFT welke houdingen ze hebben.
##
##   _stand()    waar heup, kop, handen en voeten zijn in elke houding: hier verander je een houding
##   _schort()   het schort;  _hoed() de strohoed;  _vast() wat hij vasthoudt;  _gezicht() ogen, wenkbrauwen en het lapje, in pixels
const Palet := preload("res://kern/palet.gd")
const Zet := preload("res://kern/dieren/_zet.gd")

const GROEN := Color("#6BA272")
const GROEN_D := Color("#4B8160")
const HEMD := Color("#F6EAD3")
const HEMD_D := Color("#DCC9AC")
const STRO := Color("#F5D68E")
const STRO_D := Color("#D9AE62")
const THEE := Color("#CF7E45")
const GLAS := Color("#CDEBEE")
const MUNT := Color("#6DB86A")
const ZINK := Color("#B9C8D4")
const ZINK_D := Color("#8FA3B4")
const NAT := Color("#9FD6EC")

const IN_DE_BAK := 0.90             ## in de kruiwagen is hij iets kleiner: zo past hij net in de bak

var met := ""                      ## wat hij in zijn poten heeft: "" thee gieter

func _init() -> void:
	groot = 0.98
	oogkaart = {0: [["hhhhh", "XXooX", "XXooX", "XXXXX", ".XXX."], ["hhhh", "XXoX", "XXoX", "XXXX", ".XX."]]}       ## kleiner dan die van een kind, en met zware oogleden

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#A8A4B0"), "d": Color("#565064"), "e": Color("#C9C5D0"), "l": Color("#FBF6F0"), "t": Color("#625B70")},
		"loop": [0.8, 0.40, 1.0],
		"staat": "twee",
		"huid": Color("#565064"),
		"plek": "kade",
		"eigen": {
			"gietA": {"oor": "vooruit", "oog": -1}, "gietB": {"oor": "vooruit", "oog": -1}, "giet_leeg": {"oor": "vooruit", "oog": -1},
			"buigt": {"oor": "vooruit", "oog": -1}, "schort": {"oor": "vooruit", "oog": -1},
			"hap1": {"oog": -1, "oor": "vooruit"}, "hap2": {"oog": 3, "oor": "perk"},
		},
		"los": {"kruiwagen": {"oog": 3}, "kruiwagen_adem": {"oog": 3, "adem": 1}, "kruiwagen_schrik": {"oog": 4, "oor": "perk", "mond": 3}, "billen": {}, "billen_om": {}},      # voor onderdelen/figuren2.gd
	}

func houding(naam: String) -> Dictionary: return super(naam).merged({"naam": naam}, true)

func model() -> void:
	var naam := str(p["naam"])
	if p["lig"]: return _ligt()
	if naam.begins_with("billen"): return _billen(1.0 if naam == "billen" else -1.0)
	if naam in ["kruiwagen", "kruiwagen_adem"]: return _in_de_kruiwagen()
	var s := _stand()
	var heup: Vector3 = s["heup"]
	_staartje(heup)
	_voeten(s)
	var lijf := _stelsel(heup, s["schuin"], 0.0, s["zij"])
	_T = lijf
	_bol(Vector3(0, 0.2, 0), Vector3(5.2, 5.4, 5.7), HEMD, "lijf")
	_bol(Vector3(0, 6.6, 0), Vector3(4.2, 4.8, 4.9), HEMD, "lijf", 3.6)
	_kleur(Vector3(0, -5.2, 0), Vector3(9, 4.2, 9), C["b"], "lijf")                       # onder het hemd zijn eigen grijze vacht
	_wijs("rug", Vector3(-4.4, 8.0, 0))
	_schort(s)
	_kop(lijf * _stelsel(s["kop"], s["knik"], s["draai"], float(s["zij"]) * -0.6))
	_T = lijf
	for i in 2: _arm(Vector3(0.4, 8.4, -4.0 if i == 0 else 4.0), s["arm"][i][0], s["arm"][i][1], "arm_ver" if i == 0 else "arm")
	_vast(s, lijf)
	_ruim.assign([lijf * Vector3(8, 20, -8), lijf * Vector3(8, -8, 9)])
	if naam == "kruiwagen_schrik": Zet.om(self, Transform3D.IDENTITY, IN_DE_BAK)

# ------------------------------------------------------------------------------ houdingen

## Armen: [elleboog, hand] vanaf zijn heup; de eerste is ver weg. Voeten: waar de zool staat.
func _stand() -> Dictionary:
	var naam := str(p.get("naam", "rust"))
	var hop := float(p.get("hop", 0))
	var rug := [[Vector3(-1.0, 4.6, -6.2), Vector3(-4.6, 2.0, -3.4)], [Vector3(-1.0, 4.4, 6.2), Vector3(-4.6, 1.8, 3.4)]]      # zijn poten op zijn rug, zoals iemand die naar zijn plantjes kijkt
	var s := {"heup": Vector3(-0.6, 7.6, 0), "schuin": 0.08, "knik": 0.04, "zij": 0.0, "draai": 0.34, "kop": Vector3(1.0, 10.4, 0),
		"voet": [Vector3(0.9, 0, -3.0), Vector3(0.9, 0, 3.0)], "arm": rug.duplicate(true)}
	s["kop"] += Vector3(hx * 0.6, hy * 0.5, 0)
	match naam:
		"kijk": s["draai"] = 0.62; s["zij"] = 0.03
		"praatA": s["arm"][1] = [Vector3(2.6, 5.0, 6.8), Vector3(6.6, 7.4, 6.0)]; s["knik"] = -0.02
		"praatB": s["arm"][1] = [Vector3(2.6, 4.8, 6.8), Vector3(6.8, 5.6, 5.6)]
		"wijs": s["arm"][0] = [Vector3(5.0, 8.0, -6.0), Vector3(10.4, 9.6, -6.2)]; s["knik"] = 0.0
		"wuifA": s["arm"][0] = [Vector3(2.4, 7.4, -9.4), Vector3(4.8, 13.0, -13.6)]
		"wuifB": s["arm"][0] = [Vector3(2.8, 7.0, -9.2), Vector3(8.4, 11.4, -12.6)]
		"blijA", "blijB":
			var k := 1.0 if naam == "blijA" else -1.0
			s["zij"] = 0.05 * k
			s["arm"] = [[Vector3(2.0, 5.6, -6.6), Vector3(5.6, 7.0, -3.0)], [Vector3(2.0, 5.4, 6.6), Vector3(5.6, 6.6, 3.0)]]
		"juichA": s["arm"] = [[Vector3(1.2, 9.6, -8.6), Vector3(2.0, 15.6, -10.8)], [Vector3(1.0, 9.4, 8.6), Vector3(1.6, 15.0, 10.4)]]; s["knik"] = -0.08; s["schuin"] = 0.0
		"juichB": s["arm"] = [[Vector3(1.2, 9.0, -9.0), Vector3(2.6, 13.6, -12.0)], [Vector3(1.0, 8.8, 9.0), Vector3(2.2, 13.2, 11.6)]]; s["knik"] = -0.06; s["schuin"] = 0.0
		"schrikA", "schrikB", "kruiwagen_schrik":
			var a := naam != "schrikB"
			s["schuin"] = -0.08
			s["knik"] = -0.10
			s["arm"] = [[Vector3(2.4, 8.2, -7.8), Vector3(4.4, 12.6, -8.6)], [Vector3(2.4, 7.8, 7.8), Vector3(4.6, 12.0, 8.4)]] if a else [[Vector3(3.0, 7.2, -7.0), Vector3(5.6, 10.4, -6.0)], [Vector3(3.0, 6.8, 7.0), Vector3(5.8, 10.0, 5.8)]]
			s["voet"] = [Vector3(1.8, hop * 0.6, -4.0), Vector3(0.0, hop * 0.4, 4.0)] if a else [Vector3(0.9, 0, -3.8), Vector3(0.9, 0, 3.8)]
		"sip":
			s["schuin"] = 0.16
			s["knik"] = 0.26
			s["arm"] = [[Vector3(1.0, 3.6, -6.2), Vector3(2.4, -0.6, -5.8)], [Vector3(1.0, 3.6, 6.2), Vector3(2.4, -0.8, 5.8)]]
		"zit":
			s["heup"] = Vector3(-2.0, 5.2, 0)
			s["voet"] = [Vector3(8.4, 0.4, -4.4), Vector3(8.4, 0.4, 4.4)]
			s["arm"] = [[Vector3(2.4, 3.8, -6.2), Vector3(6.4, 1.4, -4.4)], [Vector3(2.4, 3.6, 6.2), Vector3(6.6, 1.0, 4.4)]]
		"hap1": s["arm"] = [[Vector3(3.4, 3.8, -5.8), Vector3(8.0, 3.2, -2.2)], [Vector3(3.4, 3.6, 5.8), Vector3(8.2, 2.8, 2.2)]]; s["knik"] = 0.08
		"hap2": s["arm"] = [[Vector3(4.0, 6.0, -6.6), Vector3(10.4, 8.4, -2.4)], [Vector3(4.0, 5.8, 6.6), Vector3(10.6, 8.0, 2.4)]]; s["knik"] = -0.22; s["schuin"] = -0.04; s["kop"] = Vector3(0.2, 10.4, 0)
		"schort": s["arm"][1] = [Vector3(2.6, 3.0, 6.8), Vector3(5.4, -1.2, 5.6)]; s["knik"] = 0.30; s["draai"] = 0.30
		"buigt":
			s["heup"] = Vector3(-3.2, 6.6, 0)
			s["schuin"] = 0.62
			s["knik"] = 0.10
			s["arm"] = [[Vector3(-0.6, 4.6, -7.0), Vector3(-3.6, 7.0, -4.6)], [Vector3(4.6, 5.4, 5.8), Vector3(8.2, 2.6, 4.4)]]
		"gietA", "gietB", "giet_leeg":
			s["schuin"] = 0.14
			s["knik"] = 0.10
			s["arm"] = [[Vector3(4.0, 4.4, -5.0), Vector3(9.2, 3.0, 3.0)], [Vector3(3.8, 4.8, 7.4), Vector3(9.8, 5.2, 8.0)]]
	_houdt(s, naam)
	var stap := int(p["stap"])                              # kleine pasjes, met zijn poten op zijn rug
	if stap > 0:
		var k := 1.0 if stap == 1 else -1.0
		s["voet"] = [Vector3(0.9 + k * 2.2, 0.9 if k > 0.0 else 0.0, -3.2), Vector3(0.9 - k * 2.2, 0.9 if k < 0.0 else 0.0, 3.2)]
		s["schuin"] = 0.13
		s["zij"] = 0.05 * k
	elif p.get("zweef", 0):
		s["heup"].y += 0.5
		s["voet"][1].y = 0.9
		s["schuin"] = 0.12
	s["heup"].y += hop
	return s

## Wat hij draagt gaat voor: een glas in elke poot, of de gieter in de poot die je ziet.
func _houdt(s: Dictionary, naam: String) -> void:
	match met:
		"thee":
			var hoger := 1.4 if naam in ["praatA", "blijA"] else 0.0
			s["arm"] = [[Vector3(3.4, 4.6, -6.6), Vector3(7.6, 4.8, -6.8)], [Vector3(3.2, 4.0 + hoger * 0.5, 6.8), Vector3(7.4, 3.8 + hoger, 7.2)]]
			if naam == "wijs": s["arm"][0] = [Vector3(5.6, 6.6, -6.4), Vector3(11.4, 7.6, -7.4)]             # hier, voor jou
			elif naam.begins_with("schrik"): s["arm"] = [[Vector3(2.6, 6.2, -7.6), Vector3(5.4, 8.6, -9.4)], [Vector3(2.6, 5.8, 7.6), Vector3(5.4, 8.0, 9.2)]]
		"gieter":
			if not naam in ["gietA", "gietB", "giet_leeg", "buigt"]: s["arm"][1] = [Vector3(1.6, 3.6, 7.0), Vector3(3.4, 1.2, 7.8)]

## Een kort staartje, laag achter hem.
func _staartje(heup: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var tz: float = {"l": -2.0, "r": 2.0}.get(p["staart"], 0.0)
	var a := heup + Vector3(-4.4, -2.4, 0)
	var b := a + Vector3(-3.0, -1.2, tz * 0.5)
	_staf(a, b, 2.1, 1.9, C["b"], "staart", 0.6)
	_staf(b, b + Vector3(-2.8, -0.4, tz * 0.6), 1.9, 0.9, C["l"], "staart", 0.6)

func _voeten(s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	for i in 2:
		var kant := -1.0 if i == 0 else 1.0
		var g := "been%d" % i
		var voet: Vector3 = s["voet"][i]
		var van_: Vector3 = (s["heup"] as Vector3) + Vector3(0.6, -2.8, kant * 2.8)
		if p["zit"]:
			_staf(van_, voet + Vector3(-1.4, 2.0, 0), 2.6, 2.1, C["d"], g)
			_bol(voet + Vector3(0.4, 2.5, 0), Vector3(1.5, 2.7, 2.3), C["t"], g, 0.6)
			continue
		_staf(van_, voet + Vector3(-0.2, 2.4, 0), 2.6, 2.1, C["d"], g)
		_bol(voet + Vector3(0.8, 1.6, 0), Vector3(3.4, 1.7, 2.4), C["t"], g, 0.6)

## Een opgestroopte mouw: het hemd tot de elleboog, daarna zijn eigen donkere poot.
func _arm(s: Vector3, e: Vector3, h: Vector3, g: String) -> void:
	var r := (h - e).normalized()
	_staf(s, e, 2.0, 1.8, HEMD, g)
	_bol(e, Vector3(1.95, 1.95, 1.95), HEMD_D, g, 0.4)
	_staf(e + r * 1.2, h, 1.6, 1.5, C["d"], g, 0.3)
	_bol(h + r * 0.7, Vector3(1.9, 1.8, 1.9), C["t"], g, 0.4)

## Een groen schort: een lap tot boven zijn knieen, een slab, bandjes over zijn schouders, en een strik op zijn rug. Op de lap zit een linnen lapje, waar een naam hoort.
func _schort(s: Dictionary) -> void:
	var zit: bool = p["zit"]
	_blad(Vector3(4.3, -1.4, 0), Vector3(0.05, -1, 0), Vector3(0, 0, 1), Vector3(4.6 if not zit else 3.0, 4.7, 1.3), GROEN, "schort")
	if zit: _blad(Vector3(6.4, -2.6, 0), Vector3(1, -0.2, 0), Vector3(0, 0, 1), Vector3(4.4, 4.8, 1.4), GROEN, "schort", 1.0)
	_blad(Vector3(3.8, 5.0, 0), Vector3(-0.14, 1, 0), Vector3(0, 0, 1), Vector3(3.8, 3.3, 1.2), GROEN, "schort", 1.2)
	_kleur(Vector3(4.0, 2.4, 0), Vector3(2.4, 4.2, 3.0), GROEN, "lijf")
	_kleur(Vector3(0, 1.9, 0), Vector3(9, 0.65, 9), GROEN_D, "lijf")
	_kleur(Vector3(4.4, 2.0, 0), Vector3(3, 0.6, 9), GROEN_D, "schort")
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(3.6, 7.8, kant * 2.0), Vector3(-1.6, 10.6, kant * 3.0), 0.75, 0.75, GROEN_D, "band")
		_bol(Vector3(-5.4, 2.0, kant * 1.5), Vector3(0.9, 1.1, 1.6), GROEN, "strik", 0.2, Vector3(kant * 0.4, 0, 0))
		_staf(Vector3(-5.3, 1.4, kant * 0.4), Vector3(-5.9, -2.0, kant * 1.5), 0.6, 0.6, GROEN, "strik")
	_wijs("lapje", Vector3(5.8, -0.9, 0) if not zit else Vector3(6.0, 0.4, 0))

func _vast(s: Dictionary, lijf: Transform3D) -> void:
	var naam := str(p.get("naam", ""))
	var ver: Vector3 = lijf * (s["arm"][0][1] as Vector3)
	var dicht: Vector3 = lijf * (s["arm"][1][1] as Vector3)
	if naam in ["hap1", "hap2"]: _glas((ver + dicht) * 0.5 + Vector3(0.9, 1.2, 0), 0.0 if naam == "hap1" else 0.45)
	elif naam in ["gietA", "gietB", "giet_leeg"]: _gieter(dicht + Vector3(0.8, -0.4, 0.0), 0.52, {"gietA": 1, "gietB": 2}.get(naam, 0))
	elif met == "thee":
		_glas(ver + Vector3(0.8, 2.8, 0), 0.0, "glas_ver")
		_glas(dicht + Vector3(0.8, 2.8, 0), 0.0)
	elif met == "gieter" and naam != "buigt": _gieter(dicht + Vector3(0.4, -0.6, 0.6), 0.0)

## Een smal glas thee met een blaadje munt, zoals die op het theeblad van het dak (beeld1/dakspul.gd). Geen witte bovenkant: dan is het net iets anders.
func _glas(m: Vector3, kantel: float, g := "glas") -> void:
	_T = Transform3D(Basis(Vector3.BACK, kantel), m)
	_bus(Vector3.ZERO, 3.0, 1.35, 1.75, GLAS, g, 0.2)
	_kleur(Vector3(0, -0.4, 0), Vector3(4, 2.0, 4), THEE, g)
	_kleur(Vector3(0, 3.0, 0), Vector3(1.35, 0.7, 1.35), THEE, g)
	_kleur(Vector3(-0.5, 3.0, -0.5), Vector3(0.9, 0.8, 0.9), MUNT, g)
	_T = Transform3D.IDENTITY

## De gieter: `m` is het hengsel, `kantel` hoe ver hij voorover hangt. nat: 0 = er komt niets uit, 1 en 2 = twee beeldjes van het water.
func _gieter(m: Vector3, kantel: float, nat := 0) -> void:
	_T = _stelsel(m, kantel)
	_bus(Vector3(0, -5.2, 0), 2.9, 3.8, 3.4, ZINK, "gieter", 0.5)
	for y: float in [-6.6, -3.4]: _kleur(Vector3(0, y, 0), Vector3(9, 0.45, 9), ZINK_D, "gieter")
	for i in 6:
		var a := PI * i / 6.0
		var b := PI * (i + 1) / 6.0
		_staf(Vector3(cos(a) * 2.9, -2.6 + sin(a) * 3.0, 0), Vector3(cos(b) * 2.9, -2.6 + sin(b) * 3.0, 0), 0.65, 0.65, ZINK_D, "hengsel")
	_staf(Vector3(2.6, -6.4, 0), Vector3(8.4, -2.0, 0), 1.1, 0.85, ZINK, "tuit")
	_bol(Vector3(9.0, -1.5, 0), Vector3(0.9, 2.0, 2.0), ZINK_D, "tuit", 0.3, Vector3(0, 0, 0.7))
	var kop := _T * Vector3(9.8, -1.0, 0)
	_T = Transform3D.IDENTITY
	if nat == 0: return
	for straal: float in [-1.0, 0.0, 1.0]:                                                # drie straaltjes, elk in streepjes die naar beneden schuiven
		var weg := func(t: float) -> Vector3: return kop + Vector3(5.0 * t, 1.4 * t - (kop.y + 0.6) * t * t, straal * (0.9 + 1.6 * t))
		for i in 3:
			var t := (i + (0.05 if nat == 1 else 0.50) + absf(straal) * 0.3) / 3.0
			if t < 0.96: _staf(weg.call(t), weg.call(minf(t + 0.13, 1.0)), 0.62, 0.62, NAT, "water%d%d" % [i, int(straal)])

# ------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.0, 4.6, 0), Vector3(5.6, 5.2, 6.2), C["l"], "kop")
	for kant: float in [-1.0, 1.0]: _staf(Vector3(0.6, 2.4, kant * 4.2), Vector3(-0.8, 0.4, kant * 7.4), 2.4, 0.6, C["l"], "kop", 1.6)
	_staf(Vector3(3.6, 2.2, 0), Vector3(8.8, 1.2, 0), 3.3, 2.2, C["l"], "kop", 1.6)
	if p["mond"] == 3: _bol(Vector3(5.6, -0.4, 0), Vector3(2.6, 1.8, 2.3), C["l"], "kop", 0.8)
	_kleur(Vector3(-5.2, 4.0, 0), Vector3(4.2, 9, 9), C["b"], "kop")
	for kant: float in [-1.0, 1.0]:                                                       # van zijn neus, door zijn oog, tot onder zijn hoed
		_kleur(Vector3(3.0, 5.4, kant * 3.7), Vector3(6.4, 5.0, 1.9), C["d"], "kop", Vector3(kant * 0.10, kant * -0.30, 0))
		_kleur(Vector3(7.2, 2.9, kant * 2.5), Vector3(2.8, 1.5, 1.0), C["d"], "kop", Vector3(0, kant * -0.20, -0.25))
	for kant: float in [-1.0, 1.0]:
		var m := Vector3(-0.8, 6.0, kant * 6.8)
		match p["oor"]:
			"perk": m = Vector3(-0.4, 6.8, kant * 6.8)
			"hang": m = Vector3(-1.0, 4.4, kant * 7.4)
			"vooruit": m = Vector3(0.4, 6.0, kant * 6.8)
		if kant < 0.0: m += Vector3(0, -1.4, 0.6)                                         # het verre oor komt niet boven zijn hoed uit
		var g := "oor%d" % kant
		_bol(m, Vector3(1.5, 2.6, 2.6), C["l"], g)
		_kleur(m + Vector3(1.2, -0.4, 0), Vector3(2.4, 2.2, 2.2), C["d"], g)
		_kleur(m + Vector3(-1.4, -0.2, 0), Vector3(1.9, 2.2, 2.2), C["b"], g)
	_wijs("neus", Vector3(10.6, 2.2, 0))
	_wijs("bek", Vector3(9.4, -0.4, 0))
	_wijs("oog_ver", Vector3(5.2, 5.0, -3.2))
	_wijs("oog", Vector3(5.2, 5.0, 3.2))
	_wijs("blos", Vector3(4.8, 1.6, 4.9))
	_hoed(t)

## Een oude strohoed met een brede rand en een groen lint. Schrikt hij, dan wipt hij op.
func _hoed(t: Transform3D) -> void:
	var naam := str(p.get("naam", ""))
	var op: float = {"schrikA": 2.6, "schrikB": 0.8, "kruiwagen_schrik": 4.6}.get(naam, 0.0)
	_T = t * _stelsel(Vector3(-0.9, 9.4 + op, 0), -0.20, 0.0, 0.04)
	if naam in ["kruiwagen", "kruiwagen_adem"]: _T = t * _stelsel(Vector3(3.0, 7.4 + (1.0 if naam == "kruiwagen_adem" else 0.0), 0), 0.50)      # over zijn ogen, en hij gaat met zijn adem op en neer
	_bus(Vector3(0, 0, 0), 0.45, 8.2, 7.8, STRO, "rand", 0.4)
	_bol(Vector3(-0.2, 0.9, 0), Vector3(5.0, 4.6, 5.2), STRO, "bol")
	_kleur(Vector3(0, 1.4, 0), Vector3(9, 1.0, 9), GROEN_D, "bol")
	for r: float in [6.6]: _kleur(Vector3(0, 0.6, 0), Vector3(r, 0.5, r), STRO_D.lerp(STRO, 0.4), "rand")

func _ligt() -> void:
	var adem := 0.8 if p.get("adem", 0) else 0.0
	_T = Transform3D.IDENTITY
	_staf(Vector3(-9.6, 3.4, 0), Vector3(-13.6, 2.4, 1.6), 2.2, 1.0, C["l"], "staart", 0.6)
	_T = _stelsel(Vector3(-3.0, 0, 0))
	_bol(Vector3(-2.2, 4.6 + adem * 0.5, 0), Vector3(6.4, 5.0 + adem, 6.2), HEMD, "lijf")
	_bol(Vector3(3.6, 4.0 + adem * 0.3, 0), Vector3(5.4, 4.3 + adem * 0.6, 5.4), HEMD, "lijf", 4.0)
	_kleur(Vector3(-7.6, 3.0, 0), Vector3(4.4, 9, 9), C["b"], "lijf")
	_kleur(Vector3(0, 4.0, 0), Vector3(1.0, 9, 9), GROEN_D, "lijf")
	_kleur(Vector3(0, 0.0, 0), Vector3(12, 3.2, 12), GROEN, "lijf")
	_wijs("rug", Vector3(-2, 9, 0))
	_wijs("lapje", Vector3(0, -40, 0))
	_arm(Vector3(6.0, 3.2, -4.2), Vector3(9.0, 2.2, -6.4), Vector3(13.0, 2.0, -4.8), "arm_ver")
	_arm(Vector3(6.0, 3.2, 4.2), Vector3(9.2, 2.2, 6.8), Vector3(13.2, 2.0, 6.4), "arm")
	_kop(_stelsel(Vector3(5.0, 2.0 + adem * 0.3, 0), 0.12, 0.36, 0.05))

## In de kruiwagen: onderuit, zijn kop links tegen de rand, zijn hoed over zijn ogen, zijn poten op zijn buik en zijn voeten rechts omhoog. Van opzij gezien, langs het beeld.
func _in_de_kruiwagen() -> void:
	var adem := 0.8 if p.get("adem", 0) else 0.0
	var langs := Transform3D(Basis(Vector3.UP, PI / 4.0), Vector3.ZERO)                   # x loopt nu over het beeld naar rechts, z naar wie kijkt
	_T = langs
	_bol(Vector3(-0.6, 3.4 + adem * 0.5, 0), Vector3(6.4, 5.4 + adem, 5.8), HEMD, "lijf")
	_bol(Vector3(-5.0, 4.6, 0), Vector3(4.6, 4.6, 5.0), HEMD, "lijf", 3.0)
	_kleur(Vector3(1.8, 6.0, 0), Vector3(4.6, 9, 4.4), GROEN, "lijf")
	_kleur(Vector3(6.0, 2.0, 0), Vector3(2.4, 9, 9), C["b"], "lijf")
	_kleur(Vector3(-1.2, 5.0, 0), Vector3(0.6, 9, 9), GROEN_D, "lijf")
	_wijs("rug", Vector3(-2, 9, 0))
	_wijs("lapje", Vector3(0, -40, 0))
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		_staf(Vector3(3.0, 3.6, kant * 2.8), Vector3(7.4, 5.4 + kant * -0.4, kant * 3.2), 2.6, 2.1, C["d"], g)
		_bol(Vector3(8.6, 7.4 + kant * -0.4, kant * 3.2), Vector3(1.6, 3.1, 2.3), C["t"], g, 0.5)
	_arm(Vector3(-5.6, 6.4, 4.4), Vector3(-3.4, 5.4, 6.8), Vector3(0.2, 8.0 + adem, 4.4), "arm")
	_kop(langs * _stelsel(Vector3(-6.6, 3.0, 0), -0.55, 0.62))
	Zet.om(self, Transform3D.IDENTITY, IN_DE_BAK)

## Alleen zijn billen, van achteren: hij zit vast in het deurtje.
func _billen(k: float) -> void:
	var naar_ons := Transform3D(Basis(Vector3.UP, PI * 0.75), Vector3.ZERO)               # zijn rug naar de kijker
	_T = naar_ons * _stelsel(Vector3(0, 7.4, 0), 0.5, 0.0, 0.12 * k)
	_bol(Vector3(0, 0.6, 0), Vector3(6.6, 6.8, 7.2), C["b"], "lijf")
	_bol(Vector3(2.0, 5.4, 0), Vector3(5.6, 5.2, 6.4), HEMD, "lijf", 2.0)
	_kleur(Vector3(1.0, 8.2, 0), Vector3(9, 6.4, 9), HEMD, "lijf")
	_kleur(Vector3(0, 2.2, 0), Vector3(9, 0.7, 9), GROEN_D, "lijf")
	for kant: float in [-1.0, 1.0]:
		_bol(Vector3(-6.0, 3.8, kant * 2.0), Vector3(0.9, 1.4, 2.0), GROEN, "strik", 0.2, Vector3(kant * 0.4, 0, 0))
		_staf(Vector3(-6.0, 3.2, kant * 0.4), Vector3(-6.8, -0.4, kant * 2.4), 0.8, 0.8, GROEN, "strik")
	_bol(Vector3(-6.2, 3.6, 0), Vector3(0.9, 1.0, 0.9), GROEN_D, "strik")
	_staf(Vector3(-5.8, -1.6, 0), Vector3(-8.6, -1.6, k * 1.6), 2.0, 1.9, C["b"].darkened(0.10), "staart", 0.6)
	_staf(Vector3(-8.6, -1.6, k * 1.6), Vector3(-10.4, -0.4, k * 3.6), 1.9, 1.0, C["l"], "staart", 0.6)
	_wijs("rug", Vector3.ZERO)
	_T = naar_ons
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		_staf(Vector3(0.0, 5.0, kant * 3.2), Vector3(-0.6, 2.2, kant * 4.0), 2.8, 2.2, C["d"], g)
		_bol(Vector3(0.6, 1.6, kant * 4.2), Vector3(3.2, 1.7, 2.4), C["t"], g, 0.6)
	Zet.zonder_kop(self)

# ------------------------------------------------------------------ ogen, neus en het lapje, in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if not _punt.has("blos"): return                      # alleen zijn billen
	var K := {"r": Color("#BDB6C4"), "c": C["l"], "N": Color("#4A3B3F"), "n": Color("#8C7B7F"), "l": Color("#7C5E60"), "m": MOND, "t": TONG, "p": Color("#F0B4B4"), "w": Color.WHITE, "e": HEMD, "E": HEMD_D}
	var oog := int(p["oog"])
	if str(p["naam"]) in ["kruiwagen", "kruiwagen_adem"]: pass          # zijn hoed ligt eroverheen
	elif oog in [1, 3]:                                     # dicht: lichte boogjes op zijn donkere streep
		var boog: Array = [["..cc..", ".c..c.", "c....c"], [".cc.", "c..c", "c..c"]] if oog == 1 else [["c....c", ".c..c.", "..cc.."], ["c..c", "c..c", ".cc."]]
		_erop(img, z, "oog", boog[0], K, o, spiegel)
		_erop(img, z, "oog_ver", boog[1], K, o, spiegel)
	else:
		if oog != 4:
			_erop(img, z, "oog", ["rrrrrrr", "rrrrrrr", "rrrrrrr", ".rrrrr.", "..rrr.."], K, o, spiegel, Vector2i(0, 1))
			_erop(img, z, "oog_ver", ["rrrrrr", "rrrrrr", "rrrrrr", "rrrrrr", ".rrrr."], K, o, spiegel, Vector2i(0, 1))
		_ogen_erop(img, z, o, spiegel)
	if oog != 4: _erop(img, z, "blos", [".pp.", "pppp"], K, o, spiegel)
	_erop(img, z, "neus", [".Nn.", "NNnN", "NNNN", ".NN."], K, o, spiegel)
	_erop(img, z, "bek", {1: ["m....m", ".mmmm.", "..tt.."], 2: [".ll.", "l..l"], 3: [".mmmm.", ".mttm.", "..tt.."]}.get(int(p["mond"]), ["l..l", ".ll."]), K, o, spiegel)
	if oog != 4 and not str(p["naam"]).begins_with("kruiwagen"):          # witte borstelige wenkbrauwen
		_erop(img, z, "oog", [".wwww", "wwwww"], K, o, spiegel, Vector2i(0, -5))
		_erop(img, z, "oog_ver", ["www.", "wwww"], K, o, spiegel, Vector2i(0, -5))
	_erop(img, z, "lapje", ["eeeeeee", "eeeeeee", "eeeeeee", "EEEEEEE"], K, o, spiegel)
