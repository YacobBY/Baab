# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## Het hoofdstukje in echte tijd, alleen tien keer zo snel: met de stemmen, de film, de sprongen en het wachten. De andere proeven spelen in de rust-stand, en
## daar valt niet op wat er tussen twee stappen misgaat.
const SNEL := 10.0
var h: Hoofd
var zinnen: Array[String] = []         ## wat er klonk, in volgorde
var _us := 0

func _begin(vlaggen := {}) -> void:
	h = await hoofd()
	Staat.gegevens["vlaggen"] = vlaggen
	Hoofd.rust = false
	Engine.time_scale = SNEL
	Geluid.set_process(false)                             # die telt op de klok: hieronder krijgt hij zijn tijd zelf
	_us = Time.get_ticks_usec()
	zinnen.clear()

func _eind() -> void:
	h.stop_verhaal()
	for i in 600: if i < 10 or h._wisselt: await _beeld()      # wat nog wachtte loopt eerst leeg
	Engine.time_scale = 1.0
	Geluid.zwijg()
	Geluid.set_process(true)
	ruim_op()

## Een beeld verder; de stemmen gaan even veel sneller als de rest.
func _beeld() -> void:
	await beelden()
	var nu := Time.get_ticks_usec()
	Geluid._stap(minf((nu - _us) / 1000000.0, 0.1) * SNEL)
	_us = nu

## Speelt tot stap `tot` met wachten op `soort` ("" = zodra die stap er is). `elke`: wordt elk beeld geroepen, met de regie.
func _tot(tot: String, soort := "", elke := Callable()) -> bool:
	var eind := Time.get_ticks_msec() + 60000
	var straks := 0
	while Time.get_ticks_msec() < eind:
		await _beeld()
		if tot == "kijkje" and h.naam == "kijkje": return true
		var r: Regie = h.regie
		if r == null or not is_instance_valid(r) or r.paneel == null: continue
		var s := r.stand()
		if s["zin"] != "" and (zinnen.is_empty() or zinnen[-1] != s["zin"]): zinnen.append(s["zin"])
		if elke.is_valid(): elke.call(r)
		if s["stap"] == tot and (soort == "" or s["wacht"]["soort"] == soort): return true
		if Time.get_ticks_msec() < straks: continue
		match s["wacht"]["soort"]:
			"tik":
				straks = Time.get_ticks_msec() + 300
				_tik_op(str(s["wacht"]["wat"]))
			"schrijf": if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
	fout("%s %s komt niet; het laatst: %s" % [tot, soort, h.regie.stand() if h.regie != null else {}])
	return false

func _tik_op(ding: String) -> void:
	var v: Dictionary = h.regie.wereld.vlakken()
	if v.has("ding:" + ding): h.regie.wereld.tik(v["ding:" + ding].get_center())
	else: fout("op %s kan het kind niet tikken" % ding)

func test_van_begin_tot_eind() -> void:
	await _begin()
	h.speel(1)
	await beelden(2)
	if await _tot("opening"):
		waar(h.regie.wereld.dier("speler") != null and h.regie.wereld.dier("maatje") != null, "na de film staan jij en Stip op de kade")
		gelijk([h.regie.wereld.position.y, h.regie.paneel.visible], [h.regie.wereld.position.y, true], "de balk is er")
	var open := [false, 0]
	await _tot("kijkje", "", func(r: Regie) -> void:
		if r._stap != "bord_lezen" or r.bord != null: return
		open[0] = open[0] or str(r.wereld.ding("poort").get("naam", "")).ends_with("poort#open")
		if open[0]: open[1] += 1)
	waar(open[0], "de poort staat open, en het bord hangt er niet meer voor")
	for id: String in ["poort_is_dicht", "hij_heet_baa", "naam_baa", "klank_baa", "giet_hem_vol", "en_zijn_lichtje", "stip", "baa_is_thuis", "kijk_op_zee", "hij_heet_alif", "naam_alif", "klank_alif", "thee_baba", "dan_komt_alif", "bord_wil_nog_een_baa",
		"schrijf_de_eerste", "baab_dat_is_een_deur"]: waar(id in zinnen, id + " klinkt")
	waar(zinnen.find("hij_heet_baa") < zinnen.find("hij_zegt_b") and zinnen.find("hij_zegt_b") < zinnen.find("roep_zijn_naam"), "op volgorde")
	waar(not "hij_hoorde_je" in zinnen, "er was geen microfoon")
	gelijk(Staat.gegevens["klaar"], [1], "af")
	_eind()

## Een kind dat overal op tikt terwijl Stip praat: de les van een letter blijft heel.
func test_overal_op_tikken() -> void:
	await _begin({"kent_stip": true, "zag_film": true})
	h.speel(1)
	var n := [0]
	var les: Array[String] = []
	await _tot("alif_gieten", "schrijf", func(r: Regie) -> void:
		n[0] += 1
		if n[0] % 25 == 0 and not r._wacht["soort"] in ["schrijf", "tik"]: _tik_op(["kruk", "toren", "stadsbord", "poort", "krab"][n[0] / 25 % 5])
		if r.figuur != null and is_instance_valid(r.figuur) and r._spreekt != "" and (les.is_empty() or les[-1] != r._spreekt): les.append(r._spreekt))
	for weg: String in ["kruk_van_nabil", "he_zijn_pet", "de_lamp_is_uit", "zo_heet_de_stad", "lees_jij_later_voor", "dicht_eerst_het_bord"]: waar(not weg in les.slice(1), "%s klinkt niet midden in de les: %s" % [weg, les])
	waar("kruk_van_nabil" in zinnen or "de_lamp_is_uit" in zinnen or "zo_heet_de_stad" in zinnen, "maar daarbuiten zegt ze er wel iets bij")
	_eind()

## De sloep is Baa en de paal wordt Alif. Vlak na elkaar getikt blijft Alif staan, en hij praat nooit met de stem van Baa.
func test_twee_letters_door_elkaar() -> void:
	await _begin({"kent_stip": true, "zag_film": true})
	h.speel(1)
	if not await _tot("paal", "tik"): return
	var r: Regie = h.regie
	while r.bezig(): await _beeld()
	_tik_op("sloep")
	for i in 12: await _beeld()
	_tik_op("paal")
	var mis := [""]
	await _tot("alif_gieten", "", func(q: Regie) -> void:
		if q.figuur == null or not is_instance_valid(q.figuur): return
		if q.figuur.letter == "alif" and q.figuur.praat and q._spreekt.ends_with("_baa"): mis[0] = "Alif praat bij " + q._spreekt
		if q._spreekt in ["hij_heet_alif", "roep_zijn_naam"] and q.figuur.letter != "alif": mis[0] = "Baa staat er bij " + q._spreekt)
	gelijk(mis[0], "", "de letter die er staat is de letter die praat")
	_eind()

## Wie halverwege weggaat gaat verder waar hij was. Wat hij schreef is niet weg.
func test_verder_waar_je_was() -> void:
	await _begin({"kent_stip": true, "zag_film": true})
	h.speel(1)
	if not await _tot("paal", "tik"): return
	h.regie.paneel.vraag_weg(h.regie.naar_de_deur)
	for i in 3: await _beeld()
	waar(h.naam == "wereld", "een tik op het pijltje is nog niet genoeg")
	h.regie.paneel.vraag_weg(h.regie.naar_de_deur)
	while h.naam != "titel" or h._wisselt: await _beeld()
	waar(not Geluid._spelers.any(func(p: AudioStreamPlayer) -> bool: return p.playing and p.stream.resource_path.contains("film")), "op het beginscherm klinkt er niets van het verhaal")
	zinnen.clear()
	h.speel(1)
	if await _tot("paal", "tik"):
		waar(not "poort_is_dicht" in zinnen and not "hij_heet_baa" in zinnen, "het begint niet opnieuw: %s" % [zinnen])
		waar(Staat.is_thuis("baa") and Staat.heeft("verf") and h.regie.bootjes[0].wakker and h.regie.bootjes[0].position == Vector2(203, 178), "Baa is thuis, en zijn bootje ligt aan de kade")
	await _tot("kijkje")
	gelijk(Staat.gegevens["gebleven"], {}, "uitgespeeld: de volgende keer van voren af aan")
	_eind()

## Schrijft het kind een andere letter dan er op het bord hoort, dan komt die kijken, en Stip noemt de letter waar het bord op wacht.
func test_een_andere_letter_op_het_bord() -> void:
	await _begin({"kent_stip": true, "zag_film": true})
	h.speel(1)
	if not await _tot("bord_alif", "schrijf"): return
	var v: TekenVlak = h.regie.vlak
	while h.regie._spreekt != "": await _beeld()
	zinnen.clear()
	var k := Schrijver.kader(Schrijver.romp("baa_los"))
	var past := Transform2D(0.0, Vector2.ONE * 200.0 / k.size.x, 0.0, v.size * 0.5 - k.get_center() * 200.0 / k.size.x)
	for lijn: PackedVector2Array in Schrijver.romp("baa_los") + [PackedVector2Array([Vector2(k.get_center().x, k.end.y + 34.0)])]:
		v._neer(past * lijn[0], 0)
		for p in lijn: v._sleep(past * p)
		v._op()
	for i in 1200:
		await _beeld()
		var z: String = h.regie.stand()["zin"]
		if z != "" and (zinnen.is_empty() or zinnen[-1] != z): zinnen.append(z)
		if z == "" and "bord_wacht_op_alif" in zinnen: break
	gelijk(zinnen.slice(0, 3), ["naam_baa", "hoi_baa_kijken", "bord_wacht_op_alif"], "Baa komt kijken, en het bord wacht op Alif")
	waar(is_instance_valid(h.regie.vlak) and h.regie.stand()["wacht"] == {"soort": "schrijf", "wat": "alif"}, "en het kind mag het gewoon nog eens proberen")
	_eind()
