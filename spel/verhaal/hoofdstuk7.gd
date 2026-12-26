# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 7. Het bloembed: meisjes of planten. Wat er gebeurt staat in docs/VERHAAL-2.md, bij hoofdstukje 2; elke taak hieronder is een stap daaruit, en na elke taak kan een kind
## stoppen: komt het terug, dan klinkt eerst nog eens waar het verhaal was (.zegt). Het speelt helemaal in de tuin. Het grapje waar het om draait: de zusjes zitten als bloemen in het bed, en dat ziet iedereen behalve Stip.
## Eerst zijn het drie bloemen met een strik (STRIK), dan drie koppen in het bed (`koppen`), en na de plons gewone dieren.
## Op elf plekken wacht het verhaal even op een tik die nergens voor hoeft: dan mag het kind het laten gebeuren. Doet het niets, dan gaat het daar na een paar tellen vanzelf (LOKT, en
## r.lok bij twee van de vier planten).

const Dier := preload("res://schermen/wereld/dier.gd")
const STRIK := {"rana": "strik_rood", "noera": "strik_geel", "yara": "strik_blauw"}
const PLANTEN := {"noen": "1", "baa": "2", "taa": "3", "waaw": "4"}      ## in deze volgorde, van de poort af
const GOUD: Array[String] = ["goud", "goud", "goud", "goud"]
## Wat er bij een leeg bordje gezegd wordt. Wie erop hoort zegt niemand: het speldje hupt, en zijn naam komt van het kind.
const LEEG_BORDJE := {"noen": "schrijf_er_een_letter_op", "baa": "tuinman_en_deze", "taa": "tuinman_het_werkt", "waaw": "tuinman_en_de_laatste"}
## s: zo vaak gebeurt er iets waar je op wilt tikken, en doet het kind zo lang niets, dan gaat het vanzelf verder. Stip geeft daar geen hint.
const LOKT := {"zoek": [2.6, 9.5], "banaat": [2.4, 7.0], "koppen": [1.5, 6.0], "dorst": [1.6, 6.0], "plons": [1.4, 6.0], "schud": [1.1, 5.0], "kriebel": [1.6, 6.5], "bessen": [2.0, 7.0], "paadje": [1.5, 6.0]}

## Kunstpixels van de tuin.
const BED := Vector2(136, 252)
const TON := Vector2(20, 262)
const GIETER := Vector2(224, 196)      ## van de tuinman bij de strook
const GLAS := Vector2(221, 183)        ## jouw thee, op het hekje ...
const THEETIJD := Vector2(172, 178)    ## ... en zo is van dichtbij het glas te zien, en ook de plant van Taa
const PAADJE := Vector2(66, 226)
const WORTELS := Vector2(28, 262)      ## van de moerbeiboom: daar komt het water
const KRUIN := Vector2(46, 128)

var r: Regie
var gat: Kijkgat                       ## de rand van het bed: daarachter ...
var koppen := {}                       ## ... rana, noera en yara -> hun kop
var nat := false                       ## die kregen water
var erin := false                      ## het kind speelt met het bord, en maakte er weer meisjes van: de zusjes zitten in het bed

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {"tuin": _tuin}
	if r.van_voren():
		r.sluit("heuvel", "nog_niet_klaar")
		r.sluit("tuinhuis", [])                              # hij ritselt alleen: dat erachter een paadje loopt weet nog niemand
		r.zet("tuinman", "tuin/tuinman_strook", {"plaat": "tuinman@gieter"})
	await r.begin("tuin")
	var strikken := STRIK.values().map(func(s: String) -> String: return "tik:" + s)
	var bloemen := ["tik:bloembed", "tik:bloembedbord"]
	var boom := ["tik:moerbeiboom", "tik:boombord"]
	await r.taken([
		r.taak("zusjes", "tuin", "vanzelf", _zusjes),
		r.taak("zoek", "tuin", strikken, _zoek).na("zusjes").zegt("zusjes_in_de_tuin").anders_vanzelf(),
		r.taak("noen", "tuin", "vanzelf", _plant.bind("noen")).na("zoek"),
		r.taak("baa", "tuin", "vanzelf", _plant.bind("baa")).na("noen"),
		r.taak("taa", "tuin", "vanzelf", _plant.bind("taa")).na("baa"),
		r.taak("waaw", "tuin", "vanzelf", _plant.bind("waaw")).na("taa"),
		r.taak("bloemen", "tuin", "vanzelf", _bloemen).na("waaw"),
		r.taak("banaat", "tuin", ["tik:bloembedbord", "tik:bloembed"], _banaat).na("bloemen").zegt("en_de_bloemen").gloeit().anders_vanzelf(),
		r.taak("koppen", "tuin", strikken, _koppen).na("banaat").zegt("banaat_dat_zijn_meisjes").anders_vanzelf(),
		r.taak("dorst", "tuin", ["dier:tuinman"] + bloemen, _dorst).na("koppen").zegt("bloemen_hebben_dorst").anders_vanzelf(),
		r.taak("ruilen", "tuin", bloemen, _ruilen, ["hint_bloemen_weten_het", "hint_tik_op_de_bloemen"]).na("dorst").zegt("de_bloemen_weten_het").gloeit(),
		r.taak("plons", "tuin", ["dier:tuinman"] + bloemen, _plons).na("ruilen").zegt("tuinman_planten_krijgen_water").anders_vanzelf(),
		r.taak("schud", "tuin", ["dier:yara", "dier:noera", "dier:rana"], _schud).na("plons").zegt("tuinman_daar_waren_ze").anders_vanzelf(),
		r.taak("blad", "tuin", "vanzelf", _blad).na("schud"),
		r.taak("kriebel", "tuin", "dier:maatje", _kriebel).na("blad").zegt("kriebelt_op_mijn_neus").anders_vanzelf(),
		r.taak("boom", "tuin", boom, _boom, ["hint_groene_muur", "hint_grote_boom"]).na("kriebel").zegt("en_deze_boom").gloeit(),
		r.taak("bessen", "tuin", boom, _bessen).na("boom").zegt("toet_net_als_op_de_deur").anders_vanzelf().gloeit(),
		r.taak("paadje", "tuin", "tik:klimop", _paadje).na("bessen").zegt("tuinman_dus_drink_ik_thee").anders_vanzelf(),
	])
	await r.slot()

# ------------------------------------------------------------------ de plek

func _tuin() -> void:
	var w := r.wereld
	var bij := [["speler", "bed"], ["maatje", "stip_bloembed"]] if not r.is_af("blad") else [["speler", "boom"], ["maatje", "stip_moerbeiboom"]]
	for q: Array in bij: w.dier(q[0]).zet_neer(w.staplek(q[1]))      # op hun gewone plek staan ze voor de bloemen
	w.sta_bij("klimop", w.staplek("boom"))                   # en vlak voor de klimop zou het konijn op het paadje staan
	_naar_ons()
	r.opschrift("bloembed", "nabaat" if r.is_af("ruilen") else "banaat", "alles" if r.is_af("taa") else [0, 1, 2])
	if r.is_af("boom"): r.opschrift("boom", "toet", "alles")      # tot dan is zijn bordje leeg: geen naam, geen water
	r.grapjes = {"glas": _nog_een_glaasje, "kruiwagen": ["slaapt_hier_iemand"]}
	r.zet_planten()                                          # na r.grapjes: een tik op een plant hoort er ook bij
	if not r.is_af("zoek"): r.grapjes["maatje"] = func() -> void: r.wachten.dan_maar_vanzelf()      # Stip weet het ook niet: dan giechelt het bed vanzelf
	if not r.is_af("bloemen"): r.grapjes["bloembedbord"] = _bed_giechelt
	if not r.is_af("plons"): r.grapjes["moerbeiboom"] = _geel_blad
	if r.is_af("waaw"): r.grapjes["stok_los"] = _groeit_vrij
	elif r.is_af("taa"): _glas_is_leeg()
	if r.is_af("banaat") and not r.is_af("koppen"): r.grapjes["bloembedbord"] = r.lees_bord.bind("banaat")      # een bord dat licht geeft leest zichzelf voor
	if r.is_af("schud"): _bed_om_mee_te_spelen()
	if r.is_af("boom"): r.grapjes["moerbeiboom"] = _nog_een_bes
	if r.is_af("blad") and not r.is_af("kriebel"): _leg_blad("maatje", Vector2.ZERO, 0.0)
	koppen.clear()
	erin = false
	nat = false
	if r.is_af("koppen") and not r.is_af("plons"): _hang_koppen(STRIK.keys())
	_lokt()

## Deze zin, als hij er al is.
func _als_er_is(zin: String) -> Array: return [zin] if Zinnen.alle().has(zin) else []

func _wie(id: String) -> Node2D: return r.wereld.dier(id) if r.op_plek() else null

## Iedereen die er staat kijkt hierheen.
func _kijk(px: Vector2, wie: Array = []) -> void:
	if not r.op_plek(): return
	for n: Node2D in r.wereld.dieren().values(): if not n.loopt() and (wie.is_empty() or n.wie in wie): n.kijk_naar(px, true)

## Jij en Stip staan met jullie neus naar het kind.
func _naar_ons() -> void: for id: String in ["speler", "maatje"]: if _wie(id) != null and not _wie(id).loopt(): _wie(id).draai(0)

func _doe(id: String, wat: String, ms: int) -> void: if _wie(id) != null: _wie(id).doe(wat, ms)

## Jouw thee: slurp, leeg. En hij schenkt al weer in.
func _nog_een_glaasje() -> void:
	await r.pauze(0.9)
	r.tussendoor(["tuinman_nog_een_glaasje"])
	_doe("tuinman", "wuif", 900)

func _geel_blad() -> void:
	r._zei_bij.erase("moerbeiboom")
	r.tussendoor(["tuinman_eerst_de_bloemen"])
	await r.toon("geel_blad", r.kade["valt"]["geel_blad"])

## Op het losse stokje mag het kind schrijven wat het wil, zolang het verhaal op hem wacht. Anders zou het tekenvlak over de plons vallen, of over de koppen.
func _groeit_vrij() -> void:
	r._zei_bij.erase("stok_los")
	if r.wachten.wacht_nu: await r.groei_vrij("los")

## Een tik op het bord van de bloemen, voor het zover is: ze ritselen, en er giechelt iemand.
func _bed_giechelt() -> void:
	r._zei_bij.erase("bloembedbord")
	r.hoor("blaadjes")
	_duikt("noera")

# ------------------------------------------------------------------ waar je op wilt tikken

## Wacht het verhaal op een tik die nergens voor hoeft, dan gebeurt er af en toe iets waar je op wilt tikken; en doet het kind niets, dan gaat het verhaal er vanzelf overheen.
func _lokt() -> void:
	var hier := r.wereld.get_instance_id()
	var tel := 0.0
	var keer := 0
	while true:
		await r.get_tree().process_frame
		if r._uit or not is_instance_valid(r.wereld) or r.wereld.get_instance_id() != hier: return
		if r._stap == "zoek" and r.wachten.wacht_nu:             # Stip ziet de zusjes zelf ook niet: vraagt het kind het haar, dan zegt ze niets, en gaat het meteen verder
			r._vraag = ""
			if r._hint_nr > 0: r.wachten.dan_maar_vanzelf()
		if r._stap == "kriebel" and r.wachten.wacht_nu:
			r.wereld._verhaal_stuurt += 1                        # met een blad op haar neus blijft Stip staan: tikt het kind ergens anders, dan loopt ze niet mee, en het beeld uit
			if r._hint_nr > 0: r.wachten.dan_maar_vanzelf()      # een tik op haar ballon is ook een tik op Stip
		var q: Array = LOKT.get(r._stap, [])
		if q.is_empty() or not r.wachten.wacht_nu or r.bezig() or Hoofd.nu.blad() != null:
			tel = 0.0
			continue
		if r._stil > q[1]:
			r.wachten.dan_maar_vanzelf()
			continue
		tel += r.get_process_delta_time()
		if tel < q[0]: continue
		tel = 0.0
		keer += 1
		match r._stap:
			"zoek", "banaat": _wipt([STRIK.keys()[keer % 3]])
			"koppen": _wipt(STRIK.keys())
			"dorst": _doe("tuinman", "giet_leeg", 700)              # hij staat klaar met zijn gieter. Maar hij kijkt naar het bord
			"plons": _lekt()
			"schud": _rilt(["yara", "noera", "rana"][keer % 3])
			"kriebel": _doe("maatje", "kijk", 420)                  # ze kijkt scheel naar haar neus
			"bessen": r.toon("moerbeiboom", [{"geluid": "blad"}, {"schud": 1}])
			"paadje": r.toon("klimop", [{"geluid": "blaadjes"}, {"beeld": "klimop#ritselt", "ms": 260}, {"beeld": "klimop#dicht", "ms": 200}, {"schud": 1}])

## Deze strikken wippen op, en er giechelt iemand.
func _wipt(wie: Array) -> void:
	for id: String in wie:
		if not r.op_plek(): return
		r.toon(STRIK[id], ([{"geluid": "giechel"}] if id == wie[0] else []) + [{"hop": 7, "ms": 200}, {"hop": 4, "ms": 170}])
		if wie.size() > 1: await r.pauze(0.1)

## Weg is hij: de strik duikt tussen de bloemen, en komt pas weer boven als er niemand meer kijkt.
func _duikt(id: String) -> void:
	if r.op_plek() and not r.wereld._speelt.has(STRIK[id]): r.toon(STRIK[id], [{"beeld": STRIK[id] + "#duikt0", "ms": 110}, {"beeld": STRIK[id] + "#duikt1", "ms": 1200}, {"beeld": STRIK[id] + "#duikt0", "ms": 160}, {"beeld": STRIK[id] + "#0"}])

# ------------------------------------------------------------------ 1 en 2: waar zijn de zusjes?

func _zusjes() -> void:
	if _wie("speler") != null: _wie("speler").draai(3)       # het konijn zoekt al rond
	await r.zeg("zusjes_in_de_tuin")
	_naar_ons()

func _zoek() -> void:
	r.grapjes.erase("maatje")
	if not r.wachten._op in r.wereld._speelt:                # het kind deed niets, of vroeg het aan Stip: dan giechelt het hele bed
		_wipt(STRIK.keys())
		await r.pauze(0.55)
		for id: String in STRIK: _duikt(id)
	await r.pauze(0.3)
	_draai_om()                                              # net te laat
	await r.pauze(0.35)
	await r.zeg("waar_ik_zie_niks")
	_naar_ons()
	_kijk(BED, ["tuinman"])
	await r.zeg("tuinman_alleen_bloemen")
	_draai_om()
	r.houding("tuinman", "buigt")
	await r.zeg("tuinman_zaadjes_doen_niets")
	r.houding("tuinman", "")
	await r.zeg("tuinman_geen_naam_geen_water")
	_naar_ons()
	await r.zeg("een_zaadje_weet_niet")

## Stip en jij kijken achterom, naar de bloemen en de strook.
func _draai_om() -> void: for id: String in ["speler", "maatje"]: if _wie(id) != null and not _wie(id).loopt(): _wie(id).draai(1)

# ------------------------------------------------------------------ 3: vier planten

## Vier keer schrijven en roepen, en elke keer gaat het anders: wie het water brengt, waar je op tikt, en hoe het beeld staat.
##   noen   de gieter is leeg. In de regenton zit nog water, en een kikker       van dichtbij
##   baa    de kikker springt terug in zijn ton, en het spat over de hele tuin   het hele beeld: dan zie je het vliegen, en wie er in het bed giechelt
##   taa    twee glazen thee, dat is Taa: hij krijgt de jouwe                    het hekje, met je glas en de plant
##   waaw   de tuinman en de kikker tegelijk; en er komt iemand langs de stok    eerst het hele beeld, en dan die stok
func _plant(letter: String) -> void:
	r.paneel.stil()                                          # in de ballon staat nog wat de vorige letter zei
	var nr: String = PLANTEN[letter]
	var voor := func() -> void:                              # hij staat op het bordje. Wat geen naam heeft krijgt geen water
		if letter == "noen": await _lege_gieter()
		await r.zeg("roep_zijn_naam" if letter in ["noen", "taa"] else "wie_staat_erop")
	var hoe := {"giet": "tuinman", "voor": voor, "zinnen": _als_er_is(LEEG_BORDJE[letter])}
	match letter:
		"baa": hoe.merge({"water": _kikker_spat.bind(nr), "dichtbij": false})
		"taa": hoe["water"] = _krijgt_jouw_thee.bind(nr)
		"waaw": hoe.merge({"water": _allebei.bind(nr), "dichtbij": false})
	if await r.groei(nr, letter, "hoofd" if letter in ["noen", "baa"] else "pijlen", hoe) == "": return
	match letter:
		"baa": await _net_te_laat(["noera"])
		"taa":
			_nog_even_dichtbij(nr)
			await r.wek_op("bloembed", [3])
			await _weer_gewoon()
			await _net_te_laat(STRIK.keys())
		"waaw":
			_nog_even_dichtbij(nr)
			await _langs_de_stok(nr)
			r.zoom("")
			await r.zeg("tuinman_ze_weten_wie_ze_zijn")
			if r.op_plek(): r.grapjes["stok_los"] = _groeit_vrij
			await _schenkt_weer_in()                         # dan is er thee, zei hij

## Het beeld blijft bij deze plant: er gebeurt nog iets kleins.
func _nog_even_dichtbij(nr: String) -> void: if r.op_plek() and r.tuinwerk().plant(nr) != null: r.tuinwerk()._kom_dichtbij(r.tuinwerk().plant(nr).vlak().get_center())

func _weer_gewoon() -> void:
	await r.pauze(0.25)
	r.zoom("")
	await r.pauze(0.3)

func _voet(nr: String) -> Vector2: return Vector2(r.kade["planten"][nr]["voet"][0], r.kade["planten"][nr]["voet"][1])

## Een tik hierop brengt je er niet heen: je blijft staan waar je staat, anders loop je het beeld uit.
func _blijf_staan_bij(ding: String) -> void: if _wie("speler") != null: r.wereld.sta_bij(ding, _wie("speler").voxel)

const SPRINGT := [{"geluid": "kikker"}, {"beeld": "regenton#kikker0", "ms": 300}, {"geluid": "plop"}, {"beeld": "regenton#kikker1", "ms": 120}, {"beeld": "regenton#kikker2", "ms": 330}, {"beeld": "regenton#kikker1", "ms": 110}, {"terug": true}]
const TERUG_S := 0.86                  ## s: dan is de kikker weer in zijn ton, en spat het water eruit

## De kikker neemt een sprong, en valt zo hard terug in zijn ton dat het water in een boog over de tuin vliegt. De tuinman stond net klaar met zijn gieter.
func _kikker_spat(nr: String) -> void:
	var t := _wie("tuinman")
	if t != null: t.kijk_naar(_voet(nr), true)
	r.toon("regenton", SPRINGT)
	await r.pauze(TERUG_S)
	if r.gestopt: return
	r.kijk_naar("regenton")
	_doe("tuinman", "schrik", 700)
	await _spat_uit_de_ton(nr)
	_naar_ons()

func _spat_uit_de_ton(nr: String) -> void:
	if r.gestopt: return
	r.hoor("plons")
	r.wereld.deeltjes().strooi("druppel", TON, 10, 14.0)
	_boog(TON, _voet(nr), 1.0)
	await r.pauze(0.1)
	await _boog(TON + Vector2(5, 0), _voet(nr), 0.9)

## Taa was twee glazen thee. Is hij geroepen, dan rinkelt jouw glas op het hekje: ting, ting. Een tik, en de thee gaat naar de plant. Tot de laatste er staat is je glas leeg.
func _krijgt_jouw_thee(nr: String) -> void:
	if not r.op_plek(): return
	r.tuinwerk()._kom_dichtbij(THEETIJD, 1.5)
	_glas_is_leeg()                                          # niemand drinkt het nu nog op
	if _wie("tuinman") != null: _wie("tuinman").kijk_naar(GLAS, true)
	_blijf_staan_bij("glas")
	r.wereld.ding("glas")["g"]["vlak"] = [205, 169, 32, 32]  # zo groot als bij zijn grapje: het is maar een klein glas
	if not await r.lok("tik:glas", _glas_rinkelt): return
	_naar_ons()
	r.hoor("thee_schenk")
	r.beeld("glas", "glas#leeg")
	await Druppels.boog(r.wereld, GLAS, _voet(nr), 1.1, Druppels.THEE)

func _glas_rinkelt() -> void: r.toon("glas", [{"geluid": "glazen"}, {"hop": 6, "ms": 230}, {"wacht": 50}, {"hop": 6, "ms": 230}])

## Een tik op een leeg glas doet niets.
func _glas_is_leeg() -> void:
	r.grapjes.erase("glas")
	r.geen_grapje("glas")

func _schenkt_weer_in() -> void:
	r.hoor("thee_schenk")
	await r.pauze(0.7)
	if r.gestopt: return
	r.gewoon("glas")
	r.wereld.gegevens.get("zinnen", {}).erase("glas")
	r.grapjes["glas"] = _nog_een_glaasje

## De laatste krijgt van twee kanten water: van de tuinman, en van de kikker.
func _allebei(nr: String) -> void:
	r.toon("regenton", SPRINGT)
	await r.pauze(TERUG_S - 0.25)
	r.tuinwerk()._giet("tuinman", nr)
	await r.pauze(0.25)
	await _spat_uit_de_ton(nr)

## Waaw heeft geen bloem. Maar boven op zijn stok zit iemand: het kleintje. Een tik, en het glijdt naar beneden, en gaat op het hekje zitten.
var _worm: Sprite2D
func _langs_de_stok(nr: String) -> void:
	if not r.op_plek(): return
	if not Hoofd.rust:
		var q := Platen.plaat("spul", "kleintje#0")
		_worm = Sprite2D.new()
		_worm.texture = q.tex
		_worm.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_worm.centered = false
		_worm.offset = q.schuif
		_worm.position = _voet(nr) - Vector2(0, float(r.kade["planten"][nr]["hoog"]))
		_worm.z_index = r.tuinwerk().plant(nr).z_index + 1
		r.wereld.toneel().add_child(_worm)
	r.hoor("plop")
	_blijf_staan_bij("stok_" + nr)
	var ja := await r.lok("tik:stok_" + nr, _worm_kijkt)
	if is_instance_valid(_worm): _worm.queue_free()
	if not ja: return
	_naar_ons()
	await r.kleintje("plant_" + nr, "hekje")

## Hij rekt zich uit, twee keer.
func _worm_kijkt() -> void:
	if not is_instance_valid(_worm): return
	var t := _worm.create_tween()
	for x: float in [1.25, 1.0, 1.25, 1.0]: t.tween_property(_worm, "scale", Vector2(2.0 - x, x), 0.12)
	r.wereld.deeltjes().glans(_worm.position - Vector2(0, 4))

## Hij wil gieten, en er valt een druppel uit. Water is er in de regenton, en daar zit een kikker in.
func _lege_gieter() -> void:
	var t := _wie("tuinman")
	if t == null: return
	r.tuinwerk()._kom_dichtbij(GIETER)
	t.kijk_naar(Vector2(r.kade["planten"]["1"]["voet"][0], r.kade["planten"]["1"]["voet"][1]), true)      # zo hangt zijn gieter boven de aarde, waar je hem ziet
	await r.pauze(0.35)
	r.houding("tuinman", "giet_leeg")
	await r.pauze(0.8)
	r.hoor("druppel")
	if r.op_plek(): r.wereld.deeltjes().strooi("druppel", GIETER + Vector2(-7, 10), 1, 1.0)
	await r.pauze(0.6)
	r.houding("tuinman", "")
	if is_instance_valid(t): t.draai(3)
	await r.zeg("tuinman_gieter_is_leeg")
	r.zoom("")
	if await r.tik("regenton", ["hint_kijk_grote_boom", "hint_regenton"]) == "": return
	await r.tot(func() -> bool: return not r.wereld._speelt.has("regenton"), 3.0)      # hij springt eruit, en plonst er weer in ...
	if not r.op_plek(): return
	r.hoor("plons")
	r.wereld.deeltjes().strooi("druppel", TON, 10, 14.0)
	for i in 2:
		_boog(TON + Vector2(i * 5.0, 0.0), GIETER)
		await r.pauze(0.1)
	await _boog(TON, GIETER)                                 # ... en het water vliegt zo in de gieter
	r.hoor("ketel_vol")
	_doe("tuinman", "blij", 700)
	await r.zeg("vol_niet_morsen")

## Een boog van water.
func _boog(van: Vector2, naar: Vector2, s := 1.1) -> void: if r.op_plek(): await Druppels.boog(r.wereld, van, naar, s)

## Iemand in het bloembed giechelt. Stip draait zich om, en is weer net te laat.
func _net_te_laat(wie: Array) -> void:
	await _wipt(wie)
	await r.pauze(0.45)
	for id: String in wie: _duikt(id)
	await r.pauze(0.15)
	_draai_om()
	await r.pauze(0.8)
	_naar_ons()

# ------------------------------------------------------------------ 4 en 5: er staat meisjes

func _bloemen() -> void:
	r.loopt("tuinman", "tuinman_bed")                        # hij komt erbij staan terwijl Stip praat
	_draai_om()
	await r.zeg("en_de_bloemen")
	await r.tot(func() -> bool: return not r.op_plek() or _wie("tuinman") == null or not _wie("tuinman").loopt(), 3.0)
	if _wie("tuinman") == null: return
	_kijk(BED, ["tuinman"])
	_wie("tuinman").opdracht("buig", true)                   # hij knikt

func _banaat() -> void:
	r.grapjes.erase("bloembedbord")
	r.toon_bord("banaat", ["kaal", "kaal", "goud", "goud"])   # hun klinkertekens komen als ze elkaar vasthouden
	await r.pauze(0.5)
	if r.gestopt: return
	r.bord.toon_hokjes = false
	r.bord.wijs_letter(1, false)
	r.zeg("die_geeft_twee_handen")
	await r.geeft_hand(0)                                     # Baa pakt Noen, en Noen pakt Alif: aan elke kant een
	await r.geeft_hand(1)
	await r.tot(r._vrij)
	if r.gestopt: return
	r.bord.wijs_niets()
	for i in 2: r.bord.zet_letter(i, "goud")
	r.bord.toon_hokjes = true
	r.hoor("tik")
	await r.pauze(Bord.STREEP + 0.1)
	if await r.lees("banaat", true) == "": return
	await r.zeg("banaat_dat_zijn_meisjes")
	r.sluit_bord()
	r.beeld("bloembedbord", "bloembedbord#licht")
	if r.op_plek(): r.grapjes["bloembedbord"] = r.lees_bord.bind("banaat")

## De koppen zitten achter de rand van het bed.
func _hang_koppen(wie: Array) -> void:
	if not r.op_plek(): return
	gat = Kijkgat.maak(r.wereld, float(r.kade["bed"]["rana"][1]) + 3.0)
	for id: String in wie:
		koppen[id] = gat.hang("%s/bed#%s" % [id, "nat" if nat else "0"], r.kade["bed"][id])
		koppen[id].position = koppen[id].get_meta("kijkgat")
		r.laat_praten(id, _praat_kop.bind([id]))
	r.laat_praten("zusjes", _praat_kop.bind(wie))

func _praat_kop(ja: bool, wie: Array) -> void:
	for id: String in wie: if is_instance_valid(koppen.get(id)): koppen[id].wissel("%s/bed_praat" % id if ja else "%s/bed#%s" % [id, "nat" if nat else "0"])

func _koppen_weg() -> void:
	for id: String in koppen: if is_instance_valid(koppen[id]): koppen[id].queue_free()
	koppen.clear()
	for id: String in STRIK.keys() + ["zusjes"]: r.laat_praten(id)

## De bloemen duiken weg, en op hun plek komt er een kop boven: Rana. Dan komen de andere twee, eerst die waar het kind op tikte. Een kop zegt *ik ben hier*, en drie koppen zeggen *wij zijn hier*.
func _koppen() -> void:
	r.grapjes.erase("bloembedbord")
	for id: String in STRIK: _duikt(id)
	r.zoom("bed")
	await r.pauze(0.5)
	if r.gestopt: return
	for id: String in STRIK: r.beeld(STRIK[id], "")
	_hang_koppen(STRIK.keys())
	for id: String in STRIK: koppen[id].hide()
	_draai_om()
	await _komt_boven(["rana"])
	_doe("maatje", "schrik", 900)                            # nu ziet Stip haar ook
	await r.groet("rana", "anaa_hoenaa")
	await _komt_boven(["yara", "noera"] if r.wachten._op == STRIK["yara"] else ["noera", "yara"])
	await r.groet("zusjes", "nahnoe_hoenaa")
	await r.zeg(["noera_er_staat_meisjes", "yara_dat_zijn_wij"])
	r.zoom("")
	r.toon("bloemblad", r.kade["valt"]["bloemblad"])
	await r.pauze(0.7)
	if _wie("maatje") != null: _wie("maatje").draai(3)       # dicht bij jou: ze fluistert
	await r.zeg("bloemen_hebben_dorst")

func _komt_boven(wie: Array) -> void:
	for id: String in wie:
		if r.gestopt or not is_instance_valid(koppen.get(id)): return
		koppen[id].show()
		r.hoor("plop")
		gat.omhoog(koppen[id], 0.0, 0.26)
		await r.pauze(0.24)

# ------------------------------------------------------------------ 6 en 7: twee lichtjes ruilen

## Het kind tikt op de tuinman: geef ze water! Maar er staat meisjes, en die krijgen geen water. Straks staat er planten, en dan doet dezelfde tik iets heel anders: dat is de grap.
func _dorst() -> void:
	var t := _wie("tuinman")
	if t != null: t.draai(3)
	await r.zeg("tuinman_meisjes_geen_water")
	_knikken()
	await r.zeg("tuinman_die_worden_nat")
	if _wie("maatje") != null: _wie("maatje").draai(3)
	await r.zeg(["twee_lichtjes_geruild", "de_bloemen_weten_het"])

## Zo is het: drie koppen knikken.
func _knikken() -> void:
	for i in 2:
		for id: String in koppen: if is_instance_valid(koppen[id]): gat.omlaag(koppen[id], 3.0, 0.12)
		await r.pauze(0.16)
		for id: String in koppen: if is_instance_valid(koppen[id]): gat.omhoog(koppen[id], 3.0, 0.12)
		await r.pauze(0.16)

func _ruilen() -> void:
	await r.fluister("nabaat", "bloembed")
	r.praten.fluisteraars.erase("bloembed")                  # straks zegt een tik op de bloemen iets anders
	if r.gestopt: return
	var hoe := {"zinnen": ["een_boven_een_onder", "wie_hoor_je_hier"], "zeg": _nog_eens_meisjes, "helpt": "noen"}
	if await _met_hints(["hint_op_je_tas", "hint_letters_een_lichtje"], ["baa", "noen"], r.ruil_lichtjes.bind("nabaat", "banaat", hoe)) < 0: return
	if await r.lees("nabaat", false) == "": return
	await r.zeg("nabaat_dat_zijn_planten")
	r.sluit_bord()
	r.opschrift("bloembed", "nabaat", "alles")
	r.loopt("tuinman", "tuinman_giet")
	await r.zeg("tuinman_planten_krijgen_water")

## Een tik op Stip zegt waar het kind kan zien hoe het moet, en blijft het lang stil, dan zegt ze het vanzelf (VERHAAL-2, "Hints"). Na de tweede hint huppen de speldjes van wie het
## kunnen zijn.
const STIL_S: Array[float] = [13.0, 19.0]
func _met_hints(hints: Array, wie: Array, doe: Callable) -> int:
	var nr := [0, false]                                     # hoeveel hints er al waren, en of het kind klaar is
	var zeg := func() -> void:
		if nr[0] >= hints.size() or r._spreekt != "" or r._wacht["soort"] != "schrijf": return
		r.tussendoor([hints[nr[0]]])
		nr[0] += 1
		if nr[0] == hints.size(): for l: String in wie: r.paneel.hup("speld/" + l)
	var tik := func(wat: String) -> void: if wat == "ballon": zeg.call()
	r.paneel.getikt.connect(tik)
	_als_het_stil_blijft(nr, hints, zeg)
	var uit: int = await doe.call()
	nr[1] = true
	if is_instance_valid(r.paneel): r.paneel.getikt.disconnect(tik)
	return uit

func _als_het_stil_blijft(nr: Array, hints: Array, zeg: Callable) -> void:
	while true:
		await r.get_tree().process_frame
		if r.gestopt or nr[1]: return
		if r._spreekt == "" and r._laatste in hints: r._laatste = "wie_hoor_je_hier"      # wat Stip daarna nog eens zegt is weer haar vraag
		if nr[0] < hints.size() and is_instance_valid(r.vlak) and r.vlak.stilte() > STIL_S[nr[0]]: zeg.call()

## Er staat weer meisjes. De zusjes gaan er nog eens goed voor zitten: met een kussen, met een deken, en met de thee van de tuinman.
func _nog_eens_meisjes(keer: int) -> void:
	r.sluit_bord()
	r.zoom("bed")
	await r.pauze(0.5)
	if r.gestopt: return
	var nu := mini(keer, 3) - 1
	r.hoor(["plof", "wapper", "slok"][nu])
	r.beeld("bedspul", "bedspul#" + ["kussen", "deken", "thee"][nu])
	if nu == 1: r.beeld("kruiwagen", "kruiwagen#leeg")
	if nu == 2: _doe("tuinman", "schrik", 800)
	await r.zeg("yara_ja_hoor")
	r.zoom("")
	if keer == 2: await r.zeg("kijk_eens_naar_noen")

# ------------------------------------------------------------------ 8: planten krijgen water

## Er valt vast een druppel uit de gieter. De zusjes zien al wat er komt, en duiken weg: alleen hun oren en hun ogen steken er nog uit. Zo snapt ook wie meteen goed koos wat er
## gebeurt: er staat nu planten, en zij zitten er nog in.
const DUIKT := 10.0
func _lekt() -> void:
	if not r.op_plek(): return
	r.hoor("druppel")
	_doe("tuinman", "giet_leeg", 500)
	for id: String in koppen: if is_instance_valid(koppen[id]): gat.omlaag(koppen[id], DUIKT, 0.14)
	await r.pauze(0.6)
	for id: String in koppen: if is_instance_valid(koppen[id]): gat.omhoog(koppen[id], DUIKT, 0.3)

func _plons() -> void:
	var t := _wie("tuinman")
	if t == null: return
	t.kijk_naar(BED)
	await _roepen_laa()
	if r.gestopt: return
	r.houding("tuinman", "giet")
	r.hoor("gieten")
	var tuit: Vector2 = t.voet() + Vector2(-t.vlak().size.x * 0.5, -6.0)
	for x: float in [170.0, 136.0, 102.0]:
		_boog(tuit, Vector2(x, 246.0), 0.8)
		await r.pauze(0.12)
	await r.pauze(0.3)
	if r.gestopt: return
	r.hoor("splasj", 4.0)
	r.wereld.beef(Vector2(0, 1.2), 0.35)
	r.beeld("bedspul", "")
	r.beeld("kruiwagen", "kruiwagen#vol")                    # daar horen het kussen en de deken
	r.beeld("bloembed", "bloembed#fris")
	nat = true
	_praat_kop(false, STRIK.keys())
	r.wereld.deeltjes().strooi("druppel", BED, 14, 44.0)
	await r.pauze(0.7)
	r.houding("tuinman", "")
	if r.gestopt: return
	r.loopt("tuinman", "tuinman_bed")                        # hij stapt opzij
	await _klimmen_eruit(["rana", "noera", "yara"])
	_doe("tuinman", "schrik", 700)
	await r.zeg("tuinman_daar_waren_ze")

## Daar staan ze te druipen. Een tik op een van de drie, en ze schudden zich uit: dan is iedereen nat, ook wie tikte.
func _schud() -> void:
	await _schudden()
	await r.zeg(["yara_allemaal_even_nat", "rana_ik_haal_handdoeken"])
	r.loopt("rana", "heuvel")                                # weg is ze; het verhaal wacht daar niet op
	await r.pauze(0.4)
	_bed_om_mee_te_spelen()

## Brr. Ze druipt, en schudt even met haar vacht: daar wil je op tikken.
func _rilt(id: String) -> void:
	if _wie(id) == null: return
	r.hoor("druppel")
	r.druipt(id, 1.5)
	_doe(id, "schud", 330)

## Nee! Ze roepen het met zijn drieen. (De stem van de zusjes samen is er nog niet: zolang zegt Rana het.)
func _roepen_laa() -> void:
	var wie := "zusjes" if r.praten.opname("laa", "zusjes") != "" else "rana"
	r.laat_praten(wie, _praat_kop.bind(STRIK.keys()))
	_schudden_nee()
	await r.groet(wie, "laa")
	r.laat_praten("rana", _praat_kop.bind(["rana"]))

func _schudden_nee() -> void:
	for x: float in [2.0, -2.0, 2.0, -2.0, 2.0, 0.0]:
		for id: String in koppen: if is_instance_valid(koppen[id]): koppen[id].position.x = koppen[id].get_meta("kijkgat").x + x
		await r.pauze(0.11)

## Uit het bed, een voor een, druipend.
func _klimmen_eruit(wie: Array) -> void:
	for id: String in wie:
		if r.gestopt: return
		var van := Vector2(r.kade["bed"][id][0], float(r.kade["bed"][id][1]) - 8.0)
		if is_instance_valid(koppen.get(id)): koppen[id].hide()
		r.springt(id, van, id + "_bed")
		r.druipt(id, 7.0)
		await r.pauze(0.24)
	await r.pauze(0.35)
	_koppen_weg()

## Ze schudden zich uit, en nu is iedereen nat: jij, Stip, de tuinman, en het glas van het scherm.
func _schudden() -> void:
	var hier := STRIK.keys().filter(func(id: String) -> bool: return _wie(id) != null)
	r.hoor("splasj", -4.0)
	for id: String in hier: _wie(id).doe("schud", 1100)
	await r.pauze(0.3)
	r.nat_scherm(6.0)
	_droog_het_scherm()
	for id: String in ["speler", "maatje", "tuinman"]:
		_doe(id, "schrik", 700)
		r.druipt(id, 4.0)
	await r.pauze(0.8)

## Er zitten druppels op het glas. Veegt het kind eroverheen, of tikt het erop, dan lopen ze meteen naar beneden.
const VEEGT := 34.0                    ## eenheden: zo breed is een vinger die veegt
func _droog_het_scherm() -> void:
	if not r.op_plek(): return
	var nat_: Array = r._boven.get_children().filter(func(n: Node) -> bool: return n is Druppels)
	if nat_.is_empty(): return
	var glas: Druppels = nat_[-1]
	var veeg := func(e: InputEvent) -> void:
		if not is_instance_valid(glas) or not (e is InputEventScreenDrag or e is InputEventScreenTouch or e is InputEventMouseMotion and e.button_mask != 0 or e is InputEventMouseButton): return
		for q: Dictionary in glas._l: if q["loopt"] > glas._t and (q["p"] as Vector2).distance_to(e.position) < VEEGT:
			q["loopt"] = glas._t
			r.hoor("druppel", -4.0)
	r.wereld.gui_input.connect(veeg)
	glas.tree_exiting.connect(func() -> void: if is_instance_valid(r) and is_instance_valid(r.wereld) and r.wereld.gui_input.is_connected(veeg): r.wereld.gui_input.disconnect(veeg))

# ------------------------------------------------------------------ het bord van het bed, om mee te spelen

func _bed_om_mee_te_spelen() -> void: if r.op_plek(): for ding: String in ["bloembed", "bloembedbord"]: r.grapjes[ding] = _speelt_met_het_bed

## Het kind ruilt de lichtjes nog eens, zo vaak als het wil. Bij meisjes klimmen de zusjes er weer in, bij planten komt de gieter.
func _speelt_met_het_bed() -> void:
	for ding: String in ["bloembed", "bloembedbord"]: r._zei_bij.erase(ding)
	if not r.wachten.wacht_nu: return
	var uit: int = await r.ruil_lichtjes("nabaat", "banaat", {"vrij": true})
	if uit < 0 or not _nog_vrij(): return
	r.opschrift("bloembed", "banaat" if uit == 1 else "nabaat", "alles")
	if uit == 1:
		r.hoor("giechel")
		if erin: return
		erin = true
		nat = false
		r.weg("zusjes")
		_hang_koppen(["noera", "yara"])
		return
	await _giet_op(BED)
	if not _nog_vrij(): return
	r.hoor("splasj")
	r.wereld.deeltjes().strooi("druppel", BED, 14, 44.0)
	r.toon("bloembed", [{"schud": 2}])
	nat = true
	_praat_kop(false, koppen.keys())
	await r.pauze(0.5)
	if erin and _nog_vrij(): await _uit_het_bed()

func _nog_vrij() -> bool: return r.op_plek() and r.wachten.wacht_nu and r.wachten._raak == null

func _uit_het_bed() -> void:
	erin = false
	await _klimmen_eruit(["noera", "yara"])

# ------------------------------------------------------------------ 9: de boom

## Jullie staan nog nat te wezen, en er dwarrelt een geel blad uit de boom. Het landt op de neus van Stip, en daar blijft het liggen.
func _blad() -> void:
	r.grapjes.erase("moerbeiboom")
	r.loopt("tuinman", "tuinman_boom")
	r.loopt("zusjes", "boom")
	r.loop("speler", "boom")
	await r.loop("maatje", "stip_moerbeiboom")
	await r.tot(func() -> bool: return not r.op_plek() or not r.wereld.dieren().values().any(func(n: Node2D) -> bool: return n.loopt()), 2.0)      # anders loopt er iemand voorlangs
	if r.gestopt: return
	_naar_ons()
	r.zoom("klimop")                                       # het beeld zakt met het blad mee: van dichtbij zie je waar het landt
	await _leg_blad("maatje", KRUIN, VALT_S)
	_doe("maatje", "schrik", 330)
	await r.pauze(0.35)
	await r.zeg(_als_er_is("kriebelt_op_mijn_neus"))

## Een geel blad dat ergens op ligt: op de neus van Stip, en straks op de hoed van de tuinman. Het gaat mee waar die heen gaat, ook met een hupje. Het is groter dan de blaadjes aan de
## boom: van een blad van zes kunstpixels ziet niemand waar het ligt.
const VALT_S := 2.2
const LIGT_OP := {"maatje": {"": Vector2(4, -14), "kijk": Vector2(6, -14), "schrikA": Vector2(3, -19), "schrikB": Vector2(2, -15)}, "tuinman": {"": Vector2(-3, -44)}}      ## vanaf de voet, als het dier naar rechts kijkt; "" = in elke andere houding
const BLAD := [["....rrrrr....", "..rrglllgrr..", ".rglllgggggr.", "rgnnnnnnnnnrr", ".rggggngggnr.", "..rrgggngrr..", "....rrrrr...."],
	["......rr.", "....rrlr.", "...rgllr.", "..rglngr.", ".rgglngr.", ".rggngr..", ".rgngr...", ".rnrr....", "rr......."],
	["..rrrrrr...", ".rglllggrr.", "rgnnnnnnnrr", ".rrrrrrrr.."]]
const GEEL := {"r": Color("8a5f1c"), "n": Color("c48f2a"), "g": Color("f0c63f"), "l": Color("ffe98c")}
var blaadje: Blaadje
class Blaadje extends Sprite2D:
	var op: Node2D                         ## op dit dier
	static var platen: Array = []
	func _init() -> void:
		if platen.is_empty(): platen = BLAD.map(func(rijen: Array) -> ImageTexture: return Dier.teken(rijen, GEEL))
		beeld(0)
	static func plek_op(d: Node2D) -> Vector2:
		var zijn: Dictionary = LIGT_OP[d.wie]
		var q: Vector2 = zijn.get(d.beeld(), zijn[""])
		return (d.position + d.lijf().position + Vector2(q.x if d.kant() in [0, 1] else -q.x, q.y)).round()
	func beeld(nr: int) -> void: texture = platen[nr % 3]
	func _process(_delta: float) -> void:
		if op == null: return
		if not is_instance_valid(op): return queue_free()
		position = plek_op(op)
		visible = op.kant() in [0, 3] or op.wie == "tuinman"      # op haar rug zie je haar neus niet, een hoed wel
		z_index = op.z_index + 1

## Het blad vliegt van `van` naar waar het bij dit dier hoort, en blijft daar liggen. `s` = 0: het ligt er al.
func _leg_blad(id: String, van: Vector2, s: float) -> void:
	var d := _wie(id)
	if d == null: return
	if not is_instance_valid(blaadje):
		blaadje = Blaadje.new()
		blaadje.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		r.wereld.toneel().add_child(blaadje)
	var b := blaadje
	b.op = d
	if s <= 0.0 or Hoofd.rust: return
	b.op = null
	b.z_index = 4000
	b.position = van
	r.hoor("blad")
	var zwaai := [0]
	var t := b.create_tween()
	t.tween_method(func(q: float) -> void:                   # heen en weer, zoals een blad valt: eerst ver, en dan steeds minder
		if not is_instance_valid(d): return
		if int(q * s / 0.62) > zwaai[0]:                     # bij elke zwaai hoor je hem, steeds zachter
			zwaai[0] += 1
			r.hoor("blad", -3.0 * zwaai[0])
		b.position = (van.lerp(Blaadje.plek_op(d), q) + Vector2(sin(q * TAU * 2.0) * 15.0 * (1.0 - q), 0.0)).round()
		b.beeld(int(q * 9.0)), 0.0, 1.0, s)
	await r.tot(func() -> bool: return not is_instance_valid(b) or not t.is_running(), s + 1.0)
	if not is_instance_valid(b) or not is_instance_valid(d): return
	b.beeld(0)
	b.op = d

func _blad_weg() -> void:
	if not is_instance_valid(blaadje): return
	var b := blaadje
	blaadje = null
	b.op = null
	if Hoofd.rust: return b.queue_free()
	var t := b.create_tween()                                # het glijdt eraf
	t.tween_property(b, "position", b.position + Vector2(9, 34), 0.6).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(b, "modulate:a", 0.0, 0.6).set_ease(Tween.EASE_IN)
	t.tween_callback(b.queue_free)

## Ha... tsjie! Het blad vliegt weg, iedereen schrikt, en het landt op de hoed van de tuinman. Die merkt niets.
func _kriebel() -> void:
	r.hoor("nies")
	_doe("maatje", "kijk", 360)
	await r.pauze(0.34)                                      # daar komt de tsjie
	if r.gestopt: return
	_doe("maatje", "schrik", 500)
	for id: String in ["speler", "noera", "yara"]: _doe(id, "schrik", 600)
	var m := _wie("maatje")
	r.zoom("")
	await _leg_blad("tuinman", Blaadje.plek_op(m) if m != null else PAADJE, 0.9)
	_draai_om()
	await r.zeg("en_deze_boom")
	_naar_ons()
	await r.zeg("tuinman_geen_naam_geen_water")

## Na een tik loopt ze jou achterna, en naast jou is het vol: dan zou ze half buiten beeld gaan staan.
func _stip_bij_de_boom() -> void: r.loop("maatje", "stip_moerbeiboom")

func _boom() -> void:
	_blad_weg()
	_stip_bij_de_boom()
	if erin:                                                 # het kind speelde nog met het bed
		r.opschrift("bloembed", "nabaat", "alles")
		await _uit_het_bed()
		r.loopt("zusjes", "boom")
	await r.fluister("toet", "moerbeiboom")
	r.praten.fluisteraars.erase("moerbeiboom")
	var blaadjes := func(i: int) -> void:                    # bij elke letter krijgt hij er bladeren bij
		r.beeld("moerbeiboom", "moerbeiboom#%d" % (i + 1))
		r.hoor("blaadjes")
	if not await r.schrijf_bord("toet", {"wie": ["kind", "tas", "tas"], "hulp": "pijlen", "streepje": "pijlen", "na": blaadjes}): return
	if await r.lees("toet", false) == "": return
	await r.zeg("toet_net_als_op_de_deur")
	r.sluit_bord()
	r.opschrift("boom", "toet", "alles")
	r.beeld("boombord", "boombord#licht")
	await _giet_op(WORTELS)
	if r.gestopt: return
	r.hoor("groeit")
	await r.toon("moerbeiboom", [{"schud": 2}, {"beeld": "moerbeiboom#vol"}, {"geluid": "blaadjes"}, {"schud": 1}])
	r.beeld("moerbeiboom", "moerbeiboom#vol")
	r.wereld.deeltjes().strooi("blad", KRUIN, 10, 40.0)

func _giet_op(naar: Vector2) -> void:
	var t := _wie("tuinman")
	if t == null: return
	t.kijk_naar(naar)
	t.doe("giet", 1500)
	await r.pauze(0.25)
	r.hoor("gieten")
	if r.op_plek(): await _boog(t.voet() + Vector2(t.vlak().size.x * (0.5 if naar.x > t.voet().x else -0.5), -2.0), naar)

## Plop, plop, plop: rijpe bessen, recht in ieders mond. Alleen Stip kijkt eerst of er iemand in zit.
func _bessen() -> void:
	_stip_bij_de_boom()
	for id: String in ["noera", "yara"]: if _wie(id) != null: _wie(id).draai(3)      # anders zie je hun rug, en niet dat hun bek open staat
	r.houding("zusjes", "gaapt")
	_naar_ons()
	if _wie("tuinman") != null: _wie("tuinman").draai(0)     # hij goot net, en stond met zijn rug naar jullie toe
	r.grapjes["moerbeiboom"] = _nog_een_bes
	await r.pauze(0.25)
	await r.samen(["speler", "noera", "yara", "tuinman"].map(func(id: String) -> Callable: return _bes_voor.bind(id, ["speler", "noera", "yara", "tuinman"].find(id) * 0.28)))
	r.houding("zusjes", "")
	for id: String in ["noera", "yara"]: _doe(id, "hap", 1000)
	r.hoor("hap")
	_stip_hapt(await _bes_voor("maatje", 0.0))
	await r.zeg(["niemand_thuis_hap", "noera_tong_is_paars", "yara_hoe_heet_jij_tuinman"])
	r.zet("tuinman", "", {"plaat": "tuinman", "houding": "schort"})      # hij zet zijn gieter weg, en kijkt op zijn schort: daar staat niets op
	if _wie("tuinman") != null: _wie("tuinman").draai(0)
	await r.pauze(0.5)
	await r.zeg("tuinman_dus_drink_ik_thee")
	r.houding("tuinman", "")
	r.hoor("slok")
	_doe("tuinman", "hap", 900)
	await r.pauze(0.7)

## Stip houdt de hare voor haar neus: zit er iemand in, zoals in de bes van Waaw? Dan pas hapt ze.
func _stip_hapt(bes: Sprite2D) -> void:
	await r.pauze(1.3)
	if is_instance_valid(bes): bes.queue_free()
	r.hoor("hap")
	_doe("maatje", "blij", 600)

## Een bes valt met een boogje uit de boom, in de mond van dit dier. Bij de tuinman stuitert hij van zijn hoed, en Stip vangt hem: je krijgt hem terug, en hij hangt er nog.
func _bes_voor(id: String, na: float) -> Sprite2D:
	await r.pauze(na)
	var d := _wie(id)
	if d == null: return null
	var bek: Vector2 = d.gezicht().get_center() + Vector2(2.0 if d.kant() == 0 else -2.0, 7.0) if id != "tuinman" and d.gezicht().has_area() else Vector2(d.voet().x, d.vlak().position.y + 3.0)      # bij hem komt hij op zijn hoed
	r.hoor("plop")
	var bes := await _bes(Vector2(clampf(bek.x * 0.7, 24.0, 82.0), 150.0), bek)
	if id == "maatje" or not is_instance_valid(d): return bes
	if is_instance_valid(bes): bes.queue_free()
	if id == "tuinman":
		r.hoor("boing", -6.0)
		bes = await _bes(bek, bek + Vector2(26.0, 60.0))
		if is_instance_valid(bes): bes.queue_free()
	else: d.doe("blij", 600)
	return null

func _bes(van: Vector2, naar: Vector2) -> Sprite2D:
	if Hoofd.rust or not r.op_plek(): return null
	var s := Sprite2D.new()
	var q := Platen.plaat("spul", "bes")
	s.texture = q.tex
	s.centered = true
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.z_index = 4000
	s.position = van
	r.wereld.toneel().add_child(s)
	var top := Vector2(lerpf(van.x, naar.x, 0.4), minf(van.y, naar.y) - 16.0)
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void: s.position = van.lerp(top, d).lerp(top.lerp(naar, d), d).round(), 0.0, 1.0, 0.45)
	await r.tot(func() -> bool: return not t.is_running(), 1.0)
	return s if is_instance_valid(s) else null

## Na afloop: een tik op de boom, en er valt er nog een in je mond.
func _nog_een_bes() -> void:
	r._zei_bij.erase("moerbeiboom")
	await _bes_voor("speler", 0.0)
	r.hoor("hap", -6.0)

# ------------------------------------------------------------------ 10: wat is dat daar?

## In de klimop ritselt iets. De boom rekt zich nog eens uit, een tak tilt de klimop op, en daarachter loopt een paadje.
func _paadje() -> void:
	_stip_bij_de_boom()
	r.hoor("krak")
	r.toon("moerbeiboom", [{"schud": 2}])
	r.zoom("klimop")
	await r.pauze(0.6)
	r.beeld("klimop", "klimop#tilt")
	r.hoor("blaadjes")
	_kijk(PAADJE)
	await r.pauze(0.7)
	r.beeld("klimop", "klimop#paadje")
	r.hoor("klimop_valt", -4.0)
	await r.pauze(0.5)
	await r.zeg("wat_is_dat_daar")
	r.zoom("")
	await r.zeg("tuinman_dat_weet_niemand")

# ------------------------------------------------------------------ klaarzetten

static func vooruit() -> Array[Callable]:
	var uit := Reis.vooruit(["tuin"], ["tuinman@gieter", "rana", "noera", "yara", "tuinman"])
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit(["toet"]))
	uit.append_array(load("res://kern/regie/tuinwerk.gd").vooruit(["planten:noen,baa,taa,waaw", "ruil:nabaat:banaat"]))
	for q: Array in [["figuren", "rana/bed#0"], ["spul", "bes"], ["licht", "meisjes"]]: uit.append(func(bij: Control) -> void:      # en het vel waar dit op staat: de koppen, de bessen, en het licht boven het bord
		var t := TextureRect.new()
		t.texture = Platen.plaat(q[0], q[1]).tex
		bij.add_child(t))
	return uit
