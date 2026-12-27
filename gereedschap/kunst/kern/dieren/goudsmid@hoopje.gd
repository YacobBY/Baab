# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/goudsmid.gd"
## De goudsmid half uit een hoopje zand. Het hoopje zit in het plaatje. (0, 0) = de vloer, midden onder het hoopje.
##   neus (A en B)    alleen zijn roze neus steekt eruit, en snuft;  bril  zijn neus en zijn bril: zo praat hij ook;  rust en praat  tot zijn middel
##   duikt (A en B)   hij gaat weer naar beneden;  leeg  alleen het hoopje, met het gat waar hij uit kwam
const HEEFT := {"rust": 0.0, "knipper": 0.0, "kijk": 0.0, "praatA": 0.0, "praatB": 0.0, "blijA": 0.0, "blijB": 0.0, "wuifA": 0.0, "wuifB": 0.0, "schrikA": 0.0, "schrikB": 0.0, "sip": 0.0, "voeltA": 0.0, "voeltB": 0.0,
	"neusA": 40.0, "neusB": 40.0, "bril": 5.0, "bril_praatA": 4.4, "bril_praatB": 5.0, "duiktA": 6.0, "duiktB": 9.0, "leeg": 40.0}

func _init() -> void:
	super()
	zand = true

func gegevens() -> Dictionary:
	var g := super()
	var v: Dictionary = g["eigen"]
	g["eigen"] = {"voeltA": v["voeltA"], "voeltB": v["voeltB"], "neusA": _h({"doet": "snuft", "k": 0}), "neusB": _h({"doet": "snuft", "k": 1}), "bril": _h({}), "bril_praatA": _h({"mond": 3, "hy": 1}), "bril_praatB": _h({}), "duiktA": _h({"poot": 2}), "duiktB": _h({"poot": 2}), "leeg": _h({})}
	g["ook"] = {"neus": "neusA", "duikt": "duiktA"}
	g["alleen_voor"] = HEEFT.keys()
	return g

func houdingen() -> Array: return HEEFT.keys()
func houding(naam: String) -> Dictionary: return super(naam).merged({"naam": naam})

const Zet := preload("res://kern/dieren/_zet.gd")

func model() -> void:
	super()
	var diep: float = HEEFT.get(p["naam"], 0.0)
	if p["naam"] == "duiktB": _vorm = _vorm.filter(func(v: Dictionary) -> bool: return v["g"] != "neus" and v["k"] != C["l"])      # zijn snuit is al onder het zand
	Zet.om(self, Transform3D(Basis.IDENTITY, Vector3(-2.0, -3.6 - diep, -2.0)))
	_T = Transform3D.IDENTITY
	_bol(Vector3(0.6, -0.4, 0.6), Vector3(9.4, 5.4, 9.4), ZAND, "hoop")
	for q: Array in [[6.6, 0.2, -3.4, 3.8, 2.8], [1.4, 0.2, 7.4, 4.0, 2.6], [6.4, 0.2, 5.0, 3.6, 2.4], [-5.8, 0.4, 3.8, 3.8, 2.8], [3.0, 0.4, -7.0, 3.6, 2.6]]: _bol(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[3]), ZAND, "hoop", 2.2)
	for q: Array in [[6.4, 3.0, 2.0], [7.6, 1.6, -1.0], [3.0, 2.8, 6.6], [8.4, 1.0, 3.4], [4.0, 3.6, 5.0], [5.4, 3.0, -4.6], [0.0, 2.6, 8.4]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(0.9, 0.7, 0.9), ZAND_D, "hoop")
	if diep >= 9.0: _kleur(Vector3(0.6, 5.2, 0.6), Vector3(3.8, 1.5, 3.8), Color("#7A5533"), "hoop")      # het gat
	for q: Array in [[11.4, 0.7, 4.4, 1.2], [4.4, 0.6, 11.8, 1.0], [12.0, 0.5, -1.4, 0.8]]: _bol(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[3] * 0.8, q[3]), ZAND, "kluit%d" % int(q[0]))
	if str(p["naam"]).begins_with("neus"):      # zijn snuit recht omhoog uit het gat, en twee poten op de rand
		var k := 0.9 if p["naam"] == "neusB" else 0.0
		_staf(Vector3(0.2, 3.4, 0.2), Vector3(1.4 + k * 0.4, 8.2 + k, 1.0), 3.0, 1.9, C["l"], "snuit")
		_bol(Vector3(2.0 + k * 0.4, 9.6 + k, 1.4), Vector3(2.0, 1.8, 2.0), C["e"], "neusje")
		for s_: float in [-1.0, 1.0]:
			_bol(Vector3(3.2 - s_ * 2.0, 5.0, 3.2 + s_ * 2.0) + Vector3(0.8, 0, 0.8), Vector3(1.9, 1.1, 1.9), C["t"], "pootje%d" % s_)
			for i in [-1, 0, 1]: _bol(Vector3(5.6 - s_ * 2.0 + i * 0.9, 4.4, 5.6 + s_ * 2.0 - i * 0.9), Vector3.ONE * 0.65, C["n"], "pootje%d" % s_)
		_wijs("glans", Vector3(3.6 + k * 0.4, 10.6 + k, 1.4))
	_wijs("rug", Vector3(-4, 6, 0))

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if HEEFT.get(p["naam"], 0.0) < 9.0: super(img, z, o, spiegel)
	elif str(p["naam"]).begins_with("neus"): _erop(img, z, "glans", ["l"], {"l": Color("#FFD9DC")}, o, spiegel, Vector2i.ZERO, true)
