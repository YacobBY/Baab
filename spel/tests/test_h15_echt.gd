# SPDX-License-Identifier: GPL-3.0-or-later
extends H15proef
## Hoofdstukje 15 in echte tijd, met een vinger op het glas: van de wijzer die draait tot het lege dak, over allebei de trappen, en dan verder naar verhaal 4.

const KIJKT := 24.0                    ## s: langer kijkt het kind nooit alleen maar. Dat is de toren: iemand die voor het licht langs komt, en wat Baba dan zegt
const STIL := 11.0                     ## s: langer zegt er nooit niemand iets. Het laatste beeld heeft geen woorden, en mag rustig

func _van_begin_tot_eind(kant: String) -> void:
	_met_microfoon("goed")
	var r := await _na("", kant)
	Geluid.mist.clear()
	var meest := [0]
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	var elke := func(r_: Regie) -> void:
		k.van(r_, tijd)
		meest[0] = maxi(meest[0], _wie_er_zijn(r_).size())
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat or r_._stap in ["kamer", "nacht"] else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap
	if await _tot("kies", "schrijf", elke):
		await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "het gat wacht")
		_schrijf_in_het_gat(r.vlak, KANTEN[kant])
		await _wacht(func() -> bool: return r.is_af(kant), "%s: het kind kiest zijn trap" % kant)
		await _tot("klaar", "", elke)
	print("%s: het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [kant, r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 120.0 and r._gespeeld < 360.0, "hoogstens zes minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	waar(meest[0] <= 2, "nooit meer dan twee dieren naast jou en Stip: %d" % meest[0])
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"], Staat.tas], [[15], {}, ["boekje", "kwast", "briefje", "leeuwenbord"]], "uit, en alles zit nog in je tas")
	waar("ar/woord_" + {"rechts": "jamien", "links": "jasaar"}[kant] in stemmen and "ar/woord_man_anta" in stemmen and "ar/woord_arnab" in stemmen, "elk bord zei zijn woord: %s" % [stemmen.filter(func(s: String) -> bool: return s.begins_with("ar/woord"))])
	gelijk(stemmen.filter(func(s: String) -> bool: return s.contains("man_anti") or s.contains("woord_anti")), [], "naar de toren vraag je altijd anta")
	gelijk([r.reis.plek, r.wereld.ding("toren")["naam"], str(r.wereld.ding("stranddeur")["naam"]).get_slice("#", 0)], ["dak", "toren#lager", "stranddeur"], "het lege dak: een raam lager brandt het weer, en bij het strand glimt een vierde deur")
	gelijk(["speler", "maatje"].filter(func(id: String) -> bool: return r.wereld.dier(id) != null and r.wereld.dier(id).visible), [], "jij en Stip liggen in bed")
	gelijk(r.bootjes.filter(func(b: Bootje) -> bool: return is_instance_valid(b) and b.wakker and b.lading == "nacht").size() + r.kade["boot"]["thuis"].size(), 12, "twaalf bootjes in de haven")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen"):
		waar(not "die_komt_later" in zinnen, "er wordt niets beloofd: het verhaal is uit")
		_tik_midden(r._boven.get_node("slot/verder"))
		if Hoofd.is_er(16):
			if await _wacht(_ander_verhaal.bind(r.get_instance_id()), "verder: verhaal 4 begint"): gelijk([h.regie.nummer, h.regie.reis.plek, h.regie.avond], [16, "strandpoort", false], "het is ochtend bij de strandpoort")
		else: await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "terug naar de deur")      # in een uitgave zonder verhaal 4 staat het kind weer voor de deur
	await _eind()

func test_langs_de_bootjes() -> void: await _van_begin_tot_eind("rechts")
func test_langs_de_maan() -> void: await _van_begin_tot_eind("links")
