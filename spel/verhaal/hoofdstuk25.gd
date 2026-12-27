# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 25, het laatste van verhaal 5. De nacht op de kade: de naam van de stad. Wat er gebeurt staat in docs/VERHAAL-5.md (hoofdstukje 5); de nummers hieronder zijn die van de stappen daar.
## Het speelt helemaal op de kade van verhaal 1, bij het grote bord dat er sinds de eerste dag hangt. Alles gaat na elkaar; na elke taak kan een kind stoppen.
## Het moment van deze nacht is _lees_de_naam: daar praat niemand door elkaar, en is het om het lezen heen even stil. Zet daar niets bij.
## Er staan nooit meer dan twee dieren naast jou en Stip. Wie niet praat is weg uit het licht.

const Kadenacht5 := preload("res://plekken/kade/kadenacht5.gd")
const Stadgoud := preload("res://plekken/kade/stadgoud.gd")
const Torenpoot := preload("res://plekken/kade/torenpoot.gd")

const PLEK := "kade"
const STAD := "manaara"
const BLAD := "findjaan"
const CADEAU := "hadieja"
const LETTERS: Array[String] = ["chaa", "djiem", "dhaal", "faa"]      ## zo vraagt Stip ze; het kind mag ze ook anders om schrijven
const VRAAG := {"chaa": "nu_chaa", "djiem": "nu_djiem", "dhaal": "nu_dhaal", "faa": "en_nu_faa"}
const POTTEN: Array[String] = ["rood", "geel", "blauw"]
## Voor wie is het pakje? De eerste is die van Stip, als het kind niet kiest. Bewaard als belletje_toren, belletje_rana of belletje_nabil: verhaal 6 en 7 vragen ernaar.
const VOOR := {"toren": "tik:toren5", "rana": "tik:wielamp5_rana", "nabil": "tik:wielamp5_nabil"}
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const HET_BLAD := ["tik:blad5", "dier:baba"]
const WELTERUSTEN := "groet:baba:toesbihoena_alaa_chajr"
const ZEE := Vector2(226, 130)         ## kunstpixels: daar kijken ze naar ...
const LUCHT := Vector2(170, 60)        ## ... en hier schrijft het kind
const BIJ_DE_TAFEL := Vector2(214, 232)      ## daar staat het pakje
const ZAKKEN := Vector2(110, 236)      ## tussen de zakken meel
const RINKEL_S := 9.0                  ## s: zo vaak rinkelt het belletje, heel zacht, bij wie het kreeg

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	r.avond = true
	r.plekken = {PLEK: _kade}
	if r.van_voren(): _hoe_het_begint()
	await r.begin(PLEK, {"avond": true, "staplek": "speler5"})
	await r.taken([
		r.taak("thee", PLEK, "vanzelf", _thee),
		r.taak("blad", PLEK, HET_BLAD, _blad, ["hint_kijk_op_de_tafel"]).na("thee").zegt("baba_je_blad_is_een_bord").gloeit().anders_vanzelf(),
		r.taak("kopje", PLEK, "vanzelf", _kopje).na("blad"),
		r.taak("nabil", PLEK, "vanzelf", _nabil).na("kopje"),
		r.taak("bord", PLEK, "tik:stadsbord", _bord, ["hint_bij_de_poort", "hint_het_grootste_bord"]).na("nabil").zegt("nu_is_het_later").gloeit(),
		r.taak("goud", PLEK, "tas:goudverf", _goud, ["hint_op_je_tas"]).na("bord").zegt("pak_de_gouden_verf").gloeit().anders_vanzelf(),
		r.taak("naam", PLEK, "vanzelf", _lees_de_naam).na("goud"),
		r.taak("lamp", PLEK, "tik:toren5", _de_lamp_is_uit, ["hint_kijk_naar_de_toren"]).na("naam").gloeit().anders_vanzelf(),
		r.taak("lucht", PLEK, "vanzelf", _lucht).na("lamp"),
		r.taak("pakje", PLEK, "vanzelf", _pakje).na("lucht"),
		r.taak("verf", PLEK, POTTEN.map(func(k: String) -> String: return "tik:verfpot5_" + k), _verf, ["hint_kijk_op_de_tafel", "hint_drie_potten"]).na("pakje").zegt("baba_eerst_een_bord").gloeit(),
		r.taak("cadeau", PLEK, "vanzelf", _cadeau).na("verf"),
		r.taak("wie", PLEK, "vanzelf", _voor_wie).na("cadeau"),
		r.taak("donker", PLEK, "vanzelf", _donker).na("wie"),
		r.taak("ramen", PLEK, "tik:toren5", _een_raam_lager, ["hint_kijk_naar_de_toren", "hint_het_raam_met_licht"]).na("donker").zegt("kijk_eens_naar_dat_lichtje").gloeit().anders_vanzelf(),
		r.taak("slapen", PLEK, "tik:zakken5", _slapen).na("ramen").gloeit().anders_vanzelf(),
		r.taak("nacht", PLEK, "vanzelf", _nacht).na("slapen"),
	])
	await r.slot()

func _hoe_het_begint() -> void:
	for q: Array in [["poort", "poort#open"], ["poortbord", "poortbord#licht"], ["pet", "niets"]]: r.beeld("kade/" + q[0], q[1])      # de pet zit op zijn kop
	if EigenBord.is_er("nabil"): r.beeld("kade/krukbord", "krukbord")
	r.zet("bakker", "kade/bakker5", {"plaat": "bakker@vlag"})
	for waar: String in ["plein", "heuvel"]: r.sluit(waar, "nog_niet_klaar")

# ------------------------------------------------------------------ de plek: wat er klaarligt als het kind binnenkomt

func _kade() -> void:
	Geluid.sfeer("nacht")
	Kadenacht5.zet(r, LETTERS.filter(_is_thuis))
	r.opschrift("poort", "baab", "alles")
	r.opschrift("stad", STAD, "alles" if r.is_af("goud") else [0, 1, 2, 3])
	r.opschrift("vlag", "chajr", "alles")
	if r.is_af("thee") and not r.is_af("pakje"): _bord_op_het_blad()
	if r.is_af("cadeau"): r.eigen_bord("cadeau", "pakje")
	r.eigen_bord("nabil", "kruk")
	if not r.is_af("donker"):
		r.zet_broden()
		Kadenacht5.luidt(r)                                  # staat het pakje er, dan hangt het touw er niet
	_zet_ons_neer()
	_onthoud_de_vinger()
	if r.is_af("slapen"): _liggen()
	_leg_grapjes()
	_rinkelt()

func _is_thuis(l: String) -> bool: return r.is_af("lucht_" + l)

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {"krukbord": _jouw_bord, "poortbord": r.lees_bord.bind("baab"), "paal": _meeuw_slaapt, "vlag5": r.lees_bord.bind("chajr"), "stadsbord": _de_berg_zegt_het_na if r.is_af("naam") else _slapen_nog}
	if not r.is_af("donker"): r.grapjes.merge({"karretje5": r.bakplaat_vrij, "tafel5": _stuk_brood})
	if r.is_af("blad"): r.grapjes["blad5"] = r.lees_bord.bind(BLAD)
	if r.is_af("cadeau"): r.grapjes["pakjebord5"] = _leest_eigen_bord.bind("cadeau", "pakjebord5")

# ------------------------------------------------------------------ waar je op kunt tikken

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
func _punt(p: Array) -> Vector2: return Vector2(p[0], p[1])
## Kan er nu iets leuks tussendoor? Alleen als het verhaal op het kind wacht en niemand praat.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu and r.wachten._raak == null

func _slapen_nog() -> void:
	r.hoor("brom")
	if r.op_plek() and r._opschriften.has("stad"): r._opschriften["stad"].brom()
	r.tussendoor(["die_slapen_nog"])

## Het bord van de stad leest zichzelf voor, en in de verte zegt de berg het na.
func _de_berg_zegt_het_na() -> void:
	r._zei_bij.erase("stadsbord")
	if not _kan_nu(): return
	await r.lees_bord(STAD)
	if r.op_plek() and r.wachten.wacht_nu and r.wachten._raak == null: await r.echo("woord_" + STAD)

## De wereld zegt alleen op welk ding het kind tikte. Hier onthouden we ook waar (kunstpixels).
var _tik_px := Vector2.ZERO
func _onthoud_de_vinger() -> void:
	var was: Callable = r.wereld.eerst
	r.wereld.eerst = func(px: Vector2, op_een_ding: bool) -> bool:
		_tik_px = px
		return was.is_valid() and was.call(px, op_een_ding)

## Er breekt een stuk af, en het geurt. Tikt het kind tussen de kopjes door op het laken terwijl het verhaal op het blad wacht, dan bedoelt het het blad.
func _stuk_brood() -> void:
	if r._wacht["wat"] == "blad5" and r.wereld.vlak_van("blad5").grow(3.0).has_point(_tik_px) and r.wachten.getikt("tik", "blad5"): return
	r.hoor("korst_kraakt")
	if r.op_plek(): for i in 3: r.wereld.deeltjes().strooi("stof", Vector2(178.0 + i * 16.0, 200.0 + i * 8.0), 3, 7.0)
	_doe("speler", "blij", 600)

func _meeuw_slaapt() -> void: r.hoor("snurk", -14.0)

func _jouw_bord() -> void: await _leest_eigen_bord("nabil", "krukbord")

## Een bord dat het kind zelf schilderde komt groot naar je toe, in zijn eigen kleur, en leest zich voor. Gaat het verhaal intussen verder, of loopt het kind weg, dan is het meteen weg.
func _leest_eigen_bord(naam: String, ding: String) -> void:
	r._zei_bij.erase(ding)
	if not _kan_nu() or not EigenBord.is_er(naam): return
	var w := r.wereld
	r.toon_eigen_bord(naam)
	var hij := [r.bord, false]
	var voor := func() -> void:
		await r.pauze(0.4)
		if is_instance_valid(hij[0]): await hij[0].lees_voor(["namen", "stukjes", "woord"])
		await r.pauze(1.2)
		hij[1] = true
	voor.call()
	while not hij[1] and not r.gestopt and is_instance_valid(w) and w == r.wereld and r.wachten.wacht_nu and r.wachten._raak == null and r.wachten._door == "":
		r._stil = 0.0                                        # het kind luistert: dan praat Stip er niet doorheen
		await r.get_tree().process_frame
	if r.gestopt or not is_instance_valid(hij[0]) or r.bord != hij[0]: return
	r.bord.stop_voorlezen()
	r.sluit_bord()

## Het belletje van de goudsmid rinkelt af en toe, heel zacht, bij wie het kreeg. Niet als er iemand praat, en niet meer als iedereen slaapt.
func _rinkelt() -> void:
	var w := r.wereld
	var s := 0.0
	while true:
		await r.get_tree().process_frame
		if not is_instance_valid(r) or r.gestopt or not is_instance_valid(w) or w != r.wereld or r.is_af("nacht"): return
		if not r.is_af("wie") or r._spreekt != "" or r._bord_praat: continue
		s += r.get_process_delta_time()
		if s < RINKEL_S: continue
		s = 0.0
		r.hoor("belletje_klein", -16.0 if Staat.heeft("belletje_toren") else -11.0)

# ------------------------------------------------------------------ samen kijken, praten en juichen

## Praten, en iedereen kijkt naar wie er praat.
func _zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		await r.tot(r._vrij)
		if r.gestopt: return
		_kijk_naar(str(Zinnen.van(id)["wie"]).replace("stip", "maatje"))
		await r.zeg(id)

func _kijk_naar(wie: String) -> void:
	var hij := _dier(wie)
	if hij == null: return
	for id: String in r.wereld.dieren():
		var d := _dier(id)
		if d.loopt() or d.houding != "": continue
		if id == wie and id == "maatje": d.draai(0)
		elif id != wie: d.kijk_naar(hij.voet())

## Iedereen kijkt hierheen (kunstpixels).
func _kijk(px: Vector2) -> void: if r.op_plek(): for id: String in r.wereld.dieren(): if not _dier(id).loopt(): _dier(id).kijk_naar(px, true)

func _juich(ms := 900) -> void: for id: String in ["speler", "maatje"]: _doe(id, "juich", ms)

func _gaan_naar(speler: String, maatje: String) -> void: await r.samen([r.loop.bind("speler", speler), r.loop.bind("maatje", maatje)])

## Komt het kind terug in het spel, dan staan jij en Stip waar jullie toen stonden.
const STAAN := [["ramen", "speler5_zak", "maatje5_zak"], ["wie", "speler5", "maatje5"], ["pakje", "speler5_pot", "maatje5_pot"], ["lamp", "speler5", "maatje5"], ["nabil", "speler5_bord", "maatje5_bord"], ["", "speler5", "maatje5"]]
func _zet_ons_neer() -> void:
	var w := r.wereld
	for q: Array in STAAN: if q[0] == "" or r.is_af(q[0]):
		for k: Array in [["speler", q[1]], ["maatje", q[2]]]: if w.dier(k[0]) != null:
			w.dier(k[0]).zet_neer(w.staplek(k[1]))
			w.dier(k[0]).draai(w.staplek_kijkt(k[1]))
		return

# ------------------------------------------------------------------ de hints bij het schrijven

const STIL_S: Array[float] = [9.5, 15.0]      ## s stil: dan komen ze vanzelf

## Een tik op Stip zegt waar het kind kan zien hoe het moet, en de tweede keer waar het op kan tikken; dan `wijst` ze het aan. Zoals in hoofdstukje 5, 10 en 15.
func _met_hints(hints: Array, vraag: String, wijst: Callable, schrijf: Callable) -> Variant:
	if r.gestopt: return null
	var nr := [0, ""]
	var zeg := func() -> void:
		if nr[0] >= hints.size() or r._spreekt != "" or r._wacht["soort"] != "schrijf": return
		r.tussendoor([hints[nr[0]]])
		nr[0] += 1
		if nr[0] == hints.size(): wijst.call()
	var tik := func(wat: String) -> void: if wat == "ballon": zeg.call()
	var kijkt := [null]                                      # deze functie zelf: ging het kind weg terwijl er nog iets vloog, dan komt `schrijf` nooit terug, en ruimt ze zichzelf op
	var stil := func() -> void:
		if not is_instance_valid(r):
			(Engine.get_main_loop() as SceneTree).process_frame.disconnect(kijkt[0])
			return
		if r.gestopt or r.vlak == null or not is_instance_valid(r.vlak): return
		if r._spreekt == "" and r._laatste in hints: r._laatste = vraag
		if nr[1] != r.vlak.teken:                            # een nieuwe letter: dan mag ze het weer zeggen
			nr[0] = 0
			nr[1] = r.vlak.teken
		if nr[0] < hints.size() and r.vlak.stilte() > STIL_S[nr[0]]: zeg.call()
	var paneel := r.paneel
	var boom := r.get_tree()
	kijkt[0] = stil
	paneel.getikt.connect(tik)
	boom.process_frame.connect(stil)
	var uit: Variant = await schrijf.call()
	if boom.process_frame.is_connected(stil): boom.process_frame.disconnect(stil)
	if is_instance_valid(paneel): paneel.getikt.disconnect(tik)
	return uit

func _wijs_het_speldje() -> void: r.paneel.hup("speld/" + str(r._wacht["wat"]))

## Hier kan het kind op tikken: het kleine bord schommelt aan zijn touwen.
func _bord_wiebelt() -> void:
	var b := r.bord
	if Hoofd.rust or b == null or not is_instance_valid(b): return
	var t := b.create_tween()
	for h: float in [0.07, -0.06, 0.04, -0.02, 0.0]: t.tween_property(b, "rotation", h, 0.14).set_trans(Tween.TRANS_SINE)

static func _goud_op(woord: String, zonder: Array = [], stand := "dof") -> Array: return range(Woorden.woord(woord)["letters"].size()).map(func(i: int) -> String: return stand if i in zonder else "goud")

# ------------------------------------------------------------------ 1: een tafel vol brood, en het blad van Baba

func _thee() -> void:
	await r.pauze(0.6)
	r.hoor("korst_kraakt", -8.0)
	_kijk(Vector2(200, 200))
	await r.zeg("een_tafel_vol_brood")
	if r.gestopt: return
	r.zet("baba", "kade/poort5", {"plaat": "baba@kopjes"})
	r.hoor("glazen", -8.0)
	var komt := [false]
	var loopt := func() -> void:
		await r.loopt("baba", "baba5")
		komt[0] = true
	loopt.call()
	await r.pauze(0.7)
	await r.zeg("baba_ik_draag_de_thee")
	await r.tot(func() -> bool: return komt[0], 8.0)
	if r.gestopt: return
	_doe("baba", "geeft", 500)
	Kadenacht5.blad(r, "kopjes")
	r.zet("baba", "", {"plaat": "baba@kopjes", "houding": "leeg"})
	r.praten.laatste["baba"] = "baba_ik_draag_de_thee"
	_bord_op_het_blad()
	await r.pauze(0.3)
	r.kijk_naar("blad5")
	r.zeg("baba_je_blad_is_een_bord")                        # het kind mag al tikken

## De letters staan er al op, maar je ziet ze pas als Baba het omdraait.
func _bord_op_het_blad() -> void:
	r.opschrift("blad", BLAD, "alles" if r.is_af("blad") else [1, 2, 3, 4])
	Kadenacht5._letters(r, "blad", r.is_af("blad"))

func _blad() -> void:
	Kadenacht5.blad(r, "bord")
	r.kijk_naar_ons()
	await r.pauze(0.5)
	await _zeg("baba_ik_had_niets_anders")
	if r.gestopt: return
	r.toon_bord(BLAD, _goud_op(BLAD, [0]))
	r.bord.stap_uit(0)                                       # hij hangt er los: de slurf van Nabil. Zo schrijft het kind hem
	await r.pauze(0.4)
	await r.bord_klein(true)
	if r.gestopt: return
	var u: Variant = await _met_hints(["hint_op_je_tas", "hint_tik_op_de_letter"], "slurf_schrijf_hem_maar", _wijs_het_speldje, r.schrijf.bind("faa", "los", "pijlen", ["slurf_schrijf_hem_maar"]))
	if u == null or (u as Dictionary).is_empty() or r.gestopt: return
	r.hoor("letter_faa")
	await r.zeg("roep_zijn_naam")
	await r.meeroepen("faa")
	if r.gestopt or not is_instance_valid(r.bord): return
	r.bord.stap_in()                                         # hij trekt zijn slurf in
	r._deed[BLAD] = true
	await r.spring_in_het_bord(0)
	if r.gestopt or not is_instance_valid(r.bord): return
	await r.zeg_woord()
	await r.zeg("findjaan_dat_is_een_kopje")
	if r.gestopt: return
	r.sluit_bord()
	Kadenacht5.blad(r, "licht")
	r.wakker("blad")
	r.hoor("lantaarn")
	r.af("blad")
	_leg_grapjes()
	await r.pauze(0.3)

## Baba houdt je een kopje voor, en jij drinkt mee.
func _kopje() -> void:
	await r.groet("baba", "jaa_salaam")
	if r.gestopt: return
	r.grapjes["blad5"] = func() -> void: r.wachten.getikt("dier", "baba")      # zolang Baba een kopje voorhoudt is een tik op het blad ook goed
	if not await r.lok("dier:baba", _kopje_dampt): return
	r.hoor("slok")
	_doe("speler", "blij", 900)
	await r.pauze(0.9)
	if r.gestopt: return
	r.af("kopje")
	_leg_grapjes()

func _kopje_dampt() -> void:
	if _dier("baba") == null: return
	_doe("baba", "geeft", 700)
	r.hoor("glazen", -10.0)
	for i in 3: r.wereld.deeltjes().glans((_dier("baba").vlak().get_center() + Vector2(randf_range(-12.0, 12.0), randf_range(-14.0, 0.0))).round(), i * 0.15)

# ------------------------------------------------------------------ 2: de naam van de stad

func _nabil() -> void:
	r.weg("bakker")
	r.weg("baba")
	r.hoor("hoeven", -10.0)
	r.zet("nabil", "kade/poort5", {"plaat": "nabil@lantaarn"})
	r.samen([_gaan_naar.bind("speler5_bord", "maatje5_bord")])
	await r.loopt("nabil", "nabil5_bord")
	if r.gestopt: return
	r.houding("nabil", "hoog")
	r.hoor("lantaarn")
	_kijk(_punt(r.kade["borden"]["stad"]["midden"]))
	await r.pauze(0.4)
	await r.zeg(["weet_je_nog_de_eerste_dag", "toen_zei_ik_later"])
	await r.pauze(1.4)                                       # even is het stil
	if r.gestopt: return
	r.kijk_naar("stadsbord")
	r.zeg("nu_is_het_later")                                 # het kind mag al tikken

## Het grote bord komt naar je toe, groter dan er ooit een was. Dan gaat het even terug, en gloeit er iets in je tas.
func _bord() -> void:
	r.hoor("klop", -6.0)
	r.zoom("stad")
	await r.pauze(0.7)
	if r.gestopt: return
	r.toon_bord(STAD, _goud_op(STAD, [4], "gat"))
	await r.pauze(0.6)
	await r.zeg("hier_slaapt_er_een")
	await r.pauze(0.5)
	if r.gestopt: return
	r.sluit_bord()
	r.zeg("pak_de_gouden_verf")                              # het kind mag hem al pakken

func _goud() -> void:
	r.zoom("stad")
	await _doop_de_kwast(r.paneel.vakje("tas/goudverf"))
	if r.gestopt: return
	_lichtjes_van_de_toren()
	var klaar: Variant = await _met_hints(["hint_op_je_tas", "hint_tik_op_het_bord"], "hier_slaapt_er_een", _bord_wiebelt, r.schrijf_bord.bind(STAD, {"al": 4, "hulp": "pijlen", "verf": "goud"}))
	if klaar != true or r.gestopt: return
	r.af("goud")
	r.wakker("stad")
	await _lees_de_naam()

## Zijn twee lichtjes komen van de toren.
func _lichtjes_van_de_toren() -> void:
	if await r.tot(func() -> bool: return is_instance_valid(r.vlak), 8.0) and r.op_plek() and is_instance_valid(r.vlak): r.vlak.vandaan = r.wereld.get_global_transform() * r.wereld.op_scherm(_punt(r.kade["toren"]["top"]))

## Je kwast vliegt uit je tas, en gaat er even in: in de gouden verf, of in de pot op de grond (een punt op het scherm).
func _doop_de_kwast(waarin: Variant) -> void:
	var k := r.paneel.vakje("tas/kwast")
	if Hoofd.rust or k == null or waarin == null: return
	var b: Vector2 = waarin if waarin is Vector2 else (waarin as Control).get_global_rect().get_center() - Vector2(0, 26)
	var s := Sprite2D.new()
	s.texture = Platen.plaat("spul", "tas/kwast").tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2.ONE * PixelVak.PX
	r._boven.add_child(s)
	k.modulate.a = 0.0
	var a := k.get_global_rect().get_center()
	var top := Vector2((a.x + b.x) * 0.5, minf(a.y, b.y) - 60.0)
	r.hoor("zwiep")
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void: s.position = a.lerp(top, d).lerp(top.lerp(b, d), d), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	for i in 2:
		t.tween_property(s, "position", b + Vector2(0, 12), 0.16)
		t.tween_property(s, "position", b, 0.16)
	await r.pauze(0.62)
	r.hoor("blub")
	await r.pauze(0.66)
	if is_instance_valid(k): k.modulate.a = 1.0
	if is_instance_valid(s): s.queue_free()

## Het moment van deze nacht. Eerst is het stil, en iedereen kijkt naar jou. Dan leest het kind zelf hoe de stad heet. Kwam het hier terug in het spel, dan hangt het bord er weer.
func _lees_de_naam() -> void:
	if r.bord == null or not is_instance_valid(r.bord):
		r.toon_bord(STAD, _goud_op(STAD))
		r._deed[STAD] = true
		await r.pauze(0.5)
		if r.gestopt: return
	r.stap("naam_lezen")
	r.paneel.stil()
	await r.pauze(1.3)                                       # de tafel is stil
	await r.zeg("niemand_zei_het_ooit_hardop")
	if await r.lees(STAD, false) == "" or r.gestopt: return
	await r.pauze(0.5)
	if r.gestopt: return
	r.sluit_bord()
	r.zoom("")
	await _de_stad_gaat_aan()
	if r.gestopt: return
	r.houding("nabil", "")
	await _zeg(["nabil_ik_woon_hier_al_zo_lang", "nabil_nu_weet_ik_waar"])
	if r.gestopt: return
	r.zet("baba", "kade/baba5")
	_kijk_naar("baba")
	await r.pauze(0.4)
	await r.groet("baba", STAD)                              # heel zacht, en hij kijkt naar de toren
	if r.gestopt: return
	_kijk(_punt(r.kade["toren"]["raam"]))
	r.af("naam")
	_leg_grapjes()

## Het gouden licht loopt van het bord de muur op en over alle daken, tot boven op de berg. Een tik op de stad laat er nog een paar vonken opspringen: het is van het kind.
func _de_stad_gaat_aan() -> void:
	r.stap("stad_van_goud")
	r.paneel.stil()
	if not r.op_plek(): return
	r.beeld("stadsbord", "stadsbord#licht")
	var s: Control = await Stadgoud.open(r)
	if r.gestopt: return
	_gaan_naar("speler5_bord", "maatje5_bord")               # na de tik op het bord stond jouw dier achter Nabil
	var vonken := Vonken.new()
	vonken.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r._boven.add_child(vonken)
	r._boven.move_child(vonken, 0)
	var hij := [vonken]                                      # in een rij: gaat het kind weg, dan zijn ze er al niet meer
	var weg := func() -> void: if is_instance_valid(hij[0]): hij[0].queue_free()
	await s.goud(5.0)
	if not r.gestopt: await r.echo("woord_" + STAD)          # en de berg zegt het na
	if r.gestopt or not is_instance_valid(s): return weg.call()
	_vuurtoren_van_licht(hij[0])
	await r.zeg(["manaara_een_vuurtoren", "zo_heet_deze_stad"])
	weg.call()
	if is_instance_valid(s) and not r.gestopt: await s.dicht()

func _vuurtoren_van_licht(waarin: Variant) -> void:
	if not is_instance_valid(waarin): return
	var q := Platen.plaat("licht", "vuurtoren")
	if q == null: return
	var t := TextureRect.new()
	t.texture = q.tex
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.size = q.maat() * PixelVak.PX                          # in de lucht, tussen de echte toren en de berg
	t.position = Vector2(r.wereld.size.x * 0.48 - t.size.x * 0.5, r.wereld.veilig().position.y + 6.0).round()
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	waarin.add_child(t)
	r.hoor("ster")
	if Hoofd.rust: return
	t.modulate.a = 0.0
	t.create_tween().tween_property(t, "modulate:a", 1.0, 0.5)

func _de_lamp_is_uit() -> void:
	_kijk(_punt(r.kade["toren"]["top"]))
	r.zoom("toren")
	await r.pauze(1.0)
	await r.zeg("en_de_lamp_is_uit")
	await r.pauze(0.4)
	r.zoom("")

# ------------------------------------------------------------------ 3: de lucht

func _lucht() -> void:
	if _dier("nabil") != null or _dier("baba") != null:      # nu kijkt iedereen naar zee: Nabil gaat uit het licht, en Baba blijft bij de tafel
		r.weg("nabil")
		r.weg("baba")
	_gaan_naar("speler5", "maatje5")
	while not r.gestopt:
		var over := LETTERS.filter(func(l: String) -> bool: return not _is_thuis(l))
		if over.is_empty(): break
		r.stap("lucht_" + over[0])
		await r.roep._zoom_klaar()
		_kijk(LUCHT)
		var zinnen: Array = (["op_zee_nog_donker"] if over.size() == LETTERS.size() else []) + [VRAAG[over[0]]]      # het kind mag al beginnen terwijl Stip het vertelt
		var wie: Variant = await _met_hints(["hint_op_je_tas", "hint_tik_op_de_letter"], VRAAG[over[0]], _wijs_het_speldje, r.schrijf_een_van.bind(over, "hoofd", "lucht", zinnen, [], ["op_zee_nog_donker"]))
		if wie == null or not wie in over: continue          # gestopt; of iets haalde de lucht weg, en dan vraagt Stip het gewoon nog eens
		r.af("lucht_" + str(wie))
		await _komt_thuis(str(wie))
	if r.gestopt: return
	r.wereld.kijk_omhoog(false)
	_kijk(ZEE)
	await r.samen([r.zeg.bind("twintig_bootjes_binnen"), _ze_wippen])
	r.kijk_naar_ons()

## De letter is goud: hij valt uiteen, en gaat in de stad overal aan. Het kind roept hem, en zijn bootje vaart de haven in, elk op zijn eigen manier.
func _komt_thuis(l: String) -> void:
	r.kijk_naar_ons()
	_juich()
	await r.strooi(r.kade["nacht5"]["stad"][l])
	r.sluit_vlak()
	if r.gestopt: return
	Kadenacht5.gaat_aan(r, l)
	_kijk(ZEE)
	await r.samen([Kadenacht5.draait_bij.bind(r, l, 2.2), r.meeroepen.bind(l)])
	if r.gestopt: return
	_onderweg(l)
	await Kadenacht5.vaart_binnen(r, l)
	r.kijk_naar_ons()

## Vier keer hetzelfde verveelt: Chaa slingert snurkend zijn eigen neus achterna, Djiem luidt bij elke golf, over Dhaal springt Dana met de gouden bal, en Faa blaast in zijn eigen zeil.
func _onderweg(l: String) -> void:
	var b := Kadenacht5.boot(r, l)
	if b == null: return
	match l:
		"chaa": _schommelt(b, 0.10, 3, 1.1)
		"djiem": for i in 3:
			await r.pauze(0.75)
			if r.gestopt or not is_instance_valid(b): return
			if i > 0: r.hoor("belletje_klein", -4.0)
			_schommelt(b, 0.12, 1, 0.5)
		"dhaal":
			await r.pauze(0.9)
			if r.gestopt or not is_instance_valid(b): return
			await _dana("bal", b.position + Vector2(-4, 6), 16.0)
		"faa": for i in 3:
			if r.gestopt or not is_instance_valid(b): return
			r.wereld.deeltjes().strooi("stof", b.position + Vector2(12, -14), 4, 6.0)
			await r.pauze(0.55)

func _schommelt(b: Bootje, ver: float, keer: int, s: float) -> void:
	if Hoofd.rust or not is_instance_valid(b): return
	var t := b.create_tween().set_trans(Tween.TRANS_SINE)
	for i in keer:
		t.tween_property(b, "rotation", ver, s * 0.25)
		t.tween_property(b, "rotation", -ver, s * 0.5)
	t.tween_property(b, "rotation", 0.0, s * 0.25)

const DANA_S := 0.14
## Dana springt een boog, van rechts naar links, met iets op haar neus: "bal", "pak" of "ver" (het pakje, verder weg). `px` = midden onder de boog, `hoog` = zoveel hoger dan gewoon.
func _dana(mee: String, px: Vector2, hoog := 0.0) -> void:
	if not r.op_plek(): return
	var s := Sprite2D.new()
	s.centered = false
	s.position = px.round()
	s.z_index = 4000
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.wereld.toneel().add_child(s)
	r.hoor("plonsje", -4.0)
	for i: int in range(6) if not Hoofd.rust else [2]:
		if not is_instance_valid(s): return
		var q := Platen.ding(PLEK, "dana5#%s%d" % [mee, i])
		s.texture = q.tex
		s.offset = q.schuif - Vector2(0, roundf(hoog * [0.0, 0.5, 1.0, 1.0, 0.3, 0.0][i]))
		await r.pauze(DANA_S)
	if is_instance_valid(s): s.queue_free()

## De vier van nu wippen op, van waar je begint met lezen, elk met zijn eigen toon.
func _ze_wippen() -> void:
	var rij := LETTERS.duplicate()
	rij.sort_custom(func(a: String, b: String) -> bool: return Kadenacht5.PLAATS[a] < Kadenacht5.PLAATS[b])
	await r.pauze(0.4)
	for l: String in rij:
		if r.gestopt: return
		var b := Kadenacht5.boot(r, l)
		if b != null: b.hop()
		r.hoor("letter_" + l, -4.0)
		await r.pauze(0.36)

# ------------------------------------------------------------------ 4: een cadeau

func _pakje() -> void:
	r.zoom("")
	Kadenacht5.blad(r, "")
	r.zet("bakker", "kade/bakker5_pakje", {"plaat": "bakker@vlag"})
	r.zet("baba", "kade/baba5")
	_gaan_naar("speler5_pot", "maatje5_pot")
	await r.pauze(0.3)
	_doe("bakker", "zet", 700)
	Kadenacht5.pakje(r)
	if r.op_plek(): r.wereld.deeltjes().strooi("ster", BIJ_DE_TAFEL - Vector2(0, 20), 8, 16.0)
	await _zeg(["bakker_van_ons_allemaal", "bakker_dat_mag_jij_kiezen"])
	if r.gestopt: return
	for k in POTTEN: await _zet_pot_neer(k)
	if r.gestopt: return
	r.kijk_naar_ons()
	r.zeg("baba_eerst_een_bord")                             # het kind mag al tikken

func _pot(k: String) -> String: return "verfpot5_" + k

## Met een boogje uit Baba's poten.
func _zet_pot_neer(k: String) -> void:
	if r.gestopt: return
	r.beeld(_pot(k), _pot(k))
	var b := _dier("baba")
	if b != null and not Hoofd.rust:
		var d: Dictionary = r.wereld.ding(_pot(k))
		b.doe("wijs", 400)
		var van: Vector2 = b.voet() - Vector2(0, 14) - d["px"]
		var t := r.wereld.create_tween()
		t.tween_method(func(q: float) -> void: r.wereld.schuif_op(d, van * (1.0 - q) - Vector2(0, sin(q * PI) * 20.0)), 0.0, 1.0, 0.35)
		await r.pauze(0.35)
	r.hoor("klop")
	await r.pauze(0.08)

func _verf() -> void:
	var koos := r.wachten._op.trim_prefix("verfpot5_")
	if not koos in POTTEN: koos = POTTEN[2]
	r.hoor("plop")
	for k in POTTEN: if k != koos:
		if r.op_plek(): r.wereld.deeltjes().strooi("stof", r.wereld.ding(_pot(k))["px"], 6, 10.0)
		r.beeld(_pot(k), "niets")
	await r.pauze(0.2)

## De pot die er nog staat is de kleur die het kind koos.
func _kleur() -> String:
	for k in POTTEN: if str(r.reis.beelden.get("kade/" + _pot(k), [""])[0]) == _pot(k): return k
	return POTTEN[2]

func _cadeau() -> void:
	var kleur := _kleur()
	if r.op_plek():
		_kijk(r.wereld.ding(_pot(kleur))["px"])
		await _doop_de_kwast(r.wereld.op_scherm(r.wereld.ding(_pot(kleur))["px"] - Vector2(-6, 34)))
	if r.gestopt: return
	r.toon_bord(CADEAU, ["weg", "weg", "weg", "weg"])
	r.bord.toon_plaatje("pakje")
	await r.pauze(0.4)
	await r.fluister(CADEAU)
	if r.gestopt: return
	var klaar: Variant = await _met_hints(["hint_het_bord_weet_het", "hint_tik_op_het_bord"], "hint_tik_op_het_bord", _bord_wiebelt, r.schrijf_bord.bind(CADEAU,
		{"hulp": ["hoofd", "pijlen", "hoofd", "pijlen"], "kwast": kleur, "eigen": "cadeau", "plaatje": "pakje", "zinnen": [[], ["daal_geen_hand"], [], []]}))
	if klaar != true or r.gestopt: return
	r.stap("cadeau_lezen")
	if await r.lees(CADEAU, false) == "" or r.gestopt: return
	await r.zeg("hadieja_dat_is_een_cadeau")
	if r.gestopt: return
	r.af("cadeau")                                           # het is af en gelezen: wie nu weggaat ziet het straks aan de tafel hangen
	await _hang_het_op(kleur)
	_leg_grapjes()

## Het grote bord wordt klein, en gaat naar zijn plek bij het pakje.
func _hang_het_op(kleur: String) -> void:
	if not r.op_plek(): return
	var hier: Dictionary = r.kade["borden"]["pakje"]
	var b := r.bord
	r.bord = null                                            # Stip en haar plank gaan weg, en het bord blijft nog even van ons
	r.sluit_bord()
	r.beeld(_pot(kleur), "niets")
	if is_instance_valid(b) and not Hoofd.rust:
		b.tikbaar = false
		var klein: float = (float(hier["breed"]) + 6.0) * r.wereld.maat() / b.size.x
		var t := b.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		t.tween_property(b, "scale", Vector2(klein, klein), 0.7)
		t.tween_property(b, "position", r.wereld.op_scherm(_punt(hier["midden"])) - Vector2(b.size.x * 0.5, b.size.y * klein * 0.5), 0.7)
		await r.pauze(0.7)
	if is_instance_valid(b): b.queue_free()
	if not r.op_plek(): return
	r.eigen_bord("cadeau", "pakje")
	r.hoor("klop")
	r.wereld.deeltjes().strooi("ster", _punt(hier["midden"]), 10, 20.0)
	await r.pauze(0.3)

func _voor_wie() -> void:
	await _zeg("bakker_voor_wie_is_het")
	if r.gestopt: return
	r.weg("bakker")
	r.weg("baba")
	_gaan_naar("speler5_wie", "maatje5_wie")                 # tussen die twee in: dan staat er niemand voor een ander
	r.zet("rana", "kade/rana5")
	r.zet("nabil", "kade/nabil5")
	Kadenacht5.lantaarns(r)
	if r.op_plek(): r.wereld.deeltjes().strooi("ster", _punt(r.kade["toren"]["raam"]) if r.kade["toren"].has("raam") else Vector2(27, 95), 6, 8.0)
	r.grapjes = {"rana": func() -> void: r.wachten.getikt("tik", "wielamp5_rana"), "nabil": func() -> void: r.wachten.getikt("tik", "wielamp5_nabil")}      # wie op Rana zelf tikt bedoelt haar lantaarn
	for d: String in ["pakje5", "pakjebord5", "tafel5", "vlag5", "karretje5"]: r.grapjes[d] = _wijst_naar_een_lantaarn
	var wie: String = await r.voor_wie(VOOR, {"hints": ["hint_kijk_naar_de_lantaarns", "hint_er_branden_er_drie"], "vraag": "bakker_voor_wie_is_het"})
	if wie == "" or r.gestopt: return
	for w: String in ["rana", "nabil"]: if w != wie:
		r.weg(w)
		r.beeld("wielamp5_" + w, "niets")
	r.kijk_naar_ons()
	match wie:
		"rana": await _voor_rana()
		"nabil": await _voor_nabil()
		_: await _voor_de_toren()
	if r.gestopt: return
	await r.pauze(0.6)
	for w: String in ["rana", "nabil"]: r.weg(w)
	Kadenacht5.lantaarns(r, false)
	Kadenacht5.pakje(r, "weg")                               # het bordje blijft hier, aan de tafel
	r.af("wie")
	_leg_grapjes()

## Een tik ergens anders wijst naar een van de drie: zijn lantaarn wipt op.
var _wees := 0
func _wijst_naar_een_lantaarn() -> void:
	if not _kan_nu(): return
	_wees += 1
	r.hoor("lampion_wip")
	match _wees % 3:
		0: r.wereld.deeltjes().strooi("ster", Vector2(27, 95), 6, 8.0)
		1: r.toon("wielamp5_rana", [{"hop": 5}, {"hop": 2}])
		2: r.toon("wielamp5_nabil", [{"hop": 5}, {"hop": 2}])

## Rana springt boven op de tafel, en maakt het open met haar tanden.
func _voor_rana() -> void:
	r.beeld("wielamp5_rana", "niets")
	_gaan_naar("speler5", "maatje5")                         # het kind liep naar de lantaarn: niemand staat voor het bordje, en Rana heeft de tafel voor zich alleen
	var m := _dier("rana")
	var op := BIJ_DE_TAFEL + Vector2(-26, -10)
	if m != null:
		r.hoor("boing", -6.0)
		var van: Vector2 = m.voet()
		var z: int = r.wereld.ding("pakje5")["s"].z_index + 1
		if not Hoofd.rust:
			var t := m.create_tween()
			t.tween_method(func(q: float) -> void: m.zit_op((van.lerp(op, q) - Vector2(0, sin(q * PI) * 30.0)).round(), "juich", 0, z), 0.0, 1.0, 0.5)
			await r.tot(func() -> bool: return not t.is_running(), 1.5)
		if r.gestopt or not is_instance_valid(m): return
		m.zit_op(op, "", 0, z)
	for i in 3:
		r.hoor("papier" if i % 2 == 0 else "korst_kraakt", -4.0)
		r.toon("pakje5", [{"schud": 1}])
		await r.pauze(0.35)
	await _gaat_open()
	await r.zeg("rana_dan_deel_ik_het")

## Nabil pakt het heel netjes uit, en vouwt het papier op.
func _voor_nabil() -> void:
	r.beeld("wielamp5_nabil", "niets")
	r.loopt("nabil", "baba5")                                # naar de tafel
	_gaan_naar("speler5", "maatje5")                         # en jij en Stip maken plaats: links van hem, en niet voor het bordje
	await r.tot(func() -> bool: return _dier("nabil") == null or not _dier("nabil").loopt(), 5.0)
	if r.gestopt: return
	if _dier("nabil") != null: _dier("nabil").kijk_naar(BIJ_DE_TAFEL)
	for i in 3:
		r.hoor("papier", -6.0 - i * 3.0)
		_doe("nabil", "wijs", 400)
		await r.pauze(0.55)
	await _gaat_open()
	await r.zeg("nabil_er_staat_cadeau")

func _gaat_open() -> void:
	if r.gestopt: return
	Kadenacht5.pakje(r, "open")                              # djing: een klein gouden belletje
	r.wereld.deeltjes().strooi("ster", BIJ_DE_TAFEL - Vector2(0, 26), 12, 18.0)
	_juich(700)
	await r.pauze(1.0)

## Dana neemt het op haar neus, en zwemt. Heel ver weg gaat er een raam open.
func _voor_de_toren() -> void:
	r.stap("dana_zwemt")
	r.paneel.stil()
	Kadenacht5.lantaarns(r, false)
	_kijk(ZEE)
	await _pakje_springt(Vector2(244, 160))
	Kadenacht5.pakje(r, "weg")
	if r.gestopt: return
	r.hoor("dolfijn_kek", -6.0)
	await _dana("pak", Vector2(222, 150), 4.0)
	await _dana("pak", Vector2(176, 124), 4.0)
	_kijk(Vector2(40, 90))
	await r.pauze(0.35)
	await _dana("ver", Vector2(50, 106))
	if r.gestopt: return
	await Torenpoot.speel(r)
	if r.gestopt: return
	_juich()
	await r.zeg("hij_heeft_het_echt")

## Het pakje springt van de tafel, het water in.
func _pakje_springt(naar: Vector2) -> void:
	if Hoofd.rust or not r.op_plek(): return
	var d: Dictionary = r.wereld.ding("pakje5")
	r.hoor("zwiep")
	var t := r.wereld.create_tween()
	t.tween_method(func(q: float) -> void: r.wereld.schuif_op(d, ((naar - BIJ_DE_TAFEL) * q - Vector2(0, sin(q * PI) * 34.0)).round()), 0.0, 1.0, 0.55)
	await r.tot(func() -> bool: return not t.is_running(), 1.5)
	if r.op_plek(): r.wereld.schuif_op(d)

# ------------------------------------------------------------------ 5: een raam lager

func _donker() -> void:
	r.zoom("")
	r.kijk_naar_ons()
	r.zet("baba", "kade/baba5_zak")
	_gaan_naar("speler5", "maatje5")
	await Kadenacht5.lampjes(r, false)
	_ruim_de_broden_op()
	r.beeld("vlag5", "vlag5")
	if r.gestopt: return
	_leg_grapjes()
	_kijk(Vector2(27, 95))
	await r.pauze(0.6)
	r.zeg("kijk_eens_naar_dat_lichtje")                      # het kind mag al tikken

func _ruim_de_broden_op() -> void:
	for n: Variant in r.oven()._voor_het_raam: if is_instance_valid(n): n.queue_free()
	r.oven()._voor_het_raam.clear()

func _een_raam_lager() -> void:
	r.zoom("toren")
	await r.pauze(1.1)
	if r.gestopt: return
	await Kadenacht5.ramen(r)
	await r.pauze(0.5)
	await r.zeg("elke_nacht_een_raam_lager")
	if r.gestopt: return
	r.zoom("")
	r.beeld("toren5", "toren5#1")
	await r.pauze(0.6)
	await _zeg(["baba_dan_is_hij_er_nooit", "wij_gaan_naar_hem_toe"])
	if r.gestopt: return
	r.zeg("baba_over_zee_brr")
	await _gaan_naar("speler5_zak", "maatje5_zak")
	if r.gestopt: return
	_doe("baba", "wijs", 500)
	r.beeld("zakken5", "zakken5")                            # Baba gooit de zakken meel neer
	r.hoor("plof")
	r.hoor("meel_pof", -6.0)
	if r.op_plek(): for i in 3: r.wereld.deeltjes().strooi("stof", ZAKKEN + Vector2((i - 1) * 34, 4), 6, 14.0)
	r.toon("zakken5", [{"hop": 8}, {"hop": 3}])
	await r.pauze(0.4)

func _slapen() -> void:
	await r.tot(r._vrij, 5.0)
	if r.gestopt: return
	for id: String in ["speler", "maatje"]: _springt_erin(id)
	await r.pauze(0.7 if not Hoofd.rust else 0.0)
	if r.gestopt: return
	_liggen()
	r.hoor("meel_pof", -8.0)
	await r.pauze(0.7)
	var gloeit := func() -> void:                            # bij het laatste woord gloeit het vlaggetje op
		await r.pauze(1.5)
		if r.gestopt: return
		r.beeld("vlag5", "vlag5#licht")
		r.hoor("lantaarn", -8.0)
	gloeit.call()
	await r.zeg(WELTERUSTEN)
	await r.zeg("hoorde_je_dat_chajr")
	await r.pauze(0.5)
	await r.zeg("slaap_lekker_arnab")
	if r.gestopt: return
	r.hoor("snurk", -14.0)
	await r.pauze(0.8)

func _springt_erin(id: String) -> void:
	var m := _dier(id)
	if m == null or Hoofd.rust: return
	var van: Vector2 = m.voet()
	r.hoor("zwiep", -8.0)
	var t := m.create_tween()
	t.tween_method(func(q: float) -> void: m.zit_op((van.lerp(ZAKKEN, q) - Vector2(0, sin(q * PI) * 30.0)).round(), "juich", m.kijkt, m.z_index), 0.0, 1.0, 0.6)

## Jij en Stip liggen tussen de zakken: hun oren steken erboven uit.
func _liggen() -> void:
	for id: String in ["speler", "maatje"]: if _dier(id) != null: _dier(id).visible = false
	if r.reis.beelden.get("kade/zakken5", [""])[0] == "zakken5#slaapt0" and r.is_af("slapen"):
		_ademt()
		return
	r.beeld("zakken5", "zakken5#slaapt0")
	_ademt()

func _ademt() -> void:
	var w := r.wereld
	var nr := 0
	if Hoofd.rust: return
	while true:
		await w.get_tree().create_timer(1.1).timeout
		if not is_instance_valid(w) or not is_instance_valid(r) or r._uit or w != r.wereld: return
		nr = 1 - nr
		w.zet_beeld("zakken5", "zakken5#slaapt%d" % nr)

# ------------------------------------------------------------------ 6: het laatste beeld, zonder woorden

func _nacht() -> void:
	r.paneel.stil()
	r.weg("baba")
	r.zoom("")
	await r.pauze(1.0)
	if r.gestopt: return
	r.zoom("toren")
	await r.pauze(1.6)
	if r.gestopt: return
	r.hoor("lucifer", -10.0)
	Kadenacht5.slot(r)                                       # een tree lager, en in de muur glimt een zesde deur. Er klotst iets tegenaan
	r.beeld("zakken5", "zakken5#slaapt0")
	await r.pauze(1.6)
	if r.gestopt: return
	r.zoom("zeedeur")
	await r.pauze(1.2)
	r.hoor("deur_klotst")
	await r.pauze(2.0)
	if r.gestopt: return
	r.hoor("deur_klotst", -6.0)
	await r.pauze(1.4)
	r.zoom("")
	await r.pauze(1.4)

# ------------------------------------------------------------------ vonken op de gouden stad

## Ligt over de stad van goud: waar het kind tikt springen er vonken op, met een toon.
class Vonken extends Control:
	const LADDER := [0, 4, 7, 9, 12, 16]
	var _v: Array = []                 ## [punt, vaart, zolang al]
	var _nr := 0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		name = "vonken"
	func _gui_input(e: InputEvent) -> void:
		if not Scherm.is_tik(e): return
		accept_event()
		Geluid.toon("bord_aan", LADDER[_nr % LADDER.size()], -8.0)
		_nr += 1
		for i in 9: _v.append([e.position, Vector2.from_angle(i * TAU / 9.0 + _nr) * (40.0 + 25.0 * (i % 3)), 0.0])
	func _process(dt: float) -> void:
		if _v.is_empty(): return
		for q: Array in _v:
			q[0] += q[1] * dt
			q[1] += Vector2(0, 90) * dt
			q[2] += dt
		_v = _v.filter(func(q: Array) -> bool: return q[2] < 0.9)
		queue_redraw()
	func _draw() -> void:
		for q: Array in _v:
			var p: Vector2 = (q[0] / PixelVak.PX).round() * PixelVak.PX
			draw_rect(Rect2(p, Vector2.ONE * PixelVak.PX * 2.0), Color(1.0, 0.88, 0.5, 1.0 - q[2] / 0.9))

# ------------------------------------------------------------------ alvast klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier: Dictionary = Platen.punten(PLEK)
	var uit := Reis.vooruit([PLEK], ["bakker@vlag", "baba", "baba@kopjes", "nabil", "nabil@lantaarn", "rana"], true)
	uit.append_array(load("res://kern/regie/luiden.gd").klaar(["djiem"]))
	uit.append_array(load("res://kern/regie/strooien.gd").klaar())
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([STAD, "kwast:" + CADEAU]))
	for l in LETTERS:
		uit.append(func(bij: Control) -> void:               # zijn bootje, in de haven
			var b := Bootje.maak(l, hier["boot"])
			b.lading = "nacht"
			b.doek = false
			b.wakker = true
			bij.add_child(b))
		uit.append(func(bij: Control) -> void:               # en de lucht, zo groot als het beeld
			var bordwerk: GDScript = load("res://kern/regie/bordwerk.gd")
			var v := TekenVlak.new()
			v.stijl = "lucht"
			v.vlak = false
			v.regel = bordwerk.REGEL
			v.size = Vector2(bij.size.x, bij.size.y * 0.66)
			v.binnen = Rect2(Vector2.ZERO, v.size * Vector2(1.0, bordwerk.LUCHT))
			bij.add_child(v)
			v.vraag(l, "los", "hoofd"))
	for q: Array in [[BLAD, "goud"], [STAD, "goud"], [CADEAU, "weg"], ["chajr", "goud"]]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(q[0], Woorden.woord(q[0])["letters"].map(func(_l: Dictionary) -> String: return q[1])))
	for q: Array in [["licht", "kopje"], ["licht", "vuurtoren"], ["licht", "pakje"], ["figuren", "schildpad/poot_groot#0"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(q[0], q[1]).tex
		bij.add_child(t))
	for q: Array in [["dak", "torenraam"], [PLEK, "stadgoud#goud"], [PLEK, "dana5#bal2"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.ding(q[0], q[1]).tex
		bij.add_child(t))
	for namen: Array in [["glazen", "slok", "klop", "lantaarn", "korst_kraakt", "blub", "kwast_streek"], ["goud_loopt", "bord_aan", "lampion_wip", "lampion_uit", "ster"], ["taa_snurkt", "belletje_klein", "bootje_neuriet", "slurf_fff", "bootje_aan", "lichtjes_sliert", "plonsje"],
			["dolfijn_kek", "krabbelt", "papier", "plop", "boing", "zwiep"], ["meel_pof", "plof", "snurk", "lucifer", "deur_klotst", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
