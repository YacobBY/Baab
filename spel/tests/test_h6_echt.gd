# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 6 in echte tijd, met een vinger op het glas: van de bootjes tot de tuindeur open is, en de zusjes weg zijn.

const KIJKT := 19.0                    ## s: langer kijkt het kind nooit alleen maar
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
	var bij_de_deur: Array[Vector2] = []      # waar jij en Stip staan als de tuindeur aan de beurt is
	var sprong := [0.0, false]         # boe! Zo hoog springt de kop van Stip. Dat is in een kwart tel voorbij: daarom gaat de proef even gewoon hard, vanaf dat het kind de krul schrijft
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_._spreekt == "yara_onze_koffer" and r_.wereld._zoom.z > 1.6: naar_zee[0] = true
		if r_._stap == "deur" and r_._wacht["soort"] == "tik": bij_de_deur.assign(["speler", "maatje"].map(func(id: String) -> Vector2: return r_.wereld.dier(id).voet()))
		sprong[1] = r_._stap == "toeter" and r_._spreekt != "krul_is_de_oe" and (sprong[1] or r_._wacht["soort"] == "schrijf")
		_vaart(1.0 if sprong[1] else SNEL)
		if r_._spreekt == "stuk_boe": sprong[0] = maxf(sprong[0], r_.paneel.hoofd._op)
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
	waar(sprong[0] > 6.0, "boe! Iedereen springt omhoog: %s" % sprong[0])
	waar(bij_de_deur.size() == 2 and bij_de_deur[0].distance_to(Vector2(94, 316)) < 4.0 and bij_de_deur[1].x - bij_de_deur[0].x > 40.0, "is de deur aan de beurt, dan staan jullie er al, naast elkaar: %s" % [bij_de_deur])
	gelijk(samen, {}, "nooit meer dan twee dieren naast jou en Stip")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[6], {}], "uit")
	gelijk([r.wereld.ding("tuindeur")["naam"], r.wereld.ding("tuindeurbord")["naam"], r.wereld.ding("tak")["naam"], r.wereld.ding("kleintje")["naam"]], ["tuindeur#open", "tuindeurbord#licht", "tak#zonder", "kleintje#0"], "de deur is open, haar bord geeft licht, de bes is leeg, en het kleintje zit op de muur")
	var over: Array = _dieren(r)
	over.sort()
	gelijk(over, ["maatje", "speler", "tuinman"], "de zusjes zijn de tuin in")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen"):
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, h.regie.reis.plek, Staat.tas, Staat.gegevens["thuis"]], [6, "kade", ["kwast", "briefje"], ["baa", "alif", "noen", "raa"]], "het begint weer op de kade, zonder koffer, en zonder Taa en Waaw")
	await _eind()

## Tikt het kind op de poort, dan lopen jullie daarheen. Springen de zusjes aan wal, dan staan jullie weer op je eigen plek: anders staan ze vlak voor jullie neus.
func test_terug_op_je_plek() -> void:
	_met_microfoon("goed")
	await _in(6)
	var ver := [0.0]
	if await _tot("koffer", "tik", func(r_: Regie) -> void:
			if r_._spreekt == "zusjes_komen_vandaag" and ver[0] == 0.0:
				ver[0] = 1.0
				_tik_op("poort")
			if ver[0] > 0.0 and r_.wereld.dier("speler") != null: ver[0] = maxf(ver[0], r_.wereld.dier("speler").voxel.distance_to(r_.wereld.staplek("speler")))):
		waar(ver[0] > 10.0, "jullie liepen naar de poort: %s" % ver[0])
		for wie: String in ["speler", "maatje"]: waar(h.regie.wereld.dier(wie).voxel.distance_to(h.regie.wereld.staplek(wie)) < 2.0, "%s staat weer op zijn plek: %s" % [wie, h.regie.wereld.dier(wie).voet()])
	await _eind()
