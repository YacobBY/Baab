# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://tests/dierproef.gd"
## Wie er al was, in de nieuwe houdingen van verhaal 7, met oma, de schaduwdans en de twee snuiten voor dun en dik (gereedschap/kunst/kern/dieren/, onderdelen/figuren20.gd en spul20.gd).
const LOOP := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "loopA", "loopM", "loopB"]
const STIP := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "juichA", "juichB", "wuifA", "wuifB", "wijs", "zit", "sip", "luistert", "teltA", "teltB", "hupA", "hupB", "hupC", "hupD", "leest", "zwaait", "tikt"]
const DANST := ["jij", "stip", "baba", "nabil", "rana", "noera", "yara", "tuinman", "haan", "leeuw", "beer", "wasbeer", "bakker", "goudsmid", "qamar", "hondje", "wachter", "oma"]
const SNUIT := ["dun", "dik", "dun_tik", "dik_tik", "dun_th", "dik_th"]

static func _hout(k: Color) -> bool: return k.h > 0.06 and k.h < 0.13 and k.s > 0.25 and k.s < 0.55 and k.v > 0.75
static func _touw(k: Color) -> bool: return k.h > 0.08 and k.h < 0.13 and k.s > 0.28 and k.s < 0.6 and k.v > 0.75
static func _oranje(k: Color) -> bool: return k.h > 0.03 and k.h < 0.08 and k.s > 0.62 and k.v > 0.75
static func _ei(k: Color) -> bool: return k.h > 0.10 and k.h < 0.17 and k.s > 0.12 and k.v > 0.95
static func _donker(k: Color) -> bool: return k.v < 0.58 and k.s > 0.5 and (k.h > 0.88 or k.h < 0.04)

func test_elke_houding() -> void:
	_houdingen("oma", LOOP + ["wuifA", "wuifB", "zit", "zitwuifA", "zitwuifB", "zitkijkA", "zitblijA", "zitblijB", "theeA", "theeB"], [0, 1, 2, 3])
	_houdingen("baba@dicht", LOOP + ["oog_praatA", "oog_praatB", "wijd", "wijd_praatA", "wijd_praatB", "zit", "zitpraatA", "zitpraatB", "zitkijkA"], [0, 1, 2, 3])
	_houdingen("baba@zwemvest", ["rust", "zit", "zitpraatA", "zitpraatB", "zitkijkA", "zitblijA", "zitblijB"], [0, 1, 2, 3])
	_houdingen("baba@bol", LOOP + ["pofA", "pofB", "bord", "bord_praatA", "bord_praatB"], [0, 1, 2, 3])
	_houdingen("baba@dun", LOOP + ["schudtA", "schudtB", "zit"], [0, 1, 2, 3])
	_houdingen("baba@trommel", LOOP, [0, 1, 2, 3])
	_houdingen("baba@deur", ["rust", "knipper", "kijk", "praatA", "praatB", "gaaptA", "gaaptB", "half", "half_praatA", "half_praatB", "slaaptA", "slaaptB", "slaapt_praatA", "slaapt_praatB", "lacht"], [0, 3])
	for wie: String in ["baba", "stip", "konijn"]: _houdingen(wie + "@leuning", ["rust", "knipper", "roetsjA", "roetsjB"], [0, 3])
	_houdingen("nabil@touw", ["rust", "knipper", "kijk", "praatA", "praatB", "schrikA", "schrikB", "hijstA", "hijstB", "roltA", "roltB"], [0, 3])
	_houdingen("hondje@touw", ["rust", "kwispeltA", "kwispeltB", "trektA", "trektB", "zit"], [0, 1, 2, 3])
	_houdingen("stip@bordje", STIP, [0, 1, 2, 3])
	_houdingen("stip@snoep", ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "kauwtA", "kauwtB"], [0, 1, 2, 3])
	_houdingen("leeuw@raam", ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "blij_praatA", "blij_praatB", "knikA", "knikB", "zakt1", "zakt2"], [0, 3])

func test_portret() -> void:
	for wie: String in ["stip@bordje", "stip@snoep"]:
		_portret(wie, ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht"], ["0", "1"])
		waar(_beeld("portretten/" + wie, wie + "/neutraal/0").get_data() != _beeld("portretten/stip", "stip/neutraal/0").get_data(), wie + " ziet er anders uit dan gewoon")

# ------------------------------------------------------------------ Baba

## Na de golf is hij dun, na het luikje is hij een bal; zijn voeten staan steeds op dezelfde vloer.
func test_baba_dun_en_rond() -> void:
	var opp := func(wie: String) -> int: return _tel(_plaat(wie, "rust"), func(_k: Color) -> bool: return true)
	var gewoon := _tel(_beeld("dieren/baba", "baba/rust/0"), func(_k: Color) -> bool: return true)
	waar(opp.call("baba@dun") < gewoon * 0.95, "nat is hij dun: %d, gewoon %d" % [opp.call("baba@dun"), gewoon])
	waar(opp.call("baba@bol") > gewoon * 1.3, "en droog is hij een bal: %d" % opp.call("baba@bol"))
	waar(_vak("baba@bol", "rust").size.x <= 72, "maar hij past nog: %s" % _vak("baba@bol", "rust"))
	for wie: String in ["baba@dun", "baba@bol", "baba@dicht", "baba@trommel"]: waar(absi(_vak(wie, "rust").end.y - _rechthoek("dieren/baba", "baba/rust/0").end.y) <= 4, wie + " staat op dezelfde vloer: %s" % _vak(wie, "rust"))

func test_het_zwemvest_zie_je_boven_de_rand() -> void:
	for h: String in ["zit", "zitpraatA", "zitkijkA"]: for r: int in [0, 3]:
		var img := _plaat("baba@zwemvest", h, r)
		var boven := img.get_region(Rect2i(0, 0, img.get_width(), -9 - _vak("baba@zwemvest", h, r).position.y))
		waar(_tel(boven, _oranje) >= 40, "%s kant %d: %d oranje" % [h, r, _tel(boven, _oranje)])

# ------------------------------------------------------------------ Stip, Nabil en het hondje

## Haar bordje heeft ze altijd om, ook op haar plank, en haar gouden stip zit waar hij zat.
func test_het_bordje_van_stip() -> void:
	for h: String in STIP + ["plank_rust", "plank_wijs", "plank_praatA"]: for r: int in [0, 3]:
		var a := Platen.anker("dieren", "stip@bordje/" + h, "bord", r)
		waar(a != Vector2.INF, h + ": het spel weet waar haar bordje is")
		var o := Vector2i(a) - _vak("stip@bordje", h, r).position
		if h == "leest": continue                                   # daar houdt ze het vast
		var n := _tel(_plaat("stip@bordje", h, r).get_region(Rect2i(o - Vector2i(3, 2), Vector2i(6, 4)).intersection(Rect2i(Vector2i.ZERO, _vak("stip@bordje", h, r).size))), _hout)
		waar(n >= 14, "%s kant %d: hout, %d van 24" % [h, r, n])
	for h: String in ["rust", "praatA", "wuifA", "hupB"]: for r: int in 4: gelijk(Platen.anker("dieren", "stip@bordje/" + h, "stip", r), Platen.anker("dieren", "stip/" + h, "stip", r), "%s kant %d: haar gouden stip zit waar hij zat" % [h, r])
	waar(Hup.kan("stip@bordje"), "ze springt gewoon verder")
	waar(Platen.heeft("dieren", "stip@bordjeplank/rust/0") or not _q("dieren/stip@bordje", "stip@bordjeplank/rust/0").is_empty(), "op haar plank heeft ze het ook")

## Ze tikt met het puntje van haar staart, hoog en opzij: zo raakt ze het puntje van de letter.
func test_stip_tikt() -> void:
	for r: int in [0, 3]:
		var t := Platen.anker("dieren", "stip@bordje/tikt", "stip", r)
		waar(t.y < -26.0 and absf(t.x) > 18.0, "kant %d: %s" % [r, t])
		waar((t.x < 0.0) == (r == 0), "aan de kant waar ze niet heen kijkt")

func test_het_touw() -> void:
	for h: String in ["rust", "hijstA", "hijstB"]:
		waar(_tel(_plaat("nabil@touw", h), _touw) > 60, "%s: %d" % [h, _tel(_plaat("nabil@touw", h), _touw)])
		for r: int in [0, 3]: waar(Platen.anker("dieren", "nabil@touw/" + h, "touw", r) != Vector2.INF, h + ": het spel weet waar het begint")
	waar(_vak("nabil@touw", "hijstB").position.y > _vak("nabil@touw", "hijstA").position.y, "hij trekt het omlaag")
	for r: int in 4: waar(Platen.anker("dieren", "hondje@touw/trektA", "touw", r) != Vector2.INF, "en waar het hondje het vasthoudt")

# ------------------------------------------------------------------ de schaduwen en de snuiten

func test_de_schaduwdans() -> void:
	var alle := {}
	for wie: String in DANST:
		for i in 4:
			var naam := "schaduw/%s#%d" % [wie, i]
			waar(Platen.heeft("figuren", naam), naam)
			var img := _beeld("figuren20", naam)
			var kleuren := {}
			for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a > 0.0: kleuren[img.get_pixel(x, y).to_html()] = true
			gelijk(kleuren.size(), 1, naam + " is een vlek van een kleur")
			waar(_rechthoek("figuren20", naam).end.y in range(-6, 24), naam + " staat op de vloer: %s" % _rechthoek("figuren20", naam))
		waar(_beeld("figuren20", "schaduw/%s#0" % wie).get_data() != _beeld("figuren20", "schaduw/%s#1" % wie).get_data(), wie + " danst")
		var s := _beeld("figuren20", "schaduw/%s#0" % wie).get_data()
		waar(not alle.has(s), wie + " is iemand anders dan " + str(alle.get(s, "")))
		alle[s] = wie
	waar(_rechthoek("figuren20", "schaduw/leeuw#0").size.y > _rechthoek("figuren20", "schaduw/stip#0").size.y * 2, "groot is groot, en klein is klein")

func test_het_kleine_spul() -> void:
	for n: String in ["raam/thee#0", "raam/thee#1", "oma/bootje#0", "oma/bootje#1", "oma/bootje_groot#0", "oma/bootje_groot#1", "wachter/ver#0", "wachter/ver#1", "wachter/ver#2", "wachter/wiel#0", "wachter/wiel#1", "schaduw/hommel#0", "schaduw/hommel#1"]: waar(Platen.heeft("figuren", n), n)
	waar(_rechthoek("figuren20", "raam/thee#0").end.y <= 0, "onder de vensterbank zie je niets")

## In een dunne mond past niets; in een dikke past een ei van licht, en die is veel holler.
func test_de_twee_snuiten() -> void:
	var beeld := func(n: String, b: String) -> Image: return _beeld("spul20", "snuit/%s_%s" % [n, b])
	for n: String in SNUIT:
		for b: String in ["rust", "0", "1", "2"]:
			gelijk(_rechthoek("spul20", "snuit/%s_%s" % [n, b]).size, Vector2i(112, 104), "%s_%s is zo groot als de andere snuiten" % [n, b])
			waar(Platen.heeft("spul", "snuit/%s_%s" % [n, b]), "r.snuit vindt het")
		waar(beeld.call(n, "1").get_data() != beeld.call(n, "2").get_data() and beeld.call(n, "0").get_data() != beeld.call(n, "1").get_data(), n + ": het beweegt")
		waar(beeld.call(n, "rust").get_data() == beeld.call("dun", "rust").get_data(), n + ": het begint steeds met dezelfde snuit")
	var ei := Rect2i(38, 52, 24, 30)
	for n: String in ["", "_tik", "_th"]:
		var dun := _tel((beeld.call("dun" + n, "0") as Image).get_region(ei), _ei)
		var dik := _tel((beeld.call("dik" + n, "0") as Image).get_region(ei), _ei)
		waar(dik > 150 and dun < 10, "het ei: dun%s %d, dik%s %d" % [n, dun, n, dik])
	var hol := func(n: String) -> int:
		var h := 0
		var img: Image = beeld.call(n, "0")
		for y in range(45, 95): if _donker(img.get_pixel(66, y)): h += 1
		return h
	waar(hol.call("dik") > hol.call("dun") + 4, "dik is hol: %d, dun is plat: %d" % [hol.call("dik"), hol.call("dun")])

func test_in_de_wereld() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	for q: Array in [["oma", "oma", "thee"], ["baba", "baba@dicht", "praat"], ["baba", "baba@zwemvest", "zit"], ["baba", "baba@bol", "pof"], ["baba", "baba@dun", "schudt"], ["baba", "baba@leuning", "roetsj"], ["baba", "baba@deur", "gaapt"], ["baba", "baba@trommel", "praat"],
			["nabil", "nabil@touw", "hijst"], ["hondje", "hondje@touw", "trekt"], ["maatje", "stip@bordje", "telt"], ["maatje", "stip@snoep", "kauwt"], ["maatje", "stip@leuning", "roetsj"], ["speler", "konijn@leuning", "roetsj"], ["leeuw", "leeuw@raam", "blij"]]:
		var n: Node2D = w.zet_dier({"id": "proef_" + str(q[0]), "plaat": q[1], "staplek": "midden"})
		gelijk(n.atlas(), q[1], q[1] + " staat er")
		waar(n.vlak().encloses(n.gezicht()), "%s: het spel weet waar de ogen zijn: %s in %s" % [q[1], n.gezicht(), n.vlak()])
		n.houding = q[2]
		waar(n.beeld() in [q[2], q[2] + "A", q[2] + "B"], "%s: %s" % [q[1], n.beeld()])
	ruim_op()
