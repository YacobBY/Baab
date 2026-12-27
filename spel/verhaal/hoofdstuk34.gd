# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 34, het vierde van verhaal 7. Puntje: de laatste letter. Wat er gebeurt staat in docs/VERHAAL-7.md (hoofdstukje 4); de nummers hieronder zijn die van de stappen daar.
## Het speelt op een plek met twee beelden (docs/BOUW.md, "De deur van de lamp"): de laatste trap in het donker, en de deur. Alles gaat na elkaar; na elke taak kan een kind stoppen.
## Let op: in _er_komt_niets blijft een lichtje uit. Dat is geen fout van het kind, en dat mag het geen tel denken. Er klinkt niets sips, het beeld gaat meteen omhoog, weg van zijn letter, en
## binnen twee tellen zegt Stip wat er is. En hier komt haar gouden stip een keer op een letter: nergens anders.

const DEUR := "lampdeur"
const DHAA := "dhaa_dik"
const DAAL := "daal"
const SAAD := "saad"
const DAAD := "daad"
const LIJN := "chatt"
const NAAR := "ilaa"
const LICHT := "daw"
const PUNTJE := "noeqta"
const EIGEN := "puntje"                ## zo heet het bordje dat het kind voor Stip schildert (EigenBord)
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const DE_TRAP := ["tik:treden", "tik:pijl", "tik:lijn", "tik:lijnbord", "tik:laatstetrap"]
const DE_DEUR := ["tik:lampdeur", "tik:lampbord", "tik:slak"]
const HET_HAAKJE := ["tik:haak_0", "tik:haak_1", "tik:haak_2"]
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder (INF = niet: daar komen de hints).
const LOKT := {"trap": [2.6, 7.0], "muur": [2.6, 6.0], "haakje": [2.4, 6.0], "aai": [3.0, 6.0], "deur": [4.0, INF]}
const RAND := 1.0                      ## kunstpixels: zo ver blijft een letter die stuitert onder de rand van het beeld
const STIL_S := 4.0                    ## s: zo lang mag het kind op het donkere puntje tikken voor Stip het zelf bedenkt
const KRIJT := Color("#F4F2FF")

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	Stipje.bordje_om = r.is_af("noeqta")                     # wie na het bordje wegging ziet haar meteen zo weer
	r.plekken = {DEUR: _deur}
	r.sluit("trapgat", "daar_waren_we_al" if not Zinnen.van("daar_waren_we_al").is_empty() else [])
	if r.van_voren(): r.zet("baba", DEUR + "/baba_trap", {"plaat": "baba@wachter"})
	r.laat_praten("wachter", _op_de_rug)
	await r.begin(DEUR, {"staplek": "speler_trap"} if not r.is_af("trap") else {})
	await r.taken([
		r.taak("donker", DEUR, "vanzelf", _donker),
		r.taak("lijn", DEUR, "vanzelf", _lijn).na("donker"),
		r.taak("pijl", DEUR, "vanzelf", _pijl).na("lijn"),
		r.taak("trap", DEUR, DE_TRAP, _trap, ["hint_omhoog", "hint_bij_de_trap"]).na("pijl").zegt("ilaa_dat_is_naar").anders_vanzelf(),
		r.taak("boven", DEUR, "vanzelf", _boven).na("trap"),
		r.taak("muur", DEUR, "tik:krijtmuur", _muur, ["hint_langs_de_muur"]).na("boven").anders_vanzelf(),
		r.taak("briefje", DEUR, "tas:briefje", _briefje, ["hint_op_je_tas", "hint_daar_gloeit_iets"]).na("muur").gloeit().anders_vanzelf(),
		r.taak("haken", DEUR, "vanzelf", _haken).na("briefje"),
		r.taak("haakje", DEUR, HET_HAAKJE, _haakje, ["hint_bij_het_haakje"]).na("haken").anders_vanzelf(),
		r.taak("aai", DEUR, "dier:maatje", _aai).na("haakje").anders_vanzelf(),
		r.taak("wie", DEUR, "vanzelf", _wie_ben_jij).na("aai"),
		r.taak("noeqta", DEUR, "vanzelf", _noeqta).na("wie"),
		r.taak("deur", DEUR, DE_DEUR, _de_deur, ["hint_kijk_bij_sabir", "hint_de_grote_gele_deur"]).na("noeqta").zegt("dicht_er_mist_een_letter"),
		r.taak("daad", DEUR, "vanzelf", _daad).na("deur"),
		r.taak("goud", DEUR, "vanzelf", _goud).na("daad"),
	])
	await r.slot()

# ------------------------------------------------------------------ de plek: wat er klaarligt als het kind binnenkomt

func _deur() -> void:
	Lampdeur.zet(r, "deur" if r.is_af("trap") else "trap")
	if Lampdeur.waar(r) == "trap":
		if r.is_af("donker"): r.opschrift("lijn", LIJN, "alles" if r.is_af("lijn") else [0])      # in het donker hangen er nog geen letters: die zie je pas als Zafir er is
		if r.is_af("lijn"): r.opschrift("pijl", NAAR, "alles")
	else:
		if not r.reis.dieren.has("wachter"):                 # jullie zijn net boven: hij is van Baba's rug af
			r.zet("baba", DEUR + "/baba", {"plaat": "baba"})
			r.zet("wachter", DEUR + "/wachter", {"plaat": "wachter@bril"})
		r.laat_praten("wachter")
		r.opschrift("lamp", LICHT, [1, 2])
		if not r.is_af("boven") and not Hoofd.rust and Krijtmuur.hier(r) != null: Krijtmuur.hier(r).tot = 0
		if r.is_af("haakje"): for q: Array in [[0, "arnab"], [1, "qitt"]]: r.opschrift("haak_%d" % q[0], q[1], "alles")
	_leg_grapjes()
	_lokt()

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {}
	if Lampdeur.waar(r) == "trap":
		if r.is_af("lijn"): for d: String in ["lijn", "lijnbord"]: r.grapjes[d] = _lijn_leest
		if r.is_af("pijl"): r.grapjes["pijl"] = r.lees_bord.bind(NAAR)
		return
	r.grapjes["krijtmuur"] = _brokkelt
	r.grapjes["baba"] = _doe.bind("baba", "blij", 900)       # «Een lijn!» was van beneden
	r.grapjes["lampdeur"] = ["dicht_er_mist_een_letter"]      # de bonk doet de plek zelf
	r.grapjes["lampbord"] = _bord_bromt
	if r.is_af("haakje"):
		r.grapjes["haak_0"] = r.lees_bord.bind("arnab")
		r.grapjes["haak_1"] = r.lees_bord.bind("qitt")
	if r.is_af("noeqta"): r.grapjes["haak_2"] = r.lees_bord.bind(PUNTJE)      # daar had het kunnen hangen

# ------------------------------------------------------------------ waar je op kunt tikken

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w
## Speelde dit stuk net nog? Anders komt het kind hier terug in het spel, en dan hoort het eerst waar het verhaal was.
func _net(stuk: String) -> bool: return stuk in r.stappen
## Kan er nu iets leuks tussendoor? Alleen als het verhaal op het kind wacht en niemand praat.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu and r.wachten._raak == null

func _lijn_leest() -> void:
	r.hoor("lijn_glim")
	await r.lees_bord(LIJN)

func _bord_bromt() -> void:
	r.brom()
	r.tussendoor(["dicht_er_mist_een_letter"])

## Een woord valt van de muur, en de wachter schrijft het er weer bij.
func _brokkelt() -> void:
	r._zei_bij.erase("krijtmuur")
	if _dier("wachter") != null and _dier("wachter").houding == "": _doe("wachter", "krijt", 1500)
	await Lampdeur.brokkelt(r)

# ------------------------------------------------------------------ lokken: er gebeurt iets waar je op wilt tikken

## Op welke taak het verhaal nu wacht ("" = op geen). Zolang het wacht is `_stap` nog de vorige.
func _wacht_op() -> String: return r.wachten._hoofd.naam if r.op_plek() and r.wachten.wacht_nu and r.wachten._hoofd != null else ""

func _lokt() -> void:
	var w := r.wereld
	var tel := 0.0
	while true:
		await r.get_tree().process_frame
		if not _hier(w): return
		var q: Array = LOKT.get(_wacht_op(), [])
		if q.is_empty() or not _kan_nu() or Hoofd.nu.blad() != null:
			tel = 0.0
			continue
		if r._stil > q[1]:
			r.wachten.dan_maar_vanzelf()
			continue
		tel += r.get_process_delta_time()
		if tel < q[0]: continue
		tel = 0.0
		match _wacht_op():
			"trap": _treden_glimmen()
			"muur": _brokkelt()
			"haakje": _haakje_zwaait()
			"aai": _doe("maatje", "sip", 1600)
			"deur": r.grapje("slak")

func _treden_glimmen() -> void:
	r.hoor("lijn_glim", -6.0)
	r.wereld.gloei(["pijl"])
	r.wereld.zet_beeld("treden", "treden#licht")
	await r.pauze(0.7)
	if r.op_plek() and Lampdeur.waar(r) == "trap": r.wereld.zet_beeld("treden", "treden")

func _haakje_zwaait() -> void:
	r.hoor("haak_tik", -4.0)
	r.wereld.gloei(["haak_0"])
	for i in 4: r.wereld.deeltjes().glans((r.wereld.vlak_van("haak_0").get_center() + Vector2(randf_range(-10.0, 10.0), randf_range(-10.0, 8.0))).round(), i * 0.12)

# ------------------------------------------------------------------ hulpjes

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

## De wachter zit op de rug van Baba. Dan is hij geen dier van de plek, en beweegt zijn mond daar.
func _op_de_rug(ja: bool) -> void:
	var b := _dier("baba")
	if b == null or not b.heeft("wachter_praat"): return
	b.houding = "wachter_praat" if ja else ""

func _wachter(houding: String) -> void: if _dier("wachter") != null: r.houding("wachter", houding)

## Jij en Stip gaan weer op jullie eigen plek staan: na een tik staan jullie soms ergens anders. Niemand wacht erop.
func _op_je_plek() -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null: r.loop(id, id)

## De letter met ogen staat van dichtbij vlak onder de rand van het beeld: dan stuitert hij minder hoog.
func _ruimte_boven() -> void:
	if not r.op_plek() or r.figuur == null or not is_instance_valid(r.figuur): return
	var rand: float = r.wereld.van_scherm(Vector2(0.0, Hoofd.randen[1])).y
	r.figuur.vrij_boven = maxf(0.0, (r.figuur.position.y + r.figuur.ruimte().position.y * r.figuur.scale.y - rand - RAND) / r.figuur.scale.y)

# ------------------------------------------------------------------ 1: de laatste trap

## Eerst wat er al is: Zaa. Schrijf hem, en Zafir komt met zijn lichtje. Pas dan zie je dat er een bord hangt.
func _donker() -> void:
	r.kijk_naar_ons()
	await r.pauze(0.6)
	await r.zeg("zafir_geeft_licht")
	if r.gestopt: return
	if (await r.schrijf(DHAA, "los", "pijlen", ["schrijf_dhaa_dik_dan_komt_hij"])).is_empty(): return
	r.hoor("letter_" + DHAA)
	await r.klank("naam_" + DHAA)                            # Stip zei net «Stip!» bij zijn lichtje. Hoor je nu eerst zijn naam, dan gaat «Roep zijn naam!» niet over haar
	await r.zeg("roep_zijn_naam")                            # dan komt hij
	await r.meeroepen(DHAA)
	if r.gestopt: return
	r.sluit_vlak()
	await Lampdeur.zafir(r)
	if r.gestopt: return
	r.opschrift("lijn", LIJN, [0])
	for id: String in ["speler", "maatje"]: _doe(id, "blij", 900)
	await r.pauze(0.4)

func _lijn() -> void:
	r.kijk_naar("lijnbord")
	await r.zeg("wachter_er_loopt_iets_mee")
	if r.gestopt: return
	r.zoom("lijn")
	if not await r.schrijf_bord(LIJN, {"wie": ["er", "kind"], "hulp": "hoofd"}): return
	if await r.lees(LIJN, false) == "": return
	await r.zeg("chatt_dat_is_een_lijn")
	if r.gestopt: return
	r.sluit_bord()
	r.zoom("")
	r.wakker("lijn")
	r.hoor("lantaarn")
	await r.pauze(0.3)
	await Lampdeur.lijn_brandt(r)                            # naast jouw hand begint hij, en hij loopt met de trap mee omhoog
	if r.gestopt: return
	await r.zeg("baba_zo_durf_ik_wel")
	if r.gestopt: return
	Lampdeur.pijl_gloeit(r)
	r.opschrift("pijl", NAAR, "alles")

func _pijl() -> void:
	r.zoom("")
	r.kijk_naar("pijl")
	await r.pauze(0.3)
	if r.gestopt: return
	r.toon_bord(NAAR, ["goud", "goud", "goud"])
	await r.pauze(0.4)
	await r.zeg("nu_jij")
	if await r.lees(NAAR, false) == "": return
	await r.zeg("vogeltje_onder_alif")
	if r.gestopt: return
	r.sluit_bord()
	r.af("pijl")
	_leg_grapjes()
	r.kijk_naar("treden")
	r.zeg("ilaa_dat_is_naar")                                # het kind mag al tikken

func _trap() -> void:
	await Lampdeur.naar_boven(r)                             # wie waar staat zegt _deur, als het doek dicht is

# ------------------------------------------------------------------ 2: de deur

## De gele streep komt boven, en daar wordt hij vanzelf letters.
func _boven() -> void:
	var m := Krijtmuur.hier(r)
	if m != null and _net("trap"):
		r.hoor("lijn_loopt")
		await m.verschijn(1.7)
	if Krijtmuur.hier(r) != null: Krijtmuur.hier(r).tot = 999
	if r.gestopt: return
	await _zeg("wachter_de_deur_van_de_lamp")
	r.kijk_naar("lampbord")
	await r.zeg(["wachter_een_letter_ging_eraf", "wachter_de_lamp_ging_uit"])
	if r.gestopt: return
	r.kijk_naar("krijtmuur")
	_brokkelt()

func _muur() -> void:
	_op_je_plek()
	r.zoom("muur")
	r.kijk_naar("krijtmuur")
	await Lampdeur.rijen(r)
	if r.gestopt: return
	await r.zeg(["wachter_het_woord_weet_ik_nog", "wachter_een_lichtje_of_niet"])
	if r.gestopt: return
	r.zoom("")
	r.kijk_naar_ons()
	r.hoor("glinster")                                       # in je tas gaat iets licht geven
	r.af("muur")
	await r.zeg(r.wachten.wijs_verder())                     # en Stip zegt meteen waar: een speler zocht drie tikken lang op de muur en op de grijze letter

## Je houdt het naast de muur: hetzelfde handschrift, en hetzelfde woord.
func _briefje() -> void:
	if not r.op_plek(): return
	r.zoom("muur")
	r.hoor("papier")
	var groot := Briefje.new()
	groot.r = r
	r._boven.add_child(groot)
	groot.beweeg("ver", 1.0, 0.5)
	await r.pauze(0.9)
	if r.gestopt: return
	_doe("wachter", "schrik", 900)
	await r.zeg(["wachter_mijn_papiertje", "wachter_toen_durfde_ik_niet"])
	if r.gestopt: return
	await _weg_ermee(groot)
	r.zoom("")
	_wachter("verlegen")
	await _zeg("dat_vergeet_iedereen_weleens")
	if r.gestopt: return
	_wachter("")
	if _dier("wachter") != null and _dier("maatje") != null: _dier("wachter").kijk_naar(_dier("maatje").voet())
	r.hoor("zucht_diep")                                     # alsof hij dat al heel lang wilde
	await r.pauze(1.0)

func _weg_ermee(groot: Variant) -> void:
	if not is_instance_valid(groot): return
	groot.beweeg("ver", 0.0, 0.4)
	await r.pauze(0.4)
	if is_instance_valid(groot): groot.queue_free()
	r.hoor("papier", -6.0)

# ------------------------------------------------------------------ 3: de haakjes

func _haken() -> void:
	_op_je_plek()
	await _zeg("wachter_hangt_zijn_bordje_op")               # het kind mag zo tikken
	r.kijk_naar("haak_0")

func _haakje() -> void:
	Lampdeur.hang_op(r, 0, "arnab")                          # dat van jou
	_doe("speler", "blij", 900)
	await r.pauze(0.8)
	if r.gestopt: return
	_doe("baba", "blij", 700)
	r.hoor("zwiep", -6.0)
	await r.pauze(0.25)
	Lampdeur.hang_op(r, 1, "qitt")                           # en dat van Baba hupt eraan
	await r.pauze(0.7)
	if r.gestopt: return
	r.af("haakje")
	_leg_grapjes()
	r.kijk_naar("haak_2")                                    # nog een haakje. Zij telt haar tenen
	_doe("maatje", "telt", 1500)
	await r.pauze(1.3)
	if r.gestopt: return
	r.kijk_naar_ons()
	await _zeg(["ik_heb_geen_bordje", "nog_nooit_een_gehad"])

## Jij aait haar over haar omgevallen oor. Het is even stil.
func _aai() -> void:
	var m := _dier("maatje")
	var jij := _dier("speler")
	if m != null and jij != null:
		jij.kijk_naar(m.voet())
		_doe("speler", "wuif", 1300)
		_doe("maatje", "blij", 1300)
		r.hoor("lap_wrijft", -12.0)
		for i in 3: r.wereld.deeltjes().glans((m.voet() + Vector2(randf_range(-6.0, 8.0), randf_range(-34.0, -24.0))).round(), i * 0.25)
	await r.pauze(1.6)

func _wie_ben_jij() -> void:
	_wachter("schuift")                                      # hij schuift zijn bril recht, en kijkt naar haar staart
	await r.pauze(0.9)
	_wachter("")
	if r.gestopt: return
	_kijk_naar("wachter")
	if _dier("wachter") != null and _dier("maatje") != null: _dier("wachter").kijk_naar(_dier("maatje").voet())
	await r.groet("wachter", "man_anti")
	await _zeg(["gewoon_een_stip", "wachter_dan_weet_ik_jouw_woord"])

## Hij geeft het bordje niet aan haar maar aan jou. Vier letters met de kwast: wie er halverwege uit gaat begint het bordje opnieuw, en wie klaar was krijgt het meteen weer te zien.
func _noeqta() -> void:
	if not r.is_af("geschilderd"):
		_wachter("geeft")
		r.hoor("bord_hangt", -6.0)
		await r.pauze(0.7)
		if r.gestopt: return
		r.toon_bord(PUNTJE, ["weg", "weg", "weg", "weg"])
		await r.pauze(0.3)
		await r.fluister(PUNTJE)
		if r.gestopt: return
		if not await r.schrijf_bord(PUNTJE, {"hulp": ["hoofd", "pijlen", "pijlen", "hoofd"], "kwast": "geel", "eigen": EIGEN}): return
		r.af("geschilderd")
	else:
		r.toon_eigen_bord(EIGEN)
		r._deed[PUNTJE] = true
		await r.pauze(0.5)
	if r.gestopt: return
	_wachter("")
	if await r.lees(PUNTJE, false) == "": return
	r.praten.fluisteraars.erase("")
	await r.zeg("noeqta_dat_ben_ik")
	if r.gestopt: return
	r.sluit_bord()
	await _om_haar_hals()
	r.af("noeqta")
	_leg_grapjes()
	r.grapje("lampdeur")                                     # bonk: er zit nog iets achter
	r.kijk_naar("lampdeur")
	r.zeg("dicht_er_mist_een_letter")                        # het kind mag al tikken

## Niet aan het haakje: om haar hals. Vanaf nu heeft ze het altijd om (Stipje.bordje_om).
func _om_haar_hals() -> void:
	var m := _dier("maatje")
	r.hoor("bord_hangt")
	Stipje.bordje_om = true
	if m == null: return
	m.visible = true
	r.wereld.zet_dier({"id": "maatje", "plaat": Stipje.nu(), "x": m.voxel.x, "z": m.voxel.y, "kijkt": m.kijkt})      # zij blijft staan waar ze staat, met een ander vel
	m = _dier("maatje")
	if m == null: return
	m.visible = true
	r.wereld.deeltjes().strooi("ster", m.voet() - Vector2(0, 14), 10, 12.0)
	_doe("maatje", "leest", 1300)
	await r.pauze(1.4)
	_doe("maatje", "juich", 900)
	r.hoor("boing", -8.0)
	await r.pauze(0.7)

# ------------------------------------------------------------------ 4: de laatste letter

func _de_deur() -> void:
	_op_je_plek()
	r.hoor("koper_bonk")
	await r.pauze(0.7)
	if r.gestopt: return
	await r.klank("klank_" + DAAD)                           # de deur, heel laag
	await r.zeg("klinkt_als_daal_maar_dik")
	if await r.roepen(DAAL, null, [DAAD]) == "": return
	if not await r.trapgat(DAAL): return
	await r.zeg("daar_is_de_laatste_letter")

func _daad() -> void:
	_op_je_plek()
	r.zoom("slak")
	await r.pauze(0.5)
	if r.gestopt: return
	await r.verschijn(SAAD, "slak", true)
	_ruimte_boven()
	await r.zeg("dit_is_saad")
	await r.klank("klank_" + SAAD)
	await r.pauze(0.3)
	if r.gestopt or not is_instance_valid(r.figuur): return
	await _krijtje_erboven()
	await r.zeg("een_lichtje_erboven_daad")
	await r.klank("klank_" + DAAD)
	await r.zeg("roep_zijn_naam")
	await r.nazeggen(DAAD)
	if r.gestopt: return
	r.zoom("")
	await r.naar_het_vlak()
	if (await r.schrijf_donker(DAAD, "gleuf", [], _er_komt_niets, ["lichtje_een_boven"])).is_empty(): return
	r.hoor("letter_" + DAAD)
	await r.zeg(["klein_is_niet_niks", "daad_is_thuis"])
	await r.meeroepen(DAAD)
	await r.thuis(DAAD)
	if r.gestopt: return
	r.zoom("")
	await r.ruitje_aan(DAAD)                                 # het laatste ruitje: nu is het liedje heel

## Er staat nu een Daad die zijn lichtje nog niet heeft, precies waar Saad stond. De wachter zet het erboven met krijt: een echt lichtje is er niet meer, en dat ziet het kind straks zelf.
func _krijtje_erboven() -> void:
	var was := r.figuur
	var hij := LetterFiguur.maak(DAAD, was.hoog)
	hij.toont = 0
	hij.scale = was.scale
	hij.z_index = was.z_index
	hij.position = was.position + (hij._midden() - was._midden()) * PixelVak.PX * was.scale
	for wat: String in ["_t", "_kop", "_mond", "_blik"]: hij.set(wat, was.get(wat))
	hij._straks = 30.0                                       # hij houdt zich stil: alleen het puntje is nieuw
	was.get_parent().add_child(hij)
	r.weg_met_figuur()
	r.figuur = hij
	_ruimte_boven()
	r.hoor("krijt")
	var k := Krijtje.new()
	k.van = hij
	hij.add_child(k)
	if r.op_plek(): r.wereld.deeltjes().strooi("stof", hij.lichtje_plek(0), 6, 7.0)
	await r.pauze(0.5)

## Een puntje van krijt, waar het lichtje hoort.
class Krijtje extends Node2D:
	var van: LetterFiguur
	func _init() -> void: texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func _process(_dt: float) -> void: queue_redraw()
	func _draw() -> void:
		if not is_instance_valid(van): return
		var h: Array = van._houding()
		var p: Vector2 = (van._punten[0] - van._midden()) * PixelVak.PX - Vector2(0.0, float(h[0]) * PixelVak.PX)
		var tex := Schrift.rondje(maxi(3, van._dik), KRIJT)
		draw_texture_rect(tex, Rect2(p - tex.get_size() * PixelVak.PX * 0.5, tex.get_size() * PixelVak.PX), false)

# ------------------------------------------------------------------ 5: er komt niets

## Het puntje blijft donker. Stip zit dan al op de rand van het tekenvlak (`s`; null als er niet bewogen wordt). Het beeld gaat meteen omhoog, naar het ronde raam: daar hing het wolkje, en het is leeg.
## Tikt het kind op Stip, dan is dat precies goed: dan weet ze het meteen.
func _er_komt_niets(s: Stipje) -> void:
	r.paneel._ballon.hide()                                  # «En zijn lichtje?» staat er niet meer: dat deed het kind al
	_naar_het_raam()
	if is_instance_valid(s): s.doe("kijk", 3.0)
	await r.pauze(0.7)
	await r.zeg("er_komt_geen_lichtje")
	if r.gestopt: return
	var op: String = await r.donker_getikt(STIL_S)           # het is heel stil
	if r.gestopt: return
	if op != "stip":
		if is_instance_valid(s): s.doe("wijs", 1.8)          # ze kijkt naar haar bordje, en naar haar staart
		await r.zeg("er_staat_wat_ik_ben")
	if r.gestopt: return
	if is_instance_valid(s):
		s.hup()
		s.doe("juich", 0.9)
	await r.zeg("ik_ben_een_puntje")

## Het ronde raam komt precies in de strook boven het tekenvlak, zo groot als daar past: op een kleine telefoon is die maar tachtig eenheden hoog.
func _naar_het_raam() -> void:
	if not r.op_plek() or not is_instance_valid(r.vlak): return
	var w := r.wereld
	var top: float = w.veilig().position.y
	var strook: float = (minf(r.vlak.global_position.y, r._vlak_top()) - top) / w._f
	var raam: Rect2 = w.vlak_van("rondraam")
	var z := clampf(strook * 0.86 / raam.size.y, 1.05, 1.9)
	var op: float = (raam.get_center().y * z + w._meer - (maxf(w._til, w._zak) + top) / w._f - strook * 0.5) / (z * (z - 1.0))
	w.van_dichtbij(z, raam.get_center().x, op)

## Er schijnt iets dwars door de stof van je tas heen: alle drie de letters zijn van goud, en de eerste heeft een lichtje.
func _goud() -> void:
	if not r.op_plek(): return
	_op_je_plek()
	r.hoor("papier")
	var groot := Briefje.new()
	groot.r = r
	groot.midden = true
	r._boven.add_child(groot)
	groot.beweeg("ver", 1.0, 0.5)
	await r.pauze(0.9)
	if r.gestopt or not is_instance_valid(groot): return
	r.hoor("lantaarn")
	groot.beweeg("wakker", 1.0, 0.9)
	await r.pauze(1.0)
	await _zeg("wachter_met_een_lichtje")
	if r.gestopt: return
	await _weg_ermee(groot)
	if r.gestopt: return
	r.ruil("briefje", "briefje_daad")
	_wachter("trots")
	for id: String in ["speler", "maatje", "baba"]: _doe(id, "blij", 1200)
	await r.pauze(0.8)

## Het briefje van dichtbij, uit de tas. Eerst zoals het sinds verhaal 6 is, en dan wordt ook de eerste letter goud, met zijn lichtje (`wakker`). Naast de muur: rechts, want links staat het krijt.
class Briefje extends Control:
	const MAAT := Vector2(92, 68)      ## kunstpixels van de plaat
	const MUUR := 0.5                  ## zoveel van het beeld is de muur, van dichtbij
	var r: Regie
	var ver := 0.0                     ## 1 = groot in beeld, 0 = in de tas
	var wakker := 0.0                  ## 1 = alles is goud
	var midden := false                ## in het midden, en groter; anders naast de muur
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_process(0.0)
	func beweeg(wat: String, naar: float, s: float) -> void:
		if Hoofd.rust: set(wat, naar)
		else: create_tween().tween_property(self, wat, naar, s).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	func _process(_delta: float) -> void:
		if not is_instance_valid(r) or not r.op_plek(): return      # het kind ging weg, en het doek doet er lang over
		var v: Rect2 = r.wereld.veilig()
		var k := r.paneel.vakje("tas/briefje")
		var tas := k.get_global_rect().get_center() if k != null else Vector2(v.get_center().x, r.paneel.position.y + 40.0)
		var ruim := v.size.x * (1.0 if midden else 1.0 - MUUR) - (32.0 if midden else 12.0)
		var breed := minf(ruim, (r.paneel.position.y - v.position.y) * 0.5 * MAAT.x / MAAT.y)
		var groot := clampf(floorf(breed / MAAT.x / PixelVak.PX * 4.0) * 0.25, 1.0, 3.0) * PixelVak.PX
		var hier := Vector2(v.get_center().x, v.position.y + 14.0 + MAAT.y * groot * 0.5) if midden else Vector2(v.end.x - 6.0 - MAAT.x * groot * 0.5, v.position.y + (r.paneel.position.y - v.position.y) * 0.34)
		size = MAAT * lerpf(0.36 * PixelVak.PX, groot, ver)
		position = (tas.lerp(hier, ver) - size * 0.5).round()
		queue_redraw()
	func _draw() -> void:
		var al := Platen.plaat("spul", "briefje_hamza" if wakker < 1.0 else "briefje_daad")
		if al != null: draw_texture_rect(al.tex, Rect2(Vector2.ZERO, size), false)
		if wakker <= 0.0 or wakker >= 1.0: return
		draw_texture_rect(Platen.plaat("spul", "briefje_daad").tex, Rect2(Vector2.ZERO, size), false, Color(1, 1, 1, wakker))
		draw_texture_rect(TekenLicht.gloed(), Rect2(size * Vector2(0.42, 0.0), size.y * Vector2(0.8, 0.8)), false, Color(1.0, 0.93, 0.6, sin(wakker * PI) * 0.8))

# ------------------------------------------------------------------ alvast klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier := Platen.punten(DEUR)
	var uit := Reis.vooruit([DEUR], ["baba", "baba@wachter", "wachter@bril", "stip@bordje"])
	uit.append_array(load("res://kern/regie/trapgat.gd").klaar())
	uit.append_array(Roepen.vooruit([DAAL], hier, [["lamp", LICHT], ["lijn", LIJN], ["pijl", NAAR], ["haak_0", "arnab"], ["haak_1", "qitt"]]))
	for q: Array in [[SAAD, "slak"], [DAAD, "slak"]]: uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(q[0], float(hier[q[1]]["hoog"]))))
	for q: Array in [[DHAA, "pijlen"], [DAAD, "gleuf"]]: uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(q[0], "los", q[1]))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(DAAD + "_los", hoog))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([LIJN, "kwast:" + PUNTJE]))
	for q: Array in [[LIJN, "goud"], [NAAR, "goud"], [PUNTJE, "weg"]]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(q[0], Woorden.woord(q[0])["letters"].map(func(_l: Dictionary) -> String: return q[1])))
	for q: Array in [["licht", "lijn"], ["licht", "pijlomhoog"], ["licht", "goudenpuntje"], ["spul", "briefje_hamza"], ["spul", "briefje_daad"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(q[0], q[1]).tex
		bij.add_child(t))
	for namen: Array in [["hommel_ver", "lijn_loopt", "lijn_glim", "lantaarn", "stap_steen"], ["krijt", "krijt_glimt", "krijt_brokkelt", "papier", "zucht_diep"], ["bord_hangt", "haak_tik", "kwast_streek", "koper_bonk", "letter_daad"], ["stap_hout", "lichtje_land", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
