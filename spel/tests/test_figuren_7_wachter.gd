# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://tests/dierproef.gd"
## De wachter van de lamp (verhaal 7; gereedschap/kunst/kern/dieren/wachter.gd, wachter@bril.gd, wachter@mand.gd en baba@wachter.gd): is hij de schildpad uit de toren, zie je zijn bril, past hij naast jou en Stip, en is hij langzaam?
const GEWOON := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "wijs", "wuifA", "wuifB", "loopA", "loopM", "loopB", "hap1", "hap2", "slaaptA", "slaaptB"]
const EIGEN := ["poot", "poot_praatA", "poot_praatB", "poot_knipper", "zit", "zit_praatA", "zitpraatA", "zitpraatB", "zitwuifA", "zitwuifB", "zitkijkA", "zitblijA", "zitblijB", "zithapA", "zithapB", "treeA", "treeB", "krabtA", "krabtB", "krabt_praatA", "krabt_praatB",
	"schuift", "schuift_praatA", "geeft", "geeft_praatA", "geeft_praatB", "krijtA", "krijtB", "olieA", "olieB", "strijktA", "strijktB", "draaitA", "draaitB", "verlegen", "verlegen_praatA", "verlegen_praatB", "snoeptA", "snoeptB", "trots", "trots_praatA", "glim"]
const MAND := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wuifA", "wuifB", "schrikA", "schrikB", "schild", "gluur", "nat", "nat_praatA", "nat_praatB", "klemA", "klemB", "klem_praatA", "klem_praatB", "leeg"]

static func _groen(k: Color) -> bool: return k.h > 0.20 and k.h < 0.40 and k.s > 0.18 and k.v > 0.45
static func _schild(k: Color) -> bool: return k.h > 0.04 and k.h < 0.10 and k.s > 0.3 and k.v > 0.35
static func _glas(k: Color) -> bool: return k.h > 0.48 and k.h < 0.60 and k.s > 0.06 and k.s < 0.3 and k.v > 0.85
static func _blad(k: Color) -> bool: return k.h > 0.08 and k.h < 0.14 and k.s > 0.15 and k.v > 0.85

func test_elke_houding() -> void:
	for wie: String in ["wachter", "wachter@bril"]: _houdingen(wie, GEWOON + EIGEN, [0, 1, 2, 3])
	_houdingen("wachter@mand", MAND, [0, 3])
	_houdingen("baba@wachter", ["rust", "kijk", "praatA", "praatB", "wijd", "wijd_praatA", "wijd_praatB", "loopA", "loopM", "loopB", "wachter_praatA", "wachter_praatB"], [0, 1, 2, 3])

func test_portret() -> void:
	for wie: String in ["wachter", "wachter@bril"]: _portret(wie, ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht", "slaap"], ["0", "1", "2"])

## Groen, met een bruin schild: dezelfde kleuren als het schildpadje in de toren.
func test_hij_is_de_schildpad_uit_de_toren() -> void:
	for h: String in ["rust", "poot", "wuifA"]: for r: int in 4:
		var img := _plaat("wachter", h, r)
		waar(_tel(img, _groen) > 200, "%s kant %d: %d groen" % [h, r, _tel(img, _groen)])
		waar(_tel(img, _schild) > 100, "%s kant %d: %d schild" % [h, r, _tel(img, _schild)])

## Zijn bril staat de hele tijd op zijn kop, en je ziet hem ook op een kleine telefoon; pas in hoofdstukje 3 staat hij op zijn neus.
func test_de_bril() -> void:
	for h: String in GEWOON + ["poot", "krabtA", "treeA", "snoeptA"]:
		waar(_tel(_plaat("wachter", h), _glas) >= 14, "%s: je ziet zijn glazen (%d)" % [h, _tel(_plaat("wachter", h), _glas)])
	for h: String in ["rust", "praatA", "gluur", "wuifA", "nat"]: waar(_tel(_plaat("wachter@mand", h), _glas) >= 14, "ook in de mand: %s (%d)" % [h, _tel(_plaat("wachter@mand", h), _glas)])
	waar(_vak("wachter", "rust").position.y < _vak("wachter@bril", "rust").position.y - 2, "op zijn kop maakt hij hem hoger dan op zijn neus")
	waar(_plaat("wachter", "glim").get_data() != _plaat("wachter", "rust").get_data(), "af en toe glimt hij")

## Slank en niet te groot: ongeveer zo groot als Baba, en Baba met hem op zijn rug past nog onder een deur.
func test_hij_past() -> void:
	var baba := _rechthoek("dieren/baba", "baba/rust/0")
	for wie: String in ["wachter", "wachter@bril"]: for h: String in GEWOON + EIGEN:
		var v := _vak(wie, h)
		waar(v.size.x <= 68 and v.size.y <= 70, "%s/%s: %s" % [wie, h, v])
	waar(absi(_vak("wachter", "rust").size.y - baba.size.y) <= 10, "naast Baba: %s en %s" % [_vak("wachter", "rust"), baba])
	waar(_vak("baba@wachter", "rust").size.x <= 62 and _vak("baba@wachter", "rust").size.y <= 84, "samen: %s" % _vak("baba@wachter", "rust"))
	for h: String in MAND: waar(_vak("wachter@mand", h).size.x <= 70 and _vak("wachter@mand", h).size.y <= 92, "de mand: %s %s" % [h, _vak("wachter@mand", h)])

## Eerst zie je alleen een schild, dan zijn kop.
func test_de_mand() -> void:
	waar(_tel(_plaat("wachter@mand", "schild"), _groen) == 0, "hij zit helemaal binnen")
	waar(_tel(_plaat("wachter@mand", "gluur"), _groen) > 40, "zijn kop komt eruit")
	waar(_tel(_plaat("wachter@mand", "rust"), _groen) > _tel(_plaat("wachter@mand", "gluur"), _groen) + 60, "en dan de rest")
	waar(_tel(_plaat("wachter@mand", "leeg"), _groen) == 0, "zonder hem is hij leeg")
	gelijk(_vak("wachter@mand", "leeg").end.y, _vak("wachter@mand", "rust").end.y, "de mand hangt even hoog")

## Het lege bordje dat hij aan jou geeft: daar is plaats voor letters.
func test_het_bordje() -> void:
	for wie: String in ["wachter", "wachter@bril"]: for r: int in [0, 3]:
		var a := Platen.anker("dieren", wie + "/geeft", "bord", r)
		waar(a != Vector2.INF, "het spel weet waar het bordje is")
		var o := Vector2i(a) - _vak(wie, "geeft", r).position
		var n := _tel(_plaat(wie, "geeft", r).get_region(Rect2i(o - Vector2i(6, 3), Vector2i(12, 6))), _blad)
		waar(n > 60, "%s kant %d: leeg hout, %d van 72" % [wie, r, n])

func test_in_de_wereld() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	for plaat: String in ["wachter", "wachter@bril", "wachter@mand", "baba@wachter"]:
		var n: Node2D = w.zet_dier({"id": "baba" if plaat.begins_with("baba") else "wachter", "plaat": plaat, "staplek": "midden"})
		gelijk(n.atlas(), plaat, plaat + " staat er")
		waar(n.vlak().encloses(n.gezicht()), "%s: het spel weet waar zijn ogen zijn: %s in %s" % [plaat, n.gezicht(), n.vlak()])
	var hij: Node2D = w.zet_dier({"id": "wachter", "plaat": "wachter", "staplek": "midden"})
	hij.houding = "tree"
	waar(hij.beeld() in ["treeA", "treeB"], "een poot op de tree: " + hij.beeld())
	var nabil: Node2D = w.zet_dier({"id": "nabil", "plaat": "nabil", "staplek": "midden"})
	waar(hij._ms("wuif") >= 2 * nabil._ms("wuif"), "hij zwaait heel langzaam: %d ms, Nabil %d" % [hij._ms("wuif"), nabil._ms("wuif")])
	hij.houding = "zit"
	for wat: String in ["wuif", "praat", "blij", "schrik", "kijk", "wijs", "hap"]: waar(hij.heeft("zit%sA" % wat), "zittend kan hij ook: " + wat)
	ruim_op()
