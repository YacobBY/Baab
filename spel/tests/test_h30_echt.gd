# SPDX-License-Identifier: GPL-3.0-or-later
extends H30proef
## Hoofdstukje 30 in echte tijd, met een vinger op het glas: van de pijp die gorgelt tot de toren in de mist.

const KIJKT := 24.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 11.0                     ## s: langer zegt er nooit niemand iets. Het laatste beeld heeft geen woorden, en mag rustig

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	var r := await _na("")
	Geluid.mist.clear()
	var meest := [0]
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_._stap in ["haven", "nacht"]: k.nu = 0.0
		meest[0] = maxi(meest[0], _wie_er_zijn(r_).size())
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat or r_._stap in ["haven", "nacht"] else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 120.0 and r._gespeeld < 420.0, "hoogstens zeven minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	waar(meest[0] <= 2, "nooit meer dan twee dieren naast jou en Stip: %d" % meest[0])
	gelijk(Geluid.mist.filter(func(m: String) -> bool: return not m.begins_with("stem")), [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"], Staat.tas], [[30], {}, ["boekje", "kwast", "briefje_hamza"]], "uit, en op het briefje is de laatste letter wakker")
	gelijk([r.reis.plek, _beeld_van("toren"), _beeld_van("trots")], ["zee", "toren#uit", "trots#droog6"], "de trap ligt droog, en het lichtje is uit")
	gelijk(["speler", "maatje"].filter(func(id: String) -> bool: return r.wereld.dier(id) != null and r.wereld.dier(id).visible), [], "jij en Stip staan niet op het water")
	waar(EigenBord.is_er("welkom") and EigenBord.woord("welkom") == "marhaban", "en het bord van het kind is bewaard")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen"): waar(not "die_komt_later" in zinnen, "er wordt niets beloofd: het verhaal is uit")
	await _eind()
