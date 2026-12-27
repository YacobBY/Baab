# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://tests/dierproef.gd"
## De bakker van verhaal 5, de gans Chaira (gereedschap/kunst/kern/dieren/bakker*.gd): kan ze wat de vijf hoofdstukjes vragen, past ze achter haar toonbank en in haar luik, en is ze Chaa als ze slaapt?
const ACHTER := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "wijs", "wijs_praatA", "wijs_praatB", "wuifA", "wuifB", "hap1", "hap2", "gaapt", "dut", "slaaptA", "slaaptB", "slaapt_praatA", "slaapt_praatB",
	"roltA", "roltB", "geeft", "geeft_praatA", "geeft_praatB", "legt", "pakje", "pakje_praatA", "pakje_praatB", "zetA", "zetB", "klaptA", "klaptB", "strooitA", "strooitB", "veegtA", "veegtB", "trots", "trots_praatA", "trots_praatB"]
const EERST := ["gooitA", "gooitB", "vangt", "zwartbrood", "zwartbrood_praatA", "zwartbrood_praatB"]      ## alleen in hoofdstukje 1
const HEEL := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wijs", "wuifA", "wuifB", "slaaptA", "slaaptB", "loopA", "loopM", "loopB"]
const HEEL_VOOR := ["klaptA", "klaptB", "geeft", "geeft_praatA", "pakje", "pakje_praatA", "trots", "trots_praatA", "veegtA", "veegtB", "zetA", "zetB"]
const GEVOEL := ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht", "slaap"]

static func _zeegroen(k: Color) -> bool: return k.h > 0.44 and k.h < 0.54 and k.s > 0.25 and k.v > 0.3
static func _oranje(k: Color) -> bool: return k.h > 0.05 and k.h < 0.11 and k.s > 0.6 and k.v > 0.7
static func _deeg(k: Color) -> bool: return k.h > 0.09 and k.h < 0.14 and k.s > 0.18 and k.s < 0.45 and k.v > 0.75

func test_elke_houding() -> void:
	_houdingen("bakker", ACHTER + EERST, [0, 3])
	_houdingen("bakker@vlag", ACHTER, [0, 3])
	for wie: String in ["bakker@heel", "bakker@vlagheel"]:
		_houdingen(wie, HEEL, [0, 1, 2, 3])
		_houdingen(wie, HEEL_VOOR, [0, 3])
	_houdingen("bakker@slaap", ["rust", "slaaptA", "slaaptB", "bolA", "bolB", "bol_praatA", "bol_praatB", "achA", "achB", "bolletje"], [0, 3])

## Een luik is 60 breed en 66 hoog boven het blad: daar past ze in, met haar muts. Onder de rand (en zijn omlijning) zie je alleen haar vleugels en wat ze vasthoudt.
func test_achter_de_toonbank() -> void:
	for h: String in ACHTER + EERST:
		var v := _vak("bakker", h)
		waar(v.position.y >= (-66 if h != "gooitB" else -70), "%s: %d hoog boven het blad" % [h, -v.position.y])
		waar(v.end.y <= 20, "%s: haar vleugels blijven op het blad: %d" % [h, v.end.y])
		if v.end.y <= 1: continue                                               # haar vleugels zijn in de lucht: er komt niets onder de rand uit
		var img := _plaat("bakker", h)
		gelijk(_tel(img.get_region(Rect2i(0, 1 - v.position.y, img.get_width(), v.end.y - 1)), _zeegroen), 0, "%s: haar schort zit achter het blad" % h)
	for h: String in ["rust", "knipper", "praatA", "praatB", "slaaptA", "geeft"]: waar(_vak("bakker", h).size.x <= 54, "%s: %d breed" % [h, _vak("bakker", h).size.x])
	waar(_vak("bakker", "rust").end.y >= 6, "ze staat er met haar vleugels op")
	waar(_vak("bakker", "slaaptA").position.y > _vak("bakker", "rust").position.y + 6, "slaapt ze, dan zakt haar kop met haar muts")

func test_je_ziet_een_gans_met_een_muts() -> void:
	for wie: String in ["bakker", "bakker@heel"]: for r: int in [0, 3]:
		var img := _plaat(wie, "rust", r)
		waar(_tel(img, _oranje) >= 40, "%s: een oranje snavel: %d" % [wie, _tel(img, _oranje)])
		waar(_tel(img, _zeegroen) >= 100, "%s: haar schort: %d" % [wie, _tel(img, _zeegroen)])
		var top := img.get_region(Rect2i(0, 2, img.get_width(), 16))
		waar(_tel(top, func(k: Color) -> bool: return k.v > 0.85 and k.s < 0.12) > 200, "%s: een hoge witte muts" % wie)

## Zij heet Chaira: het vlaggetje steekt boven haar muts uit, van voren en van achteren.
func test_het_vlaggetje() -> void:
	for r in 4: waar(_vak("bakker@vlagheel", "rust", r).position.y < _vak("bakker@heel", "rust", r).position.y - 3, "het vlaggetje, van kant %d" % r)
	for r: int in [0, 3]: waar(_vak("bakker@vlag", "rust", r).position.y >= -74, "en het is niet te hoog: %d" % _vak("bakker@vlag", "rust", r).position.y)
	waar(_beeld("portretten/bakker", "bakker/neutraal/0").get_data() != _beeld("portretten/bakker@vlag", "bakker@vlag/neutraal/0").get_data(), "ook op haar portret")

func test_naast_jou() -> void:
	var konijn := _rechthoek("dieren/konijn", "konijn/rust/0")
	for r in 4:
		var v := _vak("bakker@heel", "rust", r)
		waar(v.size.x <= 56 and v.size.y <= 80 and v.end.y >= 2 and v.end.y <= 12, "slank, en met haar poten op de vloer: %s van kant %d" % [v, r])
		waar(v.size.x <= konijn.size.x + 6, "niet breder dan jij: %d" % v.size.x)

func test_portret() -> void:
	_portret("bakker", GEVOEL, ["0", "2"])
	_portret("bakker@vlag", GEVOEL, ["0", "2"])

# ------------------------------------------------------------------ Chaa

func _chaa() -> Rect2:
	var l: Array = _lees("dieren/bakker@slaap")[1]["rollen"]["bakker@slaap"]["letter"]
	return Rect2(l[0], l[1], l[2], l[3])

## Overal waar het kind schrijft is haar snavel, haar kop, haar hals, haar borst of haar buik; en het bolletje deeg ligt waar zijn lichtje hoort.
func test_chaa_past_over_haar_heen() -> void:
	for h: String in ["slaaptA", "slaaptB", "bolA", "bolB", "achA"]:
		var punten := _letter_past("chaa", _chaa(), "dieren/bakker@slaap", "bakker@slaap/%s/0" % h)
		gelijk(punten.size(), 1, "een lichtje")
		if not h.begins_with("bol"): continue
		var img := _plaat("bakker@slaap", h)
		var z: Vector2i = punten[0] - _vak("bakker@slaap", h).position
		for d: Vector2i in [Vector2i.ZERO, Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 1), Vector2i(0, -1)]: waar(_deeg(img.get_pixelv(z + d)), "%s: het lichtje ligt op het deeg (%s)" % [h, img.get_pixelv(z + d)])
	var los := _vak("bakker@slaap", "bolletje")
	waar(los.has_point(_letter_past("chaa", _chaa(), "dieren/bakker@slaap", "bakker@slaap/bolA/0")[0]), "en het losse bolletje ligt op dezelfde plek")

## De bocht is open naar rechts: tussen haar kop en haar rug zie je de lucht. Anders is het geen Chaa maar een ei.
func test_de_bocht_is_open() -> void:
	var v := _chaa()
	var img := _plaat("bakker@slaap", "slaaptA")
	var p := Vector2i((v.position + Vector2(v.size.x * 0.92, v.size.y * 0.42)).round()) - _vak("bakker@slaap", "slaaptA").position
	waar(img.get_pixelv(p).a < 0.5, "rechts van haar hals is het open: %s" % p)

func test_in_de_wereld() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	gelijk(PratendPortret.portret("bakker"), "bakker", "ze heeft een eigen portret")
	gelijk(PratendPortret.portret("bakker@vlag"), "bakker@vlag", "en een met het vlaggetje")
	var n: Node2D = w.zet_dier({"id": "bakker", "plaat": "bakker", "staplek": "midden"})
	waar(not n.mag_wippen(), "achter haar toonbank wipt ze niet op")
	for k in 4:
		n.kijkt = k
		n.houding = "rolt"
		waar(n.beeld() in ["roltA", "roltB"] and Platen.heeft("dieren", "bakker/%s/%d" % [n.beeld(), n.kant()]), "deeg rollen, kijkt %d: %s/%d" % [k, n.beeld(), n.kant()])
	n.houding = ""
	waar(n.vlak().encloses(n.gezicht()), "het spel weet waar haar ogen zijn")
	var slaap: Node2D = w.zet_dier({"id": "bakker", "plaat": "bakker@slaap", "staplek": "midden", "kijkt": 0})
	slaap.houding = "bol"
	for k in 4:
		slaap.kijkt = k
		gelijk(slaap.kant(), 0, "slaapt ze, dan draait ze niet om: dat is de letter")
	waar(slaap.beeld() in ["bolA", "bolB"], "met het bolletje: " + slaap.beeld())
	var heel: Node2D = w.zet_dier({"id": "bakker", "plaat": "bakker@heel", "staplek": "midden"})
	waar(heel.mag_wippen(), "voor de toonbank wel")
	waar(heel.vlak().encloses(heel.gezicht()), "en ook daar zijn haar ogen bekend")
	ruim_op()
