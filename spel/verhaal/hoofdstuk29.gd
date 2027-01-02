# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 29, het vierde van verhaal 6. De wolken: Ghajn en het vogeltje alleen. Wat er gebeurt staat in docs/VERHAAL-6.md (hoofdstukje 4); de nummers hieronder zijn die van de stappen daar.
## Het speelt helemaal in de boot, eerst in de wolken en dan bij de rots. Alles gaat na elkaar; na elke taak kan een kind stoppen. Er is geen uitgang.
## De wolken en het schuiven van het water horen bij het beeld van nu: `_zee` zet ze na terugkomen weer goed.

const PLEK := "zee"
const AJN := "ajn"
const GHAJN := "ghajn"
const WOLKEN := "ghajm"
const SCHAPEN := "ghanam"
const LUCHT := "samaa"
const NEST := "oessj"
const LAMPEN := ["faa", "qaaf"]
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const DE_MEEUW := ["tik:meeuw", "tik:vlag", "tik:mast"]
const HET_ZEIL := ["tik:zeil", "tik:mast"]
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder.
const LOKT := {"gorgel": [3.4, INF], "meeuw": [3.0, INF], "zeil": [3.0, 8.5]}      ## INF = dan komen eerst de hints
const HINT_NA: Array[float] = [14.0, 27.0]      ## s stil bij de lichtjes van de schapen: niet op 6, 20 of 34, want dan fluistert het bord zelf
const AJN_OP_HEM := Rect2(-23.4, -84.2, 57.0, 77.9)      ## daar ligt Ajn op zijn kop, vanaf zijn voetpunt: `rollen`.`letter` in beeld/dieren/walvis.json
const DRUP_S := 0.75                   ## s: zo lang is de druppel onderweg

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {PLEK: _zee}
	if r.van_voren():
		r.zet("ooievaar", PLEK + "/qamar_rand")
		r.zet("walvis", PLEK + "/walvis", {"plaat": "walvis", "houding": "touw"})
		r.beeld(PLEK + "/touw", "touw#kaalstrak", true)
	await r.begin(PLEK, {"speler": "konijn@zwemvest", "maatje": "stip@zwemvest"})
	_zit()
	await r.taken([
		r.taak("grijs", PLEK, "vanzelf", _grijs),
		r.taak("varen", PLEK, "vanzelf", _varen).na("grijs"),
		r.taak("oog", PLEK, "vanzelf", _oog).na("varen"),
		r.taak("gorgel", PLEK, "dier:walvis", _gorgel, ["hint_kijk_naar_het_touw", "hint_bij_wie_er_gorgelt"]).na("oog").zegt("hij_gorgelt").anders_vanzelf(),
		r.taak("ghajn", PLEK, "vanzelf", _ghajn).na("gorgel"),
		r.taak("wolk", PLEK, "vanzelf", _wolk).na("ghajn"),
		r.taak("schaap", PLEK, "vanzelf", _schaap).na("wolk"),
		r.taak("vegen", PLEK, "vanzelf", _vegen).na("schaap"),
		r.taak("meeuw", PLEK, DE_MEEUW, _meeuw, ["hint_omhoog", "hint_meeuw"]).na("vegen").zegt("daar_mist_nog_iets_de_meeuw").anders_vanzelf(),
		r.taak("lucht", PLEK, "vanzelf", _lucht).na("meeuw"),
		r.taak("nest", PLEK, "vanzelf", _nest).na("lucht"),
		r.taak("thuis", PLEK, "vanzelf", _thuis).na("nest"),
		r.taak("zeil", PLEK, HET_ZEIL, _zeil).na("thuis").anders_vanzelf(),
		r.taak("dag", PLEK, "vanzelf", _dag).na("zeil"),
	])
	await r.slot()

# ------------------------------------------------------------------ de plek: wat er klaarligt als het kind binnenkomt

func _zee() -> void:
	if not r.is_af("varen"): Zee.in_de_wolken(r)
	elif not r.is_af("vegen"): Zee.in_de_wolken(r, "paal")
	else: Zee.bij_de_rots(r)
	r.opschrift("zeil", "nahnoe_hoenaa", "alles")
	if r.is_af("varen"): r.opschrift("rots", SCHAPEN if r.is_af("schaap") else WOLKEN, "alles" if r.is_af("wolk") else [1, 2])
	if r.is_af("vegen"): _vlag()
	if r.is_af("meeuw") and not r.is_af("lucht"): Zee.meeuw_vliegt(r, true)
	_leg_grapjes()
	_zit()
	_lokt()

func _zit() -> void:
	if not r.op_plek(): return
	for id: String in ["speler", "maatje"]: if r.wereld.dier(id) != null: r.wereld.dier(id).houding = "zit"

## De vlag waait: alleen dan zie je haar letters. Eerst is ze grijs, met achteraan een lege plek.
func _vlag() -> void:
	if r.is_af("lucht"):
		r.beeld(PLEK + "/vlag", "vlag#blauw", true)
		r.opschrift("vlag", LUCHT, "alles")
	else:
		r.beeld(PLEK + "/vlag", "vlag#grijs", true)
		r.opschrift("vlag", LUCHT, [0, 1, 2])

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {"walvis": _knipoog, "zeil": r.lees_bord.bind("nahnoe_hoenaa")}
	if not r.is_af("vegen"): r.grapjes["boot"] = ["wacht_we_zijn_er_bijna"]
	else:
		r.grapjes.merge({"rotsbord": _kies_nog_eens, "water": _stuur, "zee": _stuur, "toren": _deur, "trap": _rondje})
		r.geen_grapje("rotsbord")
	if r.is_af("lucht"):
		r.grapjes["vlag"] = r.lees_bord.bind(LUCHT)
		r.grapjes["mast"] = r.lees_bord.bind(LUCHT)

# ------------------------------------------------------------------ waar je op kunt tikken

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w
## Speelde dit stuk net nog? Anders komt het kind hier terug in het spel, en dan hoort het eerst waar het verhaal was.
func _net(stuk: String) -> bool: return stuk in r.stappen
## Kan er nu iets leuks tussendoor? Alleen als het verhaal op het kind wacht en niemand praat.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu and r.wachten._raak == null

## Hij knipoogt.
func _knipoog() -> void:
	r.hoor("blub", -4.0)
	var hij := _dier("walvis")
	if hij == null: return
	if hij.houding == "bult": _doe("walvis", "bult_knipper", 420)
	else: _doe("walvis", "knipoog", 520)

## Vrij varen. De schapen kijken mee, en lopen met je op.
func _stuur() -> void:
	for d: String in ["water", "zee"]: r._zei_bij.erase(d)
	if not _kan_nu(): return
	var w := r.wereld
	r.beeld(PLEK + "/schapen", "schapen#mee", true)
	await r.sleep_vrij()
	if not _hier(w): return
	r.beeld(PLEK + "/schapen", "schapen#graast", true)
	_zit()

## Het bord op de deur bromt, heel ver weg.
func _deur() -> void:
	r._zei_bij.erase("toren")
	r.hoor("brom_1", -13.0)
	r.tussendoor(["dat_bord_is_voor_morgen"])

## Naar de trap: de boot vaart er een rondje omheen, en door het water zie je de treden lopen.
var _vaart_rond := false
func _rondje() -> void:
	r._zei_bij.erase("trap")
	if _vaart_rond or not _kan_nu(): return
	_vaart_rond = true
	var w := r.wereld
	r.zoom("trap")
	Zee.vaart(r, 30.0)
	r.hoor("klots")
	for i in 3:
		await r.pauze(0.7)
		if not _hier(w) or not _kan_nu(): break
		r.hoor("plonsje", -8.0)
		w.deeltjes().glans(Vector2(236 + i * 7, 224 + i * 9))
	if _hier(w):
		Zee.vaart(r, 0.0)
		if r.wachten._raak == null: r.zoom("")
		_vlag()
	_vaart_rond = false

## Het bord op de paal: de lichtjes zweven op, en het kind kiest nog eens. Bij wolken wordt alles weer grijs, en na drie tellen hupt het goede lichtje er vanzelf op.
var _kiest := false
func _kies_nog_eens() -> void:
	r._zei_bij.erase("rotsbord")
	if _kiest or not _kan_nu(): return
	_kiest = true
	var w := r.wereld
	await r.kies_puntjes(SCHAPEN, 1, {"anders": {"jaa": WOLKEN}, "zweven": 3, "vrij": true, "zeg": func(wie: String, _keer: int) -> void:
		r.sluit_bord()
		if wie != "jaa":
			r.beeld(PLEK + "/schapen", "schapen#kijkt")
			r.hoor("schaap")
			return
		r.opschrift("rots", WOLKEN, "alles")
		r.hoor("wind_grijs")
		r.zeg("oei_nog_meer_wolken")
		await Zee.even_grijs(r)}
	)
	if _hier(w):
		r.opschrift("rots", SCHAPEN, "alles")
		r.beeld(PLEK + "/schapen", "schapen#graast", true)
	_kiest = false

# ------------------------------------------------------------------ lokken: er gebeurt iets waar je op wilt tikken

## Op welke taak het verhaal nu wacht ("" = op geen). Zolang het wacht is `_stap` nog de vorige.
func _wacht_op() -> String: return r.wachten._hoofd.naam if r.op_plek() and r.wachten.wacht_nu and r.wachten._hoofd != null else ""

func _lokt() -> void:
	var w := r.wereld
	var tel := 0.0
	var nr := 0
	while true:
		await r.get_tree().process_frame
		if not _hier(w): return
		var q: Array = LOKT.get(_wacht_op(), [])
		if q.is_empty() or not _kan_nu() or Hoofd.nu.blad() != null or _vaart_rond:
			tel = 0.0
			continue
		if r._stil > q[1]:
			r.wachten.dan_maar_vanzelf()
			continue
		tel += r.get_process_delta_time()
		if tel < q[0]: continue
		tel = 0.0
		nr += 1
		match _wacht_op():
			"gorgel": _gorgelt()
			"meeuw": r.grapje("meeuw")
			"zeil":
				if nr % 3 == 0: r.grapje("zee")              # en je mag ook varen
				else: r.grapje("zeil")

# ------------------------------------------------------------------ hulpjes

## Praten, en Qamar kijkt naar wie er praat.
func _zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		await r.tot(r._vrij)
		if r.gestopt: return
		await r.zeg(id)

func _walvis(houding: String) -> void: r.houding("walvis", houding)

func _gorgelt() -> void:
	if _dier("walvis") == null: return
	_doe("walvis", "gorgel", 1700)
	Zee.gorgel(r)
	var kop: Vector2 = _dier("walvis").voet() + Vector2(34, -48)
	for i in 5: r.wereld.deeltjes().glans((kop + Vector2(randf_range(-9, 9), randf_range(-10, 4))).round(), i * 0.2)

## De letter met ogen ligt precies op zijn kop: de open boog van zijn mond is de grote boog van Ajn. Zelf doet de walvis zolang zijn oog weg: anders kijken er drie.
func _letter_op_de_walvis() -> LetterFiguur:
	var hij := _dier("walvis")
	if hij == null: return null
	r.weg_met_figuur()
	_walvis("letter")
	var vak := Rect2(hij.voet() + AJN_OP_HEM.position, AJN_OP_HEM.size)
	var f := LetterFiguur.maak(AJN, 104.0)
	f.scale = Vector2.ONE * vak.size.y / f.vlak().size.y
	f.position = vak.get_center()
	f.vrij_boven = 6.0
	f.z_index = 4050
	r.wereld.toneel().add_child(f)
	r.figuur = f
	r.hoor("glinster")
	r.wereld.deeltjes().strooi("ster", vak.get_center(), 12, 24.0)
	return f

# ------------------------------------------------------------------ 1: grijs, en twee lantaarns

func _grijs() -> void:
	Zee.in_de_wolken(r)
	await r.pauze(0.6)
	await _zeg(["alles_is_grijs", "en_waar_is_de_lucht", "qamar_zo_was_het_elke_nacht"])
	if r.gestopt: return
	var boten := {}
	for i in 2: boten[LAMPEN[i]] = Zee.mistboot(r, LAMPEN[i], i)
	r.hoor("tinkel", -4.0)
	await r.pauze(0.5)
	await r.zeg("daar_twee_bootjes")
	var over: Array = LAMPEN.duplicate()
	while not over.is_empty():
		var wie: String = await r.roep_bootjes(over)
		if wie == "": return
		over.erase(wie)
		Zee.zwaait(r, boten[wie])
		await r.pauze(0.5)

func _varen() -> void:
	r.zoom("")
	Zee.mistboten_weg(r)                                     # de sleep tekent zijn eigen twee lantaarns
	if not await r.sleep({"mist": true, "lantaarns": LAMPEN, "letters": ["noen"], "zinnen": ["vaar_er_maar_naartoe"]}): return
	Zee.touw(r, "kaal")

## Er is licht genoeg om een paal te zien. De walvis is weg, en het touw hangt slap. Het kind schrijft zijn oog in de mist, en waar het veegt wordt de lucht helder.
func _oog() -> void:
	r.zoom("")
	_duikt()
	r.opschrift("rots", WOLKEN, [1, 2])
	await Zee.paal(r)
	if r.gestopt: return
	await r.pauze(0.3)
	await r.naar_het_vlak()
	_lichtje_te_vroeg()
	if not await r.veeg(AJN, {"beeld": "ruit/walvis", "zinnen": ["waar_is_onze_walvis"]}): return
	await r.meeroepen(AJN)
	if r.gestopt or not is_instance_valid(r.vlak): return
	if is_instance_valid(r.figuur):
		r.hoor("glinster", -4.0)
		r.figuur.hide()
	if r.vlak is Damp:                                       # precies daarachter gaat het oog open
		(r.vlak as Damp).beeld = "ruit/walvis_open"
		(r.vlak as Damp)._achter.queue_redraw()
	r.hoor("adem_groot")
	await r.pauze(1.3)
	if r.gestopt: return
	r.zet("walvis", PLEK + "/walvis", {"plaat": "walvis", "houding": ""})
	r.weg_met_figuur()
	r.sluit_vlak()
	_doe("walvis", "wijd", 900)
	r.hoor("plons_klein")
	await r.pauze(1.0)
	if r.gestopt: return
	r.af("oog")
	_gorgelt()                                               # hij neemt een slok zee, en legt zijn kop achterover
	await r.pauze(1.2)
	r.zeg("hij_gorgelt")                                     # het kind mag al tikken

## Zet het kind nu al een lichtje boven Ajn (een tikje in de mist, boven in het beeld en naast het spoor), dan kijkt Ghajn even om de hoek. Een keer; vegen mag overal.
func _lichtje_te_vroeg() -> void:
	if not await r.tot(func() -> bool: return r.vlak is Damp, 3.0): return
	var v := r.vlak as Damp
	var kwam := [false]
	v.tikje.connect(func(p: Vector2) -> void:
		var letter := Schrijver.kader([v._punt])
		if kwam[0] or v._fase != "schrijft" or p.y > letter.position.y + letter.size.y * 0.3 or p.distance_to(TekenLicht.dichtst(p, v._punt)) < 1.4 * v._dik: return
		kwam[0] = true
		r._gluur(GHAJN)
		await r.zeg_nu([])
		await r.klank("naam_" + GHAJN)
		if not r.gestopt: await r.zeg("die_komt_zo"))

## Eerst zakt zijn kop, dan zijn bult, en dan is er alleen nog een kringetje.
func _duikt() -> void:
	if _dier("walvis") == null: return
	r.hoor("plons_klein", -2.0)
	for h: String in ["bult", "dicht"]:
		_walvis(h)
		await r.pauze(0.4)
	r.weg("walvis")
	r.grapje("zee")

# ------------------------------------------------------------------ 2: Ghajn

func _gorgel() -> void:
	r.zoom("oog")
	await r.pauze(0.35)
	if _letter_op_de_walvis() == null: return
	await r.zeg("kijk_dit_is_ajn")
	await r.klank("klank_ajn")
	if r.gestopt or not is_instance_valid(r.figuur): return
	await _druppel()
	await r.zeg("een_lichtje_erboven_ghajn")
	await r.klank("klank_ghajn")
	if r.gestopt: return
	if is_instance_valid(r.figuur): r.figuur.hide()          # anders steekt zijn lichtje boven haar snuit uit
	_gorgelt_mee()
	await r.snuit("keel_ghajn", {"tong": ["doe_maar_of_je_gorgelt"], "klank": "klank_ghajn"})
	await r.pauze(1.4)                                       # nog een tik, en ze doet het nog eens
	await r.tot(func() -> bool: return not is_instance_valid(r.groot) or not r.groot._bezig, 6.0)
	r.snuit_weg()
	if is_instance_valid(r.figuur): r.figuur.show()
	await r.zeg("roep_zijn_naam")
	await r.nazeggen(GHAJN)
	if r.gestopt: return
	r.af("gorgel")
	await _schrijf_ghajn()

## Tikt het kind op haar snuit, dan gorgelt Stip mee.
func _gorgelt_mee() -> void:
	await r.tot(func() -> bool: return is_instance_valid(r.groot) and r.groot._beeld != "rust", 8.0)
	if not r.gestopt and is_instance_valid(r.groot): Zee.gorgel(r, "stip")

## Er staat nu een Ghajn die zijn lichtje nog niet heeft, precies waar Ajn stond. Dan spuit de walvis een dikke druppel omhoog; die blijft hangen, en gaat licht geven.
func _druppel() -> void:
	var was := r.figuur
	var hij := LetterFiguur.maak(GHAJN, was.hoog)
	hij.toont = 0
	var px := LetterFiguur.PX
	hij.scale = was.scale * (float(was._om.size.x) / hij._om.size.x)      # even breed: de een is met zijn lichtje hoger
	hij.z_index = was.z_index
	hij.vrij_boven = 6.0
	hij.position = was.position + (Vector2(was._om.end) - was._midden()) * px * was.scale - (Vector2(hij._om.end) - hij._midden()) * px * hij.scale
	hij._t = was._t
	hij._blik = was._blik
	hij._straks = 30.0
	was.get_parent().add_child(hij)
	r.weg_met_figuur()
	r.figuur = hij
	Zee.gorgel(r)
	hij.doe("wiebel")
	await r.pauze(0.7)
	if not r.op_plek() or not is_instance_valid(hij): return
	r.hoor("walvis_spuit")
	var naar: Vector2 = hij.lichtje_plek(0)
	if not Hoofd.rust:
		var s := Sprite2D.new()
		var q := Platen.dier("walvis", "drup", 0)
		s.texture = q.tex
		s.offset = -q.tex.get_size() * 0.5
		s.centered = false
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.z_index = 4051
		var van := naar + Vector2(-2, 30)
		s.position = van
		r.wereld.toneel().add_child(s)
		var t := s.create_tween()
		t.tween_method(func(d: float) -> void: s.position = (van.lerp(naar, d) - Vector2(0.0, 30.0 * sin(d * PI))).round(), 0.0, 1.0, DRUP_S)
		await r.tot(func() -> bool: return not t.is_running(), 2.0)
		await r.pauze(0.35)                                  # hij blijft hangen
		if is_instance_valid(s): s.queue_free()
	if not is_instance_valid(hij): return
	hij.toont = -1
	Geluid.toon("lichtje_land", 4)
	if r.op_plek(): r.wereld.deeltjes().strooi("ster", naar, 7, 7.0)
	hij.doe("stuiter")

## Het kind ging na de druppel weg: hij gorgelt nog eens.
func _ghajn() -> void:
	if _net("gorgel") and r.is_af("ghajn"): return
	r.zoom("oog")
	await r.pauze(0.35)
	if _letter_op_de_walvis() == null: return
	await _druppel()
	await r.zeg("een_lichtje_erboven_ghajn")
	await _schrijf_ghajn()

func _schrijf_ghajn() -> void:
	r.weg_met_figuur()
	_walvis("druppel")
	r.zoom("")
	await r.naar_het_vlak()
	if (await r.schrijf(GHAJN, "los", "gleuf", ["eerst_ajn_dan_een_druppel"])).is_empty(): return
	r.hoor("letter_" + GHAJN)
	await r.zeg("stip_ghajn_is_thuis")
	await r.meeroepen(GHAJN)
	await r.thuis(GHAJN)
	if r.gestopt: return
	_walvis("")
	_doe("walvis", "blij", 1000)
	r.hoor("druppel_plop")                                   # de druppel valt terug
	r.af("ghajn")

# ------------------------------------------------------------------ 4: wat staat daar?

func _wolk() -> void:
	r.kijk_naar("rotsbord")
	r.zoom("bord")
	await r.pauze(0.5)
	await r.fluister(WOLKEN, "rotsbord")
	if not await r.schrijf_bord(WOLKEN, {"wie": ["kind", "er", "er"], "hulp": "pijlen"}): return
	r._deed[WOLKEN] = true
	if await r.lees(WOLKEN, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("wolk")
	await r.zeg("ghajm_dat_zijn_wolken")
	if r.gestopt: return
	r.sluit_bord()
	r.zoom("")
	r.beeld(PLEK + "/rotsbord", "rotsbord#licht")
	r.wakker("rots")
	r.hoor("lantaarn")
	r.praten.fluisteraars.erase("rotsbord")
	await _zeg("qamar_het_staat_er")

# ------------------------------------------------------------------ 5: mèèè

func _schaap() -> void:
	r.zoom("")
	r.hoor("schaap", -2.0)
	Zee.gat(r, Vector2(166, 214), 16.0)
	await r.pauze(0.9)
	await r.zeg("zei_die_wolk_iets")
	if r.gestopt: return
	_doe("ooievaar", "veegt", 1300)                          # ze veegt met haar vleugel over het bord: de lichtjes raken los
	r.hoor("veeg", -4.0)
	await r.pauze(0.7)
	r.toon_bord(WOLKEN, ["goud", "goud", "goud"])
	await r.pauze(0.5)
	var bezig := [true]
	_hints_bij_de_schapen(bezig)
	var wie: String = await r.kies_puntjes(SCHAPEN, 1, {"anders": {"jaa": WOLKEN}, "zweven": 3, "helpt": "noen", "zinnen": ["wie_hoor_je_in_het_midden"], "zeg": _nog_meer_wolken})
	bezig[0] = false
	if wie == "": return
	r._deed[SCHAPEN] = true                                  # het kind zette zelf de lichtjes
	if await r.lees(SCHAPEN, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("schaap")
	await r.zeg("ghanam_dat_zijn_schapen")
	if r.gestopt: return
	r.sluit_bord()
	r.opschrift("rots", SCHAPEN, "alles")

## Er staat weer ghajm: het wordt zo grijs dat je alleen Stips oren nog ziet.
func _nog_meer_wolken(_wie: String, _keer: int) -> void:
	r.sluit_bord()
	r.opschrift("rots", WOLKEN, "alles")
	r.zeg("oei_nog_meer_wolken")
	await Zee.weer_wolken(r)
	await r.tot(r._vrij, 4.0)

## Doet het kind niets, dan zegt Stip waar het te vinden is.
func _hints_bij_de_schapen(bezig: Array) -> void:
	var nr := 0
	while bezig[0] and not r.gestopt and nr < HINT_NA.size():
		await r.get_tree().process_frame
		if not is_instance_valid(r.vlak) or r._spreekt != "" or r._wacht["soort"] != "schrijf": continue
		if r.vlak.stilte() < HINT_NA[nr]: continue
		r.tussendoor([["hint_in_je_boekje", "hint_het_nest_met_een_ei"][nr]])
		nr += 1

## Het kind veegt de wolken weg, met zijn hele hand. Drie blijven er liggen, op het gras, en die hebben pootjes.
func _vegen() -> void:
	r.zoom("")
	r.kijk_naar_ons()
	await Zee.wolken_worden_schapen(r, func() -> void:
		_doe("ooievaar", "veegt", 1300)
		_doe("maatje", "wijs", 1200))
	if r.gestopt: return
	_walvis("bult")                                          # met zijn kop omhoog zit hij voor de trap
	for id: String in ["speler", "maatje"]: _doe(id, "blij", 900)
	await _zeg("qamar_die_leken_er_ook_zo_op")
	if r.gestopt: return
	r.af("vegen")
	_vlag()
	_leg_grapjes()
	r.hoor("wapper", -4.0)
	r.kijk_naar("meeuw")
	r.grapje("meeuw")
	r.zeg("daar_mist_nog_iets_de_meeuw")                     # het kind mag al tikken

# ------------------------------------------------------------------ 6: de lucht

func _meeuw() -> void:
	_vlag()
	r.zoom("")
	await Zee.meeuw_vliegt(r)
	await r.zeg("ze_zit_nergens_op")

func _lucht() -> void:
	r.zoom("vlag")
	if not _net("meeuw"): Zee.meeuw_vliegt(r, true)
	await r.fluister(LUCHT, "vlag")
	if not await r.schrijf_bord(LUCHT, {"al": 3, "hulp": "pijlen", "zinnen": [[], [], [], ["het_vogeltje_helemaal_alleen"]]}): return
	r._deed[LUCHT] = true
	if await r.lees(LUCHT, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("meeuwlucht")
	await r.zeg("samaa_dat_is_de_lucht")
	if r.gestopt: return
	r.sluit_bord()
	Zee.vlag_blauw(r)
	r.opschrift("vlag", LUCHT, "alles")
	r.praten.fluisteraars.erase("vlag")
	r.hoor("lantaarn")
	await r.pauze(0.7)
	r.zoom("")
	await Zee.meeuw_zit(r)
	if r.gestopt: return
	r.af("lucht")
	_leg_grapjes()

# ------------------------------------------------------------------ 7: het nest

func _nest() -> void:
	r.zoom("")
	r.kijk_naar("toren")
	r.houding("ooievaar", "durft_niet")
	await _zeg("qamar_daar_helemaal_boven")
	if r.gestopt: return
	r.houding("ooievaar", "kaartje")                         # ze durft niet te kijken, en steekt haar poot uit
	Zee.kaartje(r)
	r.opschrift("nest", NEST, [1])
	r.zoom("nestkaart")
	r.hoor("kaart_wappert")
	await r.pauze(0.6)
	await r.fluister(NEST, "nestkaart")
	if not await r.schrijf_bord(NEST, {"wie": ["kind", "er"], "hulp": "pijlen"}): return
	r._deed[NEST] = true
	if await r.lees(NEST, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("nest")
	await r.pauze(0.9)
	if r.gestopt: return
	r.sluit_bord()
	Zee.kaartje(r, true)
	r.wakker("nest")
	r.praten.fluisteraars.erase("nestkaart")
	r.zoom("nest")                                           # hoog op de toren gaat er ook een aan
	await r.pauze(0.5)
	Zee.nestlicht(r)
	await r.zeg("oessj_dat_is_een_nest")

## Ze vliegt op, in een grote bocht, en landt. Deze keer mist ze niet.
func _thuis() -> void:
	r.zoom("")
	r.houding("ooievaar", "")
	await r.groet("ooievaar", "sjoekran")
	if r.gestopt: return
	Zee.kaartje(r, null)
	_haal_opschrift("nest")
	await _vliegt_naar_huis()
	if r.gestopt: return
	r.zet("ooievaar", PLEK + "/qamar_nest", {"plaat": "ooievaar@nest"})
	r.hoor("plof", -8.0)
	_doe("ooievaar", "klepper", 1500)
	r.hoor("klepper")
	for id: String in ["speler", "maatje"]: _doe(id, "wuif", 1300)
	_doe("walvis", "blij", 900)
	await r.pauze(1.5)

func _haal_opschrift(waar: String) -> void:
	var o: Variant = r._opschriften.get(waar)
	if is_instance_valid(o): o.queue_free()
	r._opschriften.erase(waar)

func _vliegt_naar_huis() -> void:
	var zij := _dier("ooievaar")
	if zij == null or Hoofd.rust: return
	var staan: Dictionary = r.wereld.plek["staan"]
	var naar: Vector2 = Platen.op_plek(r.wereld.plek, staan["qamar_nest"][0], staan["qamar_nest"][1], staan["qamar_nest"][3]) + Vector2(0, -6)
	var van: Vector2 = zij.voet()
	var om := [Vector2(20, 150), Vector2(120, 40)]           # eerst van de toren af, om de mast heen, en dan van boven
	r.hoor("vleugels")
	zij.zet_schaduw(false)
	zij.houding = "vliegt"
	zij.z_index = 3020
	var was := [van]
	var t := zij.create_tween()
	t.tween_method(func(d: float) -> void:
		var p: Vector2 = van.bezier_interpolate(om[0], om[1], naar, d)
		zij.offset_lucht = (p - van).round()
		if absf(p.x - was[0].x) > 1.5: zij.draai(3 if p.x > was[0].x else 1)
		was[0] = p, 0.0, 1.0, 2.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await r.pauze(1.1)
	r.hoor("vleugels", -4.0)
	await r.tot(func() -> bool: return not t.is_running(), 3.0)

# ------------------------------------------------------------------ 8: wij zijn hier

func _zeil() -> void:
	r.zoom("")
	r.geen_grapje("zeil")
	await Zee.zeil_bol(r)
	await r.pauze(0.3)
	r.zoom("raam")
	await Zee.schildpad(r)
	if Staat.heeft("belletje_toren"): r.hoor("belletje_klein")      # hij kreeg in verhaal 5 het pakje: djing
	await r.zeg("hij_leest_het_wij_zijn_hier")

func _dag() -> void:
	r.zoom("trap")
	await _zeg("de_trap_staat_onder_water")
	r.zoom("")
	await _zeg(["qamar_vannacht_zakt_de_zee", "dan_kunnen_we_naar_binnen"])
	if r.gestopt: return
	r.kijk_naar_ons()
	if not await _zwaai(): return
	for id: String in ["speler", "maatje", "ooievaar"]: _doe(id, "wuif", 1800)
	Zee.zwaait_schildpad(r)
	r.hoor("klepper_ver")
	await r.pauze(1.2)
	Zee.touw(r, "kaalstrak")                                 # de walvis pakt het touw, naar huis
	_doe("walvis", "blij", 900)
	r.hoor("walvis_spuit", -4.0)
	await r.pauze(0.8)

## Stip zwaait al. Een tik, waar ook, en jij zwaait mee: precies op jezelf tikken lukt in de boot niet, want daar hangt de rand van de boot voor. Doet het kind niets, dan zwaait het vanzelf.
func _zwaai() -> bool:
	var w := r.wereld
	var tik := func(_wat: String) -> void: r.wachten.getikt("dier", "speler")
	w.getikt.connect(tik)
	w.dier_getikt.connect(tik)
	var uit: bool = await r.lok("dier:speler", func() -> void:
		_doe("maatje", "wuif", 1000)
		Zee.zwaait_schildpad(r))
	if is_instance_valid(w):
		w.getikt.disconnect(tik)
		w.dier_getikt.disconnect(tik)
	return uit

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier := Platen.punten(PLEK)
	var uit := Reis.vooruit([PLEK], ["ooievaar", "walvis", "ooievaar@nest"])
	uit.append_array(Roepen.vooruit([], hier, [["zeil", "nahnoe_hoenaa"], ["rots", WOLKEN], ["rots", SCHAPEN], ["vlag", LUCHT], ["nest", NEST]]))
	uit.append_array(load("res://kern/regie/sleep.gd").klaar())
	for l: String in [AJN, GHAJN]: uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(l, 104.0)))
	uit.append_array(load("res://kern/regie/tuinwerk.gd").vooruit(["veeg:" + AJN]))
	uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(GHAJN, "los", "gleuf"))
	uit.append_array(load("res://kern/regie/puntwerk.gd").klaar([SCHAPEN, "1", WOLKEN]))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([WOLKEN, LUCHT, NEST]))
	for plaatje: String in ["wolk", "schaap", "meeuwlucht", "nest"]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat("licht", plaatje).tex
		bij.add_child(t))
	for namen: Array in [["wind_grijs", "tinkel", "plons_klein"], ["adem_groot", "gorgel_walvis", "gorgel_stip"], ["walvis_spuit", "druppel_plop", "letter_ghajn", "lichtje_land"], ["schaap", "wolk_plof", "wolken_weg", "veeg"], ["vleugels", "wapper", "kaart_wappert", "lantaarn"], ["klepper", "zeil_bol", "plof", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
