# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De heuvel: kloppen de punten in heuvel.json met het beeld, staat er niemand voor wat het kind moet zien, en is de worm in de bes echt de letter Waaw?
const DINGEN := ["toren", "zwerm", "kasraam", "tuindeur", "tuindeurbord", "tak", "bes", "karretje", "toeter", "leitje", "kleintje"]
const BEELDJES := ["kasraam#wit", "kasraam#schaduw0", "kasraam#schaduw1", "tuindeur#dicht", "tuindeur#rammel", "tuindeur#kier", "tuindeur#open", "tuindeurbord", "tuindeurbord#licht", "tak#0", "tak#wiebel0", "tak#wiebel1", "tak#zonder",
	"bes", "karretje", "toeter#0", "toeter#stoot0", "toeter#stoot1", "leitje", "toren#schildpad", "toren#duikt", "toren#0", "toren#knipper", "kleintje#0", "kleintje#krul0", "kleintje#krul1"]
const STRAKS := ["bes", "kleintje"]                      ## die zijn er pas als het verhaal ze neerzet
const STAAN := ["speler", "maatje", "kade", "tuin", "kasraam", "tak", "tuindeur", "toeter", "noera_muur", "yara_muur", "rana_muur", "rana_karretje", "rana_toeter", "rana_deur", "tuinman", "stip_kasraam", "stip_tak", "stip_tuindeur", "stip_karretje", "stip_toeter", "stip_kade"]
const ERACHTER := ["rana_karretje"]                      ## hier hoort iemand half achter iets te staan
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]

var heuvel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/heuvel/heuvel.json"))

static func _v(p: Array) -> Vector2: return Vector2(p[0], p[1])
static func _om(q: Dictionary) -> Rect2: return Rect2(_v(q["midden"]) - Vector2(q["breed"], q["hoog"]) / 2.0, Vector2(q["breed"], q["hoog"]))
static func _vier(p: Array) -> Rect2: return Rect2(p[0], p[1], p[2], p[3])

func _beeld(q: Platen.Plaat) -> Image: return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
func _ding(id: String) -> Dictionary: return Platen.plek("heuvel")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == id)[0]

## Waar de linkerbovenhoek van een beeldje van dit ding op de plek ligt.
func _hoek(id: String, naam: String) -> Vector2:
	var d := _ding(id)
	return Platen.op_plek(Platen.plek("heuvel"), d["x"], d["z"], d["y"]) + Platen.ding("heuvel", naam).schuif

## De kleur van dit beeldje op een punt van de plek; doorzichtig waar niets is.
func _kleur(id: String, naam: String, p: Vector2) -> Color:
	var img := _beeld(Platen.ding("heuvel", naam))
	var q := Vector2i((p - _hoek(id, naam)).floor())
	return img.get_pixelv(q) if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) else Color(0, 0, 0, 0)

## Hoeveel punten van dit vak (kunstpixels) dit dier bedekt.
func _ervoor(d: Node2D, vak: Rect2) -> int:
	var img: Image = (d.lijf().texture as AtlasTexture).atlas.get_image().get_region(Rect2i((d.lijf().texture as AtlasTexture).region))
	var hoek: Vector2 = d.vlak().position
	var n := 0
	for y in range(int(vak.position.y), int(vak.end.y)):
		for x in range(int(vak.position.x), int(vak.end.x)):
			var q := Vector2i((Vector2(x, y) - hoek).floor())
			if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) and img.get_pixelv(q).a > 0.5: n += 1
	return n

func _wereld(maat := MATEN[0], gegevens := {}) -> Scherm:
	var h := await hoofd(maat)
	var w := await h.ga("wereld", {"plek": "heuvel", "speler": "konijn", "maatje": Reis.SPELERS["maatje"]}.merged(gegevens, true))
	w.zet_vrij(maat.y - _balk(maat))
	await beelden(3)
	return w

## Zo hoog is de balk met de tas in twee rijen: op een telefoon van 360 x 640 zie je dan rij 0 tot 324, op een kleine tablet 232 rijen.
static func _balk(maat: Vector2i) -> float: return maxf(maat.y - 324.0 * maat.x / 270.0, 228.0 * maat.x / 480.0 if maat.x < 600 else 260.0)

## Iedereen die er in hoofdstukje 6 tegelijk staat, op zijn eigen plek.
func _zusjes(w: Scherm) -> Array:
	for id: String in ["noera", "yara", "rana"]: w.zet_dier({"id": id, "plaat": id, "staplek": id + "_muur"})
	await beelden(2)
	return ["noera", "yara", "rana", "speler", "maatje"].map(func(id: String) -> Node2D: return w.dier(id))

func test_alles_is_er() -> void:
	var p := Platen.plek("heuvel")
	for id: String in DINGEN: waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == id), "ding " + id)
	for n: String in BEELDJES: waar(Platen.heeft_ding("heuvel", n), "beeldje " + n)
	for s: String in STAAN: waar(p["staan"].has(s), "staplek " + s)
	gelijk(p["uitgangen"].map(func(u: Dictionary) -> Array: return [u["id"], u["naar"]]), [["kade", "kade"], ["tuin", "tuin"]], "uitgangen")
	for id: String in STRAKS: waar(_beeld(Platen.ding("heuvel", _ding(id)["beeld"][0])).get_used_rect().size == Vector2i.ZERO, id + " is er nog niet")
	for k: String in ["kasraam", "tak", "toeter", "tuindeur"]: waar(heuvel["zoom"].has(k), "zoom op " + k)

func test_tikvlakken() -> void:
	for maat in MATEN:
		var w := await _wereld(maat, {"speler": "", "maatje": ""})
		waar(not w.vlakken().has("ding:kleintje"), "het kleintje is er nog niet")
		w.zet_beeld("kleintje", "kleintje#0")
		w._zak_rand.z = -INF
		await beelden(2)
		var v: Dictionary = w.vlakken()
		for id: String in ["toren", "tuindeur", "tuindeurbord", "kasraam", "tak", "toeter", "kleintje"]: waar(v.has("ding:" + id), "%s is aan te tikken op %s" % [id, maat])
		for a: String in v:
			waar(v[a].size.x >= 48.0 and v[a].size.y >= 48.0, "%s is groot genoeg op %s: %s" % [a, maat, v[a].size])
			for b: String in v: if a < b and not (a == "ding:tuindeur" and b == "uitgang:tuin"): waar(not v[a].intersects(v[b]), "%s en %s liggen niet over elkaar op %s" % [a, b, maat])
		gelijk(w.uitgang_van("tuindeur"), "tuin", "de deur hoort bij de uitgang naar de tuin")
		ruim_op()

## Op elke staplek past iemand, en hij is goed te zien.
func test_staplekken() -> void:
	var w := await _wereld()
	var l: Node2D = w.dier("speler")
	for naam: String in STAAN:
		if naam in ERACHTER: continue
		waar(w.vrij(w.staplek(naam)), naam + " is vrij")
		waar(await w.loop("speler", naam), naam + " is te belopen")
		waar(w.bedekt(l.voet()) < 0.15, "%s: konijn achter een ding (%.2f)" % [naam, w.bedekt(l.voet())])
	ruim_op()

## De drie zusjes, jij en Stip passen naast het karretje. Er staat niemand voor de deur, het raam, het bord of het leitje, en voor niemands gezicht.
func test_iedereen_erop() -> void:
	var w := await _wereld()
	var allen: Array = await _zusjes(w)
	var gat := _vier(heuvel["deur"]["gat"])
	for d: Node2D in allen:
		waar(_ervoor(d, gat) < gat.get_area() * 0.04, "%s staat niet voor de deur: %d" % [d.wie, _ervoor(d, gat)])
		waar(_ervoor(d, w.vlak_van("kasraam")) < 12, "%s staat niet voor het raam: %d" % [d.wie, _ervoor(d, w.vlak_van("kasraam"))])
		for b: String in heuvel["borden"]: gelijk(_ervoor(d, _om(heuvel["borden"][b]).grow(2.0)), 0, "%s staat voor het bord %s" % [d.wie, b])
		gelijk(_ervoor(d, Rect2(184, 236, 28, 26)), 0, "%s staat voor de toeter" % d.wie)
		waar(w.bedekt(d.voet()) < 0.10, "%s staat achter een ding (%.2f)" % [d.wie, w.bedekt(d.voet())])
	for d: Node2D in [allen[3], allen[4]]:                   # jij en Stip staan vooraan: niet voor de gezichten van de zusjes
		for z: Node2D in allen.slice(0, 3): waar(_ervoor(d, Rect2(z.voet() + Vector2(-8, -36), Vector2(24 if z.wie != "rana" else 10, 24))) < 30, "%s staat voor het gezicht van %s" % [d.wie, z.wie])
	waar(allen[3].voet().distance_to(allen[4].voet()) > 38.0, "jij en Stip staan naast elkaar")
	for z: Node2D in allen.slice(0, 3): waar(_ervoor(allen[3], z.vlak()) < 140, "jij staat zo ver voor %s dat je haar helemaal ziet, op haar poten na: %d" % [z.wie, _ervoor(allen[3], z.vlak())])
	for d: Node2D in [allen[3], allen[4]]: waar(not w._bezet(d.voet(), [allen[3], allen[4]]), "%s hoeft geen stap opzij te doen" % d.wie)
	ruim_op()

## Tikt het kind iets aan waar het verhaal op wacht, of iemand, dan loopt zijn dier niet voor de deur, het raam, het leitje of een gezicht, en Stip ook niet.
func test_wie_erheen_loopt_staat_nergens_voor() -> void:
	var w := await _wereld(MATEN[0], {"dicht": ["tuin", "kade"]})
	await _zusjes(w)
	w.zet_beeld("tuindeur", "tuindeur#open")
	w.zet_dier({"id": "tuinman", "plaat": "tuinman@thee", "staplek": "tuinman"})
	w.gegevens["tikbaar"] = ["kasraam", "tak", "tuindeur", "tuindeurbord"]
	await beelden(2)
	for wat: String in ["ding:kasraam", "ding:tak", "ding:tuindeur", "ding:tuindeurbord", "dier:noera", "dier:yara", "dier:rana", "dier:tuinman"]:
		await w.loop("speler", "toeter")
		w.tik(w.vlakken()[wat].get_center())
		await beelden(6)
		for id: String in ["speler", "maatje"]:
			var d: Node2D = w.dier(id)
			waar(_ervoor(d, w.vlak_van("kasraam")) < 12, "na een tik op %s staat %s niet voor het raam" % [wat, id])
			waar(_ervoor(d, Rect2(16, 200, 52, 60)) < 60, "na een tik op %s staat %s niet voor de deur: %d" % [wat, id, _ervoor(d, Rect2(16, 200, 52, 60))])
			gelijk(_ervoor(d, _om(heuvel["borden"]["leitje"])), 0, "na een tik op %s staat %s voor het leitje" % [wat, id])
			for z: String in ["noera", "yara", "rana"]: waar(_ervoor(d, Rect2(w.dier(z).voet() + Vector2(-8, -36), Vector2(16, 20))) < 40, "na een tik op %s staat %s niet voor %s" % [wat, id, z])
	ruim_op()

## Wie de tuin in rent gaat achter de tuinman langs de deur in: niet voor zijn glazen thee, en niet over zijn hoed.
func test_de_tuin_in() -> void:
	var w := await _wereld()
	w.zet_beeld("tuindeur", "tuindeur#open")
	var t: Node2D = w.zet_dier({"id": "tuinman", "plaat": "tuinman@thee", "staplek": "tuinman"})
	var deur := _vier(heuvel["deur"]["gat"])
	var u: Dictionary = w.plek["uitgangen"][1]
	var van := Platen.op_plek(w.plek, u["loop"][0], u["loop"][1])
	var naar := Platen.op_plek(w.plek, w.buiten("tuin").x, w.buiten("tuin").y)
	waar(naar.x > deur.position.x + 12.0 and naar.x < deur.end.x - 12.0 and naar.y < deur.end.y, "wie weg is, is de deur in: %s" % naar)
	waar(van.distance_to(naar) > 40.0, "en liep daar rustig heen, want zolang duurt het tot hij weg is: %.0f" % van.distance_to(naar))
	for id: String in ["noera", "yara", "rana"]:
		var d: Node2D = w.zet_dier({"id": id, "plaat": id, "staplek": "tuin"})
		for i in 7:
			d.zet_neer(Platen.van_plek(w.plek, van.lerp(naar, i / 6.0)))
			waar(d.z_index < t.z_index, "%s loopt achter de tuinman" % id)
			waar(d.vlak().position.y > t.vlak().position.y - 3.0, "%s komt niet boven zijn hoed uit: %.0f" % [id, t.vlak().position.y - d.vlak().position.y])
		w.haal_weg(id)
	ruim_op()

## Wijst Stip iets aan, dan staat ze nergens voor: niet voor de deur, het raam of het leitje, en niet voor de zusjes of voor jou.
func test_stip_wijst() -> void:
	var w := await _wereld()
	await _zusjes(w)
	var m: Node2D = w.dier("maatje")
	for naam: String in STAAN.filter(func(s: String) -> bool: return s.begins_with("stip_")):
		if naam == "stip_tuindeur": await w.loop("speler", "speler")
		waar(await w.loop("maatje", naam), "%s: daar komt ze" % naam)
		await beelden(2)
		waar(_ervoor(m, w.vlak_van("kasraam")) < 12 and _ervoor(m, _vier(heuvel["deur"]["gat"])) < 60, "%s: niet voor het raam of de deur" % naam)
		for b: String in heuvel["borden"]: gelijk(_ervoor(m, _om(heuvel["borden"][b]).grow(2.0)), 0, "%s: voor het bord %s" % [naam, b])
		for id: String in ["noera", "yara", "rana", "speler"]: waar(_ervoor(m, Rect2(w.dier(id).voet() + Vector2(-10, -36), Vector2(24, 24))) < 30, "%s: niet voor %s" % [naam, id])
		waar(w.bedekt(m.voet()) < 0.20, "%s: ze is goed te zien (%.2f)" % [naam, w.bedekt(m.voet())])
	ruim_op()

## Wie van de kade komt loopt door tot voor de zusjes, met Stip ernaast. Halverwege stond je voor het leitje. Eerst zonder wachten, dan zoals het echt gaat.
func test_binnenkomen() -> void:
	for echt: bool in [false, true]:
		for maat in [MATEN[0], MATEN[2]]:
			var h := await hoofd(maat)
			Hoofd.rust = not echt
			Engine.time_scale = 6.0 if echt else 1.0
			var w := await h.ga("wereld", {"plek": "heuvel", "van": "kade", "speler": "konijn", "maatje": Reis.SPELERS["maatje"],
				"dieren": [["noera", "noera_muur"], ["yara", "yara_muur"], ["rana", "rana_karretje"]].map(func(q: Array) -> Dictionary: return {"id": q[0], "plaat": q[0], "staplek": q[1]})})
			w.zet_vrij(maat.y - _balk(maat))
			var stil := 0
			for i in 900:                                    # tot iedereen even stilstaat
				await beelden()
				stil = 0 if w.dieren().values().any(func(n: Node2D) -> bool: return n.loopt()) else stil + 1
				if stil > (90 if echt else 4): break
			var wat := "%s, %s" % [maat, "echt" if echt else "zonder wachten"]
			waar(w.dier("speler").voet().distance_to(Platen.op_plek(w.plek, w.staplek("speler").x, w.staplek("speler").y)) < 6.0, "%s: jij staat vooraan, op %s" % [wat, w.dier("speler").voet()])
			for id: String in ["speler", "maatje"]:
				gelijk(_ervoor(w.dier(id), _om(heuvel["borden"]["leitje"]).grow(2.0)), 0, "%s: %s staat voor het leitje" % [wat, id])
				waar(_ervoor(w.dier(id), _vier(heuvel["deur"]["gat"])) < 100, "%s: %s staat niet voor de deur" % [wat, id])
				waar(w.op_scherm(w.dier(id).voet()).y < w._vrij_tot, "%s: %s staat boven de balk" % [wat, id])
				for z: String in ["noera", "yara"]: waar(_ervoor(w.dier(id), Rect2(w.dier(z).voet() + Vector2(-8, -36), Vector2(24, 24))) < 20, "%s: %s staat niet voor %s" % [wat, id, z])
			Engine.time_scale = 1.0
			ruim_op()

## Rana staat eerst achter het karretje: je ziet haar oren, en niet veel meer.
func test_achter_het_karretje() -> void:
	var w := await _wereld()
	var r: Node2D = w.zet_dier({"id": "rana", "plaat": "rana", "staplek": "rana_karretje"})
	waar(r.z_index < w.ding("karretje")["s"].z_index and r.z_index < w.ding("leitje")["s"].z_index, "ze staat achter het karretje")
	waar(w.ding("toeter")["s"].z_index > w.ding("karretje")["s"].z_index - 40 and w.ding("leitje")["s"].z_index > w.ding("karretje")["s"].z_index, "het leitje hangt ervoor")
	ruim_op()

## De tuinman staat in de deuropening: hij past erin, met zijn hoed, en zijn twee glazen thee zijn helemaal te zien.
func test_de_tuinman_in_de_deur() -> void:
	var w := await _wereld(MATEN[0], {"staplek": "speler"})
	w.zet_beeld("tuindeur", "tuindeur#open")
	var plaat := "tuinman@thee" if Platen.heeft("dieren", "tuinman@thee/rust/0") else "tuinman"
	var t: Node2D = w.zet_dier({"id": "tuinman", "plaat": plaat, "staplek": "tuinman"})
	await _zusjes(w)
	var gat := _vier(heuvel["deur"]["gat"])
	var vak: Rect2 = t.vlak()
	waar(vak.position.x > gat.position.x - 3.0 and vak.end.x < gat.end.x + 3.0 and vak.position.y > gat.position.y, "hij past in de deur: %s in %s" % [vak, gat])
	waar(t.voet().y >= gat.end.y and t.voet().y < gat.end.y + 12.0, "hij staat op de drempel")
	for id: String in w.dieren(): if id != "tuinman" and w.dier(id).z_index > t.z_index: waar(_ervoor(w.dier(id), Rect2(vak.position, vak.size - Vector2(0, 14))) < 20, "%s staat niet voor de tuinman" % id)
	waar(w.bedekt(t.voet()) == 0.0, "er staat geen ding voor hem")
	ruim_op()

## Op elke maat staat iedereen boven de balk, en is alles waar je op tikt te zien. Van dichtbij is het hele ding in beeld.
func test_in_beeld() -> void:
	for maat in MATEN:
		var w := await _wereld(maat)
		var f := maat.x / 270.0
		var onder: float = w._vrij_tot
		for s: String in STAAN:
			var p: Vector2 = w.staplek(s)
			waar(w.op_scherm(Platen.op_plek(w.plek, p.x, p.y)).y + 5.0 * f < onder, "%s staat boven de balk op %s" % [s, maat])
		for q: Array in [["de top van de toren", _v(heuvel["toren"]["top"])], ["de bes", _vier(heuvel["tak"]["vak"]).position], ["het bord", _om(heuvel["borden"]["tuindeur"]).position], ["de letter op de muur", _v(heuvel["tak"]["muur"]) - Vector2(0, 24)], ["de zwevende letter", _v(heuvel["tak"]["letter"]) - Vector2(0, 22)]]:
			waar(w.op_scherm(q[1]).y >= 0.0 and w.op_scherm(q[1]).y < onder, "%s is te zien op %s: %s" % [q[0], maat, w.op_scherm(q[1])])
		for q: Array in [["kasraam", w.vlak_van("kasraam")], ["tak", _vier(heuvel["tak"]["vak"]).grow(4.0)], ["toeter", w.vlak_van("leitje")], ["toeter", Rect2(184, 236, 44, 26)], ["tuindeur", _om(heuvel["borden"]["tuindeur"]).grow(4.0)]]:
			var z: Array = heuvel["zoom"][q[0]]
			w.van_dichtbij(float(z[1]), float(z[0]), float(z[2 if w.ruim() else 3]))
			w._zoom.x = w._zoom.z
			w._zet_camera()
			for hoek: Vector2 in [q[1].position, q[1].end]: waar(Rect2(0, 0, maat.x, onder).grow(1.0).has_point(w.op_scherm(hoek)), "%s van dichtbij op %s: %s in %d" % [q[0], maat, w.op_scherm(hoek), onder])
			w.van_dichtbij(1.0)
			w._zoom.x = 1.0
		ruim_op()

## Is het beeld al dichtbij en gaat het naar een ander stuk, dan schuift het: opzij, en ook omhoog of omlaag. Omhoog versprong het in een keer.
func test_van_het_ene_stuk_naar_het_andere() -> void:
	var w := await _wereld()
	Hoofd.rust = false
	w.van_dichtbij(2.0, 140.0, 40.0)
	w.van_dichtbij(1.5, 150.0, 100.0)
	await beelden()
	waar(w._zoom_op < 60.0 and w._zoom.y < 144.0, "het is nog onderweg: %s, %s" % [w._zoom_op, w._zoom.y])
	for i in 400:
		await beelden()
		if w._zoom_op == 100.0 and w._zoom.y == 150.0: break
	gelijk([w._zoom_op, w._zoom.y, w._zoom.z], [100.0, 150.0, 1.5], "en dan is het er")
	w._zoom.x = 1.5
	w.van_dichtbij(1.0)
	w.van_dichtbij(2.0, 140.0, 40.0)
	await beelden()
	waar(w._zoom_op > 60.0, "ook als het beeld net weer gewoon werd: %s" % w._zoom_op)
	Hoofd.rust = true
	ruim_op()

func test_grapjes() -> void:
	var w := await _wereld()
	w.zet_beeld("kleintje", "kleintje#0")
	for g: Dictionary in Platen.plek("heuvel")["grapjes"]:
		var som := Vector2.ZERO
		for s: Dictionary in g["doet"]: if s.has("schuif"): som += _v(s["schuif"])
		gelijk(som, Vector2.ZERO, g["id"] + " eindigt waar het begon")
		await w.speel_grapje(g["id"])
		gelijk(w.ding(g["ding"])["bezig"], false, g["id"] + " is klaar")
	ruim_op()

## Er valt een bes uit de tak, precies op de neus van Stip, met paarse spetters, en daarna is hij weer weg.
func test_er_valt_een_bes() -> void:
	var w := await _wereld()
	var stappen: Array = heuvel["valt"]["bes"]
	var neus: Vector2 = w.ding("bes")["px"] + _v(stappen[0]["schuif"]) + _v(stappen[1]["schuif"])
	gelijk(w.dier("maatje").kijkt, 0, "ze kijkt naar ons")
	waar(neus.distance_to(w.dier("maatje").voet() + Vector2(4, -20)) < 1.5, "hij valt op haar neus: %s" % neus)
	waar(w.ding("bes")["s"].z_index > w.dier("maatje").z_index, "en ervoor, niet erachter")
	for keer in 2:
		await w.toon("bes", stappen)
		gelijk([w.ding("bes")["naam"], w.ding("bes")["schuif"], w.ding("bes")["bezig"]], ["niets", Vector2.ZERO, false], "daarna is hij er weer niet")
	# en in echte tijd: hij is onderweg te zien, en vliegt daarna niet terug naar de tak
	Hoofd.rust = false
	Engine.time_scale = 8.0
	var klaar := [false]
	var hoogst := 0.0
	var speel := func() -> void:
		await w.toon("bes", stappen)
		klaar[0] = true
	speel.call()
	var laatste := Vector2.ZERO
	var gezien := {}
	for i in 600:
		if klaar[0]: break
		var d: Dictionary = w.ding("bes")
		if str(d["naam"]).begins_with("bes") and d["s"].visible:
			gezien[d["naam"]] = true
			laatste = d["s"].position - d["px"]
			hoogst = maxf(hoogst, laatste.y)
		await beelden()
	Engine.time_scale = 1.0
	waar(klaar[0] and hoogst > 150.0 and laatste.y > 150.0, "hij viel, en verdween beneden: %s, %s" % [hoogst, laatste])
	waar(gezien.has("bes#vlek") and gezien.keys().any(func(q: String) -> bool: return q.begins_with("bes#spat")), "met spetters, en een vlekje op haar neus: %s" % [gezien.keys()])
	gelijk(w.ding("bes")["naam"], "niets", "en hij is weer weg")
	ruim_op()

## Het hout binnen de lijst is leeg en een kleur, precies waar heuvel.json zegt dat de letters komen, ook als het bord licht geeft; en het woord past erop.
func test_borden() -> void:
	for q: Array in [["tuindeur", "tuindeurbord", "tuindeurbord"], ["tuindeur", "tuindeurbord", "tuindeurbord#licht"], ["leitje", "leitje", "leitje"]]:
		var vak := _om(heuvel["borden"][q[0]]).grow(-0.5)
		var kleuren := {}
		for y in range(ceili(vak.position.y), floori(vak.end.y)): for x in range(ceili(vak.position.x), floori(vak.end.x)): kleuren[_kleur(q[1], q[2], Vector2(x, y))] = true
		gelijk(kleuren.size(), 1, "kleuren op het lege " + q[2])
		waar(kleuren.keys()[0].get_luminance() < 0.4 and kleuren.keys()[0].a == 1.0, q[2] + " is donker")
	for q: Array in [["tuindeur", "toet"], ["leitje", "baa"]]:
		var b: Dictionary = heuvel["borden"][q[0]]
		var o := Opschrift.maak(q[1], b)
		for p in o.lichtjes(): waar(_om(b).grow(1.0).has_point(p), "het lichtje van %s ligt op het bord: %s" % [q[1], p])
		o.free()
	var maat := _om(heuvel["borden"]["tuindeur"]).size
	waar(maat.x >= 39.0 and maat.y >= 32.0, "groot genoeg voor een krul boven Taa: %s" % maat)

## Leg de letter over de worm: elk punt midden op zijn lijn ligt op de bleke worm, door het gat in zijn kop zie je de donkere bes, en hij is precies zo dik.
func test_de_worm_is_waaw() -> void:
	var vak := _vier(heuvel["tak"]["vak"])
	var lijn := Schrijver.romp("waaw_los")[0]
	var doos := Schrijver.kader([lijn]).grow(LetterFiguur.DIK)
	var op := func(u: Vector2) -> Vector2: return vak.position + Vector2(u.x - doos.position.x, u.y - doos.position.y) / doos.size * vak.size
	var worm := func(p: Vector2) -> bool:
		var k := _kleur("tak", "tak#0", p)
		return k.a > 0.95 and k.g > 0.6 and k.g > k.b + 0.1
	var raak := 0
	for u in lijn: if worm.call(op.call(u)) or _kleur("tak", "tak#0", op.call(u)).to_html(false) == "3d2a38": raak += 1      # zijn ogen tellen mee
	waar(float(raak) / lijn.size() > 0.96, "de worm heeft de vorm van Waaw (%d van %d punten)" % [raak, lijn.size()])
	var gat: Vector2 = op.call(Vector2(61.5, -43.0) if doos.position.y < 0.0 and lijn[0].y < 0.0 else Vector2(61.5, 43.0))
	waar(_kleur("tak", "tak#0", gat).get_luminance() < 0.35 and _kleur("tak", "tak#0", gat).a == 1.0, "door zijn kop zie je de bes")
	var f := LetterFiguur.maak("waaw", float(heuvel["tak"]["hoog"]))
	waar(absf(f.vlak().size.x / f.vlak().size.y - vak.size.x / vak.size.y) < 0.03, "het vak heeft de maat van de letter: %s en %s" % [f.vlak().size, vak.size])
	# hij landt op de dekstenen, en past dan nog in beeld
	var onder: float = heuvel["tak"]["muur"][1] + f.vlak().end.y / LetterFiguur.PX
	waar(absf(onder - 159.0) < 3.0, "hij staat op de muur: %.1f" % onder)
	f.free()
	# en is hij eruit, dan is de dikke bes weg
	for u in lijn: waar(_kleur("tak", "tak#zonder", op.call(u)).a == 0.0, "zonder de dikke bes is hier niets")

## Het schildpadje zit een raam lager dan op het dak: dat is het onderste van de twee grote ramen. Het bovenste is leeg.
func test_de_toren() -> void:
	var raam := _v(heuvel["toren"]["raam"])
	var groen := func(naam: String, m: Vector2) -> int:
		var n := 0
		for y in range(-4, 4): for x in range(-4, 5): if _kleur("toren", naam, m + Vector2(x, y)).to_html(false) == "9ccb74": n += 1
		return n
	waar(groen.call("toren#schildpad", raam) > 4, "daar kijkt hij uit het raam")
	gelijk([groen.call("toren#0", raam), groen.call("toren#schildpad", raam - Vector2(0, 18))], [0, 0], "als hij wegduikt is het leeg, en het raam erboven ook")
	waar(absf(heuvel["toren"]["top"][1] - 140.0) < 1.0 and Platen.op_plek(Platen.plek("heuvel"), _ding("zwerm")["x"], _ding("zwerm")["z"]).distance_to(_v(heuvel["toren"]["top"])) < 2.0, "de lichtjes hangen om de top")

## Op een lange telefoon loopt de lucht naar boven door: zonder naad.
func test_de_lucht_erboven() -> void:
	var boven := Platen.beeld("heuvel", "boven").get_image()
	var hier := Platen.beeld("heuvel", "achter").get_image()
	gelijk(boven.get_size(), Vector2i(270, 120), "120 rijen")
	var anders := 0
	for x in 270:
		var a := boven.get_pixel(x, 119)
		var b := hier.get_pixel(x, 0)
		if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.12: anders += 1
	waar(anders < 6, "rij 0 sluit eraan: %d punten springen" % anders)
	for x in 270: waar(hier.get_pixel(x, 0).b > 0.85 and hier.get_pixel(x, 4).r < 0.75, "geen wolk of tak tegen de bovenrand, bij %d" % x)
