# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## De bakkerij: kloppen de punten in bakkerij.json met het beeld, telt een tik op precies dat wat Stip noemt, is het overal helemaal in beeld, past Faa over de slurf van Nabil, en doen de oven, de kist en het
## licht wat het verhaal vraagt? De bakker en Nabil horen bij een ander: is hun plaat er al, dan doen ze mee.
const PLEK := "bakkerij"
const BEELDJES := ["oven#dicht0", "oven#dicht3", "oven#open0", "oven#open3", "oven#na0", "oven#na1", "oven#rauw", "oven#dik", "oven#bruin", "schep#0", "schep#weg", "ovenbrood#0", "ovenbrood#1", "tafel", "deeglap", "deeglap#rolt0", "deeglap#rolt3", "deeglap#weg",
	"bakplaat#0", "bakplaat#leeg", "vlagbrood", "vlagbrood#licht", "vlagbrood#kaal", "vlagbrood#doek", "rolbrood#sliert", "rolbrood#half", "rolbrood#rond", "kist#dicht", "kist#toe", "kist#wip0", "kist#wip1", "kist#open", "kist#vol", "kist#weg", "kistbord", "kistbord#licht", "kistbord#heel",
	"kistbord#heellicht", "kistbord#weg", "raambord", "raambord#licht", "raam#dag", "raam#avond", "deur#dicht", "deur#open", "deur#avond", "deur#avondopen", "meelzak", "meelzak#pof0", "meelzak#pof2", "pet#0", "pet#3"]
const STRAKS := ["ovenbrood", "bakplaat", "rolbrood", "pet"]      ## die zijn er pas als het verhaal ze neerzet
const VOORAAN := ["speler", "maatje", "bakker_voor", "stip_oven", "stip_tafel", "stip_kist", "stip_deur"]
const BORDEN := {"raam": ["raambord", ["ladhiedh"]], "kist": ["kistbord", ["fie", "fiel"]], "vlag": ["vlagbrood", ["chajr", "chajra"]]}
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
## "Waar Stip op wijst" in VERHAAL-5.md: wat ze noemt, de platen die daarbij horen, en welke tik telt.
const WIJST := {
	"het deeg": [[["deeglap", "deeglap"]], ["ding:deeglap"]],
	"de letters zonder lichtjes": [[["bakplaat", "bakplaat#0"]], ["ding:bakplaat"]],
	"de broodkist": [[["kist", "kist#dicht"], ["kistbord", "kistbord"]], ["ding:kist", "ding:kistbord"]],
	"het deksel dat wipt": [[["kist", "kist#wip1"]], ["ding:kist", "ding:kistbord"]],
	"het halve bord": [[["kistbord", "kistbord"]], ["ding:kistbord"]],
	"het vlaggetje": [[["vlagbrood", "vlagbrood"]], ["ding:vlagbrood"]],
}

var plek: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/bakkerij/bakkerij.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
static func _vier(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])
static func _is_er(plaat: String) -> bool: return Platen.heeft("dieren", plaat + "/rust/0")

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek(PLEK)["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek(PLEK), d["x"], d["z"], d["y"]) + Platen.ding(PLEK, naam).schuif

func _punten(id: String, naam: String, stap := 1) -> Array[Vector2]:
	var img := _beeld(Platen.ding(PLEK, naam))
	var hoek := _hoek(id, naam)
	var uit: Array[Vector2] = []
	for y in range(0, img.get_height(), stap): for x in range(0, img.get_width(), stap): if img.get_pixel(x, y).a > 0.5: uit.append(hoek + Vector2(x + 0.5, y + 0.5))
	return uit

func _kleur(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(Platen.ding(PLEK, naam))
	var q := Vector2i((p - _hoek(id, naam)).floor())
	return img.get_pixelv(q) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) else Color(0, 0, 0, 0)

func _dekt(d: Node2D, p: Vector2) -> bool:
	var tex := d.lijf().texture as AtlasTexture
	var q := Vector2i((p - (d.vlak() as Rect2).position).floor())
	return Rect2i(Vector2i.ZERO, Vector2i(tex.region.size)).has_point(q) and tex.atlas.get_image().get_pixelv(Vector2i(tex.region.position) + q).a > 0.5

func _ervoor(d: Node2D, vak: Rect2) -> int:
	var n := 0
	for y in range(int(vak.position.y), int(vak.end.y), 2): for x in range(int(vak.position.x), int(vak.end.x), 2): if _dekt(d, Vector2(x + 0.5, y + 0.5)): n += 4
	return n

## De plek zoals het verhaal hem heeft na stap 2: de bakker achter haar tafel met de bakplaat erop, jij en Stip ervoor.
func _wereld(maat := MATEN[0], leeg := false) -> Scherm:
	var h := await hoofd(maat)
	var w := await h.ga("wereld", {"plek": PLEK, "speler": "" if leeg else "konijn", "maatje": "" if leeg else Reis.SPELERS["maatje"]})
	w.zet_vrij(maat.y - maxf(maat.y - 324.0 * maat.x / 270.0, 228.0 * maat.x / 480.0 if maat.x < 600 else 260.0))
	w.zet_beeld("bakplaat", "bakplaat#0")
	if not leeg and _is_er("bakker"): w.zet_dier({"id": "bakker", "plaat": "bakker", "staplek": "bakker"})
	await beelden(3)
	return w

func test_alles_is_er() -> void:
	var p := Platen.plek(PLEK)
	for n: String in BEELDJES: waar(Platen.heeft_ding(PLEK, n), "beeldje " + n)
	for s: String in VOORAAN + ["bakker", "nabil_kist", "nabil", "deur", "stip_schep", "stip_raambord", "stip_raam", "stip_deeglap", "stip_bakplaat", "stip_vlagbrood", "stip_meelzak", "stip_kistbord", "stip_nabil", "stip_slurf"]: waar(p["staan"].has(s), "staplek " + s)
	for id: String in STRAKS: waar(_beeld(Platen.ding(PLEK, _ding(id)["beeld"][0])).get_used_rect().size == Vector2i.ZERO, id + " is er nog niet")
	for k: String in ["raam", "oven", "tafel", "bakplaat", "vlag", "kist", "slurf", "taa"]: waar(plek["zoom"].has(k), "zoom op " + k)
	for k: String in ["mond", "doosin", "olifant", "gansmuts"]: waar(Platen.heeft("licht", k), "plaatje van licht " + k)
	gelijk([p["geluid"], p["uitgangen"].map(func(u: Dictionary) -> String: return u["id"])], ["bakkerij", ["bakker"]], "het vuur klinkt, en er is een deur")
	for g: String in ["vuur_gloeit", "oven_open", "oven_dicht", "schep_steen", "deeg_rolt", "meel_pof", "kist_wipt", "kist_open", "slurf_fff_1", "kurk", "taa_snurkt", "bakplaat", "sfeer/bakkerij"]: waar(ResourceLoader.exists("res://geluid/%s.ogg" % g), "geluid " + g)

func test_tikvlakken() -> void:
	for maat in MATEN:
		var w := await _wereld(maat, true)
		var v: Dictionary = w.vlakken()
		for id: String in ["oven", "schep", "raambord", "raam", "deeglap", "bakplaat", "vlagbrood", "kist", "kistbord", "meelzak"]:
			waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
			if v.has("ding:" + id): waar(v["ding:" + id].size.x >= 47.9 and v["ding:" + id].size.y >= 47.9, "%s is groot genoeg op %s: %s" % [id, maat, v["ding:" + id].size])
		waar(v.keys().any(func(k: String) -> bool: return k.begins_with("uitgang:")), "en de deur")
		ruim_op()

## Elk stukje van wat Stip noemt telt, en staat helemaal in beeld, ook op een telefoon van 360 breed, met iedereen erbij.
func test_wat_stip_noemt() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		w._zoom.x = 1.0
		for wat: String in WIJST:
			for q: Array in WIJST[wat][0]: w.zet_beeld(q[0], q[1])
			await beelden(1)
			var mis := 0
			var buiten := 0
			var telt := 0
			var eerste := ""
			for q: Array in WIJST[wat][0]:
				var z: int = w.ding(q[0])["s"].z_index
				for p: Vector2 in _punten(q[0], q[1], 2):
					var op: Vector2 = w.op_scherm(p)
					if not Rect2(0, 0, maat.x, w._vrij_tot).grow(1.0).has_point(op): buiten += 1
					if w.dieren().values().any(func(d: Node2D) -> bool: return d.z_index > z and _dekt(d, p)): continue      # daar staat iemand voor
					if w.dingen().values().any(func(d: Dictionary) -> bool: return d["s"].z_index > z and w._raakt_plaat(d["s"], p)): continue      # of er staat iets voor
					telt += 1
					var raak: String = w._wat(op)
					if not raak in WIJST[wat][1]:
						mis += 1
						if eerste == "": eerste = "%s bij %s" % [raak, p]
			waar(buiten < 4, "%s staat helemaal in beeld op %s: %d buiten" % [wat, maat, buiten])
			waar(telt > 20 and mis <= telt / 200, "%s: elke tik telt op %s: %d van de %d mis, %s" % [wat, maat, mis, telt, eerste])
			w.zet_beeld("kist", "kist#dicht")
		ruim_op()

## Voor het bord, het vuur, het halve bord en het vlaggetje komt nooit iemand. En je kunt naar de deur lopen, en terug.
func test_staplekken() -> void:
	var w := await _wereld()
	var bezet := [_om(plek["borden"]["raam"]), _om(plek["borden"]["kist"]), _om(plek["borden"]["vlag"]), Rect2(14, 168, 46, 38)]
	for naam: String in VOORAAN + ["deur"]:
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		w.zet_dier({"id": "proef", "plaat": Reis.SPELERS["maatje"] if naam == "maatje" or naam.begins_with("stip_") else "konijn", "staplek": naam})
		await beelden(1)
		for vak: Rect2 in bezet: gelijk(_ervoor(w.dier("proef"), vak), 0, "%s staat niet voor %s" % [naam, vak])
		w.haal_weg("proef")
	for naam: String in ["deur", "speler"]: waar(await w.loop("speler", naam), naam + " is te belopen")
	ruim_op()

## De bakker staat achter het blad, onder de plank met broden. Nabil hangt over de rand van de kist: voor de kist, en zijn slurf niet over de letters.
func test_de_bakker_en_nabil() -> void:
	var w := await _wereld()
	if _is_er("bakker"):
		var d: Node2D = w.dier("bakker")
		waar(d.z_index > w.ding("tafel")["s"].z_index and d.z_index < w.ding("deeglap")["s"].z_index, "haar vleugels liggen op het blad, achter het deeg")
		for b: String in ["raam", "vlag"]: waar(_ervoor(d, _om(plek["borden"][b])) < 60, "ze staat niet voor het bord " + b)
		for q: Array in plek["broden"]: waar(_ervoor(d, Rect2(q[0] - 10, q[1] - q[2], 20, q[2])) == 0, "en niet voor een brood")
	if _is_er("nabil@broodkist"):
		w.zet_beeld("kist", "kist#open")
		w.zet_dier({"id": "nabil", "plaat": "nabil@broodkist", "staplek": "nabil_kist"})
		await beelden(1)
		var n: Node2D = w.dier("nabil")
		waar(n.z_index > w.ding("kist")["s"].z_index, "hij hangt over de rand")
		gelijk(_ervoor(n, _om(plek["borden"]["kist"])), 0, "en niet over de letters")
		waar(absf(n.voet().y - 266.0) < 1.0, "precies op de rand: %s" % n.voet())
	w.haal_weg("nabil")
	w.zet_beeld("kist", "kist#toe")
	w.zet_dier({"id": "nabil", "plaat": "nabil", "staplek": "nabil"})
	await beelden(1)
	waar(w.dier("nabil").z_index < w.ding("kist")["s"].z_index and w.dier("nabil").vlak().position.y < 205.0, "is hij eruit, dan staat hij achter de kist, met zijn kop erboven")
	ruim_op()

## Faa ligt over zijn kop en zijn slurf, en zijn lichtje komt waar de pet zweeft.
func test_faa_is_de_slurf() -> void:
	var vak := _vier(plek["slurf"]["vak"])
	var f := LetterFiguur.maak("faa", float(plek["slurf"]["hoog"]))
	var s := vak.size.y / f._om.size.y
	var licht: Vector2 = vak.get_center() + (f._punten[0] - Vector2(f._om.get_center())) * s
	waar(absf(f._om.size.x * s - vak.size.x) < 2.5, "het vak heeft de vorm van Faa")
	waar(_kleur("pet", "pet#0", licht).a == 1.0 and licht.distance_to(Rect2(_hoek("pet", "pet#0"), _beeld(Platen.ding(PLEK, "pet#0")).get_size()).get_center()) < 5.0, "zijn lichtje komt midden op de pet: %s" % licht)
	f.free()

## Het hout is leeg, donker en een kleur, precies waar bakkerij.json zegt dat de letters komen; en de woorden passen erop, met hun lichtjes.
func test_de_borden() -> void:
	for b: String in BORDEN:
		var bord: Dictionary = plek["borden"][b]
		for naam: String in [BORDEN[b][0], BORDEN[b][0] + "#licht"]:
			var vak := _om(bord).grow(-0.5)
			var kleuren := {}
			for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[_kleur(BORDEN[b][0], naam, Vector2(x + 0.5, y + 0.5))] = true
			gelijk(kleuren.size(), 1, "kleuren op het lege " + naam)
			waar(kleuren.keys()[0].get_luminance() < 0.4 and kleuren.keys()[0].a == 1.0, naam + " is donker")
		for woord: String in BORDEN[b][1]:
			var o := Opschrift.maak(woord, bord)
			waar(int(Opschrift._past(woord, bord["breed"], bord["hoog"])["maat"]) >= 16, "%s is te lezen op %s" % [woord, b])
			for p in o.lichtjes(): waar(_om(bord).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [woord, p])
			o.free()

## Van rechts naar links, op de plank, onder het bord, en ver genoeg uit elkaar voor een rond broodje ertussen.
func test_vier_broden() -> void:
	var b: Array = plek["broden"]
	gelijk(b.size(), 4, "vier plekken voor het raam")
	for i in 4:
		waar(_kleur("raam", "raam#dag", Vector2(b[i][0], b[i][1] + 1)).a == 1.0, "brood %d staat op de plank" % i)
		waar(b[i][1] - b[i][2] >= _om(plek["borden"]["raam"]).end.y, "en onder het bord")
		if i > 0: waar(b[i - 1][0] - b[i][0] >= 34.0, "met plaats ertussen")

func test_in_beeld() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		var onder: float = w._vrij_tot
		for s: String in VOORAAN:
			var p: Vector2 = w.staplek(s)
			waar(w.op_scherm(Platen.op_plek(w.plek, p.x, p.y)).y + 4.0 * maat.x / 270.0 < onder, "%s staat boven de balk op %s" % [s, maat])
		waar(w.op_scherm(Vector2(152, 91)).y > 0.0, "het bord boven het raam is helemaal te zien op %s" % maat)
		for q: Array in [["raam", _om(plek["borden"]["raam"]).grow(4.0)], ["raam", Rect2(84, 124, 136, 30)], ["oven", Rect2(4, 160, 66, 54)], ["bakplaat", Rect2(131, 214, 57, 44)], ["vlag", Rect2(138, 170, 50, 56)], ["kist", Rect2(192, 234, 76, 78)], ["slurf", _vier(plek["slurf"]["vak"])], ["taa", Rect2(110, 218, 68, 34)]]:
			var z: Array = plek["zoom"][q[0]]
			w.van_dichtbij(float(z[1]), float(z[0]), float(z[2 if w.ruim() else 3]))
			w._zoom.x = w._zoom.z
			w._zet_camera()
			for hoek: Vector2 in [q[1].position, q[1].end]: waar(Rect2(0, 0, maat.x, onder).grow(1.0).has_point(w.op_scherm(hoek)), "%s van dichtbij op %s: %s in %d" % [q[0], maat, w.op_scherm(hoek), onder])
			w.van_dichtbij(1.0)
			w._zoom.x = 1.0
		ruim_op()

func test_grapjes() -> void:
	var w := await _wereld()
	for g: Dictionary in Platen.plek(PLEK)["grapjes"]:
		var was: String = w.ding(g["ding"])["naam"]
		waar(ResourceLoader.exists("res://geluid/%s.ogg" % g["geluid"]) or ResourceLoader.exists("res://geluid/%s_1.ogg" % g["geluid"]), "%s: het geluid %s is er" % [g["id"], g["geluid"]])
		await w.speel_grapje(g["id"])
		gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
		if g["id"] != "oven": gelijk(w.ding(g["ding"])["naam"], was, g["id"] + " staat weer zoals het stond")
	ruim_op()

## Wat er in hoofdstukje 4 van verhaal 5 gebeurt (bakkerij.gd en ovenlicht.gd), en dat het blijft staan.
func test_bakken_kist_en_donker() -> void:
	var h := await hoofd()
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 24
	Staat.begin_van(24)
	await r.begin(PLEK, {"staplek": "speler"})
	Ovenlicht.zet(r.wereld, 0.0)
	var nu := func(id: String) -> String: return r.wereld.ding(id)["naam"]
	var eruit := []
	await Bakkerij.bakt(r, func() -> void: eruit.append([nu.call("oven").left(9), nu.call("schep")]))
	gelijk(eruit, [["oven#open", "schep#weg"]], "het brood komt eruit terwijl de oven open is")
	gelijk([nu.call("oven").left(10), nu.call("schep"), nu.call("ovenbrood")], ["oven#dicht", "schep#0", "niets"], "en daarna staat alles weer zoals het stond")
	await Bakkerij.fff(r)
	gelijk(nu.call("kist"), "kist#dicht", "het deksel valt weer dicht")
	Bakkerij.kist_open(r)
	await Bakkerij.fff(r)
	gelijk(nu.call("kist"), "kist#open", "een open kist wipt niet")
	Bakkerij.pet_zweeft(r)
	waar(nu.call("pet").begins_with("pet#"), "de pet zweeft")
	Bakkerij.plop(r)
	gelijk([nu.call("pet"), nu.call("kist")], ["niets", "kist#toe"], "en is weer weg, en de kist is dicht")
	await Bakkerij.rolt_op(r)
	gelijk([nu.call("bakplaat"), nu.call("rolbrood")], ["niets", "rolbrood#rond"], "een rond broodje, waar de bakplaat lag")
	var l := Ovenlicht.zet(r.wereld, 0.0)
	gelijk(l.visible, false, "overdag ligt er niets over de plek")
	await Bakkerij.wordt_donker(r, 0.0)
	gelijk([l.hoe, l.visible, nu.call("raam"), nu.call("oven").left(7)], [1.0, true, "raam#avond", "oven#na"], "donker, en de oven gloeit na")
	waar(l.z_index < 3000, "de letters op de borden liggen erboven")
	await Bakkerij.wordt_licht(r, 0.0)
	waar(l.hoe < 0.5 and nu.call("oven").begins_with("oven#dicht"), "het vuur brandt weer")
	Bakkerij.kist_vol(r)
	gelijk([nu.call("kist"), nu.call("kistbord")], ["kist#vol", "niets"], "de kist zit vol brood")
	r.stop()
	ruim_op()

func test_het_dak_erboven() -> void:
	var boven := Platen.beeld(PLEK, "boven").get_image()
	var hier := Platen.beeld(PLEK, "achter").get_image()
	gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
	var ver := 0.0
	for x in 270: ver += absf(boven.get_pixel(x, 119).get_luminance() - hier.get_pixel(x, 0).get_luminance()) / 270.0
	waar(ver < 0.08, "rij 0 sluit eraan: %.3f verschil" % ver)
