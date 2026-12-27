# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba.gd"
## Baba met een blad vol kopjes thee, heel voorzichtig (verhaal 5, hoofdstukje 5). Het blad is een bord van zijn wand, op zijn kop: aan de rand zie je nog blauwe verf. Zijn tong steekt uit zijn mond van het
## opletten, en hij kijkt naar de kopjes. Zo loopt en praat hij ook; bij `kijk` kijkt hij even op.
##   geeft   hij houdt het blad naar je toe;  leeg en leeg_praat  het blad is weg (het kind heeft het omgedraaid), en hij staat met een kopje in elke poot
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "schrikA", "schrikB", "geeft", "geeft_praatA", "geeft_praatB", "leeg", "leeg_praatA", "leeg_praatB"]
const KOP_ := [Color("#FFFDF6"), Color("#7FB0DC"), Color("#E0675A"), Color("#F6C84E")]
const DAMP := Color("#EEF4F6")

func gegevens() -> Dictionary:
	var g := super()
	var stil := {"oog": -1, "oor": "vooruit", "staart": "laag", "doet": "theepot", "kijkt_op": 0}
	g["eigen"] = {"rust": stil.merged({"tongetje": 1}), "knipper": stil.merged({"oog": 3, "tongetje": 1}, true), "kijk": stil.merged({"oog": 0, "oor": "perk", "hy": 1}, true), "praatA": stil.merged({"mond": 3, "oog": 0}, true), "praatB": stil.merged({"oog": 0}, true),
		"blijA": stil.merged({"oog": 1, "mond": 1}, true), "blijB": stil.merged({"oog": 1, "mond": 1, "hy": 1}, true), "schrikA": stil.merged({"oog": 4, "mond": 3, "oor": "perk", "scheef_blad": 0.16}, true), "schrikB": stil.merged({"oog": 4, "mond": 3, "oor": "perk", "scheef_blad": -0.14}, true),
		"loopA": stil.merged({"stap": 1, "tongetje": 1, "scheef_blad": 0.06}), "loopM": stil.merged({"zweef": 1, "tongetje": 1}), "loopB": stil.merged({"stap": 2, "tongetje": 1, "scheef_blad": -0.06}),
		"geeft": stil.merged({"oog": 0, "mond": 1, "ver": 2.0}, true), "geeft_praatA": stil.merged({"oog": 0, "mond": 3, "ver": 2.0}, true), "geeft_praatB": stil.merged({"oog": 0, "ver": 2.0}, true),
		"leeg": stil.merged({"oog": 0, "leeg": 1, "staart": "mid"}, true), "leeg_praatA": stil.merged({"oog": 0, "leeg": 1, "mond": 3, "staart": "mid"}, true), "leeg_praatB": stil.merged({"oog": 0, "leeg": 1, "staart": "mid"}, true)}
	g["ook"] = {}
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT

func _stand() -> Dictionary:
	var s := super()
	if p.get("ver", 0.0): for a: Array in s["arm"]: a[1] += Vector3(p["ver"], 1.0, 0)
	return s

func _kopje(q: Vector3, i: int) -> void:
	_bus(q, 1.35, 1.2, 1.75, KOP_[0], "kop%d" % i, 0.4)
	_kleur(q + Vector3(0, -0.1, 0), Vector3(4, 0.42, 4), KOP_[1 + i % 3], "kop%d" % i)
	_kleur(q + Vector3(0, 1.5, 0), Vector3(1.25, 0.6, 1.25), THEE, "kop%d" % i)
	_staf(q + Vector3(1.3, 0.5, 1.3), q + Vector3(1.9, -0.3, 1.9), 0.42, 0.42, KOP_[0], "kop%d" % i, 0.2)

func _vast() -> void:
	_T = Transform3D.IDENTITY
	if p.get("leeg", 0):
		for i in 2: _kopje(_hand(2 + i) + Vector3(0.8, 2.6, 0), i)
		return
	var m := (_hand(2) + _hand(3)) * 0.5 + Vector3(1.8, 1.5, 0)
	_T = Transform3D(Basis(Vector3.RIGHT, float(p.get("scheef_blad", 0.0))), m)
	for x: float in [-2.6, 0.0, 2.6]: _staf(Vector3(x, 0, -8.4), Vector3(x, 0, 8.4), 0.95, 0.95, HOUT[0], "blad", 0.5)
	for z: float in [-9.0, 9.0]: _staf(Vector3(-2.6, 0.5, z), Vector3(2.6, 0.5, z), 1.0, 1.0, HOUT[1], "rand%d" % int(z))
	for z: float in [-5.0, 0.6, 5.4]: _kleur(Vector3(3.4, 0, z), Vector3(1.2, 1.4, 1.3), VERF[0], "blad")      # een streep verf op de rand: het is een bord
	var i := 0
	for q: Array in [[-1.3, -5.8], [-1.3, 0.0], [-1.3, 5.8], [1.7, -3.0], [1.7, 3.0]]:
		_kopje(Vector3(q[0], 2.2, q[1]), i)
		i += 1
	var k := 0.8 if str(p["naam"]) in ["praatB", "loopB", "blijB", "knipper", "geeft_praatB"] else 0.0
	for z: float in [-5.8, 0.0, 5.8]: _staf(Vector3(-1.3, 5.0 + k, z), Vector3(-1.5, 6.8 + k, z + (0.9 if k > 0.0 else -0.9)), 0.42, 0.3, DAMP, "damp%d" % int(z))
	_T = Transform3D.IDENTITY

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	if p.get("tongetje", 0): _erop(img, z, "bek", ["tt", "tt"], {"t": TONG_K}, o, spiegel, Vector2i(3, 2))
