# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://tests/dierproef.gd"
## Qamar de ooievaar en het hondje (verhaal 6; gereedschap/kunst/kern/dieren/ooievaar*.gd en hondje.gd): heeft ze elke houding, is ze lang en slank, ligt Qaaf precies over haar heen met zijn twee lichtjes op de
## sterretjes, en past ze op de rand van de boot en op de paal?
const HEEL := ["rust", "knipper", "kijk", "praatA", "praatB", "wijs", "wuifA", "wuifB", "blijA", "blijB", "juichA", "juichB", "schrikA", "schrikB", "sip", "zit", "loopA", "loopM", "loopB", "hap1", "hap2", "slaaptA", "slaaptB",
	"klepperA", "klepperB", "kriebelA", "kriebelB", "honing", "slikA", "slikB", "een_poot", "een_poot_knipper", "een_poot_praatA", "een_poot_praatB", "een_poot_klepperA", "een_poot_klepperB", "veegtA", "veegtB", "gooitA", "gooitB",
	"kaartje", "kaartje_praatA", "kaartje_praatB", "durft_niet", "schudtA", "schudtB", "vliegtA", "vliegtB", "vliegA", "vliegB", "landt", "zit_praatA", "zit_praatB", "zit_klepperA", "zit_klepperB", "zit_gooitA", "zit_gooitB"]
const HOND := ["rust", "knipper", "kijk", "blijA", "blijB", "kwispeltA", "kwispeltB", "blaftA", "blaftB", "zit", "zitkwispeltA", "zitkwispeltB", "zitkijkA", "slaaptA", "slaaptB", "rolt0", "rolt1", "rolt2", "rolt3"]
const GEVOEL := ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht", "slaap"]

static func _rood(k: Color) -> bool: return (k.h > 0.97 or k.h < 0.05) and k.s > 0.55 and k.v > 0.5
static func _blauw(k: Color) -> bool: return k.h > 0.55 and k.h < 0.65 and k.s > 0.45
static func _zwart(k: Color) -> bool: return k.v < 0.5 and k.s < 0.3 and k.h > 0.6 and k.h < 0.75
static func _wit(k: Color) -> bool: return k.v > 0.85 and k.s < 0.12
static func _ster(k: Color) -> bool: return k.h > 0.10 and k.h < 0.16 and k.v > 0.9
static func _papier(k: Color) -> bool: return k.h > 0.08 and k.h < 0.16 and k.s > 0.11 and k.s < 0.40 and k.v > 0.85

func test_elke_houding() -> void:
	_houdingen("ooievaar", HEEL, [0, 1, 2, 3])
	_houdingen("ooievaar@kriebel", ["rust", "knipper", "kijk", "praatA", "praatB", "honing", "slikA", "slikB"], [0, 1, 2, 3])
	_houdingen("ooievaar@lus", ["rust", "knipper", "duizelA", "duizelB", "praatA", "praatB", "lusA", "lusB", "lus_praatA", "lus_praatB", "kriebelA", "kriebelB", "sterrenA", "sterrenB"], [0, 3])
	_houdingen("ooievaar@nest", ["rust", "knipper", "praatA", "praatB", "klepperA", "klepperB", "slaaptA", "slaaptB", "wuifA", "wuifB", "leeg"], [0, 1, 2, 3])
	_houdingen("hondje", HOND, [0, 1, 2, 3])

func test_je_ziet_een_ooievaar() -> void:
	for r: int in [0, 3]:
		var img := _plaat("ooievaar", "rust", r)
		waar(_tel(img, _wit) > 350, "wit: %d" % _tel(img, _wit))
		waar(_tel(img, _rood) > 150, "een rode snavel en rode poten: %d" % _tel(img, _rood))
		waar(_tel(img, _zwart) > 60, "zwarte slagpennen: %d" % _tel(img, _zwart))
		waar(_tel(img, _blauw) > 40, "haar sjaal: %d" % _tel(img, _blauw))
	var v := _vak("ooievaar", "rust")
	waar(v.size.y > v.size.x and v.size.y >= 58, "lang en slank: %s" % v)

## Op de rand van de boot is ze hoogstens 60 hoog, en op de paal komt ze niet boven de bovenrand van een tablet uit (72 boven het plankje); alleen klapperend mag haar snavel hoger.
func test_ze_past() -> void:
	for h: String in ["zit", "zit_praatA", "zit_praatB", "zit_gooitA", "zit_gooitB"]: waar(_vak("ooievaar", h).position.y >= -60, "op de rand, %s: %d" % [h, _vak("ooievaar", h).position.y])
	for h: String in ["een_poot", "een_poot_praatA", "een_poot_praatB", "een_poot_knipper"]: waar(_vak("ooievaar", h).position.y >= -72, "op de paal, %s: %d" % [h, _vak("ooievaar", h).position.y])
	for r in 4: waar(_vak("ooievaar@lus", "rust", r).size.x <= 60, "zittend is ze hoogstens 60 breed")
	waar(_vak("ooievaar@nest", "rust").size.y <= 56 and _vak("ooievaar@nest", "leeg").size.x <= 50, "het nest past boven op de toren: %s" % _vak("ooievaar@nest", "leeg"))
	waar(_vak("ooievaar", "klepperA").position.y < _vak("ooievaar", "rust").position.y - 8, "klappert ze, dan wijst haar snavel naar de lucht")

func test_het_kaartje() -> void:
	for r: int in [0, 3]:
		var a := Platen.anker("dieren", "ooievaar/kaartje", "kaart", r)
		waar(a != Vector2.INF, "het spel weet waar het kaartje hangt")
		var o := Vector2i(a) - _vak("ooievaar", "kaartje", r).position
		waar(_tel(_plaat("ooievaar", "kaartje", r).get_region(Rect2i(o - Vector2i(10, 6), Vector2i(20, 12))), _papier) > 190, "kant %d: 20 bij 12 leeg papier" % r)
	waar(_tel(_plaat("ooievaar", "een_poot"), _papier) < 12, "op de paal draagt ze het niet: daar hangt het aan een touwtje")

# ------------------------------------------------------------------ Qaaf

func _qaaf() -> Rect2:
	var l: Array = _lees("dieren/ooievaar@lus")[1]["rollen"]["ooievaar@lus"]["letter"]
	return Rect2(l[0], l[1], l[2], l[3])

## Overal waar het kind schrijft is haar hals, haar kop, haar borst, haar buik of haar vleugel; en de sterretjes hangen op de twee lichtjes.
func test_qaaf_past_over_haar_heen() -> void:
	for h: String in ["rust", "knipper", "lusA", "lusB", "kriebelB", "praatA"]:
		var punten := _letter_past("qaaf", _qaaf(), "dieren/ooievaar@lus", "ooievaar@lus/%s/0" % h)
		gelijk(punten.size(), 2, "twee lichtjes")
		var vak := _vak("ooievaar@lus", h)
		for q: Vector2i in punten:
			if h in ["rust", "knipper", "praatA"]: waar(_ster(_plaat("ooievaar@lus", h).get_pixelv(q - vak.position)), "%s: op %s hangt een sterretje" % [h, q])
			else: waar(not vak.has_point(q) or _plaat("ooievaar@lus", h).get_pixelv(q - vak.position).a < 0.5, "%s: daar is plaats voor een lichtje" % h)
	var los := _vak("ooievaar@lus", "sterrenA")
	for q: Vector2i in _letter_past("qaaf", _qaaf(), "dieren/ooievaar@lus", "ooievaar@lus/rust/0"): waar(los.has_point(q), "de losse sterretjes hangen op dezelfde plek")

## Tussen haar kop en de punt van haar vleugel is het open: anders is het geen Qaaf maar een ei.
func test_de_kom_is_open() -> void:
	var v := _qaaf()
	var img := _plaat("ooievaar@lus", "lusA")
	var o := _vak("ooievaar@lus", "lusA").position
	var p := Vector2i((v.position + Vector2(v.size.x * 0.36, v.size.y * 0.33)).round()) - o
	waar(img.get_pixelv(p).a < 0.5, "boven haar snavel zie je de lucht: %s" % p)

func test_het_hondje_is_klein() -> void:
	var stip := _rechthoek("dieren/stip", "stip/rust/0")
	for h: String in ["rust", "zit"]:
		var v := _vak("hondje", h)
		waar(v.size.x <= 34 and v.size.y <= 28 and v.size.y < stip.size.y, "%s: %s" % [h, v])

func test_portret() -> void:
	_portret("ooievaar", GEVOEL + ["klepper"], ["0", "2"])
	_portret("ooievaar@kriebel", ["neutraal", "blij", "schrik"], ["0", "2"])

func test_in_de_wereld() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	for wie: String in ["ooievaar", "ooievaar@kriebel", "ooievaar@nest", "hondje"]:
		var n: Node2D = w.zet_dier({"id": wie.get_slice("@", 0), "plaat": wie, "staplek": "midden"})
		gelijk(n.atlas(), wie, wie + " staat er")
		waar(n.vlak().encloses(n.gezicht()), wie + ": het spel weet waar de ogen zijn")
		waar(n.mag_wippen() == (wie != "ooievaar@nest"), wie + ": in haar nest wipt ze niet op")
	var o: Node2D = w.zet_dier({"id": "ooievaar", "plaat": "ooievaar", "staplek": "midden"})
	o.houding = "klepper"
	waar(o.beeld() in ["klepperA", "klepperB"], o.beeld())
	o.houding = "zit"
	waar(o.heeft("zitpraatA") and o.heeft("zitklepperA"), "zit ze op de rand, dan praat en klappert ze ook")
	var lus: Node2D = w.zet_dier({"id": "ooievaar", "plaat": "ooievaar@lus", "staplek": "midden"})
	for k in 4:
		lus.kijkt = k
		gelijk(lus.kant(), 0, "ze draait niet om: dat is de letter")
	waar(lus.vlak().encloses(lus.gezicht()), "en ook daar zijn haar ogen bekend")
	ruim_op()
