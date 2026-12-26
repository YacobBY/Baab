# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 5. Het dak bij nacht: schrijf groot. Wat er gebeurt staat in docs/VERHAAL.md; elke taak hieronder is een stap daaruit, en na elke taak kan een kind stoppen.
## Het speelt op het dak, en het laatste stuk op de kade. Allebei in het donker. De taken gaan vanzelf, behalve drie: het kind tikt op de pet boven het muurtje, kiest een pot verf, en
## pakt het briefje. Dan kan het ook rondkijken, en op de toeter spelen.

const LETTERS: Array[String] = ["baa", "noen", "raa", "alif"]      ## zo vraagt Stip ze; het kind mag ze ook anders om schrijven
const VRAAG := {"baa": "eerst_baa", "noen": "nu_noen", "raa": "nu_raa", "alif": "en_alif"}
const ROEP: Array[String] = ["alif", "raa", "baa", "noen"]         ## zo komen de bootjes aan de beurt als het oor niet kiest
## Welk bootje waar wacht en ligt. Van rechts naar links staan de zeilen dan op zee en aan de kade zo: Noen, Baa, Raa, Alif. Dat is geen woord, ook niet als er al een paar
## binnen zijn, en nooit staat er Raa met Baa erachter, of Baa, Alif, Raa (gereedschap/woorden/grof.txt). test_h5_borden.gd kijkt het na.
const OP_ZEE := {"noen": 0, "baa": 2, "raa": 3, "alif": 1}
const AAN_DE_KADE := {"noen": 2, "baa": 0, "raa": 3, "alif": 1}
const POTTEN: Array[String] = ["verfpot_1", "verfpot_2", "verfpot_3"]
const ZEE := Vector2(110, 192)         ## kunstpixels van het dak: daar kijken ze naar ...
const LUCHT := Vector2(135, 90)        ## ... en hier schrijft het kind
const HEUVEL := Vector2(262, 77)       ## op de kade: de tweede deur, ver weg
const PET := 15.0                      ## kunstpixels: zoveel van zijn pet en zijn oren steekt er eerst boven het muurtje uit
## Hier staan jullie op het dak, in kunstpixels. Op de gewone plek van Stip staat het theeblad: daar stond ze er middenin.
const NAAST_HET_BLAD := {"speler": Vector2(188, 291), "maatje": Vector2(148, 294)}
const OP_DE_KADE := {"speler": Vector2(206, 256), "maatje": Vector2(161, 246)}      ## en op de kade: naast Baba, en als het beeld nog bij je eigen bord is, op een telefoon net erbuiten
## Van dichtbij op de kade: [keer, x in het midden, zoveel kunstpixels boven uit beeld]. Eerst op een telefoon, dan op een tablet.
const BIJ_ZIJN_KRUK := [[2.0, 67.5, 92.0], [1.4, 67.5, 162.0]]      ## je eigen bord, en Nabil eronder op zijn kruk
const BIJ_DE_HEUVEL := [[2.0, 202.5, 20.0], [2.0, 202.5, 20.0]]     ## de bootjes, en ver weg de tweede deur

var r: Regie
var stad: Stadslichtjes
var lantaarns := {}                    ## letter -> Lantaarn: dat bootje weet nog niet waar de haven is
var gat: Kijkgat                       ## alles achter het muurtje: daar is ...
var nabil: Kijkgat.Stuk                ## ... Nabil, tot aan zijn ogen
var zijn_bord: Kijkgat.Stuk            ## het bord in zijn slurf
var papier: Papier                     ## het briefje, zolang het nog op het theeblad ligt
var _wipt: Tween                       ## zijn pet wipt af en toe op, tot het kind erop tikt
var _duikt := false                    ## het kind tikte op hem: hij speelt kiekeboe

func speel(regie: Regie) -> void:
	r = regie
	r.avond = true
	for waar: String in ["dak", "kade"]: r.reis.waar_zin[waar] = ""      # "Kijk eens op het dak" is hier gewoon de eerste hint: ergens anders kan het kind niet zijn. En naar de kade brengt het verhaal het zelf
	r.plekken = {"dak": _dak, "kade": _kade}
	if r.van_voren():
		r.zet("baba", "dak/baba")
		r.zet("rana", "dak/rana")
		for q: Array in [["hut", "hut#vast"], ["hutbord", "hutbord#licht"], ["roepbord", "roepbord#licht"], ["theeblad", "theeblad"], ["kussens", "kussens"]]: r.beeld("dak/" + q[0], q[1])
		r.zet("nabil", "kade/nabil_kruk", {"plaat": "nabil@kruk"})
		for q: Array in [["poort", "poort#open"], ["poortbord", "poortbord#licht"], ["krukbord", "krukbord#licht"]]: r.beeld("kade/" + q[0], q[1])
	await r.begin("dak")
	await r.taken([
		r.taak("lucht", "dak", "vanzelf", _lucht),
		r.taak("boten", "dak", "vanzelf", _boten).na("lucht"),
		r.taak("rana_slaapt", "dak", "vanzelf", _rana_slaapt).na("boten"),
		r.taak("plof", "dak", "vanzelf", _plof).na("rana_slaapt").tenzij(r.is_af.bind("nabil")),
		r.taak("nabil", "dak", "tik:rand", _nabil_komt).na("plof").zegt("wie_staat_daar").anders_vanzelf(),
		r.taak("verf", "dak", "vanzelf", _verf).na("nabil"),
		r.taak("bord", "dak", "vanzelf", _bord).na("verf"),
		r.taak("dank", "dak", "vanzelf", _dank).na("bord"),
		r.taak("papiertje", "dak", "vanzelf", _papiertje).na("dank").tenzij(r.is_af.bind("briefje")),
		r.taak("briefje", "dak", "tik:theeblad", _briefje).na("papiertje").zegt("een_briefje").gloeit().anders_vanzelf(),
		r.taak("poort", "kade", "vanzelf", _poort).na("briefje").brengt(),
		r.taak("nacht", "kade", "vanzelf", _nacht).na("poort"),
	])
	await r.slot()

# ------------------------------------------------------------------ de plekken

func _dak() -> void:
	Geluid.sfeer("nacht")
	r.opschrift("hut", "ranaa", "alles")
	r.opschrift("roepbord", "baabaa", "alles")
	r.grapjes = {"toren": ["zie_je_dat_raam"], "rand": ["best_hoog"], "nest": _nest, "toeter": _op_de_toeter, "hutbord": _leest_zich_voor.bind("hutbord", "ranaa"),
		"roepbord": _leest_zich_voor.bind("roepbord", "baabaa")}
	if r.is_af("rana_slaapt"): _stil_bij_de_hut()
	stad = Stadslichtjes.maak(r.wereld, r.kade)
	stad.zijn_aan(LETTERS.filter(_is_thuis))
	Lantaarn.andere(r.wereld)                                # "nog vierentwintig varen in het donker": die zie je de hele nacht
	lantaarns.clear()
	for l in LETTERS: _zet_boot(l)
	nabil = null
	zijn_bord = null
	papier = null
	if r.is_af("nabil") and not r.is_af("dank"): _zet_nabil()
	elif r.is_af("plof") and not r.is_af("nabil"): _zet_pet()
	if r.is_af("papiertje") and not r.is_af("briefje"):
		_zet_papier(true)
		r.zoom("thee")
	var staan: Dictionary = r.wereld.plek["staan"]
	staan["stip_verfpot_1"] = staan["stip_verfpotten"]       # wijst Stip de eerste pot aan, dan staat ze bij de potten
	for wie: String in NAAST_HET_BLAD:
		var hier := Platen.van_plek(r.wereld.plek, NAAST_HET_BLAD[wie])
		staan["stip_blad_" + wie] = [hier.x, hier.y, 0]
		r.wereld.dier(wie).zet_neer(hier)
	for ding: String in POTTEN + ["rand", "theeblad"]: r.wereld.sta_bij(ding, r.wereld.staplek("stip_blad_speler"))      # je staat er al bij: liep je naar een pot toe, dan kwamen jullie voor het theeblad te staan
	for ding: String in ["rand", "theeblad"]: staan["stip_" + ding] = staan["stip_blad_maatje"]      # en Stip ook: van daar wijst ze ze aan zonder iets te bedekken

func _kade() -> void:
	Geluid.sfeer("nacht")
	var w := r.wereld
	r.toon_ding("pet", false)                                # die heeft Nabil op
	w.ding("poort")["licht"] = w._materiaal                  # achter de poort is het nu ook nacht: niets op het plein is een lamp
	w._beeld_nu(w.ding("poort"), true)
	r.geen_grapje("poort")
	r.opschrift("poort", "baab", "alles")
	r.opschrift("stad", "manaara")
	r.eigen_bord("nabil", "kruk")
	for l in LETTERS:
		r.reis.haven.binnen["kade/" + l] = {"nr": AAN_DE_KADE[l], "lading": "nacht"}
		r.zet_bootje(l, "nacht", AAN_DE_KADE[l], false)
	if not r.is_af("poort"): r.zet("baba", "kade/midden")
	for wie: String in OP_DE_KADE: if w.dier(wie) != null: w.dier(wie).zet_neer(Platen.van_plek(w.plek, OP_DE_KADE[wie]))
	if r.is_af("poort"): return
	_van_dichtbij(BIJ_ZIJN_KRUK)                             # het beeld zakt van het dak naar je eigen bord
	w._zoom.x = w._zoom.z
	w._zet_camera()

## Naar een stuk van de plek waar geen `zoom` voor is in zijn .json.
func _van_dichtbij(waar: Array) -> void:
	if not r.op_plek(): return
	var q: Array = waar[1 if r.wereld.ruim() else 0]
	r.wereld.van_dichtbij(q[0], q[1], q[2])

func _is_thuis(l: String) -> bool: return r.is_af("lucht_" + l)
func _punt(p: Array) -> Vector2: return Vector2(p[0], p[1])

## Noen neuriet, zoals op het plein. In de les niet, en ook niet terwijl het verhaal net iets laat zien: dan speelt alleen het ei.
func _nest() -> void:
	if r.bezig() or not r.wachten.wacht_nu: return r._zei_bij.erase("nest")
	var noen: LetterFiguur = await r.verschijn("noen", "nest", true)
	if noen == null or r.figuur != noen: return
	await r.naam_en_klank("noen", true)
	if r.figuur == noen: r.weg_met_figuur()

## De toeter is van het kind, ook 's nachts: wacht het verhaal op een tik, dan mag het er eerst letters op schrijven en blazen, zo lang het wil. Hij klinkt nu zacht (ui/toeter.gd), en
## Rana slaapt er gewoon doorheen.
func _op_de_toeter() -> void:
	r._zei_bij.erase("toeter")
	if not r.wachten.wacht_nu: return
	await r.toeter_vrij()
	if r.wachten.wacht_nu and r.is_af("rana_slaapt"): r.hoor("snurk", -4.0)

## Een bord dat licht geeft leest zichzelf voor, zo vaak als het kind wil. Hoort Baba zijn naam, dan zwaait hij.
func _leest_zich_voor(ding: String, woord: String) -> void:
	await r.lees_bord(woord)
	if r.gestopt: return
	r._zei_bij.erase(ding)
	if woord == "baabaa" and r.wachten.wacht_nu and _wie("baba") != null: _wie("baba").doe("wuif", 1200)

# ------------------------------------------------------------------ samen kijken en juichen

func _wie(id: String) -> Node2D: return r.wereld.dier(id) if r.op_plek() else null

## Iedereen die er staat kijkt hierheen (kunstpixels).
func _kijk(px: Vector2) -> void:
	if r.op_plek(): for n: Node2D in r.wereld.dieren().values(): if not n.loopt(): n.kijk_naar(px, true)

## En weer met hun neus naar het kind.
func _kijk_naar_ons() -> void:
	r.kijk_naar_ons()
	for q: Array in [["baba", 3], ["rana", 0]]: if _wie(q[0]) != null: _wie(q[0]).draai(q[1])

## Baba zegt iets, en iedereen kijkt naar hem. (Hij kijkt zelf naar jou zodra hij praat.)
func _kijk_naar_baba() -> void:
	var b := _wie("baba")
	if b != null: for n: Node2D in r.wereld.dieren().values(): if n != b and not n.loopt(): n.kijk_naar(b.voet())

func _juich(ms := 1000) -> void:
	_kijk_naar_ons()
	if r.op_plek(): for n: Node2D in r.wereld.dieren().values(): n.doe("juich", ms)

## Hij zegt dit, en doet er zolang iets bij: hij wijst, of houdt zijn kop scheef. Een doe() zou ophouden zodra hij begint te praten.
func _zegt_zo(wie: String, zo: String, zin: String) -> void:
	if r.gestopt: return
	var n := _wie(wie)
	if n != null:
		n.draai(3 if wie == "baba" else 0)
		n.houding = zo
	await r.zeg(zin)
	if is_instance_valid(n) and n.houding == zo: n.houding = ""

## Deze stukken tegelijk; verder als ze allemaal uit zijn.
func _samen(stukken: Array) -> void:
	var over := [stukken.size()]
	for f: Callable in stukken:
		var een := func() -> void:
			await f.call()
			over[0] -= 1
		een.call()
	await r.tot(func() -> bool: return over[0] <= 0, 15.0)

# ------------------------------------------------------------------ de hints bij het schrijven

const STIL_S: Array[float] = [9.5, 15.0]      ## s stil: dan komen ze vanzelf
## Een tik op Stip zegt waar het kind kan zien hoe het moet, en de tweede keer waar het op kan tikken (VERHAAL, "Hints"); dan `wijst` ze het aan. Wat ze daarna nog eens zegt is weer `vraag`.
func _met_hints(hints: Array, vraag: String, wijst: Callable, schrijf: Callable) -> Variant:
	if r.gestopt: return null
	var nr := [0, ""]
	var zeg := func() -> void:
		if nr[0] >= hints.size() or r._spreekt != "" or r._wacht["soort"] != "schrijf": return
		r.tussendoor([hints[nr[0]]])
		nr[0] += 1
		if nr[0] == hints.size(): wijst.call()
	var tik := func(wat: String) -> void: if wat == "ballon": zeg.call()
	var stil := func() -> void:
		if r.gestopt or r.vlak == null or not is_instance_valid(r.vlak): return
		if r._spreekt == "" and r._laatste in hints: r._laatste = vraag
		if nr[1] != r.vlak.teken:                            # een nieuwe letter: dan mag ze het weer zeggen
			nr[0] = 0
			nr[1] = r.vlak.teken
		if nr[0] < hints.size() and r.vlak.stilte() > STIL_S[nr[0]]: zeg.call()
	var paneel := r.paneel
	var boom := r.get_tree()
	paneel.getikt.connect(tik)
	boom.process_frame.connect(stil)
	var uit: Variant = await schrijf.call()
	boom.process_frame.disconnect(stil)
	if is_instance_valid(paneel): paneel.getikt.disconnect(tik)
	return uit

# ------------------------------------------------------------------ 1 tot 5: schrijf groot

func _lucht() -> void:
	if not LETTERS.any(_is_thuis):
		r.stap("donker")
		_kijk(ZEE)
		await r.zeg("het_is_donker")
		_kijk(_punt(r.kade["toren"]["top"]))
		await _zegt_zo("baba", "wijs", "baba_lichtjes_in_de_toren")
		_kijk(ZEE)
		await r.zeg("baba_ze_zien_ons_niet")
		_kijk_naar_ons()
		await r.zeg("baba_schrijf_groot")
	while not r.gestopt:
		var over := LETTERS.filter(func(l: String) -> bool: return not _is_thuis(l))
		if over.is_empty(): break
		r.stap("lucht_" + over[0])
		_kijk(LUCHT)
		var wie: Variant = await _met_hints(["hint_op_je_tas", "hint_tik_op_de_letter"], VRAAG[over[0]], func() -> void: r.paneel.hup("speld/" + str(r._wacht["wat"])),
			func() -> String: return await r.schrijf_een_van(over, "hoofd", "lucht", [VRAAG[over[0]]], ["en_zijn_lichtje"], ["baba_schrijf_groot"]))
		if wie == null or not wie in over: continue                         # gestopt; of iets haalde de lucht weg, en dan vraagt Stip het gewoon nog eens
		r.af("lucht_" + str(wie))
		await _komt_thuis(str(wie))

## De letter in de lucht roept zijn naam, op zee draait een lantaarn bij, en in de stad gaat hij overal aan.
func _komt_thuis(l: String) -> void:
	_juich()
	await r.klank("naam_" + l)
	if r.gestopt: return
	_kijk(ZEE)
	_draait_bij(l)
	if int(Woorden.letter(l)["puntjes"]) > 0:                # zijn lichtjes komen van de toren
		await _samen([stad.gaat_aan.bind(l), func() -> void:
			await r.pauze(0.7)
			r.sluit_vlak()
			await r.pauze(0.8)
			if l == "baa":
				if _wie("maatje") != null: _wie("maatje").doe("juich", 1500)
				await r.zeg("stip_stip_stip")])
	else:                                                    # hij heeft er geen: wat het kind schreef valt uiteen, en landt op de daken
		var huizen: Array = r.kade["stad"][l]
		stad._aan[l] = huizen.map(func(_p: Array) -> float: return 0.0)
		await r.strooi(huizen, false, func(nr: int) -> void: if is_instance_valid(stad): stad._aan[l][nr] = 0.01)
	r.sluit_vlak()
	_kijk_naar_ons()
	if l == "raa" and _wie("rana") != null:
		_wie("rana").doe("juich", 1800)
		await r.zeg("rana_mijn_letter")

# ------------------------------------------------------------------ de bootjes

func _boot(l: String) -> Bootje:
	for b in r.bootjes: if is_instance_valid(b) and b.letter == l: return b
	return null

## Een bootje zoals het er nu bij hoort: nog maar een lantaarn in de verte, op weg naar de haven, of binnen.
func _zet_boot(l: String) -> void:
	if _is_thuis(l):
		r.zet_bootje(l, "nacht", OP_ZEE[l], false)
		return
	lantaarns[l] = Lantaarn.maak(r.wereld, r.kade, l)

## Hij ziet ons: zijn lantaarn wordt een bootje, en dat komt dichterbij, met zijn letter op het zeil.
func _draait_bij(l: String) -> void:
	var b := r.zet_bootje(l, "nacht", OP_ZEE[l], false)
	if b == null: return
	var hier := b.position
	if is_instance_valid(lantaarns.get(l)):
		b.position = lantaarns[l].position
		lantaarns[l].queue_free()
	lantaarns.erase(l)
	r.hoor("lantaarn")
	b.maat = Lantaarn.VER
	await b.vaar([[hier.x, hier.y, float(r.kade["boot"]["maat"])]], 3.0)

func _boten() -> void:
	var over := ROEP.filter(func(l: String) -> bool: return not r.is_af("boot_" + l))
	_kijk(ZEE)
	r.zoom("zee")
	await r.zeg("daar_komen_ze")
	while not over.is_empty() and not r.gestopt:
		var l: String = await r.roep_bootjes(over)
		if l == "": break
		over = over.filter(func(q: String) -> bool: return q != l)
		_vaart_binnen(l)
		r.af("boot_" + l)
		await r.pauze(0.9)
	await r.tot(func() -> bool: return LETTERS.all(func(l: String) -> bool: return _boot(l) == null or _boot(l).position.is_equal_approx(_punt(r.kade["boot"]["lig"][OP_ZEE[l]]))), 5.0)
	r.zoom("")
	_juich()
	await r.pauze(0.6)

## Achter de huizen langs, naar zijn plek, met zijn lantaarn aan. Het verhaal wacht daar niet op.
func _vaart_binnen(l: String) -> void:
	r.reis.haven.binnen["dak/" + l] = {"nr": OP_ZEE[l], "lading": "nacht"}
	var b := _boot(l)
	if b == null: return
	r.hoor("bootje_vaart")
	await b.vaar(r.kade["boot"]["vaart"][OP_ZEE[l]], 2.6)
	r.hoor("bootje_aan")

# ------------------------------------------------------------------ 6: tellen, en slapen

func _rana_slaapt() -> void:
	await _tel("vier_letters_thuis", Staat.gegevens["thuis"], func(l: String) -> void: r.paneel.hup("speld/" + l))
	_kijk(ZEE)
	await _tel("vier_bootjes_binnen", _bootjes_op_een_rij(), func(l: String) -> void: if _boot(l) != null: _boot(l).hop())
	_kijk(ZEE)
	await r.zeg("nog_vierentwintig")
	_kijk_naar_ons()
	var n := _wie("rana")
	if n == null: return
	r.hoor("gaap")
	n.doe("gaapt", 1500)
	await r.pauze(1.3)
	await r.loopt("rana", "hut")
	if r.gestopt: return
	n = _wie("rana")
	if n != null: await n.ga(PackedVector2Array([r.wereld.staplek("rana_hut")]))      # tussen het laken en de deken, en daar kan niemand anders komen
	if r.gestopt: return
	r.zet("rana", "rana_hut", {"houding": "zit"})
	await r.pauze(0.5)
	r.hoor("wapper")
	r.beeld("hut", "hut#dicht")
	r.toon_ding("kussens", false)
	r.weg("rana")
	await r.pauze(0.7)
	r.beeld("hut", "hut#slaapt", true)
	r.hoor("snurk", -4.0)
	_stil_bij_de_hut()
	await r.pauze(1.0)

## Een tik op de hut: het laken blijft dicht, en je hoort haar slapen.
func _stil_bij_de_hut() -> void:
	r.geen_grapje("hut")
	r.grapjes["hut"] = func() -> void: r.hoor("snurk", -4.0)

## Stip telt op haar tenen, met een pootje erbij, een voor een op het rijtje af: dan kan een kind meetellen. Bij elke tel doet er een mee.
func _tel(zin: String, rij: Array, elk: Callable) -> void:
	if r.gestopt: return
	await _samen([r.zeg.bind(zin), func() -> void:
		var m := _wie("maatje")
		if m != null: m.houding = "wijs"                     # anders gaat ze er intussen uit zichzelf bij rondkijken, of snuffelen
		for l: String in rij:
			if r.gestopt or not is_instance_valid(m): return
			elk.call(l)
			r.hoor("letter_" + l)
			if m.heeft("teltA"): m.houding = "teltA"
			m.offset_lucht = Vector2(0, -4)
			await r.pauze(0.2)
			if not is_instance_valid(m): return
			if m.heeft("teltB"): m.houding = "teltB"
			m.offset_lucht = Vector2.ZERO
			await r.pauze(0.2)
		if is_instance_valid(m): m.houding = ""])

## Zoals je leest: de eerste is die waar je begint, net als op de tas.
func _bootjes_op_een_rij() -> Array:
	var rij := LETTERS.duplicate()
	rij.sort_custom(func(a: String, b: String) -> bool: return r.kade["boot"]["lig"][OP_ZEE[a]][0] > r.kade["boot"]["lig"][OP_ZEE[b]][0])
	return rij

# ------------------------------------------------------------------ 7: Nabil

## Hij hangt klaar, nog helemaal achter het muurtje.
func _hang_nabil() -> void:
	gat = Kijkgat.maak(r.wereld, r.kade["rand"]["hoofd"][1])
	nabil = gat.hang("nabil/rand#0", r.kade["rand"]["hoofd"])

## Boven het muurtje wipt een blauwe pet: wie staat daar? Zo wacht hij, tot het kind erop tikt.
func _zet_pet() -> void:
	_hang_nabil()
	r.zoom("rand")                                           # hij is klein, en het is donker
	r.grapjes["gekko"] = func() -> void: r.wachten.getikt("tik", "rand")      # die zit er vlak onder: wie daar tikt bedoelt de pet
	var weg: float = nabil.position.y
	nabil.position.y = weg - PET
	if Hoofd.rust: return
	nabil.position.y = weg
	_wipt = nabil.create_tween().set_loops()
	for q: Array in [[PET, 0.3], [PET, 1.3], [PET - 5.0, 0.16], [PET, 0.16], [PET - 5.0, 0.16], [PET, 0.16], [PET, 1.1]]:
		_wipt.tween_property(nabil, "position:y", weg - q[0], q[1])
	while r.op_plek() and _wipt != null and _wipt.is_valid():      # en af en toe een schittering, zoals bij alles waar het verhaal op wacht
		r.wereld.deeltjes().glans(_bij_nabil() + Vector2(randf_range(-26.0, 26.0), randf_range(6.0, 14.0)).round())
		await r.pauze(0.55)

## En daar is hij, tot aan zijn ogen.
func _zet_nabil() -> void:
	if not is_instance_valid(nabil): _hang_nabil()
	nabil.position = nabil.get_meta("kijkgat")
	r.laat_praten("nabil", _nabil_praat)
	if not r.praten.laatste.has("nabil"): r.praten.laatste["nabil"] = "nabil_niemand_schreef"      # was het spel even dicht, dan weet hij nog wat hij zei
	r.grapjes["rand"] = _kiekeboe
	var pot := Platen.van_plek(r.wereld.plek, r.wereld.ding(POTTEN[0])["px"])      # op een tablet ligt de balk over de rand van het dak: het beeld schuift op tot de potten er helemaal op staan
	r.wereld.plek["staan"]["potten"] = [pot.x, pot.y, 0]

## Zijn mond zie je niet: zijn oren flapperen.
func _nabil_praat(ja: bool) -> void:
	if not is_instance_valid(nabil): return
	var zo := "nabil/rand" if zijn_bord == null else "nabil/rand_pakt_blij"
	nabil.wissel(zo + "_praat" if ja else "nabil/rand#0" if zijn_bord == null else "nabil/rand_pakt#blij")

## Een tik op Nabil: weg is hij, en daar is hij weer. En dan zegt hij nog eens wat hij het laatst zei.
func _kiekeboe() -> void:
	if _duikt or zijn_bord != null or not is_instance_valid(nabil): return
	_duikt = true
	_weer_op_hun_plek()                                      # liep het kind net naar het muurtje, dan staan zijn oren voor Nabils gezicht
	r.hoor("plop")
	await gat.omlaag(nabil, 0.0, 0.16)
	await r.pauze(0.4)
	r.hoor("plop", -4.0)
	if is_instance_valid(nabil): await gat.omhoog(nabil, 0.0, 0.22)
	_duikt = false
	r._zei_bij.erase("rand")                                 # en nog eens, zo vaak het kind wil
	r.praten.getikt("nabil")

func _bij_nabil() -> Vector2: return _punt(r.kade["rand"]["hoofd"]) - Vector2(0, 16)

## Eerst hoor je hem komen. Dan zie je zijn pet.
func _plof() -> void:
	for i in 2:
		r.hoor("plof", -1.0 + i * 2.0)                       # een telefoontje geeft van zo'n doffe plof maar de helft: zachter hoor je hem daar niet boven de zee uit
		if r.op_plek(): r.wereld.beef(Vector2(0, 0.6), 0.3)
		await r.pauze(0.55)
	_kijk(_bij_nabil())
	if r.gestopt: return
	_zet_pet()
	await r.pauze(0.3)
	await r.zeg(["groet:baba:man_hoewa", "wie_staat_daar"])      # "wie is dat?": Baba vraagt het in het Arabisch, en Stip meteen in het Nederlands

func _nabil_komt() -> void:
	r.toeter_weg()                                           # het kind speelde er nog op, en tikte ernaast
	if not r.op_plek(): return
	if _wipt != null: _wipt.kill()
	if not is_instance_valid(nabil): _hang_nabil()
	r.grapjes.erase("gekko")
	_weer_op_hun_plek()
	_kijk(_bij_nabil())
	await gat.omhoog(nabil, nabil.position.y - nabil.get_meta("kijkgat").y, 0.6)
	if r.gestopt: return
	_zet_nabil()
	await r.zeg(["nabil_dat_bord", "nabil_slagtand", "nabil_niemand_schreef"])
	r.zoom("")
	_kijk_naar_baba()
	await r.zeg(["baba_een_bord_voor_nabil", "baba_van_mijn_leerling"])

# ------------------------------------------------------------------ 8: je eigen bord

func _verf() -> void:
	_kijk_naar_ons()
	for i in [2, 1, 0]: await _zet_pot_neer(POTTEN[i])
	if r.gestopt: return
	r.zeg("baba_kies_een_kleur")
	_potten_gloeien()
	var pot: String = await r.tik(POTTEN, ["hint_op_het_dak", "hint_drie_potten"], "baba_kies_een_kleur")
	if pot == "" or r.gestopt: return
	r.hoor("plop")
	r.toeter_weg()                                           # het kind speelde er nog op, en tikte ernaast op een pot
	for q in POTTEN: if q != pot: _pot_weg(q)

## Hij gaat weg met een wolkje: anders is hij er ineens niet meer.
func _pot_weg(pot: String) -> void:
	if r.op_plek(): r.wereld.deeltjes().strooi("stof", r.wereld.ding(pot)["px"], 6, 10.0)
	r.toon_ding(pot, false)

## Met een boogje uit Baba's poten.
func _zet_pot_neer(pot: String) -> void:
	if r.gestopt: return
	r.beeld(pot, pot)
	var b := _wie("baba")
	var d: Dictionary = r.wereld.ding(pot)
	if b != null and not Hoofd.rust:
		b.doe("wijs", 500)
		var van: Vector2 = b.voet() - Vector2(0, 14) - d["px"]
		var t := r.wereld.create_tween()
		t.tween_method(func(q: float) -> void: r.wereld.schuif_op(d, van * (1.0 - q) - Vector2(0, sin(q * PI) * 20.0)), 0.0, 1.0, 0.36)
		await r.pauze(0.36)
	r.hoor("klop")
	if r.op_plek(): r.wereld.deeltjes().strooi("stof", d["px"], 4, 9.0)
	await r.pauze(0.12)

## Alle drie, want ze zijn alle drie goed.
func _potten_gloeien() -> void:
	await r.tot(func() -> bool: return r._wacht["soort"] == "tik", 5.0)
	if r.op_plek(): r.wereld.gloei(POTTEN)

## De pot die er nog staat is de kleur die het kind koos.
func _pot() -> String:
	for pot in POTTEN: if r.reis.beelden.get("dak/" + pot, [""])[0] != "": return pot
	return POTTEN[2]

func _bord() -> void:
	var pot := _pot()
	await _doop_de_kwast(pot)
	if r.gestopt: return
	r.toon_bord("naab", ["weg", "weg", "weg"])
	r.bord.toon_plaatje("slagtand")
	await r.zeg("nabil_schrijf_je_slagtand")
	await r.fluister("naab")
	var staat: Variant = await _met_hints(["hint_het_bord_weet_het", "hint_tik_op_het_bord"], "nabil_schrijf_je_slagtand", _bord_wiebelt, func() -> bool: return await r.schrijf_bord("naab",
		{"hulp": "hoofd", "streepje": "hoofd", "kwast": EigenBord.pot(POTTEN.find(pot) + 1), "eigen": "nabil", "plaatje": "slagtand"}))
	if staat != true: return
	r.stap("bord_lezen")
	await r.lees("naab", false)
	if r.gestopt: return
	r.af("bord")                                             # het hangt er en is gelezen: wie nu weggaat ziet het straks in Nabils slurf
	await _neemt_het_aan()                                   # nog in dit stuk: voor het volgende begint gaat alles wat er groot in beeld staat weg

## Je kwast vliegt uit je tas naar de pot, en gaat er even in.
func _doop_de_kwast(pot: String) -> void:
	if r.gestopt: return
	_kijk(r.wereld.ding(pot)["px"])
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

# ------------------------------------------------------------------ 9: dank je

func _dank() -> void:
	if zijn_bord == null: await _neemt_het_aan()             # het kind kwam net terug in het spel
	if r.gestopt or not is_instance_valid(nabil): return
	_kijk(_bij_nabil())
	await r.zeg("nabil_naab_dat_ben_ik")
	_nabil_knikt()
	await r.zeg("groet:nabil:sjoekran")
	if _wie("maatje") != null: _wie("maatje").draai(0)       # dit zegt ze tegen jou
	await r.zeg(["dank_je_zegt_hij", "boven_zijn_kruk"])
	if r.gestopt: return
	gat._neem(zijn_bord)                                     # nu gaat ook het bord achter het muurtje
	r.hoor("plof", -9.0)                                     # en daar gaat hij weer
	await _samen([gat.omlaag.bind(nabil, 74.0, 0.8), gat.omlaag.bind(zijn_bord, 74.0, 0.8)])
	r.laat_praten("nabil")
	r.grapjes.erase("rand")
	if is_instance_valid(gat): gat.queue_free()
	nabil = null
	zijn_bord = null
	r.zoom("")
	_pot_weg(_pot())
	if r.op_plek(): r.wereld.plek["staan"].erase("potten")

## Dank je wel: een knikje, met bord en al.
func _nabil_knikt() -> void:
	if Hoofd.rust or r.gestopt: return
	for n: Node2D in [nabil, zijn_bord]:
		if not is_instance_valid(n): continue
		var hier := n.position.y
		var t := n.create_tween().set_trans(Tween.TRANS_SINE)
		for h: float in [5.0, 0.0, 3.0, 0.0]: t.tween_property(n, "position:y", hier + h, 0.2)

## Nabil steekt zijn slurf omhoog. Het grote bord wordt klein en gaat naar hem toe, en hij pakt het heel voorzichtig aan.
func _neemt_het_aan() -> void:
	await r.tot(func() -> bool: return not _duikt, 1.5)
	if r.gestopt or not is_instance_valid(nabil): return
	r.zoom("rand")                                           # achter het grote bord: straks zie je Nabil en wat hij krijgt van dichtbij
	await r.roep._zoom_klaar()
	if r.gestopt or not is_instance_valid(nabil): return
	r.hoor("slurf")
	_kijk(_bij_nabil())
	nabil.wissel("nabil/rand_pakt#0")
	var h: Array = r.kade["rand"]["hoofd"]
	var voet := Vector2(h[0] + 4, h[1] - 35)                 # het puntje van zijn slurf
	var b := r.bord
	r.bord = null                                            # Stip en haar plank gaan weg, en het bord blijft nog even van ons
	r.sluit_bord()
	if is_instance_valid(b) and not Hoofd.rust:
		b.tikbaar = false
		var klein: float = 50.0 * r.wereld.maat() / b.size.x
		var t := b.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		t.tween_property(b, "scale", Vector2(klein, klein), 0.9)
		t.tween_property(b, "position", r.wereld.op_scherm(voet - Vector2(0, 25)) - Vector2(b.size.x * 0.5, 0.0), 0.9)
		await r.pauze(0.9)
	if is_instance_valid(b): b.queue_free()
	if not r.op_plek(): return
	zijn_bord = Kijkgat.los(r.wereld, "nabil/bord", [voet.x, voet.y, 279])      # voor het nest en de toeter langs
	var letters := EigenBord.maak("nabil", {"midden": [0, -12], "breed": 42, "hoog": 18})
	letters.z_index = 1
	zijn_bord.add_child(letters)
	r.hoor("plop")
	nabil.wissel("nabil/rand_pakt#blij")
	r.wereld.deeltjes().strooi("ster", voet - Vector2(0, 14), 10, 22.0)
	await r.pauze(0.3)

# ------------------------------------------------------------------ 10: het briefje

## Liep het kind intussen ergens heen, dan lopen jullie weer naar je plek naast het theeblad: daar staan jullie niemand in de weg, en daar landt straks het briefje.
func _weer_op_hun_plek() -> void:
	await r.loop("speler", "stip_blad_speler")
	r.loop("maatje", "stip_blad_maatje")

## Het papiertje dwarrelt uit de toren, of het ligt er al.
func _zet_papier(ligt: bool) -> void:
	papier = Papier.new()
	papier.van = _punt(r.kade["toren"]["raam"])
	papier.naar = _punt(r.kade["theeblad"]["landt"])
	if ligt: papier._t = Papier.DUUR
	r.wereld.toneel().add_child(papier)

func _papiertje() -> void:
	_weer_op_hun_plek()
	_zet_papier(false)
	r.hoor("papier")
	_kijk(papier.van)
	await r.tot(func() -> bool: return papier.klaar, 6.0)
	if r.gestopt: return
	r.hoor("papier", -6.0)
	r.zoom("thee")                                           # het is maar klein, en daar moet het kind zo op tikken
	_kijk(papier.naar)
	await r.zeg("een_briefje")

## Het kind pakt het briefje van het blad: het komt groot in beeld.
func _briefje() -> void:
	r.toeter_weg()
	if not r.op_plek(): return
	_weer_op_hun_plek()
	var raam := _punt(r.kade["toren"]["raam"])
	var blad := _punt(r.kade["theeblad"]["landt"])
	if is_instance_valid(papier): papier.queue_free()
	r.zoom("")
	r.hoor("papier")
	var groot := Briefje.new()
	groot.r = r
	groot.van = blad
	r._boven.add_child(groot)
	groot.beweeg("ver", 0.5, Tween.TRANS_BACK)
	await r.pauze(0.3)
	_kijk(LUCHT)                                             # daar hangt het nu
	await r.pauze(0.5)
	if r.gestopt: return
	groot.hou_scheef()
	await _zegt_zo("baba", "kijk", "baba_kan_het_niet_lezen")      # zijn kop gaat ook scheef
	await _zegt_zo("baba", "sip", "baba_er_mist_te_veel")
	if r.gestopt: return
	groot.beweeg("opzij", 0.45, Tween.TRANS_QUAD)
	_kijk(raam)
	r.wereld.van_dichtbij(4.0, 33.75, 150.0)                 # het raam is klein, en het is donker: pas van heel dichtbij zie je wie daar zit
	var zwerm: Sprite2D = r.wereld.ding("zwerm")["s"]
	var laag := zwerm.z_index
	zwerm.z_index = r.wereld.ding("toren")["s"].z_index - 1      # de lichtjes vliegen zolang achter de toren langs: anders zit er steeds een voor het raam
	await r.zeg("wie_woont_daar")
	r.hoor("plop", -8.0)
	r.beeld("toren", "toren#duikt")
	await r.pauze(0.35)
	r.beeld("toren", "toren#0")
	await r.pauze(0.6)
	r.zoom("")
	await r.pauze(0.3)
	if r.gestopt: return
	zwerm.z_index = laag
	var van: Vector2 = r.wereld.van_scherm(groot.position)
	groot.queue_free()
	await r.krijg("briefje", van)
	_kijk_naar_ons()

# ------------------------------------------------------------------ 11 en 12: op de kade

func _poort() -> void:
	r.hoor("ster")
	r.wereld.deeltjes().strooi("ster", _punt(r.kade["borden"]["kruk"]["midden"]), 10, 20.0)      # daar hangt het
	if _wie("nabil") != null: _wie("nabil").doe("wuif", 1500)
	await r.pauze(1.8)
	if r.gestopt: return
	r.zoom("bord")
	r.toon_bord("baab", ["goud", "goud", "goud"])
	await r.zeg("lees_jij_hem_nog")
	await r.lees("baab", false)
	r.sluit_bord()
	r.zoom("")
	await r.loopt("baba", "stip_poort")
	if _wie("baba") != null:
		_wie("baba").draai(2)
		_wie("baba").doe("wijs", 1300)
	r.hoor("poort_toe")
	r.beeld("poort", "poort#kier")
	await r.pauze(0.7)
	r.beeld("poort", "poort#dicht")
	await r.pauze(0.5)

func _nacht() -> void:
	r.zoom("")
	_kijk_naar_baba()
	await r.zeg(["baba_morgen_zusjes", "baba_ook_een_bord"])
	_van_dichtbij(BIJ_DE_HEUVEL)                             # ver weg, en zo klein dat je hem anders niet ziet
	_kijk(HEUVEL)
	await r.pauze(0.5)
	r.hoor("lantaarn")
	r.beeld("heuveldeur", "heuveldeur", true)
	await r.pauze(1.7)
	r.zoom("")
	_kijk_naar_baba()
	await r.zeg(["groet:baba:toesbihoena_alaa_chajr", "goedenacht_baba"])      # welterusten, zegt hij tegen iedereen, en Stip zegt het terug
	_kijk_naar_ons()
	r.hoor("gaap")
	for id: String in ["maatje", "speler"]:
		if _wie(id) != null: _wie(id).houding = "slaapt"
		await r.pauze(0.7)
	r.hoor("snurk", -8.0)
	await r.pauze(1.2)

# ------------------------------------------------------------------ kleine dingen in de nacht

## Een papiertje dat uit de toren komt dwarrelen. Ligt het er, dan tilt de wind het af en toe even op: pak mij.
class Papier extends Sprite2D:
	const DUUR := 3.4
	const WAAIT := [1.6, 0.36]         ## s: zo vaak, en zo lang
	var van := Vector2.ZERO
	var naar := Vector2.ZERO
	var klaar := false
	var _t := 0.0
	var _ligt := 0.0                   ## s: zo lang ligt het er al
	func _ready() -> void:
		centered = false
		z_index = 4045
		_process(0.0)
	func _process(delta: float) -> void:
		_t = minf(DUUR, _t + delta) if not Hoofd.rust else DUUR
		var d := _t / DUUR
		_ligt = _ligt + delta if d >= 1.0 else 0.0
		var op := sin(clampf((fmod(_ligt, WAAIT[0]) - WAAIT[0] + WAAIT[1]) / WAAIT[1], 0.0, 1.0) * PI) if not Hoofd.rust else 0.0
		var q := Platen.plaat("spul", "papiertje#%d" % (int(_t * 5.0) % 4 if d < 1.0 else int(op > 0.3)))
		texture = q.tex
		offset = q.schuif
		position = (van.lerp(naar, smoothstep(0.0, 1.0, d)) + Vector2(sin(d * TAU * 2.0) * 26.0, -34.0 * sin(d * PI)) * (1.0 - d * 0.4) * float(d < 1.0) - Vector2(0.0, 4.0 * op)).round()
		klaar = d >= 1.0

## Het briefje van dichtbij: drie letters die slapen. Het zoekt elk beeld zijn plaats: draait het toestel, dan gaat het mee.
class Briefje extends Sprite2D:
	var r: Regie
	var van := Vector2.ZERO            ## daar lag het, in kunstpixels van de plek
	var ver := 0.0                     ## 1 = groot in beeld
	var opzij := 0.0                   ## 1 = het maakt plaats: nu gaat het om de toren
	var scheef := 0.0
	func _ready() -> void:
		texture = Platen.plaat("spul", "briefje").tex
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_process(0.0)
	func beweeg(wat: String, s: float, hoe: Tween.TransitionType) -> void:
		if Hoofd.rust: set(wat, 1.0)
		else: create_tween().tween_property(self, wat, 1.0, s).set_trans(hoe).set_ease(Tween.EASE_OUT)
	## Zo misschien? Of zo?
	func hou_scheef() -> void:
		if Hoofd.rust: return
		var t := create_tween().set_trans(Tween.TRANS_SINE)
		for h: float in [0.4, -0.4, 0.0]:
			t.tween_property(self, "scheef", h, 0.4)
			t.tween_interval(0.25)
	func _process(_delta: float) -> void:
		if not is_instance_valid(r) or not r.op_plek(): return      # het kind ging weg, en het doek doet er lang over
		var v := r.wereld.veilig()
		var onder := r.paneel.position.y
		var midden := Vector2(v.get_center().x + v.size.x * 0.08, v.position.y + (onder - v.position.y) * 0.27)
		position = r.wereld.op_scherm(van).lerp(midden.lerp(Vector2(v.position.x + v.size.x * 0.76, onder * 0.8), opzij), ver)
		scale = Vector2.ONE * PixelVak.PX * lerpf(0.36, lerpf(2.0, 1.1, opzij), ver)
		rotation = (1.0 - ver) * 0.5 + scheef

# ------------------------------------------------------------------ alvast klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var dak: Dictionary = Platen.punten("dak")
	var kade: Dictionary = Platen.punten("kade")
	var uit := Reis.vooruit(["dak", "kade"], ["baba", "rana", "nabil"], true)
	uit.append_array(Roepen.vooruit(LETTERS, dak, [["hut", "ranaa"], ["roepbord", "baabaa"]]))
	uit.append_array(Bordwerk.vooruit(["kwast", "toeter"]))
	for l in LETTERS:
		uit.append(func(bij: Control) -> void:               # zijn bootje, ver weg en aan de kade
			for punten: Dictionary in [dak, kade]:
				var b := Bootje.maak(l, punten["boot"])
				b.lading = "nacht"
				b.doek = false
				b.wakker = true
				bij.add_child(b))
		uit.append(func(bij: Control) -> void:               # en de lucht, zo groot als het beeld
			var v := TekenVlak.new()
			v.stijl = "lucht"
			v.vlak = false
			v.size = Vector2(bij.size.x, bij.size.y * 0.72)
			v.binnen = Rect2(Vector2.ZERO, v.size * Vector2(1.0, 0.62))
			bij.add_child(v)
			v.vraag(l, "los", "hoofd"))
	for q: Array in [["baab", "goud"], ["naab", "weg"], ["ranaa", "goud"], ["baabaa", "goud"]]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(q[0], Woorden.woord(q[0])["letters"].map(func(_l: Dictionary) -> String: return q[1])))
	for q: Array in [["figuren", "nabil/rand#0"], ["figuren", "nabil/bord"], ["spul", "briefje"], ["licht", "slagtand"], ["licht", "deur"]]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat(q[0], q[1]).tex
		bij.add_child(t))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["lichtjes_sliert", "lantaarn", "bootje_vaart", "bootje_aan", "gaap", "snurk", "wapper"]))
	uit.append(func(_bij: Control) -> void: Geluid.haal_vast(["plof", "klop", "blub", "slurf", "papier", "poort_toe", "kwast_streek", "einde"]))
	return uit
