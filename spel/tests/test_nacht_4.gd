# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Wat er in de warme nacht van verhaal 4 op de oude plekken bij kwam: twee borden in de werkplaats, en op het dak de matrasjes, het grote bord en de toren (docs/VERHAAL-4.md, hoofdstukje 5).

const Werknacht4 := preload("res://plekken/werkplaats/werknacht4.gd")
const Daknacht4 := preload("res://plekken/dak/daknacht4.gd")
const Torenzwaai := preload("res://plekken/dak/torenzwaai.gd")
const NIEUW := ["sjien", "thaa", "zaaj", "haa"]
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844), Vector2i(768, 1024)]

func _nacht(plek: String, maat := Vector2i(360, 640), waar := "speler") -> Regie:
	var h := await hoofd(maat)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 20
	Staat.begin_van(20)
	r.avond = true
	await r.begin(plek, {"avond": true, "staplek": waar})
	r.paneel.leg()
	return r

static func _om(b: Dictionary) -> Rect2: return Rect2(Vector2(b["midden"][0], b["midden"][1]) - Vector2(b["breed"], b["hoog"]) / 2.0, Vector2(b["breed"], b["hoog"]))
func _in_beeld(r: Regie, q: Rect2) -> bool: return Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).grow(1.0).encloses(Rect2(r.wereld.op_scherm(q.position), r.wereld.op_scherm(q.end) - r.wereld.op_scherm(q.position)))

## Alles van verhaal 4 zit in een eigen vel: dan verandert er niets aan wat eerdere verhalen inlezen.
func test_een_eigen_vel() -> void:
	for q: Array in [["werkplaats", ["winkelbord", "winkelbord#bijna", "winkelbord#licht", "rivierbord", "rivierbord#bijna", "rivierbord#licht", "raam#open"]],
			["dak", ["bedden", "bedden#veer1", "hierbord", "hierbord#licht", "hierglans#rood", "hierglans#geel", "hierglans#blauw", "toren#half", "toren#half_zoekt0", "toren#half_zoekt7", "toren#half_schim", "toren#half_zwaai0", "toren#half_laag", "bakkerdeur#0", "bakkerdeur#5",
				"torenraam4#0", "torenraam4#2", "torenraam4#kijkt", "torenraam4#leest", "torenraam4#poot3", "torenraam4#zwaait1"] + NIEUW.map(func(l: String) -> String: return "letterlicht/%s#0" % l)]]:
		for n: String in q[1]:
			waar(Platen.heeft_ding(q[0], n) and Platen.ding(q[0], n) != null, "%s is er" % n)
			for vel: String in ["dingen", "dingen3"]: waar(not Platen._atlas("res://plekken/%s/%s" % [q[0], vel]).has(n), "%s staat niet in %s" % [n, vel])

func test_baba_met_kussens() -> void:
	for n: String in ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB"]: waar(Platen.heeft("dieren", "baba@kussens/%s/0" % n), "Baba met zijn kussens kan " + n)

## De twee borden zijn helemaal in beeld en aan te tikken met hun lijst erbij, geen ander bord hangt ervoor, en verhaal 1 en 3 kennen ze niet.
func test_de_werkplaats() -> void:
	for maat in MATEN:
		var r := await _nacht("werkplaats", maat)
		for b: String in ["rivier", "winkel"]: waar(not r.kade["borden"].has(b), "%s hoort niet bij de borden van eerder" % b)
		Werknacht4.zet(r)
		r.zet("baba", "werkplaats/baba_wand", {"plaat": "baba@kussens"})
		await beelden(2)
		gelijk([r.wereld.ding("raam")["naam"], r.wereld.ding("rivierbord")["naam"], r.wereld.ding("winkelbord")["naam"]], ["raam#open", "rivierbord#bijna", "winkelbord#bijna"], "het raam staat open, en twee borden geven bijna licht")
		for q: Array in [["rivier", "nahr"], ["winkel", "doekkaan"]]:
			r.opschrift(q[0], q[1], "alles")
			var hout := _om(r.kade["borden"][q[0]])
			var ding: String = q[0] + "bord"
			r.wereld.gegevens["tikbaar"] = [ding]
			var mis := 0
			for y in range(int(hout.position.y) - 3, int(hout.end.y) + 4, 3): for x in range(int(hout.position.x) - 3, int(hout.end.x) + 4, 3): if r.wereld._wat(r.wereld.op_scherm(Vector2(x, y))) != "ding:" + ding: mis += 1
			gelijk(mis, 0, "%s: elke tik op het bord van %s telt, ook op zijn lijst" % [maat, q[0]])
			if maat.x < 480 or q[0] == "rivier": waar(_in_beeld(r, hout.grow(3.0)), "%s: het bord van %s is helemaal in beeld" % [maat, q[0]])
			waar(int(Opschrift._past(q[1], r.kade["borden"][q[0]]["breed"], r.kade["borden"][q[0]]["hoog"])["maat"]) >= (24 if q[0] == "rivier" else 16), "%s is te lezen" % q[1])
			for d: Node2D in r.wereld.dieren().values(): waar(not d.vlak().grow(-3.0).intersects(hout), "%s staat niet voor het bord van %s" % [d.wie, q[0]])
			Werknacht4.wakker(r, q[0])
			gelijk(r.wereld.ding(ding)["naam"], ding + "#licht", "en dan geeft het licht")
			r.zoom(q[0])
			r.wereld._zoom.x = r.wereld._zoom.z
			r.wereld._zet_camera()
			waar(_in_beeld(r, hout.grow(2.0)), "%s: van dichtbij is het bord van %s helemaal in beeld" % [maat, q[0]])
			r.zoom("")
			r.wereld._zoom.x = 1.0
			r.wereld._zet_camera()
		Werknacht4.zet(r)
		gelijk(r.wereld.ding("rivierbord")["naam"], "rivierbord#licht", "komt het kind terug, dan geeft het nog licht")
		await _weg()

## Op het dak: de matrasjes zijn aan te tikken, het bord is in beeld en leeg, en wie er staat staat er niet voor.
func test_het_dak() -> void:
	for maat in MATEN:
		var r := await _nacht("dak", maat)
		waar(not r.kade["borden"].has("hier"), "het grote bord hoort niet bij de borden van eerder")
		Daknacht4.zet4(r)
		r.zet("rana", "dak/rana_hut", {"houding": "slaapt"})
		r.zet("baba", "dak/baba")
		await beelden(2)
		waar(r.wereld.vlakken().get("ding:bedden", Rect2()).size.y >= 47.9, "%s: de matrasjes zijn aan te tikken" % maat)
		waar(not r.wereld.vlakken().has("ding:hierbord"), "het bord is er nog niet")
		await Daknacht4.hang_op(r)
		await beelden(1)
		var hout := _om(r.kade["borden"]["hier"])
		waar(_in_beeld(r, hout.grow(5.0)), "%s: het grote bord is helemaal in beeld" % maat)
		var v: Rect2 = r.wereld.vlakken().get("ding:hierbord", Rect2())
		waar(v.size.x >= 47.9 and v.size.y >= 47.9, "%s: het grote bord is aan te tikken: %s" % [maat, v.size])
		for id: String in ["rana", "baba", "speler", "maatje"]: waar(not r.wereld.dier(id).vlak().grow(-3.0).intersects(hout), "%s: %s staat niet voor het grote bord" % [maat, id])
		var top := Vector2(r.kade["toren"]["top"][0], r.kade["toren"]["top"][1])
		waar(not hout.grow(6.0).intersects(Rect2(top.x - 6, top.y, 12, 40)), "en het hangt niet voor de ramen van de toren")
		for kleur: String in ["rood", "geel", "blauw"]:
			Daknacht4.gaat_aan(r, kleur)
			gelijk([r.wereld.ding("hierbord")["naam"], r.wereld.ding("hierglans")["naam"], r.wereld.ding("toren")["naam"]], ["hierbord#licht", "hierglans#" + kleur, "toren#half"], "het geeft licht in jouw kleur, en het lichtje in de toren staat stil")
		for q: String in ["hier", "bedden"]:
			r.zoom(q)
			r.wereld._zoom.x = r.wereld._zoom.z
			r.wereld._zet_camera()
			waar(_in_beeld(r, hout.grow(4.0) if q == "hier" else Rect2(64, 276, 84, 28)), "%s: van dichtbij helemaal in beeld: %s" % [maat, q])
		await _weg()

## De vier letters komen thuis, in elke volgorde; hangt het grote bord er, dan steekt er geen half zeil bovenuit; en het laatste beeld.
func test_de_bootjes_en_het_slot() -> void:
	var r := await _nacht("dak")
	var stad := Daknacht4.zet4(r, ["haa"])
	gelijk(r.kade["boot"]["thuis"].size(), 12, "twaalf lantaarns in de haven")
	for l: String in NIEUW:
		gelijk(r.kade["stad"][l].size(), 4, "%s staat op vier huizen" % l)
		if l == "haa": continue
		var b := await Daknacht4.draait_bij4(r, l, 0.05)
		waar(b != null and b.lading == "nacht", "%s draait bij" % l)
		await Daknacht4.vaart_binnen4(r, l)
		await stad.gaat_aan(l)
		waar(stad.is_aan(l), "%s brandt in de stad" % l)
	var rij: Array = r.bootjes.filter(func(b: Variant) -> bool: return is_instance_valid(b)).map(func(b: Bootje) -> Array: return [b.position.x, b.letter])
	rij.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	gelijk(rij.map(func(q: Array) -> String: return q[1]), ["sjien", "zaaj", "thaa", "haa"], "van rechts naar links, zoals het verhaal zegt")
	await Daknacht4.hang_op(r)
	for b: Bootje in r.bootjes: gelijk(b.visible, not b.letter in Daknacht4.ACHTER, "het zeil van %s" % b.letter)
	Daknacht4.zoekt(r)
	waar(str(r.wereld.ding("toren")["naam"]).begins_with("toren#half_zoekt"), "het lichtje gaat heen en weer")
	Daknacht4.slot4(r)
	gelijk(r.wereld.ding("toren")["naam"], "toren#half_laag", "een raam lager")
	waar(str(r.wereld.ding("bakkerdeur")["naam"]).begins_with("bakkerdeur"), "bij de bakker gaat een luik op een kier")
	await _weg()

## Op de huizen in de stad staan de nieuwe letters nergens zo naast elkaar dat er iets naars staat, ook niet als er pas een paar thuis zijn. En ze staan ver genoeg van de raampjes.
func test_de_stad_zegt_niets_naars() -> void:
	var dak: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/dak/dak.json"))
	var grof := {}
	var lijst := ProjectSettings.globalize_path("res://").path_join("../gereedschap/woorden/grof.txt")
	if FileAccess.file_exists(lijst): for regel in FileAccess.get_file_as_string(lijst).split("\n", false): if not regel.begins_with("#"): grof[regel.get_slice("\t", 0)] = true
	for k in range(1, 16):
		var aan := []
		for i in NIEUW.size(): if k & (1 << i): for p: Array in dak["stad"][NIEUW[i]]: aan.append([Vector2(p[0], p[1]), NIEUW[i]])
		aan.sort_custom(func(a: Array, b: Array) -> bool: return a[0].x > b[0].x)
		for i in aan.size():
			if i > 0: waar(aan[i][0].distance_to(aan[i - 1][0]) > 5.0, "%s en %s staan niet op een huis" % [aan[i], aan[i - 1]])
			var rij := [aan[i]]
			for q: Array in aan.slice(i + 1): if absf(q[0].y - rij[-1][0].y) <= 9.0 and rij[-1][0].x - q[0].x <= 34.0: rij.append(q)
			var woord := "".join(rij.map(func(q: Array) -> String: return Woorden.letter(q[1])["ar"]))
			for g: String in grof: waar(not woord.begins_with(g), "%s: samen iets uit grof.txt" % [rij])

## Het raam in de toren van dichtbij: het gaat open, hij komt eruit, leest, zwaait, en het gaat weer dicht. Gaat het kind intussen weg, dan valt er niets om.
func test_hij_zwaait() -> void:
	for maat in MATEN:
		var r := await _nacht("dak", maat)
		Daknacht4.zet4(r)
		var t = await Torenzwaai.ga(r)
		waar(t.is_inside_tree() and t.raam == 0 and t.wie == "", "eerst is het raam dicht")
		await t.raam_open()
		gelijk([t.raam, t.wie, t.zakt], [2, "kijkt", 0.0], "het raam is open, en hij kijkt eruit")
		waar(_in_beeld(r, Rect2(70, 90, 132, 96)), "%s: hij is helemaal in beeld, met zijn poot" % maat)
		await t.leest()
		gelijk(t.wie, "leest", "hij leest jouw bord")
		await t.zwaait()
		waar(t.zwaait_nu and str(r.wereld.ding("toren")["naam"]).begins_with("toren#half_zwaai"), "en hij zwaait")
		await t.raam_dicht()
		gelijk([t.raam, t.wie, t.zwaait_nu], [0, "", false], "het raam is weer dicht")
		await t.dicht()
		await beelden(2)
		waar(r.wereld.toneel().get_node_or_null("torenzwaai") == null, "en je bent weer op het dak")
		await _weg()
	var r := await _nacht("dak")
	var t = await Torenzwaai.ga(r)
	r.stop()
	await t.raam_open()
	await t.zwaait()
	await t.dicht()
	await _weg()
