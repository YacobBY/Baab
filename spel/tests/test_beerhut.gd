# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## Het hutje van de beer: kloppen de punten in beerhut.json met het beeld, telt een tik op precies dat wat Stip noemt, is het overal helemaal in beeld, is het bakje echt de letter Thaa, en doen de
## uilen, de knoflook en het licht wat het bord zegt? De beer zelf hoort bij een ander: is zijn plaat er al, dan zit hij erbij.
const DINGEN := ["boei", "raampje", "knoflook", "deur", "bed", "bedbord", "kussen", "uil_0", "uil_1", "uil_2", "deken", "knoflook_bed", "sloffen", "tafeltje", "ijsje", "zonlicht", "stofjes"]
const BEELDJES := ["boei#wiebel0", "boei#wiebel1", "raampje#dicht", "raampje#kier", "raampje#half", "raampje#open", "raampje#ogen0", "raampje#ogen1", "raampje#uilen", "knoflook", "knoflook#wiebel0", "knoflook#wiebel1", "knoflook#weg", "deur#dicht", "deur#kier", "deur#open", "bed", "bedbord", "bedbord#licht",
	"kussen#0", "uil_0#kijkt", "uil_0#knipper", "uil_1#oehoe", "uil_2#scheef", "uil_0#snavel", "uil_1#vliegt0", "uil_2#vliegt1", "uil_0#ver", "deken#bobbels", "deken#bobbel0", "deken#bobbel1", "deken#bobbel2", "deken#plat", "deken#slaapt0", "deken#slaapt1", "deken#overeind", "knoflook_bed#0", "sloffen",
	"sloffen#hop1", "sloffen#hop2", "sloffen#weg", "ijsje#vol", "ijsje#gelikt", "ijsje#twee", "ijsje#bakje", "ijsje#smelt0", "ijsje#smelt1", "ijsje#leeg", "ijsje#weg", "zonlicht#kier", "zonlicht#open"]
const STRAKS := ["kussen", "uil_0", "uil_1", "uil_2", "knoflook_bed", "zonlicht"]      ## die zijn er pas als het verhaal ze neerzet
const VOORAAN := ["speler", "maatje", "stip_bed", "stip_ijsje"]
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
## "Waar Stip op wijst" in VERHAAL-4.md: wat ze noemt, de platen die daarbij horen, en welke tik telt. De beer zit voor het bed: waar hij ervoor zit telt niet mee.
const BED := ["ding:bed", "ding:deken", "ding:bedbord"]
const WIJST := {
	"het bed": [[["bed", "bed"], ["deken", "deken#bobbels"], ["bedbord", "bedbord"]], BED],
	"het bed met een bobbel die beweegt": [[["deken", "deken#bobbel1"]], BED],
	"het ijsje": [[["ijsje", "ijsje#vol"], ["tafeltje", "tafeltje"]], ["ding:ijsje", "ding:tafeltje"]],
	"het lege bakje": [[["ijsje", "ijsje#leeg"], ["tafeltje", "tafeltje"]], ["ding:ijsje", "ding:tafeltje"]],
	"de knoflook": [[["knoflook", "knoflook"]], ["ding:knoflook"]],
	"het luik": [[["raampje", "raampje#dicht"]], ["ding:raampje"]],
}
const PLAAT := {"beer": "beer@kussen", "beer_bed": "beer@bed", "beer_overeind": "beer@overeind"}

var plek: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/beerhut/beerhut.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
static func _vier(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek("beerhut")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("beerhut"), d["x"], d["z"], d["y"]) + Platen.ding("beerhut", naam).schuif

## Alles wat er van dit beeldje te zien is, als punten op de plek.
func _punten(id: String, naam: String, stap := 1) -> Array[Vector2]:
	var img := _beeld(Platen.ding("beerhut", naam))
	var hoek := _hoek(id, naam)
	var uit: Array[Vector2] = []
	for y in range(0, img.get_height(), stap): for x in range(0, img.get_width(), stap): if img.get_pixel(x, y).a > 0.5: uit.append(hoek + Vector2(x + 0.5, y + 0.5))
	return uit

func _kleur(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(Platen.ding("beerhut", naam))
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

static func _is_er(plaat: String) -> bool: return Platen.heeft("dieren", plaat + "/rust/0")

## De plek zoals het verhaal hem heeft: de beer op de vloer voor zijn bed, jij en Stip ernaast.
func _wereld(maat := MATEN[0], leeg := false) -> Scherm:
	var h := await hoofd(maat)
	var w := await h.ga("wereld", {"plek": "beerhut", "speler": "" if leeg else "konijn", "maatje": "" if leeg else Reis.SPELERS["maatje"]})
	w.zet_vrij(maat.y - maxf(maat.y - 324.0 * maat.x / 270.0, 228.0 * maat.x / 480.0 if maat.x < 600 else 260.0))
	if not leeg and _is_er(PLAAT["beer"]): w.zet_dier({"id": "beer", "plaat": PLAAT["beer"], "staplek": "beer"})
	await beelden(3)
	return w

func test_alles_is_er() -> void:
	var p := Platen.plek("beerhut")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("beerhut", n), "beeldje " + n)
	for s: String in VOORAAN + ["beer", "beer_bed", "beer_overeind", "beer_op", "deur", "stip_bedbord", "stip_deken", "stip_raampje", "stip_knoflook", "stip_tafeltje", "stip_sloffen", "stip_beer", "stip_deur"]: waar(p["staan"].has(s), "staplek " + s)
	for id: String in STRAKS: waar(_beeld(Platen.ding("beerhut", _ding(id)["beeld"][0])).get_used_rect().size == Vector2i.ZERO, id + " is er nog niet")
	for k: String in ["bord", "ijsje", "raampje", "beer", "bed"]: waar(plek["zoom"].has(k), "zoom op " + k)
	for k: String in ["uil", "knoflook", "kussen"]: waar(Platen.heeft("licht7", k), "plaatje van licht " + k)
	for k: String in ["snuit/th_rust", "snuit/th_0", "snuit/th_1", "snuit/th_2", "tas/ijsbakje"]: waar(Platen.plaat("spul", k) != null, k)
	for k: String in ["snuit/th_rust", "snuit/th_0", "snuit/th_1", "snuit/th_2"]: gelijk(Platen.plaat("spul", k).maat(), Vector2(112, 104), "elke snuit is even groot, dan verspringt er niets: " + k)

## Alles waar je op tikt is groot genoeg, en ligt los van elkaar. Alleen het bakje en de streng in de buurt van het bed lopen over de deken heen: daar zegt het beeld zelf wie je raakt (test_wat_stip_noemt).
func test_tikvlakken() -> void:
	for maat in MATEN:
		var w := await _wereld(maat, true)
		var v: Dictionary = w.vlakken()
		for id: String in ["bedbord", "deken", "raampje", "knoflook", "ijsje", "tafeltje", "sloffen", "boei"]: waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
		waar(v.keys().any(func(k: String) -> bool: return k.begins_with("uitgang:")), "en de deur")
		for a: String in v:
			waar(v[a].size.x >= 48.0 and v[a].size.y >= 48.0, "%s is groot genoeg op %s: %s" % [a, maat, v[a].size])
			for b: String in v: if a < b and not "ding:bed" in [a, b] and not [a, b] in [["ding:deken", "ding:ijsje"], ["ding:deken", "ding:sloffen"]]: waar(not v[a].intersects(v[b]), "%s en %s liggen niet over elkaar op %s: %s %s" % [a, b, maat, v[a], v[b]])
		ruim_op()

## Elk stukje van wat Stip noemt telt: het bed, elke bobbel en het bord; het bakje, elke bol, de lepel en het tafeltje. En het staat helemaal in beeld, ook op een telefoon van 360 breed, met iedereen erbij.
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
					if not Rect2(0, 0, maat.x, w._vrij_tot).grow(1.0).has_point(op): buiten += 1
					if w.dieren().values().any(func(d: Node2D) -> bool: return d.z_index > z and _dekt(d, p)): continue      # daar zit iemand voor
					if w.dingen().values().any(func(d: Dictionary) -> bool: return d["s"].z_index > z and w._raakt_plaat(d["s"], p)): continue      # of er staat iets voor
					telt += 1
					var raak: String = w._wat(op)
					if not raak in WIJST[wat][1]:
						mis += 1
						if eerste == "": eerste = "%s bij %s" % [raak, p]
			waar(buiten < 4, "%s staat helemaal in beeld op %s: %d buiten" % [wat, maat, buiten])
			waar(telt > 20 and mis <= telt / 200, "%s: elke tik telt op %s: %d van de %d mis, %s" % [wat, maat, mis, telt, eerste])
			w.zet_beeld("deken", "deken#bobbels")
			w.zet_beeld("ijsje", "ijsje#vol")
		ruim_op()

## Er staat nooit iemand voor het bord, het raampje of het ijsje. En je kunt naar de deur lopen, en terug.
func test_staplekken() -> void:
	var w := await _wereld()
	w.haal_weg("beer")
	var bezet := [_om(plek["borden"]["bed"]), Rect2(155, 90, 46, 34), _vier(plek["ijsje"]["vak"]).expand(Vector2(31, 217)), Rect2(210, 86, 36, 44)]
	for naam: String in VOORAAN + ["deur", "stip_deur"]:
		var wie := "maatje" if naam == "maatje" or naam.begins_with("stip_") else "speler"
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		w.zet_dier({"id": "proef", "plaat": "konijn" if wie == "speler" else Reis.SPELERS["maatje"], "staplek": naam})
		await beelden(1)
		var d: Node2D = w.dier("proef")
		waar(w.bedekt(d.voet()) < 0.15, "%s: achter een ding (%.2f)" % [naam, w.bedekt(d.voet())])
		for vak: Rect2 in bezet: gelijk(_ervoor(d, vak), 0, "%s staat niet voor %s" % [naam, vak])
		w.haal_weg("proef")
	for naam: String in ["deur", "speler"]: waar(await w.loop("speler", naam), naam + " is te belopen")
	ruim_op()

## De beer, op zijn drie plekken: nooit voor het bord of een uil, in bed ligt de deken over hem heen, en de streep zon valt op zijn neus.
func test_de_beer() -> void:
	var w := await _wereld()
	for s: String in PLAAT:
		if not _is_er(PLAAT[s]): continue
		w.haal_weg("beer")
		w.zet_dier({"id": "beer", "plaat": PLAAT[s], "staplek": s})
		await beelden(1)
		var d: Node2D = w.dier("beer")
		gelijk(_ervoor(d, _om(plek["borden"]["bed"])), 0, s + ": hij komt niet voor het bord")
		for id: String in ["uil_0", "uil_1", "uil_2"]: if s == "beer": for p: Vector2 in _punten(id, id + "#kijkt", 3): if p.y < 206.0: waar(not _dekt(d, p), "%s: %s is te zien (%s)" % [s, id, p])
		waar((w.ding("deken")["s"].z_index > d.z_index) == (s != "beer"), s + ": voor of achter de deken")
		waar(w.ding("bed")["s"].z_index < d.z_index and w.ding("kussen")["s"].z_index < d.z_index, s + ": voor het kussen")
		if s == "beer": waar(w.dier("speler").z_index > d.z_index and _dekt(d, _v(plek["neus"])), "op de vloer, en daar zit zijn neus")
	waar(_kleur("zonlicht", "zonlicht#kier", _v(plek["neus"])).a > 0.3 and _kleur("zonlicht", "zonlicht#kier", Vector2(80, 224)).a == 0.0, "een smalle streep zon, precies op zijn neus")
	for x in range(63, 137, 4): gelijk(_kleur("zonlicht", "zonlicht#open", Vector2(x, 140)).a, 0.0, "het zonlicht valt niet over de letters")
	ruim_op()

## Het hout binnen de lijst is leeg, donker en een kleur, precies waar beerhut.json zegt dat de letters komen; en alle vier de woorden passen erop, met hun lichtjes. Er zweeft nooit een stofje voor: dat is net een lichtje.
func test_het_bord() -> void:
	var bord: Dictionary = plek["borden"]["bed"]
	for naam: String in ["bedbord", "bedbord#licht"]:
		var vak := _om(bord).grow(-0.5)
		var kleuren := {}
		for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[_kleur("bedbord", naam, Vector2(x, y))] = true
		gelijk(kleuren.size(), 1, "kleuren op het lege " + naam)
		waar(kleuren.keys()[0].get_luminance() < 0.4 and kleuren.keys()[0].a == 1.0, naam + " is donker")
	for woord: String in ["boem", "thoem", "jawm", "nawm"]:
		var o := Opschrift.maak(woord, bord)
		waar(not o.lichtjes().is_empty(), woord + " heeft lichtjes")
		for p in o.lichtjes(): waar(_om(bord).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [woord, p])
		o.free()
	for i in 6:
		for p: Vector2 in _punten("stofjes", "stofjes#%d" % i): waar(not _om(bord).grow(3.0).has_point(p), "geen stofje voor het bord: %s" % p)

## Leg de letter over het bakje: elk punt midden op zijn lijn ligt erop, en de drie bollen liggen waar zijn drie lichtjes komen.
func test_het_bakje_is_thaa() -> void:
	var licht: Array = plek["ijsje"]["lichtjes"].map(_v)
	for q: Array in [["taa", "ijsje", 2], ["thaa", "ijsje_thaa", 3]]:
		var hier: Dictionary = plek[q[1]]
		var vak := _vier(hier["vak"])
		var f := LetterFiguur.maak(q[0], float(hier["hoog"]))
		waar(absf(f.vlak().size.x / LetterFiguur.PX - vak.size.x) < 2.0 and absf(f.vlak().size.y / LetterFiguur.PX - vak.size.y) < 2.0, "het vak heeft de maat van %s: %s en %s" % [q[0], f.vlak().size / LetterFiguur.PX, vak.size])
		var s := vak.size.y / f._om.size.y                    # zo legt regie.gd hem erover: midden op midden, en even hoog
		var op := func(u: Vector2) -> Vector2: return vak.get_center() + (u - Vector2(f._om.get_center())) * s
		gelijk(f._punten.size(), q[2], "%s heeft %d lichtjes" % [q[0], q[2]])
		for u: Vector2 in f._punten: waar(licht.any(func(p: Vector2) -> bool: return p.distance_to(op.call(u)) < 2.5), "een lichtje van %s komt midden op een bol: %s" % [q[0], op.call(u)])
		var lijn: PackedVector2Array = Schrijver.romp(q[0] + "_los")[0]
		var van: Vector2 = f._punten[0] - Vector2(Schrijver.puntjes(q[0] + "_los")[0]) * Vector2(1, 1) * (vak.size.x - 9.0) / 177.0
		var raak := 0
		for u in lijn: if _kleur("ijsje", "ijsje#bakje", op.call(van + u * (vak.size.x - 9.0) / 177.0)).a == 1.0: raak += 1
		waar(float(raak) / lijn.size() > 0.95, "het bakje heeft de vorm van %s (%d van %d punten)" % [q[0], raak, lijn.size()])
		var zweeft := Rect2(_v(hier["letter"]) + f.ruimte().position / LetterFiguur.PX, f.ruimte().size / LetterFiguur.PX)
		waar(not zweeft.intersects(_om(plek["borden"]["bed"])), "%s zweeft niet voor het bord: %s" % [q[0], zweeft])
		waar(zweeft.position.x >= 0.0, "en niet uit beeld: %s" % zweeft)
		f.free()
	var top: Vector2 = licht[2]
	waar(top.y < licht[0].y - 12.0 and top.x < licht[0].x and top.x > licht[1].x, "twee naast elkaar, en een erop")
	waar(_kleur("ijsje", "ijsje#vol", top).a == 1.0 and _kleur("ijsje", "ijsje#twee", top).a == 0.0, "de bovenste bol kan eraf")
	for p: Vector2 in licht: waar(_kleur("ijsje", "ijsje#vol", p) != _kleur("ijsje", "ijsje#bakje", p), "en in het lege bakje ligt er geen: %s" % p)

## Op elke maat staat iedereen boven de balk, en is van dichtbij het hele ding in beeld, met de letter die erboven zweeft.
func test_in_beeld() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		var onder: float = w._vrij_tot
		for s: String in VOORAAN + ["beer"]:
			var p: Vector2 = w.staplek(s)
			waar(w.op_scherm(Platen.op_plek(w.plek, p.x, p.y)).y + 4.0 * maat.x / 270.0 < onder, "%s staat boven de balk op %s" % [s, maat])
		waar(w.op_scherm(Vector2(100, 119)).y > 0.0, "het bord is helemaal te zien op %s" % maat)
		var f := LetterFiguur.maak("thaa", float(plek["ijsje_thaa"]["hoog"]))
		var zweeft := Rect2(_v(plek["ijsje_thaa"]["letter"]) + f.ruimte().position / LetterFiguur.PX, f.ruimte().size / LetterFiguur.PX)
		f.free()
		for q: Array in [["bord", _om(plek["borden"]["bed"]).grow(4.0)], ["ijsje", Rect2(3, 214, 82, 60)], ["ijsje", zweeft], ["raampje", Rect2(152, 87, 52, 42)], ["beer", Rect2(76, 198, 84, 92)], ["bed", Rect2(2, 117, 208, 124)]]:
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
	for g: Dictionary in Platen.plek("beerhut")["grapjes"]:
		var was: String = w.ding(g["ding"])["naam"]
		await w.speel_grapje(g["id"])
		gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
		gelijk(w.ding(g["ding"])["naam"], was, g["id"] + " staat weer zoals het stond")
	ruim_op()

## Wat er in hoofdstukje 2 van verhaal 4 gebeurt (plekken/beerhut/beerhut.gd), en dat de reis het onthoudt.
func test_uilen_knoflook_en_slaap() -> void:
	var h := await hoofd()
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 3
	await r.begin("beerhut", {"staplek": "speler"})
	var nu := func(id: String) -> String: return r.wereld.ding(id)["naam"]
	waar(not Beerhut.er_zijn_uilen(r), "eerst liggen ze onder de deken")
	await Beerhut.uilen_komen(r)
	waar(Beerhut.er_zijn_uilen(r) and nu.call("deken") == "deken#plat", "ze zijn eronderuit")
	await Beerhut.oehoe(r)
	for i in 3: gelijk(nu.call("uil_%d" % i), "uil_%d#kijkt" % i, "en na het roepen kijkt uil %d weer" % i)
	await Beerhut.knoflook_in_bed(r)
	gelijk([nu.call("knoflook"), nu.call("knoflook_bed"), nu.call("uil_1")], ["knoflook#weg", "knoflook_bed#0", "uil_1#snavel"], "de streng ligt in bed, en de uilen ruiken het")
	await r.wereld.toon("uil_0", r.kade["valt"]["uil_0"])
	gelijk([nu.call("uil_0"), r.wereld.ding("uil_0")["schuif"]], ["niets", Vector2.ZERO], "een uil die weg is kan later weer op zijn plaats komen")
	await Beerhut.uilen_weg(r)
	for i in 3: gelijk(nu.call("uil_%d" % i), "niets", "uil %d is weg" % i)
	gelijk(nu.call("raampje"), "raampje#dicht", "en het luik is dicht")
	Beerhut.in_bed(r, "overeind")
	await Beerhut.gebeurt(r, "boem")
	gelijk([nu.call("raampje"), nu.call("knoflook"), nu.call("knoflook_bed")], ["raampje#uilen", "knoflook", "niets"], "boem: drie koppen door het raampje, en geen knoflook meer")
	await Beerhut.gebeurt(r, "jawm")
	gelijk([nu.call("raampje"), nu.call("zonlicht")], ["raampje#open", "zonlicht#open"], "jawm: de zon schijnt naar binnen")
	await Beerhut.gebeurt(r, "thoem")
	gelijk([nu.call("raampje"), nu.call("zonlicht"), nu.call("knoflook_bed")], ["raampje#dicht", "niets", "knoflook_bed#0"], "thoem: weer knoflook")
	await Beerhut.gebeurt(r, "nawm")
	waar(str(nu.call("deken")).begins_with("deken#slaapt") and nu.call("kussen") == "kussen#0" and nu.call("knoflook_bed") == "niets", "nawm: hij slaapt onder zijn deken")
	await Beerhut.smelt(r)
	gelijk(nu.call("ijsje"), "ijsje#leeg", "het ijsje is gesmolten")
	r.stop()
	ruim_op()

## Op een lange telefoon loopt het dak naar boven door: zonder naad.
func test_het_dak_erboven() -> void:
	var boven := Platen.beeld("beerhut", "boven").get_image()
	var hier := Platen.beeld("beerhut", "achter").get_image()
	gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
	var ver := 0.0
	for x in 270:
		var a := boven.get_pixel(x, 119)
		var b := hier.get_pixel(x, 0)
		ver += absf(a.get_luminance() - b.get_luminance()) / 270.0
	waar(ver < 0.08, "rij 0 sluit eraan: %.3f verschil" % ver)
