# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De leeszaal, in drie lichten: kloppen de punten in leeszaal.json met het beeld, past elk woord op zijn bord, staat er niemand voor, en gaan de lampen een voor een aan?
const DINGEN := ["raam", "luiken", "laarzen", "boeken", "laars", "deur", "ladder", "gordijn", "nachtbord", "lamp_1", "lamp_2", "lamp_3", "lamp_4", "balie", "baliebord", "koektrommel", "deksel", "dadelzak", "tafel", "boek",
	"karretje", "toeter", "leitje", "sok", "meeuw", "krab", "kikker"]
const BEELDJES := ["raam#0", "raam#lichtje", "raam#open", "luiken#dicht", "luiken#half", "luiken#open", "laarzen#0", "laarzen#wip", "boeken#0", "boeken#val1", "boeken#val2", "boeken#val3", "boeken#om", "laars#0", "laars#schuin",
	"laars#om", "deur#open", "deur#dicht", "deur#luik", "deur#klem", "ladder", "gordijn#open", "gordijn#wiebel0", "gordijn#wiebel1", "gordijn#val0", "gordijn#val1", "gordijn#dicht", "gordijn#kier", "nachtbord#nacht",
	"nachtbord#draai0", "nachtbord#draai1", "nachtbord#draai2", "nachtbord#dag", "nachtbord#nachtlicht", "nachtbord#daglicht", "lamp_1#uit", "lamp_1#aan", "lamp_4#uit", "lamp_4#aan", "baliebord", "baliebord#licht",
	"koektrommel#0", "koektrommel#wipt", "koektrommel#zonder", "koektrommel#koekjes", "koektrommel#om", "koektrommel#licht", "koektrommel#rammelt0", "koektrommel#rammelt1", "deksel", "dadelzak", "boek#dicht", "boek#los",
	"boek#gaat0", "boek#gaat1", "boek#open", "boek#goud", "boek#leeg", "boek#slaat0", "boek#slaat1", "boek#slaat2", "karretje", "toeter#0", "toeter#stoot0", "toeter#stoot1", "leitje", "sok#in", "sok#vliegt", "sok#ligt",
	"meeuw#zit", "meeuw#vis", "meeuw#tikt", "meeuw#vlieg0", "meeuw#vlieg1", "meeuw#glijdt", "krab#zit", "krab#doet0", "kikker#zit", "kikker#doet0"]
const STRAKS := ["deksel", "dadelzak", "karretje", "toeter", "leitje", "sok", "meeuw", "krab", "kikker"]      ## die zijn er pas als het verhaal dat zegt
const STAAN := ["speler", "maatje", "grotetrap", "leeuw_balie", "leeuw_boek", "rana_kar", "rana_trommel", "rana_deur", "nabil_balie", "nabil_deur", "speler_opzij", "maatje_opzij", "stip_boek", "stip_balie", "stip_baliebord",
	"stip_koektrommel", "stip_gordijn", "stip_nachtbord", "stip_laars", "stip_deur", "stip_grotetrap", "stip_raam", "stip_toeter", "stip_ladder"]
## Van binnen is een bord minstens zo groot (docs/VERHAAL-3.md, "Hoe groot"): kleiner, en het gat in het rondje loopt dicht. Daarna: welke woorden erop komen.
const BORDEN := {"boek": [53, 25, ["kitaab"]], "balie": [72, 34, ["man_anta", "man_anti"]], "trommel": [15, 24, ["laa"]], "gordijn": [31, 30, ["lajl", "jawm"]]}
const HANGT_OP := {"boek": ["boek", ["boek#dicht", "boek#los"]], "balie": ["baliebord", ["baliebord", "baliebord#licht"]], "trommel": ["koektrommel", ["koektrommel#0", "koektrommel#licht"]],
	"gordijn": ["nachtbord", ["nachtbord#nacht", "nachtbord#dag", "nachtbord#nachtlicht", "nachtbord#daglicht"]], "leitje": ["leitje", ["leitje"]]}
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
## Deze liggen in beeld ook over elkaar: de meeuw zit voor het raam, en de sok zit in de mond van de toeter, die voor een hoek van het boek hangt. Wat je ziet wint.
const SAMEN := [["ding:gordijn", "ding:meeuw"], ["ding:sok", "ding:toeter"], ["ding:boek", "ding:sok"]]

var zaal: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/leeszaal/leeszaal.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _vak(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))

static var _kas := {}
func _beeld(naam: String) -> Image:
	if not _kas.has(naam):
		var q := Platen.ding("leeszaal", naam)
		_kas[naam] = q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
	return _kas[naam]

func _ding(id: String) -> Dictionary: return Platen.plek("leeszaal")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("leeszaal"), d["x"], d["z"], d["y"]) + Platen.ding("leeszaal", naam).schuif

func _pixel(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(naam)
	var q := Vector2i((p - _hoek(id, naam)).floor())
	return img.get_pixelv(q) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) else Color(0, 0, 0, 0)

## Welk deel van dit vak (kunstpixels) dit dier bedekt.
func _ervoor(d: Node2D, vak: Rect2) -> float:
	var img: Image = (d.lijf().texture as AtlasTexture).atlas.get_image().get_region(Rect2i((d.lijf().texture as AtlasTexture).region))
	var hoek: Vector2 = d.vlak().position
	var n := 0
	for y in range(int(vak.position.y), int(vak.end.y)):
		for x in range(int(vak.position.x), int(vak.end.x)):
			var q := Vector2i((Vector2(x, y) - hoek).floor())
			if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) and img.get_pixelv(q).a > 0.5: n += 1
	return n / vak.get_area()

func _wereld(maat := MATEN[0], gegevens := {}) -> Scherm:
	var h := await hoofd(maat)
	Staat.begin_van(12)
	var w := await h.ga("wereld", {"plek": "leeszaal", "speler": "konijn", "maatje": Stipje.PLAAT}.merged(gegevens, true))
	var p := Paneel.new()                                    # zo hoog is de balk met Stip en de tas, met twee rijen
	w.hang_op(p)
	p.leg()
	w.zet_vrij(maat.y - p.nodig(maat.x))
	await beelden(3)
	return w

## Hoe het erbij staat: "begin" donker, met een dicht boek; "toeter" de kar staat er; "middag" zoals in hoofdstukje 14.
func _stand(w: Scherm, hoe: String) -> void:
	if hoe != "begin":
		for q: Array in [["luiken", "luiken#open"], ["boek", "boek#goud"], ["karretje", "karretje"], ["toeter", "toeter#0"], ["leitje", "leitje"], ["sok", "sok#in"]]: w.zet_beeld(q[0], q[1])
	if hoe == "middag": for q: Array in [["meeuw", "meeuw#vis"], ["krab", "krab#zit"], ["kikker", "kikker#zit"], ["dadelzak", "dadelzak"], ["nachtbord", "nachtbord#dag"]]: w.zet_beeld(q[0], q[1])
	w._zak_rand.z = -INF

func test_alles_is_er() -> void:
	var p := Platen.plek("leeszaal")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("leeszaal", n), "beeldje " + n)
	for s: String in STAAN: waar(p["staan"].has(s), "staplek " + s)
	for id: String in STRAKS: gelijk(_ding(id)["plaat"], "niets", id + " is er nog niet")
	waar(Platen.beeld("leeszaal", "boven") != null, "wat er op een lange telefoon boven te zien is")
	gelijk(p["uitgangen"].map(func(u: Dictionary) -> String: return u["naar"]), ["grotetrap"], "uitgangen")
	for k: String in ["borden", "laars", "ladder", "deur", "sok", "mondje", "meeuw", "licht", "zoom", "zwaai"]: waar(zaal.has(k), "leeszaal.json: " + k)
	for k: String in ["boek", "balie", "trommel", "gordijn", "laars", "deur", "raam", "toeter"]: waar(zaal["zoom"].has(k), "zoom." + k)

func test_niet_te_zwaar() -> void:
	var som := 0
	for f: String in DirAccess.get_files_at("res://plekken/leeszaal"):
		if f.get_extension() in ["png", "json"]: som += FileAccess.get_file_as_bytes("res://plekken/leeszaal/" + f).size()
	waar(som < 150 * 1024, "%d kB" % (som / 1024))

## Alles waar je op tikt is groot genoeg voor een vinger, en ligt niet over iets anders heen.
func test_tikvlakken() -> void:
	for maat in MATEN:
		for stand: String in ["begin", "toeter", "middag"]:
			var w := await _wereld(maat, {"speler": "", "maatje": ""})
			_stand(w, stand)
			await beelden(3)
			var v: Dictionary = w.vlakken()
			var moet: Array = ["boek", "laars", "ladder", "koektrommel", "gordijn", "nachtbord", "baliebord", "lamp"]
			if stand != "begin": moet = moet + ["toeter", "sok"]
			if stand == "middag": moet = moet + ["meeuw", "krab", "kikker", "dadelzak"]
			for id: String in moet: waar(v.has("ding:" + id), "%s is aan te tikken (%s, %s)" % [id, stand, maat])
			for a: String in v:
				waar(v[a].size.x >= 47.5 and v[a].size.y >= 47.5, "%s is groot genoeg (%s, %s): %s" % [a, stand, maat, v[a].size])
				for b: String in v:
					if a >= b or [a, b] in SAMEN or [b, a] in SAMEN: continue
					waar(not v[a].grow(-0.5).intersects(v[b]), "%s en %s liggen niet over elkaar (%s, %s): %s en %s" % [a, b, stand, maat, v[a], v[b]])
			ruim_op()

## Het hout is leeg en een kleur, precies waar leeszaal.json zegt dat de letters komen, en elk woord past er groot genoeg op. Ook als het bord licht geeft, en op zijn andere kant.
func test_borden() -> void:
	for wie: String in HANGT_OP:
		var b: Dictionary = zaal["borden"][wie]
		if BORDEN.has(wie):
			waar(b["breed"] >= BORDEN[wie][0] and b["hoog"] >= BORDEN[wie][1] and b["helling"] == 0, "bord %s is groot genoeg: %s bij %s" % [wie, b["breed"], b["hoog"]])
			for woord: String in BORDEN[wie][2]:
				if not Woorden.woord(woord).is_empty(): waar(Schrift.woord(woord).past(Vector2(b["breed"], b["hoog"])) >= 20, "%s staat groot genoeg op %s (%d)" % [woord, wie, Schrift.woord(woord).past(Vector2(b["breed"], b["hoog"]))])
		for naam: String in HANGT_OP[wie][1]:
			var vak := _om(b).grow(-0.5)
			var kleuren := {}
			for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[_pixel(HANGT_OP[wie][0], naam, Vector2(x + 0.5, y + 0.5))] = true
			gelijk(kleuren.size(), 1, "kleuren op het lege " + naam)
			waar(kleuren.keys()[0].a == 1.0 and kleuren.keys()[0].get_luminance() < 0.4, naam + " is donker")
	# ver genoeg uit elkaar: ook hun lijsten raken elkaar niet
	var vier := BORDEN.keys()
	for a: String in vier: for b: String in vier: if a < b: waar(not _om(zaal["borden"][a]).grow(5.0).intersects(_om(zaal["borden"][b]).grow(5.0)), "het bord %s hangt los van %s" % [a, b])

## De laars heeft de vorm van Laam: leg de letter eroverheen, en elk punt midden op zijn lijn ligt op de laars. Er steekt niets ver buiten de letter uit.
func test_de_laars_is_laam() -> void:
	var lijn := Schrijver.romp("laam_los")[0]
	var doos := Schrijver.kader(Schrijver.romp("laam_los")).grow(LetterFiguur.DIK)
	var vak := _vak(zaal["laars"]["vak"])
	var raak := 0
	var op: Array[Vector2] = []
	for u in lijn:
		var p := vak.position + (u - doos.position) / doos.size * vak.size
		op.append(p)
		raak += int(_pixel("laars", "laars#0", p).a > 0.95)
	waar(raak >= lijn.size() - 3, "%d van de %d punten liggen op de laars" % [raak, lijn.size()])
	var img := _beeld("laars#0")
	var ver := 0.0
	for y in img.get_height(): for x in img.get_width():
		if img.get_pixel(x, y).a < 0.95: continue
		var p := _hoek("laars", "laars#0") + Vector2(x + 0.5, y + 0.5)
		ver = maxf(ver, op.reduce(func(m: float, q: Vector2) -> float: return minf(m, q.distance_to(p)), INF))
	waar(ver < 8.5, "de laars steekt nergens ver buiten de letter: %.1f" % ver)
	var f := LetterFiguur.maak("laam", 66.0)
	waar(absf(vak.size.aspect() - f.vlak().size.aspect()) < 0.04, "het vak heeft de vorm van de letter: %.2f en %.2f" % [vak.size.aspect(), f.vlak().size.aspect()])
	f.free()

# ------------------------------------------------------------------ iedereen op zijn plek

func test_niemand_voor_een_bord() -> void:
	for q: Array in [
		["12, het begin", "begin", [["maatje", "maatje"], ["speler", "speler"], ["leeuw", "leeuw_balie"]], ["boek", "balie", "trommel", "gordijn"]],
		["12, de toeter", "toeter", [["maatje", "maatje"], ["speler", "speler"], ["leeuw", "leeuw_balie"], ["rana", "rana_kar"]], ["balie", "trommel", "gordijn", "leitje"]],
		["12, de trommel", "toeter", [["maatje", "maatje"], ["speler", "speler"], ["leeuw", "leeuw_balie"], ["rana", "rana_trommel"]], ["balie", "trommel", "gordijn"]],
		["14, Nabil leest", "middag", [["maatje", "maatje_opzij"], ["speler", "speler_opzij"], ["leeuw", "leeuw_balie"], ["nabil", "nabil_balie"]], ["balie", "trommel", "gordijn"]]]:
		var w := await _wereld()
		_stand(w, q[1])
		var allen := []
		for z: Array in q[2]:
			if z[0] in ["speler", "maatje"]: w.dier(z[0]).zet_neer(w.staplek(z[1]))
			else: w.zet_dier({"id": z[0], "plaat": z[0], "staplek": z[1]})
			allen.append(w.dier(z[0]))
		await beelden(2)
		for d: Node2D in allen:
			for b: String in q[3]: waar(_ervoor(d, _om(zaal["borden"][b])) < 0.03, "%s: %s staat niet voor het bord %s (%.2f)" % [q[0], d.wie, b, _ervoor(d, _om(zaal["borden"][b]))])
			if d.wie != "leeuw": waar(d.vlak().position.x > -6.0 and d.vlak().end.x < 278.0, "%s: %s staat in beeld: %s" % [q[0], d.wie, d.vlak()])
		ruim_op()

## Wie op de vloer staat kan daar ook komen, en op elke maat past iedereen met alle borden boven de balk.
func test_staplekken_en_maten() -> void:
	var w := await _wereld()
	for naam: String in Platen.plek("leeszaal")["staan"]:
		if naam.begins_with("leeuw"): continue
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		waar(await w.loop("speler", naam), naam + " is te belopen")
	ruim_op()
	for maat in MATEN:
		w = await _wereld(maat)
		_stand(w, "middag")
		await beelden(3)
		var onder: float = minf(maat.y, w._vrij_tot)
		for s: String in Platen.plek("leeszaal")["staan"]:
			var p: Array = Platen.plek("leeszaal")["staan"][s]
			var y: float = w.op_scherm(Platen.op_plek(w.plek, p[0], p[1])).y
			waar(y <= onder, "%s staat in beeld op %s: %d van %d" % [s, maat, y, onder])
		for b: String in zaal["borden"]: waar(w.op_scherm(_om(zaal["borden"][b]).position).y > 0.0 and w.op_scherm(_om(zaal["borden"][b]).end).y < onder, "het bord %s is te zien op %s" % [b, maat])
		ruim_op()

## Stip klimt over de sporten, en komt weer op de vloer uit.
func test_ladder() -> void:
	var klim: Array = zaal["ladder"]["klim"]
	for q: Array in klim.slice(2): waar(range(-3, 4).any(func(dy: int) -> bool: return _pixel("ladder", "ladder", _v(q) + Vector2(0, dy)).a > 0.9), "%s is op een sport" % [q])
	for rij: Array in [klim, zaal["ladder"]["glij"]]: for i in range(1, rij.size()): waar(_v(rij[i]).distance_to(_v(rij[i - 1])) < 32.0, "zonder sprongen: %s" % [rij[i]])
	gelijk(klim[-1], zaal["ladder"]["glij"][0], "ze glijdt vanaf waar ze zat")
	var w := await _wereld(MATEN[0], {"speler": "", "maatje": ""})
	for q: Array in [klim[0], zaal["ladder"]["glij"][-1]]: waar(w.vrij(Platen.van_plek(w.plek, _v(q))), "%s is op de vloer" % [q])
	ruim_op()

func test_grapjes() -> void:
	var w := await _wereld()
	_stand(w, "middag")
	for g: Dictionary in Platen.plek("leeszaal")["grapjes"]:
		var was: String = w.ding(g["ding"])["naam"]
		await w.speel_grapje(g["id"])
		gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
		if g["ding"] != "meeuw": gelijk(w.ding(g["ding"])["naam"], was, g["id"] + " staat er weer zoals het stond")
	ruim_op()

# ------------------------------------------------------------------ het licht

func test_licht() -> void:
	gelijk(Zaallicht.zet(null, "donker"), null, "zonder plek gebeurt er niets")
	var w := await _wereld()
	var z := Zaallicht.zet(w, "donker")
	gelijk(Zaallicht.zet(w, "donker"), z, "er is er maar een")
	waar(z._laag.visible and z._laag.z_index < 3000 and z._laag.z_index > w.dier("speler").z_index, "de donkere laag ligt over iedereen, en onder de letters op de borden")
	for i in 4: gelijk(w.ding("lamp_%d" % (i + 1))["naam"], "lamp_%d#uit" % (i + 1), "lamp %d is uit" % (i + 1))
	var klonk := []
	await Zaallicht.naar(w, "aan", 1.0, func(nr: int) -> void: klonk.append(nr))
	gelijk(klonk, [1, 2, 3, 4], "de lampen gaan een voor een aan")
	for i in 4: gelijk(w.ding("lamp_%d" % (i + 1))["naam"], "lamp_%d#aan" % (i + 1), "lamp %d brandt" % (i + 1))
	waar(not z._laag.visible, "en dan is er geen laag meer")
	await Zaallicht.naar(w, "middag", 1.0)
	waar(z._zon == 1.0 and z._laag.visible, "de zon schijnt door het raam")
	gelijk(w.ding("lamp_2")["naam"], "lamp_2#uit", "en dan zijn de lampen uit")
	await Zaallicht.streep(w, [164, 222])
	await Zaallicht.naar(w, "donker", 0.4)
	gelijk([z.stand, z._zon], ["donker", 0.0], "het gordijn valt dicht")
	# de punten horen bij het beeld: elke bol, de sterren in de luiken en het glas
	for i in 4: waar(_pixel("lamp_%d" % (i + 1), "lamp_%d#aan" % (i + 1), _v(zaal["licht"]["lampen"][i])).get_luminance() > 0.85, "daar brandt lamp %d" % (i + 1))
	for q: Array in zaal["licht"]["sterren"]: waar(_pixel("luiken", "luiken#dicht", _v(q)).get_luminance() > 0.75, "door het luik piept licht: %s" % [q])
	ruim_op()

## In het echt, met de klok: de lampen gaan na elkaar aan, en wie intussen weggaat laat niets hangen.
func test_licht_met_de_klok() -> void:
	var w := await _wereld()
	Zaallicht.zet(w, "donker")
	Hoofd.rust = false
	var wanneer := []
	await Zaallicht.naar(w, "aan", 0.6, func(nr: int) -> void: wanneer.append([nr, Time.get_ticks_msec()]))
	gelijk(wanneer.map(func(q: Array) -> int: return q[0]), [1, 2, 3, 4], "een voor een")
	waar(wanneer[3][1] - wanneer[0][1] > 150, "met tijd ertussen: %s" % [wanneer])
	await Zaallicht.naar(w, "donker", 0.2)
	gelijk(w.ding("lamp_1")["naam"], "lamp_1#uit", "en weer uit")
	await Zaallicht.streep(w, [164, 222], 0.1)
	Hoofd.rust = true
	ruim_op()

# ------------------------------------------------------------------ kant en klaar voor een hoofdstukje

func _regie(rust := true, maat := MATEN[0]) -> Regie:
	var h := await hoofd(maat)
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 12
	Staat.begin_van(12)
	r.plekken = {"leeszaal": func() -> void: Zaallicht.zet(r.wereld, "donker")}
	await r.begin("leeszaal")
	Hoofd.rust = rust
	return r

func _naam(r: Regie, id: String) -> String: return r.wereld.ding(id)["naam"]

## Alles wat Zaaldingen kan, na elkaar: het staat daarna zoals het hoort, en er blijft niets hangen. Ook met de klok.
func test_zaaldingen() -> void:
	for rust: bool in [true, false]:
		var r := await _regie(rust)
		await Zaaldingen.boek_open(r)
		gelijk(_naam(r, "boek"), "boek#open", "het boek valt open")
		await Zaaldingen.bladzijde(r, "goud")
		gelijk(_naam(r, "boek"), "boek#goud", "er slaat een bladzijde om")
		await Zaaldingen.licht_aan(r, 0.4)
		gelijk([_naam(r, "luiken"), _naam(r, "lamp_3")], ["luiken#open", "lamp_3#aan"], "het licht is aan")
		await Zaaldingen.laars_om(r)
		gelijk([_naam(r, "laars"), _naam(r, "boeken")], ["laars#0", "boeken#0"], "de laars en de boeken staan er weer")
		await Zaaldingen.laarzen_wippen(r)
		await Zaaldingen.laars_weg(r)
		waar(not r.wereld.ding("laars")["s"].visible or _naam(r, "laars") == "", "de laars is een letter")
		gelijk(_naam(r, "boeken"), "boeken#om", "en zijn boeken liggen om")
		var was: Vector2 = r.wereld.dier("maatje").voet()
		await Zaaldingen.ladder(r)
		waar(r.wereld.dier("maatje").voet().distance_to(was) < 12.0, "Stip staat weer waar ze stond: %s" % r.wereld.dier("maatje").voet())
		waar(r.wereld.dier("maatje").houding == "", "en ze klimt niet meer")
		r.opschrift("trommel", "laa", "alles")
		await Zaaldingen.deksel(r, "zonder")
		waar(r.borden().all(func(o: Opschrift) -> bool: return o.woord != "laa" or not o.visible), "zonder deksel zie je zijn woord ook niet")
		await Zaaldingen.deksel(r, "dicht")
		waar(r.borden().any(func(o: Opschrift) -> bool: return o.woord == "laa" and o.visible), "en met deksel weer wel")
		for q: Array in [["zonder", "koektrommel#zonder"], ["koekjes", "koektrommel#koekjes"], ["om", "koektrommel#om"], ["dicht", "koektrommel#0"]]:
			await Zaaldingen.deksel(r, q[0])
			gelijk(_naam(r, "koektrommel"), q[1], "het deksel: " + q[0])
		await Zaaldingen.rammel(r)
		gelijk(_naam(r, "koektrommel"), "koektrommel#0", "de trommel staat weer stil")
		for q: Array in [["karretje", "karretje"], ["toeter", "toeter#0"], ["leitje", "leitje"]]: r.beeld(q[0], q[1])
		await Zaaldingen.sok(r, true)
		gelijk(_naam(r, "sok"), "sok#in", "de sok zit in de hoorn")
		await Zaaldingen.sok(r, false)
		waar(_naam(r, "sok") == "" or not r.wereld.ding("sok")["s"].visible, "en hij is er weer uit")
		r.beeld("meeuw", "meeuw#vis")
		await Zaaldingen.meeuw_op_alif(r)
		var vogel: Sprite2D = r.wereld.toneel().get_node_or_null(Zaaldingen.MEEUW)
		waar(vogel != null and vogel.position == _v(zaal["meeuw"]["alif"]) and vogel.z_index > 3000, "de meeuw zit op Alif, voor de letters")
		await Zaaldingen.meeuw_weg(r)
		waar(r.wereld.toneel().get_node_or_null(Zaaldingen.MEEUW) == null and _naam(r, "raam") == "raam#0", "en ze is weer weg")
		await Zaaldingen.gordijn(r, true)
		gelijk([_naam(r, "gordijn"), _naam(r, "lamp_1"), Zaallicht.zet(r.wereld, "donker").stand], ["gordijn#dicht", "lamp_1#uit", "donker"], "het gordijn is dicht, en alle lampen zijn uit")
		await Zaaldingen.kier(r)
		gelijk(_naam(r, "gordijn"), "gordijn#dicht", "na de streep zon is het weer dicht")
		await Zaaldingen.bord_om(r, "dag", "jawm")
		gelijk(_naam(r, "nachtbord"), "nachtbord#dag", "het bord staat op dag")
		waar(r.borden().any(func(o: Opschrift) -> bool: return o.woord == "jawm" and o.is_wakker()), "en er staat jawm op, wakker")
		await Zaaldingen.gordijn(r, false)
		gelijk(_naam(r, "gordijn"), "gordijn#open", "en het gordijn is weer open")
		await Zaaldingen.bord_om(r, "nacht", "lajl")
		gelijk(_naam(r, "nachtbord"), "nachtbord#nacht", "en weer terug")
		Hoofd.rust = true
		ruim_op()

## Van dichtbij staat waar het om gaat helemaal in beeld, boven de balk: op elke telefoon en tablet.
func test_van_dichtbij() -> void:
	var wat := {"boek": Rect2(120, 202, 90, 60), "balie": _om(zaal["borden"]["balie"]).grow(4.0), "trommel": Rect2(86, 171, 28, 50), "gordijn": _om(zaal["borden"]["gordijn"]).grow(4.0),
		"raam": Rect2(142, 148, 44, 48), "laars": _vak(zaal["laars"]["vak"]).grow(3.0), "deur": Rect2(223, 108, 45, 106), "toeter": Rect2(192, 238, 76, 70)}
	for maat in MATEN:
		var r := await _regie(true, maat)
		_stand(r.wereld, "toeter")
		await beelden(3)
		for naam: String in wat:
			r.zoom("")                                       # anders schuift het beeld er langzaam heen
			await beelden(2)
			r.zoom(naam)
			await beelden(2)
			var linksboven: Vector2 = r.wereld.op_scherm(wat[naam].position)
			var hier := Rect2(linksboven, r.wereld.op_scherm(wat[naam].end) - linksboven)
			var vrij := Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y).grow(1.0)
			waar(vrij.encloses(hier), "%s staat helemaal in beeld op %s: %s in %s" % [naam, maat, hier, vrij])
		r.zoom("")
		ruim_op()
