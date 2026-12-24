# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 4. Het dak: de hut van Rana. Wat er gebeurt staat in docs/VERHAAL.md. Alles speelt op een plek, laat in de middag; aan het eind wordt het donker.
## Elk stuk is een taak: gaat het kind na zo'n stuk weg, dan gaat het daar straks verder. Bij het bord van de hut kan dat ook na elke letter.
## Vier keer wacht het verhaal op een tik (een bootje, de toeter, Rana, het roepbord). Dan kan het kind ook rondkijken: zie _grapjes().

const LADING := {"alif": "knijpers", "noen": "kussens"}      ## wat elk bootje brengt ...
const WACHT := {"alif": 0, "noen": 1}                        ## ... en waar het wacht (`boot` in dak.json)
const BOL := 0.9                       ## zo groot is een zeil waar het kind iets mee kan: dan is de letter van ver te lezen, en past er een vinger op
const VAART_S := 2.4
const KNIJPERS := [Vector2(29, 224), Vector2(57, 225), Vector2(72, 223)]      ## hier komen er drie bij op de waslijn, in kunstpixels
## Wie waar gaat staan, in kunstpixels. Zo staat niemand voor een ander, en niemand met zijn kop achter iets.
const BIJ_DE_TOETER := {"speler": [116, 300], "maatje": [160, 290]}
const ONDER_HET_BORD := {"speler": [152, 349], "rana": [96, 346]}      ## het kind leest: Rana en jij staan helemaal vooraan, onder de plank van Stip
const BIJ_DE_HUT := {"speler": [112, 304], "rana": [64, 300]}
const BIJ_HET_ROEPBORD := Vector2(160, 304)      ## van dichtbij past er hier naast de grote letter van je tas maar een: dat ben jij. Stip komt achter je staan, en is dan uit beeld
const BIJ_HET_LUIK := {"speler": [148, 306], "maatje": [104, 298], "rana": [193, 308]}
const OM_HET_BLAD := {"speler": [172, 347], "maatje": [72, 345], "rana": [66, 298]}      ## in een kring om de thee; Baba komt erbij en schenkt
const AAN_DE_RAND := {"speler": [188, 299], "maatje": [146, 292], "rana": [64, 300]}      ## en dan kijken ze over zee, met Baba op zijn eigen plek. Zo begint hoofdstukje 5 ook
const HET_BLAD := Vector2(113, 298)    ## het midden van het theeblad ...
const UIT_DE_HUT := Vector2(56, 276)   ## ... en daar komt het vandaan
const SCHENKT := Vector2(141, 300)     ## hier staat Baba dan: de tuit van zijn theepot hangt boven het glas ...
const NAAST_HET_BLAD := Vector2(164, 300)      ## ... en hier als er een letter bij komt
const TAA := Vector2(108, 283)         ## die kijkt omhoog, half achter de glazen
const LANTAARNS := [[122, 195, -10], [188, 193, 12]]         ## bootjes in de nacht: x, y, en hoe ver ze intussen afdrijven

var r: Regie
var kop: Kijkgat.Stuk                  ## Rana's oren boven haar laken, of haar kop uit de kussens
var _in_de_lucht := false              ## Rana springt net over haar laken, of duikt in haar kussens

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {"dak": _dak}
	r.sluit("werkplaats", "rana_niet_weggaan")
	await r.begin("dak")
	await r.taken([
		r.taak("hallo", "dak", "vanzelf", _hallo),
		r.taak("bootje", "dak", ["bootje:alif", "bootje:noen"], _bootje, ["hint_naar_de_zee", "hint_bootje_met_de_mand"]).na("hallo").zegt("rana_mijn_knijpers"),
		r.taak("nog_een_bootje", "dak", "vanzelf", _nog_een_bootje).na("bootje"),
		r.taak("van_wie", "dak", "vanzelf", _van_wie).na("nog_een_bootje"),
		r.taak("toeter", "dak", "tik:toeter", _toeter, ["hint_bij_het_trapgat", "hint_koperen_hoorn"]).na("van_wie").zegt("de_toeter_zegt").gloeit(),
		r.taak("toeter_lang", "dak", "vanzelf", _toeter_lang).na("toeter"),
		r.taak("hutbord", "dak", ["dier:rana", "tik:hutbord"], _hutbord, ["hint_rana_weet_het", "hint_tik_op_rana"]).na("toeter_lang").zegt("zullen_we_je_naam").gloeit(),
		r.taak("geheim", "dak", "vanzelf", _geheim).na("hutbord"),
		r.taak("wekken", "dak", "tik:roepbord", _wekken, ["hint_bij_het_trapgat", "hint_bij_het_grote_bord"]).na("geheim").zegt("dit_is_het_roepbord").gloeit(),
		r.taak("roepbord", "dak", "vanzelf", _roepbord).na("wekken"),
		r.taak("baba", "dak", "vanzelf", _baba).na("roepbord"),
		r.taak("thee", "dak", "vanzelf", _thee).na("baba"),
		r.taak("donker", "dak", "vanzelf", _donker).na("thee")])
	await r.slot()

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
	_lonk()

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

## Een bootje of Rana kan niet gloeien. Wacht het verhaal daarop, dan springt het bootje af en toe op, of zwaait ze.
func _lonk() -> void:
	var k := 0
	while r.op_plek():
		await r.pauze(1.5)
		if r.gestopt or not r.wachten.wacht_nu or r.bezig(): continue
		k += 1
		match str(r._wacht["wat"]):
			"dier:rana": if k % 3 == 0: _doe("rana", "wuif", 1100)
			"bootje:alif":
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
	if not Hoofd.rust:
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
	await _zwaai(r.wachten._op if LADING.has(r.wachten._op) else "alif", ["ze_zijn_ver"])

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
	if l == "alif": await _knijpers()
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
	await r.toeter_pfff()
	if not await r.toeter_streepje("gleuf", ["hij_mist_zijn_streepje"]): return
	await r.zeg("ra_kort")

func _toeter_lang() -> void:
	r.toeter("noen", true)
	if not await r.toeter_streepje("pijlen", ["hij_mist_zijn_streepje"]): return
	await r.zeg("naa_alif_maakt_lang")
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
	if al < 3: await r.schrijf_bord("ranaa", {"hulp": "pijlen", "streepje": "pijlen", "al": al, "na": func(i: int) -> void: r.af("hutbord_%d" % i),
		"zinnen": [["ra_wie_hoor_je"], ["na_wie_hoor_je"], ["raa_geeft_geen_hand", "en_nu_lang_naa"]]})
	else: r.toon_bord("ranaa", ["goud", "goud", "goud"])      # het schreef alles al, en ging toen weg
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

func _baba() -> void:
	r.zoom("")
	_ga_staan(BIJ_HET_LUIK)
	for zin: String in ["baba_ik_kom_zo", "baba_is_het_hoog"]:      # er klopt iemand, en dan pas hoor je wie het is
		r.toon("luik", [{"geluid": "klop"}, {"schud": 1, "ms": 320}])
		_kijk("luik")
		await r.pauze(0.6)
		await r.zeg(zin)
	await r.groet("rana", "laa")
	await r.zeg("nee_zegt_ze")
	_kijk("speler", ["maatje"])
	await r.zeg("het_is_best_hoog")
	if r.gestopt: return
	r.zoom("roepbord")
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
	_doe("rana", "hap", 1500)
	r.hoor("hap", -8.0)
	await r.pauze(0.6)
	r.zoom("")
	await r.pauze(0.9)

## Baba schenkt in: eerst het glas bij hem, dan het andere. Ze lopen vol, en dampen.
func _schenkt() -> void:
	if not r.op_plek(): return
	var glazen := Glazen.new()
	glazen.z_index = r.wereld.ding("theeblad")["s"].z_index + 1
	r.wereld.toneel().add_child(glazen)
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
	_lantaarns()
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

## Ze lopen naar de rand van het dak, en kijken over zee: Baba eerst, dan jij, en Stip om het theeblad heen.
func _naar_de_rand() -> void:
	var w := r.wereld
	_schuifelt(Platen.op_plek(w.plek, w.staplek("baba").x, w.staplek("baba").y), 1.4)
	_ga_staan({"rana": AAN_DE_RAND["rana"]})
	await _ga_staan({"maatje": [130, 344]})
	_ga_staan({"speler": AAN_DE_RAND["speler"]})             # dan is Baba al voorbij
	await _ga_staan({"maatje": AAN_DE_RAND["maatje"]})
	_naar_zee()

## De bootjes varen weer uit, alles wordt goud, en dan is de zon weg. Nergens gaat een lamp aan.
func _zon_onder() -> void:
	if not r.op_plek(): return
	var doek: Node2D = r.wereld.toneel()
	r.hoor("bootje_vaart")
	for l: String in LADING: if _boot(l) != null:
		var weg: Array = r.kade["boot"]["vaart"][WACHT[l]].duplicate()
		weg.reverse()
		_boot(l).vaar(weg, 3.2)
	if not Hoofd.rust: doek.create_tween().tween_property(doek, "modulate", Color(1.0, 0.8, 0.66), 1.8)
	await r.pauze(1.9)
	if r.gestopt: return
	r.avond = true
	r.wereld.zet_licht("avond")
	Geluid.sfeer("nacht")
	r.zet("baba", "", {"plaat": "baba", "houding": ""})      # nu ziet niemand waar zijn theepot blijft
	_naar_zee()
	if not Hoofd.rust: doek.create_tween().tween_property(doek, "modulate", Color.WHITE, 1.2)
	await r.pauze(0.7)
	for l: String in LADING: if _boot(l) != null: _boot(l).lading = "nacht"
	await r.pauze(1.0)

## Op zee dobberen kleine lantaarns, alle kanten op: de bootjes van Alif en Noen, nog twee, en heel ver weg een heleboel.
func _lantaarns() -> void:
	if not r.op_plek(): return
	var ver := Lichtjes.new()
	ver.z_index = 2
	r.wereld.toneel().add_child(ver)
	for i in LANTAARNS.size():
		var q: Array = LANTAARNS[i]
		var b := Kijkgat.los(r.wereld, "boot/nacht_ver", [q[0], q[1], q[1] - 8, signf(q[2])], "bootjes")
		b.material = null                                    # de nacht zit al in het plaatje
		if Hoofd.rust: continue
		b.modulate.a = 0.0
		var t := b.create_tween()
		t.tween_interval(0.3 + i * 0.4)
		t.tween_callback(func() -> void: Geluid.toon("lantaarn", [0, 5][i], -4.0))
		t.tween_property(b, "modulate:a", 1.0, 0.4)
		b.create_tween().tween_property(b, "position:x", q[0] + q[2], 14.0)

## Heel ver weg, tegen de horizon: lichtjes die elk een andere kant op drijven, met een streepje licht op het water. In kunstpixels van het dak.
class Lichtjes extends Node2D:
	const WAAR := [[44, 191, 0.9], [66, 189, -0.7], [78, 192, 1.3], [118, 189, 0.6], [140, 191, -1.1], [150, 188, 0.8], [172, 190, -0.6], [196, 189, 1.0]]      ## x, y, vaart in px per tel
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		for i in WAAR.size():
			var a := clampf((_t - i * 0.16) / 0.5, 0.0, 1.0) if not Hoofd.rust else 1.0
			var p := Vector2(WAAR[i][0] + WAAR[i][2] * _t, WAAR[i][1]).round()
			draw_rect(Rect2(p - Vector2(1, 1), Vector2(4, 4)), Color(1.0, 0.86, 0.45, 0.22 * a))
			draw_rect(Rect2(p, Vector2(2, 2)), Color(1.0, 0.93, 0.66, a))
			draw_rect(Rect2(p + Vector2(0, 4 + int(_t * 2.0 + i) % 2), Vector2(2, 1)), Color(1.0, 0.86, 0.45, 0.45 * a))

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
		b.size = Vector2(bij.size.x - 16.0, 221.0)
		bij.add_child(b)
		b.zet(w, ["goud", "goud", "goud", "goud"]))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak("taa", 25.0)))
	uit.append(func(bij: Control) -> void: _toon(bij, Platen.beeld("dak", "avond")))
	for g: Array in [["toeter_pfff", "toeter_kort", "toeter_lang"], ["slurf", "wapper", "roepbord_dreun"], ["luik_open", "thee_schenk", "lantaarn"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(g))
	return uit

static func _toon(bij: Control, plaat: Texture2D) -> void:
	if plaat == null: return
	var t := TextureRect.new()
	t.texture = plaat
	bij.add_child(t)
