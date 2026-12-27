# SPDX-License-Identifier: GPL-3.0-or-later
class_name Zee
extends RefCounted
## Wat er op zee gebeurt (docs/VERHAAL-6.md, hoofdstukje 3 en 4, en het laatste beeld van 5). Wat blijft staan gaat met r.beeld, dus dat onthoudt de reis. De wolken en het schuiven van het water
## horen bij het beeld van nu: roep in de functie van je plek daarom altijd een van deze drie aan.
##   Zee.open_zee(r)                     hoofdstukje 3: geen rots en geen toren, links de haven, en ver weg de voet van de toren in een grijze wolk
##   Zee.in_de_wolken(r)                 hoofdstukje 4: overal grijs. Met "paal" erachter zie je de rots en het bord (vaag, en goed te lezen)
##   Zee.bij_de_rots(r)                  de wolken zijn weg
## 28: await Zee.uitvaren(r)             de haven schuift naar achteren, met Baba op de muur, en de boot komt stil te liggen
##     Zee.vaart(r, 40.0)                het water schuift langs, het schuimt bij de boeg, en de vlag waait. 0 = de boot drijft uit
##     Zee.touw(r, "slap")               slap (het bordje is nog dof), licht (slap, en wakker), strak, kaal en kaalstrak (zonder bordje, voor 29), of "" = weg. De letters: borden.touw
##     await Zee.wolken_komen(r)         het wordt grijs: eerst de verte, dan de boeg, dan de mast
## 29: var b := Zee.mistboot(r, "faa", 0)      een lantaarn in het grijs. Zee.zwaait(r, b): hij wordt goed te zien
##     Zee.gat(r, punt)                  een gat in de wolken, dat weer dichtgroeit. Een vinger maakt ze vanzelf (Zee.veeg(r, false): niet meer)
##     await Zee.paal(r)                 er is licht genoeg om de rots te zien
##     await Zee.weer_wolken(r)          het kind maakte weer ghajm: zo grijs dat je alleen de oren van Stip nog ziet, en na drie tellen weer zoals het was
##     await Zee.schapen(r)              ghanam: "mèèè", en de schapen kijken door het grijs
##     await Zee.weg_vegen(r)            het kind veegt de wolken weg (of na tien tellen de wind): ze rollen weg, een voor een. Dan is het bij_de_rots
##     await Zee.wolken_worden_schapen(r, voor)      hetzelfde, maar elke veeg rolt een wolk weg, en de laatste drie blijven op het gras liggen en krijgen pootjes. `voor`: Qamar veegt mee
##     Zee.vlag_blauw(r)   await Zee.meeuw_vliegt(r)      de vlag wordt de lucht; de meeuw hangt achter de vlag. Zee.meeuw_zit(r)
##     Zee.kaartje(r, true)              het kaartje van Qamar hangt over de rand (true = het geeft licht); letters op borden.nest. "" weg met Zee.kaartje(r, null)
##     Zee.nestlicht(r)                  boven op de toren gaat het nest aan
##     await Zee.zeil_bol(r)             het zeil bolt op, met de letters naar de toren
##     await Zee.schildpad(r)            hij leest het, zijn poot gaat omhoog, en dan wijst hij naar beneden
##     Zee.gorgel(r, "walvis")           "walvis" of "stip"
## 30: Zee.nacht(r)                      na r.begin("zee", {"avond": true}): alleen de toren in het maanlicht. await Zee.zakt(r): tree voor tree valt de trap droog, het lichtje gaat uit, en er komt mist

const ROTS := ["trots", "toren", "deurbord", "rots", "rotsbord", "schapen"]
const VAST := {"toren": "toren#schildpad", "schapen": "schapen#graast0", "trots": "trots#droog0"}      ## zo staan ze er gewoon bij
const DICHT := {"ver": 1.0, "voor": 1.0}
const PAAL := {"ver": 0.92, "voor": 0.30}
const WEG := {"ver": 0.0, "voor": 0.0, "dichtbij": 0.0}
const VAART := 40.0
const VEEG := 260.0                    ## zoveel kunstpixels vegen, en de wolken gaan
const VEEG_S := 10.0                   ## en anders komt na zoveel tellen de wind

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get("zee/" + ding, [""])[0])
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if r.op_plek(): r.beeld("zee/" + ding, naam, lus)
static func _even(r: Regie, ding: String, naam: String) -> void: if r.op_plek(): r.wereld.zet_beeld(ding, naam)

static func mist(r: Regie) -> Zeemist:
	if not r.op_plek(): return null
	var m := r.wereld.toneel().get_node_or_null("zeemist") as Zeemist
	if m == null:
		m = Zeemist.new()
		r.wereld.toneel().add_child(m)
		if r.wereld.avond: m.nacht()
		_boot_vrij(m)
		m.houd_open("oren", Vector2(91, 231), 31.0, 0.62, 1.0, ["dichtbij"])
	return m

## Rond de boot zie je altijd wat water.
static func _boot_vrij(m: Zeemist) -> void: m.houd_open("boot", Vector2(84, 272), 104.0, 0.30, 0.85, ["ver", "voor"])

static func stroom(r: Regie) -> Zeestroom:
	if not r.op_plek(): return null
	var s := r.wereld.toneel().get_node_or_null("zeestroom") as Zeestroom
	return s if s != null else Zeestroom.leg(r.wereld)

# ------------------------------------------------------------------ drie soorten lucht en water

static func open_zee(r: Regie) -> void:
	for d: String in ROTS: _zet(r, d, "niets")
	_zet(r, "zee", "zee#4")
	if _nu(r, "haven") == "": _zet(r, "haven", "haven#ver")
	_zet(r, "torenvoet", "torenvoet#", true)
	_sfeer(r, "open_zee")

static func _sfeer(r: Regie, laag: String) -> void: if r.op_plek(): Geluid.sfeer(laag)

static func bij_de_rots(r: Regie) -> void:
	_rots(r)
	_deur(r)
	_sfeer(r, "open_zee")
	if r.op_plek() and r.wereld.toneel().has_node("zeemist"): mist(r).zet(WEG)

## Het bord boven de deur van de toren is dof, en dat blijft het tot verhaal 7. In de wolken hangt het er nog niet: letters liggen boven het grijs.
static func _deur(r: Regie) -> void: if r.op_plek() and not is_instance_valid(r._opschriften.get("deur")): r.opschrift("deur", "boerdj")

static func _rots(r: Regie) -> void:
	for d: String in ["haven", "torenvoet", "zee"]: _zet(r, d, "niets")
	for d: String in ROTS: if _nu(r, d) in ["", "niets"]: _zet(r, d, VAST.get(d, d), d == "schapen")
	if _nu(r, "schapen") == "schapen#graast0": _zet(r, "schapen", "schapen#graast", true)

## `hoe`: "dicht" of "paal". De schapen zijn er nog niet: dat zijn nu wolken.
static func in_de_wolken(r: Regie, hoe := "dicht") -> void:
	_rots(r)
	for d: String in ROTS if hoe == "dicht" else ["schapen"]: _zet(r, d, "niets")      # wie een gat veegt ziet eerst alleen water; is de paal er, dan zie je door een gat al iets van de toren
	_sfeer(r, "zee_wolken")
	if not r.op_plek(): return
	mist(r).zet((DICHT if hoe == "dicht" else PAAL).merged({"dichtbij": 0.0}))      # na wolken_komen() lag het grijs ook nog over de boot
	_boot_vrij(mist(r))
	mist(r).veeg = true
	if hoe != "dicht": _bord_open(r)

static func _bord_open(r: Regie) -> void: mist(r).houd_open("bord", Vector2(171, 176), 46.0, 0.80, 0.9)

static func wolken_komen(r: Regie) -> void:
	r.hoor("wind_grijs")
	if not r.op_plek(): return
	var m := mist(r)
	m.zet({"ver": 1.0}, 2.6)
	await r.pauze(1.8)
	if not is_instance_valid(m): return                      # ging het kind weg, dan zet de functie van de plek straks alles goed
	_sfeer(r, "zee_wolken")
	m.weer_dicht("boot")
	m.zet({"voor": 1.0}, 1.6)
	await r.pauze(1.2)
	if not is_instance_valid(m): return
	m.zet({"dichtbij": 0.55}, 1.8)
	await r.pauze(1.9)

static func paal(r: Regie) -> void:
	r.hoor("wind_grijs", -5.0)
	mistboten_weg(r)
	_rots(r)
	_zet(r, "schapen", "niets")
	if not r.op_plek(): return
	_bord_open(r)
	mist(r).zet(PAAL, 1.6)
	await r.pauze(1.6)

static func weer_wolken(r: Regie) -> void:
	r.hoor("wind_grijs")
	_zet(r, "schapen", "niets")
	if not r.op_plek(): return
	mist(r).zet({"ver": 1.0, "voor": 1.0, "dichtbij": 1.0}, 0.7)
	_letters(r, false)
	await r.pauze(3.0)
	_letters(r, true)
	if r.op_plek(): mist(r).zet(PAAL.merged({"dichtbij": 0.0}), 1.4)
	await r.pauze(1.4)

## Hetzelfde als de wolken al weg zijn: drie tellen grijs, en dan is het weer helder. Zo vaak als het kind wil.
static func even_grijs(r: Regie) -> void:
	if not r.op_plek(): return
	var m := mist(r)
	m.houd_open("oren", Vector2(91, 231), 31.0, 0.62, 1.0, ["dichtbij"])
	m.zet({"ver": 1.0, "voor": 1.0, "dichtbij": 1.0}, 0.7)
	_letters(r, false)
	await r.pauze(3.0)
	_letters(r, true)
	if is_instance_valid(m): m.zet(WEG, 1.2)
	await r.pauze(1.2)

## Letters op een bord liggen boven alles. Zie je het bord niet, dan ook zijn letters niet.
static func _letters(r: Regie, ja: bool) -> void:
	if not r.op_plek(): return
	for o: Opschrift in r.borden():
		if Hoofd.rust: o.modulate.a = float(ja)
		else: o.create_tween().tween_property(o, "modulate:a", float(ja), 0.6)

static func schapen(r: Regie) -> void:
	r.hoor("schaap")
	_zet(r, "schapen", "schapen#kijkt")
	if r.op_plek(): mist(r).houd_open("schapen", Vector2(166, 222), 54.0, 0.45, 0.9)
	await r.pauze(1.0)

static func gat(r: Regie, punt: Vector2, straal := 30.0) -> void: if r.op_plek(): mist(r).gat(punt, straal)
static func veeg(r: Regie, ja := true) -> void: if r.op_plek(): mist(r).veeg = ja

## Het kind veegt, met een vinger of met zijn hele hand. Doet het niets, dan blaast de wind: ze gaan altijd weg.
static func weg_vegen(r: Regie) -> void:
	if r.op_plek():
		var m := mist(r)
		m.veeg = true
		var begin := m.geveegd
		await r.tot(func() -> bool: return not is_instance_valid(m) or m.geveegd - begin >= VEEG, VEEG_S)
	await _rol_weg(r)

## Zoals weg_vegen(), maar elke veeg telt: na een haal rolt er een wolk weg, de kant op die het kind veegt, en zie je meer van de toren. De laatste drie blijven op het gras liggen,
## en die hebben pootjes. Doet het kind niets, dan zegt Stip dat het mag, en nog een keer. Dan veegt Qamar het voor (`voor`), en daarna blaast de wind er steeds een weg.
const HAAL := 58.0                     ## kunstpixels vegen per wolk
const WOLKEN := 7
const BLIJVEN := 3
const ZEG := "veeg_de_wolken_weg"
const ZEG_NA := [4.0, 8.0]             ## s stil: dan zegt Stip dat het mag, en nog eens ...
const VOOR_NA := 10.0                  ## ... dan laat Qamar het zien ...
const WIND_NA := 5.0                   ## ... zoveel later blaast de wind de eerste weg (ook als het kind begon en weer ophield) ...
const WIND_S := 2.2                    ## ... en veegt het kind niet, dan om de zoveel tellen de volgende
const DICHTER := [[1.0, 0.72], [0.9, 0.5], [0.8, 0.3], [0.62, 0.14], [0.42, 0.0], [0.22, 0.0], [0.0, 0.0]]      ## ver en voor, na elke wolk
const TOON_WOLK := [0, 2, 4, 5, 7, 9, 12]

static func wolken_worden_schapen(r: Regie, voor := Callable()) -> void:
	_rots(r)
	_zet(r, "schapen", "niets")
	if not r.op_plek(): return
	var m := mist(r)
	m.veeg = true
	m.zet({"ver": 1.0, "voor": 0.85}, 0.5)
	var liggen: Array = []
	var stil := 0.0
	var toen := m.geveegd                                    # tot hier is het vegen geteld
	var was := m.geveegd
	var deed := false                                        # het kind veegt zelf
	var zei := 0
	var toonde := false
	r._zet_wacht("hand", "wolken")
	r.veegt_van = [Vector2(236, 150), Vector2(128, 190)]
	var nr := 0
	while nr < WOLKEN and not r.gestopt and is_instance_valid(m):
		await r.get_tree().process_frame
		if r.gestopt or not is_instance_valid(m): break
		stil = 0.0 if m.geveegd > was else stil + (minf(r.get_process_delta_time(), 0.5) if not Hoofd.rust else 0.5)
		deed = deed or m.geveegd > was
		was = m.geveegd
		if not deed and zei < ZEG_NA.size() and stil > float(ZEG_NA[zei]):
			zei += 1
			r.zeg(ZEG)
		if not toonde and not deed and stil > VOOR_NA:
			toonde = true
			if voor.is_valid(): voor.call()
			_veeg_voor(r)
		var wind: bool = stil > (WIND_S if nr > 0 else WIND_NA if deed else VOOR_NA + WIND_NA)
		if m.geveegd - toen < HAAL and not wind: continue
		toen = m.geveegd
		stil = 0.0
		if wind: r.hoor("wind_grijs", -9.0)
		r.hoor("wolk_plof", -4.0)
		Geluid.toon("lichtje_land", TOON_WOLK[nr], -7.0)
		m.zet({"ver": DICHTER[nr][0], "voor": DICHTER[nr][1]}, 0.6)
		if nr < WOLKEN - BLIJVEN: _vlokje(r, nr, signf(m.kant) if not wind else 1.0)
		else: liggen.append(_wolkje_valt(r, nr - (WOLKEN - BLIJVEN)))
		nr += 1
		if not Hoofd.rust: await r.pauze(0.34)               # ook wie heel hard veegt ziet ze een voor een gaan
		if is_instance_valid(m): was = m.geveegd
	r.veegt_van = []
	r._zet_wacht("")
	if is_instance_valid(m):
		m.veeg = false
		m.zet(WEG, 0.4)
		for k: String in ["schapen", "bord", "mistboot0", "mistboot1"]: m.weer_dicht(k)
	r.hoor("wolken_weg", -4.0)
	_sfeer(r, "open_zee")
	await r.pauze(1.1)
	for n: Variant in liggen: if is_instance_valid(n): n.queue_free()
	_zet(r, "schapen", "schapen#kijkt")                      # ze hebben pootjes!
	r.hoor("schaap")
	if not r.op_plek(): return
	if not Hoofd.rust: for p: Vector2 in GRAS: r.wereld.deeltjes().strooi("ster", p, 4, 7.0)
	_deur(r)
	await r.pauze(1.0)
	_zet(r, "schapen", "schapen#graast", true)

## Een gat dat vanzelf van rechts naar links schuift: zo veegt een vinger ook.
static func _veeg_voor(r: Regie) -> void:
	for i in 9:
		if r.gestopt or not r.op_plek() or not r.wereld.toneel().has_node("zeemist"): return
		mist(r).gat(Vector2(150.0 + i * 11.0, 205.0 - 26.0 * sin(i * 0.36)), 24.0)
		if i % 4 == 0: r.hoor("veeg", -12.0)
		if not Hoofd.rust: await r.pauze(0.07)

## Een wolkje dat naar beneden dwarrelt en op het gras blijft liggen: het lijf van een schaap, nog zonder kop en pootjes.
const GRAS := [Vector2(176, 215), Vector2(151, 206), Vector2(130, 216)]
static func _wolkje_valt(r: Regie, i: int) -> Sprite2D:
	if not r.op_plek() or Hoofd.rust: return null
	var heel := Platen.ding("zee", "schapen#graast0")
	var t := AtlasTexture.new()
	t.atlas = heel.tex.atlas
	t.region = Rect2(heel.tex.region.position + Vector2(54, 6), Vector2(19, 16))
	var s := Sprite2D.new()
	s.texture = t
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.z_index = r.wereld.ding("schapen")["s"].z_index + 1      # net als de schapen: achter Qamar langs
	var naar: Vector2 = GRAS[i]
	var van := naar + Vector2([34.0, -30.0, 22.0][i], -78.0)
	s.position = van
	r.wereld.toneel().add_child(s)
	var b := s.create_tween()
	b.tween_method(func(d: float) -> void: s.position = (van.lerp(naar, d) + Vector2(9.0 * sin(d * 7.0) * (1.0 - d), 0.0)).round(), 0.0, 1.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	b.tween_callback(func() -> void: r.hoor("plof", -14.0))
	b.tween_property(s, "position:y", naar.y - 4.0, 0.1)
	b.tween_property(s, "position:y", naar.y, 0.12)
	return s

static func _rol_weg(r: Regie) -> void:
	r.hoor("wolken_weg")
	_rots(r)
	if not r.op_plek(): return
	var m := mist(r)
	m.veeg = false
	if not Hoofd.rust: for i in 7:
		_vlokje(r, i)
		if i == 1: m.zet({"voor": 0.0, "dichtbij": 0.0}, 0.9)
		if i == 3: m.zet({"ver": 0.0}, 1.5)
		await r.pauze(0.26)
	if is_instance_valid(m): m.zet(WEG, 0.5)
	_sfeer(r, "open_zee")
	await r.pauze(0.6)
	_deur(r)
	if is_instance_valid(m): for k: String in ["schapen", "bord", "mistboot0", "mistboot1"]: m.weer_dicht(k)

## Een losse wolk rolt het beeld uit, de een vlugger dan de ander.
static func _vlokje(r: Regie, i: int, kant := 0.0) -> void:
	if not r.op_plek(): return
	var q := Platen.ding("zee", "vlokje#%d" % (i % 3))
	var s := Sprite2D.new()
	s.texture = q.tex
	s.centered = false
	s.offset = q.schuif
	s.z_index = 3010 if i % 2 else 940                     # de voorste gaan ook over de letters heen
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if kant == 0.0: kant = 1.0 if i % 3 else -1.0
	var van := Vector2(135.0 - kant * (30.0 - i * 9.0), 128.0 + (i * 53) % 130)
	s.position = van
	r.wereld.toneel().add_child(s)
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void: s.position = (van + Vector2(kant * 230.0 * d * d, -14.0 * d - 4.0 * sin(d * 9.0))).round(), 0.0, 1.0, 1.7 + 0.12 * (i % 4))
	t.tween_callback(s.queue_free)

# ------------------------------------------------------------------ varen

static func vaart(r: Regie, snelheid := VAART) -> void:
	if not r.op_plek(): return
	stroom(r).naar = snelheid
	if r.wereld.toneel().has_node("zeemist"): mist(r).snelheid = Zeemist.SCHUIFT + snelheid
	var gaat := snelheid != 0.0
	_zet(r, "boot", "boot#vaart" if gaat else "boot#stil", gaat)
	if _nu(r, "vlag").begins_with("vlag#blauw"): return
	_zet(r, "vlag", "vlag#grijs" if gaat else "vlag#slap", gaat)

static func uitvaren(r: Regie) -> void:
	if not r.op_plek(): return
	_zet(r, "haven", "haven#zwaait", true)
	r.hoor("plons_boot")
	if not Hoofd.rust:
		stroom(r).nu = 34.0
	vaart(r, 34.0)
	await r.pauze(3.0)
	if r.op_plek(): stroom(r).naar = 15.0
	_zet(r, "haven", "haven#kleiner")
	await r.pauze(1.6)
	_zet(r, "haven", "haven#ver")
	vaart(r, 0.0)
	await r.pauze(1.4)

static func touw(r: Regie, hoe: String) -> void:
	if hoe.ends_with("strak"): r.hoor("touw_strak")
	_zet(r, "touw", {"slap": "touw#slap", "licht": "touw#slap_licht", "strak": "touw#strak", "kaal": "touw#kaal", "kaalstrak": "touw#kaalstrak"}.get(hoe, "niets"), hoe.ends_with("strak"))

# ------------------------------------------------------------------ in de mist

## Een bootje dat je bijna niet ziet, met zijn lantaarn. Zijn letter hoort het kind te roepen.
static func mistboot(r: Regie, letter: String, nr: int) -> Bootje:
	var b := r.zet_bootje(letter, "nacht", nr, false)
	if b == null: return null                                # het kind is net weg
	b.z_index = 900 + nr                                     # achter de voorste wolken
	mist(r).houd_open("mistboot%d" % nr, b.position + Vector2(0, -26), 38.0, 1.0, 0.62)
	return b

static func zwaait(r: Regie, b: Variant) -> void:           # b mag al weg zijn: ging het kind heen en weer, dan ligt er geen bootje meer
	r.hoor("tinkel")
	if not is_instance_valid(b) or not r.op_plek(): return
	b.hop()
	for nr in 2: if b.position.distance_to(Vector2(r.kade["boot"]["wacht"][nr][0], r.kade["boot"]["wacht"][nr][1])) < 2.0: mist(r).houd_open("mistboot%d" % nr, b.position + Vector2(0, -26), 44.0, 1.0, 1.0)

## Hun letters varen nu mee: de bootjes lossen op in het grijs. paal() doet het ook.
static func mistboten_weg(r: Regie) -> void:
	if not r.op_plek(): return
	for nr in 2: mist(r).weer_dicht("mistboot%d" % nr)
	for b: Variant in r.bootjes:
		if not is_instance_valid(b): continue
		if Hoofd.rust: b.queue_free()
		else:
			var t: Tween = b.create_tween()
			t.tween_property(b, "modulate:a", 0.0, 0.6)
			t.tween_callback(b.queue_free)
	r.bootjes.clear()

static func gorgel(r: Regie, wie := "walvis") -> void: r.hoor("gorgel_" + wie)

# ------------------------------------------------------------------ bij de rots

static func vlag_blauw(r: Regie) -> void:
	r.hoor("wapper")
	_zet(r, "vlag", "vlag#blauw", true)

static func _schuif(r: Regie, ding: String, naar: Vector2, s: float) -> void:
	if not r.op_plek(): return
	var d: Dictionary = r.wereld.ding(ding)
	var zet := func(q: Vector2) -> void:
		d["schuif"] = q.round()
		d["s"].position = (d["px"] + d["schuif"]).round()
	if Hoofd.rust or s <= 0.0: zet.call(naar)
	else: r.wereld.create_tween().tween_method(zet, d["schuif"], naar, s).set_trans(Tween.TRANS_SINE)

static func _naar_de_lucht(r: Regie) -> Vector2: return Vector2(r.kade["meeuw"]["lucht"][0] - r.kade["meeuw"]["mast"][0], r.kade["meeuw"]["lucht"][1] - r.kade["meeuw"]["mast"][1])

## Ze vliegt op, en blijft in de lucht hangen, vlak achter de vlag. Met `meteen` hangt ze er al (als het kind terugkomt).
static func meeuw_vliegt(r: Regie, meteen := false) -> void:
	_zet(r, "meeuw", "meeuw#vliegt", true)
	if not r.op_plek(): return
	if meteen:
		_schuif(r, "meeuw", _naar_de_lucht(r), 0.0)
		return
	r.hoor("vleugels")
	_schuif(r, "meeuw", Vector2(-30, -14), 0.5)
	await r.pauze(0.5)
	_schuif(r, "meeuw", _naar_de_lucht(r), 0.5)
	await r.pauze(0.5)

static func meeuw_zit(r: Regie) -> void:
	if r.op_plek(): _schuif(r, "meeuw", Vector2.ZERO, 0.5)
	await r.pauze(0.5)
	_zet(r, "meeuw", "meeuw#zit")

## null = weg, false = dof, true = het geeft licht.
static func kaartje(r: Regie, licht: Variant = false) -> void: _zet(r, "nestkaart", "niets" if licht == null else "nestkaart#licht" if licht else "nestkaart#dof")

static func nestlicht(r: Regie) -> void:
	r.hoor("tinkel")
	_zet(r, "nestlicht", "nestlicht#", true)

static func zeil_bol(r: Regie) -> void:
	r.hoor("zeil_bol")
	for stand: String in ["half", "bol"]:
		_even(r, "zeil", "zeil#" + stand)
		await r.pauze(0.22)
	_zet(r, "zeil", "zeil#bol")

static func schildpad(r: Regie) -> void:
	await r.pauze(0.7)
	_zet(r, "toren", "toren#wuift", true)
	r.hoor("plop", -4.0)
	await r.pauze(2.2)
	_zet(r, "toren", "toren#wijst")
	await r.pauze(1.2)

static func zwaait_schildpad(r: Regie) -> void: _zet(r, "toren", "toren#wuift", true)

# ------------------------------------------------------------------ het laatste beeld van de nacht

static func nacht(r: Regie) -> void:
	for d: String in ["boot", "binnen", "mast", "zeil", "vlag", "meeuw", "haven", "torenvoet", "touw", "nestkaart", "oogbord", "rotsbord"]: _zet(r, d, "niets")
	_zet(r, "toren", "toren#licht")
	_zet(r, "trots", "trots#droog0")
	if r.op_plek(): for id: String in ["speler", "maatje"]: if r.wereld.dier(id) != null: r.wereld.dier(id).visible = false      # jij en Stip kijken vanaf de kade: anders stonden ze hier op het water

static func zakt(r: Regie) -> void:
	r.hoor("zee_zakt")
	for i in range(1, 7):
		await r.pauze(0.75)
		_zet(r, "trots", "trots#droog%d" % i)
		r.hoor("druppel", -8.0)
	await r.pauze(0.9)
	_zet(r, "toren", "toren#uit")
	await r.pauze(1.0)
	if r.op_plek(): mist(r).zet({"ver": 0.42, "voor": 0.34}, 3.2)
	await r.pauze(3.2)
