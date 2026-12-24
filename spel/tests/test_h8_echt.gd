# SPDX-License-Identifier: GPL-3.0-or-later
extends H8proef
## Hoofdstukje 8 in echte tijd, met een vinger op het glas: van de slapende tuin tot het natte huis.

const KIJKT := 20.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 7.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	var r := await _na("")
	Geluid.mist.clear()
	var meest := [0]
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_.op_plek():
			var wie := _wie_er_is(r_)
			meest[0] = maxi(meest[0], wie.size())
			if Zwerfproef.te_veel_dieren(wie): fout("meer dan twee dieren naast jou en Stip: %s" % [wie])
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 90.0 and r._gespeeld < 360.0, "hoogstens zes minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(meest[0], 3, "de tuinman en de twee zusjes, die samen als een tellen")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"], Staat.is_thuis("daal"), "koffer" in Staat.tas], [[8], {}, true, false], "uit, met Daal erbij en zonder de koffer")
	gelijk(["huis", "huisbord", "noerabord", "yarabord", "deurtje", "luiken", "koffer", "klimop", "punt"].map(func(d: String) -> String: return _beeld_van(r, d)),
		["huis#nat", "huisbord#licht", "noerabord#licht", "yarabord", "deurtje#open", "luiken#open", "koffer", "", ""], "het huis is nat, twee borden geven licht, en de klimop is weg")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen"):
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(func() -> bool: return h.regie != null and h.regie != r and h.regie.paneel != null and not h._wisselt, "nog eens")
		gelijk([h.regie.reis.plek, _platen(h.regie), "koffer" in Staat.tas, Staat.is_thuis("daal")], ["tuin", ["tuinman/kruiwagen"], true, false], "van voren af aan: hij snurkt weer, en de koffer zit in de tas")
	await _eind()

## Een kind dat alleen toekijkt: Stip wijst het deurtje aan, en dan komt de tuinman vanzelf los. Het mist niets.
func test_wie_alleen_toekijkt() -> void:
	var r := await _na("daar")
	if await _wacht_op("deurtje"):
		zinnen.clear()
		await _wacht(func() -> bool: return r._stap == "koffer", "hij komt vanzelf los")
		gelijk(zinnen.filter(func(z: String) -> bool: return z in ["hint_bij_het_deurtje", "tuinman_te_klein"]).slice(0, 1) + [zinnen.has("tuinman_te_klein")], ["hint_bij_het_deurtje", true], "eerst de hint, dan plop: %s" % [zinnen])
	await _eind()
