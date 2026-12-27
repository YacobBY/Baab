# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De grote trap, in de ochtend en 's nachts: kloppen de punten in grotetrap.json met het beeld, past iedereen erop, is elk bord te lezen, past Kaaf over de kar, en doen de wijzer en de lantaarns wat ze moeten doen?
const DINGEN := ["boekdeur", "luikje", "boekdeurbord", "leeslint", "bloemen", "wijzer", "pijl", "wijzerbord", "rondbord", "ketting", "kar", "trap_links", "trap_rechts", "krab", "meeuw", "veer", "toren", "zwerm",
	"glinster", "bootje_0", "bootje_1", "bootje_2"]
const BEELDJES := ["boekdeur#dicht", "boekdeur#kier", "boekdeur#half", "boekdeur#open", "luikje#dicht", "luikje#half", "luikje#open", "boekdeurbord", "boekdeurbord#licht", "leeslint", "leeslint#trek", "leeslint#wapper0",
	"leeslint#wapper1", "leeslint#wapper2", "pijl#0", "pijl#1", "pijl#2", "pijl#3", "pijl#4", "pijl#5", "pijl#6", "pijl#7", "wijzerbord", "wijzerbord#licht", "rondbord", "rondbord#licht", "kar#doek", "kar#beweeg0", "kar#beweeg1",
	"kar#krult0", "kar#krult1", "kar#glijdt0", "kar#glijdt1", "kar#open", "kar#leeg", "lantaarn#uit", "lantaarn#aan", "krab#rust", "krab#loopA", "krab#loopB", "krab#knipA", "meeuw#0", "meeuw#1", "veer#0", "veer#1", "veer#2",
	"toren#schildpad", "toren#duikt", "toren#0", "toren#knipper", "bootje_0@avond"]
const STRAKS := ["rondbord", "krab", "meeuw", "veer"]      ## die zijn er pas als het verhaal ze neerzet
const STAAN := ["speler", "maatje", "baba", "rana", "rana_kar", "deur", "leeuw", "luikje", "ogen_laag", "ogen_midden", "ogen_hoog", "speler_opzij", "maatje_opzij", "speler_nacht", "maatje_nacht", "trap_links", "trap_rechts",
	"speler_halte_links", "speler_halte_rechts", "maatje_halte_links", "maatje_halte_rechts", "markt", "stip_boekdeur", "stip_boekdeurbord", "stip_luikje", "stip_kar", "stip_wijzer", "stip_wijzerbord", "stip_rondbord",
	"stip_leeslint", "stip_toren", "stip_trap_links", "stip_trap_rechts"]
const KANTEN := ["links", "rechts"]
const TREDEN := 10
## Van binnen is een bord minstens zo groot (docs/VERHAAL-3.md, "Hoe groot"): kleiner, en het rondje loopt dicht. [breed, hoog, het woord of de woorden die erop komen]
const BORDEN := {"boekdeur": [53, 25, ["kitaab"]], "wijzer": [49, 26, ["jamien", "jasaar"]], "rond": [17, 33, ["aw"]]}
const BORDDING := {"boekdeur": "boekdeurbord", "wijzer": "wijzerbord", "rond": "rondbord"}
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
const Wijzer := preload("res://plekken/grotetrap/wijzer.gd")
const Trap := preload("res://plekken/grotetrap/trap.gd")

var trap: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/grotetrap/grotetrap.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _vak(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))

static var _kas := {}
func _beeld(naam: String) -> Image:
	if not _kas.has(naam):
		var q := Platen.ding("grotetrap", naam)
		_kas[naam] = q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
	return _kas[naam]

func _ding(id: String) -> Dictionary: return Platen.plek("grotetrap")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

## Waar de linkerbovenhoek van een beeldje van dit ding op de plek ligt.
func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("grotetrap"), d["x"], d["z"], d["y"]) + Platen.ding("grotetrap", naam).schuif

func _pixel(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(naam)
	var q := Vector2i((p - _hoek(id, naam)).floor())
	return img.get_pixelv(q) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) else Color(0, 0, 0, 0)

## Welk deel van dit vak (kunstpixels) dit dier bedekt.
func _ervoor(d: Node2D, vak: Rect2) -> float:
	var img: Image = (d.lijf().texture as AtlasTexture).atlas.get_image().get_region(Rect2i((d.lijf().texture as AtlasTexture).region))
	var hoek: Vector2 = d.vlak().position
	var n := 0
	for y in range(int(vak.position.y), int(vak.end.y)):
		for x in range(int(vak.position.x), int(vak.end.x)):
			var q := Vector2i((Vector2(x, y) - hoek).floor())
			if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) and img.get_pixelv(q).a > 0.5: n += 1
	return n / vak.get_area()

func _wereld(maat := MATEN[0], gegevens := {}) -> Scherm:
	var h := await hoofd(maat)
	Staat.begin_van(10)
	var w := await h.ga("wereld", {"plek": "grotetrap", "speler": "konijn", "maatje": Stipje.PLAAT}.merged(gegevens, true))
	var p := Paneel.new()                                    # zo hoog is de balk met Stip en de tas, met twee rijen
	w.hang_op(p)
	p.leg()
	w.zet_vrij(maat.y - p.nodig(maat.x))
	await beelden(3)
	return w

func test_alles_is_er() -> void:
	var p := Platen.plek("grotetrap")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for kant: String in KANTEN: for i in TREDEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == "lantaarn_%s_%d" % [kant, i]), "een lantaarn bij tree %d %s" % [i, kant])
	for n: String in BEELDJES: waar(Platen.heeft_ding("grotetrap", n), "beeldje " + n)
	for s: String in STAAN: waar(p["staan"].has(s), "staplek " + s)
	for kant: String in KANTEN: for i in 3: waar(p["staan"].has("trap_%s_%d" % [kant, i + 1]), "tree %d %s" % [i + 1, kant])
	waar(Platen.beeld("grotetrap", "avond") != null and Platen.beeld("grotetrap", "boven") != null and Platen.beeld("grotetrap", "boven_avond") != null, "de nacht, en de lucht erboven")
	gelijk(p["uitgangen"].map(func(u: Dictionary) -> String: return u["naar"]), ["leeszaal", "markt"], "uitgangen")
	for id: String in STRAKS: gelijk(_ding(id)["plaat"], "niets", id + " is er nog niet")
	for k: String in ["toren", "borden", "luikje", "deur", "wijzer", "kar", "leuning", "treden", "valt", "zoom", "zwaai"]: waar(trap.has(k), "grotetrap.json: " + k)
	for n: String in ["boek", "pijl_jamien", "pijl_jasaar", "pijlen", "bed"]: waar(Platen.heeft("licht", n), "van licht: " + n)

## De hele plek, dag en nacht samen: hoogstens 150 kB.
func test_niet_te_zwaar() -> void:
	var som := 0
	for f: String in DirAccess.get_files_at("res://plekken/grotetrap"):
		if f.get_extension() in ["png", "json"]: som += FileAccess.get_file_as_bytes("res://plekken/grotetrap/" + f).size()
	waar(som < 150 * 1024, "%d kB" % (som / 1024))

# ------------------------------------------------------------------ tikken

## Alles waar je op tikt is groot genoeg voor een vinger, en ligt niet over iets anders heen: in de ochtend, en 's nachts met het ronde bordje erbij.
func test_tikvlakken() -> void:
	for maat in MATEN:
		for nacht: bool in [false, true]:
			var w := await _wereld(maat, {"speler": "", "maatje": "", "avond": nacht, "dicht": ["leeszaal", "markt"]})
			if nacht:
				w.zet_beeld("rondbord", "rondbord")
				w.zet_beeld("kar", "")
			w._zak_rand.z = -INF
			await beelden(3)
			var v: Dictionary = w.vlakken()
			for id: String in ["leeslint", "wijzer", "wijzerbord", "toren", "luikje", "boekdeur", "boekdeurbord", "bloemen", "trap_links", "trap_rechts"] + (["rondbord"] if nacht else ["kar"]): waar(v.has("ding:" + id), "%s is aan te tikken (%s): %s" % [id, maat, v.keys()])
			for a: String in v:
				if a in ["uitgang:leeszaal", "uitgang:markt"]: continue      # die zijn dicht; de deur zelf vangt de tik
				waar(v[a].size.x >= 47.0 and v[a].size.y >= 47.0, "%s is groot genoeg (%s): %s" % [a, maat, v[a].size])
				for b: String in v:
					if a >= b or b in ["uitgang:leeszaal", "uitgang:markt"]: continue
					waar(not v[a].grow(-0.5).intersects(v[b]), "%s en %s liggen niet over elkaar (%s): %s en %s" % [a, b, maat, v[a], v[b]])
			ruim_op()

## "Die kar krult! Kijk jij eens?" (hoofdstukje 11): je ziet de hele kar, ook de rand van het doek, en een tik op de krul die eronderuit steekt telt net zo goed als een tik op de kar.
func test_de_krul_is_ook_de_kar() -> void:
	var b := _beeld("kar#doek").get_used_rect()
	waar(_hoek("kar", "kar#doek").x + b.end.x <= 270.0, "het doek valt niet buiten beeld: tot %s" % (_hoek("kar", "kar#doek").x + b.end.x))
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844)]:
		var w := await _wereld(maat, {"dicht": ["leeszaal", "markt"]})
		w._zak_rand.z = -INF
		var tikte := [""]
		w.getikt.connect(func(wat: String) -> void: tikte[0] = wat)
		for naam: String in ["kar#krult0", "kar#krult1"]:
			w.zet_beeld("kar", naam)
			await beelden(3)
			var vlak: Rect2 = w.vlakken()["ding:kar"]
			var img := _beeld(naam)
			var buiten := 0
			var krul := Vector2.INF
			for y in range(0, img.get_height(), 2): for x in range(0, img.get_width(), 2): if img.get_pixel(x, y).a > 0.5:
				var p := _hoek("kar", naam) + Vector2(x + 0.5, y + 0.5)
				if not vlak.grow(0.5).has_point(w.op_scherm(p)): buiten += 1
				if p.x < krul.x: krul = p
			waar(buiten <= 4, "%s op %s: het tikvlak is zo groot als wat je ziet, op het puntje van de stok na (%d)" % [naam, maat, buiten])
			tikte[0] = ""
			w.tik(w.op_scherm(krul))
			await beelden(2)
			gelijk(tikte[0], "kar", "%s op %s: een tik op het puntje van de krul" % [naam, maat])
		ruim_op()

func test_grapjes() -> void:
	for nacht: bool in [false, true]:
		var w := await _wereld(MATEN[0], {"avond": nacht})
		if nacht: w.zet_beeld("rondbord", "rondbord")
		for g: Dictionary in Platen.plek("grotetrap")["grapjes"]:
			if nacht and g["id"] == "kar": continue
			var was: String = w.ding(g["ding"])["naam"]
			await w.speel_grapje(g["id"])
			gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
			if w.ding(g["ding"])["lus"].size() == 1: gelijk(w.ding(g["ding"])["naam"], was, g["id"] + " is weer zoals het was")
		ruim_op()

# ------------------------------------------------------------------ wat het kind leest

## Het hout binnen de lijst is leeg en een kleur, precies waar grotetrap.json zegt dat de letters komen, groot genoeg, en het woord past erop. Ook als het bord licht geeft. En onder rij 100.
func test_borden() -> void:
	for wie: String in BORDEN:
		var b: Dictionary = trap["borden"][wie]
		waar(b["breed"] >= BORDEN[wie][0] and b["hoog"] >= BORDEN[wie][1] and b["helling"] == 0, "bord %s is groot genoeg: %s bij %s" % [wie, b["breed"], b["hoog"]])
		waar(_om(b).position.y > 100.0, "bord %s hangt onder rij 100" % wie)
		for naam: String in [BORDDING[wie], BORDDING[wie] + "#licht"]:
			var vak := _om(b).grow(-0.5)
			var kleuren := {}
			for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)):
				if wie == "rond" and ((Vector2(x + 0.5, y + 0.5) - vak.get_center()) / Vector2(17.0, 19.0)).length() > 0.98: continue      # een rond bord heeft geen hoeken
				kleuren[_pixel(BORDDING[wie], naam, Vector2(x + 0.5, y + 0.5))] = true
			gelijk(kleuren.size(), 1, "kleuren op het lege " + naam)
			waar(kleuren.keys()[0].a == 1.0 and kleuren.keys()[0].get_luminance() < 0.4, naam + " is donker")
		for woord: String in BORDEN[wie][2]:
			var o := Opschrift.maak(woord, b)
			for p in o.lichtjes(): waar(_om(b).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [woord, p])
			o.free()
	var alle: Array = trap["borden"].keys()
	for a: String in alle: for b: String in alle: if a < b: waar(not _om(trap["borden"][a]).grow(2.4).intersects(_om(trap["borden"][b]).grow(2.4)), "het bord %s hangt los van %s" % [a, b])

## De kar is de letter Kaaf: elk punt op zijn romp en zijn krul ligt op de kar (kar#open), en het vak heeft de vorm van de letter. Ligt het doek erover, dan zie je de krul niet.
func test_de_kar_is_kaaf() -> void:
	var lijnen := Schrijver.romp("kaaf_los")
	gelijk(lijnen.size(), 2, "een romp en een krul")
	var f := LetterFiguur.maak("kaaf", float(trap["kar"]["hoog"]))
	var vak := _vak(trap["kar"]["vak"])
	waar(absf(vak.size.aspect() - f.vlak().size.aspect()) < 0.03, "het vak heeft de vorm van de letter: %.2f en %.2f" % [vak.size.aspect(), f.vlak().size.aspect()])
	var maat := vak.size.y / f.vlak().size.y                  # zo zet Regie.verschijn hem erop
	var s := float(trap["kar"]["hoog"]) / 102.0
	var om := Schrijver.kader(lijnen)
	var raak := [0, 0]
	for k in 2:
		for p: Vector2 in lijnen[k]:
			var q := vak.get_center() + (p - om.get_center()) * s * maat
			if _pixel("kar", "kar#open", q).a > 0.9: raak[k] += 1
		waar(raak[k] >= lijnen[k].size() * 0.96, "%s ligt op de kar (%d van %d punten)" % [["zijn romp", "zijn krul"][k], raak[k], lijnen[k].size()])
	var los := 0
	for p: Vector2 in lijnen[1]: if _pixel("kar", "kar#leeg", vak.get_center() + (p - om.get_center()) * s * maat).a > 0.9: los += 1
	waar(los < lijnen[1].size() * 0.3, "is Rana eruit, dan is de krul weg (%d van %d)" % [los, lijnen[1].size()])
	f.free()
	# waar hij daarna zweeft: helemaal in beeld, en niet over het bord van de deur
	var hier := Rect2(_v(trap["kar"]["letter"]) - Vector2(29, 38), Vector2(58, 76))
	waar(hier.position.x > 100.0 and hier.end.x < 268.0 and not hier.intersects(_om(trap["borden"]["boekdeur"])), "hij zweeft naast de deur: %s" % hier)

# ------------------------------------------------------------------ iedereen op zijn plek

func _staan(w: Scherm, wie: Array, vrij: Array, wat: String) -> void:
	var allen := []
	for q: Array in wie:
		var id: String = q[0]
		if id in ["speler", "maatje"]:
			w.dier(id).zet_neer(w.staplek(q[1]))
			w.til_op(w.dier(id), q[1])
		else: w.zet_dier({"id": id, "plaat": q[2] if q.size() > 2 else id, "staplek": q[1]})
		allen.append(w.dier(id))
	await beelden(2)
	for d: Node2D in allen:
		for b: Rect2 in vrij: waar(_ervoor(d, b) < 0.03, "%s: %s staat niet voor %s (%.2f)" % [wat, d.wie, b, _ervoor(d, b)])
		var r: Rect2 = d.vlak()
		waar(r.position.x > -6.0 and r.end.x < 276.0, "%s: %s staat in beeld: %s" % [wat, d.wie, r])
	for a: Node2D in allen:                                  # van wie erachter staat is de kop vrij
		var kop := Rect2(a.vlak().get_center().x - 8.0, a.vlak().position.y + a.vlak().size.y * 0.28, 16.0, 14.0)
		for b: Node2D in allen: if a != b and b.z_index > a.z_index: waar(_ervoor(b, kop) < 0.35, "%s: %s staat niet voor de kop van %s (%.2f)" % [wat, b.wie, a.wie, _ervoor(b, kop)])

func test_iedereen_past_erop() -> void:
	var bord := _om(trap["borden"]["boekdeur"])
	var wijst := _om(trap["borden"]["wijzer"])
	var luik := _om(trap["luikje"])
	var lint := Rect2(104, 296, 12, 18)
	var letters := [Rect2(_v(trap["leuning"]["links"]["letter"]) - Vector2(23, 9), Vector2(46, 18)), Rect2(_v(trap["leuning"]["rechts"]["letter"]) - Vector2(19, 9), Vector2(38, 18))]
	for q: Array in [
		["1, aankloppen", [["maatje", "maatje"], ["speler", "speler"], ["baba", "baba", "baba@plank"]], [bord, wijst, luik, lint], false],
		["1, met Rana", [["maatje", "maatje"], ["speler", "speler"], ["rana", "rana"]], [bord, wijst, luik, lint], false],
		["1, de deur gaat open", [["maatje", "maatje_opzij"], ["speler", "speler_opzij"], ["rana", "rana"]], [bord, wijst, _vak(trap["deur"]["gat"]).grow(-1.0)], false],
		["5, welke trap", [["maatje", "maatje_nacht"], ["speler", "speler_nacht"]], [bord, wijst, _om(trap["borden"]["rond"])] + letters, true]]:
		var w := await _wereld(MATEN[0], {"avond": q[3]})
		await _staan(w, q[1], q[2], q[0])
		ruim_op()

## Baba heeft een plank onder zijn arm: ook als hij praat, wijst en wegsjokt.
func test_baba_met_zijn_plank() -> void:
	for h: String in ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "wijs", "wuifA", "wuifB", "blijA", "blijB"]: for kant in 4: waar(Platen.heeft("dieren", "baba@plank/%s/%d" % [h, kant]), "baba@plank/%s/%d" % [h, kant])

## Op elke staplek op de grond kan een konijn komen en staan; op de treden staat het voor de leuning.
func test_staplekken() -> void:
	var w := await _wereld()
	var staan: Dictionary = Platen.plek("grotetrap")["staan"]
	for naam: String in staan:
		if staan[naam].size() > 3 or naam == "leeuw": continue      # de leeuw staat in de deur, en loopt nergens heen
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		waar(await w.loop("speler", naam), naam + " is te belopen")
	for kant: String in KANTEN:
		var vorig := INF
		gelijk(trap["treden"][kant].size(), TREDEN, "treden " + kant)
		for i in TREDEN:
			var t: Array = trap["treden"][kant][i]
			var d: Node2D = w.zet_dier({"id": "yara", "plaat": "yara", "staplek": "maatje"})
			d.zet_neer(Platen.van_plek(w.plek, Vector2(t[0], t[1] + t[2])))
			d.hoogte = t[2] / 2.0
			d.zet_neer(d.voxel)
			waar(d.voet().distance_to(_v(t)) < 0.6, "op tree %d %s staat iemand op zijn punt: %s" % [i + 1, kant, d.voet()])
			waar(d.z_index > w.ding("trap_" + kant)["s"].z_index and d.z_index > w.ding("lantaarn_%s_%d" % [kant, i])["s"].z_index, "op tree %d %s sta je voor de leuning" % [i + 1, kant])
			waar(d.voet().y < vorig - 9.0, "tree %d %s ligt hoger dan die ervoor: %.0f" % [i + 1, kant, d.voet().y])
			vorig = d.voet().y
			for q: Array in [["trap_%s_%d" % [kant, i + 1], i < 3], ["maatje_halte_" + kant, i == 1], ["speler_halte_" + kant, i == 3]]:
				if q[1]: waar(Platen.op_plek(w.plek, staan[q[0]][0], staan[q[0]][1], staan[q[0]][3]).distance_to(_v(t)) < 1.1, "%s is dezelfde tree" % q[0])
	ruim_op()

## Het luikje en de ogen: ze passen in het gat, en zijn ogen gaan in de deur omhoog tot waar ze zitten als hij er staat.
func test_de_leeuw_past() -> void:
	if not Platen.heeft("dieren", "leeuw@ogen/kijk/0") and not Platen.plek("grotetrap")["staan"].has("luikje"): return
	var w := await _wereld()
	w.zet_beeld("luikje", "luikje#open")
	var luik := _om(trap["luikje"])
	for y in range(int(luik.position.y) + 1, int(luik.end.y) - 1): for x in range(int(luik.position.x) + 1, int(luik.end.x) - 1):
		if _pixel("luikje", "luikje#open", Vector2(x + 0.5, y + 0.5)).get_luminance() > 0.3: return fout("achter het luikje is het donker (%d, %d)" % [x, y])
	waar(w.staplek("luikje") != Vector2.INF, "een plek voor zijn ogen")
	var gat := _vak(trap["deur"]["gat"])
	for q: Array in trap["deur"]["ogen"]: waar(gat.grow_individual(-14.0, -4.0, -14.0, -4.0).has_point(_v(q)), "zijn ogen zijn te zien in de open deur: %s" % [q])
	for i in 2: waar(trap["deur"]["ogen"][i][1] > trap["deur"]["ogen"][i + 1][1] + 20, "steeds hoger")
	var donker := 0
	for y in range(int(gat.position.y) + 2, int(gat.end.y) - 24): for x in range(int(gat.position.x) + 2, int(gat.end.x) - 2): if _pixel("boekdeur", "boekdeur#open", Vector2(x + 0.5, y + 0.5)).get_luminance() < 0.3: donker += 1
	waar(donker > (gat.size.x - 4) * (gat.size.y - 26) * 0.99, "binnen is het donker")
	ruim_op()

## Op elke maat past alles waar je op tikt en iedereen die staat boven de balk, en zijn de borden, de haven en de maan te zien: daar kiest het kind tussen.
func test_op_elke_maat() -> void:
	for maat in MATEN:
		var w := await _wereld(maat, {"avond": true})
		w._zak_rand.z = -INF
		await beelden(3)
		var onder: float = minf(maat.y, w._vrij_tot)
		for s: String in Platen.plek("grotetrap")["staan"]:
			var p: Array = Platen.plek("grotetrap")["staan"][s]
			if s in ["markt"]: continue
			waar(w.op_scherm(Platen.op_plek(w.plek, p[0], p[1])).y <= onder, "%s staat in beeld op %s" % [s, maat])
		for b: String in trap["borden"]: waar(w.op_scherm(_om(trap["borden"][b]).position).y > 0.0 and w.op_scherm(_om(trap["borden"][b]).end).y < onder, "het bord %s is te zien op %s" % [b, maat])
		waar(w.op_scherm(Vector2(43, 99)).y >= 0.0, "de hele maan is te zien op %s" % maat)
		for i in 3:
			var d := _ding("bootje_%d" % i)
			waar(w.op_scherm(Platen.op_plek(w.plek, d["x"], d["z"], d["y"]) - Vector2(0, 28)).y >= 0.0, "bootje %d is te zien op %s" % [i, maat])
		waar(w.op_scherm(_v(trap["toren"]["raam"])).y > 20.0, "het schildpadje is te zien op %s" % maat)
		ruim_op()

# ------------------------------------------------------------------ dag en nacht

## In de nacht brandt alles wat precies de kleur van een lamp heeft: dat mag alleen wat ook licht geeft.
func test_nacht() -> void:
	const LICHT := ["zwerm", "ster", "lantaarn#aan", "krab", "meeuw", "veer", "bootje_0@avond", "bootje_1@avond", "bootje_2@avond"]
	var lampen: Array[Vector3] = []
	for q: String in (load("res://schermen/wereld/avond.gdshader") as Shader).code.get_slice("GLOEI[14]", 1).get_slice("};", 0).split("vec3(", false).slice(1):
		var d := q.get_slice(")", 0).split_floats(",")
		lampen.append(Vector3(d[0], d[1], d[2]))
	var brandt := {}
	for n: String in Platen._atlas("res://plekken/grotetrap/dingen").keys():
		var licht: bool = n.ends_with("#licht") or LICHT.any(func(l: String) -> bool: return n.begins_with(l))
		var kleuren := {}
		var img := _beeld(n)
		for y in img.get_height(): for x in img.get_width(): kleuren[img.get_pixel(x, y)] = true
		for c: Color in kleuren:
			if c.a < 1.0 or not lampen.any(func(l: Vector3) -> bool: return (Vector3(c.r, c.g, c.b) * 255.0 - l).abs()[(Vector3(c.r, c.g, c.b) * 255.0 - l).abs().max_axis_index()] < 2.6): continue
			brandt[n] = true
			if not licht: fout("%s brandt in de nacht door de kleur #%s" % [n, c.to_html(false)])
	for n: String in ["lantaarn#aan", "boekdeurbord#licht", "wijzerbord#licht", "rondbord#licht", "bootje_0@avond"]: waar(brandt.has(n), n + " brandt in de nacht")
	waar(not brandt.has("lantaarn#uit"), "een lantaarn die uit is brandt niet")

# ------------------------------------------------------------------ de hulpjes die bij deze plek horen

func _regie(nacht := false, maat := MATEN[0]) -> Regie:
	var h := await hoofd(maat)
	Staat.begin_van(10)
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 10
	r.reis.avond = nacht
	await r.begin("grotetrap", {"staplek": "speler"}, func() -> void: pass)
	return r

## De pijl draait, wijst waar het verhaal zegt, en staat daarna stil; komt het kind terug, dan staat hij nog zo. De haan draait mee.
func test_de_wijzer() -> void:
	var r := await _regie(true)
	var z: Node2D = Wijzer.zet(r, true)
	waar(z != null and Wijzer.zet(r, true) == z, "er is er maar een")
	z._process(1.0)
	gelijk(r.wereld.ding("pijl")["naam"], "pijl#1", "hij draait een stand verder")
	if z.haan != null: gelijk(z.haan.naam, "haan/draai#1", "en de haan draait mee")
	await z.kijk("links")
	gelijk(r.wereld.ding("pijl")["naam"], "pijl#4", "hij kijkt naar links")
	z._process(0.1)
	gelijk(r.wereld.ding("pijl")["naam"], "pijl#4", "en blijft daar even")
	await z.tol()
	gelijk(z.stand, 4, "na drie rondjes staat hij weer net zo")
	for kant: String in KANTEN:
		z.stil = ""
		await z.sta_stil(kant)
		var naam := "pijl#%d" % (0 if kant == "rechts" else 4)
		gelijk(r.wereld.ding("pijl")["naam"], naam, "hij staat stil naar " + kant)
		z._process(5.0)
		gelijk(r.wereld.ding("pijl")["naam"], naam, "en draait niet meer")
		gelijk(r.reis.beelden["grotetrap/pijl"][0], naam, "de reis onthoudt het")
		if z.haan != null: waar(z.haan.naam.begins_with("haan/jamien" if kant == "rechts" else "haan/jasaar"), "de haan wijst met zijn snavel: " + z.haan.naam)
	if z.haan != null:
		var p: Vector2 = r.wereld.op_scherm(Vector2(trap["wijzer"]["haan"][0], trap["wijzer"]["haan"][1]))
		waar(z.haan.z_index > r.wereld.ding("pijl")["s"].z_index and Rect2(Vector2.ZERO, r.wereld.size).has_point(p), "hij staat op de pijl")
	z.free()
	z = Wijzer.zet(r, true)
	gelijk(z.stil, "rechts", "komt het kind terug, dan staat hij nog zo")
	r.stop()
	ruim_op()

## De lantaarns gaan aan op een trap, en op de andere niet. Jij en Stip gaan halverwege staan, en daarna het beeld uit.
func test_de_trap_op() -> void:
	for kant: String in KANTEN:
		var r := await _regie(true)
		await Trap.lantaarns(r, kant)
		var ander: String = KANTEN[1 - KANTEN.find(kant)]
		for i in TREDEN:
			gelijk(r.wereld.ding("lantaarn_%s_%d" % [kant, i])["naam"], "lantaarn#aan", "lantaarn %d %s brandt" % [i, kant])
			gelijk(r.wereld.ding("lantaarn_%s_%d" % [ander, i])["naam"], "lantaarn#uit", "lantaarn %d %s niet" % [i, ander])
		await Trap.halverwege(r, kant)
		for q: Array in [["speler", 4], ["maatje", 2]]: waar(r.wereld.dier(q[0]).voet().distance_to(_v(trap["treden"][kant][q[1] - 1])) < 1.0 and r.wereld.dier(q[0]).hoogte > 5.0, "%s staat halverwege, %s" % [q[0], kant])
		await Trap.verder(r, kant)
		waar(r.wereld.dier("speler") == null and r.wereld.dier("maatje") == null, "en dan zijn ze het beeld uit")
		r.stop()
		ruim_op()

## Terwijl het kind Miem of Sien schrijft ligt het tekenvlak over de trappen heen. Daarboven zie je dan nog waar het tussen kiest: links de maan met Sien, rechts een bootje met Miem.
func test_kiezen_terwijl_je_schrijft() -> void:
	for maat in MATEN:
		var r := await _regie(true, maat)
		Staat.gegevens["thuis"] = ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"]
		Staat.gegevens["tas"] = ["kwast", "briefje"]
		r.paneel.leg()
		await beelden(4)
		r.zoom("kiezen")
		await beelden(3)
		var top := r._vlak_top()
		for q: Array in [[Vector2(48, 116), "de maan"], [Vector2(219, 130), "de lantaarn van een bootje"], [_v(trap["leuning"]["links"]["boven"]), "Sien"], [_v(trap["leuning"]["rechts"]["boven"]), "Miem"]]:
			var p: Vector2 = r.wereld.op_scherm(q[0])
			waar(p.x > 8.0 and p.x < maat.x - 8.0 and p.y > 4.0 and p.y < top - 8.0, "%s is te zien boven het tekenvlak op %s: %s, en het vlak begint op %.0f" % [q[1], maat, p, top])
		r.stop()
		ruim_op()

## Halverwege vraagt het verhaal om een tik op de krab of de meeuw. Daar tikt het kind op, en jouw dier blijft op zijn tree staan: het springt er niet af.
func test_tik_halverwege() -> void:
	for q: Array in [["rechts", "krab", "krab#rust"], ["links", "meeuw", "meeuw#0"]]:
		var r := await _regie(true)
		r.beeld(q[1], q[2])
		await Trap.halverwege(r, q[0])
		await beelden(2)
		var w := r.wereld
		var vak: Rect2 = w.vlakken().get("ding:" + q[1], Rect2())
		waar(vak.size.x >= 47.0 and vak.size.y >= 47.0, "%s is aan te tikken: %s" % [q[1], vak])
		var er := [""]
		var wacht := func() -> void: er[0] = await r.tik(q[1])
		wacht.call()
		await beelden(3)
		gelijk(w._wat(vak.get_center()), "ding:" + q[1], "een tik op " + q[1])
		w.tik(vak.get_center())
		for i in 200:
			await beelden(1)
			if er[0] != "": break
		gelijk(er[0], q[1], "het verhaal hoort de tik")
		waar(w.dier("speler").hoogte > 5.0 and w.dier("speler").voet().distance_to(_v(trap["treden"][q[0]][3])) < 1.0, "jij staat nog op je tree: %s" % w.dier("speler").hoogte)
		r.stop()
		ruim_op()

func test_op_en_af() -> void:
	var r := await _regie()
	for kant: String in KANTEN:
		await Trap.hup(r, kant)
		var d: Node2D = r.wereld.dier("maatje")
		waar(d.hoogte == 0.0 and d.voxel.distance_to(r.wereld.staplek("maatje")) < 0.5, "Stip staat weer op haar plek")
	await Trap.luikje(r, true)
	gelijk(r.wereld.ding("luikje")["naam"], "luikje#open", "het luikje is open")
	await Trap.luikje(r, false)
	gelijk(r.wereld.ding("luikje")["naam"], "luikje#dicht", "en weer dicht")
	await Trap.deur(r, true)
	gelijk(r.wereld.ding("boekdeur")["naam"], "boekdeur#open", "de deur is open")
	waar(not r.wereld.ding("luikje")["s"].visible, "en het luikje is meegedraaid")
	await Trap.deur(r, false)
	gelijk(r.wereld.ding("boekdeur")["naam"], "boekdeur#dicht", "de deur is dicht")
	waar(r.wereld.ding("luikje")["s"].visible, "met haar luikje")
	await Trap.snurk(r)
	r.stop()
	ruim_op()
