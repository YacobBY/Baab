# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Van plek naar plek in echte tijd, met een echte vinger, in het nagemaakte hoofdstukje (tests/nep): door een uitgang, terwijl er iets klinkt, en terug.

const Nep := preload("res://tests/nep/nepplekken.gd")

## Hoofdstukje 2 van de proeven. `af` = wat er al gedaan is; `plek` = waar het kind toen was.
func _nep(af: Array = [], plek := "kade", tas: Array = []) -> Regie:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk2.gd", 3: "res://tests/nep/hoofdstuk3.gd"}
	Nep.zet_klaar()
	var open := "deur" in af
	var nabil := {"plek": "kade", "staplek": "nabil_kruk"} if open else {"plek": "nepplein", "staplek": "nabil_deur"}
	await _in(2, {} if af.is_empty() else {"af": af, "plek": plek, "tas": tas, "dieren": {"nabil": nabil.merged({"plaat": "olifant"}), "baba": {"plek": "nephuis", "staplek": "baba", "plaat": "baba"}},
		"beelden": {"nepplein/deur": ["poort#open", false]} if open else {}, "dicht": {} if open else {"nephuis": ["dicht_eerst_het_bord"]}})
	return h.regie

func _klaar() -> void:
	await _eind()
	Hoofd.boek = {}
	Nep.ruim_op()

## Wie terugkomt hoort eerst waar het verhaal was. Daarna is Stip stil, en wacht het verhaal.
func _uitgesproken(r: Regie) -> bool:
	var goed := await _wacht(func() -> bool: return r.wachten.wacht_nu and not zinnen.is_empty() and not r.bezig() and r._tussendoor.is_empty(), "Stip is uitgesproken")
	zinnen.clear()
	return goed

func _is_op(plek: String) -> Callable: return func() -> bool: return h.regie.reis.plek == plek and h.scherm == h.regie.wereld and not h._wisselt

## Het kind tikt op de poort terwijl Stip vraagt om Baa te roepen: dat hoeft niet, dus het gaat meteen. De balk gaat mee, en wat over de zee ging is stil. Komt het terug, dan
## vraagt ze het weer.
func test_weg_uit_een_losse_taak() -> void:
	_met_microfoon("weg")
	var r := await _nep()
	if await _wacht(func() -> bool: return "kijk_op_zee" in zinnen, "Stip begint"):
		var balk := r.paneel
		var kade := r.wereld
		_tik_op("uitgang:plein")
		if await _wacht(_is_op("nepplein"), "het plein"):
			waar(r.paneel == balk and is_same(balk.get_parent(), r.wereld._over), "dezelfde balk, nu op het plein")
			waar(not is_instance_valid(kade), "de kade is weg")
			gelijk([r.gestopt, r.paneel.tekst(), r.is_af("roep_baa")], [false, "", false], "Stip is stil, en Baa wacht nog")
			gelijk(r.stand()["wacht"], {"soort": "tik", "wat": "dier:nabil"}, "hier gaat het om Nabil")
			zinnen.clear()
			await _s(1.0)
			_tik_op("uitgang:kade")
			if await _wacht(_is_op("kade"), "terug op de kade"):
				await _wacht(func() -> bool: return "kijk_op_zee" in zinnen, "Stip vraagt het nog eens")
				waar(r.bootjes.size() == 1 and r.bootjes[0].is_inside_tree(), "er wacht een bootje")
	await _klaar()

## Er is iets af, en Nabil zegt er nog iets over: het kind loopt vast weg. Zijn zin gaat gewoon door op de volgende plek, en dan zit Stip weer in de balk.
func test_een_zin_loopt_mee() -> void:
	var r := await _nep(["nabil", "pet_vinden", "pet", "deur", "ketel", "roep_baa", "bananen"], "nepplein", ["verf", "thee", "ketel"])
	if await _uitgesproken(r):
		stemmen.clear()
		_vaart(2.0)
		r.zeg("nabil_waar_is_mijn_pet")
		_tik_op("uitgang:nephuis")
		await _wacht(func() -> bool: return r.reis.plek == "nephuis", "het huis")
		gelijk([r.paneel.tekst(), r.paneel.hoofd.wie], [Zinnen.tekst("nabil_waar_is_mijn_pet"), "nabil"], "in de ballon staat nog wat hij zegt")
		_vaart(SNEL)
		await _wacht(func() -> bool: return not stemmen.is_empty(), "de zin")
		gelijk(stemmen[0], "nl/nabil_waar_is_mijn_pet", "en hij klinkt helemaal")
		await _wacht(func() -> bool: return r.paneel.tekst() == "", "en dan is het stil")
		gelijk(r.paneel.hoofd.wie, "stip", "met Stip in de balk")
	await _klaar()

## Er gebeurt net iets. Dan blijft het konijn in de deur staan, en zodra het verhaal klaar is gaat het alsnog. Duurt het te lang, of liep het weer weg, dan niet.
func test_even_wachten_in_de_deur() -> void:
	for q: String in ["kort", "lang", "bedacht zich"]:
		var r := await _nep(["nabil", "pet_vinden", "pet", "deur", "ketel", "roep_baa", "bananen"], "nepplein", ["verf", "thee", "ketel"])
		if await _wacht(func() -> bool: return r.wachten.wacht_nu and not r.wereld.dier("speler").loopt(), "het verhaal wacht"):
			var bezig := [true]
			r.wachten._lijst.append(r.taak("proef", "nepplein", "vanzelf", func() -> void: await r.tot(func() -> bool: return not bezig[0]), []))
			await _wacht(func() -> bool: return r._stap == "proef", "er gebeurt iets")
			_tik_op("uitgang:nephuis")
			await _wacht(func() -> bool: return r.wachten._wens != "", "het konijn staat in de deur")
			gelijk([r.reis.plek, h._wisselt, r.wereld.dier("speler").modulate.a], ["nepplein", false, 1.0], q + ": en blijft daar staan")
			waar(r.wereld._pijlen["nephuis"].modulate.a < 0.1, "de pijl is zolang weg")
			if q == "lang": await _s(6.0)
			if q == "bedacht zich":
				_tik(r.wereld.op_scherm(Vector2(150, 290)))
				await _s(1.5)
			bezig[0] = false
			if q == "kort": await _wacht(_is_op("nephuis"), "en nu gaat het door de deur")
			else:
				await _s(3.0)
				gelijk(r.reis.plek, "nepplein", q + ": dan blijft het hier")
		await _klaar()

## Komt het kind ergens binnen waar het verhaal meteen verdergaat, dan flitst er geen pijl op: die zou precies over het gezicht vallen van wie er door de deur komt.
func test_geen_pijl_bij_het_binnenkomen() -> void:
	var r := await _nep(["nabil", "pet_vinden", "pet", "roep_baa", "bananen"], "kade", ["verf", "thee"])
	if await _wacht(func() -> bool: return r.wachten.wacht_nu and not r.bezig() and not r.wereld.dier("speler").loopt(), "het verhaal wacht"):
		_vaart(3.0)
		_tik_op("uitgang:plein")
		await _wacht(_is_op("nepplein"), "het plein")
		var pijl: Sprite2D = r.wereld._pijlen["kade"]
		var licht := 0.0
		while r._stap != "deur" or r.wereld.dier("speler").loopt():
			licht = maxf(licht, pijl.modulate.a)
			await _beeld()
		waar(licht < 0.1, "er hangt geen pijl terwijl het verhaal begint: %.2f" % licht)
		_vaart(SNEL)
		await _wacht(func() -> bool: return r.wachten.wacht_nu and pijl.modulate.a > 0.9, "en als het kind weer weg kan wel")
	await _klaar()

## Wacht het verhaal daar op een tik, dan komt de pijl pas als jullie eronderuit gelopen zijn. Terug door dezelfde deur mag intussen al.
func test_de_pijl_wacht_tot_je_binnen_bent() -> void:
	var af := ["nabil", "pet_vinden", "pet", "deur", "ketel", "roep_baa", "bananen"]
	for terug: bool in [false, true]:
		var r := await _nep(af, "kade", ["verf", "thee", "ketel"])
		if await _wacht(func() -> bool: return r.wachten.wacht_nu and not r.bezig() and not r.wereld.dier("speler").loopt(), "het verhaal wacht"):
			_vaart(2.0)
			_tik_op("uitgang:plein")
			await _wacht(func() -> bool: return h.scherm == r.wereld and r.wereld.plek.get("id") == "nepplein", "het plein")
			var pijl: Sprite2D = r.wereld._pijlen["kade"]
			var erg := 0.0
			while h._wisselt if terug else r.wereld._tijd < 3200.0:
				for id: String in ["speler", "maatje"]: if r.wereld.dier(id).vlak().has_point(pijl.get_meta("px")): erg = maxf(erg, pijl.modulate.a)
				await _beeld()
			waar(erg < 0.25, "de pijl hangt over niemand heen: %.2f" % erg)
			if terug:
				_tik_op("uitgang:kade")
				await _wacht(_is_op("kade"), "meteen weer terug")
			else: waar(pijl.modulate.a >= 0.9, "en dan hangt hij er")
			_vaart(SNEL)
		await _klaar()

## Weet het kind het na alle hints nog niet, dan wijst Stip het aan, en ze blijft het zeggen: haar vraag, en vroeg ze niets, dan haar laatste hint. Stil wordt het nooit.
func test_stip_blijft_helpen() -> void:
	var r := await _nep(["nabil", "pet_vinden", "pet", "deur", "ketel", "roep_baa", "bananen"], "nepplein", ["verf", "thee", "ketel"])
	if await _uitgesproken(r):
		gelijk([r._hints, r._vraag, r._wacht["wat"]], [["hint_op_het_plein", "hint_midden_kade"], "", "fontein"], "een taak met twee hints en zonder vraag")
		for zin: String in ["hint_op_het_plein", "hint_midden_kade", "hint_midden_kade", "hint_midden_kade"]:
			zinnen.clear()
			await _wacht(func() -> bool: return not zinnen.is_empty() and not r.bezig(), "Stip zegt iets")
			gelijk(zinnen, [zin], "het kind doet niets")
	await _klaar()

## Een deur die nog dicht is: er hangt geen pijl, je loopt erheen, en Stip zegt waarom. Daarna gaat hij open, en dan wel.
func test_een_dichte_deur() -> void:
	var r := await _nep(["roep_baa", "bananen"], "nepplein", ["verf", "thee"])
	if await _uitgesproken(r):
		waar(r.wereld._pijlen["nephuis"].modulate.a < 0.05 and r.wereld._pijlen["kade"].modulate.a > 0.5, "alleen bij de open uitgang hangt een pijl")
		var deur: Rect2 = r.wereld.vlakken()["uitgang:nephuis"]
		_tik_op("deur")                                       # op de deur zelf
		await _wacht(func() -> bool: return "dicht_eerst_het_bord" in zinnen, "Stip zegt dat hij dicht is")
		zinnen.clear()
		await _wacht(func() -> bool: return not r.bezig(), "uitgesproken")
		r.wereld._tik_uitgang("nephuis")                      # of net ernaast: dan loopt het konijn erheen
		await _wacht(func() -> bool: return "dicht_eerst_het_bord" in zinnen, "en dan ook")
		gelijk(r.reis.plek, "nepplein", "het kind blijft hier")
		r.open("nephuis")
		r.beeld("deur", "poort#open")
		await _s(1.5)
		waar(r.wereld._pijlen["nephuis"].modulate.a > 0.9, "nu hangt er een pijl")
		_tik(r.wereld.get_global_transform() * deur.get_center())        # midden op de deur: dat is nu de uitgang
		await _wacht(_is_op("nephuis"), "door de open deur")
	await _klaar()

## Alles staat er nog zoals het was: wie waar stond, welke deur open is, en wat er weg is.
func test_zoals_het_was() -> void:
	var r := await _nep(["nabil", "pet_vinden", "pet", "deur", "roep_baa", "bananen"], "nephuis", ["verf", "thee"])
	if await _wacht(func() -> bool: return r.wachten.wacht_nu and not r.bezig(), "het verhaal wacht"):
		r.zet("rana", "midden", {"plaat": "rana", "houding": "zit"})
		_konijn_bij("speler")
		_tik_op("fornuis")
		await _wacht(func() -> bool: return r.is_af("ketel"), "de ketel")
		waar("ketel" in Staat.tas and not r.wereld.ding("ketel")["s"].visible, "de ketel zit in de tas")
		_tik_op("uitgang:nepplein")
		if await _wacht(_is_op("nepplein"), "het plein"):
			gelijk(r.wereld.ding("deur")["naam"], "poort#open", "de deur staat nog open")
			gelijk(r.wereld.dieren().keys(), ["speler", "maatje"], "Nabil liep weg naar de kade")
			_tik_op("uitgang:nephuis")
			if await _wacht(_is_op("nephuis"), "weer in het huis"):
				waar(not r.wereld.ding("ketel")["s"].visible, "de ketel staat er niet meer")
				gelijk([r.wereld.dier("rana").houding, r.wereld.dier("rana").voxel], ["zit", r.wereld.staplek("midden")], "Rana zit waar ze zat")
				waar(r.wereld.dier("baba") != null, "en Baba is er ook")
	await _klaar()

## Midden in een stuk wacht het verhaal op een tik. Het kind loopt weg, en Stip zegt eerst waar het moet zijn, en wijst dan de uitgang aan. Is het terug, dan wijst ze het ding aan.
func test_weglopen_terwijl_er_iets_gevraagd_wordt() -> void:
	var r := await _nep(["roep_baa", "bananen", "nabil", "pet_vinden", "pet"], "nepplein", ["verf", "thee"])
	r.reis.waar_zin = {"nepplein": "hint_midden_kade", "kade": "hint_water"}
	if await _wacht(func() -> bool: return r.stand()["wacht"] == {"soort": "tik", "wat": "stadsbord"}, "het bord"):
		waar(r.wereld._gloeit == ["stadsbord"], "het gloeit")
		_tik_op("uitgang:kade")
		if await _wacht(_is_op("kade"), "de kade") and await _wacht(func() -> bool: return r.stand()["wacht"]["wat"] == "uitgang:plein", "de weg terug"):
			gelijk(r.reis.dieren["nabil"]["plek"], "nepplein", "Nabil staat nog op het plein")
			zinnen.clear()
			await _wacht(func() -> bool: return zinnen.size() >= 3, "drie hints")
			gelijk(zinnen.slice(0, 3), ["hint_midden_kade", "hint_water", "hint_midden_kade"], "eerst waar, dan wat, en dan nog eens waar")
			await _wacht(func() -> bool: return r.wereld.dier("maatje").voxel.distance_to(r.wereld.staplek("stip_plein")) < 1.0, "Stip staat bij de uitgang")
			_tik_op("uitgang:plein")
			if await _wacht(_is_op("nepplein"), "terug"):
				gelijk([r.stand()["wacht"], r.wereld._gloeit], [{"soort": "tik", "wat": "stadsbord"}, ["stadsbord"]], "het bord gloeit weer")
				_konijn_bij("speler")
				_tik_op("stadsbord")
				await _wacht(func() -> bool: return "nu_het_bord" in zinnen, "en het verhaal gaat verder")
	await _klaar()

## Van het begin tot het eind, en dan door naar het volgende: het slot staat over de plek, en `verder` gaat naar hoofdstukje 3, `nogeens` begint opnieuw.
func test_tot_het_volgende_hoofdstukje() -> void:
	for knop: String in ["verder", "nogeens"]:
		var r := await _nep(["roep_baa", "bananen", "nabil", "pet_vinden", "pet", "deur", "ketel", "water", "lucifers"], "nephuis", ["verf", "thee", "ketel_vol", "lucifers"])
		if await _wacht(func() -> bool: return r.stand()["wacht"]["wat"] == "dier:baba", "Baba"):
			_tik_op("dier:baba")
			await _wacht(func() -> bool: return r._stap == "klaar", "het is uit")
			gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"], Staat.gegevens["hoofdstuk"]], [[2], {}, 3], "bewaard")
			gelijk(Staat.tas, ["verf", "thee"], "Baba heeft de lucifers en de ketel")
			if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/" + knop) != null, "de knoppen"):
				var slot: Slot = r._boven.get_node("slot")
				gelijk(slot.letters.map(func(f: LetterFiguur) -> String: return f.letter), ["baa", "alif"], "de letters zwaaien")
				waar(is_same(h.scherm, r.wereld) and r.wereld.dier("baba") != null, "over de plek zelf heen")
				waar(not r.paneel._deur.visible and not r.paneel._oor.visible, "de grote knoppen nemen het over")
				waar(r.wereld._pijlen["nepplein"].modulate.a < 0.1, "er hangt geen pijl meer")
				zinnen.clear()
				_tik(slot.get_global_transform() * slot.letters[1].position)
				await _wacht(func() -> bool: return "klank_alif" in zinnen, "Alif zegt wie hij is")
				var oud := r.get_instance_id()                       # niet r zelf: op een drukke computer is die al opgeruimd voor het volgende er staat
				_tik_midden(slot.get_node(knop))
				await _wacht(func() -> bool: return h.regie.get_instance_id() != oud and h.regie.paneel != null and not h._wisselt, "door")
				gelijk([h.regie.nummer, h.regie.reis.plek, h.regie.van_voren()], [3 if knop == "verder" else 2, "kade", true], knop)
				gelijk(Staat.tas, ["thee", "kwast"] if knop == "verder" else ["verf", "thee"], "met de tas van het begin")
				gelijk(Staat.gegevens["thuis"], ["baa", "alif", "noen"] if knop == "verder" else ["baa", "alif"], "en de letters")
		await _klaar()

## Het verhaal brengt het kind zelf naar een andere plek, zonder uitgang heen. En dat is een gewoon stuk: wie daar weggaat komt daar terug.
func test_het_verhaal_brengt_je() -> void:
	await _nep()
	h.speel(3)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "hoofdstukje 3")
	var r := h.regie as Regie
	if await _wacht(func() -> bool: return r.stand()["wacht"]["wat"] == "paal", "de paal"):
		_tik_op("paal")
		await _wacht(func() -> bool: return r.is_af("paal"), "de paal is af")
		var vroeg := [false]
		await _wacht(func() -> bool:
			vroeg[0] = vroeg[0] or r._wacht["soort"] == "tik"
			return "de_lamp_is_uit" in zinnen, "op de andere plek gaat het verder")
		waar(not vroeg[0], "onderweg vraagt het verhaal het kind nergens om")
		gelijk([r.reis.plek, r.wereld.dier("speler") != null, r.wereld.dier("maatje") != null], ["nephuis", true, true], "daar staan jij en Stip")
		await _wacht(func() -> bool: return r._stap == "klaar", "en het eindigt daar")
	await _klaar()

func test_wie_er_loopt() -> void:
	var r := await _nep(["nabil", "pet_vinden", "pet", "roep_baa", "bananen"], "nepplein", ["verf", "thee"])
	if await _uitgesproken(r):
		var nabil: Node2D = r.wereld.dier("nabil")
		r.houding("nabil", "zit")
		r.loopt("nabil", "midden")
		await _s(0.2)
		waar(nabil.loopt() and nabil.houding == "", "hij staat op en loopt")
		await _wacht(func() -> bool: return not nabil.loopt(), "hij is er")
		gelijk([nabil.voxel, nabil.kijkt], [r.wereld.staplek("midden"), r.wereld.staplek_kijkt("midden")], "op zijn staplek, en hij kijkt de goede kant op")
		r.loopt("nabil", "kade")                              # zo heet een uitgang: dan is hij weg
		await _wacht(func() -> bool: return r.wereld.dier("nabil") == null, "door de uitgang")
		gelijk(r.reis.dieren["nabil"].get("plek", ""), "", "hij is nu nergens")
		r.zet("nabil", "kade/nabil_kruk", {"houding": "zit"})
		waar(r.wereld.dier("nabil") == null, "dat is niet hier")
		r.zet("rana", "nabil_deur", {"plaat": "rana"})
		r.zet("rana", "", {"houding": "wuif"})
		gelijk([r.wereld.dier("rana").voxel, r.wereld.dier("rana").houding], [r.wereld.staplek("nabil_deur"), "wuif"], "Rana blijft waar ze is, en doet iets anders")
		r.weg("rana")
		waar(r.wereld.dier("rana") == null, "en is weg")
	await _klaar()

## Een bootje vaart binnen, het doek gaat eraf, en wat er aan dek lag zit in de tas. Komt het kind later terug, dan ligt het er nog, leeg.
func test_een_bootje_blijft_liggen() -> void:
	var r := await _nep(["nabil", "pet_vinden", "pet"], "kade", ["verf", "thee"])
	if await _wacht(func() -> bool: return "bananen" in Staat.tas, "de bananen"):
		var lig: Array = r.punten["boot"]["lig"][0]
		await _wacht(func() -> bool: return r.is_af("bananen"), "uitgeladen")
		gelijk([r.bootjes[0].position, r.bootjes[0].lading, r.bootjes[0].doek], [Vector2(lig[0], lig[1]), "leeg", false], "het ligt aan de kade")
		_tik_op("uitgang:plein")
		if await _wacht(_is_op("nepplein"), "het plein"):
			gelijk(r.bootjes, [], "hier zijn geen bootjes")
			_tik_op("uitgang:kade")
			if await _wacht(_is_op("kade"), "de kade"):
				gelijk([r.bootjes[0].position, r.bootjes[0].lading, r.bootjes[0].doek, r.bootjes[0].wakker], [Vector2(lig[0], lig[1]), "leeg", false, true], "het ligt er nog")
	await _klaar()

## Eindigt een hoofdstukje terwijl het beeld nog ergens op ingezoomd is, dan staan de letters net zo als anders: vlak boven wie er het hoogst staat. Op het dak schuift het
## beeld bij het inzoomen ook omhoog; dat staat hier voor `laag`. (Op de kade hangen ze anders altijd even hoog in de lucht: dat punt is er hier even niet.)
func test_het_slot_na_inzoomen() -> void:
	var hoogte := {}
	for zoom: String in ["gewoon", "zee", "laag"]:
		var r := await _nep(["roep_baa", "bananen", "nabil", "pet_vinden", "pet", "deur", "ketel", "water", "lucifers"], "kade", ["verf", "thee"])
		if await _wacht(func() -> bool: return r.wachten.wacht_nu, "het verhaal wacht"):
			if zoom == "zee": r.zoom("zee")
			elif zoom == "laag": r.wereld.van_dichtbij(2.0, 135.0, 110.0)
			await _s(3.0)
			r.punten = r.punten.duplicate()
			r.punten.erase("zwaai")
			r.wachten.wacht_nu = false
			r.slot()
			if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen"):
				await _s(2.0)
				hoogte[zoom] = (r._boven.get_node("slot") as Slot).letters[0].position.y
		await _klaar()
	for z: String in hoogte: waar(absf(hoogte[z] - hoogte["gewoon"]) < 14.0, "na '%s' even hoog: %s" % [z, hoogte])
