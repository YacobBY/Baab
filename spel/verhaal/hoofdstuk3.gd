# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 3. De werkplaats: Raa en het vuur. Wat er gebeurt staat in docs/VERHAAL.md; de nummers hieronder zijn die van de stappen daar.
## Tot en met het bord van het fornuis gaat alles op volgorde. Daarna haalt het kind water en lucifers, in welke volgorde het wil. Na elk stuk is alles bewaard.

const RAA := "raa"
const KETEL := Vector2(28, 128)        ## midden op de ketel, in kunstpixels: hier komt hij vandaan, en hier gaat er iets in
const STRAAL := Vector2(193, 186)      ## hier houdt het kind de ketel onder de straal van de fontein
const KASTDEUR := Vector2(157, 160)    ## hier springt Rana uit de kast
const SLURF := Vector2(29, -20)        ## het puntje van Nabils slurf als hij op zijn kruk iets pakt, vanaf zijn voet
const BIJ_HET_FORNUIS := Vector2(52.5, 63.5)      ## hier staat het kind als het op het fornuis of de ketel tikt: naast Baba, en voor niemand
const GLIJ_S := 0.85                   ## s van boven naar beneden: dan valt de plof van `roets` als ze landt
const WAKKER := ["baa", "alif", "noen"]      ## op het plein zijn die al wakker, sinds hoofdstukje 2
## Waar jij en Stip gaan staan, in kunstpixels. Zo staat er niemand voor een gezicht, en is er plaats voor de grote letter van je tas: op een telefoon komt die midden onderin,
## op een tablet (het tweede) opzij.
const BIJ_DE_WAND := [{"speler": Vector2(152, 240), "maatje": Vector2(88, 244)}, {"speler": Vector2(116, 244), "maatje": Vector2(160, 248)}]
const BIJ_RAA := [{"speler": Vector2(206, 244), "maatje": Vector2(102, 248)}, {"speler": Vector2(152, 244), "maatje": Vector2(104, 248)}]
const OPZIJ := {"speler": Vector2(168, 240), "maatje": Vector2(212, 246)}      ## tussen Baba en jullie landt Rana, uit de kast en van de leuning
const NAAST_HET_BORD := {"speler": Vector2(196, 214)}      ## op een tablet zie je onder het bord door wie er staat: daar hangt Stip niet voor
const MIDDEN := {"speler": Vector2(150, 244), "maatje": Vector2(102, 248)}
const BIJ_DE_BAKKER := {"speler": Vector2(130, 240), "maatje": Vector2(88, 250)}      ## op het plein: van hier zie je wie er uit zijn luik zwaait

var r: Regie
var _praat := ""                       ## wie er het laatst praatte: daar kijkt iedereen naar
var _rijdt := false                    ## Rana rent de trap op of glijdt van de leuning
var _raa_rijdt := false                ## en Raa achter haar aan

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {"plein": _plein, "werkplaats": _werkplaats, "kade": _kade}
	if r.van_voren():
		r.zet("baba", "werkplaats/rana", {"houding": "staartwijs", "kijkt": 0})      # bij de trap: dan is er links plaats voor de letter van je tas
		r.zet("nabil", "kade/nabil_kruk", {"plaat": "nabil@kruk"})
		r.sluit("dak")
	await r.begin("plein", {"staplek": "deur"})
	await r.taken([
		r.taak("binnen", "plein", "vanzelf", _binnen),
		r.taak("wand", "werkplaats", "vanzelf", _wand).na("binnen"),
		r.taak("eerst_thee", "werkplaats", "vanzelf", _eerst_thee).na("wand").tenzij(r.is_af.bind("rana")),
		r.taak("rana", "werkplaats", ["tik:verfkast", "tik:mand"], _rana, ["hint_achterin", "hint_bij_de_trap"]).na("eerst_thee").zegt("baba_rana_waar").gloeit().anders_vanzelf(),
		r.taak("leuning", "werkplaats", ["tik:leuning", "tik:verfkast", "dier:rana"], _leuning, ["hint_achterin", "hint_bij_de_trap"]).na("rana").gloeit(),
		r.taak("raa", "werkplaats", "vanzelf", _raa_op_de_wand).na("leuning"),
		r.taak("ding", "werkplaats", "vanzelf", _nu_dit_ding).na("raa"),
		r.taak("fluistert", "werkplaats", ["tik:fornuis", "tik:fornuisbord"], _fluistert, ["hint_het_ding_weet_het", "hint_tik_op_het_fornuis"]).na("ding").zegt("het_fluistert").gloeit(),
		r.taak("fornuis", "werkplaats", "vanzelf", _bord).na("fluistert"),
		r.taak("lijstje", "werkplaats", "vanzelf", _lijstje).na("fornuis"),
		r.taak("ketel", "werkplaats", "tik:ketel", _ketel, ["hint_bij_het_fornuis", "hint_iets_dat_rammelt"]).na("lijstje").gloeit(),
		r.taak("water", "plein", "tik:fontein", _water, ["hint_op_het_plein", "hint_bij_de_fontein"]).na("ketel").gloeit(),
		r.taak("lucifers", "kade", "vanzelf", _lucifers, ["hint_op_de_kade", "hint_bootjes_op_zee"]).na("lijstje"),
		r.taak("laarzen", "kade", "vanzelf", _laarzen).na("lucifers").hoeft_niet().tenzij(func() -> bool: return r.reis.haven.binnen.has("kade/raa")),
		r.taak("thee", "werkplaats", "dier:baba", _thee, ["hint_in_de_werkplaats", "hint_bij_baba"]).na(["water", "lucifers"]),
		r.taak("dak", "werkplaats", "vanzelf", _naar_het_dak).na("thee"),
	])
	await r.slot()

# ------------------------------------------------------------------ de plekken: wat er klaarligt als het kind binnenkomt

func _werkplaats() -> void:
	_rijdt = false
	_raa_rijdt = false
	r.grapjes = {"wand": _slapen_nog, "baba": _baba, "rana": _nog_een_keer, "leuning": _nog_een_keer, "verfkast": _nog_een_keer, "mand": _mand}
	if not r.is_af("raa"): r.grapjes["fornuisbord"] = _slapen_nog
	else: for d: String in ["fornuis", "fornuisbord"]: r.praten.fluisteraars[d] = "naar"
	for d: String in ["leuning", "verfkast"]: r.wereld.sta_bij(d, Platen.van_plek(r.wereld.plek, OPZIJ["speler"]))      # de kast staat achter de bocht van de leuning: wie daar tikt bedoelt haar
	for d: String in ["fornuis", "fornuisbord", "ketel"]: r.wereld.sta_bij(d, BIJ_HET_FORNUIS)
	var goud: Array = (WAKKER if r.is_af("wand") else []) + ([RAA] if r.is_af("raa") else [])
	for k: String in r.kade["borden"]: if k != "fornuis": r.opschrift(k, r.kade["borden"][k]["woord"], goud)
	r.opschrift("fornuis", "naar", "alles" if r.is_af("fornuis") else "zelf")
	if r.is_af("fornuis"): r.beeld("fornuisbord", "fornuisbord#licht")
	r.wereld.plek["staan"]["stip_verfkast"] = r.wereld.plek["staan"]["stip_leuning"]      # van daar wijst Stip ook de kast aan
	if r.is_af("eerst_thee") and not r.is_af("rana"): _giechelt()
	if r.is_af("rana"):
		_kast_is_leeg()
		r.zet("rana", "werkplaats/rana_trap")                # ook als het kind wegliep terwijl ze net gleed
	r.wereld.uitgang.connect(func(u: String) -> void: if u == "dak": r.wachten.getikt("tik", "leuning"))      # wie op de treden tikt bedoelt ook de leuning
	if r.is_af("thee"): _wordt_goud(0.0)                 # de zon staat al laag
	if not r.is_af("lijstje") or r.is_af("thee"): return
	if r.is_af("water") != r.is_af("lucifers"): _baba()      # wie met het ene terugkomt hoort van Baba wat er nog mist
	elif r.is_af("water"):                               # en wie alles heeft: hij zwaait, kom maar hier
		r.wereld.dier("baba").wacht_op_je = true
		r.wereld.dier("baba").doe("wuif", 2200)

func _plein() -> void:
	r.grapjes = {"fontein": _fontein, "bankje": _bankje, "nest": func() -> void: r.naam_en_klank("noen", true), "bakkerluik": _zwaait}
	for d: String in ["raambord", "bakkerbord", "fonteinbord"]: r.grapjes[d] = _slapen_nog
	for q: Array in [["deur", "deur#open"], ["deurbord", "deurbord#licht"], ["raam", "raam#open"], ["bakkerluik", "bakkerluik#open"]]: r.beeld(q[0], q[1])
	for d: String in ["raam", "bakkerluik"]: r.geen_grapje(d)
	r.opschrift("deur", "baab", "alles")
	for q: Array in [["raam", "naafidha"], ["bakker", "choebz"], ["fontein", "maa'"]]: r.opschrift(q[0], q[1], WAKKER)

## Voor het bord van het fornuis licht geeft groet Nabil, en is de zee nog leeg.
func _kade() -> void:
	r.grapjes = {"nabil": _nabil, "sloep": _sloep, "stadsbord": ["zo_heet_de_stad", "lees_jij_later_voor"], "toren": ["de_lamp_is_uit"]}
	r.beeld("poort", "poort#open")
	for d: String in ["poort", "kruk"]: r.geen_grapje(d)
	r.toon_ding("pet", false)
	r.opschrift("poort", "baab", "alles")
	r.opschrift("stad", "manaara")
	if not r.is_af("lijstje"): return r.tussendoor(["groet:nabil:marhaban", "hallo_nabil"])
	r.zet_bootje("noen", "lucifers", 0, false)
	r.zet_bootje(RAA, "laarzen", 1, false)

# ------------------------------------------------------------------ waar je op kunt tikken

func _slapen_nog() -> void:
	r.brom()
	r.tussendoor(["die_slapen_nog"])

## Wat Baba zegt als het kind hem aantikt terwijl er nog iets gehaald moet worden (de tabel "Als het anders loopt"). Hij zegt wat er mist, en Stip erachteraan waar dat is.
func _baba() -> void:
	if not r.is_af("lijstje") or r.is_af("thee"): return r.praten.getikt("baba")
	var mist := ["baba_water_heb_ik"] if r.is_af("water") else ["baba_vuur_heb_ik"] if r.is_af("lucifers") else ["baba_nu_nog_lucifers", "baba_ketel_is_leeg"]
	r.tussendoor(mist + r.wachten.wijs_verder())

## Een tik op Rana, op de leuning of in zijn bocht (daar zie je de lege kast): ze gaat nog eens, zo vaak als het kind wil.
var _keer := 0
func _nog_een_keer() -> void:
	for d: String in ["leuning", "verfkast"]: r._zei_bij.erase(d)
	if _rijdt or not r.is_af("leuning") or r.bezig(): return
	_keer += 1
	if _keer % 3 == 1: r.tussendoor(["rana_nog_een_keer"])
	_ga_staan(OPZIJ)
	await _roetsj()
	_weer_omhoog()

## Rana zit er niet meer in: hij kraakt alleen.
func _mand() -> void:
	r._zei_bij.erase("mand")
	if r.is_af("rana"): r.toon("mand", [{"geluid": "krak"}, {"schud": 1}])

func _fontein() -> void: if r.is_af("lijstje") and not Staat.heeft("ketel_vol"): r.tussendoor(["waar_doen_we_het_water_in"])

## Kan er nu iets leuks tussendoor? Alleen als het verhaal op het kind wacht en niemand praat.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu

## Stip gaat er even op zitten, en veert meteen weer op.
func _bankje() -> void:
	r._zei_bij.erase("bankje")
	if not _kan_nu(): return
	var w := r.wereld
	w._nieuw("")                                         # anders loopt ze eerst met jou mee, en komt ze nooit op het bankje
	if not await w.loop("maatje", "stip_bankje") or not _hier(w): return
	await r.pauze(0.5)
	if not _hier(w) or w.dier("maatje") == null or w.dier("maatje").loopt(): return
	r.hoor("boing")
	r.loop("maatje", "maatje")

## Er zwaait iemand uit het luik van de bakker. Jullie doen een stap opzij, anders zie je dat niet.
func _zwaait() -> void:
	r._zei_bij.erase("bakkerluik")
	if not _kan_nu(): return
	var w := r.wereld
	w._nieuw("")
	_ga_staan(BIJ_DE_BAKKER)
	r.hoor("tinkel")
	r.beeld("bakkerluik", "bakkerluik#zwaai", true)
	await r.pauze(1.2)
	if _hier(w): for id: String in BIJ_DE_BAKKER: if w.dier(id) != null and not w.dier(id).loopt(): w.dier(id).kijk_naar(w.vlak_van("bakkerluik").get_center(), true)
	await r.pauze(2.0)
	if _hier(w): r.beeld("bakkerluik", "bakkerluik#open")

## Nabil lust nog wel een tros bananen, als die nog in de tas zit. Anders zegt hij het laatste nog eens.
func _nabil() -> void:
	if not "bananen" in Staat.tas: return r.praten.getikt("nabil")
	if r.bezig(): return
	var w := r.wereld
	w.dier("nabil").doe("pakt", 1100)
	await r.geef("bananen", "nabil")
	if not _hier(w): return
	r.hoor("hap")                                        # met schil
	w.dier("nabil").opdracht("buig", true)

func _sloep() -> void:
	if not _kan_nu(): return
	var baa: LetterFiguur = await r.verschijn("baa", "sloep", true)
	if baa == null or r.figuur != baa: return
	await r.naam_en_klank("baa", true)
	if r.figuur == baa: r.weg_met_figuur()

# ------------------------------------------------------------------ kleine dingen

## Is het kind nog op deze plek? Het kan intussen weggelopen zijn, of net door de deur gaan. (Zonder soort erbij: wat weg is heeft er geen meer.)
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w and r.reis.plek == str(w.plek["id"])

## Speelde dit stuk net nog? Anders komt het kind hier terug in het spel, en dan zegt iemand eerst waar het verhaal was.
func _net(stuk: String) -> bool: return stuk in r.stappen

func _hup(wat: String) -> void: if r.op_plek(): r.paneel.hup(wat)

## Praten, en iedereen kijkt naar wie er praat.
func _zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		await r.tot(r._vrij)
		if r.gestopt: return
		_kijk_naar(str(Zinnen.van(id).get("wie", "")).replace("stip", "maatje"))
		await r.zeg(id)

func _groet(wie: String, welke: String) -> void:
	await r.tot(r._vrij)
	if r.gestopt: return
	_kijk_naar(wie)
	await r.groet(wie, welke)

func _kijk_naar(wie: String) -> void:
	_praat = wie
	if r.op_plek(): for id: String in r.wereld.dieren(): _kijk(id)

## Dit dier kijkt naar wie er praat.
func _kijk(id: String) -> void:
	var d: Node2D = r.wereld.dier(id)
	var wie: Node2D = r.wereld.dier(_praat)
	if d == null or wie == null or d.loopt(): return
	if id == _praat and id == "maatje": r.naar_ons(id)
	elif id != _praat and d.houding == "": d.kijk_naar(wie.voet())

## Jij en Stip gaan ergens anders staan, en kijken daar weer naar wie er praat.
func _ga_staan(waar: Dictionary) -> void: for id: String in waar: _ga(id, waar[id])

func _ga(id: String, waar: Vector2) -> void:
	var w := r.wereld
	if not r.op_plek() or w.dier(id) == null: return
	if w.dier(id).voet().distance_to(waar) < 2.0: return _kijk(id)
	if await w.loop(id, Platen.van_plek(w.plek, waar)) and _hier(w) and w.dier(id) != null: _kijk(id)

func _voor(telefoon_en_tablet: Array) -> Dictionary: return telefoon_en_tablet[1 if r.op_plek() and r.wereld.ruim() else 0]

## Een los ding in de plek, even: de ketel onder de straal, de doos aan Nabils slurf.
func _hang_op(naam: String, waar: Vector2, laag: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Platen.plaat("spul", naam).tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.position = waar.round()
	s.z_index = laag
	r.wereld.toneel().add_child(s)
	return s

# ------------------------------------------------------------------ Rana en de leuning

func _rustig() -> void: await r.tot(func() -> bool: return not _rijdt, 8.0)

## Ze rent de treden op, als ze niet al boven zit. false = het kind is weg, en er is niets meer om naar te kijken.
func _naar_boven(w: Variant) -> bool:
	if not _hier(w): return false
	var n: Node2D = w.dier("rana")
	if n == null: return false
	if n.hoogte > 0.0: return true
	n.houding = ""
	r.hoor("hoeven", -6.0)                               # getrippel, over de vloer en over de treden
	await r.loop("rana", "dak")
	if not _hier(w): return false
	r.hoor("hoeven", -6.0)
	await n.ga(_treden())
	return _hier(w)

## Ze glijdt van de leuning, en landt bij de kast. `boven`: dit gebeurt er als ze boven is.
func _roetsj(boven := Callable()) -> void:
	var w := r.wereld
	if r.gestopt or w.dier("rana") == null: return
	_rijdt = true
	_kijk_haar_na()
	if not await _naar_boven(w): return
	if boven.is_valid(): boven.call()
	var n: Node2D = w.dier("rana")
	r.hoor("roets")
	if not Hoofd.rust:
		var baan := _baan()
		var voor: int = w.ding("ezel")["s"].z_index + 1      # voor de leuning en voor de ezel langs
		var t := n.create_tween()
		t.tween_method(func(ver: float) -> void: n.zit_op(baan.sample_baked(ver), "glijdt", 3, voor), 0.0, baan.get_baked_length(), GLIJ_S).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await t.finished
		n.sta_af()
	n.hoogte = 0.0
	n.zet_neer(w.staplek("rana_kast"))
	n.draai(0)
	w.deeltjes().strooi("stof", n.voet(), 5, 8.0)
	_rijdt = false

## En dan rent ze weer naar boven. Daar zit ze klaar voor de volgende keer, en staat ze niemand in de weg.
func _weer_omhoog() -> void:
	var w := r.wereld
	if r.gestopt or w.dier("rana") == null: return
	_rijdt = true
	if not await _naar_boven(w): return
	_rijdt = false
	r.zet("rana", "werkplaats/rana_trap")

func _treden() -> PackedVector2Array: return PackedVector2Array(r.kade["klim"].map(func(p: Array) -> Vector2: return Platen.van_plek(r.wereld.plek, Vector2(p[0], p[1]))))

func _baan() -> Curve2D:
	var baan := Curve2D.new()
	for p: Array in r.kade["glijbaan"]: baan.add_point(Vector2(p[0], p[1]))
	return baan

## Zolang ze rent en glijdt kijkt iedereen haar na.
func _kijk_haar_na() -> void:
	while _rijdt and r.op_plek() and r.wereld.dier("rana") != null:
		var n: Node2D = r.wereld.dier("rana")
		for id: String in ["speler", "maatje", "baba"]:
			var d: Node2D = r.wereld.dier(id)
			if d != null and not d.loopt() and d.houding == "": d.kijk_naar(n.position, true)
		await r.pauze(0.15)
	if r.op_plek() and not _rijdt: r.kijk_naar_ons()

## Rana is te zien: dan giechelt er niets meer in de kast, en steekt er geen staart meer uit de mand.
func _kast_is_leeg() -> void:
	r.beeld("verfkast", "verfkast#leeg")
	r.beeld("mand", "mand#0")
	for d: String in ["verfkast", "mand"]: r.geen_grapje(d)

# ------------------------------------------------------------------ 1. wat er al is

func _binnen() -> void:
	r.kijk_naar("deur")
	r.zeg("wie_riep_daar")
	await r.pauze(1.6)
	await r.naar("werkplaats")

func _wand() -> void:
	_blijft_wijzen()
	_ga_staan(_voor(BIJ_DE_WAND))
	await _zeg(["baba_honderd_borden", "baba_allemaal_donker"])
	_ga_staan(_voor(BIJ_DE_WAND))                        # liep het kind intussen weg, dan komt het terug: daar is plaats voor de grote letter
	await _zeg("roep_je_letters_wakker")
	if r.op_plek() and not r.wereld.ruim(): r.wereld.dier("speler").draai(0)      # met je neus naar de wand: dan springt er geen letter voor
	await r.wek(WAKKER)                                  # zonder inzoomen: dan staat de grote letter op de lege vloer, en voor niemand
	r.houding("baba", "")
	await _groet("baba", "jaa_salaam")
	await _zeg("tjonge_zegt_baba")

## Zolang Baba met zijn staart wijst is dat naar de wand, ook als hij zich omdraait naar iets waar het kind op tikt.
func _blijft_wijzen() -> void:
	var w := r.wereld
	while _hier(w) and w.dier("baba") != null and w.dier("baba").houding == "staartwijs":
		w.dier("baba").draai(0)
		await r.get_tree().process_frame

# ------------------------------------------------------------------ 2 en 3. thee, en wie er riep

func _eerst_thee() -> void:
	_kijk_naar("baba")
	r.zeg("baba_eerst_thee")
	await r.pauze(1.0)
	await r.loopt("baba", "baba_fornuis")
	_ga_staan(OPZIJ)                                     # bij de trap is nu plaats, en straks springt daar iemand uit de kast
	r.houding("baba", "kijk")                            # met zijn rug naar ons: hij kijkt naar het bordje
	await _zeg("baba_er_staat_niets_op")
	await r.loopt("baba", "baba")                        # en draait zich weer om
	await _zeg(["baba_eerst_lezen", "baba_zo_werkt"])
	if r.gestopt: return
	_ga_staan(OPZIJ)
	r.kijk_naar("verfkast")
	_giechelt()
	await r.pauze(0.7)
	await _zeg("baba_rana_waar")

## Er zit iemand in de kast. Ze giechelt, en kijkt even door een kier, tot het kind haar vindt; praat er iemand, dan is ze stil.
const GIECHEL_S := 2.6
var _zoekt := false
func _giechelt() -> void:
	_zoekt = true
	r.geen_grapje("verfkast")                            # dat van de kast: ze giechelt nu uit zichzelf, en straks vliegt hij open
	var hier: int = r.wereld.get_instance_id()
	var nog := func() -> bool: return _zoekt and r.op_plek() and r.wereld.get_instance_id() == hier
	while nog.call():
		r.hoor("giechel")
		r.wereld._schok(r.wereld.ding("verfkast"))
		r.beeld("verfkast", "verfkast#kier")
		await r.pauze(0.7)
		if not nog.call(): return
		r.beeld("verfkast", "verfkast#dicht")
		await r.pauze(GIECHEL_S)
		await r.tot(func() -> bool: return r._spreekt == "" or not nog.call())

## Het kind vindt haar. Tikte het op de mand, dan glipt daar nog een staart weg, en komt ze toch uit de kast.
func _rana() -> void:
	_zoekt = false
	r.stap("rana_kast")
	_ga_staan(OPZIJ)
	r.kijk_naar("verfkast")
	if r.wachten._op == "mand": await r.pauze(0.9)
	await _springt_uit_de_kast()
	await _groet("rana", "anaa_hoenaa")
	await _roetsj(func() -> void: r.zeg("baba_niet_van_de_leuning"))
	await _zeg("rana_nog_een_keer")
	_weer_omhoog()                                       # daar hoeft het kind niet op te wachten

func _springt_uit_de_kast() -> void:
	if r.gestopt: return
	r.hoor("kast_open")
	r.beeld("verfkast", "verfkast#open")
	for id: String in ["speler", "maatje", "baba"]: if r.wereld.dier(id) != null: r.wereld.dier(id).doe("schrik", 600)
	r.zet("rana", "werkplaats/rana_kast")
	var n: Node2D = r.wereld.dier("rana")
	if not Hoofd.rust:
		var naar: Vector2 = n.voet()
		var voor: int = r.wereld.ding("ezel")["s"].z_index + 1
		n.zit_op(KASTDEUR, "springt", 3, voor)           # meteen, anders staat ze eerst een tel op de vloer
		var t := n.create_tween()
		t.tween_method(func(d: float) -> void: n.zit_op(KASTDEUR.lerp(naar, d) - Vector2(0.0, sin(d * PI) * 26.0), "springt", 3, voor), 0.0, 1.0, 0.5)
		await t.finished
		if not is_instance_valid(n): return
		n.sta_af()
	if r.gestopt: return
	r.hoor("plof")
	_kast_is_leeg()

# ------------------------------------------------------------------ 4 en 5. Raa

func _leuning() -> void:
	r.sluit("dak", "dicht_eerst_het_bord")
	await r.verschijn(RAA, "leuning")
	_kijk_naar("maatje")
	_ga_staan(OPZIJ)
	await r.zeg(["hij_heet_raa", "hij_zegt_r", "roep_zijn_naam"])
	await r.nazeggen(RAA)
	await _raa_glijdt_mee()
	r.stap("raa_gieten")
	await r.naar_het_vlak()
	_ga_staan(_voor(BIJ_RAA))                            # achter het tekenvlak: straks komt Raa groot in beeld
	await r.schrijf(RAA, "los", "gleuf", ["begin_boven", "en_roetsj"])
	r.eigen_geluid(RAA)
	await r.zeg("raa_geen_lichtje")
	_glas_thee()
	await r.zeg("glas_thee_als_alif")
	await r.thuis(RAA)

## Rana gaat nog eens, en Raa glijdt achter haar aan.
func _raa_glijdt_mee() -> void:
	await _rustig()
	await _roetsj(_raa_ook)
	await r.tot(func() -> bool: return not _raa_rijdt, 4.0)
	_weer_omhoog()

func _raa_ook() -> void:
	var f := r.figuur
	if f == null or not is_instance_valid(f) or Hoofd.rust: return
	_raa_rijdt = true
	var thuis := f.position
	var baan := _baan()
	var op := Vector2(0.0, -24.0)                        # zijn midden ligt boven de leuning, net als dat van haar
	await f.vlieg(baan.sample_baked(0.0) + op, 0.3)
	if not is_instance_valid(f): return
	r.hoor("roets", -4.0)
	var t := f.create_tween()
	t.tween_method(func(ver: float) -> void:
		f.position = baan.sample_baked(ver) + op
		f.rotation = -0.35 * sin(ver / baan.get_baked_length() * PI), 0.0, baan.get_baked_length(), GLIJ_S).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	if not is_instance_valid(f): return
	await f.vlieg(thuis, 0.35)
	if is_instance_valid(f): f.doe("stuiter")
	_raa_rijdt = false

## Raa houdt de volgende niet vast: in die hand heeft hij een glas thee. Het staat naast de gouden letter op het tekenvlak, en gaat ermee weg.
func _glas_thee() -> void:
	if r.gestopt or r.vlak == null or not is_instance_valid(r.vlak): return
	var g: Array = Bord.GLAS
	var beeld := Image.create_empty(str(g[0]).length(), g.size(), false, Image.FORMAT_RGBA8)
	for y in g.size(): for x in str(g[y]).length(): if g[y][x] != ".": beeld.set_pixel(x, y, Bord.THEE[g[y][x]])
	var s := Sprite2D.new()
	s.texture = ImageTexture.create_from_image(beeld)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2.ONE * PixelVak.PX * 2.0
	var vak := r.vlak.letter_vak()
	s.position = r.vlak.get_global_transform().affine_inverse() * Vector2(vak.position.x + vak.size.x * 0.58, vak.position.y + vak.size.y * 0.2)
	r.vlak.add_child(s)
	r.hoor("plop")
	_hup("speld/alif")
	if Hoofd.rust: return
	var t := s.create_tween()
	t.tween_property(s, "scale", s.scale, 0.25).from(s.scale * 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _raa_op_de_wand() -> void:
	_kijk_naar("maatje")
	_ga_staan(_voor(BIJ_RAA))
	r.zeg("roep_zijn_naam")
	await r.tot(func() -> bool: return not r.op_plek() or r.wereld.dieren().values().all(func(d: Node2D) -> bool: return not d.loopt()), 2.0)      # kwam het kind net terug, dan lopen ze nog
	await r.wek([RAA], true)

# ------------------------------------------------------------------ 6 en 7. het bord van het fornuis

func _nu_dit_ding() -> void:
	for d: String in ["fornuis", "fornuisbord"]: r.praten.fluisteraars[d] = "naar"      # vanaf nu fluistert het bij elke tik
	r.grapjes.erase("fornuisbord")
	r.loop("maatje", "stip_fornuis")
	await r.zeg("bord_van_dit_ding")
	if r.gestopt: return
	r.wereld.dier("maatje").doe("wijs", 2600)
	r.zeg("het_fluistert")

func _fluistert() -> void:
	await r.fluister("naar", "fornuis")
	r.praten.fluisteraars["fornuisbord"] = "naar"
	r.houding("baba", "schildert")
	r.hoor("kwast_streek")
	await _zeg("baba_zo_houd_ik")

## Elke letter die er staat is bewaard: wie wegging gaat daar verder.
func _bord() -> void:
	if not _net("fluistert"): await r.zeg("bord_van_dit_ding")
	_ga_staan(NAAST_HET_BORD)
	var al := 0
	while r.is_af("letter_%d" % al): al += 1
	if al > 0 and not r.gestopt:
		r.toon_bord("naar", range(3).map(func(i: int) -> String: return "goud" if i < al else "dof"))
		for i in range(1, al): r.bord.geef_thee(i)           # Alif en Raa drinken thee
	if al < 3 and not await r.schrijf_bord("naar", {"hulp": ["gleuf", "gleuf", "pijlen"], "zinnen": [["noen_smal"], ["noen_geeft_een_hand"], ["alif_geen_hand", "hij_morst_niet_graag"]],
		"al": al, "na": func(i: int) -> void: r.af("letter_%d" % i)}): return
	r.stap("fornuis_lezen")
	await r.lees("naar", true)
	if r.bord != null and is_instance_valid(r.bord): r.bord.toon_plaatje("vlam")      # die blijft hangen tot Stip zegt wat het is
	await r.zeg(["baba_naar_vuur", "naar_dat_is_vuur"])
	if r.gestopt: return
	r.sluit_bord()
	_ga_staan(MIDDEN)
	r.houding("baba", "")
	r.wakker("fornuis")
	r.beeld("fornuisbord", "fornuisbord#licht")
	r.hoor("lantaarn")
	r.sluit("dak", "baba_eerst_thee")
	await r.pauze(0.8)

# ------------------------------------------------------------------ 8 tot en met 10. halen

func _lijstje() -> void:
	await _zeg("baba_nu_nog_lucifers")
	r.grapje("ketel")                                    # hij rammelt: leeg
	await _zeg("baba_ketel_is_leeg")
	_hup("tas/thee")
	await _groet("baba", "jaa_salaam")
	_hup("tas/thee")
	await _zeg("baba_je_hebt_al_thee")
	await _wijs_verder("lijstje")

## Dit is gehaald, en Stip zegt meteen waar het kind nu heen kan. Alleen op welke plek: wat daar is vindt het zelf. Het is de eerste hint van wat er nu te doen is, dus het klopt in
## welke volgorde het kind ook haalt.
func _wijs_verder(net_af: String) -> void:
	r.af(net_af)
	await _zeg(r.wachten.wijs_verder())

func _ketel() -> void:
	r.toon_ding("ketel", false)
	await r.krijg("ketel", KETEL)
	await _wijs_verder("ketel")

func _water() -> void:
	var w := r.wereld
	w.zet_beeld("fontein", "fontein#spuit")              # de straal blijft staan tot de ketel vol is
	await r.geef("ketel", STRAAL)
	if not _hier(w): return
	var ketel := _hang_op("tas/ketel", STRAAL, w.ding("fontein")["s"].z_index + 1)
	r.hoor("ketel_vol")
	for i in 4:
		w.deeltjes().strooi("druppel", STRAAL - Vector2(0, 8), 4, 8.0)
		await r.pauze(0.35)
		if not _hier(w): return
	ketel.queue_free()
	w.zet_gewoon("fontein")
	await r.krijg("ketel_vol", STRAAL)
	await r.zeg("vol_niet_morsen")
	await _wijs_verder("water")

func _lucifers() -> void:
	await _groet("nabil", "marhaban")
	r.zoom("zee")
	await r.zeg("nabil_roep_jij_ze")
	var over: Array = ["noen", RAA].filter(func(l: String) -> bool: return not r.reis.haven.binnen.has("kade/" + l))
	while "noen" in over and not r.gestopt:
		var l := await r.roep_bootjes(over)
		over.erase(l)
		await _bootje(l)
		if l != RAA or r.gestopt: continue
		r.zoom("zee")                                    # eerst kwamen de laarzen
		await r.zeg("daar_wacht_er_nog_een")
	if r.reis.haven.binnen.has("kade/raa"): await _wijs_verder("lucifers")      # anders wacht dat bootje nog

func _laarzen() -> void:
	r.zoom("zee")
	await r.zeg("daar_wacht_er_nog_een")
	await _bootje(await r.roep_bootjes([RAA]))
	await _wijs_verder("laarzen")

## Het bootje dat het kind riep vaart binnen. De lucifers sjouwt Nabil; de laarzen blijven liggen.
func _bootje(l: String) -> void:
	if l == "": return
	var b := await r.vaart_binnen(l, 0 if l == "noen" else 1)
	r.zoom("")
	if b == null: return
	if l == "noen": await _sjouwt(b)
	else:
		r.wereld.dier("nabil").doe("kijk", 900)
		await _zeg(["nabil_laarzen", "wie_bestelt_dat_nou"])

## Nabil tilt de doos met zijn slurf van het dek, en dan gaat hij in de tas.
func _sjouwt(b: Bootje) -> void:
	var w := r.wereld
	var n: Node2D = w.dier("nabil")
	var punt: Vector2 = n.voet() + SLURF
	n.draai(0)
	r.houding("nabil", "pakt")
	r.hoor("slurf")
	var doos := _hang_op("tas/lucifers", b.dek(), n.z_index + 1)
	b.lading = "leeg"
	r.reis.haven.binnen["kade/noen"]["lading"] = "leeg"
	if not Hoofd.rust:
		var van := doos.position
		var t := doos.create_tween()
		t.tween_method(func(d: float) -> void: doos.position = (van.lerp(punt, d) - Vector2(0.0, sin(d * PI) * 46.0)).round(), 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE)
		await t.finished
	await _zeg("nabil_lucifers_voor_baba")
	if is_instance_valid(doos): doos.queue_free()
	r.houding("nabil", "")
	await r.krijg("lucifers", punt)

# ------------------------------------------------------------------ 11. vuur, water, thee

func _thee() -> void:
	r.wereld.dier("baba").wacht_op_je = false
	_kijk_naar("baba")
	await r.geef("lucifers", "baba")
	await r.geef("ketel_vol", KETEL)
	r.toon_ding("ketel", true)
	if r.gestopt: return
	r.hoor("klop")
	_ga_staan(OPZIJ)                                     # straks landt Rana hier
	r.wereld.dier("baba").draai(3)
	r.wereld.dier("baba").doe("lucifer", 2400)
	await r.pauze(0.35)
	r.hoor("lucifer")
	await r.pauze(1.2)
	r.hoor("vuur_aan")
	r.beeld("fornuis", "fornuis#aan", true)
	await r.pauze(0.7)
	_kijk_naar("baba")
	r.zeg("baba_vuur_water_thee")
	await r.pauze(1.5)
	await r.geef("thee", KETEL)
	await _zeg("baba_nu_kan_ik_denken")
	r.beeld("ketel", "ketel#fluit", true)
	r.hoor("ketel_fluit")
	_wordt_goud()
	await r.pauze(1.6)

## Terwijl de ketel fluit zakt de zon: het licht wordt goud, en er valt een lange baan door de deur over de vloer. Zo is het op het dak straks vanzelf het eind van de middag. Alles krijgt
## alleen een andere kleur (hoofdstukje 4 doet dat zo als de zon ondergaat): er komt geen shader bij, en de baan wordt een keer getekend. Daar merkt een trage telefoon niets van.
const GOUD := Color(1.03, 0.87, 0.66)
const LUCHT := {"raam": Color(1.5, 1.02, 0.72), "trap": Color(1.16, 1.0, 0.84)}      ## waar je de lucht ziet, en waar hij op valt als het luik open is
const GOUD_S := 11.0                   ## tot ze boven zijn
func _wordt_goud(s := GOUD_S) -> void:
	if not r.op_plek(): return
	var w := r.wereld
	var baan := Zonnebaan.new()
	w.toneel().add_child(baan)
	if Hoofd.rust: s = 0.0
	for q: Array in [[w.toneel(), GOUD], [baan, Color.WHITE]] + LUCHT.keys().map(func(d: String) -> Array: return [w.ding(d)["s"], LUCHT[d]]):
		if s <= 0.0: q[0].modulate = q[1]
		else: q[0].create_tween().tween_property(q[0], "modulate", q[1], s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

## De lage zon schijnt door de deur: een baan over de vloer, zo breed als de deur en met de tegels mee. Verderop wordt hij zachter, in treden, zoals al het licht hier. Hij ligt op de vloer,
## onder wie er staat.
class Zonnebaan extends Sprite2D:
	const DEUR := Vector2(238, 168)    ## in kunstpixels: hier begint hij, bij de voet van de deur
	const BREED := 44
	const LANG := 112
	const LICHT := Color(1.0, 0.66, 0.32)
	static var _plaat: ImageTexture    ## een keer getekend: `vooruit()` doet dat al
	static func plaat() -> ImageTexture:
		if _plaat != null: return _plaat
		var b := Image.create_empty(2 * LANG + 32, LANG + BREED / 2, false, Image.FORMAT_RGBA8)
		for y in b.get_height():
			var tot := mini(mini(2 * y, 2 * BREED - 2 * y), 32)
			for x in range(maxi(-2 * y, 2 * y - 4 * LANG), tot):
				var ver := (y - x * 0.5) * 0.5 / LANG    # 0 bij de deur, 1 aan het eind
				var trede := floorf(minf(1.0, (1.0 - ver) * 1.6) * 5.0 + 0.5 * ((x + y) % 2)) / 5.0
				if trede > 0.0: b.set_pixel(x + 2 * LANG, y, Color(LICHT, 0.24 * trede))
		_plaat = ImageTexture.create_from_image(b)
		return _plaat
	func _init() -> void:
		texture = plaat()
		centered = false
		position = DEUR - Vector2(2 * LANG, 0)
		z_index = 1
		modulate.a = 0.0
		material = CanvasItemMaterial.new()
		material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

# ------------------------------------------------------------------ 12. naar het dak

func _naar_het_dak() -> void:
	_ga_staan(OPZIJ)
	await _rustig()
	await _roetsj()                                      # thee? Dan komt ze naar beneden
	await _groet("rana", "hajjaa")
	r.zeg("rana_thee_op_het_dak")
	await r.pauze(0.9)
	await _het_luik_uit()
	if r.gestopt: return
	var b: Node2D = r.wereld.dier("baba")
	b.draai(1)                                           # hij kijkt naar boven, naar het open luik ...
	await r.pauze(0.7)
	if r.gestopt: return
	b.draai(0)
	r.houding("baba", "sip")                             # ... en slikt
	await r.zeg("baba_het_dak_hm")
	r.houding("baba", "")
	_kijk_naar("baba")
	r.zeg("baba_gaan_jullie_maar")
	await r.pauze(1.3)
	r.loop("maatje", "leuning")                          # jullie staan al bij de trap: daar gaat het straks verder
	await r.loop("speler", "dak")
	await r.tot(r._vrij)

## Rana rent de trap op, het luik gaat open, en weg is ze.
func _het_luik_uit() -> void:
	var w := r.wereld
	if r.gestopt or w.dier("rana") == null: return
	_rijdt = true
	_kijk_haar_na()
	if not await _naar_boven(w): return
	r.hoor("luik_open")
	r.beeld("trap", "trap#open")
	r.open("dak")
	if not Hoofd.rust:
		var n: Node2D = w.dier("rana")
		var top: Array = r.kade["klim"][-1]
		var t := n.create_tween()
		t.tween_property(n, "modulate:a", 0.0, 0.3)
		n.ga(PackedVector2Array([Platen.van_plek(w.plek, Vector2(top[0], top[1] - 22.0))]))
		await t.finished
	_rijdt = false
	r.weg("rana")

# ------------------------------------------------------------------ alvast klaarzetten

static func vooruit() -> Array[Callable]:
	var hier := Platen.punten("werkplaats")
	var zee: Dictionary = Platen.punten("kade")["boot"]
	var uit := Reis.vooruit(["plein", "werkplaats", "kade"], ["baba", "rana", "nabil"])
	uit.append_array(Roepen.vooruit(WAKKER + [RAA], hier, hier["borden"].keys().map(func(k: String) -> Array: return [k, hier["borden"][k]["woord"]])))
	uit.append(func(bij: Control) -> void: (_erbij(bij, TekenVlak.new(), Regie.maten(bij.size)["vlak"].size.round()) as TekenVlak).vraag(RAA, "los", "gleuf"))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat("raa_los", hoog))
	uit.append_array(Bordwerk.vooruit(["naar"]))
	for stand: String in ["dof", "gat", "goud"]: uit.append(func(bij: Control) -> void: (_erbij(bij, Bord.new(), Regie.maten(bij.size)["bord"]) as Bord).zet("naar", [stand, stand, stand]))
	for l: String in ["noen", RAA]: uit.append(func(bij: Control) -> void:
		var b := Bootje.maak(l, zee)
		b.wakker = true
		bij.add_child(b))
	uit.append(func(_bij: Control) -> void: Zonnebaan.plaat())
	return uit

static func _erbij(bij: Control, c: Control, maat: Vector2) -> Control:
	c.size = maat
	bij.add_child(c)
	return c
