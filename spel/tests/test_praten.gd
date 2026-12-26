# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## Dieren die praten en groeten, een ding dat fluistert, en wat een tik erop doet. In de rust-stand, met de olifant als Nabil.

var h: Hoofd
var r: Regie
var klonk: Array[String] = []
var ballon: Array[String] = []         ## alles wat er in de ballon stond
var _was := ""
var _bij := Callable()                 ## elke keer dat een stem uit is, met zijn id

func _begin(dieren := true) -> void:
	h = await hoofd()
	r = await RoepPlek.begin(h, dieren)
	klonk.clear()
	ballon.clear()
	_was = ""
	Geluid.stem_klaar.connect(_hoor)
	boom().process_frame.connect(_kijk)

func _hoor(id: String) -> void:
	klonk.append(id)
	if _bij.is_valid(): _bij.call(id)
func _kijk() -> void:
	if r == null or not is_instance_valid(r) or r.paneel == null or not is_instance_valid(r.paneel): return
	var t: String = r.paneel.tekst()
	if t != _was and t != "": ballon.append(t)
	_was = t

func _eind() -> void:
	Geluid.stem_klaar.disconnect(_hoor)
	boom().process_frame.disconnect(_kijk)
	h.stop_verhaal()
	await beelden(3)
	ruim_op()

## Een beeld per keer, tot Stip en de anderen zijn uitgepraat.
func _stil() -> void:
	for i in 200:
		await beelden()
		if r._spreekt == "" and r._tussendoor.is_empty(): return

func test_wie_is_wie() -> void:
	for wie: String in ["stip", "baba", "rana", "nabil", "nabil@kaal"]:
		waar(PratendPortret.figuren.has(wie), wie + " staat in figuren")
		waar(Platen.heeft("dieren", PratendPortret.plaat(wie) + "/rust/0"), wie + " heeft een plaat, desnoods die van de olifant")
	gelijk(PratendPortret.plaat("iemand"), "olifant", "wie er nog niet is")
	gelijk(PratendPortret.portret("iemand"), "", "geen portret")
	gelijk([PratendPortret.plaat("stip"), PratendPortret.portret("stip")], [Stipje.PLAAT, Stipje.PLAAT], "Stip heeft overal hetzelfde vel")
	var p := PratendPortret.new()
	p.zet("iemand", "blij")
	waar(not p._plaat.visible, "dan staat er niemand naast de ballon")
	p.zet("stip", "vraag")
	waar(p._plaat.visible, "en Stip wel, ook met een gevoel dat ze niet heeft")
	p.free()
	for id: String in Zinnen.alle(): waar(PratendPortret.figuren.has(Zinnen.van(id)["wie"]), "wie er praat in %s staat in figuren" % id)

func test_een_dier_praat() -> void:
	await _begin()
	var nabil: Node2D = r.wereld.dier("nabil")
	nabil.draai(2)
	var zag := []
	_bij = func(id: String) -> void: zag.append([id, r.paneel.hoofd.wie, nabil.houding, r.paneel.hoofd.praat])
	await r.zeg(["nabil_kan_niet_weg", "hallo_nabil"])
	gelijk(zag, [["nl/nabil_kan_niet_weg", "nabil", "praat", true], ["nl/hallo_nabil", "stip", "", true]], "eerst Nabil, dan Stip, elk met zijn eigen mond en zijn eigen portret")
	waar(nabil.kijkt in [0, 3], "hij keek op, naar jou: %d" % nabil.kijkt)
	gelijk([nabil.houding, ballon], ["", ["Ik kan niet weg.", "Hallo Nabil!"]], "daarna is hij stil")
	await _eind()

## Hij blijft zitten of staan zoals het verhaal hem neerzette, ook als hij praat.
func test_praten_met_zijn_rug_naar_ons() -> void:
	await _begin()
	var nabil: Node2D = r.wereld.dier("nabil")
	nabil.houding = "zit"
	nabil.draai(1)
	await r.zeg("nabil_kan_niet_weg")
	gelijk([nabil.houding, nabil.kijkt], ["zit", 1], "zit nog, en kijkt nog dezelfde kant op")
	await _eind()

## Staat Nabil met zijn rug naar ons bij een bord, dan kijkt hij om zolang hij praat, en daarna leest hij weer verder. Zijn mond gaat dan wel.
func test_omkijken_en_praten() -> void:
	await _begin()
	var nabil: Node2D = r.wereld.dier("nabil")
	for q: Array in [["achter_om", true], ["leest", true], ["achter_om", false], ["leest", false]]:
		var houding: String = q[0]
		r.praten.is_er = func(_id: String) -> bool: return q[1]      # met en zonder opname van die groet
		nabil.houding = houding
		nabil.draai(2)
		var zag := [""]
		_bij = func(_id: String) -> void: zag[0] = nabil.houding
		await r.zeg("nabil_kan_niet_weg")
		gelijk([zag[0], nabil.houding, nabil.kijkt], ["praat", houding, 2], houding + ": hij praat, en staat dan weer zo")
		var groet := []
		var kijk := func() -> void: if r._spreekt != "" and not nabil.houding in groet: groet.append(nabil.houding)
		boom().process_frame.connect(kijk)
		await r.groet("nabil", "aasif")
		boom().process_frame.disconnect(kijk)
		gelijk([groet, nabil.houding], [["praat", "achter_om"] if q[1] else ["achter_om"], houding], houding + ": ook als hij groet zie je zijn gezicht")
	await _eind()

## Wordt iemand afgekapt en komt er niets achteraan, dan staat zijn mond stil, op de plek en naast de ballon.
func test_wie_afgekapt_wordt() -> void:
	await _begin()
	var nabil: Node2D = r.wereld.dier("nabil")
	r.praten.begin("nabil", "nabil_kan_niet_weg")
	r.paneel.hoofd.praat = true
	r.praten.mond(true)
	gelijk(nabil.houding, "praat", "hij praat")
	r._wees_stil()
	gelijk([nabil.houding, r.paneel.hoofd.praat], ["", false], "en houdt zijn mond")
	await _eind()

## Loopt het kind midden in een losse taak weg, dan houdt alles op (`r.gestopt` is dan even waar). Ook dan gaat zijn mond meteen dicht.
func test_een_losse_taak_wordt_afgebroken() -> void:
	await _begin()
	var nabil: Node2D = r.wereld.dier("nabil")
	r.praten.begin("nabil", "nabil_kan_niet_weg")
	r.praten.mond(true)
	gelijk(nabil.houding, "praat", "hij praat")
	r.wachten.breekt = true
	r._houd_op()
	gelijk(nabil.houding, "", "en is meteen stil")
	r.wachten.breekt = false
	await _eind()

## Zegt een dier zelf iets nieuws terwijl het nog praatte, dan gaat zijn mond eerst dicht. Bij een groet bleef hij anders openstaan: zolang het zwaait blijft iedereen van zijn houding af.
func test_een_groet_door_zijn_eigen_zin_heen() -> void:
	await _begin()
	var nabil: Node2D = r.wereld.dier("nabil")
	for opname: bool in [true, false]:
		r.praten.is_er = func(_id: String) -> bool: return opname
		r.praten.begin("nabil", "nabil_kan_niet_weg")
		r.praten.mond(true)
		gelijk(nabil.houding, "praat", "hij praat")
		await r.groet("nabil", "marhaban")
		gelijk(nabil.houding, "", "en na zijn groet is hij stil")
	await _eind()

## Na een fluistering of een groet zegt een letter of een bord weer het Arabisch: dan beweegt de mond van een ander niet mee.
func test_wie_het_arabisch_zegt() -> void:
	await _begin()
	for f: Callable in [r.fluister.bind("ranaa", "nabil"), r.groet.bind("nabil", "marhaban")]:
		await f.call()
		var mond := [false]
		_bij = func(_id: String) -> void: mond[0] = mond[0] or r.paneel.hoofd.praat
		r._beurt += 1
		await r._klink("ar/woord_baab", r._beurt)
		waar(not mond[0], "het bord zegt het, en niet Nabil")
	await _eind()

## Baba roept uit zijn raam: hij staat niet op de plek. Dan is er zijn portret, en wie hem daar tekent hoort wanneer zijn mond gaat.
func test_praten_uit_een_raam() -> void:
	await _begin()
	var mond := []
	r.laat_praten("baba", func(ja: bool) -> void: if mond.is_empty() or mond[-1] != ja: mond.append(ja))
	await r.zeg(["baba_mijn_deur", "hallo_baba"])
	gelijk(mond.slice(mond.find(true)), [true, false], "zijn mond gaat open, en weer dicht")
	gelijk([klonk, ballon], [["nl/baba_mijn_deur", "nl/hallo_baba"], ["Nabil! Dat is mijn deur!", "Hallo Baba!"]], "en het verhaal gaat door")
	r.laat_praten("baba")
	mond.clear()
	await r.zeg("baba_mijn_deur")
	gelijk(mond, [], "en nu niet meer")
	await _eind()

## Nabil zonder pet heeft een ander portret. Loopt hij weg, dan weten we nog hoe hij eruitzag.
func test_met_en_zonder_pet() -> void:
	await _begin(false)
	gelijk(r.praten.gedaante("nabil"), "nabil", "gewoon")
	r.wereld.zet_dier({"id": "nabil", "plaat": "olifant", "staplek": "poort"})
	r.wereld.dier("nabil").plaat = "nabil@kaal"
	gelijk(r.praten.gedaante("nabil"), "nabil@kaal", "zoals hij hier staat")
	r.wereld.haal_weg("nabil")
	gelijk(r.praten.gedaante("nabil"), "nabil@kaal", "en van achter de poort")
	r.wereld.zet_dier({"id": "nabil", "plaat": "olifant", "staplek": "poort"})
	r.wereld.dier("nabil").plaat = "nabil@kruk"
	gelijk(r.praten.gedaante("nabil"), "nabil", "op zijn kruk heeft hij zijn pet weer op")
	await _eind()

## In een zin van een dier zegt de Arabische stem het leeswoord: dan staat zijn mond stil.
func test_een_leeswoord_in_zijn_zin() -> void:
	await _begin()
	var mond := {}
	_bij = func(id: String) -> void: mond[id] = r.paneel.hoofd.praat
	await r.zeg("nabil_baab_een_deur")
	gelijk(mond, {"ar/woord_baab": false, "nl/nabil_baab_een_deur-1": true}, "wie zegt wat")
	await _eind()

# ------------------------------------------------------------------ groeten

func test_groeten() -> void:
	await _begin()
	for id: String in Woorden.bron()["groeten"]:
		ballon.clear()
		await r.groet("nabil", id)
		gelijk(ballon, [Woorden.groet(id)["latijn"]], "zo zeg je " + id)
		waar(r.paneel._tekst.get_theme_color("font_color") == Bord.KLANK, id + " in de kleur van de hokjes")
		waar(Praten.GEBAAR.has(id), id + " heeft een gebaar")
		gelijk([r._spreekt, r.wereld.dier("nabil").houding, r.paneel.hoofd.praat], ["", "", false], "daarna is het stil")
	await _eind()

## Tussen gewone zinnen, op volgorde; en er is nog geen opname, dus er klinkt niets.
func test_een_groet_tussen_zinnen() -> void:
	await _begin()
	await r.zeg(["dat_is_nabil", "groet:nabil:marhaban", "hallo_nabil"])
	gelijk(ballon, ["Dat is Nabil! Van de haven.", "marhaban", "Hallo Nabil!"], "drie ballonnen")
	gelijk(klonk.filter(func(k: String) -> bool: return k.begins_with("ar/") and not Zinnen.is_er(k)), [], "van een opname die er niet is wordt niets gevraagd")
	await _eind()

## Je hoort Rana al, maar je weet nog niet wie het is.
func test_een_stem_zonder_gezicht() -> void:
	await _begin()
	await r.zeg("hallo_nabil")
	await r.groet("rana@weg", "anaa_hoenaa")
	gelijk([ballon[-1], r.paneel.hoofd._plaat.visible], ["anaa hoenaa", false], "alleen de ballon")
	r.praten.is_er = func(id: String) -> bool: return id == "ar/groet_anaa_hoenaa_rana"
	gelijk(r.praten.opname("anaa_hoenaa", "rana@weg"), "ar/groet_anaa_hoenaa_rana", "maar wel met haar eigen stem")
	var echt: Callable = r.praten.is_er
	r.praten.is_er = func(id: String) -> bool: return id in ["ar/groet_anaa_hoenaa_vol_rana", "ar/groet_anaa_hoenaa_rana"]
	gelijk([r.praten.opname("anaa_hoenaa", "rana@vol"), r.praten.opname("anaa_hoenaa", "rana")], ["ar/groet_anaa_hoenaa_vol_rana", "ar/groet_anaa_hoenaa_rana"], "en met haar mond vol klinkt ze anders")
	r.praten.is_er = echt
	await _eind()

# ------------------------------------------------------------------ fluisteren

func test_fluisteren() -> void:
	await _begin()
	await r.fluister("naar", "sloep")
	gelijk([klonk, ballon], [["ar/stuk_naa", "ar/klank_raa"], ["naa…", "naa… r"]], "in stukjes")
	waar(r.paneel.hoofd._ding != null, "de sloep staat zelf naast de ballon")
	await r.zeg("het_fluistert")
	gelijk([r.paneel.hoofd.wie, r.paneel.hoofd._ding], ["stip", null], "en daarna Stip weer")
	klonk.clear()
	r._op_tik("sloep")
	await _stil()
	r._op_tik("sloep")
	await _stil()
	gelijk(klonk, ["ar/stuk_naa", "ar/klank_raa", "ar/stuk_naa", "ar/klank_raa"], "elke tik nog eens, zo vaak als het kind wil")
	r._op_tik("krab")
	await _stil()
	gelijk(klonk.size(), 4, "een ander ding fluistert niet")
	await _eind()

## Een dier fluistert ook, bij elke tik weer. Zegt het daarna iets anders, dan herhaalt het dat.
func test_een_dier_fluistert() -> void:
	await _begin()
	await r.fluister("ranaa", "nabil")
	gelijk([klonk, ballon[-1]], [["ar/stuk_ra", "ar/stuk_naa"], "ra… naa"], "zijn stukjes")
	klonk.clear()
	r._op_dier("nabil")
	await _stil()
	gelijk(klonk, ["ar/stuk_ra", "ar/stuk_naa"], "een tik herhaalt het")
	await r.zeg(["nabil_roep_jij_ze", "hallo_nabil"])
	klonk.clear()
	r._op_dier("nabil")
	await _stil()
	gelijk(klonk, ["nl/nabil_roep_jij_ze"], "en nu zijn laatste zin")
	await _eind()

## Ook een leeg bord dat nergens op de plek staat kan fluisteren, en een ding dat er niet is maakt niets stuk.
func test_fluisteren_zonder_ding() -> void:
	await _begin()
	await r.fluister("naab")
	await r.fluister("naar", "fornuis")
	gelijk(klonk, ["ar/stuk_naa", "ar/klank_baa", "ar/stuk_naa", "ar/klank_raa"], "er klinkt gewoon wat er staat")
	await _eind()

# ------------------------------------------------------------------ een tik op een dier

func test_een_tik_op_een_dier() -> void:
	await _begin()
	r._op_dier("nabil")
	await _stil()
	gelijk(klonk, [], "wie nog niets zei, zegt niets")
	await r.zeg(["nabil_kan_niet_weg", "nabil_kijk_wat_hier_staat", "hallo_nabil"])
	klonk.clear()
	r._op_dier("nabil")
	await _stil()
	r._op_dier("speler")
	await _stil()
	gelijk(klonk, ["nl/nabil_kijk_wat_hier_staat"], "hij zegt zijn laatste zin nog eens, en je eigen konijn zegt niets")
	await r.zeg(["groet:nabil:marhaban", "hallo_nabil"])
	ballon.clear()
	r._op_dier("nabil")
	await _stil()
	gelijk(ballon, ["marhaban"], "ook als dat een groet was")
	await _eind()

## Mag het kind net roepen, of wacht het verhaal zelf op deze tik, dan zegt het dier niets.
func test_een_tik_op_het_verkeerde_moment() -> void:
	await _begin()
	await r.zeg("nabil_kan_niet_weg")
	klonk.clear()
	for w: Array in [["roep", "baa"], ["zelf", "baa"], ["schrijf", "baa"], ["tik", "nabil"]]:
		r._zet_wacht(w[0], w[1])
		r._op_dier("nabil")
		await beelden(12)
		gelijk(klonk, [], "terwijl het verhaal wacht op %s" % [w])
	r._zet_wacht("tik", "sloep")
	r._op_dier("nabil")
	await beelden(12)
	gelijk(klonk, ["nl/nabil_kan_niet_weg"], "wacht het op iets anders, dan wel")
	r._zet_wacht("")
	await _eind()

## Stip herhaalt haar eigen zin, niet die van een ander. En luistert zij, dan staat haar kop naast de ballon, zonder de zin van een ander.
func test_stip_blijft_stip() -> void:
	await _begin()
	await r.zeg(["hallo_nabil", "nabil_roep_jij_ze"])
	gelijk(r._laatste, "hallo_nabil", "wat zij het laatst zei")
	await r._luister(["naam_baa"], 1.0, "baa")
	gelijk(r.paneel.hoofd.wie, "nabil", "zonder microfoon wordt er niet geluisterd")
	await r.klank("naam_baa")
	gelijk(r.paneel.hoofd.wie, "stip", "een letter praat in haar ballon")
	await _eind()

## Gaat het kind weg, dan is de plek er niet meer. Wie daarna nog op iets van die plek wil wachten vraagt er niets meer aan: dat liet het hele spel omvallen.
func test_weg_is_weg() -> void:
	await _begin()
	var gevraagd := [0]
	var kijk := func() -> bool:
		gevraagd[0] += 1
		return true
	waar(await r.tot(kijk) and gevraagd[0] == 1, "eerst gewoon")
	h.stop_verhaal()
	waar(not await r.tot(kijk) and gevraagd[0] == 1, "en dan niet meer: %d keer" % gevraagd[0])
	await _eind()
