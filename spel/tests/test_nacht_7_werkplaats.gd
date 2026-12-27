# SPDX-License-Identifier: GPL-3.0-or-later
extends Nacht7proef
## De werkplaats in de laatste nacht (docs/VERHAAL-7.md, hoofdstukje 5, stap 6 en 7): de leeuw in het raam, het bord voor je eigen naam, het achtste bord, en de drie plankjes boven de haven.

func test_een_eigen_vel() -> void:
	for n: String in ["naambord7", "naambord7#licht", "misbaahbord7", "misbaahbord7#bijna", "misbaahbord7#licht", "raam7#0", "raam7#3", "havenzicht7", "havenlijst7", "plankje7", "plankje7#licht"]:
		waar(Platen._atlas("res://plekken/werkplaats/dingen7").has(n) and Platen.ding("werkplaats", n) != null, n + " zit in dingen7")
		for v: String in ["dingen", "dingen3", "dingen4"]: waar(not Platen._atlas("res://plekken/werkplaats/" + v).has(n), "%s: en niet in %s" % [n, v])
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "werkplaats", "speler": "konijn", "maatje": Reis.SPELERS["maatje"]})
	await beelden(2)
	for d: String in ["naambord", "misbaahbord"]:
		gelijk(Platen.ding("werkplaats", w.ding(d)["naam"]).maat(), Vector2.ONE, "van %s is er in verhaal 1 niets te zien" % d)
		waar(not w.vlakken().has("ding:" + d), "en niets van aan te tikken")
	for g: String in ["leeuw_leunt", "lamp_langs", "plankje_aan"]: waar(ResourceLoader.exists("res://geluid/%s.ogg" % g), "geluid " + g)
	ruim_op()

## Je eigen naam: het hout is leeg en ruim, helemaal in beeld, niemand staat ervoor, en een tik telt op het hele bord. Wat het kind schreef past erop.
func test_je_eigen_naam() -> void:
	for maat in MATEN:
		var r := await _werkplaats(maat)
		var hout := _om(r.kade["borden"]["naam"])
		waar(hout.size.x >= 60.0 and hout.size.y >= 24.0, "ruim genoeg voor een lange naam: %s" % hout.size)
		waar(hout.position.y > _om(r.kade["borden"]["bed"]).end.y, "het hangt onder arnab")
		var img := Platen.ding("werkplaats", "naambord7@avond")
		waar(img != null, "het heeft een eigen nachtplaat")
		var vel := Platen.ding("werkplaats", "naambord7").tex.atlas.get_image()
		var reg := Platen.ding("werkplaats", "naambord7").tex.region
		var hoek := _vlak("werkplaats", "naambord", "naambord7").position
		var eerste := vel.get_pixelv(Vector2i(reg.position + hout.position - hoek) + Vector2i.ONE)
		for y in range(int(hout.position.y), int(hout.end.y), 3): for x in range(int(hout.position.x), int(hout.end.x), 3): waar(vel.get_pixelv(Vector2i(reg.position + Vector2(x, y) - hoek)).is_equal_approx(eerste), "leeg hout bij %d, %d" % [x, y])
		for q: Array in [["naambord", "naambord7", "naam"], ["misbaahbord", "misbaahbord7#bijna", "misbaah"]]:
			_wacht_op(r, q[0])
			waar(_in_beeld(r, _om(r.kade["borden"][q[2]]).grow(3.0)), "%s: %s is helemaal in beeld" % [maat, q[0]])
			var vlak: Rect2 = r.wereld.vlakken()["ding:" + q[0]]
			waar(vlak.size.x >= 48.0 and vlak.size.y >= 48.0, "%s: en groot genoeg om op te tikken: %s" % [maat, vlak.size])
			var t := _tikt(r, "werkplaats", q[0], q[1], ["ding:" + q[0]])
			waar(t[0] > 60 and t[1] <= 3, "%s: %s telt overal, op een puntje van een touwtje na: %d van de %d mis, %s" % [maat, q[0], t[1], t[0], t[2]])
			for d: Node2D in r.wereld.dieren().values(): waar(not d.vlak().intersects(_om(r.kade["borden"][q[2]])), "%s: %s staat er niet voor" % [maat, d.wie])
			_zoom(r, q[2])
			waar(_in_beeld(r, _om(r.kade["borden"][q[2]]).grow(3.0)), "%s: ook van dichtbij" % maat)
			_zoom(r, "")
		waar(int(Opschrift._past("misbaah", 48, 25).get("maat", 99)) >= 14, "misbaah is te lezen")
		ruim_op()

func test_het_bord_onthoudt_de_naam() -> void:
	var r := await _werkplaats()
	Werknacht7.potten7(r)
	gelijk([_nu(r, "verfpot_1"), Werknacht7.kleur("verfpot_3")], ["verfpot_1", "blauw"], "drie potten")
	Staat.gegevens["eigen_naam"] = {"kleur": "blauw", "hoog": 0.8, "lijnen": ["1000,1000 9000,3000"]}
	Werknacht7.hangt(r)
	gelijk([_nu(r, "naambord"), _nu(r, "verfpot_1")], ["naambord7#licht", "niets"], "het bord hangt, en de potten zijn weg")
	waar(r.wereld.toneel().get_children().any(func(n: Node) -> bool: return n is EigenNaam.Klein), "met de naam erop")
	Werknacht7.zet7(r)
	gelijk(_nu(r, "naambord"), "naambord7#licht", "komt het kind terug, dan hangt het er nog")
	Werknacht7.misbaah(r)
	gelijk(_nu(r, "misbaahbord"), "misbaahbord7#licht", "en het achtste bord is wakker")
	EigenNaam.wis()
	ruim_op()

## De leeuw kijkt door het raam: je ziet alleen wat erin past, en daarna is hij helemaal weg.
func test_de_leeuw_in_het_raam() -> void:
	var r := await _werkplaats()
	await Werknacht7.leeuw(r)
	var hij: Node2D = r.wereld.dier("leeuw")
	waar(hij != null and hij.get_parent() is Kijkgat, "hij zit achter het raam")
	var gat: Control = hij.get_parent()
	gelijk(Rect2(gat.position, gat.size), Rect2(46, 50, 35, 52), "zo groot als het glas")
	var oog: Vector2 = gat.position + hij.position + Vector2(0, -30)
	waar(Rect2(gat.position, gat.size).grow(-8.0).has_point(oog), "zijn gezicht is in het midden: %s" % oog)
	gelijk(r.wereld.dieren().size(), 4, "jij, Stip, Baba en de leeuw")
	r.plekken = {"werkplaats": Werknacht7.zet7.bind(r)}
	await r.begin("werkplaats", {"avond": true, "staplek": "speler"})      # het kind gaat weg en komt terug: alles wordt opnieuw neergezet
	await beelden(3)
	hij = r.wereld.dier("leeuw")
	waar(hij != null and hij.get_parent() is Kijkgat, "komt het kind terug, dan zit hij weer achter het raam, en niet op de vloer")
	await Werknacht7.leeuw_weg(r)
	await beelden(3)
	waar(r.wereld.dier("leeuw") == null, "en hij is weer weg")
	ruim_op()

## Het raam van dichtbij: elk plankje is helemaal in beeld, op elke maat, en groot genoeg om te lezen en op te tikken.
func test_drie_plankjes_boven_de_haven() -> void:
	gelijk(Werknacht7.Havenraam.ALFABET, JSON.parse_string(FileAccess.get_file_as_string("res://plekken/kade/kade.json"))["nacht7"]["vloot"].keys(), "de bootjes liggen zoals op de kade")
	for maat in MATEN:
		var r := await _werkplaats(maat)
		var h: Control = await Werknacht7.Havenraam.open(r)
		gelijk(h.aan, 0, "eerst zijn ze donker")
		var kwam: Array = []
		r.wereld.getikt.connect(func(id: String) -> void: kwam.append(id))
		for i in 3:
			var v: Rect2 = h.plank_vlak(i)
			waar(_in_beeld(r, v), "%s: plankje %d is helemaal in beeld: %s" % [maat, i, v])
			waar(v.size.y * r.wereld.maat() >= 48.0, "%s: en hoog genoeg voor een vinger" % maat)
			waar(int(Opschrift._past(h.WOORDEN[i], v.size.x, v.size.y).get("maat", 99)) >= 20, "%s is goed te lezen" % h.WOORDEN[i])
			_tik_op(h, v.get_center())
		waar(h.PLANKY[2] + 26.0 <= h.RIJEN[0][0] - 18.0, "de letters van de bootjes liggen niet achter het onderste plankje")
		gelijk(kwam, ["raam", "raam", "raam"], "een tik op een plankje is een tik op het raam")
		await h.lamp_langs()
		gelijk([h.aan, h._letters.all(func(o: Opschrift) -> bool: return o.is_wakker()), _nu(r, "raam")], [3, true, "raam7#3"], "de lamp glijdt langs, en ze zijn alle drie aan")
		await h.zegt_na()
		await h.dicht()
		waar(not is_instance_valid(h) or h.is_queued_for_deletion(), "en terug naar de kamer")
		Werknacht7.zet7(r)
		gelijk(_nu(r, "raam"), "raam7#3", "waar ze aan blijven")
		ruim_op()
