# SPDX-License-Identifier: GPL-3.0-or-later
extends H28Echt
## Hoofdstukje 28 in echte tijd, met een vinger op het glas: van de kist tot de wolken. In twee stukken, dan duurt het niet te lang.

const KIJKT := 20.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 7.0                      ## s: langer zegt er nooit niemand iets. (Op zee is het even heel stil: dan schuift er iets onder de boot door)

var wachtte := {}                      ## waar het verhaal op wachtte

## Speelt van deze stap tot die, en meet hoe lang het kind alleen kijkt, hoe lang het stil is, en wie er in beeld zijn.
func _meet(van: Dictionary, tot: String) -> Regie:
	_met_microfoon("goed")
	await _in(28, van)
	var r: Regie = h.regie
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]
	var k := Kijkt.new()
	var samen := {}
	await _tot(tot, "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_._wacht["soort"] == "tik": wachtte[r_._wacht["wat"]] = true
		if r_.op_plek() and Zwerfproef.te_veel_dieren(r_.wereld.dieren().keys()): samen[str(r_.wereld.dieren().keys())] = true
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("tot %s: %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [tot, r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	waar(r._gespeeld < 260.0, "en het duurt niet te lang: %.0f tellen" % r._gespeeld)
	gelijk(samen, {}, "nooit meer dan twee dieren naast jou en Stip")
	gelijk(Geluid.mist, [], "elk geluid is er")
	return r

func test_op_de_steiger() -> void:
	var r := await _meet({}, "bult")
	gelijk(["kist", "petkaart", "touw"].map(func(d: String) -> String: return str(r.reis.beelden["steiger/" + d][0])), ["kist#muis_kauwt", "petkaart#licht", "niets"], "de kist is open, het kaartje hangt aan de pet, en het touw is mee")
	gelijk([r.reis.plek, r.wereld.dier("speler").plaat, r.wereld.dier("maatje").plaat, r.wereld.dier("speler").houding], ["zee", "konijn@zwemvest", "stip@zwemvest", "zit"], "jullie zitten in de boot, met een zwemvest aan")
	await _eind()

func test_op_zee() -> void:
	var r := await _meet({}.merged(H28Stand.van("zwaai")), "klaar")
	waar("ze_geven_elkaar_een_hand" in zinnen, "bij de sleep geven ze elkaar een hand: %s" % [zinnen.slice(-8)])
	waar(wachtte.has("toeter_klaar"), "en na de golf vaart het kind gewoon door, tot het op het vinkje tikt: %s" % [wachtte.keys()])
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[28], {}], "uit")
	gelijk(["touw", "oogbord", "vlag"].map(func(d: String) -> String: return str(r.wereld.ding(d)["naam"]).rstrip("0123456789")), ["touw#strak", "oogbord#licht", "vlag#slap"], "de walvis heeft het touw, en de boot ligt weer stil")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.is_thuis("ajn"), h.regie.reis.plek, h.regie.wereld.ding("kist")["naam"], h.regie.wereld.dier("speler").plaat], [28, false, "steiger", "kist#dicht", "konijn"], "het begint weer vooraan: zonder Ajn, de kist dicht, en zonder zwemvest")
	await _eind()

## Doet het kind niets waar het alleen mag tikken, dan gebeurt het na een paar tellen toch, en zegt niemand er iets van.
func test_toekijken_mag() -> void:
	_met_microfoon("goed")
	await _in(28, H28Stand.van("habl"))
	var r: Regie = h.regie
	var eind := Time.get_ticks_msec() + GENOEG
	while not r.is_af("zwaai") and Time.get_ticks_msec() < eind: await _beeld()
	waar(r.is_af("zwaai"), "van de sleutel tot op zee, zonder een tik: %s" % [r.reis.klaar.slice(-1)])
	gelijk(zinnen.filter(func(z: String) -> bool: return z.begins_with("hint") or z == "tik_op_mij"), [], "en niemand zei er iets van: %s" % [zinnen])
	await _eind()

## Stuurt het kind niet, dan zwemt de walvis zelf langs de bellen, en gaat het verhaal gewoon verder.
func test_niet_sturen() -> void:
	_met_microfoon("goed")
	await _in(28, H28Stand.van("met"))
	var r: Regie = h.regie
	var eind := Time.get_ticks_msec() + GENOEG
	while not r.is_af("sleep") and Time.get_ticks_msec() < eind: await _beeld()
	waar(r.is_af("sleep"), "de sleep komt vanzelf vol")
	waar(r.borden().all(func(o: Opschrift) -> bool: return o.visible), "en daarna hangen de letters weer op hun borden")
	await _eind()
