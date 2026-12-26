# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 10, het laatste van verhaal 2. De tuin bij nacht: vuur of licht. Wat er gebeurt staat in docs/VERHAAL-2.md (hoofdstukje 5); elke taak hieronder is een stap daaruit, en na
## elke taak kan een kind stoppen. Het speelt helemaal bij het tuinhuis, in het donker.
## De taken gaan vanzelf, behalve zeven: het kind tikt op de kring als Yara om haar vuurtje vraagt, laat het weer doven, doet de luiken dicht, tikt op de toeter waar iemand tegenaan liep,
## doet voor Baba de luiken weer open, kiest een pot verf, en pakt het briefje. Dan kan het ook rondkijken, de borden laten voorlezen en zacht toeteren. En in de haven laat het een bootje toeteren.

const Dana := preload("res://verhaal/dana.gd")
const LETTERS: Array[String] = ["taa", "waaw", "daal", "jaa"]      ## zo vraagt Stip ze; het kind mag ze ook anders om schrijven
const VRAAG := {"taa": "eerst_taa", "waaw": "nu_waaw", "daal": "nu_daal", "jaa": "en_yaras_letter"}
## Welk bootje waar wacht en ligt (`boot` in tuinhuis.json). Van rechts naar links staat er op zee Jaa, Taa, Daal, Waaw, en in de haven Noen, Raa, Alif, Baa, Jaa, Taa, Daal, Waaw. Nooit
## Daal, Jaa, Waaw, Taa: dat is een scheldwoord (gereedschap/woorden/grof.txt). test_h10_borden.gd leest het na.
const PLAATS := {"jaa": 0, "taa": 1, "daal": 2, "waaw": 3}
const ER_AL := {"noen": 4, "raa": 5, "alif": 6, "baa": 7}      ## die kwamen in verhaal 1 thuis
const BORDEN := {"huis": "daar", "noera": "noeraa", "yara": "jaaraa", "wegwijzer": "jad", "brievenbus": "baried"}      ## die schreef het kind in hoofdstukje 8 en 9
const POTTEN: Array[String] = ["verfpot_1", "verfpot_2", "verfpot_3"]
const WELTERUSTEN := "groet:baba:toesbihoena_alaa_chajr"
const HET_GAT := {"ook": {"alif": "naar"}, "hulp": "hoofd"}
const ZEE := Vector2(120, 150)         ## kunstpixels van het tuinhuis: daar kijken ze naar ...
const LUCHT := Vector2(135, 70)        ## ... en hier schrijft het kind
## Om het vuurtje staan (zoals in plek.json: [x, z, kijkt]): de tuinman erachter, vrij van het raam met de zusjes, en jullie ervoor. Tussen hem en jou zit net genoeg, 34 kunstpixels opzij en
## 24 naar voren: staat er iemand dichterbij, dan schuift de wereld jou op, en Stip half het beeld uit.
const STAAN := {"tuinman_vuur": [-5.5, 13.5, 0], "speler_vuur": [-2.0, 34.0, 0], "maatje_vuur": [-8.5, 42.5, 0]}
const VOOR_HET_RAAM := Vector2(96, 309)      ## hier staat Baba met zijn neus tegen die van de zusjes, en voor geen bord
const BIJ_HET_RAAM := [[1.6, 85.0, 335.0], [1.6, 85.0, 336.0]]      ## van dichtbij, op een telefoon en een tablet: [keer, x in het midden, de onderste rij]. Baba, drie koppen, en jullie, met de hele staart van Stip: anders zoekt ze een andere plek
const OM_HET_BANKJE: Array[Vector2] = [Vector2(108, 311), Vector2(176, 324)]      ## zo sjokt de tuinman weg: achter de kring om, en voor het bankje en de plas langs
const BOVEN_DE_LEUNING := 308.5        ## op deze rij hangen de koppen in het raam: net voor de leuning van het bankje, en achter iedereen die ervoor langs loopt
const YASMIN := Vector2(252, 326)      ## hier slaapt Yasmin, op het gras naast het bankje: kunstpixels
const VOOR_HET_BANKJE := Vector2(146, 318)   ## van hier klimmen ze op het bankje
const ERAF := Vector2(192, 324)        ## en hier landt Baba als hij opspringt: niet voor het raam met de zusjes

var r: Regie
var stad: Stadslichtjes
var lantaarns := {}                    ## letter -> VerreLantaarn: dat bootje weet nog niet waar de haven is
var koppen: Kijkgat.Stuk               ## de zusjes en Rana, als ze uit het raam hangen
var _snurkt := 0                       ## wie er het laatst snurkte: ze doen het om de beurt
var _van_wie := false                  ## Stip fluisterde al van wie het bankje is

func speel(regie: Regie) -> void:
	r = regie
	r.avond = true
	r.reis.waar_zin["tuinhuis"] = ""                         # ergens anders kan het kind niet zijn
	r.plekken = {"tuinhuis": _tuinhuis}
	Platen.plek("tuinhuis")["staan"].merge(STAAN, true)
	for d: Dictionary in Platen.plek("tuinhuis")["dingen"]: if d["id"] == "yasmin":
		var slaapt := Platen.van_plek(Platen.plek("tuinhuis"), YASMIN)
		d.merge({"x": slaapt.x, "z": slaapt.y, "vlak": [YASMIN.x - 18.0, YASMIN.y - 20.0, 35, 34], "plaat": "yasmin#slaapt", "beeld": ["yasmin#slaapt"], "avond": "yasmin#slaapt@avond"}, true)
	r.sluit("tuin", "nog_niet_klaar")
	if r.van_voren(): _hoe_het_begint()
	await r.begin("tuinhuis")
	await r.taken([
		r.taak("wens", "tuinhuis", "vanzelf", _wens),
		r.taak("lantaarn", "tuinhuis", "vanzelf", _lantaarn).na("wens"),
		r.taak("vuurtje", "tuinhuis", ["tik:kring", "dier:yara", "dier:tuinman"], _en_mijn_vuurtje, ["hint_daar_gloeit_iets"]).na("lantaarn").tenzij(r.is_af.bind("vuur")).zegt("yara_en_mijn_vuurtje").gloeit().anders_vanzelf(),
		r.taak("lucht", "tuinhuis", "vanzelf", _lucht).na("vuurtje"),
		r.taak("gapen", "tuinhuis", "vanzelf", _gapen).na("lucht"),
		r.taak("vuur_uit", "tuinhuis", ["tik:kring", "dier:tuinman"], _vuur_uit, ["hint_daar_gloeit_iets"]).na("gapen").zegt("tuinman_dus_ook_water").gloeit().anders_vanzelf(),
		r.taak("luiken", "tuinhuis", "tik:luiken", _luiken_dicht, ["hint_bij_het_huis", "hint_daar_gloeit_iets"]).na("vuur_uit").zegt("noera_doe_jij_de_luiken_dicht").gloeit().anders_vanzelf(),
		r.taak("rie", "tuinhuis", "vanzelf", _rie).na("luiken").tenzij(r.is_af.bind("baba")),
		r.taak("baba", "tuinhuis", ["tik:toeter", "dier:baba"], _baba, ["hint_daar_gloeit_iets"]).na("rie").zegt("wie_staat_daar").gloeit().anders_vanzelf(),
		r.taak("welterusten", "tuinhuis", "tik:luiken", _welterusten, ["hint_bij_het_huis", "hint_daar_gloeit_iets"]).na("baba").gloeit().anders_vanzelf(),
		r.taak("verf", "tuinhuis", "vanzelf", _verf).na("welterusten"),
		r.taak("bord", "tuinhuis", "vanzelf", _bord).na("verf"),
		r.taak("meisjes", "tuinhuis", "vanzelf", _meisjes).na("bord"),
		r.taak("briefje", "tuinhuis", "tas:briefje", _briefje, ["hint_op_je_tas", "hint_daar_gloeit_iets"]).na("meisjes").zegt("er_gloeit_iets").gloeit(),
		r.taak("daar", "tuinhuis", "vanzelf", _daar).na("briefje"),
		r.taak("nacht", "tuinhuis", "vanzelf", _nacht).na("daar"),
	])
	await r.slot()

# ------------------------------------------------------------------ de plek

func _hoe_het_begint() -> void:
	for ding: String in ["klimop", "punt"]: r.beeld("tuinhuis/" + ding, "")
	for b: String in ["huisbord", "noerabord", "yarabord", "wegwijzerbord", "brievenbusbord"]: r.beeld("tuinhuis/" + b, b + "#licht")
	for q: Array in [["bankje", "bankje"], ["lantaarn", "lantaarn#uit"], ["lantaarnbord", "lantaarnbord"], ["kring", "kring#leeg"], ["deurtje", "deurtje#open"], ["karretje", "karretje"], ["toeter", "toeter#0"], ["leitje", "leitje"],
		["kleintje", "kleintje#0"]]: r.beeld("tuinhuis/" + q[0], q[1])
	r.zet("zusjes", "tuinhuis/bankje", {"houding": "zit"})
	r.zet("tuinman", "tuinhuis/tuinman_vuur", {"plaat": "tuinman@gieter"})

func _tuinhuis() -> void:
	Geluid.sfeer("nacht")
	var w := r.wereld
	for b: String in BORDEN: r.opschrift(b, BORDEN[b], "alles")
	if r.reis.beelden.get("tuinhuis/leitje", [""])[0] != "": r.opschrift("leitje", "raa", "alles")
	_zet_lantaarnbord()
	if r.is_af("bord"): r.eigen_bord("bankje", "bankje")
	if r.is_af("vuur") and not r.is_af("vuur_uit"): Geluid.lus("vuurtje")
	r.beeld("plas", "plas#0")                                # die was er gisteren ook al; Yasmin slaapt ernaast, met haar kop op haar rug
	r.beeld("yasmin", "yasmin#slaapt")
	r.geen_grapje("yasmin")                                  # niet trappelen: ze slaapt
	stad = Stadslichtjes.maak(w, r.kade)
	stad.zijn_aan(ER_AL.keys() + LETTERS.filter(_is_thuis))
	VerreLantaarn.andere(w)                                  # "nog twintig in het donker": die zie je de hele nacht
	lantaarns.clear()
	for l: String in ER_AL: _ligt_binnen(l, ER_AL[l])
	for l in LETTERS:
		if _is_thuis(l): _ligt_binnen(l, PLAATS[l])
		else: lantaarns[l] = VerreLantaarn.maak(w, r.kade["boot"]["ver"][PLAATS[l]])
	Dana.is_er(r, Dana.HAVEN)                                # een tik op de zee
	koppen = null
	if r.is_af("gapen") and not r.is_af("luiken"): _hang_koppen("zusjes/raam")
	r.geen_grapje("deurtje")                                 # het staat open
	r.praten.laatste.merge({"rana": "groet:rana:anaa_ranaa"} if not r.is_af("meisjes") else {"baba": WELTERUSTEN})      # dit zeggen ze als het kind op ze tikt
	if r.is_af("meisjes"): _zitten_al()
	else: for wie: String in ["speler", "maatje"]: w.dier(wie).zet_neer(w.staplek(wie + "_vuur"))
	var hier: Vector2 = w.staplek("speler_vuur")
	for ding: String in POTTEN + ["luiken", "toeter", "lantaarn", "kring"]: w.sta_bij(ding, hier)      # je staat er al bij: liep je erheen, dan stond je voor een ander
	var pot := Platen.van_plek(w.plek, Vector2(164, 322))        # de balk ligt over de onderste rand van de potten: zo schuift het beeld de hele nacht een paar rijen op, en staan ze er straks helemaal op
	w.plek["staan"]["potten"] = [pot.x, pot.y, 0]
	for ding: String in ["luiken", "kring", "toeter"]: w.plek["staan"]["stip_" + ding] = w.plek["staan"]["maatje_vuur"]      # Stip wijst ze aan van waar ze staat: dichterbij staat ze voor het raam
	w.plek["bij"] = w.plek.get("bij", {}).merged({"tuinman_vuur": [hier.x, hier.y], "tuin": [hier.x, hier.y], "yara_bankje": [hier.x, hier.y]}, true)
	_grapjes()

## Waar het kind op kan tikken als het verhaal op hem wacht. Een bord dat licht geeft leest zichzelf voor.
func _grapjes() -> void:
	for q: Array in [["huisbord", "daar"], ["noerabord", "noeraa"], ["yarabord", "jaaraa"], ["wegwijzer", "jad"], ["brievenbus", "baried"]]: r.grapjes[q[0]] = _leest_zich_voor.bind(q[0], q[1])
	if r.is_af("licht"): r.grapjes["lantaarn"] = _leest_zich_voor.bind("lantaarn", "noer")
	if r.is_af("bord"): r.grapjes["bankjebord"] = _leest_jouw_bord
	if r.is_af("luiken"): r.grapjes["toeter"] = _op_de_toeter
	r.grapjes["luiken"] = _op_het_luik
	r.grapjes["yasmin"] = _yasmin_slaapt

## Een tik op Yasmin: "kwak", heel zacht. Ze gaat even verliggen, en slaapt door.
func _yasmin_slaapt() -> void:
	r._zei_bij.erase("yasmin")
	if not r.wachten.wacht_nu: return
	r.hoor("eend_kwak", -10.0)
	r.toon("yasmin", [{"schud": 1, "ms": 240}])
	r.tussendoor(["yasmin_naam"])

func _is_thuis(l: String) -> bool: return r.is_af("lucht_" + l)
func _punt(p: Array) -> Vector2: return Vector2(p[0], p[1])

func _ligt_binnen(l: String, nr: int) -> void:
	r.reis.haven.binnen["tuinhuis/" + l] = {"nr": nr, "lading": "nacht"}
	r.zet_bootje(l, "nacht", nr, false)

## Noen, een gat, en Raa. Noen heeft nog geen klinkerteken: welk dat wordt hangt van de letter in het gat af.
func _zet_lantaarnbord() -> void:
	var af := r.is_af("licht")
	r.opschrift("lantaarn", "noer", "alles" if af else [0, 2], [] if af else [0])
	var o: Opschrift = r._opschriften.get("lantaarn")
	if af or o == null: return
	o.standen[1] = "weg"
	o._was = o.standen.duplicate()
	o.queue_redraw()

func _leest_zich_voor(ding: String, woord: String) -> void:
	await r.lees_bord(woord)
	if not r.gestopt: r._zei_bij.erase(ding)

## Jouw eigen bord komt groot naar je toe, in jouw kleur, en leest zich voor.
func _leest_jouw_bord() -> void:
	r._zei_bij.erase("bankjebord")
	if not r.wachten.wacht_nu or r.bezig(): return
	r.toon_eigen_bord("bankje")
	var hij := [r.bord]
	await r.pauze(0.4)
	if is_instance_valid(hij[0]) and not r.gestopt: await hij[0].lees_voor(["namen", "stukjes", "woord"])
	await r.pauze(1.2)
	if not r.gestopt and is_instance_valid(hij[0]) and r.bord == hij[0]: r.sluit_bord()

## De toeter is van het kind, ook 's nachts, en dan klinkt hij heel zacht (ui/toeter.gd). Iedereen slaapt er doorheen.
func _op_de_toeter() -> void:
	r._zei_bij.erase("toeter")
	if not r.wachten.wacht_nu: return
	await r.toeter_vrij()
	if r.wachten.wacht_nu: _snurk()

## Hangen ze uit het raam, dan giechelen ze. Slapen ze, dan snurkt er een. En zitten ze nog op het bankje, dan klop je op een dicht luik.
func _op_het_luik() -> void:
	r._zei_bij.erase("luiken")
	if is_instance_valid(koppen) or r.is_af("luiken"): _snurk()
	elif not r.gestopt: r.hoor("klop", -6.0)

## Achter de luiken slapen er drie, en ze snurken om de beurt, elk op haar eigen toon.
func _snurk() -> void:
	r._zei_bij.erase("luiken")
	if r.gestopt: return
	if is_instance_valid(koppen): return r.hoor("giechel", -7.0)      # ze hangen net uit het raam
	Geluid.toon("snurk", [0, 5, 9][_snurkt % 3], -7.0)
	_snurkt += 1

# ------------------------------------------------------------------ samen kijken, zitten en springen

func _wie(id: String) -> Node2D: return r.wereld.dier(id) if r.op_plek() else null

## Iedereen die er staat kijkt hierheen (kunstpixels). Wie op het bankje zit blijft gewoon zitten.
func _kijk(px: Vector2) -> void:
	if r.op_plek(): for n: Node2D in r.wereld.dieren().values(): if not n.loopt() and n.hoogte <= 0.0: n.kijk_naar(px, true)

## En weer met hun neus naar het kind.
func _kijk_naar_ons() -> void:
	r.kijk_naar_ons()
	for q: Array in [["speler", 0], ["tuinman", 0], ["baba", 3]]: if _wie(q[0]) != null and _wie(q[0]).hoogte <= 0.0: _wie(q[0]).draai(q[1])      # jij naar het vuurtje: Stip zit vlak achter je

func _juich(ms := 1000) -> void:
	_kijk_naar_ons()
	if r.op_plek(): for n: Node2D in r.wereld.dieren().values(): n.doe("juich", ms)

## Een van de drie op het bankje staat even op haar achterpoten, of gaapt; daarna zit ze weer.
func _op_het_bankje_even(id: String, zo: String, s: float) -> void:
	var n := _wie(id)
	if n == null or Hoofd.rust: return
	n.houding = zo
	await r.pauze(s)
	if is_instance_valid(n) and n.houding == zo: n.houding = "zit"

## Liep het kind intussen ergens heen, of kwam Stip achter je aan, dan staan jullie weer naast de kring: voor niemand in de weg, en voor geen raam.
func _weer_op_hun_plek() -> void:
	for wie: String in ["speler", "maatje"]: r.loop(wie, wie + "_vuur")

func _loop_naar(id: String, px: Vector2) -> void: if _wie(id) != null: await r.wereld.loop(id, Platen.van_plek(r.wereld.plek, px))

## Jij of Stip klimt op het bankje, met een sprongetje.
func _klim_op(id: String, waar: String) -> void:
	var n := _wie(id)
	if n == null: return
	var w := r.wereld
	var van: Vector2 = n.voet()
	n.zet_neer(w.staplek(waar))
	w.til_op(n, waar)
	n.draai(w.staplek_kijkt(waar))
	n.houding = "zit"
	if Hoofd.rust: return
	var af: Vector2 = van - n.voet()
	var vlieg := func(q: float) -> void: n.offset_lucht = af * (1.0 - q) - Vector2(0.0, sin(q * PI) * 16.0)
	vlieg.call(0.0)
	n.lijf().position = n.offset_lucht.round()
	r.hoor("zwiep", -8.0)
	var t := n.create_tween()
	t.tween_method(vlieg, 0.0, 1.0, 0.36)
	await r.tot(func() -> bool: return not t.is_running(), 1.5)
	r.hoor("klop", -10.0)

func _zitten_al() -> void:
	for id: String in ["speler", "maatje"]:
		var n := _wie(id)
		if n == null: continue
		n.zet_neer(r.wereld.staplek(id + "_bankje"))
		r.wereld.til_op(n, id + "_bankje")
		n.draai(r.wereld.staplek_kijkt(id + "_bankje"))
		n.houding = "zit"

## Drie koppen in het raam. "zusjes/raam" = wakker, "zusjes/raam_slaap" = ze waren net in slaap; dan praat Yara.
func _hang_koppen(zo: String) -> void:
	if not r.op_plek(): return
	if is_instance_valid(koppen): koppen.queue_free()
	var stil := "zusjes/raam#0" if zo == "zusjes/raam" else "zusjes/raam#slaap"
	koppen = Kijkgat.los(r.wereld, stil, [r.kade["ramen"]["zusjes"][0], r.kade["ramen"]["zusjes"][1], BOVEN_DE_LEUNING])
	var hij := koppen
	var mond := func(ja: bool) -> void: if is_instance_valid(hij): hij.wissel(zo + "_praat" if ja else stil)
	for wie: String in ["zusjes", "noera", "yara"]: r.laat_praten(wie, mond)
	if Hoofd.rust: return
	var hier := hij.position.y
	hij.position.y = hier + 9.0
	hij.modulate.a = 0.0
	var t := hij.create_tween().set_parallel()
	t.tween_property(hij, "position:y", hier, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(hij, "modulate:a", 1.0, 0.1)

func _koppen_weg() -> void:
	for wie: String in ["zusjes", "noera", "yara"]: r.laat_praten(wie)
	if not is_instance_valid(koppen): return
	var hij := koppen
	koppen = null
	if Hoofd.rust: return hij.queue_free()
	var t := hij.create_tween().set_parallel()
	t.tween_property(hij, "position:y", hij.position.y + 9.0, 0.18)
	t.tween_property(hij, "modulate:a", 0.0, 0.18)
	t.chain().tween_callback(hij.queue_free)

func _luiken(open: bool) -> void:
	r.hoor("luik_open" if open else "luik_dicht", -4.0)
	r.beeld("luiken", "luiken#open" if open else "luiken#dicht")

# ------------------------------------------------------------------ de hints bij het schrijven

const STIL_S: Array[float] = [9.5, 15.0]      ## s stil: dan komen ze vanzelf
const STIL_GAT_S: Array[float] = [20.0, 30.0]      ## ... en bij het gat: daar komen eerst de letters van je tas, en dan de pijlen
## Een tik op Stip zegt waar het kind kan zien hoe het moet, en de tweede keer waar het op kan tikken (VERHAAL-2, "Hints"); dan `wijst` ze het aan. Zoals in hoofdstukje 5.
func _met_hints(hints: Array, vraag: String, wijst: Callable, schrijf: Callable, na := STIL_S) -> Variant:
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
		if nr[0] < hints.size() and r.vlak.stilte() > na[nr[0]]: zeg.call()
	var paneel := r.paneel
	var boom := r.get_tree()
	kijkt[0] = stil
	paneel.getikt.connect(tik)
	boom.process_frame.connect(stil)
	var uit: Variant = await schrijf.call()
	if boom.process_frame.is_connected(stil): boom.process_frame.disconnect(stil)
	if is_instance_valid(paneel): paneel.getikt.disconnect(tik)
	return uit

# ------------------------------------------------------------------ 1: vuur of licht

func _wens() -> void:
	_kijk(_punt(r.kade["borden"]["lantaarn"]["midden"]))
	await r.samen([r.zeg.bind("lantaarn_mist_een_letter"), _rana_komt])
	if r.gestopt: return
	_kijk_naar_ons()
	await r.zeg("noera_allang_droog")
	if r.gestopt: return
	r.hoor("plof", -4.0)                                     # daar gaan de handdoeken: achter het bankje
	if _wie("rana") != null: r.wereld.deeltjes().strooi("stof", _wie("rana").voet() - Vector2(0, 20), 8, 14.0)
	r.zet("rana", "", {"plaat": "rana", "houding": "zit"})
	await r.zeg(["yara_ik_wil_een_vuurtje", "noera_ik_wil_licht"])

## Rana komt aanrennen, en je ziet haar net over haar handdoeken heen. Ze kruipt bij haar zusjes op het bankje.
func _rana_komt() -> void:
	await r.pauze(1.2)
	if r.gestopt: return
	r.zet("rana", "tuinhuis/tuin", {"plaat": "rana@handdoeken"})
	await _loop_naar("rana", VOOR_HET_BANKJE)
	if r.gestopt: return
	await r.springt("rana", "rana", "rana_bankje")
	r.houding("rana", "zit")

## Het kind schrijft in het gat wat het eerst wil. Aan het eind is er allebei.
func _lantaarn() -> void:
	while not r.is_af("licht") and not r.gestopt:
		var hoe := HET_GAT.merged({"zinnen": ["vuur_of_licht"], "plaatjes": {"waaw": "lantaarn", "alif": "vlam"}, "anders": "bord_wacht_op_vuur_of_licht"})
		if r.is_af("vuur"): hoe = HET_GAT.merged({"zinnen": ["en_nu_nog_licht"], "plaatjes": {"waaw": "lantaarn"}, "rand": "alif", "anders": "en_nu_nog_licht"})
		r.stap("gat" if not r.is_af("vuur") else "gat_licht")
		var wie: Variant = await _met_hints(["hint_bij_de_lantaarn", "hint_tik_op_een_plaatje"], hoe["zinnen"][0], func() -> void: pass, r.vul_het_gat.bind("noer", 1, hoe), STIL_GAT_S)
		if r.gestopt: return
		if wie == "alif": await _eerst_vuur()
		elif wie == "waaw": await _licht()
	if r.is_af("vuur") or r.gestopt: return
	_kijk_naar_ons()
	_op_het_bankje_even("yara", "juich", 1.0)
	r.zeg("yara_en_mijn_vuurtje")                            # het kind mag meteen op de kring tikken: daar moet het komen

## Er staat "naar": het bord zegt het, met een vlam van licht erboven. Daarna is het gat weer open.
func _eerst_vuur() -> void:
	await r.zeg_woord()
	if r.gestopt: return
	r.sluit_bord()
	_kijk(_punt([108, 316]))
	await r.zeg("tuinman_vuur_komt_eraan")
	await _maakt_vuur()

func _licht() -> void:
	r.stap("licht_lezen")
	await r.zeg("nu_jij")
	await r.lees("noer", false)
	if r.gestopt: return
	r.sluit_bord()
	_kijk(_punt(r.kade["borden"]["lantaarn"]["midden"]))
	await r.pauze(0.35)
	r.hoor("lantaarn")
	r.wakker("lantaarn")
	r.beeld("lantaarnbord", "lantaarnbord#licht")
	r.beeld("lantaarn", "lantaarn#aan", true)
	r.af("licht")
	r.grapjes["lantaarn"] = _leest_zich_voor.bind("lantaarn", "noer")
	await r.pauze(0.7)
	await r.zeg("noer_dat_is_licht")
	_kijk_naar_ons()                                         # niet meer naar de lantaarn: nu praat Noera, op het bankje
	_op_het_bankje_even("noera", "juich", 1.0)
	await r.zeg("noera_lijkt_op_noera")

## Schreef het kind eerst licht, dan springt Alif nog even op de plek van Waaw, en dan komt het vuurtje er ook.
func _en_mijn_vuurtje() -> void:
	await r.tot(r._vrij, 3.0)                                # Yara maakt haar vraag eerst af
	if r.gestopt: return
	_weer_op_hun_plek()
	_kijk_naar_ons()
	if _wie("tuinman") != null: _wie("tuinman").draai(3)      # onder het bord praat hij straks tegen jou: zo hangt haar plank meteen goed voor hem
	r.toon_bord("noer", ["goud", "goud", "goud"])
	await r.pauze(0.5)
	await r.wissel_letter("naar", 1)
	if r.gestopt: return
	await r.samen([r.zeg.bind("tuinman_vuur_komt_eraan"), r.wissel_letter.bind("noer", 1)])
	if r.gestopt: return
	r.sluit_bord()
	await _maakt_vuur()

## In de kring van stenen maakt hij een klein vuurtje, en de zusjes warmen hun poten.
func _maakt_vuur() -> void:
	if r.gestopt: return
	var t := _wie("tuinman")
	if t != null:
		t.draai(0)
		t.houding = "buigt"
	r.hoor("lucifer", -3.0)
	await r.pauze(0.9)
	if r.gestopt: return
	r.hoor("vuur_aan", -3.0)
	r.beeld("kring", "kring#vuur", true)
	Geluid.lus("vuurtje")
	r.wereld.deeltjes().strooi("ster", Vector2(108, 314), 10, 16.0)
	r.af("vuur")
	await r.pauze(0.4)
	if is_instance_valid(t) and t.houding == "buigt": t.houding = ""
	for id: String in ["rana", "noera", "yara"]:
		_op_het_bankje_even(id, "juich", 1.1)
		await r.pauze(0.16)
	await r.pauze(0.5)

# ------------------------------------------------------------------ 3: schrijf groot

func _lucht() -> void:
	while not r.gestopt:
		var over := LETTERS.filter(func(l: String) -> bool: return not _is_thuis(l))
		if over.is_empty(): break
		r.stap("lucht_" + over[0])
		await r.roep._zoom_klaar()                           # bij twee van de vier bootjes was het beeld dichtbij
		_weer_op_hun_plek()                                  # tikte het kind ergens op terwijl het bootje binnenvoer, dan staan jullie nu voor de tuinman
		_kijk(LUCHT)
		var zinnen: Array = (["op_zee_nog_donker"] if over.size() == LETTERS.size() else []) + [VRAAG[over[0]]]      # het kind mag al beginnen terwijl Stip het vertelt
		var wie: Variant = await _met_hints(["hint_op_je_tas", "hint_tik_op_de_letter"], VRAAG[over[0]], func() -> void: r.paneel.hup("speld/" + str(r._wacht["wat"])),
			func() -> String: return await r.schrijf_een_van(over, "hoofd", "lucht", zinnen, [], ["op_zee_nog_donker"]))
		if wie == null or not wie in over: continue                         # gestopt; of iets haalde de lucht weg, en dan vraagt Stip het gewoon nog eens
		r.af("lucht_" + str(wie))
		await _komt_thuis(str(wie))
	if r.gestopt: return
	_kijk(ZEE)
	_nog_twintig()
	await _tel("acht_bootjes_binnen", ER_AL.keys() + LETTERS.duplicate())
	_kijk_naar_ons()

## De letter is goud: in de stad gaat hij overal aan, het kind roept hem, en zijn bootje vaart de haven in. Elke keer gaat dat anders:
##   taa    iedereen kijkt, en hij komt met een bocht: ting, ting
##   waaw   het beeld gaat naar de haven. Daar ligt hij te wippen: een tik, en hij toetert. Er antwoordt een koe
##   daal   hij wacht niet tot hij geroepen is, en vaart recht op de kade af. Bij zijn naam springt Dana er net op tijd voor langs, en gaat hij de hoek om
##   jaa    van dichtbij zie je Yara met hem mee jojoen, en alles wat in de haven ligt wipt ook
func _komt_thuis(l: String) -> void:
	_juich()
	if int(Woorden.letter(l)["puntjes"]) > 0:                # zijn lichtjes komen van de toren
		await r.samen([stad.gaat_aan.bind(l), func() -> void:
			await r.pauze(0.7)
			r.sluit_vlak()])
	else:                                                    # hij heeft er geen: wat het kind schreef valt uiteen, en landt op de daken
		var huizen: Array = r.kade["stad"][l]
		stad._aan[l] = huizen.map(func(_p: Array) -> float: return 0.0)
		await r.strooi(huizen, false, func(nr: int) -> void: if is_instance_valid(stad): stad._aan[l][nr] = 0.01)
	r.sluit_vlak()
	if r.gestopt: return
	_kijk(ZEE)
	if l == "daal": await _recht_op_de_kade_af()
	else:
		await r.meeroepen(l)
		if not r.gestopt: await _vaart_binnen(l)

## Hij ziet ons: zijn lantaarn, ver weg in het donker, wordt een bootje.
func _uit_het_donker(l: String) -> Bootje:
	r.reis.haven.binnen.erase("tuinhuis/" + l)
	var b := r.zet_bootje(l, "nacht", PLAATS[l], false)
	if b == null: return null
	var hier := b.position
	if is_instance_valid(lantaarns.get(l)):
		b.position = lantaarns[l].position
		lantaarns[l].queue_free()
	lantaarns.erase(l)
	r.hoor("lantaarn", -3.0)
	b.maat = 0.12
	await b.vaar([[hier.x, hier.y, float(r.kade["boot"]["maat"])]], 0.8)
	return b if not r.gestopt and is_instance_valid(b) else null

## En het vaart de haven in, elk op zijn eigen manier (`boot.vaart` in tuinhuis.json), en met zijn eigen geluid.
func _vaart_binnen(l: String) -> void:
	if await _uit_het_donker(l) == null: return
	var onderweg := func() -> void:
		await r.pauze(0.9)
		match l:
			"taa": for i in 2:                               # ting, ting: twee glazen
				Geluid.toon("glazen", i * 2.0, -2.0)
				await r.pauze(0.55)
			"waaw", "jaa":                                   # als het beeld weer gewoon is (haven.gd), gaat het met hem mee
				if l == "jaa": _yara_jojoot_mee()
				await r.pauze(0.5)
				if not r.gestopt: _dichtbij(IN_DE_HAVEN if l == "waaw" else BIJ_YARA)
	onderweg.call()
	await r.vaart_binnen(l, PLAATS[l], 2.8)
	if l == "waaw": await _de_koe()
	r.zoom("")

## Daal vaart recht op de kade af, en iedereen schrikt. Zolang niemand hem roept blijft hij daar liggen dobberen.
func _recht_op_de_kade_af() -> void:
	var nr: int = PLAATS["daal"]
	var b := await _uit_het_donker("daal")
	if b == null: return
	var weg: Array = r.kade["boot"]["vaart"][nr]
	var hier := [weg[1][0] - 4.0, weg[1][1] - 6.0]           # vlak voor de kade, en naast het zeil van Taa
	var vaart := [true]
	var recht := func() -> void:
		await b.vaar([weg[0], hier], 1.6)
		vaart[0] = false
	r.hoor("bootje_vaart")
	recht.call()
	var schrik := func() -> void:
		await r.pauze(0.7)
		if r.gestopt: return
		for id: String in ["rana", "noera", "yara"]: _op_het_bankje_even(id, "schrik", 0.8)
		if _wie("tuinman") != null: _wie("tuinman").doe("schrik", 800)
	schrik.call()
	await r.meeroepen("daal")
	await r.tot(func() -> bool: return not vaart[0], 2.0)
	if r.gestopt or not is_instance_valid(b): return
	_dichtbij(BIJ_DAAL)
	await r.pauze(0.45)
	if r.gestopt or not is_instance_valid(b): return
	Dana.springt(r, 7.0, "dolfijn_kek", -14.0)               # net op tijd, voor het bootje langs
	await r.pauze(Dana.BEELD_S * 3.0)
	if r.gestopt or not is_instance_valid(b): return
	r.hoor("splasj", -8.0)                                   # en daar gaat het de hoek om
	r.wereld.deeltjes().strooi("druppel", b.position, 8, 8.0)
	await r.vaart_binnen("daal", nr, 0.9, [[hier[0], weg[1][1]], weg[2]])
	r.zoom("")

## Van dichtbij, op een telefoon en een tablet: [keer, x in het midden, de onderste rij]. Het bootje van Waaw, zo groot dat je erop kunt tikken, en de daken met hun letters. En Yara met haar
## jojo's, met de haven er nog boven.
const BIJ_DAAL := [[2.0, 100.0, 206.0], [2.0, 100.0, 206.0]]      ## Dana en het bootje dat recht op de kade af kwam
const IN_DE_HAVEN := [[2.0, 84.0, 252.0], [2.0, 84.0, 232.0]]
const BIJ_YARA := [[1.4, 165.0, 338.0], [1.1, 158.0, 338.0]]
## Zijn bootje ligt er, en wipt: tik maar. Dan toetert het, en ver weg in het donker antwoordt er een.
func _de_koe() -> void:
	if not await r.lok("bootje:waaw", _bootje_wipt.bind("waaw")): return
	r.hoor("toeter_lang", -5.0)
	await r.bordwerk()._klinkt("stuk_boeoe", "boe")
	r.zoom("")
	await r.pauze(0.3)
	r.hoor("koe")
	_kijk(Vector2(262, 150))
	await r.pauze(1.5)
	if r.gestopt: return
	_op_het_bankje_even("rana", "juich", 1.2)
	await r.zeg("rana_een_echte")

func _bootje_wipt(l: String) -> void:
	var b := _boot(l)
	if b == null: return
	b.hop()
	for i in 2: r.wereld.deeltjes().glans(b.zeil() + Vector2(randf_range(-8, 8), randf_range(-8, 8)), i * 0.1)

## Jaa wipt op en neer, en Yara jojoot. Bij elke keer dat haar jojo's vallen wippen ook de bootjes, van de kade tot het laatste, en Noera en Rana.
func _yara_jojoot_mee() -> void:
	var y := _wie("yara")
	if y != null: y.houding = "jojo"
	for i in 2:
		if r.gestopt: return
		r.hoor("jojo", -3.0)
		for id: String in ["noera", "rana"]: if _wie(id) != null and not Hoofd.rust: _wipt_op(_wie(id))
		var rij := r.bootjes.filter(func(b: Variant) -> bool: return is_instance_valid(b) and b.letter != "jaa")
		rij.sort_custom(func(a: Bootje, b: Bootje) -> bool: return a.position.x > b.position.x)
		for b: Variant in rij:
			if is_instance_valid(b): b.hop()
			await r.pauze(0.06)
		await r.pauze(1.0 - 0.06 * rij.size())
	if is_instance_valid(y) and y.houding == "jojo": y.houding = "zit"

## Even omhoog van het bankje, en weer neer.
func _wipt_op(n: Node2D) -> void:
	var t := n.create_tween()
	t.tween_method(func(d: float) -> void: n.offset_lucht = Vector2(0.0, -7.0 * sin(d * PI)).round(), 0.0, 1.0, 0.36)

## "Nog twintig in het donker": bij die woorden lichten ze op, ver weg op zee.
func _nog_twintig() -> void:
	await r.pauze(1.5)
	var ver: Node = r.wereld.toneel().get_node_or_null("in_het_donker") if r.op_plek() else null
	if ver != null: ver.licht_op()

func _boot(l: String) -> Bootje:
	for b in r.bootjes: if is_instance_valid(b) and b.letter == l: return b
	return null

## Stip telt de bootjes, van waar je begint met lezen. Bij elke tel wipt er een op, met zijn eigen toon: samen het liedje van de stad.
func _tel(zin: String, rij: Array) -> void:
	if r.gestopt: return
	rij.sort_custom(func(a: String, b: String) -> bool: return _boot(a) != null and _boot(b) != null and _boot(a).position.x > _boot(b).position.x)
	await r.samen([r.zeg.bind(zin), func() -> void:
		var m := _wie("maatje")
		if m != null: m.houding = "wijs"
		for l: String in rij:
			if r.gestopt or not is_instance_valid(m): return
			if _boot(l) != null: _boot(l).hop()
			r.hoor("letter_" + l, -4.0)
			m.offset_lucht = Vector2(0, -4)
			await r.pauze(0.18)
			if is_instance_valid(m): m.offset_lucht = Vector2.ZERO
			await r.pauze(0.18)
		if is_instance_valid(m): m.houding = ""])

# ------------------------------------------------------------------ 4: slapen

func _gapen() -> void:
	for id: String in ["noera", "yara", "rana"]:
		r.hoor("gaap", -3.0)
		_op_het_bankje_even(id, "gaapt", 1.4)
		await r.pauze(0.7)
	await r.pauze(0.6)
	if r.gestopt: return
	_luiken(true)
	await r.pauze(0.35)
	for id: String in ["rana", "noera", "yara"]: await _door_het_raam(id)
	if r.gestopt: return
	await r.pauze(0.15)
	_hang_koppen("zusjes/raam")
	await r.pauze(0.4)
	if _wie("tuinman") != null: _wie("tuinman").draai(0)
	r.zeg("tuinman_dus_ook_water")                           # hij houdt zijn gieter al vast; het kind mag meteen

## Het bankje staat vlak onder het raam: hup, naar binnen.
func _door_het_raam(id: String) -> void:
	var n := _wie(id)
	if n == null or Hoofd.rust: return r.weg(id)
	var af: Vector2 = _punt(r.kade["ramen"]["zusjes"]) + Vector2(0, 8) - n.voet()
	n.houding = "springt"
	n.draai(n.richting(af, n.kijkt, 0.0))
	r.hoor("zwiep", -8.0)
	var t := n.create_tween()
	t.tween_method(func(q: float) -> void: n.offset_lucht = af * q - Vector2(0.0, sin(q * PI) * 14.0), 0.0, 1.0, 0.42)
	t.parallel().tween_property(n, "modulate:a", 0.0, 0.1).set_delay(0.32)
	await r.tot(func() -> bool: return not t.is_running(), 1.5)
	r.hoor("plof", -8.0)
	r.weg(id)

## Hij geeft alles water wat een naam heeft, dus ook het vuurtje. En de lantaarn? Die heeft er ook een ...
func _vuur_uit() -> void:
	r.toeter_weg()
	_weer_op_hun_plek()
	await r.tot(r._vrij, 4.0)                                # tikte het kind meteen, dan maakt hij zijn zin eerst af
	var t := _wie("tuinman")
	if r.gestopt or t == null: return
	t.draai(0)
	t.houding = "giet"
	r.hoor("gieten", -3.0)
	for i in 3:                                              # zijn gieter zit half achter de vlammen: aan de druppels zie je wat hij doet
		await r.pauze(0.27)
		if r.gestopt: return
		r.wereld.deeltjes().strooi("druppel", Vector2(106, 312), 5, 9.0)
	Geluid.lus("")
	r.hoor("vuur_uit")
	r.beeld("kring", "kring#as")
	r.wereld.deeltjes().strooi("stof", Vector2(108, 312), 10, 14.0)
	await r.pauze(0.9)
	if r.gestopt or not is_instance_valid(t): return
	t.houding = ""
	t.kijk_naar(_punt(r.kade["borden"]["lantaarn"]["midden"]) - Vector2(0, 40), true)
	await r.pauze(0.7)
	if r.gestopt or not is_instance_valid(t): return
	t.houding = "wijs"                                       # daar gaat zijn gieter al omhoog
	await r.pauze(0.5)
	await r.groet("zusjes", "laa")
	if r.gestopt or not is_instance_valid(t): return
	t.houding = "sip"
	await r.pauze(0.6)
	if r.gestopt: return
	_sjokt_weg()                                             # naar zijn kruiwagen; het verhaal wacht daar niet op
	r.zeg("noera_doe_jij_de_luiken_dicht")                   # het kind mag meteen

## Voor het bankje langs, en dan het paadje op. Voor het verhaal is hij meteen weg: gaat het kind nu de deur uit, dan staat hij er straks niet weer.
func _sjokt_weg() -> void:
	var t := _wie("tuinman")
	var w := r.wereld
	r.reis.dieren["tuinman"] = r.reis._kaal("tuinman")
	if t == null: return
	t.houding = ""
	var paadje: Dictionary = r.reis.uitgangen("tuinhuis").filter(func(u: Dictionary) -> bool: return u["id"] == "tuin")[0]
	await t.ga(PackedVector2Array(OM_HET_BANKJE.map(func(p: Vector2) -> Vector2: return Platen.van_plek(w.plek, p)) + [Vector2(paadje["loop"][0], paadje["loop"][1])]))
	if r.op_plek() and w == r.wereld: await r.reis._loopt_eruit("tuinman", paadje)

## Het kind doet de luiken dicht. Daarna is er alleen nog gesnurk.
func _luiken_dicht() -> void:
	r.toeter_weg()
	_weer_op_hun_plek()
	if is_instance_valid(koppen):
		koppen.wissel("zusjes/raam#slaap")
		r.hoor("gaap", -6.0)
		await r.pauze(1.0)
	_koppen_weg()
	await r.pauze(0.2)
	if r.gestopt: return
	_luiken(false)
	r.grapjes["toeter"] = _op_de_toeter
	await r.pauze(0.7)
	_snurk()
	await r.pauze(1.3)

# ------------------------------------------------------------------ 5: Baba

## Bij het paadje loopt er iemand in het donker tegen de toeter aan.
func _rie() -> void:
	await r.tot(func() -> bool: return _wie("tuinman") == null, 6.0)      # die moet er eerst helemaal af zijn: ze lopen hetzelfde paadje
	if r.gestopt: return
	r.zet("baba", "tuinhuis/tuin", {"plaat": "baba@verf"})
	var b := _wie("baba")
	if b != null:                                            # hij komt het paadje af lopen, en loopt er zo tegenaan
		b.zet_neer(r.wereld.buiten("tuin"))
		await r.wereld.loop("baba", "tuin")
	await r.pauze(0.1)
	if r.gestopt: return
	r.hoor("toeter_lang", -3.0)
	r.wereld.toon("toeter", [{"beeld": "toeter#stoot0", "ms": 130}, {"beeld": "toeter#stoot1", "ms": 700}, {"beeld": "toeter#0", "ms": 100}])
	await r.bordwerk()._klinkt("stuk_rie", "rie")
	_kijk(Vector2(250, 280))
	await r.zeg("wie_staat_daar")

func _baba() -> void:
	r.toeter_weg()
	_weer_op_hun_plek()
	await r.loopt("baba", "baba")
	if r.gestopt: return
	_kijk_naar_baba()
	await r.zeg(["baba_daar_is_mijn_toeter", "baba_is_het_hier_hoog"])
	await r.groet("zusjes", "laa")                           # drie stemmen uit het huis

func _kijk_naar_baba() -> void: if _wie("baba") != null: for id: String in ["speler", "maatje"]: if _wie(id) != null: _wie(id).kijk_naar(_wie("baba").voet())

## Het kind doet voor Baba de luiken open. Hij krijgt drie neuzen tegen de zijne, en dan zegt hij het tegen iedereen.
func _welterusten() -> void:
	r.toeter_weg()
	_weer_op_hun_plek()
	await r.tot(r._vrij, 3.0)                                # tikte het kind meteen, dan roepen ze eerst nog even dat het niet hoog is
	if r.gestopt: return
	_luiken(true)
	_hang_koppen("zusjes/raam")
	await r.pauze(0.35)
	await r.groet("zusjes", "jaa_baabaa")
	if r.gestopt: return
	_loop_naar("baba", VOOR_HET_RAAM)
	_dichtbij(BIJ_HET_RAAM)
	_blijf_staan(r.wereld)
	await r.zeg("baba_welterusten_zeggen")
	await r.tot(func() -> bool: return _wie("baba") == null or not _wie("baba").loopt(), 4.0)
	if r.gestopt: return
	var b := _wie("baba")
	if b != null: b.draai(0)
	for i in 3:                                              # neus, neus, neus
		r.hoor("plop", -8.0)
		if b != null and is_instance_valid(b) and not Hoofd.rust: b.offset_lucht = Vector2(3, 0)
		if is_instance_valid(koppen): r.wereld.deeltjes().strooi("ster", Vector2(116, 272), 2, 6.0)
		await r.pauze(0.16)
		if b != null and is_instance_valid(b): b.offset_lucht = Vector2.ZERO
		await r.pauze(0.24)
	r.hoor("giechel", -5.0)
	await r.pauze(0.5)
	if r.gestopt: return
	if b != null and is_instance_valid(b): b.draai(3)        # weg van het raam, naar jullie: hij zegt het tegen iedereen
	await r.zeg([WELTERUSTEN, "groet:zusjes:wa_antoem_bichajr", "jullie_ook_zeggen_ze"])
	if r.gestopt: return
	_koppen_weg()
	await r.pauze(0.2)
	if r.gestopt: return
	_luiken(false)
	r.zoom("")
	await _loop_naar("baba", VOOR_HET_BANKJE)

## Zolang het beeld dichtbij is blijven jij en Stip waar ze zijn. Baba staat vlak naast jullie, en anders zoekt de wereld een ruimere plek: dan rent Stip onder zijn welterusten door naar de
## andere kant.
func _blijf_staan(w: Node) -> void:
	while is_instance_valid(r) and is_instance_valid(w) and r.op_plek() and w == r.wereld and w._zoom.z > 1.0:
		w._stil = -1.0
		await r.get_tree().process_frame

## Van dichtbij, met de onderste rij die je kiest precies boven de balk: zo staat er op elk scherm hetzelfde in beeld (r.zoom telt van boven).
func _dichtbij(waar: Array) -> void:
	if not r.op_plek(): return
	var w := r.wereld
	var q: Array = waar[1 if w.ruim() else 0]
	var rijen: float = r.paneel.position.y / (w.size.x / 270.0 * q[0])
	w.van_dichtbij(q[0], q[1], ((q[2] - rijen) * q[0] + r._meer - w.omhoog(true)) / (q[0] * clampf(q[0] - 1.0, 0.0, 1.0)))

# ------------------------------------------------------------------ 6: je eigen bord

func _verf() -> void:
	for i in 3: await _zet_pot_neer(POTTEN[i])
	if r.gestopt: return
	r.zet("baba", "", {"plaat": "baba"})
	await r.springt("baba", "baba", "baba_bankje")
	r.houding("baba", "zit")
	_kijk_naar_ons()
	_vraagt_een_kleur()
	_potten_gloeien()
	var pot: String = await r.tik(POTTEN, ["hint_bij_het_bankje", "hint_drie_potten"], "baba_bankje_heeft_geen_bord")
	if pot == "" or r.gestopt: return
	r.hoor("plop")
	r.toeter_weg()                                           # het kind speelde er nog op, en tikte ernaast op een pot
	_weer_op_hun_plek()
	for q in POTTEN: if q != pot: _pot_weg(q)

## Het kind mag al kiezen terwijl Baba het vraagt. Doet het dat meteen, dan fluistert Stip straks pas van wie het bankje is.
func _vraagt_een_kleur() -> void:
	await r.zeg("baba_bankje_heeft_geen_bord")
	if r.gestopt or not r.wachten.wacht_nu or r.wachten._raak != null: return
	_van_wie = true
	r.zeg("het_is_van_de_meisjes")

func _pot_weg(pot: String) -> void:
	if r.op_plek(): r.wereld.deeltjes().strooi("stof", r.wereld.ding(pot)["px"], 6, 10.0)
	r.toon_ding(pot, false)

## Met een boogje van het blad in Baba's poten.
func _zet_pot_neer(pot: String) -> void:
	if r.gestopt: return
	r.beeld(pot, pot)
	var b := _wie("baba")
	var d: Dictionary = r.wereld.ding(pot)
	if b != null and not Hoofd.rust:
		var van: Vector2 = b.voet() - Vector2(0, 22) - d["px"]
		var t := r.wereld.create_tween()
		t.tween_method(func(q: float) -> void: r.wereld.schuif_op(d, van * (1.0 - q) - Vector2(0, sin(q * PI) * 18.0)), 0.0, 1.0, 0.34)
		await r.pauze(0.34)
	r.hoor("klop")
	if r.op_plek(): r.wereld.deeltjes().strooi("stof", d["px"], 4, 9.0)
	await r.pauze(0.1)

## Alle drie, want ze zijn alle drie goed.
func _potten_gloeien() -> void:
	await r.tot(func() -> bool: return r._wacht["soort"] == "tik", 5.0)
	if r.op_plek(): r.wereld.gloei(POTTEN)

## De pot die er nog staat is de kleur die het kind koos.
func _pot() -> String:
	for pot in POTTEN: if r.reis.beelden.get("tuinhuis/" + pot, [""])[0] != "": return pot
	return POTTEN[2]

func _bord() -> void:
	var pot := _pot()
	if not _van_wie: await r.zeg("het_is_van_de_meisjes")
	await _doop_de_kwast(pot)
	if r.gestopt: return
	r.toon_bord("banaat", ["weg", "weg", "weg", "weg"])
	r.bord.toon_plaatje("meisjes")
	await r.pauze(0.4)
	await r.fluister("banaat")
	var staat: Variant = await _met_hints(["hint_het_bord_weet_het", "hint_tik_op_het_bord"], "het_is_van_de_meisjes", _bord_wiebelt, func() -> bool: return await r.schrijf_bord("banaat",
		{"hulp": ["pijlen", "pijlen", "hoofd", "hoofd"], "streepje": "hoofd", "kwast": EigenBord.pot(POTTEN.find(pot) + 1), "eigen": "bankje", "plaatje": "meisjes",
			"na": func(i: int) -> void: if i == 0: _leitje_weg()}))
	if staat != true: return
	r.stap("bord_lezen")
	await r.lees("banaat", false)
	if r.gestopt: return
	r.beeld("bankjebord", "bankjebord#licht")
	r.af("bord")                                             # het is af en gelezen: wie nu weggaat ziet het straks boven het bankje hangen
	await _hang_het_op()

## Het leitje van de toeter gaat weg terwijl het kind schrijft, en het tekenvlak ervoor staat: straks zitten jullie op het bankje, en dan zat Stip er half achter.
func _leitje_weg() -> void:
	r.beeld("leitje", "")
	var o: Variant = r._opschriften.get("leitje")
	r._opschriften.erase("leitje")
	if is_instance_valid(o): o.queue_free()

## Je kwast vliegt uit je tas naar de pot, en gaat er even in.
func _doop_de_kwast(pot: String) -> void:
	if r.gestopt: return
	var k := r.paneel.vakje("tas/kwast")
	if Hoofd.rust or k == null: return
	var s := Sprite2D.new()
	s.texture = Platen.plaat("spul", "tas/kwast").tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2.ONE * PixelVak.PX
	r._boven.add_child(s)
	k.modulate.a = 0.0
	var a := k.get_global_rect().get_center()
	var b: Vector2 = r.wereld.op_scherm(r.wereld.ding(pot)["px"] - Vector2(-6, 30))
	r.hoor("zwiep")
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void: s.position = a.lerp(Vector2((a.x + b.x) * 0.5, b.y - 70.0), d).lerp(Vector2((a.x + b.x) * 0.5, b.y - 70.0).lerp(b, d), d), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	for i in 2:
		t.tween_property(s, "position", b + Vector2(0, 12), 0.16)
		t.tween_property(s, "position", b, 0.16)
	await r.pauze(0.62)
	r.hoor("blub")
	await r.pauze(0.66)
	if is_instance_valid(k): k.modulate.a = 1.0
	if is_instance_valid(s): s.queue_free()

## Hier kan het kind op tikken: het kleine bord schommelt aan zijn touwen.
func _bord_wiebelt() -> void:
	var b := r.bord
	if Hoofd.rust or b == null or not is_instance_valid(b): return
	var t := b.create_tween()
	for h: float in [0.07, -0.06, 0.04, -0.02, 0.0]: t.tween_property(b, "rotation", h, 0.14).set_trans(Tween.TRANS_SINE)

## Het grote bord wordt klein, en gaat naar zijn plek aan de dakrand: tussen Noera en Yara, boven het bankje.
func _hang_het_op() -> void:
	if not r.op_plek(): return
	var hier: Dictionary = r.kade["borden"]["bankje"]
	var b := r.bord
	r.bord = null                                            # Stip en haar plank gaan weg, en het bord blijft nog even van ons
	r.sluit_bord()
	_pot_weg(_pot())
	if is_instance_valid(b) and not Hoofd.rust:
		b.tikbaar = false
		var klein: float = (float(hier["breed"]) + 6.0) * r.wereld.maat() / b.size.x
		var t := b.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		t.tween_property(b, "scale", Vector2(klein, klein), 0.8)
		t.tween_property(b, "position", r.wereld.op_scherm(_punt(hier["midden"])) - Vector2(b.size.x * 0.5, b.size.y * klein * 0.5), 0.8)
		await r.pauze(0.8)
	if is_instance_valid(b): b.queue_free()
	if not r.op_plek(): return
	r.eigen_bord("bankje", "bankje")
	r.grapjes["bankjebord"] = _leest_jouw_bord
	r.hoor("klop")
	r.wereld.deeltjes().strooi("ster", _punt(hier["midden"]), 10, 20.0)
	await r.pauze(0.4)

## Er staat "meisjes": dan mag Baba er niet op. Maar Yara deelt eerlijk.
func _meisjes() -> void:
	r.toeter_weg()
	if r.op_plek():
		var v := Platen.van_plek(r.wereld.plek, ERAF)
		r.wereld.plek["staan"]["baba_eraf"] = [v.x, v.y, 2]
	await r.springt("baba", "baba", "baba_eraf")
	r.hoor("plof", -4.0)
	await r.zeg("baba_dan_sta_ik_op")
	if r.gestopt: return
	_luiken(true)
	_hang_koppen("zusjes/raam_slaap")
	await r.pauze(0.5)
	await r.zeg("yara_jullie_ook")
	if r.gestopt: return
	await r.pauze(0.3)
	_koppen_weg()
	await r.pauze(0.2)
	_luiken(false)
	await _allemaal_op_het_bankje()
	await r.zeg("er_gloeit_iets")

func _allemaal_op_het_bankje() -> void:
	if r.gestopt: return
	r.springt("baba", "baba", "baba_bankje")
	await r.samen([_komt_erbij.bind("speler", Vector2(178, 320)), func() -> void:
		await r.pauze(0.25)
		await _komt_erbij("maatje", Vector2(210, 320))])
	r.houding("baba", "zit")
	r.praten.laatste["baba"] = WELTERUSTEN                   # hij zit weer: tikt het kind op hem, dan zegt hij niet nog eens dat hij opstaat

## Liep het kind intussen ergens heen, dan klimmen jullie er weer op: anders staat er straks iemand voor het deurtje.
func _weer_op_het_bankje() -> void:
	for q: Array in [["speler", Vector2(178, 320)], ["maatje", Vector2(210, 320)]]: if _wie(q[0]) != null and _wie(q[0]).hoogte <= 0.0: _komt_erbij(q[0], q[1])

func _komt_erbij(id: String, voor: Vector2) -> void:
	await _loop_naar(id, voor)
	if not r.gestopt: await _klim_op(id, id + "_bankje")

# ------------------------------------------------------------------ 7: het briefje

## Van de drie doffe vormen is er een goud: Waaw ging aan toen het kind hem in de lucht schreef.
func _briefje() -> void:
	r.toeter_weg()
	if not r.op_plek(): return
	_weer_op_het_bankje()
	r.hoor("papier")
	var groot := Briefje.new()
	groot.r = r
	r._boven.add_child(groot)
	groot.beweeg("ver", 1.0, 0.5, Tween.TRANS_BACK)
	await r.pauze(0.6)
	if r.gestopt: return
	await r.zeg("er_is_er_een_wakker")
	if r.gestopt: return
	await r.roepen("waaw", groot)
	if r.gestopt: return
	await r.zeg(["baba_waaw_in_het_midden", "baba_boek_met_alle_borden"])
	if r.gestopt or not is_instance_valid(groot): return
	groot.beweeg("ver", 0.0, 0.4, Tween.TRANS_QUAD)
	await r.pauze(0.4)
	if is_instance_valid(groot): groot.queue_free()
	r.hoor("papier", -6.0)
	r.ruil("briefje", "briefje_waaw")
	await r.pauze(0.3)

# ------------------------------------------------------------------ 8 en 9: welterusten

## Niemand fluistert: het kind leest het zelf, voor de laatste keer.
func _daar() -> void:
	if not r.op_plek(): return
	r.zoom("deurtje")
	await r.pauze(0.9)
	r.toon_bord("daar", ["goud", "goud", "goud"])
	await r.zeg("lees_jij_hem_nog")
	await r.lees("daar", false)
	if r.gestopt: return
	r.sluit_bord()
	await r.pauze(0.4)
	r.hoor("poort_toe", -4.0)
	r.beeld("deurtje", "deurtje#dicht")
	await r.pauze(1.2)

const TOREN_EN_STAD := [2.0, 67.5, 202.5, 92.0, 104.0]      ## van dichtbij: keer, van x naar x (kunstpixels), en de bovenste rij die je dan ziet, op een tablet en op een telefoon
const KIJKT_S := 4.2                   ## s: zo langzaam gaat het beeld over de haven

## Het laatste beeld, zonder woorden. In de toren doet iemand een luikje dicht, het beeld gaat langs acht bootjes met licht, en in de stad glimt een derde deur. Dan weer jullie drie.
func _nacht() -> void:
	if not r.op_plek(): return
	var w := r.wereld
	r.paneel.stil()
	if ["speler", "maatje"].any(func(id: String) -> bool: return _wie(id) != null and _wie(id).hoogte <= 0.0): _zitten_al()
	w.kijk_omhoog()                                          # op een tablet: de toren en de bootjes horen er helemaal op
	w.van_dichtbij(TOREN_EN_STAD[0], TOREN_EN_STAD[1], TOREN_EN_STAD[3 if w.ruim() else 4])
	await r.pauze(1.4)
	if r.gestopt: return
	r.hoor("luik_dicht", -9.0)
	r.beeld("toren", "toren#luikje")                         # hij blijft aan te tikken: anders telt hij niet meer mee, en schuift het toneel een stuk omhoog
	await r.pauze(0.9)
	if r.gestopt: return
	await _langs_de_haven()
	if r.gestopt: return
	r.hoor("lantaarn", -5.0)
	r.beeld("trapdeur", "trapdeur", true)
	DeurVanLicht.maak(w)
	await r.pauze(2.2)
	if r.gestopt: return
	r.zoom("")
	w.kijk_omhoog(false)
	await r.pauze(1.6)
	_snurk()
	await r.pauze(2.2)

## De derde deur, onder de grote trap: er gaat licht achter aan, en het ademt. Zo een als op de heuvel, aan het eind van verhaal 1. Alleen een schittering op een donker vlakje: daar zag je
## geen deur in.
class DeurVanLicht extends Node2D:
	const STRAAL := 10.0               ## kunstpixels: zo ver valt zijn licht op de trap
	static func maak(w: Scherm) -> DeurVanLicht:
		var schittert: Dictionary = w.ding("trapdeur")
		var n := DeurVanLicht.new()
		n.name = "deur_van_licht"
		n.position = schittert["px"]
		n.z_index = schittert["s"].z_index
		w.toneel().add_child(n)
		w.toneel().move_child(n, schittert["s"].get_index())      # de schittering blijft ervoor
		if Hoofd.rust: return n
		n.create_tween().tween_property(n, "modulate:a", 1.0, 0.6).from(0.0)
		n.create_tween().set_loops().tween_method(func(q: float) -> void: n.self_modulate.a = 0.86 + 0.14 * cos(q * TAU), 0.0, 1.0, 2.6)
		return n
	func _draw() -> void:
		for y in range(-9, 10): for x in range(-10, 11):
			var a := snappedf(0.6 * pow(maxf(0.0, 1.0 - Vector2(x, y * 1.1).length() / STRAAL), 1.15) + (0.03 if (x + y) & 1 else -0.03), 0.1)
			if a > 0.0: draw_rect(Rect2(x, y, 1, 1), Color(Color("ffd27a"), a))
		for q: Array in [[-2, -4, 5, 1, "ffd27a"], [-3, -3, 7, 7, "ffd27a"], [-1, -3, 3, 1, "ffedb3"], [-2, -2, 5, 6, "ffedb3"]]: draw_rect(Rect2(q[0], q[1], q[2], q[3]), Color(q[4]))

## Heel rustig van de toren naar de grote trap, langs alle bootjes.
func _langs_de_haven() -> void:
	var w := r.wereld
	if Hoofd.rust: return
	var t := w.create_tween()
	t.tween_method(func(x: float) -> void:
		w._zoom.y = x
		w._zet_camera(), TOREN_EN_STAD[1], TOREN_EN_STAD[2], KIJKT_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var slapen := func() -> void:                            # achter de luiken slapen er drie; verder is het stil
		await r.pauze(1.3)
		_snurk()
	slapen.call()
	await r.tot(func() -> bool: return not t.is_running(), KIJKT_S + 2.0)

## Het briefje van dichtbij: drie letters, en de middelste is wakker. Het komt uit de tas, en gaat er weer in. Zijn vlak is de middelste letter: daar springt heen wat het kind schrijft.
class Briefje extends Control:
	const MAAT := Vector2(92, 68)      ## kunstpixels van de plaat ...
	const WAAW := Rect2(24, 22, 23, 29)      ## ... en daarin de middelste letter
	var r: Regie
	var ver := 0.0                     ## 1 = groot in beeld, 0 = in de tas
	var _hup := 0.0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_process(0.0)
	func beweeg(wat: String, naar: float, s: float, hoe: Tween.TransitionType) -> void:
		if Hoofd.rust: set(wat, naar)
		else: create_tween().tween_property(self, wat, naar, s).set_trans(hoe).set_ease(Tween.EASE_OUT)
	## De letter die het kind mag roepen beweegt even.
	func hup() -> void: _hup = 0.5
	func _process(delta: float) -> void:
		if not is_instance_valid(r) or not r.op_plek(): return      # het kind ging weg, en het doek doet er lang over
		_hup = maxf(0.0, _hup - delta)
		var v := r.wereld.veilig()
		var k := r.paneel.vakje("tas/briefje")
		var tas := k.get_global_rect().get_center() if k != null else Vector2(v.get_center().x, r.paneel.position.y + 40.0)
		var breed := minf(v.size.x - 32.0, (r.paneel.position.y - v.position.y) * 0.5 * MAAT.x / MAAT.y)
		var groot := clampf(floorf(breed / MAAT.x / PixelVak.PX * 2.0) * 0.5, 1.0, 3.0) * PixelVak.PX
		var s := lerpf(0.36 * PixelVak.PX, groot, ver)
		var hier := tas.lerp(Vector2(v.get_center().x, v.position.y + 14.0 + MAAT.y * groot * 0.5), ver)
		size = WAAW.size * s
		position = (hier + (WAAW.position - MAAT * 0.5) * s - Vector2(0.0, absf(sin(_hup / 0.5 * PI)) * 6.0)).round()
		queue_redraw()
	func _draw() -> void:
		var q := Platen.plaat("spul", "briefje_waaw")
		if q != null: draw_texture_rect(q.tex, Rect2(-WAAW.position * (size.x / WAAW.size.x), MAAT * (size.x / WAAW.size.x)), false)

# ------------------------------------------------------------------ alvast klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var punten: Dictionary = Platen.punten("tuinhuis")
	var uit := Reis.vooruit(["tuinhuis"], ["noera", "yara", "rana", "tuinman@gieter", "baba", "baba@verf", "rana@handdoeken"], true)
	uit.append_array(Roepen.vooruit(["waaw"], punten, BORDEN.keys().map(func(b: String) -> Array: return [b, BORDEN[b]]) + [["lantaarn", "noer"]]))
	var bordwerk: GDScript = load("res://kern/regie/bordwerk.gd")      # niet bij naam: dan rekent de motor dat hele bestand nog eens uit als dit hoofdstukje ingelezen wordt
	uit.append_array(bordwerk.vooruit(["kwast:banaat", "toeter"]))
	uit.append_array(load("res://kern/regie/tuinwerk.gd").vooruit(["gat:noer:naar"]))
	for l: String in ER_AL.keys() + LETTERS: uit.append(func(bij: Control) -> void:      # hun bootjes, in de haven
		var b := Bootje.maak(l, punten["boot"])
		b.lading = "nacht"
		b.doek = false
		b.wakker = true
		bij.add_child(b))
	for l in LETTERS: uit.append(func(bij: Control) -> void:      # en de lucht, zo groot als het beeld
		var v := TekenVlak.new()
		v.stijl = "lucht"
		v.vlak = false
		v.regel = bordwerk.REGEL
		v.size = Vector2(bij.size.x, bij.size.y * 0.66)
		v.binnen = Rect2(Vector2.ZERO, v.size * Vector2(1.0, bordwerk.LUCHT))
		bij.add_child(v)
		v.vraag(l, "los", "hoofd"))
	for q: Array in [["daar", "goud"], ["noer", "goud"], ["banaat", "weg"]]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(q[0], Woorden.woord(q[0])["letters"].map(func(_l: Dictionary) -> String: return q[1])))
	for q: Array in [["figuren", "zusjes/raam#0"], ["spul", "briefje_waaw"], ["licht", "meisjes"], ["licht", "lantaarn"], ["licht", "vlam"], ["licht", "huis"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(q[0], q[1]).tex
		bij.add_child(t))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["lichtjes_sliert", "lantaarn", "bootje_vaart", "bootje_aan", "gaap", "snurk", "glazen", "jojo", "koe", "toeter_lang"]))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["lucifer", "vuur_aan", "vuur_uit", "gieten", "luik_open", "luik_dicht", "plof", "klop", "blub", "papier", "poort_toe", "kwast_streek", "einde"]))
	return uit
