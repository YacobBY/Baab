# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Profielen: meer kinderen op een toestel, elk met een eigen bestand, en een spel als bestand bewaren en weer openen. Het spel dat er al was (baab.json) mag hier nooit door veranderen:
## alleen het tijdstip van het laatste bewaren verschuift, zoals altijd als dat kind zelf speelt.

const MAP := "user://proef-spelers/"

func _begin() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(MAP))
	_veeg()
	Staat.map = MAP
	Staat.bewaart = true
	Staat.speler = 1
	Staat._wie = {}
	Staat.gegevens = Staat.LEEG.duplicate(true)

func _veeg() -> void:
	for f: String in DirAccess.get_files_at(MAP): DirAccess.remove_absolute(ProjectSettings.globalize_path(MAP + f))

func _eind() -> void:
	_veeg()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(MAP))
	Staat.map = "user://"
	Staat.bewaart = false
	Staat.speler = 1
	Staat._wie = {}
	Staat.gegevens = Staat.LEEG.duplicate(true)

func _lees(naam: String) -> String: return FileAccess.get_file_as_string(MAP + naam)

## Het spel in een bestand, zonder het tijdstip waarop het voor het laatst bewaard is: wie speelt bewaart zichzelf telkens opnieuw, en dan verandert alleen dat.
func _spel(naam: String) -> String:
	var d: Variant = JSON.parse_string(_lees(naam))
	if not d is Dictionary: return "geen spel: " + _lees(naam).left(80)
	d.erase("laatst")
	return JSON.stringify(d)

## Een spel zoals de uitgave van 26 december 2026 het bewaarde, midden in hoofdstukje 12. Zo'n bestand moet speler 1 blijven, en er mag geen teken aan veranderen als een ander kind speelt.
const OUD := "{\"versie\":1,\"hoofdstuk\":12,\"klaar\":[1,2,3,4,5,6,7,8,9,10,11],\"tas\":[\"kwast\",\"briefje\"],\"thuis\":[\"baa\",\"alif\",\"noen\",\"raa\",\"taa\",\"waaw\",\"daal\",\"jaa\",\"kaaf\"],\"geschreven\":{\"baa\":{\"hoofd\":3,\"pijlen\":1}},\"gelezen\":{\"baab\":4},\"woorden\":[[\"baab\",1]],\"instellingen\":{\"ondertitel\":\"regel\"},\"geteld\":{\"roep_meteen\":7},\"vlaggen\":{\"kent_stip\":true},\"gebleven\":{\"hoofdstuk\":12,\"tot\":\"sst\",\"s\":40,\"af\":[\"bord\"],\"plek\":\"leeszaal\",\"tas\":[\"kwast\",\"briefje\"],\"thuis\":[\"baa\",\"alif\"]},\"bewaard\":{},\"jij\":\"anti\",\"laatst\":1798300000}"

func test_het_oude_spel_is_speler_een() -> void:
	_begin()
	var f := FileAccess.open(MAP + "baab.json", FileAccess.WRITE)
	f.store_string(OUD)
	f.close()
	Staat._lees_speler()
	Staat.laad()
	gelijk(Staat.speler, 1, "zonder spelers.json speelt speler 1")
	gelijk(Staat.spelers(), [1], "en er is er maar een")
	gelijk(int(Staat.gegevens["hoofdstuk"]), 12, "het oude spel is er")
	gelijk(Staat.gegevens["gebleven"]["tot"], "sst", "tot en met waar het kind was")
	gelijk(Staat.jij(), "anti", "en wat het koos")
	gelijk(Staat.instelling("ondertitel"), "regel", "en de instellingen")
	waar(not FileAccess.file_exists(MAP + Staat.SPELERS), "er komt geen bestand bij zolang er een profiel is en niemand iets invulde")
	gelijk([Staat.naam_van(1), Staat.dier_van(1)], ["Profiel 1", "kat"], "het spel dat er al was heet Profiel 1")
	var oud := _spel("baab.json")
	Staat.noem(1, "  Sara  ", "leeuw")
	gelijk([Staat.naam_van(1), Staat.dier_van(1)], ["Sara", "leeuw"], "een naam en een dier erbij")
	gelijk(_spel("baab.json"), oud, "en daar verandert het spel zelf niet van")
	Staat._wie = {}
	Staat._lees_speler()
	gelijk([Staat.speler, Staat.naam_van(1), Staat.dier_van(1)], [1, "Sara", "leeuw"], "na opnieuw openen heet het nog zo")
	Staat.noem(1, "Ömer Şahin de Allerlangste", "draak")
	gelijk([Staat.naam_van(1), Staat.dier_van(1)], ["Ömer Sahin de", "leeuw"], "een naam wordt niet te lang, krijgt letters die het spel kent, en een dier dat er niet is verandert niets")
	Staat.noem(1, "   ")
	gelijk(Staat.naam_van(1), "Profiel 1", "een lege naam: weer Profiel 1")
	_eind()

func test_een_kind_erbij_en_wisselen() -> void:
	_begin()
	var f := FileAccess.open(MAP + "baab.json", FileAccess.WRITE)
	f.store_string(OUD)
	f.close()
	Staat.laad()
	Staat.bewaar()                                         # zo schrijft deze uitgave het spel van speler 1 zelf op
	var een := _spel("baab.json")
	gelijk(Staat.speler_erbij(), 2, "het tweede kind")
	gelijk(Staat.speler, 2, "is meteen aan de beurt")
	gelijk(int(Staat.gegevens["hoofdstuk"]), 1, "en begint vooraan")
	gelijk(Staat.gegevens["klaar"], [], "met niets uit")
	gelijk(Staat.instelling("ondertitel"), "regel", "met de instellingen van het toestel")
	gelijk(Staat.gegevens["jij"], "", "maar niet met wat het andere kind koos")
	gelijk(Staat.spelers(), [1, 2], "nu zijn er twee")
	gelijk(_spel("baab.json"), een, "aan het bestand van speler 1 is geen teken veranderd")
	Staat.thuis("baa")
	Staat.gegevens["hoofdstuk"] = 2
	Staat.gegevens["klaar"] = [1]
	waar(Staat.wissel(1), "terug naar het eerste kind")
	gelijk(int(Staat.gegevens["hoofdstuk"]), 12, "dat is waar het was")
	waar(Staat.is_thuis("kaaf") and not Staat.is_thuis("sien"), "met zijn eigen letters")
	gelijk(_spel("baab.json"), een, "en wisselen veranderde zijn bestand niet")
	waar(Staat.wissel(2), "en weer naar het tweede")
	gelijk([int(Staat.gegevens["hoofdstuk"]), Staat.gegevens["klaar"], Staat.is_thuis("baa")], [2, [1], true], "dat onthield wat het deed")
	waar(not Staat.wissel(2), "wisselen naar wie al speelt doet niets")
	waar(not Staat.wissel(3), "en naar een kind dat er niet is ook niet")
	# het spel start opnieuw: wie het laatst speelde is aan de beurt
	Staat.speler = 1
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat._lees_speler()
	Staat.laad()
	gelijk([Staat.speler, int(Staat.gegevens["hoofdstuk"])], [2, 2], "na opnieuw openen speelt het kind van het laatst")
	_eind()

func test_zes_is_vol_en_een_kind_eraf() -> void:
	_begin()
	Staat.thuis("baa")
	Staat.bewaar()
	gelijk([Staat.speler_erbij(), Staat.speler_erbij(), Staat.speler_erbij(), Staat.speler_erbij(), Staat.speler_erbij()], [2, 3, 4, 5, 6], "vijf erbij")
	gelijk(Staat.speler_erbij(), 0, "een zevende past niet")
	gelijk([Staat.speler, Staat.spelers()], [6, [1, 2, 3, 4, 5, 6]], "en er verandert dan niets")
	gelijk([2, 3, 4].map(Staat.naam_van), ["Profiel 2", "Profiel 3", "Profiel 4"], "zonder naam heten ze naar hun nummer")
	gelijk(range(1, 7).map(Staat.dier_van).size(), 6, "en elk heeft een dier")
	Staat.noem(4, "Bilal", "haan")
	waar(Staat.speler_weg(5) and Staat.speler_weg(6), "twee eraf")
	waar(not Staat.speler_weg(1), "profiel 1 kan niet weg")
	waar(Staat.speler_weg(3), "een kind dat niet speelt kan eraf")
	gelijk([Staat.speler, Staat.spelers(), Staat.naam_van(4)], [1, [1, 2, 4], "Bilal"], "de anderen blijven wie ze waren")
	waar(Staat.wissel(4) and Staat.speler_weg(4), "het kind dat speelt kan er ook af")
	gelijk(Staat.naam_van(4), "Profiel 4", "en zijn naam gaat mee weg")
	gelijk([Staat.speler, Staat.spelers(), Staat.is_thuis("baa")], [1, [1, 2], true], "dan speelt het eerste kind weer, met zijn eigen spel")
	gelijk(Staat.speler_erbij(), 3, "de eerste vrije plaats komt terug")
	waar(Staat.speler_weg(3) and Staat.speler_weg(2), "allemaal eraf")
	gelijk(Staat.spelers(), [1], "een kind over")
	waar(not FileAccess.file_exists(MAP + Staat.SPELERS), "dan is het weer zoals het altijd was: alleen baab.json")
	waar(FileAccess.file_exists(MAP + "baab.json"), "en dat is er nog")
	_eind()

func test_als_bestand_en_terug() -> void:
	_begin()
	var f := FileAccess.open(MAP + "baab.json", FileAccess.WRITE)
	f.store_string(OUD)
	f.close()
	Staat.laad()
	Staat.bewaar()
	var een := _spel("baab.json")
	var tekst := Staat.als_bestand()
	var terug := Staat.uit_bestand(tekst)
	gelijk(int(terug.get("hoofdstuk", 0)), 12, "het bestand weet waar het kind was")
	Staat.noem(1, "Sara", "olifant")
	gelijk(Staat.wie_uit_bestand(Staat.als_bestand()), {"naam": "Sara", "dier": "olifant"}, "in het bestand staan de naam en het dier")
	gelijk(Staat.wie_uit_bestand(OUD), {"naam": "", "dier": ""}, "in een kaal baab.json niet")
	gelijk(Staat.speler_erbij(terug, "Sara", "olifant"), 2, "een bestand openen maakt een kind erbij")
	gelijk([Staat.naam_van(2), Staat.dier_van(2)], ["Sara", "olifant"], "met zijn naam en zijn dier")
	gelijk([int(Staat.gegevens["hoofdstuk"]), Staat.gegevens["gebleven"]["tot"], Staat.jij(), Staat.is_thuis("kaaf")], [12, "sst", "anti", true], "dat verder gaat waar het bestand was")
	gelijk(_spel("baab.json"), een, "en het spel dat er al was blijft zoals het is")
	gelijk(int(Staat.uit_bestand(OUD).get("hoofdstuk", 0)), 12, "baab.json zelf mag ook")
	for mis: String in ["", "hallo", "[1, 2]", "{}", "{\"soort\": \"baab-spel\"}", "{\"soort\": \"baab-spel\", \"spel\": 3}", "{\"hoofdstuk\": \"twee\", \"klaar\": []}", "{\"hoofdstuk\": 2}", "x".repeat(Staat.TE_GROOT + 1)]:
		gelijk(Staat.uit_bestand(mis), {}, "geen spel van Baab: %s" % mis.left(30))
	var raar := Staat.uit_bestand("{\"hoofdstuk\": 3, \"klaar\": [1, 2], \"thuis\": 7, \"tas\": [\"kwast\"], \"iets_van_later\": true}")
	gelijk(Staat.speler_erbij(raar), 3, "een bestand waar iets vreemds in staat")
	gelijk([int(Staat.gegevens["hoofdstuk"]), Staat.gegevens["thuis"], Staat.tas], [3, [], ["kwast"]], "opent zonder het vreemde stuk")
	_eind()

## Op het beginscherm staat rechtsboven het dier van wie er speelt. Een tik opent de profielen.
func test_het_profiel_op_het_beginscherm() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(768, 1024)]:
		var h := await hoofd(maat)
		_begin()
		Staat.gegevens["klaar"] = [1, 2]
		Staat.gegevens["hoofdstuk"] = 3
		Staat.bewaar()
		var s: Scherm = await h.ga("titel")
		await beelden(3)
		var k := s.get_node_or_null("profiel") as Spelerplaatje
		waar(k != null, "het knopje van het profiel staat er, ook met een kind")
		if k == null:
			ruim_op()
			_eind()
			return
		gelijk(k.dier, "kat", "met het dier van profiel 1")
		waar(Spelerplaatje.plaat("kat") != null, "en de kop van dat dier is er")
		var alles := Rect2(Vector2.ZERO, Vector2(maat))
		waar(alles.encloses(k.get_global_rect()), "het staat in beeld op %s: %s" % [maat, k.get_global_rect()])
		waar(k.get_global_rect().get_center().x > maat.x * 0.7 and k.get_global_rect().get_center().y < maat.y * 0.2, "rechtsboven")
		waar(k.size.x >= 44.0 and k.size.y >= 44.0, "en is groot genoeg voor een vinger")
		for ander: String in ["groot", "deur", "ander_verhaal", "stem_van", "raam1", "raam2", "raam3"]:
			var a := s.get_node_or_null(ander) as Control
			if a != null and a.visible: waar(not a.get_global_rect().intersects(k.get_global_rect()), "het ligt niet over %s (%s)" % [ander, maat])
		k.pressed.emit()
		await beelden(3)
		var blad := h.blad()
		waar(blad != null and blad.get_meta("naam", "") == "profielen", "een tik: de profielen")
		if blad != null:
			blad.terug()
			await beelden(3)
		ruim_op()
		_eind()

## De profielen: een nieuw profiel, een dier en een naam kiezen, en wisselen. Alles past in de breedte.
func test_de_profielen() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(540, 720)]:
		var h := await hoofd(maat)
		_begin()
		Staat.thuis("baa")
		Staat.gegevens["klaar"] = [1]
		Staat.gegevens["hoofdstuk"] = 2
		Staat.bewaar()
		var een := _spel("baab.json")
		await h.ga("titel")
		await beelden(2)
		var s: Scherm = h.leg_op("profielen")
		await beelden(3)
		var knop := func(naam: String) -> Button: return s._lijst.find_child(naam, true, false) as Button
		waar(knop.call("profiel_1") != null and knop.call("profiel_2") == null, "een profiel")
		gelijk((knop.call("profiel_1") as Button).text, "Profiel 1", "dat Profiel 1 heet")
		gelijk(Staat.DIEREN.filter(func(d: String) -> bool: return knop.call("dier_" + d) != null).size(), Staat.DIEREN.size(), "elk dier is te kiezen")
		for d: String in Staat.DIEREN: waar(Spelerplaatje.plaat(d) != null, "de kop van %s is er" % d)
		for k in s._lijst.get_children(): waar((k as Control).size.x <= float(maat.x), "past in de breedte op %s: %s" % [maat, k])
		for d: String in Staat.DIEREN:
			var p := knop.call("dier_" + d) as Control
			waar(Rect2(Vector2.ZERO, Vector2(maat)).encloses(p.get_global_rect()) or p.get_global_rect().position.y > 0.0, "het dier %s valt er niet links of rechts af" % d)
			waar(p.get_global_rect().end.x <= float(maat.x) and p.get_global_rect().position.x >= 0.0, "het dier %s staat binnen de breedte (%s)" % [d, maat])
		(knop.call("dier_haan") as Button).pressed.emit()
		await beelden(2)
		s.zet_naam("Sara")
		await beelden(2)
		gelijk([Staat.naam_van(1), Staat.dier_van(1), (knop.call("profiel_1") as Button).text], ["Sara", "haan", "Sara"], "profiel 1 kreeg een dier en een naam")
		waar((knop.call("dier_haan") as Spelerplaatje).aan and not (knop.call("dier_kat") as Spelerplaatje).aan, "het gekozen dier heeft de gouden rand")
		gelijk(_spel("baab.json"), een, "en aan het spel zelf veranderde niets")
		(knop.call("profiel_nieuw") as Button).pressed.emit()
		await beelden(3)
		gelijk([Staat.speler, Staat.spelers(), h.blad() == s], [2, [1, 2], true], "een nieuw profiel: het speelt meteen, en het blad blijft open voor zijn dier en zijn naam")
		gelijk((knop.call("profiel_2") as Button).text, "Profiel 2", "het heet Profiel 2 tot iemand het een naam geeft")
		s.zet_naam("يوسف")
		s.zet_dier("olifant")
		await beelden(2)
		gelijk([Staat.naam_van(2), Staat.dier_van(2)], ["يوسف", "olifant"], "een naam in het Arabisch mag ook")
		(knop.call("profiel_1") as Button).pressed.emit()
		for i in 400:
			await beelden(1)
			if Staat.speler == 1 and h.blad() == null and h.naam == "titel" and not h._wisselt: break
		gelijk([Staat.speler, int(Staat.gegevens["hoofdstuk"]), Staat.is_thuis("baa"), h.blad() == null], [1, 2, true, true], "een tik op het andere profiel: dat kind speelt, en het blad is dicht")
		await beelden(3)
		gelijk((h.scherm.get_node("profiel") as Spelerplaatje).dier, "haan", "en op het beginscherm staat zijn dier")
		gelijk(_spel("baab.json"), een, "het spel van profiel 1 is nog precies zoals het was")
		ruim_op()
		_eind()

## Bij "Voor grote mensen": een spel als bestand bewaren en openen, en een profiel weghalen.
func test_voor_grote_mensen() -> void:
	var h := await hoofd()
	_begin()
	Staat.thuis("baa")
	Staat.gegevens["klaar"] = [1]
	Staat.gegevens["hoofdstuk"] = 2
	Staat.bewaar()
	Staat.noem(1, "Sara Noor", "leeuw")
	var een := _spel("baab.json")
	var s: Scherm = await h.ga("ouder")
	await beelden(3)
	var knop := func(naam: String) -> Button: return h.scherm._lijst.get_node_or_null(naam) as Button
	waar(knop.call("speler_weg") == null, "profiel 1 kan niet weg")
	for k in s._lijst.get_children(): waar((k as Control).size.x <= 360.0, "past in de breedte: %s" % k)
	(knop.call("bewaar_bestand") as Button).pressed.emit()
	await beelden(2)
	var tekst := _lees("baab-sara-noor.json")
	gelijk(int(Staat.uit_bestand(tekst).get("hoofdstuk", 0)), 2, "het bestand heet naar het profiel, en het spel staat erin")
	s.open_bestand("dit is geen spel")
	await beelden(2)
	gelijk([Staat.speler, Staat.spelers()], [1, [1]], "een vreemd bestand verandert niets")
	waar("geen spel van Baab" in "\n".join(Array(s._lijst.get_children()).filter(func(k: Node) -> bool: return k is Label).map(func(k: Label) -> String: return k.text)), "en dat staat er")
	s.open_bestand(tekst)
	for i in 400:
		await beelden(1)
		if h.naam == "titel" and not h._wisselt and Staat.speler == 2: break
	gelijk([Staat.speler, Staat.spelers(), int(Staat.gegevens["hoofdstuk"]), Staat.is_thuis("baa"), Staat.naam_van(2), Staat.dier_van(2)], [2, [1, 2], 2, true, "Sara Noor", "leeuw"], "het bestand komt erbij als profiel 2, met zijn naam, zijn dier en zijn spel")
	s = await h.ga("ouder")
	await beelden(3)
	(knop.call("speler_weg") as Button).pressed.emit()
	await beelden(2)
	gelijk(Staat.spelers(), [1, 2], "een tik haalt nog niemand weg")
	(knop.call("speler_weg") as Button).pressed.emit()
	for i in 400:
		await beelden(1)
		if h.naam == "titel" and not h._wisselt and Staat.speler == 1: break
	gelijk([Staat.speler, Staat.spelers()], [1, [1]], "de tweede tik wel: profiel 2 is weg, en profiel 1 speelt")
	gelijk(_spel("baab.json"), een, "en het spel van profiel 1 is nog precies zoals het was")
	ruim_op()
	_eind()

## "Voor grote mensen" zegt hoe het spel op het beginscherm komt, voor de browser waarin het draait. Staat het er al, dan zegt de tekst er niets meer over.
func test_op_het_beginscherm_zetten() -> void:
	var Ouder: GDScript = load("res://schermen/ouder/ouder.gd")
	for b: String in ["ios", "firefox", "chromium", "", "iets_nieuws"]:
		var t: String = Ouder.bewaartekst(b)
		waar("beginscherm" in t, "%s: er staat dat het op het beginscherm kan" % b)
		waar(t.length() < 190, "%s: en het is kort (%d tekens)" % [b, t.length()])
	waar("deel-knopje" in Ouder.bewaartekst("ios") and "drie puntjes" in Ouder.bewaartekst("firefox") and "vanzelf" in Ouder.bewaartekst("chromium"), "elke browser zijn eigen weg")
	waar(not "beginscherm" in Ouder.bewaartekst("thuis"), "staat het er al, dan niet meer")
	gelijk(Ouder._browser(), "", "buiten een browser: de gewone tekst")
