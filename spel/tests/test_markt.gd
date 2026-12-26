# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De markt: kloppen de punten in markt.json met het beeld, staat er niemand voor wat het kind moet zien, en zijn de steelpan en Moenier echt de letters Sien en Miem?
const DINGEN := ["toren", "zwerm", "huisluiken", "viskraam", "viskraambord", "luik", "scherm_vis", "vuurtje", "pan", "viskist", "dadelkraam", "dadelkraambord", "luik_dadel", "scherm_dadel", "dadels", "doek", "masker", "pit", "zakdadels", "kratten", "haanbord", "mand", "slingers", "meeuw", "moenier", "kraamplankje", "dana"]
const BEELDJES := ["viskraambord", "viskraambord#licht", "dadelkraambord", "dadelkraambord#zwak0", "dadelkraambord#zwak2", "dadelkraambord#licht", "haanbord", "haanbord#licht", "luik#dicht", "luik#kier", "luik#knipper", "luik#open", "luik_dadel#dicht", "luik_dadel#open",
	"scherm_vis#op", "scherm_vis#half", "scherm_vis#uit", "scherm_dadel#op", "scherm_dadel#half", "scherm_dadel#uit", "slingers#rol", "slingers#waai0", "slingers#waai1", "slingers#waai2", "slingers#waai3", "huisluiken#dicht", "huisluiken#een", "huisluiken#open",
	"pan#0", "pan#sis0", "pan#sis1", "viskist#0", "viskist#1", "viskist#2", "doek#ligt", "doek#beweegt0", "doek#beweegt1", "doek#glijdt0", "doek#glijdt1", "doek#glijdt2", "masker#op0", "masker#op1", "masker#0", "masker#bek1", "masker#bek2", "masker#bek3",
	"mand", "mand#wiebel0", "mand#wiebel1", "mand#kier", "mand#krab", "mand#krab1", "zakdadels", "pit#0", "pit#1", "pit#2", "meeuw#duikt0", "meeuw#duikt1", "meeuw#vis0", "meeuw#vis1",
	"moenier#0", "moenier#kauwt0", "moenier#kauwt1", "moenier#kijkt", "moenier#rust0", "kraamplankje", "dana#0", "dana#5", "dana#weg"]
const STRAKS := ["viskist", "masker", "moenier", "mand", "zakdadels", "pit", "meeuw"]      ## die zijn er pas als het verhaal ze neerzet
const BORDEN := {"viskraam": "viskraambord", "dadelkraam": "dadelkraambord", "haan": "haanbord", "mand": "mand"}
const WOORDEN := {"viskraam": "samak", "dadelkraam": "tamr", "haan": "jawm", "mand": "maa"}
const VOORAAN := ["speler", "maatje", "viskraam", "dadelkraam", "kratten", "mand", "nabil_vis", "nabil_dadel", "rana_dadels", "stip_viskraam", "stip_dadelkraam", "stip_kratten", "stip_mand", "stip_grotetrap"]
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]

var markt: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/markt/markt.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
static func _vier(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek("markt")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

## Waar de linkerbovenhoek van een beeldje van dit ding op de plek ligt.
func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("markt"), d["x"], d["z"], d["y"]) + Platen.ding("markt", naam).schuif

## De kleur van dit beeldje op een punt van de plek; doorzichtig waar niets is.
func _kleur(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(Platen.ding("markt", naam))
	var q := Vector2i((p - _hoek(id, naam)).floor())
	return img.get_pixelv(q) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) else Color(0, 0, 0, 0)

## Hoeveel punten van dit vak (kunstpixels) dit dier bedekt.
func _ervoor(d: Node2D, vak: Rect2) -> int:
	var img: Image = (d.lijf().texture as AtlasTexture).atlas.get_image().get_region(Rect2i((d.lijf().texture as AtlasTexture).region))
	var hoek: Vector2 = d.vlak().position
	var n := 0
	for y in range(int(vak.position.y), int(vak.end.y)):
		for x in range(int(vak.position.x), int(vak.end.x)):
			var q := Vector2i((Vector2(x, y) - hoek).floor())
			if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) and img.get_pixelv(q).a > 0.5: n += 1
	return n

func _wereld(maat := MATEN[0], gegevens := {}) -> Scherm:
	var h := await hoofd(maat)
	var w := await h.ga("wereld", {"plek": "markt", "speler": "konijn", "maatje": Reis.SPELERS["maatje"]}.merged(gegevens, true))
	w.zet_vrij(maat.y - _balk(maat))
	await beelden(3)
	return w

## Zo hoog is de balk met de tas in twee rijen: op een telefoon van 360 x 640 zie je dan rij 0 tot 324, op een kleine tablet 232 rijen.
static func _balk(maat: Vector2i) -> float: return maxf(maat.y - 324.0 * maat.x / 270.0, 228.0 * maat.x / 480.0 if maat.x < 600 else 260.0)

func test_alles_is_er() -> void:
	var p := Platen.plek("markt")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("markt", n), "beeldje " + n)
	for s: String in VOORAAN + ["haan", "nabil_boot", "nabil_links", "nabil_midden", "nabil_rechts"]: waar(p["staan"].has(s), "staplek " + s)
	for s: String in ["viskraambord", "luik", "pan", "viskist", "dadelkraambord", "doek", "masker", "dadels", "haanbord"]: waar(p["staan"].has("stip_" + s), "Stip kan %s aanwijzen" % s)
	gelijk(p["uitgangen"].map(func(u: Dictionary) -> Array: return [u["id"], u["naar"]]), [["grotetrap", "grotetrap"]], "uitgangen")
	for id: String in STRAKS: waar(_beeld(Platen.ding("markt", _ding(id)["beeld"][0])).get_used_rect().size == Vector2i.ZERO, id + " is er nog niet")
	for k: String in ["zee", "haan", "viskraam", "dadelkraam", "pan", "mand", "moenier"]: waar(markt["zoom"].has(k), "zoom op " + k)

## Alles waar je op tikt is groot genoeg, en er ligt niets over elkaar: dicht, en ook als alles open is. Het luik en de kist vis zijn er nooit tegelijk, het zonnescherm en het doek raken elkaar niet.
func test_tikvlakken() -> void:
	for maat in MATEN:
		for open: bool in [false, true]:
			var w := await _wereld(maat, {"speler": "", "maatje": ""})
			if open:
				w.zet_beeld("viskist", "viskist#0")
				w.zet_beeld("mand", "mand")
				w.zet_beeld("moenier", "moenier#0")
				w.gegevens["zinnen"] = {"luik": {"uit": true}}
			w._zak_rand.z = -INF
			await beelden(2)
			var v: Dictionary = w.vlakken()
			gelijk([v.has("ding:viskist"), v.has("ding:mand"), v.has("ding:moenier")], [open, open, open], "de kist, de mand en Moenier komen pas later")
			for id: String in ["viskraambord", "dadelkraambord", "haanbord", "kratten", "pan", "doek", "scherm_dadel", "dana"] + (["viskist", "mand", "moenier"] if open else ["luik"]): waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
			for a: String in v:
				if a == "ding:luik" and open: continue
				waar(v[a].size.x >= 48.0 and v[a].size.y >= 48.0, "%s is groot genoeg op %s: %s" % [a, maat, v[a].size])
				for b: String in v: if a < b and not (b == "ding:luik" and open) and not (a in ["ding:doek"] and b == "ding:mand"): waar(not v[a].intersects(v[b]), "%s en %s liggen niet over elkaar op %s" % [a, b, maat])
			ruim_op()

## Op elke staplek vooraan past iemand, en hij is goed te zien.
func test_staplekken() -> void:
	var w := await _wereld()
	var l: Node2D = w.dier("speler")
	for naam: String in VOORAAN:
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		waar(await w.loop("speler", naam), naam + " is te belopen")
		waar(w.bedekt(l.voet()) < 0.15, "%s: konijn achter een ding (%.2f)" % [naam, w.bedekt(l.voet())])
	ruim_op()

## Er staat nooit iemand voor een bord, voor de pan of voor het gat van een kraam, ook Nabil niet, en die is het grootst.
func test_niemand_staat_ervoor() -> void:
	var w := await _wereld()
	for wie: String in ["konijn", Reis.SPELERS["maatje"], "nabil", "rana"]:
		for s: String in VOORAAN:
			if s.begins_with("nabil") and wie != "nabil" or s.begins_with("rana") and wie != "rana" or s.begins_with("stip") and wie != Reis.SPELERS["maatje"]: continue
			if wie in ["nabil", "rana"] and not s.begins_with(wie): continue
			var d: Node2D = w.zet_dier({"id": "proef", "plaat": wie, "staplek": s})
			await beelden(1)
			for b: String in ["viskraam", "dadelkraam", "haan"]: gelijk(_ervoor(d, _om(markt["borden"][b]).grow(3.0)), 0, "%s op %s staat voor het bord %s" % [wie, s, b])
			if wie != "nabil": waar(_ervoor(d, _vier(markt["pan"]["vak"])) < 12, "%s op %s staat voor de pan" % [wie, s])
			waar(_ervoor(d, Rect2(193, 150, 64, 56)) == 0 and _ervoor(d, Rect2(13, 150, 64, 56)) == 0, "%s op %s staat voor het gat van een kraam" % [wie, s])
			w.haal_weg("proef")
	# en ook niet voor het halve bordje van de mand
	for q: Array in [["konijn", "speler"], ["konijn", "viskraam"], ["konijn", "dadelkraam"], ["konijn", "kratten"], ["konijn", "mand"], ["", "maatje"], ["", "stip_viskraam"], ["", "stip_dadelkraam"], ["", "stip_kratten"], ["", "stip_mand"], ["rana", "rana_dadels"], ["nabil", "nabil_vis"]]:
		var d: Node2D = w.zet_dier({"id": "proef", "plaat": q[0] if q[0] != "" else Reis.SPELERS["maatje"], "staplek": q[1]})
		await beelden(1)
		waar(_ervoor(d, _om(markt["borden"]["mand"]).grow(1.0)) < 5, "%s staat niet voor het halve bordje: %d" % [q[1], _ervoor(d, _om(markt["borden"]["mand"]).grow(1.0))])
		w.haal_weg("proef")
	ruim_op()

## Wie achter een kraam langs loopt is daar niet te zien: zo verdwijnt Nabil met zijn kist. Tussen de kramen zie je hem wel.
func test_achter_de_kramen() -> void:
	var w := await _wereld()
	for s: String in ["nabil_links", "nabil_midden", "nabil_rechts"]:
		var d: Node2D = w.zet_dier({"id": "nabil", "plaat": "nabil", "staplek": s})
		await beelden(1)
		waar(d.z_index < w.ding("viskraam")["s"].z_index and d.z_index < w.ding("kratten")["s"].z_index, s + " is achter de kramen")
		if s != "nabil_midden": waar(w.bedekt(d.voet()) > 0.9, "%s: daar zie je hem niet meer (%.2f)" % [s, w.bedekt(d.voet())])
		w.haal_weg("nabil")
	ruim_op()

## Tikt het kind op iemand om te praten, dan staat het meteen goed: jij en Stip voor geen bord, niet tegen elkaar aan, en daarna schuift er niemand meer op.
func test_praten() -> void:
	for q: Array in [["haan", "haan", "haan"], ["rana", "rana@vol", "rana_kraam"], ["nabil", "nabil@kist", "nabil_boot"], ["nabil", "nabil", "nabil_vis"], ["nabil", "nabil@kist", "nabil_dadel"]]:
		if not Platen.heeft("dieren", q[1] + "/rust/0"): continue
		for van: String in ["speler", "viskraam", "mand"]:
			var w := await _wereld(MATEN[2])
			w.zet_beeld("mand", "mand")
			w.zet_dier({"id": q[0], "plaat": q[1], "staplek": q[2]})
			var jij: Node2D = w.dier("speler")
			var stip: Node2D = w.dier("maatje")
			jij.zet_neer(w.staplek(van))
			await w._tik_dier(q[0])
			await beelden(8)
			var bij: Array = w.plek["bij"][q[2]]
			var naam := "%s, van %s" % [q[2], van]
			waar(jij.voxel.distance_to(Vector2(bij[0], bij[1])) < 0.6, naam + ": waar je dan staat: %s" % jij.voet())
			var staan := [jij.voet(), stip.voet()]
			await w._schik()
			await beelden(8)
			gelijk([jij.voet(), stip.voet()], staan, naam + ": niemand schuift nog")
			for d: Node2D in [jij, stip]:
				for b: String in ["viskraam", "dadelkraam", "haan", "mand"]: waar(_ervoor(d, _om(markt["borden"][b]).grow(1.0)) < 6, "%s: %s staat voor het bord %s: %d" % [naam, d.wie, b, _ervoor(d, _om(markt["borden"][b]).grow(1.0))])
				waar(d.voet().y <= 318.0, "%s: niet onder de balk van een tablet (%s)" % [naam, staan])
			waar(jij.voet().distance_to(stip.voet()) > 34.0, "%s: jullie staan naast elkaar: %s" % [naam, staan])
			ruim_op()

## Boven op de kratten is het plat, en de haan staat daar precies op.
func test_de_haan_op_zijn_kratten() -> void:
	var w := await _wereld()
	var poten := _v(markt["haan"]["poten"])
	for x in range(-24, 25): waar(_kleur("kratten", "kratten", poten + Vector2(x, 0)).a == 1.0 and _kleur("kratten", "kratten", poten + Vector2(x, -4)).a == 0.0, "de bovenkant is vlak bij %d" % x)
	var d: Node2D = w.zet_dier({"id": "haan", "plaat": "haan" if Platen.heeft("dieren", "haan/rust/0") else "rana", "staplek": "haan"})
	await beelden(2)
	waar(absf(d.vlak().end.y - poten.y) < 4.0, "hij staat erop: %s" % d.vlak())
	waar(d.z_index > w.ding("kratten")["s"].z_index - 2, "en niet erachter")
	gelijk(_ervoor(d, _om(markt["borden"]["haan"]).grow(1.0)), 0, "voor zijn bord hangt niets")
	for b: String in ["viskraam", "dadelkraam"]: gelijk(_ervoor(d, _om(markt["borden"][b]).grow(6.0)), 0, "en ook niet voor dat van de " + b)
	ruim_op()

## Het hout binnen de lijst is leeg en een kleur, precies waar markt.json zegt dat de letters komen, ook als het bord licht geeft; en het woord past erop.
func test_borden() -> void:
	for b: String in BORDEN:
		for naam: String in ([BORDEN[b], BORDEN[b] + "#licht"] if b != "mand" else ["mand"]) + (["dadelkraambord#zwak1"] if b == "dadelkraam" else []):
			var vak := _om(markt["borden"][b]).grow(-0.5)
			var kleuren := {}
			for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[_kleur(BORDEN[b], naam, Vector2(x, y))] = true
			gelijk(kleuren.size(), 1, "kleuren op het lege " + naam)
			waar(kleuren.keys()[0].get_luminance() < 0.4 and kleuren.keys()[0].a == 1.0, naam + " is donker")
	for b: String in WOORDEN:
		if Woorden.woord(WOORDEN[b]).is_empty(): continue
		var o := Opschrift.maak(WOORDEN[b], markt["borden"][b])
		for p in o.lichtjes(): waar(_om(markt["borden"][b]).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [WOORDEN[b], p])
		o.free()

## Leg de letter over het ding: elk punt midden op zijn lijn ligt erop, en het vak heeft de maat van de letter zoals het spel hem tekent.
func test_de_pan_is_sien_en_moenier_is_miem() -> void:
	for q: Array in [["pan", "pan#0", "sien"], ["moenier", "moenier#0", "miem"]]:
		var vak := _vier(markt[q[0]]["vak"])
		var lijn: PackedVector2Array = Schrijver.romp(q[2] + "_los")[0]
		var doos := Schrijver.kader([lijn]).grow(LetterFiguur.DIK)
		var raak := 0
		for u in lijn: if _kleur(q[0], q[1], vak.position + Vector2(u.x - doos.position.x, u.y - doos.position.y) / doos.size * vak.size).a == 1.0: raak += 1
		waar(float(raak) / lijn.size() > 0.97, "%s heeft de vorm van %s (%d van %d punten)" % [q[0], q[2], raak, lijn.size()])
		var f := LetterFiguur.maak(q[2], float(markt[q[0]]["hoog"]))
		waar(absf(f.vlak().size.x / f.vlak().size.y - vak.size.x / vak.size.y) < 0.05 and absf(f.vlak().size.x / LetterFiguur.PX - vak.size.x) < 5.0, "het vak van %s heeft de maat van de letter: %s en %s" % [q[2], f.vlak().size / LetterFiguur.PX, vak.size])
		# en waar hij daarna zweeft hangt hij voor geen bord, ook niet met zijn ogen
		var zweeft := Rect2(_v(markt[q[0]]["letter"]) + f.ruimte().position / LetterFiguur.PX, f.ruimte().size / LetterFiguur.PX)
		for b: String in ["viskraam", "dadelkraam", "haan"]: waar(not zweeft.intersects(_om(markt["borden"][b])), "%s zweeft niet voor het bord %s: %s" % [q[2], b, zweeft])
		f.free()

## Twee bootjes wachten op het water en twee liggen aan de kade. Hun zeil, met de letter erop, hangt nooit achter een bord, een kraam of de haan.
func test_bootjes() -> void:
	var boot: Dictionary = markt["boot"]
	var zeil := func(p: Array) -> Rect2: return Rect2(_v(p) + _v(boot["zeil"]) - Vector2(boot["zeil_breed"], boot["zeil_hoog"]) / 2.0, Vector2(boot["zeil_breed"], boot["zeil_hoog"]))
	for soort: String in ["wacht", "lig"]:
		gelijk(boot[soort].size(), 2, soort)
		waar(absf(boot[soort][0][0] - boot[soort][1][0]) > 44.0, "er liggen er twee naast elkaar: " + soort)
		for p: Array in boot[soort]:
			var z: Rect2 = zeil.call(p)
			for b: String in ["viskraambord", "dadelkraambord"]:
				var bord := Rect2(_hoek(b, b), _beeld(Platen.ding("markt", b)).get_size())
				waar(not z.intersects(bord), "het zeil van %s hangt niet achter het %s" % [p, b])
			waar(z.end.y < 137.0, "en boven de kop van de haan: %s" % z)
	for i in 2: gelijk([boot["vaart"][i][0], boot["vaart"][i][-1]], [boot["wacht"][i], boot["lig"][i]], "de weg van %d begint en eindigt goed" % i)
	# de slingers hangen boven de letter op een zeil, en niet ervoor
	for k in 4:
		for p: Array in boot["lig"]:
			var letter: Rect2 = (zeil.call(p) as Rect2).grow_individual(-3.0, -3.0, -3.0, 0.0)
			var n := 0
			for y in range(int(letter.position.y), int(letter.end.y)): for x in range(int(letter.position.x), int(letter.end.x)): if _kleur("slingers", "slingers#waai%d" % k, Vector2(x, y)).a > 0.5: n += 1
			waar(n < 24, "slingers#waai%d hangt voor de letter op %s: %d" % [k, p, n])
	# waar ze wachten is water, en waar ze liggen begint net de kade
	var achter := Platen.beeld("markt", "achter").get_image()
	for p: Array in boot["wacht"]: waar(achter.get_pixel(int(p[0]), int(p[1]) + 4).b > achter.get_pixel(int(p[0]), int(p[1]) + 4).r + 0.1, "water bij %s" % [p])
	for p: Array in boot["lig"]: waar(p[1] > 150 and p[1] < 163, "tegen de kade aan: %s" % [p])

## Rana zit tussen de dadels: achter de bakken, voor de achterwand, en haar gezicht komt onder het zonnescherm uit. Met haar wangen bol en het masker op haar kop is ze rana@vol.
func test_rana_tussen_de_dadels() -> void:
	var w := await _wereld()
	for q: Array in [["doek", "niets"], ["luik_dadel", "luik_dadel#open"], ["scherm_dadel", "scherm_dadel#uit"]]: w.zet_beeld(q[0], q[1])
	var plaat := "rana@vol"
	for h: String in ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "hap1", "hap2"]: waar(Platen.heeft("dieren", "%s/%s/0" % [plaat, h]), "ze kan %s" % h)
	var d: Node2D = w.zet_dier({"id": "rana", "plaat": plaat, "staplek": "rana_kraam"})
	await beelden(2)
	waar(d.z_index > w.ding("luik_dadel")["s"].z_index and d.z_index < w.ding("dadels")["s"].z_index, "tussen het luik en de bakken")
	var scherm := Rect2(_hoek("scherm_dadel", "scherm_dadel#uit"), _beeld(Platen.ding("markt", "scherm_dadel#uit")).get_size())
	var bakken := Rect2(_hoek("dadels", "dadels"), _beeld(Platen.ding("markt", "dadels")).get_size())
	waar(d.vlak().position.y > scherm.end.y - 8.0 and d.vlak().end.y < 214.0, "haar kop is onder het scherm uit, en haar poten zijn achter de toonbank: %s, scherm tot %s" % [d.vlak(), scherm.end])
	waar(absf(d.vlak().get_center().x - bakken.get_center().x) < 8.0, "in het midden: %s in %s" % [d.vlak(), bakken])
	gelijk(_ervoor(d, _om(markt["borden"]["dadelkraam"]).grow(2.0)), 0, "en niet voor het bord")
	ruim_op()

## Op elke maat staat iedereen boven de balk, en is alles waar je op tikt te zien. Van dichtbij is het hele ding in beeld.
func test_in_beeld() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		var f := maat.x / 270.0
		var onder: float = w._vrij_tot
		for s: String in VOORAAN:
			var p: Vector2 = w.staplek(s)
			waar(w.op_scherm(Platen.op_plek(w.plek, p.x, p.y)).y + 5.0 * f < onder, "%s staat boven de balk op %s" % [s, maat])
		for b: String in ["viskraam", "dadelkraam", "haan"]: waar(w.op_scherm(_om(markt["borden"][b]).position).y >= 0.0 and w.op_scherm(_om(markt["borden"][b]).end).y < onder, "het bord %s is te zien op %s" % [b, maat])
		var zeilen := Rect2(_v(markt["boot"]["wacht"][0]) + Vector2(-13, -53), Vector2.ZERO).expand(_v(markt["boot"]["wacht"][1]) + Vector2(15, -29)).expand(_v(markt["boot"]["wacht"][1]) + Vector2(15, -53))
		for q: Array in [["zee", zeilen], ["haan", _om(markt["borden"]["haan"]).grow(3.0)], ["haan", Rect2(112, 138, 46, 50)], ["viskraam", _om(markt["borden"]["viskraam"]).grow(3.0)], ["viskraam", Rect2(14, 150, 62, 52)], ["dadelkraam", _om(markt["borden"]["dadelkraam"]).grow(3.0)], ["moenier", _vier(markt["moenier"]["vak"])], ["pan", _vier(markt["pan"]["vak"])], ["mand", Rect2(163, 268, 41, 42)]]:
			var z: Array = markt["zoom"][q[0]]
			w.van_dichtbij(float(z[1]), float(z[0]), float(z[2 if w.ruim() else 3]))
			w._zoom.x = w._zoom.z
			w._zet_camera()
			for hoek: Vector2 in [q[1].position, q[1].end]: waar(Rect2(0, 0, maat.x, onder).grow(1.0).has_point(w.op_scherm(hoek)), "%s van dichtbij op %s: %s in %d" % [q[0], maat, w.op_scherm(hoek), onder])
			w.van_dichtbij(1.0)
			w._zoom.x = 1.0
		ruim_op()

func test_grapjes() -> void:
	var w := await _wereld()
	for id: String in STRAKS: if not id in ["pit", "meeuw"]: w.zet_beeld(id, {"zakdadels": "zakdadels", "mand": "mand"}.get(id, id + "#0"))
	for g: Dictionary in Platen.plek("markt")["grapjes"]:
		await w.speel_grapje(g["id"])
		gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
	gelijk(w.ding("luik")["naam"], "luik#dicht", "het luik is weer dicht")
	ruim_op()

## Er rolt een pit onder het doek vandaan, en hij blijft voor de kramen liggen, waar iedereen hem ziet. Het masker komt op en zakt weer weg. De meeuw komt van boven, en is daarna weer weg.
func test_wat_er_beweegt() -> void:
	var w := await _wereld()
	await w.toon("pit", markt["valt"]["pit"])
	var ligt: Vector2 = w.ding("pit")["px"] + w.ding("pit")["schuif"]
	gelijk(w.ding("pit")["naam"], "pit#0", "daar ligt hij")
	waar(ligt.y > 280.0 and ligt.y < 304.0 and ligt.x > 208.0 and ligt.x < 240.0, "voor de dadelkraam: %s" % ligt)
	for wie: String in ["speler", "maatje", "dadelkraam", "stip_dadelkraam"]:
		await w.loop("speler" if not wie in ["maatje", "stip_dadelkraam"] else "maatje", wie)
		for id: String in ["speler", "maatje"]: gelijk(_ervoor(w.dier(id), Rect2(ligt - Vector2(4, 6), Vector2(9, 7))), 0, "%s staat er niet voor, op %s" % [id, wie])
	await w.toon("masker", markt["valt"]["masker_op"])
	gelijk(w.ding("masker")["naam"], "masker#0", "het masker is er")
	waar(w.ding("masker")["s"].z_index < w.ding("doek")["s"].z_index, "en het zit achter het doek")
	await w.toon("masker", markt["valt"]["masker_weg"])
	gelijk(w.ding("masker")["naam"], "niets", "en weer weg")
	# helemaal gezakt is het achter het doek verdwenen
	var zichtbaar := 0
	for y in range(140, 262): for x in range(196, 254): if _kleur("masker", "masker#op0", Vector2(x, y)).a > 0.5 and _kleur("doek", "doek#ligt", Vector2(x, y)).a < 0.5: zichtbaar += 1
	waar(zichtbaar < 40, "gezakt zie je het bijna niet: %d" % zichtbaar)
	for keer in 2:
		await w.toon("meeuw", markt["valt"]["meeuw"])
		gelijk([w.ding("meeuw")["naam"], w.ding("meeuw")["schuif"]], ["niets", Vector2.ZERO], "de meeuw is weer weg")
	var kist := Rect2(_hoek("viskist", "viskist#0"), _beeld(Platen.ding("markt", "viskist#0")).get_size())
	waar(kist.grow(8.0).has_point(w.ding("meeuw")["px"]), "ze duikt naar de kist: %s in %s" % [w.ding("meeuw")["px"], kist])
	ruim_op()

## Op een lange telefoon loopt de lucht naar boven door: zonder naad.
func test_de_lucht_erboven() -> void:
	var boven := Platen.beeld("markt", "boven").get_image()
	var hier := Platen.beeld("markt", "achter").get_image()
	gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
	var anders := 0
	for x in 270:
		var a := boven.get_pixel(x, 119)
		var b := hier.get_pixel(x, 0)
		if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.12: anders += 1
	waar(anders < 6, "rij 0 sluit eraan: %d punten springen" % anders)
