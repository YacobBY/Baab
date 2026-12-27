# SPDX-License-Identifier: GPL-3.0-or-later
extends H20proef
## Hoofdstukje 20 in echte tijd, met een vinger op het glas: van de wand van Baba tot het laatste beeld op het dak.

const KIJKT := 25.0                    ## s: langer kijkt het kind nooit alleen maar. Dat is het raam in de toren dat opengaat: daar is alles stil, en dat hoort zo
const STIL := 14.0                     ## s: en langer zegt er nooit niemand iets, op datzelfde moment. Het laatste beeld heeft geen woorden

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	var r := await _na("")
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat or r_._stap == "nacht" else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 120.0 and r._gespeeld < 360.0, "hoogstens zes minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] > 6.0 and stil[1] < STIL and stil[3] == "zwaait", "het is een hele tijd stil als het raam opengaat, en nergens anders langer: %.1f tellen bij %s" % [stil[1], stil[3]])
	gelijk(Geluid.mist.filter(func(n: Variant) -> bool: return not str(n).begins_with("nl/")), [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"], Staat.tas], [[20], {}, ["boekje", "kwast", "briefje"]], "uit, en alles zit nog in je tas")
	for w: String in ["doekkaan", "hoenaa"]: waar("ar/woord_" + w in stemmen, "het bord zei %s" % w)
	gelijk([r.reis.plek, r.wereld.ding("toren")["naam"], str(r.wereld.ding("bakkerdeur")["naam"]).get_slice("#", 0), r.wereld.ding("hierbord")["naam"]], ["dak", "toren#half_laag", "bakkerdeur", "hierbord#licht"], "het laatste beeld: een raam lager brandt het, bij de bakker glimt een vijfde deur, en jouw bord geeft licht")
	gelijk(["speler", "maatje"].map(func(id: String) -> String: return r.wereld.dier(id).houding), ["slaapt", "slaapt"], "jij en Stip slapen op het dak")
	gelijk(r.bootjes.filter(func(b: Bootje) -> bool: return is_instance_valid(b) and b.wakker and b.lading == "nacht").size() + r.kade["boot"]["thuis"].size(), 16, "zestien bootjes in de haven")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen"):
		waar(not "die_komt_later" in zinnen, "er wordt niets beloofd: het verhaal is uit")
		_tik_midden(r._boven.get_node("slot/verder"))
		if not Hoofd.is_er(21): await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "terug naar de deur")      # tot verhaal 5 er is staat het kind weer voor de deur
	await _eind()
