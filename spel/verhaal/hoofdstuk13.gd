# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 13, het derde van verhaal 3. De markt: Miem en Sien. Wat er gebeurt staat in docs/VERHAAL-3.md, bij hoofdstukje 3; de nummers hieronder zijn die van de stappen daar.
## Het speelt helemaal op de markt. Tot het bord van de haan af is slaapt alles; daarna mag het kind zelf weten waar het begint: bij de dadels (5 en 6) of bij de vis (7 en 8).
## Let op: op het bord van de viskraam komt Sien altijd als laatste. Staat hij in goud naast Miem zonder Kaaf erachter, dan staat er vergif (test_h13_borden.gd). Daarom "volgorde", en daarom wordt
## een letter hier nooit met r.wek() wakker: die wekt hem op elk bord tegelijk.

const JAA := "jaa"
const WAAW := "waaw"
const MIEM := "miem"
const SIEN := "sien"
const LIGT := {JAA: 0, WAAW: 1}
const LADING := {JAA: "viskist", WAAW: "mand"}
const GOUD: Array[String] = ["goud", "goud", "goud"]
const DOEK := ["tik:doek", "tik:dadelkraam", "tik:dadelkraambord", "tik:masker"]
const HAAN := ["dier:haan", "tik:haanbord", "tik:kratten"]
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder (INF = niet: daar komen de hints).
const LOKT := {"haan": [2.2, 6.5], "grom": [3.4, INF], "masker": [2.6, 6.0], "luipaard": [4.0, INF], "pan": [3.4, INF], "allebei": [1.8, 6.0], "mand": [1.5, 6.0]}
const SNURKT := 7.0                    ## s: zo vaak hoor je de leeuw, heel ver weg, tot het dag is
const KIEST_S := 14.0                  ## s stil bij het bord van de dadelkraam, als het mag en niet hoeft: dan staat er weer dadels
const LUIPAARD_S := 3.0                ## s: zo lang blijven de luiken dan dicht
const TA_NA := 6.5                     ## s stil bij de lichtjes: dan zeggen de dadels het nog eens. Zonder dat moet het kind onthouden wat het hoorde
const HINT_NA: Array[float] = [11.0, 27.0, 44.0]      ## s stil bij de lichtjes: "Kijk eens in je boekje." "Bij de letters met lichtjes boven."
const BIJ_DE_PAN := {"speler": Vector2(19.25, 30.75), "maatje": Vector2(1.75, 41.25)}      ## voxels: jullie staan er zo naast dat de gouden stip van Stip niet achter jou verdwijnt
const ACHTER_JE := Vector2(-10.0, -1.0) ## voxels: zo ver achter jou staat Stip als ze ergens van schrikt. Je ziet haar nog: ze gluurt langs je heen

var r: Regie
var _varen: Array[String] = []         ## deze bootjes zijn er nog onderweg

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {"markt": _markt}
	if r.van_voren():
		r.zet("haan", "markt/haan", {"houding": "open"})
		r.sluit("grotetrap", "nog_niet_klaar")
	await r.begin("markt")
	await r.taken([
		r.taak("begin", "markt", "vanzelf", _begin),
		r.taak("haan", "markt", HAAN, _haan).na("begin").zegt("waar_is_de_haan").anders_vanzelf(),
		r.taak("boten", "markt", "vanzelf", _boten).na("haan"),
		r.taak("laden", "markt", "vanzelf", _laden).na("boten"),
		r.taak("grom", "markt", DOEK, _grom, ["hint_bij_de_kramen", "hint_doek_met_vlekken"]).na("laden").zegt("daar_gromt_iets").tenzij(func() -> bool: return r.is_af("masker")),      # (in een spel van eerder was dit een stuk met het volgende)
		r.taak("masker", "markt", ["tik:moenier", "tik:kraamplankje"], _moenier, ["hint_bij_de_kramen", "hint_bij_de_grijze_muis"]).na("grom").zegt("wie_zegt_daar_mmm").anders_vanzelf(),
		r.taak("jawm", "markt", "vanzelf", _jawm).na("masker"),
		r.taak("dag", "markt", "vanzelf", _dag).na("jawm"),
		r.taak("luipaard", "markt", DOEK, _luipaard, ["hint_bij_de_kramen", "hint_doek_met_vlekken"]).na("dag").zegt("haan_wat_verkopen_we"),
		r.taak("nee", "markt", "vanzelf", _nee).na("luipaard"),
		r.taak("lichtjes", "markt", "vanzelf", _lichtjes).na("nee"),
		r.taak("dadels", "markt", "vanzelf", _dadels).na("lichtjes"),
		r.taak("pan", "markt", ["tik:pan", "tik:viskraam", "tik:viskraambord"], _pan, ["hint_bij_de_kramen", "hint_iets_dat_sist"]).na("dag").zegt("hoor_je_die_pan"),
		r.taak("samak", "markt", "vanzelf", _samak).na("pan"),
		r.taak("allebei", "markt", HAAN, _allebei).na(["dadels", "samak"]).anders_vanzelf(),
		r.taak("mand", "markt", "tik:mand", _mand).na("allebei").anders_vanzelf(),
	])
	await r.slot()

# ------------------------------------------------------------------ de plek: wat er klaarligt als het kind binnenkomt

func _markt() -> void:
	if r.is_af("jawm"): r.opschrift("haan", "jawm", "alles")
	else: r.opschrift("haan", "jawm", [0, 1] if r.is_af("laden") else [], [1])      # het rondje op Waaw schrijft het kind straks
	r.opschrift("viskraam", "samak", "alles" if r.is_af("samak") else [1] if r.is_af("masker") else [])
	if r.is_af("lichtjes"): r.opschrift("dadelkraam", "tamr", "alles")
	else: r.opschrift("dadelkraam", "namir", "alles" if r.is_af("luipaard") else [0, 2])
	if r.is_af("laden"): _hang_maa()
	r.beeld("moenier", "moenier#rust" if r.is_af("masker") else "moenier#kauwt" if r.is_af("grom") else "niets", r.is_af("masker") or r.is_af("grom"))      # hij blijft zitten waar hij zit, ook als de luiken dichtklappen
	for l: String in LIGT:
		if r.is_af(l): r.reis.haven.binnen["markt/" + l] = {"nr": LIGT[l], "lading": "leeg" if r.is_af("laden") else LADING[l]}
		r.zet_bootje(l, LADING[l], LIGT[l], false)
	Marktdag.geluid(r)
	r.naamdier("markt/dana", "daanaa", "dana_naam")
	_leg_grapjes()
	_lokt()

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {}
	for d: String in ["haanbord", "viskraambord", "dadelkraambord"]: r.grapjes[d] = _slapen_nog
	if not r.is_af("dag"):
		r.grapjes["luik"] = ["die_wachten_op_de_haan"]
		r.geen_grapje("scherm_dadel")
	else:
		r.geen_grapje("luik")
		if r.op_plek(): r.wereld.gegevens.get("zinnen", {}).erase("scherm_dadel")
	if r.is_af("dag"): r.grapjes["haan"] = _haan_kraait
	if r.is_af("jawm"): r.grapjes["haanbord"] = r.lees_bord.bind("jawm")
	if r.is_af("samak"): r.grapjes["viskraambord"] = r.lees_bord.bind("samak")
	if r.is_af("dadels"): r.grapjes["dadelkraambord"] = _kies_nog_eens
	if r.is_af("masker"): r.naamdier("markt/moenier", "moenier", "moenier_naam")
	if r.is_af("mand"): r.grapjes["mand"] = _krab
	elif r.is_af("masker"): r.grapjes["mand"] = r.ding_zegt.bind("mand", "maa")
	else: r.grapjes["mand"] = func() -> void:
		r._zei_bij.erase("mand")
		r.hoor("brom")

func _slapen_nog() -> void:
	r.brom()
	r.tussendoor(["die_slapen_nog"])

## Het is dag, dus nu kraait hij ook zomaar: zo vaak als het kind op hem tikt.
var _kraait := false
func _haan_kraait() -> void:
	r._zei_bij.erase("haan")
	if _kraait or not _kan_nu() or _dier("haan") == null: return
	_kraait = true
	_doe("haan", "kraai", 2900)
	await r.pauze(0.5)
	if _kan_nu(): r.hoor("haan_kraait", -4.0)
	await r.pauze(2.4)
	_kraait = false

## Het halve bordje aan de dichte mand. Miem en Alif worden vlak na elkaar wakker, als Miem thuis is: een van de twee alleen zegt niets.
func _hang_maa() -> void: r.opschrift("mand", "maa", "alles" if r.is_af("masker") else [])

# ------------------------------------------------------------------ lokken: er gebeurt iets waar je op wilt tikken

func _lokt() -> void:
	var w := r.wereld
	var tel := 0.0
	var snurk := SNURKT * 0.6
	var keer := 0
	while true:
		await r.get_tree().process_frame
		if not _hier(w): return
		snurk += r.get_process_delta_time()
		if snurk > SNURKT and not r.is_af("dag") and r._stap != "dag" and r._spreekt == "" and r._wacht["soort"] in ["", "tik"] and not r._bord_praat:
			snurk = 0.0
			r.hoor("snurk_reus_ver", -8.0)
		var q: Array = LOKT.get(r._stap, [])
		if q.is_empty() or not r.wachten.wacht_nu or r.bezig() or Hoofd.nu.blad() != null:
			tel = 0.0
			continue
		if r._stil > q[1]:
			r.wachten.dan_maar_vanzelf()
			continue
		tel += r.get_process_delta_time()
		if tel < q[0]: continue
		tel = 0.0
		keer += 1
		match r._stap:
			"haan", "allebei": _wipt("haan")
			"mand": _wiebel()
			"grom": _gromt()
			"masker": r.hoor("muis_mmm", -3.0)
			"luipaard", "pan":                               # wat er nog open is, om en om
				if r.is_af("luipaard") or keer % 2 == 0 and not r.is_af("pan"): r.hoor("pan_sist", -5.0)
				else: _gromt()

func _gromt() -> void:
	r.hoor("grom", -4.0)
	if _dier("maatje") != null: _doe("maatje", "schrik", 350)

func _wipt(wie: String) -> void: if _dier(wie) != null: _dier(wie).opdracht("spring", true)

func _wiebel() -> void:
	r.hoor("klop", -6.0)
	r.toon("mand", [{"beeld": "mand#wiebel0", "ms": 120}, {"beeld": "mand#wiebel1", "ms": 120}, {"beeld": "mand#wiebel0", "ms": 120}, {"beeld": "mand", "ms": 60}])

# ------------------------------------------------------------------ hulpjes

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
## Even zo, en zonder dat de reis het onthoudt.
func _sta(wie: String, zo: String) -> void: if _dier(wie) != null: _dier(wie).houding = zo
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w
func _daar(w: int) -> bool: return r.op_plek() and r.wereld.get_instance_id() == w      # hetzelfde, voor een stukje code dat blijft wachten
func _net(stuk: String) -> bool: return stuk in r.stappen
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu and r.wachten._raak == null

func _boot(l: String) -> Bootje:
	for b in r.bootjes: if is_instance_valid(b) and b.letter == l: return b
	return null

## Praten, en iedereen kijkt naar wie er praat. De haan kijkt zelf nooit: hij leest.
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
		if d.loopt() or d.houding != "" or id == "haan": continue
		if id == wie and id == "maatje": d.draai(0)
		elif id != wie: d.kijk_naar(hij.voet())

## Jij en Stip gaan weer op jullie eigen plek staan. Niemand wacht erop.
func _op_je_plek() -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null: r.loop(id, id)

## Nabil loopt met zijn kist, elke keer wat krommer. (r.loopt zet zijn houding af: dan liep hij rechtop.)
func _sjokt(waar: String, zo: String) -> void:
	var d := _dier("nabil")
	if d == null: return
	d.houding = zo
	r.reis.dieren["nabil"].merge({"plek": "markt", "staplek": waar, "houding": zo}, true)
	await r.wereld.loop("nabil", waar)

# ------------------------------------------------------------------ 1: de haan

func _begin() -> void:
	await r.pauze(0.5)
	r.hoor("snurk_reus_ver", -6.0)
	await r.pauze(0.9)
	r.kijk_naar("kratten")
	r.zeg("waar_is_de_haan")                                 # het kind mag al tikken

func _haan() -> void:
	r.houding("haan", "")
	_doe("haan", "schrik", 450)
	await r.pauze(0.3)
	await _zeg(["haan_is_het_al_dag", "kijk_dan_de_zon_schijnt"])
	r.houding("haan", "bord")
	await _zeg("haan_ik_lees")
	r.brom()                                                 # daar slaapt alles
	await r.pauze(0.9)
	r.houding("haan", "")

# ------------------------------------------------------------------ 2: wat er al is

## Allebei de bootjes roept het kind op zee; ze leggen aan terwijl het de tweede al roept.
func _boten() -> void:
	r.kijk_naar_ons()
	r.zoom("zee")
	await r.zeg("twee_letters_van_zijn_bord")
	while not r.gestopt:
		var over: Array = LIGT.keys().filter(func(l: String) -> bool: return not r.is_af(l))
		if over.is_empty(): break
		var l := await r.roep_bootjes(over)
		if l == "": return
		_vaart(l)
		r.af(l)

func _vaart(l: String) -> void:
	var b := _boot(l)
	if b == null: return
	_varen.append(l)
	r.reis.haven.binnen["markt/" + l] = {"nr": LIGT[l], "lading": LADING[l]}
	r.hoor("bootje_vaart")
	await b.vaar(r.punten["boot"]["vaart"][LIGT[l]], 2.8)
	_varen.erase(l)
	if not r.op_plek() or not is_instance_valid(b): return
	b.z_index = r.wereld.laag(b.position) - 1
	r.hoor("bootje_aan")
	if _varen.is_empty() and r.is_af(JAA) and r.is_af(WAAW): r.grapje("dana")      # ver weg springt Dana: niemand zegt er iets van

func _laden() -> void:
	r.zoom("")
	r.loop("maatje", "stip_viskraam")                        # anders loopt Nabil over haar heen
	await r.samen([_nabil_zoekt, _mand_aan_wal])
	if r.gestopt: return
	_nabil_wacht()
	# 3. Daar gromt iets
	r.beeld("doek", "doek#beweegt", true)
	r.hoor("grom")
	await _schrikt_van_grom()
	r.zeg("daar_gromt_iets")

func _ligt_aan(l: String) -> Bootje:
	await r.tot(func() -> bool: return not l in _varen, 4.0)
	return _boot(l) if r.op_plek() else null

func _mand_aan_wal() -> void:
	var b := await _ligt_aan(WAAW)
	if b == null: return
	await r.uitladen(b, "mand")
	if r.gestopt: return
	_hang_maa()
	for i in 2: await r.wek_op("haan", [i])                  # Jaa, en dan Waaw: van voren naar achteren

## Nabil tilt zijn kist van het dek, houdt zijn neus bij elk bord, en schudt zijn kop: nergens staat waar die hoort.
func _nabil_zoekt() -> void:
	var b := await _ligt_aan(JAA)
	if b == null: return
	b.lading = "leeg"
	r.reis.haven.binnen["markt/" + JAA]["lading"] = "leeg"
	r.zet("nabil", "markt/nabil_boot", {"plaat": "nabil@kist"})
	r.hoor("druppel")
	await r.springt("nabil", b.dek(), "nabil_boot")
	for waar: String in ["nabil_vis", "nabil_dadel"]:
		await _sjokt(waar, "")
		if r.gestopt or _dier("nabil") == null: return
		_sta("nabil", "snuft")
		r.hoor("slurf", -6.0)
		await r.pauze(0.5)
		_sta("nabil", "")
		if _dier("nabil") != null: await r.praten._schud(_dier("nabil"))

## Hij gaat achteraan staan, met zijn gezicht naast de haan. Daar wacht het verhaal niet op.
func _nabil_wacht() -> void:
	await _sjokt("nabil_boot", "")
	if _dier("nabil") != null and not r.is_af("masker"): _dier("nabil").draai(3)

## Stip zit meteen achter jouw oren.
func _schrikt_van_grom() -> void:
	_doe("maatje", "schrik", 500)
	r.loop("speler", "speler")
	await r.pauze(0.35)
	if not r.op_plek(): return
	await r.wereld.loop("maatje", r.wereld.staplek("speler") + ACHTER_JE)

# ------------------------------------------------------------------ 3: het masker, en Moenier

func _grom() -> void:
	r.zoom("dadelkraam")
	await r.pauze(0.4)
	r.beeld("doek", "doek#ligt")
	await r.toon("masker", r.kade["valt"]["masker_op"])
	_doe("speler", "schrik", 450)
	await r.pauze(0.3)
	await r.zeg("maar_een_masker")
	await r.toon("masker", r.kade["valt"]["masker_weg"])
	r.zoom("moenier")
	r.beeld("moenier", "moenier#kauwt", true)
	r.hoor("muis_mmm")
	await r.pauze(0.7)
	if r.gestopt: return
	r.zeg("wie_zegt_daar_mmm")                               # het kind mag al tikken

func _moenier() -> void:
	r.zoom("moenier")
	r.beeld("moenier", "moenier#kijkt")
	r.hoor("muis_mmm")
	await r.zeg("dat_is_moenier")
	await r.verschijn(MIEM, "moenier")
	r.beeld("moenier", "moenier#rust", true)
	await r.zeg(["hij_heet_miem", "hij_zegt_m", "roep_zijn_naam"])
	await r.nazeggen(MIEM)
	await r.naar_het_vlak()
	r.zoom("")
	if (await r.schrijf(MIEM, "los", "gleuf", ["eerst_rond_dan_zijn_staart"])).is_empty(): return
	r.hoor("letter_" + MIEM)
	await r.zeg("miem_is_thuis")
	await r.meeroepen(MIEM)
	await r.thuis(MIEM)
	await r.samen([r.wek_op.bind("viskraam", [1]), r.wek_op.bind("mand", [0, 1])])
	_op_je_plek()
	r.naamdier("markt/moenier", "moenier", "moenier_naam")

# ------------------------------------------------------------------ 4: het bord van de haan

## Wat het kind op een bord schreef is bewaard: wie wegging gaat daar verder.
func _jawm() -> void:
	r.grapjes["mand"] = r.ding_zegt.bind("mand", "maa")
	_nabil_weg()
	await _zeg("haan_maak_het_af")
	await r.fluister("jawm", "haanbord")
	if not await r.schrijf_bord("jawm", {"wie": ["er", "er" if r.is_af("rondje") else "teken", "kind"], "al": 3 if r.is_af("jawm_miem") else 0, "hulp": "pijlen", "streepje": "hoofd", "zinnen": [[], [], ["waaw_krom_miem_recht"]],
		"na": func(i: int) -> void: r.af(["", "rondje", "jawm_miem"][i])}): return
	r._deed["jawm"] = true
	if await r.lees("jawm", false) == "": return
	await r.pauze(0.5)
	r.sluit_bord()
	r.wakker("haan")
	r.beeld("haanbord", "haanbord#licht")
	r.hoor("lantaarn")

## Achter de kramen langs, al een beetje krom, en het beeld uit.
func _nabil_weg() -> void:
	if _dier("nabil") == null: return
	await _sjokt("nabil_links", "sip")
	if not r.gestopt: r.weg("nabil")

func _dag() -> void:
	r.weg("nabil")
	_sta("haan", "kraaiA")                                   # hij haalt diep adem
	await r.pauze(0.7)
	_sta("haan", "")
	await r.groet("haan", "jaa_naas")
	_sta("haan", "kraait")
	await _zeg("haan_kukelekuuu")
	_sta("haan", "")
	r.grapjes.erase("luik")
	r.geen_grapje("luik")
	r.kijk_naar("luik")
	if not await r.lok("tik:luik", _luik_kiert): return      # jij doet het eerste open
	await Marktdag.open(r)
	_doe("maatje", "juich", 900)
	_doe("speler", "blij", 900)
	await r.pauze(0.4)                                       # eerst zijn de luiken stil
	await r.laat_horen("gaap", 1.5, 0.0)                     # van ver, maar je hoort hem boven de markt uit; en het gesnurk is uit
	if r.gestopt: return
	await r.zeg("de_leeuw_is_uitgeslapen")
	if r.gestopt: return
	r.af("dag")
	_leg_grapjes()
	_nu_de_kramen()
	_kijk_naar("haan")
	r.zeg("haan_wat_verkopen_we")

func _luik_kiert() -> void:
	r.hoor("krak", -4.0)
	r.toon("luik", [{"beeld": "luik#kier", "ms": 500}, {"beeld": "luik#knipper", "ms": 120}, {"beeld": "luik#kier", "ms": 260}, {"beeld": "luik#dicht", "ms": 60}])

## Onder het doek beweegt iets, en de pan sist: wat er nog moet laat zich zien en horen.
func _nu_de_kramen() -> void:
	if not r.is_af("luipaard"): r.beeld("doek", "doek#beweegt", true)
	if not r.is_af("pan"): r.beeld("pan", "pan#sis", true)

# ------------------------------------------------------------------ 5: de luipaard

func _luipaard() -> void:
	r.beeld("doek", "doek#ligt")
	r.kijk_naar("dadelkraambord")
	await r.tot(r._vrij)                                     # wie vlug tikt hoort de haan eerst uitpraten
	await r.wek_op("dadelkraam", [1])
	await r.pauze(0.3)
	if r.gestopt: return
	r.kijk_naar_ons()
	r.toon_bord("namir", GOUD)                               # wat er staat zegt het bord zelf
	await r.pauze(0.4)
	if r.gestopt: return
	await r.bord.lees_voor()
	await r.pauze(0.3)
	await r.zeg("haan_verse_luipaard")
	if r.gestopt: return
	r.sluit_bord()
	await Marktdag.dicht(r)
	r.hoor("grom")
	r.beeld("doek", "doek#beweegt", true)
	_doe("maatje", "schrik", 500)
	await r.pauze(0.6)

func _nee() -> void:
	await r.zeg("zeg_maar_nee")
	if not await r.bord_uit_de_tas("deksel", "laa"): return
	if await r.lees("laa", false) == "": return
	await r.bord_in_de_tas()
	r.zeg("haan_verse_nee")
	await r.pauze(1.6)
	_doe("haan", "schrik", 700)                              # halverwege schrikt hij er zelf van
	await r.tot(r._vrij)
	await r.toon("pit", r.kade["valt"]["pit"])
	await r.zeg("luipaarden_eten_geen_pitten")

# ------------------------------------------------------------------ 5 en 6: een lichtje, of twee?

func _lichtjes() -> void:
	r.kijk_naar_ons()
	r.beeld("doek", "doek#ligt")
	if r.is_af("twee"):                                      # het kind koos al, en ging toen weg
		r.toon_bord("tamr", GOUD)
		await r.pauze(0.4)
	else:
		r.toon("doek", [{"beeld": "doek#beweegt0", "ms": 160}, {"beeld": "doek#beweegt1", "ms": 160}, {"beeld": "doek#beweegt0", "ms": 160}, {"beeld": "doek#ligt", "ms": 60}])
		await r.klank("stuk_ta")                             # de dadels zelf, van onder het doek
		if r.gestopt: return
		var bezig := [true]
		_hints_bij_de_lichtjes(bezig)
		await r.kies_puntje("tamr", 0, {"tandje": true, "kaal": [1], "anders": {"noen": "namir"}, "zinnen": ["een_of_twee_lichtjes"], "zeg": _weer_een_luipaard})
		bezig[0] = false
		if r.gestopt or r.bord == null: return
		r.af("twee")
	r._deed["tamr"] = true                                   # het kind zette zelf de lichtjes: dan hoeft een stil kind die letter niet nog eens te schrijven
	if await r.lees("tamr", false) == "": return
	await r.zeg("tamr_dat_zijn_dadels")
	if r.gestopt: return
	r.sluit_bord()
	r.opschrift("dadelkraam", "tamr", "alles")
	r.beeld("dadelkraambord", "dadelkraambord#licht")
	r.hoor("lantaarn")

## Het werd weer Noen. Het grote bord gaat even weg, want het hangt voor de kraam: de haan roept het om, en het masker wipt op met elke keer een gekkere bek.
func _weer_een_luipaard(_wie: String, keer: int) -> void:
	var bord := [r.bord, r.plank, r.stip, r.bordwerk()._erbij]
	_vaag(bord, 0.0)
	r.zoom("dadelkraam")
	r.hoor("grom")
	r.toon("masker", r.kade["valt"]["masker_op"].slice(0, 2) + [{"beeld": "masker#bek%d" % clampi(keer, 1, 3), "ms": 1}])
	await r.zeg("haan_verse_luipaard")
	if r.gestopt: return
	await r.toon("masker", r.kade["valt"]["masker_weg"])
	r.zoom("")
	_vaag(bord, 1.0)
	await r.pauze(0.3)
	if keer == 2: await r.zeg("kijk_eens_naar_taa")
	else: await r.klank("stuk_ta")                           # en wie hoorde je ook weer onder het doek?

func _vaag(wat: Array, hoe: float) -> void:
	for n: Variant in wat: if is_instance_valid(n) and r.op_plek(): r.create_tween().tween_property(n, "modulate:a", hoe, 0.0 if Hoofd.rust else 0.2)

## Weet het kind het niet, dan zegt Stip waar het te vinden is, en niet wie het is. Je boekje gaat open bij de eerste bladzijde. Ook met een tik op haar.
func _hints_bij_de_lichtjes(bezig: Array) -> void:
	var zinnen := ["hint_in_je_boekje", "hint_letters_met_lichtjes_boven"]
	var nr := [0]
	var zeg := func() -> void:
		var zin: String = zinnen[mini(nr[0], 1)]
		nr[0] += 1
		r._tussendoor.clear()
		r.tussendoor([zin])
		if zin == zinnen[0]: r.boekje_open("")
	var getikt := func(wat: String) -> void: if bezig[0] and wat.begins_with("ballon") and r._wacht["soort"] == "schrijf": zeg.call()
	r.paneel.getikt.connect(getikt)
	var zei_ta := false
	while bezig[0] and not r.gestopt:
		await r.get_tree().process_frame
		if not bezig[0] or r.gestopt or r.vlak == null or not is_instance_valid(r.vlak) or r._wacht["soort"] != "schrijf" or r._spreekt != "" or Hoofd.nu.blad() != null: continue
		if r.vlak.stilte() < TA_NA: zei_ta = false
		elif not zei_ta:
			zei_ta = true
			r.klank("stuk_ta", true)                         # daarna staat haar vraag er weer
		elif nr[0] < HINT_NA.size() and r.vlak.stilte() > HINT_NA[nr[0]]: zeg.call()
	if is_instance_valid(r.paneel) and r.paneel.getikt.is_connected(getikt): r.paneel.getikt.disconnect(getikt)

func _dadels() -> void:
	await _zeg("haan_verse_dadels")
	r.beeld("pit", "niets")
	r.zoom("dadelkraam")
	await Marktdag.open(r)
	await Marktdag.doek_eraf(r, func() -> void: r.zet("rana", "markt/rana_kraam", {"plaat": "rana@vol"}))
	await r.pauze(0.3)
	await r.groet("rana@vol", "anaa_hoenaa")
	await r.zeg("rana_dus_gromde_ik")
	r.zoom("")
	if r.gestopt: return
	r.zet("rana", "markt/rana_dadels", {"plaat": "rana@zak"})      # ze rent vast vooruit, met een zak voor de leeuw
	r.hoor("hoeven", -6.0)
	await r.loopt("rana", "grotetrap")
	if r.gestopt: return
	r.af("dadels")
	_leg_grapjes()
	if r.is_af("samak"): return _klopt_alles()
	await _pan_sist()
	r.zeg("hoor_je_die_pan")

# ------------------------------------------------------------------ 7: Sien

## Hij sist, en pas dan vraagt Stip of je het hoort.
func _pan_sist() -> void:
	r.kijk_naar("pan")
	await r.laat_horen("pan_sist", 0.9)

func _pan() -> void:
	if not r.is_af("dadels"):                                # het kind begon hier: dan zei Stip dat nog niet
		await _pan_sist()
		await r.zeg("hoor_je_die_pan")
	r.zoom("pan")
	for id: String in BIJ_DE_PAN: if _dier(id) != null: r.wereld.loop(id, BIJ_DE_PAN[id])
	await r.pauze(0.4)
	r.beeld("pan", "pan#0")
	await r.verschijn(SIEN, "pan")
	await r.zeg(["hij_heet_sien", "hij_zegt_s", "roep_zijn_naam"])
	await r.nazeggen(SIEN)
	await r.naar_het_vlak()
	r.zoom("")
	if (await r.schrijf(SIEN, "los", "gleuf", ["drie_hobbels_diepe_pan"])).is_empty(): return
	r.hoor("letter_" + SIEN)
	await r.zeg(["niet_een_lichtje", "sien_is_thuis"])
	await r.meeroepen(SIEN)
	await r.thuis(SIEN)

# ------------------------------------------------------------------ 8: vis

func _samak() -> void:
	_op_je_plek()
	await r.pauze(0.6)                                       # het sterretje van Sien klinkt nog, en de kraam fluistert
	await r.fluister("samak", "viskraambord")
	if not await r.schrijf_bord("samak", {"wie": ["tas", "er", "kind"] if not r.is_af("kaaf") else ["tas", "er", "er"], "volgorde": [2, 0] if not r.is_af("kaaf") else [0], "hulp": "pijlen", "zinnen": [[], [], ["kaaf_heeft_zijn_krul_weer"]],
		"na": func(i: int) -> void: if i == 2: r.af("kaaf")}): return
	r._deed["samak"] = true
	if await r.lees("samak", false) == "": return
	await r.pauze(0.5)
	r.sluit_bord()
	r.opschrift("viskraam", "samak", "alles")                # in een keer: nooit Sien voor Kaaf
	r.beeld("viskraambord", "viskraambord#licht")
	r.hoor("lantaarn")
	r.loop("maatje", "stip_viskraam")
	r.zet("nabil", "markt/nabil_links", {"plaat": "nabil@kist", "houding": "sjouw"})
	await _sjokt("nabil_vis", "sjouw")
	if _dier("nabil") != null: _dier("nabil").draai(0)       # met zijn gezicht naar ons
	await _zeg("nabil_samak_vis")
	if r.gestopt: return
	r.zet("nabil", "", {"plaat": "nabil", "houding": ""})
	r.beeld("viskist", "viskist#0")
	r.hoor("plof")
	_doe("nabil", "blij", 900)
	await r.pauze(0.9)
	await r.loopt("nabil", "nabil_links")
	if r.gestopt: return
	r.weg("nabil")
	_op_je_plek()                                            # Stip stond voor de mand
	r.af("samak")
	_leg_grapjes()
	if r.is_af("dadels"): _klopt_alles()
	else:
		_kijk_naar("haan")
		r.zeg("haan_wat_verkopen_we")

# ------------------------------------------------------------------ 9: allebei

## Op allebei de kramen klopt het. De haan zet zijn borst op, en wacht op jou.
func _klopt_alles() -> void: r.houding("haan", "borst")

func _allebei() -> void:
	_weer_dadels()
	r.houding("haan", "")
	await r.groet("haan", "tamr")
	_sta("haan", "kraaiA")                                   # hij haalt adem
	await r.pauze(0.55)
	_sta("haan", "")
	await r.groet("haan", "wasamak")
	await r.toon("meeuw", r.kade["valt"]["meeuw"])
	r.beeld("viskist", "viskist#0")
	_wiebel()

func _mand() -> void:
	_weer_dadels()
	r.zoom("mand")
	await r.ding_zegt("mand", "maa")
	await r.zeg("maa_dat_is_wat")
	r.hoor("deksel_op")
	r.beeld("mand", "mand#krab", true)
	await _klikt()
	r.zoom("")
	await _zeg("haan_verse_wat")
	r.hoor("deksel_dicht")
	r.beeld("mand", "mand")
	r.grapjes["mand"] = _krab
	await r.pauze(0.5)
	r.hoor("vleugels")
	await r.vliegt("haan")

func _klikt() -> void:
	for i in 2:
		r.hoor("klik")
		await r.pauze(0.28)

## Na stap 9 kijkt de krab bij elke tik even uit de mand.
func _krab() -> void:
	r._zei_bij.erase("mand")
	if not r.op_plek(): return
	await r.toon("mand", [{"geluid": "deksel_op"}, {"beeld": "mand#krab", "ms": 300}, {"geluid": "klik"}, {"beeld": "mand#krab1", "ms": 260}, {"beeld": "mand#krab", "ms": 260}, {"geluid": "deksel_dicht"}, {"beeld": "mand", "ms": 60}])

# ------------------------------------------------------------------ het bord van de dadelkraam, zo vaak als het kind wil

## De lichtjes zweven weer op, en het kind kiest nog eens. Bij een luipaard roept de haan het om en gaan de luiken dicht; na drie tellen staat er weer dadels. Het verhaal wacht intussen gewoon,
## en gaat het verder, dan staat er meteen weer dadels.
var _luipaard_los := false
func _kies_nog_eens() -> void:
	r._zei_bij.erase("dadelkraambord")
	if not _kan_nu() or _luipaard_los: return
	var w := r.wereld.get_instance_id()
	var mag := func() -> bool: return _daar(w) and r.wachten.wacht_nu and r.wachten._raak == null and r.wachten._door == ""
	var bw: RefCounted = r.bordwerk()
	var zo: Array = ["gat", "kaal", "goud"]
	r.toon_bord("tamr", GOUD)
	var hij := r.bord
	await r.pauze(0.4)
	if not mag.call() or r.bord != hij: return _bord_weg(w, hij)
	bw._woord = Woorden.woord("tamr")
	await bw._hupt_eraf(zo, 0)
	if not mag.call() or r.bord != hij: return _bord_weg(w, hij)
	var v: TekenVlak = await bw._open_vlak(zo, {"schrijft": [0], "ook": ["noen_begin"], "heel": true})
	if v == null or not mag.call(): return _bord_weg(w, hij)
	v.gaatje = false
	v.vraag_letter(0, "gleuf", true)
	v.ook = ["noen_begin"]
	bw._zweeft_mee(v, 0)
	r.tussendoor(["een_of_twee_lichtjes"])
	var werd := [""]
	v.klaar.connect(func(u: Dictionary) -> void: werd[0] = str(u.get("letter", "")))
	var hier := [v]
	await r.tot(func() -> bool:
		r._stil = 0.0
		return werd[0] != "" or not is_instance_valid(hier[0]) or hier[0].is_queued_for_deletion() or not mag.call() or r._spreekt == "" and hier[0].stilte() > KIEST_S)
	if not mag.call() or r.bord != hij: return _bord_weg(w, hij)
	var woord := "namir" if werd[0] == "noen" else "tamr"
	r.hoor("letter_" + ("noen" if woord == "namir" else "taa"))
	_zwever_weg()
	bw._woord = Woorden.woord(woord)
	bw._zet(hij, Schrift.woord(woord), GOUD)
	r.sluit_vlak()
	await r.bord_klein(false)
	if mag.call() and r.bord == hij: await r.zeg_woord()
	_bord_weg(w, hij)
	if woord == "tamr" or not mag.call(): return
	_luipaard_los = true
	r.opschrift("dadelkraam", "namir", "alles")
	r.tussendoor(["haan_verse_luipaard"])
	await Marktdag.dicht(r)
	await r.tot(func() -> bool: return not mag.call(), LUIPAARD_S)
	if not _daar(w) or not _luipaard_los: return
	r.hoor("lichtje_land")
	_weer_dadels(false)
	await Marktdag.open(r)

func _bord_weg(w: int, hij: Variant) -> void:
	_zwever_weg()
	if not _daar(w) or not is_instance_valid(hij) or r.bord != hij: return
	r.sluit_vlak()
	r.sluit_bord()
	r._stil = 0.0

func _zwever_weg() -> void:
	var bw: RefCounted = r.bordwerk()
	if bw._zwever != null and is_instance_valid(bw._zwever): bw._zwever.ga_weg()
	bw._zwever = null

## Het tweede lichtje hupt er weer bij. `meteen`: het verhaal gaat verder, en dan is ook alles meteen weer open.
func _weer_dadels(meteen := true) -> void:
	if not _luipaard_los or not r.op_plek(): return
	_luipaard_los = false
	r.opschrift("dadelkraam", "tamr", "alles")
	r.wereld.deeltjes().strooi("ster", Vector2(r.kade["borden"]["dadelkraam"]["midden"][0], r.kade["borden"]["dadelkraam"]["midden"][1]), 8, 14.0)
	if meteen: for d: String in ["luik", "luik_dadel", "huisluiken"]: r.beeld("markt/" + d, d + "#open")

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var punten: Dictionary = Platen.punten("markt")
	var uit := Reis.vooruit(["markt"], ["haan", "nabil@kist", "nabil", "rana@vol", "rana@zak"])
	uit.append_array(Roepen.vooruit([JAA, WAAW], punten, [["haan", "jawm"], ["viskraam", "samak"], ["dadelkraam", "namir"], ["dadelkraam", "tamr"], ["mand", "maa"]]))
	for l: String in LADING: uit.append(func(bij: Control) -> void:
		for lading: String in [LADING[l], "leeg"]:
			var b := Bootje.maak(l, punten["boot"])
			b.lading = lading
			b.doek = false
			b.wakker = true
			bij.add_child(b))
	for q: Array in [[MIEM, "moenier"], [SIEN, "pan"]]:
		uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(q[0], float(punten[q[1]]["hoog"]))))
		uit.append(func(bij: Control) -> void:
			var v := TekenVlak.new()
			v.size = Regie.maten(bij.size)["vlak"].size.round()
			bij.add_child(v)
			v.vraag(q[0], "los", "gleuf"))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit(["jawm", "tamr", "samak"]))
	# wat het kind er zelf in schrijft, en wie er daarna in goud komt te staan: het bord onder de hand rekent elke stand apart uit
	for q: Array in [["jawm", ["goud", "kaal", "dof"], 2, [[1, "goud"], [2, "goud"]]], ["tamr", ["gat", "kaal", "goud"], 0, [[0, "kaal"], [0, "goud"], [1, "goud"]]], ["samak", ["dof", "goud", "dof"], 2, [[2, "goud"], [0, "kaal"], [0, "goud"]]]]:
		var vlak := [null]
		uit.append(func(bij: Control) -> void:
			vlak[0] = TekenVlak.new()
			vlak[0].size = Regie.maten(bij.size)["vlak"].size.round()
			bij.add_child(vlak[0])
			vlak[0].leg_bord(Woorden.woord(q[0]), q[1], {})
			vlak[0].vraag_letter(q[2], "pijlen"))
		for stap: Array in q[3]: uit.append(func(_bij: Control) -> void:
			if not is_instance_valid(vlak[0]): return
			var b: TekenBord = vlak[0].bord
			b.zet_letter(stap[0], stap[1], true)
			for i in 3: if b._letters[i].stand in ["goud", "kaal", "dof"]: b._s.plaat(i, b._maat, b._stijl(i)))
	for q: Array in [["jawm", "goud"], ["namir", "goud"], ["laa", "goud"], ["tamr", "goud"], ["samak", "goud"]]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(q[0], Woorden.woord(q[0])["letters"].map(func(_l: Dictionary) -> String: return q[1])))
	for q: Array in [["licht", "zon"], ["licht", "luipaard"], ["licht", "dadels"], ["licht", "vissen"], ["licht", "nee"], ["spul", "tas/deksel"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(q[0], q[1]).tex
		bij.add_child(t))
	for namen: Array in [["bootje_vaart", "bootje_aan", "grom", "snurk_reus_ver"], ["luiken_open", "luiken_dicht", "marktluik_open", "zonnescherm"], ["muis_mmm", "muis_kauwt"], ["pan_sist", "pit_rolt", "vleugels", "krijs", "haan_kraait", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
