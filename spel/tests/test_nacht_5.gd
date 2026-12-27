# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Wat er in de nacht van verhaal 5 op de kade bij kwam (docs/VERHAAL-5.md, hoofdstukje 5): de tafel, de lijn met lantaarntjes, het goud over de daken, de bootjes, de ramen van de toren en de zesde deur.

const Kadenacht5 := preload("res://plekken/kade/kadenacht5.gd")
const Stadgoud := preload("res://plekken/kade/stadgoud.gd")
const NIEUW := ["chaa", "djiem", "dhaal", "faa"]
const PLATEN := ["tafel5", "tafel5#leeg", "vlag5", "vlag5#licht", "lijn5", "schijnsel5", "blad5", "blad5#licht", "blad5#kopjes", "karretje5", "pakje5", "pakje5#open", "pakjebord5", "pakjebord5#licht", "verfpot5_rood", "verfpot5_geel", "verfpot5_blauw", "wielamp5_rana", "wielamp5_nabil",
	"toren5#1", "toren5#5", "toren5#laag", "zeemuur5", "zeemuur5#glim0", "zeemuur5#glim5", "stadgoud#nacht", "stadgoud#goud", "lampion5_0", "lampion5_4#uit"]
const BORDEN := {"vlag": ["vlag5", "chajr"], "blad": ["blad5", "findjaan"], "pakje": ["pakjebord5", "hadieja"]}
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844), Vector2i(768, 1024)]

func _nacht(maat := Vector2i(360, 640), thuis := []) -> Regie:
	var h := await hoofd(maat)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 25
	Staat.begin_van(25)
	r.avond = true
	await r.begin("kade", {"avond": true, "staplek": "speler5"})
	r.paneel.leg()
	Kadenacht5.zet(r, thuis)
	r.zet("maatje", "kade/maatje5", {"plaat": Reis.SPELERS["maatje"]})
	await beelden(2)
	return r

static func _om(b: Dictionary) -> Rect2: return Rect2(Vector2(b["midden"][0], b["midden"][1]) - Vector2(b["breed"], b["hoog"]) / 2.0, Vector2(b["breed"], b["hoog"]))
func _in_beeld(r: Regie, q: Rect2) -> bool: return Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).grow(1.0).encloses(Rect2(r.wereld.op_scherm(q.position), r.wereld.op_scherm(q.end) - r.wereld.op_scherm(q.position)))
func _zoom(r: Regie, wat: String) -> void:
	r.zoom(wat)
	r.wereld._zoom.x = r.wereld._zoom.z if wat != "" else 1.0
	r.wereld._zet_camera()
func _nu(r: Regie, id: String) -> String: return r.wereld.ding(id)["naam"]

## Alles van verhaal 5 zit in een eigen vel, en is er pas als het verhaal het zegt: aan de kade van verhaal 1 tot en met 4 verandert er niets.
func test_een_eigen_vel() -> void:
	for n: String in PLATEN + NIEUW.map(func(l: String) -> String: return "letterlicht/%s#0" % l):
		waar(Platen.heeft_ding("kade", n) and Platen.ding("kade", n) != null, n + " is er")
		waar(not Platen._atlas("res://plekken/kade/dingen").has(n), "%s staat niet in het vel van verhaal 1" % n)
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "kade", "avond": true, "speler": "konijn", "maatje": Reis.SPELERS["maatje"]})
	await beelden(2)
	for d: Dictionary in Platen.plek("kade")["dingen"]: if d["id"].contains("5") and not d["id"].begins_with("vast"): gelijk(w.ding(d["id"])["naam"], "niets", "%s is er in verhaal 1 niet" % d["id"])
	for v: String in w.vlakken(): waar(not v.contains("5"), "en er is niets van aan te tikken: " + v)
	var kade: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/kade/kade.json"))
	gelijk([kade["borden"].keys(), kade.has("lucht_lijn"), kade.has("broden")], [["poort", "stad", "kruk"], false, false], "de punten van verhaal 1 zijn nog dezelfde")
	for k: String in ["kopje", "vuurtoren", "pakje"]: waar(Platen.heeft("licht", k), "plaatje van licht " + k)
	for g: String in ["lampion_wip", "lampion_uit", "bord_aan", "goud_loopt", "belletje_klein", "deur_klotst"]: waar(ResourceLoader.exists("res://geluid/%s.ogg" % g), "geluid " + g)
	ruim_op()

## Elk bord is leeg hout, helemaal in beeld, groot genoeg voor zijn woord, en elke tik erop telt. Wie er staat staat er niet voor.
func test_de_borden() -> void:
	for maat in MATEN:
		var r := await _nacht(maat)
		for b: String in BORDEN:
			if b == "blad": Kadenacht5.blad(r, "bord")
			else: Kadenacht5.blad(r, "")
			if b == "pakje": Kadenacht5.pakje(r)
			var ding: String = BORDEN[b][0]
			r.opschrift(b, BORDEN[b][1], "alles")
			await beelden(1)
			var hout := _om(r.kade["borden"][b])
			var mis := 0
			for y in range(int(hout.position.y), int(hout.end.y) + 1, 3): for x in range(int(hout.position.x), int(hout.end.x) + 1, 3): if r.wereld._wat(r.wereld.op_scherm(Vector2(x, y))) != "ding:" + ding: mis += 1
			gelijk(mis, 0, "%s: elke tik op het bord %s telt" % [maat, b])
			waar(_in_beeld(r, hout.grow(2.0)), "%s: het bord %s is helemaal in beeld" % [maat, b])
			waar(int(Opschrift._past(BORDEN[b][1], r.kade["borden"][b]["breed"], r.kade["borden"][b]["hoog"])["maat"]) >= 14, "%s is te lezen" % BORDEN[b][1])
			for d: Node2D in r.wereld.dieren().values(): waar(not d.vlak().grow(-3.0).intersects(hout), "%s staat niet voor het bord %s" % [d.wie, b])
			_zoom(r, b)
			waar(_in_beeld(r, hout.grow(2.0)), "%s: van dichtbij is het bord %s helemaal in beeld" % [maat, b])
			_zoom(r, "")
		for b: String in ["stad", "toren", "zeedeur"]:
			_zoom(r, b)
			waar(_in_beeld(r, {"stad": _om(r.kade["borden"]["stad"]).grow(4.0), "toren": Rect2(20, 48, 14, 52), "zeedeur": Rect2(138, 102, 20, 46)}[b]), "%s: van dichtbij is %s helemaal in beeld" % [maat, b])
			_zoom(r, "")
		ruim_op()

## Wat Stip noemt (het blad, het grote bord, elke pot verf tot aan zijn rand, het pakje met zijn strik) telt overal, ook als iemand ernaast staat.
func test_wat_stip_noemt() -> void:
	for maat in MATEN:
		var r := await _nacht(maat)
		Kadenacht5.pakje(r)
		Kadenacht5.potten(r)
		for q: Array in [["speler", "speler5_pot"], ["maatje", "maatje5_pot"]]: r.wereld.dier(q[0]).zet_neer(r.wereld.staplek(q[1]))
		await beelden(1)
		var plek := Platen.plek("kade")
		for q: Array in [["verfpot5_rood", ["ding:verfpot5_rood"]], ["verfpot5_geel", ["ding:verfpot5_geel"]], ["verfpot5_blauw", ["ding:verfpot5_blauw"]], ["pakje5", ["ding:pakje5", "ding:pakjebord5"]], ["stadsbord", ["ding:stadsbord"]]]:
			r.wereld.gegevens["tikbaar"] = [q[0]]
			var d: Dictionary = plek["dingen"].filter(func(e: Dictionary) -> bool: return e["id"] == q[0])[0]
			var plaat := Platen.ding("kade", _nu(r, q[0]))
			var img: Image = plaat.tex.atlas.get_image().get_region(Rect2i(plaat.tex.region))
			var hoek: Vector2 = Platen.op_plek(plek, d["x"], d["z"], d["y"]) + plaat.schuif
			var z: int = r.wereld.ding(q[0])["s"].z_index
			var mis := 0
			var telt := 0
			var buiten := 0
			for y in range(0, img.get_height(), 2): for x in range(0, img.get_width(), 2):
				if img.get_pixel(x, y).a < 0.9: continue
				var p := hoek + Vector2(x + 0.5, y + 0.5)
				if not Rect2(0, 0, maat.x, r.paneel.position.y).grow(1.0).has_point(r.wereld.op_scherm(p)): buiten += 1
				if r.wereld.dingen().values().any(func(e: Dictionary) -> bool: return e["s"].z_index > z and r.wereld._raakt_plaat(e["s"], p)): continue
				if r.wereld.dieren().values().any(func(e: Node2D) -> bool: return e.z_index > z and e.vlak().has_point(p)): continue
				telt += 1
				if not r.wereld._wat(r.wereld.op_scherm(p)) in q[1]: mis += 1
			waar(telt > 40 and mis <= telt / 60, "%s: elke tik op %s telt: %d van de %d mis" % [maat, q[0], mis, telt])
			waar(buiten < 4, "%s: %s staat helemaal in beeld: %d buiten" % [maat, q[0], buiten])
		ruim_op()

## Iedereen kan op zijn plaats, boven de balk, en niemand staat voor het grote bord.
func test_staplekken() -> void:
	for maat in MATEN:
		var r := await _nacht(maat)
		for s: String in Platen.plek("kade")["staan"]:
			if not s.contains("5"): continue
			var p: Vector2 = r.wereld.staplek(s)
			var op := Platen.op_plek(r.wereld.plek, p.x, p.y)
			waar(r.wereld.op_scherm(op).y + 4.0 < r.paneel.position.y, "%s staat boven de balk op %s" % [s, maat])
			r.wereld.dier("speler").zet_neer(p)
			waar(not r.wereld.dier("speler").vlak().grow(-3.0).intersects(_om(r.kade["borden"]["stad"])), "%s staat niet voor het grote bord" % s)
		ruim_op()

## De vier letters komen thuis, in elke volgorde. Van rechts naar links gelezen staat Chaa nooit voor Dhaal, en staat er nergens iets naars: niet in de haven, en niet op de muur.
func test_de_bootjes_en_de_muur() -> void:
	var r := await _nacht(MATEN[0], ["faa"])
	gelijk(r.kade["boot"]["thuis"].size(), 16, "zestien lantaarns in de haven")
	for l: String in ["dhaal", "chaa", "djiem"]:
		waar(Kadenacht5.lantaarn(r, l) != null, "%s zoekt nog" % l)
		var b := await Kadenacht5.draait_bij(r, l, 0.05)
		waar(b != null and b.lading == "nacht", "%s draait bij" % l)
		await Kadenacht5.vaart_binnen(r, l)
		await Kadenacht5.gaat_aan(r, l)
	gelijk(r.wereld.toneel().get_node("muurletters").aan.size(), 4, "alle vier op de muur")
	var rij: Array = r.bootjes.filter(func(b: Variant) -> bool: return is_instance_valid(b)).map(func(b: Bootje) -> Array: return [b.position.x, b.letter])
	rij.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	gelijk(rij.map(func(q: Array) -> String: return q[1]), ["dhaal", "chaa", "djiem", "faa"], "van rechts naar links")
	var grof := {}
	var lijst := ProjectSettings.globalize_path("res://").path_join("../gereedschap/woorden/grof.txt")
	if FileAccess.file_exists(lijst): for regel in FileAccess.get_file_as_string(lijst).split("\n", false): if not regel.begins_with("#"): grof[regel.get_slice("\t", 0)] = true
	var stad: Dictionary = Platen.punten("kade")["nacht5"]["stad"]
	for k in range(1, 16):
		for i in 2:
			var aan := NIEUW.filter(func(l: String) -> bool: return k & (1 << NIEUW.find(l)))
			aan.sort_custom(func(a: String, b: String) -> bool: return stad[a][i][0] > stad[b][i][0])
			for j in range(1, aan.size()):
				waar(not (aan[j - 1] == "chaa" and aan[j] == "dhaal"), "Chaa staat niet voor Dhaal: %s" % [aan])
				waar(stad[aan[j - 1]][i][0] - stad[aan[j]][i][0] >= 10, "en ze staan los van elkaar: %s" % [aan])
			for van in aan.size():
				var woord := "".join(aan.slice(van).map(func(l: String) -> String: return Woorden.letter(l)["ar"]))
				for g: String in grof: waar(not woord.begins_with(g), "%s: samen iets uit grof.txt" % [aan])
	ruim_op()

## Het goud loopt van het bord tot op de berg, op elk scherm: aan het begin zie je het hele bord, en aan het eind de bel.
func test_het_goud() -> void:
	for maat in MATEN:
		var r := await _nacht(maat)
		var s = await Stadgoud.open(r)
		await beelden(1)
		var op := func(p: Vector2) -> Vector2: return r.wereld.op_scherm(p + s.position + Vector2(0, 120))
		waar(op.call(Vector2(57, 344)).y <= r.paneel.position.y + 1.0 and op.call(Vector2(57, 302)).y >= 0.0, "%s: eerst zie je het hele bord: %s" % [maat, op.call(Vector2(57, 344))])
		waar(s.get_child_count() == 1 and s.ver == 0.0, "de naam staat erop, en er is nog geen goud")
		await s.goud()
		waar(s.ver >= Vector2(57, 323).distance_to(Vector2(204, 48)), "het goud komt tot voorbij de bel")
		waar(op.call(Vector2(204, 47)).y >= -1.0, "%s: en dan zie je de bel op de berg: %s" % [maat, op.call(Vector2(204, 47))])
		await s.dicht()
		await beelden(2)
		waar(r.wereld.toneel().get_node_or_null("stadgoud") == null, "en je bent weer op de kade")
		await Kadenacht5.naam_van_de_stad(r)
		gelijk([_nu(r, "stadsbord"), _nu(r, "poortbord")], ["stadsbord#licht", "poortbord#licht"], "de borden geven licht")
		ruim_op()
	var r := await _nacht()                                   # gaat het kind intussen weg, dan valt er niets om
	var s = await Stadgoud.open(r)
	r.stop()
	await s.goud()
	await s.dicht()
	ruim_op()

func test_lantaarntjes_toren_en_slot() -> void:
	var r := await _nacht()
	await Kadenacht5.golf(r)
	for i in 5: gelijk(_nu(r, "lampion5_%d" % i), "lampion5_%d" % i, "na de golf hangt lantaarntje %d er weer" % i)
	Kadenacht5.lantaarns(r)
	gelijk([_nu(r, "wielamp5_rana"), _nu(r, "wielamp5_nabil")], ["wielamp5_rana", "wielamp5_nabil"], "twee lantaarns; de derde brandt in de toren")
	await Kadenacht5.lampjes(r, false)
	gelijk([_nu(r, "lampion5_0"), _nu(r, "tafel5"), _nu(r, "schijnsel5")], ["lampion5_0#uit", "tafel5#leeg", "niets"], "alles gaat uit, en de tafel is leeg")
	await Kadenacht5.ramen(r)
	gelijk(_nu(r, "toren5"), "toren5#5", "vijf ramen gloeien")
	r.opschrift("vlag", "chajr", "alles")
	Kadenacht5.slot(r)
	gelijk([_nu(r, "toren5"), _nu(r, "stadsbord")], ["toren5#laag", "stadsbord#licht"], "een tree lager, en het grote bord in goud")
	waar(_nu(r, "zeemuur5").begins_with("zeemuur5#glim"), "en de zesde deur glimt")
	gelijk(r._opschriften["vlag"].visible, false, "van het vlaggetje blijven geen losse letters hangen")
	Kadenacht5.zet(r, NIEUW)
	gelijk([_nu(r, "tafel5"), _nu(r, "toren5")], ["tafel5#leeg", "toren5#laag"], "komt het kind terug, dan staat het nog zo")
	ruim_op()

## Het belletje hangt aan de stok, en doet de lantaarntjes mee. Staat het pakje er, dan hangt er geen touw: daar staat de bakker. Zij en Baba zijn dan allebei te zien.
func test_het_belletje_en_het_pakje() -> void:
	for maat in MATEN:
		var r := await _nacht(maat)
		Kadenacht5.luidt(r)
		await beelden(1)
		waar(r.bel().hangt() and r.vlakken().has("ding:touw"), "%s: het touw hangt er" % maat)
		Kadenacht5.pakje(r)
		Kadenacht5.potten(r)
		await beelden(2)
		waar(not r.bel().hangt() and not r.vlakken().has("ding:touw"), "%s: met het pakje is het weg" % maat)
		Kadenacht5.luidt(r)
		waar(not r.bel().hangt(), "en het komt niet terug zolang dat er staat")
		r.zet("bakker", "kade/bakker5_pakje", {"plaat": "bakker@vlag"})
		r.zet("baba", "kade/baba5")
		await beelden(2)
		for wie: String in ["bakker", "baba"]:
			var d: Node2D = r.wereld.dier(wie)
			var kop := Rect2(d.vlak().position + Vector2(d.vlak().size.x * 0.25, d.vlak().size.y * 0.3), d.vlak().size * Vector2(0.5, 0.25))
			for id: String in ["pakje5", "pakjebord5", "verfpot5_geel", "verfpot5_blauw"]:
				var e: Dictionary = r.wereld.ding(id)
				waar(e["s"].z_index < d.z_index or not range(3).any(func(k: int) -> bool: return r.wereld._raakt_plaat(e["s"], kop.position + kop.size * Vector2(k * 0.5, 0.5))), "%s: %s staat niet voor de kop van %s" % [maat, id, wie])
		Kadenacht5.pakje(r, "weg")
		Kadenacht5.luidt(r)
		waar(r.bel().hangt(), "is het pakje weg, dan hangt het er weer")
		ruim_op()
