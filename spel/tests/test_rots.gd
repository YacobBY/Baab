# SPDX-License-Identifier: GPL-3.0-or-later
extends Rotsproef
## De rots onder de toren: is alles er, kloppen de punten in rots.json met het beeld, passen de woorden op hun borden, is van dichtbij alles in beeld, en staat iedereen waar je hem ziet?
const DINGEN := ["opendeur", "wierplukje", "walvis", "raam_onder", "raam_boven", "torendeur", "torenbord", "zeewier", "lampje", "touw", "mand", "binnen", "mast", "boot", "plas", "treebord", "wierhoop"]
const STRAKS := ["opendeur", "wierplukje", "lampje", "touw", "mand", "treebord", "wierhoop"]      ## die zijn er pas als het verhaal ze neerzet
const BEELDJES := ["torendeur#dicht", "torendeur#kraakt0", "torendeur#kraakt1", "torendeur#wier_valt0", "torendeur#wier_valt1", "torendeur#wier_valt2", "torendeur#kier", "torendeur#half", "opendeur#0", "wierplukje#0", "wierplukje#plets", "torenbord", "torenbord#licht",
	"zeewier#hangt0", "zeewier#hangt1", "zeewier#valt0", "zeewier#valt1", "zeewier#valt2", "zeewier#ligt", "lampje#0", "lampje#1", "lampje#bel0", "lampje#bel1", "mand#los", "mand#vast", "touw#0", "plas#krab", "plas#knipA", "plas#knipB", "plas#loop", "plas#leeg",
	"walvis#0", "walvis#1", "walvis#2", "walvis#blaast1", "walvis#blaast2", "walvis#blaast3", "boot", "binnen", "mast", "treebord#dof", "treebord#licht", "wierhoop#0", "wierhoop#plat", "raam_onder#0", "raam_onder#2"]
const LUIDT := ["deur_kraakt", "torendeur_open", "wier_plets", "wier_plof", "krab_klik", "walvis_pfff", "boot_schuurt", "touw_hijst", "touw_strak", "mand_kraakt", "tinkel"]
const BORDEN := {"deur": ["torenbord", ["", "#licht"], "boerdj"], "tree": ["treebord", ["#dof", "#licht"], "ard"]}
const VOORAAN := ["speler", "maatje", "deur", "plas", "stip_torendeur", "stip_torenbord", "stip_mand", "stip_boot", "stip_walvis", "stip_plas", "stip_lampje", "stip_zeewier"]

func test_alles_is_er() -> void:
	var p := Platen.plek("rots")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("rots", n), "beeldje " + n)
	for s: String in VOORAAN + ["baba", "nabil", "hond", "wachter", "mand", "hoop", "hoop_speler", "hoop_maatje", "stip_treebord", "stip_wierhoop", "stip_wachter", "stip_nabil"]: waar(p["staan"].has(s), "staplek " + s)
	for id: String in STRAKS: gelijk(_ding(id)["beeld"][0], "niets", id + " is er nog niet")
	for k: String in ["toren", "zomerzon"]: waar(Platen.heeft("licht21", k) and Platen.heeft("licht", k), "plaatje van licht " + k)
	var lijst: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://geluid/lijst.json"))
	for g: String in LUIDT + p["grapjes"].map(func(q: Dictionary) -> String: return q["geluid"]): waar(lijst["geluiden"].has(g), "geluid " + g)
	waar(lijst["sfeer"].has("rots") and p["geluid"] == "rots", "de laag van de plek")
	gelijk([p["uitgangen"].size(), p["uitgangen"][0]["naar"]], [1, "trapgat"], "door de deur kom je in het trapgat")

## Het hout onder de letters is leeg, donker en een kleur, precies waar rots.json zegt dat ze komen; en elk woord past erop, groot genoeg om te lezen.
func test_borden() -> void:
	for b: String in BORDEN:
		var ding: String = BORDEN[b][0]
		var vak := _om(plek["borden"][b]).grow(-0.5)
		for stand: String in BORDEN[b][1]:
			var kleuren := {}
			for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[_kleur(ding, ding + stand, Vector2(x, y))] = true
			gelijk(kleuren.size(), 1, "kleuren op het lege %s" % (ding + stand))
			waar(kleuren.keys()[0].get_luminance() < 0.4 and kleuren.keys()[0].a == 1.0, ding + stand + " is donker")
		var woord: String = BORDEN[b][2]
		waar(not Woorden.woord(woord).is_empty(), "%s staat in de woorden" % woord)
		var maat := int(Opschrift._past(woord, plek["borden"][b]["breed"], plek["borden"][b]["hoog"], plek["borden"][b].get("wek", false))["maat"])
		waar(maat >= 20, "%s is te lezen op %s: %d" % [woord, b, maat])
		var o := Opschrift.maak(woord, plek["borden"][b])
		for p in o.lichtjes(): waar(_om(plek["borden"][b]).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [woord, p])
		o.free()

func test_van_dichtbij() -> void:
	var stukken := {"bord": Rect2(84, 102, 72, 40), "deur": Rect2(90, 112, 62, 132), "mand": Rect2(156, 90, 52, 86), "boot": Rect2(200, 218, 66, 70), "raam": Rect2(124, 40, 36, 44), "tree": Rect2(149, 212, 56, 52)}
	for maat in MATEN:
		var r := await _regie(maat)
		var w: Scherm = r.wereld
		for k: String in stukken:
			var z: Array = plek["zoom"][k]
			w.van_dichtbij(float(z[1]), float(z[0]), float(z[2 if w.ruim() else 3]))
			w._zoom.x = w._zoom.z
			w._zet_camera()
			waar(w.op_scherm(Vector2(0, 360)).y >= w._vrij_tot - 1.0, "%s van dichtbij op %s: onder het beeld komt geen lege strook" % [k, maat])
			for hoek: Vector2 in [stukken[k].position, stukken[k].end]: waar(Rect2(0, 0, maat.x, w._vrij_tot).grow(1.0).has_point(w.op_scherm(hoek)), "%s van dichtbij op %s: %s in %d" % [k, maat, w.op_scherm(hoek), w._vrij_tot])
		r.stop()
		ruim_op()

## Vooraan staat niemand achter iets, niemand staat voor de deur, het bord of de plas, en je kunt overal komen.
func test_staplekken() -> void:
	var r := await _regie()
	var w: Scherm = r.wereld
	for naam: String in VOORAAN:
		var stip := naam == "maatje" or naam.begins_with("stip_")
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		w.zet_dier({"id": "proef", "plaat": "stip@zwemvest" if stip else "konijn@zwemvest", "staplek": naam})
		await beelden(1)
		var d: Node2D = w.dier("proef")
		waar(w.bedekt(d.voet()) < 0.15, "%s: achter een ding (%.2f)" % [naam, w.bedekt(d.voet())])
		for vak: Rect2 in [_om(plek["borden"]["deur"]), Rect2(90, 148, 60, 92)]: waar(not d.vlak().intersects(vak), "%s staat niet voor %s" % [naam, vak])
		waar(w.op_scherm(d.voet()).y < w._vrij_tot, naam + " staat boven de balk")
		w.haal_weg("proef")
	for naam: String in ["deur", "plas", "speler"]: waar(await w.loop("speler", naam), naam + " is te belopen")
	r.stop()
	ruim_op()

## Baba zit in de boot, met de rand voor zijn poten en zijn gezicht vrij. De wachter zit in de deur op de bovenste tree, met zijn bril in beeld; het lampje staat naast hem. Nabil staat niet voor hem.
func test_wie_waar_zit() -> void:
	var r := await _regie()
	await _met_iedereen(r)
	var w: Scherm = r.wereld
	var baba: Node2D = w.dier("baba")
	waar(baba.z_index < w.ding("boot")["s"].z_index and baba.z_index > w.ding("binnen")["s"].z_index and baba.z_index > w.ding("mast")["s"].z_index, "Baba zit in de boot, voor de mast")
	for q: Array in [["baba", 0.55], ["wachter", 1.0], ["nabil", 1.0], ["hond", 1.0]]:
		var d: Node2D = w.dier(q[0])
		var vlak: Rect2 = d.vlak()
		var weg := 0
		var alles := 0
		for y in range(int(vlak.position.y), int(vlak.position.y + vlak.size.y * q[1]), 2): for x in range(int(vlak.position.x), int(vlak.end.x), 2):
			var p := Vector2(x + 0.5, y + 0.5)
			if not _dekt(d, p): continue
			alles += 1
			if w.dingen().values().any(func(e: Dictionary) -> bool: return e["s"].z_index > d.z_index and w._raakt_plaat(e["s"], p)) or w.dieren().values().any(func(e: Node2D) -> bool: return e != d and e.z_index > d.z_index and _dekt(e, p)): weg += 1
		waar(alles > 60 and weg < alles * 0.12, "%s is goed te zien: %d van de %d weg" % [q[0], weg, alles])
		waar(Rect2(0, 0, 270, 324).encloses(vlak), "%s is helemaal in beeld: %s" % [q[0], vlak])
	var wachter: Node2D = w.dier("wachter")
	waar(absf(wachter.voet().x - 120.0) < 12.0 and wachter.vlak().position.y > 160.0, "de wachter zit in de deur")
	waar(not wachter.vlak().grow(-6.0).intersects(Rect2(_hoek("lampje", "lampje#0") + Vector2(6, 0), Vector2(10, 20))), "en zit niet voor zijn lampje")
	r.stop()
	ruim_op()

## De lege mand op de rots en de mand met de wachter erin zijn dezelfde: hij stapt erin, en er verspringt niets.
func test_de_mand_is_dezelfde() -> void:
	var leeg := Platen.dier("wachter@mand", "leeg", 0)
	var vast := Platen.ding("rots", "mand#vast")
	gelijk([vast.maat(), vast.schuif], [leeg.maat(), leeg.schuif], "even groot, en op dezelfde plaats")
	var d := _ding("mand")
	var s: Array = Platen.plek("rots")["staan"]["mand"]
	gelijk(Vector2(d["x"], d["z"]), Vector2(s[0], s[1]), "en de staplek is die van het ding")

## Op een lange telefoon loopt de toren naar boven door de mist in, zonder naad: overdag en in de nacht.
func test_wat_erboven_zit() -> void:
	for q: Array in [["boven", "achter"], ["boven_avond", "avond"]]:
		var boven := Platen.beeld("rots", q[0]).get_image()
		var hier := Platen.beeld("rots", q[1]).get_image()
		gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
		var anders := 0
		for x in 270:
			var a := boven.get_pixel(x, 119)
			var b := hier.get_pixel(x, 0)
			if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.42: anders += 1
		waar(anders < 20, "%s: rij 0 sluit eraan: %d punten springen" % [q[0], anders])
