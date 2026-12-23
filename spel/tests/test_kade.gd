# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De kade en de bootjes: kloppen de punten in kade.json met het beeld, en is er op elke plek ruimte?
const DINGEN := ["zwerm", "torenlamp", "schildpad", "sloep", "paal", "meeuw", "poort", "poortbord", "stadsbord", "kruk", "pet", "kist", "krab"]
const BEELDJES := ["poort#dicht", "poort#kier", "poort#open", "torenlamp#uit", "torenlamp#aan", "poortbord#licht", "stadsbord#licht", "meeuw#roept", "meeuw#vliegt0", "meeuw#vliegt1", "meeuw#glijdt"]
const LADING := ["leeg", "doek", "verf", "thee", "bananen", "kist", "lucifers", "laarzen", "knijpers", "kussens", "nacht"]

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

func test_tikvlakken() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var h := await hoofd(maat)
		var w := await h.ga("wereld", {"plek": "kade", "speler": "", "maatje": ""})
		var v: Dictionary = w.vlakken()
		for a: String in v:
			waar(v[a].size.x >= 48.0 and v[a].size.y >= 48.0, "%s is groot genoeg: %s" % [a, v[a].size])
			for b: String in v: if a < b and not "uitgang:plein" in [a, b]: waar(not v[a].intersects(v[b]), "%s en %s liggen niet over elkaar" % [a, b])
		ruim_op()

## Op elke staplek past een konijn, met de muis ernaast, allebei goed te zien; en bij de poort blijft het bord vrij.
func test_staplekken() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "kade", "speler": "konijn", "maatje": "muis"})
	var l: Node2D = w.dier("speler")
	var m: Node2D = w.dier("maatje")
	for naam: String in Platen.plek("kade")["staan"]:
		var hier: Vector2 = w.staplek(naam)
		waar(w.vrij(hier), naam + " is vrij")
		waar(await w.loop("speler", naam), naam + " is te belopen")
		waar(w.bedekt(l.voet()) < 0.15, "%s: konijn achter een ding (%.2f)" % [naam, w.bedekt(l.voet())])
		var naast: Vector2 = Platen.op_plek(w.plek, w._plek_naast(l.voet(), 42.0, [m, l], m.voet(), w.NAAST).x, w._plek_naast(l.voet(), 42.0, [m, l], m.voet(), w.NAAST).y)
		waar(naast.distance_to(l.voet()) < 70.0 and w._goed(naast, [m, l]), "%s: plaats voor de muis ernaast (%s)" % [naam, naast])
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
	var w := await h.ga("wereld", {"plek": "kade", "speler": "konijn", "maatje": "muis"})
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
	for q: Array in [["poort", "poortbord"], ["stad", "stadsbord"]]:
		var b: Dictionary = kade["borden"][q[0]]
		var plaat := Platen.ding("kade", q[1])
		var d: Dictionary = p["dingen"].filter(func(x: Dictionary) -> bool: return x["id"] == q[1])[0]
		var hoek := Platen.op_plek(p, d["x"], d["z"], d["y"]) + plaat.schuif
		var img := _beeld(plaat)
		var kleuren := {}
		for x in range(-int(b["breed"] / 2) + 1, int(b["breed"] / 2) - 1):
			for y in range(-int(b["hoog"] / 2) + 1, int(b["hoog"] / 2) - 1):
				kleuren[img.get_pixelv(Vector2i((_v(b["midden"]) + Vector2(x, y + x * b["helling"]) - hoek).floor()))] = true
		gelijk(kleuren.size(), 1, "kleuren op het lege " + q[1])
		waar(kleuren.keys()[0].get_luminance() < 0.4, q[1] + " is donker")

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

## Leg de letter over het ding: de romp van de sloep is precies Baa, met de boei als puntje, en de paal is zo lang en slank als Alif.
func test_vorm_van_de_letter() -> void:
	var p := Platen.plek("kade")
	for q: Array in [["sloep", "baa", "sloep#0", 0.93], ["paal", "alif", "paal", 0.97]]:
		var plaat := Platen.ding("kade", q[2])
		var d: Dictionary = p["dingen"].filter(func(x: Dictionary) -> bool: return x["id"] == q[0])[0]
		var hoek := Platen.op_plek(p, d["x"], d["z"], d["y"]) + plaat.schuif
		var img := _beeld(plaat)
		var vak: Array = kade[q[0]]["vak"]
		var lijnen := _omtrek(Woorden.letter(q[1])["ar"])
		var doos := Rect2(lijnen[0][0], Vector2.ZERO)
		for l: PackedVector2Array in lijnen: for w in l: doos = doos.expand(w)
		var in_ := 0
		var raak := 0
		for y in int(vak[3]):
			for x in int(vak[2]):
				var u := doos.position + (Vector2(x, y) + Vector2(0.5, 0.5)) / Vector2(vak[2], vak[3]) * doos.size
				if not lijnen.any(func(l: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(u, l)): continue
				in_ += 1
				var k := img.get_pixelv(Vector2i((Vector2(vak[0] + x, vak[1] + y) - hoek).floor()))
				if k.a > 0.95 and (q[0] == "paal" or not (k.r > k.b and k.r < 0.85 and k.r - k.g < 0.3)): raak += 1      # het bruin van de binnenkant hoort niet bij de letter
		waar(in_ > 100 and float(raak) / in_ > q[3], "%s heeft de vorm van %s (%d van %d pixels)" % [q[0], q[1], raak, in_])
		waar(absf(doos.size.x / doos.size.y - vak[2] / vak[3]) < 0.03, "%s: het vak heeft de maat van de letter" % q[0])

## De omtrek van een losse letter uit het lettertype van het spel, als veelhoeken (y omlaag).
func _omtrek(teken: String) -> Array[PackedVector2Array]:
	var f: FontFile = load("res://letters/ScheherazadeNew-Regular.ttf")
	var ts := TextServerManager.get_primary_interface()
	var rid: RID = f.get_rids()[0]
	var c := ts.font_get_glyph_contours(rid, 2048, ts.font_get_glyph_index(rid, 2048, teken.unicode_at(0), 0))
	var uit: Array[PackedVector2Array] = []
	var van := 0
	for tot: int in c["contours"]:
		var l := PackedVector2Array()
		for i in range(van, tot + 1): l.append(Vector2(c["points"][i].x, c["points"][i].y))
		uit.append(l)
		van = tot + 1
	return uit

## In de nacht brandt alleen wat licht geeft. avond.gdshader herkent een lamp aan zijn kleur: een pet met toevallig dat geel zou ook branden.
func test_nacht() -> void:
	const LICHT := ["zwerm", "torenlamp#aan", "poortbord#licht", "stadsbord#licht", "poort#open", "poort#kier", "boot/nacht"]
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
