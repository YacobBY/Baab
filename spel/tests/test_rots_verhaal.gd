# SPDX-License-Identifier: GPL-3.0-or-later
extends Rotsproef
## Wat er op de rots gebeurt (plekken/rots/rots.gd): de mist, de bootjes, de boot die vastloopt, de deur, de mand die omhoog gaat, en de nacht van 35. En dat de reis het onthoudt.

func test_de_mist() -> void:
	var r := await _regie()
	var m := Rots.mist(r)
	gelijk(m, Rots.mist(r), "er is er maar een")
	waar(m.hoe_dicht("voor") > 0.4 and m.hoe_dicht("dichtbij") == 0.0, "het mist")
	for p: Vector2 in [Vector2(120, 124), Vector2(120, 200), Vector2(120, 250), Vector2(60, 220), Vector2(181, 230), Vector2(132, 300), Vector2(30, 300), Vector2(230, 280)]: waar(m.is_open(p), "bij %s zie je alles" % p)
	for p: Vector2 in [Vector2(20, 60), Vector2(250, 60), Vector2(120, -40)]: waar(not m.is_open(p), "bij %s is het grijs" % p)
	for i in 2:
		var b := Rots.mistboot(r, ["qaaf", "djiem"][i], i)
		waar(b.z_index < Zeemist.LAGEN["voor"], "het bootje van %s ligt in de mist" % b.letter)
		Rots.zwaait(r, b)
		waar(m.is_open(b.zeil()), "na het roepen zie je %s goed" % b.letter)
	Rots.mistboten_weg(r)
	await beelden(2)
	waar(r.bootjes.is_empty(), "en ze zijn weer weg")
	Rots.zwaait(r, null)                                      # het bootje kan al weg zijn
	r.stop()
	ruim_op()

func test_de_boot_loopt_vast() -> void:
	var r := await _regie()
	Hoofd.rust = false
	var lig: Vector2 = r.wereld.ding("boot")["s"].position
	var klaar := [false]
	var duw := func() -> void:
		await Rots.duw(r)
		klaar[0] = true
	duw.call()
	await beelden(3)
	waar(r.wereld.ding("boot")["s"].position.x > lig.x + 10.0 and r.wereld.dier("baba").offset_lucht.x > 10.0, "de boot ligt nog in het water, met Baba erin")
	await _wacht_op(func() -> bool: return klaar[0], 6.0)
	gelijk([r.wereld.ding("boot")["s"].position, r.wereld.dier("baba").offset_lucht], [lig, Vector2.ZERO], "en dan ligt hij vast op het zand")
	Hoofd.rust = true
	r.stop()
	ruim_op()

func _wacht_op(f: Callable, s: float) -> void:
	var tot := Time.get_ticks_msec() + s * 1000.0
	while not f.call() and Time.get_ticks_msec() < tot: await beelden(1)

## Open gaan, de mand, omhoog en weg: met en zonder beweging.
func test_van_de_deur_tot_de_mand() -> void:
	for rust: bool in [true, false]:
		var r := await _regie()
		Hoofd.rust = rust
		waar(not Rots.is_open(r), "eerst is hij dicht")
		await _met_iedereen(r, false)
		gelijk(_nu(r, "mand"), "mand#los", "de mand staat op de rots")
		await Rots.open(r, true)
		waar(Rots.is_open(r) and _nu(r, "opendeur") == "opendeur#0" and _nu(r, "torendeur") == "niets" and _nu(r, "lampje").begins_with("lampje#bel"), "de deur is open, en het lampje met zijn belletje staat er")
		r.zet("wachter", "rots/wachter", {"plaat": "wachter", "houding": "poot"})
		Rots.touw(r)
		gelijk([_nu(r, "touw"), _nu(r, "mand")], ["touw#0", "mand#vast"], "het touw gaat omhoog, en de mand hangt eraan")
		Rots.in_de_mand(r)
		await beelden(1)
		var d: Node2D = r.wereld.dier("wachter")
		waar(_nu(r, "mand") == "niets" and d.heeft("gluur") and d.voet().distance_to(r.wereld.ding("mand")["px"]) < 1.5, "hij zit in de mand, en er staat geen lege mand meer")
		await Rots.mand_omhoog(r)
		await beelden(1)
		var hoog := float(plek["mand"]["praat"])
		waar(absf(d.offset_lucht.y + hoog) < 1.0, "halverwege hangt hij stil: %s" % d.offset_lucht)
		waar(d.vlak().position.y >= 86.0, "en daar is hij op elke maat te zien, met zijn bril: %s" % d.vlak())
		waar(r.wereld.dier("nabil").houding != "hijst", "Nabil houdt het touw vast")
		waar(not Rect2(d.vlak().position + Vector2(0, 40), Vector2(52, 46)).intersects(_om(plek["borden"]["deur"])), "en hij hangt niet voor het bord")
		Rots.lampje_weg(r)
		await Rots.mand_weg(r)
		await beelden(2)
		waar(r.wereld.dier("wachter") == null and _nu(r, "touw") == "niets" and _nu(r, "lampje") == "niets", "en dan is hij weg, de mist in")
		waar(not r.wereld.toneel().has_node("boventouw"), "met touw en al")
		Hoofd.rust = true
		r.stop()
		ruim_op()

## Wie meteen omhoog wil gaat vanzelf eerst de mand in; en is er geen wachter, dan gebeurt er niets.
func test_meteen_omhoog() -> void:
	var r := await _regie()
	await _met_iedereen(r)
	await Rots.mand_omhoog(r)
	waar(r.wereld.dier("wachter").heeft("gluur"), "hij zit in de mand")
	await Rots.mand_weg(r)
	await Rots.mand_weg(r)
	waar(r.wereld.dier("wachter") == null, "en nog eens kan geen kwaad")
	r.stop()
	ruim_op()

## Hoofdstukje 35: helder, de deur open, een hoop zeewier en het bordje. Baba, jij en Stip komen van de leuning, en landen in de hoop.
func test_de_nacht() -> void:
	var r := await _regie(MATEN[0], {"avond": true})
	Rots.nacht(r)
	waar(r.wereld.avond, "het is nacht")
	gelijk([_nu(r, "opendeur"), _nu(r, "wierhoop"), _nu(r, "treebord"), _nu(r, "wierplukje")], ["opendeur#0", "wierhoop#0", "treebord#dof", "wierplukje#0"], "alles ligt klaar")
	waar(not r.wereld.toneel().has_node("zeemist"), "en het mist niet")
	Rots.treebord(r)
	Rots.nacht(r)
	gelijk(_nu(r, "treebord"), "treebord#licht", "een bord dat wakker is blijft wakker")
	var baan: Array = plek["roetsj"].map(_v)
	waar(Rect2(90, 148, 60, 92).has_point(baan[0]), "de baan begint in de deur")
	waar(_punten("wierhoop", "wierhoop#0", 2).any(func(p: Vector2) -> bool: return p.distance_to(baan[-1]) < 4.0), "en houdt op in de hoop")
	for i in baan.size() - 1: waar(baan[i + 1].y > baan[i].y, "en gaat steeds naar beneden")
	r.zet("baba", "rots/hoop", {"plaat": "baba@leuning"})
	await r.roetsj(["baba", "speler", "maatje"])
	await Rots.in_het_wier(r)
	gelijk(_nu(r, "wierhoop"), "wierhoop#0", "de hoop veert terug")
	r.stop()
	ruim_op()
