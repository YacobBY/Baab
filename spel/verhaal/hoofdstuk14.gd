# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 14: Wie ben jij? (docs/VERHAAL-3.md, hoofdstukje 4). Alif met het vogeltje, twee woorden op een bord, en het laatste streepje, dat het kind zelf zet: anta of anti. Elke taak
## hieronder is een stuk daaruit, en na elke taak kan een kind stoppen. Het speelt in de leeszaal, in de middag, en de leeuw schrijft iedereen op: de haan, Nabil, jou, en ten slotte zichzelf.
## Tien keer wacht het verhaal op een tik die niet hoeft (de meeuw, Nabil, het bord, de trommel, het boek ...): dan mag het kind ook rondkijken, bladeren en spelen.

const HIER := {"speler": "speler", "maatje": "maatje"}
const OPZIJ := {"speler": "speler_opzij", "maatje": "maatje_opzij"}      ## zolang Nabil voor de balie staat, en sinds Rana uit de trommel sprong
const LINKS := {"speler": "speler_links", "maatje": "maatje_opzij"}      ## en hier staan jullie voor niemand die door het luikje kwam: de krab zit waar jij anders opzij staat
const LINKS_PX := Vector2(76, 306)     ## die plek is er alleen in dit hoofdstukje (kunstpixels): tussen het kikkertje en Rana
const LAAT_LOS_S := 5.0                ## s: zo lang staat er "nacht" boven het gordijn; dan draait het bord vanzelf terug, en schrijft de leeuw door
const KLEIN := {"meeuw": ["meeuw#roept", "krijs"], "krab": ["krab#doet0", "klik"], "kikker": ["kikker#doet0", "kikker"]}      ## hoe ze heten, zeggen ze zelf

## Links boven van elke boekensteun in de kast, en zo groot zijn ze, net als in hoofdstukje 12: ook die mag je aantikken.
const LAARZEN: Array[Vector2i] = [Vector2i(15, 16), Vector2i(95, 16), Vector2i(141, 16), Vector2i(243, 16), Vector2i(53, 46), Vector2i(169, 46), Vector2i(233, 46), Vector2i(11, 76), Vector2i(53, 76), Vector2i(97, 76), Vector2i(97, 106)]
const LAARS := Vector2i(19, 27)
const INKT := Color(0.42, 0.30, 0.42)      ## de letters op zijn kaartje: goud zie je niet op papier

var r: Regie
var haan: Kijkgat.Stuk                 ## zijn kop, om de rand van de deur
var _nacht := false                    ## het kind draaide het bord boven het gordijn om
var _draait := false                   ## ... en dat is nog bezig
var _sok_los := false                  ## het kind trok de sok uit de toeter: de volgende keer stoot hij weer hard
var _dag_gezegd := false               ## het bord zei al "jawm": de volgende tik draait het om

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {"leeszaal": _zaal}
	var links := Platen.van_plek(Platen.plek("leeszaal"), LINKS_PX)
	Platen.plek("leeszaal")["staan"]["speler_links"] = [links.x, links.y, 0]
	r.sluit("grotetrap", "nog_niet_klaar")
	if r.van_voren(): _hoe_het_begint()
	await r.begin("leeszaal")
	await r.taken([
		r.taak("ism", "leeszaal", "vanzelf", _ism),
		r.taak("man", "leeszaal", "vanzelf", _man).na("ism"),
		r.taak("diek", "leeszaal", "vanzelf", _diek).na("man"),
		r.taak("vogeltje", "leeszaal", "vanzelf", _vogeltje).na("diek"),
		r.taak("nabil", "leeszaal", "vanzelf", _nabil).na("vogeltje"),
		r.taak("jij", "leeszaal", "vanzelf", _jij).na("nabil"),
		r.taak("ik", "leeszaal", "vanzelf", _ik).na("jij"),
		r.taak("konijn", "leeszaal", "vanzelf", _konijn).na("ik"),
		r.taak("jouw_bladzijde", "leeszaal", "vanzelf", _jouw_bladzijde).na("konijn"),
		r.taak("leeuw", "leeszaal", "vanzelf", _leeuw).na("jouw_bladzijde"),
		r.taak("koekjes", "leeszaal", "vanzelf", _koekjes).na("leeuw"),
		r.taak("jullie", "leeszaal", "vanzelf", _jullie).na("koekjes"),
		r.taak("meeuw", "leeszaal", "vanzelf", _zegt_hoe_hij_heet.bind("meeuw")).na("jullie"),
		r.taak("krab", "leeszaal", "vanzelf", _zegt_hoe_hij_heet.bind("krab")).na("meeuw"),
		r.taak("kikker", "leeszaal", "vanzelf", _zegt_hoe_hij_heet.bind("kikker")).na("krab"),
		r.taak("opgeschreven", "leeszaal", "vanzelf", _opgeschreven).na("kikker"),
		r.taak("briefje", "leeszaal", "vanzelf", _briefje).na("opgeschreven")])
	await r.slot()

# ------------------------------------------------------------------ de plek

func _hoe_het_begint() -> void:
	r.zet("leeuw", "leeszaal/leeuw_balie", {"houding": "schrijft"})
	for q: Array in [["luiken", "luiken#open"], ["boek", "boek#leeg"], ["nachtbord", "nachtbord#daglicht"], ["meeuw", "meeuw#vis"], ["dadelzak", "dadelzak"], ["koektrommel", "koektrommel#licht"],
		["karretje", "karretje"], ["toeter", "toeter#0"], ["leitje", "leitje"], ["sok", "sok#in"]]: r.beeld("leeszaal/" + q[0], q[1])      # (Moenier komt erbij in _zaal: ook bij een kind dat hier al eerder was)

## Wat er staat als het kind binnenkomt, terwijl het doek nog dicht is.
func _zaal() -> void:
	Zaallicht.zet(r.wereld, "middag")
	_nacht = false                                           # ging het kind weg terwijl er nacht stond, dan is het weer dag
	_draait = false
	_dag_gezegd = false
	_sok_los = false
	for q: Array in [["nachtbord", "nachtbord#daglicht"], ["gordijn", "gordijn#open"], ["sok", "sok#in"]]: r.beeld(q[0], q[1])
	r.beeld("moenier", "moenier#0")                          # hij vond een kruimel, bij de ladder
	r.naamdier("leeszaal/moenier", "moenier", "moenier_naam")
	r.houding("leeuw", "schrijft")
	r.opschrift("gordijn", "jawm", "alles")
	if not r.is_af("briefje"): r.opschrift("balie", r.jij("man_anta", "man_anti") if r.is_af("vogeltje") else "man_anta", "alles" if r.is_af("vogeltje") else [0, 1, 3, 4], [] if r.is_af("vogeltje") else [2])
	if not r.is_af("ik"): r.opschrift("trommel", "laa", "alles")
	if r.is_af("vogeltje"): r.beeld("baliebord", "baliebord#licht" if not r.is_af("briefje") else "")
	if r.is_af("man") and not r.is_af("diek"): _haan_kijkt("#0")
	r.grapjes = {"boek": _blader, "nachtbord": _bord_boven, "gordijn": _bord_boven, "dadelzak": _dadel, "toeter": _op_de_toeter, "leitje": _op_de_toeter, "sok": _sok_eruit,
		"ladder": _ladder, "laars": _laars, "koektrommel": _trommel}
	if r.is_af("vogeltje"): r.grapjes["baliebord"] = r.jij_bord.bind("baliebord")
	var erbij: Array = [{"id": "leitje", "ding": "leitje", "vlak": [196, 278, 26, 26], "geluid": "tik", "doet": []}]
	for i in LAARZEN.size():
		erbij.append({"id": "laars_%d" % i, "ding": "laarzen", "vlak": [LAARZEN[i].x, LAARZEN[i].y, LAARS.x, LAARS.y], "geluid": "klop", "doet": []})
		r.grapjes["laars_%d" % i] = _laarzen
	r.wereld.plek = r.wereld.plek.merged({"grapjes": r.wereld.plek["grapjes"] + erbij}, true)
	for ding: String in ["nachtbord", "gordijn", "toeter", "ladder", "laars", "sok"]: r.geen_grapje(ding)      # die doen hier iets anders dan alleen wiebelen

func _wie(id: String) -> Node2D: return r.wereld.dier(id) if r.op_plek() else null
func _punt(p: Array) -> Vector2: return Vector2(p[0], p[1])
func _goud(woord: String) -> Array: return Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud")

## Wat er net gezegd werd was geen vraag. Is de ballon leeg, dan zegt Stip zelf "Nu jij" (r.lees), en staat dat er zolang het kind mag lezen.
func _nu_het_kind() -> void: if not r.gestopt: r.paneel.stil()

## Iedereen kijkt hierheen (kunstpixels), behalve wie dit zegt of laat zien.
func _kijk(px: Vector2, zonder := "") -> void:
	if r.op_plek(): for id: String in r.wereld.dieren(): if id != zonder and not r.wereld.dier(id).loopt(): r.wereld.dier(id).kijk_naar(px, true)
func _kijk_naar(wie: String) -> void: if _wie(wie) != null: _kijk(_wie(wie).voet() - Vector2(0, 30), wie)

func _glans(waar: Vector2, ver := 8.0, keer := 5) -> void:
	if r.op_plek(): for i in keer: r.wereld.deeltjes().glans((waar + Vector2(randf_range(-ver, ver), randf_range(-ver, ver))).round(), i * 0.09)

## Liep het kind intussen ergens heen, dan komen jullie weer op je plek. En het is weer dag.
func _begin_stuk(waar := HIER) -> void:
	r.toeter_weg()
	await _weer_dag()
	if not r.op_plek(): return
	for wie: String in waar: if _wie(wie) != null and r.wereld.staplek(waar[wie]).distance_to(_wie(wie).voxel) > 0.6: r.loop(wie, waar[wie])

## Hield een stuk eerder op (het verhaal gaat altijd door), dan is wie daar hoorde nu weg.
func _iedereen_naar_buiten() -> void:
	if is_instance_valid(haan): _haan_weg()
	if _wie("nabil") == null: return
	r.weg("nabil")
	r.beeld("deur", "deur#dicht")

func _opzij(waar: Dictionary) -> void:
	await r.samen(waar.keys().map(func(wie: String) -> Callable: return func() -> void: await r.loop(wie, waar[wie])))

# ------------------------------------------------------------------ 1: het kleine woord bovenaan

func _ism() -> void:
	await r.pauze(0.4)
	await r.zeg("de_leeuw_is_wakker")
	r.houding("leeuw", "pen")
	await r.groet("leeuw", "sabaahoe_l_chajr")
	await r.zeg(["goedemorgen_middag", "leeuw_iedereen_in_het_boek"])
	if not r.op_plek(): return
	r.houding("leeuw", "schrijft")
	r.kijk_naar("boek")
	r.zoom("boek")
	await r.pauze(0.7)
	r.toon_bord("ism", ["dof", "dof", "dof"])
	await r.pauze(0.4)
	await r.bord_klein(true)
	if r.gestopt: return
	await r.schrijf("sien", "los", "pijlen", ["schrijf_sien_maar"])
	if r.gestopt: return
	r.roep.ook_wakker = _op_het_bord
	r.leg_anders = _leg_het_kleine_bord
	await r.zeg("roep_ze_wakker")
	await r.wek(["sien"], true)
	await r.wek(["miem"])
	r.roep.ook_wakker = Callable()
	r.leg_anders = Callable()
	if r.gestopt or not is_instance_valid(r.bord): return
	r.bord.visible = true
	await r.bord_klein(false)
	if r.gestopt: return
	r.bord.zet_letter(0, "goud")                             # die kent het kind al lang: hij wordt vanzelf wakker, nu de andere twee dat zijn
	r.hoor("letter_alif")
	r.hoor("glinster", -4.0)
	await r.pauze(0.5)
	await r.zeg("alif_op_een_streepje")
	r._deed["ism"] = true                                    # het schreef er net Sien voor: een stil kind hoeft niet nog een letter te schrijven
	_nu_het_kind()
	if await r.lees("ism", false) == "": return
	await r.zeg("ism_dat_is_een_naam")
	r.sluit_bord()
	r.zoom("")
	r.houding("leeuw", "pen")
	await r.zeg("leeuw_van_wie")
	r.houding("leeuw", "schrijft")

## Op het grote bord wordt deze letter goud, net als op de borden in de plek.
func _op_het_bord(letter: String) -> void:
	if r.gestopt or not is_instance_valid(r.bord): return
	var ls: Array = Woorden.woord(r.bord.woord)["letters"]
	for i in ls.size(): if ls[i]["wie"] == letter and r.bord.letter_stand(i) == "dof":
		r.bord.zet_letter(i, "goud")
		r.eigen_geluid(letter)                               # niet meteen: de stem zegt nu "sien", en die begint zacht

## Schrijft het kind de letter in de lucht, dan staat hij groot waar het kleine bord hing: dat gaat zolang weg.
func _leg_het_kleine_bord() -> void:
	r.wereld.zet_vrij(r.paneel.position.y)
	if is_instance_valid(r.vlak): r._leg_vlak()
	if not is_instance_valid(r.bord): return
	r._leg_bord()
	r.bord.visible = not r.roep.in_de_lucht()

# ------------------------------------------------------------------ 2: wie?

func _man() -> void:
	await _begin_stuk()
	r.houding("leeuw", "tikt")
	r.kijk_naar("baliebord")
	await r.pauze(0.7)
	r.toon_bord("man", ["goud", "goud"])
	await r.pauze(0.3)
	_nu_het_kind()
	if await r.lees("man", false) == "": return
	r.sluit_bord()
	if not r.op_plek(): return
	r.houding("leeuw", "schrijft")
	await _haan_komt()
	await r.zeg(["haan_een_man", "man_dat_is_wie"])
	await r.groet("haan", "anaa_diek")

## Alleen zijn kop, om de rand van de deur. Hij staat er verder niet.
func _haan_kijkt(hoe: String) -> void:
	if not r.op_plek(): return
	if not is_instance_valid(haan): haan = Kijkgat.los(r.wereld, "haan/deur_rechts" + hoe, r.kade["deur"]["haan"])
	else: haan.wissel("haan/deur_rechts" + hoe)
	r.laat_praten("haan", func(ja: bool) -> void: if is_instance_valid(haan): haan.wissel("haan/deur_rechts" + ("_praat" if ja else "#0")))

func _haan_komt() -> void:
	r.zoom("deur")
	await r.pauze(0.45)
	r.hoor("klop", -8.0)
	for hoe: String in ["_komt#0", "_komt#1"]:
		_haan_kijkt(hoe)
		await r.pauze(0.12)
	_haan_kijkt("#0")
	if r.op_plek(): _kijk(_punt(r.kade["deur"]["haan"]) - Vector2(0, 40))

func _haan_weg() -> void:
	r.laat_praten("haan")
	if not is_instance_valid(haan): return
	r.hoor("vleugels")
	for hoe: String in ["_komt#1", "_komt#0"]:
		if is_instance_valid(haan): haan.wissel("haan/deur_rechts" + hoe)
		await r.pauze(0.1)
	if is_instance_valid(haan): haan.queue_free()
	haan = null

func _diek() -> void:
	await _begin_stuk()
	r.houding("leeuw", "bladert")
	await Zaaldingen.bladzijde(r, "open")
	if not await r.boek_open("diek", {"gloeit": 2, "van": "boek"}): return
	await r.zeg("haan_maak_mij_wakker")
	if await r.boek_roep() == "": return
	r.houding("leeuw", "schrijft")
	await r.pauze(0.5)
	await r.zeg("haan_ik_sta_erin")
	r.boek_weg()
	await r.pauze(0.4)
	await _haan_weg()
	_nu_het_kind()                                           # hij is weg, en wat hij zei dus ook: nu tikt de meeuw
	r.zoom("")

# ------------------------------------------------------------------ 3: het vogeltje

func _vogeltje() -> void:
	_iedereen_naar_buiten()
	await _begin_stuk()
	if not await r.lok("tik:meeuw", _meeuw_tikt, 1.9): return
	await _begin_stuk()
	r.zoom("balie")
	_kijk(_punt(r.kade["meeuw"]["alif"]))
	r.houding("leeuw", "pen")
	await Zaaldingen.meeuw_op_alif(r)
	if not r.op_plek(): return
	await r.klank("stuk_a")
	await r.zeg("ze_blijft_zitten")
	await Zaaldingen.meeuw_weg(r)
	if r.gestopt: return
	_glans(_punt(r.kade["meeuw"]["alif"]), 4.0, 6)
	r.hoor("tinkel", -4.0)
	await r.pauze(0.4)
	if not await r.schrijf_bord("man_anta", {"wie": ["er", "er", "teken", "er", "er"], "streepje": "gleuf", "zinnen": [[], [], ["ga_over_het_vogeltje"]]}): return
	r.wakker("balie")                                        # en zo staat het ook op zijn bord
	await r.zeg("twee_woorden_begin_hier")
	if await r.lees_twee("man_anta", 1) == "": return
	await r.zeg("mananta_wie_ben_jij")
	r.sluit_bord()
	if not r.op_plek(): return
	r.opschrift("balie", r.jij("man_anta", "man_anti"), "alles")
	r.beeld("baliebord", "baliebord#licht")
	r.grapjes["baliebord"] = r.jij_bord.bind("baliebord")
	r.houding("leeuw", "schrijft")
	r.zoom("")

func _meeuw_tikt() -> void:
	if not r.op_plek(): return
	r.grapje("meeuw")
	_glans(r.wereld.vlak_van("meeuw").get_center(), 12.0, 2)

# ------------------------------------------------------------------ 4: Nabil

func _nabil() -> void:
	await _begin_stuk(OPZIJ)
	for i in 2:
		r.hoor("plof", -4.0 * (1 - i))
		await r.pauze(0.45)
	if not r.op_plek(): return
	await _opzij(OPZIJ)
	r.zet("nabil", "leeszaal/nabil_deur")
	await r.loopt("nabil", "nabil_balie")
	if not r.op_plek(): return
	r.houding("nabil", "leest")
	r.houding("leeuw", "pen")
	_kijk_naar("nabil")
	await r.pauze(1.0)
	await r.groet("nabil", "anaa_nabiel")
	if r.gestopt: return
	r.houding("leeuw", "bladert")
	await Zaaldingen.bladzijde(r, "open")
	if not await r.boek_open("nabiel", {"gloeit": 3, "van": "boek"}): return
	await r.zeg("roep_ze_wakker")
	if await r.boek_roep() == "": return
	await r.pauze(0.5)
	r.boek_weg()
	r.houding("leeuw", "schrijft")
	r.hoor("pen_krast")
	await r.pauze(1.1)
	r.houding("leeuw", "kaartje")
	r.hoor("papier", -6.0)
	var naam := _op_het_kaartje("nabiel")
	r.houding("nabil", "")
	await r.pauze(0.4)
	if not await r.lok("dier:nabil", _nabil_houdt_zijn_pet_op): return
	r.toeter_weg()
	if not r.op_plek(): return
	if is_instance_valid(naam): naam.queue_free()
	r.houding("leeuw", "blij")
	r.zet("nabil", "", {"plaat": "nabil@kaartje"})
	r.hoor("plop")
	_glans(_wie("nabil").vlak().get_center() - Vector2(0, 24), 10.0, 5)
	_wie("nabil").doe("blij", 900)
	await r.zeg("nabil_nabil_nu_staat_het_er")
	if r.gestopt: return
	r.houding("leeuw", "schrijft")
	await r.loopt("nabil", "nabil_deur")
	r.weg("nabil")
	r.hoor("deur", -8.0)
	r.beeld("deur", "deur#dicht")
	await _opzij(HIER)

## Met inkt op het kaartje dat de leeuw omhooghoudt.
func _op_het_kaartje(woord: String) -> Opschrift:
	if _wie("leeuw") == null: return null
	var hier: Vector2 = _wie("leeuw").voet() + Platen.anker("dieren", "leeuw/kaartje", "kaart", _wie("leeuw").kijkt)
	var o := Opschrift.maak(woord, {"midden": [hier.x, hier.y], "breed": 28, "hoog": 18, "helling": 0, "wek": true})      # het kaartje is klein: liever grote letters met duidelijke puntjes. Zijn klinkertekens stonden net groot in het boek
	r.wereld.toneel().add_child(o)
	o.wakker(true)
	o.modulate = INKT
	return o

func _nabil_houdt_zijn_pet_op() -> void:
	if _wie("nabil") == null: return
	_wie("nabil").doe("buig", 700)
	_glans(_wie("nabil").vlak().get_center() - Vector2(0, 24), 10.0, 3)

# ------------------------------------------------------------------ 5: jij

func _jij() -> void:
	_iedereen_naar_buiten()
	await _begin_stuk()
	r.houding("leeuw", "pen")
	r.kijk_naar_ons()
	await r.pauze(0.4)
	r.zoom("balie")
	await r.pauze(0.4)
	r.houding("leeuw", "tikt")
	await r.zeg("leeuw_nu_jij")
	if not await r.lok("tik:baliebord", _het_streepje_wiebelt): return
	await _begin_stuk()
	r.houding("leeuw", "tikt")
	if await r.vraag_jij() == "": return
	r.sluit_bord()
	if not r.op_plek(): return
	r.houding("leeuw", "buigt")
	await r.pauze(0.5)
	await r.groet("leeuw", r.jij("man_anta", "man_anti"))
	await r.antwoorden()
	if r.gestopt: return
	r.houding("leeuw", "buigt_blij")
	await r.pauze(0.9)
	r.zoom("")

func _het_streepje_wiebelt() -> void:
	if not r.op_plek(): return
	r.hoor("tik", -4.0)
	r.grapje("baliebord")
	_glans(_punt(r.kade["borden"]["balie"]["midden"]) - Vector2(26, 8), 5.0, 3)

## Hoe zeg je dat ook weer? De trommel weet het: er zit iemand in.
func _ik() -> void:
	await _begin_stuk(OPZIJ)
	r.houding("leeuw", "pen")
	await r.zeg("hoe_zeg_je_dat_ook_weer")
	if not await r.lok("tik:koektrommel", Zaaldingen.rammel.bind(r)): return
	await _begin_stuk(OPZIJ)
	await r.ding_zegt("koektrommel", "laa")
	if not r.op_plek(): return
	await Zaaldingen.deksel(r, "koekjes")
	await r.springt("rana", "koektrommel", "rana_trommel")
	r.houding("rana", "koekjes")
	await r.groet("rana", "anaa_hoenaa")
	await r.zeg("anaa_dat_is_ik")
	var af: Variant = await _met_hints(r.schrijf_bord.bind("anaa", {"wie": ["kind", "tas", "tas"], "hulp": "hoofd", "streepje": "pijlen"}))
	if af != true: return
	await r.zeg_woord()
	r.sluit_bord()

## Alif schrijft het kind uit het hoofd. Blijft het stil, of tikt het op Stip, dan zegt ze waar het kan spieken, en de tweede keer waar het op kan tikken: dan ligt je boekje open bij Alif, en laat
## een tik op hem de letter even groot zien (VERHAAL-3, "Hints"). Zoals in hoofdstukje 10.
const SPIEK: Array[String] = ["hint_in_je_boekje", "hint_tik_op_de_letter"]
const STIL_S: Array[float] = [6.5, 9.5]      ## s stil: dan komen ze vanzelf, allebei voor de pijlen er zijn (na twaalf)
func _met_hints(schrijf: Callable) -> Variant:
	if r.gestopt: return null
	var nr := [0]
	var mag := func() -> bool: return nr[0] < SPIEK.size() and not r.gestopt and is_instance_valid(r.vlak) and r.vlak.hulp == "hoofd" and r._wacht["soort"] == "schrijf" and r._spreekt == ""
	var zeg := func() -> void:
		r.tussendoor([SPIEK[nr[0]]])
		nr[0] += 1
		if nr[0] == 1: r.paneel.hup("tas/boekje")
		elif not r.paneel.boekje_is_open(): r.paneel.boekje_open(str(r._wacht["wat"]))
	var tik := func(wat: String) -> void: if wat == "ballon" and mag.call(): zeg.call()
	var kijkt := [null]                                      # deze functie zelf: ging het kind weg, dan komt `schrijf` nooit terug, en ruimt ze zichzelf op
	var stil := func() -> void:
		if not is_instance_valid(r):
			(Engine.get_main_loop() as SceneTree).process_frame.disconnect(kijkt[0])
			return
		if r.gestopt or not is_instance_valid(r.vlak): return
		if r._spreekt == "" and r._laatste in SPIEK: r._laatste = "anaa_dat_is_ik"
		if mag.call() and r.vlak.stilte() > STIL_S[nr[0]]: zeg.call()
	var paneel := r.paneel
	var boom := r.get_tree()
	kijkt[0] = stil
	paneel.getikt.connect(tik)
	boom.process_frame.connect(stil)
	var uit: Variant = await schrijf.call()
	if boom.process_frame.is_connected(stil): boom.process_frame.disconnect(stil)
	if is_instance_valid(paneel): paneel.getikt.disconnect(tik)
	return uit

func _konijn() -> void:
	await _begin_stuk(OPZIJ)
	if not await _jij_slaat_om(): return
	await Zaaldingen.bladzijde(r, "open")
	if not await r.boek_open("arnab", {"van": "boek"}): return
	await r.pauze(1.2)
	if r.gestopt: return
	r.boek_weg(true)
	r.toon_bord("anaa_arnab", ["goud", "goud", "goud", "weg", "weg", "weg", "weg"])
	await r.pauze(0.4)
	await r.boek_letters_landen(3)
	if r.gestopt: return
	r._deed["anaa_arnab"] = true                             # het schreef er net zelf Alif met zijn vogeltje op
	if await r.lees_twee("anaa_arnab", 1) == "": return
	await r.zeg(["anaaarnab_een_konijn", "nu_met_je_eigen_naam"])
	var zei := await r.antwoorden()
	if r.gestopt: return
	r.sluit_bord()
	if zei: await r.zeg("leeuw_wat_klinkt_dat_mooi")
	elif _wie("leeuw") != null:
		_wie("leeuw").opdracht("buig", true)
		await r.pauze(0.8)
	await r.zeg("leeuw_schrijf_jij_er_later_bij")
	r.houding("leeuw", "schrijft")
	r.hoor("pen_krast")

func _jouw_bladzijde() -> void:
	await _begin_stuk(OPZIJ)
	if not await r.lok("tik:boek", _het_boek_glinstert): return
	await _begin_stuk(OPZIJ)
	if not await r.boek_open("arnab", {"plaatje": "konijn", "van": "boek"}): return
	await r.boek_zeg()
	await r.zeg("leeuw_nu_sta_jij_erin")
	r.boek_weg()
	await r.pauze(0.3)
	await r.zeg(["haan_vers_konijn", "niet_vers_nieuw"])

## De leeuw bladert, en jij slaat de bladzijde om. Het hoeft niet. Van het ene bord tot het volgende keek het kind hier twee keer achttien tellen alleen maar toe. false = gestopt.
func _jij_slaat_om() -> bool:
	r.houding("leeuw", "bladert")
	await r.pauze(0.5)                                       # wat er net op het glas lag gaat nog dicht: daar komt een tik op het boek niet doorheen
	if not await r.lok("tik:boek", _het_boek_ritselt, 1.8, 2.5): return false
	await _begin_stuk(OPZIJ)
	r.houding("leeuw", "bladert")
	return r.op_plek()

func _het_boek_ritselt() -> void:
	if not r.op_plek(): return
	r.hoor("bladzijde", -8.0)
	r.toon("boek", [{"schud": 1}])
	_glans(r.wereld.vlak_van("boek").get_center(), 26.0, 5)

func _het_boek_glinstert() -> void:
	if not r.op_plek(): return
	r.hoor("pen_krast", -8.0)
	r.toon("boek", [{"schud": 1}])
	_glans(r.wereld.vlak_van("boek").get_center(), 26.0, 5)

# ------------------------------------------------------------------ 6: de leeuw

func _leeuw() -> void:
	await _begin_stuk(OPZIJ)
	r.houding("leeuw", "")
	r.toon_bord(r.jij("man_anta", "man_anti"), _goud("man_anta"))
	await r.zeg("nu_vraag_jij_het")
	if r.jij() == "anti":
		await r.jij_hupt("anta", "leeuw_is_een_hij")
		_nu_het_kind()
	if await r.lees_twee("man_anta") == "": return
	r.sluit_bord()
	if r.op_plek() and not r.wereld.ruim(): r.zoom("balie")      # op een tablet is hij al groot, en zou zijn kop buiten beeld vallen
	r.houding("leeuw", "om")
	await r.pauze(1.2)
	r.houding("leeuw", "denkt")
	await r.zeg("leeuw_dat_vroeg_nog_niemand")
	r.houding("leeuw", "ik")
	await r.groet("leeuw", "anaa_asad")
	if r.gestopt: return
	r.zoom("")
	if not await _jij_slaat_om(): return
	await Zaaldingen.bladzijde(r, "leeg")
	if not await r.boek_open("asad", {"leeg": true, "van": "boek"}): return
	await r.pauze(0.4)
	if not await r.boek_vul(): return
	await r.pauze(0.2)
	r.boek_weg()
	r.houding("leeuw", "blij")
	await r.zeg("leeuw_hoera")

func _koekjes() -> void:
	await _begin_stuk(OPZIJ)
	r.houding("leeuw", "in_trommel")
	await r.pauze(0.2)
	await Zaaldingen.deksel(r, "om")
	r.houding("leeuw", "")
	await r.zeg("rana_nu_mag_het")
	if not await r.lok("tik:koektrommel", _trommel_wipt): return
	await _begin_stuk(OPZIJ)
	await _een_koekje()
	r.houding("leeuw", "schrijft")

func _trommel_wipt() -> void:
	if not r.op_plek(): return
	r.toon("koektrommel", [{"schud": 1}, {"deeltjes": "kruimel", "aantal": 3}])
	_glans(r.wereld.vlak_van("koektrommel").get_center(), 12.0, 3)

## Voor iedereen een, en nu ook voor jou.
func _een_koekje() -> void:
	if not r.op_plek(): return
	r.houding("leeuw", "reikt_koek")
	await r.pauze(0.45)
	r.houding("leeuw", "geeft")
	await r.pauze(0.5)
	r.houding("leeuw", "hap")
	r.hoor("hap")
	r.houding("rana", "")                                    # haar poten zijn weer leeg
	for wie: String in ["speler", "maatje", "rana"]: if _wie(wie) != null: _wie(wie).doe("hap", 1100)
	await r.pauze(1.2)

# ------------------------------------------------------------------ 7: jullie

func _jullie() -> void:
	await _begin_stuk(OPZIJ)
	r.hoor("krabbelt")
	_kijk(_punt(r.kade["deur"]["luikje"]))
	r.zoom("deur")
	await r.pauze(0.8)
	r.hoor("luikje_open")
	r.beeld("deur", "deur#luik")
	await r.pauze(0.35)
	r.hoor("plof", -6.0)
	r.beeld("deur", "deur#klem")
	await r.pauze(1.2)
	r.houding("leeuw", "denkt")
	r.zoom("")
	await r.zeg("leeuw_jij_dat_is_er_een")
	if r.gestopt: return
	r.toon_bord(r.jij("man_anta", "man_anti"), _goud("man_anta"))
	await r.pauze(0.6)
	if r.gestopt or not is_instance_valid(r.bord): return
	r.hoor("zwiep", -4.0)
	r.bord.zet_los(Woorden.woord("man_antoem"), Schrift.woord("man_antoem"), ["goud", "goud", "goud", "goud", "goud", "dof"])      # Taa maakt zich smal, en zijn streepje krult zich op
	r._zet_hokjes("man_antoem")
	r.bord.zet_welk(1)
	await r.pauze(0.6)
	if not await r.schrijf_bord("man_antoem", {"wie": ["er", "er", "er", "er", "er", "kind"], "hulp": "pijlen", "zinnen": [[], [], [], [], [], ["zet_miem_erachter"]]}): return
	await r.zeg_woord()
	await r.zeg("antoem_dat_is_jullie")
	r.sluit_bord()
	await r.pauze(0.3)
	if not r.op_plek(): return
	r.hoor("plop")
	r.beeld("deur", "deur#luik")
	for ding: String in KLEIN:
		r.beeld(ding, ding + "#zit")
		r.hoor("plof", -8.0)
		await r.pauze(0.18)
	r.houding("leeuw", "blij")
	await r.pauze(0.4)

## "En hoe heten jullie?" Een voor een, en de leeuw schrijft het precies zo op.
func _zegt_hoe_hij_heet(ding: String) -> void:
	await _begin_stuk(LINKS)
	if ding == "meeuw":
		r.houding("leeuw", "pen")
		await r.zeg("leeuw_hoe_heten_jullie")
	if not await r.lok("tik:" + ding, _zwaait.bind(ding), 1.4, 2.5): return
	r.houding("leeuw", "schrijft")
	r.hoor(KLEIN[ding][1])
	await r.toon(ding, [{"beeld": KLEIN[ding][0], "ms": 420}, {"beeld": ding + "#zit", "ms": 60}])
	r.hoor("pen_krast", -6.0)
	await r.pauze(0.5)

func _opgeschreven() -> void:
	await _begin_stuk(LINKS)
	r.houding("leeuw", "blij")
	await r.zeg("leeuw_precies_op")
	r.houding("leeuw", "schrijft")

func _zwaait(ding: String) -> void:
	if not r.op_plek(): return
	r.toon(ding, [{"schud": 1}])
	_glans(r.wereld.vlak_van(ding).get_center(), 10.0, 2)

# ------------------------------------------------------------------ 8: het briefje

func _briefje() -> void:
	await _begin_stuk(LINKS)
	r.houding("leeuw", "bladert")
	await r.zeg("leeuw_nog_maar_een")
	await Zaaldingen.bladzijde(r, "open")
	if not await r.boek_open("daw", {"standen": ["dof", "goud", "dof"], "van": "boek"}): return
	r.beeld("meeuw", "")                                     # ze is weer weg: straks zie je door het raam de toren, en daar zou ze net voor zitten
	await r.zeg("er_gloeit_iets")
	if await r.tik("tas:briefje", ["hint_op_je_tas", "hint_daar_gloeit_iets"], "er_gloeit_iets") == "": return
	r.hoor("papier")
	Ernaast.leg_neer(r)
	await r.pauze(1.6)
	if r.gestopt: return
	r.houding("leeuw", "wijs_op")
	await r.zeg("leeuw_bord_hangt_hoog")
	r.boek_weg()
	if not r.op_plek(): return
	r.zoom("raam")
	r.beeld("raam", "raam#lichtje")
	_glans(r.wereld.vlak_van("raam").get_center(), 6.0, 4)
	r.kijk_naar("raam")
	await r.pauze(0.7)
	await r.zeg("wie_woont_daar_toch")
	if not r.op_plek(): return
	r.zoom("")
	await r.pauze(0.4)
	r.houding("leeuw", "reikt")
	for o: Opschrift in r.borden(): if o.position.distance_to(_punt(r.kade["borden"]["balie"]["midden"])) < 2.0: o.queue_free()
	r.beeld("baliebord", "")
	await r.krijg("leeuwenbord", _punt(r.kade["borden"]["balie"]["midden"]))
	await r.zeg("leeuw_vraag_het_hem")
	r.houding("leeuw", "")
	await r.groet("leeuw", "salaam")

## Het briefje komt uit je tas, en gaat op de lege plek boven het bord liggen: het zijn dezelfde drie. Het hoort bij de bladzijde, en gaat met het boek mee weg.
class Ernaast extends Sprite2D:
	const BREED := 0.5                 ## zo breed als dit deel van de bladzijde
	const S := 0.55
	var r: Regie
	var ver := 0.0                     ## 0 = in de tas, 1 = in het boek
	static func leg_neer(regie: Regie) -> void:
		var ui: GrootBoek = regie.boek().ui
		if not is_instance_valid(ui) or ui.blad() == null: return
		var s := Ernaast.new()
		s.r = regie
		s.texture = Platen.plaat("spul", "briefje_waaw").tex
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ui._alles.add_child(s)
		s._process(0.0)
		if Hoofd.rust: s.ver = 1.0
		else: s.create_tween().tween_property(s, "ver", 1.0, S).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	func _process(_d: float) -> void:
		if not is_instance_valid(r) or not r.op_plek() or r.boek().ui == null or r.boek().ui.blad() == null: return
		var ui: GrootBoek = r.boek().ui
		var k: Control = r.paneel.vakje("tas/briefje")
		var hier := ui._vak.position + ui.blad().lijst().get_center()
		var tas: Vector2 = k.get_global_rect().get_center() if k != null else Vector2(hier.x, r.paneel.position.y)
		var groot := maxf(1.0, floorf(ui._vak.size.x * BREED / texture.get_width() / PixelVak.PX * 2.0) * 0.5) * PixelVak.PX
		position = tas.lerp(hier, ver)
		scale = Vector2.ONE * lerpf(0.36 * PixelVak.PX, groot, ver)

# ------------------------------------------------------------------ waar je op kunt tikken

## Het bord boven het gordijn. "Jawm!" Nog een tik, en het draait om: "lajl." Zoef, en de leeuw slaapt, midden in een woord. Nog een tik, of een paar tellen niets: "jawm!", en hij schrijft door.
func _bord_boven() -> void:
	for ding: String in ["nachtbord", "gordijn"]: r._zei_bij.erase(ding)
	if _draait or not _mag_nog(): return
	if _nacht:
		await _weer_dag()
		return
	if not _dag_gezegd:
		_dag_gezegd = true
		await r.ding_zegt("nachtbord", "jawm")
		return
	_dag_gezegd = false
	_draait = true
	_nacht = true
	await Zaaldingen.bord_om(r, "nacht", "lajl")
	r.beeld("nachtbord", "nachtbord#nachtlicht")
	r.ding_zegt("nachtbord", "lajl")
	await Zaaldingen.gordijn(r, true)
	if _mag_nog():                                           # midden in een woord
		r.houding("leeuw", "slaapt")
		r.hoor("snurk_reus", -4.0)
	_draait = false
	var w := r.wereld
	await r.tot(func() -> bool: return not _nacht or not r.op_plek() or r.wereld != w, LAAT_LOS_S)
	if _nacht and r.op_plek() and r.wereld == w: await _weer_dag()

func _weer_dag() -> void:
	if not _nacht: return
	await r.tot(func() -> bool: return not _draait, 4.0)
	if not _nacht or not r.op_plek(): return
	_nacht = false
	_draait = true
	await Zaaldingen.bord_om(r, "dag", "jawm")
	r.beeld("nachtbord", "nachtbord#daglicht")
	r.ding_zegt("nachtbord", "jawm")
	await Zaaldingen.gordijn(r, false)
	r.houding("leeuw", "schrijft")
	_draait = false

## Wacht het verhaal nog op een tik? Gaat het intussen verder, dan houdt een grapje op, en blijft het van de leeuw af.
func _mag_nog() -> bool: return r.op_plek() and r.wachten.wacht_nu and r.wachten._raak == null and not r.les()

## Een grapje van de leeuw: [houding, hoe lang, geluid of ""], een voor een. Daarna schrijft hij weer.
func _leeuw_speelt(rij: Array) -> void:
	for q: Array in rij:
		if not _mag_nog(): return
		r.houding("leeuw", q[0])
		if q[2] != "": r.hoor(q[2])
		if q[2] == "hap": for wie: String in ["speler", "rana"]: if _wie(wie) != null: _wie(wie).doe("hap", 900)
		await r.pauze(q[1])
	if _mag_nog(): r.houding("leeuw", "schrijft")

func _blader() -> void:
	r._zei_bij.erase("boek")
	if _mag_nog(): await r.boek_vrij("boek")

func _trommel() -> void:
	r._zei_bij.erase("koektrommel")
	if not _mag_nog(): return
	if r.is_af("koekjes"): await _leeuw_speelt([["reikt_koek", 0.45, "deksel_op"], ["geeft", 0.6, ""], ["hap", 1.0, "hap"]])
	if r.is_af("ik"): return
	await r.ding_zegt("koektrommel", "laa")
	if _mag_nog(): await Zaaldingen.rammel(r)

func _dadel() -> void:
	r._zei_bij.erase("dadelzak")
	if not _mag_nog(): return
	r.tussendoor(["leeuw_hier_staat_geen_nee"])
	await _leeuw_speelt([["dadel", 0.7, ""], ["geeft_dadel", 0.7, ""], ["hap", 1.0, "hap"]])

## Met een sok erin toetert hij zacht. Zonder stoot hij weer hard: de manen waaien plat, en de leeuw gooit de sok er weer in.
func _op_de_toeter() -> void:
	for ding: String in ["toeter", "leitje"]: r._zei_bij.erase(ding)
	if not _mag_nog(): return
	var klaar := [false, false]                              # is het kind klaar, en klonk er iets?
	var speelt := func() -> void:
		await r.toeter_vrij()
		klaar[0] = true
	speelt.call()
	var t: Toeter = r.bordwerk()._toeter
	if is_instance_valid(t):
		t.zacht = not _sok_los
		t.vlak.klaar.connect(func(_u: Dictionary) -> void: klaar[1] = true)
	await r.tot(func() -> bool: return klaar[0])
	if not klaar[1] or not _mag_nog(): return
	if not _sok_los: return r.tussendoor(["leeuw_wat_klinkt_dat_mooi"])
	r.hoor("wapper", -4.0)
	await _leeuw_speelt([["waait", 1.2, ""], ["gooit", 0.3, ""]])
	_sok_los = false
	await Zaaldingen.sok(r, true)

## Plop, hij schiet uit de hoorn.
func _sok_eruit() -> void:
	r._zei_bij.erase("sok")
	if _sok_los or not _mag_nog(): return
	_sok_los = true
	await Zaaldingen.sok(r, false)

func _ladder() -> void:
	r._zei_bij.erase("ladder")
	if _mag_nog(): await Zaaldingen.ladder(r)

## Een andere boekensteun: ze wippen allemaal even op.
func _laarzen() -> void:
	for i in LAARZEN.size(): r._zei_bij.erase("laars_%d" % i)
	if not _mag_nog(): return
	r.tussendoor(["leeuw_sst"])
	await Zaaldingen.laarzen_wippen(r)

func _laars() -> void:
	r._zei_bij.erase("laars")
	if not _mag_nog(): return
	r.tussendoor(["leeuw_sst"])
	await Zaaldingen.laars_om(r)

# ------------------------------------------------------------------ alvast klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var zaal: Dictionary = Platen.punten("leeszaal")
	var uit := Reis.vooruit(["leeszaal"], ["leeuw", "nabil", "nabil@kaartje", "rana"])
	uit.append_array(Roepen.vooruit(["sien", "miem"], zaal, [["gordijn", "jawm"], ["balie", "man_anta"], ["trommel", "laa"]]))
	uit.append(func(bij: Control) -> void:                   # wat er al hangt
		for q: Array in [["gordijn", "jawm"], ["gordijn", "lajl"], ["trommel", "laa"], ["balie", "man_anta"], ["balie", "man_anti"]]:
			var o := Opschrift.maak(q[1], zaal["borden"][q[0]])
			bij.add_child(o)
			o.wakker(true))
	uit.append(func(bij: Control) -> void:                   # Sien, die het kind los schrijft
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag("sien", "los", "pijlen"))
	uit.append_array(load("res://kern/regie/boek.gd").vooruit(["diek", "nabiel", "arnab", "asad"]))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit(["man_anta", "anaa", "man_antoem"]))
	for w: String in ["ism", "man", "man_anta", "man_anti", "anaa", "anaa_arnab", "man_antoem"]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(w, Woorden.woord(w)["letters"].map(func(_l: Dictionary) -> String: return "goud")))
	for q: Array in [["figuren", "haan/deur_rechts#0"], ["portretten", "haan/blij/0"], ["portretten", "nabil/blij/0"], ["portretten", "rana/blij/0"], ["spul", "briefje_waaw"], ["spul", "tas/leeuwenbord"], ["licht", "kaartje"],
		["licht", "vraagteken"], ["licht", "konijn"], ["licht", "dieren"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(q[0], q[1]).tex
		bij.add_child(t))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["bladzijde", "boek_open", "vleugels", "krijs", "pen_krast", "papier", "trommel_rammel", "deksel_op", "deksel_dicht"]))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["krabbelt", "luikje_open", "bord_draait", "gordijn_dicht", "gordijn_open", "snurk_reus", "hap", "klik", "kikker", "plof"]))
	return uit
