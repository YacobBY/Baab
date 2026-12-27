# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## Het strand: kloppen de punten in strand.json met het beeld, telt een tik op precies dat wat Stip noemt, is het overal helemaal in beeld, en is de ingang van de hut echt de letter Haa?
const DINGEN := ["glinster", "toren", "dana", "dana_ver", "branding", "hokje_hij", "hokje_zij", "hokjesbord", "hut", "waslijn", "wasbord", "hutbord", "krab"]
const BEELDJES := ["toren#schildpad", "toren#0", "toren#licht", "dana#0", "dana#5", "dana_ver#0", "dana_ver#5", "hokje_hij#dicht", "hokje_hij#poten0", "hokje_hij#poten1", "hokje_hij#kier", "hokje_hij#half", "hokje_hij#open", "hokje_zij#dicht", "hokje_zij#poten0", "hokje_zij#open", "hokjesbord", "hokjesbord#licht", "hokjesbord#draai1", "hokjesbord#draai3",
	"hut#0", "hut#puf0", "hut#puf1", "hut#ogen", "hut#ogen_dicht", "hut#valt0", "hut#valt1", "hut#om", "hut#om_wiebel0", "hut#om_wiebel1", "waslijn#leeg", "waslijn#vol0", "waslijn#vol3", "waslijn#zonder0", "waslijn#zonder3", "wasbord", "wasbord#licht", "hutbord", "hutbord#licht", "krab#rust", "krab#op2",
	"was/schort", "was/strik", "was/sokken", "was/zwembroek", "was/badpak"]
const STAAN := ["speler", "maatje", "hut", "hokjes", "waslijn", "zee", "rana_hut", "rana", "baba", "baba_hokje", "rana_hokje", "baba_zee", "rana_zee", "baba_droog", "baba_voor", "stip_hut", "stip_hutbord", "stip_hokjes", "stip_hokje_hij", "stip_hokje_zij", "stip_hokjesbord", "stip_waslijn", "stip_wasbord", "stip_zee", "stip_toren"]
const VOORAAN := ["speler", "maatje", "hut", "hokjes", "stip_hut", "stip_hokjes", "stip_waslijn", "stip_zee", "stip_toren"]
const BORDEN := {"hokjes": "hokjesbord", "hokje_hij": "hokje_hij", "hokje_zij": "hokje_zij", "waslijn": "wasbord", "hut": "hutbord"}
const WOORDEN := {"hokjes": ["man_hoewa", "hoewa_hirr"], "hokje_hij": ["hoewa"], "hokje_zij": ["hieja"], "waslijn": ["thiejaab"], "hut": ["anaa_hoenaa"]}
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
## "Waar Stip op wijst" in VERHAAL-4.md: wat ze noemt, de platen die daarbij horen, en welke tik telt. (De wasmand ligt op een bootje: test_de_bootjes.)
const WIJST := {
	"de hut": [[["hut", "hut#0"], ["hutbord", "hutbord"]], ["ding:hut", "ding:hutbord"]],
	"de hut die puft": [[["hut", "hut#puf1"]], ["ding:hut"]],
	"het blauwe hokje": [[["hokje_hij", "hokje_hij#poten0"]], ["ding:hokje_hij", "ding:hokjesbord"]],
	"het gele hokje": [[["hokje_zij", "hokje_zij#poten1"]], ["ding:hokje_zij", "ding:hokjesbord"]],
	"het bord boven de hokjes": [[["hokjesbord", "hokjesbord"]], ["ding:hokjesbord", "ding:hokje_hij", "ding:hokje_zij"]],      # zijn pen staat tussen de dakjes
	"de waslijn": [[["waslijn", "waslijn#vol0"], ["wasbord", "wasbord"]], ["ding:waslijn", "ding:wasbord"]],
	"de handdoeken": [[["hut", "hut#om"]], ["ding:hut"]],
}

var plek: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/strand/strand.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
static func _vier(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek("strand")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("strand"), d["x"], d["z"], d["y"]) + Platen.ding("strand", naam).schuif

## Alles wat er van dit beeldje te zien is, als punten op de plek.
func _punten(id: String, naam: String, stap := 1) -> Array[Vector2]:
	var img := _beeld(Platen.ding("strand", naam))
	var hoek := _hoek(id, naam)
	var uit: Array[Vector2] = []
	for y in range(0, img.get_height(), stap): for x in range(0, img.get_width(), stap): if img.get_pixel(x, y).a > 0.5: uit.append(hoek + Vector2(x + 0.5, y + 0.5))
	return uit

func _kleur(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(Platen.ding("strand", naam))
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

## De plek zoals het verhaal hem heeft: jij en Stip vooraan, en verder niemand.
func _wereld(maat := MATEN[0], leeg := false) -> Scherm:
	var h := await hoofd(maat)
	var w := await h.ga("wereld", {"plek": "strand", "speler": "" if leeg else "konijn", "maatje": "" if leeg else Reis.SPELERS["maatje"]})
	w.zet_vrij(maat.y - maxf(maat.y - 324.0 * maat.x / 270.0, 228.0 * maat.x / 480.0 if maat.x < 600 else 260.0))
	await beelden(3)
	return w

func test_alles_is_er() -> void:
	var p := Platen.plek("strand")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("strand", n), "beeldje " + n)
	for s: String in STAAN: waar(p["staan"].has(s), "staplek " + s)
	for k: String in ["zee", "waslijn", "hut", "hutbord", "hokjesbord", "hokjes", "hokje_hij", "hokje_zij", "toren", "teen"]: waar(plek["zoom"].has(k), "zoom op " + k)
	for k: String in ["kleren", "hand", "hij", "zij", "kater", "golfje"]: waar(Platen.heeft("licht", k), "plaatje van licht " + k)
	for l: String in ["parasol", "parasol_open", "wasmand", "wasmand_leeg"]: for i in 4: waar(Platen.heeft("bootjes", "boot/%s#%d" % [l, i]), "bootje met " + l)
	for h: String in ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "schrikA", "wijs", "zit"]:
		for wie: String in ["baba@zwem", "baba@nat", "rana@zwem"]: waar(Platen.heeft("dieren", "%s/%s/0" % [wie, h]), "%s kan %s" % [wie, h])
	for h: String in ["teen", "dicht"]: waar(Platen.heeft("dieren", "baba@zwem/%s/0" % h), "Baba met zijn teen in het water: " + h)

func test_tikvlakken() -> void:
	for maat in MATEN:
		var w := await _wereld(maat, true)
		var v: Dictionary = w.vlakken()
		for id: String in ["hut", "hutbord", "hokje_hij", "hokje_zij", "hokjesbord", "waslijn", "wasbord", "krab", "toren"]: waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
		for a: String in v:
			if a != "ding:toren" or maat.x <= 390: waar(v[a].size.x >= 47.9 and v[a].size.y >= 47.9, "%s is groot genoeg op %s: %s" % [a, maat, v[a].size])
			for b: String in v: if a < b and not b.begins_with("uitgang:") and not a.begins_with("uitgang:"): waar(not v[a].grow(-1.0).intersects(v[b].grow(-1.0)), "%s en %s liggen niet over elkaar op %s" % [a, b, maat])
		ruim_op()

## Elk stukje van wat Stip noemt telt: de donkere ingang, het bord ernaast, de poten onder het deurtje, de sokken aan de lijn. En het staat helemaal in beeld, ook op een telefoon van 360 breed.
func test_wat_stip_noemt() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		w._zoom.x = 1.0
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
			for id: String in ["hut", "waslijn"]: w.zet_beeld(id, id + ("#0" if id == "hut" else "#leeg"))
		ruim_op()

## De bootjes wachten op zee, voor niets anders langs, en komen aan weerskanten van de hut te liggen. De mand is groot genoeg voor een vinger, met het bootje erbij, en Zayn past op zijn rand.
func test_de_bootjes() -> void:
	var w := await _wereld()
	for rij: String in ["wacht", "lig"]:
		var zeilen: Array[Rect2] = []
		for i in 2:
			var b := Bootje.maak(["sjien", "zaaj"][i], plek["boot"])
			b.lading = ["parasol_open", "wasmand"][i]
			b.doek = false
			b.wakker = true
			b.position = _v(plek["boot"][rij][i])
			w.toneel().add_child(b)
			await beelden(1)
			var v := b.vlak()
			waar(Rect2(0, 84, 270, 232).encloses(Rect2(b.zeil() - b.zeil_maat() / 2.0, b.zeil_maat())), "%s: het zeil van %s is ook op een tablet in beeld" % [rij, b.letter])
			waar(v.size.x * 4.0 / 3.0 >= 48.0 and v.size.y * 4.0 / 3.0 >= 48.0, "%s: een vinger past op het bootje van %s: %s" % [rij, b.letter, v.size])
			var zeil := Rect2(b.zeil() - b.zeil_maat() / 2.0, b.zeil_maat())
			for id: String in ["hokje_zij", "hokjesbord", "wasbord", "hut"]: gelijk(_punten(id, w.ding(id)["naam"], 2).filter(func(p: Vector2) -> bool: return zeil.has_point(p)).size(), 0, "%s: %s zit niet voor de letter op het zeil van %s" % [rij, id, b.letter])
			zeilen.append(zeil)
			b.queue_free()
		waar(not zeilen[0].grow(1.0).intersects(zeilen[1]), "de zeilen hangen niet over elkaar")
	for i in 2: gelijk([plek["boot"]["vaart"][i][0], plek["boot"]["vaart"][i][-1]], [plek["boot"]["wacht"][i], plek["boot"]["lig"][i]], "bootje %d vaart van de een naar de ander" % i)
	ruim_op()

## Op elke staplek past iemand, en is hij te belopen: ook naar de zee, tussen de hokjes en de hut door. Vooraan staat niemand voor een bord, een deurtje of de ingang.
func test_staplekken() -> void:
	var w := await _wereld()
	w.zet_beeld("hut", "hut#om")
	var bezet: Array = plek["borden"].values().map(_om) + [_vier(plek["hut"]["vak"]), Rect2(10, 186, 38, 64), Rect2(62, 186, 38, 64)]
	for naam: String in VOORAAN:
		var wie := "maatje" if naam == "maatje" or naam.begins_with("stip_") else "speler"
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		w.zet_dier({"id": "proef", "plaat": "konijn" if wie == "speler" else Reis.SPELERS["maatje"], "staplek": naam})
		await beelden(1)
		for vak: Rect2 in bezet: waar(_ervoor(w.dier("proef"), vak) <= 24, "%s staat niet voor %s: %d" % [naam, vak, _ervoor(w.dier("proef"), vak)])
		w.haal_weg("proef")
	for naam: String in ["hokjes", "baba_droog", "baba_zee", "rana_zee", "hut", "speler"]: waar(await w.loop("speler", naam), naam + " is te belopen")
	ruim_op()

## Baba en Rana passen in hun open deurtje, en hun naam hangt er nog boven. Aan zee staan ze voor het water, en zit er niets voor hun gezicht.
func test_baba_en_rana() -> void:
	var w := await _wereld()
	w.zet_beeld("hut", "hut#om")
	for q: Array in [["baba", "baba@zwem", "hij"], ["rana", "rana@zwem", "zij"]]:
		w.zet_beeld("hokje_" + q[2], "hokje_%s#open" % q[2])
		w.zet_dier({"id": q[0], "plaat": q[1], "staplek": q[0] + "_hokje"})
		await beelden(2)
		gelijk(_ervoor(w.dier(q[0]), _om(plek["borden"]["hokje_" + q[2]])), 0, "%s staat niet voor zijn bordje" % q[0])
		waar(w.bedekt(w.dier(q[0]).voet()) < 0.05, "%s is helemaal te zien" % q[0])
		w.haal_weg(q[0])
		w.zet_dier({"id": q[0], "plaat": q[1], "staplek": q[0] + "_zee"})
		await beelden(2)
		var voet: Vector2 = w.dier(q[0]).voet()
		waar(voet.y > 188.0 and voet.y < 206.0, "%s staat aan de rand van het water" % q[0])
		waar(w.bedekt(voet) < 0.05, "de omgevallen hut zit niet voor %s: %.2f" % [q[0], w.bedekt(voet)])
	# Dana springt tussen hen in: van haar sprong is er bijna niets weg, ook niet achter een bootje
	w.zet_beeld("dana", "dana#2")
	for i in 2:
		var b := Bootje.maak(["sjien", "zaaj"][i], plek["boot"])
		b.position = _v(plek["boot"]["lig"][i])
		b.z_index = w.laag(b.position) - 1
		w.toneel().add_child(b)
		waar(b.z_index < w.ding("dana")["s"].z_index, "Dana springt voor het bootje van %s langs" % b.letter)
	var haar := _punten("dana", "dana#2", 2)
	var weg := haar.filter(func(p: Vector2) -> bool: return w.dieren().values().any(func(d: Node2D) -> bool: return d.z_index > w.ding("dana")["s"].z_index and _dekt(d, p))).size()
	waar(weg < haar.size() * 0.12, "je ziet Dana: %d van de %d punten zit iemand voor" % [weg, haar.size()])
	# en springt Rana uit de hut, dan staat jouw konijn niet voor haar gezicht
	w.zet_dier({"id": "rana", "plaat": "rana", "staplek": "rana_hut"})
	await beelden(2)
	var kop := Rect2(w.dier("rana").vlak().position, Vector2(w.dier("rana").vlak().size.x, 26))
	for id: String in ["speler", "maatje"]: gelijk(_ervoor(w.dier(id), kop), 0, "%s staat niet voor Rana" % id)
	w.zet_dier({"id": "rana", "plaat": "rana@zwem", "staplek": "rana_zee"})
	await beelden(2)
	waar(not w.dier("baba").vlak().grow(-4.0).intersects(w.dier("rana").vlak().grow(-4.0)), "en ze staan naast elkaar")
	ruim_op()

## Het hout binnen de lijst is leeg, donker en een kleur, precies waar strand.json zegt dat de letters komen; en elk woord past erop, groot genoeg om te lezen.
func test_borden() -> void:
	for b: String in BORDEN:
		for licht: String in ["", "#licht"] if not b.begins_with("hokje_") else ["#dicht", "#open", "#poten0"]:
			var vak := _om(plek["borden"][b]).grow(-0.5)
			var kleuren := {}
			for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[_kleur(BORDEN[b], BORDEN[b] + licht, Vector2(x, y))] = true
			gelijk(kleuren.size(), 1, "kleuren op het lege bord %s%s" % [b, licht])
			waar(kleuren.keys()[0].get_luminance() < 0.4 and kleuren.keys()[0].a == 1.0, b + " is donker")
		for woord: String in WOORDEN[b]:
			waar(not Woorden.woord(woord).is_empty(), "%s staat in de woorden" % woord)
			waar(int(Opschrift._past(woord, plek["borden"][b]["breed"], plek["borden"][b]["hoog"])["maat"]) >= 20, "%s is te lezen op %s" % [woord, b])
			var o := Opschrift.maak(woord, plek["borden"][b])
			for p in o.lichtjes(): waar(_om(plek["borden"][b]).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [woord, p])
			o.free()

## Leg Haa over de hut: elk punt midden op zijn lijn ligt op de gerolde zoom om de ingang, en erbinnen is het donker.
func test_de_ingang_is_haa() -> void:
	gelijk(Strand.HAA, "hut", "het ding dat Haa is")
	var vak := _vier(plek[Strand.HAA]["vak"])
	var lijn: PackedVector2Array = Schrijver.romp("haa_los")[0]
	var doos := Schrijver.kader([lijn]).grow(LetterFiguur.DIK)
	var op := func(u: Vector2) -> Vector2: return vak.position + (u - doos.position) / doos.size * vak.size
	var zoom := 0
	for u in lijn: if _kleur("hut", "hut#0", op.call(u)).get_luminance() > 0.35: zoom += 1
	waar(float(zoom) / lijn.size() > 0.95, "de zoom loopt langs de lijn die het kind schrijft: %d van de %d punten" % [zoom, lijn.size()])
	waar(_kleur("hut", "hut#0", op.call(doos.get_center())).get_luminance() < 0.2, "en erbinnen is het donker")
	var f := LetterFiguur.maak("haa", float(plek["hut"]["hoog"]))
	waar(absf(f.vlak().size.x / f.vlak().size.y - vak.size.x / vak.size.y) < 0.05, "het vak heeft de vorm van de letter")
	var zweeft := Rect2(_v(plek["hut"]["letter"]) + f.ruimte().position / LetterFiguur.PX, f.ruimte().size / LetterFiguur.PX)
	for b: String in BORDEN: waar(not zweeft.intersects(_om(plek["borden"][b])), "hij zweeft niet voor het bord %s: %s" % [b, zweeft])
	waar(zweeft.position.y > 86.0, "en is op een tablet helemaal in beeld")
	f.free()

## Van dichtbij is op elke maat het hele ding in beeld, boven de balk.
func test_van_dichtbij() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		var onder: float = w._vrij_tot
		for q: Array in [["hut", Rect2(112, 164, 86, 98)], ["hutbord", _om(plek["borden"]["hut"]).grow(4.0)], ["hokjesbord", _om(plek["borden"]["hokjes"]).grow(5.0)], ["hokje_hij", Rect2(5, 152, 48, 99)], ["hokje_zij", Rect2(55, 152, 48, 100)], ["hokjes", Rect2(4, 104, 100, 148)],
			["waslijn", Rect2(204, 114, 62, 78)], ["toren", Rect2(104, 66, 24, 58)], ["teen", Rect2(120, 138, 80, 62)], ["zee", Rect2(126, 96, 74, 60)]]:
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
	for g: Dictionary in Platen.plek("strand")["grapjes"]:
		await w.speel_grapje(g["id"])
		gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
	gelijk([w.ding("hut")["naam"], w.ding("dana_ver")["naam"], w.ding("krab")["naam"]], ["hut#0", "niets", "krab#rust"], "alles staat weer zoals het stond")
	ruim_op()

func _regie() -> Regie:
	var h := await hoofd()
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 3
	await r.begin("strand", {"staplek": "speler"})
	return r

## Wat er in hoofdstukje 4 van verhaal 4 gebeurt (plekken/strand/strand.gd), en dat de reis het onthoudt.
func test_het_hele_middagje() -> void:
	var r := await _regie()
	var nu := func(id: String) -> String: return r.wereld.ding(id)["naam"]
	var s := r.zet_bootje("sjien", "parasol", 0, false)
	Strand.klapt_open(r, s)
	gelijk(s.lading, "parasol_open", "de parasol klapt open")
	r.reis.haven.binnen["strand/zaaj"] = {"nr": 1, "lading": "wasmand"}
	var b := r.zet_bootje("zaaj", "wasmand", 1, false)
	var bij := Strand.zayn(r, b)
	for q: Vector2 in [b.position, b.position + Vector2(-20, 30), b.position]:
		b.position = q
		bij._process(0.1)
		waar(b.vlak().has_point(bij.plek()) and bij.z_index > b.z_index, "Zayn zit op de wasmand, en vaart mee: %s in %s" % [bij.plek(), b.vlak()])
	bij.hangt(Vector2(100, 100))
	b.position += Vector2(5, 0)
	bij._process(0.1)
	gelijk(bij.plek(), Vector2(100, 100), "vliegt hij op, dan vaart hij niet meer mee")
	b.position -= Vector2(5, 0)
	bij.free()
	await Strand.was_vliegt(r, b)
	waar(str(nu.call("waslijn")).begins_with("waslijn#vol"), "alles hangt aan de lijn")
	gelijk([b.lading, r.reis.haven.binnen["strand/zaaj"]["lading"]], ["wasmand_leeg", "wasmand_leeg"], "en de mand is leeg, ook als het kind terugkomt")
	for wat: String in Strand.EERST: waar(plek["was"].has(wat) and absf(_v(plek["was"][wat]).y - 121.0) < 4.0, "%s hangt op de lijn" % wat)
	Strand.puft(r)
	waar(str(nu.call("hut")).begins_with("hut#puf"), "de hut puft")
	Strand.ogen(r)
	gelijk(nu.call("hut"), "hut#ogen", "twee ogen in het donker")
	var keer := [0]
	await Strand.hut_valt(r, func() -> void: keer[0] += 1)
	waar(Strand.is_om(r) and keer[0] == 1, "de hut ligt om, en Rana sprong een keer")
	await Strand.hut_wiebelt(r)
	waar(Strand.is_om(r), "ze ligt nog om")
	await Strand.omkleden(r)
	waar(str(nu.call("waslijn")).begins_with("waslijn#zonder"), "het badpak en de zwembroek zijn weg")
	for wie: String in ["hij", "zij"]:
		waar(str(nu.call("hokje_" + wie)).begins_with("hokje_%s#poten" % wie), "je ziet poten onder het deurtje van " + wie)
		await Strand.deurtje(r, wie)
		gelijk(nu.call("hokje_" + wie), "hokje_%s#open" % wie, "en het vliegt open")
	r.opschrift("hokjes", "man_hoewa", "alles")
	await Strand.draai(r, func() -> void: r.opschrift("hokjes", "hoewa_hirr"))
	gelijk([nu.call("hokjesbord"), r._opschriften["hokjes"].woord, r._opschriften["hokjes"].visible], ["hokjesbord", "hoewa_hirr", true], "het bord is om, met de andere woorden erop")
	Strand.spetter(r)
	await Strand.dana(r)
	gelijk(nu.call("dana"), "niets", "Dana is weer onder water")
	Strand.lichtje(r)
	gelijk(nu.call("toren"), "toren#licht", "het lichtje brandt")
	r.stop()
	ruim_op()

## Op een lange telefoon loopt de lucht naar boven door: zonder naad.
func test_de_lucht_erboven() -> void:
	var boven := Platen.beeld("strand", "boven").get_image()
	var hier := Platen.beeld("strand", "achter").get_image()
	gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
	var anders := 0
	for x in 270:
		var a := boven.get_pixel(x, 119)
		var b := hier.get_pixel(x, 0)
		if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.12: anders += 1
	waar(anders < 6, "rij 0 sluit eraan: %d punten springen" % anders)
