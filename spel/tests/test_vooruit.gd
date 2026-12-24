# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wat er klaargezet wordt terwijl het spel nog laadt (Hoofd.laad_vooruit). Dat gebeurt alleen in de browser: hier draait elk stuk een keer, en het laat niets achter.
func test_elk_stuk_lukt_en_laat_niets_achter() -> void:
	var h := await hoofd()
	var voor := JSON.stringify(Staat.gegevens)
	var onder := Control.new()
	onder.size = h.size
	h.add_child(onder)
	for stuk: Callable in load("res://verhaal/hoofdstuk1.gd").vooruit():
		var had := onder.get_child_count()
		stuk.call(onder)
		await beelden(2)
		waar(onder.get_child_count() >= had, "er verdween iets")
	waar(onder.get_child_count() >= 12, "er hing maar weinig onder de titel: %d" % onder.get_child_count())
	onder.free()
	await beelden(2)
	gelijk(JSON.stringify(Staat.gegevens), voor, "wat het spel onthoudt")
	gelijk(h.naam, "titel", "scherm")
	gelijk(Geluid._plek_laag, "", "de zee klinkt nog niet")
	gelijk(Geluid.mist, [], "geluiden die er niet zijn")
	gelijk(h.regie, null, "er loopt nog geen verhaal")
	ruim_op()

## Een kind dat hier voor het eerst komt wacht alleen op wat er meteen achter de deur ligt. De rest komt klaar te staan terwijl het naar de deur kijkt, en daar merkt het niets van.
func test_de_letters_komen_als_het_beginscherm_er_al_staat() -> void:
	var h := await hoofd()
	var h1: GDScript = load("res://verhaal/hoofdstuk1.gd")
	var voor: int = Hoofd.eerst_klaar(1)
	gelijk([voor, Hoofd.eerst_klaar(2)], [h1.EERST_KLAAR, Hoofd.ALLES], "zoveel stukken eerst")
	var hing := {}
	var kijk := func() -> void:
		for l in h.get_children(): if l is CanvasLayer and l.layer < 0: for c in l.get_child(0).get_children(): hing[c.get_script().get_global_name() if c.get_script() != null else &""] = true
	boom().process_frame.connect(kijk)
	Hoofd.rust = false
	var stond := [JSON.stringify(Staat.gegevens), Staat.plek, Geluid._plek_laag, h.scherm]
	await h.laad_vooruit(1, 0.0, 0, voor)
	waar(hing.has(&"Paneel") and not hing.has(&"TekenVlak"), "voor de deur: %s" % [hing.keys()])
	hing.clear()
	stond[1] = Staat.plek
	Geluid.sfeer("")
	await h.laad_vooruit(1, 0.001, voor)
	Hoofd.rust = true
	boom().process_frame.disconnect(kijk)
	waar(hing.has(&"TekenVlak") and hing.has(&"Bord") and not hing.has(&"Paneel"), "daarna: %s" % [hing.keys()])
	await beelden(3)
	gelijk([JSON.stringify(Staat.gegevens), Staat.plek, Geluid._plek_laag, h.scherm, h.naam], [stond[0], stond[1], "", stond[3], "titel"], "het beginscherm merkt er niets van")
	ruim_op()

## Een zwaar stuk houdt het beeld een kwart tel op. Daarna beweegt alles eerst weer even: anders staat het bij twee van die stukken een halve tel stil.
func test_na_een_zwaar_stuk_is_er_echt_even_adem() -> void:
	var h := await hoofd()
	await beelden(3)
	OS.delay_msec(250)
	var t := Time.get_ticks_msec()
	await h._adem(0.2)
	waar(Time.get_ticks_msec() - t >= 90, "%d ms adem" % (Time.get_ticks_msec() - t))
	await beelden(1)
	ruim_op()

## start.gd haalt het spel in stukken binnen. Een stuk dat er niet meer is zou alleen de browser merken.
func test_de_stukken_van_het_begin() -> void:
	var stukken: Array[String] = load("res://start.gd").STUKKEN
	for pad in stukken + Hoofd.DAARNA: waar(ResourceLoader.exists(pad), pad + " is er")
	for pad in Hoofd.DAARNA: waar(not pad in stukken, pad + " wacht tot na hoofdstukje 1")
	gelijk(ProjectSettings.get_setting("application/run/main_scene"), "res://start.tscn", "het spel begint hier")
	waar(ResourceLoader.exists("res://start.tscn"), "start.tscn is er")

## Het volgende hoofdstukje komt klaar te staan terwijl het kind naar het slot kijkt. Op het dak is het dan nacht, en achter de poort ligt het plein: wat daar klinkt, blijft klinken.
func test_klaarzetten_verandert_het_geluid_niet() -> void:
	for q: Array in [["wereld", {"plek": "dak", "avond": true, "speler": "konijn", "maatje": Stipje.PLAAT}, "nacht", 5], ["kijkje", {}, "plein", 2]]:
		var h := await hoofd()
		await h.ga(q[0], q[1])
		await beelden(3)
		Geluid.sfeer(q[2])
		var zag := {}
		var kijk := func() -> void: zag[Geluid._plek_laag] = true
		boom().process_frame.connect(kijk)
		Hoofd.rust = false
		await h.laad_vooruit(q[3], 0.001)
		await beelden(4)
		Hoofd.rust = true
		boom().process_frame.disconnect(kijk)
		zag.erase("")                                        # een enkel beeld niets hoor je niet: de laag zakt pas in 0,7 s
		gelijk([zag.keys(), Geluid._plek_laag], [[q[2]], q[2]], "bij %s, terwijl hoofdstukje %d klaargezet wordt" % [q[0], q[3]])
		Geluid.sfeer("")
		ruim_op()

## Het kind gaat al verder terwijl er nog ingelezen wordt. Wat er daarna nog klaargezet zou worden blijft van de nieuwe plek af: op de kade van hoofdstukje 2 klonk de fontein.
func test_wie_al_verder_is_hoort_de_nieuwe_plek() -> void:
	var h := await hoofd()
	await h.ga("kijkje", {})
	await beelden(3)
	Geluid.sfeer("plein")
	Hoofd.rust = false
	var af := [false]
	var laad := func() -> void:
		await h.laad_vooruit(2, 0.05)
		af[0] = true
	laad.call()
	while h._vast.is_empty(): await beelden()                # het is begonnen met inlezen
	Hoofd.rust = true
	await h.ga("wereld", {"plek": "kade", "speler": "konijn", "maatje": Stipje.PLAAT})
	Hoofd.rust = false
	var zag := {}
	for i in 2000:
		zag[[Staat.plek, Geluid._plek_laag]] = true
		if af[0]: break
		await beelden()
	await beelden(4)
	zag[[Staat.plek, Geluid._plek_laag]] = true
	Hoofd.rust = true
	waar(af[0], "het inlezen houdt op")
	gelijk(zag.keys(), [["kade", "zee"]], "de plek en wat er klinkt")
	Geluid.sfeer("")
	ruim_op()
