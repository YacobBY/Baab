# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 6, het eerste van verhaal 2. De tuindeur: Taa en Waaw. Wat er gebeurt staat in docs/VERHAAL-2.md; de nummers hieronder zijn die van de stappen daar.
## Het begint 's ochtends op de kade, met de bootjes van de zusjes, en speelt daarna op de heuvel. Welk bootje eerst komt kiest het kind, en ook of het bij het raam begint of bij de tak.

const TAA := "taa"
const WAAW := "waaw"
const WOORD := "toet"
## Zo liggen ze aan de kade. Van rechts naar links lees je dan Raa, Alif, Noen, Baa: dat is geen woord, ook niet als er nog maar een paar binnen zijn (test_h6_borden.gd).
const LIGT := {"alif": 0, "baa": 1, "raa": 2, "noen": 3}
const LADING := {"noen": "zusjes", "raa": "doek"}        ## die twee voeren weer uit, en wachten nu op zee. Onder het doek ligt het bankje: dat trekt het kind er zelf af (_doek)
const DRIE: Array[String] = ["rana", "noera", "yara"]
## Waar jullie staan als de tuindeur opengaat, in kunstpixels van de heuvel: vlak ervoor, en niet voor de tuinman met zijn glazen. Stip zo ver van jou dat haar staart net niet tegen je aan
## hangt: anders draait ze steeds om en om.
const VOOR_DE_DEUR := {"speler": Vector2(94, 316), "maatje": Vector2(145, 318)}
## Van dichtbij: [keer, x in het midden, en hoeveel er boven uit beeld schuift], eerst op een telefoon en dan op een tablet.
const BIJ_DE_ZUSJES := [[2.0, 150.0, 110.0], [2.0, 150.0, 122.0]]      ## op de kade: zo zie je wie de gele strik heeft, en wie de blauwe
const BIJ_DE_BOTEN := [[1.5, 180.0, 84.0], [1.0, 180.0, 0.0]]        ## en zo zie je op een telefoon wat er aan dek ligt: de koffer, of het doek waar iets onder zit. Op een tablet is het zo al groot
const BIJ_DE_DEUR := [[1.5, 84.0, 222.0], [1.25, 84.0, 264.0]]      ## op de heuvel: het bord met wat het kind net schreef, de tuinman met zijn glazen, de zusjes, en jullie
const RAAM := Vector2(138, 204)        ## daar kijken ze naar: het raam van de kas ...
const DEUR := Vector2(42, 230)         ## ... de deur ...
const KARRETJE := Vector2(202, 290)    ## ... en het karretje van de toeter
const KRING := {"midden": Vector2(130, 273), "ver": Vector2(26, 8), "s": 1.7}      ## hier dansen de zusjes om elkaar heen, in kunstpixels
const IN_DE_KRING := {"noera": PI, "yara": PI * 0.5, "rana": 0.0}      ## zo staan ze al bij de muur, van links naar rechts
const ZIJN_GLAS := Vector2(29, -18)    ## het glas dat de tuinman je voorhoudt, vanaf zijn voet ...
const JOUW_GLAS := Vector2(-23, 3)     ## ... en waar het bij jou neerkomt, vlak voor je neus

var r: Regie
var _op_de_heuvel: Array = []          ## de taken daar, met hun hints: zie _wijs_de_weg

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {"kade": _kade, "heuvel": _heuvel}
	if r.van_voren():
		r.zet("nabil", "kade/nabil_kruk", {"plaat": "nabil@kruk"})
		for q: Array in [["poort", "poort#open"], ["schildpad", "niets"], ["krukbord", "krukbord"]]: r.beeld("kade/" + q[0], q[1])
		r.beeld("kade/schildpad_lager", "schildpad_lager", true)
		r.sluit("heuvel", "eerst_de_zusjes")
		r.sluit("tuin", "dicht_eerst_het_bord")
	var alles := [
		r.taak("boot_1", "kade", "vanzelf", _boot_1),
		r.taak("koffer", "kade", ["bootje:noen", "dier:yara", "dier:noera"], _koffer).na("boot_1").zegt("yara_onze_koffer").tenzij(func() -> bool: return not r.is_af("noen")).anders_vanzelf(),
		r.taak("doek", "kade", "bootje:raa", _doek).na("boot_1").zegt("wat_zit_eronder").tenzij(func() -> bool: return not r.is_af("raa") or r.is_af("hut")).anders_vanzelf(),
		r.taak("boot_2", "kade", "vanzelf", _boot_2).na(["boot_1", "koffer", "doek"]),
		r.taak("hut", "kade", "vanzelf", _hut).na(["boot_2", "koffer", "doek"]),
		r.taak("staart", "heuvel", "vanzelf", _staart).na("hut").tenzij(func() -> bool: return r.is_af("rana")),
		r.taak("karretje", "heuvel", ["tik:karretje", "dier:rana", "tik:toeter", "tik:leitje"], _karretje).na("staart").zegt("wie_staat_daar").tenzij(func() -> bool: return r.is_af("rana")).gloeit().anders_vanzelf(),
		r.taak("rana", "heuvel", "vanzelf", _rana).na("karretje"),
		r.taak("raam", "heuvel", "tik:kasraam", _raam, ["hint_bij_de_tuinmuur", "hint_witte_raam"]).na("rana").zegt("veeg_het_raam").gloeit(),
		r.taak("tak", "heuvel", "tik:tak", _tak, ["hint_omhoog", "hint_tak_met_bessen"]).na("rana").zegt("iemand_in_die_bes"),
		r.taak("toeter", "heuvel", "vanzelf", _toeter).na(["raam", "tak"]),
		r.taak("deur", "heuvel", ["tik:tuindeur", "tik:tuindeurbord"], _deur, ["hint_bij_de_tuinmuur", "hint_groene_deur"]).na("toeter").zegt("nu_de_deur").gloeit(),
		r.taak("bord", "heuvel", "vanzelf", _bord).na("deur"),
		r.taak("open", "heuvel", "vanzelf", _open).na("bord"),
		r.taak("thee", "heuvel", "dier:tuinman", _thee).na("open").zegt("tuinman_bezoek").anders_vanzelf(),
		r.taak("rennen", "heuvel", "vanzelf", _rennen).na("thee"),
	]
	_op_de_heuvel = alles.filter(func(t: Wachten.Taak) -> bool: return t.plek == "heuvel").map(func(t: Wachten.Taak) -> Array: return [t, t.hints])
	await r.begin("kade")
	await r.taken(alles)
	await r.slot()

# ------------------------------------------------------------------ de plekken: wat er klaarligt als het kind binnenkomt

func _kade() -> void:
	_wijs_de_weg(false)
	r.grapjes = {"stadsbord": ["zo_heet_de_stad", "lees_jij_later_voor"], "poortbord": r.lees_bord.bind("baab")}
	for d: String in ["toren", "schildpad_lager"]: r.grapjes[d] = ["dat_raam_is_leeg"]
	r.geen_grapje("poort")
	r.toon_ding("pet", false)                                # die heeft Nabil op
	r.opschrift("poort", "baab", "alles")
	r.opschrift("stad", "manaara")
	if EigenBord.is_er("nabil"):                             # schilderde het kind er geen, dan is het gewoon leeg hout
		r.eigen_bord("nabil", "kruk")
		r.grapjes["krukbord"] = _jouw_bord
	for l: String in LIGT:
		if not LADING.has(l): r.reis.haven.binnen["kade/" + l] = {"nr": LIGT[l], "lading": "leeg"}
		r.zet_bootje(l, LADING.get(l, "leeg"), LIGT[l], false)
	if r.van_voren(): for id: String in ["speler", "maatje"]: _dier(id).houding = "slaapt"      # gisteravond vielen jullie hier in slaap
	for q: Array in [["noen", "koffer"], ["raa", "doek"]]: if r.is_af(q[0]) and not r.is_af(q[1]): _van_dichtbij(BIJ_DE_BOTEN, true)      # wie hier terugkomt ziet ook meteen wat er aan dek ligt
	_lonk()

func _heuvel() -> void:
	_wijs_de_weg(true)
	r.opschrift("leitje", "baa", "alles")
	r.opschrift("tuindeur", WOORD, "alles" if r.is_af("bord") else "zelf")
	r.grapjes = {"toren": ["dat_raam_is_leeg"], "tuindeurbord": _slapen_nog if not r.is_af("bord") else r.lees_bord.bind(WOORD)}
	if r.is_af("raam"): r.grapjes["kasraam"] = r.veeg_vrij
	if r.is_af("tak"): r.grapjes["tak"] = _bes
	if r.is_af("toeter"): _nu_de_deur()
	var w := r.wereld
	var hier := Platen.van_plek(w.plek, VOOR_DE_DEUR["speler"])
	for d: String in ["tuindeur", "tuindeurbord"]: w.sta_bij(d, hier)
	for d: String in ["karretje", "leitje"]: w.sta_bij(d, w.staplek("toeter"))
	w.plek = w.plek.merged({"bij": w.plek.get("bij", {}).merged({"tuinman": [hier.x, hier.y]}, true)}, true)
	if r.is_af("open") and not r.is_af("thee"): _van_dichtbij(BIJ_DE_DEUR, true)
	if not Hoofd.nu.staat_klaar(6) and not Hoofd.rust and not r.is_af("raam"): _zet_het_raam_klaar()
	_gluurt()

## Kwam het kind hier langs een raampje op het beginscherm, of tikte het meteen op verder, dan is misschien nog niet alles klaargezet (vooruit(), onderaan). Het raam vol damp is het zwaarst: op een trage telefoon stond het beeld
## daar ruim een tel stil. Dat gaat dan nu alsnog, achter het dichte doek.
func _zet_het_raam_klaar() -> void:
	var onder := Control.new()
	onder.size = r.wereld.size
	onder.modulate.a = 0.01
	onder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r._boven.add_child(onder)
	for stuk: Callable in load("res://kern/regie/tuinwerk.gd").vooruit(["veeg:" + TAA]): stuk.call(onder)
	for i in 3: await r.get_tree().process_frame
	if is_instance_valid(onder): onder.queue_free()

## Wie van de heuvel terugliep naar de kade hoort hoe het er weer komt, en niet waar het daar moet zoeken: "Kijk eens bij de poort." "Loop de zusjes maar achterna."
func _wijs_de_weg(is_daar: bool) -> void:
	for q: Array in _op_de_heuvel: q[0].hints = q[1] if is_daar else ["hint_achter_de_zusjes"]

## De toeter is geweest. Nu is de deur aan de beurt: ze rammelt niet meer als je erop tikt, want ze fluistert.
func _nu_de_deur() -> void:
	r.grapjes["toeter"] = r.toeter_vrij
	r.geen_grapje("tuindeur")
	r.sluit("tuin")

# ------------------------------------------------------------------ waar je op kunt tikken

func _slapen_nog() -> void:
	r.brom()
	r.tussendoor(["die_slapen_nog"])

## Kan er nu iets leuks tussendoor? Alleen als het verhaal op het kind wacht en niemand praat.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu

## Het bord dat het kind zelf schilderde komt groot naar je toe, in zijn eigen kleur. Gaat het verhaal intussen verder, of loopt het kind weg, dan is het meteen weg.
func _jouw_bord() -> void:
	r._zei_bij.erase("krukbord")
	if not _kan_nu(): return
	var w := r.wereld
	r.toon_eigen_bord("nabil")
	var hij := [r.bord, false]
	var voor := func() -> void:
		await r.pauze(0.4)
		if is_instance_valid(hij[0]): await hij[0].lees_voor(["woord"])
		if is_instance_valid(hij[0]): r.tussendoor(["dat_schilderde_jij"])
		await r.tot(r._vrij, 5.0)
		await r.pauze(0.8)
		hij[1] = true
	voor.call()
	while not hij[1] and not r.gestopt and is_instance_valid(w) and w == r.wereld and r.wachten.wacht_nu and r.wachten._raak == null and r.wachten._door == "": await r.get_tree().process_frame
	if r.gestopt or not is_instance_valid(hij[0]) or r.bord != hij[0]: return
	r.bord.stop_voorlezen()
	r.sluit_bord()

## Plop: er valt een bes op de neus van Stip.
var _valt := false
func _bes() -> void:
	r._zei_bij.erase("tak")
	if not _kan_nu() or _valt: return
	_valt = true
	var w := r.wereld
	await r.loop("maatje", "maatje")
	if _hier(w) and _kan_nu():
		r.kijk_naar_ons()
		var schrikt := func() -> void:
			await r.pauze(0.6)                               # zo lang valt hij
			_doe("maatje", "schrik", 600)
		schrikt.call()
		await r.toon("bes", r.kade["valt"]["bes"])
		_doe("maatje", "blij", 700)
	_valt = false

## Een bootje kan niet gloeien. Wacht het verhaal op de koffer aan dek, of op wat er onder het doek zit, dan springt het af en toe op, en Yara ook.
func _lonk() -> void:
	var w := r.wereld
	while _hier(w):
		await r.pauze(1.5)
		if not _hier(w) or not r.wachten.wacht_nu or r.bezig() or not str(r._wacht["wat"]).begins_with("bootje:"): continue
		var b := _boot(str(r._wacht["wat"]).get_slice(":", 1))
		if b == null: continue
		b.hop()
		_doe("yara", "juich", 700)
		for i in 3: w.deeltjes().glans((b.dek() + Vector2(randf_range(-10.0, 10.0), randf_range(-8.0, 4.0))).round(), i * 0.2)

## Rana zit achter het karretje, en denkt dat niemand haar ziet: haar staart steekt eruit, en kwispelt. Af en toe giechelt ze.
func _gluurt() -> void:
	var w := r.wereld
	var keer := 0
	while _hier(w) and not r.is_af("karretje") and not r.is_af("rana"):
		await r.pauze(1.4)
		if not _hier(w) or not r.wachten.wacht_nu or r._wacht["wat"] != "karretje": continue
		_doe("rana", "kwispel", 900)
		keer += 1
		if keer % 3 == 0 and not r.bezig(): r.hoor("giechel", -9.0)

# ------------------------------------------------------------------ hulpjes

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
## Even zo, en zonder dat de reis het onthoudt.
func _sta(wie: String, zo: String) -> void: if _dier(wie) != null: _dier(wie).houding = zo

## Is het kind nog op deze plek? Het kan intussen weggelopen zijn. (Zonder soort erbij: wat weg is heeft er geen meer.)
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w

## Speelde dit stuk net nog? Anders komt het kind hier terug in het spel, en dan hoort het eerst waar het verhaal was.
func _net(stuk: String) -> bool: return stuk in r.stappen

func _boot(l: String) -> Bootje:
	for b in r.bootjes: if is_instance_valid(b) and b.letter == l: return b
	return null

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

## Zij kijken hierheen (kunstpixels), ook als dat achter hen is; zonder namen erbij kijkt iedereen.
func _kijk(px: Vector2, wie: Array = []) -> void:
	if r.op_plek(): for id: String in r.wereld.dieren(): if (wie.is_empty() or id in wie) and not _dier(id).loopt() and _dier(id).houding == "": _dier(id).kijk_naar(px, true)

func _juich(ms := 1000) -> void: if r.op_plek(): for id: String in r.wereld.dieren(): if _dier(id).houding == "": _doe(id, "juich", ms)

## Zij zegt dit, en doet er zolang iets bij: ze wijst. Een doe() zou ophouden zodra ze begint te praten.
func _zegt_zo(wie: String, zo: String, kant: int, zin: String) -> void:
	_kijk_naar(wie)
	var d := _dier(wie)
	if d != null:
		d.draai(kant)
		d.houding = zo
	await r.zeg(zin)
	if is_instance_valid(d) and d.houding == zo: d.houding = ""

## Jij en Stip lopen erheen, en kijken daar naar het kind.
func _ga_staan(waar: Dictionary) -> void: for id: String in waar: _ga(id, waar[id])
func _ga(id: String, waar: Vector2) -> void:
	var w := r.wereld
	if _dier(id) == null: return
	if await w.loop(id, Platen.van_plek(w.plek, waar)) and _hier(w) and _dier(id) != null: _dier(id).draai(3 if id == "speler" else 0)

## Naar een stuk van de plek waar geen `zoom` voor is in zijn .json. `meteen`: het doek is nog dicht.
func _van_dichtbij(waar: Array, meteen := false) -> void:
	if not r.op_plek(): return
	var q: Array = waar[1 if r.wereld.ruim() else 0]
	r.wereld.van_dichtbij(q[0], q[1], q[2])
	if not meteen: return
	r.wereld._zoom.x = r.wereld._zoom.z
	r.wereld._zet_camera()

# ------------------------------------------------------------------ op de kade: 1 tot en met 4

## De meeuw roept: het is ochtend. Stip is meteen wakker, want vandaag komen de zusjes. Nabil zegt goedemorgen; wie later terugkomt in het spel sliep hier niet, en hoort dat ook niet.
func _boot_1() -> void:
	var sliep: bool = _dier("maatje") != null and _dier("maatje").houding == "slaapt"
	if sliep:
		await r.pauze(0.7)
		r.grapje("meeuw")
		await r.pauze(0.5)
		if _dier("maatje") != null: _dier("maatje").houding = ""
		_doe("maatje", "juich", 900)
	var wakker := func() -> void:
		await r.pauze(0.6)
		if _dier("speler") != null and _dier("speler").houding == "slaapt": _dier("speler").houding = ""
	wakker.call()
	if sliep:
		await r.pauze(0.7)
		_kijk_naar("nabil")
		await r.groet("nabil", "sabaahoe_l_chajr")
		await r.zeg("goedemorgen_nabil")
	await _zeg("zusjes_komen_vandaag")
	_kijk(Vector2(200, 100))
	r.zoom("zee")
	await r.zeg("zie_je_die_bootjes")
	await _roep()

func _boot_2() -> void:
	if LADING.keys().all(r.is_af): return                    # het kind ging net weg toen het laatste binnen was
	_op_je_plek()
	r.zoom("zee")
	await r.zeg("daar_wacht_er_nog_een")
	await _roep()

## Het kind roept, en het bootje dat het oor hoorde vaart binnen.
func _roep() -> void:
	var over: Array = LADING.keys().filter(func(l: String) -> bool: return not r.is_af(l))
	if over.is_empty(): return
	var l := await r.roep_bootjes(over)
	if l == "": return
	_op_je_plek()
	_vaart_mee()
	var b := await r.vaart_binnen(l, LIGT[l], 2.8)
	if r.gestopt or not is_instance_valid(b): return
	r.kijk_naar_ons()
	if l == "noen": await _zusjes(b)
	_van_dichtbij(BIJ_DE_BOTEN)
	await r.pauze(0.3)
	if r.gestopt: return
	r.af(l)
	r.zeg("yara_onze_koffer" if l == "noen" else "wat_zit_eronder")      # dat klinkt nog als het kind er al op mag tikken

## Jij en Stip gaan weer op jullie eigen plek staan. Tikte het kind op de poort, dan liepen jullie daarheen, en dan sprongen de zusjes vlak voor jullie neus aan wal.
func _op_je_plek() -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null: r.loop(id, id)

## Vaart het bootje binnen, dan gaat het beeld mee naar de kade, tot daar waar je ziet wat er aan dek ligt.
func _vaart_mee() -> void:
	var w := r.wereld
	while _hier(w) and w._zoom.z > 1.0: await r.get_tree().process_frame
	if _hier(w): _van_dichtbij(BIJ_DE_BOTEN)

## 2. Ze springen aan wal.
func _zusjes(b: Bootje) -> void:
	r.hoor("giechel")
	await r.springt("zusjes", b.dek(), "kade")
	if r.gestopt or not is_instance_valid(b): return
	b.lading = "koffer"
	r.reis.haven.binnen["kade/noen"]["lading"] = "koffer"
	_kijk(_dier("noera").voet(), ["speler", "maatje", "nabil"])
	_van_dichtbij(BIJ_DE_ZUSJES)
	await r.groet("zusjes", "marhaban")
	await _zeg(["noera_ik_ben_noera", "yara_ik_ben_yara", "noera_bij_oma"])

func _koffer() -> void:
	var b := _boot("noen")
	if b == null: return
	b.hop()
	r.zoom("")
	await r.uitladen(b)
	await r.tot(func() -> bool: return r._spreekt != "yara_onze_koffer", 4.0)      # wie vlug tikt hoort haar nog uitpraten, en ziet haar ook
	_doe("yara", "juich", 700)
	await _zeg("nabil_baba_komt_vanavond")

## 3. Het kind trekt het doek eraf. Eronder ligt een bankje, en dat blijft zolang bij Nabil.
func _doek() -> void:
	var b := _boot("raa")
	if b == null or b.lading == "leeg": return
	r.zoom("")
	_op_je_plek()                                            # stond je bij Nabil, dan komt het bankje op jouw plek neer
	r.hoor("doek")
	b.lading = "bankje"
	b.hop()
	r.wereld.deeltjes().strooi("ster", b.dek(), 8, 12.0)
	await r.pauze(0.7)                                       # eerst zie je op de boot wat het is
	if r.gestopt or not is_instance_valid(b): return
	await r.uitladen(b, "bankje")
	_doe("nabil", "schrik", 500)
	for id: String in ["speler", "maatje"]: _doe(id, "schrik", 400)
	await r.pauze(0.3)
	await _zeg("nabil_bankje_op_een_boot")

## Wat de zusjes over het bankje zeggen kan pas als ze er allebei zijn. Dan 4: van de heuvel klinkt een toeter, en weg zijn ze.
func _hut() -> void:
	await _zeg(["yara_voor_onze_hut", "nabil_waar_is_die_hut", "noera_die_zoeken_we_nog"])
	if r.gestopt: return
	r.kijk_naar("poort")
	_kijk(r.wereld.vlak_van("poort").get_center())
	await r.laat_horen("toeter_pfff")
	if r.gestopt: return
	await r.zeg("hoor_je_dat_rana")
	r.open("heuvel")
	await r.samen([r.groet.bind("zusjes", "hajjaa"), func() -> void:      # ze roepen het nog als ze al rennen
		await r.pauze(0.5)
		r.hoor("hoeven", -6.0)
		await r.loopt("zusjes", "heuvel")])
	if r.gestopt: return
	r.zet("zusjes", "heuvel/muur")
	r.zet("rana", "heuvel/rana_karretje")

# ------------------------------------------------------------------ op de heuvel: 1 en 2, Rana

## Er steekt een staart achter het karretje uit. Wie dat is mag het kind zelf uitzoeken.
func _staart() -> void:
	r.kijk_naar("karretje")
	_kijk(KARRETJE, ["noera", "yara"])
	await r.pauze(0.3)
	r.zeg("wie_staat_daar")                                  # het kind mag al tikken

func _karretje() -> void:
	await r.springt("rana", "karretje", "rana_muur")

func _rana() -> void:
	r.kijk_naar_ons()
	for id: String in ["noera", "yara", "speler", "maatje"]: _doe(id, "schrik", 450)
	await r.groet("rana", "anaa_hoenaa")
	await _dansen()
	await _zeg(["rana_toeter_mee", "weet_baba_dat"])
	await r.samen([_zeg.bind("rana_niet_verder_vertellen"), _hoort_niemand_het])
	if r.gestopt: return
	# 2. Een tuin!
	await _zegt_zo("rana", "wijs", 3, "rana_een_tuin")
	await r.loopt("rana", "rana_deur")
	r.grapje("tuindeur")
	if _dier("rana") != null: _dier("rana").opdracht("spring", true)
	await r.pauze(0.8)
	r.loopt("rana", "rana_muur")
	r.beeld("kasraam", "kasraam#schaduw", true)
	r.kijk_naar("kasraam")
	_kijk(RAAM, DRIE)
	await r.zeg("er_is_iemand_thuis")
	r.zeg("veeg_het_raam")                                   # het kind mag al tikken

func _hoort_niemand_het() -> void:
	for kant: int in [3, 0, 3, 0]:
		await r.pauze(0.3)
		if _dier("rana") != null: _dier("rana").draai(kant)

## De drie zusjes dansen om elkaar heen: een rondje, met sprongetjes, en dan staan ze weer op hun eigen plek.
func _dansen() -> void:
	r.hoor("giechel")
	if Hoofd.rust or not r.op_plek(): return
	var w := r.wereld
	for id in DRIE: if _dier(id) != null: _dier(id).houding = "juich"
	var t := w.create_tween()
	t.tween_method(func(q: float) -> void:
		for id in DRIE:
			var d := _dier(id)
			if d == null or d.loopt(): continue
			var hoek: float = IN_DE_KRING[id] + q * TAU
			var px: Vector2 = KRING["midden"] + Vector2(cos(hoek) * KRING["ver"].x, sin(hoek) * KRING["ver"].y * minf(1.0, minf(q, 1.0 - q) * 6.0))
			d.draai(d.richting(px - d.voet(), d.kijkt))
			d.zet_neer(Platen.van_plek(w.plek, px))
			d.offset_lucht = Vector2(0.0, -absf(sin(q * TAU * 2.0 + hoek)) * 5.0), 0.0, 1.0, KRING["s"])
	await r.tot(func() -> bool: return not t.is_running(), 4.0)
	if not _hier(w): return
	for id in DRIE:
		var d := _dier(id)
		if d == null: continue
		d.offset_lucht = Vector2.ZERO
		d.houding = ""
		d.zet_neer(w.staplek(id + "_muur"))
		d.draai(0)

# ------------------------------------------------------------------ 3 en 4: het raam

func _raam() -> void:
	r.zoom("kasraam")
	await r.pauze(0.45)
	var weer_gewoon := func() -> void:                       # achter het raam zakt het beeld terug: dan komen de lichtjes echt van de toren
		await r.pauze(0.4)
		r.zoom("")
		r.beeld("kasraam", "kasraam#wit")
		await r.pauze(0.8)
		if r.op_plek() and is_instance_valid(r.vlak): r._leg_vlak()
	weer_gewoon.call()
	if not await r.veeg(TAA, {"beeld": "ruit/theeblad", "zinnen": ["begin_groene_pijl"], "romp": ["een_theeblad"], "af": ["stip_stip_twee_glazen"]}): return
	await r.zeg(["die_ken_ik", "hij_heet_taa", "hij_zegt_t", "roep_zijn_naam"])
	await r.nazeggen(TAA)
	await r.ruit_poot()
	await r.thuis(TAA)
	r.grapjes["kasraam"] = r.veeg_vrij
	r.kijk_naar_ons()
	await r.zeg("taa_is_thuis")
	if r.gestopt or r.is_af("tak"): return
	r.af("raam")
	r.beeld("tak", "tak#wiebel", true)
	r.hoor("blaadjes")
	r.kijk_naar("tak")
	_kijk(Vector2(130, 130), DRIE)
	r.zeg("iemand_in_die_bes")

# ------------------------------------------------------------------ 5 en 6: de worm in de bes

func _tak() -> void:
	if not r.is_af("raam"): await r.zeg("iemand_in_die_bes")      # het kind begon hier: dan zei Stip dat nog niet
	r.zoom("tak")
	await r.pauze(0.4)
	if r.gestopt: return
	var eruit := func() -> void:
		await r.pauze(0.85)                                  # nu komt hij los, en is de bes leeg
		r.beeld("tak", "tak#zonder")
	eruit.call()
	await r.verschijn(WAAW, "tak")
	await r.zeg(["hij_heet_waaw", "hij_zegt_w", "mond_rond", "roep_zijn_naam"])
	await r.nazeggen(WAAW)
	if r.gestopt or not is_instance_valid(r.figuur): return
	r.hoor("roets", -4.0)                                    # hij glijdt van de tak, en landt op de muur
	await r.figuur.vlieg(Vector2(r.kade["tak"]["muur"][0], r.kade["tak"]["muur"][1]), 0.7)
	if r.gestopt or not is_instance_valid(r.figuur): return
	r.hoor("plop")
	r.figuur.doe("stuiter")
	await r.pauze(0.5)
	await r.naar_het_vlak()
	r.zoom("")
	if (await r.schrijf(WAAW, "los", "gleuf", ["eerst_zijn_dikke_kop"])).is_empty(): return
	r.hoor("letter_waaw")
	await r.zeg(["waaw_is_thuis", "roep_zijn_naam"])
	await r.meeroepen(WAAW)
	await r.thuis(WAAW)
	r.grapjes["tak"] = _bes
	r.zoom("tak")                                            # klein is niet niks, maar hij is wel erg klein
	await r.roep._zoom_klaar()
	await r.samen([r.kleintje.bind("tak", "kleintje"), r.zeg.bind("kijk_een_kleintje")])
	await r.pauze(0.3)
	r.zoom("")
	r.kijk_naar_ons()
	if r.gestopt or r.is_af("raam"): return
	r.af("tak")
	r.kijk_naar("kasraam")
	r.zeg("veeg_het_raam")

# ------------------------------------------------------------------ 7: de toeter

func _toeter() -> void:
	await r.springt("rana", "rana", "rana_toeter")           # ze staat naast de bal, en knijpt erin
	r.grapje("toeter")
	await r.pauze(0.6)
	r.toeter("baa", false, "krul")
	await r.toeter_pfff()
	await _zeg("rana_alleen_maar_pfff")
	if r.gestopt: return
	var van: Vector2 = r.wereld.ding_px("kleintje")
	await r.klank("klank_baa")                               # zonder teken zegt hij alleen "b". Dan komt het teken
	if r.gestopt: return
	r.toon_ding("kleintje", false)
	await r.kleintje(van, r.toeter_in_beeld(), true)
	_schrikt_van_boe()
	if not await r.toeter_streepje("gleuf", ["kleintje_krult_zich_op"]): return
	if r.toeter_in_beeld() != null: await r.zeg_met_licht("krul_is_de_oe", r.toeter_in_beeld().vlak.bord, 0)
	if not await r.toeter_lang(): return
	await _zeg("rana_net_een_koe")
	r.hoor("koe")                                            # ver weg zegt er een iets terug
	await r.pauze(1.0)
	if r.toeter_in_beeld() != null: await r.zeg_met_licht("waaw_maakt_lang", r.toeter_in_beeld().vlak.bord, 0)
	r.toeter_weg()
	if r.gestopt: return
	r.beeld("kleintje", "kleintje#0")
	_ga_staan(VOOR_DE_DEUR)                                  # vast bij de deur, naast elkaar: Stip stond er straks achter jou
	await r.springt("rana", "rana", "rana_muur")
	await r.tot(func() -> bool: return not r.op_plek() or not ["speler", "maatje"].any(func(id: String) -> bool: return _dier(id) != null and _dier(id).loopt()), 2.0)
	_nu_de_deur()
	r.kijk_naar("tuindeur")
	_kijk(DEUR, DRIE)
	r.zeg("nu_de_deur")

## Boe! Iedereen springt omhoog. De toeter staat voor de dieren: daarom springt ook wat je ernaast ziet, de kop van Stip en alles op je tas.
func _schrikt_van_boe() -> void:
	if not await r.tot(func() -> bool: return r._spreekt == "stuk_boe" or r._stap != "toeter") or r._spreekt != "stuk_boe": return
	r.paneel.hoofd.hop(12.0)
	for wat: String in Staat.gegevens["thuis"].map(func(l: String) -> String: return "speld/" + l) + Staat.tas.map(func(d: String) -> String: return "tas/" + d): r.paneel.hup(wat)
	if r.op_plek(): for id: String in r.wereld.dieren(): if not _dier(id).loopt(): _dier(id).opdracht("spring", true)

# ------------------------------------------------------------------ 8: het bord van de deur

func _deur() -> void:
	r.toeter_weg()                                           # het kind speelde er nog op, en tikte ernaast
	r.hoor("klop")                                           # je klopt aan: zo doet een tik meteen iets, ook als Stip nog praat
	r.kijk_naar("tuindeur")
	_ga("maatje", VOOR_DE_DEUR["maatje"])                    # kwam het kind net terug in het spel, dan staat ze waar jij nu bent
	await r.fluister(WOORD, "tuindeur")

## Elke letter die er staat is bewaard: wie wegging gaat daar verder.
func _bord() -> void:
	if not _net("deur"): await r.fluister(WOORD, "tuindeur")
	var al := range(3).filter(func(i: int) -> bool: return r.is_af("letter_%d" % i)).size()
	if not await r.schrijf_bord(WOORD, {"wie": ["tas", "kind", "kind"], "hulp": "pijlen", "zinnen": [[], ["waaw_geen_hand"], []], "al": al, "na": func(i: int) -> void: r.af("letter_%d" % i)}): return
	if await r.lees(WOORD, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("moerbeien")      # die blijft hangen tot Stip zegt wat het is
	await r.zeg("toet_moerbeien")
	await r.zeg("rana_ik_dacht_een_toeter")                  # en iedereen blijft naar de deur kijken: draait het konijn zich om, dan hangt haar plank voor zijn ogen
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("tuindeur")
	r.beeld("tuindeurbord", "tuindeurbord#licht")
	r.hoor("lantaarn")
	r.grapjes["tuindeurbord"] = r.lees_bord.bind(WOORD)

# ------------------------------------------------------------------ 9: thee

func _open() -> void:
	_ga_staan(VOOR_DE_DEUR)
	_van_dichtbij(BIJ_DE_DEUR)
	await r.pauze(0.5)
	r.hoor("poort_open")
	r.beeld("tuindeur", "tuindeur#kier")
	await r.pauze(0.45)
	r.beeld("tuindeur", "tuindeur#open")
	r.zet("tuinman", "tuinman", {"plaat": "tuinman@thee"})
	_kijk(DEUR, ["speler", "maatje"] + DRIE)
	await r.pauze(0.5)
	r.hoor("glazen", -4.0)
	# hij verwachtte er een, en er staan er vijf. Zonder naam krijg je hier geen water: eerst een naam dus, en dan ben je welkom
	await r.zeg(["groet:tuinman:man_antoem", "wie_zijn_jullie_vraagt_hij"])
	for q: Array in [["rana", "anaa_ranaa"], ["tuinman", "ahlan_wasahlan"]]:
		_kijk_naar(q[0])
		await r.groet(q[0], q[1])
	if r.gestopt: return
	Platen.ding("tuin", "glas#vol")                          # vast klaar: het komt van de volgende plek
	r.houding("tuinman", "wijs")                             # hij houdt je er een voor
	r.zeg("tuinman_bezoek")

## Het tweede glas is voor jou: het kind pakt het aan, en jullie drinken samen.
func _thee() -> void:
	var t := _dier("tuinman")
	var jij := _dier("speler")
	if t == null or jij == null: return
	var van: Vector2 = t.voet() + ZIJN_GLAS
	_ga("maatje", VOOR_DE_DEUR["maatje"])                    # tikte het kind eerst nog op een ander, dan stond ze anders voor jouw neus
	r.zet("tuinman", "", {"plaat": "tuinman", "houding": ""})
	await r.wereld.loop("speler", Platen.van_plek(r.wereld.plek, VOOR_DE_DEUR["speler"]))
	if not r.op_plek(): return
	jij.draai(3)
	var glas := _glas(van)
	r.hoor("zwiep", -6.0)
	await _glas_vliegt(glas, jij.voet() + JOUW_GLAS)
	await r.tot(func() -> bool: return r._spreekt != "tuinman_bezoek", 4.0)      # wie vlug tikt heeft zijn glas al, en hoort hem nog uitpraten
	r.hoor("glazen")
	_sta("tuinman", "hapA")
	await r.pauze(0.5)
	for keer in 2:
		_sta("tuinman", "hapB")
		_doe("speler", "hap%d" % (keer + 1), 520)
		r.hoor("slok", -3.0)
		await r.pauze(0.5)
		_sta("tuinman", "hapA")
		await r.pauze(0.2)
	if is_instance_valid(glas):
		glas.texture = Platen.ding("tuin", "glas#leeg").tex
		glas.offset = Platen.ding("tuin", "glas#leeg").schuif
	_sta("tuinman", "")
	_doe("speler", "blij", 800)
	await r.pauze(0.5)
	if is_instance_valid(glas): glas.queue_free()

func _glas(waar: Vector2) -> Sprite2D:
	var q := Platen.ding("tuin", "glas#vol")
	var s := Sprite2D.new()
	s.texture = q.tex
	s.centered = false
	s.offset = q.schuif
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.position = waar
	s.z_index = r.wereld.VOOR + 5
	r.wereld.toneel().add_child(s)
	return s

func _glas_vliegt(glas: Sprite2D, naar: Vector2) -> void:
	if Hoofd.rust: return
	var van := glas.position
	var t := glas.create_tween()
	t.tween_method(func(q: float) -> void: glas.position = (van.lerp(naar, q) - Vector2(0.0, sin(q * PI) * 16.0)).round(), 0.0, 1.0, 0.5)
	await r.tot(func() -> bool: return not t.is_running(), 1.5)

## De zusjes houden het niet meer: een voor een langs hem heen, de tuin in. Dan is het stil.
func _rennen() -> void:
	r.zoom("")
	if _dier("tuinman") != null: _dier("tuinman").draai(0)
	r.hoor("giechel")
	var weg := func(wie: String, na: float) -> void:
		await r.pauze(na)
		r.hoor("hoeven", -8.0)
		await r.loopt(wie, "tuin")
	await r.samen([weg.bind("noera", 0.0), weg.bind("yara", 0.45), weg.bind("rana", 0.9), func() -> void:
		await r.pauze(1.1)
		_sta("tuinman", "schrik")
		await r.zeg("tuinman_niet_rennen")])
	r.houding("tuinman", "")
	if _dier("tuinman") != null: _dier("tuinman").draai(1)      # hij kijkt ze na
	await r.pauze(1.3)
	if r.gestopt: return
	_kijk(DEUR, ["speler", "maatje"])
	await r.pauze(0.5)
	if _dier("maatje") != null: _dier("maatje").draai(0)
	await r.zeg("waar_zijn_ze_nou")

# ------------------------------------------------------------------ klaarzetten

static func vooruit() -> Array[Callable]:
	var zee: Dictionary = Platen.punten("kade")["boot"]
	var heuvel := Platen.punten("heuvel")
	var uit := Reis.vooruit(["kade", "heuvel"], ["nabil", "noera", "yara", "rana", "tuinman", "tuinman@thee"])
	for l: String in LADING: uit.append(func(bij: Control) -> void:
		for lading: String in [LADING[l], "koffer", "leeg"]:
			var b := Bootje.maak(l, zee)
			b.lading = lading
			b.doek = false
			b.wakker = true
			bij.add_child(b))
	uit.append(func(bij: Control) -> void:
		for q: Array in [[WOORD, "tuindeur"], ["baa", "leitje"]]:
			var o := Opschrift.maak(q[0], heuvel["borden"][q[1]])
			bij.add_child(o)
			o.wakker(true))
	uit.append_array(load("res://kern/regie/tuinwerk.gd").vooruit(["veeg:" + TAA]))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(WAAW, float(heuvel["tak"]["hoog"]))))
	uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(WAAW, "los", "gleuf"))
	for l: String in [TAA, WAAW]: uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(l + "_los", hoog))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit(["toeter:baa:krul", WOORD]))
	for stand: String in ["dof", "goud"]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(WOORD, [stand, stand, stand]))
	for q: Array in [["licht", "moerbeien"], ["spul", "tas/koffer"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(q[0], q[1]).tex
		bij.add_child(t))
	for namen: Array in [["bootje_vaart", "bootje_aan", "giechel", "krijs"], ["toeter_pfff", "toeter_kort", "toeter_lang", "koe"], ["poort_open", "glazen", "slok", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
