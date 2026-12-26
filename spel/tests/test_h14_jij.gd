# SPDX-License-Identifier: GPL-3.0-or-later
extends H14zwerf
## Hoofdstukje 14 als jongen, als meisje, en als kind dat niets kiest (docs/VERHAAL-3.md, "Zo zegt iedereen jij"). Na de keuze zegt niemand meer het verkeerde tegen het kind, en tegen de leeuw
## blijft het anta.

const DAARNA := ["ik", "konijn", "jouw_bladzijde", "leeuw", "koekjes", "jullie", "meeuw", "krab", "kikker", "opgeschreven", "briefje", "klaar"]

func _speel_als(hoe: String) -> Array:
	kiest = hoe
	oor = "goed"
	_borden = {}
	await _hoort(func() -> void: await _volgt_de_hints(14))
	return _alles

## Wat er op het bord van de leeuw staat, per stap: ook dat hoort zo te blijven als het kind koos.
var _borden := {}
func _kijk_na(r: Regie) -> void:
	super(r)
	for o: Opschrift in r.borden(): if o.woord in ["man_anta", "man_anti"] and r._stap in DAARNA: _borden[o.woord] = true

func test_als_jongen_of_zonder_te_kiezen() -> void:
	for hoe: String in ["boven", ""]:
		await _speel_als(hoe)
		gelijk(Staat.gegevens["jij"], "anta", "het is anta")
		waar("ar/groet_man_anta_leeuw" in _hier("jij") and not "ar/groet_man_anti_leeuw" in _hier("jij"), "de leeuw vraagt het zo: %s" % [_hier("jij")])
		gelijk(_alles.filter(func(q: Array) -> bool: return q[0] in DAARNA and "anti" in q[1]), [], "daarna zegt niemand meer anti")
		waar(not "leeuw_is_een_hij" in _hier("leeuw"), "en bij de leeuw hoeft er niets te huppen")
		gelijk(_borden.keys(), ["man_anta"], "zo staat het ook op zijn bord")
		waar(("boven_jongen_onder_meisje" in _hier("jij")) == (hoe == ""), "alleen wie niets doet hoort nog eens hoe het gaat")

func test_als_meisje() -> void:
	await _speel_als("onder")
	gelijk(Staat.gegevens["jij"], "anti", "het is anti")
	waar("ar/groet_man_anti_leeuw" in _hier("jij") and not "ar/groet_man_anta_leeuw" in _hier("jij"), "de leeuw vraagt het zo: %s" % [_hier("jij")])
	gelijk(_alles.filter(func(q: Array) -> bool: return q[0] in DAARNA and "anta" in q[1] and q[0] != "leeuw"), [], "daarna zegt niemand meer anta tegen dit kind")
	var leeuw := _hier("leeuw")
	waar(leeuw.count("leeuw_is_een_hij") == 1 and not leeuw.any(func(z: String) -> bool: return "anti" in z), "tegen de leeuw hupt het streepje eerst omhoog: %s" % [leeuw])
	waar(["leeuw", "man_anta"] in las, "en leest het kind man anta: %s" % [las])
	gelijk(_borden.keys(), ["man_anti"], "op het bord van de leeuw blijft het staan zoals het kind het koos")

## Speelt het dit hoofdstukje nog eens, dan vraagt de leeuw het niet weer: het streepje hupt vanzelf.
func test_nog_eens() -> void:
	al = "anti"
	await _speel_als("boven")
	al = ""
	gelijk([Staat.gegevens["jij"], "leeuw_jongen_of_meisje" in _hier("jij"), "ar/groet_man_anti_leeuw" in _hier("jij")], ["anti", false, true], "het blijft zoals het kind het koos")

## Zegt het kind niets als de leeuw vraagt wie het is, of als het zijn eigen naam mag zeggen, dan knikt hij alleen.
func test_wie_niets_antwoordt() -> void:
	for q: Array in [["goed", true], ["stil", false], ["geen", false]]:
		kiest = "boven"
		oor = q[0]
		await _hoort(func() -> void: await _volgt_de_hints(14))
		gelijk(["leeuw_wat_klinkt_dat_mooi" in _hier("konijn"), "leeuw_schrijf_jij_er_later_bij" in _hier("konijn")], [q[1], true], "%s: wat klinkt dat mooi zegt hij alleen als er iets klonk" % q[0])
