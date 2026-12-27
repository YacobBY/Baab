# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 19, het vierde van verhaal 4. Hier! Haa. Wat er gebeurt staat in docs/VERHAAL-4.md (hoofdstukje 4); de nummers hieronder zijn die van de stappen daar.
## Het verhaal speelt helemaal op het strand, laat in de middag. Alles gaat na elkaar; na elke taak kan een kind stoppen. Het winkeltje is ook open: daar is niets te doen, en alles om mee te spelen.
## Het leest hier zes borden, het meeste van het hele verhaal: daarom zit er tussen
## elk bord iets om op te tikken of om te lachen.

const PLEK := "strand"
const WINKEL := "winkeltje"
const SJIEN := "sjien"
const ZAAJ := "zaaj"
const HAA := "haa"
const KLEREN := "thiejaab"
const HIER := "anaa_hoenaa"
const WIE := "man_hoewa"
const KATER := "hoewa_hirr"
const LIGT := {SJIEN: 0, ZAAJ: 1}      ## welk bootje waar wacht en aanlegt
const LADING := {SJIEN: "parasol", ZAAJ: "wasmand"}
## De twee hokjes: het woord op de deur, wie eruit komt, waar en hoe, en wat Stip dan zegt.
const HOKJE := {
	"hij": {"woord": "hoewa", "dier": "baba", "plaat": "baba@zwem", "zin": "hoewa_dat_is_hij"},
	"zij": {"woord": "hieja", "dier": "rana", "plaat": "rana@zwem", "zin": "hieja_dat_is_zij"},
}
const VAN := {"waaw": "hij", "jaa": "zij"}      ## welke letter welk deurtje opent
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const DE_HUT := ["tik:hut", "tik:hutbord"]
const DE_HOKJES := ["tik:hokjesbord", "tik:hokje_hij", "tik:hokje_zij"]
const HET_WATER := ["tik:zee", "dier:baba", "bootje:sjien", "bootje:zaaj"]      ## overal waar het nat is, en Baba zelf
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder (INF = niet: daar komen de hints).
const LOKT := {"mand": [2.6, 6.5], "hut": [3.4, INF], "rana": [1.5, 6.5], "vraag": [2.6, INF], "om": [2.6, 6.5], "spetter": [2.4, 6.5], "toren": [2.4, 6.5]}
const VAART_S := 2.8
const AVOND := 0.7                     ## zo laat is het als ze teruglopen (Avondzon)
const SPIEK: Array[String] = ["hint_in_je_boekje", "hint_tik_op_de_letter"]
const STIL_S: Array[float] = [7.5, 10.5]     ## s stil bij een letter uit het hoofd: dan zegt Stip waar het kind kan spieken. Niet op zes: daar zegt het vak zelf iets; en voor de pijlen er zijn (na twaalf)

var r: Regie
var bij: Node2D                        ## Zayn, op de rand van de wasmand
var _varen: Array = []                 ## deze bootjes zijn nog onderweg

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {PLEK: _strand, WINKEL: _winkeltje}
	if r.van_voren():
		r.zet("wasbeer", WINKEL + "/wasbeer")
		r.beeld(WINKEL + "/knikkerbaan", "knikkerbaan#gat")
		r.beeld(WINKEL + "/knikker", "knikker#erin")
		r.beeld(WINKEL + "/krukken", "krukken#een")
		r.beeld(WINKEL + "/kruk2", "kruk2")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("boten", PLEK, "vanzelf", _boten).na("begin"),
		r.taak("mand", PLEK, "bootje:" + ZAAJ, _mand).na("boten").zegt("de_was").anders_vanzelf(),
		r.taak("kleren", PLEK, "vanzelf", _kleren).na("mand"),
		r.taak("puft", PLEK, "vanzelf", _puft).na("kleren"),
		r.taak("hut", PLEK, DE_HUT, _hut, ["hint_bij_de_handdoeken", "hint_de_donkere_ingang"]).na("puft").zegt("wie_puft_daar"),
		r.taak("haa", PLEK, "vanzelf", _haa).na("hut"),
		r.taak("hier", PLEK, "vanzelf", _hier_).na("haa"),
		r.taak("rana", PLEK, DE_HUT, _rana, ["hint_bij_de_handdoeken", "hint_de_donkere_ingang"]).na("hier").anders_vanzelf(),
		r.taak("zwem", PLEK, "vanzelf", _zwem).na("rana"),
		r.taak("vraag", PLEK, DE_HOKJES, _vraag, ["hint_bij_de_hokjes", "hint_letters_naast_de_deur"]).na("zwem").zegt("dat_vroeg_baba_ook_al"),
		r.taak("eerste", PLEK, "vanzelf", _eerste).na("vraag"),
		r.taak("tweede", PLEK, "vanzelf", _tweede).na("eerste"),
		r.taak("wieishet", PLEK, "vanzelf", _wie_is_het).na("tweede"),
		r.taak("om", PLEK, DE_HOKJES, _om, ["hint_bij_de_hokjes"]).na("wieishet").zegt("rana_dan_moet_het_er_staan").anders_vanzelf(),
		r.taak("kater", PLEK, "vanzelf", _kater).na("om"),
		r.taak("teen", PLEK, "vanzelf", _teen).na("kater"),
		r.taak("spetter", PLEK, HET_WATER, _spetter).na("teen").zegt("baba_een_teen").anders_vanzelf(),
		r.taak("avond", PLEK, "vanzelf", _avond).na("spetter"),
		r.taak("toren", PLEK, "tik:toren", _toren).na("avond").zegt("daar_kijkt_iemand_naar_zee").anders_vanzelf(),
	])
	await r.slot()

# ------------------------------------------------------------------ de plek: wat er klaarligt als het kind binnenkomt

func _strand() -> void:
	r.opschrift("waslijn", KLEREN, "alles" if r.is_af("kleren") else [])
	r.opschrift("hut", HIER, "alles" if r.is_af("hier") else [0, 1, 2, 4, 5])
	if r.is_af("kater"): r.opschrift("hokjes", KATER, "alles")
	elif r.is_af("om"): _achterkant()
	else: r.opschrift("hokjes", WIE, "alles" if r.is_af("zwem") else [])
	for wie: String in HOKJE: r.opschrift("hokje_" + wie, HOKJE[wie]["woord"], "alles" if r.is_af("open_" + wie) else [0] if r.is_af("zwem") else [], [] if r.is_af("open_" + wie) else [0])
	for l: String in LIGT:
		if r.is_af(l) and not r.reis.haven.binnen.has("strand/" + l): r.reis.haven.binnen["strand/" + l] = {"nr": LIGT[l], "lading": _nu_aan_dek(l)}
		var b := r.zet_bootje(l, LADING[l], LIGT[l], false)
		if l == ZAAJ and b != null: bij = Strand.zayn(r, b)
	for d: String in ["toren", "dana_ver"]: r.wereld.sta_bij(d, Vector2(r.wereld.plek["staan"]["speler"][0], r.wereld.plek["staan"]["speler"][1]))      # die zijn op zee: je dier blijft op het zand
	if r.is_af("avond"):
		Avondzon.zet(r.wereld, AVOND)
		for wie: String in IJSJES: _ijsje(wie)
	_leg_grapjes()
	_lokt()

func _nu_aan_dek(l: String) -> String: return "parasol_open" if l == SJIEN else "wasmand_leeg" if r.is_af("mand") else "wasmand"

## De andere kant van het bord boven de hokjes: "hij" is al wakker, en van "kater" staat alleen Raa er, zonder zijn dubbel-teken.
func _achterkant() -> void: r.opschrift("hokjes", KATER, [0, 1, 3], [3])

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {"toren": ["daar_kijkt_iemand_naar_zee"]}
	if r.is_af("spetter"): r.geen_grapje("toren")            # straks brandt zijn lichtje, en dan duikt hij niet weg
	for d: String in ["waslijn", "wasbord"]: if r.is_af("kleren"): r.grapjes[d] = r.lees_bord.bind(KLEREN)
	if not r.is_af("kleren"): r.grapjes["wasbord"] = _slapen_nog
	r.grapjes["hutbord"] = r.lees_bord.bind(HIER) if r.is_af("hier") else _slapen_nog
	if not r.is_af("hut"): r.grapjes["hut"] = _pufje
	elif r.is_af("rana"):
		r.geen_grapje("hut")                                 # anders staat hij bij een tik weer even overeind
		r.grapjes["hut"] = _nog_eens_hier
	r.grapjes["hokjesbord"] = _draait if r.is_af("kater") else _slapen_nog
	for wie: String in HOKJE:
		if r.is_af("open_" + wie):
			r.geen_grapje("hokje_" + wie)
			r.grapjes["hokje_" + wie] = _deurtje_nog_eens.bind(wie)

# ------------------------------------------------------------------ het winkeltje: alles van hoofdstukje 18 is wakker, en om mee te spelen

const OP_DE_BORDEN := {"winkel": "doekkaan", "kersen": "karaz", "olijven": "zajtoen", "suiker": "soekkar", "ijskar": "kabier", "kruk": "doebb"}

func _winkeltje() -> void:
	for b: String in OP_DE_BORDEN: r.opschrift(b, OP_DE_BORDEN[b], "alles")
	r.grapjes = {"emmer": func() -> void: Winkeltje.zeepbel(r), "knikkerbaan": r.knikker_vrij, "toeter": r.toeter_vrij, "wasbeer": ["groet:wasbeer:marhaban"], "winkelbord": r.lees_bord.bind("doekkaan"),
		"ijskar": r.lees_bord.bind("kabier"), "kruk": r.lees_bord.bind("doebb"), "pot_suiker": r.lees_bord.bind("soekkar"), "pot_kersen": _pot.bind("karaz", "kers"), "pot_olijven": _pot.bind("zajtoen", "olijf")}

## Er rolt een kers of een olijf over de toonbank, en de wasbeer poetst hem na.
func _pot(woord: String, wat: String) -> void:
	if _speelt or not _kan_nu(): return
	_speelt = true
	await r.lees_bord(woord)
	if _kan_nu():
		Winkeltje.vrucht(r, wat)
		await r.pauze(1.3)
		_doe("wasbeer", "poetst", 1400)
		await r.pauze(1.4)
	_speelt = false

# ------------------------------------------------------------------ waar je op kunt tikken

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w
## Speelde dit stuk net nog? Anders komt het kind hier terug in het spel, en dan hoort het eerst waar het verhaal was.
func _net(stuk: String) -> bool: return stuk in r.stappen
## Kan er nu iets leuks tussendoor? Alleen als het verhaal op het kind wacht en niemand praat.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu and r.wachten._raak == null

func _slapen_nog() -> void:
	r.brom()
	r.tussendoor(["die_slapen_nog"])

func _pufje() -> void:
	r._zei_bij.erase("hut")
	r.hoor("hut_puft")

## Er wiebelt iets onder de handdoeken, en daar is ze weer. Zo vaak als het kind wil, ook met haar badpak aan; daarna gaat ze terug naar waar ze stond.
var _speelt := false
func _nog_eens_hier() -> void:
	r._zei_bij.erase("hut")
	if _speelt or not _kan_nu() or _dier("rana") == null or _dier("rana").loopt(): return
	_speelt = true
	var was: Dictionary = r.reis.dieren["rana"].duplicate()
	r.weg("rana")
	r.hoor("zwiep", -6.0)
	await Strand.hut_wiebelt(r)
	if not r.gestopt:
		r.zet("rana", PLEK + "/rana_hut", {"plaat": was["plaat"]} if was.has("plaat") else {})
		r.hoor("plof", -4.0)
		_doe("rana", "juich", 900)
		if _kan_nu(): await r.groet("rana", "anaa_hoenaa")
		else: await r.pauze(0.5)
		if not r.gestopt: await r.loopt("rana", str(was["staplek"]))
		if not r.gestopt and str(was.get("houding", "")) != "": r.houding("rana", str(was["houding"]))
	_speelt = false

## Is er nog een grapje met Rana of een deurtje bezig, dan wacht het verhaal even: anders is ze er niet als ze moet praten.
func _uitgespeeld() -> void: await r.tot(func() -> bool: return not _speelt, 5.0)

## Het deurtje gaat dicht en weer open, en het zegt zelf wie erin ging.
func _deurtje_nog_eens(wie: String) -> void:
	r._zei_bij.erase("hokje_" + wie)
	if _speelt or not _kan_nu(): return
	_speelt = true
	await Strand.deurtje(r, wie, false)
	await r.pauze(0.3)
	if not r.gestopt: await Strand.deurtje(r, wie)
	if _kan_nu(): await r.klank("woord_" + str(HOKJE[wie]["woord"]), true)
	_speelt = false

## Het bord boven de hokjes draait om. De ene kant vraagt, en de andere geeft antwoord.
var _kant := KATER
func _draait() -> void:
	r._zei_bij.erase("hokjesbord")
	if _speelt or not _kan_nu(): return
	_speelt = true
	_kant = WIE if _kant == KATER else KATER
	await Strand.draai(r, func() -> void: r.opschrift("hokjes", _kant, "alles"))
	r.beeld("hokjesbord", "hokjesbord#licht")
	if _kan_nu(): await r.klank("woord_" + _kant, true)
	_speelt = false

# ------------------------------------------------------------------ lokken: er gebeurt iets waar je op wilt tikken

## Op welke taak het verhaal nu wacht ("" = op geen). Zolang het wacht is `_stap` nog de vorige.
func _wacht_op() -> String: return r.wachten._hoofd.naam if r.op_plek() and r.reis.plek == PLEK and r.wachten.wacht_nu and r.wachten._hoofd != null else ""

func _lokt() -> void:
	var w := r.wereld
	var _zelf := self                                        # gaat het kind weg, dan blijft dit script er tot dit rondje klaar is
	var tel := 0.0
	while true:
		await Hoofd.nu.get_tree().process_frame
		if not is_instance_valid(r) or not _hier(w): return
		var q: Array = LOKT.get(_wacht_op(), [])
		if q.is_empty() or _speelt or not _kan_nu() or Hoofd.nu.blad() != null:
			tel = 0.0
			continue
		if r._stil > q[1]:
			r.wachten.dan_maar_vanzelf()
			continue
		tel += r.get_process_delta_time()
		if tel < q[0]: continue
		tel = 0.0
		_lok_met(_wacht_op())

func _lok_met(taak: String) -> void:
	match taak:
		"mand":
			var b := _boot(ZAAJ)
			if b != null: b.hop()
			if is_instance_valid(bij): bij.blij()
			r.hoor("bij_zoemt", -6.0)
		"hut": r.hoor("hut_puft")
		"rana": _knippert()
		"vraag": _achter_de_deur(["hij", "zij"][_beurt % 2])
		"om": r.grapje("hokjesbord")
		"spetter": r.grapje("zee")
		"toren": _glans("toren")
	_beurt += 1
var _beurt := 0

func _knippert() -> void:
	if not r.op_plek(): return
	r.wereld.zet_beeld("hut", "hut#ogen_dicht")
	r.hoor("giechel", -8.0)
	await r.pauze(0.16)
	if r.op_plek() and _wacht_op() == "rana" and r.wachten._raak == null: r.wereld.zet_beeld("hut", "hut#ogen")

## Er rammelt iemand aan zijn deurtje.
func _achter_de_deur(wie: String) -> void:
	r.grapje("hokje_" + wie)
	if wie == "zij": r.hoor("giechel", -4.0)

func _glans(ding: String) -> void:
	if not r.op_plek(): return
	var v: Rect2 = r.wereld.vlak_van(ding)
	for i in 4: r.wereld.deeltjes().glans((v.get_center() + v.size * Vector2(randf_range(-0.4, 0.4), randf_range(-0.4, 0.2))).round(), i * 0.12)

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

## Jij en Stip gaan weer op jullie eigen plek staan: na een tik staan jullie soms ergens anders. Niemand wacht erop.
func _op_je_plek() -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null: r.loop(id, id)

func _goud(woord: String) -> Array: return Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud")

func _boot(l: String) -> Bootje:
	for b in r.bootjes: if is_instance_valid(b) and b.letter == l: return b
	return null

# ------------------------------------------------------------------ 1: wat er al is

func _begin() -> void:
	r.kijk_naar_ons()
	await r.pauze(0.4)
	await r.zeg("rana_riep_hier")

## Allebei de bootjes roept het kind op zee, in welke volgorde het wil; ze leggen aan terwijl het de tweede al roept.
func _boten() -> void:
	r.kijk_naar_ons()
	r.zoom("zee")
	await r.zeg("letters_van_vandaag")
	while not r.gestopt:
		var over: Array = LIGT.keys().filter(func(l: String) -> bool: return not r.is_af(l))
		if over.is_empty(): break
		var l := await r.roep_bootjes(over)
		if l == "": return
		_vaart(l)
		r.af(l)
	await r.tot(func() -> bool: return _varen.is_empty(), 5.0)
	if r.gestopt: return
	r.zoom("")
	await r.pauze(0.4)
	r.zeg("de_was")                                          # het kind mag al tikken

func _vaart(l: String) -> void:
	var b := _boot(l)
	if b == null: return
	_varen.append(l)
	r.reis.haven.binnen["strand/" + l] = {"nr": LIGT[l], "lading": "parasol_open" if l == SJIEN else LADING[l]}
	r.hoor("bootje_vaart")
	await b.vaar(r.punten["boot"]["vaart"][LIGT[l]], VAART_S)
	_varen.erase(l)
	if not r.op_plek() or not is_instance_valid(b): return
	b.z_index = r.wereld.laag(b.position) - 1
	r.hoor("bootje_aan")
	if l == SJIEN: Strand.klapt_open(r, b)
	elif is_instance_valid(bij):
		bij.blij()
		r.hoor("bij_zoemt", -4.0)

# ------------------------------------------------------------------ 2: de waslijn

func _mand() -> void:
	_op_je_plek()
	if is_instance_valid(bij): bij.blij(2.2)
	await Strand.was_vliegt(r, _boot(ZAAJ))
	if r.gestopt: return
	r.brom()                                                 # eerst het bord, en pas als dat stil is de fluistering
	for id: String in ["speler", "maatje"]: _doe(id, "blij", 700)
	await r.pauze(0.6)
	r.zoom("waslijn")
	await r.pauze(1.0)

func _kleren() -> void:
	if not _net("mand"): r.zoom("waslijn")
	await r.fluister(KLEREN, "wasbord")
	r.praten.fluisteraars.erase("wasbord")
	var af: Variant = await _met_hints(r.schrijf_bord.bind(KLEREN, {"wie": ["kind", "tas", "tas", "tas"], "hulp": "hoofd", "al": 4 if r.is_af("kleren_3") else 1 if r.is_af("kleren_0") else 0,
		"na": func(i: int) -> void: r.af("kleren_%d" % i)}))
	if af != true: return
	if await r.lees(KLEREN, false) == "": return
	await r.zeg("thiejaab_dat_zijn_kleren")
	if r.gestopt: return
	r.sluit_bord()
	r.zoom("")
	r.wakker("waslijn")
	r.beeld("wasbord", "wasbord#licht")
	r.hoor("lantaarn")
	r.af("kleren")
	_leg_grapjes()

## Deze letter schrijft het kind uit het hoofd. Blijft het stil, of tikt het op Stip, dan zegt ze waar het kan spieken, en de tweede keer waar het op kan tikken: dan ligt je boekje open bij die
## letter, en laat een tik hem even groot zien (VERHAAL-4, "Hints"). Zoals in hoofdstukje 14.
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

# ------------------------------------------------------------------ 3: Haa

func _puft() -> void:
	r.kijk_naar_ons()
	Strand.puft(r)
	await r.pauze(1.1)
	if r.gestopt: return
	r.kijk_naar("hut")
	r.zeg("wie_puft_daar")                                   # het kind mag al tikken

func _hut() -> void:
	_op_je_plek()
	r.grapjes.erase("hut")
	await _haa_komt()
	if r.gestopt: return
	await r.zeg("hij_heet_haa")
	await r.zeg("hij_zegt_h")
	await r.klank("klank_haa")
	await r.zeg("blaas_op_je_hand")
	await r.zeg("roep_zijn_naam")
	await r.nazeggen(HAA)
	if r.gestopt: return
	r.af("hut")
	await _schrijf_haa()

## De ingang licht op, en wordt de letter.
func _haa_komt() -> void:
	r.zoom("hut")
	Strand.puft(r)
	await r.pauze(0.6)
	Strand.puft(r, false)
	await r.verschijn(HAA, Strand.HAA, true)

## Het kind ging weg voor Haa er stond: hij komt nog eens uit de hut.
func _haa() -> void:
	if _net("hut") and r.is_af("haa"): return
	await _haa_komt()
	await r.zeg("hij_heet_haa")
	await _schrijf_haa()

func _schrijf_haa() -> void:
	r.zoom("")
	await r.naar_het_vlak()
	if (await r.schrijf(HAA, "los", "gleuf", ["een_rondje_helemaal_dicht"])).is_empty(): return
	r.hoor("letter_" + HAA)
	await r.zeg(["geen_lichtjes_helemaal_nieuw", "haa_is_thuis"])
	await r.meeroepen(HAA)
	await r.thuis(HAA)
	if r.gestopt: return
	r.af("haa")
	_leg_grapjes()

# ------------------------------------------------------------------ 4: ik ben hier

func _hier_() -> void:
	r.zoom("hutbord")
	if not r.is_af("hier_3") and not await r.stap_in_het_bord(HIER, 3, {"al": [0, 1, 2, 4, 5], "zinnen": ["een_hand_dan_twee_rondjes"]}): return
	if not await r.schrijf_bord(HIER, {"wie": ["er", "er", "er", "kind", "er", "er"], "hulp": "gleuf", "al": 6 if r.is_af("hier_3") else 0, "na": func(i: int) -> void: if i == 3: r.af("hier_3")}): return
	r._deed[HIER] = true
	if await r.lees_twee(HIER, 1) == "": return
	await r.pauze(0.3)
	if r.gestopt: return
	r.sluit_bord()
	r.zoom("")
	r.wakker("hut")
	r.beeld("hutbord", "hutbord#licht")
	r.hoor("lantaarn")
	Strand.ogen(r)                                           # uit het donker komen twee ogen
	r.kijk_naar("hut")
	r.af("hier")
	_leg_grapjes()

func _rana() -> void:
	_op_je_plek()
	await Strand.hut_valt(r, func() -> void: r.springt("rana", Vector2(155, 236), "rana_hut"))
	if r.gestopt: return
	for id: String in ["speler", "maatje"]: _doe(id, "schrik", 500)
	await r.groet("rana", "anaa_hoenaa")
	await _zeg(["ik_ben_hier_dat_riep_ze", "rana_dat_is_mijn_zin"])
	if r.gestopt: return
	r.kijk_naar("hutbord")                                   # ze kijkt naar jou, en dan naar het bord, en ze glimt
	if _dier("rana") != null: _dier("rana").kijk_naar(r.wereld.vlak_van("hutbord").get_center())
	_glans("hutbord")
	await r.pauze(0.8)
	await _zeg("rana_laat_maar_staan")
	if r.gestopt: return
	r.af("rana")                                             # hier kan een kind ook stoppen
	_leg_grapjes()

# ------------------------------------------------------------------ 5: hij en zij

## Ze grist haar badpak van de lijn en duikt het gele hokje in, en achter haar langs verdwijnt er nog iets in het blauwe.
func _zwem() -> void:
	_op_je_plek()
	await _zeg("rana_ik_ga_zwemmen")
	if r.gestopt: return
	r.wereld.zet_beeld("hokje_zij", "hokje_zij#open")
	await r.loopt("rana", "rana_hokje")
	if r.gestopt: return
	var erin := func() -> void:
		await r.pauze(Strand.VLIEGT)
		r.weg("rana")
	erin.call()
	await Strand.omkleden(r)
	await r.pauze(0.3)
	if r.gestopt: return
	r.zoom("hokjes")
	r.hoor("giechel")
	await r.pauze(0.6)
	r.wakker("hokjes")
	r.beeld("hokjesbord", "hokjesbord#licht")
	r.hoor("lantaarn")
	for wie: String in HOKJE: await r.wek_op("hokje_" + wie, [0])
	if r.gestopt: return
	r.zoom("")                                               # wacht het verhaal op een tik, dan zie je ook jou en Stip, en waar ze naar wijst
	r.kijk_naar("hokjesbord")
	r.zeg("dat_vroeg_baba_ook_al")                           # het kind mag al tikken

## Een tik op een deurtje telt ook: dan hoor je eerst wie erachter zit.
func _vraag() -> void:
	var op: String = r.wachten._op
	_op_je_plek()
	r.zoom("hokjes")
	if op == "hokje_hij": await r.zeg("baba_bezet")
	elif op == "hokje_zij":
		r.hoor("giechel")
		await r.pauze(0.7)
	if r.gestopt: return
	r.toon_bord(WIE, _goud(WIE))
	await r.pauze(0.4)
	r._deed[WIE] = true                                      # blijft het kind stil, dan hoeft het hier niets te schrijven: dat doet het hierna nog vier keer
	if await r.lees_twee(WIE, 1) == "": return
	await r.zeg("man_hoewa_wie_is_het")
	if r.gestopt: return
	r.sluit_bord()

## Op allebei de deurtjes staat Haa, en dan een gat. Welke letter het kind schrijft, die gaat het eerst open.
func _eerste() -> void:
	r.zoom("hokjes")
	var wie := "hij" if r.is_af("schreef_hij") else "zij" if r.is_af("schreef_zij") else ""
	if wie == "":
		var l := await r.vul_het_gat("hoewa", 1, {"ook": {"jaa": "hieja"}, "hulp": "pijlen", "meteen": true, "plaatjes": {"waaw": "hij", "jaa": "zij"}, "anders": "bord_wacht_op_waaw_of_jaa",
			"zinnen": ["waaw_of_jaa", "wie_er_eerst_uit_komt"]})
		if l == "": return
		wie = VAN[l]
		r.af("schreef_" + wie)
	else: r.toon_bord(HOKJE[wie]["woord"], _goud(HOKJE[wie]["woord"]))
	await _lees_het_deurtje(wie)

func _tweede() -> void:
	r.zoom("hokjes")
	var wie := "zij" if r.is_af("open_hij") else "hij"
	if not await r.schrijf_bord(HOKJE[wie]["woord"], {"wie": ["er", "kind"], "hulp": "pijlen", "al": 2 if r.is_af("schreef_" + wie) else 0, "zinnen": [[], ["daar_wacht_er_nog_een"]], "na": func(i: int) -> void: if i == 1: r.af("schreef_" + wie)}): return
	await _lees_het_deurtje(wie)

## Het kind leest wat er op de deur staat, het deurtje zegt het na, en vliegt open.
func _lees_het_deurtje(wie: String) -> void:
	var h: Dictionary = HOKJE[wie]
	r._deed[h["woord"]] = true
	await r.zeg("nu_jij")
	if await r.lees(h["woord"], false) == "": return
	r.sluit_bord()
	r.wakker("hokje_" + wie)
	var komt := func() -> void:
		await r.pauze(0.12)
		r.zet(h["dier"], "%s/%s_hokje" % [PLEK, h["dier"]], {"plaat": h["plaat"]})
		_doe(h["dier"], "juich" if wie == "zij" else "schrik", 700)
	komt.call()
	await Strand.deurtje(r, wie)
	r.hoor("ster")
	for id: String in ["speler", "maatje"]: _doe(id, "blij", 700)
	await r.pauze(0.5)
	await r.zeg(h["zin"])
	if r.gestopt: return
	r.af("open_" + wie)
	_leg_grapjes()

# ------------------------------------------------------------------ 6: hij is een kater

func _wie_is_het() -> void:
	r.zoom("hokjes")
	r.kijk_naar_ons()
	if _dier("rana") != null and _dier("baba") != null: _dier("rana").kijk_naar(_dier("baba").voet())
	await r.pauze(0.5)
	await r.groet("rana", "man_hoewa")
	await _zeg("baba_ik_ben_het")
	if r.gestopt: return
	r.zoom("")
	r.kijk_naar("hokjesbord")
	r.zeg("rana_dan_moet_het_er_staan")                      # het kind mag al tikken

func _om() -> void:
	await _uitgespeeld()
	_op_je_plek()
	r.zoom("hokjes")
	await Strand.draai(r, _achterkant)
	await r.pauze(0.3)

func _kater() -> void:
	r.zoom("hokjes")
	if not await r.schrijf_bord(KATER, {"wie": ["er", "er", "kind", "teken"], "hulp": "pijlen", "al": 4 if r.is_af("kater_3") else 3 if r.is_af("kater_2") else 0, "na": func(i: int) -> void: r.af("kater_%d" % i),
		"zinnen": [[], [], [], ["twee_kuiltjes_rollen"]]}): return
	r._deed[KATER] = true
	if await r.lees_twee(KATER, 1) == "": return
	await r.zeg("hij_is_een_kater")
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("hokjes")
	r.beeld("hokjesbord", "hokjesbord#licht")
	r.hoor("lantaarn")
	r.af("kater")
	_leg_grapjes()

## Een teen. Meer niet. Hij loopt met zijn ogen dicht naar de zee.
func _teen() -> void:
	r.zoom("hokjes")
	await _zeg(["rana_katers_en_water", "baba_een_teen"])
	if r.gestopt: return
	r.zoom("")
	await r.samen([r.loopt.bind("rana", "rana_zee"), r.loopt.bind("baba", "baba_zee")])
	if r.gestopt: return
	r.houding("baba", "dicht")
	r.kijk_naar("zee")

## Jij spettert hem een klein beetje nat. Dan steekt hij er een teen in, en springt Dana.
func _spetter() -> void:
	await _uitgespeeld()
	r.zoom("teen")
	Strand.spetter(r)
	r.houding("baba", "")
	_doe("baba", "schrik", 600)
	_doe("rana", "juich", 900)
	r.hoor("giechel", -4.0)
	await r.pauze(0.9)
	r.houding("baba", "teen")
	r.hoor("plonsje")
	await r.pauze(0.9)
	await Strand.dana(r)
	if r.gestopt: return
	r.houding("baba", "")
	r.zet("baba", "", {"plaat": "baba@nat"})
	_doe("rana", "juich", 900)
	await r.pauze(1.0)                                       # hij is helemaal nat, en iedereen kijkt
	await _zeg("baba_het_valt_mee")
	_doe("baba", "blij", 900)
	await r.pauze(0.5)

# ------------------------------------------------------------------ 7: de zon zakt

func _avond() -> void:
	_leg_grapjes()
	_op_je_plek()
	r.zoom("")
	_zon_zakt()
	await r.samen([r.loopt.bind("rana", "rana"), r.loopt.bind("baba", "baba")])
	for wie: String in IJSJES:                               # iedereen een ijsje
		_ijsje(wie)
		r.hoor("plop", -6.0)
		await r.pauze(0.12)
	await _zeg(["baba_binnen_te_warm", "baba_we_slapen_op_het_dak", "rana_jij_ook_baba"])
	if r.gestopt: return
	_doe("baba", "schrik", 900)                              # hij slikt
	r.hoor("slok")
	await r.pauze(0.8)
	if not r.op_plek(): return
	r.kijk_naar("toren")
	if r.wereld.ruim(): r.zoom("toren")                      # op een tablet steekt hij anders boven uit beeld
	_glans("toren")

## Ieder een klein bakje uit het winkeltje, voor zijn poten in het zand.
const IJSJES := {"speler": [-15, 3, 1], "maatje": [15, 2, 3], "rana": [-20, 5, 0], "baba": [-16, 7, 2]}      ## zoveel naast zijn voet, en welke smaak
func _ijsje(wie: String) -> void:
	var d := _dier(wie)
	if d == null: return
	var q := Platen.ding(WINKEL, "ijsje#%d" % IJSJES[wie][2])
	var s := Sprite2D.new()
	s.name = "ijsje_" + wie
	s.texture = q.tex
	s.centered = false
	s.offset = q.schuif
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.position = Platen.op_plek(r.wereld.plek, r.wereld.plek["staan"][wie][0], r.wereld.plek["staan"][wie][1]) + Vector2(IJSJES[wie][0], IJSJES[wie][1])
	s.z_index = r.wereld.laag(s.position) + 1
	r.wereld.toneel().add_child(s)

func _zon_zakt() -> void:
	var z := Avondzon.zet(r.wereld, 0.0)
	if z == null: return
	if Hoofd.rust: z.hoe = AVOND
	else: z.create_tween().tween_property(z, "hoe", AVOND, 3.0)

func _toren() -> void:
	r.grapjes.erase("toren")
	await _uitgespeeld()
	_op_je_plek()
	r.zoom("toren")
	Strand.lichtje(r)
	r.hoor("lantaarn")
	await r.pauze(0.5)
	await r.zeg(["hij_is_altijd_alleen", "weet_hij_waar_wij_zijn"])
	r.zoom("")

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier := Platen.punten(PLEK)
	var uit := Reis.vooruit([PLEK, WINKEL], ["wasbeer", "rana", "rana@zwem", "baba@zwem", "baba@nat", "zayn"])
	uit.append_array(Roepen.vooruit([], hier, [["waslijn", KLEREN], ["hut", HIER], ["hokjes", WIE], ["hokjes", KATER], ["hokje_hij", "hoewa"], ["hokje_zij", "hieja"]]))
	uit.append(func(bij_: Control) -> void: bij_.add_child(LetterFiguur.maak(HAA, float(hier["hut"]["hoog"]))))
	uit.append(func(bij_: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij_.size)["vlak"].size.round()
		bij_.add_child(v)
		v.vraag(HAA, "los", "gleuf"))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 60.0, 34.0, 17.0]: TekenVlak.plaat(HAA + "_los", hoog))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([KLEREN, HIER, "hieja", KATER]))
	uit.append_array(load("res://kern/regie/tuin_gat.gd").klaar(["hoewa", "hieja"]))
	for woord: String in [KLEREN, HIER, WIE, KATER]: uit.append(func(bij_: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij_.size)["bord"]
		bij_.add_child(b)
		b.zet(woord, Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud")))
	for plaatje: String in ["kleren", "hij", "zij", "kater"]: uit.append(func(bij_: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat("licht", plaatje).tex
		bij_.add_child(t))
	for namen: Array in [["bootje_vaart", "bootje_aan", "bij_zoemt", "wapper"], ["hut_puft", "letter_haa", "doek", "giechel"], ["hokje_open", "hokje_dicht", "krak", "lantaarn"], ["splasj", "plonsje", "slok", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
