# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/hond_rond.gd"
## Het kleine bruine hondje uit de mand op de steiger (verhaal 6, hoofdstukje 2), zonder stem: een kleine dertig breed en vijfentwintig hoog. Het lijf is dat van de hond van Leesspel, veel kleiner, met een grote kop: hij is nog jong.
##   rolt0 tot rolt3    hij rolt uit de mand, elke keer een kwartslag verder: om en om laten zien terwijl je hem opschuift (dier.toon("rolt1"));  zit;  blaft (A en B)  een keer: waf;  kwispelt (A en B)  zijn hele lijf doet mee;  slaapt (A en B)
##   zitkijk            hij zit, en kijkt met zijn kop scheef (naar het bordje op zijn mand)
const Zet := preload("res://kern/dieren/_zet.gd")
const HEEFT := ["rust", "knipper", "kijk", "blijA", "blijB", "kwispeltA", "kwispeltB", "blaftA", "blaftB", "loopA", "loopM", "loopB", "zit", "zitkwispeltA", "zitkwispeltB", "zitkijkA", "zitkijkB", "zitknipperA", "zitknipperB", "slaaptA", "slaaptB", "rolt0", "rolt1", "rolt2", "rolt3"]
var naam_ := ""

func _init() -> void: groot = 0.48

func gegevens() -> Dictionary:
	return {"kleuren": {"b": Color("#B5784C"), "d": Color("#8A5636"), "e": Color("#7A4A30"), "l": Color("#FBE6C6")}, "loop": [1.3, 0.24, 2.4], "staat": "twee", "eigen": {}, "plek": "kade",
		"ook": {"kwispelt": "kwispeltA", "blaft": "blaftA", "kwispelA": "kwispeltA", "kwispelB": "kwispeltB", "blaft_praatA": "blaftA", "blaft_praatB": "blaftB"}}

func houdingen() -> Array: return HEEFT

func houding(naam: String) -> Dictionary:
	naam_ = naam
	if naam.begins_with("rolt"): return Gasten.pose_van("schrikA").merged({"hop": 0, "oog": 1, "mond": 1, "steiger": 0, "oor": "rust"}, true)
	match naam:
		"kwispeltA", "kwispeltB": return Gasten.pose_van(naam.replace("kwispelt", "blij"))
		"blaftA": return Gasten.pose_van("praatA").merged({"hy": 2, "hop": 1, "oog": 1}, true)
		"blaftB": return Gasten.pose_van("praatB")
		"zitkwispeltA", "zitkwispeltB": return Gasten.pose_van("zit").merged({"staart": "l" if naam.ends_with("A") else "r", "mond": 1, "oog": 1, "oor": "perk"}, true)
		"zitkijkA", "zitkijkB": return Gasten.pose_van("zit").merged({"oor": "perk", "staart": "mid"}, true)
		"zitknipperA": return Gasten.pose_van("zit").merged({"oog": 3}, true)
		"zitknipperB": return Gasten.pose_van("zit")
	return super(naam)

func model() -> void:
	super()
	if naam_.begins_with("rolt"):                      # een bal van poten en oren: een kwartslag verder, en altijd net op de vloer
		var i := int(naam_.right(1))
		Zet.om(self, Transform3D(Basis(Vector3.BACK, -PI * 0.5 * i), Vector3(0, [0.0, 10.0, 17.5, 12.0][i], 0)))
	elif naam_.contains("kwispelt"):                   # zijn billen gaan de ene kant op, zijn kop de andere
		Zet.om(self, Transform3D(Basis(Vector3.UP, 0.16 if naam_.ends_with("A") else -0.16), Vector3.ZERO))

func _kop(t: Transform3D) -> void:
	if naam_.begins_with("zitkijk"): t = t * Transform3D(Basis(Vector3.RIGHT, 0.30 if naam_.ends_with("A") else 0.24), Vector3.ZERO)
	var m := Zet.merk(self)
	super(t)
	Zet.om(self, Transform3D.IDENTITY, 1.20, m, t.origin + Vector3(-1.0, -3.0, 0))

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if naam_ in ["rolt1", "rolt2", "rolt3"]: return
	var K := {"X": Color("#3E2C28"), "o": Color.WHITE, "N": NEUS_D, "M": MOND, "T": TONG}
	var oog: Array = {1: [".XX.", "X..X"], 3: ["X..X", ".XX."]}.get(int(p["oog"]), [".XX.", "XXoX", "XXXX", ".XX."])
	for n: String in ["oog_ver", "oog"]: _erop(img, z, n, oog, K, o, spiegel)
	_erop(img, z, "neus", ["NNNN", ".NN."], K, o, spiegel)
	if int(p["mond"]) == 3: _erop(img, z, "neus", ["MMMM", "MTTM", ".TT."], K, o, spiegel, Vector2i(0, 3))
	elif int(p["mond"]) == 1: _erop(img, z, "neus", ["M..M", ".TT.", ".TT."], K, o, spiegel, Vector2i(0, 3))
