# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 26, het eerste van verhaal 6. De zeepoort: de diepe Haa. Wat er gebeurt staat in docs/VERHAAL-6.md (hoofdstukje 1); de nummers hieronder zijn die van de stappen daar.
## Het speelt helemaal voor de poort, op een koude ochtend. Alles gaat na elkaar; na elke taak kan een kind stoppen.
## Waar je op let:
## - Het hart is het verschil tussen de lichte Haa en de diepe. In het plaatje van de keel doet Stip ze om en om (_om_en_om), en in de schelpen zoekt het kind ze bij elkaar. Haast daar niet.
## - Het oor krijgt de twee Haa's nooit vlak na elkaar gevraagd: het kind zegt alleen de diepe na.
## - Op bahr wordt Baa goud voor Raa, en de diepe Haa komt als laatste. De diepe Haa en Raa samen, terwijl Baa nog slaapt, mag niet (grof.txt).
## - Er staan hoogstens twee dieren: Baba gaat naar huis voor Nabil komt, en Nabil stapt opzij voor Rana er is.

const Zayn := preload("res://ui/zayn.gd")
const PLEK := "zeepoort"
const HAA := "haa_dik"
const LICHTE := "haa"
const BAA := "baa"
const RAA := "raa"
const ZEE := "bahr"
const PALM := "nachl"
const BIJ := "nahl"
const WIJ := "nahnoe"
const ZEIL := "nahnoe_hoenaa"
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const DE_HAAK := ["tik:haak", "tik:zeepoort"]
const DE_POORT := ["tik:zeepoort", "tik:poortbord", "tik:haak"]
const DE_POT := ["tik:honingpot", "tik:kar"]
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder (INF = niet: daar komen de hints).
const LOKT := {"haak": [3.0, INF], "poort": [2.6, 7.0], "honing": [3.0, INF]}
const NOG_EENS_S := 3.5                ## s: zo lang wacht Stip in het plaatje van de keel of het kind nog eens tikt
const GENOEG := 4                      ## zo vaak deed ze het voor het kind: dan gaat ze gauw verder
const HARD := 0.10                     ## zo hard moet het klinken om het koper te laten beslaan (Oor.sterkte)
const ADEM := [[0.05, "adem#klein"], [0.2, "adem#midden"], [0.55, "adem#groot"]]      ## na zoveel tellen geluid is de vlek zo groot
const RECHTS_WEG := Vector2(310, 296)  ## kunstpixels, net buiten beeld: Baba gaat naar huis ...
const LINKS_WEG := Vector2(-40, 292)   ## ... en Nabil komt eraan
const VAN_DE_BOOT := Vector2(182, 236) ## Rana komt om de boot heen gelopen

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {PLEK: _zeepoort}
	if r.van_voren(): r.zet("baba", PLEK + "/baba", {"houding": "zit"})
	r.sluit("steiger")                                       # wat de poort doet staat bij de grapjes
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("toren", PLEK, "tik:toren", _toren).na("begin").anders_vanzelf(),
		r.taak("wakker", PLEK, "vanzelf", _wakker).na("toren"),
		r.taak("poets", PLEK, "vanzelf", _poets).na("wakker"),
		r.taak("haak", PLEK, DE_HAAK, _haak, ["hint_kijk_bij_baba", "hint_bij_de_haak_van_koper"]).na("poets").zegt("hij_glimt_al_een_beetje"),
		r.taak("adem", PLEK, "vanzelf", _adem).na("haak"),
		r.taak("haa", PLEK, "vanzelf", _haa).na("adem"),
		r.taak("schelpen", PLEK, "vanzelf", _schelpen).na("haa"),
		r.taak("poort", PLEK, DE_POORT, _poort).na("schelpen").anders_vanzelf(),
		r.taak("open", PLEK, "vanzelf", _open).na("poort"),
		r.taak("palm", PLEK, "vanzelf", _palm).na("open"),
		r.taak("honing", PLEK, DE_POT, _honing, ["hint_kijk_bij_nabil", "hint_bij_het_kleine_potje"]).na("palm").zegt("hier_zit_honing_in"),
		r.taak("bijen", PLEK, "vanzelf", _bijen).na("honing"),
		r.taak("rana", PLEK, "vanzelf", _rana).na("bijen"),
		r.taak("zeil", PLEK, "vanzelf", _zeil).na("rana"),
		r.taak("schaduw", PLEK, "vanzelf", _schaduw).na("zeil"),
	])
	await r.slot("wie_klappert_daar_zo")

# ------------------------------------------------------------------ de plek: wat er klaarligt als het kind binnenkomt

func _zeepoort() -> void:
	Zeepoort.zet(r)
	_wie_waar()
	r.opschrift("poort", ZEE, "alles" if r.is_af("poort") else [0, 2] if r.is_af("wakker") else [])
	if r.is_af("palm"): r.opschrift("pot", BIJ if r.is_af("honing") else PALM, "alles")
	if r.is_af("rana"): r.opschrift("zeil", ZEIL, "alles" if r.is_af("zeil") else [0, 2, 3, 4, 5])
	_leg_grapjes()
	_lokt()

## Wie er staat, en waar. Ging het kind weg terwijl er iemand onderweg was, dan staat die nu waar hij hoort.
func _wie_waar() -> void:
	if r.van_voren(): return
	if r.is_af("open"): r.weg("baba")
	elif r.is_af("poets") and not r.is_af("haak"): r.zet("baba", PLEK + "/baba_haak", {"plaat": "baba@haak", "houding": "poetst"})
	else: r.zet("baba", PLEK + "/baba", {"plaat": "baba", "houding": "zit"})
	if r.is_af("rana"):
		r.zet("nabil", PLEK + "/nabil_opzij")
		r.zet("rana", PLEK + "/rana", {"plaat": "rana"})
	else:
		r.weg("rana")
		if r.is_af("palm"): r.zet("nabil", PLEK + "/nabil")
		else: r.weg("nabil")

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {"toren": ["hij_zwaait_bijna_beneden"]}
	if not r.is_af("wakker"): r.grapjes["poortbord"] = _slapen_nog
	elif r.is_af("poort"): r.grapjes["poortbord"] = r.lees_bord.bind(ZEE)
	if not r.is_af("poort"): r.grapjes["zeepoort"] = _rammelt
	if r.is_af("haa") and not r.is_af("poort"):
		r.geen_grapje("haak")
		r.grapjes["haak"] = _haak_zucht
	r.grapjes["theeglas"] = _dampt
	if r.is_af("schelpen"): r.grapjes["schelpen"] = r.schelpen_vrij
	if r.is_af("palm"):
		r.geen_grapje("kar")
		r.grapjes["kar"] = _dadel
	if r.is_af("bijen"):
		r.geen_grapje("honingpot")
		r.grapjes["honingpot"] = _pot_danst
	if r.is_af("zeil"): r.grapjes["boot"] = r.lees_bord.bind(ZEIL)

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

## Ze rammelt (dat doet de plek zelf), en er spat water door de kier, op Stips neus.
func _rammelt() -> void:
	r.tussendoor(["dicht_eerst_het_bord"])
	await r.pauze(0.2)
	Zeepoort.spat(r)
	_doe("maatje", "schrik", 450)

## Een warme zucht, een vlek adem, en hij glimt weer. Hij zegt zijn naam en zijn klank.
var _zucht := false
func _haak_zucht() -> void:
	r._zei_bij.erase("haak")
	if _zucht or not _kan_nu(): return
	_zucht = true
	Zeepoort.ademt(r, 1.0, 1.1)
	if _kan_nu(): await r.naam_en_klank(HAA, true)
	await r.pauze(0.6)
	_zucht = false

## Er komt damp van de thee, en die kringelt net als jouw adem.
func _dampt() -> void:
	if not r.op_plek() or r.is_af("haa"): return             # daarna is het leeg, of er ligt een parel in
	var glas: Vector2 = r.wereld.vlak_van("theeglas").get_center()
	for i in 3: r.wereld.deeltjes().glans((glas + Vector2(randf_range(-5.0, 5.0), -8.0 - i * 6.0)).round(), i * 0.15)

var _valt := false
func _dadel() -> void:
	r._zei_bij.erase("kar")
	if _valt or not _kan_nu(): return
	_valt = true
	await Zeepoort.dadel(r)
	_valt = false

## Het deksel danst, en er klinkt gezoem.
var _danst := false
func _pot_danst() -> void:
	r._zei_bij.erase("honingpot")
	if _danst or not r.op_plek(): return
	_danst = true
	r.hoor("bij_zoemt", -4.0)
	if not Hoofd.rust: await r.toon("honingpot", [{"beeld": "honingpot#wip0", "ms": 120}, {"beeld": "honingpot#licht", "ms": 90}, {"beeld": "honingpot#wip1", "ms": 120}, {"beeld": "honingpot#licht", "ms": 90}, {"beeld": "honingpot#wip0", "ms": 120}, {"beeld": "honingpot#licht", "ms": 60}])
	_danst = false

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
		if q.is_empty() or not _kan_nu() or Hoofd.nu.blad() != null or is_instance_valid(r.groot):
			tel = 0.0
			continue
		if r._stil > q[1]:
			r.wachten.dan_maar_vanzelf()
			continue
		tel += r.get_process_delta_time()
		if tel < q[0]: continue
		tel = 0.0
		match wat:
			"haak": Zeepoort._blinkt(r)
			"poort": r.grapje("zeepoort")
			"honing": r.grapje("honingpot")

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

## Jij en Stip gaan weer op jullie eigen plek staan. Niemand wacht erop.
func _op_je_plek() -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null: r.loop(id, id)

## Komt van buiten beeld naar binnen lopen, of gaat eruit. `px` = kunstpixels.
func _voxel(px: Vector2) -> Vector2: return Platen.van_plek(r.wereld.plek, px)
func _komt_van(wie: String, van: Vector2, naar: String) -> void:
	r.zet(wie, PLEK + "/" + naar)
	var hij := _dier(wie)
	if hij == null or Hoofd.rust: return
	hij.zet_neer(_voxel(van))
	hij.modulate.a = 0.0
	hij.create_tween().tween_property(hij, "modulate:a", 1.0, 0.2)
	await hij.ga(PackedVector2Array([r.wereld.staplek(naar)]))
	if _dier(wie) == hij: hij.draai(r.wereld.staplek_kijkt(naar))

func _gaat_weg(wie: String, naar: Vector2) -> void:
	r.houding(wie, "")
	var hij := _dier(wie)
	if hij != null and not Hoofd.rust: await hij.ga(PackedVector2Array([_voxel(naar)]))
	r.weg(wie)

# ------------------------------------------------------------------ 1: naar de toren

func _begin() -> void:
	await r.pauze(0.4)
	await _zeg("weet_je_nog_hoe_de_stad_heet")
	await r.echo("woord_manaara", {"bij": "toren"})
	await _zeg(["vuurtoren_de_lamp_is_nog_uit", "wij_gaan_naar_de_toren"])
	if r.gestopt: return
	_kijk_naar("baba")
	await r.groet("baba", "sabaahoe_l_chajr")
	await _zeg("baba_ik_zwaai_wel")

func _toren() -> void:
	r.kijk_naar("toren")
	r.grapje("toren")                                        # doet het kind niets, dan zwaait het schildpadje toch
	await r.zeg("hij_zwaait_bijna_beneden")
	r.kijk_naar_ons()

# ------------------------------------------------------------------ 2: wat er al is

func _wakker() -> void:
	_op_je_plek()
	r.zoom("bord")
	await r.zeg("eerst_het_bord_twee_ken_je_al")
	if await r.roepen(BAA) == "": return
	await r.wek_op("poort", [0])                             # eerst Baa: zie bovenaan
	if r.gestopt or await r.roepen(RAA) == "": return
	await r.wek_op("poort", [2])
	if r.gestopt: return
	r.grapjes.erase("poortbord")
	await r.zeg("en_die_in_het_midden")

# ------------------------------------------------------------------ 3: de haak

func _poets() -> void:
	r.zoom("")
	r.houding("baba", "")
	await r.loopt("baba", "baba_haak")
	r.zet("baba", "", {"plaat": "baba@haak"})
	_doe("baba", "ademt", 900)
	await Zeepoort.ademt(r, 0.6, 0.2)
	r.houding("baba", "poetst")
	await Zeepoort.poetst(r)
	await _zeg("baba_deze_haak_zit_vast")
	if r.gestopt: return
	r.kijk_naar("haak")
	r.zeg("hij_glimt_al_een_beetje")                         # het kind mag al tikken

func _haak() -> void:
	_op_je_plek()
	_baba_zit()
	r.zoom("haak")
	await r.verschijn(HAA, "haak", false, true)              # de haak is de letter: er staat er maar een
	await r.zeg("dit_is_ook_een_haa")
	await r.snuit("keel_haa", {"tong": ["eerst_de_haa_van_de_hut"], "klank": "klank_haa"})
	await r.pauze(0.4)
	await r.snuit("keel_haa_dik", {"tong": ["en_nu_de_diepe_haa"], "klank": "klank_haa_dik", "naast": "keel_haa", "wacht": 0.6})
	await _om_en_om()
	await r.zeg("je_keel_wordt_smal")
	r.snuit_weg()

## Baba gaat weer op zijn krukje zitten. Niemand wacht erop.
func _baba_zit() -> void:
	var hij := _dier("baba")
	if hij == null: return
	r.houding("baba", "")
	await r.loopt("baba", "baba")
	if r.gestopt or not is_instance_valid(hij) or _dier("baba") != hij: return
	r.zet("baba", "", {"plaat": "baba", "houding": "zit"})

## De twee Haa's na elkaar, zo vaak als het kind wil: een tik op haar snuit, en ze doet het nog eens; een tik op het kaartje, en ze doet de andere. Tikt het niet, dan doet ze ze zelf om en om.
func _om_en_om() -> void:
	if r.gestopt or not is_instance_valid(r.groot) or not r.groot is Snuit: return
	var s: Snuit = r.groot
	var hij := [s]
	var al := s.gedaan
	var stil := [0.0]
	r._zet_wacht("tik", "snuit")
	await r.tot(func() -> bool:
		if not is_instance_valid(hij[0]): return true
		if hij[0].gedaan - al >= GENOEG: r._zet_wacht("")    # wie nu nog tikt mag: ze wacht alleen niet meer zo lang
		stil[0] = 0.0 if hij[0].bezig() else stil[0] + (minf(r.get_process_delta_time(), 0.5) if not Hoofd.rust else 1.0)
		return stil[0] > (NOG_EENS_S if hij[0].gedaan - al < GENOEG else 1.0))
	r._zet_wacht("")
	if r.gestopt or not is_instance_valid(hij[0]): return
	for i in (2 if s.gedaan == al else 1 if s.wat != "keel_haa_dik" else 0):      # aan het eind staat de diepe er weer
		s.ruil()
		await s.doe()
		if r.gestopt or not is_instance_valid(hij[0]): return

## Wat het kind ook zegt: er komt een vlek adem op het koper, en die groeit zolang het geluid maakt.
func _adem() -> void:
	r.weg_met_figuur()                                       # de haak zelf: daar komt de adem op
	r.zoom("haak")
	await r.zeg("adem_maar_op_de_haak")
	if r.gestopt: return
	await Zeepoort.ademt(r, 0.5, 0.3)                        # Stip doet het voor: een warme zucht, en er komt een vlek op het koper
	await r.zeg("roep_zijn_naam")
	if r.gestopt: return
	var adem := {"lang": 0.0, "mag": true}
	_beslaat(adem)
	await r.nazeggen(HAA)
	adem["mag"] = false
	if r.gestopt: return
	if adem["lang"] < ADEM[0][0]: await Zeepoort.ademt(r, 0.5)      # het bleef stil, of er is geen microfoon
	else:
		await r.pauze(0.5)
		for beeld: String in ["adem#klein", "niets"]:
			if r.op_plek(): r.wereld.zet_beeld("adem", beeld)
			await r.pauze(0.18)
	if r.gestopt: return
	Zeepoort._blinkt(r)
	await r.pauze(0.5)

func _beslaat(adem: Dictionary) -> void:
	var nu := ""
	while adem["mag"] and r.op_plek():
		await r.get_tree().process_frame
		if not adem["mag"] or not r.op_plek(): return
		if Oor.nu != "luistert" or Oor.sterkte < HARD: continue
		adem["lang"] += minf(r.get_process_delta_time(), 0.1)
		var wordt := ""
		for q: Array in ADEM: if adem["lang"] >= q[0]: wordt = q[1]
		if wordt == nu: continue
		nu = wordt
		r.wereld.zet_beeld("adem", nu)

# ------------------------------------------------------------------ 4: de diepe Haa, en de schelpen

func _haa() -> void:
	r.zoom("")
	await r.naar_het_vlak()
	if (await r.schrijf(HAA, "los", "gleuf", ["een_streep_en_een_ronde_bocht"])).is_empty(): return
	r.hoor("letter_" + HAA)
	_lichtje_kijkt()
	await r.zeg(["geen_lichtje_nodig", "haa_dik_is_thuis"])
	await r.meeroepen(HAA)
	await r.thuis(HAA)
	if r.gestopt: return
	r.af("haa")
	_leg_grapjes()

## Er vliegt een lichtje aan van de toren. Het hangt even boven hem, kijkt, en gaat weer terug: hij heeft er geen nodig.
func _lichtje_kijkt() -> void:
	if Hoofd.rust or r.vlak == null or not is_instance_valid(r.vlak): return
	var van: Vector2 = r.vlak.vandaan
	var letter: Rect2 = r.vlak.letter_vak()
	var z := TekenLicht.Zwever.new()
	r._boven.add_child(z)
	r.hoor("lichtje_vlieg", -4.0)
	var hier := Vector2(letter.get_center().x, letter.position.y - 20.0)
	z.kom(van, hier, 0.7)
	await r.pauze(1.2)
	if not is_instance_valid(z): return
	z.kom(z.plek(), hier + Vector2(26, 10), 0.4)
	await r.pauze(0.8)
	if not is_instance_valid(z): return
	r.hoor("zwiep", -8.0)
	z.kom(z.plek(), van, 0.7)
	await r.pauze(0.7)
	if is_instance_valid(z): z.ga_weg()

func _schelpen() -> void:
	_op_je_plek()
	r.zoom("")
	r.hoor("slok")
	r.beeld("theeglas", "theeglas#leeg")                     # zijn glas is leeg: daar komen de parels in
	await Zeepoort.schelpen(r)
	if r.gestopt: return
	_twee_dezelfde()
	if not await r.schelpen({"zinnen": ["schelpen_er_zit_een_klank_in"], "hints": ["hint_een_bij_je_oor"], "pot": "glas"}): return
	r.beeld("theeglas", "theeglas#parel")
	r.af("schelpen")
	_leg_grapjes()
	r.kijk_naar("poortbord")
	await r.fluister(ZEE, "poortbord")                       # het kind mag nu ook nog eens naar de schelpen, of naar de haak

## Eerst luisteren. Hoorde het kind er twee, of wacht het even, dan zegt Stip wat er nog meer kan.
func _twee_dezelfde() -> void:
	var spel: Schelpen = r._zee_("schelpen")
	await r.tot(func() -> bool: return is_instance_valid(spel.vlak) and r._wacht["wat"] == "schelp", 8.0)
	var v := [spel.vlak]
	if r.gestopt or not is_instance_valid(v[0]): return
	await r.tot(func() -> bool: return not is_instance_valid(v[0]) or not v[0].in_de_pot.is_empty() or r._spreekt == "" and (v[0].geluisterd >= 2 and not v[0].bezig() or v[0].stilte > 2.5))
	if r.gestopt or not is_instance_valid(v[0]) or not v[0].in_de_pot.is_empty() or r._wacht["wat"] != "schelp": return
	r.zeg("twee_dezelfde_schelpen")

# ------------------------------------------------------------------ 5: de poort

func _poort() -> void:
	r.hoor("klop")                                           # zo doet een tik meteen iets
	_op_je_plek()
	r.zoom("")
	if not r.is_af("poort_1"):                               # hij hangt los boven zijn plek, zakt, krult in, en krijgt twee armen; en dan is het aan het kind
		if not await r.stap_in_het_bord(ZEE, 1, {"al": [0, 2]}): return
	if not await r.schrijf_bord(ZEE, {"wie": ["er", "kind", "er"], "hulp": "gleuf", "al": 3 if r.is_af("poort_1") else 0, "na": func(i: int) -> void: r.af("poort_%d" % i)}): return
	r._deed[ZEE] = true
	if await r.lees(ZEE, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("golf")
	await r.zeg("bahr_dat_is_de_zee")
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("poort")
	r.beeld("poortbord", "poortbord#licht")
	r.hoor("lantaarn")
	r.praten.fluisteraars.erase("poortbord")
	r.af("poort")
	_leg_grapjes()

## De haak springt los, de poort zwaait open, en het licht valt naar binnen. En Baba gaat naar huis: zijn thee is op.
func _open() -> void:
	_op_je_plek()
	r.kijk_naar("zeepoort")
	await r.pauze(0.3)
	await Zeepoort.open(r, func() -> void: for id: String in ["speler", "maatje"]: _doe(id, "blij", 900))
	if r.gestopt: return
	_kijk_naar("baba")
	r.houding("baba", "")
	_doe("baba", "wuif", 800)
	await r.pauze(0.9)
	await _gaat_weg("baba", RECHTS_WEG)

# ------------------------------------------------------------------ 6: eten voor onderweg

func _palm() -> void:
	r.kijk_naar_ons()
	r.weg("baba")
	r.hoor("hoeven", -8.0)
	await r.samen([_komt_van.bind("nabil", LINKS_WEG, "nabil"), Zeepoort.kar_komt.bind(r)])
	if r.gestopt: return
	r.opschrift("pot", PALM, "alles")
	r.beeld("honingpot", "honingpot#licht")
	await _zeg("nabil_ik_breng_eten")
	r.zoom("pot")
	await r.pauze(0.6)
	if r.gestopt: return
	r.toon_bord(PALM, ["goud", "goud", "goud"])
	await r.zeg("die_letters_ken_je_allemaal")
	if await r.lees(PALM, false) == "": return
	await r.zeg("nachl_dat_zijn_palmbomen")
	if r.gestopt: return
	r.sluit_bord()
	r.zoom("")
	await _zeg("nabil_eentje_meer_kon_niet")
	if r.gestopt: return
	r.af("palm")
	_leg_grapjes()
	r.kijk_naar("honingpot")
	r.zeg("hier_zit_honing_in")                              # het kind mag al tikken

# ------------------------------------------------------------------ 7: het lichtje zit los

var _bij: Sprite2D                     ## Zayn: boven de pot, en zolang het bord er hangt eroverheen
var _boven_het_bord: Node2D
var _zijn_licht: TekenLicht.Zwever

func _honing() -> void:
	_op_je_plek()
	r.zoom("pot")
	_bij = Zeepoort.zayn(r)
	r.hoor("bij_zoemt")
	if is_instance_valid(_bij): _bij.blij()
	await r.pauze(0.9)
	await r.fluister(BIJ, "honingpot")                       # "na... h... l": zo klinkt het zonder dat lichtje
	r.praten.fluisteraars.erase("honingpot")
	if r.gestopt: return
	_zayn_erover()
	if not await r.lichtje_los(BIJ, 1, {"boven": PALM, "buik": "djiem", "zinnen": ["dat_lichtje_zit_los"], "hints": ["hint_kijk_naar_het_lichtje", "hint_zayn_wil_het_hebben"], "zeg": _nog_een_palm, "weg": _zayn_vangt, "blaas": _zayn_blaast}): return
	r._deed[BIJ] = true                                      # het kind maakte dit bord zelf
	await r.zeg("nu_jij")                                    # in de ballon stond nog dat het lichtje los zat
	if await r.lees(BIJ, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("bij")
	await r.zeg("nahl_dat_zijn_bijen")
	if r.gestopt: return
	r.sluit_bord()
	r.opschrift("pot", BIJ, "alles")
	r.zoom("")
	if is_instance_valid(_zijn_licht): _zijn_licht.ga_weg()

## Zolang het bord groot in beeld is hangt Zayn eroverheen: hij is van de plek, en zou er anders achter zitten.
func _zayn_erover() -> void:
	if not is_instance_valid(_bij) or not r.op_plek() or Hoofd.rust: return
	r.zoom("")
	_boven_het_bord = Node2D.new()
	_boven_het_bord.z_index = 60
	r._boven.add_child(_boven_het_bord)
	var nul: Vector2 = r.wereld.op_scherm(Vector2.ZERO)
	_boven_het_bord.position = nul
	_boven_het_bord.scale = Vector2.ONE * (r.wereld.size.x / 270.0)
	_bij.reparent(_boven_het_bord, false)

func _naar_zayn(p: Vector2) -> Vector2: return (p - _boven_het_bord.position) / _boven_het_bord.scale.x

## Zayn vangt het lichtje, en gaat erop zitten.
func _zayn_vangt(p: Vector2) -> void:
	if not is_instance_valid(_bij) or not is_instance_valid(_boven_het_bord): return
	_zijn_licht = TekenLicht.Zwever.new()
	r._boven.add_child(_zijn_licht)
	r._boven.move_child(_zijn_licht, _boven_het_bord.get_index())
	_zijn_licht.kom(p, p, 0.05)
	r.hoor("bij_zoemt", -3.0)
	await _bij.vliegt(_naar_zayn(p) + Vector2(0, -9), 0.7)
	if r.gestopt or not is_instance_valid(_bij): return
	_bij.zit(_naar_zayn(p) + Vector2(0, -6))
	_bij.blij()
	r.hoor("ster")
	await r.pauze(0.6)

func _zayn_blaast(p: Vector2) -> void:
	if not is_instance_valid(_bij) or not is_instance_valid(_boven_het_bord): return
	r.hoor("bij_zoemt")
	await _bij.vliegt(_naar_zayn(p) + Vector2(18, -6), 0.6)
	r.hoor("haak_zucht", -6.0)

## Het lichtje lag weer boven de letter: er staat nachl, en Nabil haalt er nog een. De eerste keer gaat het bord even weg, dan zie je de kar doorzakken.
func _nog_een_palm(keer: int) -> void:
	if keer == 1:
		r.sluit_bord()
		if is_instance_valid(_boven_het_bord): _boven_het_bord.visible = false
		await r.pauze(0.3)
		await r.zeg("nabil_nog_eentje")
		await Zeepoort.tweede_palm(r)
		_doe("nabil", "blij", 700)
		await r.pauze(0.8)
		if is_instance_valid(_boven_het_bord): _boven_het_bord.visible = true
		return
	Zeepoort.tweede_palm(r)
	await r.zeg(["nabil_nog_eentje", "kijk_eens_naar_de_diepe_haa"] if keer == 2 else ["kijk_eens_naar_de_diepe_haa"])

func _pot_glimt() -> void:
	if not r.op_plek(): return
	r.hoor("bij_zoemt", -8.0)
	for i in 3: r.wereld.deeltjes().glans((r.wereld.vlak_van("honingpot").get_center() + Vector2(randf_range(-14.0, 14.0), randf_range(-16.0, -4.0))).round(), i * 0.15)

func _bijen() -> void:
	r.zoom("")
	r.opschrift("pot", BIJ, "alles")
	if is_instance_valid(_boven_het_bord): _boven_het_bord.queue_free()
	_bij = Zeepoort.zayn(r)
	if is_instance_valid(_bij): _bij.blij()
	r.kijk_naar("honingpot")
	await Zeepoort.bijen(r)
	await _zeg("nabil_bijen_passen_beter")
	if r.gestopt: return
	r.geen_grapje("honingpot")
	if not await r.lok("tik:honingpot", _pot_glimt): return      # een tik, en hij gaat in je tas
	await r.krijg("honingpot", "honingpot")
	Zeepoort.bijen_weg(r)
	if r.gestopt: return
	if is_instance_valid(_bij):
		if not Hoofd.rust: await _bij.vliegt(Vector2(-30, 150), 0.8)
		if is_instance_valid(_bij): _bij.queue_free()
	r.beeld("honingpot", "honingpot#licht")                  # het deksel gaat er weer op
	r.af("bijen")
	_leg_grapjes()

# ------------------------------------------------------------------ 8: wij

func _rana() -> void:
	_op_je_plek()
	await r.loopt("nabil", "nabil_opzij")                    # anders staat hij voor haar
	await _komt_van("rana", VAN_DE_BOOT, "rana")              # van achter de boot
	if r.gestopt: return
	await Zeepoort.doek_eraf(r)
	r.zet("rana", "", {"plaat": "rana@zeil"})
	await _zeg(["rana_hier_een_zeil", "rana_ik_schreef_wie_er_vaart"])
	if r.gestopt: return
	r.zet("rana", "", {"plaat": "rana@mast", "houding": "hijst"})
	await Zeepoort.hijst(r)
	await r.pauze(0.4)
	r.opschrift("zeil", ZEIL, [0, 2, 3, 4, 5])
	r.zet("rana", "", {"plaat": "rana", "houding": ""})
	await r.fluister(WIJ, "boot")

func _zeil() -> void:
	if not _net("rana"): await r.fluister(WIJ, "boot")
	if not await r.schrijf_bord(ZEIL, {"wie": ["er", "kind", "er", "er", "er", "er"], "hulp": "pijlen", "al": 6 if r.is_af("zeil_1") else 0, "na": func(i: int) -> void: r.af("zeil_%d" % i)}): return
	r._deed[ZEIL] = true
	if await r.lees_twee(ZEIL, 0) == "": return              # het tweede kent het kind van haar hut; het eerste doet het zeil voor
	await r.zeg("nahnoe_hoenaa_wij_zijn_hier")
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("zeil")
	r.hoor("lantaarn")
	r.praten.fluisteraars.erase("boot")
	r.beeld("boot", "boot#licht")
	await _zeg("rana_ik_blijf_droog")
	if r.gestopt: return
	r.af("zeil")
	_leg_grapjes()

# ------------------------------------------------------------------ 9: wie klappert daar?

func _schaduw() -> void:
	r.kijk_naar_ons()
	await r.samen([Zeepoort.schaduw.bind(r), func() -> void:
		await r.pauze(1.0)
		r.hoor("klepper_ver")
		for id: String in ["speler", "maatje", "nabil", "rana"]: _doe(id, "schrik", 600)
		await r.pauze(1.2)])

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier := Platen.punten(PLEK)
	var uit := Reis.vooruit([PLEK], ["baba", "baba@haak", "nabil", "rana", "rana@zeil", "rana@mast"])
	uit.append_array(Roepen.vooruit([BAA, RAA], hier, [["poort", ZEE], ["pot", PALM], ["pot", BIJ], ["zeil", ZEIL]]))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(HAA, float(hier["haak"]["hoog"]))))
	uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(HAA, "los", "gleuf"))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(HAA + "_los", hoog))
	for wat: String in ["haa", "haa_dik"]: uit.append(func(bij: Control) -> void: for i: String in ["rust", "0", "1", "2"]: _plaatje(bij, "spul", "snuit/keel_%s_%s" % [wat, i]))
	uit.append_array(load("res://kern/regie/schelpen.gd").klaar())
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([ZEE, ZEIL]))
	for woord: String in [ZEE, PALM, BIJ, ZEIL]: for stand: String in ["dof", "goud"]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(woord, Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return stand)))
	for plaatje: String in ["golf", "palmboom", "bij", "dieren"]: uit.append(func(bij: Control) -> void: _plaatje(bij, "licht", plaatje))
	for namen: Array in [["haak_zucht", "lap_wrijft", "glinster", "letter_haa_dik"], ["golf_poort", "schelp_kier", "schelp_klik", "schelp_lacht", "parel_rolt", "parel_ting"], ["haak_springt", "poort_open", "kar_kraakt", "kurk", "bij_zoemt"],
			["bijen_zeven", "gieten", "doek", "wapper", "vleugels", "klepper_ver", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit

static func _plaatje(bij: Control, soort: String, naam: String) -> void:
	if not Platen.heeft(soort, naam): return
	var t := TextureRect.new()
	t.texture = Platen.plaat(soort, naam).tex
	bij.add_child(t)
