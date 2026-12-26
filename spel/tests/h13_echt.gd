# SPDX-License-Identifier: GPL-3.0-or-later
class_name H13Echt
extends H13proef
## Hoofdstukje 13 in echte tijd van begin tot eind, met een vinger op het glas: met de dadels eerst (test_h13_echt.gd) of met de vis eerst (test_h13_vis_echt.gd). Elke zin in de volgorde van het
## verhaal, het kind kijkt nergens lang alleen maar toe, en op geen enkel beeld staat er iets in goud dat er niet mag staan.

const KIJKT := 19.0                    ## s: langer kijkt het kind nooit achter elkaar alleen maar
const STIL := 10.0                     ## s: langer zegt er nooit niemand iets. (De langste keer leggen de bootjes aan, en houdt Nabil zijn neus bij een bord)

var vis := false
func _tik_op(wat: String) -> void: super("pan" if vis and wat == "doek" and h.regie.is_af("dag") and not h.regie.is_af("samak") else wat)

func _dieren() -> Array: return h.regie.wereld.dieren().keys() if h.regie.op_plek() else []

## De zinnen van het verhaal zelf, zoals ze in docs/VERHAAL-3.md bij "De markt" onder "Stap voor stap" staan, per stap. Zonder dat bestand (in een bouw) niets.
static func uit_het_verhaal() -> Dictionary:
	var pad := ProjectSettings.globalize_path("res://").path_join("../docs/VERHAAL-3.md")
	if not FileAccess.file_exists(pad): return {}
	var stuk := FileAccess.get_file_as_string(pad).get_slice("## Hoofdstukje 3.", 1).get_slice("### Stap voor stap", 1).get_slice("### Als het anders loopt", 0)
	var id_van := {}
	for id: String in Zinnen.alle(): if not id_van.has(Zinnen.tekst(id)) or id in ["roep_zijn_naam"]: id_van[Zinnen.tekst(id)] = id
	var uit := {}
	var nr := 0
	for regel in stuk.split("\n"):
		if regel.get_slice(".", 0).is_valid_int() and not regel.begins_with(" "): nr = int(regel.get_slice(".", 0))
		for deel in regel.split("«").slice(1): uit.get_or_add(nr, []).append(id_van.get(deel.get_slice("»", 0), "geen zin: " + deel.get_slice("»", 0)))
	return uit

func _speel_uit() -> void:
	_met_microfoon("goed")
	var r := await _na("")
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]
	var k := Kijkt.new()
	var fout_goud := {}
	var samen := {}
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		for g: String in gevaar(r_): fout_goud[g] = true
		if Zwerfproef.te_veel_dieren(_dieren()): samen[str(_dieren())] = true
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("+ het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	gelijk(fout_goud.keys(), [], "nergens staat er iets in goud dat iets anders betekent")
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 90.0 and r._gespeeld < 360.0, "hoogstens zes minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(samen, {}, "nooit meer dan twee dieren naast jou en Stip")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk(stemmen.filter(func(s: String) -> bool: return s.ends_with("afgekapt")), [], "niemand praat door een ander heen")
	var stap := uit_het_verhaal()
	if not stap.is_empty():
		stap[5].erase("kijk_eens_naar_taa")                  # die komt pas na twee luipaarden ...
		stap[5].remove_at(stap[5].rfind("haan_verse_luipaard"))      # ... en die roept hij dan nog eens
		var volg: Array = [1, 2, 3, 4, 5, 6, 7, 8, 9] if not vis else [1, 2, 3, 4, 7, 8, 5, 6, 9]
		var wil := []
		for n: int in volg: wil.append_array(stap[n])
		wil.erase("haan_wat_verkopen_we")                    # dat vraagt hij als het dag is, en na de vis nog eens
		waar(wil.size() > 30, "de zinnen van het verhaal: %d" % wil.size())
		gelijk(zinnen.filter(func(z: String) -> bool: return z in wil), wil, "elke zin, in de volgorde van het verhaal")
	gelijk(zinnen.filter(func(z: String) -> bool: return ":" in z), ["fluister:jawm:haanbord", "groet:haan:jaa_naas"] + (["groet:rana@vol:anaa_hoenaa", "fluister:samak:viskraambord"] if not vis else ["fluister:samak:viskraambord", "groet:rana@vol:anaa_hoenaa"])
		+ ["groet:haan:tamr", "groet:haan:wasamak"], "en wat er in het Arabisch gezegd wordt")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen aan het eind"):
		gelijk(["luik", "luik_dadel", "doek", "viskist", "mand", "haanbord", "viskraambord", "dadelkraambord"].map(_naam), ["luik#open", "luik_dadel#open", "niets", "viskist#0", "mand", "haanbord#licht", "viskraambord#licht", "dadelkraambord#licht"], "alles is open, en alle borden geven licht")
		gelijk(borden(r).map(func(q: Array) -> Array: return q[1]), [["يوم"], ["سمك"], ["تمر"], ["ما"]], "op allebei de kramen klopt het")
		var over := _dieren()
		over.sort()
		gelijk(over, ["maatje", "speler"], "de haan is naar de grote trap gevlogen")
		gelijk([Staat.gegevens["klaar"], Staat.gegevens["thuis"].slice(-2)], [[13], ["miem", "sien"]], "en alles is bewaard")
	await _eind()
