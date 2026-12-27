# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://tests/dierproef.gd"
## Wie er al was, in de nieuwe houdingen van verhaal 6, en het plaatje van de keel (onderdelen/spul18.gd): is iemand met iets erbij nog net zo groot, zie je het zwemvest, de lap en het touw, en laat elke klank in haar
## keel iets anders zien?
const ZIT := ["zit", "zitpraatA", "zitpraatB", "zitwuifA", "zitwuifB", "zitblijA", "zitblijB", "zitkijkA", "zitkijkB", "zitwijsA", "zitschrikA", "zitschrikB"]
const LOOP := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB"]
const NABIL := ["schrijftA", "schrijftB", "schrijft_praatA", "schrijft_praatB", "likt", "ernstig", "bangA", "bangB", "bang_praatA", "bang_praatB", "sleutelA", "sleutelB", "sleutel_praatA", "sleutel_praatB", "krak", "duwtA", "duwtB", "trots", "trots_praatA", "trots_praatB"]
const KLANK := ["haa", "haa_dik", "kaaf", "qaaf", "ajn", "ghajn"]

static func _oranje(k: Color) -> bool: return k.h > 0.03 and k.h < 0.08 and k.s > 0.62 and k.v > 0.75
static func _touw(k: Color) -> bool: return k.h > 0.08 and k.h < 0.13 and k.s > 0.28 and k.s < 0.6 and k.v > 0.75
static func _papier(k: Color) -> bool: return k.h > 0.09 and k.h < 0.15 and k.s > 0.04 and k.s < 0.25 and k.v > 0.88
static func _lichtblauw(k: Color) -> bool: return k.h > 0.48 and k.h < 0.60 and k.s > 0.15 and k.v > 0.8

func test_elke_houding() -> void:
	_houdingen("konijn@zwemvest", LOOP + ZIT + ["wuifA", "wuifB", "wijs", "schrikA", "juichA", "loopA", "loopM", "loopB"], [0, 1, 2, 3])
	_houdingen("stip@zwemvest", LOOP + ZIT + ["wuifA", "wuifB", "wijs", "luistert", "hupA", "hupB", "hupC", "hupD"], [0, 1, 2, 3])
	_houdingen("baba@haak", LOOP + ["poetstA", "poetstB", "poetst_praatA", "poetst_praatB", "ademtA", "ademtB", "laat_zien", "wuifA", "wuifB", "loopA", "loopM", "loopB", "zit", "zitpraatA", "zitpraatB", "zitwuifA", "zitwuifB", "zitpoetstA", "zitpoetstB", "zitademtA", "zitademtB", "zitblijA", "zitblijB"], [0, 1, 2, 3])
	_houdingen("baba@fontein", LOOP + ["zit", "zitpraatA", "zitpraatB", "zitblijA", "zitblijB", "zitkijkA"], [0, 1, 2, 3])
	_houdingen("baba@druipt", LOOP + ["zit", "zitpraatA", "zitpraatB", "zitblijA", "zitblijB", "zitkijkA"], [0, 1, 2, 3])
	_houdingen("baba@rand", ["rust", "knipper", "praatA", "praatB", "zit", "zitpraatA", "zitpraatB", "zitwuifA", "zitwuifB", "zitkijkA", "zitkijkB", "zitblijA", "zitblijB"], [0, 1, 2, 3])
	waar(not Platen.heeft("dieren", "baba/zit_praatA/0"), "gewone Baba zit in de eerdere verhalen nog net zo als eerst")
	_houdingen("rana@mast", LOOP + ["hijstA", "hijstB", "klaar"], [0, 1, 2, 3])
	_houdingen("rana@zeil", LOOP + ["loopA", "loopM", "loopB"], [0, 1, 2, 3])
	_houdingen("nabil@lijst", LOOP + ["wuifA", "wuifB", "schrijftA", "schrijftB", "laat_zien", "laat_zien_praatA", "laat_zien_praatB", "slaaptA", "slaaptB"], [0, 3])
	for h: String in NABIL: for r: int in [0, 3]: waar(Platen.heeft("dieren", "nabil/%s/%d" % [h, r]), "het spel vindt nabil/%s/%d vanzelf, in zijn eigen vel" % [h, r])

func test_net_zo_groot() -> void:
	for q: Array in [["konijn", "konijn@zwemvest"], ["stip", "stip@zwemvest"], ["baba", "baba@haak"]]:
		for r: int in [0, 3]:
			var a := _rechthoek("dieren/" + q[0], q[0] + "/rust/%d" % r)
			var b := _vak(q[1], "rust", r)
			waar(absi(a.size.y - b.size.y) <= 4 and absi(a.end.y - b.end.y) <= 4 and absi(a.size.x - b.size.x) <= 8, "%s is zo groot als zonder, en staat op dezelfde vloer: %s en %s" % [q[1], a, b])

## De rand van de boot dekt hun voeten af (drie rijen boven hun voetpunt): het vest moet je dan nog zien.
func test_het_zwemvest_zie_je_boven_de_rand() -> void:
	for wie: String in ["konijn@zwemvest", "stip@zwemvest"]: for h: String in ["zit", "zitwuifA", "zitpraatA"]: for r: int in [0, 3]:
		var img := _plaat(wie, h, r)
		var boven := img.get_region(Rect2i(0, 0, img.get_width(), -3 - _vak(wie, h, r).position.y))
		waar(_tel(boven, _oranje) >= (22 if wie.begins_with("stip") else 40), "%s/%s kant %d: %d oranje beeldpunten" % [wie, h, r, _tel(boven, _oranje)])

func test_stip_springt_gewoon_verder() -> void:
	waar(Hup.kan("stip@zwemvest"), "ze springt")
	for h: String in LOOP + ZIT: waar(Platen.anker("dieren", "stip@zwemvest/" + h, "stip", 0) != Vector2.INF, h + ": het spel weet waar haar gouden stip is")

## Baba's lap komt bij de haak (24 opzij), en hoog genoeg.
func test_baba_poetst() -> void:
	for h: String in ["poetstA", "poetstB"]: waar(_vak("baba@haak", h, 3).position.x <= -22, "%s: %s" % [h, _vak("baba@haak", h, 3)])
	for r: int in [0, 3]: waar(_plaat("baba@haak", "ademtB", r).get_data() != _plaat("baba@haak", "ademtA", r).get_data(), "een teug, en dan haa")

func test_rana_heeft_een_touw() -> void:
	for h: String in ["rust", "hijstA", "hijstB"]: waar(_tel(_plaat("rana@mast", h), _touw) > 50, "%s: %d" % [h, _tel(_plaat("rana@mast", h), _touw)])
	waar(_vak("rana@mast", "rust").position.y <= -40, "en het gaat recht omhoog")

func test_nabil_laat_zijn_lijst_zien() -> void:
	for r: int in [0, 3]:
		var a := Platen.anker("dieren", "nabil@lijst/laat_zien", "lijst", r)
		waar(a != Vector2.INF, "het spel weet waar zijn lijst is")
		var o := Vector2i(a) - _vak("nabil@lijst", "laat_zien", r).position
		waar(_tel(_plaat("nabil@lijst", "laat_zien", r).get_region(Rect2i(o - Vector2i(8, 5), Vector2i(16, 10))), _papier) > 100, "kant %d: leeg papier, %d" % [r, _tel(_plaat("nabil@lijst", "laat_zien", r).get_region(Rect2i(o - Vector2i(8, 5), Vector2i(16, 10))), _papier)])

# ------------------------------------------------------------------ de keel

func _keel(klank: String, beeld: String) -> Image: return _beeld("spul18", "snuit/keel_%s_%s" % [klank, beeld])

func test_het_plaatje_van_de_keel() -> void:
	var alle := {}
	for k: String in KLANK:
		for b: String in ["rust", "0", "1", "2"]:
			gelijk(_rechthoek("spul18", "snuit/keel_%s_%s" % [k, b]).size, Vector2i(112, 104), "%s_%s is zo groot als de andere snuiten" % [k, b])
			waar(Platen.heeft("spul", "snuit/keel_%s_%s" % [k, b]), "r.snuit vindt het")
		waar(_keel(k, "rust").get_data() == _keel("haa", "rust").get_data(), k + ": het begint steeds met dezelfde snuit")
		waar(_keel(k, "1").get_data() != _keel(k, "2").get_data() and _keel(k, "0").get_data() != _keel(k, "1").get_data(), k + ": het beweegt")
		waar(_tel(_keel(k, "0"), _lichtblauw) > 25, "%s: er brandt een blauw lichtje (%d)" % [k, _tel(_keel(k, "0"), _lichtblauw)])
		waar(not alle.has(_keel(k, "0").get_data()), "%s ziet er anders uit dan %s" % [k, alle.get(_keel(k, "0").get_data(), "")])
		alle[_keel(k, "0").get_data()] = k

## Zo breed is het gangetje op rij 84: wijd open bij de lichte Haa, smal bij de diepe, en dicht bij Ajn.
func test_het_gangetje() -> void:
	var breed := func(k: String) -> int: return _tel(_keel(k, "0").get_region(Rect2i(66, 84, 34, 1)), func(q: Color) -> bool: return q.v < 0.55 and (q.h > 0.88 or q.h < 0.04))
	var w := [breed.call("haa"), breed.call("haa_dik"), breed.call("ajn")]
	waar(w[0] > w[1] * 2 and w[1] > w[2] and w[2] <= 3, "haa, de diepe haa, ajn: %s" % [w])

func test_in_de_wereld() -> void:
	var h := await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "kade"}.merged(Reis.SPELERS))
	for q: Array in [["nabil", "nabil", "bang"], ["nabil", "nabil", "sleutel"], ["nabil", "nabil@lijst", "schrijft"], ["baba", "baba@haak", "poetst"], ["baba", "baba@fontein", "praat"], ["baba", "baba@druipt", "praat"], ["rana", "rana@mast", "hijst"], ["rana", "rana@zeil", "praat"]]:
		var n: Node2D = w.zet_dier({"id": q[0], "plaat": q[1], "staplek": "midden"})
		gelijk(n.atlas(), q[1], q[1] + " staat er")
		waar(n.vlak().encloses(n.gezicht()), q[1] + ": het spel weet waar de ogen zijn")
		n.houding = q[2]
		waar(n.beeld() in [q[2] + "A", q[2] + "B"], "%s: %s" % [q[1], n.beeld()])
	var jij: Node2D = w.zet_dier({"id": "jij", "plaat": "konijn@zwemvest", "staplek": "midden"})
	jij.houding = "zit"
	for wat: String in ["wuif", "praat", "blij", "schrik", "kijk", "wijs"]: waar(jij.heeft("zit%sA" % wat), "in de boot kan jij ook: " + wat)
	ruim_op()
