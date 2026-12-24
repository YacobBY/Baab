# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 9: De naam van Yara (docs/VERHAAL-2.md, hoofdstukje 4). Jaa, het i-streepje, en drie borden. Elke taak hieronder is een stap daaruit, en na elke taak kan een kind stoppen.
## Het speelt bij het tuinhuis, laat in de middag. Vier keer wacht het verhaal op een tik (de pet, Yara, nog eens Yara, de brievenbus): dan mag het kind ook rondkijken, op de toeter
## spelen, of de tuin in.

const Avondzon := preload("res://plekken/tuinhuis/avondzon.gd")
const LAAT := 0.4                      ## zo laat is het: 0 = dag, 1 = de zon raakt de zee
const BOTEN := {"noen": 4, "raa": 5, "alif": 6, "baa": 7}      ## de bootjes van verhaal 1, en waar ze in de haven liggen
## Wie waar staat. Zo zit er niemand voor een ander, en staat er niemand voor een bord: jij en Stip bij de paal, Nabil naast jullie, de zusjes op hun bankje.
const HIER := {"speler": "speler_paal", "maatje": "maatje_paal"}
const NABIL := "nabil_naast"
## Staplekken die er bij het tuinhuis alleen in dit hoofdstukje bij komen (zoals in plek.json: [x, z, kijkt, hoogte, diep]). Jij en Stip bij de paal, en Nabil naast jullie; de zusjes op het bankje, met ruimte voor Yara's jojo's
## ertussen; Stip op de leuning daarvan; en waar ze staat als ze Yara aanwijst.
const STAAN := {"speler_paal": [-6.75, 29.75, 0], "maatje_paal": [-15.25, 39.25, 0], "nabil_naast": [6.0, 16.5, 0], "noera_zit": [16.0, 2.0, 0, 6.0, 4], "yara_zit": [27.25, -9.25, 3, 6.0, 4], "leuning": [19.75, -5.75, 0, 15.0, 4], "stip_yara": [19.25, 12.75, 1]}
const EERST := {"speler": Vector2(181, 315), "maatje": Vector2(105, 312)}      ## maar eerst staan jullie midden voor het huis (kunstpixels): dan is het muurtje vrij, en zie je de pet
const BIJ_DE_PAAL := {"speler": Vector2(60, 300), "maatje": Vector2(25, 302)}      ## en bij het roepen vlak bij de paal: dan past de grote letter van je tas onder jullie voeten
## Van dichtbij: [keer, x in het midden, de onderste rij die je ziet]. Eerst op een telefoon, dan op een tablet: daar passen er minder rijen op.
const MUURTJE := [[2.0, 67.5, 322.0], [2.0, 67.5, 322.0]]
const BORDEN := [[2.0, 67.5, 357.0], [1.4, 96.5, 354.0]]      ## de twee borden aan de paal, met onder ieders voeten plaats voor de grote letter van je tas
const PAAL := [[2.0, 67.5, 322.0], [1.5, 90.0, 326.0]]
const BANKJE := [[2.0, 182.0, 326.0], [2.0, 182.0, 326.0]]
const BIJ_YARA := [[2.0, 202.5, 322.0], [1.5, 180.0, 326.0]]      ## Yara, met haar bordje erboven
const PET := [-18.0, 66.0]             ## kunstpixels: van buiten beeld loopt hij achter het muurtje langs, tot hij achter het huis is ...
const PET_KIJKT := 21.0                ## ... en hier blijft hij staan. Hij denkt dat niemand hem ziet, achter die dunne paal
const PET_LAAG := 250.0                ## voor de haag, en achter het huis en het muurtje
const PET_VLUG := 36.0                 ## kunstpixels per s
const SCHOOT := Vector2(186, 300)      ## bij de zusjes op schoot
const NEUS := Vector2(6, -15)          ## daar zit de neus van Stip, vanaf haar voet, als ze naar rechts omhoogkijkt

var r: Regie
var pet: Kijkgat.Stuk                  ## de pet van Nabil, achter het muurtje
var koppen := {}                       ## Noera en Yara in hun ramen: wie -> Kijkgat.Stuk
var slaper: Kijkgat.Stuk               ## de tuinman in zijn kruiwagen, in de tuin
var _taken: Array = []
var _hints := {}                       ## taak -> zijn hints bij het tuinhuis
var _bezig_met := {}                   ## deze grapjes lopen nu
var _dicht_op: Array = []              ## zo staat het beeld nu van dichtbij; leeg = gewoon

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {"tuinhuis": _tuinhuis, "tuin": _tuin}
	Platen.plek("tuinhuis")["staan"].merge(STAAN, true)
	r.sluit("heuvel", "nog_niet_klaar")
	if r.van_voren():
		for q: Array in [["klimop", ""], ["punt", ""], ["huis", "huis#nat"], ["huisbord", "huisbord#licht"], ["noerabord", "noerabord#licht"], ["deurtje", "deurtje#dicht"], ["luiken", "luiken#open"],
			["koffer", "koffer"], ["karretje", "karretje"], ["toeter", "toeter#0"], ["leitje", "leitje"]]: r.beeld("tuinhuis/" + q[0], q[1])
		for q: Array in [["strik_rood", ""], ["strik_geel", ""], ["strik_blauw", ""], ["bloembed", "bloembed#fris"], ["bloembedbord", "bloembedbord#licht"], ["moerbeiboom", "moerbeiboom#vol"],
			["boombord", "boombord#licht"], ["klimop", "klimop#paadje"]]: r.beeld("tuin/" + q[0], q[1])
	_taken = [
		r.taak("nat", "tuinhuis", "vanzelf", _nat),
		r.taak("nabil", "tuinhuis", "tik:muurtje", _nabil).na("nat").zegt("wie_staat_daar").anders_vanzelf(),
		r.taak("wekken", "tuinhuis", "vanzelf", _wekken).na("nabil"),
		r.taak("hand", "tuinhuis", "dier:yara", _hand, ["hint_bij_de_zusjes", "hint_bij_yaras_hand"]).na("wekken").zegt("wie_heeft_twee_onder"),
		r.taak("jaa", "tuinhuis", "vanzelf", _jaa).na("hand"),
		r.taak("wijzer", "tuinhuis", "vanzelf", _wijzer).na("jaa"),
		r.taak("yara", "tuinhuis", ["dier:yara", "tik:yarabord"], _yara, ["hint_yara_weet_het", "hint_tik_op_de_blauwe_strik"]).na("wijzer").zegt("nu_yaras_naam").gloeit(),
		r.taak("toeter", "tuinhuis", "vanzelf", _toeter).na("yara"),
		r.taak("baried", "tuinhuis", "vanzelf", _baried).na("toeter"),
		r.taak("pakje", "tuinhuis", "vanzelf", _pakje).na("baried"),
		r.taak("bus", "tuinhuis", "tik:brievenbus", _bus, ["hint_brievenbus"]).na("pakje").zegt("nabil_stop_jij_het_erin").gloeit(),
		r.taak("cadeau", "tuinhuis", "vanzelf", _cadeau).na("bus")]
	for t: Wachten.Taak in _taken: _hints[t.naam] = t.hints
	await r.begin("tuinhuis")
	await r.taken(_taken)
	await r.slot()

# ------------------------------------------------------------------ de plekken

## Wat er staat als het kind binnenkomt, terwijl het doek nog dicht is.
func _tuinhuis() -> void:
	Avondzon.zet(r.wereld, 1.0 if r.is_af("cadeau") else LAAT)
	for t: Wachten.Taak in _taken: t.hints = _hints[t.naam]
	r.opschrift("huis", "daar", "alles")
	r.opschrift("noera", "noeraa", "alles")
	r.opschrift("yara", "jaaraa", "alles" if r.is_af("yara") else [2, 3])
	r.opschrift("wegwijzer", "jad", "alles" if r.is_af("wijzer") else [1] if r.is_af("wekken") else [])
	if r.is_af("baried"): r.opschrift("brievenbus", "baried", "alles")
	else: r.opschrift("brievenbus", "baried", ([0, 1, 3] if r.is_af("wekken") else []) + ([2] if r.is_af("jaa") else []), [1])
	r.opschrift("leitje", "raa", "alles")
	for l: String in BOTEN:
		r.reis.haven.binnen["tuinhuis/" + l] = {"nr": BOTEN[l], "lading": "leeg"}
		r.zet_bootje(l, "leeg", BOTEN[l], false)
	r.grapjes = {"huis": _druppel, "huisbord": _leest_voor.bind("huisbord", "daar"), "noerabord": _leest_voor.bind("noerabord", "noeraa")}
	if r.is_af("yara"): r.grapjes["yarabord"] = _leest_voor.bind("yarabord", "jaaraa")
	else: r.grapjes["yarabord"] = _bromt.bind("yarabord")
	if r.is_af("wijzer"): r.grapjes["wegwijzer"] = _wiebelt_en_leest
	else:
		r.geen_grapje("wegwijzer")
		r.grapjes["wegwijzer"] = _bromt.bind("wegwijzer")
	if r.is_af("baried"): r.geen_grapje("brievenbus")
	if r.is_af("nabil"): r.grapjes["bankje"] = _stip_op_het_bankje
	if r.is_af("toeter"): r.grapjes["toeter"] = _op_de_toeter
	var water := Dakwater.new()
	water.z_index = r.wereld.laag(Vector2(135, 253))         # voor het huis, en achter wat eraan hangt
	r.wereld.toneel().add_child(water)
	_zet_ze_neer()
	_dicht_op = []
	r.wereld.resized.connect(func() -> void: _leg_beeld.call_deferred())
	if not r.is_af("nabil"): _in_hun_raam()
	if r.is_af("nat") and not r.is_af("nabil"): _pet_kijkt()
	var waar: Array = [] if not r.is_af("wekken") or r.is_af("yara") else BIJ_YARA if r.is_af("wijzer") else BANKJE if not r.is_af("hand") else []
	if waar == BANKJE:
		r.houding("yara", "jojo")
		_jojo_gloeit()
	if waar.is_empty() or str(r.wereld.gegevens.get("van", "")) != "": return      # wie uit de tuin komt ziet het hele huis
	_even_dichtbij(waar)
	_meteen_dichtbij()

## Jij en Stip staan waar het verhaal ze nodig heeft, en een tik op een ding of op iemand brengt je daar ook niet vandaan: je staat er al bij.
func _zet_ze_neer() -> void:
	var w := r.wereld
	var staan: Dictionary = w.plek["staan"]
	if str(w.gegevens.get("van", "")) != "": _op_je_plek.call_deferred()      # uit de tuin: dan lopen jullie erheen
	else: for wie: String in HIER: w.dier(wie).zet_neer(_plek_van(wie))
	w.sta_bij("muurtje", Platen.van_plek(w.plek, EERST["speler"]))
	for ding: String in ["wegwijzer", "brievenbus", "yarabord", "bankje"]: w.sta_bij(ding, w.staplek(HIER["speler"]))
	var bij := {}
	for waar: String in ["noera_huis", "yara_huis", "nabil", "nabil_naast", "noera_zit", "yara_zit"]: bij[waar] = [w.staplek(HIER["speler"]).x, w.staplek(HIER["speler"]).y]
	w.plek["bij"] = w.plek.get("bij", {}).merged(bij, true)
	staan["stip_yarabord"] = staan["stip_yara"]
	for ding: String in ["wegwijzer", "brievenbus"]: staan["stip_" + ding] = staan[HIER["maatje"]]      # ze staat er al naast
	var hier := Platen.van_plek(w.plek, EERST["maatje"])
	staan["stip_muurtje"] = [hier.x, hier.y, 0]
	w.ding("muurtje")["g"]["vlak"] = [0, 256, 46, 40]        # de pet is maar klein: zijn hele muurtje telt mee

## De tuin is er alleen om in rond te lopen. Het is er ook laat, en de tuinman slaapt weer.
func _tuin() -> void:
	Avondzon.zet(r.wereld, LAAT)
	for t: Wachten.Taak in _taken: t.hints = ["hint_loop_het_paadje_in"]      # eerst zegt Stip "Kijk eens bij het huis." (waar_zin in reis.gd)
	r.zet_planten({"standaard": true})
	r.opschrift("bloembed", "nabaat", "alles")
	r.opschrift("boom", "toet", "alles")
	slaper = Kijkgat.los(r.wereld, "tuinman/kruiwagen", r.kade["kruiwagen"]["wie"])
	r.grapjes.merge({"stok_los": r.groei_vrij.bind("los"), "kruiwagen": _tuinman_schrikt, "moerbeiboom": _bes, "bloembedbord": _leest_voor.bind("bloembedbord", "nabaat"),
		"boombord": _leest_voor.bind("boombord", "toet")}, true)
	_snurkt()

# ------------------------------------------------------------------ kijken, lopen, juichen

func _wie(id: String) -> Node2D: return r.wereld.dier(id) if r.op_plek() else null
func _punt(p: Array) -> Vector2: return Vector2(p[0], p[1])

## Iedereen die er staat kijkt hierheen (kunstpixels), behalve wie dit zegt of laat zien.
func _kijk(px: Vector2, zonder := "") -> void:
	if r.op_plek(): for id: String in r.wereld.dieren(): if id != zonder and not r.wereld.dier(id).loopt(): r.wereld.dier(id).kijk_naar(px, true)

## En naar een van ons.
func _kijk_naar(wie: String) -> void: if _wie(wie) != null: _kijk(_wie(wie).voet(), wie)

func _bord(waar: String) -> Vector2: return _punt(r.kade["borden"][waar]["midden"])

## Hier horen jij en Stip nu te staan (voxel).
func _plek_van(wie: String) -> Vector2: return r.wereld.staplek(HIER[wie]) if r.is_af("nabil") or r.reis.dieren.has("nabil") else Platen.van_plek(r.wereld.plek, EERST[wie])

## Liep het kind intussen ergens heen, dan komen jullie weer op je plek.
func _op_je_plek() -> void: for wie: String in HIER: if _wie(wie) != null: r.wereld.loop(wie, _plek_van(wie))

## Van dichtbij, met de rij die je kiest precies boven de balk. Zo staat er op elk scherm hetzelfde in beeld, hoeveel rijen er ook op passen (r.zoom telt van boven).
func _dichtbij(waar: Array) -> void:
	if not r.op_plek(): return
	_dicht_op = waar
	var w := r.wereld
	var q: Array = waar[1 if w.ruim() else 0]
	var keer: float = q[0]
	var rijen: float = r.paneel.position.y / (w.size.x / 270.0 * keer)
	var op: float = ((q[2] - rijen) * keer + r._meer - w.omhoog(true)) / (keer * clampf(keer - 1.0, 0.0, 1.0))
	if w._zoom.z <= 1.0 or Hoofd.rust: return w.van_dichtbij(keer, q[1], op)
	var was: float = w._zoom_op                              # het beeld is al dichtbij: dan schuift het erheen, ook naar boven of beneden
	w.van_dichtbij(keer, q[1], was)
	w.create_tween().tween_method(func(d: float) -> void:
		w._zoom_op = d
		w._zet_camera(), was, op, 0.5).set_trans(Tween.TRANS_SINE)

## Zo vraagt Stip iets. Tikt het kind niet meteen, dan gaat het beeld weer gewoon: het mag ook rondkijken.
const EVEN_S := 5.0
func _even_dichtbij(waar: Array) -> void:
	_dichtbij(waar)
	var w := r.wereld
	if not await r.tot(func() -> bool: return r.wachten.wacht_nu and r._spreekt == "", 12.0): return
	await r.pauze(EVEN_S)
	if r.op_plek() and w == r.wereld and is_same(_dicht_op, waar) and r.wachten.wacht_nu: _gewoon()

func _gewoon() -> void:
	_dicht_op = []
	r.zoom("")

## Het toestel draait: dan past er iets anders in beeld.
func _leg_beeld() -> void: if not _dicht_op.is_empty() and r.op_plek() and r.wereld._zoom.z > 1.0: _dichtbij(_dicht_op)

## Het doek is nog dicht: dan hoeft het beeld er niet naartoe te gaan.
func _meteen_dichtbij() -> void:
	r.wereld._zoom.x = r.wereld._zoom.z
	r.wereld._zet_camera()

func _glans(waar: Vector2, ver := 8.0, keer := 5) -> void:
	if r.op_plek(): for i in keer: r.wereld.deeltjes().glans((waar + Vector2(randf_range(-ver, ver), randf_range(-ver, ver))).round(), i * 0.09)

## Een los plaatje gaat in zoveel tellen door het beeld: `baan` = func(plaatje, d) legt het neer op deel d (0 tot 1) van zijn weg. Daarna is het weer weg.
func _vliegt(plaat: Platen.Plaat, s: float, baan: Callable) -> void:
	if Hoofd.rust or plaat == null or not r.op_plek(): return
	var los := Sprite2D.new()
	los.texture = plaat.tex
	los.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	los.z_index = r.wereld.VOOR + 5
	los.material = r.wereld.licht_voor(false)
	baan.call(los, 0.0)
	r.wereld.toneel().add_child(los)
	var t := los.create_tween()
	t.tween_method(func(d: float) -> void: baan.call(los, d), 0.0, 1.0, s)
	await r.tot(func() -> bool: return not t.is_running(), s + 1.0)
	if is_instance_valid(los): los.queue_free()

# ------------------------------------------------------------------ 1: post

## Er druipt nog water van het dak. Dan komt er een blauwe pet voorbij, achter het muurtje: tot achter het huis, en weer terug.
func _nat() -> void:
	r.kijk_naar("huisbord")
	await r.pauze(0.3)
	await _druppel_op_haar_neus()
	await r.zeg("het_huis_is_nat")
	if r.gestopt: return
	_dichtbij(MUURTJE)
	_hang_pet(PET[0])
	await _pet_loopt(PET[1])
	await r.pauze(0.6)
	await _pet_loopt(PET_KIJKT)
	if r.gestopt: return
	_pet_wipt()
	_even_dichtbij(MUURTJE)
	await r.zeg("wie_staat_daar")

func _hang_pet(x: float) -> void:
	if is_instance_valid(pet): pet.queue_free()
	pet = Kijkgat.los(r.wereld, "nabil/pet", [x, _muur(), PET_LAAG])

func _muur() -> float: return r.kade["muurtje"]["pet"][0][1]

## Hij loopt: bij elke stap gaat de pet een beetje op en neer, en je hoort zijn grote poten.
func _pet_loopt(naar: float) -> void:
	if r.gestopt or not is_instance_valid(pet): return
	var van := pet.position.x
	var y := _muur()
	pet.scale.x = 1.0 if naar > van else -1.0
	if Hoofd.rust:
		pet.position.x = naar
		return
	var stappen := maxi(1, roundi(absf(naar - van) / 12.0))
	var s := absf(naar - van) / PET_VLUG
	var t := pet.create_tween()
	t.tween_method(func(d: float) -> void: pet.position = Vector2(roundf(lerpf(van, naar, d)), y - roundf(3.0 * absf(sin(d * stappen * PI)))), 0.0, 1.0, s)
	for i in stappen:
		r.hoor("plof", -3.0 if i % 2 == 0 else -6.0)         # een telefoon geeft van zo'n doffe plof maar de helft
		_kijk(pet.position)
		await r.pauze(s / stappen)
		if r.gestopt or not is_instance_valid(pet): return
	await r.tot(func() -> bool: return not t.is_running(), 1.0)

## Zo wacht hij: af en toe wipt hij op, met een schittering, zoals alles waar het kind op mag tikken.
func _pet_wipt() -> void:
	if Hoofd.rust or not is_instance_valid(pet): return
	var y := _muur()
	var t := pet.create_tween().set_loops()
	for q: Array in [[0.0, 0.8], [-5.0, 0.13], [0.0, 0.13], [-5.0, 0.13], [0.0, 0.13]]: t.tween_property(pet, "position:y", y + q[0], q[1])
	var hij := pet
	while is_instance_valid(hij) and not hij.is_queued_for_deletion() and r.op_plek():
		_glans(hij.position - Vector2(0, 7), 14.0, 1)
		await r.pauze(0.5)

func _pet_kijkt() -> void:
	_hang_pet(PET_KIJKT)
	_pet_wipt()
	_even_dichtbij(MUURTJE)
	_meteen_dichtbij()

## Noera en Yara kijken uit hun ramen, elk uit haar eigen.
func _in_hun_raam() -> void:
	koppen.clear()
	for wie: String in ["noera", "yara"]: koppen[wie] = Kijkgat.los(r.wereld, wie + "/raam#0", r.kade["ramen"][wie])
	r.laat_praten("yara", func(ja: bool) -> void: if is_instance_valid(koppen.get("yara")): koppen["yara"].wissel("yara/raam_praat" if ja else "yara/raam#0"))
	r.grapjes["luiken"] = _kiekeboe
	r.grapjes["deurtje"] = _klop_klop

## Post! Ze springen uit het raam, op het gras.
func _uit_het_raam() -> void:
	r.laat_praten("yara")
	if r.gestopt: return
	for ding: String in ["luiken", "deurtje"]: r.grapjes.erase(ding)
	await r.pauze(0.15)                                      # niet in hetzelfde beeld als waarin Nabil begint te praten: dat is samen te veel voor een trage telefoon
	await r.samen(["noera", "yara"].map(func(wie: String) -> Callable: return func() -> void:
		if wie == "yara": await r.pauze(0.2)
		if r.gestopt: return
		var van := Vector2(r.kade["ramen"][wie][0], r.kade["ramen"][wie][1] - 6.0)
		if is_instance_valid(koppen.get(wie)): koppen[wie].queue_free()
		await r.springt(wie, van, wie + "_huis")))
	koppen.clear()

func _nabil() -> void:
	r.wereld.loop("maatje", Platen.van_plek(r.wereld.plek, EERST["maatje"]))      # anders loopt ze jou na die tik achterna, half het beeld uit
	if is_instance_valid(pet):                               # betrapt: weg is hij. En wie zat eronder?
		var weg := pet
		r.hoor("plop")
		if not Hoofd.rust: weg.create_tween().tween_property(weg, "position:y", _muur() + 16.0, 0.16)
		await r.pauze(0.16)
		if is_instance_valid(weg): weg.queue_free()
	if r.gestopt: return
	r.beeld("kleintje", "kleintje#0")
	r.wereld.deeltjes().strooi("ster", r.wereld.vlak_van("kleintje").get_center(), 5, 8.0)
	r.grapje("kleintje")
	await r.pauze(0.9)
	if r.gestopt: return
	_gewoon()
	r.zet("nabil", "tuin", {"plaat": "nabil@bankje"})        # hij komt van het paadje: hij staat net buiten beeld klaar
	_wie("nabil").zet_neer(r.wereld.buiten("tuin"))
	_op_je_plek()                                            # en jullie maken plaats voor hem
	_kijk(Vector2(250, 300), "nabil")
	r.wereld.beef(Vector2(0, 0.5), 0.8)
	await r.loopt("nabil", "nabil")
	_uit_het_raam()
	await r.groet("nabil", "marhaban")
	_kijk_naar("nabil")
	await r.zeg("nabil_post")
	if r.gestopt: return
	_kijk(_bord("noera"))
	await r.zeg("nabil_noera_woont_hier")
	if r.gestopt: return
	_kijk(_bord("yara"))
	await r.zeg("nabil_waar_woont_yara")
	if r.gestopt: return
	_wie("nabil").kijk_naar(_wie("yara").voet())
	_wie("yara").kijk_naar(_wie("nabil").voet())
	r.hoor("zwiep", -8.0)
	await _wie("yara").opdracht("spring")                    # vlak voor zijn neus
	if r.gestopt: return
	_wie("yara").doe("juich", 1500)
	await r.zeg("yara_je_kent_me_toch")
	_kijk_naar("nabil")
	await r.zeg("nabil_waar_staat_het")
	await _zet_bankje_neer()

## Het glijdt van zijn rug, onder de twee ramen. Het past precies. En de zusjes springen er meteen op.
func _zet_bankje_neer() -> void:
	if r.gestopt: return
	var n := _wie("nabil")
	var rug: Vector2 = n.voet() - Vector2(-6, 52)
	r.zet("nabil", "", {"plaat": "nabil@pakje"})
	var q := Platen.ding("tuinhuis", "bankje")
	var tot: Vector2 = r.wereld.ding_px("bankje") + q.schuif + q.maat() * 0.5
	r.hoor("roets", -6.0)
	await _vliegt(q, 0.5, func(los: Sprite2D, d: float) -> void:
		d *= d
		los.position = (rug.lerp(tot, d) - Vector2(0.0, sin(d * PI) * 12.0)).round()
		los.rotation = lerpf(-0.42, 0.0, d)
		los.scale = Vector2.ONE * lerpf(0.72, 1.0, d))
	if r.gestopt: return
	r.beeld("bankje", "bankje")
	r.hoor("plof")
	r.wereld.deeltjes().strooi("stof", r.wereld.vlak_van("bankje").get_center() + Vector2(0, 14), 8, 44.0)
	r.grapjes["bankje"] = _stip_op_het_bankje
	await r.pauze(0.5)
	if r.gestopt: return
	await r.samen([_nabil_gaat_opzij, func() -> void:
		await r.pauze(0.25)
		await r.samen([r.springt.bind("noera", "noera", "noera_zit"), r.springt.bind("yara", "yara", "yara_zit")])
		r.houding("zusjes", "zit")])
	r.hoor("giechel", -4.0)
	await r.pauze(0.4)

## Recht naar zijn plek naast jullie, vlak voor het bankje langs. (De gewone weg gaat om iedereen heen, en dan loopt hij achter het bankje.)
func _nabil_gaat_opzij() -> void:
	var n := _wie("nabil")
	if n == null: return
	await n.ga(PackedVector2Array([r.wereld.staplek(NABIL)]))
	if not r.gestopt: r.zet("nabil", NABIL)

# ------------------------------------------------------------------ 2: de borden slapen nog

## Het beeld gaat naar de paal: daar hangen twee borden, en op allebei worden letters wakker.
func _wekken() -> void:
	for wie: String in BIJ_DE_PAAL: if _wie(wie) != null: r.wereld.loop(wie, Platen.van_plek(r.wereld.plek, BIJ_DE_PAAL[wie]))
	_dichtbij(BORDEN)
	_kijk(_bord("brievenbus"))
	await r.zeg("borden_slapen_nog")
	await r.wek(["baa", "raa", "daal"])
	if r.gestopt: return
	_op_je_plek()
	_gewoon()
	_glans(_op_het_bord("wegwijzer", 0), 4.0)
	_glans(_op_het_bord("brievenbus", 2), 4.0)
	_glans(_op_het_bord("yara", 0), 4.0)
	await r.zeg("een_slaapt_er_nog")
	await _yara_zucht()

## Waar letter i van een bord in de plek staat, in kunstpixels.
func _op_het_bord(waar: String, i: int) -> Vector2: return r._opschriften[waar].midden(i) if is_instance_valid(r._opschriften.get(waar)) else Vector2.ZERO

## Ze zucht, en jojoot, met twee jojo's onder haar hand. Ze gloeien: tik maar.
func _yara_zucht() -> void:
	if r.gestopt: return
	_kijk_naar("yara")
	_wie("yara").draai(3)
	r.houding("yara", "jojo")
	_even_dichtbij(BANKJE)
	_jojo_gloeit()
	await r.pauze(0.6)                                       # eerst hoor je ze, dan pas vraagt Stip iets
	await r.zeg("wie_heeft_twee_onder")

const JOJO := Vector2(-22, -8)         ## zo ver van haar voeten hangen ze
func _jojo_gloeit() -> void:
	var i := 0
	while r.op_plek() and _wie("yara") != null and _wie("yara").houding == "jojo":
		_glans(_wie("yara").voet() + JOJO, 5.0, 1)
		if i % 3 == 0 and i < 12: r.hoor("jojo", -8.0)
		i += 1
		await r.pauze(0.5)

# ------------------------------------------------------------------ 3 en 4: Jaa

## Haar hand komt dichtbij, met de twee jojo's eronder, en wordt de letter.
func _hand() -> void:
	r.toeter_weg()
	if r.gestopt: return
	_op_je_plek()
	r.houding("yara", "zit")
	_gewoon()
	await r.roep._zoom_klaar()                               # eerst het beeld, dan de hand: anders krimpt ze terwijl ze binnenkomt
	if r.gestopt: return
	var p: Array = r.kade["hand"]["wie"]
	var hand := Kijkgat.los(r.wereld, "yara/hand#0", p)
	hand.z_index = 4040
	r.hoor("zwiep")
	if not Hoofd.rust:
		hand.position.x = p[0] + 190.0
		hand.create_tween().tween_property(hand, "position:x", float(p[0]), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await r.pauze(0.7)
	if r.gestopt or not is_instance_valid(hand): return
	r.hoor("jojo")
	hand.wissel("yara/hand#gloeit")
	await r.pauze(0.5)
	if r.gestopt: return
	_hand_gaat(hand)
	await _jaa_verschijnt()
	await r.zeg("yara_hoe_heet_jij")
	await _zegt_zijn_naam()
	await r.zeg("yara_maar_hoe_heet_je")
	await _zegt_zijn_naam()
	await r.zeg(["hij_heet_jaa", "hij_zegt_j"])
	await r.klank("klank_jaa")
	await r.zeg("roep_zijn_naam")
	await r.nazeggen("jaa")
	if r.gestopt: return
	r.af("hand")                                             # hij staat er nog, met zijn ogen: dan schrijft het kind hem meteen, en niet pas in een volgend stuk
	r.stap("jaa")
	await _jaa()
	r.af("jaa")

## Precies over haar hand, en dan komt hij los. Op een kleine tablet is er weinig plaats boven hem: daar stuitert hij minder hoog, anders springen zijn ogen uit beeld.
func _jaa_verschijnt() -> void:
	var hij := await r.verschijn("jaa", "hand", true)
	if hij != null and r.op_plek(): hij.vrij_boven = maxf(0.0, r.wereld.op_scherm(hij.position).y + hij.ruimte().position.y - r.wereld.veilig().position.y - 2.0)

func _zegt_zijn_naam() -> void:
	if r.figuur != null and is_instance_valid(r.figuur): r.figuur.doe("stuiter")
	await r.klank("naam_jaa")

## Hij komt los van de hand: dan is zij weg. Haar jojo's zijn nu zijn lichtjes.
func _hand_gaat(hand: Kijkgat.Stuk) -> void:
	await r.pauze(0.8)
	if not is_instance_valid(hand): return
	if Hoofd.rust: return hand.queue_free()
	var t := hand.create_tween()
	t.tween_property(hand, "modulate:a", 0.0, 0.25)
	t.tween_callback(hand.queue_free)

func _jaa() -> void:
	if r.figuur == null or not is_instance_valid(r.figuur): await _jaa_verschijnt()      # het kind ging weg, en komt hier terug
	await r.naar_het_vlak()
	if (await r.schrijf("jaa", "los", "gleuf", ["een_bocht_en_een_kom"], ["en_zijn_jojos"])).is_empty(): return
	await r.zeg("jaa_is_thuis")
	await r.meeroepen("jaa")
	await r.thuis("jaa")
	if r.gestopt: return
	_dichtbij(PAAL)
	_kijk(_bord("brievenbus"))
	await r.pauze(0.4)
	await r.wek_op("brievenbus", [2])
	await r.pauze(0.4)

# ------------------------------------------------------------------ 5: de wegwijzer

func _wijzer() -> void:
	_gewoon()
	await r.roep._zoom_klaar()                               # eerst het beeld, dan het bord: haar plank kijkt waar iedereen staat
	if not await r.stap_in_het_woord("jad", {"wie": ["tas", "er"], "zinnen": [["jaa_maakt_zich_smal"], ["jaa_geeft_daal_een_hand"]]}): return
	if await r.lees("jad", false) == "": return
	await r.zeg("jad_een_hand")
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("wegwijzer")
	r.beeld("wegwijzerbord", "wegwijzerbord#licht")
	_dichtbij(PAAL)
	_kijk(_bord("wegwijzer"))
	await r.pauze(0.5)
	if r.gestopt: return
	r.wereld.gegevens.get("zinnen", {}).erase("wegwijzer")   # vanaf nu wiebelt hij met zijn vinger, bij elke tik
	r.grapjes["wegwijzer"] = _wiebelt_en_leest
	await r.wereld.speel_grapje("wegwijzer")
	if r.gestopt: return
	if _wie("nabil") != null:                                # ... en Nabil wiebelt terug
		_wie("nabil").kijk_naar(_bord("wegwijzer"))
		_wie("nabil").doe("wiebelt", 1500)
		r.hoor("slurf", -6.0)
	await r.pauze(0.7)
	await r.zeg("nabil_dag_hand")
	if r.gestopt: return
	_wijst_naar(_bord("wegwijzer") + Vector2(46, 0), _bord("yara"))
	_kijk(_bord("yara"))
	_even_dichtbij(BIJ_YARA)
	await r.zeg("nu_yaras_naam")

## Een spoor van schitteringen van de vinger naar het bordje van Yara.
func _wijst_naar(van: Vector2, naar: Vector2) -> void: if r.op_plek(): for i in 9: r.wereld.deeltjes().glans(van.lerp(naar, i / 8.0).round(), i * 0.08)

# ------------------------------------------------------------------ 6: het bordje van Yara

func _yara() -> void:
	r.toeter_weg()
	if r.gestopt: return
	_op_je_plek()
	await r.fluister("jaaraa", "yara")
	_gewoon()
	await r.roep._zoom_klaar()
	if not await r.schrijf_bord("jaaraa", {"wie": ["kind", "kind", "er", "er"], "erbij": "taa", "hulp": ["pijlen", "hoofd"], "streepje": "hoofd",
		"zinnen": [["taa_en_jaa_even_smal", "kijk_naar_hun_lichtjes"], [], [], []]}): return
	if await r.lees("jaaraa", false) == "": return
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("yara")
	r.beeld("yarabord", "yarabord#licht")
	r.grapjes["yarabord"] = _leest_voor.bind("yarabord", "jaaraa")
	r.hoor("ster")
	r.wereld.deeltjes().strooi("ster", _bord("yara"), 12, 16.0)
	_dichtbij(BIJ_YARA)
	_kijk_naar("yara")
	await r.groet("yara", "anaa_jaaraa")
	if r.gestopt: return
	_gewoon()
	_kijk_naar("nabil")
	_wie("nabil").kijk_naar(_bord("yara"), true)
	await r.zeg("nabil_nu_staat_het_er")

# ------------------------------------------------------------------ 7: de brievenbus

func _toeter() -> void:
	_op_je_plek()
	_kijk_naar("nabil")
	await r.zeg("nabil_waar_moet_het_in")
	if r.gestopt: return
	_dichtbij(PAAL)
	_kijk(_bord("brievenbus"))
	await r.pauze(0.5)
	_glans(_op_het_bord("brievenbus", 1) + Vector2(0, 9), 4.0, 8)      # onder Raa is het nog leeg
	await r.zeg("er_mist_nog_een_streepje")
	if r.gestopt: return
	_gewoon()
	r.toeter("raa", false, "istreepje")
	await r.toeter_pfff()
	if not await r.toeter_streepje("gleuf", []): return
	await r.zeg("boven_ra_onder_ri")
	if not await r.toeter_lang("pijlen", ["nu_lang_jaa_erachter"]): return
	await r.klank("stuk_ie")
	await r.zeg("jaa_maakt_lang")
	if r.gestopt: return
	r.toeter_weg()
	r.grapjes["toeter"] = _op_de_toeter
	_kijk_naar("nabil")
	if _wie("nabil") != null: _wie("nabil").doe("sip", 700)      # hij kijkt eens goed op het pakje aan zijn slurf
	await r.pauze(0.6)
	await r.zeg("nabil_rie_niet_op_het_pakje")

func _baried() -> void:
	r._laatste = "er_mist_nog_een_streepje"                  # dat zegt Stip nog eens, als het kind stil blijft
	if not await r.schrijf_bord("baried", {"wie": ["er", "teken", "er", "er"], "streepje": "pijlen"}): return
	if await r.lees("baried", false) == "": return
	await r.zeg("baried_dat_is_post")
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("brievenbus")
	r.beeld("brievenbusbord", "brievenbusbord#licht")
	_dichtbij(PAAL)
	_kijk(_bord("brievenbus"))
	await r.pauze(0.5)
	r.hoor("klep")
	r.beeld("brievenbus", "brievenbus#open")
	r.geen_grapje("brievenbus")                              # nu is hij open: klapperen hoort er niet meer bij
	await r.pauze(0.8)
	_gewoon()

# ------------------------------------------------------------------ 8: het pakje

func _pakje() -> void:
	_op_je_plek()
	if _wie("nabil") != null: _wie("nabil").kijk_naar(_bord("brievenbus"))
	await r.zeg("nabil_stop_jij_het_erin")
	if r.gestopt: return
	r.zet("nabil", "", {"plaat": "nabil"})
	await r.krijg("pakje", "nabil")

## Het pakje gaat erin, en onderaan floept het er weer uit: bij de zusjes op schoot.
func _bus() -> void:
	r.toeter_weg()
	if r.gestopt: return
	_op_je_plek()
	_kijk(_bord("brievenbus"))
	_dichtbij(PAAL)
	await r.roep._zoom_klaar()
	await r.geef("pakje", "brievenbus")
	if r.gestopt: return
	r.hoor("klep")
	r.beeld("brievenbus", "brievenbus#dicht")
	await r.pauze(0.3)
	for i in 2:
		r.hoor("klop", -6.0)
		await r.toon("brievenbus", [{"schud": 2, "ms": 260}])
	await r.pauze(0.15)
	_gewoon()
	await _floept_eruit()
	await r.pauze(0.4)
	if r.gestopt: return
	_kijk_naar("nabil")
	await r.zeg("nabil_klopt_precies")

func _floept_eruit() -> void:
	if r.gestopt: return
	r.hoor("plop")
	var van := _bord("brievenbus") + Vector2(0, 30)
	r.wereld.deeltjes().strooi("ster", van, 6, 10.0)
	await _vliegt(Platen.plaat("spul", "tas/pakje"), 0.8, func(los: Sprite2D, d: float) -> void:
		los.position = (van.lerp(SCHOOT, d) - Vector2(0.0, sin(d * PI) * 46.0)).round()
		los.rotation = d * TAU)
	if r.gestopt: return
	r.hoor("plof", -4.0)
	r.beeld("cadeau", "cadeau#pakje")
	for wie: String in ["noera", "yara"]: if _wie(wie) != null: _wie(wie).doe("blij", 900)

func _cadeau() -> void:
	r.kijk_naar_ons()
	for id: String in ["nabil", "noera", "yara"]: if _wie(id) != null: _wie(id).draai(3)
	await r.groet("zusjes", "sjoekran")
	if r.gestopt: return
	r.hoor("papier")
	r.beeld("cadeau", "cadeau#open")
	r.wereld.deeltjes().strooi("ster", r.wereld.vlak_van("cadeau").get_center(), 10, 18.0)
	_kijk(r.wereld.vlak_van("cadeau").get_center())
	_dichtbij(BANKJE)
	await r.pauze(0.4)
	await r.zeg("noera_een_lantaarn")
	if r.gestopt: return
	r.toon_bord("noer", ["kaal", "weg", "goud"])             # het bordje van de lantaarn, van dichtbij: daar mist er een. Wie daar hoort is niet te zien, want dat kiest het kind (hoofdstukje 10)
	r.bord.licht_vak(1)
	await r.zeg("yara_er_mist_een_letter")
	await r.zeg("nabil_zelf_kiezen")
	if r.gestopt: return
	r.sluit_bord()
	_gewoon()
	_kijk(Vector2(r.kade["zon"][0], r.kade["zon"][2]))
	_het_wordt_avond()
	await Avondzon.zakt(r.wereld, 4.5)

## De zon zakt in de zee: ver weg roept een meeuw, en Yara gaapt.
func _het_wordt_avond() -> void:
	await r.pauze(1.2)
	r.hoor("meeuw", -14.0)
	await r.pauze(1.7)
	if r.gestopt or _wie("yara") == null: return
	r.hoor("gaap", -6.0)
	_wie("yara").draai(3)
	r.houding("yara", "gaapt")
	await r.pauze(1.2)
	if not r.gestopt: r.houding("yara", "zit")

# ------------------------------------------------------------------ waar je op kunt tikken

## Een grapje dat even duurt: twee keer tikken is niet twee keer tegelijk, en het mag daarna meteen weer.
func _een_keer(ding: String, doe: Callable) -> void:
	r._zei_bij.erase(ding)
	if _bezig_met.has(ding) or not r.wachten.wacht_nu: return
	_bezig_met[ding] = true
	await doe.call()
	_bezig_met.erase(ding)
	r._zei_bij.erase(ding)

## Een bord dat licht geeft leest zichzelf voor, zo vaak als het kind wil.
func _leest_voor(ding: String, woord: String) -> void:
	r._zei_bij.erase(ding)
	await r.lees_bord(woord)

## De wegwijzer wiebelt met zijn vinger (dat doet de plek), en dan leest zijn bord zichzelf voor.
func _wiebelt_en_leest() -> void: await _een_keer("wegwijzer", func() -> void:
	await r.pauze(0.9)
	await r.lees_bord("jad"))

func _bromt(ding: String) -> void:
	r._zei_bij.erase(ding)
	r.brom()

func _op_de_toeter() -> void:
	r._zei_bij.erase("toeter")
	if r.wachten.wacht_nu: await r.toeter_vrij()

func _druppel() -> void: await _een_keer("huis", _druppel_op_haar_neus)

## Er valt een druppel van het dak op de neus van Stip.
func _druppel_op_haar_neus() -> void:
	var m := _wie("maatje")
	if m == null or m.loopt(): return
	m.draai(0)                                               # met haar neus naar ons: anders valt hij op haar achterhoofd
	m.doe("kijk", 800)
	await r.pauze(0.05)
	if r.gestopt or not is_instance_valid(m): return
	var neus: Vector2 = m.voet() + Vector2(NEUS.x if m.kant() == 0 else -NEUS.x, NEUS.y)
	await _vliegt(Platen.plaat("spul", "druppel#0"), 0.55, func(los: Sprite2D, d: float) -> void: los.position = Vector2(neus.x, lerpf(212.0, neus.y, d * d)).round())
	if r.gestopt or not is_instance_valid(m): return
	r.hoor("druppel")
	r.wereld.deeltjes().strooi("druppel", neus, 6, 7.0)
	m.doe("schrik", 500)
	await r.pauze(0.7)

## Klop, klop (dat doet de plek). Wie is daar? Daar!
func _klop_klop() -> void: await _een_keer("deurtje", func() -> void:
	await r.pauze(0.8)
	if r.gestopt or not r.wachten.wacht_nu: return
	r.tussendoor(["yara_wie_is_daar"])
	await r.tot(func() -> bool: return r._spreekt == "yara_wie_is_daar" or not r.wachten.wacht_nu, 2.0)
	await r.tot(func() -> bool: return r._spreekt == "" or not r.wachten.wacht_nu, 5.0)
	if r.gestopt or not r.wachten.wacht_nu: return
	r.praten._wip("huisbord")
	await r.klank("woord_daar", true))

## De zusjes duiken weg achter hun raam, en daar zijn ze weer.
func _kiekeboe() -> void: await _een_keer("luiken", func() -> void:
	var hier: Array = koppen.values()
	r.hoor("giechel", -4.0)
	for k: Variant in hier: if is_instance_valid(k): k.hide()
	await r.pauze(0.6)
	r.hoor("plop", -6.0)
	for k: Variant in hier: if is_instance_valid(k): k.show()
	await r.pauze(0.3))

## Stip gaat erop zitten, boven op de leuning, want verder is het vol. Ze veert meteen weer op.
func _stip_op_het_bankje() -> void: await _een_keer("bankje", func() -> void:
	await r.loop("maatje", "leuning")
	var m := _wie("maatje")
	if r.gestopt or m == null or m.hoogte <= 0.0: return
	m.houding = "zit"
	if not Hoofd.rust:
		r.hoor("zwiep", -8.0)
		var t := m.create_tween()
		t.tween_method(func(d: float) -> void: m.offset_lucht = Vector2(0.0, 30.0 * (1.0 - d) - 12.0 * sin(d * PI)).round(), 0.0, 1.0, 0.24)
		for x: float in [1.0, -1.0, 1.0, -1.0, 0.0]: t.tween_property(m, "offset_lucht", Vector2(x, 0.0), 0.12)      # wiebel, wiebel
	r.hoor("plof", -10.0)
	await r.pauze(1.0)
	if r.gestopt or not is_instance_valid(m): return
	m.offset_lucht = Vector2.ZERO
	m.houding = ""
	r.hoor("plop", -4.0)
	m.opdracht("spring", true)
	await r.pauze(0.4)
	await r.loop("maatje", HIER["maatje"]))

## Zacht, een paar keer: zo vindt het kind hem.
func _snurkt() -> void:
	var w := r.wereld
	for i in 4:
		await r.pauze(1.5 if i == 0 else 6.0)
		if r.gestopt or w != r.wereld or not is_instance_valid(slaper): return
		if slaper.naam == "tuinman/kruiwagen" and not r.les(): r.hoor("snurk", -10.0)

## De tuinman schiet even overeind, en slaapt weer.
func _tuinman_schrikt() -> void: await _een_keer("kruiwagen", func() -> void:
	if not is_instance_valid(slaper): return
	slaper.wissel("tuinman/kruiwagen#schrik")
	r.hoor("plop")
	r.tussendoor(["tuinman_ik_sliep_niet"])
	await r.pauze(1.8)
	if is_instance_valid(slaper): slaper.wissel("tuinman/kruiwagen")
	await r.pauze(0.5)
	r.hoor("snurk", -4.0))

## Plop, een bes in je mond. En je tong is paars.
func _bes() -> void: await _een_keer("moerbeiboom", func() -> void:
	var w := r.wereld
	await r.loop("speler", "boom")
	var l := _wie("speler")
	if l == null or w != r.wereld: return
	l.draai(3)
	l.houding = "blij"                                       # met open mond
	r.hoor("plop")
	var mond: Vector2 = l.voet() + Vector2(-14, -11)
	await _vliegt(Platen.plaat("spul", "bes"), 0.6, func(los: Sprite2D, d: float) -> void:
		los.scale = Vector2(0.5, 0.5)
		los.position = Vector2(lerpf(mond.x - 6.0, mond.x, d), lerpf(150.0, mond.y, d * d)).round())
	if r.gestopt or not is_instance_valid(l): return
	r.hoor("hap")
	l.houding = ""
	l.doe("hap", 700)
	await r.pauze(0.75)
	if r.gestopt or not is_instance_valid(l) or l.loopt(): return
	l.draai(3)
	l.doe("blij", 1500)
	var tong := Tong.new()
	tong.n = l
	tong.position = mond
	tong.z_index = l.z_index + 1
	w.toneel().add_child(tong))

class Tong extends Node2D:
	const KLEUR: Array[Color] = [Color("5b2a63"), Color("9a4fa3")]
	var n: Node2D
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		if _t > 1.5 or not is_instance_valid(n) or n.loopt(): queue_free()
	func _draw() -> void:
		draw_rect(Rect2(-1, 0, 5, 4), KLEUR[0])
		draw_rect(Rect2(0, 0, 3, 3), KLEUR[1])

## Het druipt nog van het dak: af en toe valt er een druppel langs de muur, en beneden spat hij uiteen. Nooit voor een bord langs.
class Dakwater extends Node2D:
	const X: Array[int] = [92, 174, 108, 198, 116, 186, 87, 166, 240, 112]
	const VALT_S := 0.62
	const ELKE_S := 1.1
	const VAN := 213.0
	const TOT := 290.0
	const KLEUR := Color(0.62, 0.82, 0.93)
	var _t := 0.0
	func _process(delta: float) -> void:
		if Hoofd.rust: return
		_t += delta
		queue_redraw()
	func _draw() -> void:
		var nr := int(_t / ELKE_S)
		var d := fmod(_t, ELKE_S) / VALT_S
		var x := float(X[nr % X.size()])
		if d < 1.0:
			var y := roundf(lerpf(VAN, TOT, d * d))
			draw_rect(Rect2(x, y - 2.0, 1.0, 3.0), KLEUR)
		elif d < 1.3: for q: float in [-3.0, 3.0]: draw_rect(Rect2(x + q * (d - 0.6), TOT - 2.0 - (d - 1.0) * 6.0, 1.0, 1.0), Color(KLEUR, 0.8))

# ------------------------------------------------------------------ alvast klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var huis: Dictionary = Platen.punten("tuinhuis")
	var uit := Reis.vooruit(["tuinhuis", "tuin"], ["nabil", "nabil@bankje", "nabil@pakje", "noera", "yara", "tuinman"])
	uit.append_array(Roepen.vooruit(["baa", "raa", "daal"], huis, [["wegwijzer", "jad"], ["brievenbus", "baried"], ["yara", "jaaraa"]]))
	uit.append(func(bij: Control) -> void:                   # wat er al hangt, en in de haven ligt
		for q: Array in [["huis", "daar"], ["noera", "noeraa"]]:
			var o := Opschrift.maak(q[1], huis["borden"][q[0]])
			bij.add_child(o)
			o.wakker(true))
	uit.append(func(bij: Control) -> void: for l: String in BOTEN:
		var b := Bootje.maak(l, huis["boot"])
		b.wakker = true
		bij.add_child(b))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak("jaa", float(huis["hand"]["hoog"]))))
	uit.append(func(bij: Control) -> void:                   # Jaa in de gleuf
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag("jaa", "los", "gleuf"))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat("jaa_los", hoog))
	uit.append_array(load("res://kern/regie/tuinwerk.gd").vooruit(["stap:jad", "planten:noen,baa,taa,waaw"]))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit(["jaaraa", "baried", "toeter:raa:istreepje"]))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak("taa", 44.0, "begin")))
	for w: String in ["jaaraa", "baried", "noer"]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(w, Woorden.woord(w)["letters"].map(func(_l: Dictionary) -> String: return "goud")))
	for q: Array in [["figuren", "yara/hand#0"], ["figuren", "nabil/pet"], ["figuren", "noera/raam#0"], ["spul", "tas/pakje"], ["licht", "hand"], ["licht", "yara"], ["licht", "post"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(q[0], q[1]).tex
		bij.add_child(t))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["jojo", "klep", "druppel", "plof", "roets", "papier", "giechel"]))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["toeter_pfff", "toeter_kort", "toeter_lang", "slurf", "klop"]))
	return uit
