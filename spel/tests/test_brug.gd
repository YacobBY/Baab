# SPDX-License-Identifier: GPL-3.0-or-later
extends Bergproef
## De brug: kloppen de punten in brug.json met het beeld, telt een tik op precies dat wat Stip noemt (ook de bel, heel in de verte), past Djiem over de scheve bel, kun je pas over de brug als hij ligt, en doet
## brug.gd wat het zegt? Wat hij met test_berg.gd deelt staat in bergproef.gd.
const DINGEN := ["verrebel", "berg", "mist", "watermist", "vis", "brug", "brugpoort", "brugbord", "kloof", "hoopje_0", "hoopje_1", "hoopje_2", "hoopbord", "padbord", "paal", "broodmand"]
const BEELDJES := ["verrebel#0", "verrebel#links", "verrebel#rechts", "berg#echo0", "berg#echo2", "vis#0", "vis#1", "vis#4", "brug#op", "brug#rammel0", "brug#zakt0", "brug#zakt1", "brug#zakt2", "brug#neer", "brug#veer", "brugbord#licht", "hoopje_0#0", "hoopje_0#schud1", "hoopje_0#komt0",
	"hoopje_0#opzij", "hoopje_1#0", "hoopje_2#komt1", "hoopbord", "padbord", "padbord#licht", "paal#uit", "broodmand#dicht", "broodmand#kraakt", "broodmand#staart", "broodmand#open", "broodmand#leeg", "grootachter", "grootbel#0", "grootbel#1", "grootbel#2", "grootbel#3", "klepel"]
const STRAKS := ["hoopje_0", "hoopje_1", "hoopje_2", "hoopbord", "padbord"]      ## die zijn er pas als het verhaal ze neerzet
const VOORAAN := ["speler", "maatje", "rand", "rana", "stip_brug", "stip_verrebel", "stip_water", "stip_broodmand"]
const OVER := ["over", "over_maatje", "rana_hoop", "rana_hoop_opzij", "rana_brug"]
const LIGT := {"brug": "brug#neer", "hoopje_0": "hoopje_0#0", "hoopje_1": "hoopje_1#0", "hoopje_2": "hoopje_2#0"}
## "Waar Stip op wijst" in VERHAAL-5.md, en wat ze verder noemt of waar het verhaal op wacht: de platen die daarbij horen, en welke tik telt.
const WIJST := {
	"de bel, van ver": [[["verrebel", "verrebel#0"]], ["ding:verrebel"]],
	"de brug": [[["brug", "brug#op"], ["brugbord", "brugbord"]], ["ding:brug", "ding:brugbord"]],
	"de brug met zijn bord aan": [[["brug", "brug#op"], ["brugbord", "brugbord#licht"]], ["ding:brug", "ding:brugbord"]],
	"de broodmand": [[["broodmand", "broodmand#dicht"]], ["ding:broodmand"]],
}
const WIJST_OVER := {
	"het bord in het hoopje": [[["hoopbord", "hoopbord"]], ["ding:hoopbord"]],
	"het bord bij het pad": [[["padbord", "padbord#licht"]], ["ding:padbord"]],
}

func _init() -> void: lees("brug")

func test_alles_is_er() -> void:
	var p := Platen.plek("brug")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("brug", n), "beeldje " + n)
	for s: String in VOORAAN + OVER + ["rana_mand", "stip_brugbord", "stip_hoopbord", "stip_padbord", "stip_hoopje_0"]: waar(p["staan"].has(s), "staplek " + s)
	for id: String in STRAKS: waar(_beeld(Platen.ding("brug", _ding(id)["beeld"][0])).get_used_rect().size == Vector2i.ZERO, id + " is er nog niet")
	for k: String in ["bel", "bord", "brug", "mand", "hoopjes", "pad"]: waar(plek["zoom"].has(k), "zoom op " + k)
	for id: String in ["djisr", "djabal", "djaras"]: waar(Platen.heeft("licht11", str(Woorden.woord(id).get("plaatje", ""))), id + " heeft zijn plaatje van licht")
	for k: String in ["snuit/dj_rust", "snuit/dj_0", "snuit/dj_1", "snuit/dj_2", "tas/broodmand"]: waar(Platen.heeft("spul", k), k)
	for g: String in ["kettingen", "brug_zakt", "brug_plof", "mand_kraakt", "zand_schuift", "wind_berg", "bel_dof"]: waar(Geluid.heeft(g) if Geluid.has_method("heeft") else ResourceLoader.exists("res://geluid/%s.ogg" % g) or ResourceLoader.exists("res://geluid/%s_1.ogg" % g), "geluid " + g)
	gelijk(p["uitgangen"].map(func(u: Dictionary) -> String: return u["naar"]), ["berg", "bakker"], "de uitgangen")

func test_tikvlakken() -> void:
	await _vlakken_goed({}, ["ding:verrebel", "ding:berg", "ding:brug", "ding:brugbord", "ding:water", "ding:broodmand", "ding:paal", "uitgang:berg", "uitgang:bakker"], ["ding:broodmand ding:water"])      # de mand staat voor het water: het beeld zegt wie je raakt

func test_wat_stip_noemt() -> void:
	await _tikt_op_alles(WIJST, ["speler", "maatje"])
	await _tikt_op_alles(WIJST_OVER, ["over", "over_maatje"], LIGT)

## De bel op de berg is klein, maar niet te klein: minstens zestien kunstpixels, en de hele top telt.
func test_de_bel_in_de_verte() -> void:
	var brons := _punten("verrebel", "verrebel#0").filter(func(p: Vector2) -> bool: return absf(p.x - 78.0) < 11.0 and p.y > 99.0 and (p.y > 101.0 or absf(p.x - 78.0) < 6.0))
	var hoog: float = brons.map(func(p: Vector2) -> float: return p.y).max() - brons.map(func(p: Vector2) -> float: return p.y).min()
	var breed: float = brons.map(func(p: Vector2) -> float: return p.x).max() - brons.map(func(p: Vector2) -> float: return p.x).min()
	waar(hoog >= 15.0 and breed >= 16.0, "de bel is %d bij %d" % [breed + 1, hoog + 1])
	for maat in MATEN:
		var w := await _wereld(maat)
		w._zoom.x = 1.0
		for p: Vector2 in [Vector2(78, 108), Vector2(60, 96), Vector2(96, 96), Vector2(62, 118), Vector2(78, 128), Vector2(90, 126)]: gelijk(w._wat(w.op_scherm(p)), "ding:verrebel", "%s op %s" % [p, maat])
		ruim_op()

func test_staplekken() -> void:
	var w := await _wereld()
	for q: Array in [[VOORAAN, "brug#op"], [["over", "over_maatje"], "brug#neer"]]:
		w.zet_beeld("brug", q[1])
		if q[1] == "brug#neer": w.zet_beeld("kloof", "")
		for naam: String in q[0]:
			waar(w.vrij(w.staplek(naam)), naam + " is vrij")
			w.zet_dier({"id": "proef", "plaat": Reis.SPELERS["maatje"] if naam.contains("maatje") or naam.begins_with("stip_") else "konijn", "staplek": naam})
			await beelden(1)
			var d: Node2D = w.dier("proef")
			for b: String in plek["borden"]: gelijk(_ervoor(d, _om(plek["borden"][b])), 0, "%s staat niet voor het bord %s" % [naam, b])
			gelijk(_ervoor(d, Rect2(54, 92, 48, 40)), 0, naam + " staat niet voor de bel")
			waar(d.z_index > w.ding("brug")["s"].z_index, naam + " staat voor de brug, niet erachter")
			w.haal_weg("proef")
	ruim_op()

## Zolang de brug omhoog staat komt niemand aan de overkant. Ligt hij, dan loop je er zo overheen.
func test_over_de_brug() -> void:
	var w := await _wereld()
	var over: Vector2 = w.staplek("over")
	var pad: PackedVector2Array = w._route(w.dier("speler"), over)
	waar(pad.is_empty() or pad[-1].distance_to(over) > 10.0, "de brug staat omhoog: je kunt er niet over")
	w.zet_beeld("brug", "brug#neer")
	w.zet_beeld("kloof", "")
	pad = w._route(w.dier("speler"), over)
	waar(not pad.is_empty() and pad[-1].distance_to(over) < 2.0, "nu ligt hij, en loop je eroverheen")
	for i in pad.size() - 1: for k in 9:
		var p := Platen.op_plek(w.plek, lerpf(pad[i].x, pad[i + 1].x, k / 8.0), lerpf(pad[i].y, pad[i + 1].y, k / 8.0))
		waar(p.y < 238.0 or p.y > 286.0 or absf(p.x - 175.0) < 46.0, "en niet door het water: %s" % p)
	waar(await w.loop("speler", "over") and await w.loop("speler", "speler"), "heen en terug")
	ruim_op()

func test_borden() -> void:
	await _borden_goed({"brug": ["brugbord", ["brugbord", "brugbord#licht"], "djisr"], "hoop": ["hoopbord", ["hoopbord"], "djabal"], "pad": ["padbord", ["padbord", "padbord#licht"], "djabal"]})

## Leg de letter over de scheve bel: zijn rug is de buik van Djiem, de balk zijn kop, en de klepel hangt waar het lichtje komt.
func test_de_bel_is_djiem() -> void:
	var k: Dictionary = plek["bel"]
	var vak := _vier(k["vak"])
	var lijn: PackedVector2Array = Schrijver.romp("djiem_los")[0]
	var doos := Schrijver.kader([lijn]).grow(LetterFiguur.DIK)
	var op := func(u: Vector2) -> Vector2: return vak.position + (u - doos.position) / doos.size * vak.size
	var img := _beeld(Platen.ding("brug", "grootbel#3"))
	var bij := Platen.ding("brug", "grootbel#3").schuif
	var raak := 0
	for u in lijn:
		var q := Vector2i(((op.call(u) as Vector2) - bij).floor())
		var c := img.get_pixelv(q) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) else Color(0, 0, 0, 0)
		if c.a == 1.0 and c.r > c.b + 0.12: raak += 1             # hout of brons, en niet de lucht of het donker binnenin
	waar(float(raak) / lijn.size() > 0.97, "de balk en de rug hebben de vorm van Djiem (%d van %d punten)" % [raak, lijn.size()])
	var f := LetterFiguur.maak("djiem", float(k["hoog"]))
	waar(absf(f.vlak().size.x / f.vlak().size.y - vak.size.x / vak.size.y) < 0.03, "het vak heeft de vorm van de letter: %s en %s" % [f.vlak().size, vak.size])
	var zweeft := Rect2(_v(k["letter"]) + f.ruimte().position / LetterFiguur.PX, f.ruimte().size / LetterFiguur.PX)
	waar(Rect2(0, 84, 270, 232).encloses(zweeft), "en hij zweeft helemaal in beeld, ook op een tablet: %s" % zweeft)
	f.free()
	waar((op.call(Schrijver.puntjes("djiem_los")[0]) as Vector2).distance_to(_v(k["klepel"])) < 2.0, "het lichtje komt waar de klepel hangt: %s" % op.call(Schrijver.puntjes("djiem_los")[0]))
	var binnen := Vector2i((_v(k["klepel"]) - bij).floor())
	waar(img.get_pixelv(binnen).get_luminance() < 0.4, "daar is het donker, dus het licht valt op")

func test_in_beeld() -> void:
	await _in_beeld(VOORAAN, [["bel", Rect2(56, 92, 45, 34)], ["bord", _om(plek["borden"]["brug"]).grow(6.0)], ["brug", Rect2(116, 116, 118, 120)], ["mand", Rect2(8, 273, 44, 44)], ["hoopjes", Rect2(14, 180, 100, 60)], ["pad", Rect2(60, 178, 60, 54)]])

func test_grapjes() -> void: await _grapjes_goed({"hoopje_0": "hoopje_0#0", "hoopje_1": "hoopje_1#0", "hoopje_2": "hoopje_2#0", "hoopbord": "hoopbord", "padbord": "padbord"})
func test_de_lucht_erboven() -> void: _lucht_goed()

## Wat er in hoofdstukje 22 gebeurt, en dat de reis het onthoudt.
func test_wat_er_beweegt() -> void:
	var r := await _regie()
	var nu := func(id: String) -> String: return r.wereld.ding(id)["naam"]
	await Ophaalbrug.mand_open(r)
	waar(nu.call("broodmand") == "broodmand#open" or nu.call("broodmand") == "niets" and r.wereld.dier("rana") != null, "het deksel vliegt open, met Rana erin als ze zo getekend is")
	Ophaalbrug.mand_leeg(r)
	gelijk(nu.call("broodmand"), "broodmand#leeg", "en dan is hij leeg")
	await Ophaalbrug.wind(r)
	gelijk(nu.call("verrebel"), "verrebel#0", "de bel hangt weer stil")
	var b := await Ophaalbrug.bel(r)
	waar(b.get_parent() == r.wereld.toneel() and b.stand == 0, "de bel is er van dichtbij, en hangt recht")
	await b.waait()
	gelijk(b.stand, 3, "hij hangt schuin")
	var f := await r.verschijn("djiem", "bel")
	waar(f != null and f.z_index > b.z_index, "en Djiem ligt eroverheen")
	b.klepel_weg()
	b.schommelt()
	waar(b.klepel, "de klepel is terug")
	r.weg_met_figuur()
	await b.dicht()
	await beelden(2)
	waar(not is_instance_valid(b), "en weer terug naar de plek")
	waar(not Ophaalbrug.ligt(r), "de brug staat nog omhoog")
	await Ophaalbrug.zakt(r)
	waar(Ophaalbrug.ligt(r) and nu.call("brug") == "brug#neer" and r.wereld.ding("kloof").get("weg", false), "de brug ligt, en je kunt eroverheen")
	await Ophaalbrug.veert(r)
	gelijk(nu.call("brug"), "brug#neer", "hij veerde, en ligt weer stil")
	Ophaalbrug.hoopje(r)
	gelijk([nu.call("hoopje_0"), nu.call("hoopbord")], ["hoopje_0#0", "hoopbord"], "het hoopje, met het bordje erin")
	Ophaalbrug.hoopje(r, true)
	waar(r.wereld.dier("rana") != null and nu.call("hoopje_0") in ["niets", "hoopje_0#0"], "en Rana erop")
	r.opschrift("hoop", "djabal")
	await Ophaalbrug.bord_bij_het_pad(r)
	await beelden(2)
	gelijk([nu.call("hoopbord"), nu.call("padbord")], ["niets", "padbord"], "het bordje staat bij het pad")
	waar(not is_instance_valid(r._opschriften.get("hoop")), "en de letters hangen niet meer in de lucht")
	await Ophaalbrug.hoopje_loopt_weg(r)
	gelijk([nu.call("hoopje_0") in ["niets", "hoopje_0#opzij"], r.wereld.ding("hoopje_0")["schuif"]], [true, Vector2.ZERO], "het hoopje schoof opzij")
	waar(r.wereld.dier("rana").voxel.distance_to(r.wereld.staplek("rana_hoop_opzij")) < 1.0, "met Rana er nog op")
	Ophaalbrug.hoopje_leeg(r)
	gelijk(nu.call("hoopje_0"), "hoopje_0#opzij", "ze is eraf, en het hoopje ligt er nog")
	await Ophaalbrug.meer_hoopjes(r)
	gelijk([nu.call("hoopje_1"), nu.call("hoopje_2")], ["hoopje_1#0", "hoopje_2#0"], "en er komen er twee bij")
	var weet: Dictionary = r.reis.beelden
	gelijk([str(weet["brug/brug"][0]), str(weet["brug/kloof"][0]), str(weet["brug/padbord"][0]), str(weet["brug/hoopje_0"][0])], ["brug#neer", "", "padbord", "hoopje_0#opzij"], "en de reis weet het nog")
	r.stop()
	ruim_op()
