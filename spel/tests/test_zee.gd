# SPDX-License-Identifier: GPL-3.0-or-later
extends Zeeproef
## Op zee: kloppen de punten in zee.json met het beeld, passen de woorden op hun borden, is van dichtbij alles in beeld, en past de zee aan zichzelf als ze langs schuift?
const DINGEN := ["haven", "torenvoet", "trots", "toren", "deurbord", "nestlicht", "rots", "rotsbord", "schapen", "zee", "water", "binnen", "mast", "zeil", "vlag", "meeuw", "boot", "touw", "nestkaart", "oogbord"]
const STRAKS := ["haven", "torenvoet", "nestlicht", "touw", "nestkaart", "oogbord"]      ## die zijn er pas als het verhaal ze neerzet
const BEELDJES := ["haven#zwaait0", "haven#zwaait1", "haven#kleiner", "haven#ver", "torenvoet#0", "torenvoet#1", "trots#droog0", "trots#droog6", "toren#schildpad", "toren#knipper", "toren#wuift0", "toren#wuift1", "toren#wijst", "toren#licht", "toren#uit",
	"nestlicht#0", "nestlicht#1", "rotsbord", "rotsbord#licht", "schapen#graast0", "schapen#graast1", "schapen#kijkt", "schapen#mee0", "schapen#mee1", "zeil#slap", "zeil#half", "zeil#bol", "vlag#slap", "vlag#grijs0", "vlag#grijs3", "vlag#blauw0", "vlag#blauw3",
	"meeuw#zit", "meeuw#roept", "meeuw#vliegt0", "meeuw#vliegt1", "boot#stil", "boot#vaart0", "boot#vaart1", "touw#slap", "touw#slap_licht", "touw#strak0", "touw#strak1", "touw#kaal", "touw#kaalstrak0", "nestkaart#dof", "nestkaart#licht", "oogbord#dof", "oogbord#licht",
	"vlokje#0", "vlokje#1", "vlokje#2"]
const BORDEN := {"zeil": ["zeil", ["#slap", "#half", "#bol"], "nahnoe_hoenaa"], "vlag": ["vlag", ["#grijs", "#blauw"], "samaa"], "touw": ["touw", ["#slap", "#slap_licht", "#strak0", "#strak1"], "ma_a"], "oog": ["oogbord", ["#dof", "#licht"], "ajn_oog"],
	"rots": ["rotsbord", ["", "#licht"], "ghajm ghanam"], "nest": ["nestkaart", ["#dof", "#licht"], "oessj"], "deur": ["deurbord", [""], "boerdj"]}
const LUIDT := ["klots", "plons_boot", "touw_strak", "zeil_bol", "wind_grijs", "wolken_weg", "adem_groot", "gorgel_walvis", "gorgel_stip", "druppel_plop", "schaap", "zee_zakt"]

func test_alles_is_er() -> void:
	var p := Platen.plek("zee")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("zee", n), "beeldje " + n)
	for s: String in ["speler", "maatje", "qamar_rand", "qamar_nest", "walvis", "stip_walvis", "stip_rotsbord", "stip_vlag", "stip_zeil", "stip_touw", "stip_water"]: waar(p["staan"].has(s), "staplek " + s)
	for id: String in STRAKS: gelijk(_ding(id)["beeld"][0], "niets", id + " is er nog niet")
	for k: String in ["wolk", "schaap", "meeuwlucht", "nest"]: waar(Platen.heeft("licht", k), "plaatje van licht " + k)
	var lijst: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://geluid/lijst.json"))
	for g: String in LUIDT + p["grapjes"].map(func(q: Dictionary) -> String: return q["geluid"]): waar(lijst["geluiden"].has(g), "geluid " + g)
	for l: String in ["open_zee", "zee_wolken"]: waar(lijst["sfeer"].has(l), "de laag " + l)
	for soort: String in ["sleep", "sleep_wolken", "sleep_rots"]:
		for d: String in plek[soort]["weg"]: waar(DINGEN.has(d), "%s: %s bestaat" % [soort, d])
		for k: String in plek[soort]["kleuren"].values(): waar(Color.html_is_valid(k), "%s: %s is een kleur" % [soort, k])

## Het vlak onder de letters is leeg, donker en een kleur, precies waar zee.json zegt dat ze komen; en elk woord past erop, groot genoeg om te lezen.
func test_borden() -> void:
	for b: String in BORDEN:
		var ding: String = BORDEN[b][0]
		var vak := _om(plek["borden"][b]).grow(-0.5)
		for stand: String in BORDEN[b][1]:
			for naam: String in ([ding + stand] if b != "vlag" else range(4).map(func(i: int) -> String: return "%s%s%d" % [ding, stand, i])):
				var kleuren := {}
				for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[_kleur(ding, naam, Vector2(x, y))] = true
				gelijk(kleuren.size(), 1, "kleuren op het lege %s" % naam)
				waar(kleuren.keys()[0].get_luminance() < 0.4 and kleuren.keys()[0].a == 1.0, naam + " is donker")
		for woord: String in str(BORDEN[b][2]).split(" "):
			waar(not Woorden.woord(woord).is_empty(), "%s staat in de woorden" % woord)
			var maat := int(Opschrift._past(woord, plek["borden"][b]["breed"], plek["borden"][b]["hoog"], plek["borden"][b].get("wek", false))["maat"])
			waar(maat >= (15 if b == "deur" else 20), "%s is te lezen op %s: %d" % [woord, b, maat])      # het bord boven de deur leest in verhaal 6 nog niemand
			var o := Opschrift.maak(woord, plek["borden"][b])
			for p in o.lichtjes(): waar(_om(plek["borden"][b]).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [woord, p])
			o.free()

## Van dichtbij is op elke maat het hele ding in beeld, boven de balk.
func test_van_dichtbij() -> void:
	var stukken := {"vlag": Rect2(84, 106, 62, 32), "zeil": Rect2(38, 138, 92, 46), "bord": Rect2(143, 154, 56, 44), "schapen": Rect2(122, 206, 82, 30), "nest": Rect2(191, 86, 40, 46), "raam": Rect2(222, 132, 24, 20), "deur": Rect2(214, 154, 42, 58), "trap": Rect2(210, 186, 48, 66),
		"toren": Rect2(204, 90, 60, 122), "oog": Rect2(184, 220, 80, 82), "oogbord": Rect2(180, 175, 57, 39), "touw": Rect2(108, 258, 72, 38), "nestkaart": Rect2(103, 243, 50, 40), "boot": Rect2(6, 218, 156, 78)}
	for k: String in stukken: waar(plek["zoom"].has(k), "zoom op " + k)
	for maat in MATEN:
		var r := await _regie(maat)
		var w: Scherm = r.wereld
		for k: String in stukken:
			var z: Array = plek["zoom"][k]
			w.van_dichtbij(float(z[1]), float(z[0]), float(z[2 if w.ruim() else 3]))
			w._zoom.x = w._zoom.z
			w._zet_camera()
			waar(w.op_scherm(Vector2(0, 360)).y >= w._vrij_tot - 1.0, "%s van dichtbij op %s: onder het beeld komt geen lege strook: %s in %s" % [k, maat, w.op_scherm(Vector2(0, 360)).y, w._vrij_tot])
			for hoek: Vector2 in [stukken[k].position, stukken[k].end]: waar(Rect2(0, 0, maat.x, w._vrij_tot).grow(1.0).has_point(w.op_scherm(hoek)), "%s van dichtbij op %s: %s in %d" % [k, maat, w.op_scherm(hoek), w._vrij_tot])
		r.stop()
		ruim_op()

## De boot vaart, en de zee schuift langs: links en rechts passen aan elkaar. Anders zie je een naad voorbijkomen.
func test_de_zee_past_aan_zichzelf() -> void:
	for soort: String in ["achter", "avond"]:
		var img := Platen.beeld("zee", soort).get_image()
		var sprong := func(a: int, b: int) -> float:
			var som := 0.0
			for y in range(130, 360):
				var p := img.get_pixel(a, y)
				var q := img.get_pixel(b, y)
				som += absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b)
			return som / 230.0
		var gewoon := 0.0
		for x in range(20, 260, 16): gewoon += sprong.call(x, x + 1) / 15.0
		waar(sprong.call(269, 0) < gewoon * 1.8, "%s: de naad is niet te zien: %.3f, en gewoon is %.3f" % [soort, sprong.call(269, 0), gewoon])

## Op een lange telefoon loopt de lucht naar boven door, zonder naad: overdag en in de nacht.
func test_de_lucht_erboven() -> void:
	for q: Array in [["boven", "achter"], ["boven_avond", "avond"]]:
		var boven := Platen.beeld("zee", q[0]).get_image()
		var hier := Platen.beeld("zee", q[1]).get_image()
		gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
		var anders := 0
		for x in 270:
			var a := boven.get_pixel(x, 119)
			var b := hier.get_pixel(x, 0)
			if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.12: anders += 1
		waar(anders < 6, "%s: rij 0 sluit eraan: %d punten springen" % [q[0], anders])
