# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 6 in echte tijd, met een vinger op het glas: van de bootjes tot de tuindeur open is, en de zusjes weg zijn.

const KIJKT := 21.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

## Een bootje is geen ding van de plek: de regie weet waar het ligt.
func _tik_op(wat: String) -> void:
	if not wat.begins_with("bootje:"): return super(wat)
	if h.regie.vlakken().has(wat): _tik(h.regie.wereld.get_global_transform() * h.regie.vlakken()[wat].get_center())
	else: fout("op %s kan het kind niet tikken" % wat)

func _dieren(r: Regie) -> Array: return r.wereld.dieren().keys() if r.op_plek() else []

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(6)
	var r: Regie = h.regie
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	var samen := {}                    # wie er samen in beeld waren
	var naar_zee := [false]            # dit kind tikt meteen: dan praat Yara eerst uit, voor het beeld naar het volgende bootje gaat
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_._spreekt == "yara_onze_koffer" and r_.wereld._zoom.z > 1.0: naar_zee[0] = true
		if Zwerfproef.te_veel_dieren(_dieren(r_)): samen[str(_dieren(r_))] = true
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 90.0 and r._gespeeld < 360.0, "hoogstens zes minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	waar(not naar_zee[0], "Yara is te zien zolang ze praat")
	gelijk(samen, {}, "nooit meer dan twee dieren naast jou en Stip")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[6], {}], "uit")
	gelijk([r.wereld.ding("tuindeur")["naam"], r.wereld.ding("tuindeurbord")["naam"], r.wereld.ding("tak")["naam"], r.wereld.ding("kleintje")["naam"]], ["tuindeur#open", "tuindeurbord#licht", "tak#zonder", "kleintje#0"], "de deur is open, haar bord geeft licht, de bes is leeg, en het kleintje zit op de muur")
	var over: Array = _dieren(r)
	over.sort()
	gelijk(over, ["maatje", "speler", "tuinman"], "de zusjes zijn de tuin in")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen"):
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(func() -> bool: return h.regie != r and h.regie != null and h.regie.paneel != null and not h._wisselt, "nog eens")
		gelijk([h.regie.nummer, h.regie.reis.plek, Staat.tas, Staat.gegevens["thuis"]], [6, "kade", ["kwast", "briefje"], ["baa", "alif", "noen", "raa"]], "het begint weer op de kade, zonder koffer, en zonder Taa en Waaw")
	await _eind()
