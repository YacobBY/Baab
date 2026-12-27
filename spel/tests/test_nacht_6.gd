# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## De avond en de nacht van verhaal 6 (docs/VERHAAL-6.md, hoofdstukje 5): het plein met de droge fontein, en de kade met twintig lantaarns, de lege plank boven de ingang van de haven, de lijst van Nabil en de
## mand met schelpen. En dat de verhalen ervoor er niets van merken.

const Pleinavond := preload("res://plekken/plein/pleinavond.gd")
const Kadenacht6 := preload("res://plekken/kade/kadenacht6.gd")
const NIEUW := ["qaaf", "ajn", "ghajn", "haa_dik"]
const PLEIN := ["fontein6#droog", "fontein6#gorgel0", "fontein6#gorgel1", "fontein6#open", "fontein6#druppel0", "fontein6#vol0", "fontein6#vol3", "kurk6", "ketel6", "ketel6#vol", "kier6#raam", "kier6#raam_open", "kier6#luik", "kier6#luik_open", "streep6", "streep6#breed", "chaira6#0", "chaira6#1",
	"poot6_raam#0", "poot6_luik#1", "poot6_deur#0", "poot6_dak#1"]
const KADE := ["masten6", "plank6", "plank6#licht", "plank6#zak1", "plank6#zak3", "plankglans6#rood", "plankglans6#geel", "plankglans6#blauw", "lijst6", "lijst6#licht", "schelpenmand", "schelpenmand#wip", "verfpot6_rood", "verfpot6_geel", "verfpot6_blauw"]
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]

func _begin(plek: String, maat: Vector2i, staplek: String) -> Regie:
	var h := await hoofd(maat)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 25
	Staat.begin_van(25)
	r.avond = true
	await r.begin(plek, {"avond": true, "staplek": staplek})
	r.paneel.leg()
	return r

func _plein(maat := MATEN[0]) -> Regie:
	var r := await _begin("plein", maat, "speler6")
	Pleinavond.zet(r)
	r.zet("maatje", "plein/maatje6", {"plaat": Reis.SPELERS["maatje"]})
	await beelden(2)
	return r

func _kade(maat := MATEN[0], thuis := []) -> Regie:
	var r := await _begin("kade", maat, "speler6")
	Kadenacht6.zet6(r, thuis)
	r.zet("maatje", "kade/maatje6", {"plaat": Reis.SPELERS["maatje"]})
	r.zet("nabil", "kade/nabil_kruk", {"houding": "zit"})
	await beelden(2)
	return r

static func _om(b: Dictionary) -> Rect2: return Rect2(Vector2(b["midden"][0], b["midden"][1]) - Vector2(b["breed"], b["hoog"]) / 2.0, Vector2(b["breed"], b["hoog"]))
func _in_beeld(r: Regie, q: Rect2) -> bool: return Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).grow(1.0).encloses(Rect2(r.wereld.op_scherm(q.position), r.wereld.op_scherm(q.end) - r.wereld.op_scherm(q.position)))
func _zoom(r: Regie, wat: String) -> void:
	r.zoom(wat)
	r.wereld._zoom.x = r.wereld._zoom.z if wat != "" else 1.0
	r.wereld._zet_camera()
func _nu(r: Regie, id: String) -> String: return r.wereld.ding(id)["naam"]
func _ding(plek: String, id: String) -> Dictionary: return Platen.plek(plek)["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

## Het verhaal wacht op een tik op dit ding: op een lage tablet schuift het toneel er dan naartoe.
func _wacht_op(r: Regie, id: String) -> void:
	r.wereld.gegevens["tikbaar"] = [id]
	r.wereld._zak_rand.z = -INF
	r.wereld._zak = r.wereld._zak_doel()
	r.wereld._zet_camera()

## Zoveel punten van dit vak bedekt dit dier.
func _ervoor(d: Node2D, vak: Rect2) -> int:
	var tex := d.lijf().texture as AtlasTexture
	var img := tex.atlas.get_image()
	var n := 0
	for y in range(int(vak.position.y), int(vak.end.y)): for x in range(int(vak.position.x), int(vak.end.x)):
		var q := Vector2i((Vector2(x + 0.5, y + 0.5) - (d.vlak() as Rect2).position).floor())
		if Rect2i(Vector2i.ZERO, Vector2i(tex.region.size)).has_point(q) and img.get_pixelv(Vector2i(tex.region.position) + q).a > 0.5: n += 1
	return n

## Elk punt dat er van dit beeldje te zien is, en waar niemand en niets voor staat: raakt een vinger daar wat hij lijkt te raken? Geeft [hoeveel, hoeveel mis, een voorbeeld].
func _tikt(r: Regie, plek: String, id: String, naam: String, goed: Array) -> Array:
	var d := _ding(plek, id)
	var q := Platen.ding(plek, naam)
	var img := q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
	var hoek := Platen.op_plek(Platen.plek(plek), d["x"], d["z"], d["y"]) + q.schuif
	var z: int = r.wereld.ding(id)["s"].z_index
	var telt := 0
	var mis := 0
	var eerste := ""
	for y in range(0, img.get_height(), 2): for x in range(0, img.get_width(), 2):
		if img.get_pixel(x, y).a <= 0.9: continue
		var p := hoek + Vector2(x + 0.5, y + 0.5)
		if r.wereld.dieren().values().any(func(n: Node2D) -> bool: return n.z_index > z and n.vlak().has_point(p)): continue
		if r.wereld.dingen().values().any(func(e: Dictionary) -> bool: return e["s"].z_index > z and r.wereld._raakt_plaat(e["s"], p)): continue
		telt += 1
		var raak: String = r.wereld._wat(r.wereld.op_scherm(p))
		if not raak in goed:
			mis += 1
			eerste = "%s bij %s" % [raak, p]
	return [telt, mis, eerste]

## Het zit in eigen vellen, en is er pas als het verhaal het zegt: overdag op het plein, en in de andere nachten op de kade, verandert er niets.
func test_een_eigen_vel() -> void:
	for q: Array in [["plein", PLEIN], ["kade", KADE + NIEUW.map(func(l: String) -> String: return "letterlicht6/%s#0" % l)]]:
		for n: String in q[1]:
			waar(Platen._atlas("res://plekken/%s/dingen6" % q[0]).has(n) and Platen.ding(q[0], n) != null, "%s: %s zit in dingen6" % [q[0], n])
			waar(not Platen._atlas("res://plekken/%s/dingen" % q[0]).has(n), "%s: en niet in het vel van verhaal 1" % n)
		for avond: bool in [false, true]:
			if q[0] == "plein" and avond: continue
			var h := await hoofd()
			var w := await h.ga("wereld", {"plek": q[0], "avond": avond, "speler": "konijn", "maatje": Reis.SPELERS["maatje"]})
			await beelden(2)
			for d: Dictionary in Platen.plek(q[0])["dingen"]: if d["id"].contains("6") and not d["id"].begins_with("vast") or d["id"] == "schelpenmand": gelijk(Platen.ding(q[0], w.ding(d["id"])["naam"]).maat(), Vector2.ONE, "van %s is er in verhaal 1 niets te zien" % d["id"])
			for v: String in w.vlakken(): waar(not v.contains("6") and v != "ding:schelpenmand", "en er is niets van aan te tikken: " + v)
			ruim_op()
	for k: String in ["druppel", "bootjekade", "opendeur"]: waar(Platen.heeft("licht19", k), "plaatje van licht " + k)
	for g: String in ["fontein_gorgel_1", "fontein_gorgel_2", "ketting", "plank_piept", "bootje_klept", "bootje_gorgelt"]: waar(ResourceLoader.exists("res://geluid/%s.ogg" % g), "geluid " + g)

# ------------------------------------------------------------------ het plein

## De fontein, haar pijp en haar bord: elke tik telt, op elke maat, met Baba op de rand en zijn ketel ernaast. En jullie staan niet voor haar bord.
func test_de_fontein() -> void:
	for maat in MATEN:
		var r := await _plein(maat)
		r.zet("baba", "plein/baba6", {"houding": "zit"})
		Pleinavond.ketel(r)
		await beelden(2)
		var hout := _om(r.kade["borden"]["fontein"])
		waar(_in_beeld(r, hout.grow(4.0)), "%s: haar bord is in beeld" % maat)
		waar(_in_beeld(r, Rect2(163, 190, 62, 70)), "%s: de hele fontein is in beeld" % maat)
		for d: Node2D in r.wereld.dieren().values(): gelijk(_ervoor(d, hout), 0, "%s: %s staat niet voor haar bord" % [maat, d.wie])
		for q: Array in [["fontein", "fontein6#droog"], ["fonteinbord", "fonteinbord"]]:
			var t := _tikt(r, "plein", q[0], q[1], ["ding:fontein", "ding:fonteinbord"])
			waar(t[0] > 60 and t[1] == 0, "%s: %s telt overal: %d van de %d mis, %s" % [maat, q[0], t[1], t[0], t[2]])
		_zoom(r, "fontein")
		waar(_in_beeld(r, Rect2(163, 190, 62, 70)), "%s: ook van dichtbij: %s in %d" % [maat, [r.wereld.op_scherm(Vector2(163, 190)), r.wereld.op_scherm(Vector2(225, 260))], r.paneel.position.y])
		var straal: Dictionary = r.kade["straal"]
		waar(straal["van"][1] - straal["hoog"] < 40, "de straal komt tot boven de daken")
		ruim_op()

func test_de_fontein_gaat_weer_stromen() -> void:
	var r := await _plein()
	gelijk([_nu(r, "fontein"), _nu(r, "raam"), _nu(r, "bakkerluik")], ["fontein6#droog", "kier6#raam", "kier6#luik"], "ze staat droog, en achter de ramen is licht")
	await Pleinavond.gorgelt(r)
	gelijk(_nu(r, "fontein"), "fontein6#droog", "na het gorgelen staat ze weer stil")
	await Pleinavond.kurk(r)
	gelijk([_nu(r, "fontein"), r.wereld.ding("kurk6")["schuif"]], ["fontein6#open", Vector2.ZERO], "de kurk is eruit")
	Pleinavond.stroomt(r)
	waar(Pleinavond.is_vol(r) and _nu(r, "fontein").begins_with("fontein6#vol"), "het water loopt")
	await Pleinavond.ramen_open(r)
	for w: String in Pleinavond.POTEN: waar(_nu(r, "poot6_" + w).begins_with("poot6_%s#" % w), "bij %s voelt een poot" % w)
	await Pleinavond.chaira(r)
	gelijk(_nu(r, "chaira6"), Pleinavond.NIETS, "Chaira is weer binnen")
	waar(_nu(r, "poot6_luik").begins_with("poot6_luik#"), "en haar vleugel voelt weer")
	Pleinavond.zet(r)
	waar(Pleinavond.is_vol(r) and _nu(r, "bakkerluik") == "kier6#luik_open", "komt het kind terug, dan stroomt ze nog, en staat het luik nog open")
	Pleinavond.ramen_dicht(r)
	for w: String in Pleinavond.POTEN: gelijk(_nu(r, "poot6_" + w), Pleinavond.NIETS, "binnen: " + w)
	ruim_op()

# ------------------------------------------------------------------ de kade

## De plank en de lijst: leeg hout, groot genoeg voor hun woord, elke tik telt, helemaal in beeld op elke maat, en niemand staat ervoor.
func test_de_borden() -> void:
	for maat in MATEN:
		var r := await _kade(maat)
		for q: Array in [["plank", "plank6", "marhaban"], ["lijst", "lijst6", "djaa_a"]]:
			var hout := _om(r.kade["borden"][q[0]])
			_wacht_op(r, q[1])
			if q[0] == "plank": _zoom(r, "haven")
			waar(_in_beeld(r, hout.grow(4.0)), "%s: het bord %s is helemaal in beeld: %s tot %s in %s" % [maat, q[0], r.wereld.op_scherm(hout.position), r.wereld.op_scherm(hout.end), r.paneel.position.y])
			if q[0] == "plank": waar(_in_beeld(r, Rect2(172, 122, 94, 56)), "%s: en de bootjes eronder ook: %s" % [maat, r.wereld.op_scherm(Vector2(266, 178))])
			for d: Node2D in r.wereld.dieren().values(): gelijk(_ervoor(d, hout), 0, "%s: %s staat niet voor het bord %s" % [maat, d.wie, q[0]])
			var t := _tikt(r, "kade", q[1], q[1], ["ding:" + q[1]])
			waar(t[0] > 60 and t[1] == 0, "%s: %s telt overal, ook de kettingen, de pen en het lantaarntje: %d van de %d mis, %s" % [maat, q[1], t[1], t[0], t[2]])
			_zoom(r, q[0])
			waar(_in_beeld(r, hout.grow(3.0)), "%s: van dichtbij is %s helemaal in beeld" % [maat, q[0]])
			_zoom(r, "")
			if Woorden.woord(q[2]).has("letters"): waar(int(Opschrift._past(q[2], r.kade["borden"][q[0]]["breed"], r.kade["borden"][q[0]]["hoog"]).get("maat", 99)) >= 14, "%s is te lezen" % q[2])
		_wacht_op(r, "schelpenmand")
		var m := _tikt(r, "kade", "schelpenmand", "schelpenmand", ["ding:schelpenmand"])
		waar(m[0] > 60 and m[1] == 0, "%s: de mand telt overal: %d van de %d mis, %s" % [maat, m[1], m[0], m[2]])
		_zoom(r, "toren")
		waar(_in_beeld(r, Rect2(18, 40, 18, 66)), "%s: van dichtbij is de toren tot zijn deur in beeld" % maat)
		ruim_op()

## Elke pot verf, tot aan zijn rand; en wie erachter staat is te zien.
func test_de_potten() -> void:
	for maat in MATEN:
		var r := await _kade(maat)
		Kadenacht6.potten6(r)
		for q: Array in [["speler", "speler6_pot"], ["maatje", "maatje6_pot"]]: r.wereld.dier(q[0]).zet_neer(r.wereld.staplek(q[1]))
		r.zet("baba", "kade/baba6_potten")
		await beelden(2)
		for k: String in ["rood", "geel", "blauw"]:
			var t := _tikt(r, "kade", "verfpot6_" + k, "verfpot6_" + k, ["ding:verfpot6_" + k])
			waar(t[0] > 60 and t[1] == 0, "%s: de pot %s telt overal: %d van de %d mis, %s" % [maat, k, t[1], t[0], t[2]])
			waar(_in_beeld(r, r.wereld.vlak_van("verfpot6_" + k)), "%s: en is helemaal in beeld" % maat)
		ruim_op()

## Een voor een binnen, in elke volgorde: elk bootje ligt op zijn eigen plaats, helemaal in beeld en onder de plank door, en zijn letter gaat aan op de muur. Van rechts naar links blijft het Qaaf Ajn Ghajn Haa.
func test_de_bootjes() -> void:
	var r := await _kade()
	gelijk(r.kade["boot"]["thuis"].size(), 20, "twintig lantaarns liggen er al")
	for l: String in ["ghajn", "haa_dik", "qaaf", "ajn"]:
		var b := await Kadenacht6.draait_bij6(r, l, 0.01)
		waar(b != null and b.letter == l, l + " komt dichterbij")
		await Kadenacht6.vaart_binnen6(r, l)
		await Kadenacht6.gaat_aan(r, l)
	var x := {}
	for b: Bootje in r.bootjes: if is_instance_valid(b): x[b.letter] = b.position.x
	var rij := x.keys()
	rij.sort_custom(func(p: String, q: String) -> bool: return x[p] > x[q])
	gelijk(rij, NIEUW, "van rechts naar links")
	var m: Node = r.wereld.toneel().get_node("muurletters")
	for l: String in NIEUW: gelijk(m.aan[l], 1.0, l + " is aan op de muur")
	ruim_op()
	r = await _kade(MATEN[0], NIEUW)
	gelijk(r.bootjes.filter(func(b: Variant) -> bool: return is_instance_valid(b)).size() + r.kade["boot"]["thuis"].size(), 24, "komt het kind terug, dan liggen er vierentwintig")
	ruim_op()

func test_de_plank_gaat_omhoog_en_aan() -> void:
	var r := await _kade(MATEN[0], NIEUW)
	r.opschrift("plank", "manaara", "alles")
	await Kadenacht6.zakt(r)
	gelijk([_nu(r, "plank6"), r._opschriften["plank"].visible], ["plank6#zak3", false], "omlaag, en de letters zijn zolang weg")
	await Kadenacht6.hijst(r)
	gelijk([_nu(r, "plank6"), r._opschriften["plank"].visible], ["plank6", true], "en weer omhoog")
	await Kadenacht6.plank_aan(r, "blauw")
	gelijk([_nu(r, "plank6"), _nu(r, "plankglans6")], ["plank6#licht", "plankglans6#blauw"], "hij geeft licht, in de kleur van het kind")
	gelijk(r.wereld.toneel().get_node("puntjes6").dichtbij, 1.0, "en de laatste vier komen een stukje dichterbij")
	await r.wereld.speel_grapje("plank6")
	gelijk(_nu(r, "plank6"), "plank6#licht", "na een tik geeft hij nog licht")
	Kadenacht6.slot6(r)
	gelijk([_nu(r, "lijst6"), _nu(r, "schelpenmand"), _nu(r, "plank6")], ["niets", "niets", "plank6#licht"], "het laatste beeld: de haven, en het bord")
	ruim_op()
