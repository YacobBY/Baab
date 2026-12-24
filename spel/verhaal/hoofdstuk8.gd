# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 8. Het tuinhuis: Daal. Wat er gebeurt staat in docs/VERHAAL-2.md, hoofdstukje 3; de nummers hieronder zijn die van de stappen daar.
## Eerst in de tuin, waar iedereen slaapt; dan door het paadje, naar het ding onder de klimop. Na elk stuk is alles bewaard, en bij de twee borden na elke letter.

const DAAL := "daal"
const PLANTEN: Array[String] = ["noen", "baa", "waaw", "taa"]      ## zo vraagt het verhaal ze. Van de poort af staan ze in de volgorde Noen, Baa, Taa, Waaw
const MOND := "deurtje"                ## het ding fluistert met zijn deurtje: een klein bordje is naast de ballon alleen een bruin vlekje, en aan een deurtje zie je wie er praat
## Hoe de tuin erbij staat: zoals hoofdstukje 7 hem achterliet, ook voor wie dat oversloeg.
const TUIN := {"bloembed": "bloembed#fris", "bloembedbord": "bloembedbord#licht", "moerbeiboom": "moerbeiboom#vol", "boombord": "boombord#licht", "klimop": "klimop#paadje", "kleintje": "kleintje#0",
	"strik_rood": "", "strik_geel": "", "strik_blauw": ""}
## Waar jij en Stip staan bij het tuinhuis, in kunstpixels. Er zit altijd minstens 44 tussen jullie en wie er al staat: anders schuift de wereld jullie op, en staat er iemand voor het deurtje.
const VOOR_HET_DING := {"speler": Vector2(74, 314), "maatje": Vector2(34, 311)}
const NAAST_DE_DEUR := {"speler": Vector2(31, 321), "maatje": Vector2(100, 321)}      ## het deurtje is vrij: daar zit straks iemand vast
const NAAST_DE_KOFFER := {"speler": Vector2(31, 321), "maatje": Vector2(232, 318)}    ## en zo zie je ook de koffer, en Yara in haar raam; en als Stip schrikt blijft haar staart in beeld
const BIJ_HET_DAK := [[2.0, 172.0, 126.0], [2.0, 172.0, 80.0]]      ## van dichtbij, op een telefoon en op een tablet: [keer, x in het midden, zoveel kunstpixels boven uit beeld]
const BIJ_DE_BOOM := Vector2(82, 304)  ## in de tuin: hier vangt het kind een bes
const BES_VALT := [Vector2(62, 168), 0.5]      ## daarvandaan, in zoveel tellen
## Zo loopt de balk om de topgevel, van hoog naar laag, en dan de hoek om: het is de streek van Daal zelf.
const DAKRAND := [Vector2(184, 154), Vector2(195, 167), Vector2(206, 181), Vector2(200, 194), Vector2(179, 199), Vector2(160, 206)]

var r: Regie
var slaper: Kijkgat.Stuk               ## de tuinman in zijn kruiwagen ...
var billen: Kijkgat.Stuk               ## ... en wat er van hem uit het deurtje steekt
var yara: Kijkgat.Stuk                 ## Yara in haar raam
var _eet := false                      ## er valt net een bes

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
		r.taak("punt", "tuinhuis", "tik:punt", _punt, ["hint_omhoog", "hint_schuine_punt"]).na("ding").zegt("er_steekt_iets_uit").gloeit(),
		r.taak("klimop", "tuinhuis", "vanzelf", _klimop).na("punt"),
		r.taak("fluistert", "tuinhuis", ["tik:huisbord", "tik:huis", "tik:deurtje", "tik:luiken"], _fluistert, ["hint_het_ding_weet_het", "hint_tik_op_het_ding"]).na("klimop").zegt("het_ding_weet_het").gloeit(),
		r.taak("daar", "tuinhuis", "vanzelf", _daar).na("fluistert"),
		r.taak("billen", "tuinhuis", "vanzelf", _billen).na("daar"),
		r.taak("plop", "tuinhuis", "tik:deurtje", _plop, ["hint_bij_het_deurtje"]).na("billen").gloeit().anders_vanzelf(),      # deze tik breekt een lang stuk: het kind trekt hem los
		r.taak("koffer", "tuinhuis", ["geef:koffer>noera", "geef:koffer>yara"], _koffer, ["hint_bij_het_deurtje", "hint_gele_strik"]).na("plop").zegt("noera_waar_is_onze_koffer"),
		r.taak("ramen", "tuinhuis", "vanzelf", _ramen).na("koffer"),
		r.taak("naam", "tuinhuis", ["dier:noera", "tik:noerabord"], _naam, ["hint_noera_weet_het", "hint_tik_op_de_gele_strik"]).na("ramen").zegt("noera_mag_mijn_naam").gloeit(),
		r.taak("noeraa", "tuinhuis", "vanzelf", _noeraa).na("naam"),
		r.taak("yara", "tuinhuis", "vanzelf", _en_mijn_naam).na("noeraa"),
		r.taak("nat", "tuinhuis", "vanzelf", _nat).na("yara"),
	])
	await r.slot()

# ------------------------------------------------------------------ de plekken: wat er klaarligt als het kind binnenkomt

func _tuin() -> void:
	slaper = null
	_eet = false
	r.grapjes = {"moerbeiboom": _bes, "boombord": _leest_zich_voor.bind("boombord", "toet"), "bloembedbord": _leest_zich_voor.bind("bloembedbord", "nabaat")}
	r.zet_planten({"standaard": true, "slaapt": not r.is_af("wakker")})
	r.opschrift("bloembed", "nabaat", "alles")
	r.opschrift("boom", "toet", "alles")
	if r.is_af("wakker"): r.grapjes["stok_los"] = _nog_een_plant
	else:
		slaper = Kijkgat.los(r.wereld, "tuinman/kruiwagen", r.kade["kruiwagen"]["wie"])
		r.wereld.toneel().add_child(Snurkbel.maak(slaper))

func _tuinhuis() -> void:
	billen = null
	yara = null
	r.grapjes = {}
	var hier: Vector2 = VOOR_HET_DING["speler"]
	for ding: String in ["punt", "huisbord", "huis", "luiken", "deurtje"]: r.wereld.sta_bij(ding, Platen.van_plek(r.wereld.plek, hier))      # je staat er al bij: liep je erheen, dan zag je het niet meer
	if not r.is_af("klimop"):
		r.grapjes = {"klimop": ["yara_een_deurknop"]}
		return
	for d: String in ["wegwijzer", "brievenbus"]: r.grapjes[d] = _bromt.bind(d, d)
	_hang_borden()
	if r.is_af("daar"): r.grapjes["huisbord"] = _leest_zich_voor.bind("huisbord", "daar")
	if r.is_af("billen") and not r.is_af("plop"): _hang_billen()
	if r.is_af("ramen"): _zet_yara()
	if r.is_af("noeraa"): r.grapjes["noerabord"] = _leest_zich_voor.bind("noerabord", "noeraa")

## Letters liggen altijd bovenop: pas als de klimop gevallen is hangen ze op de borden. Die van de paal slapen dit hele hoofdstukje door.
func _hang_borden() -> void:
	r.opschrift("huis", "daar", "alles" if r.is_af("daar") else "zelf")
	if r.is_af("noeraa"):
		r.opschrift("noera", "noeraa", "alles")
		r.opschrift("yara", "jaaraa", [2, 3])
	r.opschrift("wegwijzer", "jad", "zelf")
	r.opschrift("brievenbus", "baried", "zelf")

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
	r.wereld._nieuw("")                                      # anders loopt Stip nog achter jou aan, en staat ze straks toch ergens anders
	for id: String in waar: _ga(id, waar[id])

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
	await r.pauze(1.4)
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
		if r._spreekt == "" and not r._wacht["soort"] in ["roep", "zelf"]: r.hoor("snurk", -5.0)
		await r.pauze(3.4)

## Zoveel geroep: hij schiet overeind, en springt uit zijn kruiwagen.
func _schrikt_wakker() -> void:
	if r.gestopt: return
	var uit := _punt_van(r.kade["kruiwagen"]["wie"])
	if is_instance_valid(slaper):
		slaper.wissel("tuinman/kruiwagen#schrik")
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
	await _zeg("tuinman_ik_sliep_niet")

# ------------------------------------------------------------------ 2. kom eens

func _roepen() -> void:
	await r.pauze(0.4)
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
	await _zegt_zo("noera", "wijs", "noera_een_berg", 0)
	await _zeg("yara_een_boot_op_zijn_kop")
	await r.tot(func() -> bool: return _wie("tuinman") != null and not _wie("tuinman").loopt(), 5.0)
	await _zeg("tuinman_grote_bloempot")
	if r.gestopt: return
	r.beeld("punt", "punt#gloeit")
	r.hoor("glinster")
	r.kijk_naar("punt")
	await r.pauze(0.5)
	await r.zeg("er_steekt_iets_uit")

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
	r.beeld("punt", "punt#0")
	await r.verschijn(DAAL, "punt")
	await _zeg(["hij_heet_daal", "hij_zegt_d", "roep_zijn_naam"])
	await r.nazeggen(DAAL)
	r.stap("daal_gieten")
	await r.naar_het_vlak()
	if (await r.schrijf(DAAL, "los", "gleuf", ["daal_daalt", "dan_de_hoek_om"])).is_empty(): return
	r.glas_thee()                                            # ook hij houdt niemand vast
	await r.pauze(0.7)
	await r.thuis(DAAL)
	await r.pauze(r.STER_S)                                  # anders valt zijn d weg onder het sterretje van zijn speldje
	r.eigen_geluid(DAAL)
	await r.zeg("daal_is_thuis")

## Nu is hij goud, en hij staat nog eens op zijn dak. Roept het kind hem, dan daalt hij: van het dak af, de hoek om. De klimop gaat met hem mee.
func _klimop() -> void:
	_ga_staan(VOOR_HET_DING)
	await r.verschijn(DAAL, "punt", true)
	await _zeg("roep_zijn_naam")
	await r.meeroepen(DAAL)
	await _daal_glijdt()
	await _klimop_valt()
	await _zeg("tuinman_bloempot_met_ramen")
	await r.pauze(0.3)
	await _zegt_zo("tuinman", "wijs", "tuinman_zijn_bord_water", 3)
	await _zeg("het_ding_weet_het")

func _daal_glijdt() -> void:
	var f := r.figuur
	if r.gestopt or f == null or not is_instance_valid(f) or Hoofd.rust: return
	var q: Array = BIJ_HET_DAK[1 if r.wereld.ruim() else 0]
	r.wereld.van_dichtbij(q[0], q[1], q[2])                  # hij is maar klein, en hij daalt zoals het kind hem net schreef
	var baan := Curve2D.new()
	for p: Vector2 in DAKRAND: baan.add_point(p - Vector2(0, 7))
	var t := f.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(f, "position", baan.sample_baked(0.0), 0.5)
	t.parallel().tween_property(f, "scale", f.scale * 0.42, 0.5)
	await r.tot(func() -> bool: return not t.is_running(), 1.2)
	await r.pauze(0.25)
	if r.gestopt or not is_instance_valid(f): return
	r.hoor("roets")
	var u := f.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	u.tween_method(func(ver: float) -> void: f.position = baan.sample_baked(ver), 0.0, baan.get_baked_length(), 0.95)
	await r.tot(func() -> bool: return not u.is_running(), 1.6)
	if r.gestopt or not is_instance_valid(f): return
	var v := f.create_tween().set_parallel()                 # en daar gaat hij, met klimop en al
	v.tween_property(f, "position:y", f.position.y + 60.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	v.tween_property(f, "modulate:a", 0.0, 0.25).set_delay(0.25)

func _klimop_valt() -> void:
	if r.gestopt: return
	r.hoor("klimop_valt")
	r.zoom("")
	_kijk(r.wereld.vlak_van("huis").get_center())
	for i in 3:
		r.beeld("klimop", "klimop#valt%d" % i)
		if r.op_plek(): for x in 5: r.wereld.deeltjes().strooi("blad", Vector2(34 + x * 48, 196 + i * 28), 3, 20.0)
		await r.pauze(0.2)
	r.toon_ding("klimop", false)
	r.toon_ding("punt", false)                               # het huis heeft diezelfde balk
	if r.gestopt: return
	r.weg_met_figuur()
	r.paneel.hup("speld/" + DAAL)
	_leg_het_huis_klaar()
	_juich()
	await r.pauze(1.0)

## Wat er onder de klimop vandaan kwam doet het nu.
func _leg_het_huis_klaar() -> void:
	r.reis.klaar.append("klimop")                            # het is al zo; de taak zelf is zo ook af
	_tuinhuis()

# ------------------------------------------------------------------ 6. het bord van het huis

func _fluistert() -> void:
	await r.fluister("daar", MOND)
	for d: String in ["huis", "huisbord", "luiken"]: r.praten.fluisteraars[d] = "daar"

func _daar() -> void:
	if not _net("fluistert"): await r.fluister("daar", MOND)
	if not await r.schrijf_bord("daar", {"hulp": ["pijlen", "hoofd", "hoofd"], "streepje": "hoofd", "zinnen": [[], [], ["raa_zakt_daal_niet"]], "al": _al("daar"),
		"na": func(i: int) -> void: r.af("daar_%d" % i)}): return
	await r.zeg("drie_glazen_thee")
	r.stap("daar_lezen")
	await r.zeg("nu_jij")                                    # anders denkt r.lees dat iemand het al vroeg
	if await r.lees("daar", false) == "": return
	if r.bord != null and is_instance_valid(r.bord): r.bord.toon_plaatje("huis")      # dat blijft hangen tot Stip zegt wat het is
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

## Daar? Waar dan? Hij kijkt om zich heen, naar alle kanten.
func _kijkt_rond() -> void:
	for naar: int in [0, 1, 2, 3, 0, 3]:
		if _wie("tuinman") == null: return
		_wie("tuinman").draai(naar)
		await r.pauze(0.3)

# ------------------------------------------------------------------ 7. te klein

## Het deurtje gaat open, en de luiken ook. De tuinman wil naar binnen.
func _billen() -> void:
	_ga_staan(NAAST_DE_DEUR)
	r.loopt("zusjes", "opzij")
	r.hoor("deur")
	r.beeld("deurtje", "deurtje#open")
	r.grapje("huis")                                         # en uit de schoorsteen komt een wolkje
	await r.pauze(0.5)
	r.hoor("luik_open")
	r.beeld("luiken", "luiken#open")
	await r.pauze(0.3)
	await r.loopt("tuinman", "tuinman_deur")
	if r.gestopt: return
	r.weg("tuinman")
	_hang_billen()
	r.hoor("plof")
	r.wereld.beef(Vector2(0, 0.8), 0.25)
	r.wereld.deeltjes().strooi("stof", _punt_van(r.kade["deurtje"]["wie"]), 6, 16.0)
	_kijk(_punt_van(r.kade["deurtje"]["wie"]) - Vector2(0, 16))
	await r.pauze(0.9)
	r.hoor("giechel")
	r.houding("zusjes", "blij")
	await r.pauze(1.0)
	r.houding("zusjes", "")

func _hang_billen() -> void:
	billen = Kijkgat.los(r.wereld, "tuinman/billen#0", r.kade["deurtje"]["wie"])
	r.wereld.sta_bij("deurtje", Platen.van_plek(r.wereld.plek, NAAST_DE_DEUR["speler"]))
	_wiebelt()

## Hij zit vast, en wiebelt tot iemand hem lostrekt.
func _wiebelt() -> void:
	var ze := billen
	while r.op_plek() and is_instance_valid(ze):
		for i in 4:
			if not is_instance_valid(ze): return
			ze.wissel("tuinman/billen#" + ["wiebel", "0"][i % 2])
			await r.pauze(0.16)
		await r.pauze(0.6)

## Je trekt, en plop: hij vliegt met een boog over iedereen heen.
func _plop() -> void:
	if not r.op_plek(): return
	if not is_instance_valid(billen): _hang_billen()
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
	ik.houding = ""
	ik.doe("schrik", 700)
	r.wereld.deeltjes().strooi("ster", uit - Vector2(0, 14), 10, 16.0)
	await r.springt("tuinman", uit, "tuinman_opzij")
	r.hoor("plof")
	if r.gestopt: return
	r.wereld.beef(Vector2(0, 1.0), 0.3)
	r.wereld.deeltjes().strooi("stof", _waar("tuinman"), 8, 18.0)
	_wie("tuinman").draai(3)
	await r.pauze(0.5)
	await _zeg(["tuinman_te_klein", "yara_mogen_wij_erin", "tuinman_jullie_passen"])
	r.hoor("hoeven", -6.0)
	await r.loopt("yara", "yara_deur")                       # ze past er precies in
	r.loopt("tuinman", "tuinman_raam")
	r.houding("yara", "juich")
	await _zeg("noera_een_huis")
	r.houding("yara", "")
	await _zeg("noera_waar_is_onze_koffer")

func _koffer() -> void:
	var w := r.wereld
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
	await r.pauze(0.8)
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
	var haar := yara
	r.laat_praten("yara", func(ja: bool) -> void: if is_instance_valid(haar): haar.wissel("yara/raam_praat" if ja else "yara/raam#0"))
	r.grapjes["deurtje"] = _klop_klop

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
	await r.fluister("noeraa", "noera")

func _noeraa() -> void:
	if not _net("naam"): await r.fluister("noeraa", "noera")
	if not await r.schrijf_bord("noeraa", {"wie": ["kind", "kind", "tas", "tas"], "hulp": "hoofd", "streepje": "hoofd", "zinnen": [[], [], ["waaw_heeft_een_kop"], []], "al": _al("noeraa"),
		"na": func(i: int) -> void: r.af("noeraa_%d" % i)}): return
	r.opschrift("yara", "jaaraa", [])                        # en op dat van Yara ook: daar zie je ze landen, onder het grote bord
	r.wek_op("yara", [2, 3])
	await r.zeg("noera_raa_allebei")
	r.stap("noeraa_lezen")
	await r.zeg("nu_jij")
	if await r.lees("noeraa", false) == "": return
	await r.groet("noera", "anaa_noeraa")
	if r.gestopt: return
	r.sluit_bord()
	r.praten.fluisteraars.clear()
	r.opschrift("noera", "noeraa", [])
	r.wakker("noera")
	r.beeld("noerabord", "noerabord#licht")
	r.grapjes["noerabord"] = _leest_zich_voor.bind("noerabord", "noeraa")
	r.hoor("lantaarn")
	await r.pauze(0.8)

# ------------------------------------------------------------------ 9 en 10. en mijn naam?

func _en_mijn_naam() -> void:
	if not r.op_plek(): return
	_ga_staan(NAAST_DE_KOFFER)
	await _zeg("yara_en_mijn_naam")
	if r.gestopt: return
	_kijk(r.wereld.vlak_van("yarabord").get_center())
	_bromt("yarabord", "yara")                               # vooraan staat een donker tandje, en het bromt
	await r.pauze(0.7)
	await _zeg("jouw_eerste_letter_slaapt")

## Nu heeft het huis een naam. En wat een naam heeft krijgt water.
func _nat() -> void:
	if r.gestopt: return
	_ga_staan(NAAST_DE_KOFFER)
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
	await r.pauze(0.4)                                       # even is het stil, en dan
	if r.gestopt: return
	r.hoor("splasj", 5.0)
	r.beeld("huis", "huis#nat")
	for x in range(60, 232, 19): r.wereld.deeltjes().strooi("druppel", Vector2(x, 214), 4, 9.0)      # over de hele dakrand
	r.nat_scherm(3.4)
	r.druipt("noera", 3.0)
	await r.pauze(0.6)
	r.houding("tuinman", "")
	await r.pauze(1.4)

## Uit de tuit van zijn gieter: eerst op het bord, en dan ook ernaast.
func _giet_op(bord: Vector2) -> void:
	for opzij: float in [0.0, 0.0, 16.0, -10.0, 26.0]:
		var n := _wie("tuinman")
		if n == null or n.houding != "giet": return
		Druppels.boog(r.wereld, n.voet() + Vector2(-48, -18), bord + Vector2(opzij, 0.0), 1.1)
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
	func _process(delta: float) -> void:
		if not is_instance_valid(wie) or wie.naam != "tuinman/kruiwagen": return queue_free()
		_t += delta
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
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(DAAL, float(hier["punt"]["hoog"]))))
	uit.append(func(bij: Control) -> void: (_erbij(bij, TekenVlak.new(), Regie.maten(bij.size)["vlak"].size.round()) as TekenVlak).vraag(DAAL, "los", "gleuf"))
	uit.append_array(Bordwerk.vooruit(["daar", "noeraa"]))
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
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["snurk", "boing", "blaadjes", "roets", "klimop_valt", "deur", "luik_open", "plop_los"]))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["giechel", "jojo", "hoeven", "lantaarn", "gieten", "splasj", "einde"]))
	return uit

static func _erbij(bij: Control, c: Control, maat: Vector2) -> Control:
	c.size = maat
	bij.add_child(c)
	return c
