# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Wat er in de nacht van verhaal 3 op de oude plekken bij kwam: je bedstee in de werkplaats, en op het dak de stad, de haven en de toren (docs/VERHAAL-3.md, hoofdstukje 5).

const Bed := preload("res://plekken/werkplaats/bed.gd")
const Daknacht := preload("res://plekken/dak/daknacht.gd")
const Torenraam := preload("res://plekken/dak/torenraam.gd")
const NIEUW := ["kaaf", "laam", "miem", "sien"]

func _nacht(plek: String, maat := Vector2i(360, 640), waar := "speler") -> Regie:
	var h := await hoofd(maat)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 15
	Staat.begin_van(15)
	r.avond = true
	await r.begin(plek, {"avond": true, "staplek": waar})
	r.paneel.leg()
	return r

## De platen van verhaal 3 zitten in een eigen vel: dan verandert er niets aan wat eerdere verhalen inlezen. En elke plaat is te vragen zoals altijd.
func test_een_eigen_vel() -> void:
	for q: Array in [["werkplaats", ["bedstee#dicht", "bedstee#licht", "bedstee#kier", "bedstee#open", "bedbord", "bedbord#licht", "verfpot_1", "verfpot_2", "verfpot_3", "bed", "beddek", "bedlamp", "bedlamp#1", "bedveer"]],
			["dak", ["toren#licht", "toren#schim0", "toren#schim1", "toren#schim2", "toren#lager"] + NIEUW.map(func(l: String) -> String: return "letterlicht/%s#0" % l)]]:
		for n: String in q[1]:
			waar(Platen.heeft_ding(q[0], n) and Platen.ding(q[0], n) != null, "%s is er" % n)
			waar(not Platen._atlas("res://plekken/%s/dingen" % q[0]).has(n), "%s staat niet in het vel van eerder" % n)

func test_de_werkplaats_in_de_nacht() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844), Vector2i(768, 1024)]:
		var r := await _nacht("werkplaats", maat, "bed")
		waar(r.wereld.avond, "%s: het is er nacht" % maat)
		r.beeld("verfkast", "bedstee#licht")
		gelijk(r.wereld.ding("verfkast")["naam"], "bedstee#licht", "de kast is een bed")
		r.beeld("bedbord", "bedbord#licht")
		r.opschrift("bed", "arnab", "alles")
		var hout: Array = r.kade["borden"]["bed"]["midden"]
		waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).has_point(r.wereld.op_scherm(Vector2(hout[0], hout[1] - 20.0))), "%s: het bord is in beeld" % maat)
		for n: String in ["verfpot_1", "verfpot_2", "verfpot_3"]:
			r.beeld(n, n)
			r.wereld.gegevens["tikbaar"] = [n]
			await beelden()
			var v: Rect2 = r.wereld.vlakken().get("ding:" + n, Rect2())
			waar(v.end.y <= r.paneel.position.y + 1.0 and v.size.x >= 48.0 and v.size.y >= 48.0, "%s: %s is aan te tikken: %s, en de balk begint op %s" % [maat, n, v, r.paneel.position.y])
		await _weg()

## Het bed van dichtbij: een tik erop is een tik op de kast, jullie kruipen erin, en het deurtje gaat op een kier. Alles blijft goed als het kind intussen weggaat.
func test_het_bed_van_dichtbij() -> void:
	for wat: String in ["krab", "meeuw", ""]:
		var r := await _nacht("werkplaats", Vector2i(360, 640), "bed")
		var b: Control = await Bed.open(r, wat)
		waar(b.is_inside_tree() and r.wereld.ding("verfkast")["naam"] == "bedstee#open", "%s: het deurtje staat open" % wat)
		var getikt := []
		r.wereld.getikt.connect(func(id: String) -> void: getikt.append(id))
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = true
		b._gui_input(e)
		gelijk(getikt, ["verfkast"], "een tik op het bed")
		await b.erin()
		gelijk(b._erin, 1.0, "jullie liggen erin")
		waar(["speler", "maatje"].all(func(id: String) -> bool: return not r.wereld.dier(id).visible), "en staan dus niet meer in de kamer")
		await b.dicht()
		await beelden(2)
		waar(not is_instance_valid(b) and r.wereld.ding("verfkast")["naam"] == "bedstee#kier", "en het deurtje staat op een kier")
		await _weg()
	var r := await _nacht("werkplaats", Vector2i(360, 640), "bed")
	var b: Control = await Bed.open(r, "krab")
	Hoofd.nu.stop_verhaal()
	await beelden(3)
	waar(not is_instance_valid(b) or b.is_inside_tree(), "stoppen middenin geeft geen fout")
	ruim_op()

## Kaaf, Laam, Miem en Sien staan elk op vier huizen, op een plaats waar eerder ook een letter stond; de andere huizen zijn gewone raampjes. Nergens staat er iets naars, ook niet als er pas
## een paar aan zijn, en nooit Sien met Miem erachter zonder Kaaf.
func test_de_stad() -> void:
	var r := await _nacht("dak")
	var huizen := []
	for l: String in ["baa", "alif", "noen", "raa"]: huizen.append_array(r.kade["stad"][l])
	var bezet: Array = r.kade["raampjes"].duplicate()
	for l: String in NIEUW:
		gelijk(r.kade["stad"][l].size(), 4, l)
		bezet.append_array(r.kade["stad"][l])
	waar(bezet.all(func(p: Array) -> bool: return p in huizen) and bezet.size() == huizen.size() and range(bezet.size()).all(func(i: int) -> bool: return bezet.find(bezet[i]) == i), "elk huis een keer: %s" % [bezet])
	var grof := ["رب", "بار"]
	for regel in FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../gereedschap/woorden/grof.txt")).split("\n", false): if not regel.begins_with("#"): grof.append(regel.get_slice("\t", 0))
	for k in range(1, 16):
		var aan := []
		for i in 4: if k & (1 << i): for p: Array in r.kade["stad"][NIEUW[i]]: aan.append([Vector2(p[0], p[1]), NIEUW[i]])
		aan.sort_custom(func(a: Array, b: Array) -> bool: return a[0].x > b[0].x)
		for i in aan.size():
			var rij := [aan[i]]
			for q: Array in aan.slice(i + 1): if absf(q[0].y - rij[-1][0].y) <= 9.0 and rij[-1][0].x - q[0].x <= 34.0: rij.append(q)
			var woord := "".join(rij.map(func(q: Array) -> String: return Woorden.letter(q[1])["ar"]))
			waar(not grof.any(func(g: String) -> bool: return woord.begins_with(g)) and (not "سم" in woord or "سمك" in woord), "samen staat er iets naars: %s" % [rij])
	await _weg()

## Van de acht die al thuis zijn zie je de lantaarns, boven de huizen uit; en de vier nieuwe zoeken nog, elk op zijn eigen plaats.
func test_de_haven() -> void:
	var r := await _nacht("dak")
	gelijk(r.kade["boot"]["thuis"].size(), 8, "acht zijn er thuis")
	var ver: Array = NIEUW.map(func(l: String) -> Array: return r.kade["boot"]["ver"][l])
	waar(range(4).all(func(i: int) -> bool: return ver.find(ver[i]) == i), "de vier dobberen los van elkaar: %s" % [ver])
	var x: Array = ["miem", "laam", "sien", "kaaf"].map(func(l: String) -> float: return r.kade["boot"]["ver"][l][0])
	waar(x[0] > x[1] and x[1] > x[2] and x[2] > x[3], "van rechts naar links Miem, Laam, Sien, Kaaf: %s" % [x])
	Lantaarn.haven(r.wereld, r.kade)
	gelijk(Lantaarn.andere(r.wereld, 16).aantal, 16, "en zestien zijn nog ver weg")
	Stadslichtjes.maak(r.wereld, r.kade).raampjes()
	await beelden(2)
	await _weg()

## Je eigen bord, met de kwast en uit het hoofd: ook het vogeltje op Alif en het rondje op Raa zijn van het kind. Daarna hangt het klein boven het bed, in zijn kleur.
func test_je_eigen_deur() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(768, 1024)]:
		var r := await _nacht("werkplaats", maat, "bed")
		r.beeld("bedbord", "bedbord")
		var af: Variant = await _kind(r, r.schrijf_bord.bind("arnab", {"kwast": "blauw", "eigen": "deur", "hulp": ["hoofd", "hoofd", "hoofd", "pijlen"], "streepje": ["hoofd", "hoofd", "", ""], "plaatje": "konijn"}))
		gelijk([af, r.bord.stand()["standen"], EigenBord.is_er("deur")], [true, ["goud", "goud", "goud", "goud"], true], "%s: geschilderd en bewaard" % maat)
		var bord := EigenBord.letters("deur")
		for i in 4:
			gelijk(bord.tekens[i].is_empty(), i == 3, "letter %d heeft zijn klinkerteken, ook als dat vanzelf meesprong" % i)
			waar(bord.plaat(i, 60, "goud")["vul"].get_size().x > 0, "en hij is te tekenen")      # zonder scherm tekent het spel niets: vraag de plaat dus zelf
		waar(await _kind(r, r.lees.bind("arnab", false)) != "", "en te lezen")
		r.sluit_bord()
		r.eigen_bord("deur", "bed")
		await beelden(2)
		await _weg()
	Staat.gegevens.erase("eigen_borden")

## In de nacht ziet de kamer er anders uit, en er zit niemand meer in de kast of in de mand: een tik op de kast laat nooit de oude verfkast zien.
func test_alles_in_een_keer_nacht() -> void:
	var r := await _nacht("werkplaats", Vector2i(360, 640), "bed")
	Bed.nacht(r)
	gelijk(["raam", "fornuis", "verfkast", "mand"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"].trim_suffix("0").trim_suffix("1")), ["raam#nacht", "fornuis#gloeit", "bedstee#dicht", "mand#"], "de kamer")
	var speelde := []
	r.wereld.grapje_klaar.connect(func(id: String) -> void: speelde.append(id))
	for d: String in ["ketel", "verfkast", "mand", "raam"]:
		r.wereld.speel_grapje(d)
		await beelden(20)
	gelijk(speelde, ["ketel"], "de ketel rammelt, maar uit de kast, de mand en het raam komt niets van overdag")
	await _weg()

## Het bord boven het bed hangt voor dat van de rivier, en voor geen ander woord. Van dichtbij is het hele bord te zien, met alles wat erop staat.
func test_het_bord_boven_je_bed() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		var r := await _nacht("werkplaats", maat, "bed")
		Bed.nacht(r)
		r.beeld("bedbord", "bedbord#licht")
		var b: Dictionary = r.kade["borden"]["bed"]
		var q := Platen.ding("werkplaats", "bedbord")
		var hout := Rect2(b["midden"][0] - b["breed"] * 0.5, b["midden"][1] - b["hoog"] * 0.5, b["breed"], b["hoog"])
		var lijst := Rect2(Vector2(159, 176) + q.schuif, q.maat())
		waar(lijst.encloses(hout.grow(1.0)), "het hout ligt in zijn lijst: %s in %s" % [hout, lijst])
		for k: String in r.kade["borden"]:
			if k in ["bed", "wand_7"]: continue
			var w: Dictionary = r.kade["borden"][k]
			waar(not lijst.intersects(Rect2(w["midden"][0] - w["breed"] * 0.5, w["midden"][1] - w["hoog"] * 0.5 + 2.0, w["breed"], w["hoog"] - 4.0)), "%s: hij hangt niet voor %s (%s)" % [maat, k, w["woord"]])
		r.zoom("bed")
		for i in 90: if not r.wereld.staat_stil(): await beelden()
		var zicht := Rect2(0, 0, r.wereld.size.x, r.paneel.position.y)
		for punt: Vector2 in [hout.position, hout.end]: waar(zicht.has_point(r.wereld.op_scherm(punt)), "%s: van dichtbij valt %s van het bord buiten beeld: %s" % [maat, punt, r.wereld.op_scherm(punt)])
		await _weg()

## Alles wat er die nacht op het dak anders is, in een keer. Wie al thuis is ligt in de haven, de andere hebben nog een lantaarn; en verhaal 1 krijgt er geen lijn in de lucht van.
func test_het_dak_in_een_keer() -> void:
	var r := await _nacht("dak")
	var stad: Stadslichtjes = Daknacht.zet(r, ["miem"])
	await beelden(2)
	waar(stad.is_aan("miem") and not stad.is_aan("kaaf"), "Miem brandt in de stad, en Kaaf nog niet")
	waar(Daknacht.lantaarn(r, "miem") == null and Daknacht.lantaarn(r, "kaaf") != null, "Miem is er, en Kaaf dobbert nog")
	waar(r.kade["lucht_lijn"] and not Platen.punten("dak").has("lucht_lijn"), "de lijn in de lucht is er alleen in dit hoofdstukje")
	for l: String in ["laam", "sien", "kaaf"]:
		await Daknacht.draait_bij(r, l)
		waar(Daknacht.lantaarn(r, l) == null and Daknacht.boot(r, l) != null, l + ": de lantaarn werd een bootje")
		await Daknacht.vaart_binnen(r, l)
		var lig: Array = r.kade["boot"]["lig"][Daknacht.PLAATS[l]]
		gelijk(Daknacht.boot(r, l).position, Vector2(lig[0], lig[1]), l + " ligt op zijn plaats")
	var x: Array = ["miem", "laam", "sien", "kaaf"].map(func(l: String) -> float: return Daknacht.boot(r, l).position.x)
	waar(x[0] > x[1] and x[1] > x[2] and x[2] > x[3], "van rechts naar links Miem, Laam, Sien, Kaaf: %s" % [x])
	Daknacht.slot(r)
	await beelden(2)
	waar(r.wereld.ding("toren")["naam"] == "toren#lager" and r.wereld.ding("stranddeur")["naam"].begins_with("stranddeur"), "het laatste beeld")
	await _weg()

## Alle acht de lantaarns in de haven zijn te zien: niet achter het nest, niet achter de toren, en nooit vlak boven een zeil, want een lichtje boven een letter is een andere letter.
func test_de_lantaarns_zijn_te_zien() -> void:
	var dak: Dictionary = Platen.punten("dak")
	for p: Array in dak["boot"]["thuis"]:
		waar(not Rect2(80, 170, 48, 90).has_point(Vector2(p[0], p[1])) and p[0] > 36 and p[0] < 196, "%s hangt niet achter het nest of de toren" % [p])
		for lig: Array in dak["boot"]["lig"]: waar(absf(p[0] - lig[0]) > 8.0, "%s hangt niet boven of voor het zeil op %s" % [p, lig])

## Het raam van de toren van dichtbij: er komt iemand voor het licht langs, hij blijft staan, en het gaat uit. Middenin stoppen geeft geen fout.
func test_het_raam_in_de_toren() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(768, 1024)]:
		var r := await _nacht("dak", maat)
		Daknacht.zet(r)
		var t: Control = await Torenraam.open(r)
		waar(t.is_inside_tree() and t.waar == Torenraam.VAN, "%s: het raam is er, en nog niemand" % maat)
		await t.schim()
		gelijk([t.staat, t.waar, r.wereld.ding("toren")["naam"]], [true, Torenraam.VOET, "toren#schim2"], "hij staat er, en duikt niet weg")
		var glas := Rect2(r.wereld.op_scherm(Vector2(90, 92)), r.wereld.op_scherm(Vector2(180, 176)) - r.wereld.op_scherm(Vector2(90, 92)))
		waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).encloses(glas) and glas.size.x > 110.0, "%s: groot genoeg om hem te zien, en helemaal in beeld: %s" % [maat, glas])
		await t.uit()
		gelijk([t.licht, r.wereld.ding("toren")["naam"]], [0.0, "toren#0"], "het lichtje is uit")
		await t.dicht()
		await beelden(2)
		waar(not is_instance_valid(t), "en we zijn weer op het dak")
		await _weg()
	var r := await _nacht("dak")
	Daknacht.zet(r)
	await Torenraam.open(r)
	Hoofd.nu.stop_verhaal()
	await beelden(3)
	ruim_op()

## Hetzelfde met de klok erbij: het kind stopt terwijl het raam opengaat, terwijl hij loopt, of terwijl het bed dichtbij komt. Er blijft niets hangen, en er komt geen fout.
func test_stoppen_middenin() -> void:
	for q: Array in [["dak", 0.2], ["dak", 1.5], ["dak", 2.6], ["werkplaats", 0.2], ["werkplaats", 0.7], ["werkplaats", 1.3]]:
		var r := await _nacht(q[0])
		Hoofd.rust = false
		if q[0] == "dak":
			Daknacht.zet(r)
			_kijk_en_wacht(r)
		else: _in_bed(r)
		await boom().create_timer(q[1]).timeout
		Hoofd.nu.stop_verhaal()
		await beelden(4)
		ruim_op()
		await beelden(4)

func _kijk_en_wacht(r: Regie) -> void:
	var t: Control = await Torenraam.open(r)
	await t.schim()
	await t.uit()

func _in_bed(r: Regie) -> void:
	Bed.nacht(r)
	var b: Control = await Bed.open(r, "krab")
	await b.erin()
	await b.dicht()

## Baba zit bij het luik met zijn ogen dicht, en doet er een open; Rana sjokt achter jullie aan, en rolt zich op in haar mand.
func test_wie_er_moe_is() -> void:
	var r := await _nacht("dak")
	r.zet("baba", "dak/baba", {"houding": "dut"})
	await beelden(2)
	waar(r.wereld.dier("baba").beeld().begins_with("dut"), "Baba zit met zijn ogen dicht")
	r.houding("baba", "dut_oog")
	await beelden(2)
	gelijk(r.wereld.dier("baba").beeld(), "dut_oog", "en met een oog open")
	await _weg()
	r = await _nacht("werkplaats")
	r.zet("rana", "werkplaats/rana", {"houding": "sip"})
	waar(r.wereld.dier("rana").heeft("sjokA") and r.wereld.dier("rana").heeft("sjokB"), "Rana sjokt als ze moe is")
	await _weg()
