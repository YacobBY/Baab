# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De werkplaats: kloppen de punten in werkplaats.json met het beeld, raakt een vinger wat hij lijkt te raken, en is er op elke plek ruimte?
const DINGEN := ["wand", "wandbord_1", "wandbord_2", "wandbord_3", "wandbord_4", "wandbord_5", "wandbord_6", "wandbord_7", "wandbord_8", "ezel", "fornuis", "fornuisbord", "ketel", "verfpotten", "verfkast", "mand", "leuning", "trap", "raam"]
const BEELDJES := ["fornuis#uit", "fornuis#aan0", "fornuis#aan1", "ketel#0", "ketel#rammel", "ketel#fluit", "ketel#fluit0", "ketel#fluit1", "verfpotten#0", "verfpotten#blub", "verfkast#dicht", "verfkast#kier", "verfkast#open", "verfkast#leeg",
	"mand#0", "mand#staart", "trap", "trap#open", "fornuisbord#licht"]
## De woorden van de wand, in de volgorde van het verhaal (docs/VERHAAL.md, hoofdstukje 3).
const WOORDEN := ["kitaab", "bahr", "qaarib", "findjaan", "misbaah", "sarier", "nahr", "doekkaan"]
## Deze tikvlakken liggen over elkaar, omdat het in beeld ook zo is: de kast staat achter de leuning, en het raam en het bordje van het fornuis hangen tussen de borden. Wat je ziet wint.
const SAMEN := {"ding:leuning": ["ding:verfkast", "ding:wand", "uitgang:dak"], "ding:wand": ["ding:raam", "ding:fornuisbord", "ding:ezel", "ding:ketel", "ding:verfpotten", "ding:verfkast", "uitgang:dak"]}

var punten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/werkplaats/werkplaats.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek("werkplaats")["dingen"].filter(func(x: Dictionary) -> bool: return x["id"] == id)[0]
## De linkerbovenhoek van een plaat, in kunstpixels van het beeld.
func _hoek(id: String, plaat: Platen.Plaat) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("werkplaats"), d["x"], d["z"], d["y"]) + plaat.schuif

func test_alles_is_er() -> void:
	var p := Platen.plek("werkplaats")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("werkplaats", n), "beeldje " + n)
	for s: String in ["speler", "maatje", "plein", "dak", "fornuis", "leuning", "ezel", "baba", "baba_fornuis", "rana", "rana_kast", "rana_trap", "stip_fornuis", "stip_leuning", "stip_ezel", "stip_ketel", "stip_plein", "stip_dak"]: waar(p["staan"].has(s), "staplek " + s)
	gelijk(p["uitgangen"].map(func(u: Dictionary) -> String: return u["id"]), ["plein", "dak"], "uitgangen")
	for z: String in ["wand", "fornuis", "trap"]: waar(punten["zoom"].has(z), "zoom " + z)

func test_tikvlakken() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var h := await hoofd(maat)
		var w := await h.ga("wereld", {"plek": "werkplaats", "speler": "", "maatje": ""})
		var v: Dictionary = w.vlakken()
		for a: String in v:
			waar(v[a].size.x >= 47.9 and v[a].size.y >= 47.9, "%s is groot genoeg: %s" % [a, v[a].size])
			for b: String in v: if a < b and not b in SAMEN.get(a, []) and not a in SAMEN.get(b, []): waar(not v[a].grow(-3.0).intersects(v[b].grow(-3.0)), "%s en %s liggen niet over elkaar" % [a, b])
		ruim_op()

## Wijs een pixel aan die je echt ziet, en je raakt dat ding: ook de kast tussen de bocht van de leuning door, en een bord naast het raam.
func test_je_raakt_wat_je_ziet() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "werkplaats", "speler": "", "maatje": ""})
	var raak := {}
	for y in range(6, 236, 4):
		for x in range(6, 266, 4):
			var px := Vector2(x, y) + Vector2(0.5, 0.5)
			var boven := ""
			for id: String in w.dingen():
				var s: Sprite2D = w.ding(id)["s"]
				if id != "glans_stof" and w._raakt_plaat(s, px) and (boven == "" or s.z_index >= w.ding(boven)["s"].z_index): boven = id
			if boven == "" or boven == "trap": continue
			var hoort := "ding:wand" if boven.begins_with("wandbord") else "ding:" + boven
			var kreeg: String = w._wat(w.op_scherm(px))
			if not raak.has(boven): raak[boven] = [0, 0]
			raak[boven][0] += int(kreeg == hoort)
			raak[boven][1] += 1
	for id: String in DINGEN: if not id in ["trap", "wand"]: waar(raak.has(id) and float(raak[id][0]) / raak[id][1] > 0.8, "%s: %s van de vingers raakt hem" % [id, raak.get(id, [0, 0])])
	ruim_op()

## Op elke staplek is een dier goed te zien, en wie iets aanwijst staat er niet voor.
func test_staplekken() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "werkplaats", "speler": "konijn", "maatje": Stipje.PLAAT})
	var l: Node2D = w.dier("speler")
	var m: Node2D = w.dier("maatje")
	for naam: String in Platen.plek("werkplaats")["staan"]:
		if naam in ["rana_trap", "rana_mand"]: continue                         # boven aan de leuning, en in haar mand: daar loopt ze niet vanzelf heen
		var hier: Vector2 = w.staplek(naam)
		waar(w.vrij(hier), naam + " is vrij")
		waar(await w.loop("speler", naam), naam + " is te belopen")
		waar(w.bedekt(l.voet()) < 0.15, "%s: konijn achter een ding (%.2f)" % [naam, w.bedekt(l.voet())])
		waar(l.voet().y <= 249.0, "%s: op een kleine tablet ligt de balk er niet overheen" % naam)
	for q: Array in [["stip_fornuis", "fornuis"], ["stip_ketel", "ketel"], ["stip_leuning", "leuning"]]:
		await w.loop("maatje", q[0])
		var ding: Rect2 = w.vlak_van(q[1])
		waar(m.vlak().grow(-3.0).intersection(ding).get_area() < ding.get_area() * 0.06, "Stip staat niet voor de %s" % q[1])
	# en ook niet voor of achter Baba of Rana
	for n: String in Platen.plek("werkplaats")["staan"]:
		if not n.begins_with("stip_"): continue
		for ander: String in ["baba", "baba_fornuis", "rana"]:
			var af: Vector2 = (Platen.op_plek(w.plek, w.staplek(n).x, w.staplek(n).y) - Platen.op_plek(w.plek, w.staplek(ander).x, w.staplek(ander).y)).abs()
			waar(af.x >= 28.0 or af.y >= 25.0, "%s en %s staan niet op elkaar (%s)" % [n, ander, af])
	# Baba voor het fornuis: het bordje, de ketel en het vuur blijven te zien; en wie bij de leuning staat bedekt haar niet
	await w.loop("speler", "baba_fornuis")
	for id: String in ["fornuisbord", "ketel"]: waar(not l.vlak().intersects(w.vlak_van(id)), "wie bij het fornuis staat bedekt %s niet" % id)
	await w.loop("speler", "leuning")
	waar(not l.vlak().grow(-2.0).intersects(Rect2(_v(punten["leuning"]["vak"]), Vector2(punten["leuning"]["vak"][2], punten["leuning"]["vak"][3]))), "wie bij de leuning staat bedekt haar niet")
	# boven aan de trap: achter de leuning en voor de treden
	var t: Array = Platen.plek("werkplaats")["staan"]["rana_trap"]
	w.til_op(l, "rana_trap")
	l.zet_neer(Vector2(t[0], t[1]))
	waar(l.z_index < w.ding("leuning")["s"].z_index and l.z_index > w.ding("trap")["s"].z_index, "boven aan de trap sta je tussen de treden en de leuning")
	ruim_op()

func test_grapjes() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "werkplaats", "speler": "konijn", "maatje": Stipje.PLAAT})
	for g: Dictionary in Platen.plek("werkplaats")["grapjes"]:
		for deel: String in ["doet", "derde"]:
			var som := Vector2.ZERO
			for s: Dictionary in g.get(deel, []): if s.has("schuif"): som += _v(s["schuif"])
			gelijk(som, Vector2.ZERO, "%s (%s) eindigt waar het begon" % [g["id"], deel])
		await w.speel_grapje(g["id"])
		gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
	# het fornuis en de ketel blijven zoals het verhaal ze zette, ook na een tik
	for q: Array in [["fornuis", "fornuis#aan", true], ["ketel", "ketel#fluit", true], ["verfkast", "verfkast#leeg", false], ["trap", "trap#open", false]]:
		w.zet_beeld(q[0], q[1], q[2])
		waar(w.ding(q[0])["naam"].begins_with(q[1]), "%s staat op %s" % [q[0], q[1]])
		if q[0] != "trap": await w.speel_grapje(q[0])
		waar(w.ding(q[0])["naam"].begins_with(q[1]), "en na een tik nog steeds")
	w.zet_beeld("ketel", "")
	waar(not w.vlakken().has("ding:ketel"), "de ketel kan mee in de tas")
	ruim_op()

## Het hout binnen de lijst is leeg en een kleur, precies waar werkplaats.json zegt dat de letters komen; er hangt niets voor; en elk woord past er groot genoeg op.
func test_borden() -> void:
	var volgorde: Array = Platen.plek("werkplaats")["dingen"].map(func(d: Dictionary) -> String: return d["id"])
	for sleutel: String in punten["borden"]:
		var b: Dictionary = punten["borden"][sleutel]
		var id: String = {"fornuis": "fornuisbord", "bed": "bedbord"}.get(sleutel, sleutel.replace("wand_", "wandbord_"))
		var plaat := Platen.ding("werkplaats", id)
		var hoek := _hoek(id, plaat)
		var img := _beeld(plaat)
		var kleuren := {}
		var ervoor := {}
		for x in range(-int(b["breed"] / 2), int(b["breed"] / 2)):
			for y in range(-int(b["hoog"] / 2), int(b["hoog"] / 2)):
				var px := (_v(b["midden"]) + Vector2(x, y + x * b["helling"])).floor()
				kleuren[img.get_pixelv(Vector2i(px - hoek))] = true
				for ander: String in volgorde.slice(volgorde.find(id) + 1): if not ander in ["glans_stof", "bedbord"] and _ding(ander)["beeld"][0] != "niets" and (id != "bedbord" or not ander.begins_with("wandbord_")) and _raakt(ander, px): ervoor[ander] = true
		gelijk(kleuren.size(), 1, "kleuren op het lege " + id)
		waar(kleuren.keys()[0].get_luminance() < 0.4, id + " is donker")
		gelijk(ervoor.keys(), [], "wat er voor %s hangt" % id)
		var maat := Schrift.woord(b["woord"]).past(Vector2(b["breed"], b["hoog"]))
		waar(maat >= 16, "%s staat groot genoeg op %s (%d)" % [b["woord"], id, maat])
	for i in 8: gelijk(punten["borden"]["wand_%d" % (i + 1)]["woord"], WOORDEN[i], "het woord van bord %d" % (i + 1))
	gelijk(punten["borden"]["fornuis"]["woord"], "naar", "het woord van het fornuis")

func _raakt(id: String, px: Vector2) -> bool:
	var plaat := Platen.ding("werkplaats", _ding(id)["beeld"][0])
	var q := Vector2i(px - _hoek(id, plaat))
	return Rect2i(Vector2i.ZERO, Vector2i(plaat.maat())).has_point(q) and _beeld_van(id, plaat).get_pixelv(q).a > 0.5

var _kas := {}
func _beeld_van(id: String, plaat: Platen.Plaat) -> Image:
	if not _kas.has(id): _kas[id] = _beeld(plaat)
	return _kas[id]

## Leg de letter over de leuning, zoals hij in het spel verschijnt: elk punt midden op zijn lijn ligt op het hout, en andersom is er niets van het hout dat ver van de letter ligt.
func test_vorm_van_de_letter() -> void:
	var plaat := Platen.ding("werkplaats", "leuning")
	var hoek := _hoek("leuning", plaat)
	var img := _beeld(plaat)
	var v: Array = punten["leuning"]["vak"]
	var vak := Rect2(v[0], v[1], v[2], v[3])
	var lijn := Schrijver.romp("raa_los")[0]
	var doos := Schrijver.kader([lijn]).grow(LetterFiguur.DIK)
	var op_beeld := func(u: Vector2) -> Vector2: return vak.position + (u - doos.position) / doos.size * vak.size
	var kleur := func(px: Vector2) -> Color:
		var z := Vector2i((px - hoek).floor())
		return img.get_pixelv(z) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(z) else Color(0, 0, 0, 0)
	var raak := 0
	for u in lijn:
		var k: Color = kleur.call(op_beeld.call(u))
		raak += int(k.a > 0.95 and k.s > 0.2)                                  # hout of koper, geen witte spijl
	gelijk(raak, lijn.size(), "de leuning heeft de vorm van Raa: punten op het hout")
	var ver := 0.0
	for y in img.get_height():
		for x in img.get_width():
			var px := hoek + Vector2(x, y)
			var k: Color = kleur.call(px)
			if k.a < 0.95 or k.r < k.b + 0.2: continue                         # de witte spijlen en het lijntje eromheen horen niet bij de letter
			var af := INF
			for u in lijn: af = minf(af, px.distance_to(op_beeld.call(u)))
			ver = maxf(ver, af)
	waar(ver < LetterFiguur.DIK / doos.size.y * vak.size.y + 1.5, "het hout steekt nergens buiten de letter (%.1f)" % ver)
	var f := LetterFiguur.maak("raa", 58.0)
	waar(absf(f.vlak().size.x / f.vlak().size.y - vak.size.x / vak.size.y) < 0.03, "het vak heeft de maat van de letter")
	f.free()

## Rana glijdt over de leuning, en loopt over de treden.
func test_glijbaan_en_klim() -> void:
	var v: Array = punten["leuning"]["vak"]
	var lijn := Schrijver.romp("raa_los")[0]
	var doos := Schrijver.kader([lijn]).grow(LetterFiguur.DIK)
	var plek: Array = lijn_op(lijn, doos, Rect2(v[0], v[1], v[2], v[3]))
	var glij: Array = punten["glijbaan"]
	for i in 13: waar(plek.any(func(q: Vector2) -> bool: return q.distance_to(_v(glij[i]) + Vector2(0, 4)) < 3.0), "punt %d van de glijbaan ligt boven op de leuning" % i)
	for i in range(1, glij.size()): waar(_v(glij[i]).distance_to(_v(glij[i - 1])) < 32.0, "de glijbaan loopt door bij punt %d" % i)
	var p := Platen.plek("werkplaats")
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "werkplaats", "speler": "", "maatje": ""})
	waar(w.vrij(Platen.van_plek(p, _v(glij[-1]))), "ze landt op de vloer")
	waar(w.vrij(Platen.van_plek(p, _v(punten["klim"][0]))), "de klim begint op de vloer")
	for q: Array in punten["klim"].slice(1): waar(w._raakt_plaat(w.ding("trap")["s"], _v(q)), "%s is op een tree" % [q])
	var t: Array = p["staan"]["rana_trap"]
	waar(Platen.op_plek(p, t[0], t[1], t[3]).distance_to(_v(punten["klim"][-1])) < 3.0, "de klim eindigt boven aan de leuning")
	ruim_op()

static func lijn_op(lijn: PackedVector2Array, doos: Rect2, vak: Rect2) -> Array: return Array(lijn).map(func(u: Vector2) -> Vector2: return vak.position + (u - doos.position) / doos.size * vak.size)

## Van dichtbij staan alle acht de borden in beeld, op een telefoon en op een tablet; en bij het fornuis en de trap zie je waar het om gaat.
func test_zoom() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(360, 780), Vector2i(480, 640), Vector2i(600, 800)]:
		var breed := 270.0
		var hoog := minf(360.0, (maat.y - Paneel.hoog(maat.x)) / (maat.x / 270.0))
		for q: Array in [["wand", range(1, 9).map(func(i: int) -> String: return "wand_%d" % i)], ["fornuis", ["fornuis"]]]:
			var z: Array = punten["zoom"][q[0]]
			var links := clampf(z[0] - breed / z[1] / 2.0, 0.0, breed - breed / z[1])
			var top: float = z[2] if z.size() > 2 and maat.x >= Scherm.TABLET else 0.0
			var zicht := Rect2(links, top, breed / z[1], hoog / z[1])
			for s: String in q[1]:
				var b: Dictionary = punten["borden"][s]
				waar(zicht.encloses(Rect2(_v(b["midden"]) - Vector2(b["breed"], b["hoog"]) / 2.0, Vector2(b["breed"], b["hoog"])).grow(2.0)), "%s op %s: %s is in beeld (%s)" % [q[0], maat, s, zicht])
			if q[0] == "fornuis": waar(zicht.encloses(Rect2(12, 106, 40, 68)), "%s: de ketel en het vuur zijn in beeld" % maat)
		var t: Array = punten["zoom"]["trap"]
		var top2: float = t[2] if maat.x >= Scherm.TABLET else 0.0
		var lv: Array = punten["leuning"]["vak"]
		waar(Rect2(clampf(t[0] - breed / t[1] / 2.0, 0.0, breed - breed / t[1]), top2, breed / t[1], hoog / t[1]).encloses(Rect2(lv[0], lv[1], lv[2], lv[3])), "%s: de hele leuning is in beeld" % maat)
