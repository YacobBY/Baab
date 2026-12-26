# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 8. Het tuinhuis: Daal. Wat er gebeurt staat in docs/VERHAAL-2.md, hoofdstukje 3; de nummers hieronder zijn die van de stappen daar.
## Eerst in de tuin, waar iedereen slaapt; dan door het paadje, naar het ding onder de klimop. Na elk stuk is alles bewaard, en bij de twee borden na elke letter.

const Dana := preload("res://verhaal/dana.gd")
const DAAL := "daal"
const PLANTEN: Array[String] = ["noen", "baa", "waaw", "taa"]      ## zo vraagt het verhaal ze. Van de poort af staan ze in de volgorde Noen, Baa, Taa, Waaw
const MOND := "deurtje"                ## het ding fluistert met zijn deurtje: een klein bordje is naast de ballon alleen een bruin vlekje, en aan een deurtje zie je wie er praat
## Hoe de tuin erbij staat: zoals hoofdstukje 7 hem achterliet, ook voor wie dat oversloeg.
const TUIN := {"bloembed": "bloembed#fris", "bloembedbord": "bloembedbord#licht", "moerbeiboom": "moerbeiboom#vol", "boombord": "boombord#licht", "klimop": "klimop#paadje", "kleintje": "kleintje#0",
	"strik_rood": "", "strik_geel": "", "strik_blauw": ""}
## Waar jij en Stip staan bij het tuinhuis, in kunstpixels. Er zit altijd minstens 44 tussen jullie en wie er al staat (of 32, als jullie er 24 onder staan): anders schuift de wereld jullie op, en staat er iemand voor het deurtje.
const VOOR_HET_DING := {"speler": Vector2(74, 314), "maatje": Vector2(34, 311)}
const NAAST_DE_DEUR := {"speler": Vector2(31, 321), "maatje": Vector2(100, 321)}      ## het deurtje is vrij: daar zit straks iemand vast
const NAAST_DE_KOFFER := {"speler": Vector2(31, 321), "maatje": Vector2(238, 322)}    ## en zo zie je ook de koffer, en Yara in haar raam. Stip blijft hier tot het eind: 3 stapjes dichter bij de tuinman, en de wereld stuurt haar elke keer weer naar de andere kant
## Van dichtbij, op een telefoon en op een tablet: [keer, x in het midden, de rij die precies boven de balk komt], in kunstpixels. Zo staat er op elk scherm hetzelfde onderin, hoeveel
## rijen er ook op passen: op een lange telefoon is het anders bijna allemaal lucht, met iedereen klein onderaan. [] = het gewone beeld. Wie er staat is er helemaal op, of helemaal niet.
const BIJ_DE_KRUIWAGEN := [[2.0, 202.0, 262.0], [2.0, 202.0, 262.0]]
const HIJ_SCHRIKT := [[1.8, 195.0, 326.0], [1.8, 195.0, 326.0]]
const BIJ_HET_PAADJE := [[2.0, 67.0, 322.0], [1.7, 79.0, 322.0]]      ## daar komen de stemmen vandaan
const VOOR_HET_DING_STAAN := [[1.25, 108.0, 334.0], []]
const BIJ_DANA := [[2.0, 112.0, 196.0], [2.0, 112.0, 186.0]]      ## Dana, met de letter boven haar
const DE_SPRONG := [[1.4, 146.0, 262.0], [1.3, 146.0, 244.0]]      ## van de zee tot op het dak
const BIJ_ZIJN_BORD := [[2.0, 67.0, 332.0], [1.6, 84.0, 332.0]]
const BIJ_HET_DEURTJE := [[2.2, 67.0, 332.0], [1.7, 79.0, 332.0]]      ## wie er vastzit, met jou en Stip ernaast
const NA_DE_SPRONG := [[1.4, 174.0, 332.0], []]
const BIJ_DE_KOFFER := [[1.25, 108.0, 332.0], []]
const BIJ_DE_RAMEN := [[1.5, 180.0, 332.0], [1.4, 174.0, 332.0]]
const BIJ_DE_GIETER := [[1.5, 96.0, 332.0], [1.4, 96.0, 332.0]]
const YARA_EN_HAAR_BORD := [204, 208, 36, 80]
const BIJ_DE_BOOM := Vector2(82, 304)  ## in de tuin: hier vangt het kind een bes
const BES_VALT := [Vector2(62, 168), 0.5]      ## daarvandaan, in zoveel tellen
const LOKT_S := 2.2                     ## zo lang is Dana onder water, tot het kind op haar tikt

var r: Regie
var slaper: Kijkgat.Stuk               ## de tuinman in zijn kruiwagen ...
var bel: Snurkbel                      ## ... met de bel aan zijn neus ...
var billen: Kijkgat.Stuk               ## ... en wat er van hem uit het deurtje steekt
var yara: Kijkgat.Stuk                 ## Yara in haar raam
var _eet := false                      ## er valt net een bes
var _dicht_op: Array = []              ## hier is het beeld nu van dichtbij; [] = gewoon
var _let_op: Scherm                    ## en van deze plek
var _staan := {}                       ## hier horen jij en Stip nu te staan; {} = waar het kind wil

func speel(regie: Regie) -> void:
	r = regie
	r.reis.waar_zin["tuinhuis"] = "hint_groene_muur"
	r.plekken = {"tuin": _tuin, "tuinhuis": _tuinhuis}
	if r.van_voren():
		r.sluit("heuvel", "nog_niet_klaar")
		r.sluit("tuinhuis", "nog_niet_klaar")
		for ding: String in TUIN: r.beeld("tuin/" + ding, TUIN[ding])
		r.zet("zusjes", "tuinhuis/huis", {"kijkt": 1})      # met hun neus naar het ding
	await r.begin("tuin")
	await r.taken([
		r.taak("wakker", "tuin", "vanzelf", _wakker),
		r.taak("roepen", "tuin", "vanzelf", _roepen).na("wakker"),
		r.taak("ding", "tuinhuis", "vanzelf", _ding, ["groet:zusjes:hajjaa", "hint_loop_het_paadje_in"]).na("roepen"),      # blijft het kind in de tuin, dan roepen de zusjes nog eens
		r.taak("punt", "tuinhuis", ["tik:dana", "tik:punt"], _punt, ["hint_naar_de_zee", "hint_bij_de_dolfijn"]).na("ding").zegt("er_springt_iets_uit_zee"),
		r.taak("klimop", "tuinhuis", "vanzelf", _klimop).na("punt"),
		r.taak("fluistert", "tuinhuis", ["tik:huisbord", "tik:huis", "tik:deurtje", "tik:luiken"], _fluistert, ["hint_het_ding_weet_het", "hint_tik_op_het_ding"]).na("klimop").zegt("het_ding_weet_het").gloeit(),
		r.taak("daar", "tuinhuis", "vanzelf", _daar).na("fluistert"),
		r.taak("billen", "tuinhuis", "vanzelf", _billen).na("daar"),
		r.taak("plop", "tuinhuis", "tik:deurtje", _plop, ["hint_bij_het_deurtje"]).na("billen").zegt("trek_hem_los").gloeit().anders_vanzelf(),      # deze tik breekt een lang stuk: het kind trekt hem los
		r.taak("koffer", "tuinhuis", ["geef:koffer>noera", "geef:koffer>yara", "tas:koffer"], _koffer, ["hint_bij_het_deurtje", "hint_gele_strik"]).na("plop").zegt("noera_waar_is_onze_koffer"),
		r.taak("ramen", "tuinhuis", "vanzelf", _ramen).na("koffer"),
		r.taak("naam", "tuinhuis", ["dier:noera", "tik:noerabord"], _naam, ["hint_noera_weet_het", "hint_tik_op_de_gele_strik"]).na("ramen").zegt("noera_mag_mijn_naam").gloeit(),
		r.taak("noeraa", "tuinhuis", "vanzelf", _noeraa).na("naam"),
		r.taak("yara", "tuinhuis", "tik:yarabord", _en_mijn_naam, ["hint_omhoog", "hint_tik_op_de_blauwe_strik"]).na("noeraa").zegt("yara_en_mijn_naam").gloeit().anders_vanzelf(),      # ook deze tik breekt een lang stuk
		r.taak("nat", "tuinhuis", "vanzelf", _nat).na("yara"),
	])
	await r.slot()

# ------------------------------------------------------------------ de plekken: wat er klaarligt als het kind binnenkomt

func _tuin() -> void:
	slaper = null
	_eet = false
	r.laat_praten("yara")                                    # haar raam is hier niet
	_let_op_het_beeld()
	r.grapjes = {"moerbeiboom": _bes, "boombord": _leest_zich_voor.bind("boombord", "toet"), "bloembedbord": _leest_zich_voor.bind("bloembedbord", "nabaat")}
	r.zet_planten({"standaard": true, "slaapt": not r.is_af("wakker")})
	r.opschrift("bloembed", "nabaat", "alles")
	r.opschrift("boom", "toet", "alles")
	if r.is_af("wakker"): r.grapjes["stok_los"] = _nog_een_plant
	else:
		slaper = Kijkgat.los(r.wereld, "tuinman/kruiwagen", r.kade["kruiwagen"]["wie"])
		bel = Snurkbel.maak(slaper)
		r.wereld.toneel().add_child(bel)
		r.wereld.getikt.connect(_port_hem)
		_dichtbij(BIJ_DE_KRUIWAGEN)                          # het doek gaat open op wie daar ligt te snurken
		_meteen_dichtbij()

func _tuinhuis() -> void:
	billen = null
	yara = null
	var nieuw: bool = _let_op != r.wereld                    # niet als de klimop net viel: dan staan ze er al
	_let_op_het_beeld()
	if nieuw and str(r.wereld.gegevens.get("van", "")) == "": _terug_in_het_spel()
	if nieuw: _koffer_hupt()
	r.grapjes = {}
	_je_staat_er_al()
	if r.is_af("punt"): Dana.is_er(r)
	elif r.is_af("ding"): _dana_lokt()
	if not r.is_af("klimop"):
		r.grapjes = {"klimop": ["yara_een_deurknop"]}
		return
	for d: String in ["wegwijzer", "brievenbus"]: r.grapjes[d] = _bromt.bind(d, d)
	_hang_borden()
	if r.is_af("daar"): r.grapjes["huisbord"] = _leest_zich_voor.bind("huisbord", "daar")
	if r.is_af("billen") and not r.is_af("plop"): _hang_billen()
	if r.is_af("ramen"): _zet_yara()
	if r.is_af("noeraa"): r.grapjes["noerabord"] = _leest_zich_voor.bind("noerabord", "noeraa")

## Een tik op het ding brengt je er niet heen: je staat er al bij. Liep je erheen, dan zag je het niet meer. En gaat het deurtje open, dan sta je ernaast.
func _je_staat_er_al() -> void:
	var hier: Vector2 = (NAAST_DE_DEUR if r.is_af("daar") else VOOR_HET_DING)["speler"]
	for ding: String in ["dana", "punt", "huisbord", "huis", "luiken", "deurtje", "yarabord"]: r.wereld.sta_bij(ding, Platen.van_plek(r.wereld.plek, hier))

## Het kind komt hier terug in het spel, en het doek is nog dicht: jij en Stip staan waar jullie stonden, en het beeld is al bij wat er gevraagd werd. (Wie uit de tuin komt ziet het hele huis.)
func _terug_in_het_spel() -> void:
	var staan: Dictionary = NAAST_DE_KOFFER if r.is_af("koffer") else NAAST_DE_DEUR if r.is_af("billen") else VOOR_HET_DING
	_staan = staan
	for id: String in staan: r.wereld.dier(id).zet_neer(Platen.van_plek(r.wereld.plek, staan[id]))
	for q: Array in [["klimop", "fluistert", BIJ_ZIJN_BORD], ["billen", "plop", BIJ_HET_DEURTJE], ["plop", "koffer", BIJ_DE_KOFFER], ["ramen", "naam", BIJ_DE_RAMEN], ["noeraa", "yara", BIJ_DE_RAMEN]]:
		if not r.is_af(q[0]) or r.is_af(q[1]): continue
		_even_dichtbij(q[2])
		_meteen_dichtbij()

## Letters liggen altijd bovenop: pas als de klimop gevallen is hangen ze op de borden. Die van de paal slapen dit hele hoofdstukje door.
func _hang_borden() -> void:
	if r.is_af("fluistert"): r.opschrift("huis", "daar", "alles" if r.is_af("daar") else "zelf")      # tot het ding fluistert is zijn bord leeg: de tuinman gaf het water
	if r.is_af("noeraa"):
		r.opschrift("noera", "noeraa", "alles")
		r.opschrift("yara", "jaaraa", [2, 3])
	r.opschrift("wegwijzer", "jad", "zelf")
	r.opschrift("brievenbus", "baried", "zelf")

# ------------------------------------------------------------------ van dichtbij

func _let_op_het_beeld() -> void:
	if _let_op == r.wereld: return
	_let_op = r.wereld
	_dicht_op = []
	_staan = {}
	r.wereld.resized.connect(func() -> void: _leg_beeld.call_deferred())      # het toestel draait: dan past er iets anders in beeld

func _dichtbij(waar: Array) -> void:
	if not r.op_plek(): return
	var w := r.wereld
	var q: Array = waar[1 if w.ruim() else 0]
	_dicht_op = waar
	if q.is_empty(): return r.zoom("")
	var keer: float = q[0]
	var rijen: float = r.paneel.position.y / (w._f * keer)
	var op: float = ((q[2] - rijen) * keer + r._meer - w.omhoog(true)) / (keer * clampf(keer - 1.0, 0.0, 1.0))
	if w._zoom.z <= 1.0 or Hoofd.rust: return w.van_dichtbij(keer, q[1], op)
	var was: float = w._zoom_op                              # het beeld is al dichtbij: dan schuift het erheen, ook naar boven of beneden
	w.van_dichtbij(keer, q[1], was)
	w.create_tween().tween_method(func(d: float) -> void:
		w._zoom_op = d
		w._zet_camera(), was, op, 0.5).set_trans(Tween.TRANS_SINE)

## Zo vraagt er iemand iets. Tikt het kind niet meteen, dan gaat het beeld weer gewoon: het mag ook rondkijken.
const EVEN_S := 6.0
func _even_dichtbij(waar: Array) -> void:
	_dichtbij(waar)
	var w := r.wereld
	if not await r.tot(func() -> bool: return r.wachten.wacht_nu and r._spreekt == "", 15.0): return
	await r.pauze(EVEN_S)
	if r.op_plek() and w == r.wereld and is_same(_dicht_op, waar) and r.wachten.wacht_nu: _gewoon()

func _gewoon() -> void:
	_dicht_op = []
	r.zoom("")

## Voor er een bord komt: de plank van Stip zoekt een plek waar hij voor niemands ogen hangt, en dan moet het beeld helemaal stilstaan.
func _weer_gewoon() -> void:
	var w := r.wereld
	_gewoon()
	await r.tot(func() -> bool: return not _hier(w) or w._zoom.x == w._zoom.z, 1.5)

## Iemand fluistert, van dichtbij. Terwijl hij dat doet gaat het beeld vast weer gewoon.
const FLUISTERT_S := 1.3
func _fluister(woord: String, mond: String) -> void:
	if not r.op_plek(): return
	_straks_gewoon(r.wereld)
	await r.fluister(woord, mond)

func _straks_gewoon(w: Variant) -> void:
	await r.pauze(FLUISTERT_S)
	if _hier(w): _gewoon()

func _leg_beeld() -> void: if not _dicht_op.is_empty() and r.op_plek(): _dichtbij(_dicht_op)

## Het doek is nog dicht: dan hoeft het beeld er niet naartoe te gaan.
func _meteen_dichtbij() -> void:
	r.wereld._zoom.x = r.wereld._zoom.z
	r.wereld._zet_camera()

# ------------------------------------------------------------------ kleine dingen

func _wie(id: String) -> Node2D: return r.wereld.dier(id) if r.op_plek() else null
func _punt_van(p: Array) -> Vector2: return Vector2(p[0], p[1])

## Is het kind nog op deze plek? Het kan intussen weggelopen zijn. (Zonder soort erbij: wat weg is heeft er geen meer.)
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w and r.reis.plek == str(w.plek["id"])

## Speelde dit stuk net nog? Anders komt het kind hier terug in het spel.
func _net(stuk: String) -> bool: return stuk in r.stappen

## Hoeveel letters van dit bord er al staan: elke letter is bewaard, en wie wegging gaat daar verder.
func _al(woord: String) -> int:
	var al := 0
	while r.is_af("%s_%d" % [woord, al]): al += 1
	return al

## Jij en Stip gaan hier staan (kunstpixels), met hun neus naar ons.
func _ga_staan(waar: Dictionary) -> void:
	if not r.op_plek(): return
	_staan = waar
	r.wereld._nieuw("")                                      # anders loopt Stip nog achter jou aan, en staat ze straks toch ergens anders
	for id: String in waar: _ga(id, waar[id])

## Tikt het kind ergens terwijl er iemand praat, dan loopt het konijn erheen, met Stip erachteraan. Bij de volgende zin komen ze terug: anders staan ze voor wie er iets doet.
func _blijf_staan() -> void:
	if r.op_plek() and _staan.keys().any(func(id: String) -> bool: return _wie(id) != null and not _wie(id).loopt() and _wie(id).voet().distance_to(_staan[id]) > 12.0): _ga_staan(_staan)

func _ga(id: String, waar: Vector2) -> void:
	var w := r.wereld
	var n := _wie(id)
	if n == null: return
	if n.voet().distance_to(waar) > 2.0 and not await w.loop(id, Platen.van_plek(w.plek, waar)): return
	if _hier(w) and is_instance_valid(n): n.draai(0 if waar.x < 135.0 else 3)

## Waar je iemand ziet, in kunstpixels. Yara zit straks in haar raam.
func _waar(wie: String) -> Vector2:
	if wie == "yara" and is_instance_valid(yara): return yara.position - Vector2(0, 12)
	var n := _wie("maatje" if wie == "stip" else wie)
	return n.voet() if n != null else Vector2.INF

## Praten, en iedereen kijkt naar wie er praat.
func _zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		await r.tot(r._vrij)
		if r.gestopt: return
		var wie := str(Zinnen.van(id).get("wie", ""))
		_blijf_staan()
		_kijk(_waar(wie), "maatje" if wie == "stip" else wie)
		await r.zeg(id)

## Iedereen die niets doet kijkt hierheen, behalve wie er praat: die kijkt naar jou.
func _kijk(px: Vector2, behalve := "") -> void:
	if not r.op_plek() or not px.is_finite(): return
	for id: String in r.wereld.dieren():
		var n := _wie(id)
		if n.loopt() or n.houding != "": continue
		if id != behalve: n.kijk_naar(px, true)
		elif id == "maatje": n.draai(0)

## Hij zegt dit, en doet er zolang iets bij: hij wijst, of kijkt sip. Een doe() zou ophouden zodra hij begint te praten.
func _zegt_zo(wie: String, zo: String, zin: String, kijkt := -1) -> void:
	await r.tot(r._vrij)
	var n := _wie(wie)
	if n != null:
		if kijkt >= 0: n.draai(kijkt)
		n.houding = zo
	await _zeg(zin)
	if is_instance_valid(n) and n.houding == zo: n.houding = ""

func _juich(ms := 900) -> void:
	if r.op_plek(): for n: Node2D in r.wereld.dieren().values(): if n.houding == "" and not n.loopt(): n.doe("juich", ms)

func _schrikt(ms := 700) -> void:
	if r.op_plek(): for id: String in ["speler", "maatje", "noera"]: if _wie(id) != null and not _wie(id).loopt(): _wie(id).doe("schrik", ms)

## Een bord dat licht geeft leest zichzelf voor, zo vaak als het kind wil.
func _leest_zich_voor(ding: String, woord: String) -> void:
	await r.lees_bord(woord)
	if not r.gestopt: r._zei_bij.erase(ding)

## De letters op de paal slapen nog: ze brommen.
func _bromt(ding: String, bord: String) -> void:
	r._zei_bij.erase(ding)
	r.hoor("brom")
	if r.op_plek() and is_instance_valid(r._opschriften.get(bord)): r._opschriften[bord].brom()

## Op het lege stokje mag het kind een letter laten groeien, zo vaak als het wil. Alleen als het verhaal wacht: anders ligt er een tekenvlak over wat er net gebeurt.
func _nog_een_plant() -> void:
	r._zei_bij.erase("stok_los")
	if r.wachten.wacht_nu: await r.groei_vrij("los")

## Een tik op de moerbeiboom: plop, een bes in je mond, en je tong is paars. Zo vaak als het kind wil.
func _bes() -> void:
	r._zei_bij.erase("moerbeiboom")
	if _eet or r.bezig() or not r.wachten.wacht_nu: return
	_eet = true
	var w := r.wereld
	w._nieuw("")
	await _ga("speler", BIJ_DE_BOOM)
	if _hier(w): await _vang_een_bes(w)
	_eet = false

func _vang_een_bes(w: Scherm) -> void:
	var n := _wie("speler")
	n.draai(3)
	n.houding = "blij"                                       # zijn mond is open
	r.hoor("plop")
	var mond: Vector2 = n.voet() + Tong.HIER
	if not Hoofd.rust:
		var bes := Sprite2D.new()
		bes.texture = Platen.plaat("spul", "bes").tex
		bes.scale = Vector2(0.5, 0.5)
		bes.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bes.z_index = n.z_index + 2
		bes.position = BES_VALT[0]
		w.toneel().add_child(bes)
		var t := bes.create_tween()
		t.tween_method(func(q: float) -> void: bes.position = Vector2(lerpf(BES_VALT[0].x, mond.x, q), lerpf(BES_VALT[0].y, mond.y, q * q)).round(), 0.0, 1.0, BES_VALT[1])
		await r.tot(func() -> bool: return not t.is_running(), 1.5)
		if is_instance_valid(bes): bes.queue_free()
	if not _hier(w) or not is_instance_valid(n): return
	r.hoor("hap")
	n.houding = ""
	n.doe("hap", 700)
	await r.pauze(0.75)
	if not _hier(w) or not is_instance_valid(n) or n.loopt(): return
	n.draai(3)
	n.doe("blij", 1500)
	w.toneel().add_child(Tong.maak(n))

# ------------------------------------------------------------------ 1. wat er al is

func _wakker() -> void:
	_snurkt()
	await r.pauze(2.1)                                       # een hele snurk lang, met zijn bel
	_gewoon()
	await r.pauze(0.3)
	await r.zeg(["nu_slaapt_iedereen", "roep_je_planten_wakker"])
	_onthoudt_elke_plant()
	await r.wek(PLANTEN.filter(_slaapt))
	r.wakker("plant_los")                                    # had het kind er nog een laten groeien, dan wordt die vanzelf mee wakker
	r.grapjes["stok_los"] = _nog_een_plant
	await _schrikt_wakker()

func _slaapt(l: String) -> bool: return r.borden().any(func(o: Opschrift) -> bool: return o is LetterPlant and o.letters[0] == l and not o.is_wakker(0))

## Wie nu weggaat roept straks alleen de planten die nog slapen.
func _onthoudt_elke_plant() -> void:
	while r.op_plek() and r._stap == "wakker":
		for l in PLANTEN: if not _slaapt(l) and not r.is_af("plant_" + l): r.af("plant_" + l)
		await r.get_tree().process_frame

## Je hoort hem de hele tijd, als er niemand praat en het kind niet aan de beurt is.
func _snurkt() -> void:
	while r.op_plek() and is_instance_valid(slaper) and slaper.naam == "tuinman/kruiwagen":
		if r._spreekt == "" and not r._wacht["soort"] in ["roep", "zelf"]: r.hoor("snurk", -5.0 if r.wereld._zoom.z == 1.0 else 1.0)      # van dichtbij hoor je hem goed
		await r.pauze(3.4)

## Het kind port hem: plop, daar gaat zijn bel. En hij snurkt gewoon door.
func _port_hem(ding: String) -> void:
	if ding != "kruiwagen" or not is_instance_valid(bel): return
	bel.springt()
	r.hoor("plop")
	await r.pauze(0.45)
	if is_instance_valid(bel) and r._spreekt == "" and not r._wacht["soort"] in ["roep", "zelf"]: r.hoor("snurk", -5.0)

## Zoveel geroep: hij schiet overeind, en springt uit zijn kruiwagen.
func _schrikt_wakker() -> void:
	if r.gestopt: return
	var uit := _punt_van(r.kade["kruiwagen"]["wie"])
	_dichtbij(HIJ_SCHRIKT)
	if is_instance_valid(slaper):
		await r.pauze(0.45)                                  # hij snurkt nog. En dan
		if is_instance_valid(slaper): slaper.wissel("tuinman/kruiwagen#schrik")
		r.hoor("plop")                                       # daar gaat zijn bel
		r.hoor("boing")
		_kijk(uit - Vector2(0, 10))
		await r.pauze(0.9)
		if is_instance_valid(slaper): slaper.queue_free()
	slaper = null
	if r.gestopt: return
	await r.springt("tuinman", uit, "tuinman_kruiwagen")
	r.hoor("plof", -6.0)
	await r.pauze(0.35)                                      # eerst het geluidje, dan de zin: onder een stem hoor je het niet
	if r.gestopt: return
	_kijk(_waar("tuinman"), "tuinman")
	await r.groet("tuinman", "man_antoem")                   # nog half in slaap vraagt hij hetzelfde als toen jullie voor zijn deur stonden
	await _zeg("tuinman_ik_sliep_niet")
	_gewoon()

# ------------------------------------------------------------------ 2. kom eens

func _roepen() -> void:
	await r.pauze(0.4)
	if r.gestopt: return
	_even_dichtbij(BIJ_HET_PAADJE)
	await r.pauze(0.35)
	if r.gestopt: return
	var muur: Vector2 = r.wereld.vlak_van("klimop").get_center()
	r.wereld._schok(r.wereld.ding("klimop"))
	r.wereld.deeltjes().strooi("blad", muur, 6, 16.0)
	r.hoor("blaadjes")
	_kijk(muur)
	await r.pauze(0.6)
	await r.groet("zusjes", "hajjaa")
	await r.zeg("noera_hier_staat_iets")
	r.open("tuinhuis")

# ------------------------------------------------------------------ 3. wat is het?

func _ding() -> void:
	_sjokt_mee()
	await r.pauze(0.8)
	_dichtbij(VOOR_HET_DING_STAAN)
	await _zegt_zo("noera", "wijs", "noera_een_berg", 0)
	await _zeg("yara_een_boot_op_zijn_kop")
	await r.tot(func() -> bool: return _wie("tuinman") != null and not _wie("tuinman").loopt(), 5.0)
	await _zeg("tuinman_grote_bloempot")
	if r.gestopt: return
	_gewoon()
	_dana_lokt()
	await r.pauze(1.4)
	_kijk(IN_ZEE)
	await r.zeg("er_springt_iets_uit_zee")

const IN_ZEE := Vector2(112, 150)
var _gevonden := false                 ## het kind tikte op haar
var _zij_lokt: Scherm                  ## op deze plek springt ze nu, tot het kind haar vindt

## Plons! En een paar tellen later weer, elke keer een beetje hoger, tot het kind erop tikt.
func _dana_lokt() -> void:
	var w := r.wereld
	if _zij_lokt == w or not r.op_plek(): return
	_zij_lokt = w
	_gevonden = false
	r.beeld("dana", "dana#weg")
	r.geen_grapje("dana")                                    # die tik is voor het verhaal: dan springt ze zoals het verhaal het wil
	var hoog := 0.0
	while _hier(w) and not _gevonden:
		if r._spreekt == "" or hoog == 0.0:
			await Dana.springt(r, hoog)
			hoog = minf(hoog + 2.0, 8.0)
		await r.pauze(LOKT_S)
	if _zij_lokt == w: _zij_lokt = null

## De tuinman komt achter jullie aan het paadje uit.
func _sjokt_mee() -> void:
	r.zet("tuinman", "tuinhuis/tuin")
	var n := _wie("tuinman")
	if n == null: return
	if not Hoofd.rust: n.zet_neer(r.wereld.buiten("tuin"))
	await r.pauze(0.5)
	await r.loopt("tuinman", "tuinman_huis")

# ------------------------------------------------------------------ 4 en 5. Daal

func _punt() -> void:
	_gevonden = true
	_dichtbij(BIJ_DANA)
	_kijk(IN_ZEE)
	await _dana_hangt()
	await r.zeg("dat_is_dana")
	_blijf_staan()
	await r.verschijn(DAAL, "dana")
	await _dana_valt()
	await _zeg(["hij_heet_daal", "hij_zegt_d", "roep_zijn_naam"])
	await r.nazeggen(DAAL)
	r.stap("daal_gieten")
	await r.naar_het_vlak()
	_gewoon()
	if (await r.schrijf(DAAL, "los", "gleuf", ["van_neus_over_rug", "plat_tot_haar_staart"])).is_empty(): return
	await r.pauze(0.4)
	await r.thuis(DAAL)
	await r.pauze(r.STER_S)                                  # anders valt zijn d weg onder het sterretje van zijn speldje
	r.eigen_geluid(DAAL)
	await r.zeg("daal_is_thuis")
	if not r.op_plek(): return
	r.wereld.gegevens.get("zinnen", {}).erase("dana")        # nu doet de zee het
	Dana.is_er(r)

## Daar komt ze weer, groot deze keer: haar neus, haar rug, en dan blijft ze even hangen. Kek kek!
func _dana_hangt() -> void:
	var w := r.wereld
	if not _hier(w): return
	var d: Dictionary = w.ding("dana")
	await r.tot(func() -> bool: return not _hier(w) or not d["bezig"], 2.0)      # eerst de sprong van net af
	await r.pauze(0.45)
	if not _hier(w): return
	r.hoor("plons")
	for beeld: String in (["plons", "kop", "half", "hangt"] if not Hoofd.rust else ["hangt"]):
		if not _hier(w): return
		r.beeld("dana", "dana#" + beeld)
		await r.pauze(0.1)
	if not _hier(w): return
	w.deeltjes().strooi("druppel", IN_ZEE + Vector2(0, 10), 8, 20.0)
	r.hoor("dolfijn_kek")
	await r.pauze(0.7)

## De letter is los, en zij valt terug in het water.
func _dana_valt() -> void:
	var w := r.wereld
	if not _hier(w): return
	r.hoor("plons_groot")
	for beeld: String in (["half", "kop", "plons"] if not Hoofd.rust else []):
		if not _hier(w): return
		r.beeld("dana", "dana#" + beeld)
		await r.pauze(0.1 if beeld != "plons" else 0.35)
	if not _hier(w): return
	r.beeld("dana", "dana#weg")
	w.deeltjes().strooi("druppel", IN_ZEE + Vector2(0, 12), 10, 20.0)
	await r.pauze(0.3)

## Nu is hij goud, en hij zweeft nog eens boven zee. Roept het kind hem, dan springt hij net als Dana: met een boog over iedereen heen, boven op het ding. Daar gaat de klimop.
func _klimop() -> void:
	_ga_staan(VOOR_HET_DING)
	_dichtbij(BIJ_DANA)
	await r.verschijn(DAAL, "dana", true)
	await _zeg("roep_zijn_naam")
	await r.meeroepen(DAAL)
	await _daal_springt()
	await _klimop_valt()
	await _zeg("tuinman_bloempot_met_ramen")
	await r.pauze(0.3)
	_even_dichtbij(BIJ_ZIJN_BORD)
	await _zegt_zo("tuinman", "wijs", "tuinman_zijn_bord_water", 3)
	await _zeg("het_ding_weet_het")

func _daal_springt() -> void:
	var f := r.figuur
	if r.gestopt or f == null or not is_instance_valid(f): return
	var nok := _punt_van(r.kade["dana"]["nok"]) - Vector2(0.0, f.vlak().size.y * f.scale.y * 0.5)      # zijn voet op de nok
	if Hoofd.rust:
		f.position = nok
		return
	_dichtbij(DE_SPRONG)
	var van := f.position
	r.hoor("zwiep")
	var t := f.create_tween()
	t.tween_method(func(q: float) -> void:
		f.position = van.lerp(nok, q) - Vector2(0.0, sin(q * PI) * 34.0)
		f.rotation = sin(q * PI) * 0.35, 0.0, 1.0, 0.8)
	await r.tot(func() -> bool: return not t.is_running(), 1.4)
	if r.gestopt or not is_instance_valid(f): return
	f.position = nok
	f.rotation = 0.0
	f.doe("stuiter")
	r.hoor("plof")
	r.wereld.beef(Vector2(0, 1.0), 0.3)
	r.wereld._schok(r.wereld.ding("klimop"))
	_bladeren(178.0, 3)
	await r.pauze(0.45)

## Hij zakt met de klimop mee, het beeld uit.
func _daal_zakt_mee() -> void:
	var f := r.figuur
	if Hoofd.rust or f == null or not is_instance_valid(f): return r.weg_met_figuur()
	var v := f.create_tween().set_parallel()
	v.tween_property(f, "position:y", f.position.y + 60.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	v.tween_property(f, "modulate:a", 0.0, 0.25).set_delay(0.35)

## Eerst trilt het hele ding, en iedereen kijkt. Dan zakt de klimop, en ploft neer als je dat ook hoort: ruim een tel nadat het geluid begon.
func _klimop_valt() -> void:
	if r.gestopt: return
	var w := r.wereld
	_dichtbij(VOOR_HET_DING_STAAN)
	_kijk(w.vlak_van("huis").get_center())
	await r.pauze(0.25)
	r.hoor("klimop_valt")
	for beeld: Array in [["ritselt", 178.0, 0.12], ["dicht", 0.0, 0.1], ["ritselt", 178.0, 0.12], ["dicht", 0.0, 0.1], ["valt0", 196.0, 0.29], ["valt1", 224.0, 0.29], ["valt2", 252.0, 0.29]]:
		if not _hier(w): return
		if beeld[0] == "valt0":
			r.toon_ding("punt", false)                         # het huis heeft diezelfde nok
			_daal_zakt_mee()
		r.beeld("klimop", "klimop#" + beeld[0])
		if beeld[0] == "ritselt": w.beef(Vector2(0.7, 0.0), 0.2)
		if beeld[1] > 0.0: _bladeren(beeld[1], 3)
		await r.pauze(beeld[2])
	r.toon_ding("klimop", false)
	r.toon_ding("punt", false)
	r.weg_met_figuur()
	if not _hier(w): return
	r.hoor("plof", -4.0)
	w.beef(Vector2(0, 1.2), 0.3)
	for x in range(54, 236, 30): w.deeltjes().strooi("stof", Vector2(x, 290), 4, 14.0)
	_bladeren(284.0, 4)
	r.paneel.hup("speld/" + DAAL)
	_leg_het_huis_klaar()
	await r.pauze(0.35)
	_juich()
	await r.pauze(1.0)

func _bladeren(hoog: float, hoeveel: int) -> void: for x in 5: r.wereld.deeltjes().strooi("blad", Vector2(34 + x * 48, hoog), hoeveel, 20.0)

## Wat er onder de klimop vandaan kwam doet het nu.
func _leg_het_huis_klaar() -> void:
	r.reis.klaar.append("klimop")                            # het is al zo; de taak zelf is zo ook af
	_tuinhuis()
	for wie: String in ["noera", "yara"]: r.praten.laatste.erase(wie)      # nu ze zien wat het is vraagt niemand meer of het een berg is

# ------------------------------------------------------------------ 6. het bord van het huis

func _fluistert() -> void:
	r.opschrift("huis", "daar", "zelf")                      # het weet weer wie er op zijn bord hoorden
	await r.pauze(0.45)                                      # eerst het kloppen van jouw tik: het fluistert maar zacht
	await _fluister("daar", MOND)
	for d: String in ["huis", "huisbord", "luiken"]: r.praten.fluisteraars[d] = "daar:" + MOND

func _daar() -> void:
	if not _net("fluistert"): await _fluister("daar", MOND)
	await _weer_gewoon()
	if not await r.schrijf_bord("daar", {"hulp": ["pijlen", "hoofd", "hoofd"], "streepje": "hoofd", "zinnen": [[], [], ["raa_zakt_daal_niet"]], "al": _al("daar"), "kijkers": ["schrik", "op", "juich"],
		"na": func(i: int) -> void: r.af("daar_%d" % i)}): return
	await r.zeg("drie_letters_geen_hand")
	r.stap("daar_lezen")
	await r.zeg("nu_jij")                                    # anders denkt r.lees dat iemand het al vroeg
	if await r.lees("daar", false) == "": return
	if r.bord != null and is_instance_valid(r.bord): r.bord.toon_plaatje("huis")      # dat blijft hangen tot Stip zegt wat het is
	_stip_opzij()
	_kijkt_rond()
	await r.zeg(["tuinman_daar_waar_dan", "niet_daar_een_huis"])
	if r.gestopt: return
	r.sluit_bord()
	r.praten.fluisteraars.clear()
	r.wakker("huis")
	r.beeld("huisbord", "huisbord#licht")
	r.grapjes["huisbord"] = _leest_zich_voor.bind("huisbord", "daar")
	r.hoor("lantaarn")
	await r.pauze(0.7)

## Na het lezen staat Stip op haar plank onder het woord. Zit ze daar voor iemands ogen, dan hupt ze opzij: nu praat er een ander.
func _stip_opzij() -> void:
	if not is_instance_valid(r.stip): return
	var x := r._plek_op_de_plank(r.stip.position.x, r.VER_OPZIJ, r._ogen_op_het_scherm())
	if x != INF and absf(x - r.stip.position.x) > 1.0: r.stip.hup_naar(x)

## Daar? Waar dan? Hij kijkt om zich heen, naar alle kanten.
func _kijkt_rond() -> void:
	for naar: int in [0, 1, 2, 3, 0, 3]:
		if _wie("tuinman") == null: return
		_wie("tuinman").draai(naar)
		await r.pauze(0.3)

# ------------------------------------------------------------------ 7. te klein

## Het deurtje gaat open, en de luiken ook. De tuinman wil naar binnen.
func _billen() -> void:
	_je_staat_er_al()
	_dichtbij(VOOR_HET_DING_STAAN)
	_ga_staan(NAAST_DE_DEUR)
	r.loopt("zusjes", "opzij")
	r.hoor("deur")
	r.beeld("deurtje", "deurtje#open")
	r.grapje("huis")                                         # en uit de schoorsteen komt een wolkje
	await r.pauze(0.5)
	r.hoor("luik_open")
	r.beeld("luiken", "luiken#open")
	await r.pauze(0.3)
	_loopt_met_hem_mee()
	await r.loopt("tuinman", "tuinman_deur")
	if r.gestopt: return
	r.weg("tuinman")
	_hang_billen()
	r.hoor("plof")
	r.wereld.beef(Vector2(0, 0.8), 0.25)
	r.wereld.deeltjes().strooi("stof", _punt_van(r.kade["deurtje"]["wie"]), 6, 16.0)
	_kijk(_punt_van(r.kade["deurtje"]["wie"]) - Vector2(0, 16))
	await r.pauze(0.7)
	r.hoor("giechel")
	r.houding("zusjes", "blij")
	await r.pauze(0.6)
	_blijf_staan()
	await r.zeg("tuinman_ik_zit_vast")
	r.houding("zusjes", "")
	await _zeg("trek_hem_los")

## Pas als hij bij het deurtje is gaat het beeld erheen: anders loopt hij van buiten beeld binnen.
func _loopt_met_hem_mee() -> void:
	var w := r.wereld
	await r.pauze(1.0)
	if _hier(w): _even_dichtbij(BIJ_HET_DEURTJE)

func _hang_billen() -> void:
	billen = Kijkgat.los(r.wereld, "tuinman/billen#0", r.kade["deurtje"]["wie"])
	for wie: String in ["noera", "yara"]: r.praten.laatste[wie] = "groet:zusjes:hajjaa"      # tikt het kind op een van hen, dan moedigen ze je aan
	r.wereld.sta_bij("deurtje", Platen.van_plek(r.wereld.plek, NAAST_DE_DEUR["speler"]))
	_wiebelt()

## Hij zit vast, en wiebelt tot iemand hem lostrekt. Blijf jij of Stip ervoor staan (wie uit de tuin komt loopt daarheen), dan gaan jullie opzij: dit moet je zien.
func _wiebelt() -> void:
	var ze := billen
	while r.op_plek() and is_instance_valid(ze):
		for i in 4:
			if not is_instance_valid(ze): return
			ze.wissel("tuinman/billen#" + ["wiebel", "0"][i % 2])
			await r.pauze(0.16)
		await r.pauze(0.6)
		if not r.op_plek() or not is_instance_valid(ze): return
		if r.wachten.wacht_nu and _staat_ervoor(): _ga_staan(NAAST_DE_DEUR)

func _staat_ervoor() -> bool:
	var deur := _punt_van(r.kade["deurtje"]["wie"])
	return ["speler", "maatje"].any(func(id: String) -> bool: return _wie(id) != null and not _wie(id).loopt() and absf(_wie(id).voet().x - deur.x) < 30.0 and _wie(id).voet().y > deur.y)

## Je trekt, en plop: hij vliegt met een boog over iedereen heen.
func _plop() -> void:
	if not r.op_plek(): return
	if not is_instance_valid(billen): _hang_billen()
	_dichtbij(BIJ_HET_DEURTJE)
	_ga_staan(NAAST_DE_DEUR)
	var ik := _wie("speler")
	await r.tot(func() -> bool: return not is_instance_valid(ik) or not ik.loopt(), 2.0)
	if r.gestopt: return
	ik.draai(0)
	ik.houding = "wijs"                                      # hij heeft hem beet
	r.hoor("plop_los")                                       # eerst driekwart tel trekken, dan de plop
	for i in 3:
		for x: float in [-3.0, 0.0]:
			if is_instance_valid(ik): ik.offset_lucht = Vector2(x, 0.0)
			if is_instance_valid(billen): billen.wissel("tuinman/billen#" + ("wiebel" if x < 0.0 else "0"))
			await r.pauze(0.125)
	if r.gestopt: return
	var uit := _punt_van(r.kade["deurtje"]["wie"])
	billen.queue_free()
	billen = null
	_gewoon()                                                # hij vliegt over iedereen heen: dat wil je zien
	_valt_achterover(ik)
	r.wereld.deeltjes().strooi("ster", uit - Vector2(0, 14), 10, 16.0)
	await r.springt("tuinman", uit, "tuinman_opzij")
	r.hoor("plof")
	if r.gestopt: return
	r.wereld.beef(Vector2(0, 1.0), 0.3)
	r.wereld.deeltjes().strooi("stof", _waar("tuinman"), 8, 18.0)
	_wie("tuinman").draai(3)
	await r.pauze(0.5)
	_dichtbij(NA_DE_SPRONG)
	await _zeg(["tuinman_te_klein", "yara_mogen_wij_erin", "tuinman_jullie_passen"])
	_even_dichtbij(BIJ_DE_KOFFER)
	r.hoor("hoeven", -6.0)
	await r.loopt("yara", "yara_deur")                       # ze past er precies in
	r.loopt("tuinman", "tuinman_raam")
	r.houding("yara", "juich")
	await _zeg("noera_een_huis")
	r.houding("yara", "")
	await _zeg("noera_waar_is_onze_koffer")

## Hij schoot ineens los, en jij trok zo hard: een eindje achteruit, en plof, daar zit je.
func _valt_achterover(n: Node2D) -> void:
	n.houding = "schrik"
	var t := n.create_tween()
	t.tween_method(func(q: float) -> void: n.offset_lucht = Vector2(-8.0 * q, -sin(q * PI) * 10.0), 0.0, 1.0, 0.32)
	await r.tot(func() -> bool: return not t.is_running(), 1.0)
	if not is_instance_valid(n): return
	n.houding = "zit"
	if r.op_plek(): r.wereld.deeltjes().strooi("stof", n.voet() - Vector2(8, 0), 5, 10.0)
	await r.pauze(1.3)
	if not is_instance_valid(n): return
	if n.houding == "zit": n.houding = ""
	var op := n.create_tween()                               # en met een hupje staat hij er weer
	op.tween_method(func(q: float) -> void: n.offset_lucht = Vector2(-8.0 * (1.0 - q), -sin(q * PI) * 5.0), 0.0, 1.0, 0.22)

## Wacht Noera op haar koffer, dan hupt hij in je tas. Een kind dat niet kan lezen ziet zo waar hij is, en een tik daarop is ook goed.
func _koffer_hupt() -> void:
	var w := r.wereld
	while _hier(w) and not r.is_af("koffer"):
		if r.wachten.wacht_nu and "tas:koffer" in r.wachten.mogelijk() and r._spreekt == "": r.paneel.hup("tas/koffer")
		await r.pauze(1.8)

func _koffer() -> void:
	var w := r.wereld
	_ga("maatje", NAAST_DE_KOFFER["maatje"])                 # meteen: anders loopt ze eerst nog achter jou aan, en dan langs iedereen terug
	_dichtbij(BIJ_DE_KOFFER)
	await r.geef("koffer", "yara" if r.wachten._op == "yara" else "noera")
	_ga_staan(NAAST_DE_KOFFER)
	if not _hier(w): return
	r.hoor("plof", -4.0)
	r.beeld("koffer", "koffer")
	w.deeltjes().strooi("stof", w.ding("koffer")["px"], 6, 16.0)
	await r.groet("zusjes", "sjoekran")
	r.houding("yara", "jojo")
	r.hoor("jojo")
	await _zeg("yara_mijn_jojos")
	await r.pauze(0.5)
	r.hoor("jojo")
	await _zegt_zo("noera", "sip", "noera_geen_handdoek", 3)
	r.houding("yara", "")

# ------------------------------------------------------------------ 8. het bordje van Noera

## Yara rent naar binnen, en steekt haar kop uit een raam.
func _ramen() -> void:
	_ga_staan(NAAST_DE_KOFFER)
	r.hoor("hoeven", -4.0)
	var n := _wie("yara")
	if n != null:
		n.draai(1)
		n.create_tween().tween_property(n, "modulate:a", 0.0, 0.3).set_delay(0.15)
	await r.pauze(0.45)
	r.weg("yara")
	await r.pauze(0.45)
	if r.gestopt: return
	_even_dichtbij(BIJ_DE_RAMEN)
	await r.pauze(0.35)
	if r.gestopt: return
	r.hoor("plop")
	_zet_yara()
	r.wereld.deeltjes().strooi("ster", _waar("yara"), 6, 14.0)
	await r.pauze(0.3)
	await _zeg("yara_twee_ramen")
	_kijk(r.wereld.vlak_van("noerabord").get_center() if r.op_plek() else Vector2.INF)
	await r.pauze(0.3)
	await _zeg("noera_mag_mijn_naam")

func _zet_yara() -> void:
	yara = Kijkgat.los(r.wereld, "yara/raam#0", r.kade["ramen"]["yara"])
	r.wereld.sta_bij("yarabord", Platen.van_plek(r.wereld.plek, NAAST_DE_KOFFER["speler"]))      # je staat er al
	var haar := yara
	r.laat_praten("yara", func(ja: bool) -> void: if is_instance_valid(haar): haar.wissel("yara/raam_praat" if ja else "yara/raam#0"))
	r.grapjes["deurtje"] = _klop_klop
	var w := r.wereld                                        # een tik op Yara telt voor haar bordje: het hangt vlak boven haar kop. Het blad met plekken zelf blijft zoals het is
	w.plek = w.plek.merged({"grapjes": w.plek["grapjes"].map(func(g: Dictionary) -> Dictionary: return g.merged({"vlak": YARA_EN_HAAR_BORD}, true) if g["id"] == "yarabord" else g)}, true)
	if not r.praten.laatste.has("yara"): r.praten.laatste["yara"] = "yara_twee_ramen"      # wie terugkomt in het spel hoort haar ook
	r.grapjes["yarabord"] = func() -> void:
		r._zei_bij.erase("yarabord")
		r.praten.getikt("yara")

## Klop, klop. Wie is daar? Daar!
func _klop_klop() -> void:
	r._zei_bij.erase("deurtje")
	if r.bezig() or not r.wachten.wacht_nu: return
	var w := r.wereld
	await r.pauze(0.8)                                       # eerst het kloppen
	if not _hier(w) or not r.wachten.wacht_nu: return
	r.tussendoor(["yara_wie_is_daar"])
	await r.tot(func() -> bool: return r._spreekt == "yara_wie_is_daar" or not r.wachten.wacht_nu, 2.0)
	await r.tot(func() -> bool: return r._spreekt == "" or not r.wachten.wacht_nu, 5.0)
	if not _hier(w) or not r.wachten.wacht_nu: return
	r.praten._wip("huisbord")
	r.klank("woord_daar", true)

func _naam() -> void:
	_ga_staan(NAAST_DE_KOFFER)                               # anders blijft Stip achter de tuinman staan
	await _fluister("noeraa", "noera")

func _noeraa() -> void:
	if not _net("naam"): await _fluister("noeraa", "noera")
	await _weer_gewoon()
	if not await r.schrijf_bord("noeraa", {"wie": ["kind", "kind", "tas", "tas"], "hulp": "hoofd", "streepje": "hoofd", "zinnen": [[], [], ["waaw_heeft_een_kop"], []], "al": _al("noeraa"), "kijkers": ["op", "schrik", "", "juich"],
		"na": func(i: int) -> void: r.af("noeraa_%d" % i)}): return
	r.opschrift("yara", "jaaraa", [])                        # en op dat van Yara ook: daar zie je ze landen, onder het grote bord
	r.wek_op("yara", [2, 3])
	await r.zeg("noera_raa_allebei")
	r.stap("noeraa_lezen")
	await r.zeg("nu_jij")
	if await r.lees("noeraa", false) == "": return
	_stip_opzij()
	await r.groet("noera", "anaa_noeraa")
	if r.gestopt: return
	r.sluit_bord()
	r.praten.fluisteraars.clear()
	r.opschrift("noera", "noeraa", [])
	r.wakker("noera")
	r.beeld("noerabord", "noerabord#licht")
	r.grapjes["noerabord"] = _leest_zich_voor.bind("noerabord", "noeraa")
	r.hoor("lantaarn")
	await r.pauze(0.5)
	_ga_staan(NAAST_DE_KOFFER)
	_even_dichtbij(BIJ_DE_RAMEN)
	await r.pauze(0.4)
	await _zeg("yara_en_mijn_naam")

# ------------------------------------------------------------------ 9 en 10. en mijn naam?

func _en_mijn_naam() -> void:
	if not r.op_plek(): return
	_ga_staan(NAAST_DE_KOFFER)
	_dichtbij(BIJ_DE_RAMEN)
	_kijk(r.wereld.vlak_van("yarabord").get_center())
	_bromt("yarabord", "yara")                               # vooraan staat een donker tandje, en het bromt
	await r.pauze(0.7)
	await _zeg("jouw_eerste_letter_slaapt")

## Nu heeft het huis een naam. En wat een naam heeft krijgt water: eerst een straaltje op zijn bord. Stip roept, hij kijkt om, en dan gooit hij de hele gieter leeg.
func _nat() -> void:
	if r.gestopt: return
	_ga_staan(NAAST_DE_KOFFER)
	_dichtbij(BIJ_DE_GIETER)
	r.hoor("tas_in", -4.0)
	r.zet("tuinman", "", {"plaat": "tuinman@gieter"})
	await r.loopt("tuinman", "tuinman_giet")
	if r.gestopt: return
	var bord := _punt_van(r.kade["borden"]["huis"]["midden"])
	_kijk(bord)
	await _zeg("tuinman_huis_heeft_een_naam")
	var n := _wie("tuinman")
	if n == null: return
	n.draai(2)
	n.houding = "giet"
	r.hoor("gieten")
	_giet_op(bord)
	await r.pauze(0.35)
	_schrikt(1200)
	await r.zeg("nee_niet_het_huis")
	if r.gestopt or not is_instance_valid(n): return
	n.houding = ""
	n.draai(3)                                               # hij kijkt om: zei daar iemand iets?
	_gewoon()
	await r.pauze(0.75)                                      # even is het stil, en dan
	if r.gestopt or not is_instance_valid(n): return
	n.draai(2)
	n.houding = "giet"
	if is_instance_valid(yara): yara.hide()                  # zij ziet het aankomen, en duikt weg
	await _gooit_leeg(n.voet() + TUIT)
	if r.gestopt: return
	r.hoor("splasj", 5.0)
	r.beeld("huis", "huis#nat")
	r.wereld.beef(Vector2(0, 1.0), 0.3)
	_loopt_langs_de_muur()
	r.nat_scherm(3.8)
	for wie: String in ["noera", "speler", "maatje", "tuinman"]: r.druipt(wie, 3.4)
	r.houding("tuinman", "giet_leeg")
	_schrikt(600)
	await r.pauze(0.75)
	r.houding("tuinman", "")
	if is_instance_valid(n): n.draai(3)
	if is_instance_valid(yara): yara.show()
	r.hoor("giechel")
	if _wie("noera") != null: _wie("noera").doe("schud", 1200)      # en daar vliegt het er weer af
	await r.pauze(0.5)
	await _zeg("tuinman_nu_groeit_het")
	if r.gestopt: return
	r.grapje("huis")                                         # en uit de schoorsteen: plop, nat
	await r.pauze(1.0)

## Het water komt over de dakrand, en loopt langs de muur naar beneden.
func _loopt_langs_de_muur() -> void:
	var w := r.wereld
	for hoog: int in [214, 232, 252, 276]:
		if not _hier(w): return
		for x: int in DAKGOOT: w.deeltjes().strooi("druppel", Vector2(x, hoog), 4, 11.0)
		await r.pauze(0.09)

const TUIT := Vector2(-48, -18)        ## van zijn gieter, vanaf zijn voet
const DAKGOOT := [60, 82, 104, 126, 148, 170, 192, 214, 232]
const DRUPPELS := [7, 11, 8, 12, 9]    ## zo groot
## Alles in een keer: een dikke straal en een heleboel grote druppels, met een boog over het hele dak. Klaar als de eerste er is.
func _gooit_leeg(van: Vector2) -> void:
	r.hoor("zwiep")
	if Hoofd.rust: return
	for x: int in [84, 146, 208]: Druppels.boog(r.wereld, van, Vector2(x, 214), 0.75)
	for i in DAKGOOT.size():
		var d := Sprite2D.new()
		d.texture = Druppels._op_glas(DRUPPELS[i % DRUPPELS.size()])
		d.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		d.z_index = 3500
		d.position = van
		d.hide()
		r.wereld.toneel().add_child(d)
		var naar := Vector2(DAKGOOT[i], 214 + (i % 3) * 4)
		var top := Vector2(lerpf(van.x, naar.x, 0.5), 96.0 + (i % 4) * 9.0)      # hier trekt de boog naartoe
		var t := d.create_tween()
		t.tween_interval(0.02 * ((i * 4) % 9))
		t.tween_callback(d.show)
		t.tween_method(func(q: float) -> void: d.position = van.lerp(top, q).lerp(top.lerp(naar, q), q).round(), 0.0, 1.0, 0.6)
		t.tween_callback(d.queue_free)
	await r.pauze(0.62)

## Uit de tuit van zijn gieter: eerst op het bord, en dan ook ernaast.
func _giet_op(bord: Vector2) -> void:
	for opzij: float in [0.0, 0.0, 16.0, -10.0, 26.0]:
		var n := _wie("tuinman")
		if n == null or n.houding != "giet": return
		Druppels.boog(r.wereld, n.voet() + TUIT, bord + Vector2(opzij, 0.0), 1.1)
		await r.pauze(0.3)

# ------------------------------------------------------------------ kleine dingen die bewegen

## De bel aan de neus van wie er snurkt: hij groeit, wordt weer klein, en springt als hij wakker schrikt. (Lichtblauw en met een rand: hij mag niet op een lichtje lijken.)
class Snurkbel extends Node2D:
	const NEUS := Vector2(0, -6)       ## vanaf het punt van tuinman/kruiwagen, in kunstpixels
	const RAND := Color("6d9fc0")
	const VOL := Color(0.86, 0.95, 1.0, 0.62)
	var wie: Kijkgat.Stuk
	var _t := 0.0
	var _r := 1
	static func maak(wie_: Kijkgat.Stuk) -> Snurkbel:
		var s := Snurkbel.new()
		s.wie = wie_
		s.z_index = wie_.z_index + 1
		return s
	func springt() -> void: _t = -0.5                        # een halve tel zonder
	func _process(delta: float) -> void:
		if not is_instance_valid(wie) or wie.naam != "tuinman/kruiwagen": return queue_free()
		_t += delta
		visible = _t >= 0.0
		var q := fposmod(_t, 1.8) / 1.8                      # net zo lang als hij op en neer gaat (Kijkgat.Stuk)
		_r = roundi(lerpf(1.0, 7.0, sin(clampf(q / 0.6, 0.0, 1.0) * PI * 0.5) if q < 0.6 else cos((q - 0.6) / 0.4 * PI * 0.5)))
		position = (wie.position + NEUS + Vector2(_r, -_r)).round()
		queue_redraw()
	func _draw() -> void:
		for y in range(-_r, _r + 1): for x in range(-_r, _r + 1):
			var ver := Vector2(x, y).length()
			if ver > _r + 0.3: continue
			draw_rect(Rect2(x, y, 1, 1), RAND if ver > _r - 0.8 else VOL)
		if _r > 2: draw_rect(Rect2(-_r * 0.5, -_r * 0.5, 1 + _r / 4, 1 + _r / 4).abs(), Color.WHITE)

## Een paarse tong, even. Hij hoort bij het konijn dat lacht, met zijn neus naar links: `blij` wipt, en dan wipt hij mee.
class Tong extends Node2D:
	const DONKER := Color("5b2a86")
	const VOL := Color("9a4fc7")
	const HIER := Vector2(-17, -10)    ## vanaf zijn voet: onder zijn bovenlip, als zijn plaatje 48 hoog staat
	var n: Node2D
	var _t := 0.0
	static func maak(dier: Node2D) -> Tong:
		var t := Tong.new()
		t.n = dier
		t.z_index = dier.z_index + 1
		t._process(0.0)
		return t
	func _process(delta: float) -> void:
		_t += delta
		if _t > 1.5 or not is_instance_valid(n) or n.loopt(): return queue_free()
		position = (n.voet() + HIER + n.lijf().position + Vector2(0.0, n.lijf().offset.y + 48.0)).round()
	func _draw() -> void:
		draw_rect(Rect2(-1, 0, 5, 3), DONKER)
		draw_rect(Rect2(0, 3, 3, 1), DONKER)
		draw_rect(Rect2(0, 0, 3, 3), VOL)

# ------------------------------------------------------------------ alvast klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier: Dictionary = Platen.punten("tuinhuis")
	var uit := Reis.vooruit(["tuin", "tuinhuis"], ["noera", "yara", "tuinman", "tuinman@gieter"])
	uit.append_array(load("res://kern/regie/tuinwerk.gd").vooruit(["planten:noen,baa,taa,waaw"]))
	uit.append_array(Roepen.vooruit(PLANTEN))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(DAAL, float(hier["dana"]["hoog"]))))
	uit.append(func(bij: Control) -> void: (_erbij(bij, TekenVlak.new(), Regie.maten(bij.size)["vlak"].size.round()) as TekenVlak).vraag(DAAL, "los", "gleuf"))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit(["daar", "noeraa"]))      # niet bij naam: dan rekent de motor dat hele bestand nog eens uit als dit hoofdstukje ingelezen wordt
	for q: Array in [["daar", "dof"], ["daar", "goud"], ["noeraa", "dof"], ["noeraa", "goud"]]: uit.append(func(bij: Control) -> void:
		(_erbij(bij, Bord.new(), Regie.maten(bij.size)["bord"]) as Bord).zet(q[0], Woorden.woord(q[0])["letters"].map(func(_l: Dictionary) -> String: return q[1])))
	for q: Array in [["huis", "daar", ["daal", "alif", "raa"]], ["noera", "noeraa", ["noen", "waaw", "raa", "alif"]], ["yara", "jaaraa", ["raa"]], ["wegwijzer", "jad", []], ["brievenbus", "baried", []]]: uit.append(func(bij: Control) -> void:
		var o := Opschrift.maak(q[1], hier["borden"][q[0]])
		bij.add_child(o)
		o.maak_klaar(q[2]))
	for q: Array in [["figuren", "tuinman/billen#0"], ["figuren", "yara/raam#0"], ["licht", "huis"], ["licht", "noera"], ["spul", "bes"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(q[0], q[1]).tex
		bij.add_child(t))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["snurk", "boing", "blaadjes", "roets", "klimop_valt", "deur", "luik_open", "plop_los", "dolfijn_kek", "plons_groot"]))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["giechel", "jojo", "hoeven", "lantaarn", "gieten", "zwiep", "splasj", "einde"]))
	for groot: int in DRUPPELS: uit.append(func(_bij: Control) -> void: Druppels._op_glas(groot))
	return uit

static func _erbij(bij: Control, c: Control, maat: Vector2) -> Control:
	c.size = maat
	bij.add_child(c)
	return c
