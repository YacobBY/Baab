# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://tests/dierproef.gd"
## De goudsmid van verhaal 5, een mol (gereedschap/kunst/kern/dieren/goudsmid*.gd): zie je zijn bril, en of die vol zand zit; past hij in het gat, naast jou en op zijn krukje?
const HEEL := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "wijs", "wuifA", "wuifB", "zit", "slaaptA", "slaaptB", "loopA", "loopM", "loopB"]
const HEEL_VOOR := ["voeltA", "voeltB", "voelt_praatA", "voelt_praatB", "buigt", "knijpt", "knijpt_praatA", "knijpt_praatB", "geeft", "geeft_praatA", "geeft_praatB", "watA", "watB", "gooitA", "gooitB", "plank", "plank_praatA", "plank_praatB"]
const ZAND := ["rust", "kijk", "praatA", "praatB", "blijA", "blijB", "loopA", "loopM", "loopB", "voeltA", "voeltB", "voelt_praatA", "voelt_praatB", "buigt", "plank"]
const HOOPJE := ["rust", "kijk", "praatA", "praatB", "neusA", "neusB", "bril", "bril_praatA", "bril_praatB", "duiktA", "duiktB", "leeg", "voeltA", "voeltB", "schrikA", "schrikB"]
const KRUK := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wijs", "watA", "watB", "geeft", "geeft_praatA", "geeft_praatB", "gooitA", "gooitB"]
const GEVOEL := ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht"]
const PUPIL := Color("#2E222B")

static func _pupil(k: Color) -> bool: return absf(k.r - PUPIL.r) < 0.02 and absf(k.g - PUPIL.g) < 0.02 and absf(k.b - PUPIL.b) < 0.02
static func _montuur(k: Color) -> bool: return k.h > 0.09 and k.h < 0.13 and k.s > 0.70 and k.v > 0.80
static func _roze(k: Color) -> bool: return (k.h > 0.93 or k.h < 0.03) and k.s > 0.18 and k.v > 0.75
static func _zand(k: Color) -> bool: return k.h > 0.08 and k.h < 0.13 and k.s > 0.28 and k.s < 0.55 and k.v > 0.7

func test_elke_houding() -> void:
	_houdingen("goudsmid", HEEL, [0, 1, 2, 3])
	_houdingen("goudsmid", HEEL_VOOR, [0, 3])
	_houdingen("goudsmid@zand", ZAND, [0, 3])
	_houdingen("goudsmid@hoopje", HOOPJE, [0, 3])
	_houdingen("goudsmid@kruk", KRUK, [0, 3])

## Schoon: twee ronde ogen in een gouden bril. Vol zand: de bril is er nog, en je ziet geen ogen. Bij "maadhaa?!" zijn ze nog groter.
func test_zijn_bril() -> void:
	for r: int in [0, 3]:
		for wie: String in ["goudsmid", "goudsmid@kruk"]: waar(_tel(_plaat(wie, "rust", r), _pupil) >= 24, "%s kijkt, kant %d: %d" % [wie, r, _tel(_plaat(wie, "rust", r), _pupil)])
		for wie: String in ["goudsmid", "goudsmid@zand", "goudsmid@hoopje"]: waar(_tel(_plaat(wie, "rust", r), _montuur) >= 30, "%s heeft een gouden bril, kant %d: %d" % [wie, r, _tel(_plaat(wie, "rust", r), _montuur)])
		for wie: String in ["goudsmid@zand", "goudsmid@hoopje"]: gelijk(_tel(_plaat(wie, "rust", r), _pupil), 0, "%s ziet niets" % wie)
	waar(_tel(_plaat("goudsmid", "watA"), _pupil) > _tel(_plaat("goudsmid", "rust"), _pupil) + 10, "wat?! met grote ogen")

## Tast hij rond, dan steekt zijn poot over de rand heen.
func test_uit_het_zand() -> void:
	for h: String in HOOPJE:
		var v := _vak("goudsmid@hoopje", h)
		waar(v.size.x <= (48 if not h.begins_with("voelt") else 56) and v.position.x >= -26, "%s past in een gat van 44: %s" % [h, v])
		waar(_tel(_plaat("goudsmid@hoopje", h), _zand) > 250, h + ": het hoopje zit erbij")
	var leeg := _tel(_plaat("goudsmid@hoopje", "leeg"), _roze)
	gelijk(leeg, 0, "leeg is leeg")
	waar(_tel(_plaat("goudsmid@hoopje", "neusA"), _roze) >= 40, "een roze neus en twee poten: %d" % _tel(_plaat("goudsmid@hoopje", "neusA"), _roze))
	waar(_vak("goudsmid@hoopje", "neusA").position.y > _vak("goudsmid@hoopje", "bril").position.y and _vak("goudsmid@hoopje", "bril").position.y > _vak("goudsmid@hoopje", "rust").position.y, "neus, bril, en dan de rest: hij komt steeds hoger")
	waar(_vak("goudsmid@hoopje", "duiktB").position.y > _vak("goudsmid@hoopje", "duiktA").position.y, "en hij gaat ook weer weg")

func test_maat() -> void:
	var stip := _rechthoek("dieren/stip", "stip/rust/0")
	for r in 4:
		var v := _vak("goudsmid", "rust", r)
		waar(v.size.x <= 44 and v.size.y <= 52 and v.size.y >= 36 and v.end.y >= 2 and v.end.y <= 12, "klein, en op de vloer: %s van kant %d" % [v, r])
		waar(absi(v.size.y - stip.size.y) <= 8, "zo groot als Stip: %d en %d" % [v.size.y, stip.size.y])
	waar(_vak("goudsmid@kruk", "rust").position.y < _vak("goudsmid", "rust").position.y - 4, "op zijn krukje zit hij hoger")

## Het stukje plank aan zijn rug steekt naast hem uit, met een plek om er letters op te zetten.
func test_het_stukje_plank() -> void:
	waar(_vak("goudsmid", "plank").size.x >= _vak("goudsmid", "rust").size.x + 12, "je ziet het")
	var a: Array = _lees("dieren/goudsmid")[1]["anker"]["goudsmid/plank"]["plank"]
	var z := Vector2i(a[0][0], a[0][1]) - _vak("goudsmid", "plank").position
	waar(Rect2i(Vector2i.ZERO, _vak("goudsmid", "plank").size).has_point(z) and _plaat("goudsmid", "plank").get_pixelv(z).a > 0.9, "het anker ligt op het beeld")

func test_portret() -> void:
	_portret("goudsmid", GEVOEL, ["0", "2"])
	_portret("goudsmid@zand", GEVOEL, ["0", "2"])
	for g: String in GEVOEL: waar(_tel(_beeld("portretten/goudsmid@zand", "goudsmid@zand/%s/0" % g), _zand) > 250, g + ": het zand ligt achter zijn glas")

func test_in_de_wereld() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	gelijk(PratendPortret.portret("goudsmid@zand"), "goudsmid@zand", "met zand op zijn bril heeft hij een eigen portret")
	gelijk(PratendPortret.portret("goudsmid"), "goudsmid", "en schoon ook")
	var n: Node2D = w.zet_dier({"id": "goudsmid", "plaat": "goudsmid@hoopje", "staplek": "midden"})
	waar(not n.mag_wippen(), "uit een hoopje wipt hij niet op")
	n.houding = "neus"
	waar(n.beeld() in ["neusA", "neusB"], "zijn neus snuft: " + n.beeld())
	for k in 4:
		n.kijkt = k
		waar(n.kant() in [0, 3], "je ziet hem daar altijd van voren")
	var heel: Node2D = w.zet_dier({"id": "goudsmid", "plaat": "goudsmid", "staplek": "midden"})
	heel.houding = "wat"
	waar(heel.beeld() in ["watA", "watB"], "maadhaa?!: " + heel.beeld())
	heel.houding = ""
	waar(heel.vlak().encloses(heel.gezicht()), "het spel weet waar zijn ogen zijn")
	ruim_op()
