# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 9: De naam van Yara (docs/VERHAAL-2.md, hoofdstukje 4). Jaa, het i-streepje, en drie borden. Elke taak hieronder is een stap daaruit, en na elke taak kan een kind stoppen.
## Het speelt bij het tuinhuis, laat in de middag. Zeven keer wacht het verhaal op een tik (de pet, twee keer Yara, Yasmin de eend, de slurf van Nabil, de brievenbus, het pakje): dan mag het kind ook
## rondkijken, op de toeter spelen, of de tuin in.

const Dana := preload("res://verhaal/dana.gd")
const Avondzon := preload("res://plekken/tuinhuis/avondzon.gd")
const LAAT := 0.4                      ## zo laat is het: 0 = dag, 1 = de zon raakt de zee
const BOTEN := {"noen": 4, "raa": 5, "alif": 6, "baa": 7}      ## de bootjes van verhaal 1, en waar ze in de haven liggen
## Wie waar staat. Zo zit er niemand voor een ander, en staat er niemand voor een bord: jij en Stip bij de paal, Nabil naast jullie, de zusjes op hun bankje.
const HIER := {"speler": "speler_kring", "maatje": "maatje_kring"}
const NABIL := "nabil_naast"
## Staplekken die er bij het tuinhuis alleen in dit hoofdstukje bij komen (zoals in plek.json: [x, z, kijkt, hoogte, diep]). Nabil naast jullie; de zusjes op het bankje, met ruimte voor Yara's jojo's
## ertussen; Stip op de leuning daarvan; en waar ze staat als ze Yara aanwijst.
const STAAN := {"nabil_naast": [6.0, 16.5, 0], "noera_zit": [16.0, 2.0, 0, 6.0, 4], "yara_zit": [27.25, -9.25, 3, 6.0, 4], "leuning": [19.75, -5.75, 0, 15.0, 4],
	"stip_yara": [21.75, 13.25, 0], "stip_yara_gras": [6.25, 27.75, 0], "stip_cadeau": [21.75, 13.25, 0], "stip_yasmin": [33.75, 2.25, 0], "stip_plas": [33.75, 2.25, 0]}
const EERST := {"speler": Vector2(181, 315), "maatje": Vector2(105, 312)}      ## maar eerst staan jullie midden voor het huis (kunstpixels): dan is het muurtje vrij, en zie je de pet
const BIJ_DE_PAAL := {"speler": Vector2(62, 300), "maatje": Vector2(28, 302)}      ## en bij het roepen vlak bij de paal: dan past de grote letter van je tas onder jullie voeten
## Van dichtbij: [keer, x in het midden, de onderste rij die je ziet]. Eerst op een telefoon, dan op een tablet: daar passen er minder rijen op.
const MUURTJE := [[2.0, 67.5, 322.0], [2.0, 67.5, 322.0]]
const BORDEN := [[2.0, 67.5, 357.0], [1.4, 96.5, 354.0]]      ## de twee borden aan de paal, met onder ieders voeten plaats voor de grote letter van je tas
const PAAL := [[2.0, 67.5, 322.0], [1.5, 90.0, 326.0]]
const BIJ_DE_BUS := [[2.0, 67.5, 310.0], [1.5, 90.0, 304.0]]      ## zo hangt de rode bus net onder het grote bord, en Stip op haar plank voor niemands ogen
const BANKJE := [[2.0, 182.0, 326.0], [2.0, 182.0, 326.0]]
const BIJ_YARA := [[2.0, 202.5, 322.0], [1.5, 180.0, 326.0]]      ## Yara, met haar bordje erboven
const RAMEN := [[1.65, 160.0, 330.0], [1.5, 160.0, 334.0]]        ## de zusjes in hun ramen, met Stip er helemaal bij
const BEZOEK := [[1.6, 186.0, 330.0], [1.5, 180.0, 334.0]]        ## Nabil en de zusjes, met de twee ramen en hun bordjes: daar gaat het over als hij komt
const NAAST_ELKAAR := [[1.6, 163.0, 330.0], [1.5, 168.0, 334.0]]  ## hetzelfde, als het bankje er staat en Nabil naast jullie
const LANTAARN := [178.0, 328.0, 258.0]                           ## de lantaarn: x in het midden, de onderste rij, en de rij waar de oren van de zusjes beginnen
const DRUPPEL := [[1.7, 125.0, 330.0], [1.5, 118.0, 334.0]]       ## Stip onder het natte dak, met het bord van het huis
const PAKJE := [[1.9, 121.0, 332.0], [1.7, 129.0, 334.0]]         ## Nabil, met het pakje aan zijn slurf. Stip valt er net buiten: anders steekt er een stukje van haar in beeld
const BUS := [[1.45, 93.0, 330.0], [1.4, 96.5, 334.0]]            ## de brievenbus, jullie, en Nabil
const PET := [-18.0, 66.0]             ## kunstpixels: van buiten beeld loopt hij achter het muurtje langs, tot hij achter het huis is ...
const PET_KIJKT := 21.0                ## ... en hier blijft hij staan. Hij denkt dat niemand hem ziet, achter die dunne paal
const PET_LAAG := 250.0                ## voor de haag, en achter het huis en het muurtje
const PET_VLUG := 36.0                 ## kunstpixels per s
const SCHOOT := Vector2(185, 311)      ## bij de zusjes op schoot: daar landt het pakje ...
const CADEAU := Vector2(185, 325)      ## ... en daar staat het dan, voor de plas, en straks de lantaarn: tussen hen in, zodat er geen kop achter zit
const SCHOORSTEEN := Vector2(233, 172)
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
	for d: Dictionary in Platen.plek("tuinhuis")["dingen"]: if d["id"] == "cadeau":
		var hier := Platen.van_plek(Platen.plek("tuinhuis"), CADEAU)
		d.merge({"x": hier.x, "z": hier.y}, true)
	for d: Dictionary in Platen.plek("tuinhuis")["dingen"]: if d["id"] == "yasmin":
		var plas := Platen.van_plek(Platen.plek("tuinhuis"), YASMIN)      # in hoofdstukje 10 slaapt ze ergens anders
		d.merge({"x": plas.x, "z": plas.y, "vlak": [YASMIN.x - 18.0, YASMIN.y - 27.0, 36, 34], "plaat": "niets", "beeld": ["niets"], "avond": "niets"}, true)
	r.sluit("heuvel", "nog_niet_klaar")
	if r.van_voren():
		for q: Array in [["klimop", ""], ["punt", ""], ["huis", "huis#nat"], ["huisbord", "huisbord#licht"], ["noerabord", "noerabord#licht"], ["deurtje", "deurtje#dicht"], ["luiken", "luiken#open"],
			["koffer", "koffer"], ["karretje", "karretje"], ["toeter", "toeter#0"], ["leitje", "leitje"]]: r.beeld("tuinhuis/" + q[0], q[1])
		for q: Array in [["strik_rood", ""], ["strik_geel", ""], ["strik_blauw", ""], ["bloembed", "bloembed#fris"], ["bloembedbord", "bloembedbord#licht"], ["moerbeiboom", "moerbeiboom#vol"],
			["boombord", "boombord#licht"], ["klimop", "klimop#paadje"]]: r.beeld("tuin/" + q[0], q[1])
	_taken = [
		r.taak("nat", "tuinhuis", "vanzelf", _nat),
		r.taak("post", "tuinhuis", "tik:muurtje", _post).na("nat").zegt("wie_staat_daar").anders_vanzelf(),
		r.taak("nabil", "tuinhuis", ["dier:yara", "tik:yarabord"], _nabil).na("post").zegt("nabil_waar_woont_yara").anders_vanzelf(),
		r.taak("wekken", "tuinhuis", "vanzelf", _wekken).na("nabil"),
		r.taak("hand", "tuinhuis", ["tik:yasmin", "tik:plas", "dier:yara"], _hand, ["hint_bij_de_zusjes", "hint_bij_de_eend"]).na("wekken").zegt("wie_heeft_twee_onder"),
		r.taak("jaa", "tuinhuis", "vanzelf", _jaa).na("hand"),
		r.taak("wijzer", "tuinhuis", "vanzelf", _wijzer).na("jaa"),
		r.taak("yara", "tuinhuis", ["dier:yara", "tik:yarabord"], _yara, ["hint_yara_weet_het", "hint_tik_op_de_blauwe_strik"]).na("wijzer").zegt("nu_yaras_naam").gloeit(),
		r.taak("toeter", "tuinhuis", "vanzelf", _toeter).na("yara"),
		r.taak("baried", "tuinhuis", "vanzelf", _baried).na("toeter"),
		r.taak("pakje", "tuinhuis", "vanzelf", _pakje).na("baried"),
		r.taak("bus", "tuinhuis", ["tik:brievenbus", "tas:pakje"], _bus, ["hint_brievenbus"]).na("pakje").zegt("nabil_stop_jij_het_erin").gloeit(),
		r.taak("kaartje", "tuinhuis", "vanzelf", _kaartje).na("bus"),
		r.taak("cadeau", "tuinhuis", "tik:cadeau", _cadeau).na("kaartje").zegt("noera_maak_jij_het_open").gloeit().anders_vanzelf()]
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
	Dana.is_er(r, Dana.HAVEN)                                # een tik op de zee
	if r.is_af("yara"): r.grapjes["yarabord"] = _leest_voor.bind("yarabord", "jaaraa")
	else: r.grapjes["yarabord"] = _bromt.bind("yarabord")
	if r.is_af("wijzer"): r.grapjes["wegwijzer"] = _wiebelt_en_leest
	else:
		r.geen_grapje("wegwijzer")
		r.grapjes["wegwijzer"] = _bromt.bind("wegwijzer")
	if r.is_af("baried"): r.geen_grapje("brievenbus")
	if r.is_af("nabil"): r.grapjes["bankje"] = _stip_op_het_bankje
	if r.is_af("toeter"): r.grapjes["toeter"] = _op_de_toeter
	_zet_yasmin()
	var water := Dakwater.new()
	water.z_index = r.wereld.laag(Vector2(135, 253))         # voor het huis, en achter wat eraan hangt
	r.wereld.toneel().add_child(water)
	_zet_ze_neer()
	_dicht_op = []
	r.wereld.resized.connect(func() -> void: _leg_beeld.call_deferred())
	if not r.is_af("post"): _in_hun_raam()
	if r.is_af("nat") and not r.is_af("post"): _pet_kijkt()
	if r.is_af("post") and not r.is_af("nabil"): _yara_zwaait()
	if r.is_af("bus") and not r.is_af("cadeau"): _hang_kaartje()
	if r.is_af("kaartje") and not r.is_af("cadeau"): _pakje_wiebelt()
	var waar: Array = []
	if r.is_af("kaartje") and not r.is_af("cadeau"): waar = BANKJE
	elif r.is_af("pakje") and not r.is_af("bus"): waar = BUS
	elif r.is_af("wijzer") and not r.is_af("yara"): waar = BIJ_YARA
	elif r.is_af("wekken") and not r.is_af("hand"):
		waar = BANKJE
		_jojos_gloeien()
	elif r.is_af("post") and not r.is_af("nabil"): waar = BEZOEK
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
	for ding: String in ["wegwijzer", "brievenbus", "yarabord", "bankje", "cadeau", "yasmin", "plas"]: w.sta_bij(ding, w.staplek(HIER["speler"]))
	var bij := {}
	for waar: String in ["noera_huis", "yara_huis", "nabil", "nabil_naast", "noera_zit", "yara_zit"]: bij[waar] = [w.staplek(HIER["speler"]).x, w.staplek(HIER["speler"]).y]
	w.plek["bij"] = w.plek.get("bij", {}).merged(bij, true)
	_wijst_yara_aan()
	for ding: String in ["wegwijzer", "brievenbus"]: staan["stip_" + ding] = staan[HIER["maatje"]]      # ze staat er al naast
	var hier := Platen.van_plek(w.plek, EERST["maatje"])
	staan["stip_muurtje"] = [hier.x, hier.y, 0]
	w.ding("muurtje")["g"]["vlak"] = [0, 256, 46, 40]        # de pet is maar klein: zijn hele muurtje telt mee

## Waar Stip gaat staan als ze Yara aanwijst: naast het rijtje zolang de zusjes op het gras staan, en voor het bankje als ze daarop zitten. Nergens staat ze voor haar.
func _wijst_yara_aan() -> void:
	var staan: Dictionary = r.wereld.plek["staan"]
	var op_het_bankje: bool = r.is_af("nabil") or str(r.reis.dieren.get("yara", {}).get("staplek", "")) == "yara_zit"
	staan["stip_yara"] = STAAN["stip_yara"] if op_het_bankje else STAAN["stip_yara_gras"]
	staan["stip_yarabord"] = staan["stip_yara"]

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
func _plek_van(wie: String) -> Vector2: return r.wereld.staplek(HIER[wie]) if r.is_af("post") or r.reis.dieren.has("nabil") else Platen.van_plek(r.wereld.plek, EERST[wie])

## Liep het kind intussen ergens heen, dan komen jullie weer op je plek.
func _op_je_plek() -> void: for wie: String in HIER: if _wie(wie) != null: _ga_staan(wie)
func _ga_staan(wie: String) -> void:
	await r.wereld.loop(wie, _plek_van(wie))
	var l := _wie(wie)
	if wie == "speler" and l != null and not l.loopt() and l.kijkt == 3: l.draai(0)      # Stip staat links van jou: kijk je haar kant op, dan zitten je ogen achter haar oor

## Van dichtbij, met de rij die je kiest precies boven de balk. Zo staat er op elk scherm hetzelfde in beeld, hoeveel rijen er ook op passen (r.zoom telt van boven).
func _dichtbij(waar: Array) -> void:
	if not r.op_plek(): return
	_schuift += 1
	_dicht_op = waar
	var w := r.wereld
	var q: Array = waar[1 if w.ruim() else 0]
	if maxf(w._zoom.x, w._zoom.z) <= 1.0 or Hoofd.rust: return w.van_dichtbij(q[0], q[1], _op_voor(q[0], q[2], w.omhoog(true)))
	_schuif_erheen(q)

## Zoveel kunstpixels schuiven er boven uit beeld als deze rij bij deze vergroting precies boven de balk ligt.
func _op_voor(keer: float, rij: float, omhoog: float) -> float: return (rij * keer + r._meer - omhoog - r.paneel.position.y * 270.0 / r.wereld.size.x) / (keer * clampf(keer - 1.0, 0.05, 1.0))

## Het beeld is al dichtbij en schuift ergens anders heen. Elk beeld opnieuw gerekend, want de vergroting verandert intussen ook: anders schiet het door, en weer terug.
const SCHUIF_S := 0.55
var _schuift := 0
func _schuif_erheen(q: Array) -> void:
	var nr := _schuift
	var w := r.wereld
	var van: float = (w._zoom_op * w._zoom.x * clampf(w._zoom.x - 1.0, 0.05, 1.0) - r._meer + w.omhoog() + r.paneel.position.y * 270.0 / w.size.x) / w._zoom.x      # deze rij ligt nu boven de balk
	w.van_dichtbij(q[0], q[1], w._zoom_op)
	w._schuift_tot = w._tijd + SCHUIF_S * 1000.0
	var s := 0.0
	while nr == _schuift and r.op_plek() and w == r.wereld and is_equal_approx(w._zoom.z, q[0]) and (s < SCHUIF_S or w._zoom.x != w._zoom.z):
		s += r.get_process_delta_time()
		w._zoom_op = _op_voor(w._zoom.x, lerpf(van, q[2], smoothstep(0.0, SCHUIF_S, s)), w.omhoog())
		w._zet_camera()
		await r.get_tree().process_frame
	if nr != _schuift or not r.op_plek() or w != r.wereld or not is_equal_approx(w._zoom.z, q[0]): return
	w._zoom_op = _op_voor(q[0], q[2], w.omhoog(true))
	w._zet_camera()

## Zo vraagt Stip iets. Tikt het kind niet meteen, dan gaat het beeld weer gewoon: het mag ook rondkijken.
const EVEN_S := 5.0
func _even_dichtbij(waar: Array) -> void:
	_dichtbij(waar)
	var w := r.wereld
	if not await r.tot(func() -> bool: return r.wachten.wacht_nu and r._spreekt == "", 12.0): return
	await r.pauze(EVEN_S)
	if r.op_plek() and w == r.wereld and is_same(_dicht_op, waar) and r.wachten.wacht_nu: _gewoon()

## Tot het beeld klaar is met zoomen en met schuiven: dan pas weet een bord, of Stip op haar plank, waar iedereen staat.
func _beeld_ligt() -> void:
	await r.roep._zoom_klaar()
	await r.tot(func() -> bool: return not r.op_plek() or r.wereld.staat_stil(), 1.5)

func _gewoon() -> void:
	_schuift += 1
	_dicht_op = []
	r.zoom("")

## Het toestel draait: dan past er iets anders in beeld.
func _leg_beeld() -> void:
	if not r.op_plek(): return
	if not _dicht_op.is_empty() and r.wereld._zoom.z > 1.0: _dichtbij(_dicht_op)
	if not r._stap in ["hand", "jaa"]: return
	_hang_hoger()                                            # Jaa, of Yasmin, hangt zo hoog als er plaats is: ook dat is nu anders
	for eend: Node2D in r.wereld.toneel().find_children("*", "Sprite2D", true, false).filter(func(n: Node) -> bool: return n is Kijkgat.Stuk and str(n.naam).begins_with("yasmin/groot")): eend.position = _punt(r.kade["eend"]["wie"])
	if is_instance_valid(r.figuur) and r.figuur.letter == "jaa": r.figuur.position = _punt(r.kade["eend"]["letter"])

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
	await r.pauze(0.5)
	_dichtbij(DRUPPEL)
	await _beeld_ligt()
	await _druppel_op_haar_neus()
	await r.zeg("het_huis_is_nat")
	if r.gestopt: return
	_dichtbij(MUURTJE)
	_hang_pet(PET[0])
	await _pet_loopt(PET[1])
	if r.gestopt: return
	_dichtbij(RAMEN)                                         # weg is hij, achter het huis. En uit hun ramen vragen de zusjes: wie is dat?
	await r.pauze(0.4)
	await r.groet("zusjes", "man_hoewa")
	if r.gestopt: return
	_dichtbij(MUURTJE)
	await r.pauze(0.2)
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
	for wie: String in ["noera", "yara"]:
		koppen[wie] = Kijkgat.los(r.wereld, wie + "/raam#0", r.kade["ramen"][wie])
		r.laat_praten(wie, func(ja: bool) -> void: if is_instance_valid(koppen.get(wie)): koppen[wie].wissel(wie + ("/raam_praat" if ja else "/raam#0")))
	r.grapjes["luiken"] = _kiekeboe
	r.grapjes["deurtje"] = _klop_klop

## Post! Ze springen uit het raam, op het gras.
func _uit_het_raam() -> void:
	for wie: String in ["noera", "yara"]: r.laat_praten(wie)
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

func _post() -> void:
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
	if r.gestopt: return
	_dichtbij(BEZOEK)
	await _uit_het_raam()
	await r.groet("zusjes", "hoewa_nabiel")
	await r.groet("nabil", "marhaban")
	_kijk_naar("nabil")
	await r.zeg("nabil_post")
	if r.gestopt: return
	_kijk(_bord("noera"))
	await r.zeg("nabil_noera_woont_hier")
	if r.gestopt: return
	_kijk(_bord("yara"), "yara")
	_wie("yara").draai(3)
	_even_dichtbij(BEZOEK)
	_yara_zwaait()
	await r.zeg("nabil_waar_woont_yara")

## Yara zwaait: hier! Het kind ziet het, en Nabil niet.
func _yara_zwaait() -> void:
	var i := 0
	await r.pauze(0.8)
	while r.op_plek() and not r.is_af("nabil") and r._stap in ["post", "nabil"] and _wie("yara") != null and not _hier_ben_ik:
		var y := _wie("yara")
		if not y.loopt() and r._spreekt != "yara_je_kent_me_toch":
			y.doe("wuif", 900)
			_glans(y.vlak().get_center() - Vector2(0, 8), 12.0, 2)
			if i % 4 == 1 and i < 8 and r._spreekt == "": r.hoor("giechel", -10.0)
		i += 1
		await r.pauze(1.6)

## Het kind wijst haar aan. Ze springt op en neer, vlak voor zijn neus. En Nabil wil het zien staan.
var _hier_ben_ik := false
func _nabil() -> void:
	r.toeter_weg()
	if r.gestopt or _wie("nabil") == null or _wie("yara") == null: return
	_hier_ben_ik = true
	_op_je_plek()
	_dichtbij(BEZOEK)
	_wie("nabil").kijk_naar(_wie("yara").voet())
	_wie("yara").kijk_naar(_wie("nabil").voet())
	r.hoor("zwiep", -8.0)
	await _wie("yara").opdracht("spring")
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
	r.wereld.beef(Vector2(0, 3), 0.35)                       # het is zwaar: alles hopst even mee
	for id: String in ["noera", "yara", "speler", "maatje"]: if _wie(id) != null: _wie(id).doe("schrik", 450)
	r.wereld.deeltjes().strooi("stof", r.wereld.vlak_van("bankje").get_center() + Vector2(0, 14), 8, 44.0)
	r.grapjes["bankje"] = _stip_op_het_bankje
	await r.pauze(0.5)
	if r.gestopt: return
	_gewoon()
	await r.samen([_nabil_gaat_opzij, func() -> void:
		await r.pauze(0.25)
		await r.samen([r.springt.bind("noera", "noera", "noera_zit"), r.springt.bind("yara", "yara", "yara_zit")])
		r.houding("zusjes", "zit")
		if r.op_plek(): _wijst_yara_aan()])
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
	_dichtbij(BORDEN)
	_kijk(_bord("brievenbus"))
	_roept_nu = true
	_blijf_bij_de_paal()
	await r.zeg("borden_slapen_nog")
	await r.wek(["baa", "raa", "daal"])
	_roept_nu = false
	if r.gestopt: return
	_op_je_plek()
	_gewoon()
	_glans(_op_het_bord("wegwijzer", 0), 4.0)
	_glans(_op_het_bord("brievenbus", 2), 4.0)
	_glans(_op_het_bord("yara", 0), 4.0)
	await r.zeg("een_slaapt_er_nog")
	await _yara_zucht()

## Tikt het kind intussen ergens op, dan loop je erheen, en ook weer terug: anders staat de grote letter voor je.
var _roept_nu := false
func _blijf_bij_de_paal() -> void:
	while _roept_nu and r.op_plek():
		for wie: String in BIJ_DE_PAAL:
			var hier := Platen.van_plek(r.wereld.plek, BIJ_DE_PAAL[wie])
			if _wie(wie) != null and not _wie(wie).loopt() and _wie(wie).voxel.distance_to(hier) > 1.0: r.wereld.loop(wie, hier)
		await r.pauze(0.4)

## Waar letter i van een bord in de plek staat, in kunstpixels.
func _op_het_bord(waar: String, i: int) -> Vector2: return r._opschriften[waar].midden(i) if is_instance_valid(r._opschriften.get(waar)) else Vector2.ZERO

## Yara zucht, en jojoot, boven de plas. Plop, plop: weg zijn haar jojo's. En dan komt daar Yasmin boven, met aan elke poot een jojo. Ze gloeien onder water: tik maar.
func _yara_zucht() -> void:
	if r.gestopt: return
	_kijk_naar("yara")
	_wie("yara").draai(3)
	r.houding("yara", "jojo")
	_even_dichtbij(BANKJE)
	r.hoor("jojo", -8.0)
	await r.pauze(1.0)
	if r.gestopt or _wie("yara") == null: return
	r.houding("yara", "zit")
	_wie("yara").doe("schrik", 700)
	await r.samen([_jojo_valt.bind(-3.0, 0.0), _jojo_valt.bind(4.0, 0.22)])
	if r.gestopt: return
	_kijk(YASMIN)
	await r.pauze(0.45)
	await _yasmin_vist_ze_op()
	if r.gestopt: return
	_jojos_gloeien()
	await r.zeg("wie_heeft_twee_onder")

# ------------------------------------------------------------------ Yasmin, de eend, in haar plas

const YASMIN := Vector2(166, 314)      ## hier zwemt ze, op de waterlijn (plek.gd). Rechts van haar komt straks het pakje
const PLONS := 22.0                    ## zoveel verder naar rechts vallen de jojo's in het water: daar duikt ze
const JOJO := Vector2(-22, -8)         ## zo ver van Yara's voeten hangen ze

## De plas is er het hele hoofdstukje. Yasmin komt pas als de jojo's erin vallen, en daarna woont ze er. Ook bij een kind dat hier al eerder was, toen er nog geen eend was.
func _zet_yasmin() -> void:
	r.beeld("plas", "plas#0")
	if r.is_af("jaa"): _yasmin_zwemt()
	else:
		r.geen_grapje("yasmin")
		r.beeld("yasmin", "yasmin#jojos" if r.is_af("wekken") and not r.is_af("hand") else "")

## Zo zwemt ze rond: klein, en het kind mag op haar tikken. Dan trappelt ze (dat doet de plek), en Stip zegt haar naam. Nog een tik, en haar naam hangt naast haar, als het kind al die letters kent.
func _yasmin_zwemt() -> void:
	r.wereld.gegevens.get("zinnen", {}).erase("yasmin")
	r.beeld("yasmin", "yasmin#zwemt", true)
	r.naamdier("tuinhuis/yasmin", "jaasamien", "yasmin_naam")
	_zwemt_rond()

## Af en toe een baantje: naar de andere kant van de plas, en weer terug. Staat het pakje ervoor, dan blijft ze waar ze is.
func _zwemt_rond() -> void:
	var w := r.wereld
	while r.op_plek() and w == r.wereld:
		await r.pauze(5.0)
		if not r.op_plek() or w != r.wereld or Hoofd.rust or not r.wachten.wacht_nu or r.is_af("bus"): continue
		for q: Array in [[0.0, PLONS], [PLONS, 0.0]]: if not await _zwemt_naar(q[0], q[1], 1.6): break

## Ze zwemt van hier naar daar, zoveel kunstpixels vanaf haar plaats, en kijkt waar ze heen gaat. false = er kwam iets tussen: dan is ze weer op haar plaats.
func _zwemt_naar(van: float, naar: float, s: float) -> bool:
	var w := r.wereld
	var d: Dictionary = w.ding("yasmin")
	var t := 0.0
	while t < s:
		if not r.op_plek() or w != r.wereld: return false
		if d["bezig"] or d.get("weg", false): break
		d["s"].scale.x = -1.0 if naar < van else 1.0
		w.schuif_op(d, Vector2(lerpf(van, naar, smoothstep(0.0, s, t)), 0.0))
		t += r.get_process_delta_time()
		await r.get_tree().process_frame
	if not r.op_plek() or w != r.wereld: return false
	if t >= s and naar != 0.0: return true
	d["s"].scale.x = 1.0
	if not d["bezig"]: w.schuif_op(d)
	return t >= s

## Een jojo valt in de plas: plop, en er loopt een kring over het water.
func _jojo_valt(opzij: float, na: float) -> void:
	await r.pauze(na)
	if r.gestopt or _wie("yara") == null: return
	var van: Vector2 = _wie("yara").voet() + JOJO + Vector2(opzij, 0)
	var tot := YASMIN + Vector2(PLONS + opzij, 0)
	await _vliegt(Platen.ding("tuinhuis", "yasmin#jojo"), 0.3, func(los: Sprite2D, d: float) -> void: los.position = van.lerp(tot, d * d).round())
	if r.gestopt: return
	r.hoor("plop", -3.0)
	r.wereld.deeltjes().strooi("druppel", tot, 5, 6.0)
	r.toon("plas", [{"beeld": "plas#1", "ms": 160}, {"beeld": "plas#2", "ms": 200}])

## Eerst steekt alleen haar staartje boven water. Dan is ze er, met de jojo's, en ze zwemt ermee naar haar plaats.
func _yasmin_vist_ze_op() -> void:
	if r.gestopt: return
	var w := r.wereld
	var d: Dictionary = w.ding("yasmin")
	if not Hoofd.rust:
		r.beeld("yasmin", "yasmin#duikt")
		w.schuif_op(d, Vector2(PLONS, 0))
		r.hoor("druppel")
		r.toon("plas", [{"beeld": "plas#1", "ms": 160}, {"beeld": "plas#2", "ms": 200}])
		await r.pauze(0.8)
		if r.gestopt or w != r.wereld: return
	r.beeld("yasmin", "yasmin#jojos")
	r.hoor("eend_kwak")
	if Hoofd.rust: return
	w.schuif_op(d, Vector2(PLONS, 0))
	w.deeltjes().strooi("druppel", YASMIN + Vector2(PLONS, -8), 8, 9.0)
	await r.pauze(0.35)
	await _zwemt_naar(PLONS, 0.0, 1.2)

## Haar jojo's gloeien onder water, en af en toe zegt ze "kwak": tik maar.
func _jojos_gloeien() -> void:
	var i := 0
	var w := r.wereld
	while r.op_plek() and w == r.wereld and w.ding("yasmin").get("naam", "") == "yasmin#jojos" and not w.ding("yasmin").get("weg", false):
		_glans(w.ding("yasmin")["s"].position + Vector2(-3 if i % 2 == 0 else 4, 4), 2.0, 1)
		if i in [6, 16, 30] and r._spreekt == "": r.hoor("eend_kwak", -8.0)
		i += 1
		await r.pauze(0.5)

# ------------------------------------------------------------------ 3 en 4: Jaa

const KLEIN := 0.17                    ## zo groot is Yasmin echt: dan valt de grote plaat precies op de kleine
const EEND_OP := 84.0                  ## kunstpixels: zoveel hoger hangt ze hoogstens dan in tuinhuis.json. Dan zijn de lichtjes van Jaa vrij van de borden ...
const EEND_RUIM := 8.0                 ## ... als er boven hem nog zoveel over is; op een tablet is dat minder
const WAAS := Color(0.20, 0.15, 0.33)  ## zo wordt de rest van het beeld achter haar (0.5), en nog een beetje achter Jaa (0.16): dan zie je waar het om gaat
static var _eend_was := {}             ## zoals het in tuinhuis.json staat
var _waas: ColorRect

## Yasmin komt dichtbij, en wordt de letter. Ze groeit waar ze zwemt, tot ze het beeld vult: zo zie je wie het is. En je ziet ook wat er onder water zit: twee poten, en de twee jojo's.
func _hand() -> void:
	r.toeter_weg()
	if r.gestopt: return
	_op_je_plek()
	_gewoon()
	await _beeld_ligt()                                       # eerst het beeld, dan zij: anders krimpt ze terwijl ze binnenkomt
	if r.gestopt or _wie("yara") == null: return
	_hang_hoger()
	var p := _punt(r.kade["eend"]["wie"])
	var van := YASMIN + Vector2(0, 9)                        # de waterlijn van de grote plaat op die van de kleine
	var eend := Kijkgat.los(r.wereld, "yasmin/groot#0", [p.x, p.y])
	eend.z_index = 4040
	r.beeld("yasmin", "")
	r.houding("yara", "zit")
	_kijk(p - Vector2(0, 70))
	_zet_waas(0.5)
	r.hoor("zwiep")
	if not Hoofd.rust:
		r.wereld.deeltjes().strooi("druppel", YASMIN, 10, 14.0)
		var groei := func(d: float) -> void:
			eend.scale = Vector2.ONE * lerpf(KLEIN, 1.0, d)
			eend.position = Vector2(lerpf(van.x, p.x, d * d), lerpf(van.y, p.y, d)).round()      # eerst vooral groter
		groei.call(0.0)
		var t := eend.create_tween()
		t.tween_method(groei, 0.0, 1.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		for y: float in [-9.0, 0.0, -6.0, 0.0]: t.tween_property(eend, "position:y", p.y + y, 0.15).set_trans(Tween.TRANS_SINE)      # hup, hup: zo dobbert ze
		await r.pauze(0.8)
	if r.gestopt: return
	r.hoor("eend_kwak")
	await r.pauze(0.7)
	await r.zeg("dat_is_yasmin")
	if r.gestopt or not is_instance_valid(eend): return
	r.hoor("lichtje_op")
	eend.wissel("yasmin/groot#gloeit")
	await r.pauze(0.6)
	if r.gestopt: return
	_eend_gaat(eend)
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

## Zo hoog als er plaats is, met de letter en zijn lichtjes erbij.
func _hang_hoger() -> void:
	if _eend_was.is_empty(): _eend_was = r.kade["eend"].duplicate(true)
	var q: Dictionary = _eend_was.duplicate(true)
	var jaa := LetterFiguur.maak("jaa", float(q["hoog"]))
	var top := minf(q["wie"][1] + Platen.plaat("figuren", "yasmin/groot#0").schuif.y, q["letter"][1] + jaa.ruimte().position.y / r.wereld.maat())      # haar kuifje, of de ogen van Jaa
	jaa.free()
	var op := roundf(clampf(top - r.wereld.van_scherm(r.wereld.veilig().position).y - EEND_RUIM, 0.0, EEND_OP))
	for k: String in ["wie", "letter", "vak"]: q[k][1] -= op
	r.kade["eend"] = q

## Achter iets groots wordt de rest van het beeld donkerder; 0 = weer gewoon.
func _zet_waas(sterk: float) -> void:
	if not r.op_plek(): return
	if not is_instance_valid(_waas):
		if sterk <= 0.0: return
		_waas = ColorRect.new()
		_waas.color = Color(WAAS, 0.0)
		_waas.position = Vector2(-10, -130)
		_waas.size = Vector2(290, 500)
		_waas.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_waas.z_index = 4035
		r.wereld.toneel().add_child(_waas)
	var hij := _waas
	if Hoofd.rust: hij.color.a = sterk
	else: hij.create_tween().tween_property(hij, "color:a", sterk, 0.4)
	if sterk > 0.0: return
	_waas = null
	await r.pauze(0.45)
	if is_instance_valid(hij): hij.queue_free()

## Precies over haar heen, en dan komt hij los. Op een kleine tablet is er weinig plaats boven hem: daar stuitert hij minder hoog, anders springen zijn ogen uit beeld.
func _jaa_verschijnt() -> void:
	_hang_hoger()
	_zet_waas(0.16)
	var hij := await r.verschijn("jaa", "eend", true)
	if hij != null and r.op_plek(): hij.vrij_boven = maxf(0.0, r.wereld.op_scherm(hij.position).y + hij.ruimte().position.y - r.wereld.veilig().position.y - 2.0)

func _zegt_zijn_naam() -> void:
	if r.figuur != null and is_instance_valid(r.figuur): r.figuur.doe("stuiter")
	await r.klank("naam_jaa")

## Hij komt los van Yasmin: dan is zij weg. Haar jojo's zijn nu zijn lichtjes.
func _eend_gaat(eend: Kijkgat.Stuk) -> void:
	await r.pauze(0.8)
	if not is_instance_valid(eend): return
	if Hoofd.rust: return eend.queue_free()
	var t := eend.create_tween()
	t.tween_property(eend, "modulate:a", 0.0, 0.25)
	t.tween_callback(eend.queue_free)

func _jaa() -> void:
	if r.figuur == null or not is_instance_valid(r.figuur): await _jaa_verschijnt()      # het kind ging weg, en komt hier terug
	_zet_waas(0.0)
	await r.naar_het_vlak()
	if (await r.schrijf("jaa", "los", "gleuf", ["kop_hals_buik"], ["en_zijn_jojos"])).is_empty(): return
	await r.zeg("jaa_is_thuis")
	await r.meeroepen("jaa")
	await r.thuis("jaa")
	if r.gestopt: return
	_yasmin_zwemt()                                          # ze is er weer, zo klein als eerst, en Yara heeft haar jojo's terug
	_kijk(YASMIN, "yara")
	r.hoor("eend_kwak", -6.0)
	r.houding("yara", "jojo")
	r.hoor("jojo", -8.0)
	await r.pauze(1.0)
	r.houding("yara", "zit")
	if r.gestopt: return
	_dichtbij(PAAL)
	_kijk(_bord("brievenbus"))
	await r.pauze(0.25)
	await r.wek_op("brievenbus", [2])
	await r.pauze(0.25)

# ------------------------------------------------------------------ 5: de wegwijzer

func _wijzer() -> void:
	_gewoon()
	await _beeld_ligt()                                       # eerst het beeld, dan het bord: haar plank kijkt waar iedereen staat
	if not await r.stap_in_het_woord("jad", {"wie": ["tas", "er"], "zinnen": [["jaa_maakt_zich_smal"], ["jaa_geeft_daal_een_hand"]], "hand": 0}): return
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
	await _beeld_ligt()
	if not await r.schrijf_bord("jaaraa", {"wie": ["kind", "tas", "er", "er"], "erbij": "taa", "hulp": ["pijlen", "hoofd"], "streepje": "hoofd",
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
	await _beeld_ligt()                                       # eerst zie je haar, met haar naam erboven, en dan zegt ze het
	await r.groet("yara", "anaa_jaaraa")
	await r.samen([_yara_is_blij, func() -> void:             # en in de plas springt er nog iemand op: "kwak!"
		r.grapje("yasmin")
		await r.pauze(0.15)
		await r.zeg("yara_van_yara_en_yasmin")])
	if r.gestopt: return
	_dichtbij(NAAST_ELKAAR)
	_kijk_naar("nabil")
	_wie("nabil").kijk_naar(_bord("yara"), true)
	await r.zeg("nabil_nu_staat_het_er")

## Eindelijk staat haar naam er. Ze springt op het bankje, twee keer, en Noera juicht mee.
func _yara_is_blij() -> void:
	if r.gestopt: return
	r.hoor("giechel", -4.0)
	if _wie("noera") != null: _wie("noera").doe("juich", 1300)
	for i in 2:
		var y := _wie("yara")
		if r.gestopt or y == null: return
		r.wereld.deeltjes().strooi("ster", y.vlak().get_center(), 6, 16.0)
		await y.opdracht("spring", true)

# ------------------------------------------------------------------ 7: de brievenbus

func _toeter() -> void:
	_op_je_plek()
	_dichtbij(NAAST_ELKAAR)
	_kijk_naar("nabil")
	await r.samen([r.zeg.bind("nabil_waar_moet_het_in"), func() -> void:      # hij vraagt het nog, en het beeld gaat er al heen
		await r.pauze(1.0)
		if r.gestopt: return
		_dichtbij(PAAL)
		_kijk(_bord("brievenbus"))])
	if r.gestopt: return
	_glans(_op_het_bord("brievenbus", 1) + Vector2(0, 9), 4.0, 8)      # onder Raa is het nog leeg
	await r.samen([r.zeg.bind("er_mist_nog_een_streepje"), func() -> void:      # de toeter komt al terwijl Stip het zegt: het kind keek net lang genoeg toe
		await r.pauze(0.6)
		if r.gestopt: return
		_gewoon()
		r.toeter("raa", false, "istreepje", ["streepje", "istreepje"])
		await r.toeter_pfff()])
	if r.gestopt: return
	await r.toeter_doet_voor(true)                           # "r" ... "a" ... "ra!" ... en het streepje zakt naar onder de letter
	if not await r.toeter_streepje("gleuf", []): return
	Geluid.toon("slurf", 7, -7.0)                            # en ergens achter de toeter antwoordt iemand, ook kort. Straks zie je wie
	await r.pauze(0.45)
	if r.toeter_in_beeld() != null: await r.zeg_met_licht("onder_is_het_de_i", r.toeter_in_beeld().vlak.bord, 0)
	if not await r.toeter_lang("pijlen", ["nu_lang_jaa_erachter"]): return
	if r.toeter_in_beeld() != null: await r.zeg_met_licht("jaa_maakt_lang", r.toeter_in_beeld().vlak.bord, 0)
	if r.gestopt: return
	r.toeter_weg()
	r.grapjes["toeter"] = _op_de_toeter
	_dichtbij(PAKJE)
	_kijk_naar("nabil")
	if not await r.lok("dier:nabil", _slurf_wipt): return
	_nabil_toetert()
	await r.pauze(0.9)
	if r.gestopt: return
	r.hoor("giechel", -8.0)
	if _wie("nabil") != null: _wie("nabil").doe("sip", 900)      # en dan kijkt hij eens goed op het pakje aan zijn slurf
	await r.pauze(0.4)
	await r.zeg("nabil_rie_niet_op_het_pakje")

## Hij heeft er zelf ook een, aan zijn kop. Die wipt al: tik maar.
func _slurf_wipt() -> void:
	var n := _wie("nabil")
	if n == null: return
	n.doe("wiebelt", 520)
	_glans(n.vlak().get_center() - Vector2(0, 8), 14.0, 3)

## Dan toetert hij terug, zo hard dat de blaadjes van de haag waaien en iedereen opspringt.
func _nabil_toetert() -> void:
	var n := _wie("nabil")
	if n == null: return
	n.doe("wiebelt", 950)
	r.hoor("slurf")
	r.wereld.beef(Vector2(0, 1.0), 0.7)
	r.wereld.deeltjes().strooi("blad", n.vlak().get_center() - Vector2(0, 30), 12, 46.0)
	for id: String in ["speler", "maatje", "noera", "yara"]: if _wie(id) != null: _wie(id).doe("schrik", 700)

const KLAPT := [{"beeld": "brievenbus#klap", "ms": 110}, {"beeld": "brievenbus#dicht", "ms": 80}, {"beeld": "brievenbus#klap", "ms": 90}, {"beeld": "brievenbus#dicht", "ms": 80}, {"beeld": "brievenbus#klap", "ms": 90}, {"beeld": "brievenbus#dicht"}]

func _baried() -> void:
	_dichtbij(BIJ_DE_BUS)
	await _beeld_ligt()
	r._laatste = "er_mist_nog_een_streepje"                  # dat zegt Stip nog eens, als het kind stil blijft
	if not await r.schrijf_bord("baried", {"wie": ["er", "teken", "er", "er"], "streepje": "pijlen", "kijkers": "juich"}): return
	if await r.lees("baried", false) == "": return
	r.hoor("klep")                                           # klep, klep, klep: de bus onder het bord klapt voor je
	r.toon("brievenbus", KLAPT)
	await r.pauze(0.5)
	await r.zeg("baried_dat_is_post")
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("brievenbus")
	r.beeld("brievenbusbord", "brievenbusbord#licht")
	_dichtbij(PAAL)
	_kijk(_bord("brievenbus"))
	await r.pauze(0.15)                                      # het beeld is er al
	if r.gestopt: return
	r.hoor("klep")
	r.beeld("brievenbus", "brievenbus#open")
	r.geen_grapje("brievenbus")                              # nu is hij open: klapperen hoort er niet meer bij
	await r.pauze(0.45)

# ------------------------------------------------------------------ 8: het pakje

func _pakje() -> void:
	_op_je_plek()
	_dichtbij(BUS)
	if _wie("nabil") != null: _wie("nabil").kijk_naar(_bord("brievenbus"))
	await r.pauze(0.4)
	if _wie("nabil") != null:                                # hij probeert het eerst zelf
		r.hoor("slurf", -6.0)
		_wie("nabil").doe("wiebelt", 900)
		await r.pauze(0.8)
	await r.zeg("nabil_stop_jij_het_erin")
	if r.gestopt: return
	r.zet("nabil", "", {"plaat": "nabil"})
	_even_dichtbij(BUS)
	await r.krijg("pakje", "nabil")

## Het pakje gaat erin, rommelt door het hele huis, en floept er bij de schoorsteen weer uit: zo bij de zusjes op schoot.
func _bus() -> void:
	r.toeter_weg()
	if r.gestopt: return
	_op_je_plek()
	_kijk(_bord("brievenbus"))
	_dichtbij(PAAL)
	await _beeld_ligt()
	await r.geef("pakje", "brievenbus")
	if r.gestopt: return
	r.hoor("klep")
	r.beeld("brievenbus", "brievenbus#dicht")
	await r.pauze(0.3)
	await _rommelt_door_het_huis()
	await _floept_eruit()
	_hang_kaartje()
	await r.pauze(0.4)

## Hoor je het gaan? Eerst schudt de bus, dan het deurtje, dan de luiken, elke keer een toon hoger, en iedereen kijkt mee.
func _rommelt_door_het_huis() -> void:
	for q: Array in [["brievenbus", 0], ["deurtje", 4], ["luiken", 7]]:
		if r.gestopt: return
		if q[0] == "luiken": _gewoon()
		_kijk(r.wereld.vlak_van(q[0]).get_center())
		for i in 2:
			if r.gestopt: return
			Geluid.toon("klop", q[1], -5.0)
			await r.toon(q[0], [{"schud": 2, "ms": 180}])
		await r.pauze(0.08)

func _floept_eruit() -> void:
	if r.gestopt: return
	_kijk(SCHOORSTEEN)
	await r.pauze(0.25)
	if r.gestopt: return
	r.hoor("poef")
	r.toon("wolkje", [{"beeld": "rook#0", "ms": 130}, {"beeld": "rook#1", "ms": 130}, {"beeld": "rook#2", "ms": 150}, {"beeld": "rook#3", "ms": 170}, {"beeld": "rook#weg", "ms": 60}])
	r.wereld.deeltjes().strooi("stof", SCHOORSTEEN, 12, 14.0)
	await _vliegt(Platen.plaat("spul", "tas/pakje"), 1.0, func(los: Sprite2D, d: float) -> void:
		los.position = (SCHOORSTEEN.lerp(SCHOOT, d) - Vector2(0.0, sin(d * PI) * 56.0)).round()
		los.rotation = d * TAU)
	if r.gestopt: return
	r.hoor("plof", -4.0)
	r.beeld("cadeau", "cadeau#pakje")
	_kijk(CADEAU)
	for wie: String in ["noera", "yara"]: if _wie(wie) != null: _wie(wie).doe("blij", 900)

const KAARTJE := Vector2(4, -23)       ## daar hangt het aan het lint van het pakje, vanaf CADEAU

## Aan het pakje hangt een kaartje, met "en Yara" erop. Nabil gelooft alleen wat er staat, letter voor letter: dan woont er hier geen Wajaaraa.
func _kaartje() -> void:
	_op_je_plek()
	_gewoon()
	await _beeld_ligt()
	if r.gestopt: return
	r.paneel.stil()                                          # wat Nabil daarvoor vroeg is gedaan: dan zegt Stip zo "Nu jij."
	r.hoor("papier", -4.0)
	_glans(CADEAU + KAARTJE, 5.0, 5)
	await r.pauze(0.5)
	r.toon_bord("wajaaraa", Woorden.woord("wajaaraa")["letters"].map(func(_l: Dictionary) -> String: return "goud"))
	if await r.lees("wajaaraa", false) == "" or r.gestopt or not is_instance_valid(r.bord): return
	if _wie("nabil") != null:
		if _wie("speler") != null: _wie("nabil").kijk_naar(_wie("speler").voet())      # zo staat hij straks als hij praat: dan weet Stip nu al waar zijn gezicht is
		_wie("nabil").doe("schrik", 900)
	await r.pauze(0.1)
	if r.gestopt or not is_instance_valid(r.bord): return
	_stip_hupt_naar(r.bord.vak(0).get_center().x)            # naar het begin van het woord: daar gaat het zo over
	await r.zeg("nabil_wajaaraa")
	if r.gestopt: return
	r.bord.wijs_letter(0)                                    # alleen de eerste: dat is de wa
	await r.zeg("wa_dat_is_en")
	if r.gestopt: return
	r.sluit_bord()
	_dichtbij(NAAST_ELKAAR)
	_kijk_naar("nabil")
	await r.zeg("nabil_klopt_precies")
	if r.gestopt: return
	r.kijk_naar_ons()
	for id: String in ["nabil", "noera", "yara"]: if _wie(id) != null: _wie(id).draai(3)
	await r.groet("zusjes", "sjoekran")
	if r.gestopt: return
	_even_dichtbij(BANKJE)
	_pakje_wiebelt()
	await r.zeg("noera_maak_jij_het_open")

## Stip hupt op haar plank naar deze letter, of er zo dicht bij als kan zonder voor iemands ogen te hangen: haar oren en haar staart steken opzij uit. Is er nergens plaats, dan blijft ze waar ze is.
const STIP_BREED := 34.0
func _stip_hupt_naar(x: float) -> void:
	var y: float = r._stip_y() - 62.0
	for af: float in [0.0, 10.0, -10.0, 20.0, -20.0, 30.0, -30.0, 40.0, -40.0, 50.0, -50.0, 60.0, -60.0]:
		var hier := clampf(x + af, STIP_BREED, r.wereld.size.x - STIP_BREED)
		if r._ogen_op_het_scherm().any(func(g: Rect2) -> bool: return g.intersects(Rect2(hier - STIP_BREED, y, STIP_BREED * 2.0, 62.0))): continue
		return r.stip.hup_naar(hier)

func _hang_kaartje() -> void:
	if not r.op_plek() or r.wereld.toneel().get_node_or_null("kaartje") != null: return
	var k := Kaartje.new()
	k.name = "kaartje"
	k.position = CADEAU + KAARTJE
	k.z_index = r.wereld.ding("cadeau")["s"].z_index + 1
	r.wereld.toneel().add_child(k)

## Een kaartje aan een touwtje, met twee regels erop: Noera, en Yara. Zo klein kun je het niet lezen; de onderste regel komt groot naar je toe. Het schommelt een beetje, en gaat weg als
## het pakje opengaat.
class Kaartje extends Node2D:
	const PAPIER := Color("fff6df")
	const RAND := Color("8a5a3b")
	const INKT := Color("b27a35")
	const KRABBELS := [[3, "##.#.###.#"], [4, "#######.##"], [8, "#.###.##.#"], [9, "####.#####"]]      ## rij, en waar er inkt zit
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		if not Hoofd.rust: rotation = snappedf(0.12 * sin(_t * 2.6), 0.04)
	func _draw() -> void:
		draw_line(Vector2(-3, -5), Vector2(1, 1), RAND, 1.0)
		draw_rect(Rect2(-1, 0, 16, 14), RAND)
		draw_rect(Rect2(0, 1, 14, 12), PAPIER)
		for q: Array in KRABBELS: for i in str(q[1]).length(): if str(q[1])[i] == "#": draw_rect(Rect2(2 + i, q[0], 1, 1), INKT)

## Wat zou erin zitten? Het wiebelt en het ritselt: tik maar.
var _uitgepakt := false
func _pakje_wiebelt() -> void:
	var i := 0
	await r.pauze(0.5)
	while r.op_plek() and not _uitgepakt and r._stap in ["kaartje", "cadeau"] and r.wereld.ding("cadeau").get("naam", "") == "cadeau#pakje":
		if i < 6 and r._spreekt == "": r.hoor("papier", -14.0)
		_glans(CADEAU - Vector2(0, 14), 14.0, 2)
		await r.toon("cadeau", [{"schud": 1, "ms": 240}])
		i += 1
		await r.pauze(1.5)

## Het papier gaat open, en er zit een lantaarn in.
func _cadeau() -> void:
	_uitgepakt = true
	r.toeter_weg()
	if r.gestopt: return
	_op_je_plek()
	for id: String in ["noera", "yara"]: if _wie(id) != null: _wie(id).doe("blij", 900)
	var k: Node = r.wereld.toneel().get_node_or_null("kaartje")
	if k != null: k.queue_free()
	r.hoor("papier")
	r.beeld("cadeau", "cadeau#open")
	r.wereld.deeltjes().strooi("ster", CADEAU - Vector2(10, 34), 10, 8.0)      # tussen hun koppen omhoog: boven de Raa op het leitje ernaast was zo'n sterretje een puntje
	_kijk(r.wereld.vlak_van("cadeau").get_center())
	_dichtbij(BANKJE)
	await r.pauze(0.4)
	await r.zeg("noera_een_lantaarn")
	if r.gestopt: return
	_naar_de_lantaarn()
	await _beeld_ligt()
	if r.gestopt: return
	r.toon_bord("noer", ["kaal", "weg", "goud"])             # het bordje van de lantaarn, van dichtbij: daar mist er een. Wie daar hoort is niet te zien, want dat kiest het kind (hoofdstukje 10)
	r.bord.licht_vak(1)
	_stip_hupt_naar(r.bord.vak(1).get_center().x)            # Stip wijst het aan
	await r.zeg("yara_er_mist_een_letter")
	await r.zeg("nabil_zelf_kiezen")
	if r.gestopt: return
	r.sluit_bord()
	_gewoon()
	_kijk(Vector2(r.kade["zon"][0], r.kade["zon"][2]))
	_het_wordt_avond()
	await Avondzon.zakt(r.wereld, 4.5)

## Zo dichtbij als kan met de koppen van de zusjes nog onder het grote bord. Hoeveel er past scheelt per scherm: op een tablet is dat het hele huis.
func _naar_de_lantaarn() -> void:
	if not r.op_plek(): return
	var veilig := r.wereld.veilig()
	var onder := veilig.position.y + (r.paneel.position.y - veilig.position.y) * 0.2 + Regie.maat_bord(veilig, r.paneel).y + 4.0      # hier houdt het bord op (Regie._bord_plek)
	var keer := floorf(clampf((r.paneel.position.y - onder) / ((LANTAARN[1] - LANTAARN[2]) * r.wereld.size.x / 270.0), 1.0, 2.0) * 10.0) / 10.0
	if keer < 1.3: return _gewoon()
	_dichtbij([[keer, LANTAARN[0], LANTAARN[1]], [keer, LANTAARN[0], LANTAARN[1]]])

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
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak("jaa", float(huis["eend"]["hoog"]))))
	uit.append(func(bij: Control) -> void:                   # Jaa in de gleuf
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag("jaa", "los", "gleuf"))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat("jaa_los", hoog))
	uit.append_array(load("res://kern/regie/tuinwerk.gd").vooruit(["stap:jad", "planten:noen,baa,taa,waaw"]))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit(["jaaraa", "baried", "toeter:raa:istreepje:streepje"]))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak("taa", 44.0, "begin")))
	for w: String in ["jaaraa", "baried", "wajaaraa", "noer"]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(w, Woorden.woord(w)["letters"].map(func(_l: Dictionary) -> String: return "goud")))
	for q: Array in [["figuren", "yasmin/groot#0"], ["figuren", "nabil/pet"], ["figuren", "noera/raam#0"], ["spul", "tas/pakje"], ["licht", "hand"], ["licht", "yara"], ["licht", "post"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(q[0], q[1]).tex
		bij.add_child(t))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["jojo", "eend_kwak", "plop", "klep", "druppel", "plof", "roets", "papier", "giechel"]))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["toeter_pfff", "toeter_kort", "toeter_lang", "slurf", "klop", "poef", "lichtje_op"]))
	return uit
