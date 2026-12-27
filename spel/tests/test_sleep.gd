# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## De sleep van verhaal 6 (kern/regie/sleep.gd, ui/sleepzee.gd): welke letters meedoen, welke vorm ze krijgen, de les, de mist en vrij spelen. In echte tijd: test_sleep_echt.gd.

func _op_zee(maat := Vector2i(360, 640), nr := 28) -> Regie:
	var h := await hoofd(maat)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = nr
	Staat.begin_van(nr)
	await r.begin("zee", {"staplek": "speler"})
	_gezegd.clear()
	return r

func _spel(r: Regie) -> Sleep: return r._zee_("sleep")

## Met deze acht kan er nooit iets naars komen te staan; dat rekent arabisch_proef.py na. Hier: het zijn precies die acht, en van elke vorm die een rij nodig heeft zijn er streken en een klank.
func test_de_acht_letters() -> void:
	gelijk(Sleep.LETTERS, ["haa_dik", "qaaf", "ajn", "ghajn", "miem", "noen", "faa", "alif"], "geen andere")
	for l: String in Sleep.LETTERS:
		waar(ResourceLoader.exists("res://stem/ar/klank_%s.ogg" % l), l + " heeft een klank")
		for v: String in ["los", "eind"] + (["begin", "midden"] if SleepZee.geeft_hand(l) else []):
			waar(Schrijver.bron().has("%s_%s" % [l, v]), "%s_%s heeft streken" % [l, v])
			var n := SleepLetter.nieuw(l, SleepZee.MAAT)
			n._zet(v)
			gelijk([n.links != Vector2.INF, n.rechts != Vector2.INF], [v in ["begin", "midden"], v in ["eind", "midden"]], "%s_%s: waar zijn armen zitten" % [l, v])
			n.free()
	gelijk(SleepZee.geeft_hand("alif"), false, "Alif geeft geen hand")

## Zoals op een bord: de eerste maakt zich smal, wie ertussen hangt heeft twee armen, de laatste houdt zijn staart, en achter Alif begint het opnieuw.
func test_welke_vorm() -> void:
	for q: Array in [[["ajn"], ["los"]], [["miem", "ajn"], ["begin", "eind"]], [["ajn", "ajn", "ajn"], ["begin", "midden", "eind"]], [["miem", "alif", "ajn"], ["begin", "eind", "los"]],
		[["alif", "miem", "ajn"], ["los", "begin", "eind"]], [["ghajn", "noen", "alif", "qaaf", "faa"], ["begin", "midden", "eind", "begin", "eind"]]]:
		gelijk(SleepZee.vormen(q[0]), q[1], str(q[0]))

## De les, met een kind dat niets doet: hij zwemt zelf, ze haken alle drie aan, de golf zegt ze van voren naar achteren, en daarna is alles weer zoals het was.
func test_de_les_gaat_vanzelf() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		var r := await _op_zee(maat)
		Zee.open_zee(r)
		gelijk(await _kind(r, r.sleep), true, "%s: klaar" % maat)
		var klanken := _gezegd.filter(func(id: String) -> bool: return id.begins_with("klank_"))
		waar(klanken.size() >= 3 and klanken.has("klank_miem") and klanken.has("klank_ajn") and klanken.has("klank_alif"), "alle drie hoorde je: %s" % [klanken])
		gelijk([r.groot, r._wacht["soort"], r.les()], [null, "", false], "weg")
		waar(r.wereld.dier("speler").visible and r.wereld.dier("maatje").visible, "jij en Stip zitten weer in de grote boot")
		waar(r.wereld._dingen["boot"]["g"] != null, "en de boot is er")
		await _weg()

## Waar alles hangt: de rij loopt van rechts naar links, ook als hij vol is, en blijft hoog genoeg om te lezen.
func test_van_rechts_naar_links() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844)]:
		var r := await _op_zee(maat)
		var af := _start(r.sleep_vrij)
		await _tot(func() -> bool: return _spel(r).hangt(), "de zee")
		var z := _spel(r).zee
		gelijk(z.bellen.size(), 8, "acht bellen")
		z.bellen.clear()
		for l: String in ["ghajn", "haa_dik", "qaaf", "miem", "faa"]:
			z.leg_bel(l, z.walvis)
			await beelden(2)
		gelijk(z.letters(), ["ghajn", "haa_dik", "qaaf", "miem", "faa"], "in deze volgorde")
		gelijk(z.rij.map(func(q: Dictionary) -> String: return q["n"].vorm), ["begin", "midden", "midden", "midden", "eind"], "en zo verkleed")
		for i in range(1, 5):
			waar(z.rij[i]["p"].x < z.rij[i - 1]["p"].x, "%d hangt links van %d" % [i, i - 1])
			var a: SleepLetter = z.rij[i - 1]["n"]
			var b: SleepLetter = z.rij[i]["n"]
			waar(absf((z.rij[i - 1]["p"].x + a.links.x) - (z.rij[i]["p"].x + b.rechts.x) - SleepZee.HAND * SleepZee.MAAT) < 0.6, "en hun handen raken elkaar")
		waar(z._vak(0).end.x < z.boot.x, "de eerste hangt achter de boot")
		waar(z._vak(0).end.x - z._vak(4).position.x < SleepZee.BREED - 6.0, "ook de breedste sleep past in beeld: %.0f" % (z._vak(0).end.x - z._vak(4).position.x))
		waar(z.laagst() <= z._zicht.end.y - 20.0 and z.hoogst() < z.laagst(), "er is water genoeg")
		_spel(r)._speelt = false
		await _tot(func() -> bool: return af[1], "klaar")
		await _weg()

## Alif houdt wel vast, maar geeft geen hand: tussen hem en de volgende zit een gat met touw.
func test_achter_alif_een_gat() -> void:
	var r := await _op_zee()
	var af := _start(r.sleep_vrij)
	await _tot(func() -> bool: return _spel(r).hangt(), "de zee")
	var z := _spel(r).zee
	z.bellen.clear()
	for l: String in ["miem", "alif", "ajn"]:
		z.leg_bel(l, z.walvis)
		await beelden(2)
	gelijk(z.rij.map(func(q: Dictionary) -> String: return q["n"].vorm), ["begin", "eind", "los"], "Alif in het midden")
	waar(z._vak(1).position.x - z._vak(2).end.x > 4.0, "en dan een gat")
	_spel(r)._speelt = false
	await _tot(func() -> bool: return af[1], "klaar")
	await _weg()

## In de wolken: twee lantaarns en een bel, en het blijft staan als het verhaal dat vraagt.
func test_in_de_mist() -> void:
	var r := await _op_zee(Vector2i(360, 640), 29)
	Zee.in_de_wolken(r)
	gelijk(await _kind(r, r.sleep.bind({"mist": true, "lantaarns": ["faa", "qaaf"], "letters": ["noen", "raa"], "blijft": true})), true, "alle drie")
	var z := _spel(r).zee
	var hangt := z.letters()
	hangt.sort()
	gelijk(hangt, ["faa", "noen", "qaaf"], "Raa mag niet mee op zee")
	waar(r.les(), "hij staat er nog")
	r.sleep_weg()
	gelijk(r.groot, null, "nu niet meer")
	await _weg()

## Vol: de staart gooit ze op, en ze zitten alle vijf weer in een bel, in beeld en niet boven op elkaar.
func test_de_staart() -> void:
	var r := await _op_zee()
	var af := _start(r.sleep_vrij)
	await _tot(func() -> bool: return _spel(r).hangt(), "de zee")
	var z := _spel(r).zee
	z.bellen.clear()
	for l: String in Sleep.LETTERS.slice(0, 5):
		z.leg_bel(l, z.walvis)
		await beelden(2)
	var vrij := [false]
	z.vrijgelaten.connect(func() -> void: vrij[0] = true)
	await _tot(func() -> bool: return vrij[0], "na de golf komt de staart")
	gelijk([z.rij.size() + z.bellen.size(), z.bellen.size() >= 3], [5, true], "niemand is weg")
	_spel(r)._speelt = false
	await _tot(func() -> bool: return af[1], "klaar")
	await _weg()

## Loopt het kind weg, dan houdt alles op, en staat er niets meer.
func test_weglopen() -> void:
	for f: String in ["les", "vrij"]:
		var r := await _op_zee()
		var af := _start(r.sleep if f == "les" else r.sleep_vrij)
		await beelden(1)
		Hoofd.nu.stop_verhaal()
		await beelden(20)
		waar(af[1], f + ": klaar")
		ruim_op()
