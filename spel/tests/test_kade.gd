# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De kade en de bootjes: kloppen de punten in kade.json met het beeld, en is er op elke plek ruimte?
const DINGEN := ["zwerm", "torenlamp", "schildpad", "sloep", "paal", "meeuw", "poort", "poortbord", "stadsbord", "kruk", "pet", "kist", "krab", "krukbord", "heuveldeur", "bankje", "schildpad_lager"]
const LATER := ["krukbord", "heuveldeur", "bankje", "schildpad_lager"]      ## die zijn er pas als het verhaal ze neerzet
const BEELDJES := ["poort#dicht", "poort#kier", "poort#open", "torenlamp#uit", "torenlamp#aan", "poortbord#licht", "stadsbord#licht", "meeuw#roept", "meeuw#vliegt0", "meeuw#vliegt1", "meeuw#glijdt",
	"krukbord", "krukbord#licht", "heuveldeur#0", "heuveldeur#1", "heuveldeur#2", "bankje", "schildpad_lager#0", "schildpad_lager#duikt", "schildpad_lager#leeg"]
const LADING := ["leeg", "doek", "verf", "thee", "bananen", "kist", "krab", "lucifers", "laarzen", "knijpers", "kussens", "nacht", "zusjes", "koffer", "bankje"]      ## de laatste drie uit bootjes2

var kade: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/kade/kade.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])

func _beeld(q: Platen.Plaat) -> Image:
	return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))

func _zeil(voet: Array) -> Rect2:
	var m := Vector2(kade["boot"]["zeil_breed"], kade["boot"]["zeil_hoog"])
	return Rect2(_v(voet) + _v(kade["boot"]["zeil"]) - m / 2.0, m)

func test_alles_is_er() -> void:
	var p := Platen.plek("kade")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("kade", n), "beeldje " + n)
	for l: String in LADING: for k in 4: waar(Platen.heeft("bootjes", "boot/%s#%d" % [l, k]), "bootje %s#%d" % [l, k])
	waar(Platen.beeld("kade", "avond") != null, "de nacht")
	gelijk(p["uitgangen"].map(func(u: Dictionary) -> Array: return [u["id"], u["naar"]]), [["plein", "plein"], ["heuvel", "heuvel"]], "door de poort kom je op het plein, en in verhaal 2 op de heuvel")
	gelijk(p["uitgangen"][0]["vlak"], p["uitgangen"][1]["vlak"], "het is dezelfde poort")

func test_tikvlakken() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var h := await hoofd(maat)
		var w := await h.ga("wereld", {"plek": "kade", "speler": "", "maatje": ""})
		var v: Dictionary = w.vlakken()
		for a: String in v:
			waar(v[a].size.x >= 48.0 and v[a].size.y >= 48.0, "%s is groot genoeg: %s" % [a, v[a].size])
			for b: String in v: if a < b and not ("uitgang:plein" in [a, b] or "uitgang:heuvel" in [a, b]): waar(not v[a].intersects(v[b]), "%s en %s liggen niet over elkaar" % [a, b])
		ruim_op()

## Op elke staplek past een konijn, met Stip ernaast, allebei goed te zien; en bij de poort blijft het bord vrij.
func test_staplekken() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "kade", "speler": "konijn", "maatje": Stipje.PLAAT})
	var l: Node2D = w.dier("speler")
	var m: Node2D = w.dier("maatje")
	for naam: String in Platen.plek("kade")["staan"]:
		if naam in ["nabil_kruk", "hond6"]: continue                # daar zit alleen Nabil, met het hondje op zijn voet
		var hier: Vector2 = w.staplek(naam)
		waar(w.vrij(hier), naam + " is vrij")
		waar(await w.loop("speler", naam), naam + " is te belopen")
		waar(w.bedekt(l.voet()) < 0.15, "%s: konijn achter een ding (%.2f)" % [naam, w.bedekt(l.voet())])
		var naast: Vector2 = Platen.op_plek(w.plek, w._plek_naast(l.voet(), 42.0, [m, l], m.voet(), w.NAAST).x, w._plek_naast(l.voet(), 42.0, [m, l], m.voet(), w.NAAST).y)
		waar(naast.distance_to(l.voet()) < 70.0 and w._goed(naast, [m, l]), "%s: plaats voor Stip ernaast (%s)" % [naam, naast])
		if naam == "sloep": waar(not l.vlak().intersects(Rect2(kade["sloep"]["vak"][0] + 24, kade["sloep"]["vak"][1] + 34, 10, 9)), "de boei onder de sloep blijft te zien")
	await w.loop("speler", "poort")
	await w.loop("maatje", "stip_poort")
	waar(not l.vlak().intersects(m.vlak().grow(-2.0)), "bij de poort staan ze naast elkaar")
	for b: String in ["poort", "stad"]:
		var q: Dictionary = kade["borden"][b]
		var bord := Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
		for d: Node2D in [l, m]: waar(not d.vlak().intersects(bord), "%s staat niet voor het bord van de %s" % [d.wie, b])
	ruim_op()

func test_grapjes() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "kade", "speler": "konijn", "maatje": Stipje.PLAAT})
	for g: Dictionary in Platen.plek("kade")["grapjes"]:
		var som := Vector2.ZERO
		for s: Dictionary in g["doet"]: if s.has("schuif"): som += _v(s["schuif"])
		gelijk(som, Vector2.ZERO, g["id"] + " eindigt waar het begon")
		await w.speel_grapje(g["id"])
		gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
	w.zet_beeld("pet", "")
	waar(not w.vlakken().has("ding:kruk"), "zonder pet is er niets meer te halen bij de kruk")
	ruim_op()

## Het hout binnen de lijst is leeg en een kleur, precies waar kade.json zegt dat de letters komen.
func test_borden() -> void:
	var p := Platen.plek("kade")
	for q: Array in [["poort", "poortbord"], ["stad", "stadsbord"], ["kruk", "krukbord"], ["kruk", "krukbord#licht"]]:
		var b: Dictionary = kade["borden"][q[0]]
		var plaat := Platen.ding("kade", q[1])
		var d: Dictionary = p["dingen"].filter(func(x: Dictionary) -> bool: return x["id"] == q[1].get_slice("#", 0))[0]
		var hoek := Platen.op_plek(p, d["x"], d["z"], d["y"]) + plaat.schuif
		var img := _beeld(plaat)
		var kleuren := {}
		for x in range(-int(b["breed"] / 2) + 1, int(b["breed"] / 2) - 1):
			for y in range(-int(b["hoog"] / 2) + 1, int(b["hoog"] / 2) - 1):
				kleuren[img.get_pixelv(Vector2i((_v(b["midden"]) + Vector2(x, y + x * b["helling"]) - hoek).floor()))] = true
		gelijk(kleuren.size(), 1, "kleuren op het lege " + q[1])
		waar(kleuren.keys()[0].get_luminance() < 0.4, q[1] + " is donker")

## Het bord van Nabil en de deur op de heuvel zijn er pas als het verhaal dat zegt; tot dan is er niets te zien en niets aan te tikken.
func test_later() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "kade", "speler": "", "maatje": ""})
	var midden := _v(kade["borden"]["kruk"]["midden"])
	for id: String in LATER: waar(not w.vlakken().has("ding:" + id), id + " is nog niet aan te tikken")
	for id: String in LATER: gelijk(_beeld(Platen.ding("kade", w.ding(id)["naam"])).get_used_rect().size, Vector2i.ZERO, id + " is er nog niet")
	gelijk(w._los_ding(midden), "", "niets aan te tikken boven de lage muur")
	w.zet_beeld("krukbord", "krukbord")
	w.zet_beeld("heuveldeur", "heuveldeur", true)
	gelijk(w._los_ding(midden), "krukbord", "nu hangt het bord er")
	gelijk(w._wat(w.op_scherm(midden)), "ding:krukbord", "en een tik erop is voor dat bord, en niet voor de toren erachter")
	gelijk(w.ding("heuveldeur")["lus"].size(), 3, "en de deur op de heuvel glimt")
	var bord: Rect2 = w.vlak_van("krukbord")
	waar(absf(bord.get_center().x - w.ding("kruk")["px"].x) < 12.0 and bord.end.y < w.vlak_van("stadsbord").end.y, "het hangt boven zijn kruk: %s" % bord)
	ruim_op()

## Wat er voor verhaal 2 bij kwam. Het schildpadje zit een raam lager in dezelfde toren, en er is er altijd maar een aan te tikken. Het bankje staat naast de kruk: niet voor Nabil, en niet
## voor een bord of de poort.
func test_verhaal_2() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "kade", "speler": "konijn", "maatje": Stipje.PLAAT})
	w.zet_beeld("schildpad", "niets")
	w.zet_beeld("schildpad_lager", "schildpad_lager", true)
	gelijk(w.ding("schildpad_lager")["lus"].size(), 7, "hij knippert af en toe")
	waar(not w.vlakken().has("ding:toren") and w.vlakken().has("ding:schildpad_lager"), "een tik op de toren is nu voor het schildpadje eronder")
	await w.speel_grapje("schildpad_lager")
	var raam: Rect2 = w.vlak_van("schildpad_lager")
	waar(absf(raam.get_center().x - kade["toren"]["raam"][0]) < 2.0 and raam.position.y > kade["toren"]["raam"][1] + 12.0 and raam.end.y < 96.0, "een raam lager in de toren: %s" % raam)
	w.zet_beeld("bankje", "bankje")
	w.zet_dier({"id": "nabil", "plaat": "nabil@kruk", "staplek": "nabil_kruk"})
	for id: String in ["noera", "yara"]: w.zet_dier({"id": id, "plaat": id, "staplek": id + "_kade"})
	await beelden(3)
	var bank: Rect2 = w.vlak_van("bankje")
	waar(Rect2(0, 52, 270, 232).encloses(bank), "het hele bankje is ook op een tablet te zien: %s" % bank)
	for b: String in ["poort", "stad", "kruk"]:
		var q: Dictionary = kade["borden"][b]
		var bord := Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
		waar(not bank.intersects(bord), "het bankje staat niet voor het bord van de " + b)
		for id: String in ["noera", "yara"]: waar(not w.dier(id).vlak().intersects(bord), "%s staat niet voor het bord van de %s" % [id, b])
	waar(w.dier("nabil").z_index > w.ding("bankje")["s"].z_index and w.dier("maatje").z_index > w.ding("bankje")["s"].z_index, "Nabil en Stip zitten er niet achter")
	for id: String in ["noera", "yara"]: for wie: String in ["speler", "maatje"]: waar(not w._bezet(w.dier(wie).voet(), [w.dier("speler"), w.dier("maatje"), w.dier("nabil")]), "%s heeft de ruimte naast %s" % [wie, id])
	ruim_op()

## Van dichtbij past het hele bord van Nabil in beeld, ook boven de balk van een tablet.
func test_zoom_kruk() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(600, 800)]:
		var h := await hoofd(maat)
		var w := await h.ga("wereld", {"plek": "kade", "speler": "konijn", "maatje": Stipje.PLAAT})
		var onder: float = w.size.y - maxf(Paneel.hoog(w.size.x), w.size.y - 360.0 * w.size.x / 270.0)
		w.zet_vrij(onder)
		w._zak = w._zak_doel()
		var z: Array = kade["zoom"]["kruk"]
		w.van_dichtbij(float(z[1]), float(z[0]), float(z[2]) if w.ruim() else 0.0)
		w._zoom.x = w._zoom.z
		w._zet_camera()
		var b: Dictionary = kade["borden"]["kruk"]
		for kant: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(-0.5, 0.5), Vector2(0.5, 0.5)]:
			var p: Vector2 = w.op_scherm(_v(b["midden"]) + Vector2(b["breed"] * kant.x, b["hoog"] * kant.y + b["breed"] * kant.x * b["helling"]))
			waar(Rect2(0, 0, w.size.x, onder).has_point(p), "een hoek van het bord op %s: %s" % [maat, p])
		ruim_op()

## Nabil zit op zijn kruk, ook als hij er zelf naartoe loopt, en je ziet hem ervoor.
func test_kruk() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "kade", "speler": "konijn", "maatje": Stipje.PLAAT})
	var n: Node2D = w.zet_dier({"id": "nabil", "plaat": "olifant", "staplek": "poort"})
	for keer: String in ["loopt", "staat er al"]:
		if keer == "loopt": await w.loop("nabil", "nabil_kruk")
		else: n = w.zet_dier({"id": "nabil", "plaat": "olifant", "staplek": "nabil_kruk"})
		gelijk(n.voet(), w.ding("kruk")["px"], keer + ": precies op de kruk")
		waar(n.z_index > w.ding("kruk")["s"].z_index, keer + ": ervoor")
	waar(await w.loop("speler", "stip_kruk"), "jij kunt naast hem staan")
	ruim_op()

func test_bootjes() -> void:
	var b: Dictionary = kade["boot"]
	for soort: String in ["wacht", "lig", "vaart"]: gelijk(b[soort].size(), 4, soort)
	for i in 4:
		gelijk(b["vaart"][i][0], b["wacht"][i], "de weg van bootje %d begint waar het wacht" % i)
		gelijk(b["vaart"][i][-1], b["lig"][i], "en eindigt waar het ligt")
		for k in i: waar(not _zeil(b["lig"][i]).grow(3.0).intersects(_zeil(b["lig"][k]).grow(3.0)), "zeil %d en %d aan de kade" % [k, i])
	# tweemaal zo groot is er 135 pixels breed en 180 hoog te zien: daar passen wie wacht en wie er straks ligt in
	var zicht := Rect2(kade["zoom"]["zee"][0] - 67.5, 0.0, 135.0, 180.0)
	for i in 2: for soort: String in ["wacht", "lig"]:
		var q := Platen.plaat("bootjes", "boot/doek#0")
		var r := Rect2(_beeld(q).get_used_rect())
		r.position += _v(b[soort][i]) + q.schuif
		r.size.y -= 6.0                                                     # zonder het spiegelbeeld
		waar(zicht.grow(1.0).encloses(r), "bootje %d (%s) past in beeld: %s in %s" % [i, soort, r, zicht])
	waar(not _zeil(b["wacht"][0]).intersects(_zeil(b["wacht"][1])), "de eerste twee wachten naast elkaar")
	for k in 4: gelijk(_beeld(Platen.plaat("bootjes", "boot/leeg#%d" % k)).get_used_rect().position.y - _beeld(Platen.plaat("bootjes", "boot/leeg#0")).get_used_rect().position.y, int(b["deint"][k]), "beeldje %d deint" % k)
	# waar de letter komt is het zeil licht en leeg, op elke lading
	for l: String in LADING:
		var q := Platen.plaat("bootjes", "boot/%s#0" % l)
		var img := _beeld(q)
		var vak := _zeil([0, 0])
		vak.position -= q.schuif
		var donkerst := 1.0
		for x in range(int(vak.position.x) + 1, int(vak.end.x) - 1):
			for y in range(int(vak.position.y) + 1, int(vak.end.y) - 1): donkerst = minf(donkerst, img.get_pixel(x, y).get_luminance() * img.get_pixel(x, y).a)
		waar(donkerst > 0.85, "het zeil van %s is leeg (%.2f)" % [l, donkerst])

## Leg de letter over het ding: de romp van de sloep loopt zoals Baa, met de boei als puntje, en de paal is zo lang en slank als Alif. Gemeten met de letter zoals
## hij in het spel verschijnt: elk punt midden op zijn lijn ligt op het ding.
func test_vorm_van_de_letter() -> void:
	var p := Platen.plek("kade")
	for q: Array in [["sloep", "baa", "sloep#0", 0.85], ["paal", "alif", "paal", 0.97]]:
		var plaat := Platen.ding("kade", q[2])
		var d: Dictionary = p["dingen"].filter(func(x: Dictionary) -> bool: return x["id"] == q[0])[0]
		var hoek := Platen.op_plek(p, d["x"], d["z"], d["y"]) + plaat.schuif
		var img := _beeld(plaat)
		var v: Array = kade[q[0]]["vak"]
		var vak := Rect2(v[0], v[1], v[2], v[3])
		var sleutel: String = q[1] + "_los"
		var gaten := Schrijver.puntjes(sleutel)
		var doos := Schrijver.kader(Schrijver.romp(sleutel) + ([gaten] if not gaten.is_empty() else [])).grow(LetterFiguur.DIK)
		var is_ding := func(u: Vector2) -> bool:
			var z := Vector2i((vak.position + (u - doos.position) / doos.size * vak.size - hoek).floor())
			var k := img.get_pixelv(z) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(z) else Color(0, 0, 0, 0)
			return k.a > 0.95 and (q[0] == "paal" or not (k.r > k.b and k.r < 0.85 and k.r - k.g < 0.3))      # het bruin van de binnenkant hoort niet bij de letter
		var lijn := Schrijver.romp(sleutel)[0]
		var raak := Array(lijn).filter(is_ding).size()
		waar(float(raak) / lijn.size() > q[3], "%s heeft de vorm van %s (%d van %d punten)" % [q[0], q[1], raak, lijn.size()])
		for g in gaten: waar(is_ding.call(g), "%s: het puntje ligt op de boei" % q[0])
		var f := LetterFiguur.maak(q[1], 58.0)
		waar(absf(f.vlak().size.x / f.vlak().size.y - vak.size.x / vak.size.y) < 0.03, "%s: het vak heeft de maat van de letter" % q[0])
		f.free()

## In de nacht brandt alleen wat licht geeft. avond.gdshader herkent een lamp aan zijn kleur: een pet met toevallig dat geel zou ook branden.
func test_nacht() -> void:
	const LICHT := ["zwerm", "torenlamp#aan", "poortbord#licht", "stadsbord#licht", "krukbord#licht", "heuveldeur", "poort#open", "poort#kier", "boot/nacht"]
	var lampen: Array[Vector3] = []
	for q: String in (load("res://schermen/wereld/avond.gdshader") as Shader).code.get_slice("GLOEI[14]", 1).get_slice("};", 0).split("vec3(", false).slice(1):
		var d := q.get_slice(")", 0).split_floats(",")
		lampen.append(Vector3(d[0], d[1], d[2]))
	gelijk(lampen.size(), 14, "lampkleuren")
	for vel: String in ["res://plekken/kade/dingen", "res://beeld/bootjes"]:
		var img := Platen._textuur(vel + ".png").get_image()
		for n: String in Platen._atlas(vel).keys():
			if LICHT.any(func(l: String) -> bool: return n.begins_with(l)): continue
			var vak := Rect2i(Platen._plaat(vel, n).tex.region)
			var kleuren := {}
			for x in range(vak.position.x, vak.end.x): for y in range(vak.position.y, vak.end.y): kleuren[img.get_pixel(x, y)] = true
			for c: Color in kleuren:
				if c.a > 0.0 and lampen.any(func(l: Vector3) -> bool: return (Vector3(c.r, c.g, c.b) * 255.0 - l).abs()[(Vector3(c.r, c.g, c.b) * 255.0 - l).abs().max_axis_index()] < 2.6):
					fout("%s brandt in de nacht door de kleur #%s" % [n, c.to_html(false)])

## Een letter met ogen wordt maar een keer uitgerekend: op een trage telefoon duurt dat een tiende tel, en dan hapert het als hij opkomt.
func test_een_letter_wordt_maar_een_keer_uitgerekend() -> void:
	var eerste := LetterFiguur.maak("raa", 77.0)
	var tweede := LetterFiguur.maak("raa", 77.0)
	waar(not eerste._platen.is_empty() and is_same(eerste._platen, tweede._platen), "de tweede keer staat hij er meteen")
	eerste.free()
	tweede.free()
