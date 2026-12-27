# SPDX-License-Identifier: GPL-3.0-or-later
extends Bergproef
## Boven op de berg: kloppen de punten in berg.json met het beeld, telt een tik op precies dat wat Stip noemt, is het touw breed genoeg en vrij van de bel, begint het spoor bij het winkeltje en kun je het volgen, en
## doet berg.gd wat het zegt? Wat hij met test_brug.gd deelt staat in bergproef.gd.
const DINGEN := ["balk", "bel", "touw", "belbord", "hoopje", "spoor", "volk", "rook", "deurtjes", "fontein", "toren"]
const BEELDJES := ["bel#0", "bel#links", "bel#rechts", "touw#0", "touw#links", "touw#rechts", "belbord", "belbord#licht", "hoopje#0", "hoopje#komt0", "hoopje#komt1", "hoopje#schud0", "hoopje#gat", "spoor#0", "spoor#5", "volk#0", "volk#5", "rook#0", "rook#3", "deurtjes#dicht", "deurtjes#1", "fontein#hoog", "toren#duikt"]
const STRAKS := ["hoopje", "spoor", "volk", "rook"]          ## die zijn er pas als het verhaal ze neerzet
const VOORAAN := ["speler", "maatje", "bij_het_hoopje", "stip_touw", "stip_bel", "stip_stad", "stip_hoopje"]
## "Waar Stip op wijst" in VERHAAL-5.md, en waar het verhaal verder op wacht.
const WIJST := {
	"het touw": [[["touw", "touw#0"], ["bel", "bel#0"]], ["ding:touw", "ding:bel"]],
	"het bord van de bel": [[["belbord", "belbord"]], ["ding:belbord"]],
	"het hoopje": [[["hoopje", "hoopje#0"]], ["ding:hoopje"]],
	"het lege hoopje": [[["hoopje", "hoopje#gat"]], ["ding:hoopje"]],
}

func _init() -> void: lees("berg")

func test_alles_is_er() -> void:
	var p := Platen.plek("berg")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("berg", n), "beeldje " + n)
	for s: String in VOORAAN + ["rana", "rana_rand", "goudsmid", "stip_belbord"]: waar(p["staan"].has(s), "staplek " + s)
	for id: String in STRAKS: waar(_beeld(Platen.ding("berg", _ding(id)["beeld"][0])).get_used_rect().size == Vector2i.ZERO, id + " is er nog niet")
	for k: String in ["bord", "bel", "touw", "stad", "winkel", "hoopje"]: waar(plek["zoom"].has(k), "zoom op " + k)
	gelijk(p["uitgangen"].map(func(u: Dictionary) -> String: return u["naar"]), ["brug"], "de uitgang")

func test_tikvlakken() -> void:
	await _vlakken_goed({"hoopje": "hoopje#0"}, ["ding:bel", "ding:touw", "ding:belbord", "ding:stad", "ding:fontein", "ding:toren", "ding:hoopje", "ding:balk", "uitgang:brug"], ["ding:balk ding:touw"])      # de katrol hangt voor het begin van het touw: het beeld zegt wie je raakt

func test_wat_stip_noemt() -> void: await _tikt_op_alles(WIJST, ["speler", "maatje"])

## Het touw loopt van boven naar beneden, vrij van de bel, met genoeg plaats voor een duim, en je kunt er staan.
func test_het_touw() -> void:
	var q: Dictionary = plek["luiden"]["bellen"][0]
	var touw := _punten("touw", "touw#0")
	var xen := touw.map(func(p: Vector2) -> float: return p.x)
	var yen := touw.map(func(p: Vector2) -> float: return p.y)
	waar(absf((xen.min() + xen.max()) / 2.0 - q["touw"][0]) < 1.5 and yen.min() <= q["touw"][1] + 1.0 and absf(yen.max() - q["touw"][2]) < 5.0, "het touw loopt van %s tot %s" % [yen.min(), yen.max()])
	waar(q["touw"][2] - q["touw"][1] >= 120.0, "het is lang genoeg om aan te trekken")
	for naam: String in ["bel#0", "bel#links", "bel#rechts"]: waar(_punten("bel", naam).map(func(p: Vector2) -> float: return p.x).max() < xen.min() - 20.0, "vrij van " + naam)
	var bel := _punten("bel", "bel#0")
	waar(absf(bel.map(func(p: Vector2) -> float: return p.y).max() - q["top"][1] - q["hoog"]) < 8.0, "de bel is zo hoog als er staat")
	var w := await _wereld()
	var v: Rect2 = w.vlakken()["ding:touw"]
	waar(v.size.x >= 52.0 and v.size.y >= 160.0, "breed genoeg voor een duim op een telefoon van 360: %s" % v.size)
	var kop: Rect2 = w.dier("speler").vlak()
	waar(q["touw"][2] > kop.position.y and q["touw"][2] < kop.end.y and q["touw"][0] - kop.end.x < 20.0, "wie op speler staat kan erbij: het eind op %s, en hij is %s" % [q["touw"][2], kop])
	gelijk(_ervoor(w.dier("speler"), Rect2(208, 108, 13, 160)), 0, "en staat er niet voor")
	for id: String in w.dingen(): if not id in ["touw", "balk"]: waar(w.vlakken().get("ding:" + id, Rect2()).intersection(Rect2(w.op_scherm(Vector2(197, 110)), Vector2(36, 158) * 360.0 / 270.0)).get_area() < 80.0, "er ligt niets anders om op te tikken naast het touw: " + id)
	ruim_op()

## De luikjes die bij het luiden opengaan zijn echte raampjes in de stad, en je ziet ze allemaal: er hangt geen bel, bord of touw voor.
func test_de_luikjes() -> void:
	var l: Dictionary = plek["luiden"]
	var hier := Platen.beeld("berg", "achter").get_image()
	for q: Array in l["luiken"]:
		waar(hier.get_pixel(q[0] - 1, q[1]).get_luminance() < 0.42, "daar is een raam: %s" % [q])
		for d: Array in [["bel", "bel#0"], ["bel", "bel#links"], ["bel", "bel#rechts"], ["touw", "touw#0"], ["belbord", "belbord"], ["balk", "balk"]]: waar(_kleur(d[0], d[1], _v(q)).a < 0.5, "%s hangt er niet voor: %s" % [d[0], q])
	var alle: Array = []
	for s: Array in l["straten"]: alle.append_array(s)
	alle = alle.map(func(n: float) -> int: return int(n))
	alle.sort()
	gelijk(alle, range(l["luiken"].size()), "elk luikje hoort bij een straat")

## Het spoor begint bij het winkeltje aan het water, groeit stukje voor stukje, en is een lijn zonder gaten die je met je ogen kunt volgen: tot achter het gras zie je alles.
func test_het_spoor() -> void:
	var was := 0
	for i in 6:
		var n := _punten("spoor", "spoor#%d" % i).size()
		waar(n > was + 100, "stukje %d erbij: %d" % [i, n])
		was = n
	var eerste := _punten("spoor", "spoor#0")
	waar(eerste.any(func(p: Vector2) -> bool: return p.distance_to(_v(plek["spoor"])) < 9.0), "het begint bij het winkeltje")
	var alles := _punten("spoor", "spoor#5")
	var vol := {}
	for p in alles: vol[Vector2i(p)] = true
	var gezien := {Vector2i(eerste[0]): true}
	var rij: Array[Vector2i] = [Vector2i(eerste[0])]
	while not rij.is_empty():
		var p: Vector2i = rij.pop_back()
		for y in range(-4, 5): for x in range(-4, 5): if vol.has(p + Vector2i(x, y)) and not gezien.has(p + Vector2i(x, y)):
			gezien[p + Vector2i(x, y)] = true
			rij.append(p + Vector2i(x, y))
	gelijk(gezien.size(), vol.size(), "het is een spoor, zonder gaten")
	var fontein := _punten("fontein", "fontein#0")
	waar(not fontein.any(func(p: Vector2) -> bool: return vol.has(Vector2i(p))), "het loopt om de fontein heen, en er niet doorheen")
	for wat: Rect2 in [Rect2(92, 184, 60, 36), Rect2(170, 210, 72, 34), Rect2(20, 190, 20, 60)]: waar(alles.any(func(p: Vector2) -> bool: return wat.has_point(p)), "het komt langs %s" % wat)
	var w := await _wereld()
	for d: String in ["speler", "maatje"]: gelijk(_ervoor(w.dier(d), Rect2(20, 176, 230, 76)), 0, d + " staat er niet voor")
	ruim_op()

func test_staplekken() -> void:
	var w := await _wereld()
	for naam: String in VOORAAN + ["rana_rand"]:
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		w.zet_dier({"id": "proef", "plaat": "konijn" if naam in ["speler", "bij_het_hoopje"] else Reis.SPELERS["maatje"], "staplek": naam})
		await beelden(1)
		for vak: Rect2 in [_om(plek["borden"]["bel"]), Rect2(92, 106, 68, 70)]: gelijk(_ervoor(w.dier("proef"), vak), 0, "%s staat niet voor %s" % [naam, vak])
		w.haal_weg("proef")
	gelijk(Platen.op_plek(w.plek, w.staplek("goudsmid").x, w.staplek("goudsmid").y).round(), w.ding_px("hoopje").round(), "de mol komt op waar het hoopje ligt")
	ruim_op()

func test_borden() -> void: await _borden_goed({"bel": ["belbord", ["belbord", "belbord#licht"], "djaras"]})
func test_in_beeld() -> void:
	await _in_beeld(VOORAAN, [["bord", _om(plek["borden"]["bel"]).grow(5.0)], ["bel", Rect2(94, 106, 64, 66)], ["touw", Rect2(204, 116, 20, 150)], ["stad", Rect2(10, 160, 160, 90)], ["winkel", Rect2(30, 152, 40, 40)], ["hoopje", Rect2(44, 286, 46, 26)]])
func test_grapjes() -> void: await _grapjes_goed({"hoopje": "hoopje#0"})
func test_de_lucht_erboven() -> void: _lucht_goed()

func test_wat_er_beweegt() -> void:
	var r := await _regie()
	var nu := func(id: String) -> String: return r.wereld.ding(id)["naam"]
	Bergtop.wakker(r)
	await beelden(1)
	waar(str(nu.call("volk")).begins_with("volk#") and str(nu.call("rook")).begins_with("rook#"), "iedereen loopt naar de bakker, en er komt rook uit de schoorsteen")
	gelijk(r.reis.beelden["berg/volk"], ["volk", true], "en dat blijft zo")
	await Bergtop.hoopje_komt(r)
	var met_mol := Platen.heeft("dieren", "goudsmid@hoopje/rust/0")
	gelijk([nu.call("hoopje"), r.wereld.dier("goudsmid") != null], ["niets", true] if met_mol else ["hoopje#0", false], "er komt een hoopje omhoog, met de mol erin als die getekend is")
	await Bergtop.hij_gaat(r)
	waar(r.wereld.dier("goudsmid") == null, "hij is weg")
	gelijk(nu.call("hoopje"), "hoopje#gat", "weg is hij")
	await Bergtop.spoor(r)
	gelijk([nu.call("spoor"), nu.call("volk")], ["spoor#5", "niets"], "het hele spoor, en geen mensen ervoor")
	r.stop()
	ruim_op()
