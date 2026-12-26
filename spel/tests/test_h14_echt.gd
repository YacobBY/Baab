# SPDX-License-Identifier: GPL-3.0-or-later
extends H14proef
## Het hele hoofdstukje in echte tijd, met een vinger op het glas. Alles wat er in docs/VERHAAL-3.md gezegd wordt klinkt, en in die volgorde.

const KIJKT := 18.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 8.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	var r := await _na("")
	Geluid.mist.clear()
	var meest := [[]]
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	if await _tot("klaar", "", func(r_: Regie) -> void:
			k.van(r_, tijd)
			if _dieren(r_).size() > meest[0].size(): meest[0] = _dieren(r_)
			stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat else stil[0] + minf(tijd - stil[2], 0.5)
			stil[2] = tijd
			if stil[0] > stil[1]:
				stil[1] = stil[0]
				stil[3] = r_._stap):
		print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
		waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
		waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
		waar(r._gespeeld > 120.0 and r._gespeeld < 420.0, "hoogstens zeven minuten: %.0f tellen" % r._gespeeld)
		var hoort := _uit_het_verhaal()
		gelijk(hoort.size(), 44, "zoveel zinnen staan er in VERHAAL-3.md")
		var i := 0
		for z in zinnen: if i < hoort.size() and z == hoort[i]: i += 1
		if i < hoort.size(): fout("«%s» klinkt niet, of niet op zijn plaats. Dit klonk: %s" % [Zinnen.tekst(hoort[i]), zinnen])
		meest[0].sort()
		waar(meest[0].size() == 2 and "leeuw" in meest[0], "nooit meer dan de leeuw en een ander naast jou en Stip: %s" % [meest[0]])
		gelijk(Geluid.mist, [], "elk geluid is er")
		gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[14], {}], "uit")
		waar("leeuwenbord" in Staat.tas and "vogeltje" in Staat.tekens(), "het bord van de leeuw zit in de tas, en het kind kent het vogeltje: %s" % [Staat.tas])
		gelijk([r.wereld.ding("nachtbord")["naam"], r.wereld.ding("gordijn")["naam"], r.wereld.ding("raam")["naam"]], ["nachtbord#daglicht", "gordijn#open", "raam#lichtje"], "het is dag, en in de toren brandt een lichtje")
		waar(not r.borden().any(func(o: Opschrift) -> bool: return o.woord in ["man_anta", "man_anti"]), "en er hangen geen letters meer waar het bord van de leeuw hing")
		waar(await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen"), "en dan de knoppen")
	await _eind()

## Alle zinnen uit "Stap voor stap" van dit hoofdstukje (in VERHAAL-3.md is het nummer 4), in volgorde, als id.
func _uit_het_verhaal() -> Array:
	var tekst := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../docs/VERHAAL-3.md"))
	var stuk := tekst.get_slice("\n## Hoofdstukje 4", 1).get_slice("\n## ", 0).get_slice("### Stap voor stap", 1).get_slice("\n### ", 0)
	var id := {}
	for z: String in Zinnen.alle(): if int(Zinnen.van(z).get("vanaf", 1)) <= 14: id[Zinnen.tekst(z)] = z
	var uit := []
	for q: String in stuk.split("«").slice(1):
		var zin := q.get_slice("»", 0)
		if id.has(zin): uit.append(id[zin])
		else: fout("«%s» staat in VERHAAL-3.md en niet in zinnen.json" % zin)
	return uit
