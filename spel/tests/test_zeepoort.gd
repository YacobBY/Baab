# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## De zeepoort: kloppen de punten in zeepoort.json met het beeld, telt een tik op precies dat wat Stip noemt, is het overal helemaal in beeld, en is de koperen haak echt de diepe Haa?
const DINGEN := ["glinster", "toren", "zwerm", "zeepoort", "boot", "haak", "adem", "poortbord", "zonlicht", "plas", "kar", "honingpot", "dadel", "moenier", "schelpen", "krukje", "theeglas", "schaduw"]
const BEELDJES := ["zeepoort#dicht", "zeepoort#rammel0", "zeepoort#rammel1", "zeepoort#kier", "zeepoort#half", "zeepoort#open", "zeepoort#leeg", "poortbord", "poortbord#licht", "haak#dof", "haak#glimt", "haak#blinkt", "haak#los0", "haak#los1", "adem#klein", "adem#midden", "adem#groot",
	"plas#0", "plas#3", "plas#golf0", "plas#golf3", "boot#boot", "boot#hijs0", "boot#hijs1", "boot#zeil", "boot#licht", "kar#leeg", "kar#palm", "kar#schud", "kar#palm2", "kar#schud2", "honingpot#dicht", "honingpot#wip0", "honingpot#wip1", "honingpot#open", "honingpot#vol", "honingpot#licht",
	"honingpot#openlicht", "honingpot#vollicht", "theeglas#vol0", "theeglas#vol1", "theeglas#leeg", "theeglas#parel", "toren#schildpad", "toren#zwaait0", "toren#zwaait1", "schelpen", "schelpen#wip", "moenier#0", "moenier#kijkt", "dadel#0", "schaduw#0", "zonlicht#0"]
const STRAKS := ["zonlicht", "boot", "adem", "honingpot", "dadel", "moenier", "schelpen", "schaduw"]      ## die zijn er pas als het verhaal ze neerzet
const VOORAAN := ["speler", "maatje", "poort", "pot", "schelpen", "stip_zeepoort", "stip_haak", "stip_poortbord", "stip_theeglas", "stip_honingpot", "stip_kar", "stip_boot", "stip_schelpen", "stip_toren"]
const BORDEN := {"poort": "poortbord", "pot": "honingpot", "zeil": "boot"}
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
## "Waar Stip op wijst" in VERHAAL-6.md: hoe het er dan bij staat, wat ze noemt, de platen die daarbij horen, en welke tik telt.
const WIJST := {
	"de haak": ["dicht", [["haak", "haak#dof"]], ["ding:haak"]],
	"de haak die glimt": ["dicht", [["haak", "haak#glimt"]], ["ding:haak"]],
	"de poort": ["dicht", [["zeepoort", "zeepoort#dicht"], ["poortbord", "poortbord"]], ["ding:zeepoort", "ding:poortbord"]],
	"het glas thee": ["dicht", [["theeglas", "theeglas#vol0"]], ["ding:theeglas"]],
	"de schelpen": ["dicht", [["schelpen", "schelpen"]], ["ding:schelpen"]],
	"de pot": ["palm", [["honingpot", "honingpot#dicht"]], ["ding:honingpot"]],
	"de pot vol honing": ["palm", [["honingpot", "honingpot#vollicht"]], ["ding:honingpot"]],
	"het zeil": ["zeil", [["boot", "boot#zeil"]], ["ding:boot"]],
}

var plek: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/zeepoort/zeepoort.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
static func _vier(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek("zeepoort")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("zeepoort"), d["x"], d["z"], d["y"]) + Platen.ding("zeepoort", naam).schuif

## Alles wat er van dit beeldje te zien is, als punten op de plek.
func _punten(id: String, naam: String, stap := 1) -> Array[Vector2]:
	var img := _beeld(Platen.ding("zeepoort", naam))
	var hoek := _hoek(id, naam)
	var uit: Array[Vector2] = []
	for y in range(0, img.get_height(), stap): for x in range(0, img.get_width(), stap): if img.get_pixel(x, y).a > 0.5: uit.append(hoek + Vector2(x + 0.5, y + 0.5))
	return uit

func _kleur(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(Platen.ding("zeepoort", naam))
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

## De plek zoals het verhaal hem heeft. dicht: Baba op zijn krukje. palm: de poort is open, en Nabil staat bij zijn kar. zeil: hij is opzij, en Rana staat bij de boot.
func _wereld(maat := MATEN[0], hoe := "dicht", leeg := false) -> Scherm:
	var h := await hoofd(maat)
	var w := await h.ga("wereld", {"plek": "zeepoort", "speler": "" if leeg else "konijn", "maatje": "" if leeg else Reis.SPELERS["maatje"]})
	w.zet_vrij(maat.y - maxf(maat.y - 324.0 * maat.x / 270.0, 228.0 * maat.x / 480.0 if maat.x < 600 else 260.0))
	if hoe != "dicht":
		for q: String in ["zeepoort#open", "kar#palm", "honingpot#dicht", "zonlicht#0"]: w.zet_beeld(q.get_slice("#", 0), q)
		w.zet_beeld("haak", "niets")
	if hoe == "zeil":
		w.zet_beeld("zeepoort", "zeepoort#leeg")
		w.zet_beeld("boot", "boot#zeil")
	if not leeg:
		if hoe == "dicht": w.zet_dier({"id": "baba", "plaat": "baba", "staplek": "baba", "houding": "zit"})
		else: w.zet_dier({"id": "nabil", "plaat": "nabil", "staplek": "nabil" if hoe == "palm" else "nabil_opzij"})
		if hoe == "zeil": w.zet_dier({"id": "rana", "plaat": "rana", "staplek": "rana"})
	await beelden(3)
	return w

func test_alles_is_er() -> void:
	var p := Platen.plek("zeepoort")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("zeepoort", n), "beeldje " + n)
	for s: String in VOORAAN + ["baba", "baba_haak", "nabil", "nabil_opzij", "rana", "stip_baba", "stip_nabil"]: waar(p["staan"].has(s), "staplek " + s)
	for id: String in STRAKS: waar(_beeld(Platen.ding("zeepoort", _ding(id)["beeld"][0])).get_used_rect().size == Vector2i.ZERO, id + " is er nog niet")
	for k: String in ["bord", "haak", "poort", "pot", "kar", "zeil", "toren", "water"]: waar(plek["zoom"].has(k), "zoom op " + k)
	for k: String in ["golf", "palmboom", "bij"]: waar(Platen.heeft("licht15", k), "plaatje van licht " + k)
	waar(Platen.heeft("spul", "tas/honingpot"), "de honingpot past in de tas")
	for g: String in ["haak_zucht_1", "haak_zucht_2", "haak_tik", "haak_springt", "lap_wrijft", "golf_poort", "kar_kraakt", "bijen_zeven", "sfeer/zeepoort"]: waar(ResourceLoader.exists("res://geluid/%s.ogg" % g), "geluid " + g)

## Alles waar je op tikt is groot genoeg. De haak ligt op de poort en de pot staat op de kar: daar zegt het beeld zelf wie je raakt (test_wat_stip_noemt).
func test_tikvlakken() -> void:
	for maat in MATEN:
		for hoe: String in ["dicht", "palm"]:
			var w := await _wereld(maat, hoe, true)
			if hoe == "dicht": w.zet_beeld("schelpen", "schelpen")
			else: w.zet_beeld("moenier", "moenier#0")
			await beelden(2)
			var v: Dictionary = w.vlakken()
			for id: String in ["poortbord", "zeepoort", "toren", "theeglas", "kar"] + (["haak", "schelpen"] if hoe == "dicht" else ["honingpot", "moenier"]): waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
			for a: String in v:
				if a != "ding:toren" or maat.x <= 390: waar(v[a].size.x >= 48.0 and v[a].size.y >= 44.0, "%s is groot genoeg op %s: %s" % [a, maat, v[a].size])
			ruim_op()

## Elk stukje van wat Stip noemt telt: de hele haak, allebei de deuren en het bord, elke schelp, de pot met zijn deksel en zijn bordje, het hele zeil met de mast en de boot. En het staat helemaal in beeld, ook op een
## telefoon van 360 breed, met iedereen erbij.
func test_wat_stip_noemt() -> void:
	for maat in MATEN:
		for wat: String in WIJST:
			var w := await _wereld(maat, WIJST[wat][0])
			w.plek = w.plek.merged({"uitgangen": []}, true)      # in hoofdstukje 26 gaat de uitgang pas aan het eind open: een tik op de poort is voor de poort
			w._zoom.x = 1.0
			var platen: Array = WIJST[wat][1]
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
					if not raak in WIJST[wat][2]:
						mis += 1
						eerste = "%s bij %s" % [raak, p]
			gelijk(buiten, 0, "%s staat helemaal in beeld op %s" % [wat, maat])
			waar(telt > 20 and mis == 0, "%s: elke tik telt op %s: %d van de %d mis, %s" % [wat, maat, mis, telt, eerste])
			ruim_op()

## Op elke staplek vooraan past iemand, en hij is goed te zien. Er staat nooit iemand voor een bord, de haak, of het bordje van de pot.
func test_staplekken() -> void:
	var w := await _wereld(MATEN[0], "palm")
	var bezet := [_om(plek["borden"]["poort"]), _om(plek["borden"]["pot"]), _om(plek["borden"]["zeil"]), _vier(plek["haak"]["vak"])]
	for naam: String in VOORAAN:
		var wie := "maatje" if naam == "maatje" or naam.begins_with("stip_") else "speler"
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		w.zet_dier({"id": "proef", "plaat": "konijn" if wie == "speler" else Reis.SPELERS["maatje"], "staplek": naam})
		await beelden(1)
		var d: Node2D = w.dier("proef")
		waar(w.bedekt(d.voet()) < 0.15, "%s: achter een ding (%.2f)" % [naam, w.bedekt(d.voet())])
		for vak: Rect2 in bezet: gelijk(_ervoor(d, vak), 0, "%s staat niet voor %s" % [naam, vak])
		w.haal_weg("proef")
	for naam: String in ["poort", "pot", "speler"]: waar(await w.loop("speler", naam), naam + " is te belopen")
	ruim_op()

## Baba zit naast de haak, en niet ervoor; zijn glas staat vrij. Nabil staat bij zijn kar, en niet voor de pot of het bord. Rana staat naast het zeil.
func test_wie_waar_staat() -> void:
	var w := await _wereld()
	gelijk(_ervoor(w.dier("baba"), _vier(plek["haak"]["vak"])), 0, "Baba zit niet voor de haak")
	var glas := 0
	for p: Vector2 in _punten("theeglas", "theeglas#leeg"): if p.y < 251.0 and _dekt(w.dier("baba"), p): glas += 1
	waar(glas < 40, "zijn glas is te zien: %d punten bedekt" % glas)
	ruim_op()
	w = await _wereld(MATEN[0], "palm")
	gelijk(_ervoor(w.dier("nabil"), _om(plek["borden"]["pot"]).grow(3.0)), 0, "Nabil staat niet voor het bordje van de pot")
	for q: Array in plek["schelpen"]["plekken"]: waar(not _dekt(w.dier("nabil"), Vector2(q[0], q[1] - 5.0)), "en niet voor een schelp: %s" % [q])
	ruim_op()
	w = await _wereld(MATEN[0], "zeil")
	for id: String in ["nabil", "rana", "speler", "maatje"]: gelijk(_ervoor(w.dier(id), _om(plek["borden"]["zeil"])), 0, id + " staat niet voor het zeil")
	waar(w.dier("rana").vlak().end.y < 246.0, "Rana staat op de steiger, achter het water")
	ruim_op()

## Het hout binnen de lijst is leeg, donker en een kleur, precies waar zeepoort.json zegt dat de letters komen; en het woord past erop.
func test_borden() -> void:
	for q: Array in [["poort", "poortbord"], ["poort", "poortbord#licht"], ["pot", "honingpot#dicht"], ["pot", "honingpot#wip0"], ["pot", "honingpot#vollicht"], ["zeil", "boot#zeil"], ["zeil", "boot#licht"]]:
		var vak := _om(plek["borden"][q[0]]).grow(-0.5)
		var kleuren := {}
		for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[_kleur(BORDEN[q[0]], q[1], Vector2(x, y))] = true
		gelijk(kleuren.size(), 1, "kleuren op het lege " + q[1])
		waar(kleuren.keys()[0].get_luminance() < 0.4 and kleuren.keys()[0].a == 1.0, q[1] + " is donker")
	for q: Array in [["poort", "bahr"], ["pot", "nachl"], ["pot", "nahl"], ["zeil", "nahnoe_hoenaa"]]:
		if not Woorden.woord(q[1]).has("letters") and not Woorden.woord(q[1]).has("woorden"): continue      # die komt met het geraamte van verhaal 6
		var o := Opschrift.maak(q[1], plek["borden"][q[0]])
		for p in o.lichtjes(): waar(_om(plek["borden"][q[0]]).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [q[1], p])
		o.free()
		waar(int(Opschrift._past(q[1], plek["borden"][q[0]]["breed"], plek["borden"][q[0]]["hoog"]).get("maat", 99)) >= 14, q[1] + " is te lezen")

## Leg de letter over de haak: elk punt midden op zijn lijn ligt op het koper, dof en glimmend. En de haak is niets anders dan die lijn: er steekt nergens iets uit.
func test_de_haak_is_de_diepe_haa() -> void:
	var vak := _vier(plek["haak"]["vak"])
	var lijn: PackedVector2Array = Schrijver.romp("haa_dik_los")[0]
	var doos := Schrijver.kader([lijn]).grow(LetterFiguur.DIK)
	for naam: String in ["haak#dof", "haak#glimt"]:
		var raak := 0
		for u in lijn: if _kleur("haak", naam, vak.position + (u - doos.position) / doos.size * vak.size).a == 1.0: raak += 1
		waar(float(raak) / lijn.size() > 0.97, "%s heeft de vorm van de diepe Haa (%d van %d punten)" % [naam, raak, lijn.size()])
		var buiten := 0
		for p: Vector2 in _punten("haak", naam): if not vak.grow(5.0).has_point(p): buiten += 1
		gelijk(buiten, 0, naam + " past in het vak van de letter")
	var f := LetterFiguur.maak("haa_dik", float(plek["haak"]["hoog"]))
	waar(absf(f.vlak().size.x / f.vlak().size.y - vak.size.x / vak.size.y) < 0.05 and absf(f.vlak().size.x / LetterFiguur.PX - vak.size.x) < 5.0, "het vak heeft de maat van de letter: %s en %s" % [f.vlak().size / LetterFiguur.PX, vak.size])
	var zweeft := Rect2(_v(plek["haak"]["letter"]) + f.ruimte().position / LetterFiguur.PX, f.ruimte().size / LetterFiguur.PX)
	for b: String in ["poort", "pot"]: waar(not zweeft.intersects(_om(plek["borden"][b])), "hij zweeft niet voor het bord %s: %s" % [b, zweeft])
	f.free()
	waar(_kleur("haak", "haak#glimt", vak.position + (lijn[lijn.size() / 2] - doos.position) / doos.size * vak.size).s > 0.4, "en hij is van koper als hij glimt")

## Op elke maat staat iedereen boven de balk, en is van dichtbij het hele ding in beeld.
func test_in_beeld() -> void:
	for maat in MATEN:
		var w := await _wereld(maat, "palm")
		var onder: float = w._vrij_tot
		for s: String in VOORAAN + ["baba", "nabil", "nabil_opzij", "rana"]:
			var p: Vector2 = w.staplek(s)
			waar(w.op_scherm(Platen.op_plek(w.plek, p.x, p.y)).y + 5.0 * maat.x / 270.0 < onder, "%s staat boven de balk op %s" % [s, maat])
		for q: Array in [["bord", _om(plek["borden"]["poort"]).grow(3.0)], ["haak", _vier(plek["haak"]["vak"])], ["poort", Rect2(82, 148, 116, 92)], ["pot", Rect2(42, 212, 46, 46)], ["zeil", _om(plek["borden"]["zeil"]).grow(3.0)], ["toren", Rect2(222, 66, 32, 68)], ["water", Rect2(146, 246, 52, 30)],
			["kar", Rect2(4, 230, 82, 54)]]:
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
	for q: String in ["schelpen", "moenier#0", "honingpot#dicht"]: w.zet_beeld(q.get_slice("#", 0), q)
	for g: Dictionary in Platen.plek("zeepoort")["grapjes"]:
		await w.speel_grapje(g["id"])
		gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
	gelijk(w.ding("zeepoort")["naam"], "zeepoort#dicht", "de poort is nog dicht")
	ruim_op()

## Wat er in hoofdstukje 1 van verhaal 6 gebeurt (plekken/zeepoort/zeepoort.gd), en dat de reis het onthoudt.
func test_van_begin_tot_eind() -> void:
	var h := await hoofd()
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 3
	await r.begin("zeepoort", {"staplek": "speler"})
	Zeepoort.zet(r)
	Zeepoort.zet(r)
	var nu := func(id: String) -> String: return r.wereld.ding(id)["naam"]
	gelijk(r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Zeepoort.Adem).size(), 1, "een keer wolkjes, ook als het verhaal het twee keer vraagt")
	waar(not Zeepoort.is_open(r), "eerst is ze dicht")
	for lang: float in [0.1, 0.6, 1.4]:
		await Zeepoort.ademt(r, lang)
		gelijk(nu.call("adem"), "niets", "de vlek adem trekt weer weg")
	await Zeepoort.poetst(r)
	gelijk(nu.call("haak"), "haak#glimt", "en de haak glimt")
	await Zeepoort.schelpen(r)
	gelijk(nu.call("schelpen"), "schelpen", "er spoelen schelpen aan")
	waar(str(nu.call("plas")).begins_with("plas#") and not str(nu.call("plas")).contains("golf"), "en het water is weer rustig")
	var keer := [0]
	await Zeepoort.open(r, func() -> void: keer[0] += 1)
	waar(Zeepoort.is_open(r) and nu.call("zeepoort") == "zeepoort#open" and nu.call("haak") == "niets" and nu.call("zonlicht") == "zonlicht#0", "de haak is los, de poort is open, en het licht valt naar binnen")
	gelijk(keer[0], 1, "een keer")
	Zeepoort.kar_weg(r)
	gelijk(nu.call("kar"), "niets", "de kar is weg")
	await Zeepoort.kar_komt(r)
	gelijk([nu.call("kar"), nu.call("honingpot"), r.wereld.ding("kar")["schuif"]], ["kar#palm", "honingpot#dicht", Vector2.ZERO], "en komt terug, met een palmboom en een pot")
	await Zeepoort.dadel(r)
	gelijk([nu.call("moenier"), nu.call("dadel")], ["moenier#0", "niets"], "Moenier heeft de dadel")
	await Zeepoort.tweede_palm(r)
	gelijk(nu.call("kar"), "kar#palm2", "twee bomen")
	await Zeepoort.tweede_palm(r)
	gelijk(nu.call("kar"), "kar#palm", "en weer een")
	var bij := Zeepoort.zayn(r)
	waar(bij != null and nu.call("honingpot") == "honingpot#open", "Zayn komt onder het deksel uit")
	await Zeepoort.bijen(r)
	waar(r.wereld.toneel().has_node("bijen") and nu.call("honingpot") == "honingpot#vol", "zeven bijen, en de pot is vol")
	Zeepoort.bijen_weg(r)
	waar(not r.wereld.toneel().has_node("bijen"), "en ze gaan weer")
	await Zeepoort.doek_eraf(r)
	gelijk([nu.call("zeepoort"), nu.call("boot")], ["zeepoort#leeg", "boot#boot"], "het doek is van de boot")
	waar(Zeepoort.is_open(r), "en de poort is nog open")
	await Zeepoort.hijst(r)
	gelijk(nu.call("boot"), "boot#zeil", "het zeil hangt")
	await Zeepoort.schaduw(r)
	gelijk(nu.call("schaduw"), "niets", "de schaduw is weer weg")
	# weg en weer terug: alles staat er nog
	await r.reis.ga("zeepoort")
	gelijk([nu.call("zeepoort"), nu.call("boot"), nu.call("kar"), nu.call("honingpot"), nu.call("haak")], ["zeepoort#leeg", "boot#zeil", "kar#palm", "honingpot#vol", "niets"], "de reis onthoudt het")
	r.stop()
	ruim_op()

## Op een lange telefoon loopt de lucht naar boven door: zonder naad.
func test_de_lucht_erboven() -> void:
	var boven := Platen.beeld("zeepoort", "boven").get_image()
	var hier := Platen.beeld("zeepoort", "achter").get_image()
	gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
	var anders := 0
	for x in 270:
		var a := boven.get_pixel(x, 119)
		var b := hier.get_pixel(x, 0)
		if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.12: anders += 1
	waar(anders < 6, "rij 0 sluit eraan: %d punten springen" % anders)
