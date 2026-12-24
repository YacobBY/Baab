# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het dak, overdag en 's nachts: kloppen de punten in dak.json met het beeld, past iedereen erop, en is de lucht leeg?
const DINGEN := ["toren", "zwerm", "stad", "pleintje", "rand", "schoorsteen", "nest", "hut_binnen", "hut", "hutbord", "toeter", "leitje", "roepbord", "luik", "gekko", "kussens", "theeblad", "verfpot_1", "verfpot_2", "verfpot_3"]
const BEELDJES := ["hut#los0", "hut#los1", "hut#los2", "hut#los3", "hut#vast", "hut#dicht", "hut#slaapt0", "hut#slaapt1", "nest#0", "nest#wiebel0", "nest#wiebel1", "luik#dicht", "luik#open", "toeter#0", "toeter#stoot0", "toeter#stoot1",
	"toren#0", "toren#schildpad", "toren#duikt", "toren#knipper", "hutbord#licht", "roepbord#licht", "kussens", "theeblad", "verfpot_1", "verfpot_2", "verfpot_3"]
const STRAKS := ["tuindeur", "kussens", "theeblad", "verfpot_1", "verfpot_2", "verfpot_3"]          ## die zijn er pas als het verhaal ze neerzet
const STAAN := ["speler", "maatje", "hut", "toeter", "roepbord", "rana", "rana_hut", "baba", "baba_luik", "stip_toeter", "stip_roepbord", "stip_hut", "stip_verfpotten"]
const ACHTER := ["rana_hut", "baba_luik"]                ## hier hoort iemand half achter iets te zitten: in de hut, en in het trapgat
const LETTERS := ["baa", "alif", "noen", "raa"]
const Hoofdstuk4 := preload("res://verhaal/hoofdstuk4.gd")
const Hoofdstuk5 := preload("res://verhaal/hoofdstuk5.gd")
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(480, 640), Vector2i(540, 720), Vector2i(600, 800)]

var dak: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/dak/dak.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))

func _ding(id: String) -> Dictionary: return Platen.plek("dak")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

## Waar de linkerbovenhoek van een beeldje van dit ding op de plek ligt.
func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("dak"), d["x"], d["z"], d["y"]) + Platen.ding("dak", naam).schuif

## Ligt er op dit punt van de plek iets van dit beeldje?
func _dekt(id: String, naam: String, p: Vector2) -> bool:
	var img := _beeld(Platen.ding("dak", naam))
	var q := Vector2i((p - _hoek(id, naam)).floor())
	return Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) and img.get_pixelv(q).a > 0.6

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
	var w := await h.ga("wereld", {"plek": "dak", "speler": "konijn", "maatje": "muis"}.merged(gegevens, true))
	w.zet_vrij(maat.y - maxf(Paneel.hoog(maat.x), maat.y - 360.0 * maat.x / 270.0))      # zo hoog is de balk met Stip en de tas
	await beelden(3)
	return w

func test_alles_is_er() -> void:
	var p := Platen.plek("dak")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("dak", n), "beeldje " + n)
	for l: String in LETTERS: for k in 3: waar(Platen.heeft_ding("dak", "letterlicht/%s#%d" % [l, k]), "letterlicht %s#%d" % [l, k])
	for s: String in STAAN: waar(p["staan"].has(s), "staplek " + s)
	waar(Platen.beeld("dak", "avond") != null, "de nacht")
	gelijk(p["uitgangen"].map(func(u: Dictionary) -> String: return u["naar"]), ["werkplaats"], "uitgangen")
	for id: String in STRAKS: waar(_beeld(Platen.ding("dak", _ding(id)["beeld"][0])).get_used_rect().size == Vector2i.ZERO, id + " is er nog niet")

func test_tikvlakken() -> void:
	for maat in MATEN:
		var w := await _wereld(maat, {"speler": "", "maatje": ""})
		var v: Dictionary = w.vlakken()
		for id: String in ["hut", "nest", "toren", "rand", "toeter", "roepbord"]: waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
		for a: String in v:
			waar(v[a].size.x >= 48.0 and v[a].size.y >= 48.0, "%s is groot genoeg op %s: %s" % [a, maat, v[a].size])
			for b: String in v: if a < b: waar(not v[a].intersects(v[b]), "%s en %s liggen niet over elkaar op %s" % [a, b, maat])
		ruim_op()

## De kussens en het theeblad zijn er pas als het verhaal ze neerzet. Tot dan kan het kind er niet op tikken, en daarna wel; het beeld blijft er even hoog door staan.
func test_wat_er_nog_niet_is() -> void:
	var w := await _wereld(MATEN[2])
	var hoog: Vector3 = w._zoek_rand()
	for id: String in ["kussens", "theeblad"]: waar(not w.vlakken().has("ding:" + id), id + " is er nog niet")
	for id: String in ["kussens", "theeblad"]: w.zet_beeld(id, id)
	for id: String in ["kussens", "theeblad"]: waar(w.vlakken().has("ding:" + id), id + " is er nu wel")
	waar(w.vlakken().has("ding:hutbord"), "en het bordje van de hut is er altijd")
	w.zet_beeld("theeblad", "niets")
	w.zet_beeld("kussens", "niets")
	gelijk([w._zoek_rand().x, w._zoek_rand().y], [hoog.x, hoog.y], "wat er niet is schuift het beeld niet op")
	ruim_op()

## De drie potten verf: elk ruim genoeg voor een vinger, en naast elkaar.
func test_verfpotten() -> void:
	for maat in MATEN:
		var w := await _wereld(maat, {"avond": true, "speler": "", "maatje": ""})
		for i in [1, 2, 3]: w.zet_beeld("verfpot_%d" % i, "verfpot_%d" % i)
		w.gegevens["tikbaar"] = ["verfpot_1", "verfpot_2", "verfpot_3"]
		w._zak_rand.z = -INF                                 # er is iets nieuws om op te tikken: kijk meteen opnieuw wat er in beeld moet
		await beelden(3)
		var v: Dictionary = w.vlakken()
		var onder := minf(w.size.y, w._vrij_tot)
		for i in [1, 2, 3]:
			var r: Rect2 = v["ding:verfpot_%d" % i]
			waar(r.size.x >= 48.0 and r.size.y >= 48.0, "verfpot %d is groot genoeg op %s: %s" % [i, maat, r.size])
			waar(r.get_center().y + 12.0 < onder, "verfpot %d staat boven de balk op %s" % [i, maat])
			if i > 1: waar(not r.intersects(v["ding:verfpot_%d" % (i - 1)]), "verfpot %d en %d staan naast elkaar" % [i - 1, i])
		ruim_op()
	# een tik op een pot is voor die pot, ook al staan Baba en jij erachter, en ligt daar het luik
	var w := await _wereld(MATEN[0], {"avond": true})
	w.zet_dier({"id": "baba", "plaat": "konijn", "staplek": "baba"})
	for i in [1, 2, 3]: w.zet_beeld("verfpot_%d" % i, "verfpot_%d" % i)
	w.gegevens["tikbaar"] = ["verfpot_1", "verfpot_2", "verfpot_3"]
	await beelden(2)
	for i in [1, 2, 3]:
		var r: Rect2 = w.vlakken()["ding:verfpot_%d" % i]
		for q: Vector2 in [Vector2.ZERO, Vector2(-10, 4), Vector2(10, 4), Vector2(0, 14)]: gelijk(w._wat(r.get_center() + q), "ding:verfpot_%d" % i, "een tik op pot %d, %s van het midden" % [i, q])
	ruim_op()

## Op elke staplek past een konijn, goed te zien, met de muis ernaast; en wie er in het verhaal samen staan bedekken elkaar en de borden niet.
func test_staplekken() -> void:
	var w := await _wereld()
	var l: Node2D = w.dier("speler")
	var m: Node2D = w.dier("maatje")
	for naam: String in Platen.plek("dak")["staan"]:
		if naam in ACHTER: continue
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		waar(await w.loop("speler", naam), naam + " is te belopen")
		waar(w.bedekt(l.voet()) < 0.15, "%s: konijn achter een ding (%.2f)" % [naam, w.bedekt(l.voet())])
		var v: Vector2 = w._plek_naast(l.voet(), 42.0, [m, l], m.voet(), w.NAAST)
		var naast := Platen.op_plek(w.plek, v.x, v.y)
		waar(naast.distance_to(l.voet()) < 80.0 and w._goed(naast, [m, l]), "%s: plaats voor de muis ernaast (%s)" % [naam, naast])
	await w.loop("speler", "speler")
	await w.loop("maatje", "maatje")
	for id: String in ["rana", "baba"]: w.zet_dier({"id": id, "plaat": "konijn", "staplek": id})          # een poes is ongeveer zo groot
	var allen: Array = ["rana", "maatje", "speler", "baba"].map(func(id: String) -> Node2D: return w.dier(id))
	for i in range(1, 4): waar(not allen[i].vlak().grow(-3.0).intersects(allen[i - 1].vlak().grow(-3.0)), "%s staat naast %s" % [allen[i].wie, allen[i - 1].wie])
	for d: Node2D in allen:
		for b: String in dak["borden"]: waar(_ervoor(d, _om(dak["borden"][b])) < 0.03, "%s staat niet voor het bord %s (%.2f)" % [d.wie, b, _ervoor(d, _om(dak["borden"][b]))])
		waar(d.vlak().position.y > dak["rand"]["hoofd"][1] - 4.0, "%s steekt niet boven het muurtje uit: daar komt Nabil" % d.wie)
	for s: String in ["stip_hut", "stip_toeter", "stip_roepbord"]:
		await w.loop("maatje", s)
		for b: String in dak["borden"]: waar(_ervoor(m, _om(dak["borden"][b])) < 0.03, "op %s staat Stip niet voor het bord %s" % [s, b])
	ruim_op()

## Op een tablet ligt de balk over de onderkant. Dan schuift het toneel een stukje omhoog: iedereen staat in beeld, en er blijft lucht om groot in te schrijven.
func test_op_een_tablet() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		var f := maat.x / 270.0
		var onder: float = minf(maat.y, w._vrij_tot)
		for s: String in ["speler", "maatje", "rana", "baba", "stip_verfpotten"]:
			var p: Vector2 = w.staplek(s)
			var y: float = w.op_scherm(Platen.op_plek(w.plek, p.x, p.y)).y
			waar(y + 5.0 * f < onder, "%s staat in beeld op %s: %d van %d" % [s, maat, y, onder])
		var lucht := Rect2(w.op_scherm(_v(dak["lucht"])), Vector2(dak["lucht"][2], dak["lucht"][3]) * f).intersection(Rect2(Vector2.ZERO, w.size))
		waar(lucht.size.x >= 250.0 and lucht.size.y >= 220.0, "genoeg lucht op %s: %s" % [maat, lucht.size])
		waar(w.op_scherm(_v(dak["toren"]["top"])).y > 40.0, "de toren met zijn lichtjes is te zien op %s" % maat)
		ruim_op()

func test_grapjes() -> void:
	var w := await _wereld()
	for g: Dictionary in Platen.plek("dak")["grapjes"]:
		var som := Vector2.ZERO
		for s: Dictionary in g["doet"]: if s.has("schuif"): som += _v(s["schuif"])
		gelijk(som, Vector2.ZERO, g["id"] + " eindigt waar het begon")
		await w.speel_grapje(g["id"])
		gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
	ruim_op()

## Het laken hangt na het grapje weer zoals het hing: los in het begin, vast als de knijpers er zijn, en dicht als Rana slaapt.
func test_de_hut_blijft_zoals_hij_was() -> void:
	var w := await _wereld()
	for stand: Array in [["hut#los", true, "hut#los"], ["hut#vast", false, "hut#vast"], ["hut#dicht", false, "hut#dicht"], ["hut#slaapt", true, "hut#slaapt"]]:
		w.zet_beeld("hut", stand[0], stand[1])
		await w.speel_grapje("hut")
		waar(str(w.ding("hut")["naam"]).begins_with(stand[2]), "de hut is weer %s, en niet %s" % [stand[2], w.ding("hut")["naam"]])
	ruim_op()

## Het hout binnen de lijst is leeg en een kleur, precies waar dak.json zegt dat de letters komen, ook als het bord licht geeft.
func test_borden() -> void:
	for q: Array in [["hut", "hutbord", "hutbord"], ["hut", "hutbord", "hutbord#licht"], ["roepbord", "roepbord", "roepbord"], ["roepbord", "roepbord", "roepbord#licht"], ["leitje", "leitje", "leitje"]]:
		var img := _beeld(Platen.ding("dak", q[2]))
		var vak := _om(dak["borden"][q[0]]).grow(-0.5)
		var hoek := _hoek(q[1], q[2])
		var kleuren := {}
		for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[img.get_pixelv(Vector2i(Vector2(x, y) - hoek))] = true
		gelijk(kleuren.size(), 1, "kleuren op het lege " + q[2])
		waar(kleuren.keys()[0].get_luminance() < 0.4, q[2] + " is donker")
	# en de letters passen erop
	for q: Array in [["hut", "ranaa"], ["roepbord", "baabaa"]]:
		var b: Dictionary = dak["borden"][q[0]]
		var o := Opschrift.maak(q[1], b)
		for p in o.lichtjes(): waar(_om(b).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [q[1], p])
		o.free()

func test_bootjes() -> void:
	var b: Dictionary = dak["boot"]
	var maat := float(b["maat"])
	for soort: String in ["wacht", "lig", "vaart"]: gelijk(b[soort].size(), 4, soort)
	for soort: String in ["wacht", "lig"]:
		var rij := range(4)
		rij.sort_custom(func(i: int, k: int) -> bool: return b[soort][i][0] > b[soort][k][0])
		gelijk(rij, [0, 2, 3, 1], "de volgorde van rechts naar links (%s), zoals in dak.json staat" % soort)
	var boot := Rect2(_beeld(Platen.plaat("bootjes", "boot/leeg#0")).get_used_rect())
	boot.position += Platen.plaat("bootjes", "boot/leeg#0").schuif
	boot.size.y = -boot.position.y                            # zonder het spiegelbeeld
	var om := func(voet: Array) -> Rect2: return Rect2(_v(voet) + boot.position * maat, boot.size * maat)
	var zicht := Rect2(dak["zoom"]["zee"][0] - 67.5, dak["zoom"]["zee"][2], 135.0, 130.0)      # tweemaal zo groot, op een tablet
	for i in 4:
		gelijk(b["vaart"][i][0], b["wacht"][i], "de weg van bootje %d begint waar het wacht" % i)
		gelijk(b["vaart"][i][-1], b["lig"][i], "en eindigt waar het ligt")
		for k in i:
			waar(not om.call(b["wacht"][i]).grow(-1.0).intersects(om.call(b["wacht"][k])), "bootje %d en %d wachten naast elkaar" % [k, i])
			waar(not om.call(b["lig"][i]).grow(-1.0).intersects(om.call(b["lig"][k])), "bootje %d en %d liggen naast elkaar" % [k, i])
		for soort: String in ["wacht", "lig"]: waar(zicht.grow(1.0).encloses(om.call(b[soort][i])), "bootje %d (%s) past in beeld: %s in %s" % [i, soort, om.call(b[soort][i]), zicht])
		var voet := _v(b["wacht"][i])
		waar(not _dekt("stad", "stad", voet) and voet.y > 192.0, "bootje %d wacht op zee" % i)
		waar(_dekt("stad", "stad", _v(b["lig"][i])), "bootje %d ligt achter de huizen" % i)
		var zeil := _v(b["lig"][i]) + _v(b["zeil"]) * maat
		waar(not _dekt("stad", "stad", zeil) and not _dekt("nest", "nest#0", zeil), "van bootje %d zie je daar het zeil" % i)

## In hoofdstukje 4 en 5 staat er een letter op elk zeil. Er valt niets voor, ook niet als het bootje achter de huizen ligt: zonder zijn puntje is Baa geen Baa.
func test_de_letters_op_de_zeilen() -> void:
	var b: Dictionary = dak["boot"]
	var maat := float(b["maat"])
	var ervoor := [["stad", "stad"], ["nest", "nest#0"], ["schoorsteen", "schoorsteen"], ["hut", "hut#vast"], ["toeter", "toeter#0"], ["leitje", "leitje"], ["roepbord", "roepbord"]]
	for wie: Dictionary in [Hoofdstuk4.WACHT, Hoofdstuk5.OP_ZEE]: for l: String in wie:
		var bootje := Bootje.maak(l, b)
		var img: Image = Bootje._letter(l, true, bootje._ruimte()).get_image()
		bootje.free()
		for soort: String in ["wacht", "lig"]:
			var zeil := _v(b[soort][wie[l]]) + _v(b["zeil"]) * maat
			var weg := 0
			for deint: int in b["deint"]: for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a > 0.5:
				var p := zeil + (Vector2(x + 0.5, y + 0.5 + deint) - Vector2(img.get_size()) * 0.5) * maat
				if ervoor.any(func(q: Array) -> bool: return _dekt(q[0], q[1], p)): weg += 1
			gelijk(weg, 0, "zoveel beeldpunten van %s zijn weg (%s)" % [l, soort])

## Achter het vrije stuk muurtje is plaats voor een groot hoofd: voor de stad, achter het muurtje, en er staat niets voor.
func test_de_rand() -> void:
	var w := await _wereld()
	var h := _v(dak["rand"]["hoofd"])
	var z: int = w.laag(h)
	for id: String in ["stad", "pleintje", "rook"]: waar(w.ding(id)["s"].z_index < z, id + " is achter Nabil")
	for id: String in ["rand", "nest", "toeter"]: waar(w.ding(id)["s"].z_index > z, id + " is voor Nabil")
	waar(_dekt("rand", "rand", h + Vector2(0, 1)) and not _dekt("rand", "rand", h - Vector2(0, 1)), "het punt ligt op de bovenkant van het muurtje")
	for y in range(int(h.y) - 32, int(h.y)):
		for x in range(int(dak["rand"]["vrij"][0]), int(dak["rand"]["vrij"][1]) + 1):
			for q: Array in [["nest", "nest#0"], ["schoorsteen", "schoorsteen"], ["toeter", "toeter#0"], ["leitje", "leitje"], ["hut", "hut#vast"]]:
				if _dekt(q[0], q[1], Vector2(x, y)) and x > int(dak["rand"]["vrij"][0]) + 5: return fout("%s staat voor het vrije stuk, op %d, %d" % [q[0], x, y])
	ruim_op()

## Wie in de hut zit zit achter het laken en voor de deken, en zijn kop is te zien; is het laken dicht, dan zie je niets meer van hem.
func test_in_de_hut() -> void:
	var w := await _wereld()
	var r: Node2D = w.zet_dier({"id": "rana", "plaat": "konijn", "staplek": "rana_hut", "houding": "zit"})
	waar(r.z_index > w.ding("hut_binnen")["s"].z_index and r.z_index < w.ding("hut")["s"].z_index, "Rana zit tussen de deken en het laken")
	var midden: Vector2 = r.voet() + Vector2(8, -28)
	waar(not _dekt("hut", "hut#vast", midden) and not _dekt("hutbord", "hutbord", midden), "door de opening zie je haar kop")
	for n: String in ["hut#dicht", "hut#slaapt0", "hut#slaapt1"]: waar(_dekt("hut", n, midden), n + " hangt ervoor")
	waar(_dekt("hut_binnen", "hut_binnen", _v(dak["hut"]["oren"]) + Vector2(0, 1)), "de oren steken boven het laken uit")
	ruim_op()

func test_het_trapgat() -> void:
	var g: Array = dak["luik"]["gat"]
	var img := _beeld(Platen.ding("dak", "luik#open"))
	var hoek := _hoek("luik", "luik#open")
	var onder := Vector2(g[0] + g[2] / 2.0, g[1] + g[3])
	waar(img.get_pixelv(Vector2i(onder - Vector2(0, 2) - hoek)).get_luminance() < 0.75 and img.get_pixelv(Vector2i(onder + Vector2(0, 2) - hoek)).get_luminance() > 0.5, "de onderkant van het gat is de rand van hout")

# ------------------------------------------------------------------ de nacht

## De lucht is leeg: er hangt niets, en de kleuren liggen dicht bij elkaar. Alleen kleine sterren: een grote stip zou op een lichtje lijken.
func test_de_lucht_is_leeg() -> void:
	var l := Rect2(_v(dak["lucht"]), Vector2(dak["lucht"][2], dak["lucht"][3]))
	var p := Platen.plek("dak")
	for d: Dictionary in p["dingen"]:
		if d["id"] in ["rook", "nest"] or not Platen.heeft_ding("dak", d["beeld"][0]): continue
		var img := _beeld(Platen.ding("dak", d["beeld"][0]))
		var hoek := _hoek(d["id"], d["beeld"][0])
		var over := 0
		for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a > 0.5 and l.has_point(hoek + Vector2(x, y) + Vector2(0.5, 0.5)): over += 1
		waar(over < l.get_area() * 0.004, "%s hangt niet in de lucht: %d pixels" % [d["id"], over])
	var nacht := Platen.beeld("dak", "avond").get_image()
	var licht := 0
	for y in range(int(l.position.y), 150):
		for x in range(int(l.position.x), int(l.end.x)):
			if nacht.get_pixel(x, y).get_luminance() < 0.42: continue
			licht += 1
			for q: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]: waar(nacht.get_pixelv(Vector2i(x, y) + q).get_luminance() < 0.42, "een ster van een pixel op %d, %d" % [x, y])
	waar(licht > 10 and licht < 140, "sterren: %d" % licht)

## Per letter genoeg huizen in de stad, elk op een donkere gevel, te zien achter alles wat op het dak staat, en zo ver uit elkaar dat het geen woord wordt.
func test_de_stad() -> void:
	var alle: Array = []
	var stad := _beeld(Platen.ding("dak", "stad@avond"))
	var hoek := _hoek("stad", "stad@avond")
	for l: String in LETTERS:
		waar(dak["stad"][l].size() >= 6 and dak["stad"][l].size() <= 10, "%s: %d huizen" % [l, dak["stad"][l].size()])
		for p: Array in dak["stad"][l]:
			var q := _v(p)
			var img := _beeld(Platen.ding("dak", "letterlicht/%s#0" % l))
			var te_zien := 0
			var letter := 0
			for y in img.get_height():
				for x in img.get_width():
					if img.get_pixel(x, y).a < 1.0: continue
					letter += 1
					var hier := q + Platen.ding("dak", "letterlicht/%s#0" % l).schuif + Vector2(x, y)
					if not [["hut_binnen", "hut_binnen"], ["hut", "hut#dicht"], ["nest", "nest#0"], ["toeter", "toeter#0"], ["leitje", "leitje"], ["roepbord", "roepbord"], ["rand", "rand"]].any(func(d: Array) -> bool: return _dekt(d[0], d[1], hier)) and hier.x < 270.0: te_zien += 1
			gelijk(te_zien, letter, "%s op %s is helemaal te zien, ook zijn lichtje" % [l, p])
			var k := stad.get_pixelv(Vector2i(q - hoek))
			waar(k.a == 1.0 and k.get_luminance() < 0.32, "%s op %s ligt op een donkere gevel" % [l, p])
			alle.append([q, l])
	alle.sort_custom(func(a: Array, b: Array) -> bool: return a[0].x > b[0].x)
	for i in alle.size():
		for k in i:
			var af: Vector2 = (alle[i][0] - alle[k][0]).abs()
			waar(af.x >= 11.0 or af.y >= 9.0, "%s en %s staan los van elkaar: %s en %s" % [alle[k][1], alle[i][1], alle[k][0], alle[i][0]])

## Van rechts naar links staat er in de stad nergens per ongeluk een naar of heilig woord: niet als alles aan is, en ook niet als er pas een paar letters thuis zijn (het kind mag ze in elke
## volgorde schrijven). Eerst stond er Raa met Baa erachter, zolang de Alif ertussen nog donker was.
func test_de_stad_zegt_niets_naars() -> void:
	var grof := {"رب": true, "بار": true}
	var lijst := ProjectSettings.globalize_path("res://").path_join("../gereedschap/woorden/grof.txt")
	if FileAccess.file_exists(lijst): for regel in FileAccess.get_file_as_string(lijst).split("\n", false): if not regel.begins_with("#"): grof[regel.get_slice("\t", 0)] = true
	for k in range(1, 16):
		var aan := []
		for i in LETTERS.size(): if k & (1 << i): for p: Array in dak["stad"][LETTERS[i]]: aan.append([_v(p), LETTERS[i]])
		aan.sort_custom(func(a: Array, b: Array) -> bool: return a[0].x > b[0].x)
		for i in aan.size():
			var rij := [aan[i]]
			for q: Array in aan.slice(i + 1): if absf(q[0].y - rij[-1][0].y) <= 9.0 and rij[-1][0].x - q[0].x <= 34.0: rij.append(q)      # de volgende die op dezelfde hoogte hangt
			var woord := "".join(rij.map(func(q: Array) -> String: return Woorden.letter(q[1])["ar"]))
			for g: String in grof: waar(not woord.begins_with(g), "%s: %s" % [" ".join(rij.slice(0, g.length()).map(func(q: Array) -> String: return "%s %s" % [q[1], q[0]])), "samen iets uit grof.txt"])

## Ver weg, boven op de heuvel, kan een tweede deur glimmen: midden op die deur, en er staat niets voor.
func test_de_tweede_deur() -> void:
	var w := await _wereld(MATEN[0], {"avond": true})
	var d := _ding("tuindeur")
	var p := Platen.op_plek(Platen.plek("dak"), d["x"], d["z"], d["y"])
	var stad := _beeld(Platen.ding("dak", "stad"))
	var kleur := func(q: Vector2) -> Color: return stad.get_pixelv(Vector2i(q - _hoek("stad", "stad")))
	waar(kleur.call(p).a == 1.0 and kleur.call(p) != kleur.call(p + Vector2(5, 0)) and kleur.call(p) != kleur.call(p - Vector2(5, 0)), "hij ligt op de deur in het muurtje")
	for q: Vector2 in [Vector2.ZERO, Vector2(-4, 0), Vector2(4, 0), Vector2(0, 4)]: waar(not _dekt("roepbord", "roepbord", p + q), "het dakje van het bord hangt er niet voor")
	w.zet_beeld("tuindeur", "tuindeur", true)
	gelijk(w.ding("tuindeur")["lus"].size(), 6, "hij glimt op, en is weer even weg")
	waar(w.ding("tuindeur")["s"].z_index > w.ding("stad")["s"].z_index and w.ding("tuindeur")["s"].z_index < w.ding("rand")["s"].z_index, "op de stad, en achter alles op het dak")
	ruim_op()

## In de nacht brandt alleen wat licht geeft. avond.gdshader herkent een lamp aan zijn kleur: een citroen met toevallig dat geel zou ook branden.
func test_nacht() -> void:
	const LICHT := ["zwerm", "hutbord#licht", "roepbord#licht", "luik#open", "letterlicht", "tuindeur", "verfpot", "ster", "stad@avond"]
	var lampen: Array[Vector3] = []
	for q: String in (load("res://schermen/wereld/avond.gdshader") as Shader).code.get_slice("GLOEI[14]", 1).get_slice("};", 0).split("vec3(", false).slice(1):
		var d := q.get_slice(")", 0).split_floats(",")
		lampen.append(Vector3(d[0], d[1], d[2]))
	gelijk(lampen.size(), 14, "lampkleuren")
	var img := Platen._textuur("res://plekken/dak/dingen.png").get_image()
	for n: String in Platen._atlas("res://plekken/dak/dingen").keys():
		if LICHT.any(func(l: String) -> bool: return n.begins_with(l)): continue
		var vak := Rect2i(Platen.ding("dak", n).tex.region)
		var kleuren := {}
		for x in range(vak.position.x, vak.end.x): for y in range(vak.position.y, vak.end.y): kleuren[img.get_pixel(x, y)] = true
		for c: Color in kleuren:
			if c.a > 0.0 and lampen.any(func(l: Vector3) -> bool: return (Vector3(c.r, c.g, c.b) * 255.0 - l).abs()[(Vector3(c.r, c.g, c.b) * 255.0 - l).abs().max_axis_index()] < 2.6): fout("%s brandt in de nacht door de kleur #%s" % [n, c.to_html(false)])

## 's Nachts staan er sterren die af en toe even weg zijn, en de stad heeft haar eigen donkere plaat; overdag zie je daar niets van.
func test_dag_en_nacht() -> void:
	var w := await _wereld()
	var sterren: Array = Platen.plek("dak")["dingen"].map(func(d: Dictionary) -> String: return d["id"]).filter(func(id: String) -> bool: return id.begins_with("ster_"))
	waar(sterren.size() >= 12, "sterren die twinkelen: %d" % sterren.size())
	for id: String in sterren: gelijk(w.ding(id)["s"].texture.get_size(), Vector2(1, 1), "overdag geen sterren")
	var dag: Rect2 = (w.ding("stad")["s"].texture as AtlasTexture).region
	w.zet_tijd({"licht": "avond"})
	waar(w.avond, "het is nacht")
	waar(sterren.filter(func(id: String) -> bool: return w.ding(id)["s"].texture.get_size() == Vector2(3, 3)).size() > sterren.size() / 2, "'s nachts wel, en af en toe is er een even weg")
	waar((w.ding("stad")["s"].texture as AtlasTexture).region != dag, "de stad is donker")
	w.zet_tijd({"licht": "dag"})
	waar((w.ding("stad")["s"].texture as AtlasTexture).region == dag, "en weer licht")
	ruim_op()

# ------------------------------------------------------------------ de letter Noen

## Leg de letter over het nest: elk punt midden op zijn lijn ligt op de rand van takken, en zijn puntje op het ei. Net als op het plein, want het is hetzelfde nest.
func test_het_nest_is_noen() -> void:
	var img := _beeld(Platen.ding("dak", "nest#0"))
	var hoek := _hoek("nest", "nest#0")
	var v: Array = dak["nest"]["vak"]
	var vak := Rect2(v[0], v[1], v[2], v[3])
	var gaten := Schrijver.puntjes("noen_los")
	var doos := Schrijver.kader(Schrijver.romp("noen_los") + [gaten]).grow(LetterFiguur.DIK)
	var pixel := func(u: Vector2) -> Color: return img.get_pixelv(Vector2i((vak.position + (u - doos.position) / doos.size * vak.size - hoek).floor()))
	var lijn := Schrijver.romp("noen_los")[0]
	var raak := Array(lijn).filter(func(u: Vector2) -> bool: return pixel.call(u).a > 0.95 and pixel.call(u).get_luminance() < 0.62).size()
	waar(float(raak) / lijn.size() > 0.9, "het nest heeft de vorm van Noen (%d van %d punten)" % [raak, lijn.size()])
	waar(pixel.call(gaten[0]).get_luminance() > 0.85, "zijn puntje ligt op het ei")

# ------------------------------------------------------------------ de hulpjes die bij deze plek horen

## De stad gaat aan: overal waar deze letter hangt, en nergens anders. Vliegen er lichtjes, dan komen ze uit de toren en eindigen ze bij de huizen.
func test_stadslichtjes() -> void:
	var w := await _wereld(MATEN[0], {"avond": true})
	var s := Stadslichtjes.maak(w, dak)
	waar(s.z_index > w.ding("stad")["s"].z_index and s.z_index < w.ding("rand")["s"].z_index, "tussen de stad en het muurtje")
	for l: String in LETTERS:
		waar(not s.is_aan(l), l + " is nog donker")
		await s.gaat_aan(l)
		waar(s.is_aan(l), l + " is aan")
	Hoofd.rust = false
	Engine.time_scale = 20.0
	var t := Stadslichtjes.maak(w, dak)
	t.gaat_aan("noen")
	await beelden(2)
	waar(not t.is_aan("noen") and t._vlucht.size() > 6, "de lichtjes zijn onderweg")
	for i in 400:
		if t.is_aan("noen"): break
		await beelden(1)
	waar(t.is_aan("noen"), "en ze komen aan")
	Engine.time_scale = 1.0
	ruim_op()

## Wie achter een rand vandaan komt zie je er alleen boven; daarna hangt hij weer gewoon in het toneel, precies waar hij stond.
func test_kijkgat() -> void:
	var w := await _wereld()
	var onder: float = dak["luik"]["gat"][1] + dak["luik"]["gat"][3]
	var b: Node2D = w.zet_dier({"id": "baba", "plaat": "konijn", "staplek": "baba_luik"})
	var hier := b.position
	var g := Kijkgat.maak(w, onder)
	await g.omlaag(b)
	waar(b.position.y + g.position.y + b.vlak().position.y - b.position.y >= onder, "eerst zit hij helemaal onder de rand")
	await g.omhoog(b)
	gelijk(b.get_parent(), g, "hij hangt in het gat")
	gelijk(b.global_position.round(), (w.toneel().global_transform * hier).round(), "op zijn plaats")
	waar(g.clip_contents and absf(g.position.y + g.size.y - onder) < 0.1, "alles onder de rand is weg")
	g.laat_los(b)
	gelijk(b.get_parent(), w.toneel(), "en weer gewoon in het toneel")
	gelijk(b.position, hier, "op dezelfde plaats")
	ruim_op()

## Een los stukje van iemand op zijn punt: eerst helemaal weg, dan met zijn voet op dat punt, en zo diep in het beeld als het punt zegt.
func test_losse_stukjes() -> void:
	var w := await _wereld()
	var p: Array = dak["rand"]["slurf"]
	var g := Kijkgat.maak(w, p[1])
	var s := g.hang("boot/leeg#0", p, "bootjes")
	waar(s.position.y + s.offset.y >= g.size.y, "eerst is er niets van hem te zien")
	await g.omhoog(s)
	gelijk(s.position + g.position, _v(p), "dan staat hij op zijn punt")
	gelijk([s.scale.x, s.z_index], [-1.0, w.laag(_v(p))], "gespiegeld, en achter het muurtje")
	s.wissel("boot/verf#0")
	gelijk((s.texture as AtlasTexture).region, Platen.plaat("bootjes", "boot/verf#0").tex.region, "hij doet iets anders")
	s.wissel("boot/leeg")
	s._process(1.0)
	gelijk((s.texture as AtlasTexture).region, Platen.plaat("bootjes", "boot/leeg#1").tex.region, "zonder nummer beweegt hij")
	for q: Array in [["oren", "hut_binnen", "hut"], ["kussens", "kussens", ""]]:
		var l := Kijkgat.los(w, "boot/leeg#0", dak["hut"][q[0]], "bootjes")
		waar(l.z_index > w.ding(q[1])["s"].z_index, "%s: voor %s" % [q[0], q[1]])
		if q[2] != "": waar(l.z_index < w.ding(q[2])["s"].z_index, "%s: achter %s" % [q[0], q[2]])
	ruim_op()
