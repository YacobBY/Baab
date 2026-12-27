# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 31, het eerste van verhaal 7. De torendeur: Saad. Wat er gebeurt staat in docs/VERHAAL-7.md (hoofdstukje 1); de nummers hieronder zijn die van de stappen daar.
## Eerst op de rots onder de toren, in de mist, en vanaf stap 5 binnen in het trapgat. Alles gaat na elkaar; na elke taak kan een kind stoppen.
## Waar je op let:
## - De dikke letter is de les: eerst roept het kind de dunne (Sien), en pas een halve minuut later, na de slak en de snuiten, de dikke (Saad). Het oor krijgt ze nooit samen op een kaartje.
## - Er staan hoogstens twee dieren naast jou en Stip. Zolang de wachter er is staat het beeld dicht bij de deur (zoom "hallo"), en is Baba even van de plek: zijn boot is dan niet te zien.
## - Is de mand weg ("mee" is af), dan mag het kind heen en weer door de torendeur, ook als het later terugkomt. Daarvoor zit ze op slot.
## - Op het lampje, de snuiten en het trapgat wacht het verhaal nooit: doet het kind niets, dan doen ze het zelf.

const ROTS := "rots"
const GAT := "trapgat"
const LAMPEN := ["qaaf", "djiem"]
const SIEN := "sien"
const SAAD := "saad"
const DAAD := "daad"
const TOREN := "boerdj"
const ZOMER := "sajf"
const SABIR := "saabir"
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const DE_DEUR := ["tik:torendeur", "tik:torenbord"]
const DE_SLAK := ["tik:slak"]          ## zijn huisje, zijn lijf, zijn voelsprieten en het stuk richel eronder: dat is een ding
const DE_ZOMER := ["tik:zomerdeur", "tik:zomerbord"]
const DE_TRAP := ["tik:trapop"]
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder (INF = niet: daar komen de hints).
const LOKT := {"deur": [4.0, 14.0], "open": [2.4, 6.0], "duwtje": [1.4, 5.0], "mand": [1.8, 5.5], "mee": [1.6, 5.5], "slak": [3.4, INF], "zomer": [4.0, INF], "kamer": [2.2, 6.0], "boven": [3.2, 9.0]}
const TREE := Vector2(2, -7)           ## kunstpixels: een tree hoger zit hij
const GLIM_S := 4.5                    ## s: zo vaak glimt de bril op zijn kop. Niemand zegt er iets van
const DAAD_HOOG := 40.0                ## eenheden: zo groot kijkt Daad om de hoek van het bord
const BORDRAND := Vector2(54, 101)     ## kunstpixels: de bovenrand van het bord van de zomer, boven de eerste letter
const VEST := {"speler": "konijn@zwemvest", "maatje": "stip@zwemvest"}

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {ROTS: _rots, GAT: _trapgat}
	if r.van_voren(): r.zet("baba", ROTS + "/baba", {"plaat": "baba@zwemvest", "houding": "zit"})
	var binnen := not r.van_voren() and str(Staat.gegevens["gebleven"].get("plek", "")) == GAT
	await r.begin(ROTS, {} if binnen else VEST)              # binnen in de toren zijn de zwemvesten uit
	_hangt_nog()
	if not r.is_af("mee"): r.sluit(GAT, "dicht_eerst_het_bord")
	await r.taken([
		r.taak("begin", ROTS, "vanzelf", _begin),
		r.taak("bootjes", ROTS, "vanzelf", _bootjes).na("begin"),
		r.taak("deur", ROTS, DE_DEUR, _deur, ["hint_bij_de_deur", "hint_tik_op_het_bord"]).na("bootjes").zegt("dicht_eerst_het_bord").anders_vanzelf(),
		r.taak("open", ROTS, DE_DEUR, _open).na("deur").anders_vanzelf(),
		r.taak("hij", ROTS, "vanzelf", _hij).na("open"),
		r.taak("tree", ROTS, "vanzelf", _tree).na("hij"),
		r.taak("duwtje", ROTS, "dier:wachter", _duwtje).na("tree").zegt("wachter_dat_moet_je_boven_zien").anders_vanzelf(),
		r.taak("mand", ROTS, "tik:mand", _mand).na("duwtje").zegt("nabil_dit_duurt_te_lang").anders_vanzelf(),
		r.taak("mee", ROTS, "tik:lampje", _mee).na("mand").zegt("wachter_neem_mijn_lampje_mee").anders_vanzelf(),
		r.taak("lampje", GAT, "vanzelf", _lampje).na("mee").brengt(),
		r.taak("dun", GAT, "vanzelf", _dun).na("lampje"),
		r.taak("slak", GAT, DE_SLAK, _slak, ["hint_langs_de_muur", "hint_het_kleine_huisje"]).na("dun").zegt("kijk_een_slak"),
		r.taak("saad", GAT, "vanzelf", _saad).na("slak"),
		r.taak("daad", GAT, "vanzelf", _daad).na("saad"),
		r.taak("zomer", GAT, DE_ZOMER, _zomer, ["hint_kijk_op_de_trap", "hint_bij_het_zand"]).na("daad"),
		r.taak("sajf", GAT, "vanzelf", _sajf).na("zomer"),
		r.taak("kamer", GAT, DE_ZOMER, _kamer).na("sajf").anders_vanzelf(),
		r.taak("boven", GAT, DE_TRAP, _boven).na("kamer").zegt("regent_het_binnen").anders_vanzelf(),
	])
	await r.slot()

# ------------------------------------------------------------------ de plekken: wat er klaarligt als het kind binnenkomt

func _rots() -> void:
	Rots.zet(r)
	r.opschrift("deur", TOREN, "alles" if r.is_af("bootjes") else [0, 1])
	if r.is_af("begin") and not r.is_af("bootjes"): _zet_bootjes()
	if r.is_af("hij") and not r.is_af("mee"): _weer_bij_de_deur()
	_leg_grapjes()
	_lokt()

## Het kind ging weg terwijl de wachter er was: het beeld staat weer dicht bij de deur ...
func _weer_bij_de_deur() -> void:
	r.zoom("hijs" if r.is_af("mand") else "hallo")
	if r.is_af("duwtje"): Rots.touw(r)

## ... en hing hij al in de mand, dan hangt hij daar nog. (Pas na r.begin: de wereld zet iedereen eerst op de grond.)
func _hangt_nog() -> void:
	var hij := _dier("wachter")
	if hij == null or not r.is_af("mand") or r.is_af("mee"): return
	hij.zet_schaduw(false)
	hij.hangt = Vector2(0.0, -float(r.kade["mand"]["praat"]))
	hij.offset_lucht = hij.hangt

func _trapgat() -> void:
	Torentrap.zet(r, "onder")
	if not r.is_af("sajf"): r.opschrift("zomer", ZOMER, ([0] if r.is_af("sajf_0") else []) + [1])
	else: r.opschrift("zomer", ZOMER, "alles")
	if r.is_af("sabir"): r.opschrift("sabir", SABIR, "alles")
	if r.is_af("zomer") and not r.is_af("sajf"): _zomer_fluistert()
	_leg_grapjes()
	_lokt()

func _zomer_fluistert() -> void: for d: String in ["zomerdeur", "zomerbord"]: r.praten.fluisteraars[d] = ZOMER

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken"). Het zeewier en de plas doen alles zelf (plekken/rots).
func _leg_grapjes() -> void:
	if r.reis.plek == ROTS:
		r.grapjes = {"walvis": _nat, "hond": _trekt_mee, "wachter": _kriebelt}
		if not r.is_af("deur"): r.grapjes["torendeur"] = ["dicht_eerst_het_bord"]
		else: r.grapjes["torenbord"] = _steeds.bind("torenbord", r.lees_bord.bind(TOREN))
		return
	r.grapjes = {}
	if r.is_af("saad"): r.grapjes.merge({"trapgat": r.trapgat_vrij, "slak": _sabir, "sabirbord": _steeds.bind("sabirbord", r.lees_bord.bind(SABIR))})
	if r.is_af("kamer"): for d: String in ["zomerdeur", "zomerbord"]: r.grapjes[d] = _steeds.bind(d, _warm)

# ------------------------------------------------------------------ waar je op kunt tikken

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w
## Speelde dit stuk net nog? Anders komt het kind hier terug in het spel, en dan hoort het eerst waar het verhaal was.
func _net(stuk: String) -> bool: return stuk in r.stappen
## Kan er nu iets leuks tussendoor? Alleen als het verhaal op het kind wacht en niemand praat.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu and r.wachten._raak == null

## Waar niemand iets bij zegt mag het zo vaak als het kind wil. (Anders doet een ding na een tik 25 tellen niets meer.)
var _bezig := {}
func _steeds(ding: String, doe: Callable) -> void:
	r._zei_bij.erase(ding)
	if _bezig.get(ding, false) or not _kan_nu(): return
	_bezig[ding] = true
	await doe.call()
	_bezig[ding] = false

## De wolk van de walvis komt op Stip neer, en ze schudt zich uit.
func _nat() -> void:
	r._zei_bij.erase("walvis")
	await r.pauze(0.5)
	var zij := _dier("maatje")
	if zij == null: return
	r.wereld.deeltjes().strooi("druppel", zij.voet() + Vector2(0, -22), 9, 16.0)
	zij.doe("schrik", 450)
	r.hoor("druppel_1", -6.0)

## Het hondje houdt het eind van het touw vast met zijn tanden, en trekt mee.
func _trekt_mee() -> void:
	r.hoor("touw_trek", -4.0)
	_doe("hond", "kwispelt", 900)
	_doe("nabil", "blij", 500)

## Hij krabt op zijn kop, en zijn bril schuift een stukje.
func _kriebelt() -> void:
	var hij := _dier("wachter")
	if hij == null: return
	_djing()
	r.tussendoor(["wachter_er_kriebelt_iets"])
	if not hij.heeft("krabtA") or hij.houding == "krabt": return
	var was: String = hij.houding
	hij.houding = "krabt"
	await r.pauze(1.6)
	if is_instance_valid(hij) and hij.houding == "krabt": hij.houding = was

## Kreeg hij in hoofdstukje 25 het pakje, dan hangt het gouden belletje aan zijn lampje: het rinkelt bij alles wat hij doet.
func _djing() -> void: if Staat.heeft("belletje_toren"): r.hoor("belletje_klein", -8.0)

## Sabir trekt zijn voelsprieten in, een voor een. Nog een tik, en er staat een bordje naast hem, dat zichzelf voorleest.
var _keer := 0
var _trekt_in := false
func _sabir() -> void:
	r._zei_bij.erase("slak")
	if _trekt_in or not _kan_nu(): return
	_trekt_in = true
	_keer += 1
	if _keer % 2 == 1:
		r.tussendoor(["sabir"])
		await r.toon("slak", [{"beeld": "slak#in1", "ms": 420}, {"beeld": "slak#in2", "ms": 700}, {"beeld": "slak#in1", "ms": 300}, {"beeld": "slak", "ms": 60}])
	else:
		if not r.is_af("sabir"):
			Torentrap.sabirbord(r)
			r.opschrift("sabir", SABIR, "alles")
			r.af("sabir")
			r.hoor("lantaarn")
			await r.pauze(0.5)
		await r.lees_bord(SABIR)
	_trekt_in = false

## Er waait warme lucht uit de kamer van de zomer, en het bord leest zichzelf voor.
func _warm() -> void:
	r.hoor("warm_puf", -4.0)
	for i in 4: r.wereld.deeltjes().glans(Vector2(randf_range(24.0, 78.0), randf_range(160.0, 236.0)).round(), i * 0.12)
	await r.lees_bord(ZOMER)

# ------------------------------------------------------------------ lokken: er gebeurt iets waar je op wilt tikken

## Op welke taak het verhaal nu wacht ("" = op geen). Zolang het wacht is `_stap` nog de vorige.
func _wacht_op() -> String: return r.wachten._hoofd.naam if r.op_plek() and r.wachten.wacht_nu and r.wachten._hoofd != null else ""

func _lokt() -> void:
	var w := r.wereld
	var tel := 0.0
	var glim := 0.0
	while true:
		await r.get_tree().process_frame
		if not _hier(w): return
		glim += r.get_process_delta_time()
		if glim > GLIM_S:
			glim = 0.0
			var hij := _dier("wachter")
			if hij != null and hij.heeft("glim") and r._spreekt == "" and hij.houding in ["", "rust"]: hij.doe("glim", 300)
			elif hij != null and hij.heeft("gluur"): w.deeltjes().glans((hij.voet() + hij.offset_lucht + Vector2(-4, -52)).round())
			elif hij != null: w.deeltjes().glans((hij.voet() + hij.offset_lucht + Vector2(-4, -50)).round())
		var q: Array = LOKT.get(_wacht_op(), [])
		if q.is_empty() or not _kan_nu() or Hoofd.nu.blad() != null or is_instance_valid(r.groot):
			tel = 0.0
			continue
		if r._stil > q[1]:
			r.wachten.dan_maar_vanzelf()
			continue
		tel += r.get_process_delta_time()
		if tel < q[0]: continue
		tel = 0.0
		match _wacht_op():
			"deur", "open": r.grapje("torendeur")
			"duwtje": _wiebelt()
			"mand": r.grapje("mand")
			"mee": _lampje_glimt()
			"slak": r.grapje("slak")
			"zomer", "kamer": _schijnt()
			"boven": _tik_tik_tok()

## Er schuift wat zand onder de deur van de zomer door, en ze glinstert.
func _schijnt() -> void:
	r.hoor("zand_schuift", -10.0)
	for i in 4: r.wereld.deeltjes().glans(Vector2(randf_range(14.0, 74.0), randf_range(150.0, 250.0)).round(), i * 0.14)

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
	for id: String in ["speler", "maatje"]:
		var d := _dier(id)
		if d == null or d.loopt() or d.houding != "": continue
		if id == wie: d.draai(0)
		else: d.kijk_naar(hij.voet())

## Jij en Stip gaan weer op jullie eigen plek staan: na een tik staan jullie soms ergens anders. Niemand wacht erop.
func _op_je_plek() -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null: r.loop(id, id)

## Iets schuift langzaam: hij is de langzaamste van het hele spel.
func _til(wie: Node2D, tot: Vector2, s: float) -> void:
	if Hoofd.rust or not is_instance_valid(wie): return
	var hier := [wie]
	var van: Vector2 = wie.offset_lucht
	var t := wie.create_tween()
	t.tween_method(func(q: float) -> void: hier[0].offset_lucht = van.lerp(tot, q).round(), 0.0, 1.0, s).set_trans(Tween.TRANS_SINE)
	await r.tot(func() -> bool: return not is_instance_valid(hier[0]) or not t.is_valid() or not t.is_running(), s + 1.0)

# ------------------------------------------------------------------ 1: mist

func _begin() -> void:
	r.kijk_naar_ons()
	await Rots.duw(r)
	if r.gestopt: return
	var zij := _dier("maatje")
	if zij != null: for i in 4: r.wereld.deeltjes().glans((zij.voet() + Vector2(-19, -9)).round(), i * 0.45)      # het puntje van haar staart geeft een klein beetje licht
	await _zeg(["wat_een_mist", "baba_is_mee", "baba_zijn_we_er_al"])

func _zet_bootjes() -> void:
	for i in 2: if not r.is_af(LAMPEN[i]): Rots.mistboot(r, LAMPEN[i], i)

## Twee lichtjes in de mist. Welk bootje eerst komt kiest het kind: met Qaaf komt Nabil, en met Djiem de mand.
func _bootjes() -> void:
	if r.bootjes.is_empty(): _zet_bootjes()
	r.hoor("tinkel", -4.0)
	await r.pauze(0.4)
	await r.zeg("daar_zijn_twee_bootjes")
	var over := LAMPEN.filter(func(l: String) -> bool: return not r.is_af(l))
	while not over.is_empty():
		var wie := await r.roep_bootjes(over)
		if wie == "": return
		over.erase(wie)
		for b: Variant in r.bootjes: if is_instance_valid(b) and b.letter == wie: Rots.zwaait(r, b)
		if wie == "qaaf": await _nabil_komt()
		else: Rots.mand_erbij(r)
		if r.gestopt: return
		r.af(wie)
		await r.pauze(0.5)
	Rots.mistboten_weg(r)
	r.kijk_naar("torenbord")
	await r.wek_op("deur", [2])
	if r.gestopt: return
	_kijk_naar("nabil")
	await r.groet("nabil", "sabaahoe_l_chajr")
	if r.gestopt: return
	r.af("bootjes")
	_leg_grapjes()
	r.kijk_naar("torendeur")
	r.grapje("torendeur")
	r.zeg("dicht_eerst_het_bord")                            # het kind mag al tikken

## Nabil stapt van boord, en rolt meteen het lange touw op. Het hondje trekt mee.
func _nabil_komt() -> void:
	r.hoor("plof", -8.0)
	r.zet("nabil", ROTS + "/nabil", {"plaat": "nabil@touw", "houding": "rolt"})
	r.zet("hond", ROTS + "/hond", {"plaat": "hondje@touw", "houding": "trekt"})
	r.hoor("touw_rolt", -6.0)
	await r.pauze(0.6)

# ------------------------------------------------------------------ 2: de deur

## Een bord zonder hokjes: er zit geen nieuwe letter in. Vraagt het kind om hulp, dan hangen ze er vanzelf weer.
func _deur() -> void:
	_op_je_plek()
	r.zoom("")
	r.toon_bord(TOREN, ["goud", "goud", "goud"])
	r.bord.zonder_hokjes()
	await r.zeg("geen_nieuwe_letter")
	if r.gestopt or await r.lees(TOREN, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("toren")
	await r.zeg("boerdj_dat_is_een_toren")
	if r.gestopt: return
	r.sluit_bord()
	r.beeld("torenbord", "torenbord#licht")
	r.hoor("lantaarn")
	r.af("deur")
	_leg_grapjes()
	r.kijk_naar("torendeur")
	r.grapje("torendeur")                                    # er knarst iets, en het kind mag al tikken

func _open() -> void:
	_op_je_plek()
	await Rots.open(r, Staat.heeft("belletje_toren"))
	for id: String in ["speler", "maatje"]: _doe(id, "schrik", 500)

# ------------------------------------------------------------------ 3: hij

## Dicht bij de deur: de boot is niet te zien, en Baba is zolang van de plek.
func _bij_de_deur() -> void:
	_op_je_plek()
	r.zoom("hallo")
	if _dier("baba") == null: return
	await r.pauze(0.6)
	r.weg("baba")

func _hij() -> void:
	await _bij_de_deur()
	if r.gestopt: return
	r.zet("wachter", ROTS + "/wachter", {"plaat": "wachter", "houding": "poot"})
	_kijk_naar("wachter")
	_djing()
	await r.pauze(1.1)                                       # een poot in de lucht ... en hij zet hem neer
	r.houding("wachter", "zit")
	await r.pauze(0.4)
	await r.groet("wachter", "marhaban")
	await _zeg(["wachter_ik_kwam_hulp_halen", "jij_zwaaide_naar_ons"])
	if r.gestopt or not await _zwaai(): return
	for id: String in ["speler", "maatje"]: _doe(id, "wuif", 1700)
	await r.pauze(0.4)
	_djing()
	_doe("wachter", "wuif", 2200)                            # heel langzaam zwaait hij terug
	await r.pauze(1.2)
	await _zeg(["wachter_jij_riep_wie_ben_jij", "wachter_nu_weet_ik_het_antwoord"])
	await r.groet("wachter", "anaa_haaris")
	await _zeg("hij_is_de_wachter")

## Stip zwaait al. Een tik, waar ook, en jij zwaait mee. Doet het kind niets, dan zwaait het vanzelf.
func _zwaai() -> bool:
	var w := r.wereld
	var tik := func(_wat: String) -> void: r.wachten.getikt("dier", "wachter")
	w.getikt.connect(tik)
	w.dier_getikt.connect(tik)
	var uit: bool = await r.lok("dier:wachter", func() -> void: _doe("maatje", "wuif", 1000))
	if is_instance_valid(w):
		w.getikt.disconnect(tik)
		w.dier_getikt.disconnect(tik)
	return uit

# ------------------------------------------------------------------ 4: de mand

func _tree() -> void:
	await _bij_de_deur()
	await _zeg(["waarom_is_de_lamp_uit", "wachter_dat_moet_je_boven_zien"])
	if r.gestopt or _dier("wachter") == null: return
	r.houding("wachter", "tree")                             # driehonderd treden, en hij is nog niet halverwege de eerste
	_djing()
	await r.pauze(1.0)                                       # iedereen wacht. Het kind mag al tikken

func _duwtje() -> void:
	await _een_tree()
	if r.gestopt: return
	r.houding("nabil", "")
	_kijk_naar("nabil")
	Rots.touw(r)
	r.af("duwtje")
	r.zeg("nabil_dit_duurt_te_lang")                         # en ook nu

func _mand() -> void:
	await _in_de_mand()
	r.zoom("hijs")                                           # het beeld gaat een stukje met hem mee omhoog
	await Rots.mand_omhoog(r)
	if r.gestopt: return
	_djing()
	r.af("mand")
	r.zeg("wachter_neem_mijn_lampje_mee")

func _mee() -> void:
	await r.samen([Rots.mand_weg.bind(r), func() -> void:
		await r.krijg("lampje", "lampje")
		Rots.lampje_weg(r)])
	if r.gestopt: return
	for id: String in ["nabil", "hond"]: r.houding(id, "")
	r.zet("baba", GAT + "/baba_achter", {"plaat": "baba@dicht"})
	r.open(GAT)
	r.af("mee")
	_leg_grapjes()

func _wiebelt() -> void: if _dier("wachter") != null: _til(_dier("wachter"), Vector2(0, -2) if _dier("wachter").offset_lucht.y > -1.0 else Vector2.ZERO, 0.5)
func _lampje_glimt() -> void:
	r.hoor("tinkel", -8.0)
	r.grapje("lampje")

## Een duwtje: een hele tree.
func _een_tree() -> void:
	var hij := _dier("wachter")
	if hij == null: return
	_doe("speler", "blij", 600)
	r.hoor("stap_steen")
	await _til(hij, TREE, 0.9)
	if not is_instance_valid(hij) or r.gestopt: return
	hij.hangt = TREE
	r.houding("wachter", "zit")                              # en nu moet hij even zitten
	_djing()
	await r.pauze(0.5)

func _in_de_mand() -> void:
	var hij := _dier("wachter")
	if hij != null:                                          # hij stapt erin, zo langzaam als hij alles doet
		hij.houding = "tree"
		await _til(hij, r.wereld.ding("mand")["px"] - hij.voet() + Vector2(0, -12), 1.5)
	if r.gestopt: return
	Rots.in_de_mand(r)
	r.hoor("mand_plof", -4.0)
	_djing()
	await r.pauze(0.7)

# ------------------------------------------------------------------ 5: het lampje, en de toren praat terug

func _lampje() -> void:
	r.kijk_naar_ons()
	await r.pauze(0.5)
	if not await r.lampje({"zinnen": ["hint_een_rondje_met_je_vinger"], "blijft": true}): return
	await r.zeg(["het_liedje_is_nog_niet_af", "nog_vier_ruitjes_donker"])      # je ziet ze nog: vier donkere ruitjes
	r.lampje_weg()
	if r.op_plek(): r.paneel.hup("tas/lampje")

func _dun() -> void:
	r.kijk_naar("trapgat")
	await r.zeg("hallo_in_de_toren")
	await r.trapgat_zegt("hallo_in_de_toren")
	if r.gestopt: return
	for id: String in ["speler", "maatje"]: _doe(id, "schrik", 600)
	r.kijk_naar_ons()
	await r.zeg(["de_toren_praat_terug", "roep_sien_naar_boven"])
	if await r.roepen(SIEN) == "": return
	if not await r.trapgat(SIEN): return                     # en een tel later komt er een andere stem naar beneden
	await r.zeg("dat_klonk_niet_als_sien")
	if r.gestopt: return
	r.af("dun")
	_op_je_plek()
	r.grapje("slak")
	r.kijk_naar("slak")
	r.zeg("kijk_een_slak")                                   # het kind mag al tikken

# ------------------------------------------------------------------ 6: Saad

func _slak() -> void:
	_op_je_plek()
	await r.verschijn(SAAD, "slak")
	await r.zeg(["hij_heet_saad", "hij_zegt_ook_s"])
	await r.klank("klank_" + SAAD)
	if not await r.snuiten(SAAD, {"zinnen": ["een_ei_in_je_mond"]}): return
	await r.zeg("roep_zijn_naam")
	await r.nazeggen(SAAD)

## Het kind ging na zijn naam weg: Saad komt nog eens uit de slak.
func _saad() -> void:
	if not _net("slak"):
		await r.verschijn(SAAD, "slak")
		await r.zeg("hij_heet_saad")
	await r.naar_het_vlak()
	if (await r.schrijf(SAAD, "los", "gleuf", ["eerst_zijn_huisje"])).is_empty(): return
	r.hoor("letter_" + SAAD)
	await r.zeg("geen_lichtjes_saad_is_thuis")
	await r.meeroepen(SAAD)
	await r.thuis(SAAD)
	await r.ruitje_aan(SAAD)
	if r.gestopt: return
	r.af("saad")
	_leg_grapjes()
	r.kijk_naar("slak")
	await r.zeg("dat_is_sabir")                              # hij beweegt niet. Hier kan een kind ook stoppen

# ------------------------------------------------------------------ 7: de zomer

## Boven de eerste letter van het bord is een plekje leeg, en daar kijkt er een om de hoek: de laatste van allemaal.
func _daad() -> void:
	_op_je_plek()
	await r.pauze(0.4)
	r.kijk_naar("zomerbord")
	r.zoom("daad")                                           # anders valt zijn lichtje op een tablet boven uit beeld
	await r.pauze(0.4)
	var hij := _daad_gluurt()
	await r.pauze(0.5)
	if is_instance_valid(hij): hij.get_node("daad").praat = true
	await r.klank("naam_" + DAAD)
	if is_instance_valid(hij): hij.get_node("daad").praat = false
	await r.zeg("hij_is_de_laatste")
	if is_instance_valid(hij): _daad_weg(hij)
	if r.gestopt: return
	r.zoom("")
	r.kijk_naar("zomerdeur")
	_schijnt()

## Het bord zit op de muur, dus achter het bord is er niets te zien: hij zit in een raampje dat bij de bovenrand ophoudt.
func _daad_gluurt() -> Control:
	if not r.op_plek() or Hoofd.rust: return null
	var raampje := Control.new()
	raampje.clip_contents = true
	raampje.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raampje.position = BORDRAND - Vector2(50, 60)
	raampje.size = Vector2(100, 60)
	raampje.z_index = 3000
	r.wereld.toneel().add_child(raampje)
	var hij := LetterFiguur.maak(DAAD, DAAD_HOOG)
	hij.name = "daad"
	hij.scale = Vector2.ONE * 270.0 / r.wereld.size.x
	var v := hij.vlak()
	hij.position = Vector2(50.0 - v.get_center().x * hij.scale.x, 60.0 + 4.0 - v.position.y * hij.scale.y)      # net onder de rand
	raampje.add_child(hij)
	r.hoor("plop", -6.0)
	hij.create_tween().tween_property(hij, "position:y", 60.0 - (v.position.y + v.size.y * 0.88) * hij.scale.y, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	r.wereld.deeltjes().strooi("ster", BORDRAND + Vector2(0, -6), 5, 10.0)
	return raampje

func _daad_weg(raampje: Control) -> void:
	r.hoor("zwiep", -8.0)
	var t := raampje.create_tween()
	t.tween_property(raampje.get_node("daad"), "position:y", 90.0, 0.2)
	t.tween_callback(raampje.queue_free)

func _zomer() -> void:
	r.hoor("klop", -6.0)                                     # zo doet een tik meteen iets
	_op_je_plek()
	_zomer_fluistert()
	await r.pauze(0.45)                                      # eerst is de klop weg, dan fluistert de deur
	await r.fluister(ZOMER, "zomerbord")

func _sajf() -> void:
	if not _net("zomer"): await r.fluister(ZOMER, "zomerbord")
	r.later = "jij_hebt_haast"                               # zet het kind een lichtje boven Saad, dan is dat Daad, en die keek net al om de hoek
	var goed: bool = await r.schrijf_bord(ZOMER, {"wie": ["kind", "er", "kind"], "hulp": "pijlen", "al": 3 if r.is_af("sajf_2") else 2 if r.is_af("sajf_0") else 0, "na": func(i: int) -> void: r.af("sajf_%d" % i)})
	r.later = ""
	if not goed: return
	r._deed[ZOMER] = true
	if await r.lees(ZOMER, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("zomerzon")
	await r.zeg("sajf_dat_is_de_zomer")
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("zomer")
	r.beeld("zomerbord", "zomerbord#licht")
	r.hoor("lantaarn")
	for d: String in ["zomerdeur", "zomerbord"]: r.praten.fluisteraars.erase(d)
	r.kijk_naar("zomerdeur")
	_schijnt()                                               # het kind mag haar opendoen

## De tafel is gedekt voor twee. Baba voelt de warmte en gaat zitten, en voor het raam komt de mand voorbij.
func _kamer() -> void:
	_op_je_plek()
	await Torentrap.zomer_open(r)
	r.hoor("warm_puf", -4.0)
	for id: String in ["speler", "maatje"]: _doe(id, "blij", 900)
	await r.loopt("baba", "baba_zomer")
	if r.gestopt: return
	r.houding("baba", "zit")
	await _zeg("baba_lekker_warm")
	if r.gestopt: return
	r.kijk_naar("raam")
	_djing()
	await r.mand_voorbij("raam", {"zinnen": ["wachter_mijn_zomerkamer"]})
	if r.gestopt: return
	r.af("kamer")
	_leg_grapjes()
	await _tik_tik_tok()
	r.kijk_naar("trapop")
	r.zeg("regent_het_binnen")                               # het kind mag al tikken

## Dun, dun, dik: op de trap boven je hoofd.
func _tik_tik_tok() -> void:
	for q: Array in [["tik_glas", -9.0], ["tik_glas", -9.0], ["tok_groot", -7.0]]:
		if r.gestopt: return
		r.hoor(q[0], q[1])
		await r.pauze(0.55)

## Jullie staan onder aan de trap, en luisteren. Verder komt in het volgende hoofdstukje.
func _boven() -> void:
	r.kijk_naar("trapop")
	await _tik_tik_tok()

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier := Platen.punten(GAT)
	var uit := Reis.vooruit([ROTS, GAT], ["konijn@zwemvest", "stip@zwemvest", "baba@zwemvest", "nabil@touw", "hondje@touw", "wachter", "wachter@mand", "baba@dicht"])
	uit.append_array(Roepen.vooruit([], Platen.punten(ROTS), [["deur", TOREN]]))
	uit.append_array(Roepen.vooruit([], hier, [["zomer", ZOMER]]))
	uit.append_array(load("res://kern/regie/lampje.gd").klaar())
	uit.append_array(load("res://kern/regie/trapgat.gd").klaar())
	for q: Array in [[SAAD, float(hier["slak"]["hoog"])], [DAAD, DAAD_HOOG]]: uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(q[0], q[1])))
	uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(SAAD, "los", "gleuf"))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(SAAD + "_los", hoog))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([ZOMER]))
	for woord: String in [TOREN, ZOMER]: for stand: String in ["dof", "goud"]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(woord, Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return stand)))
	for plaatje: Array in [["licht", "toren"], ["licht", "zomerzon"], ["spul", "snuit/dun_rust"], ["spul", "snuit/dik_rust"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(plaatje[0], plaatje[1]).tex
		bij.add_child(t))
	for namen: Array in [["boot_schuurt", "tinkel", "touw_rolt", "mand_kraakt"], ["deur_kraakt", "torendeur_open", "wier_plets"], ["touw_strak", "touw_hijst", "mand_plof"], ["gat_galm", "slak_kijkt", "letter_saad"], ["zand_schuift", "deur_schuur", "warm_puf", "tik_glas", "tok_groot"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
