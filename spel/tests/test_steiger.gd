# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## De steiger: kloppen de punten in steiger.json met het beeld, telt een tik op precies dat wat Stip noemt, staat het overal helemaal in beeld, en past elk woord op zijn bord? In hoofdstukje 27 (de boot op het blok) en in 28 (de kist).
const DINGEN := ["toren", "zwerm", "nevel", "glinster", "haak", "sleutel", "ton", "toeter", "boot", "mast", "zeil", "blok", "plons", "dana", "paal", "paalbord", "nestkaart", "krijtlijn", "kistdoek", "tafeltje", "lijst", "honingpot", "petkaart", "kist", "touw", "mand", "mand28", "schelpenmand"]
const BEELDJES := ["boot#blok", "boot#blok_licht", "boot#glijdt0", "boot#glijdt1", "boot#water", "boot#water_licht", "mast#blok", "mast#water", "zeil#blok", "zeil#glijdt0", "zeil#water", "plons#0", "plons#3", "paalbord", "paalbord#licht", "nestkaart", "sleutel#0", "sleutel#links", "sleutel#rechts", "sleutel#weg", "sleutel#licht",
	"toeter#0", "toeter#stoot0", "toeter#stoot1", "kistdoek#0", "kistdoek#rammel0", "kistdoek#rammel1", "lijst", "lijst#krast0", "lijst#krast1", "honingpot#dicht", "honingpot#damp", "honingpot#wip", "honingpot#open", "honingpot#kaart", "petkaart", "petkaart#licht", "kist#dicht", "kist#rammel0", "kist#rammel1", "kist#sleutel",
	"kist#kier", "kist#open", "kist#leeg", "kist#muis", "kist#muis_kauwt0", "kist#muis_kauwt1", "kist#licht", "touw#rol", "touw#boeg", "mand#0", "mand#1", "mand#zucht", "mand#om", "mand#leeg", "mand#licht", "mand28#leeg", "mand28#licht", "schelpenmand", "schelpenmand#wip1", "schelpenmand#wip2", "dana#0", "dana#5", "krijtlijn", "blok"]
const STRAKS := ["sleutel", "toeter", "plons", "dana", "nestkaart", "krijtlijn", "kistdoek", "honingpot", "petkaart", "kist", "touw", "mand28"]      ## die zijn er pas als het verhaal ze neerzet
## Elk bord: het ding met het hout, hoe het er dan bij staat, en welk woord erop komt.
const BORDEN := {"zeil": ["zeil#blok", "nahnoe_hoenaa"], "zeil28": ["zeil#water", "nahnoe_hoenaa"], "boeg": ["boot#blok", "qaarib"], "boeg28": ["boot#water_licht", "qaarib"], "paal": ["paalbord", "laqlaq"], "nest": ["nestkaart", "oessj"], "kaartje": ["honingpot#kaart", "sjoekran"],
	"mand": ["mand#leeg", "qalb"], "mand28": ["mand28#licht", "kalb"], "kist": ["kist#dicht", "djabal"], "sleutel": ["sleutel#0", "miftaah"], "pet": ["petkaart", "fataha"]}
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
## "Waar Stip op wijst" en "Waar je op kunt tikken" in VERHAAL-6.md: wat ze noemt, de platen die daarbij horen, en welke tik telt.
const WIJST_27 := {
	"de paal": [["paal", "paalbord"], ["ding:paal", "ding:paalbord"]],
	"de boot": [["boot", "mast", "zeil"], ["ding:boot", "ding:mast", "ding:zeil"]],
	"de honing": [["honingpot"], ["ding:honingpot"]],
	"de mand": [["mand"], ["ding:mand"]],
	"de lijst": [["lijst"], ["ding:lijst", "dier:nabil"]],
	"de schelpen": [["schelpenmand"], ["ding:schelpenmand"]],
	"de toeter": [["toeter"], ["ding:toeter"]],
	"de grote kist": [["kistdoek"], ["ding:kistdoek"]],
}
const WIJST_28 := {
	"de kist": [["kist"], ["ding:kist"]],
	"de sleutel": [["sleutel", "haak"], ["ding:sleutel"]],
	"het kaartje aan de pet": [["petkaart"], ["ding:petkaart", "dier:nabil"]],
	"het kaartje aan haar poot": [["nestkaart"], ["ding:nestkaart", "dier:qamar", "ding:paalbord"]],
	"de mand bij Nabil": [["mand28"], ["ding:mand28"]],
	"het touw": [["touw"], ["ding:touw"]],
}
## Zo staat alles erbij als er het meest te zien is.
const VOL_27 := {"honingpot": "honingpot#kaart", "toeter": "toeter#0", "mand": "mand#0", "kistdoek": "kistdoek#0"}
const VOL_28 := {"petkaart": "petkaart#licht", "kist": "kist#open", "touw": "touw#rol"}

var plek: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/steiger/steiger.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek("steiger")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]
func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("steiger"), d["x"], d["z"], d["y"]) + Platen.ding("steiger", naam).schuif

## Alles wat er van dit beeldje te zien is, als punten op de plek.
func _punten(id: String, naam: String, stap := 1) -> Array[Vector2]:
	var img := _beeld(Platen.ding("steiger", naam))
	var hoek := _hoek(id, naam)
	var uit: Array[Vector2] = []
	for y in range(0, img.get_height(), stap): for x in range(0, img.get_width(), stap): if img.get_pixel(x, y).a > 0.5: uit.append(hoek + Vector2(x + 0.5, y + 0.5))
	return uit

func _dekt(d: Node2D, p: Vector2) -> bool:
	var tex := d.lijf().texture as AtlasTexture
	var q := Vector2i((p - (d.vlak() as Rect2).position).floor())
	return Rect2i(Vector2i.ZERO, Vector2i(tex.region.size)).has_point(q) and tex.atlas.get_image().get_pixelv(Vector2i(tex.region.position) + q).a > 0.5

func _ervoor(d: Node2D, vak: Rect2) -> int:
	var n := 0
	for y in range(int(vak.position.y), int(vak.end.y), 2): for x in range(int(vak.position.x), int(vak.end.x), 2): if _dekt(d, Vector2(x + 0.5, y + 0.5)): n += 4
	return n

## De plek met iedereen erbij: in 27 Qamar nog aan de voet van de paal, in 28 erbovenop. dag: 27 of 28.
func _wereld(maat := MATEN[0], dag := 27, leeg := false) -> Scherm:
	var h := await hoofd(maat)
	var w := await h.ga("wereld", {"plek": "steiger", "speler": "" if leeg or dag == 28 else "konijn", "maatje": "" if leeg or dag == 28 else Reis.SPELERS["maatje"]})
	w.zet_vrij(maat.y - maxf(maat.y - 324.0 * maat.x / 270.0, 228.0 * maat.x / 480.0 if maat.x < 600 else 260.0))
	if dag == 28: for d: String in Steiger.VAN_28: w.zet_beeld(d, Steiger.VAN_28[d])
	if not leeg:
		if dag == 28:
			w.zet_dier({"id": "speler", "plaat": "konijn", "staplek": "speler28"})
			w.zet_dier({"id": "maatje", "plaat": Reis.SPELERS["maatje"], "staplek": "maatje28"})
			w.zet_dier({"id": "qamar", "plaat": "ooievaar", "staplek": "qamar_paal", "houding": "een_poot"})
		w.zet_dier({"id": "nabil", "plaat": "nabil", "staplek": "nabil28" if dag == 28 else "nabil"})
	await beelden(3)
	w._zoom.x = 1.0                                            # de camera staat stil: anders hangt het van de drukte af wat er nog net in beeld is
	w._zet_camera()
	return w

func test_alles_is_er() -> void:
	var p := Platen.plek("steiger")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("steiger", n), "beeldje " + n)
	for s: String in ["speler", "maatje", "speler28", "maatje28", "kist", "qamar", "qamar_honing", "qamar_paal", "qamar_kist", "nabil", "nabil28", "nabil_boot", "nabil_sleutel", "qamar_vooraan", "hond_rolt", "hond_mand", "hond_nabil", "hond_mand28", "boot_speler", "boot_maatje", "boot_qamar"]: waar(p["staan"].has(s), "staplek " + s)
	for id: String in ["paal", "boot", "zeil", "mand", "honingpot", "lijst", "schelpenmand", "toeter", "kistdoek", "kist", "sleutel", "petkaart", "touw", "nestkaart", "mand28", "dana"]: waar(p["staan"].has("stip_" + id), "Stip kan wijzen naar " + id)
	for id: String in STRAKS: waar(_beeld(Platen.ding("steiger", _ding(id)["beeld"][0])).get_used_rect().size == Vector2i.ZERO, id + " is er nog niet")
	for b: String in BORDEN: waar(plek["borden"].has(b), "bord " + b)
	for k: String in ["buiging", "ooievaar", "bootje", "hart", "hond", "touwrol", "kistopen", "oog", "potenvast", "sleutel", "walvis"]: waar(Platen.heeft("licht16", k), "plaatje van licht " + k)
	waar(Platen.heeft("spul", "ruit/honing"), "de honing achter het beslagen glas")
	for d: String in Steiger.VAN_28: waar(Steiger.VAN_28[d] == "niets" or Platen.heeft_ding("steiger", Steiger.VAN_28[d]), "de dag van het touw: " + d)

## Alles waar je op tikt is groot genoeg. Wat voor elkaar staat mag over elkaar liggen: dan beslist de plaat zelf (test_wat_stip_noemt).
func test_tikvlakken() -> void:
	for maat in MATEN:
		for dag: int in [27, 28]:
			var w := await _wereld(maat, dag, true)
			var vol: Dictionary = VOL_28 if dag == 28 else VOL_27
			for d: String in vol: w.zet_beeld(d, vol[d])
			await beelden(2)
			var v: Dictionary = w.vlakken()
			for id: String in (["kist", "sleutel", "petkaart", "touw", "nestkaart", "mand28", "paalbord", "boot", "zeil"] if dag == 28 else ["paalbord", "paal", "boot", "zeil", "mast", "lijst", "honingpot", "mand", "schelpenmand", "toeter", "kistdoek"]): waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
			for a: String in v: if maat.x <= 390 or a != "ding:toren": waar(v[a].size.x >= 47.5 and v[a].size.y >= 47.5, "%s is groot genoeg op %s: %s" % [a, maat, v[a].size])
			ruim_op()

func test_wat_stip_noemt_27() -> void: await _tik_op_alles(27, WIJST_27, VOL_27)
func test_wat_stip_noemt_28() -> void: await _tik_op_alles(28, WIJST_28, VOL_28)

## Elk stukje van wat Stip noemt telt. En het staat helemaal in beeld, ook op een telefoon van 360 breed, met iedereen erbij (op een tablet valt alleen de top van de mast erbuiten, tot en met de stok van het zeil).
func _tik_op_alles(dag: int, wijst: Dictionary, vol: Dictionary) -> void:
	for maat in MATEN:
		var w := await _wereld(maat, dag)
		w._zoom.x = 1.0
		for wat: String in wijst:
			for d: String in vol: w.zet_beeld(d, vol[d] if d in wijst[wat][0] or not d in ["honingpot", "kistdoek", "touw"] else "niets")
			if dag == 28 and wat == "de kist": w.zet_beeld("kist", "kist#dicht")
			await beelden(1)
			var mis := 0
			var buiten := 0
			var telt := 0
			var eerste := ""
			for id: String in wijst[wat][0]:
				var naam: String = w.ding(id)["naam"]
				var z: int = w.ding(id)["s"].z_index
				for p: Vector2 in _punten(id, naam, 3):
					var op: Vector2 = w.op_scherm(p)
					if not Rect2(0, 0, maat.x, w._vrij_tot).has_point(op):
						if not (id in ["mast", "zeil"] and maat.x >= 480 and p.y < 96.0): buiten += 1
						continue
					if w.dieren().values().any(func(d: Node2D) -> bool: return d.z_index > z and _dekt(d, p)): continue      # daar zit iemand voor
					if w.dingen().values().any(func(d: Dictionary) -> bool: return d["s"].z_index > z and w._raakt_plaat(d["s"], p)): continue      # of er staat iets voor
					telt += 1
					var raak: String = w._wat(op)
					if not raak in wijst[wat][1]:
						mis += 1
						if eerste == "": eerste = "%s bij %s van %s" % [raak, p, id]
			gelijk(buiten, 0, "%s staat helemaal in beeld op %s" % [wat, maat])
			waar(telt > 20 and mis == 0, "%s: elke tik telt op %s: %d van de %d mis, %s" % [wat, maat, mis, telt, eerste])
		ruim_op()

## Niemand staat voor een bord, en elke plaats vooraan is vrij. En naast jou en Stip staan er nooit meer dan twee: Qamar en Nabil (het hondje is klein leven).
func test_staplekken() -> void:
	for dag: int in [27, 28]:
		var w := await _wereld(MATEN[0], dag)
		var borden: Array = ["zeil28", "boeg28", "paal", "nest", "kist", "mand28", "sleutel", "pet"] if dag == 28 else ["zeil", "boeg", "paal", "mand", "kaartje"]
		if dag == 27: w.zet_dier({"id": "qamar", "plaat": "ooievaar@lus", "staplek": "qamar"})
		await beelden(1)
		gelijk(w.dieren().size(), 4, "vier in beeld, met jou en Stip erbij")
		for wie: String in w.dieren():
			for b: String in borden: if w.dier(wie).z_index > w.ding(str(BORDEN[b][0]).get_slice("#", 0))["s"].z_index: gelijk(_ervoor(w.dier(wie), _om(plek["borden"][b])), 0, "%s staat niet voor het bord %s in %d" % [wie, b, dag])
		for wie: String in ["speler", "maatje"]:
			var d: Node2D = w.dier(wie)
			waar(w.bedekt(d.voet()) < 0.15, "%s staat achter niets in %d (%.2f)" % [wie, dag, w.bedekt(d.voet())])
		ruim_op()
	var w := await _wereld()
	for naam: String in ["speler", "maatje", "stip_paal", "stip_lijst"]: waar(w.vrij(w.staplek(naam)), naam + " is vrij")
	w.haal_weg("maatje")
	for naam: String in ["maatje", "speler"]: waar(await w.loop("speler", naam), naam + " is te belopen")
	ruim_op()

## Het hout binnen de lijst is leeg, donker en een kleur, precies waar steiger.json zegt dat de letters komen; en het woord past erop, met zijn lichtjes.
func test_borden() -> void:
	for b: String in BORDEN:
		var plaat: String = BORDEN[b][0]
		var id := plaat.get_slice("#", 0)
		var img := _beeld(Platen.ding("steiger", plaat))
		var hoek := _hoek(id, plaat)
		var vak := _om(plek["borden"][b])
		var kleuren := {}
		for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)):
			var q := Vector2i((Vector2(x + 0.5, y + 0.5) - hoek).floor())
			kleuren[img.get_pixelv(q) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) else Color(0, 0, 0, 0)] = true
		gelijk(kleuren.size(), 1, "kleuren op het lege " + b)
		waar(kleuren.keys()[0].get_luminance() < 0.4 and kleuren.keys()[0].a == 1.0, b + " is donker: daar zie je goud op")
		var woord: String = BORDEN[b][1]
		waar(not Woorden.woord(woord).is_empty(), "het woord %s is er" % woord)
		var o := Opschrift.maak(woord, plek["borden"][b])
		for p in o.lichtjes(): waar(vak.grow(1.0).has_point(p), "een lichtje van %s ligt op het bord %s: %s" % [woord, b, p])
		o.free()

## Qamar valt links van de boot neer, en is dan de letter Qaaf: haar letter ligt voor geen enkel bord, en is op elke maat helemaal in beeld. Op de paal past ze ook op een tablet in beeld.
func test_qamar_past() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		w.zet_dier({"id": "qamar", "plaat": "ooievaar@lus", "staplek": "qamar"})
		await beelden(1)
		var vak := Rect2(plek["qamar"]["vak"][0], plek["qamar"]["vak"][1], plek["qamar"]["vak"][2], plek["qamar"]["vak"][3])
		for b: String in ["paal", "boeg", "mand", "kaartje"]: waar(not vak.grow(-1.0).intersects(_om(plek["borden"][b])), "de letter Qaaf ligt niet over het bord %s: %s" % [b, vak])
		for hoek: Vector2 in [vak.position, vak.end]: waar(Rect2(0, 0, maat.x, w._vrij_tot).grow(1.0).has_point(w.op_scherm(hoek)), "Qamar als Qaaf is in beeld op %s: %s" % [maat, w.op_scherm(hoek)])
		w.haal_weg("qamar")
		w.zet_dier({"id": "qamar", "plaat": "ooievaar", "staplek": "qamar_paal", "houding": "een_poot"})
		await beelden(1)
		var lijf: Rect2 = w.dier("qamar").vlak()
		for hoek: Vector2 in [lijf.position, lijf.end]: waar(Rect2(0, 0, maat.x, w._vrij_tot).has_point(w.op_scherm(hoek)), "Qamar op de paal is in beeld op %s: %s" % [maat, lijf])
		waar(absf(lijf.end.y - 160.0) < 2.0, "en ze staat op het plankje: %s" % lijf)
		ruim_op()

## Qaaf ligt precies over Qamar: elk punt midden op zijn lijn ligt op haar, en haar sterretjes hangen waar zijn lichtjes komen. Daar blijft hij liggen: zij is Qaaf.
func test_qamar_is_qaaf() -> void:
	var w := await _wereld()
	w.zet_dier({"id": "qamar", "plaat": "ooievaar@lus", "staplek": "qamar"})
	await beelden(1)
	var q: Dictionary = plek["qamar"]
	var vak := Rect2(q["vak"][0], q["vak"][1], q["vak"][2], q["vak"][3])
	var lijn: PackedVector2Array = Schrijver.romp("qaaf_los")[0]
	var alles: Array = [lijn]
	for u: Vector2 in Schrijver.puntjes("qaaf_los"): alles.append(PackedVector2Array([u]))
	var doos := Schrijver.kader(alles).grow(LetterFiguur.DIK)
	waar(absf(doos.size.x / doos.size.y - vak.size.x / vak.size.y) < 0.06, "het vak heeft de vorm van Qaaf: %s en %s" % [doos.size, vak.size])
	for u: Vector2 in Schrijver.puntjes("qaaf_los"): waar(_dekt(w.dier("qamar"), vak.position + (u - doos.position) / doos.size * vak.size), "op elk lichtje hangt een sterretje: %s" % u)
	var raak := 0
	for u in lijn: if _dekt(w.dier("qamar"), vak.position + (u - doos.position) / doos.size * vak.size): raak += 1
	waar(float(raak) / lijn.size() > 0.93, "Qamar heeft de vorm van Qaaf (%d van %d punten)" % [raak, lijn.size()])
	waar(q["blijft"] and (_v(q["letter"]) - vak.get_center()).length() < 1.0, "en daar blijft hij liggen, ook van dichtbij in beeld")
	ruim_op()

## Van dichtbij is het hele ding in beeld, op elke maat.
func test_van_dichtbij() -> void:
	const WAT := {"zeil": ["zeil"], "boot": ["boeg"], "paal": ["paal"], "honing": ["kaartje"], "mand": ["mand"], "lijst": [], "zeil28": ["zeil28"], "boot28": ["boeg28"], "kist": ["kist"], "sleutel": ["sleutel"], "pet": ["pet"], "mand28": ["mand28"], "nest": ["nest"], "qamar": [], "qamar_paal": ["paal"]}
	for maat in MATEN:
		var w := await _wereld(maat)
		for k: String in WAT:
			waar(plek["zoom"].has(k), "zoom op " + k)
			var z: Array = plek["zoom"][k]
			w.van_dichtbij(float(z[1]), float(z[0]), float(z[2 if w.ruim() else 3]))
			w._zoom.x = w._zoom.z
			w._zet_camera()
			var vakken: Array = WAT[k].map(func(b: String) -> Rect2: return _om(plek["borden"][b]).grow(2.0))
			if k == "qamar": vakken = [Rect2(10, 197, 48, 70)]
			if k == "qamar_paal": vakken = [Rect2(8, 94, 48, 100)]
			if k == "lijst": vakken = [Rect2(200, 246, 40, 20)]
			for vak: Rect2 in vakken: for hoek: Vector2 in [vak.position, vak.end]: waar(Rect2(0, 0, maat.x, w._vrij_tot).grow(1.0).has_point(w.op_scherm(hoek)), "%s van dichtbij op %s: %s in %d" % [k, maat, w.op_scherm(hoek), w._vrij_tot])
			w.van_dichtbij(1.0)
			w._zoom.x = 1.0
		ruim_op()

func test_grapjes() -> void:
	var lijst: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://geluid/lijst.json"))["geluiden"]
	for dag: int in [27, 28]:
		var w := await _wereld(MATEN[0], dag, true)
		var vol: Dictionary = VOL_28 if dag == 28 else VOL_27
		for d: String in vol: w.zet_beeld(d, vol[d])
		for g: Dictionary in Platen.plek("steiger")["grapjes"]:
			if str(w.ding(g["ding"])["naam"]) == "niets" and g["id"] != "water": continue
			waar(lijst.has(g["geluid"]), "%s heeft geluid: %s" % [g["id"], g["geluid"]])
			await w.speel_grapje(g["id"])
			gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
		ruim_op()

func _regie() -> Regie:
	var h := await hoofd()
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 3
	await r.begin("steiger", {"staplek": "speler"})
	return r

## Hoofdstukje 27 (plekken/steiger/steiger.gd): de honing, de boot die het water in glijdt, en de kist die rommelt. En de reis onthoudt het.
func test_honing_en_de_boot() -> void:
	var r := await _regie()
	var nu := func(id: String) -> String: return r.wereld.ding(id)["naam"]
	waar(not Steiger.in_het_water(r), "de boot staat op zijn blok")
	r.opschrift("zeil", "nahnoe_hoenaa", "alles")
	r.opschrift("boeg", "qaarib", "alles")
	r.opschrift("mand", "qalb", "zelf")
	await Steiger.bonk(r)
	Steiger.honing(r)
	gelijk(nu.call("honingpot"), "honingpot#damp", "het deksel is beslagen")
	await Steiger.plop(r)
	Steiger.kaartje(r)
	gelijk(nu.call("honingpot"), "honingpot#kaart", "er hangt een kaartje aan")
	Steiger.honing_weg(r)
	gelijk(nu.call("honingpot"), "niets", "en weer weg")
	var keer := [0]
	await Steiger.glijdt(r, func() -> void: keer[0] += 1)
	gelijk([nu.call("boot"), nu.call("mast"), nu.call("zeil"), nu.call("mand"), nu.call("plons")], ["boot#water_licht", "mast#water", "zeil#water", "mand#leeg", "niets"], "de boot ligt in het water, en de mand staat weer")
	gelijk(keer[0], 1, "het hondje rolde er een keer uit")
	waar(is_instance_valid(r._opschriften.get("zeil28")) and is_instance_valid(r._opschriften.get("boeg28")) and r._opschriften["zeil28"].is_wakker(), "de letters gingen mee")
	waar(r._opschriften["mand"].visible, "en het bordje van de mand is er weer")
	waar(Steiger.in_het_water(r), "en de reis weet het")
	Steiger.kist_erbij(r)
	await Steiger.rommelt(r)
	gelijk(nu.call("kistdoek"), "kistdoek#0", "de kist onder het doek ligt weer stil")
	r.stop()
	ruim_op()

## Hoofdstukje 28: de kist gaat open, het touw komt eruit, en de boot vaart weg.
func test_de_kist_en_het_touw() -> void:
	var r := await _regie()
	var nu := func(id: String) -> String: return r.wereld.ding(id)["naam"]
	Steiger.dag_van_het_touw(r)
	Steiger.borden28(r, "kalb")
	gelijk([nu.call("kist"), nu.call("mand"), nu.call("mand28"), nu.call("tafeltje")], ["kist#dicht", "niets", "mand28#licht", "niets"], "de kist staat er, en de mand staat bij Nabil")
	waar(r._opschriften["mand28"].woord == "kalb", "met wat het kind koos")
	await Steiger.rommelt(r)
	gelijk(nu.call("kist"), "kist#dicht", "hij rommelt, en is weer dicht")
	await Steiger.open(r)
	gelijk([nu.call("kist"), nu.call("sleutel")], ["kist#muis", "sleutel#licht"], "open, met Moenier erin; de sleutel is van de haak")
	await Steiger.touw(r)
	gelijk(nu.call("touw"), "touw#rol", "het touw ligt op de planken")
	Steiger.aan_de_boeg(r)
	Steiger.petkaart(r)
	gelijk([nu.call("touw"), nu.call("petkaart")], ["touw#boeg", "petkaart#licht"], "het zit aan de boot, en Nabil heeft zijn kaartje")
	await Steiger.dana(r)
	gelijk(nu.call("dana"), "niets", "Dana is weer onder water")
	await Steiger.vaart_weg(r)
	waar(not is_instance_valid(r._opschriften.get("zeil28")), "de letters gaan niet los de lucht in")
	r.stop()
	ruim_op()

## En nu met beweging, in echte tijd: daarna staat alles weer stil waar het hoort, en in het midden van het wegvaren is de boot echt onderweg, met wie erin zit.
func test_met_beweging() -> void:
	var r := await _regie()
	var nu := func(id: String) -> String: return r.wereld.ding(id)["naam"]
	Hoofd.rust = false
	r.opschrift("zeil", "nahnoe_hoenaa", "alles")
	await Steiger.glijdt(r)
	gelijk([nu.call("boot"), nu.call("mand"), nu.call("plons")], ["boot#water", "mand#leeg", "niets"], "de plons is voorbij, en de mand staat weer")
	Steiger.dag_van_het_touw(r)
	await Steiger.rommelt(r)
	gelijk(nu.call("kist"), "kist#dicht", "na het rommelen is de kist weer dicht")
	r.zet("speler", "steiger/boot_speler", {"houding": "zit"})
	r.zet("maatje", "steiger/boot_maatje", {"houding": "zit"})
	await beelden(3)
	var boot: Node2D = r.wereld.ding("boot")["s"]
	var jij: Node2D = r.wereld.dier("speler")
	var van := [boot.position.x, jij.position.x]
	Steiger.vaart_weg(r)
	await r.pauze(1.9)
	waar(boot.position.x < van[0] - 8.0 and absf((boot.position.x - van[0]) - (jij.position.x - van[1])) < 2.0, "de boot vaart weg, en jij vaart mee: %s en %s" % [boot.position.x - van[0], jij.position.x - van[1]])
	await r.pauze(1.2)
	Hoofd.rust = true
	r.stop()
	ruim_op()

## Op een lange telefoon loopt de lucht naar boven door: zonder naad.
func test_de_lucht_erboven() -> void:
	var boven := Platen.beeld("steiger", "boven").get_image()
	var hier := Platen.beeld("steiger", "achter").get_image()
	gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
	var anders := 0
	for x in 270:
		var a := boven.get_pixel(x, 119)
		var b := hier.get_pixel(x, 0)
		if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.12: anders += 1
	waar(anders < 6, "rij 0 sluit eraan: %d punten springen" % anders)
