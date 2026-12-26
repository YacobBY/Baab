# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/nabil.gd"
## Nabil met een zware kist op zijn rug, vastgebonden met een touw, op de markt van verhaal 3. De kist is dicht, en hij drupt: wat erin zit weet nog niemand. Het blauw is dat van de
## viskist op de toonbank (plekken/markt/spul.gd). Wordt hij te zwaar, zet dan houding "sip": dan loopt hij krom, met zijn kop omlaag (sjokA en sjokB). Is hij de kist kwijt, dan is hij
## weer gewoon `nabil`.
##   snuft      (A en B) zijn slurf omhoog bij een bord: hoort hij hier?
##   sjouw      helemaal krom: hij zakt door zijn poten, zijn buik hangt bijna op de grond, en het zweet springt van zijn kop. Zo loopt hij ook (sjouwA, sjouwM en sjouwB), en zo praat hij
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "sip", "schrikA", "schrikB", "sjokA", "sjokB", "snuftA", "snuftB", "sjouw", "sjouwA", "sjouwM", "sjouwB", "sjouw_praatA", "sjouw_praatB"]
const KIST := [Color("#A3CCEC"), Color("#77ACDC"), Color("#568CC6"), Color("#4471AC")]
const TOUW := Color("#FFF6E4")
const WATER := Color("#A4DAE8")

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"sjokA": g["eigen"]["sjokA"], "sjokB": g["eigen"]["sjokB"], "snuftA": {"hy": 1, "oor": "perk"}, "snuftB": {"hy": 1, "oor": "vooruit", "oog": 1}}
	var zwaar := {"hx": 1, "hy": -4, "oor": "hang", "staart": "laag", "mond": 2, "oog": 2}
	for q: Array in [["sjouw", {}], ["sjouwA", {"stap": 1}], ["sjouwM", {"zweef": 1}], ["sjouwB", {"stap": 2}], ["sjouw_praatA", {"mond": 3, "hy": -3}], ["sjouw_praatB", {"mond": 0}]]: g["eigen"][q[0]] = zwaar.merged(q[1], true)
	g["ook"] = {}
	g["los"] = {}
	g.erase("alleen_voor")
	return g

func houdingen() -> Array: return HEEFT

func houding(naam: String) -> Dictionary:
	var q := super(naam)
	if naam.begins_with("snuft"): q["slurf"] = "op"
	elif naam.begins_with("sjouw"): q["slurf"] = "slap"
	return q

func _zwaar() -> bool: return str(p["naam"]).begins_with("sjouw")

func model() -> void:
	var gewoon := bouw
	if _zwaar(): bouw = bouw.merged({"y": 14.2, "wijd": 5.3, "been": 0.92}, true)
	super()
	bouw = gewoon
	if not _zwaar(): return
	_T = Transform3D.IDENTITY                       # zweet
	var k := 1.4 if str(p["naam"]) in ["sjouwB", "sjouw_praatB"] else 0.0
	for q: Array in [[Vector3(9.4 + k, 8.6 + k, -8.6), 0], [Vector3(7.0, 13.0 + k, -9.4 - k), 1], [Vector3(11.4 + k, 11.6, -9.4), 2]]: _bol((_punt["oog"] as Vector3) + q[0], Vector3(0.8, 1.2, 0.8), WATER, "zweet%d" % q[1])      # naast zijn pet: bij zijn ogen lijken het tranen

func _krom() -> bool: return str(p["naam"]).begins_with("sjok") or p["naam"] == "sip" or _zwaar()

func _benen(lijf: Transform3D, til: float) -> void:
	_kist(lijf)
	super(lijf, til)

## De kist ligt dwars over zijn rug. Loopt hij, dan wiebelt hij mee; is hij te zwaar, dan zakt hij scheef.
func _kist(lijf: Transform3D) -> void:
	var naam := str(p["naam"])
	var wiebel: float = {"loopA": 0.05, "loopB": -0.05, "sjokA": 0.10, "sjokB": 0.02, "sip": 0.06, "schrikA": -0.06, "sjouw": 0.09, "sjouwA": 0.15, "sjouwM": 0.09, "sjouwB": 0.03, "sjouw_praatA": 0.09, "sjouw_praatB": 0.10}.get(naam, 0.0)
	_T = lijf * _stelsel(Vector3(4.2, 25.4 if not _zwaar() else 21.8, 7.5), 0.16 if _zwaar() else 0.10 if _krom() else 0.03, 0.0, wiebel)
	_doos(Vector3(0, 5.4, 0), Vector3(9.2, 5.2, 7.6), KIST[1], "kist", 0.7)
	for y: float in [3.6, 7.2]: _kleur(Vector3(0, y, 0), Vector3(12, 0.42, 12), KIST[3], "kist")      # de naden tussen de planken
	for x: float in [-7.6, 7.6]: _kleur(Vector3(x, 5.4, 0), Vector3(1.15, 12, 12), KIST[2], "kist")
	for z: float in [-6.2, 6.2]: _kleur(Vector3(0, 5.4, z), Vector3(1.0, 12, 1.0), KIST[2], "kist")
	_doos(Vector3(0, 11.0, 0), Vector3(9.8, 0.95, 8.2), KIST[0], "deksel", 0.5)
	# hij drupt: onder de rand hangen druppels, en er vallen er een paar
	var k := 1.0 if naam in ["loopB", "knipper", "praatB", "sjokB", "blijB", "snuftB", "sjouwB", "sjouw_praatB"] else 0.0
	for q: Array in [[8.4, 6.2, 0.0], [-3.0, 7.9, 0.5], [9.4, -1.4, 0.8], [3.4, 7.9, 0.2]]:
		_bol(Vector3(q[0], -0.6 - fposmod(float(q[2]) + k * 0.55, 1.0) * 4.6, q[1]), Vector3(0.62, 1.05, 0.62), WATER, "druppel%d" % int(q[0]))
	_T = lijf
	_kleur(Vector3(8.0, 17.0, 7.5), Vector3(0.7, 12, 12), TOUW, "lijf")      # het touw om zijn buik
	_kleur(Vector3(8.0, 30.0, 7.5), Vector3(0.7, 12, 12), TOUW, "kist")
	_T = Transform3D.IDENTITY
