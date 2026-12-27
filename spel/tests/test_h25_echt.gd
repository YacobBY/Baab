# SPDX-License-Identifier: GPL-3.0-or-later
extends H25proef
## Hoofdstukje 25 in echte tijd, met een vinger op het glas: van de tafel vol brood tot de zesde deur, op een telefoon, en dan verder.

const KIJKT := 25.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 11.0                     ## s: langer zegt er nooit niemand iets, behalve als de stad aangaat, als Dana zwemt, en in het laatste beeld

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	var r := await _na("")
	Geluid.mist.clear()
	var meest := [0]
	var stil := [0.0, 0.0, tijd, ""]
	var k := Kijkt.new()
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		meest[0] = maxi(meest[0], _wie_er_zijn(r_).size())
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat or r_._stap in ["stad_van_goud", "dana_zwemt", "nacht"] else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 150.0 and r._gespeeld < 420.0, "hoogstens zeven minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	waar(meest[0] <= 2, "nooit meer dan twee dieren naast jou en Stip: %d" % meest[0])
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[25], {}], "uit")
	for w: String in ["findjaan", "manaara", "hadieja"]: waar("ar/woord_" + w in stemmen, "elk bord zei zijn woord: %s" % w)
	gelijk(["rana", "nabil", "toren"].filter(func(w: String) -> bool: return Staat.heeft("belletje_" + w)).size(), 1, "precies een van de drie kreeg het pakje")
	gelijk([r.wereld.ding("toren5")["naam"], str(r.wereld.ding("zeemuur5")["naam"]).get_slice("#", 0), r.wereld.ding("tafel5")["naam"], r.wereld.ding("stadsbord")["naam"]], ["toren5#laag", "zeemuur5", "tafel5#leeg", "stadsbord#licht"], "het laatste beeld")
	gelijk(["speler", "maatje"].filter(func(id: String) -> bool: return r.wereld.dier(id).visible), [], "jij en Stip liggen tussen de zakken")
	gelijk(r.bootjes.filter(func(b: Bootje) -> bool: return is_instance_valid(b) and b.wakker and b.lading == "nacht").size() + r.kade["boot"]["thuis"].size(), 20, "twintig bootjes in de haven")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen"):
		waar(not "die_komt_later" in zinnen, "er wordt niets beloofd: het verhaal is uit")
	await _eind()
