# SPDX-License-Identifier: GPL-3.0-or-later
extends H12proef
## Hoofdstukje 12 in echte tijd, met een vinger op het glas: van begin tot eind, elke zin in de volgorde van het verhaal, en het kind kijkt nergens lang alleen maar toe.

const KIJKT := 20.0                    ## s: langer kijkt het kind nooit achter elkaar alleen maar
const STIL := 9.0                      ## s: langer zegt er nooit niemand iets. (De langste keer gaan de lampen aan, vliegen de luiken open, en ritselt het boek)

## De zinnen van het verhaal zelf, zoals ze in docs/VERHAAL-3.md bij "Sst: Laam en het rondje" onder "Stap voor stap" staan, op volgorde. Zonder dat bestand (in een bouw) niets.
func _uit_het_verhaal() -> Array:
	var pad := ProjectSettings.globalize_path("res://").path_join("../docs/VERHAAL-3.md")
	if not FileAccess.file_exists(pad): return []
	var stuk := FileAccess.get_file_as_string(pad).get_slice("## Hoofdstukje 2.", 1).get_slice("### Stap voor stap", 1).get_slice("### Als het anders loopt", 0)
	var id_van := {}
	for id: String in Zinnen.alle(): if not id_van.has(Zinnen.tekst(id)): id_van[Zinnen.tekst(id)] = id
	var uit := []
	for deel in stuk.split("«").slice(1): uit.append(id_van.get(deel.get_slice("»", 0), "geen zin: " + deel.get_slice("»", 0)))
	return uit

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	var r := await _na("")
	Geluid.mist.clear()
	var meest := [0]
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		meest[0] = maxi(meest[0], _dieren(r_))
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 90.0 and r._gespeeld < 360.0, "hoogstens zes minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(meest[0], 2, "nooit meer dan twee dieren naast jou en Stip: de leeuw en Rana")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk(stemmen.filter(func(s: String) -> bool: return s.ends_with("afgekapt")), [], "niemand praat door een ander heen")
	var verhaal := _uit_het_verhaal()
	verhaal.insert(verhaal.find("laam_is_thuis") + 1, "roep_zijn_naam")      # daar staat alleen dat het kind mag roepen; hier vraagt Stip het ook, net als in de andere hoofdstukjes
	waar(verhaal.size() > 35, "de zinnen van het verhaal: %d" % verhaal.size())
	gelijk(zinnen.filter(func(z: String) -> bool: return z in verhaal), verhaal.filter(func(z: String) -> bool: return z != "nu_jij"), "elke zin, in de volgorde van het verhaal")
	gelijk(zinnen.filter(func(z: String) -> bool: return ":" in z or z.begins_with("woord_laa")), ["groet:leeuw:salaam", "fluister:laa:koektrommel", "woord_laa", "woord_laa", "woord_laa"], "en wat er in het Arabisch gezegd wordt: de trommel drie keer nee")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen aan het eind"):
		gelijk(["boek", "gordijn", "nachtbord", "koektrommel", "boeken", "sok", "karretje"].map(_naam), ["boek#goud", "gordijn#dicht", "nachtbord#nachtlicht", "koektrommel#koekjes", "boeken#om", "sok#in", "karretje"], "zo staat het erbij")
		gelijk([r.wereld.dier("leeuw").houding, r.wereld.dier("rana") != null, r.wereld.ding("laars")["s"].visible], ["slaapt", true, false], "de leeuw slaapt, Rana is er nog, en de laars is Laam")
		gelijk([Staat.tas, Staat.gegevens["klaar"]], [["boekje", "kwast", "briefje", "deksel"], [12]], "en alles is bewaard")
	await _eind()
