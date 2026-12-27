# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## De tuin (verhaal 2): kloppen de punten in tuin.json met het beeld, past iedereen erop, ook met twee rijen in de tas, en past elke letter op zijn stokje?
const DINGEN := ["toren", "zwerm", "hekje", "stok_1", "stok_2", "stok_3", "stok_4", "stok_los", "glas", "kleintje", "klimop", "moerbeiboom", "boombord", "regenton", "bloembedbord", "bloembed", "bedrand", "strik_rood", "strik_geel", "strik_blauw", "bedspul", "kruiwagen", "geel_blad", "bloemblad", "vlinder"]
const BEELDJES := ["kruiwagen#vol", "kruiwagen#leeg", "glas#vol", "glas#leeg", "bloembed#slap", "bloembed#fris", "bloembedbord", "bloembedbord#licht", "boombord", "boombord#licht", "bedspul#kussen", "bedspul#deken", "bedspul#thee",
	"moerbeiboom#dorst", "moerbeiboom#1", "moerbeiboom#2", "moerbeiboom#3", "moerbeiboom#vol", "regenton#0", "regenton#kikker0", "regenton#kikker1", "regenton#kikker2", "klimop#dicht", "klimop#ritselt", "klimop#tilt", "klimop#paadje",
	"strik_rood#0", "strik_rood#duikt0", "strik_rood#duikt1", "strik_geel#0", "strik_geel#duikt0", "strik_geel#duikt1", "strik_blauw#0", "strik_blauw#duikt0", "strik_blauw#duikt1", "kleintje#0", "kleintje#1", "kleintje#krul0", "kleintje#krul1"]
const STAAN := ["speler", "maatje", "heuvel", "tuinhuis", "strook", "bed", "boom", "regenton", "tuinman_strook", "tuinman_bed", "tuinman_giet", "tuinman_ton", "tuinman_boom", "tuinman_klimop", "tuinman_kruiwagen", "noera_bed", "yara_bed", "rana_bed",
	"noera_boom", "yara_boom", "stip_strook", "stip_bloembed", "stip_moerbeiboom", "stip_regenton", "stip_klimop", "stip_tuinhuis", "stip_heuvel", "stip_kruiwagen"]
const STRIKKEN := ["strik_rood", "strik_geel", "strik_blauw"]
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(360, 779), Vector2i(480, 640), Vector2i(540, 720), Vector2i(600, 800)]
const TABLETS: Array[Vector2i] = [Vector2i(480, 640), Vector2i(540, 720), Vector2i(600, 800)]

## Wie er in het verhaal samen staan: [figuur, staplek]. De speler en Stip staan er altijd bij.
const SAMEN := {
	"de planten": {"speler": "strook", "maatje": "stip_strook", "wie": [["tuinman", "tuinman_strook"]]},
	"water halen": {"speler": "strook", "maatje": "stip_strook", "wie": [["tuinman", "tuinman_ton"]]},
	"het bed": {"speler": "bed", "maatje": "stip_bloembed", "wie": [["tuinman", "tuinman_bed"]]},
	"het bed krijgt water": {"speler": "bed", "maatje": "stip_bloembed", "wie": [["tuinman", "tuinman_giet"]]},
	"ze klimmen eruit": {"speler": "bed", "maatje": "stip_bloembed", "wie": [["noera", "noera_bed"], ["yara", "yara_bed"], ["rana", "rana_bed"], ["tuinman", "tuinman_bed"]]},
	"de boom": {"speler": "boom", "maatje": "stip_moerbeiboom", "wie": [["tuinman", "tuinman_boom"], ["noera", "noera_boom"], ["yara", "yara_boom"]]},
	"het paadje": {"speler": "speler", "maatje": "stip_tuinhuis", "wie": [["tuinman", "tuinman_klimop"]]},
}

var tuin: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/tuin/tuin.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek("tuin")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

## Waar de linkerbovenhoek van een beeldje van dit ding op de plek ligt.
func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("tuin"), d["x"], d["z"], d["y"]) + Platen.ding("tuin", naam).schuif

## Welke pixels van de plek dit beeldje bedekt.
func _pixels(id: String, naam: String) -> Dictionary:
	var img := _beeld(Platen.ding("tuin", naam))
	var hoek := Vector2i(_hoek(id, naam))
	var uit := {}
	for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a > 0.6: uit[hoek + Vector2i(x, y)] = img.get_pixel(x, y)
	return uit

## Hoeveel pixels van dit vak dit dier bedekt.
func _ervoor(d: Node2D, vak: Rect2) -> int:
	var img: Image = (d.lijf().texture as AtlasTexture).atlas.get_image().get_region(Rect2i((d.lijf().texture as AtlasTexture).region))
	var hoek: Vector2 = d.vlak().position
	var n := 0
	for y in range(int(vak.position.y), int(vak.end.y)):
		for x in range(int(vak.position.x), int(vak.end.x)):
			var q := Vector2i((Vector2(x, y) - hoek).floor())
			if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) and img.get_pixelv(q).a > 0.5: n += 1
	return n

## De tuin in hoofdstukje 7, met zes letters en drie dingen in de tas: twee rijen.
func _tuin(maat := MATEN[0], gegevens := {}) -> Regie:
	var h := await hoofd(maat)
	Staat.begin_van(7)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 7
	await r.begin("tuin", {"staplek": "speler"}.merged(gegevens, true))
	r.wereld._zak = r.wereld._zak_doel()
	r.wereld._zet_camera()
	await beelden(3)
	return r

func test_alles_is_er() -> void:
	var p := Platen.plek("tuin")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("tuin", n), "beeldje " + n)
	for s: String in STAAN: waar(p["staan"].has(s), "staplek " + s)
	gelijk(p["uitgangen"].map(func(u: Dictionary) -> Array: return [u["id"], u["naar"]]), [["heuvel", "heuvel"], ["tuinhuis", "tuinhuis"]], "uitgangen")
	for id: String in ["kleintje", "bedspul", "geel_blad", "bloemblad"]: waar(_beeld(Platen.ding("tuin", _ding(id)["beeld"][0])).get_used_rect().size == Vector2i.ZERO, id + " is er nog niet")
	gelijk(_ding("bloembed")["beeld"][0], "bloembed#slap", "zo begint het: de bloemen hangen slap")
	gelijk([_ding("moerbeiboom")["beeld"][0], _ding("klimop")["beeld"][0], _ding("kruiwagen")["beeld"][0]], ["moerbeiboom#dorst", "klimop#dicht", "kruiwagen#vol"], "de boom heeft dorst, de klimop is dicht, en het kussen ligt nog in de kruiwagen")
	for q: String in ["1", "2", "3", "4", "los"]: waar(tuin["planten"].has(q), "plant " + q)
	waar(Platen.beeld("tuin", "boven") != null, "de lucht erboven, voor een lange telefoon")

# ------------------------------------------------------------------ waar je op tikt

## Deze liggen over elkaar waar dat in beeld ook zo is, of omdat het glas, het kleintje en de bloemen klein zijn. Wat je ziet wint: dat gaat test_wat_je_ziet na.
const OVER_ELKAAR := [["ding:bloembed", "ding:strik_rood"], ["ding:bloembed", "ding:strik_geel"], ["ding:bloembed", "ding:strik_blauw"], ["ding:strik_geel", "ding:strik_rood"], ["ding:strik_blauw", "ding:strik_geel"],
	["ding:klimop", "uitgang:tuinhuis"], ["ding:boombord", "uitgang:tuinhuis"], ["ding:glas", "uitgang:heuvel"], ["ding:glas", "ding:stok_1"], ["ding:kleintje", "ding:stok_3"], ["ding:kleintje", "ding:stok_4"], ["ding:stok_los", "ding:strik_blauw"]]

func test_tikvlakken() -> void:
	for maat in MATEN:
		var r := await _tuin(maat, {"speler": "", "maatje": ""})
		r.wereld.zet_beeld("kleintje", "kleintje#0")
		var v: Dictionary = r.wereld.vlakken()
		for id: String in ["toren", "moerbeiboom", "klimop", "regenton", "kruiwagen", "glas", "kleintje", "bloembed", "bloembedbord", "boombord", "stok_1", "stok_2", "stok_3", "stok_4", "stok_los"] + STRIKKEN: waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
		for a: String in v:
			waar(v[a].size.x >= 48.0 and v[a].size.y >= 48.0, "%s is groot genoeg op %s: %s" % [a, maat, v[a].size])
			for b: String in v:
				if a >= b or [a, b] in OVER_ELKAAR: continue
				waar(not v[a].grow(-0.5).intersects(v[b]), "%s en %s liggen niet over elkaar op %s: %s, %s" % [a, b, maat, v[a], v[b]])
		await _weg()

## Leg je vinger op iets wat je ziet, dan is het dat ook.
func test_wat_je_ziet() -> void:
	for maat: Vector2i in [MATEN[0], MATEN[2]]:
		var r := await _tuin(maat, {"speler": "", "maatje": "", "dicht": ["heuvel", "tuinhuis"]})
		var w := r.wereld
		w.zet_beeld("kleintje", "kleintje#0")
		for q: Array in [["glas", Vector2(220, 178)], ["glas", Vector2(218, 184)], ["kleintje", Vector2(110, 186)], ["strik_rood", Vector2(102, 246)], ["strik_rood", Vector2(92, 254)], ["strik_geel", Vector2(136, 246)], ["strik_geel", Vector2(145, 254)],
				["strik_blauw", Vector2(170, 246)], ["strik_blauw", Vector2(178, 254)], ["bloembedbord", Vector2(136, 219)], ["bloembedbord", Vector2(118, 208)], ["boombord", Vector2(26, 228)], ["boombord", Vector2(46, 240)], ["klimop", Vector2(62, 224)],
				["klimop", Vector2(74, 240)], ["regenton", Vector2(19, 286)], ["moerbeiboom", Vector2(28, 150)], ["stok_1", Vector2(204, 192)], ["stok_1", Vector2(213, 160)], ["stok_2", Vector2(167, 192)], ["stok_3", Vector2(130, 192)], ["stok_4", Vector2(93, 192)],
				["stok_los", Vector2(209, 271)], ["stok_los", Vector2(219, 240)], ["kruiwagen", Vector2(250, 224)], ["bloembed", Vector2(90, 270)], ["bloembed", Vector2(118, 280)], ["toren", Vector2(146, 112)]]:
			gelijk(w._wat(w.op_scherm(q[1])), "ding:" + q[0], "een tik op %s, op %s" % [q[1], maat])
		await _weg()

## De klimop hoort bij de uitgang erachter: is het paadje open, dan loop je er met een tik doorheen. Het glas thee staat naast de poort, en blijft gewoon het glas.
func test_uitgangen() -> void:
	var r := await _tuin()
	gelijk([r.wereld.uitgang_van("klimop"), r.wereld.uitgang_van("glas"), r.wereld.uitgang_van("stok_1")], ["tuinhuis", "", ""], "wat er in een uitgang ligt")
	await _weg()

## Wat het verhaal pas later neerzet is er tot dan niet, en schuift het beeld ook niet op.
func test_wat_er_nog_niet_is() -> void:
	var r := await _tuin(MATEN[2])
	var w := r.wereld
	waar(not w.vlakken().has("ding:kleintje"), "het kleintje zit er nog niet")
	var rand: Vector3 = w._zoek_rand()
	w.zet_beeld("kleintje", "kleintje#0")
	w.zet_beeld("bedspul", "bedspul#kussen")
	waar(w.vlakken().has("ding:kleintje"), "en nu wel")
	gelijk([w._zoek_rand().x, w._zoek_rand().y], [rand.x, rand.y], "het beeld blijft even hoog")
	await _weg()

# ------------------------------------------------------------------ wie waar staat

func test_staplekken() -> void:
	var r := await _tuin()
	var w := r.wereld
	var l: Node2D = w.dier("speler")
	for naam: String in Platen.plek("tuin")["staan"]:
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		waar(await w.loop("speler", naam), naam + " is te belopen")
		waar(w.bedekt(l.voet()) < 0.15, "%s: konijn achter een ding (%.2f)" % [naam, w.bedekt(l.voet())])
	for q: String in ["bij", "loop"]:
		var punten: Dictionary = Platen.plek("tuin")["bij"] if q == "bij" else {}
		if q == "loop": for d: Dictionary in Platen.plek("tuin")["dingen"]: if d.has("loop"): punten[d["id"]] = d["loop"]
		waar(punten.size() >= 10, q + ": er zijn er genoeg")
		for n: String in punten: waar(w.vrij(_v(punten[n])), "%s %s: daar kun je staan" % [q, n])
	await _weg()

## Kom je binnen, door de poort of over het paadje, dan loop je door tot je vrij staat: niet voor een bord, en niet voor een plant.
func test_binnenkomen() -> void:
	for van: String in ["heuvel", "tuinhuis"]:
		var r := await _tuin(MATEN[0], {"van": van})
		var w := r.wereld
		var hier: Vector2 = Platen.op_plek(w.plek, w.staplek("speler").x, w.staplek("speler").y)
		waar(w.dier("speler").voet().distance_to(hier) < 6.0, "van %s: je staat op %s, en niet op %s" % [van, w.dier("speler").voet(), hier])
		for id: String in ["speler", "maatje"]:
			for k: String in tuin["planten"]: gelijk(_ervoor(w.dier(id), _plantvak(tuin["planten"][k])), 0, "van %s: pixels van %s voor plant %s" % [van, id, k])
			for k: String in tuin["borden"]: gelijk(_ervoor(w.dier(id), _om(tuin["borden"][k])), 0, "van %s: pixels van %s voor het bord %s" % [van, id, k])
		await _weg()

## Bij elk stuk van het verhaal: niemand staat voor een bord, voor een kop tussen de bloemen of voor de letter van een plant, en je ziet ieders gezicht.
func test_wie_samen_staan() -> void:
	for stuk: String in SAMEN:
		var r := await _tuin()
		var w := r.wereld
		for q: Array in SAMEN[stuk]["wie"]: w.zet_dier({"id": q[0], "plaat": PratendPortret.plaat(q[0]) if PratendPortret.figuren.has(q[0]) else "konijn", "staplek": q[1]})
		for id: String in ["speler", "maatje"]: w.dier(id).zet_neer(w.staplek(SAMEN[stuk][id]))
		await beelden(2)
		var vrij := {"het bord van het bed": _om(tuin["borden"]["bloembed"]), "het bord van de boom": _om(tuin["borden"]["boom"])}
		if stuk in ["de planten", "water halen", "het bed", "het bed krijgt water"]: for k: String in tuin["bed"]: vrij["de kop van " + k] = Rect2(tuin["bed"][k][0] - 13, tuin["bed"][k][1] - 26, 26, 20)
		for k: String in ["1", "2", "3", "4"]: vrij["plant " + k] = _plantvak(tuin["planten"][k])
		if stuk == "het paadje": vrij["de schuine punt"] = Rect2(54, 200, 24, 24)
		for id: String in w.dieren():
			var d: Node2D = w.dier(id)
			for k: String in vrij:
				if id == "tuinman" and stuk == "de planten" and k == "plant 1": waar(_ervoor(d, vrij[k]) < 60, "%s: de tuinman giet, en staat hoogstens een stukje voor plant 1 (%d)" % [stuk, _ervoor(d, vrij[k])])
				else: gelijk(_ervoor(d, vrij[k]), 0, "%s: pixels van %s voor %s" % [stuk, id, k])
			waar(d.voet().y <= 318.0 and d.vlak().position.x > -4.0 and d.vlak().end.x < 274.0, "%s: %s staat in beeld: %s" % [stuk, id, d.vlak()])
		var allen: Array = w.dieren().values()
		for i in allen.size(): for k in i:
			var samen: bool = allen[i].wie in ["noera", "yara", "rana"] and allen[k].wie in ["noera", "yara", "rana"]
			waar(absf(allen[i].voet().x - allen[k].voet().x) > (24.0 if samen else 30.0) or absf(allen[i].voet().y - allen[k].voet().y) > 40.0, "%s: %s en %s staan naast elkaar" % [stuk, allen[i].wie, allen[k].wie])
		await _weg()

## Op een tablet zie je met twee rijen in de tas maar 232 rijen. Iedereen staat dan in beeld, met alle borden, de planten en de top van de toren.
func test_op_een_tablet() -> void:
	for maat in TABLETS:
		var r := await _tuin(maat)
		var w := r.wereld
		var onder: float = r.paneel.position.y
		var f := maat.x / 270.0
		for s: String in STAAN: waar(w.op_scherm(Platen.op_plek(w.plek, w.staplek(s).x, w.staplek(s).y)).y + 4.0 * f < onder, "%s staat in beeld op %s" % [s, maat])
		for k: String in tuin["borden"]: waar(Rect2(0, 0, maat.x, onder).encloses(Rect2(w.op_scherm(_om(tuin["borden"][k]).position), _om(tuin["borden"][k]).size * f)), "het bord %s is helemaal te zien op %s" % [k, maat])
		for k: String in tuin["planten"]: waar(w.op_scherm(_plantvak(tuin["planten"][k]).position).y > 0.0, "plant %s is helemaal te zien op %s" % [k, maat])
		waar(w.op_scherm(_v(tuin["toren"]["top"])).y > 40.0, "de toren met zijn lichtjes is te zien op %s" % maat)
		await _weg()

## Van dichtbij staat waar het om gaat in beeld, op een telefoon en op een tablet.
func test_zoom() -> void:
	for maat in MATEN:
		var r := await _tuin(maat)
		var w := r.wereld
		for z: Array in [["strook", [_plantvak(tuin["planten"]["1"]), _plantvak(tuin["planten"]["4"]), _om(tuin["planten"]["1"]["bordje"]), _om(tuin["planten"]["4"]["bordje"])]], ["bed", [_om(tuin["borden"]["bloembed"]), Rect2(88, 236, 96, 32)]],
				["boom", [_om(tuin["borden"]["boom"])]], ["klimop", [Rect2(52, 198, 26, 52)]]]:
			r.zoom(z[0])
			w._zoom.x = w._zoom.z
			w._zet_camera()
			for vak: Rect2 in z[1]:
				var hier := Rect2(w.op_scherm(vak.position), w.op_scherm(vak.end) - w.op_scherm(vak.position))
				waar(Rect2(0, 0, maat.x, r.paneel.position.y).grow(1.0).encloses(hier), "zoom %s op %s: %s is te zien (%s)" % [z[0], maat, vak, hier])
			waar(w._raam.position.y <= 0.01, "zoom %s op %s: er zit geen streep papier boven" % [z[0], maat])
			r.zoom("")
			w._zoom.x = 1.0
		await _weg()

# ------------------------------------------------------------------ wat er staat

func test_grapjes() -> void:
	var r := await _tuin()
	var w := r.wereld
	for g: Dictionary in Platen.plek("tuin")["grapjes"]:
		if g["ding"] == "kleintje": w.zet_beeld("kleintje", "kleintje#0")
		var was: String = w.ding(g["ding"])["naam"]
		await w.speel_grapje(g["id"])
		gelijk([w.ding(g["ding"])["bezig"], w.ding(g["ding"])["naam"]], [false, was], g["id"] + " is klaar, en staat er weer zoals het stond")
	await _weg()

## Een blad valt uit de boom, of van een bloem, tot op de grond, en is dan weer weg: zo kan het nog eens.
func test_wat_er_valt() -> void:
	var r := await _tuin()
	for id: String in tuin["valt"]:
		var som := Vector2.ZERO
		for s: Dictionary in tuin["valt"][id]:
			if s.has("schuif"): som += _v(s["schuif"])
			waar(not s.has("beeld") or Platen.heeft_ding("tuin", s["beeld"]), "%s: beeldje %s" % [id, s.get("beeld", "")])
		waar(r.wereld.ding(id)["px"].y + som.y > 240.0, "%s komt op de grond (%s)" % [id, som])
		for keer in 2:
			await r.toon(id, tuin["valt"][id])
			gelijk([r.wereld.ding(id)["naam"], r.wereld.ding(id)["schuif"], r.wereld.ding(id)["bezig"]], ["niets", Vector2.ZERO, false], id + " is weer weg")
	await _weg()

## Heeft de boom water gehad, of staat het paadje open, dan doet een tik dat niet terug.
func test_grapje_laat_het_zoals_het_is() -> void:
	var r := await _tuin()
	for q: Array in [["moerbeiboom", "moerbeiboom#vol"], ["klimop", "klimop#paadje"], ["bloembed", "bloembed#fris"], ["kruiwagen", "kruiwagen#leeg"], ["bloembedbord", "bloembedbord#licht"], ["boombord", "boombord#licht"]]:
		r.wereld.zet_beeld(q[0], q[1])
		await r.wereld.speel_grapje(q[0])
		gelijk(r.wereld.ding(q[0])["naam"], q[1], q[0])
	await _weg()

## Het hout binnen de lijst is leeg en een kleur, precies waar tuin.json zegt dat de letters komen, ook als het bord licht geeft; en groot genoeg voor zijn woord.
func test_borden() -> void:
	var lijst := [["bloembedbord", "bloembedbord", tuin["borden"]["bloembed"]], ["bloembedbord", "bloembedbord#licht", tuin["borden"]["bloembed"]], ["boombord", "boombord", tuin["borden"]["boom"]], ["boombord", "boombord#licht", tuin["borden"]["boom"]]]
	for k: String in tuin["planten"]: lijst.append(["stok_" + k, "stok_" + k, tuin["planten"][k]["bordje"]])
	for q: Array in lijst:
		var img := _beeld(Platen.ding("tuin", q[1]))
		var vak := _om(q[2]).grow(-0.5)
		var hoek := _hoek(q[0], q[1])
		var kleuren := {}
		for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[img.get_pixelv(Vector2i(Vector2(x, y) - hoek))] = true
		gelijk(kleuren.size(), 1, "kleuren op het lege " + q[1])
		waar(kleuren.keys()[0].get_luminance() < 0.4, q[1] + " is donker")
	waar(tuin["borden"]["bloembed"]["breed"] >= 37 and tuin["borden"]["bloembed"]["hoog"] >= 22, "het bord van het bed is groot genoeg voor vier letters")
	waar(tuin["borden"]["boom"]["breed"] >= 39 and tuin["borden"]["boom"]["hoog"] >= 32, "dat van de boom is groot genoeg voor de krul")
	for q: Array in [["bloembed", "banaat"], ["bloembed", "nabaat"], ["boom", "toet"]]:
		var b: Dictionary = tuin["borden"][q[0]]
		var o := Opschrift.maak(q[1], b)
		waar(not o.lichtjes().is_empty(), q[1] + " heeft lichtjes")
		for p in o.lichtjes(): waar(_om(b).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [q[1], p])
		o.free()

## De planten: elke letter die er een los heeft past op elk stokje, met zijn staart en zijn bloemen, zonder het hekje, een bordje of zijn buur te raken.
func _plantvak(p: Dictionary) -> Rect2: return Rect2(p["voet"][0] - 35.0, p["voet"][1] - 42.0, 37.0, 39.0)

func test_planten() -> void:
	var letters: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://kern/letters.json"))["letters"]
	var hek := Vector2i(_hoek("hekje", "hekje")).y
	for nr: String in tuin["planten"]:
		var p: Dictionary = tuin["planten"][nr]
		var vak := _plantvak(p)
		for k: String in letters:
			if not k.ends_with("_los"): continue
			var om := Rect2()
			for l in Schrijver.lees(letters[k]):
				var r := Schrijver.kader([l]).grow(10.5 if l.size() > 1 else 14.0)      # een stengel, of een bloem op zijn lichtje
				om = r if not om.has_area() else om.merge(r)
			var schaal := minf(minf(float(p["hoog"]) / 137.0, LetterPlant.BREEDST / om.size.x), LetterPlant.HOOGST / om.size.y)      # een brede of een heel hoge letter wordt een kleinere plant
			waar(om.size.x * schaal <= vak.size.x and om.size.y * schaal <= vak.size.y + 0.5, "%s past op stokje %s: %s in %s" % [k, nr, om.size * schaal, vak.size])
		if nr != "los": waar(vak.end.y <= hek + 1.0, "stokje %s: de letter hangt boven het hekje: %s, en het hekje begint op %d" % [nr, vak.end.y, hek])
		waar(vak.end.y <= _om(p["bordje"]).position.y, "stokje %s: en boven zijn bordje" % nr)
		for ander: String in tuin["planten"]: if ander != nr: waar(not vak.intersects(_plantvak(tuin["planten"][ander])), "stokje %s en %s raken elkaar niet" % [nr, ander])
		var stok := _pixels("stok_" + nr, "stok_" + nr)
		waar(stok.has(Vector2i(p["voet"][0], p["voet"][1] - 3)) and stok.has(Vector2i(p["voet"][0], p["voet"][1] - 40)), "stokje %s staat op zijn voet, en is 42 hoog" % nr)
	# van de tuindeur af lees je ze: 1 staat er het dichtst bij
	var rij := ["1", "2", "3", "4"]
	for i in 3: waar(tuin["planten"][rij[i]]["voet"][0] - tuin["planten"][rij[i + 1]]["voet"][0] >= 36, "de stokjes staan ver genoeg uit elkaar")

## Hetzelfde met de planten zelf (ui/letterplant.gd), zoals ze in het spel groeien: de stengel en de bloemen van elke letter blijven op hun eigen plaats.
func test_echte_planten() -> void:
	if not ResourceLoader.exists("res://ui/letterplant.gd"): return
	var soort: GDScript = load("res://ui/letterplant.gd")
	var letters: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://kern/letters.json"))["letters"]
	var hek := _hoek("hekje", "hekje").y
	for nr: String in tuin["planten"]:
		var vak := _plantvak(tuin["planten"][nr])
		for k: String in letters:
			if not k.ends_with("_los") or k == "laamalif_los": continue      # Laam en Alif samen zijn twee letters: die groeien niet uit een zaadje
			var letter := k.trim_suffix("_los")
			if Woorden.letter(letter).is_empty(): continue                   # een letter van een verhaal dat er nog niet is
			var p: Node2D = soort.call("van", letter, soort.call("gewoon", letter), tuin["planten"][nr])
			var om := Rect2(p.position + Vector2(p.get("_hoek")), (p.get("_plaat") as Texture2D).get_size())
			for b: Vector2 in p.get("_bloem"): om = om.merge(Rect2(p.position + b - Vector2(3.5, 3.5), Vector2(7, 7)))
			waar(om.position.x >= vak.position.x - 1.0 and om.end.x <= vak.end.x + 2.0, "%s op stokje %s raakt zijn buur niet: %s in %s" % [letter, nr, om, vak])
			waar(om.position.y >= Platen.plek("tuin")["oorsprong"][1] - 61.0 or nr == "los", "%s op stokje %s blijft onder de dekpannen: %s" % [letter, nr, om])
			waar(om.end.y <= _om(tuin["planten"][nr]["bordje"]).position.y and (nr == "los" or om.end.y <= hek + 1.0), "%s op stokje %s hangt boven zijn bordje en het hekje: tot %s" % [letter, nr, om.end.y])
			p.free()

## Drie koppen tussen de bloemen: onder het bord, en achter de rand; en wat ze erbij halen ligt eronder, niet voor hun ogen.
func test_koppen() -> void:
	var bord := _om(tuin["borden"]["bloembed"])
	var r := await _tuin()
	var w := r.wereld
	for wie: String in tuin["bed"]:
		var punt: Array = tuin["bed"][wie]
		var laag: int = w.laag(Vector2(punt[0], punt[2]))
		for achter: String in ["bloembed", "bloembedbord"]: waar(w.ding(achter)["s"].z_index < laag, "de kop van %s zit voor %s" % [wie, achter])
		for voor: String in ["bedrand", "bedspul"]: waar(w.ding(voor)["s"].z_index > laag, "en achter %s" % voor)
		for beeld: String in ["#0", "#praat", "#nat"]:
			if not Platen.heeft("figuren2", wie + "/bed" + beeld): continue
			var q := Platen.plaat("figuren2", wie + "/bed" + beeld)
			var img := _beeld(q)
			var vak := Rect2(Vector2(punt[0], punt[1]) + q.schuif + Vector2(img.get_used_rect().position), img.get_used_rect().size)
			waar(not vak.intersects(bord), "%s%s valt niet voor het bord: %s" % [wie, beeld, vak])
	for wat: String in ["bedspul#kussen", "bedspul#deken", "bedspul#thee", "bedrand"]:
		var id := wat.get_slice("#", 0)
		waar(_hoek(id, wat).y >= 262.0 or id == "bedrand" and _hoek(id, wat).y >= 256.0, "%s begint onder hun ogen (%s)" % [wat, _hoek(id, wat).y])
	for k: String in ["rood", "geel", "blauw"]:
		var wie: String = {"rood": "rana", "geel": "noera", "blauw": "yara"}[k]
		waar(absf(w.ding("strik_" + k)["px"].x - tuin["bed"][wie][0]) < 1.0, "de %s strik staat waar later %s zit" % [k, wie])
		for y in range(int(bord.position.y), int(bord.end.y)): for x in range(int(bord.position.x), int(bord.end.x)): if _pixels("strik_" + k, "strik_%s#0" % k).has(Vector2i(x, y)): fout("de %s strik staat voor het bord" % k)
	await _weg()

# ------------------------------------------------------------------ wat er verandert

## Hoeveel van dit beeldje groen is, en hoeveel pixels het heeft.
func _groen(id: String, naam: String) -> Vector2:
	var p := _pixels(id, naam)
	var n := 0
	for k: Vector2i in p: if p[k].g > p[k].r * 1.04 and p[k].g > p[k].b * 1.04: n += 1
	return Vector2(float(n) / p.size(), p.size())

## Slap en fris, dorstig en vol: dat moet je in een oogopslag zien, ook klein.
func test_dorst_en_water() -> void:
	waar(_groen("bloembed", "bloembed#fris").x > _groen("bloembed", "bloembed#slap").x + 0.3, "na het water is het bed groen: %s, en eerst %s" % [_groen("bloembed", "bloembed#fris"), _groen("bloembed", "bloembed#slap")])
	waar(_hoek("bloembed", "bloembed#fris").y < _hoek("bloembed", "bloembed#slap").y - 15.0, "en de bloemen staan een stuk hoger")
	var was := Vector2(-1, 0)
	for s: String in ["dorst", "1", "2", "3"]:
		var nu := _groen("moerbeiboom", "moerbeiboom#" + s)
		waar(nu.x > was.x + 0.04, "de boom wordt met elke letter groener: %s %s" % [s, nu])
		waar(nu.y > was.y, "en voller: %s" % s)
		was = nu
	waar(_groen("moerbeiboom", "moerbeiboom#vol").x > _groen("moerbeiboom", "moerbeiboom#dorst").x + 0.4, "van dorstig naar vol is een groot verschil")
	var bessen := _pixels("moerbeiboom", "moerbeiboom#vol").values().filter(func(k: Color) -> bool: return k.b > k.g * 1.4 and k.get_luminance() < 0.35).size()
	waar(bessen > 150, "en hij hangt vol donkere bessen (%d)" % bessen)

## Het paadje in de klimop: naast de boom en zijn bord te zien, met de nok van het tuinhuis erachter.
func test_paadje() -> void:
	var dicht := _pixels("klimop", "klimop#dicht")
	var open := _pixels("klimop", "klimop#paadje")
	var ervoor := _pixels("moerbeiboom", "moerbeiboom#vol").merged(_pixels("boombord", "boombord#licht")).merged(_pixels("bloembed", "bloembed#fris"))
	var gat := 0
	var vrij := 0
	for p: Vector2i in open:
		if not Rect2i(50, 198, 28, 54).has_point(p) or dicht.get(p) == open[p]: continue
		gat += 1
		if not ervoor.has(p): vrij += 1
	waar(gat > 900 and vrij > gat * 0.8, "je ziet het paadje: %d van de %d pixels staat er niets voor" % [vrij, gat])
	var u: Array = Platen.plek("tuin")["uitgangen"][1]["vlak"]
	waar(Rect2(u[0], u[1], u[2], u[3]).grow(3.0).encloses(Rect2(50, 206, 28, 46)), "en daar tik je om erin te lopen: %s" % [u])
	# wat er omhoog steekt is de nok van een gewoon dak: links en rechts evenveel hout. In hoofdstukje 8 staat diezelfde nok groot voor je
	var hout: Array = open.keys().filter(func(p: Vector2i) -> bool: return Rect2i(54, 200, 24, 26).has_point(p) and open[p].r > 0.8 and open[p].b < 0.72 and open[p].r > open[p].g + 0.1)
	waar(hout.size() > 30 and not hout.any(func(p: Vector2i) -> bool: return ervoor.has(p)), "de nok is te zien (%d pixels hout)" % hout.size())
	var links := hout.filter(func(p: Vector2i) -> bool: return p.x < 64).size()
	waar(absi(hout.size() - 2 * links) <= hout.size() * 0.3, "en hij is recht: %d van de %d pixels links" % [links, hout.size()])

## De lucht boven het beeld sluit aan op rij 0, en daar houdt niets op: geen wolk, geen tak.
func test_lucht_erboven() -> void:
	var boven := Platen.beeld("tuin", "boven").get_image()
	var achter := Platen.beeld("tuin").get_image()
	for x in range(0, 270, 3):
		var a := boven.get_pixel(x, boven.get_height() - 1)
		var b := achter.get_pixel(x, 0)
		waar(Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length() < 0.09, "kolom %d sluit aan: %s en %s" % [x, a.to_html(false), b.to_html(false)])
	for id: String in ["moerbeiboom"]: for s: String in ["dorst", "1", "2", "3", "vol"]: waar(_hoek(id, id + "#" + s).y > 30.0, "de boom komt niet tot boven in beeld")
