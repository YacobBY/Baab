# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## De strandpoort: kloppen de punten in strandpoort.json met het beeld, telt een tik op precies dat wat Stip noemt, is het overal helemaal in beeld, en zijn de steelpan en Moenier echt de letters?
const DINGEN := ["toren", "zwerm", "strandparasol_0", "strandparasol_1", "strandparasol_2", "strandpoort", "poortbord", "zonlicht", "moenier", "parasol", "krukje", "tafeltje", "vuurtje", "steelpan", "theepot", "glas", "emmer", "lepel", "schaduw"]
const BEELDJES := ["strandpoort#dicht", "strandpoort#rammel0", "strandpoort#rammel1", "strandpoort#kier", "strandpoort#half", "strandpoort#open", "poortbord", "poortbord#licht", "steelpan#leeg", "steelpan#sis0", "steelpan#sis1", "steelpan#dans0", "steelpan#dans1", "steelpan#dans2", "steelpan#dans3",
	"steelpan#druppels", "steelpan#vol", "steelpan#kookt0", "steelpan#kookt1", "theepot#leeg", "theepot#wip", "theepot#op", "theepot#schenkt0", "theepot#schenkt1", "theepot#vol", "glas#vol0", "glas#vol1", "glas#leeg", "emmer", "emmer#golf", "emmer#zonder", "lepel#0", "lepel#giet1", "lepel#giet2", "lepel#giet3",
	"parasol", "parasol#draait0", "parasol#draait3", "parasol#weg", "moenier#zit", "moenier#zit_kauwt0", "moenier#0", "moenier#kauwt0", "moenier#kijkt", "strandparasol_0#dicht", "strandparasol_1#half", "strandparasol_2#open", "strandparasol_2#wiebel0", "strandparasol_2#wiebel1", "zonlicht#0"]
const STRAKS := ["zonlicht", "glas", "lepel"]      ## die zijn er pas als het verhaal ze neerzet
const VOORAAN := ["speler", "maatje", "poort", "emmer", "stip_steelpan", "stip_theepot", "stip_emmer", "stip_strandpoort", "stip_nabil"]
const BORDEN := {"poort": "poortbord", "theepot": "theepot"}
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
## "Waar Stip op wijst" in VERHAAL-4.md: wat ze noemt, de platen die daarbij horen, en welke tik telt.
const WIJST := {
	"de pan die sist": [[["steelpan", "steelpan#sis0"], ["vuurtje", "vuurtje#0"]], ["ding:steelpan"]],
	"de pan met druppels": [[["steelpan", "steelpan#dans1"], ["vuurtje", "vuurtje#0"]], ["ding:steelpan"]],
	"de emmer": [[["emmer", "emmer"]], ["ding:emmer"]],
	"de theepot": [[["theepot", "theepot#leeg"]], ["ding:theepot"]],
	"de poort": [[["strandpoort", "strandpoort#dicht"], ["poortbord", "poortbord"]], ["ding:strandpoort", "ding:poortbord"]],
	"je glas": [[["glas", "glas#vol0"]], ["ding:glas"]],
	"de parasol": [[["parasol", "parasol"]], ["ding:parasol", "ding:theepot", "dier:baba"]],      # de voet van zijn paal staat achter Baba
}

var plek: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/strandpoort/strandpoort.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
static func _vier(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek("strandpoort")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("strandpoort"), d["x"], d["z"], d["y"]) + Platen.ding("strandpoort", naam).schuif

## Alles wat er van dit beeldje te zien is, als punten op de plek.
func _punten(id: String, naam: String, stap := 1) -> Array[Vector2]:
	var img := _beeld(Platen.ding("strandpoort", naam))
	var hoek := _hoek(id, naam)
	var uit: Array[Vector2] = []
	for y in range(0, img.get_height(), stap): for x in range(0, img.get_width(), stap): if img.get_pixel(x, y).a > 0.5: uit.append(hoek + Vector2(x + 0.5, y + 0.5))
	return uit

func _kleur(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(Platen.ding("strandpoort", naam))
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

## De plek zoals het verhaal hem heeft: Baba op zijn krukje, Nabil in de schaduw, jij en Stip vooraan.
func _wereld(maat := MATEN[0], leeg := false) -> Scherm:
	var h := await hoofd(maat)
	var w := await h.ga("wereld", {"plek": "strandpoort", "speler": "" if leeg else "konijn", "maatje": "" if leeg else Reis.SPELERS["maatje"]})
	w.zet_vrij(maat.y - maxf(maat.y - 324.0 * maat.x / 270.0, 228.0 * maat.x / 480.0 if maat.x < 600 else 260.0))
	if not leeg:
		w.zet_dier({"id": "baba", "plaat": "baba", "staplek": "baba", "houding": "zit"})
		w.zet_dier({"id": "nabil", "plaat": "nabil", "staplek": "nabil"})
	await beelden(3)
	return w

func test_alles_is_er() -> void:
	var p := Platen.plek("strandpoort")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("strandpoort", n), "beeldje " + n)
	for s: String in VOORAAN + ["baba", "nabil", "nabil_poort", "nabil_open", "stip_glas", "stip_moenier", "stip_parasol", "stip_zand"]: waar(p["staan"].has(s), "staplek " + s)
	for id: String in STRAKS: waar(_beeld(Platen.ding("strandpoort", _ding(id)["beeld"][0])).get_used_rect().size == Vector2i.ZERO, id + " is er nog niet")
	for k: String in ["bord", "moenier", "steelpan", "theepot", "poort", "nabil"]: waar(plek["zoom"].has(k), "zoom op " + k)
	for k: String in ["thee", "grotezon"]: waar(Platen.heeft("licht6", k), "plaatje van licht " + k)
	for h: String in ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA"]: waar(Platen.heeft("dieren", "nabil@parasol/%s/0" % h), "Nabil met de parasol op zijn pet kan %s" % h)

## Alles waar je op tikt is groot genoeg. De pan en de theepot staan voor de poort en voor Baba: daar zegt het beeld zelf wie je raakt (test_wat_stip_noemt).
func test_tikvlakken() -> void:
	for maat in MATEN:
		var w := await _wereld(maat, true)
		w.zet_beeld("glas", "glas#vol0")
		await beelden(2)
		var v: Dictionary = w.vlakken()
		for id: String in ["poortbord", "strandpoort", "moenier", "parasol", "steelpan", "theepot", "glas", "emmer", "toren"]: waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
		for a: String in v:
			if a != "ding:toren" or maat.x <= 390: waar(v[a].size.x >= 48.0 and v[a].size.y >= 48.0, "%s is groot genoeg op %s: %s" % [a, maat, v[a].size])
			for b: String in v: if a < b and not b.begins_with("uitgang:") and not [a, b] in [["ding:steelpan", "ding:strandpoort"], ["ding:steelpan", "ding:theepot"]]: waar(not v[a].intersects(v[b]), "%s en %s liggen niet over elkaar op %s" % [a, b, maat])
		ruim_op()

## Elk stukje van wat Stip noemt telt: de steel, de damp, het vuurtje, de lepel in de emmer, het bordje, het glas, het bord. En het staat helemaal in beeld, ook op een telefoon van 360 breed, met iedereen erbij.
func test_wat_stip_noemt() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		w.plek = w.plek.merged({"uitgangen": []}, true)      # zoals in hoofdstukje 16: dat kent het strand nog niet, dus een tik op de poort is voor de poort
		w._zoom.x = 1.0
		for wat: String in WIJST:
			var platen: Array = WIJST[wat][0]
			for q: Array in platen: if q[0] != "vuurtje": w.zet_beeld(q[0], q[1])
			await beelden(1)
			var mis := 0
			var buiten := 0
			var telt := 0
			var eerste := ""
			for q: Array in platen:
				var z: int = w.ding(q[0])["s"].z_index
				for p: Vector2 in _punten(q[0], q[1], 2):
					var op: Vector2 = w.op_scherm(p)
					if not Rect2(0, 0, maat.x, w._vrij_tot).has_point(op): buiten += 1
					if w.dieren().values().any(func(d: Node2D) -> bool: return d.z_index > z and _dekt(d, p)): continue      # daar zit iemand voor
					if w.dingen().values().any(func(d: Dictionary) -> bool: return d["s"].z_index > z and w._raakt_plaat(d["s"], p)): continue      # of er staat iets voor
					telt += 1
					var raak: String = w._wat(op)
					if not raak in WIJST[wat][1]:
						mis += 1
						eerste = "%s bij %s" % [raak, p]
			gelijk(buiten, 0, "%s staat helemaal in beeld op %s" % [wat, maat])
			waar(telt > 20 and mis == 0, "%s: elke tik telt op %s: %d van de %d mis, %s" % [wat, maat, mis, telt, eerste])
			if wat == "je glas": w.zet_beeld("glas", "niets")
		ruim_op()

## Op elke staplek vooraan past iemand, en hij is goed te zien. Er staat nooit iemand voor een bord, de poort, de pan of de theepot.
func test_staplekken() -> void:
	var w := await _wereld()
	var bezet := [_om(plek["borden"]["poort"]), _om(plek["borden"]["theepot"]), Rect2(82, 150, 62, 96), _vier(plek["steelpan"]["vak"])]
	for naam: String in VOORAAN:
		var wie := "maatje" if naam == "maatje" or naam.begins_with("stip_") else "speler"
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		w.zet_dier({"id": "proef", "plaat": "konijn" if wie == "speler" else Reis.SPELERS["maatje"], "staplek": naam})
		await beelden(1)
		var d: Node2D = w.dier("proef")
		waar(w.bedekt(d.voet()) < 0.15, "%s: achter een ding (%.2f)" % [naam, w.bedekt(d.voet())])
		for vak: Rect2 in bezet: gelijk(_ervoor(d, vak), 0, "%s staat niet voor %s" % [naam, vak])
		w.haal_weg("proef")
	# van jouw plaats naar de poort en de emmer, en terug
	for naam: String in ["poort", "emmer", "speler"]: waar(await w.loop("speler", naam), naam + " is te belopen")
	ruim_op()

## Baba zit onder zijn parasol: zijn gezicht komt boven zijn theepot uit. Nabil past net in zijn streepje schaduw, en zijn slurf steekt in de zon. Niemand staat voor die slurf.
func test_baba_en_nabil() -> void:
	var w := await _wereld()
	var baba: Node2D = w.dier("baba")
	var gezicht := Rect2(baba.vlak().position + Vector2(6, 0), Vector2(36, 33))
	var ervoor := 0
	for id: String in ["theepot", "steelpan", "parasol", "tafeltje"]:
		if w.ding(id)["s"].z_index < baba.z_index: continue
		for p: Vector2 in _punten(id, w.ding(id)["naam"]): if gezicht.has_point(p): ervoor += 1
	waar(ervoor < 30, "Baba's gezicht is vrij: %d punten ervoor" % ervoor)
	var doek := 0
	for p: Vector2 in _punten("parasol", "parasol"): if absf(p.x - 236.0) > 4.0 and p.y > baba.vlak().position.y + 2.0: doek += 1
	gelijk(doek, 0, "en het doek van de parasol hangt erboven")
	var nabil: Node2D = w.dier("nabil")
	var schaduw := _ding("schaduw")
	waar(w.ding("schaduw")["s"].z_index > nabil.z_index and w.ding("schaduw")["s"].z_index < w.dier("speler").z_index, "de schaduw valt over Nabil, en niet over jou")
	var img := _beeld(Platen.ding("strandpoort", "schaduw"))
	var hoek := _hoek("schaduw", "schaduw")
	var bek: Array = [22, 9]
	var slurf: Vector2 = nabil.voet() + Vector2(bek[0], bek[1])
	var in_schaduw := func(p: Vector2) -> bool:
		var q := Vector2i((p - hoek).floor())
		return Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) and img.get_pixelv(q).a > 0.1
	waar(not schaduw.is_empty() and in_schaduw.call(nabil.voet() + Vector2(-8, -24)), "zijn lijf staat in de schaduw")
	waar(not in_schaduw.call(slurf) and _dekt(nabil, slurf + Vector2(-2, -4)), "zijn slurf steekt in de zon: %s" % slurf)
	for id: String in ["speler", "maatje"]: waar(not _dekt(w.dier(id), slurf), "%s staat niet voor zijn slurf" % id)
	ruim_op()

## Het hout binnen de lijst is leeg, donker en een kleur, precies waar strandpoort.json zegt dat de letters komen; en het woord past erop.
func test_borden() -> void:
	for q: Array in [["poort", "poortbord"], ["poort", "poortbord#licht"], ["theepot", "theepot#leeg"], ["theepot", "theepot#vol"], ["theepot", "theepot#wip"]]:
		var vak := _om(plek["borden"][q[0]]).grow(-0.5)
		var kleuren := {}
		for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[_kleur(BORDEN[q[0]], q[1], Vector2(x, y))] = true
		gelijk(kleuren.size(), 1, "kleuren op het lege " + q[1])
		waar(kleuren.keys()[0].get_luminance() < 0.4 and kleuren.keys()[0].a == 1.0, q[1] + " is donker")
	for b: String in {"poort": "sjams", "theepot": "sjaaj"}:
		var woord: String = {"poort": "sjams", "theepot": "sjaaj"}[b]
		if Woorden.woord(woord).is_empty(): continue
		var o := Opschrift.maak(woord, plek["borden"][b])
		for p in o.lichtjes(): waar(_om(plek["borden"][b]).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [woord, p])
		o.free()

## Leg de letter over het ding: elk punt midden op zijn lijn ligt erop. En de drie druppels dansen waar de lichtjes van Sjien komen: twee naast elkaar, en een erop.
func test_de_pan_is_sien_en_moenier_is_miem() -> void:
	for q: Array in [["steelpan", "steelpan#leeg", "sien"], ["moenier", "moenier#0", "miem"]]:
		var vak := _vier(plek[q[0]]["vak"])
		var lijn: PackedVector2Array = Schrijver.romp(q[2] + "_los")[0]
		var doos := Schrijver.kader([lijn]).grow(LetterFiguur.DIK)
		var raak := 0
		for u in lijn: if _kleur(q[0], q[1], vak.position + (u - doos.position) / doos.size * vak.size).a == 1.0: raak += 1
		waar(float(raak) / lijn.size() > 0.97, "%s heeft de vorm van %s (%d van %d punten)" % [q[0], q[2], raak, lijn.size()])
		var f := LetterFiguur.maak(q[2], float(plek[q[0]]["hoog"]))
		waar(absf(f.vlak().size.x / f.vlak().size.y - vak.size.x / vak.size.y) < 0.05 and absf(f.vlak().size.x / LetterFiguur.PX - vak.size.x) < 5.0, "het vak van %s heeft de maat van de letter: %s en %s" % [q[2], f.vlak().size / LetterFiguur.PX, vak.size])
		var zweeft := Rect2(_v(plek[q[0]]["letter"]) + f.ruimte().position / LetterFiguur.PX, f.ruimte().size / LetterFiguur.PX)
		for b: String in BORDEN: waar(not zweeft.intersects(_om(plek["borden"][b])), "%s zweeft niet voor het bord %s: %s" % [q[2], b, zweeft])
		f.free()
	var licht: Array = plek["steelpan"]["lichtjes"].map(_v)
	for p: Vector2 in licht:
		waar(_kleur("steelpan", "steelpan#druppels", p).a == 1.0 and _kleur("steelpan", "steelpan#leeg", p).a == 0.0, "daar hangt een druppel: %s" % p)
		waar(p.y < plek["steelpan"]["vak"][1], "en hij raakt de pan niet")
	waar(licht[0].y == licht[1].y and licht[2].y < licht[0].y - 6.0 and licht[2].x < licht[0].x and licht[2].x > licht[1].x, "twee naast elkaar, en een erop")
	# waar het schrift zelf de lichtjes van Sjien heeft staan, als die letter er al is
	if "sjien_los" in Schrijver.tekens():
		var vak := _vier(plek["steelpan"]["vak"])
		var lijn: PackedVector2Array = Schrijver.romp("sien_los")[0]
		var doos := Schrijver.kader([lijn]).grow(LetterFiguur.DIK)
		for u: Vector2 in Schrijver.puntjes("sjien_los"):
			var p := vak.position + (u - doos.position) / doos.size * vak.size
			waar(licht.any(func(q: Vector2) -> bool: return q.distance_to(p) < 3.5), "een lichtje van Sjien komt op een druppel: %s" % p)
	# zonder staart over de rand is hij Miem nog niet
	waar(_beeld(Platen.ding("strandpoort", "moenier#zit")).get_height() < 40 and _beeld(Platen.ding("strandpoort", "moenier#0")).get_height() > 66, "eerst ligt zijn staart achter de rand")

## Op elke maat staat iedereen boven de balk, en is van dichtbij het hele ding in beeld.
func test_in_beeld() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		var onder: float = w._vrij_tot
		for s: String in VOORAAN + ["baba", "nabil"]:
			var p: Vector2 = w.staplek(s)
			waar(w.op_scherm(Platen.op_plek(w.plek, p.x, p.y)).y + 5.0 * maat.x / 270.0 < onder, "%s staat boven de balk op %s" % [s, maat])
		var pan := _vier(plek["steelpan"]["vak"]).expand(Vector2(188, 196)).expand(Vector2(164, 274))
		for q: Array in [["bord", _om(plek["borden"]["poort"]).grow(3.0)], ["steelpan", pan], ["steelpan", Rect2(181, 187, 1, 1).grow(20.0)], ["theepot", Rect2(205, 234, 62, 40)], ["theepot", Rect2(212, 170, 54, 30)], ["moenier", _vier(plek["moenier"]["vak"])],
			["poort", Rect2(80, 102, 78, 146)], ["nabil", w.dier("nabil").vlak()]]:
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
	w.zet_beeld("glas", "glas#vol0")
	for g: Dictionary in Platen.plek("strandpoort")["grapjes"]:
		await w.speel_grapje(g["id"])
		gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
	gelijk(w.ding("strandpoort")["naam"], "strandpoort#dicht", "de poort is nog dicht")
	ruim_op()

## Wat er in hoofdstukje 1 van verhaal 4 gebeurt (plekken/strandpoort/strandpoort.gd), en dat de reis het onthoudt.
func test_druppels_thee_en_open() -> void:
	var h := await hoofd()
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 3
	await r.begin("strandpoort", {"staplek": "speler"})
	var nu := func(id: String) -> String: return r.wereld.ding(id)["naam"]
	waar(not Strandpoort.is_open(r), "eerst is ze dicht")
	await Strandpoort.druppels(r)
	waar(str(nu.call("steelpan")).begins_with("steelpan#dans"), "drie druppels dansen boven de pan")
	gelijk([nu.call("lepel"), nu.call("emmer")], ["niets", "emmer"], "de lepel staat weer in de emmer")
	await r.wereld.toon("lepel", r.kade["valt"]["lepel"])
	gelijk([nu.call("lepel"), r.wereld.ding("lepel")["schuif"]], ["niets", Vector2.ZERO], "en kan het nog eens")
	Strandpoort.kookt(r)
	waar(str(nu.call("steelpan")).begins_with("steelpan#kookt"), "het water kookt")
	await Strandpoort.schenk(r)
	gelijk(nu.call("theepot"), "theepot#vol", "de theepot staat weer op tafel, met een vol glas ernaast")
	waar(str(nu.call("glas")).begins_with("glas#vol"), "en daar staat dat van jou")
	var keer := [0]
	await Strandpoort.open(r, func() -> void: keer[0] += 1)
	waar(Strandpoort.is_open(r) and nu.call("strandpoort") == "strandpoort#open" and nu.call("zonlicht") == "zonlicht#0", "de poort is open, en de zon valt naar binnen")
	gelijk(keer[0], 1, "een keer")
	for i in 3: gelijk(nu.call("strandparasol_%d" % i), "strandparasol_%d#open" % i, "parasol %d is open" % i)
	await Strandpoort.zucht(r)
	for i in 3: gelijk(nu.call("strandparasol_%d" % i), "strandparasol_%d#open" % i, "parasol %d staat na de zucht weer stil" % i)
	r.stop()
	ruim_op()

## Op een lange telefoon loopt de lucht naar boven door: zonder naad.
func test_de_lucht_erboven() -> void:
	var boven := Platen.beeld("strandpoort", "boven").get_image()
	var hier := Platen.beeld("strandpoort", "achter").get_image()
	gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
	var anders := 0
	for x in 270:
		var a := boven.get_pixel(x, 119)
		var b := hier.get_pixel(x, 0)
		if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.12: anders += 1
	waar(anders < 6, "rij 0 sluit eraan: %d punten springen" % anders)
