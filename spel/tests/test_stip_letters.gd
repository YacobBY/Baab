# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## In dit spel is elke gouden stip het puntje van een letter, en Stip heeft er een aan haar staart. Die hangt dus nooit vlak onder of boven een letter, en niet op het hout van een bord:
## niet op haar plank, niet op de plek en niet in de balk. En een tik erop geeft gewoon een hint: het is geen lichtje om te vangen.
## Of het in het hele verhaal klopt kijken test_stip_h1_echt.gd tot en met test_stip_h5_echt.gd na. Het oplichten bij «Stip!» staat in test_stip_glinster_echt.gd.

const Balk := preload("res://tests/test_balk.gd")
const R := 5.5                         ## kunstpixels: de helft van haar stip, met zijn rand

# ------------------------------------------------------------------ op haar plank

## Haar staart hangt achter de plank langs omlaag. Hoe ze ook springt en hoe hard hij ook zwaait: de stip komt nooit boven de plank uit, waar het bord hangt.
func test_onder_de_plank() -> void:
	Hoofd.rust = false
	for kant: int in [0, 3]:
		var s := Stipje.maak(Stipje.OP_DE_PLANK, kant)
		var hoogst := INF
		var plaatjes := {}
		for zwaai: float in [-2.4, -1.0, 0.0, 1.0, 2.4]: for i in 21:
			s._zwaai = zwaai
			s._van = 0.0
			s._doel = 300.0
			s._sprong = i / 20.0
			hoogst = minf(hoogst, s.stip().y / PixelVak.PX - R)
			plaatjes[s._staart()] = true
		waar(hoogst > 0.0, "naar kant %d: de stip blijft onder de plank; hoogstens tot %.1f kunstpixels eronder" % [kant, hoogst])
		gelijk(plaatjes.size(), 5, "en hij zwaait echt")
		s.free()
	var los := Stipje.maak(Stipje.PLAAT)
	gelijk(los.stip(), Vector2.INF, "zonder plank heeft ze haar gewone staart")
	los.free()

## Achter de plank zie je de plek, met zijn eigen borden. Zou haar stip daar op het hout hangen, dan houdt ze haar staart achter haar rug.
func test_niet_voor_een_ander_bord() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var r := await _toneel(maat)
		r.zoom("bord")
		await beelden(3)
		r.toon_bord("baab", ["dof", "dof", "dof"])
		var w: Scherm = r.wereld
		waar(r.stip.mag.is_valid() and r.plank.stip == r.stip, "%s: de plank tekent haar staart, en ze kijkt waar hij mag hangen" % maat)
		var hangt := 0
		var weg := 0
		for x in range(30, maat.x - 30, 6):
			r.stip.position.x = x
			var mag: Callable = r.stip.mag
			r.stip.mag = Callable()
			var p: Vector2 = r.stip.position + r.stip.stip()
			r.stip.mag = mag
			var px: Vector2 = w._naar_px(p)
			var op := ""
			for b: String in r.kade["borden"]:
				var q: Dictionary = r.kade["borden"][b]
				var af := px - Vector2(q["midden"][0], q["midden"][1])
				if not Stipproef.hangt_er(w, q): continue
				if absf(af.x) < q["breed"] * 0.5 and absf(af.y - q["helling"] * af.x) < q["hoog"] * 0.5: op = b
			if r.stip.stip() == Vector2.INF: weg += 1
			else: hangt += 1
			if op != "": gelijk(r.stip.stip(), Vector2.INF, "%s: op %d hangt achter haar plank het bord %s" % [maat, x, op])
		waar(hangt > 20 and (weg > 0 or maat.x == 480), "%s: meestal hangt hij er gewoon (%d keer wel, %d keer niet)" % [maat, hangt, weg])      # op een tablet hangt er in hoofdstukje 1 niets achter
		await _weg()

## Haar plank hangt voor de plek langs. Zit het hout voor iemands ogen, dan hangt hij iets lager; en staat zij zelf ervoor, dan gaat ze een stukje opzij staan.
func test_haar_plank_maakt_plaats() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(360, 780), Vector2i(540, 720)]:
		for wie: String in ["plank", "stip"]:
			var r := await _toneel(maat)
			var w: Scherm = r.wereld
			var l: Node2D = w.dier("speler")
			l.zet_neer(Platen.van_plek(w.plek, Vector2(200, 200)))      # eerst uit de weg: zo hangt de plank gewoon
			r.toon_bord("baab", ["dof", "dof", "dof"])
			gelijk([r._zakt, r.stip.position.x], [0.0, r.bord.position.x + r.bord.size.x - 34.0], "%s: is er niemand, dan hangt alles gewoon, en staat ze bij de pijl" % maat)
			var was: Vector2 = r.stip.position
			r.sluit_bord()
			await beelden(3)
			l.draai(0)                                       # en dan staat het konijn precies daar met zijn ogen
			for i in 3:
				var hier: Vector2 = w._naar_px(was + (Vector2(-120.0, 5.0) if wie == "plank" else Vector2(0.0, -30.0)))
				l.zet_neer(Platen.van_plek(w.plek, l.voet() + hier - l.gezicht().get_center()))
				await beelden(2)
			var oog := Rect2(w.op_scherm(l.gezicht().position), l.gezicht().size * w.maat())
			r.toon_bord("baab", ["dof", "dof", "dof"])
			var hout := Rect2(r.plank.position.x - r.plank.breed * 0.5, r.plank.position.y, r.plank.breed, 7.0 * PixelVak.PX)
			if wie == "plank":
				waar(not hout.intersects(oog.grow(-1.0)) and r.stip.position.y > was.y and r.stip.position.y < was.y + 40.0, "%s: de plank hangt iets lager, onder zijn ogen door: %s, %s" % [maat, hout, oog])
				gelijk(r.stip.position.y, r.plank.position.y, "%s: en Stip staat erop" % maat)
			else: waar(absf(r.stip.position.x - oog.get_center().x) > 34.0 and was.x - r.stip.position.x < 76.0, "%s: ze staat een stukje opzij: %s, zijn ogen %s" % [maat, r.stip.position, oog])
			await _weg()

## Een tik op Stip op haar plank, en ook op haar gouden stip, is een vraag om hulp.
func test_een_tik_op_haar_plank() -> void:
	var r := await _toneel()
	r.toon_bord("baab", ["dof", "dof", "dof"])
	r.stip.position.x = 330.0
	for wat: String in ["haar", "haar stip"]:
		r._tussendoor.clear()
		r._hints = []
		r._vraag = "lees_jij_later_voor"
		r._zet_wacht("tik", "")
		r.wereld.tik(r.stip.position + (Vector2(0, -20) if wat == "haar" else r.stip.stip()))
		gelijk([r._tussendoor, r.stip.houding], [["lees_jij_later_voor"], "blij"], "een tik op %s" % wat)
		r._zet_wacht("")
	r._tussendoor.clear()
	r._zet_wacht("tik", "")
	r.wereld.tik(Vector2(60, 400))
	gelijk(r._tussendoor, [], "en ernaast niet")
	r._zet_wacht("")
	await _weg()

## En zo ook op de plek zelf, van elke kant: een tik precies op haar gouden stip is een tik op haar.
func test_een_tik_op_haar_stip() -> void:
	var r := await _toneel()
	var w: Scherm = r.wereld
	var m: Node2D = w.dier("maatje")
	w.dier("speler").zet_neer(Platen.van_plek(w.plek, Vector2(230, 300)))
	m.zet_neer(Platen.van_plek(w.plek, Vector2(135, 300)))
	var getikt: Array = []
	w.dier_getikt.connect(func(id: String) -> void: getikt.append(id))
	for kijkt: int in 4:
		getikt.clear()
		m.draai(kijkt)
		await beelden(2)
		w.tik(w.op_scherm(m.stip()))
		gelijk(getikt, ["maatje"], "naar kant %d: een tik op haar stip" % kijkt)
	await _weg()

# ------------------------------------------------------------------ in de balk

## Op haar portret zit de stip links. Er ligt nooit een speldje recht onder of boven, op geen enkel scherm, hoe vol de tas ook is en wat ze ook voelt.
func test_in_de_balk() -> void:
	for randen: Array[float] in [[0.0, 0.0, 0.0, 0.0] as Array[float], Balk.IPHONE]: for maat: Vector2i in Balk.SCHERMEN:
		for i in 4: Hoofd.randen[i] = randen[i]
		var r := await _toneel(maat)
		var p := r.paneel
		for tas: Array in [[], ["thee", "kwast", "ketel", "lucifers", "bananen"]]:
			Staat.gegevens["tas"] = tas
			p.leg()
			await beelden(2)
			for gevoel: String in ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht", "luistert"]:
				p.hoofd.zet("stip", gevoel)
				var wat := "%s, randen %s, %d spullen, %s" % [maat, randen, tas.size(), gevoel]
				var q: Vector2 = p.hoofd.position + p.hoofd.stip()
				var straal: float = 7.5 * p.hoofd._pixel
				waar(q.is_finite() and p.hoofd.get_rect().encloses(Rect2(q, Vector2.ZERO).grow(straal - 1.0)), "%s: haar stip is te zien: %s in %s" % [wat, q, p.hoofd.get_rect()])
				for k: Control in p._rij.get_children(): if str(k.get_meta("wat")).begins_with("speld/"):
					var v := Rect2(p._rij.position + k.position, k.size).grow(-2.0)
					waar(v.position.x >= q.x + straal - 1.5 or v.end.x < q.x - straal, "%s: %s ligt onder haar stip (%.0f): %s" % [wat, k.get_meta("wat"), q.x, v])
		p.hoofd.zet("baba")
		gelijk(p.hoofd.stip(), Vector2.INF, "Baba heeft er geen")
		for i in 4: Hoofd.randen[i] = 0.0
		await _weg()

# ------------------------------------------------------------------ op de plek

## Een letter zo hoog als hij breed is, met zijn midden zo ver van dit punt.
func _letter(p: Vector2, af: Vector2) -> Rect2: return Rect2(p + af - Vector2(12, 12), Vector2(24, 24))

## Komt er een letter vlak boven of onder haar stip, dan hangt haar staart naar de andere kant. Kan hij daar ook niet hangen, dan houdt ze hem achter haar rug. En is de letter weg, dan
## hangt hij er weer.
func test_bij_een_letter() -> void:
	var r := await _toneel()
	var w: Scherm = r.wereld
	var m: Node2D = w.dier("maatje")
	var erbij: Array = []
	w.letters = func() -> Array: return erbij
	var midden := Platen.van_plek(w.plek, Vector2(135, 300))
	w.dier("speler").zet_neer(Platen.van_plek(w.plek, Vector2(230, 300)))
	m.zet_neer(midden)
	for kijkt: int in 4:
		m.draai(kijkt)
		var kijk := func(waar_: Array) -> Array:
			erbij.assign(waar_)
			w._staart = []
			w._staart_vrij()
			return [m.om, m.staart_weg]
		var wat := "naar kant %d" % kijkt
		gelijk(kijk.call([]), [false, false], wat + ": hij hangt gewoon")
		var hier: Vector2 = m.stip()
		var daar: Vector2 = m.position + m.stip_af("rust", 3 - kijkt)
		waar(absf(hier.x - daar.x) > 35.0, wat + ": aan de ene kant, of aan de andere")
		for hoog: float in [-30.0, 30.0]:
			gelijk(kijk.call([_letter(hier, Vector2(6, hoog))]), [true, false], "%s: een letter op %d, dan hangt hij andersom" % [wat, hoog])
			waar(m.stip().distance_to(daar) < 2.0, "%s: en daar is hij dan ook: %s" % [wat, m.stip()])
			gelijk(kijk.call([_letter(hier, Vector2(6, hoog)), _letter(daar, Vector2(-6, hoog))]), [false, true], "%s: een letter aan allebei de kanten" % wat)
			gelijk(m.stip(), Vector2.INF, wat + ": dan is hij er even niet")
			var plaat: AtlasTexture = m.lijf().texture
			gelijk(plaat.region, Platen.plaat("dieren", "stip@plank/rust/%d" % kijkt).tex.region, wat + ": achter haar rug")
		gelijk(kijk.call([_letter(hier, Vector2(0, -60))]), [false, false], wat + ": een letter die ver boven haar hangt telt niet")
		gelijk(kijk.call([_letter(hier, Vector2(30, -20))]), [false, false], wat + ": en een letter ernaast ook niet")
		gelijk(kijk.call([]), [false, false], wat + ": alles weg, en hij hangt er weer")
		waar(m.stip().distance_to(hier) < 0.1, wat + ": waar hij hing")
	await _weg()

## Staat het konijn waar haar staart hangt, dan hangt die naar de andere kant; en komt ze met haar oor voor zijn ogen, dan kijkt hij de andere kant op.
func test_bij_een_gezicht() -> void:
	var r := await _toneel()
	var w: Scherm = r.wereld
	var m: Node2D = w.dier("maatje")
	var l: Node2D = w.dier("speler")
	w.letters = Callable()
	m.zet_neer(Platen.van_plek(w.plek, Vector2(135, 300)))
	m.draai(0)
	var voor := 0
	for x in range(80, 190, 3): for y in range(270, 300, 5): for kijkt: int in [0, 3]:
		l.zet_neer(Platen.van_plek(w.plek, Vector2(x, y)))
		l.om = false
		m.om = false
		l.draai(kijkt)
		var weg: int = w._voor_het_gezicht(m, "rust", 0, l)
		w._staart = []
		w._staart_vrij()
		var nu: int = w._voor_het_gezicht(m, "rust", m.kant(), l)
		if weg > 0: voor += 1
		waar(nu <= weg, "het konijn op (%d, %d), naar kant %d: %d punten van zijn gezicht zijn weg, en eerst %d" % [x, y, kijkt, nu, weg])
		if absi(x - 135) > 18: gelijk(nu, 0, "het konijn op (%d, %d), naar kant %d: je ziet zijn ogen" % [x, y, kijkt])
	waar(voor > 20, "dat gaat vaak genoeg eerst mis: %d keer" % voor)
	await _weg()

## Loopt er iemand langs, of vliegt er een letter voorbij, dan wacht ze tot die stilstaat: anders draait ze bij elke stap om en om.
func test_ze_wacht_tot_het_stil_is() -> void:
	var r := await _toneel()
	var w: Scherm = r.wereld
	var m: Node2D = w.dier("maatje")
	var l: Node2D = w.dier("speler")
	var erbij: Array = []
	w.letters = func() -> Array: return erbij
	m.zet_neer(Platen.van_plek(w.plek, Vector2(135, 300)))
	m.draai(0)
	l.zet_neer(Platen.van_plek(w.plek, Vector2(230, 300)))
	await beelden(3)
	var hier: Vector2 = m.stip()
	gelijk([m.om, m.staart_weg], [false, false], "ze staat gewoon")
	for i in 12:                                             # een letter vliegt vlak boven haar stip langs
		erbij.assign([_letter(hier, Vector2(-36 + i * 6, -30))])
		await beelden()
		gelijk([m.om, m.staart_weg], [false, false], "beeld %d: hij vliegt nog" % i)
	erbij.assign([_letter(hier, Vector2(4, -30))])
	await beelden(3)
	gelijk(m.om, true, "nu hangt hij stil, vlak boven haar stip: dan hangt haar staart andersom")
	erbij.clear()
	await beelden(3)
	gelijk(m.om, true, "hij is weg, maar ze draaide net pas: ze zwaait niet heen en weer")
	w._tijd += w.STIP_RUST                                   # een paar tellen later
	await beelden(3)
	gelijk(m.om, false, "en dan weer gewoon")
	w._tijd += w.STIP_RUST
	l.zet_neer(Platen.van_plek(w.plek, hier + Vector2(0, 14)))      # het konijn staat voor haar stip ...
	await beelden(3)
	gelijk([m.om, m.staart_weg], [true, false], "het konijn staat ervoor: andersom")
	l._loopt = true                                          # ... en loopt er alleen maar langs
	w._staart = []
	w._staart_vrij()
	gelijk([m.om, m.staart_weg], [false, false], "wie loopt telt niet mee")
	l._loopt = false
	await _weg()

## Schrijft het kind letter na letter groot in de lucht, dan houdt ze haar staart achter haar rug tot het even rustig is: niet bij elke letter weg en weer terug.
func test_ze_zwaait_niet_bij_elke_letter() -> void:
	var r := await _toneel()
	var w: Scherm = r.wereld
	var m: Node2D = w.dier("maatje")
	var erbij: Array = []
	w.letters = func() -> Array: return erbij
	w.dier("speler").zet_neer(Platen.van_plek(w.plek, Vector2(230, 300)))
	m.zet_neer(Platen.van_plek(w.plek, Vector2(135, 300)))
	await beelden(3)
	var was := [m.om, m.staart_weg]
	var wissels := 0
	for i in 4:                                              # vier letters, elk een tel in beeld en een tel weg
		for er: bool in [true, false]:
			erbij.assign([Rect2(15, 18, 240, 187)] if er else [])
			for k in 3:
				w._tijd += 330.0
				await beelden(2)
				if [m.om, m.staart_weg] != was: wissels += 1
				was = [m.om, m.staart_weg]
	waar(wissels <= 3, "in acht tellen wisselde ze %d keer" % wissels)
	w._tijd += w.STIP_RUST
	await beelden(3)
	gelijk([m.om, m.staart_weg], [false, false], "en is het klaar, dan hangt haar staart weer gewoon")
	await _weg()

## Een letter op een zeil deint, en hangt haar stip dan net op de grens, dan twijfelt ze niet: ze draait hoogstens een keer om, en blijft zo staan. Is de letter echt weg, dan draait ze terug.
func test_ze_twijfelt_niet_bij_een_deinend_bootje() -> void:
	var r := await _toneel()
	var w: Scherm = r.wereld
	var m: Node2D = w.dier("maatje")
	var erbij: Array = []
	w.letters = func() -> Array: return erbij
	w.dier("speler").zet_neer(Platen.van_plek(w.plek, Vector2(230, 300)))
	for opzij: float in [0.0, 1.0, 2.0, 3.0]:
		erbij.clear()
		m.zet_neer(Platen.van_plek(w.plek, Vector2(135, 300)))
		m.draai(3 if m.kijkt == 0 else 0)
		m.draai(0)
		await beelden(3)
		var hier: Vector2 = m.stip()
		var vak := _letter(hier, Vector2(0, -30))
		var grens := hier.x + 6.0 - vak.position.x + opzij      # zo ver opzij hangt haar stip net wel, net niet onder de letter
		var om_en_om := 0
		var was := [m.om, m.staart_weg]
		for i in 60:
			erbij.assign([Rect2(vak.position + Vector2(grens + 3.0 * sin(i / 9.0 * PI), 0), vak.size)])
			await beelden(2)                                 # elke stand staat even stil
			if [m.om, m.staart_weg] != was: om_en_om += 1
			was = [m.om, m.staart_weg]
		waar(om_en_om <= 1, "%d opzij: ze draaide %d keer om" % [opzij, om_en_om])
	erbij.clear()
	w._tijd += w.STIP_RUST
	await beelden(3)
	gelijk([m.om, m.staart_weg], [false, false], "en is het bootje weg, dan staat ze weer gewoon")
	await _weg()

## Wat telt als een letter: een letter met ogen, waar die ook hangt, de letter die het kind schrijft, en die op de zeilen.
func test_wat_een_letter_is() -> void:
	var r := await _toneel()
	gelijk(r._losse_letters(r.wereld), [], "eerst is er geen")
	var f := LetterFiguur.maak("baa", 54.0)                  # zo komen ze aan het eind van een hoofdstukje zwaaien
	r._boven.add_child(f)
	f.position = Vector2(180, 200)
	await beelden()
	gelijk(r._losse_letters(r.wereld).size(), 1, "een letter met ogen")
	waar(r._losse_letters(r.wereld)[0].get_center().distance_to(r.wereld._naar_px(f.position)) < 1.0, "op zijn plaats: %s" % [r._losse_letters(r.wereld)])
	f.hide()
	gelijk(r._losse_letters(r.wereld), [], "niet als je hem niet ziet")
	r.vlak = TekenVlak.new()
	r.vlak.stijl = "lucht"
	r._boven.add_child(r.vlak)
	r._leg_vlak()
	r.vlak.vraag("raa", "los", "pijlen")
	await beelden(2)
	var hier: Array = r._losse_letters(r.wereld)
	waar(hier.size() == 1 and hier[0].get_center().distance_to(r.wereld._naar_px(r.vlak.letter_vak().get_center())) < 2.0, "wat het kind in de lucht schrijft: %s" % [hier])
	r.vlak.queue_free()
	r.vlak = null
	r.zet_bootje("noen", "leeg", 0, false)
	await beelden(2)
	gelijk(r._losse_letters(r.wereld).size(), 1, "en de letter op een zeil")
	await _weg()

# ------------------------------------------------------------------ 's nachts

## Haar vacht is donker: in de avond en de nacht krijgt zij meer licht dan de anderen, en overdag niet.
func test_lichter_in_het_donker() -> void:
	var r := await _toneel()
	var w: Scherm = r.wereld
	var m: Node2D = w.dier("maatje")
	var l: Node2D = w.dier("speler")
	for licht: String in ["avond", "nacht"]:
		w.zet_licht(licht)
		await beelden(2)
		var van := func(n: Node2D, knop: String) -> Vector3: return (n.lijf().material as ShaderMaterial).get_shader_parameter(knop)
		for i in 3: waar(van.call(m, "tint")[i] > van.call(l, "tint")[i] + 0.02, "%s: Stip %s, het konijn %s" % [licht, van.call(m, "tint"), van.call(l, "tint")])
		if licht == "nacht": waar(van.call(m, "dieper").x > van.call(l, "dieper").x + 0.05, "en minder diep donker")
		waar(m.lijf().material in w._materialen, "%s: het licht van een lampje en de camera gelden ook voor haar" % licht)
		w.zet_dier({"id": "rana", "plaat": "rana", "staplek": "midden"})
		gelijk(w.dier("rana").lijf().material, l.lijf().material, licht + ": wie erbij komt krijgt het gewone licht")
	w.zet_licht("dag")
	await beelden(2)
	waar(m.lijf().material == null and l.lijf().material == null, "overdag is iedereen gewoon")
	await _weg()
