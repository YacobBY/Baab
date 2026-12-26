# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een rondje door de leeszaal, in de volgorde van hoofdstukje 12 en 14: het boek valt open, de lampen gaan aan, de laars wordt Laam, Rana komt met de toeter, het gordijn valt dicht en de
## leeuw slaapt; dan wordt het weer dag, leest Nabil het bord, en willen er drie tegelijk door het luikje. Het is geen verhaal: niemand zegt iets. Wie zo'n hoofdstukje schrijft ziet hier in
## welke volgorde de dingen gaan, en test_leeszaal_rondje.gd speelt het uit.

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {"leeszaal": _zaal}
	if r.van_voren(): r.zet("leeuw", "leeszaal/leeuw_balie")
	await r.begin("leeszaal")
	await r.taken([
		r.taak("boek", "leeszaal", "tik:boek", _boek, []),
		r.taak("laars", "leeszaal", "tik:laars", _laars, []).na("boek"),
		r.taak("toeter", "leeszaal", "vanzelf", _toeter, []).na("laars"),
		r.taak("trommel", "leeszaal", "tik:koektrommel", _trommel, []).na("toeter"),
		r.taak("nacht", "leeszaal", "tik:gordijn", _nacht, []).na("trommel"),
		r.taak("dag", "leeszaal", "tik:nachtbord", _dag, []).na("nacht"),
		r.taak("nabil", "leeszaal", "vanzelf", _nabil, []).na("dag"),
		r.taak("klein", "leeszaal", "vanzelf", _klein, []).na("nabil"),
		r.taak("ladder", "leeszaal", "tik:ladder", func() -> void: await Zaaldingen.ladder(r), []).na("klein")])

## Elke keer als het kind hier binnenkomt: het licht dat er nu hoort, en wat er op de borden staat.
func _zaal() -> void:
	Zaallicht.zet(r.wereld, "middag" if r.is_af("dag") else "donker" if r.is_af("nacht") or not r.is_af("boek") else "aan")
	r.opschrift("balie", "man_anta", [])
	if not r.is_af("boek"): r.opschrift("boek", "kitaab", "alles")
	r.opschrift("trommel", "laa", "alles" if r.is_af("trommel") else [])
	r.opschrift("gordijn", "jawm" if r.is_af("dag") else "lajl", "alles" if r.is_af("nacht") else [])
	r.grapjes["laars"] = func() -> void: await Zaaldingen.laars_om(r)
	r.grapjes["ladder"] = func() -> void: await Zaaldingen.ladder(r)

func _boek() -> void:
	for o: Opschrift in r.borden(): if o.woord == "kitaab": o.queue_free()      # het etiket gaat met de kaft mee
	await Zaaldingen.boek_open(r)
	await Zaaldingen.bladzijde(r, "goud")
	await Zaaldingen.licht_aan(r, 1.6)

func _laars() -> void:
	await r.verschijn("laam", "laars")
	await Zaaldingen.laars_weg(r)
	await r.naar_het_vlak()
	await r.schrijf("laam", "los", "gleuf", [])
	await r.thuis("laam")
	await Zaaldingen.laarzen_wippen(r)

func _toeter() -> void:
	for q: Array in [["karretje", "karretje"], ["toeter", "toeter#0"], ["leitje", "leitje"]]: r.beeld(q[0], q[1])
	r.zet("rana", "leeszaal/rana_kar")
	await r.tik("toeter", [])
	r.wereld.dier("leeuw").houding = "gooit"
	await Zaaldingen.sok(r, true)
	r.wereld.dier("leeuw").houding = ""

func _trommel() -> void:
	await Zaaldingen.rammel(r)
	r.wakker("trommel")
	r.beeld("koektrommel", "koektrommel#licht")
	await r.loopt("rana", "rana_trommel")
	await Zaaldingen.deksel(r, "koekjes")
	await Zaaldingen.deksel(r, "dicht")

func _nacht() -> void:
	r.wakker("gordijn")
	r.beeld("nachtbord", "nachtbord#nachtlicht")
	await Zaaldingen.gordijn(r, true)
	r.zet("leeuw", "leeszaal/leeuw_boek", {"houding": "slaapt"})
	r.weg("rana")
	await r.pauze(0.6)
	await Zaaldingen.kier(r)

func _dag() -> void:
	await Zaaldingen.bord_om(r, "dag", "jawm")
	await Zaaldingen.gordijn(r, false)
	r.zet("leeuw", "leeszaal/leeuw_balie", {"houding": "schrijft"})
	await Zaaldingen.bladzijde(r, "leeg")

func _nabil() -> void:
	r.zet("nabil", "leeszaal/nabil_deur")
	await r.samen([func() -> void: await r.loop("speler", "speler_opzij"), func() -> void: await r.loop("maatje", "maatje_opzij"), func() -> void: await r.loopt("nabil", "nabil_balie")])
	await r.pauze(0.6)
	await r.loopt("nabil", "nabil_deur")
	r.weg("nabil")
	r.beeld("deur", "deur#dicht")
	await r.samen([func() -> void: await r.loop("speler", "speler"), func() -> void: await r.loop("maatje", "maatje")])

func _klein() -> void:
	r.hoor("krabbelt")
	await r.pauze(0.5)
	r.beeld("deur", "deur#luik")
	await r.pauze(0.3)
	r.beeld("deur", "deur#klem")
	await r.pauze(0.8)
	r.hoor("plop")
	r.beeld("deur", "deur#luik")
	for q: Array in [["meeuw", "meeuw#zit"], ["krab", "krab#zit"], ["kikker", "kikker#zit"]]: r.beeld(q[0], q[1])
	for wie: String in ["meeuw", "krab", "kikker"]: await r.tik(wie, [])
	r.beeld("deur", "deur#open")
