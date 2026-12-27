# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 17, het tweede van verhaal 4. De beer: Thaa. Wat er gebeurt staat in docs/VERHAAL-4.md (hoofdstukje 2); de nummers hieronder zijn die van de stappen daar.
## Het speelt helemaal in het hutje van de beer. Er hangt een bord aan zijn bed, en wat daarop staat gebeurt: uilen, knoflook, dag, of eindelijk slaap.
## Waar de beer is en hoe hij erbij zit zegt dit script (_beer); wat er in het hutje beweegt staat in plekken/beerhut/beerhut.gd.

const PLEK := "beerhut"
const TAA := "taa"
const THAA := "thaa"
const SJIEN := "sjien"
const UILEN := "boem"
const LOOK := "thoem"
const DAG := "jawm"
const SLAAP := "nawm"
const ANDERS := {"baa": UILEN, "jaa": DAG, "thaa": LOOK}      ## wat er op het bed komt te staan, met andere lichtjes op hetzelfde tandje
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const HET_BED := ["tik:deken", "tik:bed", "tik:bedbord"]
const HET_IJSJE := ["tik:ijsje", "tik:tafeltje"]
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder (INF = niet: daar komen de hints).
const LOKT := {"uilen": [2.2, 6.5], "ijsje": [3.0, INF], "bakje": [3.0, 12.0]}
const BIJ_HET_BORD_S := 3.0            ## s: zo lang gebeurt er wat er op het bord staat, als het kind met het bed speelt
const OP_DE_RAND := Vector2(124, 190)  ## daar gaat Sjien staan: op de deken, onder het bord en tussen de uilen in
const HOOG := 28.0                     ## eenheden: zo groot is hij daar

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {PLEK: _hut}
	if r.van_voren(): _beer("beer", "beer@kussen")
	r.sluit("strand", "wacht_eerst_de_beer_in_bed")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("wek", PLEK, "vanzelf", _wek).na("begin"),
		r.taak("boem", PLEK, "vanzelf", _boem).na("wek"),
		r.taak("uilen", PLEK, HET_BED, _uilen).na("boem").zegt("boem_dat_zijn_uilen").anders_vanzelf(),
		r.taak("sjien", PLEK, "vanzelf", _sjien).na("uilen"),
		r.taak("lik", PLEK, "vanzelf", _lik).na("sjien"),
		r.taak("ijsje", PLEK, HET_IJSJE, _ijsje, ["hint_naast_de_beer", "hint_het_bakje_met_ijs"]).na("lik").zegt("wat_doet_zijn_tong"),
		r.taak("thaa", PLEK, "vanzelf", _thaa).na("ijsje"),
		r.taak("thoem", PLEK, "vanzelf", _thoem).na("thaa"),
		r.taak("knoflook", PLEK, "vanzelf", _knoflook).na("thoem"),
		r.taak("bed", PLEK, "vanzelf", _bed).na("knoflook"),
		r.taak("slaap", PLEK, "vanzelf", _slaap).na("bed"),
		r.taak("smelt", PLEK, "vanzelf", _smelt).na("slaap"),
		r.taak("bakje", PLEK, HET_IJSJE, _bakje).na("smelt").zegt("wij_halen_een_nieuw_ijsje").anders_vanzelf(),
	])
	await r.slot()

# ------------------------------------------------------------------ de plek: wat er klaarligt als het kind binnenkomt

func _hut() -> void:
	if r.is_af("bed"): _op_het_bed(SLAAP)
	elif r.is_af("knoflook"): _kaal_bed()
	elif r.is_af("thoem_0"): _op_het_bed(LOOK)
	else: r.opschrift("bed", UILEN, "alles" if r.is_af("wek") else [0])      # onder de eerste brandt zijn lichtje al: dat kwam in de eerste nacht terug
	_leg_grapjes()
	_lokt()

## Dit staat er nu op het bed, in goud.
func _op_het_bed(woord: String) -> void:
	r.opschrift("bed", woord, "alles")
	r.beeld("bedbord", "bedbord#licht")

## Een kaal tandje, en Waaw nog zonder rondje: wat er staat hangt van de lichtjes af.
func _kaal_bed() -> void: r.opschrift("bed", SLAAP, [1, 2], [1])

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {"knoflook": ["dat_ruikt_sterk"], "raampje": _luik, "beer": _tik_op_de_beer, "bedbord": _bord_zegt, "ijsje": _neemt_een_lik}
	if r.is_af("uilen"): r.geen_grapje("deken")              # de bobbels waren uilen
	if r.is_af("knoflook"): r.geen_grapje("raampje")
	if r.is_af("lik"): r.grapjes.erase("ijsje")
	if r.is_af("slaap"):
		r.grapjes["bedbord"] = _speel_met_het_bed
		r.grapjes["deken"] = _tik_op_de_beer
		r.geen_grapje("bedbord")

# ------------------------------------------------------------------ waar je op kunt tikken

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w
## Kan er nu iets leuks tussendoor? Alleen als het verhaal op het kind wacht en niemand praat.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu and r.wachten._raak == null and not _speelt

## De beer: waar hij is, in welk vel, en hoe hij erbij zit.
func _beer(waar: String, plaat := "beer", houding := "") -> void:
	r.zet("beer", PLEK + "/" + waar, {"plaat": plaat, "houding": houding})
	if waar == "deur" and _dier("beer") != null: _dier("beer").draai(3)      # onder de spijker, met zijn poot naar het midden: ergens anders zit jij, of het tafeltje, voor de streng
func _beer_plaat() -> String: return str(r.reis.dieren.get("beer", {}).get("plaat", ""))

## Het kussen zakt over zijn ogen: "Mmmpf." In bed snurkt hij gewoon door.
func _tik_op_de_beer() -> void:
	r._zei_bij.erase("deken")
	match _beer_plaat():
		"beer@kussen":
			r.hoor("muis_mmm", -2.0)
			_doe("beer", "zakt", 900)
		"beer@bed": r.hoor("snurk_th")
		"beer@vloer":
			r.hoor("gaap")
			_doe("beer", "gaapt", 1000)

func _bord_zegt() -> void:
	r._zei_bij.erase("bedbord")
	if not r.is_af("wek"): r.brom()
	elif not r.is_af("knoflook"): r.lees_bord(LOOK if r.is_af("thoem") else UILEN)

## Voor de knoflook: het luik gaat op een kier (dat doet de plek zelf), en er valt een streep zon op de neus van de beer. Erna zitten er drie paar ogen in de boom buiten.
var _kiert := false
func _luik() -> void:
	r._zei_bij.erase("raampje")
	if _kiert or not r.op_plek(): return
	_kiert = true
	if r.is_af("knoflook"):
		if _kan_nu():
			r.hoor("luikje_open")
			r.beeld("raampje", "raampje#ogen", true)
			r.hoor("uil_oehoe", -3.0)
			await r.pauze(1.8)
			if r.op_plek() and str(r.reis.beelden.get(PLEK + "/raampje", [""])[0]) == "raampje#ogen": r.beeld("raampje", "raampje#dicht")
	elif _beer_plaat() in ["beer@vloer", "beer@kussen"]:
		r.beeld("zonlicht", "zonlicht#kier")
		_doe("beer", "zakt" if _beer_plaat() == "beer@kussen" else "knipper", 700)
		await r.pauze(0.7)
		if r.op_plek(): r.beeld("zonlicht", "niets")
	_kiert = false

## Voor het ijsje aan de beurt is: hij neemt een lik, en gaat dan weer zitten zoals hij zat.
var _likt := false
func _neemt_een_lik() -> void:
	r._zei_bij.erase("ijsje")
	if _likt or not _kan_nu(): return
	_likt = true
	var was := _beer_plaat()
	if was in ["beer@vloer", "beer@kussen"]:
		_beer("beer", "beer@vloer")
		r.hoor("ijs_lik")
		_doe("beer", "lik", 1000)
		await r.pauze(1.1)
		if r.op_plek() and r.wachten.wacht_nu and r.wachten._raak == null: _beer("beer", was)
	_likt = false

## Na zijn laatste woord is het bord van het kind (docs/VERHAAL-4.md, "het bord van het bed (na stap 6)"): het kiest, het gebeurt, en even later slaapt hij weer. Zo vaak als het wil.
var _speelt := false
var _wees_het_bord := false            ## Stip heeft een keer gezegd dat het kind erop kan tikken
func _speel_met_het_bed() -> void:
	r._zei_bij.erase("bedbord")
	if _likt or not _kan_nu(): return
	_speelt = true
	_wees_het_bord = true
	await r.kies_puntjes(SLAAP, 0, {"anders": ANDERS, "vrij": true, "zeg": _half_wakker})
	_speelt = false

func _half_wakker(wie: String, _keer: int) -> void:
	var w := r.wereld
	var woord: String = ANDERS.get(wie, SLAAP)
	r.sluit_bord()
	_op_het_bed(woord)
	match woord:
		UILEN:
			await Beerhut.gebeurt(r, UILEN)
			if _hier(w): r.hoor("uil_oehoe")
		LOOK:
			Beerhut.in_bed(r, "overeind")
			_beer("beer_overeind", "beer@overeind", "neus")
			await Beerhut.gebeurt(r, LOOK)
		DAG: _staat_op()
		_: r.hoor("snurk_th")
	var t := 0.0
	while t < BIJ_HET_BORD_S and _hier(w) and r.wachten.wacht_nu and r.wachten._raak == null:
		await r.get_tree().process_frame
		t += r.get_process_delta_time() if not Hoofd.rust else BIJ_HET_BORD_S
	if not _hier(w): return
	if woord != SLAAP: r.hoor("lichtje_op")                  # het lichtje van Noen hupt er vanzelf weer op
	_op_het_bed(SLAAP)
	_slaapt()
	r._stil = 0.0

# ------------------------------------------------------------------ lokken: er gebeurt iets waar je op wilt tikken

## Op welke taak het verhaal nu wacht ("" = op geen). Zolang het wacht is `_stap` nog de vorige.
func _wacht_op() -> String: return r.wachten._hoofd.naam if r.op_plek() and r.wachten.wacht_nu and r.wachten._hoofd != null else ""

func _lokt() -> void:
	var w := r.wereld
	var tel := 0.0
	while true:
		await r.get_tree().process_frame
		if not _hier(w): return
		var wat := _wacht_op()
		var q: Array = LOKT.get(wat, [])
		if q.is_empty() or not _kan_nu() or _likt or Hoofd.nu.blad() != null:
			tel = 0.0
			continue
		if r._stil > q[1]:
			r.wachten.dan_maar_vanzelf()
			continue
		tel += r.get_process_delta_time()
		if tel < q[0]: continue
		tel = 0.0
		match wat:
			"uilen": r.grapje("deken")
			"ijsje":                                         # hij doet het nog eens voor, en de bollen glimmen
				_doe("beer", "th", 1100)
				_glimt("ijsje")
			"bakje":
				if not _wees_het_bord:                       # eerst een keer: het bord van het bed is nu van het kind
					_wees_het_bord = true
					r.kijk_naar("bedbord")
					r.zeg("hint_tik_op_het_bord")
					continue
				r.grapje("ijsje")
				_glimt("ijsje")

func _glimt(ding: String) -> void: for i in 3: r.wereld.deeltjes().glans((r.wereld.vlak_van(ding).get_center() + Vector2(randf_range(-20.0, 20.0), randf_range(-18.0, 10.0))).round(), i * 0.15)

# ------------------------------------------------------------------ hulpjes

## Praten, en jij en Stip kijken naar wie er praat.
func _zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		await r.tot(r._vrij)
		if r.gestopt: return
		_kijk_naar(str(Zinnen.van(id)["wie"]).replace("stip", "maatje"))
		await r.zeg(id)

func _kijk_naar(wie: String) -> void:
	var hij := _dier(wie)
	if hij == null: return
	for id: String in ["speler", "maatje"]:
		var d := _dier(id)
		if d == null or d.loopt() or d.houding != "": continue
		if id == wie: d.draai(0)
		else: d.kijk_naar(hij.voet())

## Jij en Stip gaan weer op jullie eigen plek staan: na een tik staan jullie soms ergens anders. Niemand wacht erop.
func _op_je_plek() -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null: r.loop(id, id)

func _slaapt() -> void:
	Beerhut.weer_gewoon(r)
	_beer("beer_bed", "beer@bed", "snurk")
	Beerhut.in_bed(r, "slaapt")

func _zit_in_bed(houding := "") -> void:
	Beerhut.in_bed(r, "overeind")
	_beer("beer_overeind", "beer@overeind", houding)

## Hij stapt in zijn sloffen, met een poot voor zijn ogen: de zon schijnt in zijn gezicht.
func _staat_op() -> void:
	r.hoor("luiken_open")
	r.beeld("raampje", "raampje#open")
	r.beeld("zonlicht", "zonlicht#open")
	Beerhut.in_bed(r, "")
	r.beeld("sloffen", "sloffen#weg")
	_beer("beer_op", "beer@sloffen", "zon")

# ------------------------------------------------------------------ 1: wie ben jij?

func _begin() -> void:
	r.hoor("zucht_diep")
	await r.pauze(0.5)
	await _zeg("hier_zuchtte_iemand")
	if r.gestopt: return
	r.houding("beer", "oog")                                 # het kussen gaat een stukje omhoog
	await r.pauze(0.5)
	_kijk_naar("beer")
	await r.groet("beer", r.jij("man_anta", "man_anti"))
	await r.zeg("die_vraag_ken_je")
	var zei := await r.antwoorden()
	if r.gestopt: return
	_doe("beer", "knik", 800)                                # wat het kind ook zei
	await r.pauze(0.6)
	if not zei and Oor.kan(): await _zeg("beer_jij_bent_ook_moe")
	await _zeg(["beer_ik_wil_slapen", "beer_op_mijn_bed_slaapt_alles"])

## Eerst: wat er al is.
func _wek() -> void:
	r.houding("beer", "")
	r.kijk_naar("bedbord")
	r.beeld("bedbord", "bedbord#licht")
	r.hoor("lantaarn")
	await r.zeg("roep_je_letters_wakker")
	await r.wek(["waaw", "miem"])

# ------------------------------------------------------------------ 2: uilen

func _boem() -> void:
	_op_je_plek()
	r.toon_bord(UILEN, ["goud", "goud", "goud"])
	await r.pauze(0.5)
	if await r.lees(UILEN, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("uil")      # dat blijft hangen tot Stip weet wat het is
	await r.zeg("boem_wie_valt_daar")
	if r.gestopt: return
	r.sluit_bord()
	r.grapje("deken")                                        # er beweegt een bobbel
	r.kijk_naar("deken")
	r.zeg("boem_dat_zijn_uilen")                             # het kind mag al tikken

func _uilen() -> void:
	r.geen_grapje("deken")
	_op_je_plek()
	await r.tot(func() -> bool: return not r.op_plek() or not r.wereld.ding("deken")["bezig"], 1.5)
	await Beerhut.uilen_komen(r)
	if r.gestopt: return
	_beer("beer", "beer@vloer", "schrik")                    # zijn kussen vliegt van zijn kop
	r.hoor("plof", -6.0)
	await Beerhut.oehoe(r)
	await _zeg("beer_uilen_in_mijn_bed")
	r.houding("beer", "")

func _sjien() -> void:
	r.kijk_naar_ons()
	if (await r.schrijf(SJIEN, "los", "pijlen", ["schrijf_sjien_dan_stil"])).is_empty(): return
	r.hoor("letter_" + SJIEN)
	await r.zeg("roep_zijn_naam")
	await r.meeroepen(SJIEN)
	if r.gestopt: return
	await _sjien_op_de_rand()
	if r.gestopt: return
	await r.klank("klank_sjien")
	Beerhut.uilen(r, "scheef")                               # ze kijken hem aan, met hun kop scheef
	await r.pauze(1.4)                                       # en het is stil ...
	if r.gestopt: return
	Beerhut.uilen(r, "kijkt")
	await Beerhut.oehoe(r)
	if is_instance_valid(r.figuur): r.figuur.doe("wiebel")
	await r.pauze(0.5)
	r.weg_met_figuur()

## De letter die het kind schreef springt van het hout naar het bed, en krijgt ogen.
func _sjien_op_de_rand() -> void:
	if not r.op_plek() or r.vlak == null or not is_instance_valid(r.vlak): return
	var van: Rect2 = r.vlak.letter_vak()
	r.vlak.verberg_letter()
	r.sluit_vlak()
	var hij := LetterFiguur.maak(SJIEN, HOOG)
	hij.z_index = 4050
	hij.scale = Vector2.ONE * 270.0 / r.wereld.size.x
	hij.vrij_boven = 0.0                                     # het bord hangt vlak boven hem: hij stuitert er niet doorheen
	hij.position = OP_DE_RAND if Hoofd.rust else r.wereld.van_scherm(van.get_center())
	r.wereld.toneel().add_child(hij)
	r.weg_met_figuur()
	r.figuur = hij
	r.hoor("zwiep")
	await hij.vlieg(OP_DE_RAND, 0.6)
	if not is_instance_valid(hij) or r.gestopt: return
	hij.doe("stuiter")
	await r.pauze(0.3)

# ------------------------------------------------------------------ 3: het ijsje

func _lik() -> void:
	_op_je_plek()
	await _zeg("beer_eerst_een_ijsje")
	if r.gestopt: return
	r.beeld("ijsje", "ijsje#weg")
	_beer("beer", "beer@vloer", "ijs")
	await r.pauze(0.35)
	r.hoor("ijs_lik")
	_doe("beer", "lik", 1000)
	await r.pauze(1.1)
	if r.gestopt: return
	r.hoor("klik", -4.0)
	r.beeld("ijsje", "ijsje#gelikt")
	_beer("beer", "beer@vloer", "th")                        # met zijn tong tussen zijn tanden, en zo blijft hij zitten
	r.kijk_naar("ijsje")
	r.zeg("wat_doet_zijn_tong")                              # het kind mag al tikken

func _ijsje() -> void:
	_op_je_plek()
	_uilen_duiken()
	r.zoom("ijsje")                                          # nu wordt het stil
	await r.pauze(0.5)
	await _bakje_met_twee()
	await r.zeg("twee_lichtjes_dat_is_taa")
	await r.klank("klank_taa")
	await r.pauze(0.3)
	if r.gestopt or not is_instance_valid(r.figuur): return
	await _derde_bol()
	await _dat_is_thaa()
	await r.snuit("th", {"tong": ["steek_je_tong_uit"], "blaast": ["en_nu_blazen"], "klank": "klank_thaa"})
	r.snuit_weg()
	await r.zeg("roep_zijn_naam")
	await r.nazeggen(THAA)
	if r.gestopt: return
	r.af("ijsje")
	await _schrijf_thaa()

## De uilen duiken weer onder de deken tot Thaa thuis is: hun grote gele ogen zitten anders precies waar het kind drie lichtjes telt.
func _uilen_duiken() -> void:
	if not Beerhut.er_zijn_uilen(r): return
	r.hoor("doek")
	for i in 3: r.beeld("uil_%d" % i, "niets")
	r.beeld("deken", "deken#bobbels")

## Het bakje wordt een letter, met twee bollen: Taa. De bollen zelf zijn zolang weg: anders telt een kind er straks zes.
func _bakje_met_twee() -> void:
	r.beeld("ijsje", "ijsje#bakje")
	await r.verschijn(TAA, "ijsje", true)
	await r.pauze(0.2)

## Er staat nu een Thaa die er twee heeft, precies waar Taa stond: aan het bakje zelf verandert niets. Dan valt de derde bol erop, en gaat licht geven.
func _derde_bol() -> void:
	var was := r.figuur
	var hij := LetterFiguur.maak(THAA, was.hoog)
	hij.toont = 2
	hij.scale = was.scale
	hij.z_index = was.z_index
	hij.position = was.position + (hij._midden() - was._midden()) * PixelVak.PX * was.scale
	for wat: String in ["_t", "_kop", "_mond", "_blik"]: hij.set(wat, was.get(wat))
	hij._straks = 30.0                                       # hij houdt zich stil: alleen de derde is nieuw
	was.get_parent().add_child(hij)
	r.weg_met_figuur()
	r.figuur = hij
	r.hoor("zwiep", -8.0)
	await IjsBol.val(r, hij.lichtje_plek(2))
	if r.gestopt or not is_instance_valid(hij): return
	hij.toont = -1
	r.hoor("plop", -4.0)
	Geluid.toon("lichtje_land", 7)
	if r.op_plek(): r.wereld.deeltjes().strooi("ster", hij.lichtje_plek(2), 7, 7.0)
	await r.pauze(0.6)

## Net schreef het kind Sjien, en die heeft ook drie lichtjes boven. Een speler wist hier niet meer welke van de twee het was. Dus zegt Stip wat eronder zit: Sjien hupt in de tas,
## waar je zijn hobbels ziet, en dan wiebelt Thaa boven zijn bakje.
func _dat_is_thaa() -> void:
	await r.zeg("met_drie_lichtjes_thaa")
	await r.pauze(0.5)                                       # twee namen vlak na elkaar lopen in elkaar over
	if r.gestopt: return
	if r.paneel.visible: r.paneel.hup("speld/" + SJIEN)
	_wiebelt_bij_zijn_naam()
	await r.zeg("sjien_hobbels_thaa_bakje")

func _wiebelt_bij_zijn_naam() -> void:
	var hij := r.figuur
	await r.tot(func() -> bool: return Geluid._id == "ar/naam_" + THAA, 6.0)
	if not r.gestopt and is_instance_valid(hij) and r.figuur == hij: hij.doe("wiebel")

## Het kind ging na het ijsje weg: Thaa komt nog eens uit het bakje.
func _thaa() -> void:
	_beer("beer", "beer@vloer", "th")
	_uilen_duiken()
	r.zoom("ijsje")
	await _bakje_met_twee()
	if r.gestopt or not is_instance_valid(r.figuur): return
	await _derde_bol()
	await _dat_is_thaa()
	await _schrijf_thaa()

# ------------------------------------------------------------------ 4: Thaa, en dan op het bed

func _schrijf_thaa() -> void:
	r.zoom("")
	await r.naar_het_vlak()
	if (await r.schrijf(THAA, "los", "gleuf", ["eerst_het_bakje"])).is_empty(): return
	r.hoor("letter_" + THAA)
	await r.zeg("thaa_is_thuis")
	await r.meeroepen(THAA)
	await r.thuis(THAA)
	if r.gestopt: return
	r.beeld("ijsje", "ijsje#gelikt")
	r.houding("beer", "")
	r.af("thaa")

func _thoem() -> void:
	if not r.is_af("thoem_0"):
		r.beeld("ijsje", "ijsje#gelikt")
		_beer("beer", "beer@vloer")
		if not Beerhut.er_zijn_uilen(r): await Beerhut.uilen_komen(r)
		await Beerhut.oehoe(r)
		await _zeg("beer_ze_zitten_er_nog")
		if r.gestopt: return
		await _lichtje_eraf()
	if not await r.schrijf_bord(LOOK, {"wie": ["kind", "er", "er"], "hulp": "pijlen", "al": 3 if r.is_af("thoem_0") else 0, "na": func(i: int) -> void: r.af("thoem_%d" % i), "zinnen": [["zet_thaa_erop"]]}): return
	r._deed[LOOK] = true
	if await r.lees(LOOK, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("knoflook")
	await r.zeg("thoem_dat_is_knoflook")
	if r.gestopt: return
	r.sluit_bord()
	_op_het_bed(LOOK)

## Het ene lichtje hupt van onder het tandje weg. De krul blijft staan.
func _lichtje_eraf() -> void:
	r.toon_bord(UILEN, ["goud", "goud", "goud"])
	await r.pauze(0.7)
	if r.gestopt or not is_instance_valid(r.bord): return
	var plek: Array = r.bord.lichtje_plek(0)
	r.hoor("lichtje_op")
	r.bord.zet(LOOK, ["dof", "goud", "goud"])
	if Hoofd.rust or plek.is_empty(): return
	var z := TekenLicht.Zwever.new()
	r._boven.add_child(z)
	z.kom(plek[0], plek[0] + Vector2(70.0, 90.0), 0.7)
	await r.pauze(0.8)
	if is_instance_valid(z): z.ga_weg()

func _knoflook() -> void:
	r.kijk_naar("knoflook")
	await _zeg("beer_dan_hoort_dat_erin")
	if not await r.lok("tik:knoflook", func() -> void: r.grapje("knoflook"), 1.4, 3.0): return
	r.geen_grapje("knoflook")
	await r.tot(func() -> bool: return not r.op_plek() or not r.wereld.ding("knoflook")["bezig"], 1.5)
	if r.gestopt: return
	_beer("beer_op")                                         # hij staat op, en pakt de streng van de spijker
	await r.loopt("beer", "deur")
	if r.gestopt: return
	_beer("deur", "beer", "streng")
	r.beeld("knoflook", "knoflook#weg")
	r.hoor("touw")
	await r.zeg("dat_ruikt_sterk")
	if r.gestopt: return
	r.houding("beer", "neus")
	await Beerhut.knoflook_in_bed(r)
	await Beerhut.uilen_weg(r)
	await r.zeg("weg_zijn_ze")
	if r.gestopt: return
	r.hoor("krak")                                           # hij gaat liggen, en komt meteen weer overeind
	_beer("beer_bed", "beer@bed")
	Beerhut.in_bed(r, "slaapt")
	await r.pauze(0.9)
	if r.gestopt: return
	_zit_in_bed("neus")
	await _zeg("beer_bah")
	if r.gestopt: return
	r.hoor("touw")
	Beerhut.weer_gewoon(r)                                   # de streng gaat terug: hier kan een kind ook stoppen
	r.wereld.gegevens.get("zinnen", {}).erase("knoflook")
	r.houding("beer", "")
	_kaal_bed()
	r.af("knoflook")
	_leg_grapjes()

# ------------------------------------------------------------------ 5: wat hoort er dan?

func _bed() -> void:
	_op_je_plek()
	if await r.kies_puntjes(SLAAP, 0, {"anders": ANDERS, "helpt": "noen", "zinnen": ["luister_naar_het_bed"], "zeg": _het_gebeurt}) == "": return
	r.af("bed")
	_op_het_bed(SLAAP)
	await _lees_slaap()

## Er staat een ander woord op het bed, en dat gebeurt. Daarna is alles weer zoals het was.
func _het_gebeurt(wie: String, keer: int) -> void:
	var woord: String = ANDERS[wie]
	var noen: Node2D = r.bordwerk()._erbij                   # die staat na twee keer naast het bord: zolang het weg is hij ook
	if is_instance_valid(noen): noen.hide()
	r.sluit_bord()
	_op_het_bed(woord)
	match woord:
		UILEN:
			await Beerhut.gebeurt(r, UILEN)
			if r.gestopt: return
			r.hoor("uil_oehoe")
			_zit_in_bed("schrik")
			await _zeg("beer_daar_zijn_ze_weer")
		DAG:
			await r.pauze(0.3)
			_staat_op()
			await r.pauze(0.4)
			await _zeg("beer_is_het_dag")
		LOOK:
			Beerhut.in_bed(r, "")
			_beer("deur", "beer", "streng_neus")
			r.beeld("knoflook", "knoflook#weg")
			r.hoor("touw")
			await _zeg("beer_nog_meer_knoflook")
			if r.gestopt: return
			r.houding("beer", "neus")
			r.hoor("plof")
			r.beeld("knoflook_bed", "knoflook_bed#0")
	await r.pauze(0.7)
	if r.gestopt: return
	Beerhut.weer_gewoon(r)
	_zit_in_bed()
	_kaal_bed()
	if is_instance_valid(noen): _kijk_naar_noen(noen, keer)

## Hangt het bord er weer, dan staat Noen er ook weer naast. De eerste keer zegt Stip het erbij.
func _kijk_naar_noen(noen: Node2D, keer: int) -> void:
	var hij := [noen]
	await r.tot(func() -> bool: return not is_instance_valid(hij[0]) or is_instance_valid(r.vlak) and r.vlak is Puntwerk.Puntjesvlak, 6.0)
	if r.gestopt or not is_instance_valid(hij[0]): return
	r.bordwerk().leg()
	hij[0].show()
	if keer != 2: return
	hij[0].doe("stuiter")
	await r.pauze(0.6)
	if not r.gestopt and is_instance_valid(r.vlak): await r.zeg("kijk_eens_naar_noen")

# ------------------------------------------------------------------ 6: slaap

func _slaap() -> void:
	r.toon_bord(SLAAP, ["goud", "goud", "goud"])
	await r.pauze(0.4)
	await _lees_slaap()

func _lees_slaap() -> void:
	r._deed[SLAAP] = true
	if await r.lees(SLAAP, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("kussen")
	await r.zeg("nawm_dat_is_slaap")
	if r.gestopt: return
	r.sluit_bord()
	await _zeg("beer_eindelijk")
	if r.gestopt: return
	r.hoor("krak")
	r.hoor("plof", -4.0)
	_slaapt()
	await r.pauze(1.6)
	await r.zeg("hij_snurkt_met_zijn_tong")
	if r.gestopt: return
	r.af("slaap")
	_leg_grapjes()

# ------------------------------------------------------------------ 7: een nieuw ijsje

func _smelt() -> void:
	r.kijk_naar("ijsje")
	await Beerhut.smelt(r)
	await r.zeg("zijn_ijsje_is_gesmolten")
	if r.gestopt: return
	r.kijk_naar("ijsje")
	r.zeg("wij_halen_een_nieuw_ijsje")                       # het kind mag al tikken

func _bakje() -> void:
	r.beeld("ijsje", "ijsje#weg")
	await r.krijg("ijsbakje", "ijsje")
	if r.gestopt: return
	_op_je_plek()
	await r.pauze(0.4)
	r.hoor("tinkel")                                         # buiten, een eindje verderop
	r.kijk_naar("deur")
	await r.pauze(1.2)

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier := Platen.punten(PLEK)
	var uit := Reis.vooruit([PLEK], ["beer", "beer@kussen", "beer@bed", "beer@overeind"])
	uit.append_array(Roepen.vooruit(["waaw", "miem"], hier, [["bed", UILEN]]))
	for l: String in [TAA, THAA]: uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(l, float(hier["ijsje"]["hoog"]))))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(SJIEN, HOOG)))
	uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(THAA, "los", "gleuf"))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(THAA + "_los", hoog))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([LOOK]))
	uit.append_array(load("res://kern/regie/puntwerk.gd").klaar([SLAAP, "0", UILEN, DAG, LOOK]))
	for plaatje: Array in [["licht", "uil"], ["licht", "knoflook"], ["licht", "kussen"], ["spul", "snuit/th_rust"], ["spul", "tas/ijsbakje"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(plaatje[0], plaatje[1]).tex
		bij.add_child(t))
	for namen: Array in [["zucht_diep", "uil_oehoe", "doek", "krak"], ["ijs_lik", "lichtje_land", "letter_thaa", "letter_sjien"], ["touw", "vleugels", "luikje_open", "luikje_dicht"], ["snurk_th", "luiken_open", "druppel", "tinkel", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
