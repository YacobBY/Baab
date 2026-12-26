# SPDX-License-Identifier: GPL-3.0-or-later
extends H10proef
## Hoofdstukje 10 in echte tijd, met een vinger op het glas: van de donkere lantaarn tot het laatste beeld.

const KIJKT := 22.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 11.0                     ## s: langer zegt er nooit niemand iets. De langste keer is het laatste beeld: dat heeft geen woorden, en mag rustig

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	var r := await _na("")
	Geluid.mist.clear()
	var meest := [0]
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if _wie_er_zijn(r_).size() > meest[0]: meest[0] = _wie_er_zijn(r_).size()
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat or r_._stap == "nacht" else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 120.0 and r._gespeeld < 360.0, "hoogstens zes minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(meest[0], 2, "nooit meer dan twee dieren naast jou en Stip, met de zusjes als een")
	gelijk(Geluid.mist.filter(func(g: String) -> bool: return not g.begins_with("stem/ar/") and not g.begins_with("ar/")), [], "elk geluid is er")
	gelijk(Staat.tas, ["kwast", "briefje_waaw"], "op het briefje in je tas is een letter wakker")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[10], {}], "uit")
	gelijk(r.bootjes.filter(func(b: Bootje) -> bool: return is_instance_valid(b) and b.wakker and b.lading == "nacht").size(), 8, "acht bootjes met licht in de haven")
	gelijk([r.wereld.ding("deurtje")["naam"], r.wereld.ding("luiken")["naam"], r.wereld.ding("toren")["naam"], r.wereld.ding("bankjebord")["naam"], r.wereld.ding("trapdeur")["naam"].get_slice("#", 0)],
		["deurtje#dicht", "luiken#dicht", "toren#luikje", "bankjebord#licht", "trapdeur"], "alles is dicht voor de nacht, je bord geeft licht, en ver weg glimt een derde deur")
	gelijk(["baba", "speler", "maatje"].map(func(id: String) -> Array: return [r.wereld.dier(id).houding, r.wereld.dier(id).hoogte > 0.0]), [["zit", true], ["zit", true], ["zit", true]], "Baba, jij en Stip zitten op het bankje")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen"):
		waar(not "die_komt_later" in zinnen, "er wordt niets beloofd: het verhaal is uit")
		_tik_midden(r._boven.get_node("slot/verder"))
		if Hoofd.is_er(11):
			if await _wacht(_ander_verhaal.bind(r.get_instance_id()), "het volgende verhaal"): gelijk(h.regie.nummer, 11, "verhaal 3 begint")
		else: await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "terug naar de deur")      # in een uitgave zonder verhaal 3 staat het kind weer voor de deur
	await _eind()
