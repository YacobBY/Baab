# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## De ruimte op het scherm (ui/paneel.gd, regie._leg): op een lange telefoon wordt wat er over is geen leeg papier, maar een grotere ballon, een groter hoofd en grotere knoppen, en meer lucht
## boven de plek; en vooral een groter tekenvlak. Op een korte telefoon en een tablet blijft de verdeling zoals ze was.

const IPHONE: Array[float] = [0.0, 43.0, 0.0, 31.0]      ## een cameragat en een veegbalk
const KORT := Vector2i(360, 640)
const LANG := Vector2i(360, 779)       ## 390 x 844 css-pixels
const SCHERMEN := [KORT, Vector2i(376, 640), Vector2i(360, 670), Vector2i(360, 685), LANG, Vector2i(360, 800), Vector2i(360, 900), Vector2i(480, 640), Vector2i(540, 720), Vector2i(600, 863)]
const PLEKKEN := ["kade", "plein", "werkplaats", "dak"]

func _randen(vier: Array[float]) -> void: for i in 4: Hoofd.randen[i] = vier[i]

func _einde() -> void:
	_randen([0.0, 0.0, 0.0, 0.0] as Array[float])
	await _weg()

func _in_vak(buiten: Rect2, binnen: Rect2) -> bool: return buiten.grow(0.6).encloses(binnen)

# ------------------------------------------------------------------ de ballon

## Elke zin uit het verhaal past, op elk scherm: hoogstens twee regels, en op een korte telefoon een enkele keer drie. De ballon rekt nooit uit over de tas.
func test_elke_zin_past_in_de_ballon() -> void:
	var zinnen: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/zinnen.json"))["zinnen"]
	var drie := {}
	for maat: Vector2i in SCHERMEN:
		var r := await _toneel(maat)
		var p := r.paneel
		for id: String in zinnen:
			p.zeg("stip", "blij", Zinnen.tekst(id))
			gelijk(p.tekst(), Zinnen.tekst(id), "wat er staat is de zin zelf")
			await beelden()
			var regels := p._tekst.get_line_count()
			if regels > 2: drie[id] = true
			waar(regels <= (3 if Paneel.soort(maat.x, p.vrij) == "kort" else 2) and p._ballon.size == p._ballon.custom_minimum_size, "%s, %s: %d regels, de ballon is %s in plaats van %s" % [maat, id, regels, p._ballon.size, p._ballon.custom_minimum_size])
		for klank: String in ["naa… r", "marhaban", "anaa hoenaa", "jaa salaam", "jaa baabaa", "sjoekran", "ahlan wasahlan", "anaa noeraa", "anaa jaaraa"]:
			p.zeg_klank(klank)
			await beelden()
			waar(p._tekst.get_line_count() == 1 and p._ballon.size == p._ballon.custom_minimum_size, "%s: '%s' op een regel" % [maat, klank])
		await _einde()
	waar(drie.size() < zinnen.size() / 50, "drie regels blijft een uitzondering, hoogstens een op de vijftig: %s" % [drie.keys()])

## De diepe Haa staat er dik, net als in de hokjes: zo zie je dat hij anders klinkt dan de gewone. De zin erna niet meer.
func test_een_diepe_letter_staat_er_dik() -> void:
	var r := await _toneel(SCHERMEN[0])
	var p := r.paneel
	var gewoon := p._tekst.get_theme_font("font")
	p.zeg_klank("h", true)
	waar(p._tekst.get_theme_font("font") == Stijl.LEES_VET, "dik")
	p.zeg_klank("h")
	waar(p._tekst.get_theme_font("font") == gewoon, "gewoon")
	p.zeg_klank("h", true)
	p.zeg("stip", "blij", "Hoi!")
	waar(p._tekst.get_theme_font("font") == gewoon, "en een zin is weer gewoon")
	await _einde()

func test_een_nieuwe_regel_begint_na_een_punt() -> void:
	gelijk(Paneel.breek("Zie je die lange paal? Tik erop!", 320.0, 30), "Zie je die lange paal?\nTik erop!", "na een vraag begint de volgende zin op een nieuwe regel")
	gelijk(Paneel.breek("Roep zijn naam!", 320.0, 30), "Roep zijn naam!", "wat past blijft op een regel")
	var lang := Paneel.breek("Het wacht tot iemand zijn letter roept.", 320.0, 30).split("\n")
	waar(lang.size() == 2 and absi(lang[0].length() - lang[1].length()) < 12, "zonder punt worden het twee regels die ongeveer even lang zijn: %s" % [lang])
	gelijk(Paneel.breek("Zie je die lange paal? Tik erop!", 60.0, 30), "Zie je die lange paal? Tik erop!", "past het zo niet, dan doet het Label het zelf")

# ------------------------------------------------------------------ alles op zijn plaats

## Met een volle tas: alles staat op de balk en boven de veegbalk, niets ligt over elkaar, en elke knop is groot genoeg voor een kindervinger.
func test_alles_staat_op_de_balk() -> void:
	for randen: Array[float] in [[0.0, 0.0, 0.0, 0.0] as Array[float], IPHONE]: for maat: Vector2i in SCHERMEN:
		_randen(randen)
		var r := await _toneel(maat)
		var p := r.paneel
		for tas: Array in [[], ["thee"], ["thee", "kwast", "ketel", "lucifers"], ["thee", "kwast", "ketel", "lucifers", "bananen"]]:
			Staat.gegevens["tas"] = tas
			p.leg()
			await beelden(2)
			var wat := "%s, randen %s, %d spullen" % [maat, randen, tas.size()]
			var vrij := Rect2(0.0, 0.0, p.size.x, p.size.y - randen[3])
			gelijk(p.position.y + p.size.y, float(maat.y), wat + ": de balk loopt tot onderaan")
			var delen := {"ballon": p._ballon.get_rect(), "oor": p._oor.get_rect(), "deur": p._deur.get_rect()}
			for k: Control in p._rij.get_children(): delen[str(k.get_meta("wat"))] = Rect2(p._rij.position + k.position, k.size).grow(-2.0)      # zo groot wordt hij getekend
			for naam: String in delen:
				waar(_in_vak(vrij, delen[naam]), "%s: %s staat erop: %s in %s" % [wat, naam, delen[naam], vrij])
				if naam in ["oor", "deur"]: waar(delen[naam].size.x >= 48.0 and delen[naam].size.y >= 48.0, "%s: %s is groot genoeg: %s" % [wat, naam, delen[naam].size])
				for ander: String in delen: if ander > naam and not (naam.begins_with("tas/") and ander.begins_with("tas/")):
					waar(not delen[naam].grow(-0.6).intersects(delen[ander]), "%s: %s en %s liggen niet over elkaar: %s, %s" % [wat, naam, ander, delen[naam], delen[ander]])
			waar(_in_vak(Rect2(0.0, -20.0, p.size.x, vrij.size.y + 20.0), p.hoofd.get_rect()), "%s: het hoofd staat erop: %s" % [wat, p.hoofd.get_rect()])
			waar(not Rect2(p.hoofd.position.x + p.hoofd.size.x * 0.05, p.hoofd.position.y, p.hoofd.size.x * 0.9, p.hoofd.size.y).intersects(p._rij.get_rect().grow_individual(0.0, 0.0, -20.0, 0.0)) or not p.lang(), wat + ": het hoofd blijft naast de tas")
		await _einde()

## Een tik op de ballon, naast de ballon en op het hoofd is voor Stip; een tik op een speldje voor die letter.
func test_waar_je_op_tikt() -> void:
	for maat: Vector2i in [KORT, LANG, Vector2i(540, 720)]:
		var r := await _toneel(maat)
		var p := r.paneel
		p.zeg("stip", "blij", "Roep zijn naam!")
		await beelden(2)
		var raak: Array[String] = []
		p.getikt.connect(func(wat: String) -> void: raak.append(wat))
		for plek: Vector2 in [p._ballon.get_rect().get_center(), p.hoofd.get_rect().get_center(), p._rij.position + p.vakje("speld/noen").position + Vector2(20, 20)]:
			var e := InputEventScreenTouch.new()
			e.pressed = true
			e.position = plek
			p._gui_input(e)
		gelijk(raak, ["ballon", "ballon", "speldje:noen"], str(maat))
		await _einde()

# ------------------------------------------------------------------ meer plek, en een groter tekenvlak

## Wat er op een lange telefoon meer is: geen leeg papier, maar lucht boven de plek. En het tekenvlak wordt er alleen maar groter van.
func test_een_lange_telefoon_heeft_meer_plek() -> void:
	for plek: String in PLEKKEN:
		var was := 0.0
		for maat: Vector2i in [KORT, LANG]:
			var r := await _toneel(maat, {"plek": plek})
			r.vlak = TekenVlak.new()
			r._boven.add_child(r.vlak)
			r._leg()
			var w := r.wereld
			var px := w.size.x / 270.0
			if maat == KORT:
				gelijk([w._meer, r.paneel.position.y, r.vlak.size], [0.0, 480.0, Vector2(344, 352)], plek + ": op een korte telefoon blijft alles zoals het was")
				was = r.vlak.size.y
			else:
				waar(w._meer >= 55.0, "%s: ruim vijftig kunstpixels lucht erbij: %s" % [plek, w._meer])
				waar(w._boven.texture != null and w._boven.texture.get_size() == Vector2(270, w.BOVEN), plek + ": en die lucht is er ook")
				waar(absf(w.op_scherm(Vector2(0, -w._meer)).y) < 0.5 and absf(w.op_scherm(Vector2(0, 360)).y - r.paneel.position.y) < 0.6, "%s: de plek vult het beeld precies tot aan de balk: %s tot %s, balk op %s" % [plek, w.op_scherm(Vector2(0, -w._meer)).y, w.op_scherm(Vector2(0, 360)).y, r.paneel.position.y])
				waar(r.paneel.size.y <= 220.0, "%s: de balk is geen halve bladzij meer: %s" % [plek, r.paneel.size.y])
				waar(r.vlak.size.y >= was + 40.0 and r.vlak.size.x == 344.0, "%s: en het tekenvlak is hoger: %s" % [plek, r.vlak.size])
				waar(r.vlak.position.y >= 126.0 and r.vlak.position.y + r.vlak.size.y <= r.paneel.position.y, "%s: met boven plaats voor het kleine bord, en onder de balk vrij" % plek)
			waar(absf(px - 4.0 / 3.0) < 0.01, "een kunstpixel blijft even groot")
			await _einde()

## Ook elke plek die er nog bij komt: zonder lucht erboven wordt de balk hoger zodra het kind er binnenkomt, en dat springt.
func test_elke_plek_loopt_naar_boven_door() -> void:
	var n := 0
	for plek: String in DirAccess.get_directories_at("res://plekken"):
		if not FileAccess.file_exists("res://plekken/%s/plek.json" % plek): continue
		n += 1
		for beeld: String in ["boven", "boven_avond"] if Platen.beeld(plek, "avond") != null else ["boven"]:
			var t := Platen.beeld(plek, beeld)
			waar(t != null and t.get_size() == Vector2(270, 120), "%s heeft %s.png: maak die met bouw_boven() in haar plek.gd" % [plek, beeld])
	waar(n >= 4, "%d plekken gezien" % n)

## Een telefoon met een cameragat en een veegbalk: ook daar is het tekenvlak nergens kleiner dan het was.
func test_het_tekenvlak_wordt_nergens_kleiner() -> void:
	for randen: Array[float] in [[0.0, 0.0, 0.0, 0.0] as Array[float], IPHONE]: for hoog in range(640, 900, 13):
		_randen(randen)
		var maat: Dictionary = Regie.maten(Vector2(360, hoog))
		waar(maat["vlak"].size.y >= 352.0 - maxf(0.0, randen[1] + 162.0 + 480.0 + randen[3] - hoog) and maat["vlak"].size.x >= 344.0, "%d hoog, randen %s: %s" % [hoog, randen, maat["vlak"]])
		waar(maat["bord"].y >= 190.0, "en het bord ook niet: %s" % maat["bord"])
	_randen([0.0, 0.0, 0.0, 0.0] as Array[float])

## Wat vast klaargezet wordt heeft de maat die het straks krijgt: anders helpt het niet.
func test_klaarzetten_op_de_goede_maat() -> void:
	for maat: Vector2i in [KORT, LANG, Vector2i(540, 720)]:
		var r := await _toneel(maat)
		r.toon_bord("baab", [])
		r.vlak = TekenVlak.new()
		r._boven.add_child(r.vlak)
		r._leg()
		var straks: Dictionary = Regie.maten(Vector2(maat))
		gelijk([r.bord.size, r.vlak.size], [straks["bord"], straks["vlak"].size.round()], str(maat))
		await _einde()

## Van dichtbij blijft onderin hetzelfde te zien, vlak boven de balk; wat er op een lange telefoon meer is komt er boven bij.
func test_van_dichtbij() -> void:
	for plek: String in PLEKKEN:
		var stand := {}
		for maat: Vector2i in [KORT, LANG]:
			var r := await _toneel(maat, {"plek": plek})
			var w := r.wereld
			for z: String in r.kade.get("zoom", {}):
				r.zoom(z)
				w._zoom.x = w._zoom.z
				w._zet_camera()
				var hier: Vector2 = w.op_scherm(Vector2(135, 200)) - Vector2(0.0, r.paneel.position.y)
				if maat == KORT: stand[z] = hier
				else: waar(hier.distance_to(stand[z]) < 2.0, "%s, %s: %s, en op een korte telefoon %s" % [plek, z, hier, stand[z]])
				waar(w._raam.position.y <= 0.01, "%s, %s: er zit geen streep papier boven" % [plek, z])
			await _einde()

## De lucht om groot in te schrijven wordt er ook hoger van.
func test_in_de_lucht_schrijf_je_groter() -> void:
	var was := 0.0
	for maat: Vector2i in [KORT, LANG]:
		var r := await _toneel(maat, {"plek": "dak", "avond": true})
		r.schrijf_een_van(["alif"], "hoofd", "lucht")
		await beelden(2)
		if maat == KORT: was = r.vlak._schaal
		else: waar(r.vlak._schaal > was * 1.15, "Alif is er een stuk groter: %.2f, en op een korte telefoon %.2f" % [r.vlak._schaal, was])
		waar(r.wereld._boven.texture == Platen.beeld("dak", "boven_avond"), "'s nachts is de lucht erboven ook donker")
		await _einde()

# ------------------------------------------------------------------ draaien, de film, en de poort

func test_het_toestel_draait() -> void:
	var r := await _toneel(LANG)
	var lang := [r.wereld._meer, r.paneel.position, r.paneel.size, r.paneel._ballon.get_rect(), r.paneel.hoofd.get_rect(), r.paneel._oor.get_rect()]
	waar(r.paneel.lang() and lang[0] > 0.0, "eerst een lange telefoon")
	for maat: Vector2i in [Vector2i(540, 720), KORT, LANG]:
		_vp.size = maat
		await beelden(4)
		gelijk(r.paneel.lang(), maat == LANG, "%s" % maat)
		if maat != LANG: gelijk(r.wereld._meer, 0.0, "%s: dan is er geen lucht over" % maat)
	gelijk([r.wereld._meer, r.paneel.position, r.paneel.size, r.paneel._ballon.get_rect(), r.paneel.hoofd.get_rect(), r.paneel._oor.get_rect()], lang, "en terug staat alles weer waar het stond")
	await _einde()

## Tijdens de film ligt er geen balk: dan is er zoveel lucht te zien als er past. Daarna wat er boven de balk overblijft.
func test_na_de_film() -> void:
	var h := await hoofd(LANG)
	h.speel(1)
	var in_film := [-1.0]
	for i in 600:
		await beelden()
		var r: Regie = h.regie
		if r == null or r.paneel == null: continue
		if not r.paneel.visible and is_instance_valid(r.wereld): in_film[0] = r.wereld._meer
		if r._stap == "sloep": break
	gelijk(in_film[0], 120.0, "tijdens de film alle lucht die er is")
	waar(h.regie.wereld._meer > 0.0 and h.regie.wereld._meer < 120.0 and h.regie.wereld.position.y == 0.0, "en daarna zoveel als er boven de balk past: %s" % h.regie.wereld._meer)
	ruim_op()

## Aan het eind van hoofdstukje 1 kijk je door de poort: dat scherm deelt de ruimte net zo in.
func test_door_de_poort() -> void:
	for maat: Vector2i in [KORT, LANG, Vector2i(540, 720)]:
		var r := await _toneel(maat)
		var balk := r.paneel.position.y
		Hoofd.nu.stop_verhaal()
		await Hoofd.nu.ga("kijkje", {})
		var k: Scherm = Hoofd.nu.scherm
		gelijk(k._paneel.position.y, balk, "%s: de balk blijft waar hij was" % maat)
		if maat == LANG: waar(absf(k._y - Platen.plaat("kijkje", "boven").maat().y * k._f) < 120.0 and k._y > 0.0 and absf(k._y + 360.0 * k._f - balk) < 0.6, "en de poort loopt naar boven door: %s" % k._y)
		await beelden(3)
		ruim_op()
