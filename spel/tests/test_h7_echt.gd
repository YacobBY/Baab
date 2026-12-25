# SPDX-License-Identifier: GPL-3.0-or-later
extends H7proef
## Hoofdstukje 7 in echte tijd, met een vinger op het glas: van begin tot eind, elke zin in de volgorde van het verhaal, en het kind kijkt nergens lang alleen maar toe.

const KIJKT := 17.0                    ## s: langer kijkt het kind nooit achter elkaar alleen maar
const STIL := 10.0                     ## s: langer zegt er nooit niemand iets. (De langste keer komt het water, groeit er een plant, en giechelt er iemand)

## De zinnen van het verhaal zelf, zoals ze in docs/VERHAAL-2.md bij "Het bloembed" onder "Stap voor stap" staan, op volgorde. Zonder dat bestand (in een bouw) niets.
func _uit_het_verhaal() -> Array:
	var pad := ProjectSettings.globalize_path("res://").path_join("../docs/VERHAAL-2.md")
	if not FileAccess.file_exists(pad): return []
	var stuk := FileAccess.get_file_as_string(pad).get_slice("## Hoofdstukje 2.", 1).get_slice("### Stap voor stap", 1).get_slice("### Als het anders loopt", 0)
	var id_van := {}
	for id: String in Zinnen.alle(): if not id_van.has(Zinnen.tekst(id)): id_van[Zinnen.tekst(id)] = id
	var uit := []
	for deel in stuk.split("«").slice(1): uit.append(id_van.get(deel.get_slice("»", 0), "geen zin: " + deel.get_slice("»", 0)))
	return uit.filter(func(z: String) -> bool: return not z in ["yara_ja_hoor", "kijk_eens_naar_noen", "wie_hoor_je_hier"])      # die komen alleen als er eerst meisjes staat, en de laatste vraagt Stip niet aan wie al koos

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	var r := await _na("")
	Geluid.mist.clear()
	var meest := [0]
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	var oud := {}                      # plant -> wat er nog in de ballon stond toen zijn bordje kwam
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_._stap in ["baa", "taa", "waaw"] and r_._wacht["soort"] == "schrijf" and not oud.has(r_._stap): oud[r_._stap] = r_.paneel.tekst() if r_.paneel.toont_klank() else ""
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
	gelijk(oud, {"baa": "", "taa": "", "waaw": ""}, "bij een nieuw bordje staat niet meer in de ballon wat de vorige letter zei")
	gelijk(meest[0], 2, "nooit meer dan twee dieren naast jou en Stip: de tuinman, en de zusjes samen")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk(stemmen.filter(func(s: String) -> bool: return s.ends_with("afgekapt")), [], "niemand praat door een ander heen")
	var verhaal := _uit_het_verhaal()
	waar(verhaal.size() > 30, "de zinnen van het verhaal: %d" % verhaal.size())
	gelijk(zinnen.filter(func(z: String) -> bool: return z in verhaal and z != "nu_jij"), verhaal.filter(func(z: String) -> bool: return z != "nu_jij"), "elke zin, in de volgorde van het verhaal")
	gelijk(zinnen.filter(func(z: String) -> bool: return ":" in z), ["groet:rana:anaa_hoenaa", "groet:zusjes:nahnoe_hoenaa", "fluister:nabaat:bloembed", "groet:zusjes:laa", "fluister:toet:moerbeiboom"], "en wat er in het Arabisch gezegd wordt")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen aan het eind"):
		gelijk([r.wereld.ding("bloembed")["naam"], r.wereld.ding("moerbeiboom")["naam"], r.wereld.ding("klimop")["naam"].get_slice("#", 1), r.wereld.ding("kleintje")["naam"].get_slice("#", 0)], ["bloembed#fris", "moerbeiboom#vol", "paadje", "kleintje"], "het bed en de boom hebben water, achter de klimop loopt een paadje, en het kleintje zit op het hekje")
		gelijk([r.wereld.dier("rana"), r.wereld.dier("noera") != null, r.wereld.dier("yara") != null, r.wereld.dier("tuinman") != null], [null, true, true, true], "Rana haalt handdoeken, de anderen staan er")
		gelijk([Staat.gegevens["planten"].size(), Staat.gegevens["klaar"]], [4, [7]], "en alles is bewaard")
	await _eind()
