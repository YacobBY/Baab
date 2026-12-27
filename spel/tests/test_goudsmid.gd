# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## De winkel van de goudsmid: kloppen de punten in goudsmid.json met het beeld, telt een tik op precies dat wat Stip noemt, is het overal helemaal in beeld, en is Dana met de gouden bal echt Dhaal?
const DINGEN := ["toren", "glinster", "pet", "dana", "danabal", "goudbord", "losstreepje", "klok", "lepels", "knopen", "kroontje", "tafel", "lamp", "bal", "toeter", "rekje", "belletjes", "kaart", "trapje", "gat", "hoopje", "potje", "lepel", "rolbal", "krab", "watbord"]
const BEELDJES := ["goudbord", "goudbord#licht", "losstreepje", "losstreepje#wiebel0", "losstreepje#los2", "lepels#glim", "lepels#half", "lepels#om", "knopen#om", "kroontje#om", "lamp#0", "lamp#flakkert", "bal", "bal#glim", "bal#weg", "toeter#0", "toeter#zie", "belletjes", "belletjes#zwaai0",
	"kaart#dof", "kaart", "kaart#half", "kaart#licht", "trapje", "gat#0", "gat#2", "gat#open", "gat#kleed", "hoopje#0", "hoopje#neus0", "hoopje#neus1", "potje", "lepel#ligt", "rolbal#0", "rolbal#3", "krab#rust", "krab#klik0", "krab#bordje", "watbord#maa", "watbord#dhaa", "watbord#los", "watbord#heel", "watbord#licht",
	"dana#0", "dana#5", "dana#weg", "dana#kop", "dana#half", "dana#hangt", "dana#plons", "dana#vangt0", "dana#vangt5", "danabal#0", "danabal#licht0", "pet#0", "pet#1"]
const STRAKS := ["pet", "dana", "danabal", "losstreepje", "trapje", "gat", "potje", "lepel", "rolbal", "krab", "watbord"]      ## die zijn er pas als het verhaal ze neerzet
const VOORAAN := ["speler", "maatje", "tafel", "water", "stip_goudbord", "stip_kaart", "stip_dana", "stip_goudsmid", "stip_trapje", "stip_hoopje"]
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
const KAARTJES := ["ding:kaart", "ding:bal", "ding:lepels", "ding:knopen", "ding:kroontje", "ding:toeter", "ding:belletjes"]
## "Waar Stip op wijst" in VERHAAL-5.md: wat ze noemt, de platen die daarbij horen, en welke tik telt. De bril is van de goudsmid zelf.
const WIJST := {
	"Dana met de bal": [[["dana", "dana#hangt"], ["danabal", "danabal#licht0"]], ["ding:dana"]],
	"het bord van de winkel": [[["goudbord", "goudbord"], ["losstreepje", "losstreepje"]], ["ding:goudbord"]],
	"het grote kaartje": [[["kaart", "kaart#dof"], ["bal", "bal"]], KAARTJES],
	"een kaartje op de plank": [[["lepels", "lepels"], ["knopen", "knopen"], ["kroontje", "kroontje"]], KAARTJES],
	"een kaartje op de tafel": [[["toeter", "toeter#0"], ["belletjes", "belletjes"]], KAARTJES],
	"de lamp": [[["lamp", "lamp#0"]], ["ding:lamp"]],
	"het hoopje": [[["hoopje", "hoopje#neus1"]], ["ding:hoopje"]],
	"de twee stukjes": [[["watbord", "watbord#los"]], ["ding:watbord"]],
	"de krab": [[["krab", "krab#rust"]], ["ding:krab"]],
	"de krab met zijn bordje": [[["krab", "krab#bordje"]], ["ding:krab"]],
}

var plek: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/goudsmid/goudsmid.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
static func _vier(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek("goudsmid")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]
func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("goudsmid"), d["x"], d["z"], d["y"]) + Platen.ding("goudsmid", naam).schuif

## Alles wat er van dit beeldje te zien is, als punten op de plek.
func _punten(id: String, naam: String, stap := 1) -> Array[Vector2]:
	var img := _beeld(Platen.ding("goudsmid", naam))
	var hoek := _hoek(id, naam)
	var uit: Array[Vector2] = []
	for y in range(0, img.get_height(), stap): for x in range(0, img.get_width(), stap): if img.get_pixel(x, y).a > 0.5: uit.append(hoek + Vector2(x + 0.5, y + 0.5))
	return uit

func _kleur(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(Platen.ding("goudsmid", naam))
	var q := Vector2i((p - _hoek(id, naam)).floor())
	return img.get_pixelv(q) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) else Color(0, 0, 0, 0)

func _dekt(d: Node2D, p: Vector2) -> bool:
	var tex := d.lijf().texture as AtlasTexture
	var q := Vector2i((p - (d.vlak() as Rect2).position).floor())
	return Rect2i(Vector2i.ZERO, Vector2i(tex.region.size)).has_point(q) and tex.atlas.get_image().get_pixelv(Vector2i(tex.region.position) + q).a > 0.5

func _wereld(maat := MATEN[0], leeg := false) -> Scherm:
	var h := await hoofd(maat)
	var w := await h.ga("wereld", {"plek": "goudsmid", "speler": "" if leeg else "konijn", "maatje": "" if leeg else Reis.SPELERS["maatje"]})
	w.zet_vrij(maat.y - maxf(maat.y - 324.0 * maat.x / 270.0, 228.0 * maat.x / 480.0 if maat.x < 600 else 260.0))
	await beelden(3)
	return w

func test_alles_is_er() -> void:
	var p := Platen.plek("goudsmid")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("goudsmid", n), "beeldje " + n)
	for s: String in VOORAAN + ["goudsmid", "stip_krab", "stip_watbord", "stip_belletjes"]: waar(p["staan"].has(s), "staplek " + s)
	for id: String in STRAKS: waar(_beeld(Platen.ding("goudsmid", _ding(id)["beeld"][0])).get_used_rect().size == Vector2i.ZERO, id + " is er nog niet")
	for k: String in ["zee", "bord", "dana", "kaart", "goudsmid", "wat", "belletjes"]: waar(plek["zoom"].has(k), "zoom op " + k)
	for k: String in ["voetstappen", "goudenbal", "vraaguitroep"]: waar(Platen.heeft("licht13", k), "plaatje van licht " + k)
	for id: String in ["dhahaba", "dhahab", "haadhaa_dhahab", "maadhaa"]: waar(Platen.plaat("licht", str(Woorden.woord(id).get("plaatje", ""))) != null, "%s heeft zijn plaatje" % id)
	for k: String in ["rust", "0", "1", "2"]: waar(Platen.heeft("spul13", "snuit/dh_" + k), "de snuit van Dhaal " + k)
	for k: String in ["tas/spons", "tas/goudverf"]: waar(Platen.heeft("spul13", k), k)
	for k: String in ["spons", "trapje"]: for i in 4: waar(Platen.heeft("bootjes13", "boot/%s#%d" % [k, i]), "bootje met " + k)
	for g: Dictionary in p["grapjes"]: waar(Geluid.bestaat(g["geluid"]), "geluid " + g["geluid"])
	waar(ResourceLoader.exists("res://geluid/sfeer/%s.ogg" % p["geluid"]), "de laag van de plek")

## Alles waar je op tikt is groot genoeg, en ligt niet over iets anders heen.
func test_tikvlakken() -> void:
	for maat in MATEN:
		var w := await _wereld(maat, true)
		for q: Array in [["dana", "dana#hangt"], ["krab", "krab#rust"], ["watbord", "watbord#los"]]: w.zet_beeld(q[0], q[1])
		await beelden(2)
		var v: Dictionary = w.vlakken()
		for id: String in ["goudbord", "lepels", "knopen", "kroontje", "klok", "lamp", "bal", "kaart", "toeter", "belletjes", "hoopje", "dana", "krab", "watbord"]: waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
		for a: String in v:
			if a != "ding:toren" or maat.x <= 390: waar(v[a].size.x >= 48.0 and v[a].size.y >= 48.0, "%s is groot genoeg op %s: %s" % [a, maat, v[a].size])
			for b: String in v: if a < b: waar(not v[a].intersects(v[b]), "%s en %s liggen niet over elkaar op %s" % [a, b, maat])
		ruim_op()

## Elk stukje van wat Stip noemt telt, en staat helemaal in beeld, ook op een telefoon van 360 breed, met iedereen erbij en het laddertje ervoor.
func test_wat_stip_noemt() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		w._zoom.x = 1.0
		w.zet_beeld("trapje", "trapje")
		for wat: String in WIJST:
			var platen: Array = WIJST[wat][0]
			for q: Array in platen: w.zet_beeld(q[0], q[1])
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
			for q: Array in platen: if q[0] in STRAKS: w.zet_beeld(q[0], "niets")
		ruim_op()

## De goudsmid zelf: in zijn hoopje, naast zijn gat en op zijn krukje. Hij staat helemaal in beeld, niet voor het kaartje, het bordje of het potje, en een tik op zijn kop met de bril is een tik op hem (zijn kuif telt niet mee).
func test_de_goudsmid() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		w._zoom.x = 1.0
		w.zet_beeld("potje", "potje")
		for q: Array in [["goudsmid@hoopje", "goudsmid_hoopje"], ["goudsmid@zand", "goudsmid"], ["goudsmid", "goudsmid"], ["goudsmid@kruk", "goudsmid"]]:
			w.zet_beeld("hoopje", "niets")
			w.zet_dier({"id": "goudsmid", "plaat": q[0], "staplek": q[1]})
			await beelden(1)
			var d: Node2D = w.dier("goudsmid")
			var vlak: Rect2 = d.vlak()
			waar(Rect2(0, 0, maat.x, w._vrij_tot).encloses(Rect2(w.op_scherm(vlak.position), Vector2.ZERO).expand(w.op_scherm(vlak.end))), "%s staat helemaal in beeld op %s: %s" % [q[0], maat, vlak])
			var ervoor := 0
			for p: Vector2 in _punten("kaart", "kaart", 2) + _punten("watbord", "watbord#heel", 2): if _dekt(d, p): ervoor += 1
			gelijk(ervoor, 0, "%s staat niet voor het kaartje of het bordje" % q[0])
			var mis := 0
			var telt := 0
			for y in range(int(vlak.position.y + 6.0), int(vlak.position.y + 28.0), 2): for x in range(int(vlak.position.x + 6.0), int(vlak.end.x - 6.0), 2):
				var p := Vector2(x + 0.5, y + 0.5)
				if not _dekt(d, p) or w.dieren().values().any(func(a: Node2D) -> bool: return a != d and a.z_index > d.z_index and _dekt(a, p)): continue
				telt += 1
				if w._wat(w.op_scherm(p)) != "dier:goudsmid": mis += 1
			waar(telt > 60 and mis == 0, "%s: een tik op zijn kop en zijn bril telt op %s: %d van de %d mis" % [q[0], maat, mis, telt])
		ruim_op()

## Op elke staplek vooraan past iemand, en er staat nooit iemand voor een bord, voor Dana of voor het gat.
func test_staplekken() -> void:
	var w := await _wereld()
	var bezet := [_om(plek["borden"]["winkel"]), _om(plek["borden"]["kaart2"]), _om(plek["borden"]["wat"]), _vier(plek["dana"]["vak"]), Rect2(208, 242, 40, 46)]
	for naam: String in VOORAAN:
		var wie := "maatje" if naam == "maatje" or naam.begins_with("stip_") else "speler"
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		w.zet_dier({"id": "proef", "plaat": "konijn" if wie == "speler" else Reis.SPELERS["maatje"], "staplek": naam})
		await beelden(1)
		var d: Node2D = w.dier("proef")
		waar(w.bedekt(d.voet()) < 0.15, "%s: achter een ding (%.2f)" % [naam, w.bedekt(d.voet())])
		for vak: Rect2 in bezet:
			var n := 0
			for y in range(int(vak.position.y), int(vak.end.y), 2): for x in range(int(vak.position.x), int(vak.end.x), 2): if _dekt(d, Vector2(x + 0.5, y + 0.5)): n += 4
			gelijk(n, 0, "%s staat niet voor %s" % [naam, vak])
		w.haal_weg("proef")
	for naam: String in ["tafel", "water", "speler"]: waar(await w.loop("speler", naam), naam + " is te belopen")
	ruim_op()

## Het hout is leeg, donker en een kleur, precies waar goudsmid.json zegt dat de letters komen; en elk woord past erop, op minstens lettermaat 22.
func test_borden() -> void:
	for q: Array in [["winkel", "goudbord", "goudbord"], ["winkel", "goudbord", "goudbord#licht"], ["kaart", "kaart", "kaart"], ["kaart2", "kaart", "kaart"], ["kaart2", "kaart", "kaart#licht"], ["maa", "watbord", "watbord#heel"], ["wat", "watbord", "watbord#licht"]]:
		var vak := _om(plek["borden"][q[0]]).grow(-0.5)
		var kleuren := {}
		for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[_kleur(q[1], q[2], Vector2(x, y))] = kleuren.get(_kleur(q[1], q[2], Vector2(x, y)), 0) + 1
		var meest: Color = kleuren.keys().reduce(func(a: Color, b: Color) -> Color: return a if kleuren[a] >= kleuren[b] else b)
		waar(meest.get_luminance() < 0.4 and meest.a == 1.0, q[2] + " is donker")
		if q[1] != "watbord": gelijk(kleuren.size(), 1, "kleuren op het lege " + q[2])      # daar loopt de scheur nog
	for q: Array in [["winkel", "dhahaba"], ["winkel", "dhahab"], ["kaart", "haadhaa"], ["kaart2", "haadhaa_dhahab"], ["wat", "maadhaa"]]:
		var b: Dictionary = plek["borden"][q[0]]
		var o := Opschrift.maak(q[1], b)
		waar(o._hoe()["maat"] >= 22, "%s is groot genoeg om te lezen: %s" % [q[1], o._hoe()])
		for p in o.lichtjes(): waar(_om(b).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [q[1], p])
		o.free()
		gelijk(b["heel"], true, "en ook de bovenste rij van een teken staat erop")

## Van dichtbij, op het grote bord van een telefoon van 360 breed: twee woorden mogen niet onder de 60 komen (ONTWERP.md, hoofdstuk 3). Haadhaa dhahab is het breedste bord van het spel.
func test_twee_woorden_van_dichtbij() -> void:
	for maat: Vector2i in [MATEN[0], MATEN[1]]:
		var h := await hoofd(maat)
		var b := Bord.new()
		b.size = Regie.maten(Vector2(maat))["bord"]
		h.add_child(b)
		b.zet("haadhaa_dhahab", ["goud", "goud", "goud", "goud", "goud", "goud"])
		await beelden(2)
		waar(b._maat * Bord.PX >= 60.0, "haadhaa dhahab is groot genoeg op %s: %.1f" % [maat, b._maat * Bord.PX])
		ruim_op()

## Het losse streepje hangt boven Baa, de laatste letter, op het hout. Zonder dat staat er *goud*.
func test_het_losse_streepje() -> void:
	var o := Opschrift.maak("dhahab", plek["borden"]["winkel"])
	var p := _punten("losstreepje", "losstreepje")
	var m: Vector2 = p.reduce(func(a: Vector2, b: Vector2) -> Vector2: return a + b) / p.size()
	waar(absf(m.x - o.midden(2).x) < 9.0 and m.y < o.midden(2).y - 6.0, "het hangt boven Baa: %s bij %s" % [m, o.midden(2)])
	waar(p.all(func(q: Vector2) -> bool: return _om(plek["borden"]["winkel"]).has_point(q)), "en helemaal op het hout")
	o.free()

## Leg de letter over haar rug: elk punt midden op zijn lijn ligt op Dana. En de gouden bal hangt waar het lichtje van Dhaal komt.
func test_dana_is_dhaal() -> void:
	var vak := _vier(plek["dana"]["vak"])
	var lijn: PackedVector2Array = Schrijver.romp("dhaal_los")[0]
	var doos := Schrijver.kader([lijn]).grow(LetterFiguur.DIK)
	var op := func(u: Vector2) -> Vector2: return vak.position + (u - doos.position) / doos.size * vak.size
	var raak := 0
	for u in lijn: if _kleur("dana", "dana#hangt", op.call(u)).a == 1.0: raak += 1
	waar(float(raak) / lijn.size() > 0.97, "Dana heeft de vorm van Daal (%d van %d punten)" % [raak, lijn.size()])
	var licht: Vector2 = op.call(Schrijver.puntjes("dhaal_los")[0])
	var bal := _punten("danabal", "danabal#0")
	var m: Vector2 = bal.reduce(func(a: Vector2, b: Vector2) -> Vector2: return a + b) / bal.size()
	waar(m.distance_to(licht) < 3.0 and m.distance_to(_v(plek["dana"]["lichtje"])) < 2.0, "de bal hangt waar het lichtje komt: %s en %s" % [m, licht])
	waar(bal.all(func(q: Vector2) -> bool: return _kleur("dana", "dana#hangt", q).a == 0.0), "en hij raakt haar niet")

## Op elke maat staat iedereen boven de balk, en is van dichtbij het hele ding in beeld.
func test_in_beeld() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		var onder: float = w._vrij_tot
		for s: String in VOORAAN + ["goudsmid"]:
			var p: Vector2 = w.staplek(s)
			waar(w.op_scherm(Platen.op_plek(w.plek, p.x, p.y)).y + 5.0 * maat.x / 270.0 < onder, "%s staat boven de balk op %s" % [s, maat])
		for q: Array in [["bord", _om(plek["borden"]["winkel"]).grow(5.0)], ["kaart", _om(plek["borden"]["kaart2"]).grow(3.0)], ["kaart", Rect2(136, 194, 26, 28)], ["kaart", Rect2(214, 248, 30, 22)], ["wat", _om(plek["borden"]["wat"]).grow(4.0)], ["goudsmid", Rect2(204, 242, 48, 56)],
				["dana", _vier(plek["dana"]["vak"]).merge(Rect2(35, 139, 16, 16))], ["dana", Rect2(8, 155, 66, 58)], ["belletjes", Rect2(203, 183, 66, 38)], ["zee", Rect2(36, 152, 32, 48)], ["zee", Rect2(12, 106, 20, 28)]]:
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
	for q: Array in [["dana", "dana#weg"], ["krab", "krab#rust"], ["watbord", "watbord#heel"]]: w.zet_beeld(q[0], q[1])
	for g: Dictionary in Platen.plek("goudsmid")["grapjes"]:
		await w.speel_grapje(g["id"])
		gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
	ruim_op()

## Wat er in hoofdstukje 3 van verhaal 5 gebeurt (plekken/goudsmid/goudsmid.gd), en dat de reis het onthoudt.
func test_het_hele_verhaal() -> void:
	var h := await hoofd()
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 3
	await r.begin("goudsmid", {"staplek": "speler"})
	var nu := func(id: String) -> String: return r.wereld.ding(id)["naam"]
	var ver := r.zet_bootje("djiem", "trapje", 1, false)
	var dichtbij := r.zet_bootje("chaa", "spons", 0, false)
	waar(ver.maat < 0.5 and dichtbij.maat > 0.6, "het ene bootje is dichtbij, het andere heel ver weg")
	Goudsmidwinkel.streepje(r)
	gelijk(nu.call("losstreepje"), "losstreepje", "het streepje hangt er")
	await Goudsmidwinkel.lepel_valt(r)
	gelijk(nu.call("lepel"), "lepel#ligt", "de lepel ligt op de grond")
	Goudsmidwinkel.ladder(r)
	await Goudsmidwinkel.bal_valt(r)
	gelijk([nu.call("bal"), nu.call("trapje")], ["bal#weg", "trapje"], "de bal is van de tafel, en het laddertje staat er")
	await Goudsmidwinkel.dana_komt(r)
	await Goudsmidwinkel.bal_erboven(r)
	waar(nu.call("dana") == "dana#hangt" and str(nu.call("danabal")).begins_with("danabal#licht"), "Dana hangt boven het water, en de bal geeft licht")
	Goudsmidwinkel.bal_weg(r)
	await Goudsmidwinkel.dana_valt(r)
	await Goudsmidwinkel.bal_terug(r)
	gelijk([nu.call("dana"), nu.call("danabal"), nu.call("bal")], ["dana#weg", "niets", "bal"], "de bal ligt weer op de tafel")
	await Goudsmidwinkel.neus(r)
	await Goudsmidwinkel.neus_weg(r)
	gelijk(nu.call("hoopje"), "hoopje#0", "de neus is weer weg")
	await Goudsmidwinkel.veeg(r)
	gelijk(nu.call("losstreepje"), "niets", "het streepje is weg")
	await Goudsmidwinkel.glimt(r)
	gelijk([nu.call("lepels"), nu.call("toeter")], ["lepels", "toeter#0"], "alles staat na het glimmen weer gewoon")
	await Goudsmidwinkel.langs(r)
	waar(r.wereld.dier("goudsmid") != null and nu.call("hoopje") == "niets", "de goudsmid komt langs in zijn hoopje")
	await Goudsmidwinkel.weg(r)
	waar(r.wereld.dier("goudsmid") == null and nu.call("hoopje") == "hoopje#0", "en is weer weg")
	var keer := [0]
	await Goudsmidwinkel.komt_op(r)
	gelijk([nu.call("gat"), nu.call("hoopje"), r.wereld.dier("goudsmid") != null], ["gat#open", "niets", true], "daar is het gat, en daar is hij")
	await Goudsmidwinkel.draai(r, "kaart", func() -> void: keer[0] += 1)
	gelijk([nu.call("kaart"), keer[0]], ["kaart", 1], "het kaartje is omgedraaid")
	await Goudsmidwinkel.krab_komt(r)
	gelijk(nu.call("watbord"), "watbord#maa", "de helft van de krab")
	Goudsmidwinkel.andere_helft(r)
	await Goudsmidwinkel.klik(r)
	gelijk(nu.call("watbord"), "watbord#heel", "en ze passen")
	Goudsmidwinkel.schoon(r)
	await Goudsmidwinkel.dicht(r)
	gelijk([nu.call("gat"), r.wereld.dier("goudsmid") != null], ["gat#kleed", true], "hij blijft thuis")
	await Goudsmidwinkel.voor_dana(r)
	gelijk([nu.call("bal"), nu.call("dana")], ["bal#weg", "dana#weg"], "de bal is van Dana")
	await Goudsmidwinkel.pet(r)
	for id: String in ["goudsmid/gat", "goudsmid/bal", "goudsmid/watbord", "goudsmid/lepel"]: waar(r.reis.beelden.has(id), "de reis onthoudt " + id)
	r.stop()
	ruim_op()

## Op een lange telefoon loopt de lucht naar boven door: zonder naad.
func test_de_lucht_erboven() -> void:
	var boven := Platen.beeld("goudsmid", "boven").get_image()
	var hier := Platen.beeld("goudsmid", "achter").get_image()
	gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
	var anders := 0
	for x in 270:
		var a := boven.get_pixel(x, 119)
		var b := hier.get_pixel(x, 0)
		if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.12: anders += 1
	waar(anders < 6, "rij 0 sluit eraan: %d punten springen" % anders)

## De drie belletjes van het luiden hangen aan het rekje: die van de plek zijn dan weg, de plankjes met de letters raken elkaar niet en vallen niet over de letters op het grote kaartje, en elk touwtje pak je los.
func test_de_drie_belletjes() -> void:
	var luid: Array = plek["luiden"]["bellen"]
	for i in luid.size():
		var x: float = luid[i]["touw"][0]
		waar(x - 13.0 >= _om(plek["borden"]["kaart2"]).end.x - 2.0 and x + 13.0 <= 270.0, "plankje %d ligt naast de letters, en in beeld" % i)
		if i > 0: waar(x - luid[i - 1]["touw"][0] >= 25.0, "plankje %d raakt zijn buur niet" % i)
	for maat in MATEN:
		var h := await hoofd(maat)
		var r: Regie = load("res://kern/regie.gd").new()
		h.regie = r
		h.add_child(r)
		r.nummer = 23
		Staat.begin_van(23)
		await r.begin("goudsmid", {"staplek": "speler"})
		Goudsmidwinkel.luidt(r)
		await beelden(2)
		waar(not r.wereld.vlakken().has("ding:belletjes"), "die van de plek zijn weg")
		var s: LuidSpel = r.bel().spel
		for i in 3: gelijk(s.welke(Vector2(luid[i]["touw"][0], luid[i]["touw"][2] + 10.0)), i, "touwtje %d op %s" % [i, maat])
		r.stop()
		ruim_op()
