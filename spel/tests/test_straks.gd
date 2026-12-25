# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De pakketten die later komen (kern/straks.gd): hoofdstukje 2 en verder komen pas binnen als het beginscherm er staat, en verhaal 2 daarna. Hier doet de proef alsof hoofdstukje 3 nog
## onderweg is. De andere kant, met een echte browser en een lijn die wegvalt, zit in gereedschap/spel/bezoek.mjs.

const Nep := preload("res://tests/nep/nepplekken.gd")
const ER_NOG_NIET := "res://tests/nep/nog_niet.gd"

func _onderweg() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk2.gd", 3: ER_NOG_NIET, 4: ER_NOG_NIET, 5: ER_NOG_NIET, 6: ER_NOG_NIET}
	Straks.pakketten = [[3, 4], [6]]
	Straks.open = {}
	await _begin({"kent_stip": true, "weet_van_stip": true, "zonder_mic": true, "zag_film": true})
	Staat.gegevens.merge({"klaar": [1, 2], "hoofdstuk": 3}, true)
	h.ga("titel")
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")

func _klaar() -> void:
	Straks.pakketten = []
	Straks.open = {}
	await _eind()
	Hoofd.boek = {}
	Nep.ruim_op()

## Wat de pagina doet als het er is: het pakket gaat open, en daarna is hoofdstukje 3 er gewoon.
func _komt_binnen() -> void:
	Hoofd.boek[3] = "res://tests/nep/hoofdstuk3.gd"
	Straks.open[0] = true

func test_het_hoort_erbij_ook_als_het_nog_onderweg_is() -> void:
	await _onderweg()
	gelijk(range(1, 6).map(func(nr: int) -> bool: return Hoofd.is_er(nr)), [true, true, true, true, false], "3 en 4 horen bij deze uitgave, 5 niet")
	waar(not Hoofd.ligt_klaar(3), "maar 3 is er nog niet")
	gelijk(Hoofd.achter_de_deur(), 3, "de deur gaat wel naar 3")
	gelijk(h.scherm.get_node("raam3").hoe(), "nu", "en zijn raampje is verlicht")
	await _klaar()

func test_het_kind_is_er_eerder() -> void:
	await _onderweg()
	_tik_midden(h.scherm.get_node("deur"))
	await _wacht(func() -> bool: return h._haalt, "het wacht")
	for i in 30: await beelden()
	gelijk(h.regie, null, "er begint nog niets")
	waar(h.stand()["wisselt"] and h._doek.visible, "het doek is dicht")
	h.speel(1)
	for i in 5: await beelden()
	gelijk(h.regie, null, "een tweede tik doet niets")
	_komt_binnen()
	if await _wacht(func() -> bool: return h.regie != null and h.naam == "wereld" and not h._wisselt, "hoofdstukje 3 begint vanzelf"): gelijk(h.regie.nummer, 3, "en het is 3")
	waar(not h._doek.visible, "het doek is weer open")
	await _klaar()

func test_het_komt_nu_niet() -> void:
	await _onderweg()
	_tik_midden(h.scherm.get_node("deur"))
	await _wacht(func() -> bool: return h._haalt, "het wacht")
	for i in Straks.KEER: Brug.ontvang('{"soort": "straks", "gegevens": {"mis": "geen lijn"}}')
	await _wacht(func() -> bool: return "nl/die_komt_later" in stemmen, "Stip zegt dat het later komt")
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt and not h._haalt, "en het kind staat weer voor de deur")
	gelijk(h.regie, null, "er loopt geen verhaal")
	waar(not h._doek.visible, "het doek is open")
	_tik_midden(h.scherm.get_node("raam1"))
	if await _wacht(func() -> bool: return h.regie != null and h.regie.paneel != null and not h._wisselt, "wat er wel is kan gewoon"): gelijk(h.regie.nummer, 1, "hoofdstukje 1")
	await _klaar()

func test_er_komt_te_lang_niets() -> void:
	await _onderweg()
	_tik_midden(h.scherm.get_node("deur"))
	await _wacht(func() -> bool: return h._haalt, "het wacht")
	Straks._stil = Straks.STIL_S - 0.5
	Brug.ontvang('{"soort": "straks", "gegevens": {"deel": 0.5}}')
	for i in 10: await beelden()
	waar(h._haalt, "er kwam net iets binnen: nog even wachten")
	Straks._stil = Straks.STIL_S
	await _wacht(func() -> bool: return "nl/die_komt_later" in stemmen, "dan houdt het op")
	await _klaar()

func test_de_terugknop() -> void:
	await _onderweg()
	_tik_midden(h.scherm.get_node("deur"))
	await _wacht(func() -> bool: return h._haalt, "het wacht")
	h.terug()
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt and not h._haalt, "terug voor de deur")
	waar(Straks._stil < Straks.STIL_S * 0.5, "meteen, en niet pas als er lang niets kwam: %.1f s" % Straks._stil)
	await _klaar()

## Tijdens het slot van het vorige hoofdstukje komt het binnen: dan wordt het alsnog klaargezet. Gaat het kind intussen weg, dan niet.
func test_klaarzetten_wacht_erop() -> void:
	await _onderweg()
	var klaar := [0]
	var zet := func() -> void:
		await h.laad_vooruit(3, 0.02)
		klaar[0] += 1
	zet.call()
	for i in 10: await beelden()
	gelijk(klaar[0], 0, "het wacht tot het er is")
	_komt_binnen()
	await _wacht(func() -> bool: return klaar[0] == 1, "en zet het dan klaar")
	Hoofd.boek[3] = ER_NOG_NIET
	Straks.open.clear()
	zet.call()
	for i in 5: await beelden()
	h.ga("titel")
	await _wacht(func() -> bool: return klaar[0] == 2, "het kind is al ergens anders: het houdt op")
	await _klaar()

## Verhaal 2 zit in zijn eigen pakket, en dat komt als laatste. Wie daarop wacht heeft niets aan het vorige.
func test_het_derde_pakket() -> void:
	await _onderweg()
	gelijk([Straks.pakket_van(4), Straks.pakket_van(6), Straks.pakket_van(1), Hoofd.is_er(6), Hoofd.is_er(Staat.BEGIN.size() + 1)], [0, 1, -1, true, false], "elk hoofdstukje in zijn eigen pakket, en wat niemand schreef is er niet")
	Straks.weg = false
	var er := [""]
	var kom := func() -> void: er[0] = str(await Straks.kom(6))
	kom.call()
	Straks.open[0] = true
	for i in 5: await beelden()
	gelijk(er[0], "", "het eerste is open, en dan wacht het nog")
	Straks.open[1] = true
	await _wacht(func() -> bool: return er[0] == "true", "tot dat van verhaal 2 er is")
	await _klaar()

## Een kind dat vlug op verder tikt is er eerder dan het script van het volgende hoofdstukje. Dat inlezen houdt op een trage telefoon alles op: dan is het doek al dicht. Is het al
## ingelezen, dan begint het verhaal meteen.
func test_het_doek_is_dicht_voor_het_inlezen() -> void:
	for al: bool in [false, true]:
		Hoofd.boek = {2: "res://tests/nep/hoofdstuk2.gd"}
		await _begin({"kent_stip": true, "weet_van_stip": true, "zonder_mic": true, "zag_film": true})
		await _wacht(func() -> bool: return not h._wisselt, "de deur")
		h._leest_traag = true
		if al: h._gelezen[2] = true
		h.speel(2)
		if not al:
			gelijk(h.regie, null, "eerst het doek")
			h.speel(2)                                       # nog een tik verandert niets
			await _wacht(func() -> bool: return h.regie != null, "het verhaal")
			gelijk(h._doek.color.a, 1.0, "het doek is dicht als het verhaal begint")
		waar(h.regie != null, "al ingelezen: %s, en het verhaal begint" % al)
		await _wacht(func() -> bool: return h.naam == "wereld" and not h._wisselt, "de plek")
		gelijk([h._doek.visible, h._dicht, h._haalt], [false, false, false], "en het doek is weer open")
		await _klaar()

## En wat er van het klaarzetten nog over was komt daar ook achter, in plaats van midden in het verhaal: daar stond het beeld op een trage telefoon een halve tel op stil.
func test_wat_over_is_komt_achter_het_doek() -> void:
	Hoofd.boek = {6: "res://tests/nep/hoofdstuk2.gd"}
	await _begin({"kent_stip": true, "weet_van_stip": true, "zonder_mic": true, "zag_film": true})
	await _wacht(func() -> bool: return not h._wisselt, "de deur")
	h._leest_traag = true
	Hoofd.klaar_voor = 1
	h.laad_vooruit(6, 0.02)
	await _wacht(func() -> bool: return not h._vast.is_empty(), "het klaarzetten is bezig")
	waar(h._nog_te_lezen(6).size() > 3, "en nog lang niet klaar: %s" % [h._nog_te_lezen(6)])
	h.speel(6)
	await _wacht(func() -> bool: return h.regie != null, "het verhaal")
	gelijk([h._nog_te_lezen(6), h._doek.color.a], [[], 1.0], "alles wat het hoofdstukje nodig heeft is er, en het doek is nog dicht")
	await _wacht(func() -> bool: return h.naam == "wereld" and not h._wisselt, "de plek")
	await _klaar()

## Wat er dan nog in beeld moet komen staat er even later ook: stuk voor stuk terwijl het verhaal al speelt, maar nooit als er iemand loopt, of als het kind iets onder zijn hand heeft.
func test_de_rest_komt_tijdens_het_verhaal() -> void:
	Hoofd.boek = {6: "res://tests/nep/rest.gd"}
	var rest: GDScript = load("res://tests/nep/rest.gd")
	rest.set("gezet", [])
	await _begin({"kent_stip": true, "weet_van_stip": true, "zonder_mic": true, "zag_film": true})
	await _wacht(func() -> bool: return not h._wisselt, "de deur")
	h._leest_traag = true
	h.speel(6)
	await _wacht(func() -> bool: return h.regie != null and h.regie._wacht["soort"] == "tik", "het verhaal wacht op een tik")
	var werelden := func() -> int: return boom().root.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n.has_method("van_dichtbij")).size()
	await _wacht(func() -> bool: return rest.get("gezet").size() >= 3, "de eerste drie stukken")
	gelijk(werelden.call(), 1, "een tweede wereld komt er niet bij")
	h.regie.toon_bord("naab", ["goud", "goud", "goud"])
	await beelden(3)
	var toen: int = rest.get("gezet").size()
	for i in 90: await beelden()
	gelijk(rest.get("gezet").size(), toen, "met een bord in beeld wacht het")
	h.regie.sluit_bord()
	await _wacht(func() -> bool: return rest.get("gezet").size() == rest.STUKKEN, "en daarna komt de rest")
	gelijk(rest.get("gezet"), range(rest.STUKKEN), "elk stuk een keer, op volgorde")
	for i in 4: await beelden()
	gelijk(h.get_children().filter(func(n: Node) -> bool: return n is CanvasLayer and n.layer == -1).size(), 0, "en er blijft niets achter hangen")
	await _klaar()
