# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het plein: kloppen de punten in plein.json met het beeld, is er overal ruimte, blijven de borden vrij, en past Noen over het nest?
const DINGEN := ["toren", "zwerm", "was", "nest", "raam", "raambord", "deur", "deurbord", "bakkerluik", "bakkerbord", "fontein", "fonteinbord", "bankje"]
const BEELDJES := ["fontein#0", "fontein#3", "fontein#spuit", "deur#dicht", "deur#kier", "deur#open", "raam#dicht", "raam#open", "nest#0", "nest#wiebel0", "nest#wiebel1", "was#0", "was#3",
	"bakkerluik#0", "bakkerluik#open", "bakkerluik#zwaai0", "bakkerluik#zwaai1", "deurbord", "deurbord#zwak0", "deurbord#licht", "raambord#licht", "bakkerbord#licht", "fonteinbord#licht"]
const JIJ := ["speler", "kade", "deur", "nest", "fontein"]
const STIP := ["maatje", "stip_deur", "stip_nest", "stip_fontein", "stip_kade", "stip_werkplaats"]
const BORDEN := {"deur": "deurbord", "raam": "raambord", "bakker": "bakkerbord", "fontein": "fonteinbord"}

var plein: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/plein/plein.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])

func _ding(id: String) -> Dictionary: return Platen.plek("plein")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))

## Linksboven van een plaat van dit ding, in de pixels van de plek.
func _hoek(id: String, q: Platen.Plaat) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("plein"), d["x"], d["z"], d["y"]) + q.schuif

## Alle pixels van het lege hout van een bord.
func _hout(naam: String, smaller := 1) -> Array[Vector2]:
	var b: Dictionary = plein["borden"][naam]
	var uit: Array[Vector2] = []
	for x in range(-int(b["breed"] / 2) + smaller, int(b["breed"] / 2) - smaller):
		for y in range(-int(b["hoog"] / 2) + smaller, int(b["hoog"] / 2) - smaller): uit.append((_v(b["midden"]) + Vector2(x, y + x * b["helling"])).floor())
	return uit

func _wereld(maat := Vector2i(360, 640), speler := "konijn", maatje := Stipje.PLAAT) -> Scherm:
	var h := await hoofd(maat)
	var w := await h.ga("wereld", {"plek": "plein", "speler": speler, "maatje": maatje})
	w.zet_vrij(w.size.y - maxf(Paneel.hoog(w.size.x), w.size.y - 360.0 * w.size.x / 270.0))      # zo legt de regie de balk
	w._zak = w._zak_doel()
	w._zet_camera()
	return w

func test_alles_is_er() -> void:
	for id: String in DINGEN: waar(Platen.plek("plein")["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("plein", n), "beeldje " + n)
	for s: String in JIJ + STIP + ["nabil_deur", "nabil_opzij", "baba_deur", "baba_binnen", "stip_bankje"]: waar(Platen.plek("plein")["staan"].has(s), "staplek " + s)
	for u: String in ["kade", "werkplaats"]: waar(Platen.plek("plein")["uitgangen"].any(func(q: Dictionary) -> bool: return q["id"] == u and q["naar"] == u), "uitgang " + u)
	gelijk(str(_ding("deurbord")["plaat"]), "deurbord#zwak0", "dit bord geeft als enige al licht, zwak")
	for b: String in ["raambord", "bakkerbord", "fonteinbord"]: gelijk(str(_ding(b)["plaat"]), b, "en dit bord is donker")

func test_tikvlakken() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(600, 800)]:
		var w := await _wereld(maat, "", "")
		var v: Dictionary = w.vlakken()
		gelijk(v.size(), 12, "tien dingen en twee uitgangen op %s: %s" % [maat, v.keys()])
		for a: String in v:
			waar(v[a].size.x >= 48.0 and v[a].size.y >= 48.0, "%s is groot genoeg op %s: %s" % [a, maat, v[a].size])
			for b: String in v: if a < b: waar(not v[a].intersects(v[b].grow(-1.0)), "%s en %s liggen niet over elkaar op %s" % [a, b, maat])
		ruim_op()

## Hoeveel pixels van de borden dit dier bedekt.
func _voor_een_bord(w: Scherm, n: Node2D) -> int:
	var som := 0
	for b: String in BORDEN: if w.ding(BORDEN[b])["s"].z_index < n.z_index: for p in _hout(b, 0): som += int(w._raakt_plaat(n.lijf(), p - n.voet()))
	return som

## Hoeveel pixels van het hout van de borden er achter een plaat verdwijnen die met zijn voet op `voet` staat; `smaller` = zonder zoveel pixels langs de lijst.
func _achter(q: Platen.Plaat, voet: Vector2, smaller: int) -> int:
	var img := _beeld(q)
	var som := 0
	for b: String in BORDEN: for p in _hout(b, smaller):
		var z := Vector2i(p - voet - q.schuif)
		if Rect2i(Vector2i.ZERO, img.get_size()).has_point(z) and img.get_pixelv(z).a > 0.5: som += 1
	return som

## De echte figuur als die er is, en anders een dier van zijn soort.
static func _figuur(naam: String, anders: String) -> String: return naam if FileAccess.file_exists("res://beeld/dieren/%s.json" % naam) else anders

## Op elke staplek zie je het dier goed, en staat het voor geen enkel bord: overal op het plein worden er letters wakker.
func test_staplekken() -> void:
	var w := await _wereld()
	for wie: Array in [["speler", JIJ], ["maatje", STIP]]:
		var n: Node2D = w.dier(wie[0])
		w.dier("speler" if wie[0] == "maatje" else "maatje").zet_neer(Vector2(100, 90))      # even uit de weg
		for naam: String in wie[1]:
			waar(w.vrij(w.staplek(naam)), naam + " is vrij")
			waar(await w.loop(wie[0], naam) and n.voxel == w.staplek(naam), naam + " is te belopen")
			waar(w.bedekt(n.voet()) < 0.17, "%s: achter een ding (%.2f)" % [naam, w.bedekt(n.voet())])
			gelijk(_voor_een_bord(w, n), 0, naam + ": pixels voor een bord")
			waar(n.voet().y <= 256.0, "%s: niet onder de balk van een tablet (%s)" % [naam, n.voet()])
	ruim_op()

## Wie door de poort of uit de werkplaats komt begint precies in de opening, en blijft met Stip staan waar je alles ziet: niet voor een bord, en niet voor Nabil.
func test_binnenkomen() -> void:
	for q: Array in [["kade", Rect2(232, 196, 36, 26)], ["werkplaats", Rect2(16, 190, 30, 22)]]:
		var h := await hoofd()
		var w := await h.ga("wereld", {"plek": "plein", "van": q[0], "speler": "konijn", "maatje": Stipje.PLAAT, "dieren": [{"id": "nabil", "plaat": "olifant", "staplek": "nabil_deur"}] if q[0] == "kade" else []})
		var begin := Platen.op_plek(w.plek, w.buiten(q[0]).x, w.buiten(q[0]).y)
		waar(q[1].has_point(begin), "uit %s: begint in de opening (%s)" % [q[0], begin])
		for id: String in ["speler", "maatje"]:
			var n: Node2D = w.dier(id)
			gelijk(_voor_een_bord(w, n), 0, "uit %s: %s voor een bord" % [q[0], id])
			waar(w.bedekt(n.voet()) < 0.17 and n.voet().y < 266.0, "uit %s: je ziet %s goed staan (%s, %.2f)" % [q[0], id, n.voet(), w.bedekt(n.voet())])
			if w.dier("nabil") != null: waar(not n.vlak().grow(-8.0).intersects(w.dier("nabil").vlak().grow(-8.0)), "uit %s: %s staat niet voor Nabil" % [q[0], id])
		ruim_op()

## Nabil past voor de deur en ernaast zonder dat er een bord verdwijnt, en laat de deur vrij als hij opzij gaat. Jij en Stip passen erbij.
func test_nabil() -> void:
	var w := await _wereld()
	var soort := _figuur("nabil", "olifant")
	for naam: String in ["nabil_deur", "nabil_opzij"]:
		var n: Node2D = w.zet_dier({"id": "nabil", "plaat": soort, "staplek": naam})
		waar(w.vrij(n.voxel), naam + " is vrij")
		gelijk(_voor_een_bord(w, n), 0, naam + ": pixels voor een bord")
		waar(Rect2(0, 0, 270, 270).encloses(n.vlak()), "%s: helemaal in beeld (%s)" % [naam, n.vlak()])
		for houding: String in ["leest", "achter_om", "praatA", "praatB"]:            # met zijn slurf omhoog wijst hij naar de laatste letter, en raakt die niet
			var q := "%s/%s/%d" % [soort, houding, n.kijkt]
			if Platen.heeft("dieren/" + soort, q): gelijk(_achter(Platen.plaat("dieren/" + soort, q), n.voet(), 2), 0, "%s: pixels van het hout achter %s" % [naam, q])
		await w.loop("speler", "speler")
		waar(await w.loop("nabil", "kade"), "hij kan van %s naar de poort lopen" % naam)
	var n: Node2D = w.zet_dier({"id": "nabil", "plaat": soort, "staplek": "nabil_opzij"})
	waar(n.vlak().position.x > 52.0, "opzij is hij uit de deuropening: %s" % n.vlak())
	ruim_op()

## Baba komt uit de deuropening en stapt van zijn stoep af. Hij is zestig pixels hoog: dan blijven zijn oren onder de letters, ook onder het puntje van Baa.
func test_baba() -> void:
	var w := await _wereld()
	var soort := _figuur("baba", "olifant")
	var b: Node2D = w.zet_dier({"id": "baba", "plaat": soort, "staplek": "baba_binnen"})
	waar(b.hoogte > 0.0 and Rect2(14, 150, 36, 62).has_point(b.voet()), "hij komt uit de deuropening: %s" % b.voet())
	waar(await w.loop("baba", "baba_deur") and b.hoogte == 0.0 and Rect2(20, 208, 36, 12).has_point(b.voet()), "en staat dan voor zijn stoep: %s" % b.voet())
	var lijf := Rect2(b.voet() - Vector2(14, 60), Vector2(34, 60))
	gelijk(_hout("deur", 0).filter(func(p: Vector2) -> bool: return lijf.has_point(p)).size(), 0, "pixels van het bord achter zijn oren")
	for houding: String in ["rust", "kijk", "praatA", "praatB", "wuifA", "wuifB", "blijA", "blijB"]:
		var q := "%s/%s/%d" % [soort, houding, b.kijkt]
		if Platen.heeft("dieren/" + soort, q): gelijk(_achter(Platen.plaat("dieren/" + soort, q), b.voet(), 0), 0, "pixels van het hout achter " + q)
	ruim_op()

## Praat je met Nabil of Baba, dan sta je ernaast, en Stip naast jou: goed te zien, voor geen enkel bord, en de wereld hoeft daarna niemand nog opzij te zetten.
func test_praten() -> void:
	for q: Array in [["nabil", "olifant", "nabil_deur"], ["nabil", "olifant", "nabil_opzij"], ["baba", "olifant", "baba_deur"]]:
		for van: String in ["speler", "deur", "kade"]:
			var w := await _wereld(Vector2i(480, 640))
			w.zet_dier({"id": q[0], "plaat": _figuur(q[0], q[1]), "staplek": q[2]})
			var jij: Node2D = w.dier("speler")
			var stip: Node2D = w.dier("maatje")
			jij.zet_neer(w.staplek(van))
			await w._tik_dier(q[0])
			await beelden(8)
			var bij: Array = w.plek["bij"][q[2]]
			var naam := "%s, van %s" % [q[2], van]
			gelijk(jij.voxel, Vector2(bij[0], bij[1]), naam + ": waar je dan staat")
			var staan := [jij.voet(), stip.voet()]
			await w._schik()
			await beelden(8)
			gelijk([jij.voet(), stip.voet()], staan, naam + ": niemand schuift nog")
			gelijk(_voor_een_bord(w, jij) + _voor_een_bord(w, stip), 0, naam + ": pixels voor een bord")
			waar(maxf(jij.voet().y, stip.voet().y) <= 258.0, "%s: niet onder de balk van een tablet (%s)" % [naam, staan])
			ruim_op()

## Wijst Stip iets aan, dan staat ze vrij van Nabil voor de deur, en van jou, waar je op dat moment ook staat.
func test_wijzen() -> void:
	var w := await _wereld()
	var jij: Node2D = w.dier("speler")
	var stip: Node2D = w.dier("maatje")
	var bij: Dictionary = w.plek["bij"]
	for q: Array in [["stip_nest", ["speler", "nest", bij["nabil_deur"]], true], ["stip_deur", ["speler", bij["baba_deur"], bij["nabil_deur"]], false],
			["stip_werkplaats", ["speler", bij["baba_deur"]], false], ["stip_fontein", ["speler", bij["baba_deur"], [29, 57]], false], ["stip_kade", ["speler", bij["baba_deur"]], false]]:
		if q[2]: w.zet_dier({"id": "nabil", "plaat": _figuur("nabil", "olifant"), "staplek": "nabil_deur"})
		else: w.haal_weg("nabil")
		stip.zet_neer(w.staplek(q[0]))
		waar(not w._bezet(stip.voet(), [stip, jij]), q[0] + ": niet tegen Nabil aan")
		for hier: Variant in q[1]:
			jij.zet_neer(w.staplek(hier) if hier is String else Vector2(hier[0], hier[1]))
			waar(not w._over_elkaar(stip.voet(), jij.voet()), "%s: niet voor of achter jou op %s" % [q[0], hier])
			if q[2]: waar(not w._bezet(jij.voet(), [stip, jij]), "%s: jij staat vrij van Nabil op %s" % [q[0], hier])
	ruim_op()

func test_grapjes() -> void:
	var w := await _wereld()
	for g: Dictionary in Platen.plek("plein")["grapjes"]:
		var som := Vector2.ZERO
		for s: Dictionary in g["doet"]: if s.has("schuif"): som += _v(s["schuif"])
		gelijk(som, Vector2.ZERO, g["id"] + " eindigt waar het begon")
		var was: String = w.ding(g["ding"])["lus"][0]
		await w.speel_grapje(g["id"])
		gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
		gelijk(w.ding(g["ding"])["lus"][0], was, g["id"] + " staat er weer zoals eerst")
	gelijk(w._los_ding(Vector2(238, 62)), "toren", "ook de toren geeft antwoord")
	ruim_op()

## Stip kan op het bankje zitten, en er weer af.
func test_bankje() -> void:
	var w := await _wereld()
	await w.loop("maatje", "stip_bankje")
	var m: Node2D = w.dier("maatje")
	waar(m.hoogte > 0.0 and Rect2(4, 230, 54, 34).has_point(m.voet()), "ze zit op het bankje: %s" % m.voet())
	waar(m.z_index > w.ding("bankje")["s"].z_index, "en niet erachter")
	await w.loop("maatje", "maatje")
	gelijk(m.hoogte, 0.0, "en ze staat weer op het plein")
	ruim_op()

## Het hout binnen de lijst is leeg en een kleur, precies waar plein.json zegt dat de letters komen; ook als het bord licht geeft.
func test_borden() -> void:
	for naam: String in BORDEN:
		for stand: String in ["", "#licht"] + (["#zwak0", "#zwak1", "#zwak2"] if naam == "deur" else []):
			var q := Platen.ding("plein", BORDEN[naam] + stand)
			var img := _beeld(q)
			var hoek := _hoek(BORDEN[naam], q)
			var kleuren := {}
			for p in _hout(naam): kleuren[img.get_pixelv(Vector2i(p - hoek))] = true
			gelijk(kleuren.size(), 1, "kleuren op het lege " + BORDEN[naam] + stand)
			waar(kleuren.keys()[0].get_luminance() < 0.4, BORDEN[naam] + stand + " is donker")

## Leg de letter over het nest, zoals hij in het spel verschijnt: elk punt midden op zijn lijn ligt op de donkere rand van takken, en zijn puntje op het ei.
func test_vorm_van_de_letter() -> void:
	var v: Array = plein["nest"]["vak"]
	var vak := Rect2(v[0], v[1], v[2], v[3])
	var q := Platen.ding("plein", "nest#0")
	var img := _beeld(q)
	var hoek := _hoek("nest", q)
	var f := LetterFiguur.maak("noen", float(plein["nest"]["hoog"]))
	waar(absf(f.vlak().size.x / f.vlak().size.y - vak.size.x / vak.size.y) < 0.03, "het vak heeft de maat van de letter")
	var om := Rect2(f._om)
	var kleur := func(p: Vector2) -> Color:                          # p in kunstpixels van de letter
		var z := Vector2i((vak.position + (p - om.position) / om.size * vak.size - hoek).floor())
		return img.get_pixelv(z) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(z) else Color(0, 0, 0, 0)
	var s: float = plein["nest"]["hoog"] / 102.0 / PixelVak.PX
	var lijn := Schrijver.romp("noen_los")[0]
	var raak := Array(lijn).filter(func(u: Vector2) -> bool:
		var k: Color = kleur.call(u * s)
		return k.a > 0.95 and k.get_luminance() < 0.62).size()
	waar(float(raak) / lijn.size() > 0.97, "de rand van het nest heeft de vorm van Noen (%d van %d punten)" % [raak, lijn.size()])
	for d: Vector2 in [Vector2.ZERO, Vector2(3, 0), Vector2(-3, 0), Vector2(0, -3), Vector2(0, 2)]:
		var k: Color = kleur.call(f._punten[0] + d)
		waar(k.a > 0.95 and k.get_luminance() > 0.8, "zijn puntje ligt op het ei (%s: %s)" % [d, k])
	f.free()

## Op een tablet ligt de balk over het onderste stuk. Waar je ook staat: het ei, alle borden en je eigen dier blijven te zien.
func test_tablet() -> void:
	for maat: Vector2i in [Vector2i(480, 640), Vector2i(600, 800)]:
		var w := await _wereld(maat)
		var onder: float = w.size.y - Paneel.hoog(w.size.x)
		for naam: String in JIJ:
			await w.loop("speler", naam)
			w._zak = w._zak_doel()
			w._zet_camera()
			waar(w.op_scherm(Vector2(56, 10)).y >= 0.0, "%s: het ei, met lucht erboven, op %s (%s)" % [naam, maat, w.op_scherm(Vector2(56, 10))])
			waar(w.op_scherm(w.dier("speler").voet() + Vector2(0, 4)).y <= onder, "%s: je eigen voeten op %s" % [naam, maat])
			for b: String in BORDEN:
				var p := _hout(b, 0)
				waar(p.all(func(q: Vector2) -> bool: return w.op_scherm(q).y >= 0.0 and w.op_scherm(q).y <= onder), "%s: het hele bord van %s op %s" % [naam, b, maat])
		ruim_op()

## Van dichtbij zie je het hele bord van de deur, en het hele nest met de letter die ernaast zweeft.
func test_zoom() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(600, 800)]:
		var w := await _wereld(maat)
		var onder: float = w.size.y - maxf(Paneel.hoog(w.size.x), w.size.y - 360.0 * w.size.x / 270.0)
		var in_beeld := func(p: Vector2) -> bool: return Rect2(-1.0, -1.0, w.size.x + 2.0, onder + 2.0).has_point(w.op_scherm(p))
		var ruim := LetterFiguur.maak("noen", float(plein["nest"]["hoog"]))
		var schaal := 270.0 / w.size.x
		var letter := Rect2(_v(plein["nest"]["letter"]) + ruim.ruimte().position * schaal, ruim.ruimte().size * schaal)
		ruim.free()
		for z: String in ["deur", "nest"]:
			var q: Array = plein["zoom"][z]
			w.van_dichtbij(float(q[1]), float(q[0]), float(q[2]) if w.ruim() else 0.0)
			w._zoom.x = w._zoom.z
			w._zet_camera()
			if z == "deur": waar(_hout("deur", 0).all(in_beeld), "het bord van de deur, van dichtbij op %s" % maat)
			else: for p: Vector2 in [Vector2(34, 15), Vector2(84, 78), letter.position, letter.end]: waar(in_beeld.call(p), "het nest en Noen, van dichtbij op %s: %s op %s" % [maat, p, w.op_scherm(p)])
		ruim_op()

## Waar Baba uit het raam leunt: in het midden, op de rand van de bloembak. Zijn oren blijven onder de letters. Is het raam open, dan is het achter hem donker.
func test_raam() -> void:
	var wie := _v(plein["raam"]["wie"])
	var q := Platen.ding("plein", "raam#dicht")
	var ruit := Rect2(_hoek("raam", q), q.maat())
	waar(absf(ruit.get_center().x + 1.0 - wie.x) < 1.5, "in het midden van het raam: %s in %s" % [wie, ruit])      # de ruit ligt een voxel dieper dan de vensterbank
	var img := _beeld(q)
	var onder := 0
	for y in img.get_height(): if img.get_pixel(int(wie.x - ruit.position.x), y).a > 0.5: onder = y
	var bak := wie.y - (ruit.position.y + onder + 2.0)
	waar(bak >= 3.0 and bak <= 8.0, "zijn poten hangen over de bloembak: %s pixels onder de vensterbank" % bak)
	for d: Vector2 in [Vector2(-9, -21), Vector2(-1, -25), Vector2(3, -27)]: waar(Platen.beeld("plein").get_image().get_pixelv(Vector2i(wie + d)).get_luminance() < 0.45, "het is donker binnen op %s" % d)
	for n: String in ["baba/raam#0", "baba/raam#praat", "baba/raam#schrik"]:
		if Platen.heeft("figuren", n): waar(_achter(Platen.plaat("figuren", n), wie, 2) < 10, "%s: %d pixels van het hout achter zijn oren" % [n, _achter(Platen.plaat("figuren", n), wie, 2)])

## Een pijl boven een deur (een steel met een punt eronder) valt niet over de letters.
func test_pijlen() -> void:
	var w := await _wereld()
	for u: String in w._pijlen:
		var p: Vector2 = w._pijlen[u].get_meta("px")
		for b: String in BORDEN: for q in _hout(b, 0): if Rect2(p - Vector2(5, 13), Vector2(10, 13)).has_point(q) or Rect2(p - Vector2(12, 0), Vector2(24, 13)).has_point(q): return fout("de pijl van %s hangt voor het bord van de %s" % [u, b])
	ruim_op()
