# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 4. Het dak: de hut van Rana. Wat er gebeurt staat in docs/VERHAAL.md. Alles speelt op een plek, laat in de middag; aan het eind wordt het donker.
## Elk stuk is een taak: gaat het kind na zo'n stuk weg, dan gaat het daar straks verder. Bij het bord van de hut kan dat ook na elke letter.
## Zes keer wacht het verhaal op een tik (een bootje, de toeter, Rana, het roepbord, het luik, een glas thee). Dan kan het kind ook rondkijken: zie _grapjes().

const LADING := {"baa": "knijpers", "noen": "kussens"}       ## wat elk bootje brengt ...
const WACHT := {"baa": 1, "noen": 0}                         ## ... en waar het wacht (`boot` in dak.json). Zo varen ze aan het eind weg zonder elkaar in de weg te zitten
const BOL := 0.9                       ## zo groot is een zeil waar het kind iets mee kan: dan is de letter van ver te lezen, en past er een vinger op
const VAART_S := 2.4
const KNIJPERS := [Vector2(29, 224), Vector2(57, 225), Vector2(72, 223)]      ## hier komen er drie bij op de waslijn, in kunstpixels
## Wie waar gaat staan, in kunstpixels. Zo staat niemand voor een ander, en niemand met zijn kop achter iets.
const BIJ_DE_TOETER := {"speler": [108, 301], "maatje": [160, 290]}
const ONDER_HET_BORD := {"speler": [152, 349], "rana": [96, 346]}      ## het kind leest: Rana en jij staan helemaal vooraan, onder de plank van Stip
const BIJ_DE_HUT := {"speler": [112, 304], "rana": [64, 300]}
const NAAST_DE_HUT := {"maatje": [108, 298]}     ## kijkt het beeld van dichtbij naar de hut, dan staat Stip er helemaal in, met haar staart
const BIJ_HET_ROEPBORD := Vector2(160, 304)      ## van dichtbij past er hier naast de grote letter van je tas maar een: dat ben jij ...
const ACHTER_JE := [98, 308]                     ## ... en Stip komt achter je staan, net uit beeld
const BIJ_HET_LUIK := {"speler": [150, 302], "maatje": [195, 316], "rana": [100, 300]}       ## er klopt iemand: Stip staat ernaast, en wijst het luik aan zonder iets te bedekken, ook jou niet ...
const BOVEN_AAN_DE_TRAP := {"speler": [150, 306], "maatje": [98, 298], "rana": [193, 308]}      ## ... en dan rent Rana naar haar vader
const OM_HET_BLAD := {"speler": [172, 347], "maatje": [72, 345], "rana": [66, 298]}      ## in een kring om de thee; Baba komt erbij en schenkt
const AAN_HET_BLAD := {"speler": [141, 295], "rana": [87, 295]}                          ## en dan drinken jij en Rana, elk aan een kant: met je mond net boven je glas
const AAN_DE_RAND := {"speler": [188, 299], "maatje": [148, 294], "rana": [64, 300]}      ## en dan kijken ze over zee, met Baba op zijn eigen plek. Zo begint hoofdstukje 5 ook
const HET_BLAD := Vector2(113, 298)    ## het midden van het theeblad ...
const UIT_DE_HUT := Vector2(56, 276)   ## ... en daar komt het vandaan
const SCHENKT := Vector2(141, 300)     ## hier staat Baba dan: de tuit van zijn theepot hangt boven het glas ...
const NAAST_HET_BLAD := Vector2(164, 300)      ## ... en hier als er een letter bij komt
const TAA := Vector2(108, 283)         ## die kijkt omhoog, half achter de glazen
const UITVAREN_S := 5.6                ## s: zo lang varen de bootjes uit, het donker in, tot je alleen hun lantaarn nog ziet

var r: Regie
var kop: Kijkgat.Stuk                  ## Rana's oren boven haar laken, of haar kop uit de kussens
var _in_de_lucht := false              ## Rana springt net over haar laken, of duikt in haar kussens

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {"dak": _dak}
	r.sluit("werkplaats", "rana_niet_weggaan" if not r.is_af("klopt") else [])
	_van_de_vorige_uitgave()
	await r.begin("dak")
	await r.taken([
		r.taak("hallo", "dak", "vanzelf", _hallo),
		r.taak("bootje", "dak", ["bootje:baa", "bootje:noen"], _bootje, ["hint_naar_de_zee", "hint_bootje_met_de_mand"]).na("hallo").zegt("rana_mijn_knijpers"),
		r.taak("nog_een_bootje", "dak", "vanzelf", _nog_een_bootje).na("bootje"),
		r.taak("van_wie", "dak", "vanzelf", _van_wie).na("nog_een_bootje"),
		r.taak("toeter", "dak", "tik:toeter", _toeter, ["hint_bij_het_trapgat", "hint_koperen_hoorn"]).na("van_wie").zegt("de_toeter_zegt").gloeit(),
		r.taak("toeter_lang", "dak", "vanzelf", _toeter_lang).na("toeter"),
		r.taak("hutbord", "dak", ["dier:rana", "tik:hutbord"], _hutbord, ["hint_rana_weet_het", "hint_tik_op_rana"]).na("toeter_lang").zegt("zullen_we_je_naam").gloeit(),
		r.taak("geheim", "dak", "vanzelf", _geheim).na("hutbord"),
		r.taak("wekken", "dak", "tik:roepbord", _wekken, ["hint_bij_het_trapgat", "hint_bij_het_grote_bord"]).na("geheim").zegt("dit_is_het_roepbord").gloeit(),
		r.taak("roepbord", "dak", "vanzelf", _roepbord).na("wekken"),
		r.taak("klopt", "dak", "vanzelf", _klopt).na("roepbord").tenzij(r.is_af.bind("baba")),
		r.taak("baba", "dak", "tik:luik", _baba, ["hint_bij_het_trapgat"]).na("klopt").zegt("baba_ik_kom_zo").gloeit().anders_vanzelf(),
		r.taak("thee", "dak", "vanzelf", _thee).na("baba"),
		r.taak("slok", "dak", ["tik:theeblad", "dier:rana"], _slok).na("thee").zegt("rana_thee_op_het_dak").gloeit().anders_vanzelf(),
		r.taak("donker", "dak", "vanzelf", _donker).na("slok")])
	await r.slot()

## Eerst stond Alif op het zeil van het bootje met de knijpers, en lagen ze andersom. Wie dat toen al binnenriep hoeft het nu niet nog eens te doen.
func _van_de_vorige_uitgave() -> void:
	var binnen: Dictionary = r.reis.haven.binnen
	if binnen.has("dak/alif"): binnen["dak/baa"] = binnen["dak/alif"]
	binnen.erase("dak/alif")
	for l: String in LADING: if _is_binnen(l): binnen["dak/" + l]["nr"] = WACHT[l]

# ------------------------------------------------------------------ het dak

## Wat er staat als het kind binnenkomt, terwijl het doek nog dicht is.
func _dak() -> void:
	_grapjes(r.is_af("toeter_lang"))
	for q: Array in [["toeter", r.wereld.staplek("roepbord")], ["roepbord", Platen.van_plek(r.wereld.plek, BIJ_HET_ROEPBORD)], ["hutbord", r.wereld.staplek("hut")]]: r.wereld.sta_bij(q[0], q[1])      # bij de toeter staat Stip al
	r.opschrift("roepbord", "baabaa", "alles" if r.is_af("wekken") else [])
	if r.is_af("hutbord"): r.opschrift("hut", "ranaa", "alles")
	for l: String in LADING:
		var b := r.zet_bootje(l, LADING[l], WACHT[l], false)
		if b != null and not _is_binnen(l): b.zet_groot(BOL)
	if not r.is_af("hallo"): _oren()
	r.wereld.uitgang.connect(func(_u: String) -> void: r.wachten.getikt("tik", "luik"))      # wie er vlak voor op de tegels tikt bedoelt het luik
	r.wereld.sta_bij("luik", Platen.van_plek(r.wereld.plek, Vector2(BIJ_HET_LUIK["speler"][0], BIJ_HET_LUIK["speler"][1])))
	r.wereld.sta_bij("theeblad", Platen.van_plek(r.wereld.plek, Vector2(OM_HET_BLAD["speler"][0], OM_HET_BLAD["speler"][1])))
	for q: Array in [["stip_luik", BIJ_HET_LUIK["maatje"]], ["stip_theeblad", OM_HET_BLAD["maatje"]], ["stip_wekken", ACHTER_JE]]:      # daar staat ze al, en van daar wijst ze het ook aan
		var v := Platen.van_plek(r.wereld.plek, Vector2(q[1][0], q[1][1]))
		r.wereld.plek["staan"][q[0]] = [v.x, v.y, 0]
	if r.is_af("klopt") and not r.is_af("baba"): _hier_was_het(BIJ_HET_LUIK, "luik")
	elif r.is_af("thee") and not r.is_af("slok"): _hier_was_het(OM_HET_BLAD, "thee")
	_lonk()

## Het kind komt terug terwijl het verhaal hier van dichtbij op een tik wachtte: dan staat iedereen er weer zo.
func _hier_was_het(waar: Dictionary, zoom: String) -> void:
	for wie: String in waar: if _dier(wie) != null: _dier(wie).zet_neer(Platen.van_plek(r.wereld.plek, Vector2(waar[wie][0], waar[wie][1])))
	r.zoom(zoom)
	r.wereld._zoom.x = r.wereld._zoom.z
	r.wereld._zet_camera()

## Wat er gebeurt als het kind zomaar ergens op tikt. `toeter`: hij is nu van het kind, en het mag erop spelen zo lang het wil.
func _grapjes(toeter: bool) -> void:
	r.grapjes = {
		"toren": ["zie_je_dat_raam"], "rand": ["best_hoog"], "hut": _laken,
		"nest": func() -> void: r.hoor("letter_noen", -4.0),
		"roepbord": func() -> void: if not r.is_af("wekken"): r.brom(),
		"hutbord": _bordje, "kussens": _nog_een_duik,
	}
	if toeter: r.grapjes["toeter"] = _op_de_toeter

## Spelen mag zodra het verhaal op het kind wacht. Is er net iemand aan het praten, dan zegt hij alleen pfff, en mag het straks.
func _op_de_toeter() -> void:
	if r.wachten.wacht_nu: r.toeter_vrij()
	else: r._zei_bij.erase("toeter")

## Het bordje van de hut. Staat Rana's naam erop, dan leest het zichzelf voor, zo vaak als het kind wil.
func _bordje() -> void:
	if r.is_af("hutbord"): await r.lees_bord("ranaa")
	r._zei_bij.erase("hutbord")

## Rana neemt nog een duik in haar kussens. Dat mag ook steeds weer.
func _nog_een_duik() -> void:
	if r.wachten.wacht_nu and not _in_de_lucht and _dier("rana") != null and _dier("rana").visible and not _dier("rana").loopt(): await _duikt()
	r._zei_bij.erase("kussens")

## Het laken waait op, en Rana duikt erachter: alleen haar oren steken er nog bovenuit.
func _laken() -> void:
	var rana := _dier("rana")
	if rana == null or _in_de_lucht or not rana.visible or rana.loopt() or not r.wachten.wacht_nu: return
	_in_de_lucht = true
	await _sprong(rana.voet(), _achter_het_laken(), 26.0, 0.4, func(_d: float) -> String: return "springt")
	if is_instance_valid(rana): rana.visible = false
	_oren()
	r.hoor("giechel")
	await r.pauze(1.5)
	await _oren_weg()
	await _tevoorschijn()
	_in_de_lucht = false

## Daar zit Rana, met haar oren boven de rand van het laken uit. Van daar springt ze eroverheen, en staat dan weer op haar eigen plek.
func _achter_het_laken() -> Vector2: return Vector2(r.kade["hut"]["oren"][0], r.kade["hut"]["oren"][1] + 36.0)
func _tevoorschijn() -> void:
	var rana := _dier("rana")
	if rana == null: return
	rana.visible = true
	await _sprong(_achter_het_laken(), rana.voet(), 24.0, 0.5, func(_d: float) -> String: return "springt")
	r.hoor("stap_steen")

## Een bootje of Rana kan niet gloeien. Wacht het verhaal daarop, dan springt het bootje af en toe op, of zwaait ze. En wacht het op het luik, dan klopt Baba nog eens.
func _lonk() -> void:
	var k := 0
	while r.op_plek():
		await r.pauze(1.5)
		if r.gestopt or not r.wachten.wacht_nu or r.bezig(): continue
		k += 1
		match str(r._wacht["wat"]):
			"dier:rana": if k % 3 == 0: _doe("rana", "wuif", 1100)
			"luik": if k % 3 == 0: _klop()
			"bootje:baa":
				var b := _boot(LADING.keys()[k % 2])
				if b == null or _is_binnen(b.letter): continue
				b.hop()
				for i in 3: r.wereld.deeltjes().glans((b.zeil() + b.zeil_maat() * Vector2(randf_range(-0.5, 0.5), randf_range(-0.5, 0.5))).round(), i * 0.2)

# ------------------------------------------------------------------ hulpjes

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)

func _is_binnen(l: String) -> bool: return r.reis.haven.binnen.has("dak/" + l)
func _boot(l: String) -> Bootje:
	for b in r.bootjes: if is_instance_valid(b) and b.letter == l: return b
	return null

## Wie van hen er staat kijkt hierheen: naar een dier, een ding, of een punt in kunstpixels. `om`: het is ver weg, en dan kijken ze met hun rug naar ons.
func _kijk(waar: Variant, wie: Array = ["speler", "maatje", "rana", "baba"], om := false) -> void:
	if not r.op_plek(): return
	var px: Vector2 = waar if waar is Vector2 else _dier(waar).voet() if _dier(waar) != null else r.wereld.vlak_van(waar).get_center()
	for w: String in wie:
		var d := _dier(w)
		if d != null and w != str(waar) and not d.loopt(): d.kijk_naar(px, om)

func _naar_zee() -> void: _kijk(Vector2(140, 190), ["speler", "maatje", "rana", "baba"], true)

## Er wordt nog in- of uitgezoomd: dan kwam wat er nu op het glas komt straks ergens anders uit.
func _beeld_ligt_stil() -> void:
	await r.tot(func() -> bool: return not r.op_plek() or absf((r.wereld.op_scherm(Vector2.RIGHT) - r.wereld.op_scherm(Vector2.ZERO)).x - r.wereld.maat()) < 0.02, 1.5)

## Ze lopen allemaal tegelijk naar een andere plaats: {wie: [x, y]}, in kunstpixels.
func _ga_staan(waar: Dictionary) -> void:
	var over := [0]
	for wie: String in waar:
		if _dier(wie) == null: continue
		over[0] += 1
		var ga := func() -> void:
			await r.wereld.loop(wie, Platen.van_plek(r.wereld.plek, Vector2(waar[wie][0], waar[wie][1])))
			over[0] -= 1
		ga.call()
	await r.tot(func() -> bool: return over[0] <= 0, 3.0)

## Twee dingen tegelijk. Verder als allebei klaar is.
func _samen(een: Callable, twee: Callable) -> void:
	var klaar := [false]
	var loop := func() -> void:
		await een.call()
		klaar[0] = true
	loop.call()
	await twee.call()
	await r.tot(func() -> bool: return klaar[0], 15.0)

## Iemand zegt iets, en terwijl het klinkt gebeurt er ook iets.
func _zeg_en(zinnen: Variant, intussen: Callable) -> void: await _samen(r.zeg.bind(zinnen), intussen)

## Een paar sprongetjes, ook terwijl hij praat.
func _springt(wie: String, keer: int) -> void:
	for i in keer:
		if _dier(wie) == null or Hoofd.rust: return
		await _dier(wie).opdracht("spring", true)

## Rana maakt een sprong met een boog, zo hoog. `hoe`: hoe ze erbij hangt op elk stuk van de sprong (0 tot 1). Daarna staat ze weer op haar eigen plek.
func _sprong(van: Vector2, naar: Vector2, hoog: float, s: float, hoe: Callable) -> void:
	var rana := _dier("rana")
	if rana == null or Hoofd.rust: return
	var t: Tween = rana.create_tween()
	t.tween_method(func(d: float) -> void: rana.zit_op((van.lerp(naar, d) - Vector2(0.0, sin(d * PI) * hoog)).round(), hoe.call(d), 3 if naar.x < van.x else 0, 3000), 0.0, 1.0, s)
	await r.tot(func() -> bool: return not t.is_running(), s + 0.5)
	if not r.gestopt and is_instance_valid(rana): rana.sta_af()

## Baba schuifelt met de theepot, met een oog open. (Loopt hij gewoon, dan doet hij zijn ogen dicht.)
func _schuifelt(naar: Vector2, s: float) -> void:
	var baba := _dier("baba")
	if baba == null: return
	if not Hoofd.rust and baba.voet().distance_to(naar) > 2.0:
		var van: Vector2 = baba.voet()
		var stapjes := maxi(1, roundi(van.distance_to(naar) / 14.0))
		var stap := [0]
		var t: Tween = baba.create_tween()
		t.tween_method(func(d: float) -> void:
			var p := van.lerp(naar, d)
			baba.zit_op((p - Vector2(0.0, absf(sin(d * PI * stapjes)) * 3.0)).round(), "kijk", 3 if naar.x < van.x else 0, r.wereld.laag(p))
			baba.zet_schaduw(true)
			if int(d * stapjes) > stap[0]:
				stap[0] += 1
				r.hoor("stap_steen", -8.0), 0.0, 1.0, s)
		await r.tot(func() -> bool: return not t.is_running(), s + 0.5)
		if r.gestopt or not is_instance_valid(baba): return
		baba.sta_af()
	baba.zet_neer(Platen.van_plek(r.wereld.plek, naar))
	r.houding("baba", "kijk")

func _baba_op_zijn_plek() -> void: await _schuifelt(Platen.op_plek(r.wereld.plek, r.wereld.staplek("baba").x, r.wereld.staplek("baba").y), 1.3)

## Een plaatje vliegt met een boog over het dak (kunstpixels), voor alles langs. `leeg`: het is het theeblad, en er zit nog niets in de glazen.
func _vliegt(tex: Texture2D, van: Vector2, naar: Vector2, s := 0.55, leeg := false) -> void:
	if not r.op_plek() or Hoofd.rust: return
	var p := Sprite2D.new()
	p.texture = tex
	p.z_index = 3500
	p.position = van
	r.wereld.toneel().add_child(p)
	if leeg:
		var glazen := Glazen.new()
		glazen.position = -naar
		p.add_child(glazen)
	r.hoor("zwiep", -6.0)
	var hoog := Vector2((van.x + naar.x) * 0.5, minf(van.y, naar.y) - 26.0)
	var t := p.create_tween()
	t.tween_method(func(d: float) -> void: p.position = van.lerp(hoog, d).lerp(hoog.lerp(naar, d), d).round(), 0.0, 1.0, s).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await r.tot(func() -> bool: return not t.is_running(), s + 0.5)
	if is_instance_valid(p): p.queue_free()

## Rana's oren en ogen boven haar laken.
func _oren() -> void:
	if not r.op_plek() or is_instance_valid(kop): return
	var punt: Array = r.kade["hut"]["oren"]
	kop = Kijkgat.maak(r.wereld, punt[1]).hang("rana/oren", punt)
	(kop.get_parent() as Kijkgat).omhoog(kop, 0.0, 0.3)

func _oren_weg() -> void:
	if is_instance_valid(kop): await _weg_met(kop, 0.2)
	kop = null

## Wat uit een kijkgat kwam gaat er weer in.
func _weg_met(s: Kijkgat.Stuk, duur := 0.5) -> void:
	if not is_instance_valid(s): return
	var gat: Kijkgat = s.get_parent()
	await gat.omlaag(s, 0.0, duur)
	if is_instance_valid(gat): gat.queue_free()

# ------------------------------------------------------------------ 1. de knijpers en de kussens

func _hallo() -> void:
	await r.pauze(0.3)
	_kijk("hut")
	await _zeg_en("rana_zit_al_op_het_dak", func() -> void:
		await r.pauze(1.4)                                   # ze heeft jullie gezien
		await _oren_weg()
		r.hoor("giechel"))
	r.zet("rana", "rana")
	await _tevoorschijn()
	_kijk("rana")
	r.grapje("hut")                                          # het laken waait op, net als ze het laat zien
	await r.zeg("rana_mijn_hut")
	await _zeg_en("rana_mijn_knijpers", func() -> void:
		await r.pauze(0.3)
		_naar_zee()
		_doe("rana", "wijs", 1800)
		for l: String in LADING: if _boot(l) != null: _boot(l).hop())

func _bootje() -> void:
	r.hoor("plonsje", -6.0)
	await _zwaai(r.wachten._op if LADING.has(r.wachten._op) else "baa", ["ze_zijn_ver"])

## Komt het kind net terug in het spel, dan hoort het eerst weer dat het bootje ver weg is.
func _nog_een_bootje() -> void: await _zwaai("", ["ze_zijn_ver"] if r.stappen.size() == 1 else [])

## Het bootje is te ver om te roepen: het kind zwaait met de letter, groot in de lucht. `eerst` = waar het op tikte. Schrijft het de letter van het andere bootje, dan komt dat.
func _zwaai(eerst: String, zinnen: Array) -> void:
	var over: Array = LADING.keys().filter(func(l: String) -> bool: return not _is_binnen(l))
	if over.is_empty(): return
	if eerst in over:
		over.erase(eerst)
		over.push_front(eerst)
	_naar_zee()
	for l: String in over: if _boot(l) != null: _boot(l).demp(l != over[0])      # zo zie je welke letter het is
	if _boot(over[0]) != null: _boot(over[0]).hop()
	await r.zeg(zinnen)
	await _beeld_ligt_stil()
	var l: String = await r.schrijf_een_van(over, "pijlen", "lucht", ["zwaai_met_de_letter"])
	if l == "" or r.gestopt: return
	await r.zeg("roep_zijn_naam")                            # hij hangt groot in de lucht. Zonder deze vraag ging het oor open en wist niemand waarvoor
	await r.meeroepen(l)
	var b := _boot(l)
	if r.gestopt or b == null: return
	for q: Bootje in r.bootjes: q.demp(false)
	var half := b.zeil_maat() * 0.5
	await r.vlak.spring(Rect2(r.wereld.op_scherm(b.zeil() - half), Vector2.ZERO).expand(r.wereld.op_scherm(b.zeil() + half)))      # de letter vliegt naar zijn zeil
	r.sluit_vlak()
	if r.gestopt: return
	r.paneel.stil()
	b.zet_groot(0.0)
	b.hop()
	_doe("rana", "juich", 1200)
	for wie: String in ["speler", "maatje"]: _doe(wie, "wuif", 1200)
	await r.vaart_binnen(l, WACHT[l], VAART_S)
	if r.gestopt: return
	b.lading = "leeg"
	r.reis.haven.binnen["dak/" + l]["lading"] = "leeg"
	if l == "baa": await _knijpers()
	else: await _kussens()
	r.zoom("")

## Nabil staat beneden op het plein: alleen zijn slurf komt over de rand van het dak.
func _slurf(met: String) -> Kijkgat.Stuk:
	var punt: Array = r.kade["rand"]["slurf"]
	var s := Kijkgat.maak(r.wereld, punt[1]).hang("nabil/" + met, punt)
	r.hoor("slurf")
	_kijk(Vector2(punt[0], punt[1]), ["speler", "maatje", "rana"], true)      # hij komt achter hen vandaan
	await (s.get_parent() as Kijkgat).omhoog(s, 0.0, 0.6)
	return s

func _knijpers() -> void:
	var s := await _slurf("slurf_mand")
	await r.zeg("nabil_knijpers")
	if r.gestopt: return
	var mand := AtlasTexture.new()                           # alleen de mand, zonder slurf
	mand.atlas = Platen.plaat("figuren", "nabil/slurf_mand").tex.atlas
	mand.region = Rect2(Platen.plaat("figuren", "nabil/slurf_mand").tex.region.position + Vector2(17, 18), Vector2(26, 25))
	s.wissel("nabil/slurf")
	_weg_met(s)
	_ga_staan(NAAST_DE_HUT)
	r.zoom("hut")
	_kijk("hut", ["speler", "maatje"])
	_doe("rana", "juich", 1300)
	await _vliegt(mand, Vector2(140, 232), Vector2(64, 236))
	if r.gestopt: return
	r.hoor("wapper")
	r.beeld("hut", "hut#vast")
	for i in KNIJPERS.size():                                # een voor een zitten ze op de lijn
		r.wereld.deeltjes().strooi("ster", KNIJPERS[i], 4, 4.0)
		Geluid.toon("klik", i * 4)
		await r.pauze(0.24)
		if r.gestopt: return
	await r.pauze(0.4)

func _kussens() -> void:
	var s := await _slurf("slurf_kussens")
	_doe("rana", "juich", 1200)
	await r.zeg("rana_kussens")
	if r.gestopt: return
	s.wissel("nabil/slurf")
	_weg_met(s)
	_ga_staan(NAAST_DE_HUT)
	r.zoom("hut")
	_kijk("hut", ["speler", "maatje"])
	await _vliegt(Platen.ding("dak", "kussens").tex, Vector2(140, 230), Vector2(56, 284))
	if r.gestopt: return
	r.beeld("kussens", "kussens")
	r.hoor("plof")
	await _duikt()

## Rana neemt een sprong, met haar kop vooruit de kussens in. Even later komt haar kop eruit.
func _duikt() -> void:
	if _dier("rana") == null: return
	_in_de_lucht = true
	await _duik_en_hup()
	_in_de_lucht = false

func _duik_en_hup() -> void:
	var doel: Array = r.kade["hut"]["kussens"]
	var in_de_kussens := Vector2(doel[0], doel[1])
	await _sprong(_dier("rana").voet(), in_de_kussens, 44.0, 0.7, func(d: float) -> String: return "springt" if d < 0.45 else "duikt")
	if r.gestopt: return
	r.hoor("poef")
	r.wereld.deeltjes().strooi("stof", in_de_kussens - Vector2(0, 6), 12, 20.0)
	r.weg("rana")
	await r.pauze(0.55)
	if r.gestopt: return
	kop = Kijkgat.los(r.wereld, "rana/kussens", doel)
	r.hoor("giechel")
	await r.pauze(1.3)
	if is_instance_valid(kop): kop.queue_free()
	kop = null
	if r.gestopt: return
	r.zet("rana", "rana")
	await _sprong(in_de_kussens, _dier("rana").voet(), 14.0, 0.35, func(_d: float) -> String: return "springt")      # en met een hupje eruit

# ------------------------------------------------------------------ 2. van wie is die hut?

func _van_wie() -> void:
	_ga_staan(NAAST_DE_HUT)
	r.zoom("hut")
	r.houding("rana", "sip")
	_kijk("hutbord", ["speler", "maatje"])
	if r.op_plek(): r.wereld.gloei(["hutbord"])
	await r.zeg("rana_niemand_weet")
	_kijk("rana", ["speler", "maatje"])
	await r.zeg("zullen_we_je_naam")
	r.houding("rana", "")
	await _zeg_en("rana_ja_ja_ja", _springt.bind("rana", 3))
	if r.op_plek(): r.wereld.gloei([])
	r.zoom("")
	await _ga_staan(BIJ_DE_TOETER)
	_kijk("toeter", ["speler", "rana"])
	_doe("maatje", "wijs", 1500)
	await r.zeg("de_toeter_zegt")

# ------------------------------------------------------------------ 3. de toeter

func _toeter() -> void:
	r.toeter("raa")
	await r.zeg("wie_staat_erop")
	if r.gestopt: return
	await r.roepen("raa", r.toeter_in_beeld().vlak)
	await r.toeter_doet_voor()                           # "r" ... "a" ... "ra!" ... pfff: zijn streepje waait eraf
	if not await r.toeter_streepje("gleuf", ["hij_mist_zijn_streepje"]): return
	await _op_het_leitje("r_en_a_ra")

## Stip zegt wat er op het leitje staat, en wat klinkt licht daar op.
func _op_het_leitje(zin: String) -> void: if r.toeter_in_beeld() != null: await r.zeg_met_licht(zin, r.toeter_in_beeld().vlak.bord, 0)

func _toeter_lang() -> void:
	r.toeter("noen", true)
	if not await r.toeter_streepje("pijlen", ["hij_mist_zijn_streepje"]): return
	await _op_het_leitje("naa_alif_maakt_lang")
	r.toeter_weg()
	r.loop("maatje", "maatje")
	_kijk("rana", ["speler"])
	await _zeg_en("rana_dat_ben_ik", _springt.bind("rana", 3))
	if r.op_plek(): _grapjes(true)

## Tikt het kind op wat het verhaal vraagt terwijl het nog met de toeter speelt (op een tablet kan dat, naast het leitje), dan is het spelen klaar. En duikt Rana net in haar kussens, dan
## komt ze er eerst uit.
func _uitgespeeld() -> void:
	var t: Toeter = r.toeter_in_beeld()
	if t != null: t.klaar.emit()
	await r.tot(func() -> bool: return r.toeter_in_beeld() == null and not _in_de_lucht, 4.0)

# ------------------------------------------------------------------ 4. het bord van de hut

func _hutbord() -> void:
	await _uitgespeeld()
	_kijk("speler", ["rana"])
	_kijk("rana", ["speler", "maatje"])
	await r.fluister("ranaa", "rana")
	_ga_staan(ONDER_HET_BORD)
	var al := range(3).filter(func(i: int) -> bool: return r.is_af("hutbord_%d" % i)).size()
	if not await r.schrijf_bord("ranaa", {"hulp": "pijlen", "streepje": "pijlen", "al": al, "na": func(i: int) -> void: r.af("hutbord_%d" % i),
		"zinnen": [["ra_wie_hoor_je"], ["na_wie_hoor_je"], ["raa_geeft_geen_hand", "en_nu_lang_naa"]]}): return
	if al == 3: await r.zeg("die_ken_je_allemaal")           # het schreef alles al, en ging toen weg: dan moet iemand vragen om het te lezen
	await r.lees("ranaa", false)
	if r.gestopt: return
	r.sluit_bord()
	r.zoom("hut")
	r.hoor("ster")
	r.beeld("hutbord", "hutbord#licht")
	r.opschrift("hut", "ranaa", "zelf")
	r.wakker("hut")
	await _samen(_ga_staan.bind(BIJ_DE_HUT), r.pauze.bind(0.5))      # Rana rent naar haar hut
	_kijk("rana", ["speler", "maatje"])
	await r.groet("rana", "anaa_ranaa")
	await r.zeg("ik_ben_rana_zegt_ze")

# ------------------------------------------------------------------ 5, 6 en 7. het roepbord

func _geheim() -> void:
	r.zoom("hut")
	await _ga_staan(BIJ_DE_HUT)
	_kijk("rana", ["speler", "maatje"])
	await r.zeg(["rana_baba_moet_ook", "rana_baba_durft_niet"])
	await _zeg_en("rana_niet_verder_vertellen", func() -> void:
		for kant: int in [3, 0, 3, 0]:                         # hoort niemand het?
			await r.pauze(0.3)
			if _dier("rana") != null: _dier("rana").draai(kant))
	r.zoom("")
	await r.loop("maatje", "stip_roepbord")
	_kijk("roepbord", ["speler", "rana"])
	_doe("maatje", "wijs", 1500)
	await r.zeg("dit_is_het_roepbord")
	await _zeg_en("het_roept_over_het_plein", func() -> void:
		await r.pauze(1.2)
		_doe("rana", "schrik", 1300))                         # het hele plein! En het was net een geheim

func _wekken() -> void:
	await _uitgespeeld()
	r.loop("maatje", "stip_wekken")
	r.zoom("roepbord")
	await r.zeg("roep_ze_wakker")
	await r.wek(["baa", "alif"])

func _roepbord() -> void:
	r.zoom("")                                               # van dichtbij stond het konijn hier groot achter het bord, met zijn rug naar ons
	_ga_staan(ONDER_HET_BORD)
	r.toon_bord("baabaa", ["goud", "goud", "goud", "goud"])
	if r.gestopt: return
	r.bord.zegt.connect(func(latijn: String) -> void: if latijn == "baabaa": _dreun())
	await r.zeg("die_ken_je_allemaal")
	await r.lees("baabaa", false)
	if r.gestopt: return
	r.sluit_bord()
	r.beeld("roepbord", "roepbord#licht")
	r.zoom("")
	r.grapje("rand")                                         # beneden op het plein vliegen de duiven op
	await _ga_staan(BIJ_HET_LUIK)                            # dat duurt een tel: zo hoor je eerst de duiven, en dreunt het bord niet meer over haar "jaa" heen
	await r.groet("rana", "jaa_baabaa")

## Het hele dak trilt mee.
func _dreun() -> void:
	var stem := Zinnen.is_er("ar/woord_baabaa")
	if stem: await r.pauze(Geluid.KLINKER_S)                 # op de klinker: anders hoor je de Baa niet
	r.hoor("roepbord_dreun", 6.0 if stem else 0.0)
	if r.op_plek(): r.wereld.beef(Vector2(0, 2), 0.9)

# ------------------------------------------------------------------ 8 en 9. Baba komt de trap op

func _klop() -> void: r.toon("luik", [{"geluid": "klop"}, {"schud": 1, "ms": 320}])

## Er klopt iemand onder tegen het luik. Hij wacht tot het kind het voor hem opendoet.
func _klopt() -> void:
	r.sluit("werkplaats")                                    # "Niet weggaan!" hoort hier niet meer: nu wil er juist iemand binnen
	r.zoom("")
	_ga_staan(BIJ_HET_LUIK)
	for zin: String in ["baba_ik_kom_zo", "baba_is_het_hoog"]:      # er klopt iemand, en dan pas hoor je wie het is
		_klop()
		_kijk("luik")
		await r.pauze(0.6)
		await r.zeg(zin)
	await r.groet("rana", "laa")
	await r.zeg("nee_zegt_ze")
	_kijk("speler", ["maatje"])
	await r.zeg("het_is_best_hoog")
	if r.gestopt: return
	r.zoom("luik")
	_kijk("luik")

func _baba() -> void:
	await _uitgespeeld()
	if r.gestopt: return
	_ga_staan(BOVEN_AAN_DE_TRAP)
	r.hoor("luik_open")
	r.beeld("luik", "luik#open")
	_kijk("luik", ["speler", "maatje", "rana"])
	await _de_trap_op()
	r.hoor("luik_dicht")
	r.beeld("luik", "luik#dicht")
	_kijk("baba", ["speler", "maatje", "rana"])
	await _zeg_en("baba_zijn_we_er_al", func() -> void: if r.paneel != null: r.paneel.hoofd.zet("baba", "slaap"))      # nog steeds met zijn ogen dicht
	await _zeg_en("rana_je_bent_er", _kijk.bind("baba", ["rana"]))
	r.houding("baba", "kijk")                                # een oog open
	await r.pauze(0.7)
	await r.zeg("baba_het_valt_mee")                         # en dat oog blijft open: straks schenkt hij thee

## Tree voor tree, met zijn ogen dicht en de theepot tegen zijn buik.
func _de_trap_op() -> void:
	r.zet("baba", "baba_luik", {"plaat": "baba@theepot"})
	var baba := _dier("baba")
	if baba == null: return
	var gat: Array = r.kade["luik"]["gat"]
	var g := Kijkgat.maak(r.wereld, gat[1] + gat[3])
	var treden := func() -> void:
		for i in 5:
			r.hoor("stap_hout")
			if i % 2 == 1: r.hoor("ketel_rammel", -12.0)       # het deksel van de pot klappert mee
			await r.pauze(0.5)
	treden.call()
	await g.omhoog(baba, 0.0, 2.6)
	if r.gestopt: return
	g.laat_los(baba)
	g.queue_free()
	await r.loopt("baba", "baba")

# ------------------------------------------------------------------ 10. thee

func _thee() -> void:
	r.zoom("")
	await _samen(_schuifelt.bind(SCHENKT, 1.7), func() -> void:
		await _ga_staan(OM_HET_BLAD)                         # Rana rent naar haar hut: daar staat het blad al klaar
		_doe("rana", "juich", 800)
		await _vliegt(Platen.ding("dak", "theeblad").tex, UIT_DE_HUT, HET_BLAD, 0.6, true))
	if r.gestopt: return
	r.beeld("theeblad", "theeblad")
	r.hoor("plop")
	r.wereld.deeltjes().strooi("ster", HET_BLAD, 6, 16.0)
	r.zoom("thee")
	_kijk("theeblad")
	await _schenkt()
	if r.gestopt: return
	await _zeg_en("twee_glazen", _schuifelt.bind(NAAST_HET_BLAD, 0.6))
	_kijk("theeblad", ["baba"])
	await _taa()
	_kijk("theeblad")
	await r.zeg("rana_thee_op_het_dak")                      # "Kom!"

## Het kind pakt zijn glas, en Rana het andere. Ze drinken samen, elk aan een kant van het blad. Baba maakt plaats, en gaat weer bij het luik staan.
func _slok() -> void:
	await _uitgespeeld()
	if not r.op_plek(): return
	r.hoor("tinkel")
	var glazen := _zet_glazen([1.0, 1.0])
	await _samen(_ga_staan.bind(AAN_HET_BLAD), _baba_op_zijn_plek)
	for q: Array in [["speler", 3], ["rana", 0]]: if _dier(q[0]) != null: _dier(q[0]).draai(q[1])
	await _zeg_en("vol_niet_morsen", func() -> void:
		await r.pauze(0.9)
		for keer in 2:
			if r.gestopt or not is_instance_valid(glazen): return
			_doe("speler", "hap1", 620)
			_doe("rana", "hap", 620)
			r.hoor("slok", -4.0)
			var t := glazen.create_tween()
			t.tween_method(func(d: float) -> void: glazen.vol.fill(1.0 - (keer + d) * 0.3), 0.0, 1.0, 0.45)
			await r.pauze(0.8))
	for wie: String in AAN_HET_BLAD: _doe(wie, "blij", 700)
	await r.pauze(0.4)

func _zet_glazen(vol: Array[float]) -> Glazen:
	for n: Node in r.wereld.toneel().get_children(): if n is Glazen: n.queue_free()
	var glazen := Glazen.new()
	glazen.vol = vol
	glazen.z_index = r.wereld.ding("theeblad")["s"].z_index + 1
	r.wereld.toneel().add_child(glazen)
	return glazen

## Baba schenkt in: eerst het glas bij hem, dan het andere. Ze lopen vol, en dampen.
func _schenkt() -> void:
	if not r.op_plek(): return
	var glazen := _zet_glazen([0.0, 0.0])
	await _beeld_ligt_stil()
	r.hoor("thee_schenk")
	for i in Glazen.THEE.size():
		if r.gestopt or not is_instance_valid(glazen): return
		if not Hoofd.rust:
			glazen.straal = i
			var t := glazen.create_tween()
			t.tween_method(func(d: float) -> void: glazen.vol[i] = d, 0.0, 1.0, 0.85)
			await r.tot(func() -> bool: return not t.is_running(), 1.5)
		if r.gestopt or not is_instance_valid(glazen): return
		glazen.vol[i] = 1.0
		glazen.straal = -1
		r.wereld.deeltjes().strooi("stof", Glazen.THEE[i].get_center() - Vector2(0, 16), 3, 4.0)
		await r.pauze(0.12)
	if is_instance_valid(glazen): glazen.queue_free()

## Achter het blad met twee glazen kijkt een letter met twee puntjes omhoog. Hij is verlegen, en hij komt pas later.
func _taa() -> void:
	if not r.op_plek(): return
	var g := Kijkgat.maak(r.wereld, r.kade["theeblad"]["landt"][1])
	var l := LetterFiguur.maak("taa", 25.0)
	l.scale = Vector2.ONE * 270.0 / r.wereld.size.x
	l.position = TAA
	l.z_index = r.wereld.ding("theeblad")["s"].z_index - 1
	r.wereld.toneel().add_child(l)
	r.hoor("plop")
	await g.omhoog(l, 34.0, 0.45)
	_kijk("theeblad")
	if r.gestopt: return
	l.praat = true
	await r.klank("naam_taa")
	if r.gestopt or not is_instance_valid(l): return          # het kind ging net weg
	l.praat = false
	await _zeg_en("die_komt_later", func() -> void:
		await r.pauze(0.9)
		if is_instance_valid(l) and is_instance_valid(g): await g.omlaag(l, 34.0, 0.25)
		r.hoor("zwiep", -6.0))
	if is_instance_valid(g): g.queue_free()

## De glazen op het theeblad: leeg, tot Baba ze volschenkt. Ligt over het beeld van het blad heen, waar de thee er al in zit. In kunstpixels van het dak.
class Glazen extends Node2D:
	const THEE: Array[Rect2] = [Rect2(114, 296, 6, 10), Rect2(103, 296, 6, 10)]      ## daar zit de thee: het glas bij Baba eerst
	const TUIT := Vector2(118, 283)
	var vol: Array[float] = [0.0, 0.0]                       ## 0 tot 1
	var straal := -1                                         ## dit glas loopt nu vol; -1 = Baba schenkt niet
	func _process(_delta: float) -> void: queue_redraw()
	func _top(i: int) -> float: return THEE[i].position.y + roundf(THEE[i].size.y * (1.0 - vol[i]))
	func _draw() -> void:
		for i in THEE.size():
			var g := THEE[i]
			var leeg := _top(i) - g.position.y
			if leeg <= 0.0: continue
			draw_rect(Rect2(g.position, Vector2(g.size.x, leeg)), Color("b9d2dc"))
			draw_rect(Rect2(g.position, Vector2(2.0, leeg)), Color("ddf0fb"))
			if vol[i] > 0.0: draw_rect(Rect2(g.position.x, _top(i), g.size.x, 1.0), Color("fae7b8"))
		if straal < 0: return
		var naar := Vector2(THEE[straal].get_center().x - 1.0, _top(straal))
		for y in range(int(TUIT.y), int(naar.y)):            # met een boogje, zoals water valt
			var d := sqrt((y - TUIT.y) / (naar.y - TUIT.y))
			draw_rect(Rect2(roundf(lerpf(TUIT.x - 1.0, naar.x, d)), y, 2.0, 1.0), Color("e99c4a") if y % 3 else Color("f9c267"))

# ------------------------------------------------------------------ 11. het wordt donker

func _donker() -> void:
	r.zoom("")
	_naar_de_rand()
	await _zon_onder()
	if r.gestopt: return
	_kijk("baba", ["speler", "maatje", "rana"])
	_kijk("speler", ["baba"])
	r.houding("baba", "staartwijs")
	await r.zeg("baba_stad_blijft_donker")
	r.houding("baba", "")
	_lantaarns()                                             # dat zijn ze: de bootjes van daarnet, en alle andere
	_naar_zee()
	await _zeg_en("rana_daar_varen_de_bootjes", func() -> void:
		await r.pauze(0.2)
		_naar_zee()
		_doe("rana", "wijs", 1500))
	_kijk("maatje", ["speler", "rana", "baba"])
	await r.zeg("rana_ze_zien_ons_niet")
	_kijk("speler", ["maatje"])
	_doe("maatje", "juich", 1600)
	await r.zeg("dan_maken_wij_licht")
	r._tussendoor.clear()                                    # dat was het laatste woord: wie er intussen nog aangetikt werd zegt niets meer
	_ga_staan(AAN_DE_RAND)                                   # en liep het kind nog wat rond, dan staan ze nu weer netjes bij elkaar

## Ze lopen naar de rand van het dak, en kijken over zee: Baba staat er al, en Stip gaat om het theeblad heen. Wat er in de glazen zit ziet in het donker niemand meer.
func _naar_de_rand() -> void:
	_ga_staan({"rana": AAN_DE_RAND["rana"], "speler": AAN_DE_RAND["speler"]})
	await _ga_staan({"maatje": [130, 344]})
	await _ga_staan({"maatje": AAN_DE_RAND["maatje"]})
	_naar_zee()

## De bootjes varen weer uit, alles wordt goud, en dan is de zon weg. Nergens gaat een lamp aan.
func _zon_onder() -> void:
	if not r.op_plek(): return
	var doek: Node2D = r.wereld.toneel()
	r.hoor("bootje_vaart")
	for l: String in LADING: _vaart_uit(l)
	if not Hoofd.rust: doek.create_tween().tween_property(doek, "modulate", Color(1.0, 0.8, 0.66), 1.8)
	await r.pauze(1.9)
	if r.gestopt: return
	r.avond = true
	r.wereld.zet_licht("avond")
	for n: Node in doek.get_children(): if n is Glazen: n.queue_free()
	Geluid.sfeer("nacht")
	r.zet("baba", "", {"plaat": "baba", "houding": ""})      # nu ziet niemand waar zijn theepot blijft
	_naar_zee()
	if not Hoofd.rust: doek.create_tween().tween_property(doek, "modulate", Color.WHITE, 1.2)
	await r.pauze(0.7)
	for l: String in LADING: if _boot(l) != null: _boot(l).lading = "nacht"      # hun lantaarn gaat aan
	r.hoor("lantaarn", -4.0)
	await r.pauze(1.0)

## Het bootje vaart uit, het donker in, en wordt steeds kleiner. Aan het eind zie je alleen zijn lantaarn nog, op de plek waar die in hoofdstukje 5 dobbert.
func _vaart_uit(l: String) -> void:
	var b := _boot(l)
	if b == null: return
	var weg: Array = r.kade["boot"]["vaart"][WACHT[l]].duplicate()
	weg.reverse()
	var ver: Array = r.kade["boot"]["ver"][l]
	await b.vaar(weg + [[ver[0], ver[1], Lantaarn.VER]], UITVAREN_S)
	if not is_instance_valid(r) or not r.op_plek() or not is_instance_valid(b): return      # langer dan een verhaal dat stopt nog blijft bestaan (4 s, Regie.stop)
	Lantaarn.maak(r.wereld, r.kade, l)
	b.queue_free()

## Op zee dobberen nu alleen nog lantaarns, alle kanten op: die van Baa en Noen, die van Alif en Raa, en heel ver weg die van alle andere. Zo begint hoofdstukje 5 ook.
func _lantaarns() -> void:
	if not r.op_plek(): return
	var ver: Array[Node2D] = [Lantaarn.andere(r.wereld)]
	for l: String in ["alif", "raa"]: ver.append(Lantaarn.maak(r.wereld, r.kade, l))
	if Hoofd.rust: return
	for i in ver.size():
		ver[i].modulate.a = 0.0
		var t := ver[i].create_tween()
		t.tween_interval(0.2 + i * 0.4)
		if i > 0: t.tween_callback(func() -> void: Geluid.toon("lantaarn", [0, 5][i - 1], -4.0))
		t.tween_property(ver[i], "modulate:a", 1.0, 0.6)

# ------------------------------------------------------------------ voor het kind er is

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld: Hoofd zet ze klaar tijdens het laden, of tijdens het slot van het vorige (docs/BOUW.md).
static func vooruit() -> Array[Callable]:
	var punten := Platen.punten("dak")
	var uit := Reis.vooruit(["dak"], ["rana", "baba"])
	uit.append(func(bij: Control) -> void: for l: String in LADING: bij.add_child(Bootje.maak(l, punten["boot"])))
	uit.append(func(bij: Control) -> void:                    # het tekenvlak in de lucht
		var v := TekenVlak.new()
		v.stijl = "lucht"
		v.vlak = false
		v.size = Vector2(bij.size.x, bij.size.x * 1.3)
		bij.add_child(v)
		v.vraag("noen", "los", "pijlen"))
	for q: Array in [["figuren", "nabil/slurf_mand"], ["licht", "rana"], ["portretten", "nabil/neutraal/0"]]: uit.append(func(bij: Control) -> void: _toon(bij, Platen.plaat(q[0], q[1]).tex))
	uit.append_array(Bordwerk.vooruit(["toeter", "ranaa"]))
	uit.append_array(Roepen.vooruit(["baa", "alif"], punten, [["roepbord", "baabaa"], ["hut", "ranaa"]]))
	for w: String in ["ranaa", "baabaa"]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(w, ["goud", "goud", "goud", "goud"]))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak("taa", 25.0)))
	uit.append(func(bij: Control) -> void: _toon(bij, Platen.beeld("dak", "avond")))
	for g: Array in [["toeter_pfff", "toeter_kort", "toeter_lang"], ["slurf", "wapper", "roepbord_dreun"], ["luik_open", "thee_schenk", "slok", "lantaarn"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(g))
	return uit

static func _toon(bij: Control, plaat: Texture2D) -> void:
	if plaat == null: return
	var t := TextureRect.new()
	t.texture = plaat
	bij.add_child(t)
