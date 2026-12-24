# SPDX-License-Identifier: GPL-3.0-or-later
extends H5proef
## Hoofdstukje 5 in echte tijd, met een vinger op het glas: van de donkere zee tot iedereen slaapt.

const STIL := 7.0                      ## s: langer zegt er nooit niemand iets. (De langste keer gaat Rana slapen, en hoor je Nabil aankomen)

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	var r := await _na("")
	Geluid.mist.clear()
	var meest := [0]
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	await _tot("klaar", "", func(r_: Regie) -> void:
		meest[0] = maxi(meest[0], _dieren(r_))
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s" % [r._gespeeld, stil[1], stil[3]])
	waar(r._gespeeld > 90.0 and r._gespeeld < 360.0, "hoogstens zes minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(meest[0], 2, "nooit meer dan twee dieren naast jou en Stip")
	gelijk(Geluid.mist, [], "elk geluid is er")
	waar(EigenBord.is_er("nabil") and "briefje" in Staat.tas and "kwast" in Staat.tas, "je bord hangt er, en het briefje en je kwast zitten in de tas")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[5], {}], "uit")
	gelijk(r.bootjes.map(func(b: Bootje) -> Array: return [b.letter, b.lading, b.wakker]), ["baa", "noen", "raa", "alif"].map(func(l: String) -> Array: return [l, "nacht", true]), "vier bootjes met licht aan de kade")
	gelijk([r.wereld.ding("poort")["naam"], r.wereld.ding("krukbord")["naam"], r.wereld.ding("heuveldeur")["naam"].get_slice("#", 0)], ["poort#dicht", "krukbord#licht", "heuveldeur"], "de poort is dicht, het bord van Nabil geeft licht, en ver weg glimt een deur")
	waar(not r.wereld.ding("pet")["s"].visible, "de pet ligt niet op de kruk: die heeft Nabil op")
	gelijk([r.wereld.dier("speler").houding, r.wereld.dier("maatje").houding], ["slaapt", "slaapt"], "jij en Stip slapen")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen"):
		waar(not "die_komt_later" in zinnen, "er wordt niets beloofd: het verhaal is uit")
		_tik_midden(r._boven.get_node("slot/verder"))
		await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "terug naar de deur")
		gelijk(h.scherm.get_node("raam5").hoe(), "open", "het vijfde raampje is open")
	await _eind()
